# Competitor Teardown: Leading Language-Learning Apps (as of late Nov 2026)

Benchmark target: **Spark Lingo**, a 15-language app with real Tatoeba sentences, FSRS spaced repetition, formal-vs-casual register guides, word families, local-first with no account, on web and Android.

**How to read the labels.** Every figure has a dated source. Cells marked **(K)** come from the researcher's background knowledge of the product as of mid-2026. They were *not* re-verified with a source in this session, so check them against the live app or store listing before publishing. The full list of (K) items is under "Gaps" in Q1.

---

## Q1. Features and pedagogy per app (loop, exercises, speaking/ASR/AI, content source, languages, SRS, offline, account)

### Takeaway
The market has split into three groups:
- **Gamified generalists** (Duolingo, Mondly, Drops), which increasingly fill out their catalogs with AI-generated content.
- **Structured or curated courses** (Babbel, Busuu, Pimsleur), which are human-written but cover few languages.
- **AI-conversation tutors** (Speak, Praktika, Talkpal, Langotalk, Loora), which are speaking-first, need an account and the cloud, and are expensive.

Among mainstream apps, only Anki exposes FSRS. Only Clozemaster is built on real sentences in context, and it actually uses Tatoeba. **No major app is local-first with no account.** No app's marketing positions it on formal-vs-casual register, though one third-party review credits Babbel with more culture depth than Duolingo (see the Babbel row).

### Teardown table

