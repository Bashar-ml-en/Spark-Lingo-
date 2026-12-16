from __future__ import annotations

import pytest

from spark_content import lemmas


@pytest.fixture(scope="module")
def tr() -> lemmas.Analyser:
    return lemmas.analyser("tur")


@pytest.fixture(scope="module")
def en() -> lemmas.Analyser:
    return lemmas.analyser("eng")


def test_turkish_lemmas_and_morphemes(tr: lemmas.Analyser) -> None:
    tokens = tr.analyse("Evlerimizde misafir var.").tokens
    assert tokens[0].surface == "Evlerimizde"
    assert tokens[0].lemma == "ev"
    assert tokens[0].upos == "NOUN"
    assert tokens[0].morphemes == ("Noun", "A3pl", "P1pl", "Loc")
    assert tokens[-1].upos == "PUNCT"


def test_turkish_surface_is_never_changed(tr: lemmas.Analyser) -> None:
    text = "Ayşe'nin kitapları İstanbul'da."
    assert [t.surface for t in tr.analyse(text).tokens] == ["Ayşe'nin", "kitapları", "İstanbul'da", "."]


def test_turkish_names_are_proper_nouns(tr: lemmas.Analyser) -> None:
    tokens = {t.surface: t for t in tr.analyse("Dün Ayşe ve Tom İstanbul'a gitti.").tokens}
    assert tokens["Ayşe"].upos == "PROPN"
    assert tokens["Tom"].upos == "PROPN"
    assert tokens["İstanbul'a"].upos == "PROPN"
    assert tokens["İstanbul'a"].lemma == "İstanbul"
    assert tokens["gitti"].lemma == "gitmek"


def test_an_unknown_turkish_word_keeps_its_surface_as_lemma(tr: lemmas.Analyser) -> None:
    token = tr.analyse("xyzqw geldi.").tokens[0]
    assert token.lemma == "xyzqw"
    assert token.upos == "X"


def test_the_second_opinion_lists_disagreements() -> None:
    an = lemmas.Turkish(second=lambda w: "başka")
    result = an.analyse("Okula gittim.")
    assert ("Okula", "okul", "başka") in result.disagreements
    assert all(surface != "." for surface, _, _ in result.disagreements)


def test_infinitive_endings_are_not_disagreements() -> None:
    an = lemmas.Turkish(second=lambda w: {"Gittim": "git"}.get(w, w.casefold()))
    assert an.analyse("Gittim.").disagreements == ()


def test_english_lemmas(en: lemmas.Analyser) -> None:
    tokens = en.analyse("Children were running in 2019!").tokens
    assert [(t.lemma, t.upos) for t in tokens] == [
        ("child", "WORD"),
        ("be", "WORD"),
        ("run", "WORD"),
        ("in", "WORD"),
        ("2019", "NUM"),
        ("!", "PUNCT"),
    ]


def test_english_mid_sentence_capitals_are_names_but_not_i(en: lemmas.Analyser) -> None:
    tokens = {t.surface: t for t in en.analyse("I think Tom went to Boston.").tokens}
    assert tokens["Tom"].upos == "PROPN"
    assert tokens["Boston"].upos == "PROPN"
    assert tokens["I"].upos == "WORD"
    assert tokens["went"].lemma == "go"


def test_lemma_ids_are_stable_and_distinct() -> None:
    assert lemmas.lemma_id("tr", "ev", "NOUN") == lemmas.lemma_id("tr", "ev", "NOUN")
    assert lemmas.lemma_id("tr", "ev", "NOUN") != lemmas.lemma_id("tr", "ev", "VERB")
    assert len(lemmas.lemma_id("en", "go", "WORD")) == 16


def test_no_analyser_for_an_unchosen_language() -> None:
    with pytest.raises(ValueError):
        lemmas.analyser("ind")


def test_a_derived_word_keeps_its_roots_part_of_speech(tr: lemmas.Analyser) -> None:
    tokens = {t.surface: t for t in tr.analyse("Öğretmen olduğunu biliyorum.").tokens}
    assert (tokens["olduğunu"].lemma, tokens["olduğunu"].upos) == ("olmak", "VERB")


def test_the_question_particle_is_one_lemma(tr: lemmas.Analyser) -> None:
    lemmas_seen = {t.lemma for s in ("Geldin mi?", "Var mı?", "Okul mu?", "Gördün mü?") for t in tr.analyse(s).tokens if t.upos == "PART"}
    assert lemmas_seen == {"mi"}


def test_names_learned_from_the_corpus_are_names_at_sentence_start(en: lemmas.Analyser) -> None:
    assert isinstance(en, lemmas.English)
    texts = ["I saw Tom.", "Ask Tom now.", "Give it to Tom.", "The tom cat is here?"] + ["They went home."] * 3
    names = lemmas.learn_names(texts, en.tokenize)
    assert "tom" not in names  # one lowercase use in four
    names = lemmas.learn_names(texts[:3] + ["Where is Tom?"], en.tokenize)
    assert names == {"tom"}
    first = lemmas.English(names).analyse("Tom went home.").tokens[0]
    assert (first.lemma, first.upos) == ("Tom", "PROPN")
    assert lemmas.English(names).analyse("They went home.").tokens[0].upos == "WORD"


