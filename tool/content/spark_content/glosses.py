"""Word glosses from Wiktionary, read from Kaikki's extracts (docs/SPEC.md section 11).

Glosses are copied, never written: the app shows up to three senses, in the
dictionary's own order unless a person chose among them (`corrections`). They ship in their own CC BY-SA file, apart from the
course file. A word without a usable entry is listed as missing, not guessed.

- `read` streams an extract (plain or gzip) and refuses a cut-off file.
- `Dictionary.look_up` tries the word with its part of speech, then another
  part of speech, then the headword a form points to.
- `settle` decides which word a token counts as (owner, 2026-12-20): a derived
  word with its own entry counts as itself, otherwise its root counts.
"""

from __future__ import annotations

import gzip
import json
import sqlite3
from collections import Counter
from collections.abc import Iterable, Iterator, Mapping
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, cast

from .fold import fold
from .lemmas import LEXICAL_DERIVATIONS, ZEYREK_UPOS, Token, lemma_id
from .order import Word, counted, key

SCHEMA_VERSION = 1
MAX_GLOSSES = 3
LICENCE = "CC BY-SA 4.0"
LICENCE_URL = "https://creativecommons.org/licenses/by-sa/4.0/"

# Senses with these labels are left out (first match is the reason counted).
DROPPED_TAGS = ("obsolete", "archaic", "rare", "dialectal", "misspelling", "vulgar", "offensive", "slur")

# Kaikki's part-of-speech names, mapped to UPOS.
KAIKKI_UPOS = {
    "noun": "NOUN",
    "verb": "VERB",
    "adj": "ADJ",
    "adv": "ADV",
    "pron": "PRON",
    "num": "NUM",
    "conj": "CCONJ",
    "det": "DET",
    "article": "DET",
    "postp": "ADP",
    "prep": "ADP",
    "particle": "PART",
    "intj": "INTJ",
}


class DamagedDictionary(Exception):
    """A line that is not valid JSON, or a file without its last line end."""


@dataclass(frozen=True)
class Found:
    glosses: tuple[str, ...]
    how: str  # exact, other_pos, form_of or missing


MISSING = Found((), "missing")


@dataclass
class Dictionary:
    lang: str
    # folded word -> UPOS -> glosses, in file order
    senses: dict[str, dict[str, list[str]]] = field(default_factory=dict[str, dict[str, list[str]]])
    forms: dict[str, list[str]] = field(default_factory=dict[str, list[str]])  # folded form -> headwords
    listed: dict[str, list[str]] = field(default_factory=dict[str, list[str]])  # folded word -> every text, for corrections to choose from
    drops: Counter[str] = field(default_factory=Counter[str])
    entries: int = 0

    def has(self, word: str, upos: str) -> bool:
        return upos in self.senses.get(fold(word, self.lang), {})

    def parts(self, word: str) -> list[str]:
        return list(self.senses.get(fold(word, self.lang), {}))

    def look_up(self, word: Word) -> Found:
        found = self._direct(word)
        if found is not None:
            return found
        for head in self.forms.get(fold(word.lemma, self.lang), []):
            found = self._direct(Word(head, word.upos))
            if found is not None:
                return Found(found.glosses, "form_of")
        return MISSING

    def _direct(self, word: Word) -> Found | None:
        by_pos = self.senses.get(fold(word.lemma, self.lang))
        if not by_pos:
            return None
        if word.upos in by_pos:
            return Found(_first(by_pos[word.upos]), "exact")
        if word.upos == "WORD":  # English has no tagger, so every part of speech may be meant
            return Found(_first([g for texts in by_pos.values() for g in texts]), "exact")
        # One part of speech only, the first listed: mixing them gave the pronoun
        # "o" the meaning "letter of the alphabet".
        return Found(_first(next(iter(by_pos.values()))), "other_pos")


def _first(texts: list[str]) -> tuple[str, ...]:
    return tuple(dict.fromkeys(texts))[:MAX_GLOSSES]


