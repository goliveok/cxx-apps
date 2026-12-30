#!/bin/zsh
set -euo pipefail

ROOT="${0:A:h:h}"
BUILD_DIR="$ROOT/build/ios-sim"
JOBS="${JOBS:-2}"
ARCH="${ARCH:-x86_64}"
SDK="${SDK:-iphonesimulator}"
DEPLOY="${DEPLOY:-15.0}"
APP="$BUILD_DIR/apps/ios/Debug-iphonesimulator/HelloWorldIOS.app"

mkdir -p "$ROOT/build"
touch "$ROOT/build/.metadata_never_index"

echo "==> Configuring iOS Simulator build (sdk=$SDK, arch=$ARCH, jobs=$JOBS)"
nice -n 10 cmake -S "$ROOT" -B "$BUILD_DIR" -G Xcode \
  -DCMAKE_SYSTEM_NAME=iOS \
  -DCMAKE_OSX_SYSROOT="$SDK" \
  -DCMAKE_OSX_ARCHITECTURES="$ARCH" \
  -DCMAKE_OSX_DEPLOYMENT_TARGET="$DEPLOY" \
  -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO \
  -DCMAKE_XCODE_ATTRIBUTE_ONLY_ACTIVE_ARCH=YES

echo "==> Building iOS app with xcodebuild (no Xcode GUI)"
nice -n 10 xcodebuild \
  -project "$BUILD_DIR/CxxApps.xcodeproj" \
  -target HelloWorldIOS \
  -configuration Debug \
  -sdk "$SDK" \
  -arch "$ARCH" \
  -jobs "$JOBS" \
  ONLY_ACTIVE_ARCH=YES \
  DISABLE_MANUAL_TARGET_ORDER_BUILD_WARNING=YES \
  -quiet \
  build

echo "==> Ad-hoc signing iOS Simulator app bundle"
codesign --force --sign - "$APP" >/dev/null

echo "Built: $APP"