def test_segments_keep_only_written_suffixes() -> None:
    assert lemmas.segments("[olmak:Verb] ol:Verb|duğ:PastPart→Noun+A3sg+unuz:P2pl+u:Acc") == (
        ("duğ", "PastPart"),
        ("unuz", "P2pl"),
        ("u", "Acc"),
    )
    assert lemmas.segments("[kâbus:Noun] kabus:Noun+A3sg|Zero→Verb+tu:Past+A3sg") == (("tu", "Past"),)
    assert lemmas.segments("[.:Punc] .:Punc") == ()
    assert lemmas.segments("Unk") == ()


def test_turkish_tokens_carry_their_affixes(tr: lemmas.Analyser) -> None:
    token = tr.analyse("Evlerimizde misafir var.").tokens[0]
    assert token.affixes == (("ler", "A3pl"), ("imiz", "P1pl"), ("de", "Loc"))


def test_a_second_sentence_in_one_row_starts_fresh(en: lemmas.Analyser) -> None:
    tokens = en.analyse('"Is it far?" "Yes, it is." Why not?').tokens
    tags = {t.surface: t.upos for t in tokens}
    assert tags["Is"] == tags["Yes"] == tags["Why"] == "WORD"
    assert lemmas.sentence_starts(["Hi", ".", '"', "Yes", "you"]) == [True, False, False, True, False]


def test_contractions(en: lemmas.Analyser) -> None:
    assert isinstance(en, lemmas.English)
    cases = {
        "it's": "it", "It’s": "it", "don't": "do", "isn't": "be", "won't": "will", "can't": "can",
        "cannot": "can", "I'm": "I", "you're": "you", "he'll": "he", "Tom's": "Tom",
    }
    assert {w: en.lemma(w) for w in cases} == cases


def test_curly_i_am_acronyms_and_oh_are_not_names(en: lemmas.Analyser) -> None:
    tags = {t.surface: t.upos for t in en.analyse("Well, I’m sure Oh is wrong, and DNA too.").tokens}
    assert tags["I’m"] == tags["Oh"] == tags["DNA"] == "WORD"


def test_a_turkish_second_sentence_starts_fresh(tr: lemmas.Analyser) -> None:
    tokens = {t.surface: t for t in tr.analyse("Geldim. Yarın gideceğim.").tokens}
    assert tokens["Yarın"].upos != "PROPN"


def test_headwords_of_derived_words() -> None:
    assert lemmas.headword("[oyun:Noun] oyun:Noun+A3sg|cu:Agt→Noun+A3sg", "oyun") == "oyuncu"
    assert lemmas.headword("[iyi:Adj] iyi:Adj|leş:Become→Verb|mek:Inf1→Noun+A3sg", "iyi") == "iyileşmek"
    assert lemmas.headword("[kurmak:Verb] kur:Verb|ucu:Agt→Adj", "kurmak") == "kurucu"
    assert lemmas.headword("[yaşamak:Verb] yaşa:Verb|t:Caus→Verb+tı:Past+A3sg", "yaşamak") == "yaşatmak"
    assert lemmas.headword("[olmak:Verb] ol:Verb|duğ:PastPart→Noun+A3sg+u:P3sg+nu:Acc", "olmak") == "olmak"
    assert lemmas.headword("[ev:Noun] ev:Noun+ler:A3pl", "ev") == "ev"


def test_turkish_tokens_carry_headwords(tr: lemmas.Analyser) -> None:
    tokens = {t.surface: t for t in tr.analyse("Önemli bir oyuncu geldi.").tokens}
    assert (tokens["Önemli"].lemma, tokens["Önemli"].headword) == ("önem", "önemli")
    assert tokens["geldi"].headword == "gelmek"


def test_a_name_by_capital_keeps_its_written_form(tr: lemmas.Analyser) -> None:
    token = {t.surface: t for t in tr.analyse("Dün Ziri'yi gördüm.").tokens}["Ziri'yi"]
    assert (token.lemma, token.upos) == ("Ziri", "PROPN")


def test_me_lemmatises_to_capital_i(en: lemmas.Analyser) -> None:
    assert isinstance(en, lemmas.English)
    assert en.lemma("me") == "I"


def test_titles_decimals_and_quoted_speech(en: lemmas.Analyser) -> None:
    tags = {t.surface: t.upos for t in en.analyse("Ask Dr. Jones. It costs 3.50 Euros.").tokens}
    assert tags["Jones"] == "PROPN"
    assert tags["Euros"] == "PROPN"
    tags = {t.surface: t.upos for t in en.analyse('He said, "Let\'s go." I asked: "Where is it?"').tokens}
    assert tags["Let's"] == tags["Where"] == "WORD"


def test_a_name_with_a_contraction_is_one_name() -> None:
    an = lemmas.English(frozenset({"mary", "tom"}))
    first = an.analyse("Mary'll come.").tokens[0]
    assert (first.lemma, first.upos) == ("Mary", "PROPN")
    mid = {t.surface: t for t in an.analyse("I know Tom'll come.").tokens}["Tom'll"]
    assert (mid.lemma, mid.upos) == ("Tom", "PROPN")


def test_ki_after_a_case_suffix_has_no_headword_of_its_own(tr: lemmas.Analyser) -> None:
    token = {t.surface: t for t in tr.analyse("Evdeki kitap güzel.").tokens}["Evdeki"]
    assert token.headword == token.lemma == "ev"
