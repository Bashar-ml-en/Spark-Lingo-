# Spark Lingo audit (code and content, 30 Nov 2026)

Measured directly in the working tree on branch `refactor/honest-web-app` (measured on commit d4aac89 plus then-uncommitted work; since committed as acd652f). Not external research.

## Architecture constraints
- Vanilla JS ES modules in `app/` (about 3,200 lines), no framework. Static JSON content in `content/` (1.5 MB for 15 courses). Built by `scripts/build_content.mjs` from `assets/curriculum/language_pack.json`. Capacitor Android wrapper. Service worker for offline use.
- Local-first: progress in localStorage (`app/store.js`), keyed per course: `cards` (FSRS state per sentence id), `lessonsDone`, `started`; plus `activity` (XP per day) and `flags`.
- Engine: `app/fsrs.js` (scheduler), `app/session.js` (pure session builder; new cards per lesson 8; up to 4 reviews per lesson, 20 per review session; retries on mistakes), `app/main.js` (UI).
- Tests gate honesty (`tests/honesty.test.mjs`: no fabricated metrics, no third-party resources), content, and design (token scales, motion at or under 300 ms except one named moment).
- Review card state is per SENTENCE. There is no per-word, per-letter or per-skill state. No skill tags on answers.

## What exists today
| Component | Today | Gap |
|---|---|---|
| Course content | 11 themed units, 504 to 1,304 Tatoeba sentences per language | Ordered by length/difficulty heuristics, not frequency. Themes assigned by meaning of the English side |
| Vocabulary | None. No word list, word cards, glosses, dictionary or tap-a-word | Whole component missing |
| Letters and scripts | None. No letter chart, stroke order, tracing, romanization, pinyin, furigana, tone or harakat support | Whole component missing. 7 of 15 courses are non-Latin (ar ja zh ko ru hi th): a true beginner meets unreadable script in card 1 |
| Reading | Sentence-level meaning choice, recall, word-order build | No passages, stories, tappable words |
| Listening | One exercise: hear one sentence, choose the text (device or browser TTS, 0.6x slow option) | No dictation, minimal pairs, longer listening, no human audio |
| Writing | Type the sentence, Latin scripts only (es fr de it pt ms tl en); graded exact / accents / typo / wrong; "build" tiles elsewhere | No handwriting, no free writing, no non-Latin keyboard/tile typing |
| Speaking | Optional "Say it" after an answer, off by default, browser SpeechRecognition only (Chrome); the Android app does not have the Web Speech API in WebView, so speech recognition is missing there unless a native plugin is added | No dedicated speaking practice |
| Grammar | None. Explore tab has one formal/casual register pair, one word-root family and culture notes per language | No explanations, no "why" |
| AI tutor (Sparky) | Client and server code written (converse, speak, assess, transcribe), not deployed; needs Supabase project and keys. Pronunciation assessment for 14 of 15 languages (not Tagalog) | Not live |
| Practice hub | Review tab: FSRS due queue, memory counts, 7-day forecast | No practice by skill, no mistakes list, no word list |
| Placement and goals | Daily XP goal only. Every learner starts at lesson 1 | No placement test, no CEFR/can-do progress |
| Progress | Streak, XP, sentences learned, accuracy per session | Not by skill or word |

## Content measurements (tokens via Intl.Segmenter; surface forms, NOT lemmas, so highly inflected languages look larger)
| Course | Sentences | Word tokens | Distinct forms | Seen only once | Forms seen 5+ times |
|---|---|---|---|---|---|
| ar | 1144 | 3936 | 1939 | 74% | 116 |
| de | 944 | 5297 | 1524 | 64% | 192 |
| en | 1096 | 5847 | 1254 | 54% | 224 |
| es | 976 | 5204 | 1556 | 67% | 185 |
| fr | 848 | 5038 | 1407 | 63% | 183 |
| hi | 1112 | 6282 | 1535 | 59% | 235 |
| it | 504 | 2322 | 906 | 67% | 88 |
| ja | 872 | 6644 | 1354 | 61% | 200 |
| ko | 1208 | 4254 | 2410 | 77% | 121 |
| ms | 1112 | 5601 | 1410 | 57% | 227 |
| pt | 1056 | 5673 | 1550 | 62% | 189 |
| ru | 968 | 4544 | 1918 | 72% | 145 |
| th | 768 | 2805 | 595 | 50% | 121 |
| tl | 1304 | 6701 | 1633 | 62% | 215 |
| zh | 592 | 2826 | 1193 | 68% | 104 |

Reading: between 50% and 77% of word forms occur only once in the whole course and only 88 to 235 forms per course recur five or more times. So the course itself supplies few repeated encounters with a word; the sentence scheduler, not the content, carries all repetition. zh needs 943 distinct characters and ja 825 (kanji plus kana) across those sentences, with no teaching of any.

Sequencing examples: es lesson 1 includes "Deberías de agradecerle" ("You ought to thank him") beside "¡Muchas gracias!"; ja lesson 1 includes 君のおかげで成功できた and the second card set opens with "You have Jim to thank for your failure". Both are filed under "First words".

## Distinct letters a learner must recognise across each course (all letters found in sentences)
ar 40, de 58, en 51, es 57, fr 67, hi 45, it 53, ja 825, ko 685 (precomposed Hangul syllables), ms 51, pt 64, ru 60, th 47, tl 49, zh 943.
(Upper and lower case count separately.)
