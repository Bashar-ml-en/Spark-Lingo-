# Spark Lingo

## Direction (owner's decisions, 2026-12-04 to 2026-12-09)
- **A new Flutter app, not a port.** The old JS app, its Capacitor wrapper, the archived Flutter attempt, their docs, scripts, CI and backend functions were removed on 2026-12-09 (owner). Never restore or copy them from git history: not their behaviour, engine, data model (`sparklingo:v2`), content, language list, screen flow or Airmail look. Reusing anything old needs the owner's yes first. `test/no_old_app_test.dart` and `.claude/hooks/guard_old_app.sh` enforce this.
- **Spec:** `docs/SPEC.md` (approved 2026-12-09) is the contract for every Flutter change: build what it says, test against it, and get the owner's yes (then add it to the spec) for anything it does not cover.
- **Progress:** `docs/STATUS.md` is the only place that says what works. A feature is *proven on phone* only after the owner has used it there.
- **Plan:** `docs/FLUTTER_PLAN.md`: M1 Trust → M2 One good course → M3 Whole app → M4 Twenty courses → M5 Release (owner, 2026-12-30). One milestone at a time; use no other labels (stage, phase, round, chunk). Nothing is released until all 20 courses are ready; only trial APKs are downloadable.
- **Freeze until M3 is done** (owner, 2026-12-30): no new visual style, engine feature, tool or skill.
- **Stack:** Flutter at the repo root, Riverpod 3, go_router, `material_ui`, drift (SQLite) for learner data (owner, 2026-12-09); layers `core` / `data` / `platform` / `design` / `features` / `app` / `engine` (+ generated `l10n` strings), checked by `test/architecture_test.dart`. Android first, then iOS; web is its own environment (`lib/platform/`), self-hosted.
- **Engine:** rebuilt from the research; FSRS-6 in `lib/engine/fsrs/`, written from py-fsrs v6.3.4 and tested against its published tests plus a golden table from py-fsrs itself (`tool/fsrs_golden.py`). Engine tests also run in a browser: `flutter test --platform chrome test/engine` (and with `--wasm`).
- **Saves:** a new versioned data model; no import of old-app backups.
- **Backend and services (owner-decided):** Supabase (`supabase/`: config, the learner tables' migration and `delete-account`; the app does not use it yet); Firebase Analytics + Crashlytics (off until consent, apps only); RevenueCat only when payments arrive after v1. Keys come from the owner as CI secrets / `--dart-define`, never pasted in chat.
- Never change the stack or architecture without asking the owner first.

## Commands
- Flutter (SDK in `~/development/flutter`): `flutter analyze`, `flutter test` at the repo root
- Learner journey: `test/journey/` (shipped course, database on disk) runs in `flutter test`; `flutter test integration_test -d <device>` taps through the installed app (CI runs it on an Android emulator).
- Trial APK: push a `trial-*` tag; `.github/workflows/trial-apk.yml` attaches the APK to a GitHub pre-release.
- Flutter web: `scripts/build_flutter_web.sh` → `build/flutter_web`. It bundles CanvasKit, mirrors the 728 fallback fonts (~36 MB, cached in `~/.cache/spark-lingo/fallback-fonts`) and runs `scripts/check_flutter_web.mjs`, so browsers never contact gstatic.com. URLs are paths (`/learn`): the host must rewrite app paths to `index.html`; `python3 -m http.server` only reloads from `/`. `CHROME=<path> node scripts/open_flutter_web.mjs` opens the build in Chrome and starts a lesson.
- Content build: `cd tool/content && uv sync && uv run pytest && pyright`; `uv run spark-content fetch|yields|audio|course|review|gen-dart` (skill `content-pipeline`). Archived exports and reports live in `~/.cache/spark-lingo/content/`, never in git.

## How a change is finished (owner, 2026-12-30)
1. The automatic checks pass (`flutter analyze`, `flutter test`, and CI: emulator journey, web build).
2. One review for the kind of change: `design-a11y-reviewer` for a screen, `content-pipeline-reviewer` for content, `flutter-architecture-reviewer` for anything else.
3. The owner sees it in a trial APK.
4. The owner says yes.

**Bugs:** first a test that fails because of the bug, then the fix. After two failed attempts, stop: write down what is known and what was tried, and ask the owner. Never patch around a bug that has not been reproduced.

## Rules
- Honesty: no number the learner did not earn, no fake AI or scores; `test/honesty_test.dart` enforces it.
- Content: sentences and translations come only from Tatoeba volunteers (CC BY 2.0 FR / CC0, credit both authors); audio only from Tatoeba and Lingua Libre clips whose licence allows commercial use; glosses from Kaikki, CC-CEDICT and JMdict (CC BY-SA, separate file). Never generate or edit sentences (owner, 2026-12-08). Goals and phrases are drafted by Claude and approved by the owner; the community checks the sentences (say *community-checked*, never *reviewed by a native speaker*).
- Every new interface string in every interface language (the 11 in `lib/app/locales.dart`), translated by Claude as it is written (owner, 2026-12-22); remove unused ones. Course sentences stay human-written.
- Commit, push, merge, deploy or change settings only with the owner's OK; stage explicit paths.
- Never commit design mocks or `outputs/`.
- Before each test APK: remind the owner to export a backup (once the app has one), uninstall, install, restore.

## Design
- The new app's design is "Seed packet", in section 10 of `docs/SPEC.md`. Its colours and type are in `lib/design/seed_packet.dart`.

## Codebase map (Graphify)
- Before a broad search, ask the graph: `graphify query "<question>"` (`graphify path A B`, `graphify explain X`); skill in `.claude/skills/graphify/`.
- After code changes: `graphify update .` (local tree-sitter, no LLM, no tokens). Output `graphify-out/` is git-ignored; `.graphifyignore` keeps out build output, platform folders and reports.
- No Graphify hooks (owner's choice) and never the hosted `api.graphify.com` MCP; a semantic `/graphify` pass over docs costs tokens: ask first.

## Skills map (what to use when)
| Job | Use | Not for |
|---|---|---|
| Flutter app screens | `impeccable` (lead), `apple-design` (HIG: iOS feel, Dynamic Type, safe areas), `frontend-design`, vectorlab-ux / design-skills, `design-a11y-reviewer` agent | any old look |
| Screen drafts and concepts | Google Stitch MCP (`stitch`, user-level; key only in `~/.claude.json`) | app code: build in Flutter against Seed packet (SPEC 10); drafts stay out of git like other mocks |
| Companion website (Step 5) | `design-taste-frontend`, `awesome-design-md`, `img2threejs` (Three.js 3D for the site or rendered stills) | Flutter screens: Flutter cannot run Three.js |
| Course content | `content-pipeline` skill, `content-pipeline-reviewer` agent, `pyright` (1.1.414, pinned in `.github/workflows/content.yml`) | writing or editing sentences; any source off the skill's allow-list |
| Engineering | dart-flutter plugin, `flutter-feature` skill, `flutter-architecture-reviewer` agent; Matt Pocock: `tdd`, `diagnosing-bugs`, `grill-me`, `improve-codebase-architecture`, `to-spec` | his TypeScript-only skills (`setup-pre-commit`, `setup-ts-deep-modules`, `migrate-to-shoehorn`); `setup-matt-pocock-skills` only on request |
| Words | `humanizer` for store, site and release-note copy | the interface strings |
| Marketing / ASO / launch | Corey Haines `marketing-skills` (`aso`, `launch`, `copywriting`, `seo-audit`, `ai-seo`) | invented claims or numbers (honesty rule) |
| Promo video drafts | `lemo-opuscar` (library pinned at `~/lemo-opuscar`, scanned commit 439b98a; needs ffmpeg 7+) | commercial release: its styles and docs are CC BY-NC |
| Memory / map | Graphify for code; Obsidian vault for decisions and research (once the app and vault exist) | |

## Skill security
- Before installing any skill or plugin: clone to `~/skill-quarantine/`, run `skillspector scan <dir> --recursive --no-llm --format json`, read every HIGH/CRITICAL finding in the code (the static scan is noisy), check for bundled hooks / MCP servers / install scripts, and install the exact scanned commit.
- SkillSpector is a uv tool (`~/.local/bin`); on this Intel Mac install it with wheel-only pins (`uv pip compile --only-binary :all:` then `--constraints`): newer Rust deps have no x86_64 wheels.

## Gotchas
- No `gh` CLI: PRs go through the browser; SSH to GitHub sometimes resets (retry, or check with `git ls-remote`).
