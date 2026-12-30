#!/bin/zsh
set -euo pipefail

ROOT="${0:A:h:h}"
BUILD_DIR="$ROOT/build/ios-sim"
APP="$BUILD_DIR/apps/ios/Debug-iphonesimulator/HelloWorldIOS.app"
BUNDLE_ID="com.example.cxxapps.helloworld.ios"
DEVICE_NAME="${DEVICE_NAME:-HelloWorld Sim}"

if [[ ! -d "$APP" ]]; then
  "$ROOT/scripts/build_ios_sim.sh"
fi

# Xcode 26 needs a prebuilt simulator dyld shared cache. Without it every
# simulator process loads its own copy of system frameworks and the machine
# starts swapping heavily. This is a no-op once the cache is usable.
echo "==> Ensuring simulator dyld shared cache is ready (first run may take a while)"
xcrun simctl runtime dyld_shared_cache update --all

TOTAL_RAM_GB=$(( $(sysctl -n hw.memsize) / 1073741824 ))
if (( TOTAL_RAM_GB <= 8 )) && [[ "${ALLOW_LOW_RAM:-0}" != "1" ]]; then
  echo "ERROR: this Mac has ${TOTAL_RAM_GB} GB RAM." >&2
  echo "The iOS 26.3 Simulator first boot/data migration used >6 GB RSS here and made this 8 GB Mac unresponsive." >&2
  echo "Use a real iPhone or a Mac with 16 GB+ RAM. Override deliberately with: ALLOW_LOW_RAM=1 make run-ios" >&2
  exit 1
fi

if pgrep -x "Google Chrome" >/dev/null 2>&1 && [[ "${ALLOW_CHROME:-0}" != "1" ]]; then
  echo "ERROR: Chrome is running." >&2
  echo "On this 8 GB Mac, booting the iOS 26.3 Simulator with Chrome open causes severe swap/thrash." >&2
  echo "Close Chrome (and other heavy apps), then retry. Override only if you accept the risk: ALLOW_CHROME=1 make run-ios" >&2
  exit 1
fi

# Reuse a booted iPhone simulator when there is one, otherwise create/reuse
# our dedicated headless simulator device.
UDID=$(xcrun simctl list devices booted | grep -E '\(Booted\)' | grep -oE '\([0-9A-Fa-f-]{36}\)' | head -1 | tr -d '()' || true)
if [[ -z "$UDID" ]]; then
  UDID=$(xcrun simctl list devices available | grep -F "$DEVICE_NAME (" | grep -oE '\([0-9A-Fa-f-]{36}\)' | head -1 | tr -d '()' || true)
fi
if [[ -z "$UDID" ]]; then
  RUNTIME=$(xcrun simctl list runtimes available | awk '/^iOS / { for (i = 1; i <= NF; i++) if ($i ~ /^com\.apple\.CoreSimulator\.SimRuntime/) { print $i; exit } }' || true)
  DEVTYPE=$(xcrun simctl list devicetypes | awk -F'[()]' '/iPhone/ { print $2; exit }' || true)
  if [[ -z "$RUNTIME" || -z "$DEVTYPE" ]]; then
    echo "No iOS Simulator runtime/device type found. Run: xcodebuild -downloadPlatform iOS" >&2
    exit 1
  fi
  UDID=$(xcrun simctl create "$DEVICE_NAME" "$DEVTYPE" "$RUNTIME")
fi

echo "==> Booting simulator $UDID (headless, no Simulator.app)"
xcrun simctl boot "$UDID" 2>/dev/null || true
BOOT_LOG="$(mktemp "${TMPDIR:-/tmp}/helloworld-ios-boot.XXXXXX")"
if ! xcrun simctl bootstatus "$UDID" -b 2>&1 | tee "$BOOT_LOG"; then
  echo "ERROR: simulator failed to boot. Fix: xcrun simctl shutdown '$UDID' || true; xcrun simctl delete '$UDID'" >&2
  rm -f "$BOOT_LOG"
  exit 1
fi
if grep -q "Data Migration Failed" "$BOOT_LOG"; then
  echo "ERROR: simulator boot failed: Data Migration Failed (device state is corrupted)." >&2
  echo "Delete and recreate the simulator: xcrun simctl shutdown '$UDID' || true; xcrun simctl delete '$UDID'" >&2
  rm -f "$BOOT_LOG"
  exit 1
fi
rm -f "$BOOT_LOG"

echo "==> Installing $APP"
xcrun simctl install "$UDID" "$APP"

echo "==> Launching $BUNDLE_ID"
xcrun simctl launch "$UDID" "$BUNDLE_ID"

echo "Simulator UDID: $UDID"
