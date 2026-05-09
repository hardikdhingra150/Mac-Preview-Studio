#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/.build/release"
APP_DIR="$ROOT_DIR/dist/MacPreview Studio.app"
ZIP_PATH="$ROOT_DIR/dist/MacPreview-Studio-macOS.zip"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

swift build -c release --product MacPreviewStudio

rm -rf "$APP_DIR"
rm -f "$ZIP_PATH"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"
cp "$BUILD_DIR/MacPreviewStudio" "$MACOS_DIR/MacPreviewStudio"
cp "$ROOT_DIR/Packaging/MacPreviewStudio-Info.plist" "$CONTENTS_DIR/Info.plist"
codesign --force --deep --sign - "$APP_DIR"

echo "Built $APP_DIR"
(
  cd "$ROOT_DIR/dist"
  ditto -c -k --sequesterRsrc --keepParent "MacPreview Studio.app" "MacPreview-Studio-macOS.zip"
)
echo "Packaged $ZIP_PATH"
echo "For App Store upload, create a signed Xcode archive with your Apple Developer team."
