from __future__ import annotations

from collections import Counter
from dataclasses import replace
from itertools import combinations
from pathlib import Path

import pytest

from spark_content import glosses, order, units
from spark_content.lemmas import Token
from spark_content.order import Word


def cand(sid: int, *words: str, owner: str = "") -> units.Candidate:
    """Words as lemma/UPOS; a bare lemma is a noun. Made-up tokens: only the rules are tested.
    Each sentence has its own writer unless one is named."""
    ws = tuple(Word(*(w.split("/") if "/" in w else (w, "NOUN"))) for w in words)
    return units.Candidate(sid, owner or f"writer{sid}", tuple(Token(w.lemma, w.lemma, w.upos) for w in ws), ws)


def rank(cands: list[units.Candidate]) -> order.Ranking:
    return order.rank_lemmas([order.Analysed(c.sentence_id, c.owner, c.words) for c in cands], 1.0)


def goal(i: str, *keywords: str) -> units.Goal:
    return units.Goal(i, "A1", "g", ("s",), keywords)


def fill(goals: list[units.Goal], cands: list[units.Candidate], cues: dict[int, str] | None = None) -> list[units.Unit]:
    return units.fill(goals, cands, rank(cands), cues or {c.sentence_id: str(c.sentence_id) for c in cands}, "tur")


def test_a_derived_word_is_one_word_everywhere() -> None:
    d = glosses.Dictionary("tr", senses={"oyuncu": {"NOUN": ["player"]}})
    row: dict[str, object] = {"id": 1, "owner": "ali", "tokens": [["oyuncular", "oyun", "NOUN", ["Noun", "A3sg", "Agt", "Noun", "A3pl"], [["cu", "Agt"], ["lar", "A3pl"]], "oyuncu"]]}
    (c,) = units.settled([row], d)
    assert c.words == (Word("oyuncu", "NOUN"),)
    assert c.tokens[0].surface == "oyuncular"


@pytest.mark.parametrize(
    ("words", "reason"),
    [
        (("ev", "büyük/ADJ"), None),
        (("ev",), None),  # only a goal's own phrase may use it: see below
        (tuple(f"w{i}" for i in range(11)), "length"),
        (("ama/CCONJ", "ev", "büyük/ADJ"), "opens_with_connective"),
        (("Ali/PROPN", "Veli/PROPN", "ev", "gitmek/VERB"), "many_names"),
        (("Ali/PROPN", "ev", "gitmek/VERB"), None),
        (("o/PRON", "gitmek/VERB", "çok/ADV"), "unexplained_pronoun"),
        (("o/PRON", "ev", "gitmek/VERB"), "unexplained_pronoun"),  # a later noun explains nothing
        (("Ali/PROPN", "ev", "o/PRON", "gitmek/VERB"), None),
        (("o/DET", "ev", "büyük/ADJ"), None),  # that house is big
        (("o/DET", "büyük/ADJ", "ev", "görmek/VERB"), None),
        (("o/DET", "mutlu/ADJ"), "unexplained_pronoun"),  # he is happy: zeyrek says DET
        (("o/DET", "ev"), "unexplained_pronoun"),  # he is at home
        (("sonra/ADV", "ev", "gitmek/VERB"), "opens_with_connective"),
        (("ev", "zzz/X", "gitmek/VERB"), "unknown_word"),
    ],
)
def test_which_sentences_are_fit_for_a_unit(words: tuple[str, ...], reason: str | None) -> None:
    assert units.why_not(cand(1, *words), "tur") == reason


def test_a_unit_never_pads() -> None:
    cands = [cand(i, "ev", f"w{i}") for i in range(1, 6)] + [cand(50, "su", "içmek/VERB")]
    (u,) = fill([goal("home", "ev")], cands)
    assert sorted(u.taught) == [1, 2, 3, 4, 5]  # short, and 50 is off the goal
    assert u.tasks == []
    made = units.report([u], {i: i for i in range(60)})
    assert made["units"] == [{"id": "home", "taught": 5, "tasks": 0, "hardest_rank": u.hardest_rank, "short": True, "phrases_not_taught": []}]


