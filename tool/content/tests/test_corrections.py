from __future__ import annotations

from pathlib import Path

import pytest

from spark_content import corrections, glosses, units
from spark_content.lemmas import Token

D = glosses.Dictionary("tr", listed={"hakkında": ["about, concerning"]})
WORD = '[[word]]\nsurface = "karın"\nwas = ["karın", "NOUN"]\nnow = ["karı", "NOUN"]\naffixes = ["P2sg"]\nsentences = [1]\n'


def _read(tmp_path: Path, text: str) -> corrections.Corrections:
    (tmp_path / "w.toml").write_text(text, encoding="utf-8")
    return corrections.read(tmp_path / "w.toml", D)


def _c(sid: int) -> units.Candidate:
    tokens = (Token("Karın", "karın", "NOUN"), Token("evde", "ev", "NOUN"))
    return units.Candidate(sid, "ali", tokens, tuple(t.word for t in tokens))


def test_a_word_is_put_right_only_where_the_file_says(tmp_path: Path) -> None:
    fixes = _read(tmp_path, WORD)
    fixed = fixes.apply(_c(1))
    assert [w.lemma for w in fixed.words] == ["karı", "ev"]
    assert (fixed.tokens[0].surface, fixed.tokens[0].affixes) == ("Karın", (("", "P2sg"),))
    assert fixes.apply(_c(2)) == _c(2)
    assert fixes.ranks({("karın", "NOUN"): 7})["karı", "NOUN"] == 7
    assert fixes.ranks({}) == {}  # a name has no rank to hand on


def test_a_correction_nothing_needs_is_reported(tmp_path: Path) -> None:
    fixes = _read(tmp_path, WORD)
    assert fixes.unused([_c(1)]) == []
    assert fixes.unused([_c(2)]) == ["karın (karın, 1)"]


def test_a_meaning_must_stand_in_the_dictionary(tmp_path: Path) -> None:
    good = '[[meaning]]\nword = ["hakkında", "ADP"]\nkeep = ["about, concerning"]\n'
    assert _read(tmp_path, good).meanings == {("hakkında", "ADP"): ("about, concerning",)}
    with pytest.raises(corrections.CorrectionUnclear, match="does not say"):
        _read(tmp_path, good.replace("about, concerning", "about"))
