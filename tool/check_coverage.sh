#!/usr/bin/env bash
# Fails when the line coverage of an lcov report is below a minimum.
# Usage: tool/check_coverage.sh <lcov.info> <minimum percent>
set -euo pipefail

report="${1:?usage: check_coverage.sh <lcov.info> <minimum percent>}"
minimum="${2:?usage: check_coverage.sh <lcov.info> <minimum percent>}"

if [[ ! -s "$report" ]]; then
  echo "error: coverage report $report not found or empty" >&2
  exit 1
fi

awk -F: -v minimum="$minimum" '
  /^LF:/ { found += $2 }
  /^LH:/ { hit += $2 }
  END {
    if (found == 0) { print "error: no lines in the report"; exit 1 }
    percent = 100 * hit / found
    printf "line coverage: %d/%d = %.1f%% (minimum %s%%)\n", hit, found, percent, minimum
    if (percent < minimum) { print "error: coverage below the minimum"; exit 1 }
  }
' "$report"
