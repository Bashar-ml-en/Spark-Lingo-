"""Fill a course's units with Tatoeba sentences (docs/SPEC.md sections 4 and 11).

A goals file names each goal with its phrases (words said side by side, such as
"adın ne") and its keywords (dictionary forms); this module only selects. It never pads: a unit that cannot be filled with sentences on its goal
stays short and the report says so.

Order of work: `settled` gives every sentence the words it counts as, the
ranking runs over those words, `eligible` keeps sentences fit to teach, and
`fill` takes the easiest ones for each goal in turn, phrases before keywords, as
long as each brings a new word and no name or writer takes over the unit.
"""

from __future__ import annotations

import tomllib
from collections.abc import Iterable, Mapping, Sequence
from dataclasses import dataclass, field
from itertools import zip_longest
from pathlib import Path
from typing import Any, cast

from . import glosses, order
from .affixes import level
from .fold import fold
from .lemmas import Token
from .order import Word, counted, key

TAUGHT = 20
TASKS = (3, 5)
MAX_OVERLAP = 0.8  # a task sentence shares less than this with any taught sentence (section 11)
MAX_NAMED = 4  # taught sentences per unit with a name in them (section 11)
MAX_BY_ONE = 10  # taught sentences per unit from one writer: half a full unit (section 11)
WORDS = (1, 10)  # counted words in a unit sentence (proposed); one only when it is a goal's own phrase
MAX_RANK = 3000  # no unit sentence needs a rarer word than this (proposed)

# What a plain unit leaves out, outside its own phrases: past tense and negatives (section 11).
PAST_OR_NEGATIVE = frozenset({"Past", "Narr", "Neg", "Unable"})
NEGATIVE_WORDS = {"tur": frozenset({"değil", "yok"})}

# A sentence leaning on one of these, with no earlier noun or name to explain it, is not chosen.
UNEXPLAINED = {"tur": frozenset({"o", "bu", "şu", "onlar", "bunlar", "şunlar"}), "eng": frozenset({"he", "she", "it", "they", "this", "that", "these", "those"})}
# English has no tagger, so its opening connectives are listed.
CONNECTIVES = {"tur": frozenset({"ve", "ama", "fakat", "çünkü", "ancak", "oysa", "yani", "ya", "sonra", "ayrıca", "üstelik"}), "eng": frozenset({"and", "but", "or", "so", "because", "however", "then", "also"})}

CONNECTIVE_PAIRS = {"tur": frozenset({"bu yüzden", "bu nedenle", "bu sebeple", "o zaman", "o yüzden"}), "eng": frozenset[str]()}


@dataclass(frozen=True)
class Candidate:
    sentence_id: int
    owner: str
    tokens: tuple[Token, ...]
    words: tuple[Word, ...]  # what each token counts as, same length and order as tokens

    @property
    def counted_words(self) -> tuple[Word, ...]:
        return tuple(w for w in self.words if counted(w))


def settled(rows: Iterable[dict[str, object]], dictionary: glosses.Dictionary, wanted: set[int] | None = None) -> Iterable[Candidate]:
    """Analysis rows with each token's word settled once, for ranking, tokens and glosses alike."""
    memo: dict[tuple[str, str, str, tuple[str, ...]], Word] = {}
    for row in rows:
        sid = cast(int, row["id"])
        if wanted is not None and sid not in wanted:
            continue
        tokens: list[Token] = []
        words: list[Word] = []
        for raw in cast(list[list[Any]], row["tokens"]):
            t = Token(raw[0], raw[1], raw[2], tuple(raw[3]), tuple((a[0], a[1]) for a in raw[4]), raw[5])
            k = (t.lemma, t.upos, t.headword, t.morphemes if t.headword != t.lemma else ())
            word = memo.get(k)
            if word is None:
                word = memo[k] = glosses.settle(t, dictionary)
            tokens.append(t)
            words.append(word)
        yield Candidate(sid, cast(str, row["owner"]), tuple(tokens), tuple(words))


def why_not(c: Candidate, code: str) -> str | None:
    """Why a sentence is not fit for a unit, or None when it is (section 11)."""
    lang_words = [t for t in c.tokens if t.upos != "PUNCT"]
    if any(t.upos == "X" for t in lang_words):
        return "unknown_word"
    if not WORDS[0] <= len(c.counted_words) <= WORDS[1]:
        return "length"
    first = lang_words[0]
    opening = " ".join(fold(t.surface, code) for t in lang_words[:2])
    if first.upos == "CCONJ" or fold(first.surface, code) in CONNECTIVES[code] or opening in CONNECTIVE_PAIRS[code]:
        return "opens_with_connective"
    names = sum(1 for t in lang_words if t.upos == "PROPN")
    if names >= 2 and names * 3 >= len(lang_words) or names * 2 >= len(lang_words):
        return "many_names"
    if _unexplained(c, code):
        return "unexplained_pronoun"
    return None