def test_keywords_take_turns() -> None:
    cands = [cand(i, "ev", f"a{i}") for i in range(1, 41)] + [cand(i, "oda", f"b{i}") for i in range(41, 81)]
    (u,) = fill([goal("home", "ev", "oda")], cands)
    assert len(u.taught) == units.TAUGHT
    assert sum(1 for s in u.taught if s > 40) == units.TAUGHT // 2


def test_two_sentences_with_the_same_translation_are_never_both_used() -> None:
    cands = [cand(1, "ev", "a"), cand(2, "ev", "b"), cand(3, "ev", "c")]
    (u,) = fill([goal("home", "ev")], cands, {1: "same", 2: "same", 3: "other"})
    assert len(u.taught) == 2


def test_every_taught_sentence_brings_a_new_word_in_the_order_taught() -> None:
    words = [f"w{i}" for i in range(12)]
    cands = [cand(i + 1, *g) for i, g in enumerate(g for n in (2, 3) for g in combinations(words, n))]
    made = fill([goal("one", *words[:6]), goal("two", *words[6:])], cands)
    by_id = {c.sentence_id: c for c in cands}
    seen: set[Word] = set()
    for sid in [s for u in made for s in u.taught]:
        new = set(by_id[sid].counted_words) - seen
        assert new, f"{sid} repeats only known words"
        seen |= new
    assert len(made[0].taught) > 3


def test_few_taught_sentences_lean_on_a_name() -> None:
    named = [cand(i, "Tom/PROPN", "ev", f"a{i}") for i in range(1, 31)]
    (u,) = fill([goal("home", "ev")], named + [cand(i, "ev", f"b{i}", f"c{i}") for i in range(31, 61)])
    assert len(u.taught) == units.TAUGHT
    assert sum(1 for s in u.taught if s <= 30) == units.MAX_NAMED
    # A unit about a name (a language, say) is not held back by its own keyword.
    (v,) = fill([goal("talk", "Tom")], named)
    assert len(v.taught) == units.TAUGHT


def test_one_writer_supplies_at_most_half_a_unit() -> None:
    cands = [cand(i, "ev", f"a{i}", owner="ali") for i in range(1, 31)]
    (short,) = fill([goal("home", "ev")], cands)
    assert len(short.taught) == units.MAX_BY_ONE  # short, never padded
    (u,) = fill([goal("home", "ev")], cands + [cand(i, "ev", f"b{i}", f"c{i}") for i in range(31, 61)])
    assert len(u.taught) == units.TAUGHT
    assert sum(1 for s in u.taught if s <= 30) == units.MAX_BY_ONE


def test_task_sentences_are_unseen_and_use_only_taught_words() -> None:
    # Every one, two and three of six words, so some on-goal sentences are left over.
    words = [f"w{i}" for i in range(6)]
    groups = [g for n in (1, 2, 3) for g in combinations(words, n)]
    cands = [cand(i + 1, "ev", *g) for i, g in enumerate(groups)] + [cand(900 + i, "ev", "w0", f"rare{i}") for i in range(5)]
    (u,) = fill([goal("home", "ev")], cands)
    by_id = {c.sentence_id: c for c in cands}
    known = {w for s in u.taught for w in by_id[s].words}
    assert 3 <= len(u.tasks) <= 5
    assert not set(u.tasks) & set(u.taught)
    assert all(set(by_id[t].words) <= known for t in u.tasks)
    assert all(units.shared(by_id[t], by_id[s]) < 0.8 for t in u.tasks for s in u.taught)


