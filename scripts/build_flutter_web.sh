#!/usr/bin/env bash
# Builds the Flutter web app into build/flutter_web with every resource on our
# own site: CanvasKit bundled (no CDN) and the fallback fonts mirrored.
# Never writes build/web, which holds the tracked JS app.
#   scripts/build_flutter_web.sh [extra flutter build web flags]
set -euo pipefail
cd "$(dirname "$0")/.."
OUT=build/flutter_web
flutter build web --no-web-resources-cdn --web-content-hash -o "$OUT" "$@"
node scripts/fetch_fallback_fonts.mjs "$OUT"
node scripts/check_flutter_web.mjs "$OUT"
