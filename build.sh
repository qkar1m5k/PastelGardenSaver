#!/bin/zsh
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUNDLE_NAME="PastelGarden.saver"
BUILD_DIR="$PROJECT_DIR/build"
BUNDLE_DIR="$BUILD_DIR/$BUNDLE_NAME"
MACOS_DIR="$BUNDLE_DIR/Contents/MacOS"
RESOURCES_DIR="$BUNDLE_DIR/Contents/Resources"
INSTALL_DIR="$HOME/Library/Screen Savers"

rm -rf "$BUNDLE_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

swiftc \
    -O \
    -parse-as-library \
    -emit-library \
    -Xlinker -bundle \
    -module-name PastelGarden \
    -framework Cocoa \
    -framework ScreenSaver \
    -o "$MACOS_DIR/PastelGarden" \
    "$PROJECT_DIR/Sources/PastelPalette.swift" \
    "$PROJECT_DIR/Sources/SaverSettings.swift" \
    "$PROJECT_DIR/Sources/ASCIIGenerator.swift" \
    "$PROJECT_DIR/Sources/ConfigureSheetController.swift" \
    "$PROJECT_DIR/Sources/PastelGardenView.swift"

cp "$PROJECT_DIR/Info.plist" "$BUNDLE_DIR/Contents/Info.plist"
codesign --force --deep --sign - "$BUNDLE_DIR"

mkdir -p "$INSTALL_DIR"
rm -rf "$INSTALL_DIR/$BUNDLE_NAME"
cp -R "$BUNDLE_DIR" "$INSTALL_DIR/$BUNDLE_NAME"

echo "Built and installed: $INSTALL_DIR/$BUNDLE_NAME"