| App | Core loop | Exercise types | Speaking / listening / AI | Content source and quality | # languages | SRS | Offline | Account |
|---|---|---|---|---|---|---|---|---|
| **Duolingo** | Linear "path" of bite-size lessons with streaks, XP, leagues and an energy limit ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/); [Duolingo blog](https://blog.duolingo.com/duolingo-energy/)) | Translate, tap tiles, match, listen-and-type, speak (K) | ASR speaking exercises; "the proportion of exercises that learners can answer by speaking has doubled" in 2026. Video Call (AI character conversation) moving to all Super subscribers by end-2026 ([Q3'26 letter](https://www.sec.gov/Archives/edgar/data/0001562088/000162828026069474/q3fy26duolingo9-30x26share.htm)) | Mixed human and AI. 148 courses built with generative AI launched in Apr 2025, roughly doubling the catalog, mostly beginner level. ~10% of contractors were cut in Jan 2025 as translation work moved to AI ([TechCrunch 2025-04-30](https://techcrunch.com/2025/04/30/duolingo-launches-148-courses-created-with-ai-after-sharing-plans-to-replace-contractors-with-ai); [Entrepreneur](https://entrepreneur.com/business-news/duolingo-will-replace-contract-workers-with-ai-ceo-says/490812)) | 40+ languages; ALR counted 35 courses with English instruction (2024 page) ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Proprietary ML model ("Birdbrain"/half-life regression) (K) | Limited, paid tier (K) | Optional at first, then nudged to sign up (K) |
| **Babbel** | Short 10–15-minute lessons aimed at conversation, with grammar and culture explained ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Dialogue fill-ins, multiple choice, speaking, Review manager (K) | **Babbel Speak** (AI voice dialogue) launched in 2025 ([Babbel press](https://www.babbel.com/press/en-us/releases/GSV150-2026)). A reported 2026 policy change uses voice data for AI training with no opt-out; this comes from an unverified aggregator (see Q4) | Human-written by linguists. ALR says it has deeper grammar and culture than Duolingo ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | ~14 (K) | Proprietary review scheduler (K) | Downloadable lessons (K) | Required (K) |
| **Busuu** (Chegg) | Units of lessons plus social correction by native speakers ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Flashcards, dialogues, writing and speaking submissions reviewed by the community (K) | ASR plus AI conversation features (K) | Human courses plus user-generated feedback. ALR says the Chinese course has "poor scaffolding, errors" and grammar is weak ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | ~14 (K) | Smart Review (proprietary) (K) | Premium only (K) | Required (K) |
| **Memrise** | AI-first app since its 2024 overhaul. Community courses were moved out on Mar 31 2024 to a separate site, which was kept alive through end-2025 with a partial return discussed ([Memrise help](https://memrise.zendesk.com/hc/en-us/articles/29804562432913-Will-Memrise-delete-Community-Courses); [Memrise CEO blog](https://memrise.com/blog/changes-to-memrise-update-from-our-ceo)) | Native-speaker video clips, flashcards | **MemBot** (OpenAI-based AI language partner). The Pronunciation Practice feature is being retired in favor of MemBot ([Wikipedia](https://en.wikipedia.org/wiki/Memrise)) | Official video courses plus formerly user-generated decks ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | ~20+ official (K) | Its own spacing ("efficient spacing" per [ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Pro only (K) | Required (K) |
| **Anki / AnkiDroid** | User-built or shared flashcard decks ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Any card type: cloze, audio, image ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | None built in; audio comes from add-ons or decks | User-generated shared decks, of variable quality | Any | **FSRS opt-in since 23.10** (SM-2 is still the default). AnkiDroid needs 2.17+ ([Anki FAQ](https://faqs.ankiweb.net/what-spaced-repetition-algorithm); [Anki forums](https://forums.ankiweb.net/t/anki-23-10-beta-1-4/34912?page=2)) | Fully offline (K) | Optional (only for AnkiWeb sync) (K) |
| **Lingvist** | Spaced-repetition vocab trainer with type-the-missing-word sentence cards and grammar tips ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Cloze typing, listening, "course wizard" for custom decks ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Listening practice; minimal speaking | Curated corpus sentences. ALR says the Russian course is weaker | Sources disagree: 4, 8, or 16 ([search summary of aggregators](https://www.alllanguageresources.com/best-language-learning-apps/)) | Proprietary adaptive SRS (K) | Limited (K) | Required (K) |
| **Speak** | Speaking-first. Learners repeat and produce answers aloud, then hold AI tutor conversations (K) | Speak-aloud drills, role-play, AI feedback (K) | Core product: ASR plus LLM tutor (OpenAI-backed) ([TechCrunch 2024-12-10](https://techcrunch.com/2024/12/10/openai-backed-speak-raises-78m-at-1b-valuation-to-help-users-learn-languages-by-talking-out-loud)) | Human-designed curriculum plus AI generation (K) | 6 per Benzinga (EN, KO, ES, JA, FR, IT); other listings say 7–11 ([Benzinga 2025-11](https://www.benzinga.com/news/topics/25/11/48975908/this-1-billion-ai-startup-backed-by-openai-khosla-ventures-just-hit-100m-revenue-racing-to-beat-duolingo); [Adapty](https://adapty.io/paywall-library/speak-language-learning/)) | n/a | No (cloud ASR/LLM) (K) | Required (K) |
| **Pimsleur** | Audio-first, 30-minute graduated-recall lessons that "downplay grammar" ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Listen and respond orally; flashcards and quick-match games in-app (K) | Audio; voice coach (ASR) (K) | Human-produced, professional audio | 50–51 ([search summary](https://www.alllanguageresources.com/best-language-learning-apps/)) | Graduated-interval recall (Pimsleur's own method) (K) | Downloadable audio (K) | Required (K) |
| **Clozemaster** | Fill-in-the-gap sentences from a frequency-ordered sentence list, with game points and levels ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Cloze multiple choice or typing, listening (K) | TTS audio; no AI conversation (K) | **Tatoeba-sourced sentences** (and some others), so quality varies (K) | 50–66 language pairs ([search summary](https://www.alllanguageresources.com/best-language-learning-apps/)) | Simple fixed-interval review (K) | Limited (K) | Required (K) |
| **LingQ** | Read and listen to authentic or imported content; tap words to make "LingQs" ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Reading, listening, vocab review ("clunky" per ALR) | Audio, TTS, imports | Imported or user-generated plus a library | ~45 (K) | Basic SRS (K) | Limited (K) | Required (K) |
| **Mondly** (Pearson) | Short exercises plus daily challenges ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | ALR says it uses the "same exercises for all languages and levels" | Chatbot, ASR, AR/VR (K) | Templated across languages ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | 41 ([search summary](https://www.alllanguageresources.com/best-language-learning-apps/)) | n/a (K) | Partial (K) | Required (K) |
| **Drops** (Kahoot!) | 5-minute visual vocab sessions; free use is capped at 5 min per 10 hours ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Swipe and match pictograms | Native audio; no ASR (K) | Curated vocab only, no grammar; quality varies by language ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | 40–45+ ([search summary](https://www.alllanguageresources.com/best-language-learning-apps/)) | Internal spacing (K) | Premium (K) | Required (K) |
| **HelloTalk** | Social language exchange chat plus a community feed ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Chat, voice messages, in-chat corrections, translation (K) | Human voice and voice rooms; AI translate and correct (K) | User-generated (other learners) | 150+ (K) | None | No | Required (K) |
| **Praktika** | Lessons with AI avatar tutors ([TechCrunch 2024-05-22](https://techcrunch.com/2024/05/22/praktika-raises-35-5m-to-use-ai-avatars-to-make-learning-languages-feel-more-natural)) | Conversational role-play | Core product: ASR, LLM, animated avatar | AI-generated | Originally English-focused, now multi-language (K) | n/a | No | Required |
| **Talkpal** | GPT-based chat or voice tutor with role-play and debates ([Unite.AI](https://www.unite.ai/talkpal-review/)) | Chat, call mode, characters, sentence mode | AI voice | AI-generated; reviews are mixed to critical ([Medium review 2025-01](https://oh-yeah-sarah.medium.com/talkpal-review-in-depth-testing-by-a-language-learning-expert-7eb1f6fbdd4a); [Lingopie](https://lingopie.com/blog/talkpal-ai-review/)) | 57+ (K) | n/a | No | Required |
| **Langotalk** | AI immersion chat, "almost 100% in target language" even at beginner level ([FluentU](https://fluentu.com/blog/reviews/langotalk)) | Text and voice chat with AI personas | AI voice | AI-generated | ~10+ (K) | Vocab saved (K) | No | Required |
| **Loora** | AI English speaking tutor (English only) (K) | Voice conversation | Users say "you'll forget that you're talking to an AI" ([Trustpilot](https://ca.trustpilot.com/review/loora.com)) | AI | 1 (English) (K) | n/a | No | Required |

### Cited Findings
- Duolingo now lets learners answer twice as many exercises by speaking as at the start of 2026. Video Call goes to all Super subscribers by end of 2026, and Max is being sunset with its subscribers moved to Super Family at the same price — [Duolingo Q3 2026 shareholder letter](https://www.sec.gov/Archives/edgar/data/0001562088/000162828026069474/q3fy26duolingo9-30x26share.htm)
- Duolingo launched 148 AI-built courses on 2025-04-30, roughly doubling its catalog. Users complained of inaccurate content and some deleted the app — [TechCrunch](https://techcrunch.com/2025/04/30/duolingo-launches-148-courses-created-with-ai-after-sharing-plans-to-replace-contractors-with-ai); [The 74](https://www.the74million.org/article/as-duolingo-turns-to-ai-some-users-say-language-app-has-joined-the-dark-side/)
- Memrise moved its community courses off the main app on 2024-03-31. In Nov 2025 it said it was "not shutting Community Courses down" — [Memrise help center](https://memrise.zendesk.com/hc/en-us/articles/29804562432913-Will-Memrise-delete-Community-Courses); [Memrise blog](https://memrise.com/blog/changes-to-memrise-update-from-our-ceo)
- In Anki, FSRS is opt-in (since 23.10) and SM-2 is still the default. Users have to calculate weights per preset, and AnkiDroid 2.17+ is required — [Anki FAQ](https://faqs.ankiweb.net/what-spaced-repetition-algorithm); [Anki forums](https://forums.ankiweb.net/t/anki-23-10-beta-1-4/34912?page=2); [fsrs4anki](https://github.com/open-spaced-repetition/fsrs4anki)
- Babbel launched the AI voice feature "Babbel Speak" in 2025 — [Babbel press](https://www.babbel.com/press/en-us/releases/GSV150-2026)

### Inferences
- **FSRS is a real differentiator in consumer apps.** None of the polished consumer apps advertises FSRS. Only power users get it, through Anki, and even there it is opt-in and needs manual tuning. Spark Lingo can offer "FSRS with zero configuration" as a consumer-grade feature.
- **Clozemaster is the closest analog to Spark Lingo** (Tatoeba plus sentence cloze). Its known weaknesses are an unsophisticated scheduler, a dated UI and no register or word-family layer, so Spark Lingo can position itself as "Clozemaster done right."
- **Duolingo's AI-content push creates an opening** for "real human sentences" as a trust message, given the documented backlash.

### Gaps
- Not verified this session (all marked (K)): exact exercise lists, offline policies, account requirements and SRS internals for Babbel, Busuu, Memrise, Lingvist, Speak, Pimsleur, Clozemaster, LingQ, Mondly, Drops, HelloTalk, Praktika, Talkpal, Langotalk and Loora. Also Duolingo's Birdbrain/HLR scheduler. Verify against the store listings and help centers.
- I found no primary source for Praktika's 2026 language count, or for Clozemaster's exact Tatoeba share and scheduler.
- Language counts for Lingvist and Clozemaster conflict across aggregators.

---

## Q2. Ratings, downloads, MAU/DAU and revenue

### Takeaway
Duolingo is the only competitor that discloses audited figures:
- **Q3 2026:** 64.9M DAU (+29%), 153.1M MAU, 13.1M paid subscribers, $309M revenue.
- **FY2026 guidance:** $1.221B revenue.

Every other competitor's figures are estimates or self-reported. Speak is the fastest-rising AI-native competitor, at a reported $100M+ annualized revenue.

### Cited Findings
**Duolingo, Q3 2026** — [shareholder letter / 8-K](https://www.sec.gov/Archives/edgar/data/0001562088/000162828026069474/q3fy26duolingo9-30x26share.htm)
- DAU 64.9M (+29% YoY from 50.5M); MAU 153.1M (+13% from 135.3M); paid subscribers 13.1M (+14% from 11.5M).
- Revenue $309.0M (+14%); bookings $316.1M (+12%); subscription revenue $270.0M (+18%); adjusted EBITDA $78.7M (25.5% margin).
- Guidance: FY2026 revenue $1,221M (+18%), FY2026 bookings $1,296M; Q4 revenue $322M.
- Revenue beat the ~$303M consensus; adjusted EPS of $0.54 missed the $0.57 consensus — [Investing.com transcript](https://www.investing.com/news/transcripts/earnings-call-transcript-duolingo-q3-2026-revenue-beats-as-users-accelerate-93CH-4996909)

**Duolingo, other metrics**
- More than 1.1B cumulative worldwide downloads by end-Dec 2025; 4.5M+ downloads in Japan in 2025 — [Sensor Tower JP](https://sensortower.com/ja/blog/duolingo-genshin-collaboration-JP)
- About 19M weekly active users in the US, the highest engagement among US education apps, and #2 by downloads (Oct 22 – Nov 21, 2025) — [Sensor Tower](https://develop.sensortower.com/blog/top-5-education-apps-us-20251121)

**Babbel** (private; figures conflict)
- Revenue was ~€352M in 2024 per an aggregator, which I treat as unverified — [Statista](https://statista.com/statistics/1240459/babbel-annual-revenue) / aggregator summaries
- Revenue was ~$300M, about 6x growth under the former CEO (Oct 2024) — [TechCrunch 2024-10-10](https://techcrunch.com/2024/10/10/babbel-co-founder-markus-witte-will-once-again-run-the-company-replacing-ceo-arne-schepker/)
- Revenue was €247M in 2022 — [Wikipedia](https://en.wikipedia.org/wiki/Babbel)
- Babbel reportedly dropped its IPO plans and named a new CEO in June 2025 — [Rutab](https://rutab.net/b/finances/2025/06/27/babbel-naznachila-novogo-ceo-i-otkazalas-ot-planov-ipo.html) (secondary)

**Busuu** (Chegg)
- Q2 2025: Busuu revenue rose 15% YoY and was guided to ~$48M for 2025. Chegg's total subscribers were 2.6M, down 40%, which is a Chegg-wide figure, not Busuu's — [Investing.com Chegg Q2 2025 transcript](https://www.investing.com/news/transcripts/earnings-call-transcript-chegg-q2-2025-beats-eps-forecast-but-stock-tumbles-93CH-4171565)
- Chegg's total Q3 2026 revenue was $46.5M (-40% YoY). No Busuu breakout was found — [GlobeNewswire 2026-11-03](https://globenewswire.com/news-release/2026/11/03/3394197/0/en/chegg-reports-third-quarter-2026-earnings.html)

**Speak**
- Raised a $78M Series C at a ~$1B valuation in Dec 2024 — [TechCrunch](https://techcrunch.com/2024/12/10/openai-backed-speak-raises-78m-at-1b-valuation-to-help-users-learn-languages-by-talking-out-loud); [Bloomberg](https://www.bloomberg.com/news/articles/2024-12-10/openai-backed-language-tutor-startup-doubles-value-to-1-billion)
- Revenue was $100M+ annualized and ~15M downloads, per Benzinga citing Forbes (Nov 2025) — [Benzinga](https://www.benzinga.com/news/topics/25/11/48975908/this-1-billion-ai-startup-backed-by-openai-khosla-ventures-just-hit-100m-revenue-racing-to-beat-duolingo)
- Global in-app revenue was ~$5M in Feb 2026 per AppMagic, with the US overtaking South Korea as a top market thanks to Spanish — [Huxiu 2026-04](https://www.huxiu.com/article/4850555.html). This conflicts with Similarweb's $5–10M/yr estimate — [Similarweb](https://www.similarweb.com/company/speak.com)

**Praktika**
- Raised $35.5M (May 2024); at that time it had ~1.2M MAU and ~$20M revenue over the prior 12 months — [TechCrunch](https://techcrunch.com/2024/05/22/praktika-raises-35-5m-to-use-ai-avatars-to-make-learning-languages-feel-more-natural). No 2025–26 figures were found.

**Store ratings** (snapshots from aggregators, 2026; verify live)

| App | Google Play | App Store |
|---|---|---|
| Duolingo | 4.6–4.8 (~51M reviews, 500M+ downloads) | — |
| Babbel | 4.4–4.5 (~1.13M reviews, 50M+ downloads). Its newest German reviews average 1.9–2.9 ([DEV Community](https://dev.to/mdcurt/babbel-has-a-45-on-google-play-its-last-20-german-reviews-average-19-4m6a)) | — |
| Busuu | 4.7 (1.24M reviews, 50M+ downloads) | US 4.7 (101K ratings) |
| Memrise | 4.2–4.6 (~1.57M reviews). The lower German figure is attributed to pricing changes ([kurslotse](https://www.kurslotse.de/en/apps/learning-apps/language-learning-apps/)) | — |
| Praktika | 4.6 (category listing) | 4.8 combined with Play, 1.2M+ ratings (vendor claim) ([Praktika blog](https://praktika.ai/blog/best-language-learning-apps)) |
| HelloTalk | **3.4** (~239K reviews) | 4.6 |

Rating sources: [apprundown](https://apprundown.com/best/language-learning-apps); [unstar.app](https://unstar.app/blog/duolingo-babbel-rosetta-stone-busuu-memrise-language-learning-apps-ranked-2026); [thedroidguy](https://thedroidguy.com/language-learning-apps-1295834).

### Inferences
- **Lifetime star averages hide recent sentiment.** Babbel's lifetime 4.5 coexists with recent German reviews averaging around 2. A new app with a 4.7+ recent rating can compete on "recent ratings" in the store.
- Duolingo's DAU/MAU ratio is about 42% (64.9 / 153.1), which is the habit benchmark to aim for.
- Duolingo's subscriber count (+14%) is growing much more slowly than its DAU (+29%), so most growth is in free users. Free users are the audience a no-paywall app competes for.

### Gaps
- I found no public 2025–26 Sensor Tower, AppMagic or data.ai ranking of language apps by downloads or revenue. Statista charts exist but their figures are inside images.
- I found no store ratings or review counts for Lingvist, Clozemaster, LingQ, Mondly, Drops, Pimsleur, Anki/AnkiDroid, Talkpal, Langotalk or Loora.
- I found no revenue figures for Memrise, Pimsleur, Mondly, Drops, HelloTalk, Talkpal or Lingvist.

---

## Q3. Pricing and paywall models

### Takeaway
Freemium with friction (Duolingo's energy, Drops' time cap) dominates the mass market. Curated apps are paid subscriptions at about $7–20/mo, and AI tutors charge the most (Speak: $19.99/mo). Lifetime plans survive only at Drops and Rosetta Stone among the apps reviewed.

### Cited Findings
- **Duolingo energy model:**
  - Energy replaced hearts for free users in 2025 (tested Jul 2025, rolled out by Sep 2025). Free users get 25 energy points, and every exercise drains energy, not only mistakes; streaks of correct answers restore some — [Duolingo blog](https://blog.duolingo.com/duolingo-energy/); [Android Authority](https://androidauthority.com/quitting-duolingo-energy-system-3599842)
  - Super/Max subscribers get unlimited energy. Backlash included change.org petitions to restore hearts — [change.org](https://www.change.org/p/duolingo-hearts-not-energy)
  - Max is being sunset in favor of Super, which includes Video Call — [Q3'26 letter](https://www.sec.gov/Archives/edgar/data/0001562088/000162828026069474/q3fy26duolingo9-30x26share.htm)
- Prices from [ALR](https://www.alllanguageresources.com/best-language-learning-apps/) (page dated May 2024):

| App | Price |
|---|---|
| Babbel | $6.95/mo (annual) to $12.95/mo (monthly) |
| Busuu | $5.41/mo (12-month) or $9.99/mo |
| Memrise | $8.99/mo; substantial free content |
| Lingvist | $19.99/mo or $79.99/yr |
| Pimsleur | $14.95/mo basic, $19.95/mo premium |
| Clozemaster | Most features free; Pro $8/mo or $60/yr |
| LingQ | $12.99/mo |
| Mondly | $9.99/mo for one language or $47.99/yr |
| Drops | Free for 5 min per 10 hours; $9.99/mo |
| HelloTalk | Free core; VIP from $4.99/mo |
| Anki | Desktop and AnkiDroid free (iOS is paid (K)) |

- Drops lifetime was reported at $160 (2025–26 aggregator) — [linguadrop](https://linguadrop.com/en/alternatives/drops)
- Speak Premium is $19.99/mo or $99.99/yr — [Adapty paywall library](https://adapty.io/paywall-library/speak-language-learning/)

### Inferences
- A free app with no energy limit and no account directly answers the most visible Duolingo complaint, the 2025 energy backlash.
- AI tutors cost about $100/yr because LLM and ASR inference has a real marginal cost. A local-first app has near-zero marginal cost, so "free forever" or a cheap lifetime unlock is sustainable for it.

### Gaps
- 2026 list prices were not verified on the vendors' own sites. Talkpal, Praktika, Langotalk and Loora pricing was not retrieved.

---

## Q4. Signature differentiators and criticisms

### Takeaway
Each incumbent is known for one thing, and its main criticism follows from that thing:
- **Duolingo:** gamification, but it is shallow and now padded with AI content.
- **Babbel:** structure, but few languages and declining recent sentiment.
- **Anki:** power, but you must build it yourself.
- **Clozemaster:** sentences in context, but dated.
- **HelloTalk:** real people, but low Play rating and social noise.
- **AI tutors:** conversation, but expensive, of variable accuracy, and cloud-dependent.

### Cited Findings

| App | Known for | Criticized for |
|---|---|---|
| Duolingo | Fun, convenient, accessible gamification ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Weak for Asian languages and shallow for serious learners ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)); AI-first backlash ([The 74](https://www.the74million.org/article/as-duolingo-turns-to-ai-some-users-say-language-app-has-joined-the-dark-side/)); energy paywall backlash ([Android Authority](https://androidauthority.com/quitting-duolingo-energy-system-3599842)); a PCWorld writer says paying made it "easier," which was "the problem" ([PCWorld](https://www.pcworld.com/article/2924235/duolingo-got-easier-when-i-paid-for-it-that-was-the-problem.html)) |
| Babbel | Logical structure, grammar and culture, audio ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Recent reviews drop to 1.9–2.9 in German markets ([DEV](https://dev.to/mdcurt/babbel-has-a-45-on-google-play-its-last-20-german-reviews-average-19-4m6a)); reported voice-data-for-AI policy with no opt-out (aggregator, unverified) |
| Busuu | Native-speaker community corrections ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Weak grammar; Chinese course errors ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) |
| Memrise | Native-speaker videos, MemBot ([Wikipedia](https://en.wikipedia.org/wiki/Memrise)) | Removing user-generated community courses alienated its core users ([Eurolinguiste](https://eurolinguiste.com/?p=4928)); German rating is down to 4.2, attributed to pricing ([kurslotse](https://www.kurslotse.de/en/apps/learning-apps/language-learning-apps/)) |
| Anki | Powerful, flexible SRS ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Deck-building effort; not language-specific ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) |
| Lingvist | Efficient vocab in sentences ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Few languages; weaker Russian course ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) |
| Speak | Speaking-out-loud AI tutor ([TechCrunch](https://techcrunch.com/2024/12/10/openai-backed-speak-raises-78m-at-1b-valuation-to-help-users-learn-languages-by-talking-out-loud)) | "Offering lags behind Duolingo" ([eMarketer](https://www.emarketer.com/content/speak-reaches-unicorn-status-ai-language-tutoring--offering-lags-behind-duolingo)); few languages |
| Pimsleur | Gets you speaking fast ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Little grammar; highest price |
| Clozemaster | Contextual sentences, strong free tier ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Game style not for everyone ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) |
| LingQ | Authentic or imported content ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Clunky word review; overpriced extras ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) |
| Mondly | Cheap trip prep ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Identical templates across languages; shallow ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) |
| Drops | Visual 5-minute vocab ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | No grammar; uneven quality ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) |
| HelloTalk | Free chat with natives ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) | Play rating of 3.4 ([search summary](https://apprundown.com/best/language-learning-apps)); cartoonish UI ([ALR](https://www.alllanguageresources.com/best-language-learning-apps/)) |
| Talkpal | Many languages and AI modes ([Unite.AI](https://www.unite.ai/talkpal-review/)) | Overclaimed "fluency" ([Lingopie](https://lingopie.com/blog/talkpal-ai-review/)); expert review mostly negative ([Medium](https://oh-yeah-sarah.medium.com/talkpal-review-in-depth-testing-by-a-language-learning-expert-7eb1f6fbdd4a)) |
| Langotalk | Immersive target-language chat ([FluentU](https://fluentu.com/blog/reviews/langotalk)) | "Can't replace real conversations" ([FluentU](https://fluentu.com/blog/reviews/langotalk)) |
| Loora | Natural-feeling English AI conversation ([Trustpilot](https://ca.trustpilot.com/review/loora.com)) | Access and billing complaints ([Trustpilot](https://ca.trustpilot.com/review/loora.com)) |

### Inferences
Spark Lingo's possible unique position is the combination of five things: real human sentences, FSRS, explicit register (formal vs casual), word-family morphology, and privacy (no account, local data, no voice harvesting). No incumbent combines more than two of these. Clozemaster has real sentences and some SRS; Anki has FSRS and is local.

### Gaps
- I did not do a systematic Reddit r/languagelearning sentiment sweep within the tool budget, so the qualitative sentiment above rests on reviews and press.
- The Babbel voice-data policy claim needs a primary source.

---

## Q5. Underserved languages

### Takeaway
Languages with large speaker bases but thin, low-quality app coverage include:
- Thai (~60M speakers)
- Tagalog/Filipino
- Malay
- Bengali
- Spoken Arabic dialects (Egyptian, Levantine)

Duolingo lacks Tagalog, Malay and Thai per Ling's comparison. Coverage of these comes mostly from niche apps (Ling, uTalk) or tutors. The evidence is mostly vendor-authored.

### Cited Findings
- Ling argues that coverage gaps follow where apps make money rather than difficulty. It cites Thai (~60M speakers), where tones need native audio in every lesson, and Bengali as ignored despite large speaker bases — [Ling blog](https://ling-app.com/blog/underrated-languages/)
- Ling lists Tagalog, Malay and Thai as available on Ling but not on Duolingo — [Ling: languages Duolingo doesn't have](https://ling-app.com/blog/languages-duolingo-doesnt-have/)
- Preply says Tagalog has fewer resources because popular platforms don't prioritize it, and recommends Ling, HelloTalk and tutors — [Preply](https://preply.com/en/blog/best-apps-to-learn-tagalog/)
- uTalk says it supports Egyptian Arabic, while the competitors in its comparison table don't — [uTalk](https://utalk.com/news/what-languages-can-you-learn-on-utalk-full-list-and-comparison/)
- ALR rates Duolingo as weak for Asian languages, Busuu's Chinese as error-prone, and Rocket Languages as weaker for Arabic and Chinese — [ALR](https://www.alllanguageresources.com/best-language-learning-apps/)

### Inferences
- **Coverage gap:** If Spark Lingo's 15 languages include Thai, Tagalog, Malay, Hindi or Arabic, it competes mainly against weaker niche apps rather than against Duolingo or Babbel.
- **Register gap:** Register guides matter most in these languages. Examples include Thai polite particles (khrap/kha), Malay/Indonesian formal vs colloquial, MSA vs dialect in Arabic, Hindi aap/tum/tu, and Japanese/Korean speech levels. That makes formal-vs-casual a particularly strong differentiator there.
- **Tatoeba caveat:** Tatoeba sentence counts vary widely by language and are much thinner for Thai, Tagalog and Malay than for European languages (K). Check the per-language counts on tatoeba.org before committing; thin corpora may need curated additions.

### Gaps
- I found no independent, comparative study of course quality for these languages; the sources are vendors with an interest.
- Duolingo's current (2026) course list was not checked against the 148 AI-course expansion. Some of these languages may now exist as AI-generated beginner courses.
- Tatoeba per-language sentence counts were not retrieved this session.
