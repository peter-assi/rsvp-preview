#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
APP_NAME="RSVPPreviewReader"
APP_BUNDLE="$DIST_DIR/${APP_NAME}.app"
BIN_NAME="rsvp-preview-reader"
ICON_ICNS="$ROOT_DIR/assets/icon/AppIcon.icns"
BUILD_STAMP="$(date +%Y%m%d%H%M%S)"

# Ensure stale instances are not kept alive while packaging a new app bundle.
pkill -x "$BIN_NAME" >/dev/null 2>&1 || true
osascript -e "tell application \"$APP_NAME\" to quit" >/dev/null 2>&1 || true

if [[ -x "$ROOT_DIR/scripts/generate-icon.sh" ]]; then
  "$ROOT_DIR/scripts/generate-icon.sh"
fi

pushd "$ROOT_DIR" >/dev/null
swift build -c release
popd >/dev/null

rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

cp "$ROOT_DIR/.build/release/$BIN_NAME" "$APP_BUNDLE/Contents/MacOS/$BIN_NAME"
chmod +x "$APP_BUNDLE/Contents/MacOS/$BIN_NAME"
if [[ -f "$ICON_ICNS" ]]; then
  cp "$ICON_ICNS" "$APP_BUNDLE/Contents/Resources/AppIcon.icns"
fi

cat > "$APP_BUNDLE/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleExecutable</key>
  <string>$BIN_NAME</string>
  <key>CFBundleIdentifier</key>
  <string>local.peter.rsvppreviewreader</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleIconFile</key>
  <string>AppIcon</string>
  <key>CFBundleName</key>
  <string>$APP_NAME</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>0.1.0</string>
  <key>CFBundleVersion</key>
  <string>$BUILD_STAMP</string>
  <key>LSMinimumSystemVersion</key>
  <string>14.0</string>
  <key>NSAppleEventsUsageDescription</key>
  <string>Needed to trigger copy fallback and interact with Preview for local reading automation.</string>
</dict>
</plist>
PLIST

codesign --force --deep --sign - "$APP_BUNDLE" >/dev/null

echo "Packaged app: $APP_BUNDLE"
