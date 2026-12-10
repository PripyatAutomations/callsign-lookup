#!/usr/bin/env bash
set -euo pipefail
binary=$1
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
status=0
"$binary" -h >"$work/stdout" 2>"$work/stderr" || status=$?
[[ $status == 1 ]]
[[ ! -s "$work/stdout" ]]
grep -Fq 'Usage:' "$work/stderr"
sqlite3 "$work/cache.db" < sql/cache.sql
[[ $(sqlite3 "$work/cache.db" 'PRAGMA integrity_check;') == ok ]]
sqlite3 "$work/cache.db" "INSERT INTO cache(callsign,grid) VALUES ('TEST1','EM98');"
[[ $(sqlite3 "$work/cache.db" "SELECT grid FROM cache WHERE callsign='TEST1';") == EM98 ]]
if sqlite3 "$work/cache.db" "INSERT INTO cache(callsign) VALUES ('TEST1');" 2>/dev/null; then
    echo 'FAIL: duplicate cache callsign accepted' >&2
    exit 1
fi
echo 'PASS: callsign helper CLI and offline cache schema'
