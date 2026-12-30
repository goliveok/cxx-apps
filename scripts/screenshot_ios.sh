#!/bin/zsh
set -euo pipefail

ROOT="${0:A:h:h}"
OUT="${1:-$ROOT/build/ios-sim/hello-ios.png}"
UDID=$(xcrun simctl list devices booted | grep -E '\(Booted\)' | grep -oE '\([0-9A-Fa-f-]{36}\)' | head -1 | tr -d '()' || true)
if [[ -z "$UDID" ]]; then
  echo "No booted simulator found" >&2
  exit 1
fi
xcrun simctl io "$UDID" screenshot "$OUT"
echo "Screenshot: $OUT"
