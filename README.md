# Spark Lingo

A language-learning app for adult beginners, being built in Flutter for
Android, then iOS, then a self-hosted web version. It teaches from real
sentences written by Tatoeba volunteers, schedules reviews with FSRS-6, and
shows only numbers the learner earned.

- What the app does: [`docs/SPEC.md`](docs/SPEC.md) (approved 2026-12-09).
- How it is being built, stage by stage: [`docs/FLUTTER_PLAN.md`](docs/FLUTTER_PLAN.md).
- The research behind the choices: [`reports/Spark Lingo Stage 1 research.md`](reports/Spark%20Lingo%20Stage%201%20research.md).

## Working on it

Flutter 3.50.1 (Dart 3.14), Riverpod 3, go_router.

```bash
flutter pub get
flutter analyze
flutter test
scripts/build_flutter_web.sh   # web build in build/flutter_web, fully self-hosted
```

The app is at an early stage: it opens on a placeholder screen until the
screens in the spec are built.
