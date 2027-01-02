# Spark Lingo v1: product spec

This is the contract for the new Flutter app. Stages 3–5 (engine, content, screens) build exactly what is written here, and tests check this spec, never the old JS app. Anything this spec does not cover needs the owner's yes before it is built; add it here when it is approved.

Evidence behind the engine rules lives in `reports/Spark Lingo Stage 1 research.md` (cited below as *the report*). This spec states the rules; the report states why.

## 1. Owner decisions

| Date | Topic | Decision |
|---|---|---|
| 2026-12-07 | Direction | A new app, not a port; clean break from old saves. |
| 2026-12-08 | Content | Package A: Tatoeba sentences and translations; licence-filtered Tatoeba and Lingua Libre audio; Kaikki glosses as a separate CC BY-SA file. Common Voice dropped. |
| 2026-12-08 | Launch languages | Spanish, Portuguese, French, Italian, German, Indonesian, Dutch, Turkish, Swedish, Russian, plus English, each taught both ways (20 courses). |
| 2026-12-08 | Scheduler | FSRS-6, written from py-fsrs v6.3.4, tested against its published vectors. |
| 2026-12-08 | Learner | Adult beginner on a phone, 5–15 minutes a day, aiming for A1–A2. |
| 2026-12-08 | Sparky (AI partner) | Later, after v1. |
| 2026-12-08 | Accounts | Account required. Sign in with Apple, Google or an email link. |
| 2026-12-08 | Progress storage | Device first, synced to the account when online. |
| 2026-12-08 | Money | Free at launch. No ads, no paywall. |
| 2026-12-08 | First lesson | About 3 minutes. |
| 2026-12-08 | Weekly rhythm | Set right after the first lesson. |
| 2026-12-08 | Unit order | Word frequency, grouped into units with one can-do goal each. |
| 2026-12-08 | Unit size | About 20 sentences. |
| 2026-12-08 | Daily new sentences | 10 by default, learner can set 5–20; due reviews always come first. |
| 2026-12-08 | Reading shelves | Unlock when the learner knows 95% of a shelf's words. |
| 2026-12-08 | Retry grading | Hard after a located-error retry; Again after a hint or reveal. |
| 2026-12-08 | Retention | Fixed at 0.90. |
| 2026-12-09 | Design direction | A · Seed packet (section 10). |
| 2026-12-09 | This spec | Approved, including the section 13 defaults. |
| 2026-12-09 | Storage | Learner data on the device lives in SQLite through drift (not shared_preferences), so the review log can grow past the browser's ~5 MB key-value cap without rewriting the whole history. |
| 2026-12-09 | Listening drills | A drill-result record (synced, union) stores each "which did you hear?" answer, so *heard correctly X of N* (5.7) comes from saved answers. |
| 2026-12-09 | Speaking skip | "I said it, skip" is saved in the review log with no grade: it does not move the card's next review and counts in no measure. |
| 2026-12-09 | Can-do task answers | Stored only in the can-do result, never in the review log, so task sentences never become cards or change any measure. |
| 2026-12-09 | Daily new limit | One limit per learner, shared by all courses. |
| 2026-12-09 | Recall accuracy | "First-try correct" means right on the first try without a hint or the reveal. |
| 2026-12-13 | Target change mid-week | A week is judged by the target in force when the week ends; weeks before the first target use the first target set. |
| 2026-12-13 | Can-do re-checks | Only a unit's first check counts toward *matches* (the only one on unseen sentences); later checks are kept and shown. |
| 2026-12-13 | Small can-do tasks | A task is strong at four fifths or more right (3 of 3, 4 of 4, 4 of 5). |
| 2026-12-13 | Known-word success | Any Good or Hard answer counts as a successful productive review, including a new sentence's recall round. |
| 2026-12-13 | Learner record | No separate Learner table: the learner's id is their sign-in account, and the interface language is a synced setting (last write wins), so it follows them to every device. |
| 2026-12-13 | Anonymous sessions | Learner tables are reachable only with a real account (Apple, Google or email link); an anonymous session cannot sync. |
| 2026-12-09 | Weekly target history | A target-change record (synced, union) stores every change of the weekly target, so each past week is judged against the target set at that time (5.4). |
| 2026-12-15 | Content build | A pinned Python build step in `tool/content/` (uv; Stanza, simplemma, pymorphy3, zeyrek) turns archived Tatoeba exports into course files. Build-time only; nothing from it ships in the app. Every analyser model is named explicitly and trained only on commercially usable data. |
| 2026-12-15 | Content files | One read-only SQLite file per course plus a separate CC BY-SA gloss file, opened by drift as a second database next to the learner database. Content ships with app releases in v1. |
| 2026-12-15 | Retired sentences | A sentence Tatoeba merges or removes stays as a retired item with an alias to its survivor, resolved when the app reads it; learner logs are never rewritten. |
| 2026-12-15 | Credits | The sentence's current Tatoeba owner is credited, with both sentence ids linked so the history is one tap away. |
| 2026-12-15 | Audio | Human clips only where the recorder's licence allows commercial use (CC0, CC BY, CC BY-SA), checked against each export's licence snapshot because one recorder's setting covers all their clips; the device voice covers every course. Each build reports which languages have human sentence audio (at research time: en, ru, de, fr, it; Lingua Libre adds mostly single words). Clips are kept in their original format or converted to AAC without trimming or levelling. |
| 2026-12-15 | Can-do goals | Written in the owner's own words; CEFR is cited by level only, never quoted. |
| 2026-12-15 | Interface strings | Flutter gen-l10n (ARB). How they are translated: see the 2026-12-22 row. |
| 2026-12-15 | Pilot course | Turkish–English in both directions, then Indonesian, then all 20. |
| 2026-12-16 | Analysers | Turkish lemmas and morpheme tags from zeyrek 1.0.0 (Zemberek dictionaries and disambiguation model, Apache-2.0), with simplemma 2.0.0 as a second opinion; English lemmas from simplemma 2.0.0, with names found by capitalisation (no tagger). Stanza is not used: its taggers depend on the CoNLL 2017 word vectors, which are CC BY-NC-SA 4.0. Other languages' analysers are chosen when their courses are built. |
| 2026-12-15 | Answer matching | A typed answer matches when both texts are equal after one fold, the same in the content build and the app (`lib/engine/text/fold.dart`, `tool/content/spark_content/fold.py`, one shared golden table): letters and accents joined, capital and small letters equal (Turkish I/ı and İ/i for Turkish; İ is i in every language), ß = ss (German), ё = е (Russian), all apostrophe styles equal, ‐ and ‑ = -, punctuation and extra spaces ignored. Accents and hyphens count. Stored sentence text is never changed. |
| 2026-12-20 | First release | All 20 courses and 11 interface languages, as section 2 says. Turkish–English is built to a working lesson first; the others repeat the method. |
| 2026-12-20 | Email sign-in | A six-digit code typed into the app, not a link: mail scanners can use up a link, and a link fails when opened on another device. Replaces "email link" in the 2026-12-08 and 2026-12-13 rows. |
| 2026-12-20 | Sign in with Apple | Added with the iPhone release. Android offers Google and the email code. |
| 2026-12-20 | Store reviewer | One prepared account signs in with a password behind a small *Use a password* option, because Google's reviewers need a login without one-time codes. The owner sets the password; it is never in the repo. No one else can create a password. |
| 2026-12-20 | Consent per device | Crash-report and statistics consent is asked on each device and is not synced. The two fields leave the synced settings in the pull request that builds the consent screen. |
| 2026-12-20 | Google Play 2027 rules | Foldable support and restoring sign-in on a new phone are part of v1. |
| 2026-12-20 | Contributor cap | No contributor supplies more than 30% of a language's word counts when words are ranked; the weights are reported by each build. |
| 2026-12-20 | Turkish A1 affixes | The 26 morpheme tags below (section 4), after a 300-token check by an AI model (97.7% segmented correctly); a native speaker confirms them in the course review. Every other tag is A2. |
| 2026-12-20 | Derived words | A derived word with its own dictionary entry (Turkish *oyuncu*, *önemli*) counts as its own word; otherwise its root counts. |
| 2026-12-20 | Varied units | In every course, each taught sentence brings at least one new word; at most 4 of a unit's 20 taught sentences contain a name the unit is not about; one writer supplies at most 10 of them (section 11). A unit these rules leave short stays short. |
| 2026-12-22 | Interface translation | Claude translates every new interface string into all 11 interface languages as it is built. A native speaker's check is welcome but not required. This covers interface strings only; course sentences and translations stay human-written (goals: see 2026-12-30). Replaces "translated by native speakers with a second native review" (2026-12-15). |
| 2026-12-22 | First-exposure choice | The multiple-choice question offers the sentence's own human translation and three human translations of other sentences in the same unit, in a fixed shuffled order. |
| 2026-12-22 | Tiles | The tile format shows only the sentence's own words, shuffled; no extra words (changed on 2026-12-31 for one-word sentences only). |
| 2026-12-22 | Fonts | Bitter and Golos Text are bundled from their official repositories under the SIL Open Font Licence, with the licence files. |
| 2026-12-23 | Platform code | The data layer may ask `lib/platform/` how to store and open files; only `lib/platform/` picks code by platform (`test/architecture_test.dart`). |
| 2026-12-23 | Web course files | On the web, course files are bundled Flutter assets served from the app's own origin (under `assets/assets/content/`, with content-hashed names), not `/courses/`. |
| 2026-12-23 | Protecting progress | Android backs up progress only; the backup file can be imported as well as exported, never changing consent; a small local error log is kept (section 6). |
| 2026-12-30 | Can-do goals | Claude drafts each unit's goal and statements in simple English; the owner edits and approves them before release. Still never copied from CEFR, ACTFL or a course book. Replaces "written by a person" (section 4) and "written in the owner's own words" (2026-12-15). Course sentences and their translations stay human-written. |
| 2026-12-30 | Choosing sentences | A goal names phrases (words said side by side) as well as keywords; how they choose is in section 11. |
| 2026-12-30 | Community check | Speakers from the community (Reddit first) check each course from a numbered sheet. A sentence two people flag leaves the course (how checks are counted: 2026-12-31). The app and the store say *community-checked*, never *reviewed by a native speaker*. Replaces native-speaker review for sentences and goals. |
| 2026-12-31 | One-word sentences | A sentence of one word (*Merhaba.*) gets up to three wrong tiles, because its own tile alone would answer it. They are first words of longer sentences in the same unit (a capital letter gives nothing away), never a word that is a whole sentence of the unit (*Selam* could be right too). Every other sentence still shows only its own words. |
| 2026-12-31 | Community check, counted | Readers answer OK, Problem or Not sure for every sentence, on one sheet per unit. A sentence is community-checked when at least three readers who grew up with the language and read English well answered for it, none has a problem with it and at least two say OK. One problem with a reason puts it on hold; a second removes it. A problem without a reason yet keeps the sentence open. Sentences on hold or removed are left out of the next build through the goals file's `rejected` list. A sentence a reader does not name has no answer from them and is open, not approved. A changed text needs new answers. Answers are kept in the public repository under a reader code, with a short reason and never a name or contact. The app and the store may give the real count (*N of 500 sentences community-checked*); a course is called *community-checked* only when all its sentences are. |
| 2027-01-02 | Sentences for the reading shelves | The Turkish course gets six shelves: Family, At home, Food and drink, Daily routine, Asking for help, Finding places; about 200 new Tatoeba sentences. A shelf uses only words and endings the course has already taught, shortest sentences first, and no sentence twice. Claude reads every sentence and turns bad ones down. The community checks them too, on their own sheets and counted apart from the 500. The full rule is in section 11. |
| 2027-01-02 | Word corrections | Where the word analysis reads a word wrongly (*adım*, my name, as step) or the dictionary lists a crude or unfitting sense, Claude corrects the word behind it or chooses among the dictionary's own meanings, word for word. No meaning is written and no sentence is changed. |

