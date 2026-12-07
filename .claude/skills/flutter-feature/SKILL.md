---
name: flutter-feature
description: Scaffold or extend a Spark Lingo Flutter screen the standard way (view + view model + Command + providers + tests + strings in 15 languages). Use when adding a new screen or feature to the Flutter app under lib/features/.
---

# Building a Spark Lingo Flutter feature

Follow this order. Plan and get the owner's approval before starting (they approve every stage).

## 1. Data first
- The data the screen shows must already exist in the engine (`lib/engine/`) or the content (`content/`). If it doesn't, stop and ask: never invent numbers (honesty rule, `test/honesty_test.dart`).
- Read and write saved state only through the repositories in `lib/data/repositories/`, using the typed models of the new data model in `docs/SPEC.md`. Add a repository method rather than touching JSON keys.

## 2. View model: `lib/features/<name>/<name>_view_model.dart`
- A Riverpod `Notifier` (or `AsyncNotifier`) holding an immutable state class.
- It depends on repositories through `ref.watch(...)` of providers from `lib/app/providers.dart`.
- Each user action that does async work is a `Command` (`lib/core/command.dart`), so double taps, busy state and errors are handled once.
- It has no `BuildContext` and no widgets.

## 3. View: `lib/features/<name>/<name>_screen.dart`
- Widgets only: it reads the view model, calls its commands and draws using `lib/design/` tokens and components.
- It never imports `lib/engine/` or `lib/data/`. `test/architecture_test.dart` enforces this.
- Interface text comes from `ref.watch(uiStringsProvider)`: `t(key)`, and `trn(n, ...)` for counts.
- Accessibility:
  - semantics labels;
  - 48 px targets;
  - `EdgeInsetsDirectional`;
  - respect for reduced motion.

## 4. Route
Add it to `lib/app/router.dart` (and the tab shell if it is a tab).

## 5. Strings
Add every new key in every interface language (the launch set from the spec; today's `content/ui/` files are a temporary leftover). Plural strings are maps with `one`/`other`, plus `zero`/`two`/`few`/`many` where the language needs them. Run `flutter test test/ui_strings_test.dart`.

## 6. Tests
- `test/features/<name>_view_model_test.dart`: unit tests using `ProviderContainer` with `MemorySlot` and a disk asset source; no widgets.
- `test/features/<name>_screen_test.dart`: widget tests for the main path, an error path, and Arabic RTL.

## 7. Check
```bash
export PATH="$HOME/development/flutter/bin:$PATH"
flutter analyze && flutter test
```
Then run the `flutter-architecture-reviewer` and `design-a11y-reviewer` agents on the diff, fix what they find, and show the screen in the simulator or browser pane before asking the owner to approve.
