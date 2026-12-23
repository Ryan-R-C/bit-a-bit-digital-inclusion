#!/usr/bin/env bash
# Applies the Supabase migrations to a throwaway PostgreSQL 16 and runs the
# pgTAP tests in supabase/tests/database, in name order.
#
# Needs the PostgreSQL 16 server and pgTAP (Ubuntu: postgresql-16 and
# postgresql-16-pgtap). Set PG_BIN if the server binaries are elsewhere.
# initdb refuses to run as root: run it as a normal user.
set -euo pipefail

root="$(cd "$(dirname "$0")/../.." && pwd)"
pg_bin="${PG_BIN:-/usr/lib/postgresql/16/bin}"
port="${PG_TEST_PORT:-54329}"
work="$(mktemp -d)"

cleanup() {
  "$pg_bin/pg_ctl" -D "$work/data" -m immediate stop >/dev/null 2>&1 || true
  rm -rf "$work"
}
trap cleanup EXIT

"$pg_bin/initdb" -D "$work/data" -U postgres --auth=trust \
  --encoding=UTF8 --locale=C.UTF-8 >/dev/null
"$pg_bin/pg_ctl" -D "$work/data" -l "$work/server.log" -w \
  -o "-k $work -c listen_addresses='' -p $port" start >/dev/null

db=(psql -X -q -v ON_ERROR_STOP=1 "host=$work port=$port user=postgres dbname=postgres")

"${db[@]}" -f "$root/tool/db/supabase_shim.sql"
# "$user" is PostgreSQL's own search_path entry, not a shell variable.
# shellcheck disable=SC2016
"${db[@]}" -c 'alter database postgres set search_path = "$user", public, extensions'
for migration in "$root"/supabase/migrations/*.sql; do
  echo "migration: $(basename "$migration")"
  "${db[@]}" -f "$migration"
done

failed=0
for test_file in "$root"/supabase/tests/database/*.sql; do
  name="$(basename "$test_file")"
  if ! output="$("${db[@]}" -t -A -f "$test_file" 2>&1)"; then
    echo "FAIL $name"
    echo "$output"
    failed=1
    continue
  fi
  if grep -qE '^(not ok|# Looks like)' <<<"$output"; then
    echo "FAIL $name"
    grep -E '^(not ok|#)' <<<"$output"
    failed=1
  else
    echo "ok   $name ($(grep -c '^ok' <<<"$output") tests)"
  fi
done

if [[ $failed -ne 0 ]]; then
  echo "Database tests failed."
  exit 1
fi
echo "All database tests passed."