def _unexplained(c: Candidate, code: str) -> bool:
    """Does a pronoun stand without an earlier noun or name to explain it?

    English has no tags, so only a name can explain its pronoun: strict, never
    loose. zeyrek often calls the pronoun a determiner ("O evde", "O mutlu"),
    so a determiner must lead to a noun that is not the sentence's last word.
    """
    words = [w for w in c.words if w.upos != "PUNCT"]
    for i, w in enumerate(words):
        if w.upos in ("NOUN", "PROPN"):
            return False
        if fold(w.lemma, code) not in UNEXPLAINED[code]:
            continue
        if w.upos != "DET":
            return True
        noun = next((j for j in range(i + 1, len(words)) if words[j].upos not in ("ADJ", "NUM", "DET")), None)
        if noun is None or words[noun].upos != "NOUN" or noun == len(words) - 1:
            return True
    return False


@dataclass(frozen=True)
class Goal:
    id: str
    level: str
    goal: str  # in the learner's language, approved by the owner
    statements: tuple[str, ...]
    keywords: tuple[str, ...]  # dictionary forms in the course language
    rejected: frozenset[int] = frozenset()  # Tatoeba ids a reviewer turned down, for the whole course
    phrases: tuple[str, ...] = ()  # words as written, side by side, in the order they are taught
    plain: bool = False  # no past tense or negatives (see PAST_OR_NEGATIVE)
    off_topic: frozenset[int] = frozenset()  # Tatoeba ids that miss this goal but may serve another


class GoalsIncomplete(Exception):
    """The goals file lacks something a person must write."""


def read_goals(path: Path) -> list[Goal]:
    data = tomllib.loads(path.read_text(encoding="utf-8"))
    goals: list[Goal] = []
    problems: list[str] = []
    for n, u in enumerate(cast(list[dict[str, Any]], data.get("unit", [])), 1):
        g = Goal(
            str(u.get("id", "")).strip(),
            str(u.get("level", "")).strip(),
            str(u.get("goal", "")).strip(),
            tuple(s.strip() for s in u.get("statements", []) if s.strip()),
            tuple(k.strip() for k in u.get("keywords", []) if k.strip()),
            frozenset(int(i) for i in u.get("rejected", [])),
            tuple(k.strip() for k in u.get("phrases", []) if k.strip()),
            bool(u.get("plain", False)),
            frozenset(int(i) for i in u.get("off_topic", [])),
        )
        name = g.id or f"unit {n}"
        if not g.id or g.id in {x.id for x in goals}:
            problems.append(f"{name}: needs its own id")
        if g.level not in ("A1", "A2"):
            problems.append(f"{name}: level must be A1 or A2")
        if not g.goal:
            problems.append(f"{name}: goal is empty")
        if not 1 <= len(g.statements) <= 3:
            problems.append(f"{name}: needs 1 to 3 statements")
        if not g.keywords and not g.phrases:
            problems.append(f"{name}: needs phrases or keywords")
        goals.append(g)
    if not goals:
        problems.append("no units")
    if problems:
        raise GoalsIncomplete("; ".join(problems))
    return goals


def findable(c: Candidate, code: str) -> set[str]:
    """What keywords can find this sentence by (see `keyword`)."""
    return {fold(w.lemma, code) for w in c.words if w.upos != "PROPN"} | {f"={w.lemma}" for w in c.words if w.lemma[:1].isupper()}


@dataclass
class Unit:
    goal: Goal
    taught: list[int] = field(default_factory=list[int])  # easiest first
    tasks: list[int] = field(default_factory=list[int])  # never taught before the check
    hardest_rank: int = 0
    phrases_not_taught: list[str] = field(default_factory=list[str])


def overlap(a: Candidate, b: Candidate) -> float:
    """How alike two taught sentences are: shared words out of all their words."""
    x, y = _word_set(a), _word_set(b)
    return len(x & y) / len(x | y) if x | y else 1.0


def shared(task: Candidate, other: Candidate) -> float:
    """The share of a task sentence's own words that another sentence has (section 11)."""
    x = _word_set(task)
    return len(x & _word_set(other)) / len(x) if x else 1.0


def _word_set(c: Candidate) -> set[Word]:
    return {w for w in c.words if w.upos != "PUNCT"}


def _a1(c: Candidate) -> set[str]:
    return {tag for t in c.tokens for _, tag in t.affixes if level(tag) == "A1"}


