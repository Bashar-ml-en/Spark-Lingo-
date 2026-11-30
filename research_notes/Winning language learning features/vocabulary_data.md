# Open vocabulary data: licences and fit

Checked 2026-11-30. Short, capped pass (about 16 pages plus one batch of repository metadata). "Verified" means the licence statement was seen on the source's own page or repository. Ratings are judgements from coverage and licences; no dataset was downloaded or sampled. Not legal advice.

## Key findings

1. **A commercial app can use these data, but most good sources are share-alike.** Kaikki/Wiktionary, wordfreq data, FrequencyWords, JMdict and CC-CEDICT are all CC BY-SA. No non-commercial term was found on their pages. Plan to publish the derived word data under CC BY-SA and keep it separate from code and original lessons.
2. **Kaikki is the only checked gloss source that could serve all 15 languages**, and it was extracted on 2026-10-30. Per-language coverage was not counted.
3. **FrequencyWords has a 2018 folder for all 15 languages. wordfreq has none for Thai**, and only small lists for Korean, Malay and Filipino. wordfreq is a frozen snapshot to about 2021.
4. **Wikidata Lexemes are CC0**, the cleanest licence, but coverage was not verified. Use them as a supplement.
5. **There is no official current JLPT vocabulary list.** Do not label words "official N3". HSK lists do exist officially. TOPIK is unverified.
6. **Tatoeba sentences carry ids and translation links**, so per-sentence credit is practical. Audio licences are set separately by each contributor.

## Dictionaries and frequency

