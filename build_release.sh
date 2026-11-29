#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

APP_NAME="AppCloser"
APP_BUNDLE="${APP_NAME}.app"
APP_CONTENTS="${APP_BUNDLE}/Contents"
APP_MACOS="${APP_CONTENTS}/MacOS"
APP_RESOURCES="${APP_CONTENTS}/Resources"

echo "Building release..."
swift build -c release
BUILD_DIR="$(swift build -c release --show-bin-path)"

echo "Creating .app bundle..."
mkdir -p "$APP_MACOS" "$APP_RESOURCES"
cp "$BUILD_DIR/$APP_NAME" "$APP_MACOS/"
cp "Info.plist" "$APP_CONTENTS/"
cp "AppIcon.icns" "$APP_RESOURCES/"
codesign --force --sign - "$APP_BUNDLE"
echo "Built $(pwd)/$APP_BUNDLE"

if [[ -t 0 ]] && read -r -p "Copy to /Applications? [y/N] " choice; then
	if [[ "$choice" =~ ^[Yy]$ ]]; then
		cp -R "$APP_BUNDLE" /Applications/
		echo "Installed to /Applications"
	fi
fi
