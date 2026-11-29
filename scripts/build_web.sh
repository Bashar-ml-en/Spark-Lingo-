#!/bin/bash
# Assemble the deployable web app in build/web (Vercel output directory).
# Starts from a clean folder so files removed from the source (for example old
# legal pages or the fake /preview.html) can never linger in a deployment.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "==> [Spark Lingo web build] Assembling build/web"
rm -rf build/web
mkdir -p build/web

cp index.html sw.js build/web/
cp -r app content legal build/web/
cp web/manifest.json web/favicon.png build/web/
cp -r web/icons build/web/

# Safety net: these must never ship.
test ! -e build/web/preview.html
if grep -rlE "fonts\.googleapis|cdn\.tailwindcss" build/web >/dev/null; then
  echo "Third-party resource found in build/web" >&2
  exit 1
fi

echo "==> [Spark Lingo web build] Done ($(du -sh build/web | cut -f1))"
