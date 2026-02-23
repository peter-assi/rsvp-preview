#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

swift build

# Keep the app bundle in sync for users who launch the .app after build.
"$ROOT_DIR/scripts/package.sh"

echo "Build complete. App bundle refreshed at: $ROOT_DIR/dist/RSVPPreviewReader.app"
