#!/usr/bin/env bash
# Copy a release build into a fresh static root; run Flutter build first.
set -euo pipefail
if [ "$#" != 2 ]; then echo "Usage: bash qa/stage.sh <flutter-build-web> <new-stage-dir>" >&2; exit 64; fi
if [ -e "$2" ]; then echo "Choose a new stage directory." >&2; exit 64; fi
app=$(cd "$1" && pwd)
grep -Fq 'base href="/demo/"' "$app/index.html"
grep -Fq 'useLocalCanvasKit":true' "$app/flutter_bootstrap.js"
grep -Fq '_flutter.loader.load();' "$app/flutter_bootstrap.js"
mkdir -p "$2/demo"
cp -R site/. "$2/"
(
 cd "$app"
 find . -type f ! -name '*.map' ! -name '*.symbols' ! -name flutter_service_worker.js ! -name '.last_build_id' -print0 | tar --null -T - -cf -
) | tar -xf - -C "$2/demo"
