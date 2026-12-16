"""Lemmas for a sentence (owner, 2026-12-16: zeyrek for Turkish, simplemma for English).

Analysis only: the sentence text is never changed. Each surface token keeps the
exact characters the Tatoeba author wrote; the lemma, part of speech and
morpheme tags are labels attached to it.

- Turkish: zeyrek (Zemberek's dictionaries and disambiguation model, Apache-2.0),
  with simplemma as a second opinion; disagreements go to a review list.
- English: simplemma (MIT; its English data is not among the non-commercial
  sets). It gives no part of speech, so English words get a coarse tag: PROPN
  for capitalised words that are not sentence-initial (and not "I"), NUM for
  digits, PUNCT for tokens without letters, otherwise WORD.

Every analyser and version is named in ANALYSERS and written into each report.
"""

from __future__ import annotations

import hashlib
from collections.abc import Callable, Iterable
from dataclasses import dataclass, field
from importlib import metadata
from typing import Protocol

from .order import Word


@dataclass(frozen=True)
class Token:
    surface: str  # exactly as written in the sentence
    lemma: str
    upos: str  # Universal Dependencies UPOS, or WORD for English (no tagger)
    morphemes: tuple[str, ...] = ()  # zeyrek tags for Turkish, e.g. ("Noun", "A3pl", "P1pl", "Loc")
    # Turkish: the suffixes actually written in the word, as (surface, tag), root excluded:
    # Evlerimizde -> (("ler", "A3pl"), ("imiz", "P1pl"), ("de", "Loc")). Tags with no letters
    # in the word (A3sg, Pnon, Zero) are not affixes.
    affixes: tuple[tuple[str, str], ...] = ()
    # Turkish: the word's own headword when it is built from its root by word-forming
    # suffixes (oyuncu from oyun, iyileşmek from iyi), else the lemma. Which one a
    # course uses is decided against the Wiktionary headwords (glosses step).
    headword: str = ""

    @property
    def word(self) -> Word:
        return Word(self.lemma, self.upos)


@dataclass(frozen=True)
class Analysis:
    tokens: tuple[Token, ...]
    # Tokens where the second opinion's lemma differs: (surface, primary lemma, second lemma).
    disagreements: tuple[tuple[str, str, str], ...] = field(default=())


class Analyser(Protocol):
    name: str

    def analyse(self, text: str) -> Analysis: ...


def lemma_id(lang: str, lemma: str, upos: str) -> str:
    """Deterministic id, so a learner's known words survive rebuilds."""
    return hashlib.sha256(f"{lang}\t{lemma}\t{upos}".encode()).hexdigest()[:16]


def versions() -> dict[str, str]:
    out: dict[str, str] = {}
    for name in ("zeyrek", "zeyrek-rs", "simplemma"):
        try:
            out[name] = metadata.version(name)
        except metadata.PackageNotFoundError:
            out[name] = "not installed"
    return out


# zeyrek's primary parts of speech, mapped to UPOS.
ZEYREK_UPOS = {
    "Noun": "NOUN",
    "Verb": "VERB",
    "Adj": "ADJ",
    "Adv": "ADV",
    "Pron": "PRON",
    "Num": "NUM",
    "Punc": "PUNCT",
    "Conj": "CCONJ",
    "Det": "DET",
    "Postp": "ADP",
    "Ques": "PART",
    "Interj": "INTJ",
    "Dup": "X",
    "Unk": "X",
}


def _secondary(formatted: str) -> str | None:
    """The secondary part of speech in zeyrek's '[lemma:Noun,Prop] ...' format."""
    head = formatted.split("]", 1)[0]
    return head.split(",", 1)[1] if head.startswith("[") and "," in head else None


