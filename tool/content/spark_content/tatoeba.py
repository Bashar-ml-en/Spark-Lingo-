"""Readers for the Tatoeba export files (tab-separated, no header row, no quoting).

Columns come from Tatoeba's export SQL (docs/database/scripts/weekly_exports.sql).
Text is returned exactly as exported: only the line break is removed.
"""

from __future__ import annotations

import bz2
from collections.abc import Iterator
from dataclasses import dataclass
from pathlib import Path

NULL = "\\N"


def rows(path: Path) -> Iterator[list[str]]:
    """Yields each row's fields. Plain .csv/.tsv or .bz2; never extracted to disk."""
    opener = bz2.open if path.suffix == ".bz2" else open
    # newline="\n": rows end only at a line feed, so a carriage return inside a
    # sentence stays part of its text instead of splitting the row.
    with opener(path, "rt", encoding="utf-8", newline="\n") as f:
        for line in f:
            if line.endswith("\n"):
                line = line[:-1]
            if line:
                yield line.split("\t")


def null(value: str) -> str | None:
    return None if value == NULL else value


@dataclass(frozen=True)
class Sentence:
    id: int
    lang: str
    text: str
    owner: str | None  # the current owner; None for an orphan


def sentences(path: Path, wanted: set[int] | None = None) -> dict[int, Sentence]:
    """sentences_detailed: id, lang, text, username, created, modified."""
    out: dict[int, Sentence] = {}
    for r in rows(path):
        sid = int(r[0])
        if wanted is None or sid in wanted:
            out[sid] = Sentence(id=sid, lang=r[1], text=r[2], owner=null(r[3]))
    return out


def links(path: Path) -> Iterator[tuple[int, int]]:
    """<lang>-eng_links: sentence_id, translation_id. Every row is a direct link."""
    for r in rows(path):
        yield int(r[0]), int(r[1])


def native_speakers(path: Path) -> set[tuple[str, str]]:
    """user_languages: language_code, level, username, details -> {(lang, user)} at level 5."""
    return {(r[0], r[2]) for r in rows(path) if len(r) >= 3 and r[1] == "5" and r[0] and r[2] != NULL}


def negative_reviews(path: Path) -> set[int]:
    """users_sentences: username, sentence_id, correctness, ... -> ids reviewed "not OK" (-1)."""
    return {int(r[1]) for r in rows(path) if len(r) >= 3 and r[2] == "-1"}


def tagged(path: Path, blocked: set[str], wanted: set[int] | None = None) -> set[int]:
    """tags: sentence_id, tag_name -> ids carrying any blocked tag (exact tag names)."""
    out: set[int] = set()
    for r in rows(path):
        if len(r) >= 2 and r[1] in blocked:
            sid = int(r[0])
            if wanted is None or sid in wanted:
                out.add(sid)
    return out


def unknown_origin(path: Path, wanted: set[int] | None = None) -> set[int]:
    """sentences_base: id, based_on_id -> ids whose origin is unknown (\\N)."""
    return {int(r[0]) for r in rows(path) if r[1] == NULL and (wanted is None or int(r[0]) in wanted)}


def cc0(path: Path | None) -> set[int]:
    """sentences_CC0: id, lang, text, modified. Every other exported sentence is CC BY 2.0 FR."""
    return set() if path is None else {int(r[0]) for r in rows(path)}


@dataclass(frozen=True)
class Clip:
    sentence_id: int
    audio_id: int
    recorder: str | None
    licence: str | None
    attribution_url: str | None


def clips(path: Path) -> Iterator[Clip]:
    """sentences_with_audio: sentence_id, audio_id, username, audio_license, audio_attribution_url."""
    for r in rows(path):
        r = r + [""] * (5 - len(r))
        yield Clip(
            sentence_id=int(r[0]),
            audio_id=int(r[1]),
            recorder=null(r[2]) or None,
            licence=null(r[3]) or None,
            attribution_url=null(r[4]) or None,
        )
