from __future__ import annotations

import json
from pathlib import Path

from spark_content import analysis, filters, tatoeba


def test_usable_sentences_apply_the_sentence_filters(export: Path) -> None:
    kept, drops = filters.usable_sentences(export, "tur")
    # 1 and 3 pass; 2 not native, 4 orphan, 5 blocked tag, 6 negative review, 7 wrong language.
    assert [s.id for s in kept] == [1, 3]
    assert drops == {"not_native": 1, "orphan": 1, "blocked_tag": 1, "negative_review": 1, "missing": 1}


def test_english_drops_unknown_origin(export: Path) -> None:
    kept, drops = filters.usable_sentences(export, "eng")
    assert 107 not in {s.id for s in kept}
    assert drops["unknown_origin"] == 1


def test_gold_sample_is_repeatable_and_spread_over_owners() -> None:
    sentences = [tatoeba.Sentence(i, "tur", "bir iki üç dört", "big" if i < 90 else f"o{i}") for i in range(100)]
    a = analysis.gold_sample(sentences, size=20)
    assert a == analysis.gold_sample(sentences, size=20)
    assert len(a) == 20
    assert sum(1 for s in a if s.owner == "big") <= 11


def test_run_writes_analysis_report_and_gold(export: Path, tmp_path: Path) -> None:
    out = tmp_path / "out"
    result = analysis.run(export, "tur", out)
    assert result["filtered_sentences"] == result["analysed_sentences"] == 2
    assert result["analyser"] == "zeyrek"
    lines = (out / f"analysis-{export.name}-tur.jsonl").read_text(encoding="utf-8").splitlines()
    first = json.loads(lines[0])
    assert first["id"] == 1 and first["tokens"][0][0] == "Merhaba"
    gold = (out / f"gold-{export.name}-tur.tsv").read_text(encoding="utf-8").splitlines()
    assert gold[0].startswith("sentence_id\t")


def test_a_sentence_of_mostly_unknown_words_is_not_analysable() -> None:
    from spark_content import lemmas

    unknown = lemmas.Analysis((lemmas.Token("Finger", "Finger", "X"), lemmas.Token("weg", "weg", "X"), lemmas.Token("ev", "ev", "NOUN")))
    assert not analysis.analysable(unknown)
    assert analysis.analysable(lemmas.Analysis((lemmas.Token("ev", "ev", "NOUN"), lemmas.Token("xq", "xq", "X"))))