def segments(formatted: str) -> tuple[tuple[str, str], ...]:
    """The written suffixes of a zeyrek analysis, in order, root excluded.

    zeyrek's format: '[olmak:Verb] ol:Verb|duğ:PastPart→Noun+A3sg+unuz:P2pl+u:Acc'.
    Items are joined by '+' or '|'; '→POS' marks the part of speech a derivation
    leads to; an item without 'surface:' has no letters in the word.
    """
    if "] " not in formatted:
        return ()
    body = formatted.split("] ", 1)[1]
    items = [i.split("→", 1)[0] for chunk in body.split("|") for i in chunk.split("+")]
    out: list[tuple[str, str]] = []
    for item in items[1:]:
        if ":" in item:
            surface, tag = item.rsplit(":", 1)
            if surface:
                out.append((surface, tag))
    return tuple(out)


# Word-forming (derivational) suffix tags; participles, infinitives and converbs are
# left out because they are grammar on the same word (olduğunu is still olmak).
LEXICAL_DERIVATIONS = frozenset(
    {"Agt", "Ness", "With", "Without", "Become", "Acquire", "Dim", "JustLike", "Related", "FitFor", "Ly", "Caus", "Pass", "Recip", "Reflex"}
)


def _infinitive(stem: str) -> str:
    for ch in reversed(stem.casefold()):
        if ch in "aıou":
            return stem + "mak"
        if ch in "eiöü":
            return stem + "mek"
    return stem + "mak"


def headword(formatted: str, lemma: str) -> str:
    """The derived word's own dictionary form, from zeyrek's analysis.

    '[oyun:Noun] oyun:Noun+A3sg|cu:Agt→Noun+A3sg' -> 'oyuncu';
    '[iyi:Adj] iyi:Adj|leş:Become→Verb|mek:Inf1→Noun+A3sg' -> 'iyileşmek'.
    Without a word-forming suffix it is the lemma itself.
    """
    if "] " not in formatted:
        return lemma
    head, body = formatted.split("] ", 1)
    root_pos = head.split(":", 1)[1].split(",", 1)[0] if ":" in head else ""
    groups = body.split("|")
    root_items = groups[0].split("+")
    root_surface = root_items[0].split(":", 1)[0]
    if any(":" in item and item.split(":", 1)[0] for item in root_items[1:]):
        return lemma  # inflected before any derivation (evdeki): no headword of its own
    stem = root_surface if root_pos == "Verb" else lemma
    derived = False
    pos = root_pos
    for group in groups[1:]:
        first = group.split("+", 1)[0]
        tag_part, _, target = first.partition("→")
        surface, _, tag = tag_part.rpartition(":")
        if tag not in LEXICAL_DERIVATIONS:
            break
        stem += surface
        derived = True
        pos = target or pos
    if not derived:
        return lemma
    return _infinitive(stem) if pos == "Verb" else stem


# Abbreviations whose full stop does not end a sentence (Mr. Jones, Dr. Öz, vb.).
ABBREVIATIONS = frozenset({"mr", "mrs", "ms", "dr", "st", "prof", "jr", "sr", "vs", "etc", "av", "vb", "v", "b", "sn", "yrd", "doç"})
_OPEN_QUOTES = frozenset({'"', "\u201c", "\u00ab", "'", "\u2018"})


def _ends_sentence(token: str) -> bool:
    """A punctuation token that ends a sentence (one Tatoeba row may hold several).
    Numbers such as 3.50 never do."""
    return not _has_letter(token) and not any(ch.isdigit() for ch in token) and any(ch in ".?!\u2026" for ch in token)


def sentence_starts(tokens: list[str]) -> list[bool]:
    """For each token: is it the first word of a sentence? Quotes and other
    punctuation in between keep the wait for the first word; a full stop after
    an abbreviation (Mr.) does not end the sentence; an opening quote after a
    colon or comma starts quoted speech."""
    out: list[bool] = []
    waiting = True
    prev = ""
    for t in tokens:
        if _has_letter(t):
            out.append(waiting)
            waiting = False
        else:
            out.append(False)
            if _ends_sentence(t) and not (t.startswith(".") and prev.casefold() in ABBREVIATIONS):
                waiting = True
            elif t in _OPEN_QUOTES and prev in (":", ","):
                waiting = True
        prev = t
    return out


