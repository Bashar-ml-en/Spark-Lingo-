from __future__ import annotations

import unicodedata
from pathlib import Path

import pytest

from spark_content import fold

ROOT = Path(__file__).resolve().parents[3]


@pytest.mark.parametrize(("lang", "given", "want"), fold.GOLDEN)
def test_golden(lang: str, given: str, want: str) -> None:
    assert fold.fold(given, lang) == want


@pytest.mark.parametrize(("lang", "given", "want"), fold.GOLDEN)
def test_composition_matches_nfc_on_the_golden_inputs(lang: str, given: str, want: str) -> None:
    assert fold.compose(given) == unicodedata.normalize("NFC", given)


def test_fold_is_idempotent() -> None:
    for lang, _, want in fold.GOLDEN:
        assert fold.fold(want, lang) == want


def test_the_generated_dart_files_are_up_to_date() -> None:
    assert (ROOT / fold.TABLES_PATH).read_text(encoding="utf-8") == fold.dart_tables()
    assert (ROOT / fold.GOLDEN_PATH).read_text(encoding="utf-8") == fold.dart_golden()


def test_tatoeba_codes_get_the_same_rules_as_two_letter_codes() -> None:
    for three, two in (("tur", "tr"), ("rus", "ru"), ("deu", "de")):
        for text in ("Iİ", "Ёлка", "Straße"):
            assert fold.fold(text, three) == fold.fold(text, two)
    assert fold.fold("I", "tur") == "ı"


def test_fold_source_is_pure_ascii() -> None:
    # Every special character is an escape, so no editor can normalise or strip it.
    source = (Path(fold.__file__)).read_bytes()
    assert source.isascii()
