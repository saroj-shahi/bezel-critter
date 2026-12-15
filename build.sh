#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="BezelCritter"
BUNDLE_DIR="$ROOT_DIR/build/${APP_NAME}.app"
CONTENTS_DIR="$BUNDLE_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

CONFIG="release"
INSTALL=false
DMG=false

for arg in "$@"; do
  case "$arg" in
    --debug|debug) CONFIG="debug" ;;
    --release|release) CONFIG="release" ;;
    --install) INSTALL=true ;;
    --dmg) DMG=true ;;
    *)
      echo "Usage: ./build.sh [--debug|--release] [--install] [--dmg]" >&2
      exit 1
      ;;
  esac
done

echo "Building ${APP_NAME} (${CONFIG})..."
cd "$ROOT_DIR"
# shellcheck disable=SC2086
swift build -c "$CONFIG" ${SWIFT_BUILD_FLAGS:-}

BIN_PATH="$ROOT_DIR/.build/${CONFIG}/${APP_NAME}"
if [[ ! -f "$BIN_PATH" ]]; then
  # shellcheck disable=SC2086
  BIN_PATH="$(swift build -c "$CONFIG" ${SWIFT_BUILD_FLAGS:-} --show-bin-path)/${APP_NAME}"
fi

rm -rf "$BUNDLE_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"
cp "$BIN_PATH" "$MACOS_DIR/${APP_NAME}"
chmod +x "$MACOS_DIR/${APP_NAME}"

cp "$ROOT_DIR/Resources/Info.plist" "$CONTENTS_DIR/Info.plist"
if [[ -f "$ROOT_DIR/Resources/AppIcon.icns" ]]; then
  cp "$ROOT_DIR/Resources/AppIcon.icns" "$RESOURCES_DIR/AppIcon.icns"
fi

# Ad-hoc bundle sign so Info.plist and Resources are properly sealed on Apple Silicon
codesign --force --deep --sign - "$BUNDLE_DIR" >/dev/null 2>&1 || true

echo "Bundled: $BUNDLE_DIR"

if [[ "$INSTALL" == true ]]; then
  DEST="/Applications/${APP_NAME}.app"
  rm -rf "$DEST"
  cp -R "$BUNDLE_DIR" "$DEST"
  echo "Installed: $DEST"
fi

if [[ "$DMG" == true ]]; then
  "$ROOT_DIR/scripts/build-dmg.sh" --skip-build
fi
