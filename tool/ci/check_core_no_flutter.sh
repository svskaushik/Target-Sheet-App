#!/usr/bin/env bash
# The core package is pure Dart: no Flutter import or dependency (05 §7).
set -euo pipefail
cd "$(dirname "$0")/../../target_sheet_flutter/packages/targetsheet_core"

status=0
grep -rnE "(import|export)[[:space:]]+['\"](dart:ui|package:flutter)" --include='*.dart' lib test || status=$?
grep -nE "sdk:[[:space:]]*flutter|^[[:space:]]+flutter[a-z0-9_]*:" pubspec.yaml && status=0

case $status in
  0) echo "FAIL: targetsheet_core uses Flutter" >&2; exit 1 ;;
  1) echo "OK: targetsheet_core does not use Flutter" ;;
  *) exit "$status" ;;
esac
