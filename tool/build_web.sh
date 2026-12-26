#!/usr/bin/env bash
# Makes build/web for the Gamimato games site. Then, in the clone
# of the site: python tools/publish.py random-chess <this repo>/build/web
set -euo pipefail
cd "$(dirname "$0")/.."
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
cd build/web/canvaskit
rm -rf chromium webparagraph skwasm* wimp*
ls
