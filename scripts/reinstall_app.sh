#!/usr/bin/env bash
# Rebuild and reinstall Changayi on a connected iPhone using free (Personal Team)
# provisioning. Each run resets the 7-day provisioning profile clock.
#
# Requirements: Xcode, Flutter, CocoaPods, a connected/unlocked iPhone with
# Developer Mode enabled, and an Apple Account signed into Xcode.
#
# Usage:
#   scripts/reinstall_app.sh                 # auto-detect the first iPhone
#   DEVICE_ID=<udid> scripts/reinstall_app.sh
#   SKIP_BUILD=1 scripts/reinstall_app.sh    # install the last built Runner.app
#
# The build is a Release build so it launches from the home screen.

set -euo pipefail

# CocoaPods 1.17 on Ruby 4 raises an encoding error when the shell locale is
# unset (the default in non-interactive shells). Force UTF-8 for pod/xcodebuild.
export LANG="${LANG:-en_US.UTF-8}"
export LC_ALL="${LC_ALL:-en_US.UTF-8}"

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"
WORKSPACE="$IOS_DIR/Runner.xcworkspace"
SCHEME="Runner"
BUNDLE_ID="com.alchamentry.changayi"
BUILD_DIR="$PROJECT_DIR/build/ios_device"
LOG_DIR="$PROJECT_DIR/build/logs"
APP_PATH="$BUILD_DIR/Build/Products/Release-iphoneos/Runner.app"

mkdir -p "$LOG_DIR"

resolve_device() {
  if [ -n "${DEVICE_ID:-}" ]; then
    echo "$DEVICE_ID"
    return
  fi

  local id
  id="$(flutter devices --machine 2>/dev/null | python3 -c '
import json, sys
try:
    devices = json.load(sys.stdin)
except Exception:
    sys.exit(0)
for device in devices:
    if str(device.get("targetPlatform", "")).startswith("ios") and not device.get("emulator", False):
        print(device.get("id", ""))
        break
' 2>/dev/null || true)"

  if [ -z "$id" ]; then
    id="$(xcrun devicectl list devices 2>/dev/null | awk '
      /physical/ {
        for (i = 1; i <= NF; i++) {
          if ($i ~ /^[0-9A-Fa-f-]{20,}$/) { print $i; exit }
        }
      }' || true)"
  fi

  echo "$id"
}

DEVICE="$(resolve_device)"
if [ -z "$DEVICE" ]; then
  echo "No physical iPhone found."
  echo "Connect and unlock the iPhone, trust this Mac, enable Developer Mode, then rerun."
  exit 1
fi

echo "Device: $DEVICE"
echo "Bundle: $BUNDLE_ID"

if [ "${SKIP_BUILD:-0}" != "1" ]; then
  echo "Fetching Flutter dependencies..."
  (cd "$PROJECT_DIR" && flutter pub get)

  echo "Installing CocoaPods..."
  (cd "$IOS_DIR" && pod install)

  echo "Building Flutter iOS release (unsigned)..."
  (cd "$PROJECT_DIR" && flutter build ios --release --no-codesign --no-tree-shake-icons) \
    2>&1 | tee "$LOG_DIR/flutter-build.log" | tail -5

  echo "Building signed Release with automatic provisioning..."
  xcodebuild \
    -workspace "$WORKSPACE" \
    -scheme "$SCHEME" \
    -configuration Release \
    -allowProvisioningUpdates \
    -destination "id=$DEVICE" \
    -derivedDataPath "$BUILD_DIR" \
    -clonedSourcePackagesDirPath "$PROJECT_DIR/build/ios/SourcePackages" \
    -onlyUsePackageVersionsFromResolvedFile \
    build 2>&1 | tee "$LOG_DIR/xcodebuild.log" | tail -8
fi

if [ ! -d "$APP_PATH" ]; then
  echo "Built app not found at: $APP_PATH"
  echo "Run without SKIP_BUILD=1, or check $LOG_DIR/xcodebuild.log."
  exit 1
fi

echo "Removing the previous install (if present)..."
xcrun devicectl device uninstall app --device "$DEVICE" "$BUNDLE_ID" 2>/dev/null || true

echo "Installing on iPhone..."
xcrun devicectl device install app --device "$DEVICE" "$APP_PATH"

echo "Launching..."
xcrun devicectl device process launch --device "$DEVICE" "$BUNDLE_ID" 2>&1 || true

echo ""
echo "Installed. The free provisioning profile expires 7 days from now."
echo "Rerun this script before expiry to re-sign and reinstall."
echo "If iOS blocks the first launch: Settings -> General -> VPN & Device Management"
echo "-> Apple Development: alwinaugustin@gmail.com -> Trust."
