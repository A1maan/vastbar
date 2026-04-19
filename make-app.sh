#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="VastBar"
APP_BUNDLE="$SCRIPT_DIR/$APP_NAME.app"

echo "Building $APP_NAME..."
cd "$SCRIPT_DIR"
swift build -c release

BINARY="$SCRIPT_DIR/.build/arm64-apple-macosx/release/$APP_NAME"
if [ ! -f "$BINARY" ]; then
    BINARY="$SCRIPT_DIR/.build/release/$APP_NAME"
fi

echo "Assembling $APP_NAME.app..."
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

cp "$BINARY" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
cp "$SCRIPT_DIR/Sources/VastBar/Info.plist" "$APP_BUNDLE/Contents/Info.plist"

# App icon
cp "$SCRIPT_DIR/Sources/VastBar/Assets/AppIcon.icns" "$APP_BUNDLE/Contents/Resources/AppIcon.icns"

# Menu bar template icons (loaded at runtime via NSImage(named:))
cp "$SCRIPT_DIR/Sources/VastBar/Assets/vastbar_menuicon.png"    "$APP_BUNDLE/Contents/Resources/vastbar_menuicon.png"
cp "$SCRIPT_DIR/Sources/VastBar/Assets/vastbar_menuicon@2x.png" "$APP_BUNDLE/Contents/Resources/vastbar_menuicon@2x.png"

echo "Done → $APP_BUNDLE"
echo "You can now open it with: open '$APP_BUNDLE'"
