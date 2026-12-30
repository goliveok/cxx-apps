#!/bin/zsh
set -euo pipefail

ROOT="${0:A:h:h}"
BUILD_DIR="$ROOT/build/macos"
JOBS="${JOBS:-2}"
APP="$BUILD_DIR/apps/macos/HelloWorldMac.app"

mkdir -p "$ROOT/build"
touch "$ROOT/build/.metadata_never_index"

echo "==> Configuring macOS build (jobs=$JOBS)"
nice -n 10 cmake -S "$ROOT" -B "$BUILD_DIR" \
  -DCMAKE_BUILD_TYPE=Debug \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=12.0 \
  -DCMAKE_EXPORT_COMPILE_COMMANDS=ON

echo "==> Building macOS app + C++ core test"
nice -n 10 cmake --build "$BUILD_DIR" --parallel "$JOBS"

echo "==> Running C++ core unit test"
nice -n 10 ctest --test-dir "$BUILD_DIR" --output-on-failure

echo "==> Ad-hoc signing macOS app bundle"
codesign --force --sign - "$APP" >/dev/null

echo "Built: $APP"
