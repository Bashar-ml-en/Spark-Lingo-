from __future__ import annotations

import json
from datetime import timedelta
from pathlib import Path

import pytest

from spark_content import exports

from .conftest import SAT, FakeTransport


def test_plan_lists_the_shared_files_each_language_and_the_english_links() -> None:
    paths = [f.path for f in exports.plan_files(["tur", "eng"])]
    assert paths[:3] == ["user_languages.csv", "users_sentences.csv", "tags.csv"]
    assert "per_language/tur/tur-eng_links.tsv.bz2" in paths
    assert "per_language/eng/eng_sentences_detailed.tsv.bz2" in paths
    assert not any("eng-eng" in p for p in paths)
    assert len(paths) == len(set(paths))


def test_archives_every_file_unchanged_with_hashes(export: Path, transport: FakeTransport) -> None:
    manifest = json.loads((export / exports.MANIFEST).read_text())
    assert export.name == "2026-12-12"
    assert manifest["export_date"] == "2026-12-12"
    for entry in manifest["files"]:
        if entry.get("absent"):
            continue
        stored = (export / entry["file"]).read_bytes()
        assert stored == transport.files[entry["path"]]
        assert entry["sha256"] == exports.sha256_of(export / entry["file"])
        assert entry["bytes"] == len(stored)
        assert entry["etag"] == f'"{entry["path"]}"'


def test_a_missing_optional_file_is_recorded_as_absent(export: Path) -> None:
    manifest = json.loads((export / exports.MANIFEST).read_text())
    absent = [e["path"] for e in manifest["files"] if e.get("absent")]
    assert absent == ["per_language/tur/tur_sentences_CC0.tsv.bz2"]
    assert exports.archived(export, "per_language/tur/tur_sentences_CC0.tsv.bz2") is None


def test_a_missing_required_file_stops_the_fetch(tmp_path: Path, transport: FakeTransport) -> None:
    del transport.files["tags.csv"]
    with pytest.raises(exports.PartialExport, match="tags.csv"):
        exports.fetch(["tur"], tmp_path, transport)
    assert transport.downloads == []


def test_files_from_different_weeks_are_a_partial_export(tmp_path: Path, transport: FakeTransport) -> None:
    transport.dates["tags.csv"] = SAT - timedelta(days=7)
    with pytest.raises(exports.PartialExport):
        exports.fetch(["tur"], tmp_path, transport)
    assert transport.downloads == []


def test_a_file_that_changes_during_download_is_refused(tmp_path: Path, transport: FakeTransport) -> None:
    transport.etags_on_download["tags.csv"] = '"newer"'
    with pytest.raises(exports.ChangedDuringDownload):
        exports.fetch(["tur"], tmp_path, transport)
    assert not (tmp_path / "2026-12-12" / exports.MANIFEST).exists()


def test_an_archived_export_is_never_downloaded_again(export: Path, transport: FakeTransport) -> None:
    before = len(transport.downloads)
    again = exports.fetch(["tur"], export.parent, transport)
    assert again == export
    assert len(transport.downloads) == before


def test_verify_notices_an_edited_archive(export: Path) -> None:
    (export / "tags.csv").write_text("5\t@check\n1\tfood\n7\tother\n")
    with pytest.raises(exports.Tampered, match="tags.csv"):
        exports.verify(export)


def test_an_archive_without_a_language_is_never_extended(export: Path, transport: FakeTransport) -> None:
    for path, data in list(transport.files.items()):
        if "/tur" in path:
            transport.files[path.replace("tur", "ind")] = data
    with pytest.raises(exports.ArchiveLacksLanguages, match="ind"):
        exports.fetch(["ind"], export.parent, transport)


def test_a_failed_download_leaves_no_partial_file(tmp_path: Path, transport: FakeTransport) -> None:
    def broken(url: str, dest: Path) -> str | None:
        dest.write_bytes(b"half")
        raise OSError("connection reset")

    transport.download = broken  # type: ignore[method-assign]
    with pytest.raises(OSError):
        exports.fetch(["tur"], tmp_path, transport)
    assert list((tmp_path / "2026-12-12").iterdir()) == []


def test_a_download_cut_short_is_tried_again(tmp_path: Path, transport: FakeTransport) -> None:
    real = transport.download
    calls: list[str] = []

    def flaky(url: str, dest: Path) -> str | None:
        etag = real(url, dest)
        if url.endswith("tags.csv") and not calls:
            calls.append(url)
            dest.write_bytes(dest.read_bytes()[:3])
        return etag

    transport.download = flaky  # type: ignore[method-assign]
    folder = exports.fetch(["tur"], tmp_path, transport)
    assert (folder / "tags.csv").read_bytes() == transport.files["tags.csv"]
    assert calls


def test_a_download_always_cut_short_is_refused(tmp_path: Path, transport: FakeTransport) -> None:
    real = transport.download

    def short(url: str, dest: Path) -> str | None:
        etag = real(url, dest)
        if url.endswith("tags.csv"):
            dest.write_bytes(dest.read_bytes()[:3])
        return etag

    transport.download = short  # type: ignore[method-assign]
    with pytest.raises(exports.ChangedDuringDownload, match="tags.csv"):
        exports.fetch(["tur"], tmp_path, transport)
    assert not (tmp_path / "2026-12-12" / exports.MANIFEST).exists()


def test_an_archive_is_hashed_once_per_run(export: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    calls: list[Path] = []
    real = exports.sha256_of

    def counting(path: Path) -> str:
        calls.append(path)
        return real(path)

    monkeypatch.setattr(exports, "sha256_of", counting)
    exports.verify(export)
    first = len(calls)
    exports.verify(export)
    assert first > 0 and len(calls) == first


def test_a_file_changed_after_verify_is_hashed_again(export: Path) -> None:
    exports.verify(export)
    (export / "tags.csv").write_bytes(b"1\tchanged\n")
    with pytest.raises(exports.Tampered, match="tags.csv"):
        exports.verify(export)
