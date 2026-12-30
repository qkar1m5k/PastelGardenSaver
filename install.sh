#!/bin/zsh
set -euo pipefail

REPO="qkar1m5k/PastelGardenSaver"
BUNDLE_NAME="PastelGarden.saver"
ASSET_NAME="PastelGarden-macOS-Universal.zip"
INSTALL_DIR="$HOME/Library/Screen Savers"
TARGET_PATH="$INSTALL_DIR/$BUNDLE_NAME"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOCAL_BUNDLE="$SCRIPT_DIR/$BUNDLE_NAME"

echo "Installing PastelGarden Screen Saver..."

mkdir -p "$INSTALL_DIR"

if [[ -d "$LOCAL_BUNDLE" ]]; then
    rm -rf "$TARGET_PATH"
    cp -R "$LOCAL_BUNDLE" "$TARGET_PATH"
else
    TMP_DIR="$(mktemp -d)"
    trap 'rm -rf "$TMP_DIR"' EXIT
    DOWNLOAD_URL="https://github.com/$REPO/releases/latest/download/$ASSET_NAME"
    echo "Downloading latest release from $DOWNLOAD_URL..."
    curl -fsSL "$DOWNLOAD_URL" -o "$TMP_DIR/$ASSET_NAME"
    ditto -x -k "$TMP_DIR/$ASSET_NAME" "$TMP_DIR/extracted"

    FOUND_BUNDLE="$(find "$TMP_DIR/extracted" -maxdepth 3 -name "$BUNDLE_NAME" -type d | head -n 1)"
    if [[ -z "$FOUND_BUNDLE" ]]; then
        echo "Error: $BUNDLE_NAME not found in release archive." >&2
        exit 1
    fi
    rm -rf "$TARGET_PATH"
    cp -R "$FOUND_BUNDLE" "$TARGET_PATH"
fi

xattr -dr com.apple.quarantine "$TARGET_PATH" 2>/dev/null || true
codesign --force --deep --sign - "$TARGET_PATH"

echo "Installed: $TARGET_PATH"
echo "Opening Screen Saver settings..."
open "x-apple.systempreferences:com.apple.ScreenSaver-Settings.extension" 2>/dev/null || open -a "System Settings" 2>/dev/null || true
