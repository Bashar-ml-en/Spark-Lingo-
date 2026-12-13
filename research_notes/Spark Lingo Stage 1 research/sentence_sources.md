# Human-made, licensed sentence and translation sources for Spark Lingo

Notes written 2026-12-07. All counts and licence quotes retrieved 2026-12-07 unless marked. Prior Tatoeba counts (2026-12-05/06) in `research_notes/Spark Lingo world class plan/languages_to_add.md` were re-checked today; differences are small (a few dozen sentences) and today's numbers are used below.

**Method.**
- Tatoeba: `paging.total` from `https://api.tatoeba.org/v1/sentences?sort=created&limit=1&showtrans=none&lang=XXX` plus `&trans:lang=eng&trans:is_direct=yes` (direct English) or `&has_audio=yes` (audio). Example: [Turkish direct-English](https://api.tatoeba.org/v1/sentences?sort=created&limit=1&showtrans=none&lang=tur&trans:lang=eng&trans:is_direct=yes).
- OPUS: `alignment_pairs` for en-xx from the OPUS API, e.g. [GlobalVoices en-*](https://opus.nlpl.eu/opusapi/?corpus=GlobalVoices&source=en&preprocessing=moses&version=latest), same for `corpus=TED2020`, `corpus=QED`, `corpus=Tatoeba`. These are aligned segment pairs, not checked translation pairs.
- No corpus was downloaded (owner rule).
- Tool failures: a safety-classifier outage blocked several fetches late in the session (Leipzig per-language download pages, the QED licence text itself, Oxford/Lexicala storage terms, LDC, Collins, Linguee, Wikibooks/Wikisource licence pages). Those are listed as gaps, not guessed.

---

## 1. Licence per layer (sentence text, translations, compilation), commercial use, attribution, share-alike

### Takeaway
Tatoeba (CC BY 2.0 FR, some CC0), Global Voices (CC BY 3.0), Common Voice text (CC0) and Leipzig download corpora (CC BY, compilation) all allow commercial use with attribution or no conditions at all, and none is share-alike. TED2020 (CC BY-NC-ND 4.0, commercial use needs a TED licence) and QED (research only, per QCRI) are not usable in a paid/commercial app without a deal. Dictionary APIs are paid licences whose terms on offline storage must be read before any purchase.

### Cited Findings

**Tatoeba**
- Sentence text: default licence "Creative Commons Attribution 2.0 France license (CC-BY 2.0 FR)"; contributors may choose CC0 per sentence. — [Tatoeba Terms of Use](https://tatoeba.org/en/terms_of_use)
- Translations: "a translation is generally considered a derivative work"; no separate licence; each translation is itself a sentence with its own licence and author. — [Tatoeba Terms of Use](https://tatoeba.org/en/terms_of_use)
- Attribution: CC BY requires citing the author; reusers must "quote the author of the sentence" and keep the licence with the content (section 6.5). No fixed format given. — [Tatoeba Terms of Use](https://tatoeba.org/en/terms_of_use)
- Compilation/database: no separate database licence is stated; "Our data is released under various Creative Commons licenses." — [Tatoeba Terms of Use](https://tatoeba.org/en/terms_of_use)
- Download files: "These files are released under CC BY 2.0 FR"; "A part of our sentences are also available under CC0 1.0" (separate CC0 export file); "Many of the Japanese and English sentences are from the Tanaka Corpus, which belongs to the public domain." — [Tatoeba Downloads](https://tatoeba.org/en/downloads)
- Audio: "The license covering an audio file is chosen by the contributor"; "If the license field is empty, you may not reuse the audio outside the Tatoeba project." `sentences_with_audio` export lists recorder, licence and attribution URL per clip. — [Tatoeba Downloads](https://tatoeba.org/en/downloads)
- API/automation: section 8.4 forbids automated use that "can overload and slow down our services"; no numeric rate limit published. — [Tatoeba Terms of Use](https://tatoeba.org/en/terms_of_use)

**Mozilla Common Voice (text side)**
- Sentences must be public domain / CC0: contributors declare they created the sentences and release them to the public domain, or took them from a public-domain source; CC-licensed text (BY, BY-SA) is not accepted. — [Common Voice FAQ](https://commonvoice.mozilla.org/en/faq) (page content not readable by fetch tool; claim relayed via search summary); [Mozilla Discourse: problems finding public domain sentences](https://discourse.mozilla.org/t/problems-finding-public-domain-sentences/34790/9)
- Known licence errors: community threads report non-public-domain sentences that slipped in (Japanese sentences from cartoons/games; Tatoeba sentences found incompatible because CC BY is not CC0). — [Mozilla Discourse: sentence collector copyright issues](https://discourse.mozilla.org/t/sentence-collector-copyright-issues/52767/12)
- Sentence Extractor uses "public domain data sources"; older imports may include "copyright-restricted text" that needs correcting. — [Common Voice SENTENCES.md](https://github.com/common-voice/common-voice/blob/main/docs/SENTENCES.md)

**Leipzig Corpora Collection (Wortschatz Leipzig)**
- Exact terms: "The data and applications provided by the project are protected by copyright. They are made available free of charge for private and scientific use under the Creative Commons licence CC BY-NC. Any use beyond the query options provided on the WWW, automated queries (except via our web services) and commercial use of the data are prohibited without the written consent of the project management. The text corpora offered for download are made available under the Creative Commons licence CC BY." — [Wortschatz Leipzig, Terms of Usage](https://wortschatz.uni-leipzig.de/en/usage) (read in browser 2026-12-07; the site sits behind an Anubis bot check)
- Underlying text: corpora are built from web crawling, Wikipedia and other text dumps (plus Bible texts). — [Goldhahn 2014 slides, Uni Leipzig](https://www.w3.org/community/ld4lt/wiki/images/a/a6/Unileipzig_mlode2014.pdf); [Goldhahn, Eckart & Quasthoff, LREC 2012](https://aclanthology.org/L12-1154/)
- Conflict/gap: the terms page licenses the download corpora as CC BY but says nothing about rights in the crawled newspaper/web sentences themselves. The project cannot grant rights it does not hold in third-party news text; the CC BY grant covers at most the project's own rights (selection, compilation). — inference from [Terms of Usage](https://wortschatz.uni-leipzig.de/en/usage)

**OPUS (compilation by J. Tiedemann; licences come from each source)**
- OPUS asks users to cite Tiedemann 2012 (LREC) "if you use any part of the corpus"; each subcorpus keeps its own source licence. — [OPUS GlobalVoices page](https://opus.nlpl.eu/legacy/GlobalVoices.php)
- **Global Voices**: OPUS describes it as "A parallel corpus of news stories from the web site Global Voices compiled and provided by CASMACAT", release v2018q4, 46 languages, 851 bitexts, 5.41M sentence fragments. — [OPUS GlobalVoices](https://opus.nlpl.eu/legacy/GlobalVoices.php)
  - Global Voices licence: "Creative Commons Attribution-Only license", CC BY 3.0; attribution = link to the original story + author's name, e.g. "This story by [author] originally appeared on Global Voices on [date]"; link to the licence and say if changes were made; covers anyone who will "share, republish or translate"; photos/video/audio from other creators excluded. — [Global Voices attribution policy](https://globalvoices.org/about/global-voices-attribution-policy/)
- **TED2020**: OPUS states "License: Please respect the TED Talks Usage Policy". — [OPUS TED2020](https://opus.nlpl.eu/legacy/TED2020.php)
  - TED Talks Usage Policy: "CC BY–NC–ND 4.0 International"; transcripts/subtitles usable under the same licence "only alongside the TED Talk video"; TED owns copyright in transcripts; commercial use (including courses and training material) needs a licence via TED@Work or the TED media request form; "We do not permit individuals and/or organizations to translate or dub outside of the official TED Translator community." — [TED Talks Usage Policy](https://www.ted.com/about/our-organization/our-policies-terms/ted-talks-usage-policy)
- **QED** (QCRI Educational Domain, subtitles of educational videos "collaboratively transcribed and translated over the AMARA web-based platform"): QCRI says the corpus is made public "for research purposes only"; OPUS states the compilers "do not own any of the text from which the data has been extracted"; copyright notice "Qatar Computing Research Institute. All rights reserved." Mirrors disagree (Hugging Face "other", TFDS "No known license"). — [QCRI QED page](https://alt.qcri.org/?p=1361); [OPUS QED](https://opus.nlpl.eu/QED/corpus/version/QED); [SEACrowd QED card](https://huggingface.co/datasets/SEACrowd/qed/blob/main/README.md) (all via search summary 2026-12-07; licence text itself not read)

**Wikibooks / Wikisource / open textbooks**
- Not researched in depth (tool outage). Wikimedia projects publish text under CC BY-SA (share-alike), so any sentence taken from them would carry SA obligations for the content file; Wikisource parallel texts are mostly literary/public-domain originals with volunteer translations of uneven size per language. No primary licence page was read today: treat as a gap, not a finding.

**Creative Commons guidance (share-alike, collections, attribution, databases)**
- "ShareAlike (SA), which requires adaptations of the material be released under the same license." — [CC FAQ](https://creativecommons.org/faq/)
- Collections: "You may choose a license for the collection, however this does not change the license applicable to the original material." NC material stays non-commercial inside a collection. — [CC FAQ](https://creativecommons.org/faq/)
- Adaptations: "the original CC license always applies to the material you are adapting even once adapted"; for SA material "your adapter's license must be the same license as the license on the material you are adapting"; ND licences "do not permit distribution of adaptations". Whether a use is an adaptation depends mainly on copyright law (only music synced to moving image is always an adaptation). — [CC FAQ](https://creativecommons.org/faq/)
- Attribution: "CC licenses have a flexible attribution requirement, so there is not necessarily one correct way to provide attribution"; may be done "in any reasonable manner"; you may satisfy it "by providing a link" to where attribution information is found; keep copyright notice, licence notice/link, disclaimer, URI; for licences before 4.0 the title is also required. — [CC FAQ](https://creativecommons.org/faq/)
- Databases: "Under 4.0, sui generis database rights are licensed alongside copyright, but the treatment in earlier versions of the license varies"; 3.0 unported and most ported licences "do not expressly license sui generis database rights". — [CC FAQ](https://creativecommons.org/faq/)
- DRM: streaming CC material through an app that applies DRM is not a breach unless you added the DRM yourself. — [CC FAQ](https://creativecommons.org/faq/)

**Paid licensors**
- **Oxford Dictionaries API**: relaunched from 9 January 2025 with two plans, "API Lite" and "Growing Business", "Our new plans start from £50 per month, billed annually"; Enterprise is custom-priced (quote); sandbox of 500 free calls. — [Oxford Dictionaries API updates](https://developer.oxforddictionaries.com/updates); [Oxford enterprise signup](https://developer.oxforddictionaries.com/signup-enterprise) (via search summary; page text not read). Offline storage/caching terms: not retrieved (gap).
- **Oxford Languages data licensing** (bulk dictionary data incl. bilingual): "One-off purchase, Yearly License, and Usage-based" models, custom quote. Price not public. — [Oxford Languages products](https://languages.oup.com/products/) (via search summary)
- **Lexicala API** (K Dictionaries): "quality lexical data covering 50 languages", offered on RapidAPI with a free trial; plan prices were not found on Lexicala's own pages. Price not public (as retrieved). — [Lexicala API documentation](https://api.lexicala.com/documentation/); [Lexicala news](https://lexicala.com/news/)
- **ELRA/ELDA catalogue**: has a "Pricing And User Licences" page and cart; the home page shows no prices or licence types; no parallel-corpus category visible. Price per resource not retrieved. — [ELRA Catalogue](https://catalogue.elra.info/en-us/)
- LDC: not researched (tool outage). Gap.
- Note: an "Example Sentences API" sold on oanor.com resells Tatoeba data (free tier, paid from €7.70/month); it adds no new human content. — [oanor.com Tatoeba API](https://www.oanor.com/api/tatoeba-api)

### Inferences
- **Share-alike is not triggered by any recommended source.** Tatoeba (CC BY / CC0), Global Voices (CC BY 3.0), Common Voice (CC0) and Leipzig downloads (CC BY) carry no SA term. If a BY-SA source were ever added (e.g. Wikibooks text, Wikipedia sentences), CC's own guidance limits SA to *adaptations* of the SA material: a content file containing BY-SA sentences (and edits of them) would have to stay BY-SA, but app code that merely displays a separate content file is, on CC's collection reasoning, a separate work under its own terms. CC does not explicitly address apps; treat that as a legal judgment for counsel, and keep any SA content in a separate, clearly licensed asset file.
- **Tatoeba translation layer**: because a translation is a derivative of its source sentence, a pair carries two authors (both must be credited) and two licence states (both CC BY 2.0 FR unless CC0). CC BY 2.0 predates 4.0, so the title requirement applies in principle; for single sentences the sentence ID/URL is a practical stand-in.
- **Practical attribution form for Tatoeba** (consistent with "reasonable manner" and "providing a link"): an in-app "Sentence credits" screen per sentence/pair: "Sentence #[id] by [username], Tatoeba (tatoeba.org/sentences/show/[id]), CC BY 2.0 FR" for both sides, plus a global statement linking the licence. Tatoeba requires author names, so the exported author field must be shipped with the content.
- **Leipzig**: even with a CC BY compilation, a commercial app shipping crawled news sentences would rely on rights the project does not hold; and the general data terms are CC BY-NC with "commercial use ... prohibited without the written consent". Not safe without written consent.
- **TED2020**: NC and ND and "only alongside the TED Talk video" exclude it for a commercial app. QED likely has similar constraints (Khan Academy/Coursera/TED sources) but this was not verified.

### Gaps
- QED licence text (QCRI page) not retrieved.
- Oxford/Lexicala/Collins/Linguee terms on storing example sentences offline inside an app were not read; prices beyond Oxford's "from £50/month" were not found. Collins and Linguee/DeepL were not researched (outage). LDC not researched.
- Common Voice official FAQ text could not be read directly; the CC0 requirement is from community/search summaries.

---

## 2. Human-made? Human translations? MT contamination?

### Takeaway
Tatoeba is the only candidate that is both human-written and human-translated at sentence level for all 28 languages. Global Voices and TED2020/QED translations are human (volunteer communities), but they are article/subtitle segments, automatically aligned. Common Voice and Leipzig are monolingual: no translations, so they cannot teach alone. Leipzig is crawled text with no human-authorship guarantee.

### Cited Findings
- Tatoeba guideline: "Do not add sentences generated by artificial intelligence" because it violates Tatoeba's purpose of "providing sentences generated directly by humans"; "Translate from a foreign language that you know well into your own native language or strongest language"; "The license for the Tatoeba Corpus doesn't allow adding sentences from copyrighted sources." The guideline page does not mention classic machine translation. — [Tatoeba guidelines](https://en.wiki.tatoeba.org/articles/show/guidelines)
- Tatoeba exports a file marking each sentence as original or as a translation (`sentences_base`), and links that distinguish direct from indirect translations (API `trans:is_direct`). — [Tatoeba Downloads](https://tatoeba.org/en/downloads); [API example](https://api.tatoeba.org/v1/sentences?sort=created&limit=1&showtrans=none&lang=tur&trans:lang=eng&trans:is_direct=yes)
- Common Voice: sentences are written by contributors in the Sentence Collector or extracted from public-domain sources (Wikipedia, Wikisource, books); the doc "doesn't mention translations". — [Common Voice SENTENCES.md](https://github.com/common-voice/common-voice/blob/main/docs/SENTENCES.md)
- TED: translations come only from "the official TED Translator community". — [TED Talks Usage Policy](https://www.ted.com/about/our-organization/our-policies-terms/ted-talks-usage-policy)
- Global Voices: the attribution policy does not say whether translations are by volunteers (it does not address the Lingua project). — [Global Voices attribution policy](https://globalvoices.org/about/global-voices-attribution-policy/)
- Leipzig: built from web crawls and dumps. — [Goldhahn 2014 slides](https://www.w3.org/community/ld4lt/wiki/images/a/a6/Unileipzig_mlode2014.pdf)
- OPUS alignments are automatic; OPUS labels its units "sentence fragments". — [OPUS GlobalVoices](https://opus.nlpl.eu/legacy/GlobalVoices.php)

### Inferences
- Under the app's hard rule (no machine-generated or machine-translated sentences, no sentence editing), **only Tatoeba can work alone**. Common Voice and Leipzig are monolingual pools and could only be added if a human translation came from elsewhere, which none of them provides.
- Global Voices translations are human but are news-article sentences, automatically aligned; misalignments would show as wrong glosses, and the app cannot fix them (no editing).
- Tatoeba's ban explicitly targets generative AI; classic MT is covered only implicitly ("generated directly by humans"). Some MT-assisted contributions may exist; there is no MT filter field in the exports.

### Gaps
- No peer-reviewed measurement of MT contamination in Tatoeba, Global Voices or TED2020 was retrieved (tool outage). A known study on machine-translated web text (Thompson et al. 2024) concerns web-crawled corpora, not these; not read.
- Global Voices Lingua translator process not verified from a primary page.

---

## 3. Quality control

### Takeaway
Tatoeba has the richest QC of the free sources: sentence ownership, native-speaker adoption of orphans, a two-week correction rule, per-sentence user reviews (-1/0/1) and self-reported skill levels in the exports. Common Voice requires two human up-votes per sentence but reviews readability, not translation. OPUS and Leipzig have no human sentence-level QC.

### Cited Findings
- Tatoeba: unowned sentences are "orphans"; adoption is a native speaker's "stamp of approval" and is limited to one's native language; owners asked to fix a sentence must "either make the change or leave a comment explaining why" within two weeks, otherwise a corpus maintainer may modify or delete it; do not change a correct sentence unless "100% sure it is wrong". — [Tatoeba guidelines](https://en.wiki.tatoeba.org/articles/show/guidelines)
- Tatoeba exports `users_sentences.csv` (review values -1, 0, 1; "still experimental") and `user_languages` (self-reported skill level per member), updated weekly. — [Tatoeba Downloads](https://tatoeba.org/en/downloads)
- Common Voice: "Each sentence requires at least two upvotes from human validation to be considered valid." — [Common Voice SENTENCES.md](https://github.com/common-voice/common-voice/blob/main/docs/SENTENCES.md); "If at least 2 out of 3 reviews are positive, the sentence will eventually be exported" — [Mozilla Discourse](https://discourse.mozilla.org/t/problems-finding-public-domain-sentences/34790/9)
- Common Voice known problems: community thread "Common Voice sentences are the opposite of common" (sentences unnatural/rare), plus copyright slips. — [Mozilla Discourse](https://discourse.mozilla.org/t/common-voice-sentences-are-the-opposite-of-common/52345); [Mozilla Discourse](https://discourse.mozilla.org/t/sentence-collector-copyright-issues/52767/12)

### Inferences
- A Spark Lingo import filter can be built from Tatoeba exports alone: keep pairs where both sentences are owned by a self-declared native speaker (`user_languages` level 5) and have no negative review. This is a selection, not an edit, so it respects the "never edit" rule.
- Turkish volume (750k) is likely concentrated among a few contributors (prior note); not verified here.

### Gaps
- No published error-rate study of Tatoeba was retrieved.

---

## 4. Size per language (fixed list)

### Takeaway
Tatoeba direct-English pairs exceed 4,000 (the proven floor of the live Malay course) in every listed language except Urdu (2,435). Global Voices adds human-translated news segments for about 21 of 28 languages, strongest in es/bn/ru/fr/it/el. TED2020/QED are large but unusable commercially. Common Voice (table further below) is large in some thin-Tatoeba languages but has no translations.

### Cited Findings
Retrieved 2026-12-07. Tatoeba columns from the [Tatoeba API](https://api.tatoeba.org/v1/sentences?sort=created&limit=1&showtrans=none&lang=tur) (filters above). OPUS columns = en-xx aligned pairs from the [OPUS API](https://opus.nlpl.eu/opusapi/?corpus=GlobalVoices&source=en&preprocessing=moses&version=latest) (GlobalVoices v2018q4, TED2020 v1, QED v2.0a). "—" = pair not listed by the OPUS API under that ISO code. Tatoeba codes used: zsm (Malay), cmn (Mandarin), swh (Swahili), pes (Persian); OPUS uses `fil` for Tagalog/Filipino in GlobalVoices and `zh_cn` in TED2020.

| ISO | Language | Tatoeba total | Tatoeba direct-eng | Tatoeba audio | GlobalVoices en-xx | TED2020 en-xx (NC-ND) | QED en-xx |
|---|---|---|---|---|---|---|---|
| ar | Arabic | 69,081 | 46,952 | 483 | 63,071 | 407,595 | 500,898 |
| de | German | 788,923 | 498,994 | 32,938 | 74,290 | 296,354 | 527,173 |
| en | English | 2,050,752 | n/a | 850,177 | n/a | n/a | n/a |
| es | Spanish | 447,202 | 262,248 | 119,413 | 380,619 | 416,846 | 1,115,444 |
| fr | French | 739,354 | 381,599 | 9,832 | 195,387 | 410,443 | 790,411 |
| hi | Hindi | 16,485 | 13,305 | 0 | 2,634 | 47,633 | 11,314 |
| it | Italian | 997,135 | 656,969 | 1,591 | 129,550 | 373,072 | 579,708 |
| ja | Japanese | 249,176 | 232,984 | 6,332 | — | 366,661 | 497,531 |
| ko | Korean | 16,028 | 10,751 | 0 | 9,382 | 399,414 | 509,584 |
| ms | Malay | 7,801 | 4,061 | 0 | — | 11,793 | 79,697 |
| pt | Portuguese | 446,347 | 281,784 | 20,957 | 92,029 | 328,791 | 432,285 |
| ru | Russian | 1,244,621 | 720,501 | 10,652 | 170,351 | 390,015 | 563,700 |
| th | Thai | 6,868 | 4,827 | 722 | — | 160,762 | 264,677 |
| tl | Tagalog | 79,749 | 38,315 | 0 | 2,742 (fil) | 1,201 (tl) / 3,423 (fil) | 3,092 (tl) / 42,864 (fil) |
| zh | Chinese (Mandarin) | 89,474 | 66,370 | 5,826 | — | 402,919 (zh_cn) | 13,123 |
| tr | Turkish | 750,755 | 661,198 | 1,141 | 7,838 | 378,033 | 482,964 |
| id | Indonesian | 28,488 | 22,227 | 1,754 | 16,043 | 165,059 | 274,581 |
| nl | Dutch | 201,789 | 148,808 | 9,039 | 42,847 | 319,969 | 411,366 |
| vi | Vietnamese | 33,334 | 22,198 | 0 | — | 326,417 | 338,024 |
| pl | Polish | 137,256 | 78,703 | 5,618 | 51,207 | 300,131 | 512,228 |
| uk | Ukrainian | 188,991 | 182,778 | 385 | — | 208,141 | 215,630 |
| bn | Bengali | 15,857 | 8,751 | 0 | 147,385 | 10,519 | 2,043 |
| sw | Swahili | 4,610 | 4,375 | 0 | 32,307 | 9,745 | — |
| sv | Swedish | 57,522 | 39,479 | 206 | 8,793 | 120,718 | 171,126 |
| el | Greek | 43,399 | 30,982 | 0 | 120,421 | 269,407 | 550,438 |
| he | Hebrew | 213,075 | 173,550 | 1,085 | 1,061 | 352,241 | 464,349 |
| fa | Persian | 31,992 | 8,292 | 0 | 10,321 | 304,889 | 16,106 |
| ur | Urdu | 2,852 | 2,435 | 0 | 4,103 | 15,755 | 19,053 |

- Cross-check: OPUS's own Tatoeba mirror (v2026-07-08) lists en-tr 686,483 and en-it 540,976 pairs — same order as the live API. — [OPUS API, corpus=Tatoeba](https://opus.nlpl.eu/opusapi/?corpus=Tatoeba&source=en&preprocessing=moses&version=latest)
- Tatoeba stats page cross-check (2026-12-06): 432 languages, 13,701,474 sentences. — [Tatoeba stats](https://tatoeba.org/en/stats/sentences_by_language)
- GlobalVoices totals: 46 languages, 851 bitexts, 100.74M tokens, 5.41M fragments. — [OPUS GlobalVoices](https://opus.nlpl.eu/legacy/GlobalVoices.php)

### Inferences
- Tatoeba audio is concentrated in en (850k), es (119k), de (33k), pt (21k); most target languages have little or none, so the app's TTS plan stays necessary.
- Global Voices "—" for ja, ms, th, vi, uk, zh may be due to other codes in OPUS (e.g. separate Chinese variants) rather than absence; not checked.

**Common Voice text side (monolingual, CC0, no translations)** — validated sentences per locale in release 27.0 (2026-09-11), from the official stats file [cv-corpus-27.0-2026-09-11.json](https://raw.githubusercontent.com/common-voice/cv-dataset/main/datasets/scripted-speech/cv-corpus-27.0-2026-09-11.json), retrieved 2026-12-07. Locale codes: sv-SE, zh-CN.

| ISO | CV validated sentences | CV unvalidated | CV validated hours |
|---|---|---|---|
| ar | 59,439 | 1,742,123 | 93.34 |
| de | 2,058,031 | 1,644 | 1,394.83 |
| en | 1,682,617 | 40,628 | 2,826.80 |
| es | 1,082,797 | 5,307 | 597.60 |
| fr | 1,661,012 | 156,440 | 1,108.28 |
| hi | 32,206 | 9,964 | 15.71 |
| it | 925,181 | 867 | 363.90 |
| ja | 44,606 | 6,946 | 372.60 |
| ko | 7,432 | 2,594 | 2.56 |
| ms | 306 | 4 | 0.22 |
| pt | 43,656 | 184 | 188.84 |
| ru | 48,002 | 311 | 256.80 |
| th | 64,491 | 121,702 | 173.36 |
| tl | absent | absent | absent |
| zh | 59,170 (zh-CN) | 1,021 | 240.11 |
| tr | 410,411 | 3,511 | 130.22 |
| id | 13,472 | 11,714 | 34.25 |
| nl | 260,921 | 10,518 | 126.51 |
| vi | 16,663 | 5,395 | 7.81 |
| pl | 230,314 | 23,565 | 177.02 |
| uk | 212,668 | 2,096 | 108.75 |
| bn | 562,833 | 94,113 | 54.39 |
| sw | 134,729 | 5,760 | 392.20 |
| sv | 26,893 (sv-SE) | 6,580 | 47.82 |
| el | 8,950 | 2,796 | 20.34 |
| he | 4,256 | 6,768 | 5.34 |
| fa | 58,854 | 296,137 | 373.15 |
| ur | 21,834 | 51,783 | 79.85 |

- Inference: Common Voice has large CC0 pools for sw (134,729), bn (562,833) and ur (21,834), exactly where Tatoeba is thinnest, but with no translations it cannot be used under the app's rules unless a human translation exists elsewhere (it does not in Common Voice).

### Gaps
- **Leipzig per-language corpus sizes**: download pages could not be read (Anubis + tool outage). The project creates normed corpora of 10K, 30K, 100K, 300K and 1M randomly selected sentences per source ([Wortschatz About, via search summary](https://wortschatz.informatik.uni-leipzig.de/en/about)).

---

## 5. Suitability for beginners

### Takeaway
Tatoeba sentences are short and everyday by design (the corpus grew from the Tanaka Corpus of example sentences) but are not graded; levels must be inferred (length, word frequency). Leipzig (news/web), Global Voices (news), TED/QED (talk subtitles) are not beginner material. Common Voice sentences are short (under 15 words) but chosen for reading aloud, and the community calls many of them uncommon.

### Cited Findings
- Tatoeba English/Japanese base is the Tanaka Corpus (public domain example sentences). — [Tatoeba Downloads](https://tatoeba.org/en/downloads)
- Common Voice sentences must be shorter than 15 words (FAQ, via search summary; another summary says 14). — [Common Voice FAQ](https://commonvoice.mozilla.org/en/faq)
- Common Voice community complaint that sentences are "the opposite of common". — [Mozilla Discourse](https://discourse.mozilla.org/t/common-voice-sentences-are-the-opposite-of-common/52345)
- Leipzig: random sentences from news/web/Wikipedia crawls. — [Goldhahn 2014 slides](https://www.w3.org/community/ld4lt/wiki/images/a/a6/Unileipzig_mlode2014.pdf)
- Global Voices: "news stories". — [OPUS GlobalVoices](https://opus.nlpl.eu/legacy/GlobalVoices.php)

### Inferences
- News sentences (Leipzig, Global Voices) are long, topical and full of names and dates: suitable at most for advanced reading, not for a beginner card app.

### Gaps
- No measured average sentence length per source was retrieved (no downloads allowed).

---

## 6. Practical access: API, bulk export, update frequency, limits

### Cited Findings
- Tatoeba: weekly exports "updated every Saturday at 6:30 a.m. (UTC)", custom pair exports on demand, files for sentences, links, CC0 subset, audio, reviews, user levels, tags. — [Tatoeba Downloads](https://tatoeba.org/en/downloads). REST API v1 at api.tatoeba.org; ToS forbids overloading automation. — [Tatoeba Terms of Use](https://tatoeba.org/en/terms_of_use)
- Common Voice: dataset releases quarterly-ish (27.0 on 2026-09-11; 26.0 on 2026-06-12; 25.0 on 2026-03-09). — [cv-dataset GitHub](https://github.com/common-voice/cv-dataset/tree/main/datasets/scripted-speech)
- Leipzig: downloads under CC BY; "automated queries (except via our web services)" prohibited; bot check on the site. — [Terms of Usage](https://wortschatz.uni-leipzig.de/en/usage)
- OPUS: JSON API and downloads per pair (Moses/TMX); GlobalVoices last release v2018q4 (no newer). — [OPUS GlobalVoices](https://opus.nlpl.eu/legacy/GlobalVoices.php)
- Oxford API: subscription from £50/month billed annually, 500-call sandbox. — [Oxford Dictionaries API updates](https://developer.oxforddictionaries.com/updates)

---

## 7. Recommendation

### Takeaway
**Recommended: Tatoeba alone**, imported from the weekly exports, filtered to direct translations by native-speaker owners with no negative reviews, with per-sentence attribution of both authors (CC BY 2.0 FR) or none needed for the CC0 subset. **Runner-up: Tatoeba plus Global Voices (CC BY 3.0) via OPUS** as an intermediate/advanced reading layer for languages where Global Voices is large (es, ru, fr, it, el, bn, ar, sw), crediting each story's author and link. TED2020/QED, Leipzig (commercial use needs written consent; crawled text) and Common Voice (no translations) are excluded as content sources.

### Cited Findings
- See sections 1–6.

### Inferences
**Attribution obligations of the recommendation (Tatoeba):**
1. Ship, for every sentence, its Tatoeba ID, author username and licence (CC BY 2.0 FR or CC0) in the content file. — [Terms of Use 6.5](https://tatoeba.org/en/terms_of_use)
2. In the app, a reachable "Sentence credits" view per card (a suggested form, not one Tatoeba prescribes): "[sentence] — #[id] by [user], Tatoeba, CC BY 2.0 FR" for the target sentence and its translation, each linked to `https://tatoeba.org/sentences/show/[id]`, plus a global "Content from Tatoeba (tatoeba.org), CC BY 2.0 FR" line linking the licence deed. Linking to a credits page is acceptable under CC's "providing a link" guidance. — [CC FAQ](https://creativecommons.org/faq/)
3. State that sentences are unmodified (the app never edits them), so no "changes made" notice is needed; if any selection/ordering is done, that is a collection, which CC says can carry its own licence without changing the sentences' licence. — [CC FAQ](https://creativecommons.org/faq/)
4. No share-alike: the app code and its content-file format can stay closed.
5. Audio from Tatoeba only where the `sentences_with_audio` licence field is filled; credit the recorder per clip. — [Tatoeba Downloads](https://tatoeba.org/en/downloads)

**Runner-up add-on obligations (Global Voices):** per segment or per article: "This story by [author] originally appeared on Global Voices on [date]" with links to the story and to CC BY 3.0; also cite OPUS (Tiedemann 2012). Exclude media. — [Global Voices attribution policy](https://globalvoices.org/about/global-voices-attribution-policy/); [OPUS](https://opus.nlpl.eu/legacy/GlobalVoices.php)

**Risk for the recommendation:** Urdu (2,435 direct-English) is below the Malay floor; Malay (4,061), Swahili (4,375) and Thai (4,827) are at the floor. For these, no other free, commercial-OK, human-translated, beginner-level source was found; a paid licence (Oxford/Lexicala bilingual example sentences) would need a written check that offline embedding is allowed, and prices are not public beyond Oxford's entry tier.

### Gaps
- Paid options were not priced or terms-checked in depth; contact vendors directly.
