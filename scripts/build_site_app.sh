#!/bin/bash
# Builds the public browser version into build/site (~/src/utils/site_app).
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
flutter build web --release --no-wasm-dry-run --csp --no-web-resources-cdn --no-source-maps \
    --base-href "${SITE_BASE:-/apps/epopeja-karta/}" --dart-define=SITE_APP=true -o build/site

# Flutter still writes this one map despite --no-source-maps.
rm -f build/site/flutter.js.map
