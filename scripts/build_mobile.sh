#!/bin/bash
# Assemble the slim web bundle that ships inside the Android app (build/mobile).
# Only what the app needs: no raw curriculum sources, no preview pages, no service worker.
set -euo pipefail
cd "$(dirname "$0")/.."
rm -rf build/mobile
mkdir -p build/mobile
cp index.html build/mobile/
cp -r app content legal build/mobile/
cp web/manifest.json web/favicon.png build/mobile/
cp -r web/icons build/mobile/
echo "==> build/mobile ready ($(du -sh build/mobile | cut -f1))"
