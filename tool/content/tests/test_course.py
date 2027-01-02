from __future__ import annotations

import sqlite3
from collections import Counter
from pathlib import Path

import pytest

from spark_content import corrections, course, glosses, order, shelves, units
from spark_content.course_db import Shelf
from spark_content.filters import Pair
from spark_content.lemmas import Token
from spark_content.tatoeba import Sentence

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


def test_an_ending_taught_later_does_not_keep_a_shelf_shut() -> None:
    later = Token("evx", "ev", "NOUN", (), (("x", "NotAnA1Ending"),))
    course.check_shelves([_unit(1)], [Shelf("s", "S", (2,))], {1: _candidate(1, EV), 2: _candidate(2, *[later] * 100)})


def test_a_sentence_a_reviewer_turned_down_cannot_come_back_on_a_shelf() -> None:
    unit = units.Unit(units.Goal("home", "A1", "Goal", ("One",), ("ev",), rejected=frozenset({2})), [1], [])
    with pytest.raises(ValueError, match="turned down.*2"):
        course.check_shelves([unit], [Shelf("s", "S", (2,))], {1: _candidate(1, EV), 2: _candidate(2, *[EV] * 100)})


def test_a_build_fills_its_shelves_corrects_words_and_ships_their_meanings(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    def pair(sid: int, *tokens: Token) -> Pair:
        return Pair(Sentence(sid, "tur", " ".join(t.surface for t in tokens), "ali"), Sentence(sid * 10, "eng", "x", "john"), "CC0 1.0", "CC0 1.0")

    step = Token("adım", "adım", "NOUN")
    shelf_tokens = (*[EV] * 99, step)
    candidates = {1: _candidate(1, EV, step), 2: _candidate(2, *shelf_tokens), 3: _candidate(3, *shelf_tokens)}
    ranking = order.rank_lemmas([order.Analysed(sid, "ali", c.words) for sid, c in candidates.items()], 1.0)
    pairs = {1: pair(1, EV, step), 2: pair(2, *shelf_tokens), 3: pair(3, *shelf_tokens)}
    prepared = course.Prepared("tur", "eng", candidates, pairs, {1: "a", 2: "b", 3: "c"}, ranking, {1: 1, 2: 1, 3: 2}, Counter())
    turned_down: list[frozenset[int]] = []

    def made(_: object, goals: list[units.Goal]) -> tuple[list[units.Unit], dict[str, object]]:
        turned_down.append(goals[0].rejected)
        return [_unit(1)], {}

    monkeypatch.setattr(course, "fill", made)
    dictionary = glosses.Dictionary("tr", senses={"ev": {"NOUN": ["house"]}, "adım": {"NOUN": ["step"]}}, listed={"ad": ["name", "noun"]})
    (tmp_path / "words.toml").write_text(
        '[[word]]\nsurface = "adım"\nwas = ["adım", "NOUN"]\nnow = ["ad", "NOUN"]\naffixes = ["P1sg"]\n[[meaning]]\nword = ["ad", "NOUN"]\nkeep = ["name"]\n[[meaning]]\nword = ["gone", "NOUN"]\nentry = "ad"\nkeep = ["noun"]\n',
        encoding="utf-8",
    )
    source = glosses.Source("Test", "https://example.org", "2027-01-01", "0")
    plan = shelves.Plan("home", "At home", ("ev",))
    goal = units.Goal("home", "A1", "Goal", ("One",), ("ev",))
    fixes = corrections.read(tmp_path / "words.toml", dictionary)
    report = course.build(prepared, [goal], dictionary, source, tmp_path, "2027-01-01", [plan], frozenset({2}), fixes)
    assert turned_down == [frozenset({2})]  # no unit may use it either
    assert (report["corrections_unused"], report["meanings_unused"]) == ([], ["gone"])
    assert report["shelves"] == [{"id": "home", "sentences": 1, "words": 100}]
    with sqlite3.connect(tmp_path / "tr-en.db") as db:
        assert db.execute("SELECT item_id FROM shelf_item").fetchall() == [(3,)]
        assert db.execute("SELECT text FROM item WHERE id = 3").fetchone()[0].endswith("adım")  # the sentence stays as written
        assert db.execute("SELECT lemma FROM word ORDER BY lemma").fetchall() == [("ad",), ("ev",)]
        assert db.execute("SELECT DISTINCT t.affixes FROM token t JOIN word w ON w.id = t.word_id WHERE w.lemma = 'ad'").fetchall() == [("P1sg",)]
    with sqlite3.connect(tmp_path / "tr-en-glosses.db") as db:
        assert db.execute("SELECT text FROM gloss ORDER BY text").fetchall() == [("house",), ("name",)]
        assert "For 1 words a person chose the senses" in db.execute("SELECT value FROM meta WHERE key = 'changes'").fetchone()[0]
    with pytest.raises(ValueError, match="fewer than"):
        course.build(prepared, [goal], dictionary, source, tmp_path, "2027-01-01", [plan], frozenset({2, 3}), fixes)
