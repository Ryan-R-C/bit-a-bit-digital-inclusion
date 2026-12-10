#!/usr/bin/env bash
# Checks that a content origin works for the app (etapa 13):
#   1. catalog.json and rules.json answer 200 with CORS for the web app;
#   2. a request with "Range: bytes=N-" answers 206 with Content-Range, so
#      an interrupted download resumes where it stopped (etapa 8);
#   3. a CORS preflight that asks for the Range header is allowed.
#
# Usage: tool/content/check_origin.sh <CONTENT_BASE_URL> [web app origin]
# Example: tool/content/check_origin.sh \
#   https://<project>.supabase.co/storage/v1/object/public/content \
#   https://app.exemplo.org
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "usage: $0 <CONTENT_BASE_URL> [web app origin]" >&2
  exit 2
fi
base="${1%/}"
origin="${2:-https://exemplo.test}"
failed=0

check() {
  if [[ "$2" == ok ]]; then
    echo "ok    $1"
  else
    echo "FAIL  $1${3:+ ($3)}"
    failed=1
  fi
}

header() { { grep -i "^$1:" || true; } | tail -1 | cut -d: -f2- | tr -d '\r' | xargs; }
status() { head -1 | awk '{print $2}'; }

for file in catalog.json rules.json; do
  response="$(curl -sS -D - -o /dev/null -H "Origin: $origin" "$base/$file")"
  code="$(status <<<"$response")"
  [[ "$code" == 200 ]] && check "$file answers 200" ok || check "$file answers 200" fail "got $code"
  allow="$(header access-control-allow-origin <<<"$response")"
  if [[ "$allow" == "*" || "$allow" == "$origin" ]]; then
    check "$file allows the web app (CORS)" ok
  else
    check "$file allows the web app (CORS)" fail "Access-Control-Allow-Origin: '${allow}'"
  fi
done

response="$(curl -sS -D - -o /dev/null -H "Origin: $origin" \
  -H 'Range: bytes=10-' "$base/catalog.json")"
code="$(status <<<"$response")"
[[ "$code" == 206 ]] && check "Range answers 206" ok || check "Range answers 206" fail "got $code"
range="$(header content-range <<<"$response")"
[[ "$range" == bytes\ 10-* ]] && check "Content-Range starts at byte 10" ok \
  || check "Content-Range starts at byte 10" fail "Content-Range: '${range}'"

response="$(curl -sS -D - -o /dev/null -X OPTIONS -H "Origin: $origin" \
  -H 'Access-Control-Request-Method: GET' \
  -H 'Access-Control-Request-Headers: range' "$base/catalog.json")"
allowed="$(header access-control-allow-headers <<<"$response" | tr 'A-Z' 'a-z')"
if [[ "$allowed" == "*" || ",${allowed// /}," == *",range,"* ]]; then
  check "CORS preflight allows the Range header" ok
else
  check "CORS preflight allows the Range header" fail "Access-Control-Allow-Headers: '${allowed}'"
fi

if [[ $failed -ne 0 ]]; then
  echo "The origin is not ready for the app."
  exit 1
fi
echo "The origin is ready for the app."
