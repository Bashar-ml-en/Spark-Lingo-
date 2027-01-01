from __future__ import annotations

import pytest

from spark_content import course, units
from spark_content.course_db import Shelf
from spark_content.lemmas import Token

# Made-up rows: they test the shelf rules only and never ship.
EV = Token("ev", "ev", "NOUN")
EVDE = Token("evde", "ev", "NOUN", (), (("de", "Loc"),))
SU = Token("su", "su", "NOUN")
TOM = Token("Tom", "Tom", "PROPN")


def _candidate(sid: int, *tokens: Token) -> units.Candidate:
    return units.Candidate(sid, "ali", tokens, tuple(t.word for t in tokens))


def _unit(*taught: int) -> units.Unit:
    return units.Unit(units.Goal("home", "A1", "Goal", ("One",), ("ev",)), list(taught), [])


def test_words_found_only_on_a_shelf_get_a_meaning_too() -> None:
    words = course.gloss_words([_unit(1)], [Shelf("s", "S", (2,))], {1: _candidate(1, EV), 2: _candidate(2, SU)})
    assert {w.lemma for w in words} == {"ev", "su"}


def test_a_shelf_needs_100_words_names_not_counted() -> None:
    candidates = {1: _candidate(1, EV), 2: _candidate(2, *[EV] * 99, TOM), 3: _candidate(3, *[EV] * 100)}
    course.check_shelves([_unit(1)], [Shelf("s", "S", (3,))], candidates)
    with pytest.raises(ValueError, match="99 words"):
        course.check_shelves([_unit(1)], [Shelf("s", "S", (2,))], candidates)


def test_a_shelf_must_be_able_to_open_from_what_the_units_teach() -> None:
    taught = {1: _candidate(1, EV)}
    course.check_shelves([_unit(1)], [Shelf("s", "S", (2,))], taught | {2: _candidate(2, *[EV] * 95, *[SU] * 5)})
    for unknown in (SU, EVDE):  # a word never taught, and a known word with an ending never taught
        with pytest.raises(ValueError, match="can never open"):
            course.check_shelves([_unit(1)], [Shelf("s", "S", (2,))], taught | {2: _candidate(2, *[EV] * 94, *[unknown] * 6)})
