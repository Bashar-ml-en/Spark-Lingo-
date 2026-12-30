from __future__ import annotations

import sqlite3
from pathlib import Path

import pytest

from spark_content import course_db, order, review, units
from spark_content.filters import Pair
from spark_content.lemmas import Token, lemma_id
from spark_content.order import Word
from spark_content.tatoeba import Sentence

# Real Tatoeba sentences are not needed here: these rows test the file format only and never ship.
TEXT = "Evde 😀 su var."
TOKENS = (
    Token("Evde", "ev", "NOUN", ("Noun", "A3sg", "Loc"), (("de", "Loc"),), "ev"),
    Token("su", "su", "NOUN"),
    Token("var", "var", "ADJ"),
    Token(".", ".", "PUNCT"),
)


def _pair(sid: int = 7, eid: int = 70, licence: str = "CC BY 2.0 FR") -> Pair:
    return Pair(Sentence(sid, "tur", TEXT, "ali"), Sentence(eid, "eng", "There is water at home.", "john"), licence, "CC0 1.0")


def _write(path: Path, pair: Pair) -> dict[str, int]:
    c = units.Candidate(7, "ali", TOKENS, tuple(t.word for t in TOKENS))
    ranking = order.rank_lemmas([order.Analysed(7, "ali", c.words)], 1.0)
    unit = units.Unit(units.Goal("home", "A1", "Goal", ("One", "Two"), ("ev",)), [7], [])
    empty = units.Unit(units.Goal("none", "A1", "Goal", ("One",), ("x",)))
    return course_db.write(path, "tr", [empty, unit], {7: c}, {7: pair}, ranking, {"course_id": "tr-en"})


def test_positions_count_utf16_units_like_dart() -> None:
    spans = course_db.positions(TEXT, TOKENS)
    raw = TEXT.encode("utf-16-le")
    assert [raw[s * 2 : (s + n) * 2].decode("utf-16-le") for s, n in spans] == ["Evde", "su", "var", "."]
    assert spans[1] == (8, 2)  # the emoji takes two units


def test_a_sentence_that_does_not_line_up_is_refused() -> None:
    with pytest.raises(course_db.Misaligned):
        course_db.positions("Evde çok su var.", TOKENS)
    with pytest.raises(course_db.Misaligned):
        course_db.positions("Evde su var. Evet", TOKENS)


def test_the_file_keeps_text_credits_and_words(tmp_path: Path) -> None:
    out = tmp_path / "tr-en.db"
    counts = _write(out, _pair())
    assert counts["units"] == 1  # a unit without sentences is not shipped
    with sqlite3.connect(out) as db:
        assert db.execute("SELECT * FROM item").fetchall() == [(7, TEXT, "ali", "CC BY 2.0 FR", 70, "There is water at home.", "john", "CC0 1.0", 0)]
        assert db.execute("SELECT word_id, affixes FROM token ORDER BY n").fetchall() == [
            (lemma_id("tr", "ev", "NOUN"), "Loc"),
            (lemma_id("tr", "su", "NOUN"), ""),
            (lemma_id("tr", "var", "ADJ"), ""),
            (None, ""),
        ]
        assert db.execute("SELECT role, n, item_id FROM unit_item").fetchall() == [("teach", 0, 7)]
        assert db.execute("PRAGMA journal_mode").fetchone() == ("delete",)
        assert db.execute("PRAGMA user_version").fetchone() == (course_db.SCHEMA_VERSION,)


def test_the_same_input_gives_the_same_bytes(tmp_path: Path) -> None:
    _write(tmp_path / "a.db", _pair())
    _write(tmp_path / "b.db", _pair())
    assert (tmp_path / "a.db").read_bytes() == (tmp_path / "b.db").read_bytes()


def test_an_unaccepted_licence_stops_the_build(tmp_path: Path) -> None:
    with pytest.raises(ValueError, match="accepted licence"):
        _write(tmp_path / "x.db", _pair(licence="CC BY-NC 4.0"))


def test_the_lowest_translation_id_is_chosen() -> None:
    chosen = course_db.one_translation([_pair(eid=90), _pair(eid=70), _pair(eid=80)])
    assert chosen[7].english.id == 70
    assert Word("ev", "NOUN") == TOKENS[0].word


def test_the_review_sheet_numbers_every_sentence_and_credits_both_writers(tmp_path: Path) -> None:
    out = tmp_path / "tr-en.db"
    _write(out, _pair())
    sheet = review.sheet(out)
    assert "## home: Goal (A1)" in sheet
    assert f"| 1 | {TEXT} | There is water at home. | [7](https://tatoeba.org/sentences/show/7) ali | [70](https://tatoeba.org/sentences/show/70) john |" in sheet
    assert "not checked by the community yet" in sheet


def test_the_review_sheet_keeps_a_bar_inside_its_cell(tmp_path: Path) -> None:
    assert review.cell("a | b") == "a \\| b"
