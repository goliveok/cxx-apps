#!/bin/zsh
set -euo pipefail

ROOT="${0:A:h:h}"
xcrun simctl shutdown all 2>/dev/null || true
rm -rf "$ROOT/build"
echo "Cleaned $ROOT/build"
