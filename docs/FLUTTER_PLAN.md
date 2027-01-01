# Spark Lingo: a new Flutter app, built from research

What works today is in `docs/STATUS.md`. This file holds the milestones and, below them, the history of decisions.

## Milestones (owner, 2026-12-30)

Each ends with something the owner can hold. One is active at a time. These names replace every earlier stage, phase, round and chunk.

| Milestone | The owner can touch | Done when |
|---|---|---|
| **M1 Trust** | An APK from a direct link | The owner finishes a lesson and a review on their phone, and the same journey passes on an Android emulator |
| **M2 One good course** | Turkish for English speakers, with real goals and sensible sentences | The owner has approved the goals, and every sentence is community-checked (`docs/SPEC.md`, 2026-12-31) |
| **M3 Whole app** | A new APK after each group of screens | All 15 screens of the spec work with the Turkish course |
| **M4 Twenty courses** | Courses arriving in batches inside the test app | Every course passes the M2 bar |
| **M5 Release** | The Google Play test, then the public app | Google approves it |

- **Order changed** (owner, 2027-01-01): M3 comes before the rest of M2. The app is finished first; then the community checks the 500 sentences, before M4. The 20 goals are approved.
- Nothing is released until all 20 courses are ready. Trial APKs are the one exception (owner, 2026-12-30): GitHub pre-releases that anyone with the link can download.
- **M3 order** (owner, 2026-12-23): You and Licences with backup export; Welcome, course picker and rhythm setup; Read and Reader; Progress; Can-do check; Consent, then Firebase; Sign in and the sync client; phone features (reminders, haptics, device voice). Each screen gets a Stitch draft and the owner's pick.
- **M4** is the largest unknown: the course tool builds only Turkish for English speakers. English as the taught language, and the other nine languages' analysers, are not built.
- **M5:** signing, store page, privacy and deletion pages, production server, Google's 14-day test with 12 or more testers, release. The name waits for a trademark lawyer's view; until then no domain, icon, store page or Play entry.
- **Sync client** (owner, 2026-12-13), with the sign-in screen: sends unsynced records to the Supabase tables and pulls the other devices' records, under the rules in `docs/SPEC.md` section 6. Uploads skip records the server already has (it refuses updates), and never send a miss whose lesson is still open; settings are read back after every push and merged by last write wins; pulled records are saved as already synced; pulls go by `sync_seq` with an overlap; sign-out waits for unsynced answers.
- **Before a course update ships:** a rebuild carries earlier course ids forward, so a sentence Tatoeba merges or removes becomes a retired item or an alias instead of vanishing (spec, 2026-12-15).

How a change is finished, and what to do when a bug resists, is in `CLAUDE.md`.

# History of decisions

## Decisions (owner, 2026-12-07)
- **The Flutter app replaces the old JS app entirely.** It is not a port. Nothing of the old app's behaviour, engine, data model, content files, language list or screen flow carries over by default; any reuse needs the owner's yes first.
- **Engine:** rebuilt from the research. The old engine is only a reference for published maths, such as FSRS.
- **Languages:** the launch set is chosen from the research. It keeps only the current languages the research supports, and adds Turkish and Indonesian at least.
- **Content:** a better source is researched before one is chosen. Tatoeba is not assumed.
- **Saves:** a clean break. The new app has its own data model and does not import old-app backups.
- **Earlier decisions kept:**
  - Flutter, Riverpod 3 and go_router;
  - Android first, then iOS;
  - the web as its own, self-hosted environment;
  - no ads at launch;
  - Supabase, Firebase (consent-gated) and RevenueCat.

## Stage 1 decisions (owner, 2026-12-08)
From `reports/Spark Lingo Stage 1 research.md` (notes in `research_notes/Spark Lingo Stage 1 research/`).
- **Content source: package A.**
  - Sentences and translations: Tatoeba only (CC BY 2.0 FR or CC0). Direct translations only, from owners who say they are native speakers, with no negative review.
  - Audio: Tatoeba sentence audio and Lingua Libre word audio, only clips whose own licence allows commercial use (CC0, CC BY, CC BY-SA). Clips marked non-commercial, no-derivatives or with no licence are dropped.
  - Word glosses: Kaikki (English Wiktionary), CC-CEDICT and JMdict, shipped as a separate CC BY-SA data file.
  - Attribution: both sentence authors and the sentence ID on every pair; each recorder and licence on every clip; Wiktionary, CC-CEDICT and EDRDG credited; the gloss file offered as a CC BY-SA download; no encryption of CC assets.
  - Excluded: machine-made or machine-translated text, Leipzig, TED2020, QED, Global Voices, and **Mozilla Common Voice (dropped)**.
