# Spark Lingo

## Direction (owner's decisions, 2026-12-04 and 2026-12-07)
- **A new Flutter app, not a port.** It replaces the old JS app entirely. Do not port or match the old app's behaviour, engine, data model (`sparklingo:v2`), content files, language list or screen flow; never use `app/*.js`, `content/*.json` or old fixtures as a spec or test oracle. Reusing anything from the old app needs the owner's yes first. `test/no_old_app_test.dart` enforces this.
- **Spec:** `docs/SPEC.md` (approved 2026-12-09) is the contract for every Flutter change: build what it says, test against it, and get the owner's yes (then add it to the spec) for anything it does not cover.
- **Plan:** `docs/FLUTTER_PLAN.md`: research (done) → product spec (done) → engine test-first → content pipeline → screens → delete the old app when the new one is ready to release.
- **Stack:** Flutter at the repo root, Riverpod 3, go_router, `material_ui`; layers `core` / `data` / `platform` / `design` / `features` / `app` (+ `engine` from Stage 3), checked by `test/architecture_test.dart`. Android first, then iOS; web is its own environment (`lib/platform/`), self-hosted.
- **Engine:** rebuilt from the research; FSRS is used as its published algorithm, tested against its reference examples.
- **Saves:** a new versioned data model; no import of old-app backups.
- **Temporary leftovers from the old app on `main`** (replace, do not extend): the Airmail theme in `lib/design/` (Stage 2 designs anew) and the interface strings in `content/ui/` (Stage 4 makes new ones).
- **Old app:** framework-free JS PWA in `app/` + Capacitor Android (`mobile/android`); fixes only; deleted when the new app is ready to release, after the owner confirms the file list.
- **Backend and services (owner-decided):** Supabase (`supabase/`, edge functions `sparky-ai`, `delete-account`, `revenuecat-webhook`); Firebase Analytics + Crashlytics (off until consent); RevenueCat. Keys come from the owner as CI secrets / `--dart-define`, never pasted in chat.
- Never change the stack or architecture without asking the owner first.

## Commands
- `npm test` - web app tests (node --test, ~40 s); `npm run build` - writes build/web (tracked)
- `npm run check:ui` - interface strings check; `npm run android:apk` - debug APK
- Flutter (SDK in `~/development/flutter`): `flutter analyze`, `flutter test` at the repo root
- Flutter web: `scripts/build_flutter_web.sh` → `build/flutter_web` (never the default `build/web`: it holds the tracked JS build). It bundles CanvasKit, mirrors the 728 fallback fonts (~36 MB, cached in `~/.cache/spark-lingo/fallback-fonts`) and runs `scripts/check_flutter_web.mjs`, so browsers never contact gstatic.com. URLs are paths (`/learn`): the host must rewrite app paths to `index.html`; `python3 -m http.server` only reloads from `/`.

## Rules
- Before every PR: run the `flutter-architecture-reviewer` agent (and `design-a11y-reviewer` for screens), then the `flutter-web-check` skill. Report plainly what is new and what is reused.
- Honesty: no number the learner did not earn, no fake AI or scores (see docs/FAKES_REMOVED.md); the archived Flutter code still contains these and must not ship them.
- Content: sentences and translations come only from Tatoeba volunteers (CC BY 2.0 FR / CC0, credit both authors); audio only from Tatoeba and Lingua Libre clips whose licence allows commercial use; glosses from Kaikki, CC-CEDICT and JMdict (CC BY-SA, separate file). Never generate or edit sentences (owner, 2026-12-08; `docs/FLUTTER_PLAN.md`).
- Every new interface string in every interface language; remove unused ones (the ui test fails otherwise).
- Bump `VERSION` in `sw.js` on every web change.
- Commit, push, merge, deploy or change settings only with the owner's OK; stage explicit paths.
- Never commit `reports/funny-candidates.md`, `.impeccable` mocks or `outputs/`.
- Before each test APK: remind the owner to export a backup, uninstall, install, restore.

## Design
- The new app's design is "Seed packet", in section 10 of `docs/SPEC.md`. The Airmail notes (docs/DESIGN_BASELINE_2026-12-03.md, `.impeccable/surfaces/*.md`) describe the old app's look: reference only, not the target.

## Codebase map (Graphify)
- Before a broad search, ask the graph: `graphify query "<question>"` (`graphify path A B`, `graphify explain X`); skill in `.claude/skills/graphify/`.
- After code changes: `graphify update .` (local tree-sitter, no LLM, no tokens). Output `graphify-out/` is git-ignored; `.graphifyignore` keeps out content/, build/, archive/, assets and reports.
- No Graphify hooks (owner's choice) and never the hosted `api.graphify.com` MCP; a semantic `/graphify` pass over docs costs tokens: ask first.

## Skills map (what to use when)
| Job | Use | Not for |
|---|---|---|
| Flutter app screens | `impeccable` (lead), `apple-design` (HIG: iOS feel, Dynamic Type, safe areas), `frontend-design`, vectorlab-ux / design-skills, `design-a11y-reviewer` agent | porting the JS app's look |
| Companion website (Step 5) | `design-taste-frontend`, `awesome-design-md`, `img2threejs` (Three.js 3D for the site or rendered stills) | Flutter screens: Flutter cannot run Three.js |
| Engineering | dart-flutter plugin, `flutter-feature` skill, `flutter-architecture-reviewer` agent; Matt Pocock: `tdd`, `diagnosing-bugs`, `grill-me`, `improve-codebase-architecture`, `to-spec` | his TypeScript-only skills (`setup-pre-commit`, `setup-ts-deep-modules`, `migrate-to-shoehorn`); `setup-matt-pocock-skills` only on request |
| Words | `humanizer` for store, site and release-note copy | the 15-language interface strings |
| Marketing / ASO / launch | Corey Haines `marketing-skills` (`aso`, `launch`, `copywriting`, `seo-audit`, `ai-seo`) | invented claims or numbers (honesty rule) |
| Promo video drafts | `lemo-opuscar` (library pinned at `~/lemo-opuscar`, scanned commit 439b98a; needs ffmpeg 7+) | commercial release: its styles and docs are CC BY-NC |
| Memory / map | Graphify for code; Obsidian vault for decisions and research (once the app and vault exist) | |
- Learn header redesign chain: `impeccable` → `apple-design` → `frontend-design` → vectorlab/design-skills → accessibility review → `design-critique`.

## Skill security
- Before installing any skill or plugin: clone to `~/skill-quarantine/`, run `skillspector scan <dir> --recursive --no-llm --format json`, read every HIGH/CRITICAL finding in the code (the static scan is noisy), check for bundled hooks / MCP servers / install scripts, and install the exact scanned commit.
- SkillSpector is a uv tool (`~/.local/bin`); on this Intel Mac install it with wheel-only pins (`uv pip compile --only-binary :all:` then `--constraints`): newer Rust deps have no x86_64 wheels.

## Gotchas
- No `gh` CLI: PRs go through the browser; SSH to GitHub sometimes resets (retry, or check with `git ls-remote`).
