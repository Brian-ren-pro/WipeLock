#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="$ROOT_DIR/build/WipeLock.app"
STAGING_DIR="$ROOT_DIR/build/dmg-root"
DMG_PATH="$ROOT_DIR/build/WipeLock.dmg"

"$ROOT_DIR/scripts/build-app-bundle.sh"

rm -rf "$STAGING_DIR" "$DMG_PATH"
mkdir -p "$STAGING_DIR"

cp -R "$APP_DIR" "$STAGING_DIR/WipeLock.app"
ln -s /Applications "$STAGING_DIR/Applications"

hdiutil create \
    -volname "WipeLock" \
    -srcfolder "$STAGING_DIR" \
    -ov \
    -format UDZO \
    "$DMG_PATH"

echo "Built $DMG_PATH"
