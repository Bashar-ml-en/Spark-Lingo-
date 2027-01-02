from __future__ import annotations

from pathlib import Path

import pytest

from spark_content import shelves, units
from spark_content.lemmas import Token

# Made-up rows: they test the rules only and never ship.
NAMES = ("ev", "su", "var", "kapı", "oda", "masa", "süt", "çay")
WORDS = {w: Token(w, w, "NOUN") for w in NAMES}
TOM = Token("Tom", "Tom", "PROPN")


def _c(sid: int, text: str, owner: str = "") -> units.Candidate:
    tokens = tuple(TOM if w == "Tom" else WORDS.get(w, Token(w, w.removesuffix("de"), "NOUN", (), (("de", "Loc"),) if w.endswith("de") else ())) for w in text.split())
    return units.Candidate(sid, owner or f"w{sid}", tokens, tuple(t.word for t in tokens))


def _fill(taught: str, *rest: units.Candidate, plan: shelves.Plan | None = None, rejected: frozenset[int] = frozenset(), cues: dict[int, str] | None = None) -> tuple[int, ...]:
    everything = {c.sentence_id: c for c in (_c(1, taught), *rest)}
    unit = units.Unit(units.Goal("home", "A1", "Goal", ("One",), ("ev",)), [1], [])
    said = {sid: f"cue {sid}" for sid in everything} | (cues or {})
    plan = plan or shelves.Plan("home", "At home", ("ev",))
    return shelves.fill([plan], [unit], everything, dict.fromkeys(everything, 1), said, "tur", rejected)[0].items


ALL = " ".join(NAMES)


def test_only_taught_words_and_endings_on_the_theme_shortest_first() -> None:
    found = _fill(ALL, _c(2, "ev su var kapı"), _c(3, "ev oda masa"), _c(4, "ev su kuş"), _c(5, "evde süt çay"), _c(6, "su süt çay"), _c(7, "ev su"))
    assert found == (3, 2)  # 4 has a new word, 5 a new ending, 6 misses the theme, 7 is too short


def test_what_a_reader_turned_down_or_the_course_already_asks_stays_out() -> None:
    a, b, c = _c(2, "ev su var"), _c(3, "ev oda masa"), _c(4, "ev süt çay")
    assert _fill(ALL, a, b, c, rejected=frozenset({2})) == (3, 4)
    assert _fill(ALL, a, b, c, plan=shelves.Plan("home", "At home", ("ev",), frozenset({3}))) == (2, 4)
    assert _fill(ALL, a, b, c, cues={4: "cue 1"}) == (2, 3)  # the same translation as a taught sentence


def test_sentences_differ_and_few_hold_a_name() -> None:
    assert _fill(ALL, _c(2, "ev su var"), _c(3, "ev su var kapı")) == (2,)  # three words of four shared
    assert _fill(ALL, _c(2, "ev su var Tom")) == ()
    four = (_c(3, "ev su var"), _c(4, "ev oda masa"), _c(5, "ev süt çay"), _c(6, "ev kapı"))
    assert 9 not in _fill(ALL, *four, _c(9, "ev su çay Tom kapı"))


def test_a_shelf_stops_at_100_words_and_one_writer_gives_at_most_ten(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(shelves, "WORDS", 6)
    three = (_c(2, "ev su var"), _c(3, "ev oda masa"), _c(4, "ev süt çay"))
    assert _fill(ALL, *three) == (2, 3)
    monkeypatch.setattr(shelves, "MAX_BY_ONE", 1)
    assert _fill(ALL, _c(2, "ev su var", "ali"), _c(3, "ev oda masa", "ali"), _c(4, "ev süt çay")) == (2, 4)


def test_the_file_names_real_units_in_order(tmp_path: Path) -> None:
    file = tmp_path / "x.shelves.toml"
    shelf = '[[shelf]]\nid = "{}"\ntitle = "T"\nkeywords = ["ev"]\n'
    file.write_text("rejected = [5]\n" + shelf.format("a") + shelf.format("b"), encoding="utf-8")
    plans, rejected = shelves.read(file, ["a", "x", "b"])
    assert ([p.id for p in plans], rejected) == (["a", "b"], {5})
    for ids in (["a"], ["b", "a"]):
        with pytest.raises(shelves.PlansUnclear):
            shelves.read(file, ids)


def test_keywords_take_turns_and_a_name_gets_its_chance_later(monkeypatch: pytest.MonkeyPatch) -> None:
    plan = shelves.Plan("home", "At home", ("ev", "çay"))
    rest = (_c(2, "ev su var"), _c(3, "ev oda masa"), _c(4, "çay süt kapı masa"))
    monkeypatch.setattr(shelves, "WORDS", 7)
    assert _fill(ALL, *rest, plan=plan) == (2, 4)  # not both of the short ones with ev
    monkeypatch.setattr(shelves, "WORDS", 100)
    monkeypatch.setattr(shelves, "ONE_IN_NAMED", 3)
    assert _fill(ALL, _c(5, "ev süt Tom kapı"), *rest, plan=plan) == (2, 3, 5, 4)


def _two(first: str, second: str, *rest: units.Candidate, cues: dict[int, str] | None = None) -> list[tuple[int, ...]]:
    """Two units of one taught sentence each (1 and 2; 90 is kept for the check of the second), a shelf after both."""
    everything = {c.sentence_id: c for c in (_c(1, first), _c(2, second), *rest)}
    made = [units.Unit(units.Goal(i, "A1", "Goal", ("One",), ("ev",)), [n], [90] if n == 2 and 90 in everything else []) for n, i in ((1, "a"), (2, "b"))]
    said = {sid: f"cue {sid}" for sid in everything} | (cues or {})
    plans = [shelves.Plan(i, i, ("ev",)) for i in "ab"]
    return [s.items for s in shelves.fill(plans, made, everything, dict.fromkeys(everything, 1), said, "tur")]


def test_a_word_taught_later_waits_for_the_later_shelf() -> None:
    assert _two("ev su var", "ev süt çay kapı", _c(3, "ev süt çay")) == [(), (3,)]


def test_a_translation_comes_once_in_all_units_checks_and_shelves() -> None:
    rest = (_c(3, "ev su var"), _c(4, "ev süt çay"), _c(5, "ev oda masa"), _c(90, "ev kapı oda masa"))
    assert _two(ALL, ALL, *rest) == [(3, 4, 5), ()]
    assert _two(ALL, ALL, *rest, cues={4: "cue 3", 5: "cue 90"}) == [(3,), ()]


def test_no_ending_is_new_not_even_one_the_known_word_count_ignores() -> None:
    later = units.Candidate(3, "w3", (WORDS["ev"], WORDS["su"], Token("vardık", "var", "NOUN", (), (("dık", "PastPart"),))), (WORDS["ev"].word, WORDS["su"].word, WORDS["var"].word))
    assert _fill(ALL, later) == ()


def test_half_the_words_may_be_shared_and_one_sentence_in_five_may_hold_a_name() -> None:
    assert _fill(ALL, _c(2, "ev su var"), _c(3, "ev su oda")) == (2, 3)  # two words of four
    plan = shelves.Plan("home", "At home", ("ev", "su"))
    four = (_c(3, "ev var kapı"), _c(4, "su oda masa"), _c(5, "ev süt çay"), _c(6, "su var çay"))
    assert _fill(ALL, *four, _c(9, "ev oda çay Tom kapı"), plan=plan) == (3, 4, 5, 6, 9)
    assert _fill(ALL, *four[:3], _c(9, "ev oda çay Tom kapı"), plan=plan) == (3, 4, 5)