## 2. Product

**Promise:** learn a language from real sentences people wrote, each brought back just before you would forget it, with every number on screen earned by your own answers.

**Learner:** an adult beginner studying alone on a mid-range phone in short sessions. They may speak any of the 11 interface languages. They want to understand and say everyday sentences (A1–A2), not pass a test.

**In v1:**
- 20 courses: each launch language learned from English, and English learned from each launch language.
- New sentences, reviews, recall feedback, can-do checks, reading shelves, listening and word-level speaking checks.
- Account sign-in, device-first sync, backup export, account deletion.
- Interface in all 11 languages.
- Android first, then iOS, then the self-hosted web.

**Not in v1:** Sparky or any AI-written text; subscriptions, paywalls or ads; leagues, friends or social features; placement tests; courses between two non-English languages; the later languages (section 12).

## 3. Learner journey

1. **First open:** a welcome screen in the device language (falling back to English) says what the app is in one sentence. One button: *Start*.
2. **Course:** "I speak" and "I want to learn". Picking a launch language as "I speak" offers English to learn; picking English offers the ten launch languages.
3. **Sign in:** Google or a six-digit email code (and Apple on iPhone). Needs a connection; offline, the screen says so and offers *Try again*.
4. **First lesson, about 3 minutes:** about 5 new sentences, each heard (when audio exists), seen with its translation, and answered once with one multiple-choice question; then one short recall round on the same sentences.
5. **Rhythm:** right after the first lesson: "How many days a week do you want to practise?" (3–7, default 4) and a reminder time (default: the current time of day). The reminder can be turned off. On the web there is no reminder (section 9). In the apps, a consent screen follows: crash reports and usage statistics, each off until the learner switches it on.
6. **Today:** the home screen from then on (section 8).
7. **Return visit:** due reviews come first, then new sentences up to the daily limit, then the next unit.
8. **Missed days or a missed week:** nothing is lost and nothing is said about it. Reviews that piled up are capped per session (section 5.8), and a new week starts fresh (on the first day of the week where the learner lives, section 5.4).
9. **Changing course:** from *You*. Each course keeps its own progress; the week's practice days count across courses.

