---
name: flutter-feature
description: Scaffold or extend a Spark Lingo Flutter screen the way the built screens work (provider + view + tests + strings in the 11 interface languages). Use when adding a new screen or feature to the Flutter app under lib/features/.
---

# Building a Spark Lingo Flutter feature

Follow this order. The pattern to copy is Today (`lib/features/today/today_screen.dart`) and the lesson (`lib/features/lesson/lesson_screen.dart`). The four steps in `CLAUDE.md` apply.

## 1. Data first
- The data the screen shows must already exist in the engine (`lib/engine/`) or the content built in Stage 4. If it doesn't, stop and ask: never invent numbers (honesty rule, `test/honesty_test.dart`).
- Read and write saved state only through the repositories in `lib/data/repositories/`, using the typed models of the new data model in `docs/SPEC.md`. Add a repository method rather than touching JSON keys.

## 2. What the screen shows: `lib/app/providers.dart`
- A read-only screen gets one `FutureProvider` that returns an immutable view class from `lib/core/` (`TodayView`): each number is its own field, so the screen cannot add another.
- A screen with steps gets a `ChangeNotifier` in `lib/core/` (`LessonFlow`): it takes one action at a time, saves before it moves on, and reports a failed save.
- Time comes from `clockProvider`, never `DateTime.now()`, so a test can walk through days.
- No `BuildContext` and no widgets in either.

## 3. View: `lib/features/<name>/<name>_screen.dart`
- Widgets only: it watches its provider, calls the flow's methods and draws using `lib/design/` tokens and components.
- It never imports `lib/engine/` or `lib/data/`. `test/architecture_test.dart` enforces this.
- Interface text comes from `AppLocalizations.of(context)` (gen-l10n, `lib/l10n/*.arb`); counts use ICU plurals.
- Layouts stretch to any width and keep scroll position, typed text and playback through rotation, folding and resizing (Google Play's foldable rule from April 2027).
- Accessibility:
  - semantics labels;
  - 48 px targets;
  - `EdgeInsetsDirectional`;
  - respect for reduced motion.

## 4. Route
Add it to `lib/app/router.dart` (the screens and navigation are in `docs/SPEC.md`, section 8).

## 5. Strings
Write the English string in `lib/l10n/app_en.arb`. Write every string in all 11 languages (`lib/app/locales.dart`) yourself, in the same change (SPEC, 2026-12-22): natural, short, and in the app's plain tone; a native check is optional. `test/app/l10n_test.dart` checks coverage and plural forms (Russian needs `few` and `many`).

## 6. Tests
- `test/app/<name>_providers_test.dart`: the provider with a `ProviderContainer` and an in-memory database.
- `test/features/<name>_screen_test.dart`: the main path, an error path, text scale 2.0, a wide (unfolded) and a narrow size, and `TextDirection.rtl` (SPEC section 8 keeps layouts ready for a right-to-left language).
- `test/support/screen_journey.dart`: add the screen's taps to the learner's journey, which CI runs on an Android emulator. A screen a learner cannot reach is not done.

## 7. Check
```bash
export PATH="$HOME/development/flutter/bin:$PATH"
flutter analyze && flutter test
```
Then one review: the `design-a11y-reviewer` agent for a screen, the `flutter-architecture-reviewer` agent for anything else. Update `docs/STATUS.md`, and give the owner an APK (a `trial-*` tag).
