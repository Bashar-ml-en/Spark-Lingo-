# Spark Lingo: a new Flutter app, built from research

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

## Stages (a plan and the owner's approval before each)
1. **Research:** content sources (licence, quality, size, audio), launch languages (demand, learnability, content, device voices) and the learning-engine design from the evidence. The owner chooses the source and the languages.
2. **Product spec (`docs/SPEC.md`, no code):**
   - the learner journey;
   - the curriculum;
   - the new data model;
   - the screens and the design direction.

   The owner approves it.
3. **Engine, test-first (`lib/engine/`):** written from the spec. FSRS is tested against its published reference examples.
4. **Content pipeline:**
   - for the chosen source and languages;
   - licences and attribution shipped with the content;
   - native-speaker review;
   - every interface string in each launch language.
5. **Screens:** one PR each, built from the spec, with screenshots in the browser preview and the iOS simulator, plus the reviewer agents.
6. **Remove the old app** when the new app is ready to release. The file list is confirmed first.

## Leftovers from the old app on `main` (replace, do not extend)
- The Airmail theme in `lib/design/`: Stage 2 designs anew.
- The interface strings in `content/ui/`: Stage 4 replaces them.

## Every PR
- `flutter analyze` clean and `flutter test` green, including `test/no_old_app_test.dart` and `test/architecture_test.dart`.
- `scripts/build_flutter_web.sh` passes its self-hosting check.
- The reviewer agents run.
- The PR says plainly what is new and what is reused.
