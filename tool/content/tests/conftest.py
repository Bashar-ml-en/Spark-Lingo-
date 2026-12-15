"""A tiny Turkish-English export, served by a fake transport (no network in tests).

Every row is shaped like the real export (tab-separated, no header, \\N for null).
"""

from __future__ import annotations

import bz2
from dataclasses import dataclass, field
from datetime import datetime, timedelta, timezone
from pathlib import Path

import pytest

from spark_content import exports

SAT = datetime(2026, 12, 12, 6, 30, tzinfo=timezone.utc)

TABLES: dict[str, list[str]] = {
    "user_languages.csv": ["tur\t5\tali\t", "tur\t4\tveli\t", "eng\t5\tjohn\t", "eng\t3\tmary\t", "\t0\tx\t"],
    "users_sentences.csv": ["zed\t6\t-1\t2020-01-01\t2020-01-01", "zed\t1\t1\t2020-01-01\t2020-01-01"],
    "tags.csv": ["5\t@check", "1\tfood", "110\t@needs native check"],
    "per_language/tur/tur_sentences_detailed.tsv.bz2": [
        "1\ttur\tMerhaba.\tali\t2019-01-01 00:00:00\t\\N",
        "2\ttur\tNasılsın?\tveli\t0000-00-00 00:00:00\t\\N",
        '3\ttur\tBu çok "güzel".\tali\t2019-01-01 00:00:00\t2019-01-02 00:00:00',
        "4\ttur\tSahipsiz.\t\\N\t\\N\t\\N",
        "5\ttur\tEtiketli.\tali\t\\N\t\\N",
        "6\ttur\tKötü.\tali\t\\N\t\\N",
        "7\teng\tIn the wrong file.\tali\t\\N\t\\N",
    ],
    "per_language/tur/tur_sentences_base.tsv.bz2": ["1\t0", "2\t0", "3\t101", "4\t0", "5\t0", "6\t0"],
    "per_language/tur/tur_sentences_with_audio.tsv.bz2": [],
    "per_language/eng/eng_sentences_detailed.tsv.bz2": [
        "101\teng\tHello.\tjohn\t\\N\t\\N",
        "102\teng\tHow are you?\tjohn\t\\N\t\\N",
        '103\teng\tThis is very "nice".\tjohn\t\\N\t\\N',
        "104\teng\tOwnerless.\tjohn\t\\N\t\\N",
        "105\teng\tTagged.\tjohn\t\\N\t\\N",
        "106\teng\tBad.\tjohn\t\\N\t\\N",
        "107\teng\tUnknown origin.\tjohn\t\\N\t\\N",
        "108\teng\tSpare.\tmary\t\\N\t\\N",
        "109\teng\tOwned by a Turkish native.\tali\t\\N\t\\N",
        "110\teng\tTagged English.\tjohn\t\\N\t\\N",
    ],
    "per_language/eng/eng_sentences_base.tsv.bz2": [
        "101\t0", "102\t0", "103\t0", "104\t0", "105\t0", "106\t0", "107\t\\N", "108\t0", "109\t0", "110\t0",
    ],
    "per_language/eng/eng_sentences_CC0.tsv.bz2": ['103\teng\tThis is very "nice".\t\\N'],
    "per_language/eng/eng_sentences_with_audio.tsv.bz2": [
        "101\t9001\tjohn\tCC BY 4.0\t\\N",
        "103\t9002\tamy\tCC BY-NC-ND 3.0\t\\N",
        "101\t9003\t\\N\t\\N\t\\N",
        "102\t9004\tkim\t\t\\N",
        "106\t9005\tlee\tCC0 1.0\thttps://example.org/lee",
        "104\t9006\t\tCC0 1.0\t\\N",
    ],
    # Duplicates and dangling ids, as in the real (unfiltered) links export.
    "per_language/tur/tur-eng_links.tsv.bz2": [
        "1\t101", "1\t101", "2\t102", "3\t103", "4\t104", "5\t105", "6\t106", "1\t107", "3\t108", "9\t101", "1\t999",
        "1\t109", "1\t110", "7\t101",
    ],
}


def body(path: str, lines: list[str]) -> bytes:
    raw = "".join(line + "\n" for line in lines).encode("utf-8")
    return bz2.compress(raw) if path.endswith(".bz2") else raw


@dataclass
class FakeTransport:
    files: dict[str, bytes]
    dates: dict[str, datetime] = field(default_factory=lambda: {})
    etags_on_download: dict[str, str] = field(default_factory=lambda: {})
    downloads: list[str] = field(default_factory=lambda: [])

    def head(self, url: str) -> exports.Head:
        path = url.removeprefix(exports.BASE_URL)
        if path not in self.files:
            return exports.Head(status=404, last_modified=None, etag=None, length=None)
        return exports.Head(
            status=200,
            last_modified=self.dates.get(path, SAT),
            etag=f'"{path}"',
            length=len(self.files[path]),
        )

    def download(self, url: str, dest: Path) -> str | None:
        path = url.removeprefix(exports.BASE_URL)
        self.downloads.append(path)
        dest.write_bytes(self.files[path])
        return self.etags_on_download.get(path, f'"{path}"')


@pytest.fixture
def transport() -> FakeTransport:
    files = {path: body(path, lines) for path, lines in TABLES.items()}
    stagger = {path: SAT + timedelta(minutes=i) for i, path in enumerate(sorted(files))}
    return FakeTransport(files=files, dates=stagger)


@pytest.fixture
def export(tmp_path: Path, transport: FakeTransport) -> Path:
    return exports.fetch(["tur"], tmp_path, transport, now=SAT)
