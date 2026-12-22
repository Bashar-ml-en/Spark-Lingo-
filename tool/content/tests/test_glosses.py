from __future__ import annotations

import gzip
import json
import sqlite3
from pathlib import Path

import pytest

from spark_content import glosses, lemmas
from spark_content.order import Word

# Cut down from real Kaikki entries (English Wiktionary, dump of 2026-10-01):
# only the fields the reader uses, glosses unchanged. The last row, and rows
# written inside a test, are made up to reach one rule; none of it ships.
ROWS: list[dict[str, object]] = [
    {"word": "ban", "lang_code": "tr", "pos": "noun", "etymology_number": "1", "senses": [{"glosses": ["ban"], "tags": ["Internet"]}]},
    {"word": "ban", "lang_code": "tr", "pos": "noun", "etymology_number": "2", "senses": [{"glosses": ["ban (title)"], "tags": ["historical"]}]},
    {"word": "bir", "lang_code": "tr", "pos": "num", "senses": [{"glosses": ["one"]}]},
    {"word": "bir", "lang_code": "tr", "pos": "adj", "senses": [{"glosses": ["one"]}]},
    {"word": "ay", "lang_code": "tr", "pos": "noun", "senses": [{"glosses": ["moon"], "topics": ["astronomy"]}, {"glosses": ["month"]}]},
    {"word": "ay", "lang_code": "tr", "pos": "intj", "senses": [{"glosses": ["exclamation of surprise, shock or fear: oh!"]}]},
    {"word": "gittin", "lang_code": "tr", "pos": "verb", "senses": [{"glosses": ["second-person singular indicative simple past of gitmek"], "tags": ["form-of"], "form_of": [{"word": "gitmek"}]}]},
    {"word": "barda", "lang_code": "tr", "pos": "noun", "senses": [{"glosses": ["locative singular of bar"], "tags": ["form-of"], "form_of": [{"word": "bar"}]}]},
    {"word": "hane", "lang_code": "tr", "pos": "noun", "senses": [{"glosses": ["house"], "tags": ["archaic", "dated"]}]},
    {"word": "Oran", "lang_code": "tr", "pos": "name", "senses": [{"glosses": ["a male given name"]}]},
    {"word": "ban", "lang_code": "en", "pos": "noun", "senses": [{"glosses": ["x"]}]},
]


def _write(path: Path, rows: list[dict[str, object]]) -> Path:
    text = "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows)
    if path.suffix == ".gz":
        with gzip.open(path, "wt", encoding="utf-8") as f:
            f.write(text)
    else:
        path.write_text(text, encoding="utf-8")
    return path


@pytest.fixture
def tr(tmp_path: Path) -> glosses.Dictionary:
    return glosses.read(_write(tmp_path / "tr.jsonl", ROWS), "tr")


def test_senses_stay_in_dictionary_order_and_match_the_part_of_speech(tr: glosses.Dictionary) -> None:
    assert tr.look_up(Word("ay", "NOUN")).glosses == ("moon", "month")
    assert tr.look_up(Word("ay", "INTJ")).glosses == ("exclamation of surprise, shock or fear: oh!",)


def test_another_part_of_speech_is_used_but_reported(tr: glosses.Dictionary) -> None:
    found = tr.look_up(Word("bir", "DET"))
    assert found.glosses == ("one",)
    assert found.how == "other_pos"
    assert tr.look_up(Word("bir", "NUM")).how == "exact"


def test_the_fallback_never_mixes_parts_of_speech(tmp_path: Path) -> None:
    rows: list[dict[str, object]] = [
        {"word": "o", "lang_code": "tr", "pos": "pron", "senses": [{"glosses": ["he, she, it"]}, {"glosses": ["that"]}]},
        {"word": "o", "lang_code": "tr", "pos": "noun", "senses": [{"glosses": ["The name of the Latin script letter O/o."]}]},
    ]
    d = glosses.read(_write(tmp_path / "o.jsonl", rows), "tr")
    assert d.look_up(Word("o", "DET")).glosses == ("he, she, it", "that")
    assert len(d.look_up(Word("o", "WORD")).glosses) == 3  # English: no part of speech to go by


def test_a_name_never_glosses_a_word(tr: glosses.Dictionary) -> None:
    assert tr.look_up(Word("oran", "NOUN")).how == "missing"


def test_archaic_senses_and_other_languages_are_left_out_and_counted(tr: glosses.Dictionary) -> None:
    assert tr.look_up(Word("hane", "NOUN")).how == "missing"
    assert tr.drops["archaic"] == 1
    assert tr.drops["other_language"] == 1


def test_a_form_points_to_its_headword(tmp_path: Path) -> None:
    bar: dict[str, object] = {"word": "bar", "lang_code": "tr", "pos": "noun", "senses": [{"glosses": ["bar"]}]}
    rows = [*ROWS, bar]
    d = glosses.read(_write(tmp_path / "x.jsonl", rows), "tr")
    found = d.look_up(Word("barda", "NOUN"))
    assert (found.glosses, found.how) == (("bar",), "form_of")
    assert d.look_up(Word("gittin", "VERB")).how == "missing"  # gitmek is not in this file


def test_gzip_is_read_the_same(tmp_path: Path, tr: glosses.Dictionary) -> None:
    d = glosses.read(_write(tmp_path / "tr.jsonl.gz", ROWS), "tr")
    assert d.look_up(Word("ay", "NOUN")) == tr.look_up(Word("ay", "NOUN"))