def test_a_task_inside_a_longer_taught_sentence_is_not_unseen() -> None:
    assert units.shared(cand(1, "kahve", "lütfen/INTJ"), cand(2, "iki", "kahve", "lütfen/INTJ")) == 1.0
    assert units.shared(cand(2, "iki", "kahve", "lütfen/INTJ"), cand(1, "kahve", "lütfen/INTJ")) == 2 / 3


def test_no_check_repeats_another_units_check_or_shows_up_in_a_later_lesson() -> None:
    words = [f"w{i}" for i in range(6)]
    groups = [g for n in (1, 2, 3) for g in combinations(words, n)]
    # Every sentence has a twin with one new word, which a later unit could teach.
    cands = [cand(i + 1, "ev", *g) for i, g in enumerate(groups)] + [cand(i + 501, "ev", *g, f"new{i}") for i, g in enumerate(groups)]
    made = fill([goal("one", "ev"), goal("two", "ev"), goal("three", "ev")], cands)
    by_id = {c.sentence_id: c for c in cands}
    taught = [by_id[s] for u in made for s in u.taught]
    tasks = [by_id[s] for u in made for s in u.tasks]
    assert made[0].tasks and made[1].taught
    assert all(units.shared(t, o) < 0.8 for t in tasks for o in taught)
    assert all(units.shared(t, o) < 0.8 for t in tasks for o in tasks if o is not t)


def test_a_task_uses_only_affixes_already_taught() -> None:
    words = [f"w{i}" for i in range(6)]
    groups = [g for n in (1, 2, 3) for g in combinations(words, n)]
    plain = [cand(i + 1, "ev", *g) for i, g in enumerate(groups)]
    (before,) = fill([goal("home", "ev")], plain)
    late = next(c for c in plain if c.sentence_id == before.tasks[0])
    first = late.tokens[0]
    # The same sentence, now written with an affix no taught sentence has.
    gen = units.Candidate(late.sentence_id, "ali", (Token(first.surface, first.lemma, first.upos, (), (("in", "Gen"),)), *late.tokens[1:]), late.words)
    (u,) = fill([goal("home", "ev")], [gen if c is late else c for c in plain])
    assert gen.sentence_id not in u.tasks


def test_a_name_is_not_a_keyword_unless_the_keyword_is_that_name() -> None:
    cands = [cand(1, "Otel/PROPN", "ev", "a"), cand(2, "otel", "ev"), cand(3, "Türkçe/PROPN", "ev", "b")]
    a, b = fill([goal("hotel", "otel"), goal("talk", "Türkçe")], cands)
    assert (a.taught, b.taught) == ([2], [3])


def test_a_sentence_is_used_once_across_units() -> None:
    cands = [cand(i, "ev", "oda", f"w{i}") for i in range(1, 31)]
    a, b = fill([goal("one", "ev"), goal("two", "oda")], cands)
    assert not set(a.taught + a.tasks) & set(b.taught + b.tasks)


def test_a_rejected_sentence_is_never_used() -> None:
    cands = [cand(1, "ev", "a"), cand(2, "ev", "b")]
    g = units.Goal("home", "A1", "g", ("s",), ("ev",), frozenset({2}))
    assert units.fill([g], cands, rank(cands), {1: "1", 2: "2"}, "tur")[0].taught == [1]


def test_goals_must_be_written_by_a_person(tmp_path: Path) -> None:
    p = tmp_path / "goals.toml"
    p.write_text('[[unit]]\nid = "home"\nlevel = "A1"\ngoal = ""\nstatements = []\nkeywords = ["ev"]\n', encoding="utf-8")
    with pytest.raises(units.GoalsIncomplete, match="home: goal is empty; home: needs 1 to 3 statements"):
        units.read_goals(p)


def said(*phrases: str, keywords: tuple[str, ...] = (), **more: object) -> units.Goal:
    return units.Goal("greetings", "A1", "g", ("s",), keywords, phrases=phrases, **more)  # type: ignore[arg-type]