def keyword(k: str, code: str) -> str:
    """Names are found only by a capitalised keyword (Türkçe), so Otel in a hotel's name is not otel."""
    return f"={k}" if k[:1].isupper() else fold(k, code)


@dataclass(frozen=True)
class _Pick:
    """A sentence as one phrase or keyword found it."""

    slot: int  # the phrase it is taught under; keywords share the slot after the last phrase
    ease: tuple[int, int]  # lowest is easiest: length then rarest word for a phrase, the reverse for a keyword
    c: Candidate


def _easiest_first(picked: Iterable[_Pick]) -> list[_Pick]:
    return sorted(picked, key=lambda p: (p.slot, *p.ease, p.c.sentence_id))


def _all_bring_new(picked: Iterable[_Pick], known: set[Word]) -> bool:
    """Taught in order, does every sentence hold a word not met before it?"""
    seen = set(known)
    for p in _easiest_first(picked):
        if seen.issuperset(p.c.counted_words):
            return False
        seen.update(p.c.counted_words)
    return True


def _is_plain(c: Candidate, said: frozenset[int], code: str) -> bool:
    """Is it free of past tense and negatives, leaving out the words at `said`?"""
    return not any(
        PAST_OR_NEGATIVE.intersection(tag for _, tag in t.affixes) or NEGATIVE_WORDS.get(code, frozenset()).intersection((fold(t.surface, code), fold(t.lemma, code)))
        for i, t in enumerate(c.tokens)
        if i not in said
    )


class _Phrases:
    """Finds where goals' phrases stand in sentences."""

    def __init__(self, goals: Sequence[Goal], code: str) -> None:
        self._code = code
        self._folded: dict[str, str] = {}
        self._by_first: dict[str, list[tuple[str, tuple[str, ...]]]] = {}
        for phrase in {p for g in goals for p in g.phrases}:
            words = tuple(self._fold(w) for w in phrase.split())
            self._by_first.setdefault(words[0], []).append((phrase, words))

    def _fold(self, text: str) -> str:
        if text not in self._folded:
            self._folded[text] = fold(text, self._code)
        return self._folded[text]

    def of(self, c: Candidate) -> dict[str, frozenset[int]]:
        """Each phrase in the sentence, with the places of its tokens."""
        at = [i for i, t in enumerate(c.tokens) if t.upos != "PUNCT"]
        words = [self._fold(c.tokens[i].surface) for i in at]
        found: dict[str, frozenset[int]] = {}
        for n, w in enumerate(words):
            for phrase, wanted in self._by_first.get(w, []):
                if phrase not in found and tuple(words[n : n + len(wanted)]) == wanted:
                    found[phrase] = frozenset(at[n : n + len(wanted)])
        return found


def _named(c: Candidate, about: set[str]) -> bool:
    """Does it hold a name the unit is not about? Türkçe is the point of a unit on languages."""
    return any(w.upos == "PROPN" and f"={w.lemma}" not in about for w in c.words)


