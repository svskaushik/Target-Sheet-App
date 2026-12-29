#!/usr/bin/env bash
# The merged release manifest must not ask for INTERNET (05 §7, §8).
# Usage: check_no_internet_permission.sh <merged AndroidManifest.xml>
set -euo pipefail
manifest=$1

[ -f "$manifest" ] || { echo "FAIL: no manifest at $manifest" >&2; exit 1; }
if grep -n 'android\.permission\.INTERNET"' "$manifest"; then
  echo "FAIL: the release manifest has the INTERNET permission" >&2
  exit 1
fi
echo "OK: no INTERNET permission in $manifest"
