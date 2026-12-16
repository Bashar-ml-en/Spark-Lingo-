"""Fetch and archive one weekly Tatoeba export, unchanged, with a SHA-256 manifest.

Tatoeba keeps only the latest export and publishes no checksums, so every build
reads a copy archived here, never the live URLs. Files are kept exactly as
downloaded (no extraction, no rewriting).
"""

from __future__ import annotations

import hashlib
import json
import time
import urllib.error
import urllib.request
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from email.utils import parsedate_to_datetime
from pathlib import Path
from typing import Protocol

BASE_URL = "https://downloads.tatoeba.org/exports/"
PARTNER = "eng"
# A generic client name: no project name or contact detail goes to outside hosts.
USER_AGENT = "content-build/0.1 (python-urllib)"
# The weekly job writes files one after another over about an hour; a wider
# spread means a new export started while we were reading (a partial export).
MAX_SPREAD = timedelta(hours=2)
# Files a language may simply not have (no CC0 sentences, or no clips at all).
OPTIONAL_SUFFIXES = ("_sentences_CC0.tsv.bz2", "_sentences_with_audio.tsv.bz2")
MANIFEST = "manifest.json"
DOWNLOAD_ATTEMPTS = 3


@dataclass(frozen=True)
class ExportFile:
    """One file of the export: its path under BASE_URL, also its archive name."""

    path: str

    @property
    def url(self) -> str:
        return BASE_URL + self.path

    @property
    def local_name(self) -> str:
        return self.path.replace("/", "__")

    @property
    def optional(self) -> bool:
        return self.path.endswith(OPTIONAL_SUFFIXES)


def plan_files(languages: list[str]) -> list[ExportFile]:
    """The files needed to build the courses between each language and English."""
    targets = sorted({lang for lang in languages if lang != PARTNER})
    files = [ExportFile(name) for name in ("user_languages.csv", "users_sentences.csv", "tags.csv")]
    for lang in sorted({*targets, PARTNER}):
        for kind in ("sentences_detailed", "sentences_base", "sentences_CC0", "sentences_with_audio"):
            files.append(ExportFile(f"per_language/{lang}/{lang}_{kind}.tsv.bz2"))
    for lang in targets:
        files.append(ExportFile(f"per_language/{lang}/{lang}-{PARTNER}_links.tsv.bz2"))
    return files


@dataclass(frozen=True)
class Head:
    status: int
    last_modified: datetime | None
    etag: str | None
    length: int | None


class Transport(Protocol):
    def head(self, url: str) -> Head: ...

    def download(self, url: str, dest: Path) -> str | None:
        """Writes the body to dest and returns the response's ETag."""
        ...


class PartialExport(Exception):
    """The files do not all come from the same weekly export."""


class ChangedDuringDownload(Exception):
    """A file changed on the server between its HEAD and its download."""


def _date(value: str | None) -> datetime | None:
    return parsedate_to_datetime(value).astimezone(timezone.utc) if value else None


class HttpTransport:
    """The real network, one request at a time with a pause between files."""

    def __init__(self, pause_seconds: float = 8.0, head_pause_seconds: float = 1.0) -> None:
        self._pause = pause_seconds
        self._head_pause = head_pause_seconds

    def _request(self, url: str, method: str) -> urllib.request.Request:
        return urllib.request.Request(url, method=method, headers={"User-Agent": USER_AGENT})

    def head(self, url: str) -> Head:
        time.sleep(self._head_pause)
        try:
            with urllib.request.urlopen(self._request(url, "HEAD"), timeout=60) as r:
                length = r.headers.get("Content-Length")
                return Head(
                    status=r.status,
                    last_modified=_date(r.headers.get("Last-Modified")),
                    etag=r.headers.get("ETag"),
                    length=int(length) if length else None,
                )
        except urllib.error.HTTPError as e:
            return Head(status=e.code, last_modified=None, etag=None, length=None)
        except (urllib.error.URLError, TimeoutError):
            # Status 0: no answer (network error or timeout).
            return Head(status=0, last_modified=None, etag=None, length=None)

    def download(self, url: str, dest: Path) -> str | None:
        time.sleep(self._pause)
        with urllib.request.urlopen(self._request(url, "GET"), timeout=600) as r, dest.open("wb") as out:
            while chunk := r.read(1 << 20):
                out.write(chunk)
            return r.headers.get("ETag")


