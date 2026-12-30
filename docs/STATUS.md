# What works today

The only place that says how far Spark Lingo is. Updated with every change; last on 2026-12-31.

**Now:** M1 Trust, with the first part of M2. **Next step:** the owner finishes a lesson and a review on their own phone.

| Mark | Means |
|---|---|
| 🟢 Proven on phone | The owner used it on their phone and it worked |
| 🔵 Passes tests | Automatic checks pass; no person has confirmed it on a phone |
| 🟡 Built, not reachable | The code exists and is tested, but no screen leads to it |
| 🔴 Broken | Known to be wrong |
| ⚪ Not built | Nothing yet |

Nothing is 🟢 yet.

## The app on one page

```mermaid
flowchart LR
  W["⚪ Welcome"] --> C["⚪ Course picker"] --> S["⚪ Sign in"] --> L
  L["🔵 Lesson"] --> E["🔵 Lesson end"]
  E --> Rh["⚪ Rhythm setup"] --> Co["⚪ Consent"] --> T
  E --> T["🔵 Today"]
  T --> L
  T --> R["🔵 Review"] --> E
  T -.-> K["⚪ Can-do check"]
  T --- Rd["⚪ Read"] --> Re["⚪ Reader"]
  T --- P["⚪ Progress"]
  T --- Y["⚪ You"] --> Li["⚪ Licences"]
  classDef blue fill:#dbe9ff,stroke:#2f5fb3,color:#10233f
  classDef none fill:#f4f4f4,stroke:#9a9a9a,color:#333
  class L,E,T,R blue
  class W,C,S,Rh,Co,K,Rd,Re,P,Y,Li none
```

Today the app opens straight on Today with the Turkish course. The path that works is Today → Lesson → Lesson end → Today → Review. 4 of the 15 screens exist.

## Screens

| Screen | Status | Evidence, or what is missing |
|---|---|---|
| Today | 🔵 Passes tests | `test/features/today_screen_test.dart`, `test/journey/`, Android emulator |
| Lesson | 🔵 Passes tests | `test/features/lesson_screen_test.dart`, `test/journey/`, Android emulator |
| Review | 🔵 Passes tests | Same tests as Lesson |
| Lesson end | 🔵 Passes tests | Same tests as Lesson |
| Welcome, Course picker, Sign in, Rhythm setup, Consent | ⚪ Not built | M3 |
| Can-do check | ⚪ Not built | M3. The course already holds its 5 unseen sentences per unit |
| Read, Progress, You | ⚪ Not built | M3. Their tabs open and say so |
| Reader, Licences | ⚪ Not built | M3 |

## Under the screens

| Part | Status | Evidence, or what is missing |
|---|---|---|
| Answers saved on the phone, kept after closing the app | 🔵 Passes tests | `test/journey/learner_journey_test.dart` closes and reopens the database on disk. The Android emulator rebuilds the app without ending its process, so a real restart is for the phone trial |
| A first wrong answer kept if the app closes before the retry | 🔵 Passes tests | `test/journey/learner_journey_test.dart` |
| Review dates (FSRS-6) | 🔵 Passes tests | `test/engine/fsrs/`, against py-fsrs's own results |
| Days practised this week, weekly target | 🔵 Passes tests | `test/engine/rhythm/`. The target cannot be changed yet |
| Interface in 11 languages | 🔵 Passes tests | `test/app/l10n_test.dart` checks they are complete, not that they read well |
| Web version | 🔵 Passes tests | `scripts/open_flutter_web.mjs` starts a lesson in Chrome |
| Accuracy and known-word numbers | 🟡 Built, not reachable | `lib/engine/measures/`; needs Progress |
| Backup file, export and restore | 🟡 Built, not reachable | `lib/engine/backup/`; needs You |
| Word meanings | 🟡 Built, not reachable | `assets/content/tr-en-glosses.db`; needs Reader, and corrections (below) |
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
| Turkish for English speakers | 🔵 Passes tests | 20 units, 400 taught sentences, 100 for checks. An AI review removed 32 bad sentences on 2026-12-31. Goals are a draft **waiting for the owner's approval**; sentences are **not checked by the community yet** ([review sheet](review/tr-en-sentences.md)) |
| English for Turkish speakers | ⚪ Not built | M4. The course tool cannot build English as the taught language yet |
| The other 18 courses | ⚪ Not built | M4 |

## Known problems

| Problem | When |
|---|---|
| 🔴 A one-word sentence (*Merhaba.*) gives a single tile, so the exercise answers itself. The first three sentences of the first lesson are like this | Owner's decision |
| 🔴 One saved answer that cannot be read stops the whole app, with a message | M3, with the export button |
| 🔴 Answers saved while the phone's clock was wrong can come back at the wrong time | M3 |
| 🔴 A course update cannot yet mark a merged or withdrawn sentence: it just leaves the course (answers to it stay saved, and it is never due) | M4, before the first course update |
| 🔴 Some word meanings are wrong or crude: *adım* (my name) is read as "step", *yedi* (seven) as "to eat", and a few entries list insulting or sexual senses. No screen shows meanings yet | M3, before Reader |
| 🔴 On the web, a damaged stored course is not replaced (on a phone it is) | M3 |
| 🔴 Once a course can merge two sentences, a review of the old one would stay due. No shipped course does this yet | M4, before the first course update |
| Suspected, not reproduced: a browser that blocks storage may lose progress when the tab closes | M3 |

## Waiting for the owner

1. Try the **trial-2** APK (not trial-1, which has the old faults and the old course). Uninstall any earlier test build first. In airplane mode: a lesson, close the app, open it, and ten minutes later a review.
2. Read and correct the 20 goals in [`tr-en.toml`](../tool/content/goals/tr-en.toml).
3. One-word sentences: keep one tile, add extra words, or ask for typing (this would change the 22 December decision on tiles).
4. Should *Start lesson* wait while reviews are due? The spec says due reviews come first; today both buttons work.
5. Post the review sheet, and under which name (the name waits for a trademark lawyer).
