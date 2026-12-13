# Human-made audio and word-level (gloss/lexicon) sources for Spark Lingo

Retrieval date for everything below: 2026-12-07 (live API calls ran 07:00-07:15 UTC). No datasets were downloaded; counts come from APIs and published stats files only. No file under `app/` or `content/*.json` was opened.

Language-code mapping used per source (one row per app language in every table):

| App code | Tatoeba (ISO 639-3) | Common Voice locale | Commons "Lingua Libre pronunciation-XXX" | Wikidata language item queried |
|---|---|---|---|---|
| ar | ara | ar | ara | Q13955 |
| de | deu | de | deu | Q188 |
| en | eng | en | eng | Q1860 |
| es | spa | es | spa | Q1321 |
| fr | fra | fr | fra | Q150 |
| hi | hin | hi | hin | Q1568 |
| it | ita | it | ita | Q652 |
| ja | jpn | ja | jpn | Q5287 |
| ko | kor | ko | kor | Q9176 |
| ms | zsm | ms | msa (zsm absent) | Q9237 |
| pt | por | pt | por | Q5146 |
| ru | rus | ru | rus | Q7737 |
| th | tha | th | tha | Q9217 |
| tl | tgl | (not in release) | tgl | Q34057 |
| zh | cmn | zh-CN (also zh-TW, zh-HK shown) | cmn (zho = 0) | Q7850 and Q727694 |
| tr | tur | tr | tur | Q256 |
| id | ind | id | ind | Q9240 |
| nl | nld | nl | nld | Q7411 |
| vi | vie | vi | vie | Q9199 |
| pl | pol | pl | pol | Q809 |
| uk | ukr | uk | ukr | Q8798 |
| bn | ben | bn | ben | Q9610 |
| sw | swh | sw | swa (swh absent) | Q7838 |
| sv | swe | sv-SE | swe | Q9027 |
| el | ell | el | ell | Q36510 |
| he | heb | he | heb | Q9288 |
| fa | pes | fa | fas (pes absent) | Q9168 |
| ur | urd | ur | urd | Q1617 |

## 1. Licence per layer, per-contributor variation, attribution, share-alike

### Takeaway
Licences differ by layer and, for Tatoeba and Commons/Lingua Libre audio, by contributor or file: every recording must carry its own licence and author record. Common Voice is the only audio source with one licence for all clips (CC0), but its current download terms (Mozilla Data Collective) were not readable. Every open gloss source (Wiktionary/Kaikki, CC-CEDICT, JMdict) is CC BY-SA. ShareAlike covers adaptations, not the whole app, but it bars added technical restrictions.

### Cited Findings