def _lines(path: Path) -> Iterator[str]:
    with gzip.open(path, "rt", encoding="utf-8") if path.suffix == ".gz" else path.open(encoding="utf-8") as f:
        yield from f


def read(path: Path, lang: str) -> Dictionary:
    """One language's entries from a Kaikki extract; lang is its two-letter code."""
    d = Dictionary(lang)
    try:
        for number, line in enumerate(_lines(path), 1):
            if not line.endswith("\n"):
                raise DamagedDictionary(f"{path.name}: line {number} is cut off")
            try:
                entry = cast(dict[str, Any], json.loads(line))
            except ValueError as e:
                raise DamagedDictionary(f"{path.name}: line {number} is not valid JSON") from e
            _add(d, entry)
    except EOFError as e:  # gzip's own end marker is missing
        raise DamagedDictionary(f"{path.name}: the gzip file is cut off") from e
    return d


def _add(d: Dictionary, entry: dict[str, Any]) -> None:
    if entry.get("lang_code") != d.lang:
        d.drops["other_language"] += 1
        return
    for sense in cast(list[dict[str, Any]], entry.get("senses", [])):
        d.listed.setdefault(fold(str(entry["word"]), d.lang), []).extend(cast(list[str], sense.get("glosses", []))[-1:])
    upos = KAIKKI_UPOS.get(str(entry.get("pos")))
    if upos is None:
        d.drops[f"pos:{entry.get('pos')}"] += 1
        return
    d.entries += 1
    word = fold(str(entry["word"]), d.lang)
    for sense in cast(list[dict[str, Any]], entry.get("senses", [])):
        pointers = [str(p["word"]) for k in ("form_of", "alt_of") for p in cast(list[dict[str, Any]], sense.get(k, []))]
        if pointers:
            heads = d.forms.setdefault(word, [])
            heads.extend(p for p in pointers if p not in heads)
            d.drops["pointer"] += 1
            continue
        tags = set(cast(list[str], sense.get("tags", [])))
        reason = next((t for t in DROPPED_TAGS if t in tags), None)
        if reason is not None:
            d.drops[reason] += 1
            continue
        texts = cast(list[str], sense.get("glosses", []))
        if not texts or not texts[-1].strip():
            d.drops["no_gloss"] += 1
            continue
        d.senses.setdefault(word, {}).setdefault(upos, []).append(texts[-1])


def _derived_upos(morphemes: tuple[str, ...]) -> str | None:
    """The part of speech a word-forming suffix leads to: Noun+With+Adj -> ADJ."""
    last: str | None = None
    for i, tag in enumerate(morphemes[:-1]):
        if tag in LEXICAL_DERIVATIONS:
            target = ZEYREK_UPOS.get(morphemes[i + 1])
            last = target if target is not None else last
    return last


def settle(token: Token, dictionary: Dictionary) -> Word:
    """The word a token counts as: itself when derived and listed, else its root."""
    if not token.headword or token.headword == token.lemma or token.upos in ("PROPN", "X"):
        return token.word
    # -lIk and -cIk end in ğ before a vowel (mutluluğu); the dictionary form ends in k.
    head = token.headword[:-1] + "k" if token.headword.endswith("ğ") else token.headword
    parts = dictionary.parts(head)
    if not parts:
        return token.word
    wanted = _derived_upos(token.morphemes)
    return Word(head, wanted if wanted is not None and wanted in parts else parts[0])


