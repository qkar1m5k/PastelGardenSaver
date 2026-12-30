#!/bin/zsh
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUNDLE_NAME="PastelGarden.saver"
BUILD_DIR="$PROJECT_DIR/build"
BUNDLE_DIR="$BUILD_DIR/$BUNDLE_NAME"
MACOS_DIR="$BUNDLE_DIR/Contents/MacOS"
RESOURCES_DIR="$BUNDLE_DIR/Contents/Resources"
INSTALL_DIR="$HOME/Library/Screen Savers"

SOURCES=(
    "$PROJECT_DIR/Sources/PastelPalette.swift"
    "$PROJECT_DIR/Sources/SaverSettings.swift"
    "$PROJECT_DIR/Sources/ASCIIGenerator.swift"
    "$PROJECT_DIR/Sources/ASCIIGenerator+NewYear.swift"
    "$PROJECT_DIR/Sources/ConfigureSheetController.swift"
    "$PROJECT_DIR/Sources/PastelGardenView.swift"
)

rm -rf "$BUNDLE_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

compile_arch() {
    local arch="$1"
    local out="$2"
    swiftc \
        -O \
        -target "${arch}-apple-macosx12.0" \
        -parse-as-library \
        -emit-library \
        -Xlinker -bundle \
        -module-name PastelGarden \
        -framework Cocoa \
        -framework ScreenSaver \
        -o "$out" \
        "${SOURCES[@]}"
}

if [[ "${1:-}" == "--universal" || "${1:-}" == "--release" ]]; then
    ARM_BIN="$BUILD_DIR/PastelGarden-arm64"
    X86_BIN="$BUILD_DIR/PastelGarden-x86_64"
    compile_arch "arm64" "$ARM_BIN"
    compile_arch "x86_64" "$X86_BIN"
    lipo -create "$ARM_BIN" "$X86_BIN" -output "$MACOS_DIR/PastelGarden"
    rm -f "$ARM_BIN" "$X86_BIN"
    echo "Built Universal binary (arm64 + x86_64)"
else
    HOST_ARCH="$(uname -m)"
    compile_arch "$HOST_ARCH" "$MACOS_DIR/PastelGarden"
    echo "Built native binary ($HOST_ARCH)"
fi

cp "$PROJECT_DIR/Info.plist" "$BUNDLE_DIR/Contents/Info.plist"
codesign --force --deep --sign - "$BUNDLE_DIR"

if [[ "${1:-}" == "--release" ]]; then
    STAGE_DIR="$BUILD_DIR/release-stage"
    ZIP_PATH="$BUILD_DIR/PastelGarden-macOS-Universal.zip"
    rm -rf "$STAGE_DIR" "$ZIP_PATH"
    mkdir -p "$STAGE_DIR"
    cp -R "$BUNDLE_DIR" "$STAGE_DIR/$BUNDLE_NAME"
    cp "$PROJECT_DIR/install.sh" "$STAGE_DIR/Install PastelGarden.command"
    chmod +x "$STAGE_DIR/Install PastelGarden.command"
    (cd "$STAGE_DIR" && ditto -c -k --sequesterRsrc --keepParent . "$ZIP_PATH")
    rm -rf "$STAGE_DIR"
    echo "Created release archive: $ZIP_PATH"
fi

mkdir -p "$INSTALL_DIR"
rm -rf "$INSTALL_DIR/$BUNDLE_NAME"
cp -R "$BUNDLE_DIR" "$INSTALL_DIR/$BUNDLE_NAME"
xattr -dr com.apple.quarantine "$INSTALL_DIR/$BUNDLE_NAME" 2>/dev/null || true

echo "Built and installed: $INSTALL_DIR/$BUNDLE_NAME"
