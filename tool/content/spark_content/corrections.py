"""Corrections to the word behind a token and to the meanings shown for it.

The analyser reads some words as another word (*adım*, my name, as "step"), and the
dictionary lists senses that do not fit a beginner. A person corrects both in
goals/<course>.words.toml. Sentences are never touched, and a meaning is only chosen:
its text must stand in the dictionary, word for word.
"""

from __future__ import annotations

import tomllib
from collections.abc import Iterable, Mapping
from dataclasses import dataclass, replace
from pathlib import Path
from typing import Any, cast

from . import glosses
from .fold import fold
from .lemmas import Token
from .order import Word, key
from .units import Candidate


class CorrectionUnclear(ValueError):
    """A correction that names no real token or no real dictionary text."""


@dataclass(frozen=True)
class WordFix:
    surface: str  # folded
    was: tuple[str, str]  # lemma, part of speech
    now: Word
    affixes: tuple[tuple[str, str], ...]
    sentences: frozenset[int]  # empty: everywhere


@dataclass(frozen=True)
class Corrections:
    lang: str
    words: Mapping[tuple[str, tuple[str, str]], tuple[WordFix, ...]]
    meanings: Mapping[tuple[str, str], tuple[str, ...]]

    def apply(self, c: Candidate) -> Candidate:
        """The same sentence with its wrongly read words put right."""
        tokens, words = list(c.tokens), list(c.words)
        for i, (t, w) in enumerate(zip(c.tokens, c.words, strict=True)):
            for fix in self.words.get((fold(t.surface, self.lang), key(w)), ()):
                if not fix.sentences or c.sentence_id in fix.sentences:
                    tokens[i] = Token(t.surface, fix.now.lemma, fix.now.upos, t.morphemes, fix.affixes, fix.now.lemma)
                    words[i] = fix.now
                    break
        return replace(c, tokens=tuple(tokens), words=tuple(words)) if tokens != list(c.tokens) else c

    def ranks(self, rank: Mapping[tuple[str, str], int]) -> dict[tuple[str, str], int]:
        """Ranks that also know the corrected words: one new to the list takes the place of the word it was read as."""
        out = dict(rank)
        for fixes in self.words.values():
            for f in fixes:
                if f.was in rank:
                    out.setdefault(key(f.now), rank[f.was])
        return out

    def unused(self, candidates: Iterable[Candidate]) -> list[str]:
        """Corrections that touch none of these sentences, so the file does not fill with old ones."""
        seen: set[tuple[str, tuple[str, str], int]] = set()
        for c in candidates:
            for t, w in zip(c.tokens, c.words, strict=True):
                seen |= {(fold(t.surface, self.lang), key(w), sid) for sid in (0, c.sentence_id)}
        return sorted(
            f"{f.surface} ({f.was[0]}{'' if not sid else f', {sid}'})"
            for fixes in self.words.values()
            for f in fixes
            for sid in (f.sentences or {0})
            if (f.surface, f.was, sid) not in seen
        )


def none(lang: str) -> Corrections:
    return Corrections(lang, {}, {})


def read(path: Path, dictionary: glosses.Dictionary) -> Corrections:
    data = tomllib.loads(path.read_text(encoding="utf-8"))
    lang = dictionary.lang
    words: dict[tuple[str, tuple[str, str]], tuple[WordFix, ...]] = {}
    for w in cast(list[dict[str, Any]], data.get("word", [])):
        try:
            was, now = tuple(w["was"]), tuple(w["now"])
            fix = WordFix(fold(w["surface"], lang), (was[0], was[1]), Word(now[0], now[1]), tuple(("", a) for a in w.get("affixes", [])), frozenset(w.get("sentences", [])))
        except (KeyError, IndexError) as e:
            raise CorrectionUnclear(f"{w}: needs surface, was and now") from e
        words[fix.surface, fix.was] = (*words.get((fix.surface, fix.was), ()), fix)
    meanings: dict[tuple[str, str], tuple[str, ...]] = {}
    for m in cast(list[dict[str, Any]], data.get("meaning", [])):
        lemma, upos = m["word"]
        entry = str(m.get("entry", lemma))
        listed = dictionary.listed.get(fold(entry, lang), [])
        keep = tuple(m["keep"])
        if not 1 <= len(keep) <= glosses.MAX_GLOSSES:
            raise CorrectionUnclear(f"{lemma}: keep 1 to {glosses.MAX_GLOSSES} meanings")
        if missing := [k for k in keep if k not in listed]:
            raise CorrectionUnclear(f'{lemma}: the dictionary does not say "{missing[0]}" under {entry}')
        meanings[lemma, upos] = keep
    return Corrections(lang, words, meanings)
