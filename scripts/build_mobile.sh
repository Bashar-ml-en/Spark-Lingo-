#!/bin/bash
# Assemble the slim web bundle that ships inside the Android app (build/mobile).
# Built from build/web (so Sparky config and CSP match the web build), minus
# the service worker: the APK already ships every file.
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/build_web.sh >/dev/null
rm -rf build/mobile
mkdir -p build/mobile
cp build/web/index.html build/web/manifest.json build/web/favicon.png build/mobile/
cp -r build/web/app build/web/content build/web/legal build/web/icons build/mobile/
echo "==> build/mobile ready ($(du -sh build/mobile | cut -f1))"