def _has_letter(text: str) -> bool:
    return any(ch.isalpha() for ch in text)


def _before_apostrophe(text: str) -> str:
    for mark in ("'", "\u2019"):
        if mark in text[1:]:
            return text[: text.index(mark, 1)]
    return text


def _capitalised(text: str) -> bool:
    return bool(text) and text[0].isupper()


def _strip_infinitive(lemma: str) -> str:
    for ending in ("mak", "mek"):
        if lemma.endswith(ending) and len(lemma) > len(ending):
            return lemma[: -len(ending)]
    return lemma


class Turkish:
    name = "zeyrek"

    def __init__(self, second: Callable[[str], str] | None = None) -> None:
        import zeyrek  # type: ignore[import-untyped]
        import simplemma

        self._analyser = zeyrek.MorphAnalyzer()
        self._second: Callable[[str], str] = second or (lambda w: simplemma.lemmatize(w, "tr"))

    def analyse(self, text: str) -> Analysis:
        parses = self._analyser.disambiguate(text)  # type: ignore[no-untyped-call]
        tokens: list[Token] = []
        disagreements: list[tuple[str, str, str]] = []
        words: list[str] = [p.word for p in parses]  # type: ignore[union-attr]
        for p, first_word in zip(parses, sentence_starts(words)):  # type: ignore[arg-type]
            surface: str = p.word  # type: ignore[union-attr]
            pos: str = p.pos  # type: ignore[union-attr]
            lemma: str = p.lemma  # type: ignore[union-attr]
            secondary = _secondary(p.formatted)  # type: ignore[union-attr]
            morphemes: tuple[str, ...] = tuple(p.morphemes)  # type: ignore[union-attr]
            # The lemma's own part of speech is the root's (the first tag), not
            # the derived word's: "olduğunu" is the verb olmak used as a noun.
            root = morphemes[0] if morphemes else pos
            pos = root
            upos = ZEYREK_UPOS.get(root, "X")
            if root == "Ques":
                # The question particle is one word in four harmony spellings.
                lemma = "mi"
            if pos == "Noun" and (secondary in ("Prop", "Abbrv") or (_capitalised(surface) and not first_word)):
                upos = "PROPN"
                if secondary != "Prop":
                    # Named by its capital only: the name is the word as written, before any 'suffix.
                    lemma = _before_apostrophe(surface)
            if pos == "Unk":
                lemma = _before_apostrophe(surface)
                if _capitalised(surface) and not first_word:
                    upos = "PROPN"
            if upos not in ("PUNCT", "NUM", "PROPN", "X"):
                other = self._second(surface)
                if _strip_infinitive(lemma).casefold() != other.casefold():
                    disagreements.append((surface, lemma, other))
            formatted: str = p.formatted  # type: ignore[union-attr]
            hw = headword(formatted, lemma) if upos not in ("PROPN", "X", "PUNCT", "NUM") else lemma
            tokens.append(Token(surface, lemma, upos, morphemes, segments(formatted), hw))
        return Analysis(tuple(tokens), tuple(disagreements))


# English words that are capitalised mid-sentence without being names.
_ALWAYS_CAPITAL = frozenset({"I", "I'm", "I'll", "I've", "I'd", "I\u2019m", "I\u2019ll", "I\u2019ve", "I\u2019d"})


def learn_names(texts: Iterable[str], tokenize: Callable[[str], list[str]], min_seen: int = 3, share: float = 0.9) -> frozenset[str]:
    """Words the corpus itself writes capitalised mid-sentence at least `share` of
    the time (seen there at least `min_seen` times): names such as Tom or Ziri,
    so they are also names at the start of a sentence."""
    upper: dict[str, int] = {}
    seen: dict[str, int] = {}
    for text in texts:
        toks = tokenize(text)
        for t, start in zip(toks, sentence_starts(toks)):
            if start or not _has_letter(t):
                continue
            key = t.casefold()
            seen[key] = seen.get(key, 0) + 1
            if _capitalised(t):
                upper[key] = upper.get(key, 0) + 1
    return frozenset(
        k for k, n in seen.items() if n >= min_seen and upper.get(k, 0) / n >= share and k not in {w.casefold() for w in _ALWAYS_CAPITAL}
    )


