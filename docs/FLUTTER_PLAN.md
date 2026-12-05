# Return Spark Lingo to Flutter

## Context
- **Your decision (2026-12-04):** Spark Lingo goes back to Flutter.
- **Your answers:**
  - Build a **new, clean Flutter app**.
  - **Remove the web/Capacitor app and build Flutter in its place.**
  - **Keep Firebase (Analytics, Crashlytics) and RevenueCat.**
  - Keep the paused Profile work **as design notes**.
  - The website becomes the **Flutter web build**.
  - **Android first.**
- **Where we are:** the JS app holds the honest engine (FSRS, lessons, grading, local progress, 15 Tatoeba courses). The archived Flutter app (`archive/flutter-app`) has usable services but also fake numbers.
- **What this plan does:**
  - Carries the honest engine into Dart, proved identical by tests.
  - Reuses only the good archive parts.
  - Brings back none of the fakes.

**Facts checked on this Mac today (not assumed):**
- No Flutter, no Dart, no Java runtime, no Android SDK, no Homebrew and no gh.
- Intel Mac (x86_64), with 88 GB free.
- Today's APKs are built in GitHub Actions (`android-apk.yml`), not locally.

## Architecture (for you to confirm with the plan)
- **Where the app lives:** a Flutter project at the **repo root** (`pubspec.yaml`, `lib/`, `android/`, `ios/`, `web/`, `test/`), in the JS app's place. Root `web/` is empty today, and no root `android/` exists.
- **IDs:**
  - Package `spark_lingo`.
  - Android applicationId `com.sparklingo.spark_lingo`, the same as today, so the Play listing stays.
- **State and navigation:** Riverpod (state) and GoRouter (navigation), as the archive used. Latest stable Flutter; versions pinned in `pubspec.lock`.
- **Layers:**
  - `lib/engine/`: pure Dart and the honest engine. Ported 1:1 from `app/fsrs.js`, `session.js`, `practice.js`, `exercises.js`, `text.js`, `stairs.js`, `fun.js`, letters/words, and the `store.js` state shape.
  - `lib/data/`: content loading (asset JSON) and the local store (one JSON document in app storage).
  - `lib/features/<screen>/`: UI.
  - `lib/services/`: speech (flutter_tts), Sparky client, consent, Firebase, RevenueCat.
  - `lib/design/`: the Airmail theme and widgets.
- **Content:**
  - `content/` stays the single source and is declared as Flutter assets. Courses load lazily, one at a time.
  - The node build scripts (`scripts/build_*.mjs`) stay as content tooling only.
- **Interface strings:** keep `content/ui/*.json` (15 languages) through a small loader, so no strings are lost. The `check_ui` rule (every string in all 15 languages, no unused ones) becomes a Dart test.
- **Saved progress:** the same `sparklingo:v2` JSON shape, so a backup file moves between the old and new app in both directions.
- **Backend unchanged:** Supabase and the edge functions `sparky-ai`, `delete-account` and `revenuecat-webhook`.

## Step 0: Tooling (system changes, each needs your OK)
1. **Install the Flutter SDK** into `~/development/flutter` (official zip from flutter.dev) and add it to PATH in `~/.zshrc`.
   - **Why:** without it nothing can be built or tested locally (`flutter analyze`, `flutter test`, web preview).
   - **Size:** about 2–3 GB.
2. **APKs stay in CI** (GitHub Actions with Java and the Android SDK), as today. That saves installing Android Studio (about 10 GB) on this Mac. Optional later, if you want an emulator.
3. **Install the gh CLI** (optional).
   - **Why:** opening PRs and reading CI from here, instead of through the browser.

## Step 1: Skeleton and honesty guard (PR 1)
- Create the Flutter project at the root, with the Airmail theme (`lib/design/`):
  - **Paper:** envelope paper as the background, flat letter sheets, 1 px hairlines, square corners, no shadows.
  - **Airmail:** the chevron edge drawn with a CustomPainter, plus the stamp, the records list and the sender line.
  - **Colour:** the course accent only on the main actions and the stamp.
  - **Theme:** light and dark, right to left for Arabic, text scaling, and reduce motion (`MediaQuery.disableAnimations`).