def fill(goals: Sequence[Goal], candidates: Iterable[Candidate], ranking: order.Ranking, cues: Mapping[int, str], code: str, max_rank: int = MAX_RANK) -> list[Unit]:
    """Units in goal order. `cues` maps a sentence to its translation, folded: two
    taught sentences never share one, because the learner could not tell which is asked."""
    phrases = _Phrases(goals, code)
    by_phrase: dict[str, list[tuple[bool, int, int, int, Candidate, frozenset[int]]]] = {}
    pool: list[tuple[int, int, int, Candidate]] = []
    for c in candidates:
        if not c.counted_words:
            continue
        for phrase, at in phrases.of(c).items():
            # The goal asks for these words, so only the others can be too rare.
            others = [w for i, w in enumerate(c.words) if i not in at and counted(w)]
            rank = max((ranking.rank[key(w)] for w in others), default=0)
            if rank <= max_rank:
                named = any(w.upos == "PROPN" for w in c.words)
                by_phrase.setdefault(phrase, []).append((named, len(c.counted_words), rank, c.sentence_id, c, at))
        ranks = [ranking.rank[key(w)] for w in c.counted_words]
        if len(ranks) > 1 and max(ranks) <= max_rank:
            pool.append((max(ranks), len(ranks), c.sentence_id, c))
    pool.sort(key=lambda t: t[:3])
    for found in by_phrase.values():
        found.sort(key=lambda t: t[:4])  # without a name first, then the shortest
    used: set[int] = {sid for g in goals for sid in g.rejected}
    used_cues: set[str] = set()
    taught_words: set[Word] = set()
    taught_affixes: set[str] = set()
    all_taught: list[Candidate] = []
    by_lemma: dict[str, list[tuple[int, Candidate]]] = {}
    for rank, _, _, c in pool:
        for lemma in findable(c, code):
            by_lemma.setdefault(lemma, []).append((rank, c))
    reserved: list[Candidate] = []
    units: list[Unit] = []

    def free(c: Candidate) -> bool:
        return c.sentence_id not in used and cues[c.sentence_id] not in used_cues

    def take(c: Candidate) -> None:
        used.add(c.sentence_id)
        used_cues.add(cues[c.sentence_id])

    for goal in goals:
        unit = Unit(goal)
        picked: list[_Pick] = []
        about = {keyword(k, code) for k in goal.keywords}
        # One list per phrase, then one per keyword, each easiest first.
        lists = [
            [_Pick(slot, (length, rank), c) for _, length, rank, _, c, at in by_phrase.get(phrase, []) if c.sentence_id not in goal.off_topic and (not goal.plain or _is_plain(c, at, code))]
            for slot, phrase in enumerate(goal.phrases)
        ] + [
            [_Pick(len(goal.phrases), (rank, len(c.counted_words)), c) for rank, c in by_lemma.get(keyword(k, code), []) if c.sentence_id not in goal.off_topic and (not goal.plain or _is_plain(c, frozenset(), code))]
            for k in goal.keywords
        ]

        def varied(p: _Pick, picked: list[_Pick] = picked, about: set[str] = about) -> bool:
            c = p.c
            if taught_words.issuperset(c.counted_words):
                return False
            if sum(o.c.owner == c.owner for o in picked) >= MAX_BY_ONE:
                return False
            if _named(c, about) and sum(_named(o.c, about) for o in picked) >= MAX_NAMED:
                return False
            return _all_bring_new([*picked, p], taught_words)

        # Phrases and keywords take turns, so one common word cannot fill the unit.
        queues = [iter(found) for found in lists]
        while queues and len(picked) < TAUGHT:
            for q in list(queues):
                for p in q:
                    c = p.c
                    if free(c) and varied(p) and all(overlap(c, o.c) < MAX_OVERLAP for o in picked) and all(shared(r, c) < MAX_OVERLAP for r in reserved):
                        picked.append(p)
                        take(c)
                        break
                else:
                    queues.remove(q)
                if len(picked) == TAUGHT:
                    break
        picked = _easiest_first(picked)
        taught = [p.c for p in picked]
        unit.taught = [c.sentence_id for c in taught]
        in_unit = set(unit.taught)
        unit.phrases_not_taught = [p for p in goal.phrases if not any(c.sentence_id in in_unit for _, _, _, _, c, _ in by_phrase.get(p, []))]
        unit.hardest_rank = max((ranking.rank[key(w)] for c in taught for w in c.counted_words), default=0)
        all_taught += taught
        taught_words |= {w for c in taught for w in c.counted_words}
        taught_affixes |= {a for c in taught for a in _a1(c)}
        # Task sentences: on the goal, unseen, and made only of words and A1 affixes taught by now.
        tasks: list[Candidate] = []
        for row in zip_longest(*lists):
            for item in row:
                if item is None or len(tasks) == TASKS[1]:
                    continue
                c = item.c
                if free(c) and set(c.counted_words) <= taught_words and _a1(c) <= taught_affixes and all(shared(c, o) < MAX_OVERLAP for o in all_taught) and all(max(shared(c, o), shared(o, c)) < MAX_OVERLAP for o in [*reserved, *tasks]):
                    tasks.append(c)
                    take(c)
            if len(tasks) == TASKS[1]:
                break
        if len(tasks) < TASKS[0]:  # too few for a check: give them back
            for c in tasks:
                used.discard(c.sentence_id)
                used_cues.discard(cues[c.sentence_id])
            tasks = []
        reserved += tasks
        unit.tasks = [c.sentence_id for c in tasks]
        units.append(unit)
    return units


def report(units: Sequence[Unit], rank_of: Mapping[int, int]) -> dict[str, object]:
    """What was filled, what ran short, and how far the course departs from strict order."""
    sequence = [s for u in units for s in u.taught]
    return {
        "units": [
            {"id": u.goal.id, "taught": len(u.taught), "tasks": len(u.tasks), "hardest_rank": u.hardest_rank, "short": len(u.taught) < TAUGHT or not u.tasks, "phrases_not_taught": u.phrases_not_taught}
            for u in units
        ],
        "taught": len(sequence),
        "order_agreement": round(order.spearman(range(len(sequence)), [rank_of[s] for s in sequence]), 4) if len(sequence) > 2 else None,
    }