- **Launch languages: "easiest to learn" set.** Spanish, Portuguese, French, Italian, German, Indonesian, Dutch, Turkish, Swedish and Russian, plus English. Each is taught both ways: learn it from English, and English for its speakers (20 courses). The interface is translated into all 11. Picked with learnability weighted highest (learnability 40, demand 15, English-for-speakers 15, content 15, voices 15). Every language has a Google voice on Android and a system voice on iOS.
- **Later, in score order:** Malay, Hindi, Arabic, then the rest of the report's ranking. Bengali, Tagalog, Swahili, Urdu and Persian each wait until a commercially licensed voice exists on both platforms.
- **Engine:**
  - FSRS-6 (21 parameters), written from the py-fsrs v6.3.4 formulas and tested against its published vectors. Do not use the pub.dev `fsrs` package. Store raw review logs so FSRS-7 or fitted parameters can come later.
  - Stage 2 specifies the rest from the report: recall-first cards, locate-then-retry feedback, a forgiving weekly rhythm, can-do checks, reading at about 95% known words, and speaking checks at word or sound level only. Each comes with its honest number and its minimum sample.
  - Still open for Stage 2: how FSRS grades a success after a retry or hint, and whether desired retention is fixed at 0.90 or chosen by the learner.

## Stage 2 decisions (owner, 2026-12-08 and 2026-12-09)
`docs/SPEC.md` is approved (2026-12-09), including the defaults in its section 13. It is the contract for Stages 3–5. In short:
- **Learner and scope:**
  - adult beginners, A1–A2;
  - an account is required: Apple, Google or an email link;
  - progress lives on the device first and syncs to the account;
  - free at launch;
  - Sparky comes after v1.
- **Journey:**
  - a first lesson of about 3 minutes;
  - the weekly rhythm is set after the first lesson;
  - a consent screen for crash reports and usage statistics, both off by default.
- **Curriculum:**
  - units ordered by word frequency, each under one can-do goal;
  - about 20 sentences per unit, plus 3–5 reserved task sentences;
  - 10 new sentences a day by default;
  - reading shelves unlock at 95% known words.
- **Engine:**
  - FSRS grade: Hard after a located retry, Again after a hint or reveal;
  - retention fixed at 0.90;
  - fuzz seeded from the card and review-log ids.
- **Design:** Seed packet: pine band, sage ground, marigold actions, Bitter and Golos Text, the week drawn as a sowing calendar.

## Old app removed (owner, 2026-12-09)
Done early instead of waiting for the last stage. The old app was used only for tests.
- Removed from the repo: the JS web app, its build and service worker, its course content and interface strings, the Capacitor Android app, the archived Flutter attempt, the old docs, legal pages, scripts, CI workflows, design notes and research, and the Airmail theme and five-tab shell in `lib/`.
- Backend: the `sparky-ai` and `revenuecat-webhook` functions and the 21 old migrations were removed. `config.toml` and `delete-account` stay. The live database is unchanged.
- GitHub: every open PR was closed and the old branches deleted. Vercel stops building the old site; the owner switches that project off.
- The app now opens on a Seed packet placeholder until Stage 5.

## Why this replaces the 2026-12-04 plan
- That plan made a 1:1 port of the old engine, the old save format, the same 15 courses and "parity" with the old app. The owner never asked for that.
- The engine copy (PRs 53–57) and the copied onboarding were never merged, and they are dropped.
- From the work so far, only new Flutter structure is kept:
  - `Result` / `Command`;
  - `lib/platform/`;
  - the interface locale;
  - the layer rules;
  - the self-hosted web build;
  - the Claude tooling.