- **Fonts:** real font files with their licences. The archive's 7 fonts were 0-byte files.
- **Dart honesty test** (`test/honesty_test.dart`), mirroring `tests/honesty.test.mjs`. It fails on:
  - hardcoded scores, percentages, streak or XP literals in UI code;
  - any "FSRS"/"AI" label not backed by real code.
- **CI:** a new `flutter.yml` (analyze, test, build a debug APK as an artifact). It runs alongside the old workflows until removal.

## Step 2: Engine port, proved identical (PR 2)
- Port each JS engine module to Dart.
- **Proof of equality:**
  - A node script (`scripts/export_fixtures.mjs`) runs the JS engine on many recorded inputs and writes fixtures: FSRS schedules, session builds with fixed seeds, Levenshtein grading cases, stairs, streak and activity, and `validate()` on old saves.
  - Dart tests must reproduce every fixture exactly.
- **Store:** JSON export and import with the same `validate()` rules. An old backup file loads unchanged; this is tested with real backup samples.

## Step 3: Screens, in order (one PR each, reviewed with screenshots)
1. Onboarding (native language, course, goal).
2. Learn (the stairs).
3. The lesson session (every exercise type, the feedback panel, the finish screen).
4. Practice (reading, listening, writing, speaking).
5. Review.
6. Letters and words.
7. Explore (postcard, the guess in the same script, word family, notes).
8. Profile, built from the paused Profile design notes:
   - the records list (day streak, days practised, total XP);
   - the week card;
   - **Settings** and **Data** sub-pages (backup export/import through the system share sheet and file picker, erase with a danger zone, sources and legal).
9. Sparky:
   - the archive's AI client is reused, but pointed at the current `sparky-ai` function;
   - consent screen first;
   - text-to-speech through flutter_tts; speech input only where it works on the device.

- **Before Step 3 starts:** the Profile design decisions are written to `.impeccable/surfaces/profile.md`, and the uncommitted JS changes on `design/airmail-profile` are discarded (they are only local edits; I will confirm before discarding).
- **Archive policy:** each archive file is read before reuse. Every listed fake must stay out, and the honesty test enforces it:
  - `stitch_top_bar` 21/1480;
  - the settings quota, "UNLIMITED PRO" and the tutor personas;
  - the pitch score 96.0;
  - "94% NATURAL" and the fake waveforms;
  - the fake FSRS queue, the recall figure and the leagues;
  - the sine-wave visualiser.

## Step 4: Firebase and RevenueCat (PR after the core screens)
- **Firebase Analytics and Crashlytics:**
  - Off until the learner agrees on a consent screen; Crashlytics collection is disabled by default.
  - **What I need from you:** create or confirm the Firebase Android app in the console, then download `google-services.json` and place it yourself. It is never pasted in chat.
  - The archive's `firebase_options.dart` is not trusted (all platforms share one appId), so it is regenerated with `flutterfire configure`.
- **RevenueCat (`purchases_flutter`):**
  - Your public SDK key goes in as a CI secret or `--dart-define`, never in chat.
  - **Products:** you set them up in Play Console and RevenueCat.
  - **Webhook:** the existing `revenuecat-webhook` stays.
  - **Honesty rule:** Pro unlocks only things that really exist.
- **Policy updates:** privacy and terms (`legal/`, `scripts/build_legal.py`) are rewritten, and I draft the new Play Data-safety answers for you to enter.
- **No ads at launch (your decision, 2026-12-06):**
  - No AdMob and no consent SDK (UMP) are added in this step.
  - Ads come later, once learners have settled into the app. See "Later: ads" below.

