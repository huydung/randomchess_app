#!/usr/bin/env bash
# Makes build/web for the Cute Zombies games site. Then, in a clone of
# huydung/cute-zombies: python tools/publish.py random-chess <this repo>/build/web
set -euo pipefail
cd "$(dirname "$0")/.."
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
cd build/web/canvaskit
rm -rf chromium webparagraph skwasm* wimp*
ls
