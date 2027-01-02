# What works today

The only place that says how far Spark Lingo is. Updated with every change; last on 2027-01-02.

**Now:** M3 Whole app. The owner put it before the rest of M2 on 2027-01-01: the app is finished first, then the community checks the sentences. **Next step:** Progress, starting with drafts for the owner to choose from. Backup, the first run (Welcome, course picker, weekly rhythm) and Read must still be tried on a phone: the tests cannot press the phone's own file screens. The phone run with trial-4 waits for the owner's test key.

| Mark | Means |
|---|---|
| 🟢 Proven on phone | The owner used it on their phone and it worked |
| 🔵 Passes tests | Automatic checks pass; no person has confirmed it on a phone |
| 🟡 Built, not reachable | The code exists and is tested, but no screen leads to it |
| 🔴 Broken | Known to be wrong |
| ⚪ Not built | Nothing yet |

The first 🟢 came with trial-2 on 2027-01-01, on one phone (the owner's; [the run](TRIAL.md)).

## The sprints, in order

Each sprint is one milestone of the [plan](FLUTTER_PLAN.md), M1 to M5. One is active at a time, and the next starts only when the gate before it is passed.

```mermaid
flowchart TB
  S1["✔ M1 Trust<br/>one lesson and one review work"] -->|"Gate: the owner does both on their phone"| S2
  S2["Ⅱ M2 One good course<br/>20 goals approved, 0 of 500 sentences checked"] -->|"Paused by the owner: the app comes first"| S3
  S3["▶ M3 Whole app<br/>11 of 15 screens built"] -->|"Gate: all 15 screens work on the phone, then every sentence community-checked"| S4
  S4["○ M4 Twenty courses<br/>19 more, in batches"] -->|"Gate: every course passes the M2 gate"| S5
  S5["○ M5 Release<br/>on Google Play"]
  classDef now fill:#dbe9ff,stroke:#2f5fb3,color:#10233f
  classDef done fill:#dcf3e0,stroke:#2e7d46,color:#0f3319
  classDef wait fill:#f4f4f4,stroke:#9a9a9a,color:#333
  class S1 done
  class S3 now
  class S2,S4,S5 wait
```

✔ gate passed · ▶ active · Ⅱ paused · ○ not started

Every sprint takes the same six steps: **research** the step, **plan** it, **build** it test-first, **validate** it on a phone, **monitor** what goes wrong, **learn** (a row in the table at the end).

## The app on one page

```mermaid
flowchart LR
  W["🔵 Welcome"] --> C["🔵 Course picker"] --> L
  C -.-> S["⚪ Sign in"] -.-> L
  L["🟢 Lesson"] --> E["🟢 Lesson end"]
  E --> Rh["🔵 Rhythm setup"] --> T
  Rh -.-> Co["⚪ Consent"] -.-> T
  E --> T["🟢 Today"]
  T --> L
  T --> R["🟢 Review"] --> E
  T -.-> K["⚪ Can-do check"]
  T --- Rd["🔵 Read"] --> Re["🔵 Reader"]
  T --- P["⚪ Progress"]
  T --- Y["🔵 You"] --> Li["🔵 Licences"]
  classDef green fill:#dcf3e0,stroke:#2e7d46,color:#0f3319
  classDef blue fill:#dbe9ff,stroke:#2f5fb3,color:#10233f
  classDef none fill:#f4f4f4,stroke:#9a9a9a,color:#333
  class L,E,T,R green
  class Y,Li,W,C,Rh,Rd,Re blue
  class S,Co,K,P none
```

A new learner goes Welcome → Course picker → first lesson → weekly rhythm → Today. Everyone else opens on Today. 11 of the 15 screens exist. A shelf on Read opens once its words are known, so a new learner sees all six closed. Dotted lines are steps still to come.

## Screens

| Screen | Status | Evidence, or what is missing |
|---|---|---|
| Today | 🟢 Proven on phone | trial-2, 2027-01-01; `test/features/today_screen_test.dart`, `test/journey/`, Android emulator |
| Lesson | 🟢 Proven on phone | trial-2, 2027-01-01; `test/features/lesson_screen_test.dart`, `test/journey/`, Android emulator |
| Review | 🟢 Proven on phone | trial-2, 2027-01-01; Same tests as Lesson |
| Lesson end | 🟢 Proven on phone | trial-2, 2027-01-01; Same tests as Lesson |
| Welcome | 🔵 Passes tests | `test/features/start_screens_test.dart`, `test/app/chosen_course_test.dart`, Android emulator |
| Course picker | 🔵 Passes tests | Same tests. Offers only the courses in the app: Turkish for English speakers |
| Rhythm setup | 🔵 Passes tests | Same tests. Missing: the reminder time, which comes with the phone features |
| Sign in, Consent | ⚪ Not built | M3. Until sign-in exists, the first lesson follows the course picker directly |
| Can-do check | ⚪ Not built | M3. The course already holds its 5 unseen sentences per unit |
| You | 🔵 Passes tests | `test/features/you_screen_test.dart`, `test/app/you_providers_test.dart`. Weekly target, new sentences a day, reduce motion and backup work. Missing: changing the course, and the controls for parts not built yet (reminder, sound, consent, sign-in) |
| Licences | 🔵 Passes tests | Same tests. Names and licences come from the course files. Missing: the word-meaning file download |
| Read | 🔵 Passes tests | `test/features/read_screens_test.dart`, `test/app/read_providers_test.dart`. Draft A (owner, 2027-01-01). Lists the six shelves of the course |
| Reader | 🔵 Passes tests | Same tests, and `test/journey/shipped_course_test.dart` works out that each real shelf reaches 100% once its unit and those before are known (no test opens the screen with the real course). Opens at 95% of a shelf's words, so a tester needs several days of answers to reach it. Missing: sound, because the course has no audio. *Show meaning* also gives both Tatoeba sentence numbers; the lesson credits do not yet, although spec 11 asks for them |
| Progress | ⚪ Not built | M3. Its tab opens and says so |
| Reading shelves (content) | 🔵 Passes tests | 6 shelves, 194 sentences, 608 words, chosen by the rule in spec 11 from `tool/content/goals/tr-en.shelves.toml`. Claude read every sentence; 0 of 194 are community-checked ([sheets 21 to 26](review/tr-en/README.md)) |

## Under the screens

| Part | Status | Evidence, or what is missing |
|---|---|---|
| Answers saved on the phone, kept after closing the app | 🟢 Proven on phone | trial-2, 2027-01-01; `test/journey/learner_journey_test.dart` closes and reopens the database on disk. The Android emulator runs it in a compiled build too |
| A first wrong answer kept if the app closes before the retry | 🔵 Passes tests | `test/journey/learner_journey_test.dart` |
| Review dates (FSRS-6) | 🔵 Passes tests | `test/engine/fsrs/`, against py-fsrs's own results |
| Days practised this week, weekly target | 🔵 Passes tests | `test/engine/rhythm/`. The target can be changed on You; past weeks keep the old one |
| Interface in 11 languages | 🔵 Passes tests | `test/app/l10n_test.dart` checks they are complete, not that they read well |
| Web version | 🔵 Passes tests | `scripts/open_flutter_web.mjs` goes through the first run in Chrome, starts a lesson and uses Back |
| Accuracy and known-word numbers | 🟡 Built, not reachable | `lib/engine/measures/`; needs Progress. Read uses the known words |
| Backup file, export and restore | 🔵 Passes tests | `test/app/backup_providers_test.dart` saves on one phone and restores on a new one, with the real database; the phone's file screens are replaced in tests. Files go through the `file_picker` package (owner, 2027-01-01) |
| Word meanings | 🔵 Passes tests | `assets/content/tr-en-glosses.db`; shown by the Reader. Misread words and crude senses are put right in `tool/content/goals/tr-en.words.toml` (Claude, 2027-01-02, after reading every word of the course beside its sentence; no Turkish speaker has checked it). *Hey* has no meaning in the dictionary, and *açık* lacks a plain "open" |
| Error log on the phone | 🟡 Built, not reachable | Written by `lib/platform/error_log.dart`; no screen shows it |
| Server tables for synced progress | 🟡 Built, not reachable | `supabase/migrations/`. Only its text is checked: never run in a test. Whether a live project has it is not known |
| Account deletion | 🟡 Built, not reachable | `supabase/functions/delete-account/`; needs sign-in |
| Sign-in, sync between devices | ⚪ Not built | M3 |
| Sound: recordings, device voice, speaking | ⚪ Not built | M3 |
| Reminders, haptics, crash reports, statistics | ⚪ Not built | M3 |
| iPhone version | ⚪ Not built | After Android |

## Courses

| Course | Status | Evidence, or what is missing |
|---|---|---|
| Turkish for English speakers | 🔵 Passes tests | 20 units, 400 taught sentences, 100 for checks. An AI review removed 32 bad sentences on 2026-12-31. Drafted by Claude, the 20 goals were approved by the owner on 2027-01-01; sentences are **not checked by the community yet**: 0 of 500 ([20 sheets](review/tr-en/README.md)) |
| English for Turkish speakers | ⚪ Not built | M4. The course tool cannot build English as the taught language yet |
| The other 18 courses | ⚪ Not built | M4 |

## Known problems

| Problem | When |
|---|---|
| 🔴 In trial-2, a one-word sentence (*Merhaba.*) gives a single tile, so the exercise answers itself | Fixed in the code on 2026-12-31 with wrong tiles (owner); reaches a phone with trial-4 |
| 🔴 In trial-2, the cards on the tab pages scroll under the phone's clock and icons (seen on the owner's phone) | Fixed in the code on 2026-12-31; reaches a phone with trial-4 |
| 🔴 In trial-2, on a phone in light mode, the clock is dark on dark green (found in review, not yet seen on a phone) | Fixed in the code on 2026-12-31; reaches a phone with trial-4 |
| 🔴 With a keyboard, moving backwards can select a button that is off screen, without scrolling to it | M3 |
| 🔴 One saved answer that cannot be read stops lessons and reviews, with a message. A backup can still be saved on You, without the damaged record, but the app cannot repair itself yet: the way out is to uninstall, install and restore | M3 |
| 🔴 Answers saved while the phone's clock was wrong can come back at the wrong time | M3 |
| 🔴 If the weekly target was changed while the phone's clock was days ahead, a finished week can be judged by an older target, so a run of weeks could drop. No screen shows runs yet | M3, before Progress |
| 🔴 On the web, with the app open in two tabs, You in one tab shows a choice made in the other only after the next change there. Sync must refresh You too, once it exists | M3, with sync |
| 🔴 *Reduce motion* stops page changes and the app's own animations, but not the small ones inside Flutter's controls (the switch itself, the tab marker); the phone's own setting stops those too | M3 |
| 🔴 A course update cannot yet mark a merged or withdrawn sentence: it just leaves the course (answers to it stay saved, and it is never due) | M4, before the first course update |
| 🔴 On the web, a damaged stored course is not replaced (on a phone it is) | M3 |
| 🔴 Once a course can merge or withdraw sentences, a review of the old one would stay due, and a withdrawn one-word sentence would show a single tile again. No shipped course does this yet | M4, before the first course update |
| Suspected, not reproduced: Today may show an old count for a while after a lesson (the owner's phone, trial-2: 0 of 20, later 5 of 20) | Watch in the trial-4 run |
| Suspected, not reproduced: a browser that blocks storage may lose progress when the tab closes | M3 |

## Waiting for the owner

1. Make the permanent test key and save its two GitHub secrets: `bash scripts/make_trial_key.sh` leads through it. Then repeat the [phone run](TRIAL.md) with trial-4. Skip trial-3: GitHub had no key, so it was signed with a throwaway one.
2. Should *Start lesson* wait while reviews are due? The spec says due reviews come first; today both buttons work.
3. Is this right? A learner counts as new, and sees Welcome, when the phone holds no chosen course and no answers. Progress that cannot be read shows its error, never Welcome. The spec did not say it; it is built this way.
4. After M3: ask the community to check the sentences, starting with one or two of the [20 sheets](review/tr-en/README.md): read each Reddit community's rules and ask its moderators first. The first moderators asked said yes (reported by the owner, 2027-01-01), so sheet 1 can be posted there. All 500 sentences need at least three readers each, so at least 1,500 answers; the 194 reading sentences need at least 582 more. Posts use the name Spark Lingo (owner, 2027-01-01); the name itself still waits for a trademark lawyer.

## Lessons learned

A mistake counts as learned only when something now stops it from coming back. Where nothing does yet, the row says so.

| What went wrong | Why | What stops it now |
|---|---|---|
| trial-1 went out with known faults and "Test goal" titles | The APK was published before the faults were fixed, and nothing tested it | `trial-apk.yml` runs every app test before a second job may publish |
| Today's buttons died after the browser's Back; the first repair missed Forward | Tests used the app's own buttons only | `scripts/open_flutter_web.mjs` uses Back in a real browser, and a widget test covers Forward |
| Three repairs had tests that would have passed without them | The tests replaced the very part that was repaired | They now use the real database and the real providers, and each new test is seen failing first |
| Weather taught "Tom died from asphyxiation" | The rules match words, not meaning | Not fully stopped yet. Bad sentences found by reading go to `rejected` or `off_topic` and cannot return, but reading a new build is a habit, not a check. The community check is meant to close this, and nothing is checked yet: a sentence will count only when three readers answered for it |
| The first answer counter could call a sentence checked when it was not (found in review, before any real answer) | It trusted its file, counted every sentence a reader did not name as OK, and its first repair could drop a reported problem while correcting another answer | Only named sentences have an answer, a correction touches nothing else, damaged lines are refused or listed, and `test_review.py` covers these cases |
| trial-2 would not install over trial-1, and Android gave no reason | Each trial is signed with a new throwaway key | The phone run now explains the message. It ends only with one permanent test key, which the owner makes before trial-4 |
| trial-3 was published without the test key, although it was built to carry it | A missing key was only a warning | The build now stops when a key or its password is missing or wrong (`.github/workflows/trial-apk.yml`) |
| The known share of a shelf would have counted Turkish words whose endings the learner did not know (found before any screen used it) | The code compared only the word, although the spec asks for its endings too | `known_words_test.dart` covers a word with one and two endings |
| On a new phone, choosing the weekly rhythm and then restoring a backup lost the daily limit and *Reduce motion* (found in review, before any trial) | Saving one choice also saved defaults for the others, newer than the backup's | `chosen_course_test.dart` restores after the rhythm |
| *Yerim* (my place) was put on the food shelf as "I eat", and *vardı* (arrived) was read as "there was" (found by reading, before any build) | The word analysis guesses, and the rules trust it | Not fully stopped: each word of a new shelf or unit is read beside its sentence. The corrections are kept in a file, and the build lists those it no longer needs |
| A few shelf words counted as taught only because a unit sentence was misread: *için* (for) through "drink water" (found in review, before the commit) | Only the shelves had been read word by word, not the units they lean on | All 500 unit sentences were read the same way and corrected; corrections apply before the shelves are filled, so a word taught only by mistake no longer counts |
| The cards slid under the phone's clock | The tests ran without a status bar | `banded_page_test.dart` has one |
| The emulator journey broke when the course changed | *Merhaba.* is one tile, so the test could not make its mistake; neither can a learner | `shipped_course_test.dart` fails if any sentence of the course can answer itself, and `learner_journey_test.dart` if the app's own lesson or review shows one |
