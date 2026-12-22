---
name: flutter-feature
description: Scaffold or extend a Spark Lingo Flutter screen the standard way (view + view model + Command + providers + tests + strings in the 11 interface languages). Use when adding a new screen or feature to the Flutter app under lib/features/.
---

# Building a Spark Lingo Flutter feature

Follow this order. Plan and get the owner's approval before starting (they approve every stage).

## 1. Data first
- The data the screen shows must already exist in the engine (`lib/engine/`) or the content built in Stage 4. If it doesn't, stop and ask: never invent numbers (honesty rule, `test/honesty_test.dart`).
- Read and write saved state only through the repositories in `lib/data/repositories/`, using the typed models of the new data model in `docs/SPEC.md`. Add a repository method rather than touching JSON keys.

## 2. View model: `lib/features/<name>/<name>_view_model.dart`
- A Riverpod `Notifier` (or `AsyncNotifier`) holding an immutable state class.
- It depends on repositories through `ref.watch(...)` of providers from `lib/app/providers.dart`.
- Each user action that does async work is a `Command` (`lib/core/command.dart`), so double taps, busy state and errors are handled once.
- It has no `BuildContext` and no widgets.

## 3. View: `lib/features/<name>/<name>_screen.dart`
- Widgets only: it reads the view model, calls its commands and draws using `lib/design/` tokens and components.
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
Write the English string in `lib/l10n/app_en.arb`. Every string must exist in all 11 languages (`lib/app/locales.dart`) before release, translated by a native speaker and checked by a second one (SPEC, 2026-12-15): never draft a translation yourself. `test/app/l10n_test.dart` checks coverage and plural forms (Russian needs `few` and `many`).

## 6. Tests
- `test/features/<name>_view_model_test.dart`: unit tests using `ProviderContainer` with an in-memory drift database; no widgets.
- `test/features/<name>_screen_test.dart`: widget tests for the main path, an error path, text scale 2.0, a wide (unfolded) and a narrow size, and `TextDirection.rtl` (SPEC section 8 keeps layouts ready for a right-to-left language).

## 7. Check
```bash
export PATH="$HOME/development/flutter/bin:$PATH"
flutter analyze && flutter test
```
Then run the `flutter-architecture-reviewer` and `design-a11y-reviewer` agents on the diff, fix what they find, and show the screen in the simulator or browser pane before asking the owner to approve.