def test_a_phrase_finds_the_words_side_by_side_and_teaches_in_its_own_order() -> None:
    cands = [cand(1, "ad", "ne"), cand(2, "ad", "bilmek/VERB", "ne"), cand(3, "merhaba/INTJ", "dünya"), cand(4, "ad", "ne", "senin")]
    (u,) = fill([said("merhaba", "ad ne")], cands)
    assert u.taught == [3, 1, 4]  # the phrases' order, then the shorter sentence; 2 only holds the words


def test_one_word_is_a_sentence_only_when_the_goal_asks_for_it() -> None:
    cands = [cand(1, "merhaba/INTJ"), cand(2, "ev")]
    assert fill([said("merhaba", keywords=("ev",))], cands)[0].taught == [1]


def test_the_words_a_goal_asks_for_are_never_too_rare() -> None:
    cands = [cand(1, "günaydın/INTJ", "anne"), cand(2, "günaydın/INTJ", "nadir")]
    ranking = order.Ranking(1.0, {}, {}, Counter(), {order.key(Word("günaydın", "INTJ")): 9000, order.key(Word("anne", "NOUN")): 5, order.key(Word("nadir", "NOUN")): 8000})
    (u,) = units.fill([said("günaydın")], cands, ranking, {1: "1", 2: "2"}, "tur")
    assert u.taught == [1]


def _surface(c: units.Candidate, i: int, surface: str) -> units.Candidate:
    """`c` with word `i` written as `surface`, its dictionary form unchanged."""
    tokens = tuple(replace(t, surface=surface) if j == i else t for j, t in enumerate(c.tokens))
    return replace(c, tokens=tokens)


def _with(c: units.Candidate, i: int, *tags: str) -> units.Candidate:
    t = c.tokens[i]
    marked = Token(t.surface, t.lemma, t.upos, (), tuple(("x", tag) for tag in tags))
    return units.Candidate(c.sentence_id, c.owner, (*c.tokens[:i], marked, *c.tokens[i + 1 :]), c.words)


def test_a_plain_unit_has_no_past_or_negative_outside_its_phrases() -> None:
    cands = [
        cand(1, "ev", "a"),
        _with(cand(2, "ev", "gitmek/VERB"), 1, "Past"),
        _with(cand(3, "ev", "bilmek/VERB"), 1, "Neg"),
        cand(4, "ev", "b", "değil/VERB"),
        _surface(cand(6, "ev", "c", "değil/VERB"), 2, "değilim"),
        _with(cand(5, "memnun/ADJ", "olmak/VERB"), 1, "Past"),
    ]
    assert fill([said("memnun olmak", keywords=("ev",), plain=True)], cands)[0].taught == [5, 1]


def test_the_report_names_phrases_no_taught_sentence_holds() -> None:
    cands = [cand(1, "merhaba"), cand(2, "ev", "a")]
    us = fill([said("merhaba", "iyi geceler", keywords=("ev",))], cands)
    made = units.report(us, {1: 1, 2: 2})["units"]
    assert isinstance(made, list) and made[0]["phrases_not_taught"] == ["iyi geceler"]


def test_a_sentence_off_topic_here_can_still_serve_another_unit() -> None:
    cands = [cand(1, "hava", "ölmek/VERB")]
    weather = units.Goal("weather", "A1", "g", ("s",), ("hava",), off_topic=frozenset({1}))
    a, b = fill([weather, goal("other", "ölmek")], cands)
    assert (a.taught, b.taught) == ([], [1])


def test_a_goals_file_may_name_phrases_instead_of_keywords(tmp_path: Path) -> None:
    p = tmp_path / "goals.toml"
    p.write_text('[[unit]]\nid = "hi"\nlevel = "A1"\ngoal = "g"\nstatements = ["s"]\nphrases = ["adın ne"]\nplain = true\noff_topic = [7]\n', encoding="utf-8")
    (g,) = units.read_goals(p)
    assert (g.phrases, g.keywords, g.plain, g.off_topic) == (("adın ne",), (), True, frozenset({7}))