def test_a_cut_off_file_is_refused(tmp_path: Path) -> None:
    p = _write(tmp_path / "cut.jsonl", ROWS)
    p.write_bytes(p.read_bytes()[:-20])
    with pytest.raises(glosses.DamagedDictionary):
        glosses.read(p, "tr")


def test_at_most_three_glosses(tmp_path: Path) -> None:
    rows: list[dict[str, object]] = [{"word": "w", "lang_code": "tr", "pos": "noun", "senses": [{"glosses": [g]} for g in "abcde"]}]
    assert glosses.read(_write(tmp_path / "m.jsonl", rows), "tr").look_up(Word("w", "NOUN")).glosses == ("a", "b", "c")


def test_a_nested_sense_shows_its_own_line(tmp_path: Path) -> None:
    # wiktextract lists the parent gloss first and the sense itself last.
    rows: list[dict[str, object]] = [{"word": "w", "lang_code": "tr", "pos": "noun", "senses": [{"glosses": ["parent:", "child"]}]}]
    assert glosses.read(_write(tmp_path / "n.jsonl", rows), "tr").look_up(Word("w", "NOUN")).glosses == ("child",)


def test_derived_word_counts_as_its_own_word_only_with_an_entry(tmp_path: Path) -> None:
    rows: list[dict[str, object]] = [
        {"word": "oyuncu", "lang_code": "tr", "pos": "noun", "senses": [{"glosses": ["player"]}]},
        {"word": "kitapçı", "lang_code": "tr", "pos": "noun", "senses": [{"glosses": ["x"], "tags": ["form-of"], "form_of": [{"word": "kitap"}]}]},
    ]
    d = glosses.read(_write(tmp_path / "d.jsonl", rows), "tr")
    tr = lemmas.analyser("tur")
    by = {t.surface: t for t in tr.analyse("Oyuncu kitapçı gördü.").tokens}
    assert glosses.settle(by["Oyuncu"], d) == Word("oyuncu", "NOUN")
    # kitapçı is only a pointer here, so whatever the analyser's root is stays.
    assert glosses.settle(by["kitapçı"], d) == by["kitapçı"].word
    assert glosses.settle(by["gördü"], d) == Word("görmek", "VERB")


def test_a_softened_k_is_the_same_derived_word() -> None:
    d = glosses.Dictionary("tr", senses={"mutluluk": {"NOUN": ["happiness"]}})
    tokens = lemmas.analyser("tur").analyse("Mutluluk güzeldir. Mutluluğu gördüm.").tokens
    words = {t.surface: glosses.settle(t, d) for t in tokens}
    assert words["Mutluluk"] == words["Mutluluğu"] == Word("mutluluk", "NOUN")


def test_words_are_counted_after_settling_without_names(tmp_path: Path) -> None:
    rows: list[dict[str, object]] = [{"word": "oyuncu", "lang_code": "tr", "pos": "noun", "senses": [{"glosses": ["player"]}]}]
    d = glosses.read(_write(tmp_path / "c.jsonl", rows), "tr")
    analysed: list[dict[str, object]] = [
        {
            "tokens": [
                ["Ali", "Ali", "PROPN", ["Noun"], [], "Ali"],
                ["oyuncu", "oyun", "NOUN", ["Noun", "A3sg", "Agt", "Noun", "A3sg"], [["cu", "Agt"]], "oyuncu"],
                ["oyunu", "oyun", "NOUN", ["Noun", "A3sg", "Acc"], [["u", "Acc"]], "oyun"],
                [".", ".", "PUNCT", ["Punc"], [], "."],
            ]
        }
    ]
    words, derived = glosses.count_words(analysed, d)
    assert words == {Word("oyuncu", "NOUN"): 1, Word("oyun", "NOUN"): 1}
    assert derived == {("oyuncu", "oyun"): 1}


def test_the_gloss_file_names_its_licence_and_is_repeatable(tmp_path: Path, tr: glosses.Dictionary) -> None:
    words = {Word("ay", "NOUN"): 5, Word("yok", "NOUN"): 2, Word("bir", "DET"): 9}
    source = glosses.Source("English Wiktionary via Kaikki", "https://kaikki.org/dictionary/Turkish/", "2026-10-01", "abc")
    a, b = tmp_path / "a.db", tmp_path / "b.db"
    report = glosses.write_db(a, "tr", "en", words, tr, source)
    glosses.write_db(b, "tr", "en", dict(reversed(list(words.items()))), tr, source)
    assert a.read_bytes() == b.read_bytes()
    with sqlite3.connect(a) as db:
        meta = dict(db.execute("SELECT key, value FROM meta"))
        assert meta["licence"] == "CC BY-SA 4.0"
        assert meta["dump_date"] == "2026-10-01"
        assert db.execute("PRAGMA journal_mode").fetchone() == ("delete",)
        assert db.execute("PRAGMA user_version").fetchone() == (glosses.SCHEMA_VERSION,)
        rows = db.execute("SELECT text FROM gloss WHERE word_id = ? ORDER BY n", (lemmas.lemma_id("tr", "ay", "NOUN"),)).fetchall()
        assert rows == [("moon",), ("month",)]
    assert report["missing"] == [["yok", "NOUN", 2]]
    assert report["tokens_with_gloss"] == 14
    assert report["tokens"] == 16
