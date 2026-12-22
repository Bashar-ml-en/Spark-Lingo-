# Spark Lingo

## Direction (owner's decisions, 2026-12-04 to 2026-12-09)
- **A new Flutter app, not a port.** The old JS app, its Capacitor wrapper, the archived Flutter attempt, their docs, scripts, CI and backend functions were removed on 2026-12-09 (owner). Never restore or copy them from git history: not their behaviour, engine, data model (`sparklingo:v2`), content, language list, screen flow or Airmail look. Reusing anything old needs the owner's yes first. `test/no_old_app_test.dart` and `.claude/hooks/guard_old_app.sh` enforce this.
- **Spec:** `docs/SPEC.md` (approved 2026-12-09) is the contract for every Flutter change: build what it says, test against it, and get the owner's yes (then add it to the spec) for anything it does not cover.
- **Plan:** `docs/FLUTTER_PLAN.md`: research (done) → product spec (done) → engine test-first → content pipeline → screens. Removing the old app (the last stage) was done early, on 2026-12-09.
- **Stack:** Flutter at the repo root, Riverpod 3, go_router, `material_ui`, drift (SQLite) for learner data (owner, 2026-12-09); layers `core` / `data` / `platform` / `design` / `features` / `app` (+ `engine` from Stage 3, + generated `l10n` strings from Stage 4), checked by `test/architecture_test.dart`. Android first, then iOS; web is its own environment (`lib/platform/`), self-hosted.
- **Engine:** rebuilt from the research; FSRS-6 in `lib/engine/fsrs/`, written from py-fsrs v6.3.4 and tested against its published tests plus a golden table from py-fsrs itself (`tool/fsrs_golden.py`). Engine tests also run in a browser: `flutter test --platform chrome test/engine` (and with `--wasm`).
- **Saves:** a new versioned data model; no import of old-app backups.
- **Backend and services (owner-decided):** Supabase (`supabase/`: config and `delete-account`; the spec's tables come later); Firebase Analytics + Crashlytics (off until consent, apps only); RevenueCat only when payments arrive after v1. Keys come from the owner as CI secrets / `--dart-define`, never pasted in chat.
- Never change the stack or architecture without asking the owner first.

## Commands
- Flutter (SDK in `~/development/flutter`): `flutter analyze`, `flutter test` at the repo root
- Flutter web: `scripts/build_flutter_web.sh` → `build/flutter_web`. It bundles CanvasKit, mirrors the 728 fallback fonts (~36 MB, cached in `~/.cache/spark-lingo/fallback-fonts`) and runs `scripts/check_flutter_web.mjs`, so browsers never contact gstatic.com. URLs are paths (`/learn`): the host must rewrite app paths to `index.html`; `python3 -m http.server` only reloads from `/`.
- Content build (Stage 4): `cd tool/content && uv sync && uv run pytest && pyright`; `uv run spark-content fetch|yields|audio|gen-dart` (skill `content-pipeline`). Archived exports and reports live in `~/.cache/spark-lingo/content/`, never in git.

## Rules
- Before every PR: run the `flutter-architecture-reviewer` agent (and `design-a11y-reviewer` for screens), then the `flutter-web-check` skill. Report plainly what is new and what is reused.
- Honesty: no number the learner did not earn, no fake AI or scores; `test/honesty_test.dart` enforces it.
- Content: sentences and translations come only from Tatoeba volunteers (CC BY 2.0 FR / CC0, credit both authors); audio only from Tatoeba and Lingua Libre clips whose licence allows commercial use; glosses from Kaikki, CC-CEDICT and JMdict (CC BY-SA, separate file). Never generate or edit sentences (owner, 2026-12-08; `docs/FLUTTER_PLAN.md`).
- Every new interface string in every interface language (the 11 in `lib/app/locales.dart`), translated by Claude as it is written (owner, 2026-12-22); remove unused ones. Course content stays human-written.
- Commit, push, merge, deploy or change settings only with the owner's OK; stage explicit paths.
- Never commit design mocks or `outputs/`.
- Before each test APK: remind the owner to export a backup (once the app has one), uninstall, install, restore.

## Design
- The new app's design is "Seed packet", in section 10 of `docs/SPEC.md`. Its colours are in `lib/design/seed_packet.dart`; Stage 5 adds the type and the rest.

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
| Course content (Stage 4) | `content-pipeline` skill, `content-pipeline-reviewer` agent, `pyright` (1.1.414, pinned in `.github/workflows/content.yml`) | writing or editing sentences; any source off the skill's allow-list |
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
