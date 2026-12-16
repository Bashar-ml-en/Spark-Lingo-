from __future__ import annotations

import math

import pytest

from spark_content import order
from spark_content.order import Analysed, Word


def close(a: object, b: float) -> bool:
    return isinstance(a, (int, float)) and math.isclose(a, b, abs_tol=1e-9)


def s(sid: int, owner: str, *words: str) -> Analysed:
    """Words as 'lemma/UPOS'."""
    return Analysed(sid, owner, tuple(Word(*w.split("/")) for w in words))


def test_no_owner_passes_the_cap() -> None:
    weights = order.contributor_weights({"big": 666, "mid": 202, "a": 50, "b": 50, "c": 32}, cap=0.3)
    weighted = {o: t * weights[o] for o, t in {"big": 666, "mid": 202, "a": 50, "b": 50, "c": 32}.items()}
    total = sum(weighted.values())
    assert close(weighted["big"] / total, 0.3)
    assert all(v / total <= 0.3 + 1e-9 for v in weighted.values())
    assert weights["a"] == weights["b"] == weights["c"] == 1.0


def test_a_cap_that_cannot_hold_gives_equal_shares() -> None:
    weights = order.contributor_weights({"x": 90, "y": 10}, cap=0.3)
    assert close(90 * weights["x"], 10 * weights["y"])


def test_cap_must_be_a_share() -> None:
    with pytest.raises(ValueError):
        order.contributor_weights({"x": 1}, cap=0)


def test_a_prolific_owner_cannot_set_the_order_alone() -> None:
    # "big" writes "kedi" ten times; four others write "ev" once each.
    sentences = [s(i, "big", "kedi/NOUN") for i in range(10)] + [s(100 + i, f"o{i}", "ev/NOUN") for i in range(4)]
    uncapped = order.rank_lemmas(sentences, cap=1.0)
    capped = order.rank_lemmas(sentences, cap=0.2)
    assert uncapped.rank[("kedi", "NOUN")] == 1
    assert capped.rank[("ev", "NOUN")] == 1


def test_proper_nouns_numbers_and_punctuation_never_set_the_rank() -> None:
    sentences = [
        s(1, "a", "Tom/PROPN", "gel/VERB", "./PUNCT"),
        s(2, "a", "gel/VERB", "ev/NOUN"),
        s(3, "b", "gel/VERB", "3/NUM"),
    ]
    ranking = order.rank_lemmas(sentences, cap=1.0)
    assert ("Tom", "PROPN") not in ranking.rank
    placed, unranked = order.order_sentences(sentences, ranking)
    assert [p.sentence_id for p in placed] == [1, 3, 2]
    assert placed[0].hardest == ("gel", "VERB")
    assert unranked == []


def test_a_sentence_of_only_names_is_listed_apart_not_placed_first() -> None:
    sentences = [s(1, "a", "Tom/PROPN", "!/PUNCT"), s(2, "a", "gel/VERB")]
    placed, unranked = order.order_sentences(sentences, order.rank_lemmas(sentences, cap=1.0))
    assert [p.sentence_id for p in placed] == [2]
    assert unranked == [1]


def test_order_is_repeatable_with_ties() -> None:
    sentences = [s(2, "a", "b/NOUN"), s(1, "a", "a/NOUN")]
    first = order.order_sentences(sentences, order.rank_lemmas(sentences, cap=1.0))
    again = order.order_sentences(list(reversed(sentences)), order.rank_lemmas(list(reversed(sentences)), cap=1.0))
    assert first == again
    assert order.rank_lemmas(sentences, cap=1.0).rank == {("a", "NOUN"): 1, ("b", "NOUN"): 2}


def test_spearman() -> None:
    assert close(order.spearman([1, 2, 3], [1, 2, 3]), 1.0)
    assert close(order.spearman([1, 2, 3], [3, 2, 1]), -1.0)
    assert close(order.spearman([1, 1, 2], [1, 1, 2]), 1.0)


def test_split_half_stability_is_high_for_a_steady_corpus() -> None:
    words = ["a/NOUN"] * 8 + ["b/NOUN"] * 4 + ["c/NOUN"] * 2 + ["d/NOUN"]
    sentences = [s(i, f"o{i % 5}", *words) for i in range(20)]
    result = order.split_half_stability(sentences, cap=1.0, top=4)
    assert close(result["spearman"], 1.0)
    assert result["missing_from_a_half"] == 0
