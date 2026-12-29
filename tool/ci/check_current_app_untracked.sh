#!/usr/bin/env bash
# The recovered build must never be committed (05 §7).
set -euo pipefail
cd "$(dirname "$0")/../.."

tracked=$(git ls-files -- ':(glob)**/current-app/**' ':(glob)**/current-app' ':(glob)**/current-app.zip')
if [ -n "$tracked" ]; then
  echo "FAIL: these files must not be tracked:" >&2
  echo "$tracked" | head -20 >&2
  exit 1
fi
echo "OK: current-app is not tracked"
