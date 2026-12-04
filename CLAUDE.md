# Spark Lingo

## Architecture (decided by the owner, 2026-12-04)
- Target client: **new Flutter app at the repo root** (`pubspec.yaml`, `lib/`, `android/`, `web/`, `test/`), Riverpod + GoRouter; Android first, web build replaces the PWA on Vercel. Approved plan: `docs/FLUTTER_PLAN.md`.
- `lib/engine/` is a 1:1 Dart port of the JS engine (fsrs, session, practice, exercises, text, stairs, fun, store shape `sparklingo:v2`), proven by JS-generated fixtures. Reuse from `archive/flutter-app/` only after reading each file; its fakes never return.
- Today's shipped client: framework-free JS PWA in `app/` + Capacitor Android (`mobile/android`). Owner decided to remove it once Flutter reaches parity (deletion only after explicit confirmation of the file list); until then, fixes only.
- Content stays in `content/` (Tatoeba JSON, `content/ui/*.json` for 15 languages), used as Flutter assets.
- Backend: Supabase (`supabase/`), edge functions `sparky-ai`, `delete-account`, `revenuecat-webhook`.
- Kept services: Firebase Analytics + Crashlytics (off until consent) and RevenueCat (`purchases_flutter`). Keys come from the owner as CI secrets / `--dart-define` / `google-services.json` placed by the owner, never pasted in chat.
- Never change the stack or architecture without asking the owner first.

## Commands
- `npm test` - web app tests (node --test, ~40 s); `npm run build` - writes build/web (tracked)
- `npm run check:ui` - interface strings check; `npm run android:apk` - debug APK
- Flutter (SDK in `~/development/flutter`): `flutter analyze`, `flutter test` at the repo root
- Flutter web: `flutter build web --no-web-resources-cdn -o build/flutter_web` (never the default `build/web`: it holds the tracked JS build; without the flag CanvasKit loads from gstatic.com)

## Rules
- Honesty: no number the learner did not earn, no fake AI or scores (see docs/FAKES_REMOVED.md); the archived Flutter code still contains these and must not ship them.
- Content: sentences come only from Tatoeba volunteers; never generate or edit them.
- Every new interface string in all 15 languages; remove unused ones (the ui test fails otherwise).
- Bump `VERSION` in `sw.js` on every web change.
- Commit, push, merge, deploy or change settings only with the owner's OK; stage explicit paths.
- Never commit `reports/funny-candidates.md`, `.impeccable` mocks or `outputs/`.
- Before each test APK: remind the owner to export a backup, uninstall, install, restore.

## Design
- Airmail design world: docs/DESIGN_BASELINE_2026-12-03.md and `.impeccable/surfaces/*.md`.

## Gotchas
- No `gh` CLI: PRs go through the browser; SSH to GitHub sometimes resets (retry, or check with `git ls-remote`).
