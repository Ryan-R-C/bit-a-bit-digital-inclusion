#!/usr/bin/env bash
# Checks the web build for resources loaded from outside the app and for the
# offline cache
# (school lab computers with weak internet, and privacy: CLAUDE.md rules 1 and 3).
#   - CanvasKit must be bundled locally (--no-web-resources-cdn): error otherwise.
#   - The engine still names fonts.gstatic.com as the default fallback for
#     missing glyphs; app/web/flutter_bootstrap.js must point that fallback at
#     the app (fontFallbackBaseUrl): error otherwise. The app font is bundled
#     in packages/design_system (etapa 9).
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

if grep -q 'fonts.gstatic.com' "$build_dir/flutter_bootstrap.js"; then
  echo "::error::flutter_bootstrap.js loads fonts from fonts.gstatic.com."
  exit 1
fi
if grep -rqI 'fonts.gstatic.com' "$build_dir"; then
  if ! grep -q 'fontFallbackBaseUrl: *"assets/' "$build_dir/flutter_bootstrap.js"; then
    echo "::error::Fallback fonts would come from fonts.gstatic.com. Set fontFallbackBaseUrl in app/web/flutter_bootstrap.js."
    exit 1
  fi
  echo "Fallback fonts point at the app, not at fonts.gstatic.com."
else
  echo "No reference to fonts.gstatic.com."
fi

# The offline cache needs the build's file list (tool/web/version_service_worker.py).
# A warning, not an error, until CI runs that step (docs/web.md).
if grep -q '^const BUILD = null;' "$build_dir/service_worker.js" 2>/dev/null; then
  echo "::warning::service_worker.js is not versioned: the app will not open offline. Run tool/web/version_service_worker.py $build_dir."
else
  echo "Service worker is versioned."
fi
