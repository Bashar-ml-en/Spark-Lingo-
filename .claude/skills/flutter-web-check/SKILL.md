---
name: flutter-web-check
description: Build the Spark Lingo Flutter web app and prove it makes no third-party requests (local CanvasKit, self-hosted fonts). Use after any change that affects the Flutter web build, web/, fonts or lib/platform/.
---

# Flutter web check

## 1. Build (never `flutter build web` by hand)
```bash
cd <repo root>
export PATH="$HOME/development/flutter/bin:$PATH"
scripts/build_flutter_web.sh          # writes build/flutter_web, never build/web
node scripts/check_flutter_web.mjs    # local CanvasKit, our font base, every engine font file present
```
`build/web` holds the tracked JS web build. A hook blocks `flutter build web` without `--no-web-resources-cdn -o build/flutter_web`.

## 2. Serve and open
Use the browser pane with the `flutter-web` launch config (port 4176, serves `build/flutter_web`): `preview_start {name: "flutter-web"}`.

## 3. Prove no third-party requests
After the app loads, and again after showing text in several scripts (choose Arabic, Hindi, Thai, Japanese, Korean and Chinese in onboarding), run in the page:
```js
[...new Set(performance.getEntriesByType('resource').map(e => new URL(e.name).origin))]
```
The only origin must be `http://localhost:4176`. Any other origin (`fonts.gstatic.com`, `www.gstatic.com`) is a failure: find which setting or file caused it.

## 4. Look
- Screenshot phone (375×812) and desktop, light and dark, plus Arabic.
- Every script must draw: no boxes (tofu).
- Path URLs (`/welcome`) must load on reload.
- Check `read_console_messages` for errors.

Report the origin list and the screenshots as proof.