**Tatoeba (sentence text vs audio)**
- Sentence text default licence is CC BY 2.0 FR. The API returns a per-sentence `license` field (e.g. sentence 13093261: `"license":"CC BY 2.0 FR","owner":"arh"`). The API sentence object has no audio licence or audio author field. — [Tatoeba terms of use](https://tatoeba.org/en/terms_of_use); [API sentence 13093261](https://api.tatoeba.org/v1/sentences/13093261)
- Audio: "The BY mention is also the basic requirement for audio phrases". Audio "can be contributed under different Creative Commons licenses, involving other conditions", and "Exceptionally, audio sentences may be under other licenses than Creative Commons", for example when the contributor has not allowed use outside the site (s. 6.2). One licence covers all audio from the same contributor (s. 6.3). Some audio may be NonCommercial or NoDerivatives/SA (s. 6.5). — [Tatoeba terms of use, section 6](https://tatoeba.org/en/terms_of_use)
- The bulk file `sentences_with_audio.tar.bz2` has columns: sentence id, audio id, username, license, attribution URL. "If the license field is empty, you may not reuse the audio outside the Tatoeba project." Single audio files download from `https://tatoeba.org/audio/download/<audio id>`. — [Tatoeba downloads](https://tatoeba.org/en/downloads)
- So audio licence varies per contributor, and the attribution unit is per recording (username + attribution URL + licence).

**Mozilla Common Voice (audio, sentences, metadata)**
- Release 27.0 (2026-09-11) is the latest scripted-speech stats file in the official repo. — [cv-dataset/datasets/scripted-speech](https://github.com/common-voice/cv-dataset/tree/main/datasets/scripted-speech)
- Licence: the Mozilla Data Collective (MDC) listing for Common Voice Scripted Speech shows "License: CC0-1.0". The older HF dataset card (v9.0) lists Public Domain, CC-0. — [Mozilla Data Collective](https://datacollective.mozillafoundation.org/) (via search snippet); [HF common_voice_9_0](https://huggingface.co/datasets/mozilla-foundation/common_voice_9_0)
- Distribution moved: "Effective October 2025, Mozilla Common Voice datasets are now exclusively available through Mozilla Data Collective." Downloaders must create an MDC account and accept MDC's terms of service. — [HF common_voice_17_0 card](https://huggingface.co/datasets/mozilla-foundation/common_voice_17_0); [mozilla-foundation README](https://huggingface.co/spaces/mozilla-foundation/README/blob/main/README.md)
- Sentence layer: the CC0 status of Wikipedia-derived sentences was questioned on Mozilla Discourse; no answer found. — [Discourse: use of Wikipedia sentences](https://discourse.mozilla.org/t/use-of-wikipedia-sentences/134544)
- No per-recording attribution is needed under CC0 (no per-speaker licence).

**Lingua Libre / Wikimedia Commons word audio**
- Lingua Libre uploads recordings to Wikimedia Commons. Site content licence is listed as CC BY-SA 4.0. — [Wikipedia: Lingua Libre](https://en.wikipedia.org/wiki/Lingua_Libre); [Meta: Lingua Libre](https://meta.wikimedia.org/wiki/Lingua_Libre)
- Licences vary per speaker/file. A Commons API sample of 50 files per category (2026-12-07) gave: fra: 43 CC BY-SA 4.0, 6 CC0, 1 CC BY 4.0. pol: 45 CC0, 4 CC BY-SA 4.0, 1 CC BY 4.0. ara: 33 CC BY-SA 3.0, 8 CC BY 4.0, 5 CC BY-SA 4.0, 4 CC0. eng: 36 CC0, 14 CC BY-SA 4.0. All 200 were `audio/wav`. The Artist field reads "Speaker: <name> / Recorder: <name>". — [Commons API, categorymembers + extmetadata](https://commons.wikimedia.org/w/api.php?action=query&generator=categorymembers&gcmtitle=Category:Lingua_Libre_pronunciation-fra&gcmtype=file&gcmlimit=50&prop=imageinfo&iiprop=extmetadata|mime)
- Attribution unit: per file (speaker name + licence + Commons file link). The licence is chosen by the speaker, so it is consistent within a speaker in the sample, but this is not guaranteed.
- Lingua Libre's wiki moved: lingualibre.org/wiki/LinguaLibre:Stats now redirects (301) to archive.lingualibre.org, which did not respond. The last official totals: 1,250,000 recordings, 250 languages, 2,050 speakers by June 2024. Meta's undated figures: 1,400,000+ recordings, 315+ languages, 3,800+ speakers. — [lingualibre.org stats (search snippet)](https://lingualibre.org/wiki/LinguaLibre:Stats); [Meta: Lingua Libre](https://meta.wikimedia.org/wiki/Lingua_Libre)

**Shtooka**
- "every audio collection has a separate license, usually CC-BY", stated in each collection's README. Mirror collections are FLAC, about 144 to over 16,000 recordings each. — [Commons:Shtooka](https://c.enwp.org/wiki/Commons:Shtooka); [mirror of audio collections](https://fsi-languages.yojik.eu/audiocollections/audiocollections.html) (secondary; no README read)

**Forvo (commercial API)**
- The vendor pages api.forvo.com and api.forvo.com/plans-and-pricing failed (ECONNRESET twice). Third-party review figures, UNVERIFIED against the vendor: Non-Profit $2/month, 500 requests/day, no commercial use. Commercial Small Business $28.95/month, 10,000 requests/day, Forvo attribution required. Commercial Corporate: price not public, 100,000 requests/day, SLA, no attribution required. Each playback counts as a request. Audio links expire after 2 hours. Caching not allowed. Wikipedia gives the non-profit price as $2/year, which conflicts. — [positioniseverything review](https://www.positioniseverything.net/tools/forvo/); [Wikipedia: Forvo](https://en.wikipedia.org/wiki/Forvo)

**Gloss / lexicon layer**
- Kaikki.org (Wiktextract of English Wiktionary): "extracted on 2026-10-30 from the enwiktionary dump dated 2026-10-01". The data "is made available under the same licenses as Wiktionary - both CC-BY-SA and GFDL". — [kaikki.org/dictionary](https://kaikki.org/dictionary/)
- CC-CEDICT: "Creative Commons Attribution-ShareAlike 4.0 International License". 125,552 entries, last update 2026-12-06 07:40:29 GMT. — [MDBG CC-CEDICT page](https://www.mdbg.net/chinese/dictionary?page=cc-cedict)
- JMdict/EDICT: "made available under a Creative Commons Attribution-ShareAlike Licence (V4.0)". Older mirrors say V3.0. The EDRDG names URLs to credit and gives a sample line: "This publication has included material from the JMdict (EDICT, etc.) dictionary files in accordance with the licence provisions of the Electronic Dictionaries Research Group." Older copies for software ask for acknowledgement on screen or on an app start-up/about page. When mixed with other sources, a general acknowledgement is enough. — [EDRDG licence](https://www.edrdg.org/edrdg/license.html) (direct fetch timed out; wording via search snippets); [EDRDG sample](https://www.edrdg.org/edrdg/sample.html)
- Open Multilingual Wordnet 1.x licences per wordnet: Arabic AWN v2 CC BY-SA 3.0. Chinese (cmn, both), Japanese, Thai, Polish, Hebrew under "wordnet" (Princeton-style permissive). Indonesian/Malay Wordnet Bahasa MIT. Italian MultiWordNet CC BY 3.0. Spanish MCR CC BY 3.0 (no Spanish definitions). French WOLF CeCILL-C. Portuguese OpenWN-PT CC BY-SA. Swedish SALDO CC BY 3.0. Greek Apache 2.0. Persian "Free to use". Dutch not listed. — [omwn.org/omw1.html](https://omwn.org/omw1.html)
- wordfreq: code Apache. Some data files "may be redistributed under a Creative Commons Attribution-ShareAlike 4.0 license". "Wordfreq and code derived from it must credit the SUBTLEX authors". OpenSubtitles data "may be used with attribution to OpenSubtitles". Google Books Ngrams credit "would be appreciated". The project is sunset: data is "a snapshot of language usage through about 2021" and "unlikely to be updated again". — [rspeer/wordfreq README](https://github.com/rspeer/wordfreq)
- Wikidata Lexemes: CC0 is the Wikidata-wide licence (from prior knowledge; licensing page not fetched this session, so verify at [Wikidata:Licensing](https://www.wikidata.org/wiki/Wikidata:Licensing)).

**ShareAlike in a closed-source app (CC FAQ)**
- ShareAlike "requires adaptations of the material be released under the same license". It applies "only ... if a work is modified and if the work is shared publicly". — [CC FAQ](https://creativecommons.org/faq/)
- Collections: "CC licenses do not require the collection or the compilation itself to be made available under an SA license"; each included item keeps its own SA licence. — [CC FAQ](https://creativecommons.org/faq/)
- Licensees "may not place additional terms and conditions on the reuse of the work", including effective technological measures (DRM), without the licensor's express permission. Converting to a format that is hard to access, or one only some platforms read, "does not violate the restriction". — [CC FAQ](https://creativecommons.org/faq/)
- CC does not recommend CC licences for software. BY-SA 4.0 is one-way compatible with GPLv3. — [CC FAQ](https://creativecommons.org/faq/)
- All CC licences require attribution. Credit may be adapted to the medium. — [CC FAQ](https://creativecommons.org/faq/)

### Inferences
- An unmodified CC BY-SA recording or gloss file shipped as a separate asset inside a closed-source app is a collection use. The app code stays closed. The SA items (and any edited versions of them, e.g. glosses trimmed or merged into the app's own JSON) must stay under CC BY-SA and should be offered as a separate downloadable data file. Whether reshaping Kaikki/JMdict entries into a new schema is an "adaptation" (it most likely is) is a legal judgement, not answered by the FAQ.
- App-store DRM / encrypted asset bundles on SA or BY content could count as "effective technological measures". The FAQ's music-site example suggests that needs licensor permission. Unresolved: get legal advice, or ship CC-licensed assets unencrypted.
- Mixing licences inside one pack (CC0 + BY + BY-SA 3.0/4.0) works only if a per-file licence/author manifest ships with the pack.

### Gaps
- Common Voice terms page (commonvoice.mozilla.org/en/terms) renders only by JavaScript; the GitHub terms .ftl path returned 404. MDC terms of service were not read. Any extra MDC conditions on redistributing clips inside an app are unknown, and this blocks a firm "ship CV audio" recommendation.
- Forvo prices and the no-caching rule are from third-party reviews; the vendor page could not be reached.
- Exact current JMdict app-attribution wording (the direct fetch timed out).
- OMW gloss language (English definitions vs synset links only) per wordnet is not stated on the page.
- Shtooka per-collection README licences were not read.
- Paid licensed speech corpora (LDC, ELRA/ELDA, commercial data vendors) were not researched in this pass. No prices are given, and none should be estimated.

## 2. Human-made status and quality

### Takeaway
All candidates are human-made: audio recorded by volunteers, glosses written by Wiktionary/CEDICT/EDRDG editors. Common Voice is crowd-read speech with two-vote validation and documented noise, mispronunciation and wrong-language clips. Use it as a source of varied real voices, not as a clean model voice.

### Cited Findings
- Common Voice validation: a clip is valid "if an <audio,transcript> pair first receives two upvotes". Another paper describes it as "more than two up-votes"; the two wordings differ. — [Ardila et al., Common Voice paper, arXiv:1912.06670](https://arxiv.org/pdf/1912.06670); [arXiv:2210.06370](https://arxiv.org/pdf/2210.06370)
- The CV FAQ tells validators to reject clips that cannot be understood because of pronunciation or heavy background noise. Clips rejected by 2 people go to a separate subset. — [Common Voice FAQ (search snippet)](https://commonvoice.mozilla.org/en/faq)
- A TTS study on CV found background noise (mouse clicks, low-frequency noise, background speakers, music), mispronunciations of "unfamiliar" words, and clips in the wrong language. — [Can we use Common Voice to train a Multi-Speaker TTS system? arXiv:2210.06370](https://arxiv.org/pdf/2210.06370)
- A community script that flagged bad clips found that only "maybe 20-25%" of flagged clips were bad; the rest were "challenging accents". — [Mozilla Discourse: identifying bad clips](https://discourse.mozilla.org/t/identifying-bad-clips-in-dataset-releases/43474)
- Many CV locales have far fewer validated hours than total hours (bn 54.4 of 1,277.9 h, es 597.6 of 2,282.7 h; table in section 3). Most clips in those locales are unvalidated. — [cv-corpus-27.0 stats](https://raw.githubusercontent.com/common-voice/cv-dataset/main/datasets/scripted-speech/cv-corpus-27.0-2026-09-11.json)
- Lingua Libre's recording tool produces "clean, well cut, well named and apps-friendly audio files" uploaded to Commons. — [Meta: Lingua Libre](https://meta.wikimedia.org/wiki/Lingua_Libre)

### Inferences
- For a learner "model voice", Lingua Libre (single words, cut clean, named speaker) and Tatoeba (sentence audio, often from a few prolific native contributors) fit better than CV. CV needs per-clip curation (validated only, plus a manual listen) before any learner-facing use.
- Kaikki glosses are human-written Wiktionary text. Wiktextract parsing can still yield noisy or partial entries; spot-check them.

### Gaps
- No peer-reviewed evaluation was found of Tatoeba or Lingua Libre audio quality for learners.

## 3. Size per language (retrieved 2026-12-07)

### Takeaway
Human sentence audio is deep only for en, es, de, and moderately por/rus/fra/nld; many languages have zero Tatoeba audio. CV has many hours for most languages but none for tl and very little for ms, ko, he, vi. Lingua Libre word audio is strong for fr, en, pl, bn, ru, de, uk and thin elsewhere. English-glossed lexicon (Kaikki) exists for all 28.

### Cited Findings
Sources per column:
- Tatoeba with audio = `paging.total` from `https://api.tatoeba.org/v1/sentences?sort=created&limit=1&showtrans=none&lang=XXX&has_audio=yes`. Tatoeba all = same without has_audio. Counts sentences with at least one recording of any licence, including empty-licence (Tatoeba-only) audio. — [Tatoeba API](https://api.tatoeba.org/v1/sentences?sort=created&limit=1&showtrans=none&lang=eng&has_audio=yes)
- CV = Common Voice Scripted Speech release 27.0 (2026-09-11): validHrs / totalHrs / validated clips / users (distinct contributors). — [cv-corpus-27.0-2026-09-11.json](https://raw.githubusercontent.com/common-voice/cv-dataset/main/datasets/scripted-speech/cv-corpus-27.0-2026-09-11.json)
- LL = files in Commons `Category:Lingua_Libre_pronunciation-XXX` (categoryinfo). "absent" = the category does not exist under that code. "0" = the category exists but is empty; neither means no recordings, which may sit under another code. — [Commons API categoryinfo](https://commons.wikimedia.org/w/api.php?action=query&prop=categoryinfo&titles=Category:Lingua_Libre_pronunciation-fra)
- Kaikki = "senses" shown on kaikki.org for the language (English Wiktionary, so English glosses). These are senses, not headwords, and include form-of senses. — [kaikki.org/dictionary](https://kaikki.org/dictionary/)
- WD = Wikidata lexemes with `dct:language` = the QID in the mapping table (SPARQL, query.wikidata.org). Lexemes of any kind, not English-glossed senses. Very low counts (hi=1, zh=58, tl=58, th=31, vi=87) are probably QID artefacts (lexemes linked to another language item), not true coverage. — [Wikidata Query Service](https://query.wikidata.org/)

| Lang | Tatoeba sentences with audio / all | CV valid h / total h | CV validated clips | CV users | LL files | Kaikki senses | WD lexemes |
|---|---|---|---|---|---|---|---|
| ar | 483 / 69,081 | 93.3 / 158.3 | 80,696 | 1,679 | 13,805 | 256,920 | 85,926 |
| de | 32,938 / 788,923 | 1,394.8 / 1,491.9 | 953,365 | 20,558 | 26,364 | 634,188 | 241,998 |
| en | 850,177 / 2,050,752 | 2,826.8 / 3,795.9 | 1,929,854 | 100,546 | 111,402 | 1,795,048 | 125,475 |
| es | 119,413 / 447,202 | 597.6 / 2,282.7 | 440,794 | 26,960 | 19,187 | 879,175 | 68,385 |
| fr | 9,832 / 739,354 | 1,108.3 / 1,217.4 | 792,011 | 21,116 | 439,861 | 460,826 | 31,540 |
| hi | 0 / 16,485 | 15.7 / 26.7 | 11,203 | 485 | 3,431 | 58,698 | 1 (QID Q1568, likely artefact) |
| it | 1,591 / 997,135 | 363.9 / 430.5 | 240,628 | 7,350 | 12,640 | 720,157 | 65,133 |
| ja | 6,332 / 249,176 | 372.6 / 726.2 | 300,315 | 7,852 | 6,371 | 237,987 | 31,153 |
| ko | 0 / 16,028 | 2.6 / 10.4 | 1,773 | 213 | 1,024 | 82,555 | 1,310 |
| ms | 0 / 7,801 (zsm) | 0.2 / 4.0 | 129 | 57 | 2,415 (msa) | 22,460 | 5,166 |
| pt | 20,957 / 446,347 | 188.8 / 230.4 | 162,350 | 3,860 | 10,098 | 527,775 | 80,517 |
| ru | 10,652 / 1,244,621 | 256.8 / 293.1 | 178,296 | 3,767 | 34,481 | 493,243 | 102,399 |
| th | 722 / 6,868 | 173.4 / 427.1 | 148,823 | 7,997 | 289 | 27,854 | 31 |
| tl | 0 / 79,749 | not in release 27.0 | – | – | 3,642 | 57,063 | 58 |
| zh | 5,826 / 89,474 (cmn) | zh-CN 240.1 / 1,075.0 (zh-TW 79.9 / 131.7; zh-HK 108.6 / 143.4) | zh-CN 190,406 | zh-CN 7,601 | 4,112 (cmn); zho 0 | 392,965 | 58 (Q7850); 4,504 (Q727694) |
| tr | 1,141 / 750,755 | 130.2 / 135.8 | 121,612 | 1,840 | 7,441 | 60,762 | 2,184 |
| id | 1,754 / 28,488 | 34.2 / 67.5 | 30,901 | 678 | 7,104 | 57,372 | 20,886 |
| nl | 9,039 / 201,789 | 126.5 / 141.3 | 104,120 | 1,892 | 1,841 | 190,953 | 4,381 |
| vi | 0 / 33,334 | 7.8 / 23.0 | 7,013 | 419 | 3,160 | 62,555 | 87 |
| pl | 5,618 / 137,256 | 177.0 / 189.0 | 139,352 | 3,477 | 98,587 | 267,966 | 3,690 |
| uk | 385 / 188,991 | 108.8 / 121.4 | 84,371 | 1,181 | 27,397 | 82,051 | 16,317 |
| bn | 0 / 15,857 | 54.4 / 1,277.9 | 44,795 | 23,019 | 68,272 | 16,050 | 11,853 |
| sw | 0 / 4,610 (swh) | 392.2 / 1,064.9 | 269,140 | 1,525 | 102 (swa); swh absent | 24,496 | 292 |
| sv | 206 / 57,522 | sv-SE 47.8 / 56.2 | 42,785 | 891 | 9,797 | 347,823 | 58,607 |
| el | 0 / 43,399 | 20.3 / 34.0 | 17,653 | 456 | 0 (ell category empty) | 112,999 | 43,333 |
| he | 1,085 / 213,075 | 5.3 / 7.2 | 4,189 | 60 | 3,632 | 23,978 | 29,626 |
| fa | 0 / 31,992 (pes) | 373.1 / 431.4 | 341,785 | 4,668 | 4,261 (fas); pes absent | 28,272 | 16,857 |
| ur | 0 / 2,852 | 79.8 / 295.0 | 67,940 | 506 | 490 | 18,106 | 0 (no row returned for Q1617) |

Note on ur WD: 29 language items were queried and 28 rows came back. Q1617 (Urdu) returned no row, which in a GROUP BY count means zero lexemes linked to that item. That could also be a QID artefact.

- Other dated totals: CC-CEDICT 125,552 entries (2026-12-06). Lingua Libre 1,250,000 recordings by June 2024 (official). — [MDBG](https://www.mdbg.net/chinese/dictionary?page=cc-cedict); [lingualibre stats snippet](https://lingualibre.org/wiki/LinguaLibre:Stats)

### Inferences
- Tatoeba audio is the only sentence-aligned human audio. It is useful (thousands or more sentences) for en, es, de, pt, ru, fr, nld, ja, cmn, pol. Usable counts after removing NC/ND/empty-licence rows are lower and unknown until `sentences_with_audio` is filtered.
- CV can add sentence audio for many languages (fa, sw, th, tr, uk, pl, ar), but those are CV's own sentences, not Tatoeba's, so they pair with a different sentence set.

### Gaps
- Usable (commercial, licensed) Tatoeba audio counts per language need the `sentences_with_audio` CSV licence column, which needs a download. Not done, per the brief.
- Lingua Libre per-language speaker counts (LanguagesGallery tool not fetched). The archived stats page did not load.
- Wikidata lexeme counts for hi/zh/tl/th/vi/ur need re-querying with alternative language QIDs.
- CV `users` counts contributors, possibly including people who only validated; the JSON does not define the field. Treat it as an upper bound on speakers.

## 4. Privacy and consent (Common Voice)

### Takeaway
CV is CC0 but gated: downloaders agree "to not attempt to determine the identity of speakers". Redistribution inside an app is not visibly restricted, but the current MDC terms were not read.

### Cited Findings
- HF gate and v9.0 card: "You agree to not attempt to determine the identity of speakers in the Common Voice dataset." — [HF common_voice_9_0](https://huggingface.co/datasets/mozilla-foundation/common_voice_9_0)
- Mozilla staff repeated this clause on Discourse for speaker-ID use and pointed to other datasets. — [Discourse: speaker IDs](https://discourse.mozilla.org/t/speaker-ids-for-speaker-identification-model/114358)
- Mozilla de-identifies demographic data before release. — [TensorFlow Datasets: common_voice](https://www.tensorflow.org/datasets/catalog/common_voice) (search snippet)

### Inferences
- If CV clips ship in the app: do not show client_id, age, gender or accent next to clips, and do not link clips to any speaker profile. A per-clip CV id is enough for provenance.
- Lingua Libre and Tatoeba are the opposite: their licences require the speaker or username to be credited.

### Gaps
- MDC terms of service text (possible download-only or redistribution conditions).

## 5. Practical access, formats, pack size

### Takeaway
Tatoeba: per-audio download URLs plus a bulk licence CSV. Lingua Libre: WAV files on Commons through the MediaWiki API with per-file extmetadata. CV: account-gated bulk download from MDC. Forvo: online streaming only, no caching. Glosses: Kaikki JSONL per language, CC-CEDICT and JMdict as single files.

### Cited Findings
- Tatoeba: `https://tatoeba.org/audio/download/<audio id>`; bulk `sentences_with_audio.tar.bz2` with licence column. — [Tatoeba downloads](https://tatoeba.org/en/downloads)
- Lingua Libre files are WAV (all 200 sampled are `audio/wav`). Licence and author come from the Commons `imageinfo` extmetadata (`LicenseShortName`, `Artist`). — [Commons API](https://commons.wikimedia.org/w/api.php)
- Common Voice is available only through Mozilla Data Collective since October 2025 (account + ToS). — [HF common_voice_17_0](https://huggingface.co/datasets/mozilla-foundation/common_voice_17_0)
- Forvo audio links expire after 2 hours and caching is not allowed (third-party, unverified). — [positioniseverything review](https://www.positioniseverything.net/tools/forvo/)
- Shtooka collections are FLAC. — [mirror](https://fsi-languages.yojik.eu/audiocollections/audiocollections.html)

### Inferences
- WAV/FLAC must be transcoded (e.g. Opus/AAC mono) for offline packs. Transcoding is a format change; the CC FAQ says format conversion alone does not break the technological-measures rule. Whether it is an "adaptation" for SA is not stated; keep the original licence on each file either way.
- Forvo's no-caching term (if confirmed) rules it out for offline packs and makes cost scale with plays.

### Gaps
- Pack size per language was not measured (no downloads).

## 6. Recommendation (inference, built on licence-verified facts only)

### Takeaway
Audio: Tatoeba sentence audio filtered to commercial-OK licences (CC BY / CC BY-SA / CC0; drop NC, ND and empty) where it exists, plus Lingua Libre word audio filtered to the same licences. Hold Common Voice until the MDC terms are read. Glosses: Kaikki (English Wiktionary) for all 28, with CC-CEDICT (zh) and JMdict (ja) as stronger options, all CC BY-SA. Device TTS carries listening wherever human audio is thin.

### Cited Findings
- Licence facts are as cited in sections 1-5 above (Tatoeba terms s. 6; Tatoeba downloads; Commons extmetadata sample; kaikki.org; MDBG; EDRDG; CC FAQ).

### Inferences
- **Attribution obligations if adopted:**
  - Tatoeba sentences: CC BY 2.0 FR, credit the sentence owner (username) + link to the sentence. — [terms](https://tatoeba.org/en/terms_of_use)
  - Tatoeba audio: per-recording username + licence + the CSV's attribution URL. Exclude empty-licence rows. Exclude NC rows (the app has a paid tier). Exclude ND rows if any transcoding or trimming is done. Treat BY-SA audio as SA.
  - Lingua Libre/Commons: per file "Speaker name, licence (e.g. CC BY-SA 4.0), Commons file URL". SA files stay SA. CC0 files need no credit, but crediting them is good practice.
  - Kaikki/Wiktionary: CC BY-SA (and GFDL). Credit "Wiktionary contributors" with links to the entry pages (or a general Wiktionary + Kaikki credit). The gloss file is an adaptation, so ship it as a separate CC BY-SA data file that users can get.
  - CC-CEDICT: CC BY-SA 4.0, credit CC-CEDICT/MDBG.
  - JMdict: CC BY-SA 4.0, EDRDG acknowledgement (sample wording above) on an about/credits screen. Confirm the current app clause.
  - wordfreq (if used for ranking): CC BY-SA 4.0 data, credit SUBTLEX authors, OpenSubtitles, (Google Books Ngrams). The data is frozen at about 2021.
  - Add a Credits/Licences screen and a per-file manifest in every audio pack. Do not encrypt CC assets (DRM point).
- **Common Voice:** usable later as CC0 extra voices (no attribution) for languages with no Tatoeba audio, after (a) reading the MDC ToS, (b) using validated clips only plus a manual listen, (c) showing no speaker metadata.
- **Forvo:** not suitable for offline packs (no caching, per unverified third-party terms). Pricing is unconfirmed.
- **Languages where human sentence audio is too thin, so device TTS must carry listening** (Tatoeba with-audio < 1,000 sentences, before licence filtering): **hi (0), ko (0), ms (0), tl (0), vi (0), bn (0), sw (0), el (0), fa (0), ur (0), ar (483), th (722), uk (385), sv (206)**. Borderline (1,000-2,000): it (1,591), tr (1,141), id (1,754), he (1,085). For these, word-level Lingua Libre audio still helps in bn (68,272), uk (27,397), ar (13,805), sv (9,797), tr (7,441), id (7,104). It is very thin for th (289), ur (490), sw (102 under swa), el (0 under ell).

### Gaps
- Final usable counts after licence filtering are unknown (they need the Tatoeba CSV and Commons per-file licences per language).
- Paid speech corpora were not compared.
