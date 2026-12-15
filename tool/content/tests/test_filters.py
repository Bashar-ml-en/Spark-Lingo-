from __future__ import annotations

from pathlib import Path

from spark_content import filters


def test_keeps_only_pairs_where_both_sides_pass(export: Path) -> None:
    selection = filters.select(export, "tur")
    assert [(p.target.id, p.english.id) for p in selection.pairs] == [(1, 101), (3, 103)]


def test_text_is_kept_exactly_as_exported(export: Path) -> None:
    pair = {p.target.id: p for p in filters.select(export, "tur").pairs}[3]
    assert pair.target.text == 'Bu çok "güzel".'
    assert pair.english.text == 'This is very "nice".'
    assert pair.target.owner == "ali"


def test_each_drop_is_counted_once_under_its_first_reason(export: Path) -> None:
    drops = filters.select(export, "tur").sentence_drops
    assert dict(drops["tur"]) == {
        "missing": 2,
        "not_native": 1,
        "orphan": 1,
        "blocked_tag": 1,
        "negative_review": 1,
    }
    assert dict(drops["eng"]) == {"missing": 1, "unknown_origin": 1, "not_native": 2, "blocked_tag": 1}


def test_a_native_of_the_other_language_does_not_count(export: Path) -> None:
    # ali is a native Turkish speaker only, so ali's English sentence 109 is dropped.
    pairs = filters.select(export, "tur").pairs
    assert 109 not in {p.english.id for p in pairs}


def test_every_link_read_is_accounted_for(export: Path) -> None:
    summary = filters.select(export, "tur").summary()
    drops = summary["pair_drops"]
    assert isinstance(drops, dict)
    assert summary["duplicate_links"] == 1
    assert drops == {"target_side": 6, "english_side_only": 5}
    assert summary["pairs"] + drops["target_side"] + drops["english_side_only"] + summary["duplicate_links"] == summary["links_read"]


def test_licence_comes_from_the_cc0_list(export: Path) -> None:
    pairs = {p.english.id: p for p in filters.select(export, "tur").pairs}
    assert pairs[103].english_licence == "CC0 1.0"
    assert pairs[101].english_licence == "CC BY 2.0 FR"
    assert pairs[101].target_licence == "CC BY 2.0 FR"


def test_summary_reports_yield_and_contributor_skew(export: Path) -> None:
    summary = filters.select(export, "tur").summary()
    assert summary["links_read"] == 14
    assert summary["pairs"] == 2
    assert summary["target_sentences"] == 2
    assert summary["target"] == {"contributors": 1, "top_share": 1.0}


def test_block_list_is_the_maintenance_tags_only() -> None:
    tags = filters.block_tags()
    assert "@needs native check" in tags
    assert all(t.startswith("@") for t in tags)