## Step 5: Web build, signing and release
- **Hosting (decided 2026-12-06): Cloudflare Workers static assets, not Vercel.**
  - **Why:** Vercel Hobby allows only personal, non-commercial use, and a Pro tier makes the app commercial. On Cloudflare's free plan static requests are free and unlimited, and commercial use is allowed.
  - **Domain:** the site moves together with a custom domain you own. That domain is also needed later for AdMob's `app-ads.txt`.
  - **Keep it movable:** Cloudflare can end free services at its discretion, so the build stays portable (headers in `_headers`, no Cloudflare-only code).
  - **Cutover:** first verify on `*.workers.dev`, then move the domain. Vercel stays until the cutover is verified. Every deploy and the DNS change happen only with your OK.
- **Website (decided 2026-12-06): a static companion site plus the Flutter web app.**
  - **Static site:** plain HTML pages that search engines can index:
    - home;
    - "how to say X in Y" phrase pages generated from the Tatoeba content, with attribution;
    - course pages;
    - privacy, accessibility, AI use and how it works.
  - **Flutter web build:** the app only, served under its own path and linked from the static pages. Flutter's web FAQ says canvas output is not suited to search-indexed text pages.
  - **No ads and no reminders on the web.**
- **Release signing:**
  - You create an upload keystore. Its passwords and the file go into GitHub secrets, entered by you.
  - The release workflow signs the AAB for Play App Signing.
- **Testers:** before the first Flutter test APK, I remind you of the order:
  1. Export a backup in the old app.
  2. Uninstall it.
  3. Install the Flutter APK.
  4. Import the backup.

  The uninstall is needed because the debug signing key changes, and the old WebView storage does not carry over.

## Later: ads (only after launch, with their own plan)
- **When:** after real learners have used the app. The trigger is decided then from real retention data, not now.
- **Rules from the research** (`reports/Spark Lingo world class plan.md`), kept for that plan:
  - an interstitial only after a finished lesson, at most one per two lessons;
  - no banners inside lessons, and no rewarded ads that unlock learning;
  - consent (UMP) first, and non-personalised ads by default where the rules allow;
  - a 13+ general audience (no Families opt-in while ads run);
  - an ad-free purchase, and an ad-free mode for schools and NGOs.
- **Same commit as the ads:** update the Play Data safety form, the legal pages, the honesty test and the README.

## Step 6: Remove the web/Capacitor app (only after Flutter parity, with your explicit confirmation)
- **To delete:**
  - the JS app and its build: `app/`, `index.html`, `sw.js`, `build/web`;
  - the Capacitor wrapper: `capacitor.config.json`, `mobile/`;
  - the JS-only tests and the old `quality.yml`/`android-apk.yml`;
  - the JS parts of `package.json`;
  - `archive/flutter-app/`, once its reused parts are copied.
- **Kept:** `content/`, the content scripts, `supabase/`, `legal/` and `docs/`.
- **Before deleting:** I show you the exact file list. It stays recoverable from git history, but I still ask first.
- **Docs:** CLAUDE.md, README and DESIGN.md are updated to describe the Flutter app.

## CLAUDE.md fix (first thing after approval)
- Change "Keep it working until Flutter reaches parity" to: "Remove after Flutter parity (owner's decision); until then, only fixes".
- Add Firebase and RevenueCat as kept services.
- Add the Flutter commands and the root layout.
- Uncommitted until you approve a commit.

## Verification (every PR)
1. `flutter analyze` with zero issues, and `flutter test` with all tests passing: engine fixtures, the honesty test, the ui-strings test, and backup import of real old files.
2. Run the Flutter web build locally in the browser pane: phone and desktop sizes, light and dark, Arabic right to left, reduce motion, no console errors. Screenshots of each screen go to you.
3. CI builds the debug APK. You install it on the phone (with the backup steps above), and I give you a short checklist of what to try.
4. An independent review of each diff before I ask you to merge.
5. No commit, push, merge, deploy or install without your OK. Paths are staged explicitly.

**Not proven by this plan:** the Play review outcome, and whether the RevenueCat products and Firebase project already exist on your accounts. Those get checked with you at Step 4.
