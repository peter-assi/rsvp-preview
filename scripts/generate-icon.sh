#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_SVG="$ROOT_DIR/assets/icon/AppIcon-source.svg"
BUILD_DIR="$ROOT_DIR/build"
MASTER_PNG="$BUILD_DIR/AppIcon-1024.png"
ICONSET_DIR="$BUILD_DIR/AppIcon.iconset"
OUT_ICNS="$ROOT_DIR/assets/icon/AppIcon.icns"

if [[ ! -f "$SRC_SVG" ]]; then
  echo "Missing icon source SVG: $SRC_SVG" >&2
  exit 1
fi

mkdir -p "$BUILD_DIR"
rm -rf "$ICONSET_DIR"
mkdir -p "$ICONSET_DIR"

# Render SVG to 1024px PNG via Quick Look.
qlmanage -t -s 1024 -o "$BUILD_DIR" "$SRC_SVG" >/dev/null
mv "$BUILD_DIR/$(basename "$SRC_SVG").png" "$MASTER_PNG"

make_icon() {
  local size="$1"
  local target="$2"
  sips -z "$size" "$size" "$MASTER_PNG" --out "$ICONSET_DIR/$target" >/dev/null
}

make_icon 16 "icon_16x16.png"
make_icon 32 "icon_16x16@2x.png"
make_icon 32 "icon_32x32.png"
make_icon 64 "icon_32x32@2x.png"
make_icon 128 "icon_128x128.png"
make_icon 256 "icon_128x128@2x.png"
make_icon 256 "icon_256x256.png"
make_icon 512 "icon_256x256@2x.png"
make_icon 512 "icon_512x512.png"
cp "$MASTER_PNG" "$ICONSET_DIR/icon_512x512@2x.png"

iconutil -c icns "$ICONSET_DIR" -o "$OUT_ICNS"

echo "Generated app icon: $OUT_ICNS"