class English:
    name = "simplemma"

    def __init__(self, names: frozenset[str] = frozenset()) -> None:
        import simplemma

        self._tokenize: Callable[[str], list[str]] = simplemma.simple_tokenizer
        self._lemma: Callable[[str], str] = lambda w: simplemma.lemmatize(w, "en")
        self._names = names

    def tokenize(self, text: str) -> list[str]:
        return self._tokenize(text)

    def lemma(self, surface: str) -> str:
        """The lemma of one word; contractions by rule, the rest by simplemma."""
        word = surface.replace("\u2019", "'")  # curly apostrophe, for lookup only
        low = word.casefold()
        if low in _CONTRACTIONS:
            return _CONTRACTIONS[low]
        if "'" in low:
            head, _, tail = low.rpartition("'")
            if tail == "t" and head.endswith("n"):  # don't, isn't, couldn't
                base = head[:-1]
                return "be" if base in ("is", "are", "was", "were", "ai") else self._lemma(base)
            if tail in ("m", "re", "ll", "ve", "d") or (tail == "s" and head in _S_IS):
                return "I" if head == "i" else head
            if tail == "s":  # possessive: Tom's -> Tom
                word = word[: len(head)]
        lemma = self._lemma(word)
        # A lowercase word never gets a capitalised lemma (robin, not Robin).
        if word[:1].islower() and lemma[:1].isupper() and lemma != "I":
            lemma = lemma[:1].lower() + lemma[1:]
        return lemma

    def analyse(self, text: str) -> Analysis:
        tokens: list[Token] = []
        words = self._tokenize(text)
        for surface, first_word in zip(words, sentence_starts(words)):
            if not _has_letter(surface):
                upos = "NUM" if any(ch.isdigit() for ch in surface) else "PUNCT"
                tokens.append(Token(surface, surface, upos))
                continue
            lemma = self.lemma(surface)
            plain = surface.replace("\u2019", "'")
            base = _before_apostrophe(plain)
            acronym = len(base) > 1 and base.isupper()
            is_name = (
                _capitalised(plain)
                and plain not in _ALWAYS_CAPITAL
                and not acronym
                and base.casefold() not in _NOT_NAMES
                and (not first_word or base.casefold() in self._names or plain.casefold() in self._names)
            )
            if is_name:
                # The name as written, before any 's / 'll: Tom's and Tom'll are both Tom.
                tokens.append(Token(surface, base, "PROPN"))
            else:
                # Sentence-initial capitals are folded unless the word is "I" or an acronym.
                if not acronym and lemma[:1].isupper() and lemma != "I":
                    lemma = lemma[:1].lower() + lemma[1:]
                tokens.append(Token(surface, lemma, "WORD"))
        return Analysis(tuple(tokens))


# Contractions whose parts a dictionary lookup gets wrong.
_CONTRACTIONS = {"cannot": "can", "can't": "can", "won't": "will", "shan't": "shall", "ain't": "be", "let's": "let"}
# Words before 's that make it "is"/"has", not a possessive (it's = it is, never its).
_S_IS = frozenset({"it", "that", "what", "there", "here", "he", "she", "who", "where", "how", "when", "why", "this"})
# Capitalised mid-sentence but not names.
_NOT_NAMES = frozenset({"oh", "sir", "madam", "ok", "okay"})


def analyser(lang: str) -> Analyser:
    if lang in ("tur", "tr"):
        return Turkish()
    if lang in ("eng", "en"):
        return English()
    raise ValueError(f"no analyser chosen for {lang}")


def analyse_all(an: Analyser, texts: Iterable[tuple[int, str]]) -> Iterable[tuple[int, Analysis]]:
    for sid, text in texts:
        yield sid, an.analyse(text)