def sha256_of(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as f:
        while chunk := f.read(1 << 20):
            digest.update(chunk)
    return digest.hexdigest()


def fetch(languages: list[str], cache: Path, transport: Transport, now: datetime | None = None) -> Path:
    """Archives the current export under cache/<export date>/ and returns that folder.

    An export already archived is never overwritten: builds must be repeatable.
    """
    files = plan_files(languages)
    heads = {f: transport.head(f.url) for f in files}
    missing = [f.path for f, h in heads.items() if h.status == 404 and not f.optional]
    failed = [f"{f.path} ({h.status})" for f, h in heads.items() if h.status not in (200, 404)]
    if missing or failed:
        raise PartialExport(f"missing: {missing}; failed: {failed}")
    present = {f: h for f, h in heads.items() if h.status == 200}
    dates = [h.last_modified for h in present.values() if h.last_modified]
    if len(dates) != len(present):
        raise PartialExport("a file has no Last-Modified date")
    if max(dates) - min(dates) > MAX_SPREAD:
        raise PartialExport(f"files span {min(dates).isoformat()} to {max(dates).isoformat()}")
    export_date = max(dates).date().isoformat()
    folder = cache / export_date
    if (folder / MANIFEST).exists():
        manifest = verify(folder)
        have = set(manifest["languages"])  # type: ignore[arg-type]
        lacking = sorted({*languages, PARTNER} - have)
        if lacking:
            raise ArchiveLacksLanguages(
                f"{folder.name} was archived without {lacking}; it is never changed. "
                "Fetch every language of a build together, or wait for the next weekly export."
            )
        return folder
    folder.mkdir(parents=True, exist_ok=True)
    entries: list[dict[str, object]] = []
    for f in files:
        h = heads[f]
        if h.status == 404:
            entries.append({"path": f.path, "absent": True})
            continue
        tmp = folder / (f.local_name + ".part")
        size = 0
        for attempt in range(1, DOWNLOAD_ATTEMPTS + 1):
            try:
                etag = transport.download(f.url, tmp)
            except BaseException:
                tmp.unlink(missing_ok=True)
                raise
            if etag != h.etag:
                tmp.unlink()
                raise ChangedDuringDownload(f.path)
            size = tmp.stat().st_size
            if h.length is None or size == h.length:
                break
            tmp.unlink()
            # A connection cut short: same file, fewer bytes. Try again a few times.
            if attempt == DOWNLOAD_ATTEMPTS:
                raise ChangedDuringDownload(f"{f.path}: {size} bytes, server said {h.length}")
        final = folder / f.local_name
        tmp.rename(final)
        entries.append(
            {
                "path": f.path,
                "file": f.local_name,
                "sha256": sha256_of(final),
                "bytes": size,
                "last_modified": h.last_modified.isoformat() if h.last_modified else None,
                "etag": h.etag,
            }
        )
    manifest = {
        "source": BASE_URL,
        "export_date": export_date,
        "fetched_at": (now or datetime.now(timezone.utc)).isoformat(timespec="seconds"),
        "languages": sorted({*languages, PARTNER}),
        "files": entries,
    }
    # Written beside it, then renamed, so a crash never leaves a half manifest.
    tmp_manifest = folder / (MANIFEST + ".part")
    tmp_manifest.write_text(json.dumps(manifest, indent=1, sort_keys=True) + "\n")
    tmp_manifest.rename(folder / MANIFEST)
    return folder


class ArchiveLacksLanguages(Exception):
    """An export of that week is archived already, without a language now asked for."""


class Tampered(Exception):
    """An archived file no longer matches its manifest."""


# Archives already hashed in this run, keyed by folder and every file's size and
# modification time: a build reads one archive many times, but hashes it once.
_verified: dict[tuple[str, tuple[tuple[str, int, int], ...]], dict[str, object]] = {}


def _stamp(folder: Path, files: list[dict[str, object]]) -> tuple[tuple[str, int, int], ...]:
    out: list[tuple[str, int, int]] = []
    for name in [MANIFEST, *(str(e["file"]) for e in files if not e.get("absent"))]:
        path = folder / name
        st = path.stat() if path.exists() else None
        out.append((name, st.st_size if st else -1, st.st_mtime_ns if st else -1))
    return tuple(out)


def verify(folder: Path) -> dict[str, object]:
    """Checks every archived file against the manifest and returns the manifest.

    Hashed once per run: a later call re-hashes only if a file's size or
    modification time changed since.
    """
    manifest: dict[str, object] = json.loads((folder / MANIFEST).read_text())
    files: list[dict[str, object]] = manifest["files"]  # type: ignore[assignment]
    key = (str(folder.resolve()), _stamp(folder, files))
    if key in _verified:
        return _verified[key]
    for entry in files:
        if entry.get("absent"):
            continue
        path = folder / str(entry["file"])
        if not path.exists() or sha256_of(path) != entry["sha256"]:
            raise Tampered(str(entry["path"]))
    _verified[key] = manifest
    return manifest


def archived(folder: Path, path: str) -> Path | None:
    """The archived copy of an export file, or None if the export did not have it."""
    for entry in _manifest_files(folder):
        if entry["path"] == path:
            return None if entry.get("absent") else folder / str(entry["file"])
    raise KeyError(path)


def _manifest_files(folder: Path) -> list[dict[str, object]]:
    """The manifest's file list, read without re-hashing (callers run verify first)."""
    manifest: dict[str, object] = json.loads((folder / MANIFEST).read_text())
    return manifest["files"]  # type: ignore[return-value]
