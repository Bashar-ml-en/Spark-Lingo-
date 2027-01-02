"""Reading shelves: real sentences on one theme, made of what the units teach (docs/SPEC.md section 11).

A shelf follows the unit of the same id. Its sentences use only words and endings
taught up to that unit, so a learner who knows them can read all of it. They are
selected, never written or edited; people turn bad ones down in the shelves file.
"""

from __future__ import annotations

import tomllib
from collections.abc import Mapping, Sequence
from dataclasses import dataclass
from pathlib import Path
from typing import Any, cast

from . import units
from .course_db import Shelf
from .order import key

WORDS = 100  # a shelf ends with the sentence that reaches this; under it a percentage says nothing (5.6)
OPENS_AT = 95  # percent of its words known (5.6)
SHORTEST = 3  # counted words; less is hardly reading
MAX_BY_ONE = units.MAX_BY_ONE  # sentences from one writer
ONE_IN_NAMED = 5  # at most one sentence in five holds a name, as in a unit
MAX_OVERLAP = 0.5  # two sentences of a shelf share at most this much of their words


@dataclass(frozen=True)
class Plan:
    id: str  # the unit it follows
    title: str  # in the learner's language
    keywords: tuple[str, ...]
    off_topic: frozenset[int] = frozenset()  # Tatoeba ids that miss this theme but may serve another


class PlansUnclear(ValueError):
    """The shelves file lacks something, or names a unit the course does not have."""


def read(path: Path, unit_ids: Sequence[str]) -> tuple[list[Plan], frozenset[int]]:
    """The shelves in course order, and the sentences nothing in the course may use."""
    data = tomllib.loads(path.read_text(encoding="utf-8"))
    plans = [
        Plan(str(s.get("id", "")), str(s.get("title", "")).strip(), tuple(s.get("keywords", [])), frozenset(int(i) for i in s.get("off_topic", [])))
        for s in cast(list[dict[str, Any]], data.get("shelf", []))
    ]
    for p in plans:
        if p.id not in unit_ids:
            raise PlansUnclear(f"shelf {p.id or '?'} follows no unit of this course")
        if not p.title or not p.keywords:
            raise PlansUnclear(f"shelf {p.id} needs a title and keywords")
    if [p.id for p in plans] != [u for u in unit_ids if u in {p.id for p in plans}]:
        raise PlansUnclear("the shelves must stand once each, in the order of their units")
    return plans, frozenset(int(i) for i in cast(list[int], data.get("rejected", [])))


def fill(
    plans: Sequence[Plan],
    made: Sequence[units.Unit],
    candidates: Mapping[int, units.Candidate],
    rank_of: Mapping[int, int],
    cues: Mapping[int, str],
    code: str,
    rejected: frozenset[int] = frozenset(),
) -> list[Shelf]:
    """Each plan's shelf, shortest sentences first. No sentence or translation of the course comes twice."""
    plan_of = {p.id: p for p in plans}
    used = {sid for u in made for sid in (*u.taught, *u.tasks)} | rejected | {sid for u in made for sid in u.goal.rejected}
    used_cues = {cues[sid] for u in made for sid in (*u.taught, *u.tasks)}
    words: set[tuple[str, str]] = set()
    endings: set[str] = set()
    out: list[Shelf] = []
    for u in made:
        for sid in u.taught:
            words |= {key(w) for w in candidates[sid].counted_words}
            endings |= _endings(candidates[sid])
        plan = plan_of.get(u.goal.id)
        if plan is None:
            continue
        wanted = {units.keyword(k, code): k for k in plan.keywords}
        fit = sorted(
            (len(c.counted_words), rank_of[c.sentence_id], c.sentence_id)
            for c in candidates.values()
            if c.sentence_id not in used | plan.off_topic
            and len(c.counted_words) >= SHORTEST
            and words.issuperset(key(w) for w in c.counted_words)
            and endings.issuperset(_endings(c))
            and wanted.keys() & units.findable(c, code)
        )
        picked: list[tuple[int, int, int]] = []

        def takes(row: tuple[int, int, int], about: set[str] = set(wanted), picked: list[tuple[int, int, int]] = picked) -> bool:
            c = candidates[row[2]]
            on = [candidates[sid] for _, _, sid in picked]
            if row[2] in used or cues[row[2]] in used_cues or sum(o.owner == c.owner for o in on) >= MAX_BY_ONE:
                return False
            if _named(c, about) and (sum(_named(o, about) for o in on) + 1) * ONE_IN_NAMED > len(on) + 1:
                return False
            return all(units.overlap(c, o) <= MAX_OVERLAP for o in on)

        # Keywords take turns, so one common word cannot fill the shelf. A sentence
        # with a name that came too early gets another chance in the next round.
        queues = [[row for row in fit if k in units.findable(candidates[row[2]], code)] for k in wanted]
        grew = True
        while grew and sum(n for n, _, _ in picked) < WORDS:
            grew = False
            for q in queues:
                row = next(filter(takes, q), None)
                if row is None:
                    continue
                picked.append(row)
                used.add(row[2])
                used_cues.add(cues[row[2]])
                grew = True
                if sum(n for n, _, _ in picked) >= WORDS:
                    break
        out.append(Shelf(plan.id, plan.title, tuple(sid for _, _, sid in sorted(picked))))
    return out


def _endings(c: units.Candidate) -> set[str]:
    """Every ending, A2 ones too: a shelf holds nothing the units have not shown."""
    return {tag for t in c.tokens for _, tag in t.affixes}


def _named(c: units.Candidate, about: set[str]) -> bool:
    """Does it hold a name the shelf is not about?"""
    return any(w.upos == "PROPN" and f"={w.lemma}" not in about for w in c.words)
