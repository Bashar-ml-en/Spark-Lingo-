# Language demand and learnability for Spark Lingo launch candidates

Notes written 2026-12-07. Scope: 28 fixed languages. For each one: (1) demand as a target language, (2) demand for "English for speakers of X", (3) learnability. Device voices and content depth are covered elsewhere and are **not** scored here. Owner decision: Turkish and Indonesian launch regardless; they are scored anyway.

**Retrieval dates.** "(r. 2026-12-07)" means fetched in this session. "(r. 2026-12-06, prior notes)" means the figure comes from `research_notes/Spark Lingo world class plan/languages_to_add.md`, was not re-fetched today, and is only as good as that note. Secondary sources are marked **[secondary]**. Source abbreviations used in the big table:

- **DL25** = [Duolingo 2025 Language Report](https://blog.duolingo.com/2025-duolingo-language-report/) (r. 2026-12-07)
- **DL24** = [Duolingo 2024 Language Report](https://blog.duolingo.com/2024-duolingo-language-report/) (r. 2026-12-07)
- **ETH** = Ethnologue 2026 L1/L2/total in millions, via [Wikipedia, List of languages by total number of speakers](https://en.wikipedia.org/wiki/List_of_languages_by_total_number_of_speakers) (r. 2026-12-07) **[secondary reproduction]**
- **FSI** = FSI categories via [Wikibooks, Language Learning Difficulty for English Speakers](https://en.wikibooks.org/wiki/Language_Learning_Difficulty_for_English_Speakers), revision of 13 Jul 2024, citing state.gov (r. 2026-12-07) **[secondary reproduction; the state.gov page returned HTTP 403 today]**
- **D-tgt** = Duolingo courses for English speakers, via [Wikipedia, Duolingo](https://en.wikipedia.org/wiki/Duolingo) (r. 2026-12-07) **[secondary]**
- **D-en** = Duolingo "English for speakers of X", via [Happily Ever Travels course list](https://happilyevertravels.com/all-duolingo-languages-courses/) (r. 2026-12-07; page says "updated January 2024" but mentions April 2025) **[secondary, possibly stale]**, plus Telugu/Tamil from [Telangana Today](https://telanganatoday.com/learn-english-from-telugu-with-duolingos-new-course) and [Deccan Chronicle](https://www.deccanchronicle.com/education/duolingo-powers-indias-global-language-journey-in-indian-languages-1876480) (r. 2026-12-07)
- **Bab** = [Babbel home page/FAQ](https://www.babbel.com/) (r. 2026-12-07, primary): teaches Spanish, French, German, Italian, Portuguese, Russian, Danish, Dutch, Indonesian, Norwegian, Polish, Swedish, Turkish; display languages: English (US/UK), German, Spanish, French, Italian, Polish, Portuguese, Swedish, Ukrainian
- **Bus** = Busuu 14 courses (English, Spanish, French, German, Italian, Dutch, Portuguese, Polish, Turkish, Japanese, Chinese, Russian, Arabic, Korean) in 15 interface languages, via search summaries of [Wikipedia, Busuu](https://wikipedia.com/wiki/Busuu) and a [Busuu handbook hosted by Kyoto Univ.](https://www.i-arrc.k.kyoto-u.ac.jp/file/2043) (r. 2026-12-07) **[secondary; Busuu site itself not opened]**
- **Mem** = [Memrise llms.txt](https://www.memrise.com/llms.txt) (r. 2026-12-07, primary but unlabelled): lists ~150 "languages", mixing official and fictional/community ones (Klingon, Dovahzul), so presence there does **not** prove an official course

---

## Per-language table

Columns: demand-as-target; English-for-X population signal (Ethnologue 2026 L1 / L2 / total, millions); competitor gap (target for English speakers on D/Bab/Bus/Mem; and whether Duolingo offers English *from* this language); FSI; script and engineering notes.

| code | Demand as target (numbers, source) | English-for-X signal | Competitor gap | FSI | Script / engineering |
|---|---|---|---|---|---|
| ar | #2 language in 1 country (DL25), 2 countries (DL24); Arabic L1 speakers are among top-3 DET test-taker groups (~31% together with Mandarin and Spanish) (DL25); most-wanted language by Google search in 10 Middle East/Central Asia countries (WordTips, r. 2026-12-06 prior notes [secondary, commercial]) | MSA 0 / 335 / 335; Egyptian 83 / 35 / 118 (ETH) | Target: D yes, Bus yes, Mem yes, Bab no. English-from-Arabic: D yes | IV, 88 wk / 2,200 h | Arabic abjad, **RTL**, unvowelled text, diglossia (MSA vs dialect) |
| de | Top 10 globally: #4 in 2024 → #5 in 2025; #1 in 5 countries (2024) → 2 (2025); #2 in 22 countries (DL25, DL24); EU lower-secondary 20.9% learn German (2023) ([Eurostat](https://ec.europa.eu/eurostat/statistics-explained/index.php/Foreign_language_learning_statistics), r. 2026-12-06 prior notes) | 76 / 57 / 133 (ETH) | Fully served by all four as target; English-from-German: D yes, Bab yes (display language) | II, ~36 wk / 900 h | Latin; long compounds (word-tile width) |
| en | #1 in 154 countries (2025, +14% vs 2024), up from 135 (2024) (DL25, DL24); Berlitz: 63.3% of students learn English ([Berlitz 2025](https://www.berlitz.com/blog/global-language-trends-2025), r. 2026-12-06 prior notes) | 372 / 1,121 / 1,493 (ETH); 5.56 bn internet users and 5.78 bn mobile users at start of 2025, ~87% of handsets smartphones ([DataReportal Digital 2025](https://datareportal.com/reports/digital-2025-global-overview-report), r. 2026-12-07 via search summary) | Heavily served by all (D, Bab, Bus, Mem). The gap is in **which interface languages** teach English (see other rows) | n/a (target for others) | Latin |
| es | #2 globally (2024, 2025); #1 in 26 countries, #2 in 48 (DL25); #1 in 33 (DL24); EU general upper-secondary 27.1% ([Eurostat](https://ec.europa.eu/eurostat/statistics-explained/index.php/Foreign_language_learning_statistics), prior notes) | 487 / 75 / 561 (ETH); Spanish L1 among top-3 DET groups (DL25) | Fully served; English-from-Spanish: D yes, Bab yes, Bus yes | I, 30 wk / 750 h | Latin |
| fr | #3 globally; #1 in 12, #2 in 60 countries (DL25); #1 in 16, #2 in 73 (DL24); EU lower-secondary 29.3% (Eurostat, prior notes) | 75 / 258 / 334 (ETH) | Fully served; English-from-French: D yes, Bab yes | I, 30 wk / 750 h (asterisked: harder than peers) | Latin |
| hi | #10 globally both years; #2 in 1 country (DL25) | 347 / 264 / 611 (ETH) | Target: D yes, Mem yes; Bab no, Bus no. English-from-Hindi: D yes; Duolingo added 28 courses taught *in* Hindi/Bengali/Tamil/Telugu in 2026 ([Deccan Chronicle](https://www.deccanchronicle.com/education/duolingo-powers-indias-global-language-journey-in-indian-languages-1876480)) | III, 44 wk / 1,100 h | Devanagari abugida, **conjuncts** need shaping font |
| it | #6 (2024) → #7 (2025); #1 in 1 country (DL24); #2 in 3 (DL25); EU upper-secondary 3.2% (Eurostat, prior notes) | 60 / 6 / 66 (ETH) | Fully served; English-from-Italian: D yes, Bab yes | I, 24 wk / 600 h | Latin |
| ja | #5 (2024) → #4 (2025); #2 in 13 countries (DL25); #1 in 4 (DL24); US college enrolment ~66,000, 4th (MLA fall 2021, via [Inside Higher Ed](https://www.insidehighered.com/node/132561), prior notes [secondary, older]) | 124 / 2 / 126 (ETH); Japan = 4% of Duolingo revenue (4th) but 1.8% of downloads (15th) ([Sensor Tower, Mar 2026](https://sensortower.com/ja/blog/duolingo-genshin-collaboration-JP), r. 2026-12-07) | Target: D, Bus, Mem yes; Bab no. English-from-Japanese: D yes | IV (asterisked: hardest), 88 wk / 2,200 h | Kana + kanji, **no spaces** (dictionary segmentation), furigana/reading aids |
| ko | #7 (2024) → #6 (2025); second-fastest-growing in 7 countries; #2 in 3 (DL25); US college ~19,000, +38.3% (MLA 2021, prior notes) | 82 / 1 / 82 (ETH) | Target: D, Bus, Mem yes; Bab no. English-from-Korean: D yes | IV, 88 wk / 2,200 h | Hangul alphabet in syllable blocks; spaced; IME/jamo handling for typing |
| ms | No Duolingo ranking data (not in DL24/DL25) | Not in ETH table (macrolanguage excluded); Indonesian figure covers the standard closely related form | Target: **D no**, Bab no, Bus no, Mem listed. English-from-Malay: **D not listed** | II, ~36 wk / 900 h | Latin; trivial |
| pt | #9 both years; #2 in 13 countries; fastest-growing in China and India (DL25); #2 in Argentina for first time (DL24) | 252 / 18 / 269 (ETH) | Fully served; English-from-Portuguese: D yes, Bab yes | I, 24 wk / 600 h | Latin; pt-BR vs pt-PT choice |
| ru | #2 in 4 countries (DL25 and DL24); not top 10 | 133 / 77 / 210 (ETH) | Target: D, Bab, Bus, Mem yes. English-from-Russian: D yes | III, 44 wk / 1,100 h | Cyrillic alphabet; easy |
| th | Not in DL rankings as a learned language; Thailand appears only as a country where Chinese is fastest-growing (DL25) | 27 / 44 / 71 (ETH) | Target: **D no**, Bab no, Bus no, Mem listed. English-from-Thai: D yes | III (asterisked), 44 wk / 1,100 h | Thai abugida, **no spaces** (dictionary segmentation), **5 tones**, stacked vowel marks |
| tl | Not in DL rankings | 33 / 54 / 87 (ETH); Filipino treated by Ethnologue as standardized Tagalog | Target: **D no**, Bab no, Bus no, Mem listed. English-from-Tagalog: D yes | III, 44 wk / 1,100 h | Latin; heavy English code-switching in real text |
| zh | #8 both years (up from 9th in 2023); fastest-growing in 12 countries incl. Indonesia, Thailand, Türkiye, Brazil, Mexico (DL25); #2 in 9 countries (DL25) | 988 / 194 / 1,183 (ETH); Mandarin L1 among top-3 DET groups (DL25) | Target: D, Bus, Mem yes; Bab no. English-from-Chinese: D yes | IV, 88 wk / 2,200 h | Hanzi (logographic), **no spaces**, **4 tones + neutral**, pinyin needed, simplified vs traditional |
| tr | #2 in 1 country (DL25, DL24); Turkey was Duolingo's #2 European market after UK in language apps ([Sensor Tower Europe 2022](https://go.sensortower.com/state-of-language-apps-europe-2022), r. 2026-12-07 via search summary only [older, secondary]) | 86 / 7 / 94 (ETH) | Target: D, Bab, Bus, Mem yes. English-from-Turkish: D yes | III, 44 wk / 1,100 h | Latin; **dotted/dotless i** (locale-aware case); agglutination → long words |
| id | Not in DL rankings as learned language; Indonesia is a market where Chinese is fastest-growing and Portuguese second-fastest (DL25); Indonesia 5th by DET takers (DL24) | 78 / 177 / 255 (ETH) | Target: D, Bab, Mem yes; Bus no. English-from-Indonesian: D yes | II, ~36 wk / 900 h | Latin; no inflection; easiest script |
| nl | Not in DL rankings | Not in ETH table (<50M L1); gap | Target: D, Bab, Bus, Mem yes. English-from-Dutch: D yes | I, 24 wk / 600 h | Latin; easy |
| vi | Not in DL rankings | 86 / 11 / 97 (ETH) | Target: D, Mem yes; Bab no, Bus no. English-from-Vietnamese: D yes | III (asterisked), 44 wk / 1,100 h | Latin + stacked diacritics; **spaces between syllables, not words**; **6 tones** |
| pl | Not in DL rankings; Poland: Chinese fastest-growing, Korean second (DL25) | Not in ETH table; gap | Target: D, Bab, Bus, Mem yes. English-from-Polish: D yes, Bab yes (display) | III, 44 wk / 1,100 h | Latin + diacritics; heavy case morphology |
| uk | Not in DL rankings | Not in ETH table; gap | Target: D, Mem yes; Bab no, Bus no. English-from-Ukrainian: D yes, Bab yes (display) | III, 44 wk / 1,100 h | Cyrillic; easy |
| bn | Not in DL rankings | 234 / 43 / 274 (ETH); Duolingo launched English-from-Bengali Aug 2022 aiming at "over 300 million" speakers ([Bangladesh Today](https://thebangladeshtoday.com/?p=51851), r. 2026-12-07 via search summary) | Target: **D no**, Bab no, Bus no; Mem: llms.txt lists it, but [Memrise's Bengali page](https://www.memrise.com/en/learn-bengali) describes user-made word lists (conflict → treat as not official). English-from-Bengali: D yes | III, 44 wk / 1,100 h | Bengali abugida, **conjuncts**, needs shaping font |
| sw | #2 in 1 country (DL24) | 4 / 91 / 95 (ETH) | Target: D, Mem yes; Bab no, Bus no. English-from-Swahili: **D not listed** | II, ~36 wk / 900 h | Latin; trivial |
| sv | #2 in 1 country (DL24) | Not in ETH table; gap | Target: D, Bab, Mem yes; Bus no. English-from-Swedish: **D not listed**, Bab yes (display) | I, 24 wk / 600 h | Latin; easy |
| el | Not in DL rankings | Not in ETH table; gap | Target: D, Mem yes; Bab no, Bus no. English-from-Greek: D yes | III, 44 wk / 1,100 h | Greek alphabet; easy (final sigma casing) |
| he | #2 in 1 country (DL24); Biblical Hebrew one of 3 growing US college languages (MLA 2021, prior notes) | Not in ETH table; gap | Target: D, Mem yes; Bab no, Bus no. English-from-Hebrew: **D not listed** | III, 44 wk / 1,100 h | Hebrew abjad, **RTL**, unvowelled text (niqqud optional) |
| fa | Not in DL rankings | Iranian Persian 65 / 17 / 82 (ETH) | Target: **D no**, Bab no, Bus no, Mem listed (also a Memrise help-page title "New languages added … Persian …" ([Memrise help](https://memriseandroid.zendesk.com/hc/en-us/articles/27741387442833-New-languages-added-Arabic-Greek-Indonesian-Hebrew-Hindi-Persian-Thai-Ukrainian-Swahili), title only)). English-from-Persian: **D not listed** | III, 44 wk / 1,100 h | Arabic-based script, **RTL**, **ZWNJ** inside words |
| ur | Not in DL rankings; petitions ask Duolingo for Urdu ([Change.org](https://www.change.org/p/make-urdu-a-duolingo-course), prior notes) | 78 / 168 / 246 (ETH) | Target: **D no, Bab no, Bus no, Mem no** (not in llms.txt). English-from-Urdu: **D not listed** | III, 44 wk / 1,100 h | Perso-Arabic, **RTL**, **Nastaliq font** (large, cursive, tall line height) |

---

## Demand as a target language

### Takeaway
Duolingo's ranking is stable: English, Spanish, French, Japanese, German, Korean, Italian, Chinese, Portuguese, Hindi (2025). Japanese and Korean rose one place each from 2024; Chinese is the clearest grower. Below the top 10, only Russian, Arabic, Turkish, Swahili, Swedish and Hebrew show any country-level signal; Dutch, Polish, Ukrainian, Greek, Vietnamese, Indonesian, Malay, Thai, Tagalog, Bengali, Persian and Urdu have none in either report.

### Cited Findings
- 2025 global top 10: English, Spanish, French, Japanese, German, Korean, Italian, Chinese, Portuguese, Hindi. — [DL25](https://blog.duolingo.com/2025-duolingo-language-report/) (r. 2026-12-07)
- 2024 global top 10: English, Spanish, French, German, Japanese, Italian, Korean, Chinese, Portuguese, Hindi. So between 2024 and 2025 Japanese overtook German, and Korean overtook Italian. — [DL24](https://blog.duolingo.com/2024-duolingo-language-report/) (r. 2026-12-07)
- Countries where the language is #1: 2024 English 135, Spanish 33, French 16, German 5, Japanese 4, Italian 1; 2025 English 154, Spanish 26, French 12, German 2. — [DL24](https://blog.duolingo.com/2024-duolingo-language-report/); [DL25](https://blog.duolingo.com/2025-duolingo-language-report/)
- Countries where the language is #2: 2024 French 73, Spanish 37, German 20, English 19, Japanese 12, Portuguese 8, Chinese 5, Korean 4, Russian 4, Arabic 2, Italian 2, and 1 each for Finnish, Hebrew, Hindi, Irish, Norwegian, Swahili, Swedish, Turkish. 2025: French 60, Spanish 48, German 22, English 15, Japanese 13, Portuguese 13, Chinese 9, Russian 4, Italian 3, Korean 3, Arabic 1, Hindi 1, Irish 1, Turkish 1. — same sources
- Growth 2025: Chinese fastest-growing in 12 countries (Argentina, Brazil, Colombia, France, Germany, Indonesia, Mexico, Poland, South Korea, Spain, Thailand, Türkiye); Korean second-fastest in 7; Portuguese fastest-growing in China and India. — [DL25](https://blog.duolingo.com/2025-duolingo-language-report/)
- Duolingo scale: 130 million MAU (Q1 2025); 10.9 million paying subscribers (June 2025). — [Wikipedia, Duolingo](https://en.wikipedia.org/wiki/Duolingo) (r. 2026-12-07) [secondary]. The language reports give no per-language learner counts (English text says "millions"; the Chinese version says over 500 million, a conflict). — [DL24](https://blog.duolingo.com/2024-duolingo-language-report/)
- Duolingo reports exclude countries with fewer than 5,000 learners and learners under 13. — [DL24](https://blog.duolingo.com/2024-duolingo-language-report/)
- EU school data (Eurostat): lower-secondary 2023 French 29.3%, German 20.9%, Spanish 18.5%; general upper-secondary Spanish 27.1%, French 21.9%, German 21.4%, Italian 3.2%; 89% of upper-secondary pupils learn English. — [Eurostat](https://ec.europa.eu/eurostat/statistics-explained/index.php/Foreign_language_learning_statistics) (r. 2026-12-06, prior notes, via search summaries)
- US college enrolments (MLA, fall 2021): Japanese ~66,000 (4th), Korean ~19,000 (+38.3%); total enrolment −16.6% since 2016. — [Inside Higher Ed](https://www.insidehighered.com/node/132561) (r. 2026-12-06, prior notes) [secondary; data is old]
- Google-search proxy: Arabic is the most-searched language to learn in 10 Middle East/Central Asia countries; US searches favour Spanish, then Japanese. — [WordTips](https://word.tips/multilingual-world/) (r. 2026-12-06, prior notes) [secondary, commercial, method not audited]

### Inferences
- Tier A target demand (top-10 globally, multi-country #1/#2): es, fr, ja, de, ko, it, zh, pt, hi. Tier B (some country-level #2 signal or strong regional/search signal): ru, ar, tr, sw, sv, he. Tier C (no measurable signal in Duolingo reports): nl, pl, uk, el, vi, id, ms, th, tl, bn, fa, ur.
- For Spark Lingo, a learner who wants to learn Spanish or Japanese has excellent free alternatives; the target-demand advantage of these languages is real but not a gap.

### Gaps
- No public per-language learner counts for any app; no Google Trends pull was done directly.
- MLA's newer census (fall 2025 data) and Eurostat 2024 reference-year figures were not found.

## Demand for "English for speakers of X"

### Takeaway
English is the dominant target everywhere (#1 in 154 of ~195 countries in 2025, up from 135). The largest populations who would learn English *through* their own language are Chinese, Hindi, Spanish, Arabic, Bengali, Portuguese, Russian, Indonesian/Malay and Urdu speakers. Of these, Urdu (246M total), Persian (82M), Swahili (95M) and Malay have **no** Duolingo English-from-X course, and Hebrew and Swedish don't either (though those speakers mostly already know English well).

### Cited Findings
- English is #1 on Duolingo in 154 countries (+14% vs 2024) and #2 in 15 more. — [DL25](https://blog.duolingo.com/2025-duolingo-language-report/)
- Duolingo English Test: takers from 219 countries and 148 first languages in 2025; Asia 55% of sessions; Africa 8.3% (up from 7%), led by Nigeria, Ethiopia, Ghana; Mandarin, Spanish and Arabic L1 together about 31% of sessions. These are test-takers, not app learners. — [DL25](https://blog.duolingo.com/2025-duolingo-language-report/)
- Ethnologue 2026 (L1 / L2 / total, millions): English 372/1,121/1,493; Mandarin 988/194/1,183; Hindi 347/264/611; Spanish 487/75/561; Modern Standard Arabic 0/335/335; Egyptian Arabic 83/35/118; French 75/258/334; Bengali 234/43/274; Portuguese 252/18/269; Indonesian 78/177/255; Urdu 78/168/246; Russian 133/77/210; German 76/57/133; Japanese 124/2/126; Vietnamese 86/11/97; Swahili 4/91/95; Turkish 86/7/94; Tagalog 33/54/87; Korean 82/1/82; Iranian Persian 65/17/82; Thai 27/44/71; Italian 60/6/66. Polish, Ukrainian, Dutch, Greek, Swedish, Hebrew are not in the table (it only lists languages above 50M L1); Malay is excluded as a macrolanguage. — [Wikipedia (Ethnologue 2026)](https://en.wikipedia.org/wiki/List_of_languages_by_total_number_of_speakers) (r. 2026-12-07) [secondary reproduction; note the Bengali figures do not sum exactly]
- Global reach: 5.56 bn internet users (67.9%) and 5.78 bn mobile-phone users (70.5%) at the start of 2025; smartphones are almost 87% of handsets in use; 2.63 bn still offline. April 2025 update: 5.64 bn internet users. — [DataReportal Digital 2025](https://datareportal.com/reports/digital-2025-global-overview-report); [April 2025 Statshot](https://datareportal.com/reports/digital-2025-april-global-statshot) (r. 2026-12-07, via search summaries)
- Duolingo English-from-X base languages (secondary list): Arabic, Bengali, Chinese, Czech, Dutch, French, German, Greek, Hindi, Hungarian, Indonesian, Italian, Japanese, Korean, Polish, Portuguese, Romanian, Russian, Spanish, Tagalog, Thai, Turkish, Ukrainian, Vietnamese; not Malay, Swahili, Persian, Urdu, Hebrew, Swedish. — [Happily Ever Travels](https://happilyevertravels.com/all-duolingo-languages-courses/) (r. 2026-12-07) [secondary, possibly stale]. Telugu (Aug 2023) and Tamil were added later. — [Telangana Today](https://telanganatoday.com/learn-english-from-telugu-with-duolingos-new-course); [Deccan Chronicle](https://www.deccanchronicle.com/education/duolingo-powers-indias-global-language-journey-in-indian-languages-1876480) (r. 2026-12-07 via search summaries). DL25 itself says Duolingo offers English for speakers of 27 languages (prior notes), which fits 24 + Telugu + Tamil + one more.
- Babbel's display languages are English, German, Spanish, French, Italian, Polish, Portuguese, Swedish and Ukrainian, so Babbel cannot serve Arabic, Hindi, Chinese, Japanese, Korean, Turkish, Indonesian, Urdu, Bengali, Persian, Swahili etc. speakers in their own language. — [Babbel](https://www.babbel.com/) (r. 2026-12-07)

### Inferences
- English-for-X population ranking (L1+L2 who may prefer their own interface): zh > hi > es > ar > bn > pt > id(+ms) > ur > ru > ja > vi > tr > sw > tl > ko > fa > th. European candidates (de, fr, it, nl, pl, sv, el, uk) have smaller populations and high existing English proficiency in the north (nl, sv) (not sourced here; known from EF EPI style data, verify if needed).
- Hindi and Urdu speakers share much spoken vocabulary; Urdu's L2 base (168M) is mostly in Pakistan. An English-for-Urdu course is the largest population with no Duolingo equivalent; Persian and Swahili are next. Content depth for these pairs is being researched separately.
- Arabic L1 speakers are a top-3 DET group, so English-for-Arabic has proven high-intent demand despite Duolingo already serving it.

### Gaps
- No per-country, per-language smartphone counts were retrieved (GSMA/ITU by country not fetched); no data on "share wanting English" by language group beyond DL25's country counts.
- No official Duolingo base-language list could be read (duolingo.com/courses is client-rendered; Duolingo wiki returned HTTP 402).

## Competition gaps (official course lists)

### Takeaway
As a **target** for English speakers, the four big apps together leave Urdu with no course at all, and Malay, Thai, Tagalog, Bengali and Persian with only Memrise (whose list mixes official and community courses). As an **interface for learning English**, Duolingo lacks Malay, Swahili, Persian, Urdu, Hebrew and Swedish; Babbel and Busuu cover almost none of the non-European interfaces.

### Cited Findings
- Duolingo courses for English speakers include Arabic, Hindi, Japanese, Korean, Mandarin, Turkish, Indonesian, Dutch, Vietnamese, Polish, Ukrainian, Swahili, Swedish, Greek, Hebrew, Russian, Italian, Portuguese, German, French, Spanish; not Malay, Thai, Tagalog, Bengali, Persian, Urdu. — [Wikipedia, Duolingo](https://en.wikipedia.org/wiki/Duolingo) (r. 2026-12-07) [secondary]
- Duolingo launched 148 new courses on 30 Apr 2025, mostly existing languages for new base languages. — [Duolingo investor release](https://investors.duolingo.com/news-releases/news-release-details/duolingo-launches-148-new-language-courses) (r. 2026-12-06, prior notes)
- Babbel teaches 13 languages besides English: Spanish, French, German, Italian, Portuguese, Russian, Danish, Dutch, Indonesian, Norwegian, Polish, Swedish, Turkish. — [Babbel](https://www.babbel.com/) (r. 2026-12-07, primary)
- Busuu: 14 courses (English, Spanish, French, German, Italian, Dutch, Portuguese, Polish, Turkish, Japanese, Chinese, Russian, Arabic, Korean), 15 interface languages. — [Wikipedia, Busuu](https://wikipedia.com/wiki/Busuu); [Busuu handbook (Kyoto Univ.)](https://www.i-arrc.k.kyoto-u.ac.jp/file/2043) (r. 2026-12-07, via search summary) [secondary]. A Busuu blog once announced Indonesian ([blog.busuu.com](https://blog.busuu.com/?p=7027)); it is not in the current 14, so treat as discontinued (unverified).
- Memrise llms.txt lists Arabic, Chinese, Dutch, Greek, Hebrew, Hindi, Indonesian, Japanese, Korean, Malay, Persian, Polish, Russian, Swahili, Swedish, Tagalog, Thai, Turkish, Ukrainian, Vietnamese, Bengali; **not Urdu**. The same list contains Klingon and Dovahzul, so it is not a clean official list. — [Memrise llms.txt](https://www.memrise.com/llms.txt) (r. 2026-12-07). Memrise's Bengali page describes user-made word lists — [Memrise Bengali](https://www.memrise.com/en/learn-bengali); community courses moved off the apps on 31 Mar 2024 (search summary of Memrise help). Conflict: treat Bengali on Memrise as not official.

### Inferences
- Target gaps (no Duolingo/Babbel/Busuu course): **ur** (also no Memrise), **bn**, **fa**, **ms**, **th**, **tl**. Thinly served (Duolingo + Memrise only): vi, uk, el, he, sw, hi.
- Interface gaps for English learners (no Duolingo English-from-X): **ur, fa, sw, ms**, plus he, sv (low need).
- For Spark Lingo's "free, honest, interface in your language" pitch, the clearest open niches are English-for-Urdu/Persian/Swahili/Malay speakers and Urdu/Bengali/Persian/Tagalog/Thai/Malay as targets — but the target-side niches are niches precisely because demand is low (Tier C).

### Gaps
- Did not open Busuu's own site or Duolingo's in-app course selector; both lists are secondary.

## Learnability (FSI) and script/engineering burden

### Takeaway
For English speakers: Category I (600–750 h) es, fr, it, pt, nl, sv; Category II (900 h) de, id, ms, sw; Category III (1,100 h) ru, hi, tr, pl, uk, el, he, fa, ur, bn, tl, plus th and vi marked harder; Category IV (2,200 h) ar, zh, ko, and ja marked hardest. Engineering burden is highest for ja/zh/th (no spaces), then ur (RTL + Nastaliq), ar/fa/he (RTL), vi (syllable spacing + tones), hi/bn (conjuncts).

### Cited Findings
- FSI categories as reproduced: Cat I 24–30 wk (600–750 h): Dutch, French* (30 wk), Italian, Portuguese, Spanish (30 wk), Swedish (also Afrikaans, Catalan, Danish, Galician, Norwegian, Romanian). Cat II ~36 wk (900 h): German, Indonesian, Malay, Swahili (also Haitian Creole, Javanese). Cat III ~44 wk (1,100 h): Bengali, Greek, Hebrew, Hindi, Persian (Dari, Farsi, Tajik), Polish, Russian, Tagalog, Thai*, Turkish, Ukrainian, Urdu, Vietnamese*. Cat IV 88 wk (2,200 h, about half preferably in-country): Arabic, Cantonese, Japanese*, Korean, Mandarin. Asterisk = "typically somewhat more difficult for native English speakers" than others in the category. — [Wikibooks rev. 13 Jul 2024, citing state.gov](https://en.wikibooks.org/wiki/Language_Learning_Difficulty_for_English_Speakers) (r. 2026-12-07) [secondary; state.gov returned 403]; archived state.gov confirms Cat II wording "approximately 36 weeks (900 class hours)" — [UNT web archive](https://webarchive.library.unt.edu/web/20210105072258/https://www.state.gov/foreign-language-training) (r. 2026-12-06, prior notes)
- Some secondary sources list Turkish and Persian differently; Wikibooks puts both in Cat III. — [Atlas & Boots](https://www.atlasandboots.com/foreign-service-institute-language-difficulty/) (r. 2026-12-06, prior notes)
- ICU uses dictionary-based word breaking only for Chinese, Japanese, Thai, Lao, Khmer and Burmese; other scripts split on spaces/punctuation. — [ICU Boundary Analysis](https://unicode-org.github.io/icu/userguide/boundaryanalysis/) (r. 2026-12-06, prior notes)
- For learners whose L1 is not English, linguistic distance to the target explains much of success (47.7% of variation in Dutch L2 proficiency across L1s). — [Schepens et al. 2016 via MPI](https://forms.mpi.nl/node/45190) (r. 2026-12-06, prior notes)

### Inferences (engineering, from general linguistic knowledge — verify in tests)
- No spaces (needs segmentation for word tiles): ja, zh, th. Syllable spacing (multi-syllable words split by spaces): vi.
- RTL: ar, he, fa, ur; Nastaliq-capable font for ur (tall line height, Flutter text shaping must be tested); ZWNJ preservation for fa.
- Complex shaping/conjuncts: hi, bn (and th stacked marks).
- Tones: zh (4 + neutral), th (5), vi (6 in northern standard); only matters for listening/audio feedback, not text.
- Locale-sensitive casing: tr (i/İ, ı/I), el (final sigma).
- For **English-for-X**, learnability of English for the learner is what matters: English is closest for Germanic/Romance L1s (de, nl, sv, fr, es, it, pt) and furthest for ja, ko, zh, ar, th, vi (by analogy with the distance studies above). The interface-language script burden (RTL, Nastaliq, no spaces) applies to the UI, not to word-tile segmentation, which runs on English text.

### Gaps
- No FSI-style hours exist for non-English L1s.

## Monetisation / market signal (weak)

### Takeaway
Only scattered country signals: Japan monetises far above its download share; Turkey was a top European market for language apps in 2022. No per-language revenue data found. Weak evidence overall; the app is free, so this matters mainly for any later premium tier.

### Cited Findings
- Japan: 1.8% of Duolingo downloads (15th) but 4% of revenue (4th) (Mar 2026 post, 2025 data); Duolingo passed 1.1 bn cumulative downloads by end of Dec 2025. — [Sensor Tower JP blog](https://sensortower.com/ja/blog/duolingo-genshin-collaboration-JP) (r. 2026-12-07)
- In Europe, the UK was Duolingo's largest language-app market, followed by Turkey (2022). — [Sensor Tower, State of Language Apps Europe 2022](https://go.sensortower.com/state-of-language-apps-europe-2022) (r. 2026-12-07, search summary only) [weak, old]

### Inferences
- Wealthy markets (ja, ko, de, nl, sv) monetise better per user; high-population markets (hi, bn, ur, id, sw) bring volume with low revenue per user. For a free app, volume and mission fit weigh more.

### Gaps
- No Sensor Tower/data.ai/AppMagic country ranking for education or language apps in 2025 was publicly readable.

---

## Ranked judgement: demand + learnability only

Scores are my judgement from the evidence above (1 = weak/hard, 5 = strong/easy). **T** = demand as target; **E** = English-for-X population and gap; **L** = learnability for the learner (FSI for English speakers on the target side, lower script/engineering burden = higher). Device voices and content depth are excluded.

| Rank | code | T | E | L | Note |
|---|---|---|---|---|---|
| 1 | es | 5 | 5 | 5 | Top-2 everywhere; 561M for English-from-Spanish; Cat I |
| 2 | pt | 4 | 4 | 5 | #9 and growing (China, India); 269M; Cat I |
| 3 | fr | 5 | 3 | 5 | #3, #2 in 60 countries; Cat I |
| 4 | de | 5 | 3 | 4 | Top 5; Cat II |
| 5 | en | 5 | — | 5 | The core product: #1 in 154 countries; value depends on interface languages offered |
| 6 | hi | 4 | 5 | 3 | #10; 611M; Cat III, conjuncts |
| 7 | id | 2 | 5 | 5 | 255M (177M L2); Cat II; Latin — owner's pick, well justified on E+L |
| 8 | it | 4 | 2 | 5 | #7; Cat I |
| 9 | zh | 4 | 5 | 1 | #8 and fastest-growing in 12 countries; 1.18 bn; Cat IV, no spaces, tones |
| 10 | ar | 3 | 5 | 2 | Regional and DET signal; 335M MSA L2; Cat IV, RTL, diglossia |
| 11 | tr | 3 | 3 | 4 | #2 in 1 country; 94M; Cat III but Latin, regular — owner's pick, fine |
| 12 | ja | 5 | 3 | 1 | #4; Cat IV*, no spaces |
| 13 | ko | 5 | 2 | 2 | #6 and rising; Cat IV but alphabetic, spaced |
| 14 | ru | 3 | 4 | 3 | #2 in 4 countries; 210M; Cat III, Cyrillic |
| 15 | bn | 1 | 5 | 3 | 274M, no target course anywhere big; English-from-Bengali exists on Duolingo |
| 16 | ur | 1 | 5 | 2 | 246M, **no Duolingo English-from-Urdu**, no target course anywhere; RTL + Nastaliq |
| 17 | vi | 2 | 4 | 2 | 97M; Cat III*, syllable spacing, tones |
| 18 | ms | 1 | 3 | 5 | Close to Indonesian; no Duolingo either way; Cat II |
| 19 | sw | 2 | 3 | 5 | 95M (91M L2); no Duolingo English-from-Swahili; Cat II |
| 20 | tl | 1 | 4 | 4 | 87M; target gap; Latin |
| 21 | fa | 1 | 3 | 2 | 82M; no Duolingo either way; RTL, ZWNJ |
| 22 | nl | 2 | 2 | 5 | Cat I; small, high-English population |
| 23 | pl | 2 | 2 | 3 | Served by all big apps |
| 24 | th | 1 | 3 | 1 | 71M; target gap; no spaces, tones, Cat III* |
| 25 | uk | 2 | 2 | 3 | Cyrillic; demand unquantified |
| 26 | sv | 2 | 1 | 5 | Cat I; Swedes already strong in English |
| 27 | el | 1 | 2 | 3 | Small population |
| 28 | he | 2 | 1 | 2 | Small population; RTL, unvowelled |

**Reading the ranking.** The top of the list is driven by demand that competitors already serve well; Spark Lingo's differentiation is more likely in the gap languages (ur, bn, fa, sw, ms, tl as English-for-X interfaces) once content and voices (researched separately) are checked. Indonesian and Turkish rank in the upper half on demand+learnability alone, so the owner's fixed choice is consistent with the evidence.
