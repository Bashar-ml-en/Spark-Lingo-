# Build on Tatoeba, launch ten languages, ship FSRS-6

Spark Lingo should take its sentences and translations from **Tatoeba alone**. It is the only free source that is human-written, human-translated sentence by sentence, allowed in a paid app, and free of share-alike terms. Tatoeba audio and Lingua Libre word audio should be added only where each clip's own licence allows commercial use. Glosses should come from Kaikki (English Wiktionary), with CC-CEDICT for Chinese and JMdict for Japanese, all shipped as a separate CC BY-SA data file. Device voices must carry listening wherever human audio is thin, so this report re-scores 27 languages with voices weighted heaviest (35%). The recommended launch set is **English plus ten languages: Spanish, Portuguese, French, German, Italian, Russian, Turkish, Japanese, Mandarin and Indonesian**, each taught in both directions. Every one has a system voice on both Android and iOS. Tagalog, Swahili, Urdu and Persian fall to the bottom of the ranking: each has no device voice on one of the two platforms, and none of them has more than 39,000 Tatoeba pairs. The engine should use **FSRS-6**, the 21-parameter version that three official implementations share, tested against py-fsrs v6.3.4's published vectors. FSRS-7 is under a month old as a default, and its default parameters already disagree between official sources. Each engine element below has a label. **Evidence-backed** means there is direct research or an official source for it. **Bet to measure** means the evidence comes from another field, so the feature ships with a named measurement. Each element also has an honest number with a sample floor. The report ends with decision packages for the owner.

## Only Tatoeba is human-made, translated and safe for a paid app

