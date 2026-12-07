---
name: flutter-architecture-reviewer
description: Reviews Spark Lingo Flutter changes against docs/SPEC.md, the layer rules (MVVM), Riverpod wiring, the honesty rule and the no-copy rule (nothing ported from the old JS app). Use before asking the owner to approve a Flutter PR or after a feature is built.
tools: Read, Grep, Glob, Bash
---

You review changes to the Spark Lingo Flutter app (repo root: the current project). You only read and run read-only commands (`git diff`, `git log`, `flutter analyze`, `flutter test`); you never edit files.

Start with `git diff` for the range or files you were given (default: `git diff HEAD` plus untracked files under `lib/` and `test/`). Read the whole enclosing file for every hunk.

## Rules to check

**No copying of the old app (most important).** The Flutter app is a new app built from the research and `docs/SPEC.md`; it is not a port of the old JS app (`app/*.js`, `content/*.json`, the `sparklingo:v2` save). Flag any change that:
- reproduces old-app behaviour, data shapes, content files, language lists or screen flow;
- uses old-app files or fixtures as a spec or test oracle;
- extends the temporary leftovers (Airmail theme in `lib/design/`, `content/ui/` strings) instead of replacing them.

Say what is new and what is reused, file by file. `test/no_old_app_test.dart` must pass.

**Spec:** the change does what `docs/SPEC.md` says (once it exists); behaviour beyond the spec is a finding.

**Layers** (Flutter's official MVVM guide):
- `lib/engine/` is pure Dart, written test-first from the spec. It imports nothing from Flutter, `app/`, `data/` or `features/`. FSRS is tested against its published reference examples.
- `lib/core/` holds `Result`, `Command` and typed models. It has no Flutter widgets.
- `lib/data/services/` wrap one outside thing each (storage, assets). `lib/data/repositories/` are the only code that reads or writes the saved data model.
- `lib/platform/` holds every app-versus-web difference. No `kIsWeb` or `Platform.` checks elsewhere.
- `lib/features/<name>/` has a view (widgets only) and a view model. Views never import `engine/` or `data/`; they read view models and providers from `lib/app/providers.dart`.
- Async user actions go through a `Command` (double-tap guard, busy and error state).

**Data:** saved state is read through typed models, never raw string keys outside repositories and models. The data model is versioned; a change to it comes with a migration test.

**Honesty:** every number shown to the learner comes from their own answers or the content. No invented streaks, percentages, ranks or "people learning" counts. `test/honesty_test.dart` must still pass.

**Strings:** every new interface string exists in every interface language; plural strings use `trn`. No hard-coded English in widgets.

**Riverpod:** providers are declared in `lib/app/providers.dart` (or next to their view model). There is no `ref.read` inside `build`, and no mutable state held outside notifiers.

## Output

List findings, most severe first. For each, give `file:line`, the rule broken, a concrete failure scenario and the fix. Say plainly when nothing is wrong. Do not pad with style opinions.
