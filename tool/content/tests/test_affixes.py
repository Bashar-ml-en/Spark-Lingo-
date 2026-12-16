from __future__ import annotations

from spark_content import affixes

ROWS: list[dict[str, object]] = [
    {
        "id": 1,
        "tokens": [
            ["Evlerimizde", "ev", "NOUN", ["Noun", "A3pl", "P1pl", "Loc"], [["ler", "A3pl"], ["imiz", "P1pl"], ["de", "Loc"]]],
            ["evde", "ev", "NOUN", ["Noun", "A3sg", "Loc"], [["de", "Loc"]]],
            ["okulda", "okul", "NOUN", ["Noun", "A3sg", "Loc"], [["da", "Loc"]]],
            [".", ".", "PUNCT", ["Punc"], []],
        ],
    },
    {
        "id": 2,
        "tokens": [
            ["Ali'nin", "Ali", "PROPN", ["Noun", "A3sg", "Gen"], [["nin", "Gen"]]],
            ["olduğunu", "olmak", "VERB", ["Verb", "PastPart", "Noun", "A3sg", "P3sg", "Acc"], [["duğ", "PastPart"], ["u", "P3sg"], ["nu", "Acc"]]],
            ["bilmiyorum", "bilmek", "VERB", ["Verb", "Neg", "Prog1", "A1sg"], [["m", "Neg"], ["iyor", "Prog1"], ["um", "A1sg"]]],
        ],
    },
]


def test_harmony_variants_share_one_tag() -> None:
    inv = affixes.inventory(ROWS)
    loc = next(t for t in inv["tags"] if t["tag"] == "Loc")  # type: ignore[union-attr, index]
    assert loc["count"] == 3  # type: ignore[index]
    assert set(loc["spellings"]) == {"de", "da"}  # type: ignore[index, arg-type]


def test_levels_and_a1_share() -> None:
    assert affixes.level("Loc") == "A1"
    assert affixes.level("PastPart") == "A2"
    inv = affixes.inventory(ROWS)
    # 5 word tokens (names and punctuation excluded); olduğunu needs an A2 affix.
    assert inv["word_tokens"] == 5
    assert inv["only_a1_affixes"] == 4


def test_names_are_not_counted() -> None:
    inv = affixes.inventory(ROWS)
    assert all(t["tag"] != "Gen" for t in inv["tags"])  # type: ignore[union-attr, index]


def test_check_sample_is_repeatable_and_shows_segmentation() -> None:
    sample = affixes.check_sample(ROWS, size=3)
    assert sample == affixes.check_sample(ROWS, size=3)
    assert len(sample) == 3
    every = affixes.check_sample(ROWS, size=10)
    assert (1, "Evlerimizde", "ev", "ler:A3pl+imiz:P1pl+de:Loc") in every