The app has two hard rules: no machine-generated or machine-translated sentences, and no edits to sentences. Together they remove almost every candidate source. Common Voice text is CC0 and large, but it is monolingual, with no translations ([Common Voice SENTENCES.md](https://github.com/common-voice/common-voice/blob/main/docs/SENTENCES.md)). The Leipzig corpora are crawled news and web text. Its general data terms are CC BY-NC, and commercial use is "prohibited without the written consent of the project management" ([Wortschatz Leipzig terms](https://wortschatz.uni-leipzig.de/en/usage)). TED2020 is **CC BY-NC-ND 4.0**, may be used "only alongside the TED Talk video", and needs a TED licence for commercial courses ([TED Talks Usage Policy](https://www.ted.com/about/our-organization/our-policies-terms/ted-talks-usage-policy)). QED is released "for research purposes only" ([QCRI QED page](https://alt.qcri.org/?p=1361)). Global Voices is human-translated and **CC BY 3.0**, which allows commercial use ([Global Voices attribution policy](https://globalvoices.org/about/global-voices-attribution-policy/)). But its segments are news-article fragments, aligned by machine ([OPUS GlobalVoices](https://opus.nlpl.eu/legacy/GlobalVoices.php)), and its last release was v2018q4. Long, topical news sentences do not suit a beginner card app. A misaligned pair would also show a wrong meaning that the app is not allowed to fix.

Tatoeba passes on every count, with two limits that should be stated plainly. Its sentence licence is **CC BY 2.0 FR**, and some sentences are CC0. Reuse requires citing the author. The association says it is "not generally opposed" to commercial use ([Tatoeba Terms of Use](https://tatoeba.org/en/terms_of_use)). There is no share-alike term, so the app code and content format can stay closed. A translation counts as a derivative work, so each pair has **two authors to credit** ([Terms of Use](https://tatoeba.org/en/terms_of_use)). The guidelines ban AI-generated sentences and ask contributors to translate into their native or strongest language ([Tatoeba guidelines](https://en.wiki.tatoeba.org/articles/show/guidelines)). The first limit: classic machine translation is banned only by implication. No MT flag exists in the exports, and no study has measured MT contamination in Tatoeba. The second limit: no published error-rate study of Tatoeba was found. The weekly exports still allow an honest quality filter that selects and never edits. Keep only **direct** translations ([API `trans:is_direct`](https://api.tatoeba.org/v1/sentences?sort=created&limit=1&showtrans=none&lang=tur&trans:lang=eng&trans:is_direct=yes)), owned by members who declare themselves native speakers in `user_languages`, with no negative review in `users_sentences.csv` ([Tatoeba Downloads](https://tatoeba.org/en/downloads)). The exports are refreshed every Saturday. The terms forbid automated use that overloads the service, so the app should import the weekly files and should not call the API at run time.

### Audio licences vary per clip, so every clip needs its own record

Human audio is where the licences get tricky. Tatoeba audio licences "are chosen by the contributor". They may carry non-commercial, no-derivatives, share-alike or Tatoeba-only conditions. "If the license field is empty, you may not reuse the audio outside the Tatoeba project" ([Tatoeba Downloads](https://tatoeba.org/en/downloads); [Terms s. 6](https://tatoeba.org/en/terms_of_use)). Because the app has a paid tier, it must drop NC, ND (the app transcodes audio) and empty-licence rows. It must also credit the recorder and the licence for every clip. Lingua Libre word recordings on Wikimedia Commons also vary by file. A 50-file sample of French gave **43 CC BY-SA 4.0, 6 CC0 and 1 CC BY 4.0**. Polish was mostly CC0 ([Commons API sample](https://commons.wikimedia.org/w/api.php?action=query&generator=categorymembers&gcmtitle=Category:Lingua_Libre_pronunciation-fra&gcmtype=file&gcmlimit=50&prop=imageinfo&iiprop=extmetadata|mime)). Common Voice audio is CC0. Since October 2025 it has been available only through Mozilla Data Collective, behind an account and terms of service ([HF common_voice_17_0 card](https://huggingface.co/datasets/mozilla-foundation/common_voice_17_0)). Those terms could not be read, so Common Voice should be **on hold**, not adopted. Its clips also include background noise, misread words and clips in the wrong language ([arXiv:2210.06370](https://arxiv.org/pdf/2210.06370)), so each clip would need a manual listen. Forvo is ruled out for offline packs. Third-party reviews say it bans caching and its audio links expire after 2 hours, though the vendor page could not be reached to confirm this ([review](https://www.positioniseverything.net/tools/forvo/)).

Every open gloss source is **CC BY-SA**: Kaikki/Wiktionary ([kaikki.org](https://kaikki.org/dictionary/)), CC-CEDICT with 125,552 entries ([MDBG](https://www.mdbg.net/chinese/dictionary?page=cc-cedict)) and JMdict ([EDRDG licence](https://www.edrdg.org/edrdg/license.html)). Creative Commons says share-alike binds adaptations, not the collection they sit in ([CC FAQ](https://creativecommons.org/faq/)). In practice, the app code stays closed. A gloss file reshaped from Kaikki is very likely an adaptation, so it stays CC BY-SA and should be offered as a separate download. Whether that reshaping legally counts as an adaptation is for counsel, not research, to decide. The same FAQ bars added "effective technological measures" on CC material. So CC assets should not ship encrypted.

| Source | Licence | Commercial | Attribution | Share-alike | Human-made / translated | Fit |
|---|---|---|---|---|---|---|
| Tatoeba sentences | CC BY 2.0 FR, some CC0 ([terms](https://tatoeba.org/en/terms_of_use)) | Yes | Author of each sentence, both sides of a pair | No | Yes / yes, per sentence | **Core** |
| Tatoeba audio | Per contributor ([downloads](https://tatoeba.org/en/downloads)) | Only BY, BY-SA, CC0 rows | Recorder + licence + URL per clip | BY-SA rows only | Yes | Filtered add-on |
| Lingua Libre (Commons) | Per file: CC0, BY, BY-SA ([sample](https://commons.wikimedia.org/w/api.php?action=query&generator=categorymembers&gcmtitle=Category:Lingua_Libre_pronunciation-fra&gcmtype=file&gcmlimit=50&prop=imageinfo&iiprop=extmetadata|mime)) | Yes | Speaker + licence + file link | BY-SA files | Yes (words) | Word audio |
| Kaikki / CC-CEDICT / JMdict | CC BY-SA ([kaikki](https://kaikki.org/dictionary/), [MDBG](https://www.mdbg.net/chinese/dictionary?page=cc-cedict), [EDRDG](https://www.edrdg.org/edrdg/license.html)) | Yes | Wiktionary / CEDICT / EDRDG credit | **Yes**: separate file | Yes (glosses) | Glosses |
| Global Voices (OPUS) | CC BY 3.0 ([policy](https://globalvoices.org/about/global-voices-attribution-policy/)) | Yes | Story author, date, link | No | Human, machine-aligned | Advanced reading only |
| Common Voice | CC0, gated by MDC terms ([HF card](https://huggingface.co/datasets/mozilla-foundation/common_voice_17_0)) | Unclear until terms read | None | No | Yes, no translations | **Hold** |
| Leipzig | CC BY-NC data; CC BY downloads ([terms](https://wortschatz.uni-leipzig.de/en/usage)) | No, without written consent | | | Crawled | Exclude |
| TED2020 / QED | CC BY-NC-ND / research only ([TED](https://www.ted.com/about/our-organization/our-policies-terms/ted-talks-usage-policy), [QCRI](https://alt.qcri.org/?p=1361)) | No | | | Human, aligned | Exclude |
| Oxford / Lexicala | Paid; Oxford "from £50 per month" ([Oxford API](https://developer.oxforddictionaries.com/updates)) | Licence | Per contract | | Yes | Only if offline-storage terms allow |

### Depth per language: text is broad, human audio is not

The live Tatoeba counts on 2026-12-07 show how wide the text pool is and how narrow the audio pool is. **Turkish has 661,198 direct English pairs** and Indonesian has 22,227 ([Turkish API query](https://api.tatoeba.org/v1/sentences?sort=created&limit=1&showtrans=none&lang=tur&trans:lang=eng&trans:is_direct=yes)). English has 850,177 sentences with audio. Spanish has 119,413, German 32,938 and Dutch 9,039. Ten candidate languages have **zero**, Hindi among them ([Tatoeba API, has_audio](https://api.tatoeba.org/v1/sentences?sort=created&limit=1&showtrans=none&lang=eng&has_audio=yes)). The audio counts include clips that cannot be reused. The real usable numbers will be known only once the `sentences_with_audio` licence column is filtered, which needs a download. Kaikki has English-glossed senses for every candidate, from 16,050 for Bengali to 879,175 for Spanish ([kaikki.org](https://kaikki.org/dictionary/)).

| Lang | Tatoeba direct-English pairs | Tatoeba sentences with audio | Lingua Libre files | Kaikki senses |
|---|---|---|---|---|
| es | 262,248 | 119,413 | 19,187 | 879,175 |
| pt | 281,784 | 20,957 | 10,098 | 527,775 |
| fr | 381,599 | 9,832 | 439,861 | 460,826 |
| de | 498,994 | 32,938 | 26,364 | 634,188 |
| it | 656,969 | 1,591 | 12,640 | 720,157 |
| ru | 720,501 | 10,652 | 34,481 | 493,243 |
| tr | 661,198 | 1,141 | 7,441 | 60,762 |
| ja | 232,984 | 6,332 | 6,371 | 237,987 |
| zh (cmn) | 66,370 | 5,826 | 4,112 | 392,965 |
| id | 22,227 | 1,754 | 7,104 | 57,372 |
| nl | 148,808 | 9,039 | 1,841 | 190,953 |
| ar | 46,952 | 483 | 13,805 | 256,920 |
| hi | 13,305 | 0 | 3,431 | 58,698 |
| ko | 10,751 | 0 | 1,024 | 82,555 |
| sv | 39,479 | 206 | 9,797 | 347,823 |
| vi | 22,198 | 0 | 3,160 | 62,555 |
| uk | 182,778 | 385 | 27,397 | 82,051 |
| pl | 78,703 | 5,618 | 98,587 | 267,966 |
| ms (zsm) | 4,061 | 0 | 2,415 | 22,460 |
| el | 30,982 | 0 | 0 | 112,999 |
| he | 173,550 | 1,085 | 3,632 | 23,978 |
| th | 4,827 | 722 | 289 | 27,854 |
| bn | 8,751 | 0 | 68,272 | 16,050 |
| tl | 38,315 | 0 | 3,642 | 57,063 |
| sw | 4,375 | 0 | 102 | 24,496 |
| fa (pes) | 8,292 | 0 | 4,261 | 28,272 |
| ur | 2,435 | 0 | 490 | 18,106 |

Sources: [Tatoeba API](https://api.tatoeba.org/v1/sentences?sort=created&limit=1&showtrans=none&lang=tur), [Commons categoryinfo](https://commons.wikimedia.org/w/api.php?action=query&prop=categoryinfo&titles=Category:Lingua_Libre_pronunciation-fra), [kaikki.org](https://kaikki.org/dictionary/), all retrieved 2026-12-07.

## Device voices decide the launch set more than demand does

Most target languages have little or no human audio. That puts device text-to-speech in charge of listening. A language with no voice on one platform therefore cannot offer a full course there. The gaps do not match between platforms. Google's Android TTS list includes Filipino, Swahili and Urdu, but **not Hebrew or Persian** ([Google TalkBack languages](https://support.google.com/accessibility/android/answer/11101402?hl=en)). Readium's device data still shows Google Hebrew voices with offline IDs, so Hebrew on Android is "likely, verify on device" ([readium/speech json](https://github.com/readium/speech/tree/main/json)). iOS covers Hebrew and Farsi. It has **no voice and no dictation for Tagalog, Swahili or Urdu**, and no dictation for Bengali or Persian ([Apple iOS Feature Availability](https://www.apple.com/ios/feature-availability/)). iOS on-device dictation also leaves out Hindi, Polish, Ukrainian, Greek and Indonesian, so speaking checks in those languages need a network on iOS (same source). One conflict is unresolved. Apple's VoiceOver list omits Arabic, yet Readium lists iOS Arabic voices, and Apple lists Arabic for on-device dictation. Arabic on iOS is therefore probably fine, but it is not confirmed. Android publishes no per-language list of offline speech recognition, so the app must test each language at run time. Open speech_to_text issues report on-device mode failing offline on both platforms ([issue 643](https://github.com/csdcorp/speech_to_text/issues/643); [issue 349](https://github.com/csdcorp/speech_to_text/issues/349)).

Open fallback voices close only some gaps. Piper has MIT-licensed Urdu voices and CC0 Persian voices, but no Tagalog or Malay voice. Its Turkish, Hindi, Thai, Japanese and Korean voices are non-commercial ([rhasspy/piper-voices](https://huggingface.co/rhasspy/piper-voices/resolve/main/voices.json)). Meta's MMS-TTS is CC BY-NC 4.0 ([facebook/mms-tts](https://huggingface.co/facebook/mms-tts)). Piper usually depends on espeak-ng, which is GPL. That licence was not checked, and bundling a TTS engine would be a stack change that needs the owner's approval. So no fallback voice is part of the launch plan.

### The scoring, with weights the owner can change

Each language is scored from 1 to 5 on five criteria. The score is Σ(weight × score) ÷ 5, giving a total out of 100. Here is what each criterion measures:

- **T** is demand as a target language, based on Duolingo's 2024 and 2025 rankings ([DL25](https://blog.duolingo.com/2025-duolingo-language-report/); [DL24](https://blog.duolingo.com/2024-duolingo-language-report/)).
- **E** is demand for "English for speakers of X". It combines the speaker base, from Ethnologue 2026 via [Wikipedia](https://en.wikipedia.org/wiki/List_of_languages_by_total_number_of_speakers), with gaps in what competitors offer.
- **L** is learnability for English speakers. It uses the FSI category ([Wikibooks reproduction of FSI](https://en.wikibooks.org/wiki/Language_Learning_Difficulty_for_English_Speakers)) and the script burden.
- **C** is content depth: direct English pairs in Tatoeba. ≥100k scores 5, 30–100k scores 4, 10–30k scores 3, 4–10k scores 2, and under 4k scores 1.
- **V** is device voices. A voice on both platforms plus iOS on-device dictation scores 5. Voices on both platforms with iOS dictation online only, or the Arabic listing unresolved, scores 4. A voice on both platforms but one partial or unverified scores 3. No voice on one platform scores 1.

The T, E and L scores are judgements from the cited evidence, not measurements. The default weights are **T 15, E 15, L 10, C 25, V 35**.

| Rank | Lang | T | E | L | C | V | Score (default) | Score (English-for-X heavy: T10 E30 L10 C25 V25) |
|---|---|---|---|---|---|---|---|---|
| 1 | Spanish | 5 | 5 | 5 | 5 | 5 | 100 | 100 |
| 2 | Portuguese | 4 | 4 | 5 | 5 | 5 | 94 | 92 |
| 3 | French | 5 | 3 | 5 | 5 | 5 | 94 | 88 |
| 4 | German | 5 | 3 | 4 | 5 | 5 | 92 | 86 |
| 5 | Italian | 4 | 2 | 5 | 5 | 5 | 88 | 80 |
| 6 | Russian | 3 | 4 | 3 | 5 | 5 | 87 | 86 |
| 7 | **Turkish** (owner pick) | 3 | 3 | 4 | 5 | 5 | 86 | 82 |
| 8 | Japanese | 5 | 3 | 1 | 5 | 5 | 86 | 80 |
| 9 | Mandarin | 4 | 5 | 1 | 4 | 5 | 84 | 85 |
| 10 | Dutch | 2 | 2 | 5 | 5 | 5 | 82 | 76 |
| 11 | Hindi | 4 | 5 | 3 | 3 | 4 | 76 | 79 |
| 12 | Arabic | 3 | 5 | 2 | 4 | 4 | 76 | 80 |
| 13 | Korean | 5 | 2 | 2 | 3 | 5 | 75 | 66 |
| 14 | Swedish | 2 | 1 | 5 | 4 | 5 | 74 | 65 |
| 15 | **Indonesian** (owner pick) | 2 | 5 | 5 | 3 | 4 | 74 | 79 |
| 16 | Vietnamese | 2 | 4 | 2 | 3 | 5 | 72 | 72 |
| 17 | Ukrainian | 2 | 2 | 3 | 5 | 4 | 71 | 67 |
| 18 | Malay | 1 | 3 | 5 | 2 | 5 | 67 | 65 |
| 19 | Polish | 2 | 2 | 3 | 4 | 4 | 66 | 62 |
| 20 | Greek | 1 | 2 | 3 | 4 | 4 | 63 | 60 |
| 21 | Thai | 1 | 3 | 1 | 2 | 5 | 59 | 57 |
| 22 | Hebrew | 2 | 1 | 2 | 5 | 3 | 59 | 54 |
| 23 | Bengali | 1 | 5 | 3 | 2 | 3 | 55 | 63 |
| 24 | Tagalog | 1 | 4 | 4 | 4 | 1 | 50 | 59 |
| 25 | Swahili | 2 | 3 | 5 | 2 | 1 | 42 | 47 |
| 26 | Urdu | 1 | 5 | 2 | 1 | 1 | 34 | 46 |
| 27 | Persian | 1 | 3 | 2 | 2 | 1 | 33 | 39 |

The top nine do not change between the two weightings. Shifting weight toward English-for-X lifts Arabic, Hindi and Indonesian into the low 80s and high 70s, and drops Korean and Swedish. Indonesian ranks 15th under the default weights and 11th under the English-for-X weights. Its case rests on 255 million speakers, 177 million of them second-language speakers ([Ethnologue via Wikipedia](https://en.wikipedia.org/wiki/List_of_languages_by_total_number_of_speakers)), and on FSI Category II. So the owner's pick fits the evidence on the English-for-Indonesian side more than on the learn-Indonesian side. The "gap" languages have real unmet demand. Duolingo has no English course for speakers of Urdu, Persian, Swahili or Malay ([Happily Ever Travels list, secondary](https://happilyevertravels.com/all-duolingo-languages-courses/)), and Urdu alone has 246 million speakers. But device voices and content depth put these languages in a later wave. The main blockers are no iOS voice (Urdu, Swahili), no Android voice (Persian) and only 2,435 Urdu pairs.

**Recommended launch set (Bet to measure on demand; evidence-backed on content and voices):** English plus Spanish, Portuguese, French, German, Italian, Russian, Turkish, Japanese, Mandarin and Indonesian. Each is taught in both directions: learn X from English, and English for speakers of X. Dutch is left out even though it ranks 10th. Its demand signal is the weakest of the top ten (T 2, E 2), and Dutch speakers already know English well. Japanese and Mandarin add work: their text has no spaces, so word tiles need segmentation shipped with the content ([ICU boundary analysis](https://unicode-org.github.io/icu/userguide/boundaryanalysis/)). Mandarin also needs pinyin. The recommended set has no right-to-left script. Every "English for speakers of X" course also needs the full interface translated into X, so the size of the language set also sets the size of the translation work.

**Later set, in order:** Dutch, Arabic, Hindi and Korean go in the next wave. Arabic brings right-to-left text and needs the iOS voice confirmed. Hindi needs conjunct shaping, and iOS dictation works online only. Korean has 10,751 pairs and no Tatoeba audio. Then Swedish, Vietnamese, Ukrainian, Polish, Malay, Greek, Thai and Hebrew follow. Hebrew waits until the Android voice is checked on a device. Bengali, Tagalog, Swahili, Urdu and Persian are **held** until each has a commercially licensed voice on both platforms. Urdu also needs a second human-translated source, because 2,435 pairs is too few for a full course.

## The engine: seven elements, each with an honest number

The engine's main tools are retrieval and spacing. The remaining elements are design choices, and each has its own way of being measured. Every number shown to a learner follows three rules. It has a numerator, a denominator and a time window. It is hidden until a minimum sample exists. And it comes with one line saying what it does not mean. First-exposure multiple choice and guess-first answers never count toward accuracy.

### Recall-first cards: produce before the reveal

**Principle: evidence-backed. Format ladder: bet to measure.** Testing beats restudying with g = 0.50, rising to about 0.69 when the gap before the test is longer than a day ([Rowland 2014](https://pubmed.ncbi.nlm.nih.gov/25150680/)). In a small L2 study, productive retrieval beat receptive retrieval on productive tests ([Yanagisawa 2016](https://www.jstage.jst.go.jp/article/katejournal/30/0/30_11/_article)). Spaced retrieval helps only after enough earlier successful retrievals ([NSF PAR 10620812](https://par.nsf.gov/servlets/purl/10620812)). That supports a short receptive first exposure. Here is how the app applies this. On first exposure the learner hears and sees the item with its meaning and answers one multiple-choice question. On every later meeting the cue is in the learner's language or is audio, and the learner must build, type or say the target before the reveal. No study compares tiles, typing and speaking as L2 retrieval formats, so the rule "two tile successes, then typing" is a bet. The honest number is **"Recall accuracy, last 7 days"**. It counts first-try correct productive attempts out of all productive attempts. It is shown per format and only after 20 attempts, and it is labelled "not a fluency measure". "Words you can produce" counts items produced unaided at least once more than a day after first exposure, with no lapse since. Do not build: multiple choice as the main review format, or a "words learned" count of cards merely seen.

### Prompt-before-reveal feedback: locate, one retry, then reveal

**Mechanism: evidence-backed. App form: bet to measure.** Corrective feedback has a medium effect that lasts over time ([Li 2010](https://researchspace.auckland.ac.nz/handle/2292/24985?show=full)). Prompts beat recasts, meaning simply restating the correct answer, for self-correction ([Lyster & Saito 2010](https://resolve.cambridge.org/core/journals/studies-in-second-language-acquisition/article/oral-feedback-in-classroom-sla/4999EE1C8379B2BF026B148EAF373CA1)). But that evidence comes from spoken classroom feedback. Computer-mediated written feedback shows large effects that vary widely between studies, d = 1.21 ([JECR 2022](https://journals.sagepub.com/doi/abs/10.1177/07356331211064066)). Few studies compare immediate and delayed feedback directly ([Frontiers 2023](https://www.frontiersin.org/articles/10.3389/fpsyg.2023.1026174)). Here is what the app does on a wrong answer. It marks the first wrong word without showing the answer and allows one retry. Then it reveals the Tatoeba answer, plus a short "why" only if a human wrote a note for that pattern. Hints (first letter, then the key word) are given only on request. The honest number is **"Fixed on retry"**: retries correct out of first attempts wrong over 30 days, shown after 10 errors. For FSRS grading, a first-try success counts as a pass. A success after a retry or hint never counts as Good. Do not build: unlimited retries graded as correct, auto-written grammar explanations, or a "score %" per lesson.

### FSRS-6 spacing with published test vectors

**Spacing: evidence-backed. FSRS as a learning-outcome booster: not shown.** Spacing has a medium-to-large effect on L2 learning. Longer spacing wins on delayed tests, and equal and expanding schedules perform the same ([Kim & Webb 2022](https://api.openalex.org/works/doi:10.1111/lang.12479)). In real classrooms the effect is smaller, g = 0.20 ([Ruitenburg et al. 2026](https://api.openalex.org/works/doi:10.1007/s10648-026-10225-5)). FSRS predicts recall better than Duolingo's HLR on about 10,000 Anki users. With per-user parameters, the log loss is 0.3460 for FSRS-6, 0.3401 for FSRS-7 and 0.4694 for HLR. FSRS-7 with *default* parameters scores 0.3620, worse than fitted FSRS-6 ([srs-benchmark README](https://github.com/open-spaced-repetition/srs-benchmark/blob/57c0b0700c8a63cc7b68ffb9c8270271db8fd021/README.md)). This benchmark measures how accurately the model predicts recall on flashcards. It does not measure language gains. No controlled study of FSRS on learner proficiency was found.

**Use FSRS-6 (21 parameters).** Its default parameter array is identical in py-fsrs v6.3.4, ts-fsrs v6.0.1 and fsrs-rs v7.0.0. The array starts `[0.212, 1.2931, 2.3065, 8.2956, …]` and ends with decay w20 = 0.1542 ([py-fsrs scheduler.py](https://github.com/open-spaced-repetition/py-fsrs/blob/v6.3.4/fsrs/scheduler.py)). Its intervals come from a closed-form formula in whole days. FSRS-7 has 34 parameters and needs a numerical solver. It became the default in fsrs-rs only on 2026-11-10, and the benchmark README lists a different FSRS-7 array from the one in the code ([fsrs-rs v7.0.0](https://github.com/open-spaced-repetition/fsrs-rs/blob/v7.0.0/src/inference_v7.rs)). Write the engine from the py-fsrs formulas. Do not depend on pub.dev `fsrs` 2.0.1: it has no verified publisher, and it ships an older default array with decay 0.2, so it fails the reference vectors ([dart-fsrs lib/fsrs.dart](https://github.com/open-spaced-repetition/dart-fsrs/blob/cd3df9cc5e3021be4940fa2c7b9aa46ce99a565b/test/basic_test.dart)).

The reference vectors come from [py-fsrs v6.3.4 tests/test_basic.py](https://github.com/open-spaced-repetition/py-fsrs/blob/v6.3.4/tests/test_basic.py) and are cross-checked in [ts-fsrs FSRS-6.test.ts](https://github.com/open-spaced-repetition/ts-fsrs/blob/v6.0.1/packages/fsrs/src/legacy/__tests__/FSRS-6.test.ts):

- First review sets initial stability to **0.212, 1.2931, 2.3065, 8.2956** and difficulty to **6.4133, 5.11217071, 2.11810397, 1**, for Again, Hard, Good and Easy.
- Again, then Good five times, at gaps of 0, 0, 1, 3, 8 and 21 days, gives **S ≈ 53.62691 and D ≈ 6.3574867**. With w17 to w19 set to zero, it gives **53.335106**.
- The interval history `[0, 2, 11, 46, 163, 498, 0, 0, 2, 4, 7, 12, 21]` holds with fuzz off and py-fsrs's learning steps of 1 minute and 10 minutes.
- Stability never drops below 0.001 over 1,000 Again reviews.
- Ten Easy reviews give D = 1.

Keep the MIT notice for py-fsrs in the licences screen ([LICENSE](https://github.com/open-spaced-repetition/py-fsrs/blob/v6.3.4/LICENSE)). Store raw review logs so the app can move to FSRS-7 or fitted parameters later. Per-user fitting needs about 512 reviews in py-fsrs ([optimizer.py](https://github.com/open-spaced-repetition/py-fsrs/blob/v6.3.4/fsrs/optimizer.py)), and no Dart optimizer exists. So launch uses the default parameters. Ship desired retention at 0.90. The Anki manual warns that workload "increases very quickly" above 90% ([Anki manual](https://docs.ankiweb.net/deck-options.html)). Do not present retention to the learner as "you will remember 90%".

### Forgiving weekly rhythm

**Avoiding loss framing: evidence-informed. Weekly rhythm beating a daily streak: bet to measure.** Missing one day "did not materially affect" habit formation, and habits took 66 days on average, ranging from 18 to 254 ([Lally 2010 via UCL](https://www.ucl.ac.uk/news/2009/aug/how-long-does-it-take-form-habit)). Losses weigh about twice as much as gains, λ = 1.955 ([Brown et al. 2024](https://www.aeaweb.org/doi/10.1257/jel.20221698)). The UK CMA names time pressure as harmful "choice pressure" ([CMA paper](https://assets.publishing.service.gov.uk/media/624c27c68fa8f527710aaf58/Online_choice_architecture_discussion_paper.pdf)). Duolingo's own A/B tests show small gains from its streak features. For example, separating the daily goal from the streak raised Day-14 retention by 3.3% ([Duolingo blog](https://blog.duolingo.com/improving-the-streak)). That is company data, not a comparison with a weekly target. Here is what the app does. The learner picks a target of 3 to 7 days a week and a time for the reminder. Unfilled days stay neutral. Rest days are automatic, never bought or earned. The reminder fires once, and the app never nags after a missed day. The honest numbers are **"Days practised this week: X of target"**, "weeks on rhythm" with both the best and the current run, and "days practised in the last 66". Do not build: loss-framed streaks, countdowns, paid streak repair, leagues or "21 days to a habit".

### Can-do checks paired with a task

**Evidence-backed.** CEFR "I can" descriptors are the Council of Europe's validated, scaled framework ([CEFR Companion Volume](https://rm.coe.int/16809ea0d4)). Learners' self-assessments correlate only moderately with their measured performance, r = .466 across 67 studies ([Li & Zhang 2021](https://eld.bl.uk/catalog/100119085133_0x000001)), and lower-level learners tend to overestimate ([Language Teaching review](https://www.cambridge.org:443/core/services/aop-cambridge-core/content/view/00D73BD54F6227D484297EEAB8F51BC0/S0261444822000489a.pdf/selfassessment_in_second_language_learning.pdf)). Here is what the app does. At the end of a unit it shows 1 to 3 concrete statements and asks "Yes / Not yet". It then runs a 3 to 5 item task on Tatoeba sentences from the unit that the learner has not seen. Both results show side by side: "You said yes. Task: 4 of 5." The wording is "content aligned to A1 can-do goals", never "you are A1". The honest numbers are the task score (X of N, first try, no hints), the self-rating in the learner's own words, and a "matches" calibration count shown after 5 units. Do not build level badges or placement from self-rating alone.

### Reading at about 95% known words

**Evidence-backed for English as a second language. Bet to measure elsewhere.** At 95% coverage, readers reach minimal comprehension with support. Independent reading needs about 98% ([Laufer & Ravenhorst-Kalovski 2010](https://scholarspace.manoa.hawaii.edu/items/eaead47e-853e-4797-ba6f-596df150c1d7/full); [Hu & Nation 2000](https://scholarspace.manoa.hawaii.edu/items/dfe724c0-c66f-4afe-9164-d6c6a59585d4/full)). Comprehension rises roughly in a straight line with coverage, with no cliff ([Schmitt et al. 2011](https://www.lextutor.ca/cover/papers/schmitt_etal_2011.pdf)). A 2023 replication could not fully reproduce Hu & Nation ([Kremmel et al.](https://eprints.lancs.ac.uk/id/eprint/210922)). The broad word family is a poor counting unit; the lemma, or "flemma", is better ([Brown et al. 2022](https://eld.bl.uk/catalog/100156647547_0x000001)). No validated threshold exists for Japanese, Chinese, Turkish or Indonesian. Here is what the app does. Story shelves of Tatoeba sentence sets unlock at 95% coverage, and shelves at 98% are labelled "easy read". Audio plays by default, and the learner can tap a word for its gloss. For Turkish and Indonesian, a word counts as known only if its stem and every productive affix on it are known. Japanese and Chinese use segmentation shipped with the content. A **"known word"** is a unit with a successful review more than a day after first exposure and a current retrievability of at least 0.8, and the screen states this definition. Coverage is shown as a percentage, not as pass or fail. Do not build: "you can read 80% of newspapers" claims, or graded readers written by AI.

### Speaking checks at word and sound level only

**ASR feedback on individual sounds and multi-voice listening training: evidence-backed. Device ASR on learner speech: bet to measure.** Feedback from speech recognition (ASR) improved individual sounds with g = 0.69, while effects on intonation were small ([Ngo & Chen 2024](https://www.cambridge.org/core/journals/recall/article/effectiveness-of-automatic-speech-recognition-in-eslefl-pronunciation-a-metaanalysis/A915444CF252B61D14961D2FE733822D)). Listening training with many voices (HVPT) gave g = 0.67 against a control group across 79 studies, and the gains lasted ([Uchihara et al. 2025](https://resolve.cambridge.org/core/services/aop-cambridge-core/content/view/6ABB8C1F32D88D53EA8D05A4565E76F6/S0272263125100879a.pdf/high-variability-phonetic-training-hvpt-a-meta-analysis-of-l2-perceptual-training-studies.pdf)). The average error rate of a recogniser hides worse accuracy for low-level learners ([arXiv 2510.10738](https://arxiv.org/html/2510.10738v1)). No accuracy data was found for device recognisers on non-native speech in any launch language. Here is what the app does. It shows which target words the phone's recogniser caught, with the line "the recogniser did not catch X", never "you mispronounced X". The learner can replay their own recording beside the model audio. A "which did you hear?" minimal-pair drill rotates every available device voice. The honest numbers are **"Recognised N of M words"**, captioned "by your phone's recogniser; it can miss correct speech", and "heard correctly X of N" per sound contrast, shown when N is at least 10. Do not build: pronunciation percentages, intonation scores or blocking progress when the recogniser fails. An "I said it, skip" button is always available.

## What is still unknown

Four gaps could change the plan. First, the usable amount of Tatoeba audio after licence filtering is unknown for every language. It needs the `sentences_with_audio` download. Second, Mozilla Data Collective's terms decide whether Common Voice's large CC0 pools for Swahili, Persian and Urdu can ever ship. Third, two device-voice questions need a real phone: Hebrew on Android and Arabic on iOS. Offline speech recognition on Android needs the same check for every launch language. Fourth, whether reshaping Kaikki entries is a share-alike adaptation, and whether app-store packaging counts as a technological restriction, are questions for counsel ([CC FAQ](https://creativecommons.org/faq/)). Two Turkish questions also matter. Tatoeba's Turkish volume may come from a handful of contributors, and no coverage threshold exists for agglutinative languages, so Turkish reading shelves are a bet even though Turkish content is deep.

## Conclusion

The rebuild changes the question from "which languages can we keep?" to "which languages can we teach well on both phones?". Device voices answer that more sharply than demand does. The ten recommended languages are not the most underserved. They are the ones where human sentences, human translations and a system voice on both platforms all exist today, so every honest number the engine shows rests on content and audio the app can actually deliver. The underserved languages (Urdu, Persian, Swahili, Bengali, Tagalog) are where Spark Lingo could later stand apart. They first need a commercially licensed voice on both platforms and, for Urdu, a second human-translated source. That makes them a sourcing project, not a launch-day choice. On the engine side, the main lesson is restraint. Choose FSRS-6 for its reproducibility rather than its benchmark edge. Report recognition, not pronunciation. And treat coverage as a gradient, not a gate.

## Decisions for the owner

**1. Content source package** (recommended first)

| Option | What ships | Attribution duty (one line) |
|---|---|---|
| **A. Tatoeba + filtered audio + open glosses** (recommended) | Tatoeba sentences (direct, native-owner, no negative review); Tatoeba audio and Lingua Libre word audio limited to CC0/BY/BY-SA clips; Kaikki glosses, plus CC-CEDICT (zh) and JMdict (ja) | Credit both sentence authors and ID with CC BY 2.0 FR, each clip's recorder and licence, and Wiktionary/CEDICT/EDRDG; offer the gloss file as a separate CC BY-SA download; no encryption of CC assets |
| B. Tatoeba text + filtered Tatoeba audio only | No gloss file; meaning only at sentence level; device voices elsewhere | Credit both sentence authors and ID with CC BY 2.0 FR, and each clip's recorder and licence; no share-alike duty at all |
| C. Option A + Global Voices reading layer | Adds human-translated news segments (CC BY 3.0) as advanced reading for es, fr, ru, it, ar | As A, plus "story by [author], Global Voices, [date]" with a link, and an OPUS citation, per segment |

**2. Launch languages** (English is the hub; "both directions" means learn X from English, and English for speakers of X)

| Option | Languages | Courses |
|---|---|---|
| **Recommended (10)** | Spanish, Portuguese, French, German, Italian, Russian, Turkish, Japanese, Mandarin, Indonesian; both directions each | 20 |
| Smaller (6) | Spanish, Portuguese, French, German, Turkish, Indonesian; both directions each; Latin script only, no segmentation or right-to-left text | 12 |
| Larger (14) | Recommended + Dutch, Arabic, Hindi, Korean; both directions each; adds right-to-left text (Arabic), conjunct shaping (Hindi), Arabic iOS voice to confirm | 28 |

**3. FSRS version**

| Option | Meaning |
|---|---|
| **FSRS-6 now, raw logs stored** (recommended) | 21 parameters, closed-form intervals, py-fsrs vectors; FSRS-7 can be added later from the same logs |
| FSRS-7 now | 34 parameters, numerical solver, newer and better fitted on Anki data; defaults differ across official sources |

**4. Common Voice audio**

| Option | Meaning |
|---|---|
| **Hold until Mozilla Data Collective terms are read** (recommended) | No Common Voice clips at launch; revisit for languages with no Tatoeba audio |
| Drop it | Rely only on Tatoeba and Lingua Libre audio plus device voices |

**5. FSRS grade for a success that was not on the first try**

| Option | Meaning |
|---|---|
| **Hard after a located-error retry; Again after a hint or reveal** (recommended) | Separates partial recall from failure |
| Again for any success after the first try | Strictest; more reviews |

**6. Desired retention**

| Option | Meaning |
|---|---|
| **Fixed at 0.90** (recommended) | Anki's default balance of retention and workload |
| Learner picks 0.85, 0.90 or 0.95 | More control; 0.95 means many more reviews |

## Owner's choices (2026-12-08)

- **Content:** package A. **Common Voice:** dropped. **FSRS:** FSRS-6.
- **Launch languages:** the owner asked for a new set chosen by how learnable each language is, not one that mirrors the old app's list. The table above was re-weighted to learnability 40, target demand 15, English-for-X 15, content 15 and voices 15, using the same 1–5 scores. That gives Spanish 100, Portuguese 94, French 94, Italian 88, German 86, Indonesian 82, Dutch 82, Turkish 80, Swedish 76, Russian 75, then Malay 73 and Hindi 72. The chosen launch set is the top ten plus English, each taught in both directions. All ten have a voice on both Android and iOS. Recorded in `docs/FLUTTER_PLAN.md`.
