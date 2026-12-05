#!/usr/bin/env bash
# Checks the web build for resources loaded from outside the app
# (school lab computers with weak internet, and privacy: CLAUDE.md rules 1 and 3).
#   - CanvasKit must be bundled locally (--no-web-resources-cdn): error otherwise.
#   - A reference to fonts.gstatic.com means the fallback font still comes from
#     Google: warning only, until the app bundles its own font (etapa 9).
set -euo pipefail

build_dir="${1:-app/build/web}"

if [[ ! -f "$build_dir/flutter_bootstrap.js" ]]; then
  echo "::error::Web build not found in $build_dir"
  exit 1
fi

if ! grep -q '"useLocalCanvasKit":true' "$build_dir/flutter_bootstrap.js"; then
  echo "::error::CanvasKit is loaded from a CDN. Build with --no-web-resources-cdn."
  exit 1
fi
echo "CanvasKit is bundled locally."

if grep -rqI 'fonts.gstatic.com' "$build_dir"; then
  echo "::warning::The web build references fonts.gstatic.com (fallback font from Google). Bundle the app font in etapa 9."
else
  echo "No reference to fonts.gstatic.com."
fi
