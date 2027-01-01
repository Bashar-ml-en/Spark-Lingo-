"""Write one course as a read-only SQLite file (docs/SPEC.md sections 4, 7 and 11).

The file holds only what the course uses: its sentences with both authors and
licences, their words, the units and the reading shelves. Sentence text is stored exactly as
Tatoeba exported it; a word is a position in that text, never a copy of it.
A reading shelf has sentences of its own: none of them is in a unit.

- An item's id is its Tatoeba sentence id, so a learner's answers stay valid
  when the course is built again.
- Positions count UTF-16 units, the way Dart indexes a string.
- The file uses journal_mode DELETE, because a browser cannot open a WAL file.
"""

from __future__ import annotations

import sqlite3
from collections.abc import Iterable, Mapping, Sequence
from dataclasses import dataclass
from pathlib import Path

from .affixes import level
from .filters import Pair
from .lemmas import Token, lemma_id
from .order import Ranking, counted, key
from .units import Candidate, Unit

SCHEMA_VERSION = 2
ACCEPTED_LICENCES = ("CC BY 2.0 FR", "CC0 1.0")

_SCHEMA = """
CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT NOT NULL) WITHOUT ROWID;
CREATE TABLE item (
  id INTEGER PRIMARY KEY,
  text TEXT NOT NULL, author TEXT NOT NULL, licence TEXT NOT NULL,
  translation_id INTEGER NOT NULL, translation TEXT NOT NULL,
  translation_author TEXT NOT NULL, translation_licence TEXT NOT NULL,
  retired INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE word (id TEXT PRIMARY KEY, lemma TEXT NOT NULL, upos TEXT NOT NULL, rank INTEGER NOT NULL) WITHOUT ROWID;
CREATE TABLE token (
  item_id INTEGER NOT NULL REFERENCES item(id), n INTEGER NOT NULL,
  start INTEGER NOT NULL, length INTEGER NOT NULL,
  word_id TEXT REFERENCES word(id), affixes TEXT NOT NULL,
  PRIMARY KEY (item_id, n)
) WITHOUT ROWID;
CREATE TABLE unit (id TEXT PRIMARY KEY, n INTEGER NOT NULL UNIQUE, level TEXT NOT NULL, goal TEXT NOT NULL) WITHOUT ROWID;
CREATE TABLE statement (unit_id TEXT NOT NULL REFERENCES unit(id), n INTEGER NOT NULL, text TEXT NOT NULL, PRIMARY KEY (unit_id, n)) WITHOUT ROWID;
CREATE TABLE unit_item (
  unit_id TEXT NOT NULL REFERENCES unit(id), role TEXT NOT NULL CHECK (role IN ('teach', 'task')), n INTEGER NOT NULL,
  item_id INTEGER NOT NULL UNIQUE REFERENCES item(id),
  PRIMARY KEY (unit_id, role, n)
) WITHOUT ROWID;
CREATE TABLE shelf (id TEXT PRIMARY KEY, n INTEGER NOT NULL UNIQUE, title TEXT NOT NULL) WITHOUT ROWID;
CREATE TABLE shelf_item (
  shelf_id TEXT NOT NULL REFERENCES shelf(id), n INTEGER NOT NULL,
  item_id INTEGER NOT NULL UNIQUE REFERENCES item(id),
  PRIMARY KEY (shelf_id, n)
) WITHOUT ROWID;
CREATE TABLE alias (old_id INTEGER PRIMARY KEY, item_id INTEGER NOT NULL REFERENCES item(id));
"""


@dataclass(frozen=True)
class Shelf:
    id: str
    title: str  # in the learner's language
    items: tuple[int, ...]  # Tatoeba ids, in reading order


class Misaligned(Exception):
    """The analysed words do not line up with the sentence text."""


def _utf16(text: str) -> int:
    return len(text.encode("utf-16-le")) // 2


def positions(text: str, tokens: Sequence[Token]) -> list[tuple[int, int]]:
    """Each token's (start, length) in `text`, in UTF-16 units, in order."""
    out: list[tuple[int, int]] = []
    at = 0
    for t in tokens:
        start = text.find(t.surface, at)
        if start < 0 or any(ch.isalnum() for ch in text[at:start]):
            raise Misaligned(f"{t.surface!r} in {text!r}")
        out.append((_utf16(text[:start]), _utf16(t.surface)))
        at = start + len(t.surface)
    if any(ch.isalnum() for ch in text[at:]):
        raise Misaligned(f"words left over in {text!r}")
    return out