| Source | Licence | Coverage and upkeep | Duties |
|---|---|---|---|
| [Kaikki / Wiktextract](https://kaikki.org/dictionary/) | CC BY-SA and GFDL, same as Wiktionary (verified) | Extracted 2026-10-30 from the 2026-10-01 English Wiktionary dump. Post-processed downloads are marked deprecated; use the raw extract. All 15 expected, counts unverified | Credit, licence link, note changes, share-alike. Citing the paper is an academic request |
| [wordfreq](https://github.com/rspeer/wordfreq) | Code Apache; data CC BY-SA 4.0 (verified) | Not th. Small-only: ko, ms, fil (the code for Tagalog). Large: es fr de it pt ar ja zh ru hi en. Frequencies unlikely to be updated | Credit, share-alike, credit the SUBTLEX authors. Mixed upstream: subtitles, Twitter, Reddit, Google Books; author says the Jieba list's origin is unknown |
| [FrequencyWords](https://github.com/hermitdave/FrequencyWords) | Code MIT; content CC BY-SA 4.0 (verified) | [2018 folders](https://api.github.com/repos/hermitdave/FrequencyWords/contents/content/2018) for all 15 (Chinese as zh_cn). Data from OpenSubtitles 2016/2018, so old | Credit, share-alike. Counts derive from subtitles; list size per language unverified |
| [JMdict / EDRDG](https://www.edrdg.org/edrdg/licence.html) | CC BY-SA 4.0, commercial use allowed (verified) | Japanese; actively maintained (from general knowledge) | See below |
| [CC-CEDICT](https://www.mdbg.net/chinese/dictionary?page=cc-cedict) | CC BY-SA 4.0, commercial use stated (verified) | Chinese to English; 125,492 entries, release dated 2026-11-29 | Credit, share changes alike |
| [Wikidata Lexemes](https://www.wikidata.org/wiki/Wikidata:Copyright) | CC0 (verified) | Coverage by language not obtained | None required; credit anyway |
| [Open Multilingual Wordnet](https://omwn.org/omw1.html) | Different per wordnet ([index.toml](https://raw.githubusercontent.com/omwn/omw-data/main/index.toml), verified) | en fr es it pt ar ja zh th ms. **No de, ko, ru, hi, tl** in the index. Thai is over 73,000 synsets | Below |

**EDRDG is the strictest on display.** Apps need the acknowledgement on an About or Sources screen; a launch screen alone is not enough. Web dictionaries need it on each screen that shows the data, such as a footer. Apps need a procedure for regular updates, and servers of web dictionaries should update at least monthly. Falling behind is described as a breach. Selling the software is allowed and its code need not be open.

**OMW licences:** Spanish and Italian MultiWordNet CC BY 3.0; ItalWordNet ODC-BY; Malay MIT; Chinese, Japanese and Thai "wordnet" licence; English the Princeton licence; Arabic CC BY-SA 3.0; Portuguese CC BY-SA; French WOLF CeCILL-C. The wordnet, MIT and CC BY entries are useful where share-alike is a problem. The English and Princeton definitions help find meanings but do not replace learner glosses. WOLD was not checked; it seems a poor fit because it is a loanword comparison database (general knowledge).

## Levels: official or community

- **CEFR:** [CEFRLex](https://cental.uclouvain.be/cefrlex/) covers fr, sv, en, nl, es and de, so only four of ours. It is graded from learner materials by researchers, not an official Council of Europe word list. It invites use "in your own projects", but **the page checked states no licence. Do not ship until cleared.**
- **HSK:** official lists exist. Study sites cite 11,092 words and a November 2025 syllabus that changes the 2021 lists ([secondary example](https://mandarinbean.com/new-hsk-vocabulary/)). The official document and reuse terms were not seen. [ivankra/hsk30](https://github.com/ivankra/hsk30) is reported as MIT but is a third-party copy; its licence may not bind the original publisher.
- **JLPT:** the organisers decided that publishing a vocabulary, kanji and grammar list was not necessarily appropriate ([official FAQ](https://www.jlpt.jp/e/faq/)). This was read through a search result because the site refused a direct connection. Any N5–N1 tags are community estimates or come from the old test.
- **TOPIK:** official list and licence **unverified**. Treat TOPIK-tagged downloads as community made until checked with the National Institute of Korean Language.
- Other languages: no official CEFR list checked. Use "common 500", "common 1,000" rather than a CEFR level.

## Tatoeba

[Tatoeba downloads](https://tatoeba.org/en/downloads) (verified): weekly, Saturdays. Text is CC BY 2.0 FR, with a separate CC0 file. Exports include sentence id, language and text. A links file pairs sentence and translation ids; the detailed file adds usernames. The CC0 file includes ids, not usernames. The audio file has licence and attribution URL fields, so filter audio row by row. Both the sentence and its translation need credit. Keep author ids because several authors may be involved, and check quality: these are contributor sentences.

## Build-time tools

Licences below are from GitHub repository metadata unless noted. A tool run at build time differs from the data it embeds: shipping its dictionary or model triggers that data's licence.

| Tool | Code licence | Note |
|---|---|---|
| [kuromoji.js](https://github.com/takuyaa/kuromoji.js) | Not detected by GitHub; believed Apache-2.0 (unverified) | Last push 2023; its IPADIC dictionary has its own notice (unverified) |
| [kuroshiro](https://github.com/hexenq/kuroshiro) | MIT | Active 2026 |
| [jieba](https://github.com/fxsjy/jieba) | MIT | Last push 2024 |
| [PyThaiNLP](https://github.com/PyThaiNLP/pythainlp) | Apache-2.0; README says data/models CC0 and CC BY 4.0 | Active; its [licence page](https://pythainlp.org/dev-docs/notes/license.html) was not read, so check each corpus |
| [spaCy](https://github.com/explosion/spaCy) | MIT | Each model licensed separately (check) |
| [Stanza](https://github.com/stanfordnlp/stanza) | GitHub says unclassified; believed Apache-2.0 (unverified) | Models trained on treebanks, some may be NC |
| [Simplemma](https://github.com/adbar/simplemma) | MIT | Data has ODbL, CC BY and CC BY-SA parts; mentions BY-NC-SA for Ancient Greek and Latin only. Small hi, ms and tl data |
| [CAMeL Tools](https://github.com/CAMeL-Lab/camel_tools) | MIT | Its Arabic databases are separate; calima-MSA style data may have other terms (unverified) |

## Per-language table

"Kaikki" = CC BY-SA/GFDL; "FW" = FrequencyWords, CC BY-SA 4.0; "wf" = wordfreq, CC BY-SA 4.0. Ratings are provisional.

| Lang | Frequency | Gloss | Licence | Rating and why |
|---|---|---|---|---|
| es | wf large | Kaikki; OMW check | BY-SA; BY | Good: large lists |
| fr | wf large | Kaikki | BY-SA | Good: large lists |
| de | wf large | Kaikki | BY-SA | Good, but no OMW; check compounds and separable verbs |
| it | wf large | Kaikki; OMW | BY-SA; BY | Good |
| pt | wf large | Kaikki | BY-SA | Good, but mark Brazil/Portugal differences |
| ar | wf large | Kaikki; OMW check | BY-SA | Ok: clitics, missing vowels and dialect/MSA mix need lemma work |
| ja | wf large | JMdict | BY-SA | Good glosses; tokenisation and EDRDG updates needed |
| zh | wf large | CC-CEDICT | BY-SA | Good; segmentation affects ranks |
| ko | FW or wf small | Kaikki | BY-SA | Ok: small wf list; particles and endings split words |
| ru | wf large | Kaikki | BY-SA | Good; lemmatise inflections |
| **hi** | wf large, FW check | Kaikki | BY-SA | **Ok/poor:** frequency fine on paper, no OMW entry, subtitle data and gloss depth untested; Simplemma data small |
| **th** | FW only | Kaikki; Thai OMW | BY-SA; wordnet | **Ok/poor:** no wf; no spaces, so subtitle ranks may be fragments. Re-segment with PyThaiNLP |
| **ms** | wf small, FW | Kaikki; Wordnet Bahasa (MIT) | BY-SA; MIT | **Poor/ok:** small data, Indonesian likely mixed in, tiny lemmatiser; native check essential |
| **tl** | wf small (fil), FW | Kaikki | BY-SA | **Poor:** small list, no OMW, verb affixes and English mixing; native check essential |
| en | wf large | Kaikki; Princeton/OMW | BY-SA; Princeton | Good, but English learners need glosses in their own language, which none of this provides fully |

Important: most glosses here are **in English**. They do not supply, for example, Thai meanings for an Arabic speaker. Use wordnet links or Tatoeba translations as candidates and have them checked.

## Three biggest legal risks

1. **Share-alike leakage.** Merging several BY-SA sources into lessons, or adding extra restrictions such as app DRM to data files, may conflict with the terms. Compatibility of versions matters too (Arabic OMW is 3.0; the Wiktionary version used was not confirmed). Mixing CC and Tatoeba text is workable, but keep provenance. Get legal advice before a paid launch.
2. **Missing credit or stale EDRDG data.** Splash-screen credit does not meet EDRDG's app rule, and a frozen APK needs a planned update route. Tatoeba credit must be kept for each sentence.
3. **Unclear upstream rights.** Subtitle and web-scraped frequency counts, copied HSK/JLPT/TOPIK lists, CEFRLex without visible terms, and treebank-trained models. A repackager's MIT label does not clear the original rights.

## Build-time approach

1. Pin raw inputs outside the app by version, date, URL, hash and licence. No live fetching from the app.
2. Filter Kaikki to needed entries. Join JMdict for ja and CC-CEDICT for zh. Keep source and entry id on every row.
3. Rank with wf where large; FW for th; compare both for ko, ms, tl and hi. Lemmatise, remove names and profanity, then have a speaker check the first 1,000. Store ranks as order, not claimed levels.
4. Attach only short Tatoeba sentences with id, author, licence and translation link. Skip audio unless its licence allows.
5. Emit separate per-language JSON under `CC BY-SA 4.0`, apart from code and original lessons. If legal review wants no share-alike, restrict a pilot to CC0 Lexemes, BY/MIT/wordnet-licence wordnets and CC0 Tatoeba.
6. Generate a Sources screen and licence file from the manifest. Fail the build if a row lacks source or licence, a source is NC/unknown, or the EDRDG snapshot is too old. Show in-card credit for JMdict on the web.
7. Start with es, fr, de, ja and zh. Hold ms, tl, th and hi until a native speaker has checked samples.

## Not verified

Per-language Kaikki, Lexeme and FrequencyWords sizes; CEFRLex terms; HSK official terms; TOPIK; kuromoji and Stanza licence files; model and dictionary data licences; direct JLPT page; WOLD.
