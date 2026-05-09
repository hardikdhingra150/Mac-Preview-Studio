#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/.build/release"
APP_DIR="$ROOT_DIR/dist/MacPreview Studio.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"

swift build -c release --product MacPreviewStudio

rm -rf "$APP_DIR"
mkdir -p "$MACOS_DIR"
cp "$BUILD_DIR/MacPreviewStudio" "$MACOS_DIR/MacPreviewStudio"
cp "$ROOT_DIR/Packaging/MacPreviewStudio-Info.plist" "$CONTENTS_DIR/Info.plist"

echo "Built $APP_DIR"
echo "For App Store upload, create a signed Xcode archive with your Apple Developer team."