## 4. Curriculum

- **Course** = one target language + one learner language. 20 at launch.
- **Item** = one Tatoeba sentence with its direct human translation, plus its words (tokens linked to glosses) and audio when a licensed clip exists.
- **Order:** sentences are ranked by the frequency of the hardest word they contain (rarest word rank, from that language's Tatoeba word counts), so the most useful words come first.
- **Unit** = about 20 taught sentences plus 3–5 reserved task sentences, grouped under one A1–A2 can-do goal written for the course (for example "introduce yourself"). Goals are drafted by Claude and approved by the owner, and the community checks each course (owner, 2026-12-30 and 2026-12-31); sentences are only selected, never written or edited.
- **Session size:** new sentences arrive 5 at a time.
- **Can-do check** at the end of each unit (section 5.5).
- **Reading shelves:** sets of Tatoeba sentences on one theme, ordered as a short read. A shelf unlocks at 95% known-word coverage and is labelled *easy read* at 98% (section 5.6).
- **Agglutinative languages (Turkish, Indonesian):** a word counts as known only when its stem and every productive affix on it are known. Stage 4 defines the affix lists per language.
- **Ordering details (owner, 2026-12-15):** ranks use lemma counts over all filtered sentences of the language; proper nouns never set a sentence's rank; one contributor's share of the counts is capped; compounds count as their own lemma and separable verbs as one. Units are filled frequency band first, then by topic within the band, and each build reports how far units depart from strict order.
- **Affix lists (owner, 2026-12-15):** written as morpheme tags (Turkish from zeyrek's tags; Indonesian a closed list including the meN- variants), split into A1 affixes that must be known and A2 affixes that are not yet required, and checked by hand on 300 tokens per language before they are fixed here.
- **Turkish A1 affixes (owner, 2026-12-20):** `A3pl` plural -lAr (also 3rd person plural on verbs); `P1sg` my -(I)m; `P2sg` your -(I)n; `P3sg` his/her/its -(s)I; `P1pl` our -(I)mIz; `P2pl` your (pl.) -(I)nIz; `P3pl` their -lArI; `Acc` accusative -(y)I; `Dat` dative -(y)A; `Loc` locative -DA; `Abl` ablative -DAn; `Gen` genitive -(n)In; `Ins` with -(y)lA; `Cop` copula -DIr; `Prog1` progressive -Iyor; `Past` past -DI; `Fut` future -(y)AcAk; `Aor` aorist -Ar/-Ir; `Neg` negation -mA; `Able` ability -(y)Abil; `Unable` inability -(y)AmA (Able + Neg in one suffix); `Inf1` infinitive -mAk (the dictionary form; gitmek istiyorum); `A1sg` I -(y)Im / -m; `A2sg` you -sIn / -n; `A1pl` we -(y)Iz / -k; `A2pl` you (pl.) -sInIz / -nIz.

## 5. Learning engine

The engine is pure Dart in `lib/engine/`, written test-first from this section. Every element has a rule, an honest number and a *do not build* list.

**Two kinds of number.**
- **Measures** (a rate or a judgement about the learner): each has a numerator, a denominator and a time window; stays hidden until its minimum sample exists; and comes with one line saying what it does not mean. The measures are the ones marked *honest number* below.
- **Counts and positions** (cards due, position in a lesson, days practised, new sentences left today, sentences started in a unit, weeks on rhythm): plain counts of the learner's own actions or of the content, shown as "X" or "X of Y" where Y comes from the learner's settings or the content files, never from a guess.

First-exposure multiple choice never counts toward any measure.

**Word.** A *word* is a lemma (dictionary form) as mapped in the course's content files (Stage 4). A word is **known** when at least one card containing it has a successful productive review (Good or Hard) more than a day after that word's first exposure, and that card's current retrievability is at least 0.8. This is computed from the review log and the content's token-to-lemma map; no separate word table is stored.

### 5.1 Recall-first cards
- **Rule:** first exposure is receptive (hear, see, one multiple-choice answer). Every later meeting gives the cue in the learner's language or as audio, and the learner builds (tiles), types or says the target before the reveal.
- **Format ladder:** tiles until two first-try tile successes, then typing. A one-word sentence has wrong tiles too (2026-12-31). Speaking is offered where speech recognition exists (5.7). The ladder is a bet; Stage 5 logs format per attempt so it can be measured.
- **Honest numbers:** *Recall accuracy, last 7 days* (today and the 6 local dates before) = productive attempts right on the first try without a hint or the reveal ÷ all graded productive attempts (skipped speaking answers excluded), per format, shown after 20 attempts, labelled "not a fluency measure". *Sentences you can produce* = cards answered correctly on the first try, without a hint, in a productive format more than a day after first exposure, with no Again since; all time; shown after 10 such cards; labelled "sentences you have produced from memory, not every sentence you could say".
- **Do not build:** multiple choice as the main review format; a "words learned" count of cards merely seen.

### 5.2 Feedback: locate, one retry, then reveal
- **Rule:** on a wrong answer, mark the first wrong word without showing the answer, and allow one retry. The miss is saved at once, as Again, and the retry completes the same record, so closing the app loses nothing. After a second miss, reveal the Tatoeba answer, plus a short "why" only if a person wrote a note for that pattern. Hints (first letter, then the key word) only on request.
- **FSRS grade** (owner decision): first-try correct = Good; correct after the located retry = Hard; correct after a hint or the reveal, or wrong after the retry = Again. The app never records Easy, but the engine implements all four grades, because the published test vectors use Easy.
- **Honest number:** *Fixed on retry* = retries correct ÷ first attempts wrong, last 30 days (today and the 29 local dates before), shown after 10 errors.
- **Do not build:** unlimited retries graded as correct; generated grammar explanations; a score % per lesson.

### 5.3 Spacing with FSRS-6
- **Rule:** FSRS-6 with the 21 default parameters, implemented from py-fsrs v6.3.4's formulas; desired retention fixed at 0.90. Learning steps of 1 minute and 10 minutes and a relearning step of 10 minutes, as py-fsrs; maximum interval 36,500 days.
- **Fuzz:** on in the app, off in the vector tests. The fuzz is deterministic: its random number is seeded from the card id and the review-log id (FNV-1a over both ids' UTF-8 bytes, then mulberry32, in 32-bit arithmetic that browsers compute exactly), so replaying the same logs on any device or after a backup import gives the same due dates.
- **Card start:** a card enters FSRS at its first productive attempt (the recall round of the lesson that introduced it), not at first exposure. Replaying the log skips multiple-choice exposure entries.
- **Tests** (`test/engine/fsrs/`), all of which must pass on the Dart VM and in a browser before any screen uses the engine:
  - the published py-fsrs v6.3.4 tests (`tests/test_basic.py`), among them the interval history 0, 2, 11, 46, 163, 498, 0, 0, 2, 4, 7, 12, 21; the memory state S ≈ 53.62691, D ≈ 6.3574867; 10 Easy reviews give D = 1.0; 1,000 Again reviews keep S ≥ 0.001; a same-day Hard review keeps S; the learning, relearning and Hard step intervals; the maximum interval; the fuzz ranges;
  - a golden table generated by running py-fsrs v6.3.4 itself (`tool/fsrs_golden.py`) over all four grades and early, same-day, on-time and late reviews, because the published tests never check a Hard review's numbers;
  - fuzz draws checked against values computed independently in JavaScript.
- **Review logs:** every attempt is stored raw (section 7) so FSRS-7 or fitted parameters can come later without data loss.
- **Not shown to the learner:** retention or stability numbers. Never "you will remember 90%".
- **Licence:** the py-fsrs MIT notice ships on the licences screen.

### 5.4 Forgiving weekly rhythm
- **Rule:** the learner's target is 3–7 days a week. A day counts when at least one review or new sentence is answered. Unfilled days stay neutral; rest days are automatic. One reminder at the chosen time on days the target is not yet met; no follow-up after a missed day.
- **Week:** starts on the first day of the week in the learner's country (the phone's region, from Unicode CLDR), whatever language the phone is in. A new weekly target counts for the whole current week at once; finished weeks keep the target they had (2027-01-01). Days use the learner's local date at the time of each answer.
- **Runs:** this week counts once it meets the target and never breaks a run while still under way; a past week below its target ends the current run. Answers dated after today's local date are left out until that date comes.
- **Counts shown:** *Days practised this week: X of target*; *weeks on rhythm* (current run and best run, a week counting when it met the target in force that week, from the target-change records in section 7); *days practised in the last 66*.
- **Do not build:** streaks that are lost, countdowns, streak repair, leagues, "21 days to a habit".

### 5.5 Can-do checks with a task
- **Rule:** at the end of a unit, show 1–3 concrete statements for its goal and ask *Yes* / *Not yet*. Then a 3–5 item task on the unit's reserved task sentences: each unit's content sets aside 3–5 sentences that are never taught before the check, so the task is always on unseen sentences. Show both side by side: "You said yes. Task: 4 of 5."
- **Task answers** are stored only in the can-do result (task correct, task total), never in the review log.
- **Wording:** "content aligned to A1 can-do goals", never "you are A1".
- **Honest numbers:** task score (X of N unseen sentences, first try, no hints), labelled "one short task, not a test of your level"; the self-rating in the learner's own words; *matches* (units where "yes" came with at least 4 of 5, or "not yet" with fewer) out of units checked (each unit by its first check), all time, shown after 5 units; a task is strong at four fifths or more right, labelled "how well your own sense matches the tasks".
- **Do not build:** level badges; placement from self-rating alone.

### 5.6 Reading at about 95% known words
- **Known word:** as defined at the top of this section. The reading screen states the definition in plain words.
- **Rule:** shelves unlock at 95% coverage; 98% shelves are labelled *easy read*. Audio plays by default where it exists; tapping a word shows its gloss.
- **Honest number:** coverage = known word tokens ÷ all word tokens on the shelf, as of now; every shelf has at least 100 tokens; labelled "share of this shelf's words you know, not a reading level".
- **Do not build:** "you can read 80% of newspapers" claims; AI-written readers.

### 5.7 Listening and speaking at word and sound level
- **Rule:** speaking uses the phone's speech recogniser and reports which target words it caught: "the recogniser did not catch *X*", never "you mispronounced *X*". The learner can replay their own recording beside the model audio. A "which did you hear?" minimal-pair drill rotates every available device voice. An *I said it, skip* button is always available, and a failed recognition never blocks progress.
- **Honest numbers:** *Recognised N of M words*, captioned "by your phone's recogniser; it can miss correct speech"; *heard correctly X of N* per sound contrast, from the drill results (section 7), shown when N ≥ 10.
- **Do not build:** pronunciation percentages, intonation scores.

### 5.8 Session rules
- Due reviews first, oldest due first, capped at 50 per session (the rest wait for the next session).
- Then new sentences up to the daily limit (default 10, setting 5–20; one limit shared by all the learner's courses), 5 per lesson.
- A session can be left at any card; answers already given are kept.
- A sentence shown (multiple choice) but left before its recall round is not yet a card: it comes back first in the next lesson, and is not counted against the daily limit a second time (the limit counts sentences first shown on that local date).
- The new-sentence order is the course's teaching order from its content files, without the unit's reserved can-do task sentences.

## 6. Accounts and sync

- **Sign-in:** Google and a six-digit email code, plus Sign in with Apple on iPhone, through the existing Supabase auth. Required before the first lesson.
- **New phone (Android):** a learner who moves to a new phone arrives already signed in, through Android's Restore Credentials; the restore key is deleted at sign-out and with the account.
- **Device first:** every answer is written locally first; lessons never wait for the network.
- **Sync rule per entity** (section 7): review logs, can-do results, drill results, target changes and enrolments are append-only with unique ids and merge by union; settings use last-write-wins by timestamp; cards and practice days are never synced, because they are recomputed from the review log (FSRS with seeded fuzz is deterministic). So two devices never conflict.
- **Server:** one Supabase table per synced entity, with row-level security so a learner reads and writes only their own rows, and only with a real account: an anonymous session can never read or write learner tables (owner, 2026-12-13). Stage 3 writes the migrations; Stage 5 builds the sync client with the sign-in screen (owner, 2026-12-13).
- **Backup export:** the learner can save all their data as one file (format in 7), where they choose, named `spark-lingo-backup-YYYY-MM-DD.json`. The phone's own file screens do this through the `file_picker` package, so the app needs no permission (owner, 2027-01-01).
- **Backup import** (owner, 2026-12-23): the learner can restore that file, after confirming. It merges with what is saved (the sync rules below) and never changes the device's consent choices. A row too damaged to read is left out of an export and counted.
- **Android backup** (owner, 2026-12-23): Android's cloud backup and device transfer carry the learner's progress, not the course copies or the error log. Device consent stays out too, when it is built.
- **Error log** (owner, 2026-12-23): a small log on the device only, holding when, the error's type and where in the code it happened, never its message or anything the learner wrote. It is capped in size and never sent anywhere.
- **Account deletion:** in *You*, with a confirmation that says what is deleted. The existing `delete-account` function is updated to delete the new tables, then local data is cleared.
- **Sign out:** if answers have not synced yet, sign-out waits and says "N answers haven't synced yet. Connect to the internet to keep them." An option to sign out anyway states that those N answers will be lost. After sign-out nothing stays on the device.

## 7. Data model (v1)

Every record belongs to one learner. The schema has a version number, starting at 1. Any change bumps it and ships a migration with a test that upgrades a v(n-1) fixture written for the new app.

| Entity | Fields (v1) |
|---|---|
| Learner | the sign-in account: its id and created-at come from it; not stored as its own record (owner, 2026-12-13) |
| Settings (synced, last-write-wins) | interface language (one of the 11), daily new limit, reminder on/off and time, weekly target, sound on/off, reduce motion, updated at |
| Device consent (local only) | crash reports and usage statistics, each off until switched on |
| Course enrolment (synced, union) | unique id, course id (target + learner language), started at |
| Review log (synced, union) | unique id, course, item id, timestamp (UTC, whole milliseconds), UTC offset at answer time, format (multiple choice / tiles / typing / speaking), first try correct, retried, hint used, revealed, skipped (speaking only), grade (Again / Hard / Good, stored as given at answer time; none for multiple choice or a skip), response time. Can-do task answers are not review logs. |
| Can-do result (synced, union) | unique id, course, unit, self-rating, task correct, task total, timestamp, UTC offset |
| Drill result (synced, union) | unique id, course, sound contrast, item played, item chosen, correct, timestamp (UTC), UTC offset |
| Target change (synced, union) | unique id, weekly target (3–7), timestamp (UTC), UTC offset |
| Card (derived, local only) | course, item id, format level, FSRS state (stability, difficulty, due, state, step), rebuilt by replaying the review log |
| Practice day (derived, local only) | local date from each log's timestamp and offset |

- **Backup file:** JSON with `schemaVersion`, settings, enrolments, can-do results, drill results, target changes and the full review log, i.e. every synced entity. Derived entities are rebuilt on import. Old-app backups are not accepted.
- **Current unit** is derived: the first unit of the course not yet completed.
- **Content is not learner data:** items, glosses, audio and attribution ship as versioned content files per course (Stage 4) and are referenced by stable ids.

## 8. Screens

Every screen: states for loading, empty, error and offline; Dynamic Type up to the largest size without clipping; screen-reader labels on every control and number; reduce motion respected; layouts mirror correctly for a future right-to-left language; layouts fill foldable and wide screens and keep scroll position, typed text and playback when the window changes size. Tabs: **Today · Read · Progress · You**.

| Screen | Purpose | Numbers it may show |
|---|---|---|
| Welcome | Say what the app is; *Start* | none |
| Course picker | "I speak" / "I want to learn" | none |
| Sign in | Google, email code, Apple (iPhone) | none |
| Lesson (new sentences) | First exposure, then the recall round | position in lesson ("4 of 5") |
| Review | Recall cards with locate–retry–reveal | position in session |
| Lesson end | What was practised | sentences answered this session |
| Rhythm setup | Weekly target and reminder | none |
| Consent | Crash reports and usage statistics, both off until switched on (apps only) | none |
| Today | This week's rhythm, reviews due now, next in the course | days X of target; reviews due now and in the next 3 days; sentences started in the current unit "X of Y" (Y = that unit's size in the content); new sentences left today |
| Can-do check | Self-rating then task | task X of N; self-rating |
| Read | Shelves with coverage | coverage % per shelf |
| Reader | One shelf: sentences, audio, tap for gloss | none beyond coverage |
| Progress | The honest numbers of section 5, each with its window, sample rule and "what it does not mean" line | only section 5's numbers |
| You | Course, rhythm, reminder, daily new limit, sound, reduce motion, consent, backup export, licences, sign out, delete account | none |
| Licences | Every source, author credit and licence; gloss file download | none |

## 9. Platforms

All differences live in `lib/platform/` (`AppEnvironment`, shipped-file storage).

**Storage on the device:** SQLite through drift on every platform (owner, 2026-12-09); on the web, drift's `sqlite3.wasm` and its worker are served from the app's own origin.

| | Android | iOS | Web |
|---|---|---|---|
| Release order | 1st | 2nd | 3rd |
| Device voice | Google voices | system voices | browser voices where present |
| Speech recognition | device recogniser | device recogniser | hidden when the browser has none |
| Reminders | yes | yes | no |
| Haptics | yes | yes | no |
| Hosting | store | store | self-hosted |
| Crash reports and usage statistics | Firebase, after consent | Firebase, after consent | none |

**Network hosts:** the app's own origin (web; course files as bundled Flutter assets, content-hashed), the Supabase project, and the Apple and Google sign-in hosts during sign-in only; Firebase on Android and iOS only after consent. No font services, CDNs, ads or other trackers. `scripts/check_flutter_web.mjs` enforces this for the web build. If audio turns out too large to ship inside the apps, a content host on the owner's own domain is added here first (owner, 2026-12-15).

**Usage statistics** (after consent): only per-answer events with course, format, first-try correct, retried, hint used and response time; never sentence text, typed answers or recordings. This is how the format ladder (5.1) and feedback (5.2) bets are measured.

**Interface languages:** English, Spanish, Portuguese, French, Italian, German, Indonesian, Dutch, Turkish, Swedish, Russian. Every interface string exists in all 11 before release; plurals use proper plural rules.

## 10. Design direction: Seed packet

Chosen 2026-12-09 from three mockups. Each sentence is a seed the learner plants and tends; the look borrows from printed seed packets.

- **Palette:** a deep pine band (`#24432F` light, `#2D5A3D` dark) carries the top of each main screen; a pale sage ground (`#E8EEE4` light, `#16201A` dark); marigold (`#D99A1A` light, `#E9AD35` dark) for the primary action and practised days; a warm umber (`#B5651D` light, `#F0A35E` dark) only to locate a word that needs another look. Red is not used for mistakes.
- **Type:** Bitter (slab serif) for titles and large numbers; Golos Text for everything else. Both bundled with Latin, Latin-extended and Cyrillic subsets, never loaded from a font service.
- **Signature move:** the week drawn as a seed packet's sowing calendar: filled squares for practised days, outlined squares for days left in the target, dashed squares for rest days.
- **Controls:** standard platform controls; the world reaches them only through colour, type and corner radius.
- **Honesty rule for the metaphor:** anything that grows on screen grows only from the learner's real reviews; no plant ever wilts or dies.
- **Motion:** one short, gentle settle when a day is filled; none with reduce motion on.
- Stage 5 turns this into tokens in `lib/design/`, replacing the Airmail theme.

## 11. Content and attribution

- **Per course:** items (sentence, translation, Tatoeba ids and both authors), tokens with gloss ids, audio clips with recorder and licence, units with can-do goals, reading shelves.
- **Filters:** direct translations only, from owners who say they are native speakers, with no negative review; audio only under CC0, CC BY or CC BY-SA; nothing machine-written or machine-translated.
- **More filters (owner, 2026-12-15):** sentences carrying a Tatoeba maintenance tag (such as `@check`, `@needs native check`, `@change`, `@wrong translation`) are left out, and so are English sentences of unknown origin. Selection only, never editing: sentences that open with a connective or lean on an unexplained pronoun are not chosen as unit or task sentences, nor are sentences heavy with proper names; a task sentence shares less than 80% of its words with any taught sentence.
- **Varied units (owner, 2026-12-20):** taken in the order taught, every taught sentence holds at least one word that no earlier taught sentence of the course had. At most 4 taught sentences per unit contain a proper name, not counting a name that is one of the unit's own keywords (*Türkçe* in a unit on languages). One Tatoeba contributor supplies at most 10 taught sentences per unit. These rules only select; none of them pads a unit.
- **Goal phrases (owner, 2026-12-30):** a goal may name phrases, such as *adın ne*. A sentence serves a phrase when it holds those words side by side. Phrases come before keywords and take turns; each picks sentences without a name first, then the shortest, then the one with the most common words, and the unit is taught in the order of its phrases. Words inside a phrase are never too rare, and one word alone (*Merhaba.*) is a sentence only when it is a phrase. A *plain* unit, such as the first, leaves out past tense and negatives outside its phrases. The goals file lists sentences that miss one goal (`off_topic`) and sentences no unit may use (`rejected`).
- **Reading shelves (owner, 2027-01-02):** a shelf follows one unit and uses only words and endings taught up to the end of it. Its sentences are new: none is in a unit, on another shelf, or has the same translation as one that is. Each holds one of the theme's keywords and at least three words. The keywords take turns, each giving its shortest fitting sentence, until the shelf reaches 100 words; the shelf is read from its shortest sentence to its longest. To keep it varied, at most 10 sentences come from one contributor, at most one in five holds a name, and no two share more than half of their words. The shelves file lists sentences that miss a theme (`off_topic`) and sentences nothing in the course may use (`rejected`).
- **Word corrections (owner, 2027-01-02):** a file lists the words the analysis read wrongly and the dictionary meanings to show. They are applied after the units are chosen, so they never change which sentences are taught. The build stops when a chosen meaning is not in the dictionary letter by letter.
- **Glosses:** from the learner-language edition of Wiktionary through Kaikki; for English learned from Indonesian or Swedish, from the translation tables of English Wiktionary (also Kaikki).
- **Reproducible builds:** each Tatoeba export is archived unchanged with its date and SHA-256, every build names the export it used, and every shipped sentence matches the archive byte for byte.
- **Attribution:** every item shows both authors and the sentence id on request; every clip shows its recorder and licence; the licences screen credits Tatoeba, Lingua Libre, Wiktionary (Kaikki) and py-fsrs; the gloss file is offered as a separate CC BY-SA download; CC material is never encrypted.

## 12. Later (not v1)

- Malay, Hindi, Arabic, then the rest of the report's ranking. Bengali, Tagalog, Swahili, Urdu and Persian wait for a commercially licensed voice on both platforms. CC-CEDICT and JMdict join if Chinese or Japanese are added.
- Sparky, as its own spec.
- A subscription, once there is real retention data.
- FSRS-7 or per-learner fitted parameters, from the stored review logs.

## 13. Defaults filling gaps the rounds did not cover

Proposed during writing and approved by the owner with the whole spec on 2026-12-09.

1. Course picker comes **before** sign-in (section 3), so the learner chooses before making an account.
2. Weekly target default **4 days**; reminder default is the time of day the first lesson ended.
3. A day counts after **one** answered card.
4. Reviews capped at **50 per session**.
5. Card enters FSRS at its **first productive attempt** (5.3); the app never records **Easy**.
6. Sentence order uses the **rarest word** in each sentence (section 4).
7. Tabs: **Today · Read · Progress · You**.
8. Sign-out waits for unsynced answers and states how many would be lost; after sign-out no data stays on the device.
9. A *word* is a **lemma**; a word is known when **any** card containing it meets the known rule (5, top).
10. *Words you can produce* from the report becomes **Sentences you can produce**, because FSRS tracks sentences, not single words.
11. Fuzz is **seeded** from card and log ids so every device computes the same due dates.
12. Each unit sets aside **3–5 task sentences** for its can-do check.
13. The week starts on the first day of the week in the learner's **country** (section 5.4).
14. A **consent screen** after rhythm setup, with crash reports and usage statistics both **off** by default (apps only; Firebase as already decided, gated by consent). Usage statistics carry no sentence text, answers or recordings.
15. Reading shelves have at least **100 word tokens**.
16. The spec mentions only **Kaikki** for glosses: CC-CEDICT and JMdict (listed in the Stage 1 decision) cover Chinese and Japanese, which are not in the launch set.
