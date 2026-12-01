# Spark Lingo

Spark Lingo is a free, local-first language-learning app for 15 languages. It
teaches with real sentences from the Tatoeba community, schedules reviews with
the FSRS memory model, and explains how each language is really spoken
(formal vs. casual, word families, culture notes).

**Honesty rule:** every number the app shows is computed from the learner's own
answers, and every page describes only features that ship. `npm test` enforces
this with an honesty gate (`tests/honesty.test.mjs`). The history of fabricated
features that were removed is in [`docs/FAKES_REMOVED.md`](docs/FAKES_REMOVED.md).

## Web app (deployed)

The production web app is a dependency-free ES-module app at the repo root:
`index.html` + `app/` (engine, UI, design system) + `content/` (curated
courses). Learner progress is stored locally in the browser.

- `npm run content` regenerates `content/` from the Tatoeba-derived source data
  with the curation rules in `scripts/build_content.mjs`.
- Learners choose the language they speak and the one they learn; neither has a
  default. `npm run content:pairs` downloads Tatoeba's direct translations
  (about 126 MB, into the ignored folder `.tatoeba/`) and rebuilds
  `content/pairs/` and `content/catalog.json`. Run it after `npm run content`.
  Pairs with too few sentences offer words only. What was downloaded, with
  hashes, is in `docs/release/TATOEBA_SOURCES.json`.
- The app's own text is in `app/` in English and in `content/ui/<code>.json`
  for the 14 other languages (AI-translated, not yet checked by native
  speakers). `npm run check:ui` finds missing or damaged text; the Explore
  guides, letter notes and legal pages are English only.
- `npm test` runs the engine, grading, storage and content-integrity tests.
- `npm run build` stages everything into `build/web` for Vercel.

See [`docs/AUDIT_2026-11.md`](docs/AUDIT_2026-11.md) for the audit and the
reasoning behind this design.

### Sparky (AI conversation partner)

Sparky is optional and needs a server: the client (`app/sparky.js`,
`app/sparky-api.js`, `app/auth.js`, `app/recorder.js`) talks to the
`sparky-ai` Supabase Edge Function, which calls Claude for replies and Azure
Speech for voice and pronunciation. Provider keys live only in Edge Function
secrets. Build the web app with the public project values to enable it:

```text
SPARKY_SUPABASE_URL=https://<project>.supabase.co SPARKY_SUPABASE_ANON_KEY=<anon key> npm run build
```

Without them the Sparky tab says it is not available and the app makes no
requests outside its own origin. For local UI work, `node scripts/mock_sparky.mjs`
emulates the API contract (sign-in code `123456`; canned test replies, not AI).
Sparky discloses that it is an AI, asks for consent before sending anything,
shows the real daily allowance, and labels pronunciation scores as Azure
estimates; `tests/honesty.test.mjs` enforces this.

### Android

The same app runs on Android in two ways:

1. **Installable web app (PWA).** Open the site in Chrome on Android and tap
   *Install app* / *Add to Home screen*. `sw.js` caches the app and the active
   course, so lessons work offline.
2. **Native APK (Capacitor), for Google Play.** The Android project lives in
   `mobile/android` (package `com.sparklingo.spark_lingo`). It bundles a slim
   copy of the web app (`build/mobile`) and uses Android's own TextToSpeech
   engine, because the Android WebView has no speech API.
   - `npm run android:sync` rebuilds the bundle and copies it into the project.
   - `npm run android:open` opens it in Android Studio (run on an emulator or phone).
   - `npm run android:apk` builds a debug APK (needs JDK 21 and the Android SDK).
   - CI: the *Android APK (web app)* workflow builds the debug APK on every
     relevant PR and uploads it as an artifact.
   - `python3 scripts/make_icons.py` regenerates the web and Android icons.

## Legacy Flutter client and backend (archived)

The original Flutter client, its Android/iOS projects and its Flutter-only
tooling were moved to [`archive/flutter-app/`](archive/flutter-app/) on
2026-11-29. That build displayed fabricated scores and described an AI tutor and
subscriptions that the shipped product does not have, so it must not be built or
released. The `supabase/` backend (auth, AI functions, billing webhook) is
dormant: nothing in the current app calls it. Re-introducing any of it requires
updating `scripts/build_legal.py` first.

## Quality gates

GitHub Actions runs secret scanning, the web-app checks, Edge Function type
checks, a disposable Supabase migration smoke test, and the Android debug APK
build. Locally:

```text
npm ci
npm test            # engine, grading, storage, content integrity, honesty gate
npm run build       # stage build/web for Vercel
npm run android:sync
```

Browser QA uses Microsoft's Playwright CLI (`npx playwright-cli`, installed as a
dev dependency). Two agent skills live in `.claude/skills/`: `playwright-cli`
(the CLI reference) and `spark-lingo-qa` (this app's checklist: phone/desktop,
light/dark, RTL, reduced motion, double-tap stress run, network and offline).
Snippets are in [`docs/QA_PLAYWRIGHT.md`](docs/QA_PLAYWRIGHT.md).

The design system is mirrored in Figma ("Spark Lingo — Script-first design
system"): colour and accent variables, text styles, Button / Answer option /
Word tile / Stat / Lesson node components, and Learn, exercise and
lesson-complete screens.

Regenerate sources with `npm run content` (courses), `npm run legal` (legal
pages) and `npm run icons` (app icons).
