#!/usr/bin/env bash
# The database in lib/data/db/ must match its committed snapshot in drift_schemas/ (05 §7).
# Needs `flutter pub get` first, and `dart` on PATH.
set -euo pipefail
cd "$(dirname "$0")/../../target_sheet_flutter"

fail() { echo "FAIL: $*" >&2; exit 1; }

databases=$(grep -rlE '^[[:space:]]*@DriftDatabase\(' lib/data/db --include='*.dart' 2>/dev/null || true)
snapshots=$(find drift_schemas -name 'drift_schema_v*.json' 2>/dev/null || true)

if [ -z "$databases" ] && [ -z "$snapshots" ]; then
  echo "OK: no database in lib/data/db and no snapshot yet"
  exit 0
fi
[ -n "$databases" ] || fail "drift_schemas/ has snapshots but lib/data/db has no @DriftDatabase"
[ "$(echo "$databases" | wc -l)" -eq 1 ] || fail "expected one @DriftDatabase in lib/data/db, found: $databases"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
dart run drift_dev schema dump "$databases" "$tmp/"
current=$(basename "$tmp"/drift_schema_v*.json)

newest=$(echo "$snapshots" | sed 's#.*/##' | sort -V | tail -1)
[ "$newest" = "$current" ] || fail "database is $current but the newest snapshot is ${newest:-missing}"

committed=$(find drift_schemas -name "$current")
diff --strip-trailing-cr "$committed" "$tmp/$current" \
  || fail "database differs from $committed: raise schemaVersion and commit a new snapshot"
echo "OK: database matches $committed"