def count_words(rows: Iterable[dict[str, object]], dictionary: Dictionary) -> tuple[Counter[Word], Counter[tuple[str, str]]]:
    """How often each settled word occurs (names, numbers and punctuation left out),
    and which derived words were kept as their own: (headword, root)."""
    words: Counter[Word] = Counter()
    derived: Counter[tuple[str, str]] = Counter()
    # The same analysis recurs millions of times, so each is settled once.
    tally: Counter[tuple[str, str, str, tuple[str, ...]]] = Counter()
    for row in rows:
        for raw in cast(list[list[Any]], row["tokens"]):
            tally[(raw[1], raw[2], raw[5], tuple(raw[3]) if raw[5] != raw[1] else ())] += 1
    for (lemma, upos, head, morphemes), n in tally.items():
        word = settle(Token(lemma, lemma, upos, morphemes, (), head), dictionary)
        if counted(word):
            words[word] += n
            if word.lemma != lemma:
                derived[(word.lemma, lemma)] += n
    return words, derived


@dataclass(frozen=True)
class Source:
    name: str
    url: str
    dump_date: str
    sha256: str


def write_db(
    path: Path,
    lang: str,
    gloss_lang: str,
    words: Mapping[Word, int],
    dictionary: Dictionary,
    source: Source,
    chosen: Mapping[tuple[str, str], tuple[str, ...]] | None = None,
) -> dict[str, object]:
    """Writes the gloss file for `words` (word -> how often it occurs) and reports coverage.
    `chosen` holds the meanings a person picked from the dictionary (see `corrections`)."""
    picked = chosen or {}
    found = {w: Found(picked[key(w)], "chosen") if key(w) in picked else dictionary.look_up(w) for w in words}
    rows = sorted((lemma_id(lang, w.lemma, w.upos), w.lemma, w.upos, f.glosses) for w, f in found.items() if f.glosses)
    tmp = path.with_suffix(path.suffix + ".part")
    tmp.unlink(missing_ok=True)
    db = sqlite3.connect(tmp)
    try:
        db.execute("PRAGMA journal_mode = DELETE")
        db.execute(f"PRAGMA user_version = {SCHEMA_VERSION}")
        db.execute("CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT NOT NULL) WITHOUT ROWID")
        db.execute("CREATE TABLE word (id TEXT PRIMARY KEY, lemma TEXT NOT NULL, upos TEXT NOT NULL) WITHOUT ROWID")
        db.execute("CREATE TABLE gloss (word_id TEXT NOT NULL REFERENCES word(id), n INTEGER NOT NULL, text TEXT NOT NULL, PRIMARY KEY (word_id, n)) WITHOUT ROWID")
        meta = {
            "lang": lang,
            "gloss_lang": gloss_lang,
            "source": source.name,
            "source_url": source.url,
            "dump_date": source.dump_date,
            "source_sha256": source.sha256,
            "licence": LICENCE,
            "licence_url": LICENCE_URL,
            "changes": f"Selected: at most {MAX_GLOSSES} senses per word; senses marked {', '.join(DROPPED_TAGS)} left out."
            + (f" For {len(picked.keys() & {key(w) for w in words})} words a person chose the senses and their order." if picked else "")
            + " Wording unchanged.",
        }
        db.executemany("INSERT INTO meta VALUES (?, ?)", sorted(meta.items()))
        db.executemany("INSERT INTO word VALUES (?, ?, ?)", [r[:3] for r in rows])
        db.executemany("INSERT INTO gloss VALUES (?, ?, ?)", [(r[0], n, text) for r in rows for n, text in enumerate(r[3])])
        db.commit()
        db.execute("VACUUM")
    finally:
        db.close()
    tmp.replace(path)
    tokens = sum(words.values())
    missing = sorted(((w.lemma, w.upos, n) for w, n in words.items() if not found[w].glosses), key=lambda m: (-m[2], m[0], m[1]))
    return {
        "words": len(words),
        "words_with_gloss": len(rows),
        "tokens": tokens,
        "tokens_with_gloss": tokens - sum(m[2] for m in missing),
        "how": dict(sorted(Counter(f.how for f in found.values()).items())),
        "missing": [list(m) for m in missing],
        "dictionary_entries": dictionary.entries,
        "dictionary_drops": dict(dictionary.drops.most_common()),
    }