def one_translation(pairs: Iterable[Pair], english_is_target: bool = False) -> dict[int, Pair]:
    """One direct translation per sentence: the one with the lowest Tatoeba id, so
    every build makes the same choice."""
    best: dict[int, Pair] = {}
    for p in pairs:
        item, other = (p.english, p.target) if english_is_target else (p.target, p.english)
        held = best.get(item.id)
        if held is None or other.id < (held.target if english_is_target else held.english).id:
            best[item.id] = p
    return best


def write(
    path: Path,
    lang: str,
    units: Sequence[Unit],
    candidates: Mapping[int, Candidate],
    pairs: Mapping[int, Pair],
    ranking: Ranking,
    meta: Mapping[str, str],
    english_is_target: bool = False,
    shelves: Sequence[Shelf] = (),
) -> dict[str, int]:
    """Writes the units that have sentences, and the shelves; returns the row counts and the file size."""
    items: list[tuple[object, ...]] = []
    words: dict[str, tuple[object, ...]] = {}
    tokens: list[tuple[object, ...]] = []
    unit_rows: list[tuple[object, ...]] = []
    statements: list[tuple[object, ...]] = []
    unit_items: list[tuple[object, ...]] = []

    def add(sid: int) -> None:
        p, c = pairs[sid], candidates[sid]
        a, b = (p.english, p.target) if english_is_target else (p.target, p.english)
        a_licence, b_licence = (p.english_licence, p.target_licence) if english_is_target else (p.target_licence, p.english_licence)
        if not a.owner or not b.owner or a_licence not in ACCEPTED_LICENCES or b_licence not in ACCEPTED_LICENCES:
            raise ValueError(f"sentence {sid} lacks an author or an accepted licence")
        items.append((a.id, a.text, a.owner, a_licence, b.id, b.text, b.owner, b_licence, 0))
        for i, ((start, length), t, w) in enumerate(zip(positions(a.text, c.tokens), c.tokens, c.words, strict=True)):
            wid = None
            if counted(w):
                wid = lemma_id(lang, w.lemma, w.upos)
                words[wid] = (wid, w.lemma, w.upos, ranking.rank[key(w)])
            tokens.append((sid, i, start, length, wid, " ".join(tag for _, tag in t.affixes if level(tag) == "A1")))

    for u in units:
        if not u.taught:
            continue
        unit_rows.append((u.goal.id, len(unit_rows) + 1, u.goal.level, u.goal.goal))
        statements += [(u.goal.id, n, s) for n, s in enumerate(u.goal.statements)]
        for role, ids in (("teach", u.taught), ("task", u.tasks)):
            for n, sid in enumerate(ids):
                unit_items.append((u.goal.id, role, n, sid))
                add(sid)
    for s in shelves:
        for sid in s.items:
            add(sid)
    tmp = path.with_suffix(path.suffix + ".part")
    tmp.unlink(missing_ok=True)
    db = sqlite3.connect(tmp)
    try:
        db.execute("PRAGMA journal_mode = DELETE")
        db.execute("PRAGMA foreign_keys = ON")
        db.execute(f"PRAGMA user_version = {SCHEMA_VERSION}")
        db.executescript(_SCHEMA)

        def insert(table: str, rows: Iterable[tuple[object, ...]], width: int) -> None:
            db.executemany(f"INSERT INTO {table} VALUES ({', '.join('?' * width)})", rows)

        insert("meta", sorted(meta.items()), 2)
        insert("item", sorted(items, key=lambda r: str(r[0])), 9)
        insert("word", (words[k] for k in sorted(words)), 4)
        insert("token", tokens, 6)
        insert("unit", unit_rows, 4)
        insert("statement", statements, 3)
        insert("unit_item", unit_items, 4)
        insert("shelf", ((s.id, n, s.title) for n, s in enumerate(shelves, 1)), 3)
        insert("shelf_item", ((s.id, n, sid) for s in shelves for n, sid in enumerate(s.items)), 3)
        db.commit()
        db.execute("VACUUM")
        if db.execute("PRAGMA integrity_check").fetchone() != ("ok",):
            raise sqlite3.DatabaseError("integrity check failed")
    finally:
        db.close()
    tmp.replace(path)
    return {"units": len(unit_rows), "shelves": len(shelves), "items": len(items), "words": len(words), "tokens": len(tokens), "bytes": path.stat().st_size}
