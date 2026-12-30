#!/bin/zsh
set -euo pipefail

ROOT="${0:A:h:h}"
APP="$ROOT/build/macos/apps/macos/HelloWorldMac.app"

if [[ ! -d "$APP" ]]; then
  "$ROOT/scripts/build_macos.sh"
fi

open -na "$APP"
echo "Launched: $APP"
