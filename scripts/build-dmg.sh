#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$ROOT_DIR/Resources/Info.plist")"
APP_PATH="$ROOT_DIR/build/BezelCritter.app"
OUTPUT_PATH="$ROOT_DIR/build/release/BezelCritter-${VERSION}.dmg"
VOLUME_NAME="Bezel Critter"
BACKDROP_PATH="$ROOT_DIR/branding/dmg/release.png"
ICON_PATH="$ROOT_DIR/Resources/AppIcon.icns"

SKIP_BUILD=false
FINDER_LAYOUT=true

usage() {
  echo "Usage: scripts/build-dmg.sh [--app <path>] [--output <path>] [--skip-build] [--no-finder-layout]" >&2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --app)
      [[ $# -ge 2 ]] || { usage; exit 1; }
      APP_PATH="$2"
      shift 2
      ;;
    --output)
      [[ $# -ge 2 ]] || { usage; exit 1; }
      OUTPUT_PATH="$2"
      shift 2
      ;;
    --skip-build)
      SKIP_BUILD=true
      shift
      ;;
    --no-finder-layout)
      FINDER_LAYOUT=false
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      usage
      exit 1
      ;;
  esac
done

if [[ "$SKIP_BUILD" == false ]]; then
  "$ROOT_DIR/build.sh" --release
fi

if [[ ! -d "$APP_PATH" ]]; then
  echo "Error: App bundle not found at $APP_PATH" >&2
  exit 1
fi

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/bezel-critter-dmg.XXXXXX")"
STAGE_DIR="$TMP_DIR/stage"
RW_DMG="$TMP_DIR/rw.dmg"
DEVICE=""

cleanup() {
  if [[ -n "$DEVICE" ]]; then
    hdiutil detach "$DEVICE" -quiet 2>/dev/null || hdiutil detach -force "$DEVICE" -quiet 2>/dev/null || true
    DEVICE=""
  fi
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

mkdir -p "$STAGE_DIR"
ditto "$APP_PATH" "$STAGE_DIR/BezelCritter.app"
ln -s /Applications "$STAGE_DIR/Applications"

HAS_BACKDROP=false
if [[ -f "$BACKDROP_PATH" ]]; then
  mkdir -p "$STAGE_DIR/.background"
  cp "$BACKDROP_PATH" "$STAGE_DIR/.background/release.png"
  HAS_BACKDROP=true
fi

STAGE_MB="$(du -sm "$STAGE_DIR" | awk '{print $1}')"
SIZE_MB=$((STAGE_MB + 32))

echo "Creating temporary writable DMG (${SIZE_MB} MB)..."
hdiutil create \
  -srcfolder "$STAGE_DIR" \
  -volname "$VOLUME_NAME" \
  -fs HFS+ \
  -fsargs "-c c=64,a=16,e=16" \
  -format UDRW \
  -size "${SIZE_MB}m" \
  "$RW_DMG" >/dev/null

ATTACH_OUT="$(hdiutil attach -readwrite -noverify -noautoopen "$RW_DMG")"
DEVICE="$(echo "$ATTACH_OUT" | awk '/^\/dev\// {print $1; exit}')"
MOUNT_POINT="$(echo "$ATTACH_OUT" | awk -F'\t' '/\/Volumes\// {print $NF; exit}')"

if [[ -z "$DEVICE" || -z "$MOUNT_POINT" ]]; then
  echo "Error: Failed to attach writable DMG ($RW_DMG)" >&2
  exit 1
fi

MOUNTED_NAME="$(basename "$MOUNT_POINT")"

if [[ "$HAS_BACKDROP" == true ]]; then
  chflags hidden "$MOUNT_POINT/.background" 2>/dev/null || true
fi

if [[ "$FINDER_LAYOUT" == true && -z "${CI:-}" ]]; then
  echo "Configuring Finder DMG window layout..."
  if ! osascript <<EOF
tell application "Finder"
  tell disk "$MOUNTED_NAME"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    set the bounds of container window to {200, 120, 860, 548}
    set viewOptions to the icon view options of container window
    set arrangement of viewOptions to not arranged
    set icon size of viewOptions to 112
    set text size of viewOptions to 13
    $(if [[ "$HAS_BACKDROP" == true ]]; then echo 'set background picture of viewOptions to file ".background:release.png"'; fi)
    set position of item "BezelCritter.app" of container window to {175, 190}
    set position of item "Applications" of container window to {485, 190}
    update without registering applications
    delay 1
    close
  end tell
end tell
EOF
  then
    echo "Warning: Finder layout customization skipped (no GUI session or Automation permission)." >&2
  fi
fi

# Copy and bless the volume icon after Finder layout so Finder does not strip it on update
if [[ -f "$ICON_PATH" ]]; then
  cp "$ICON_PATH" "$MOUNT_POINT/.VolumeIcon.icns"
  if command -v SetFile >/dev/null 2>&1; then
    SetFile -c icnC "$MOUNT_POINT/.VolumeIcon.icns" || true
    SetFile -a C "$MOUNT_POINT" || true
  fi
fi

sync

DETACHED=false
for _ in 1 2 3; do
  if hdiutil detach "$DEVICE" >/dev/null 2>&1; then
    DETACHED=true
    break
  fi
  sleep 1
done

if [[ "$DETACHED" == false ]]; then
  hdiutil detach -force "$DEVICE" >/dev/null
fi
DEVICE=""

mkdir -p "$(dirname "$OUTPUT_PATH")"
rm -f "$OUTPUT_PATH"

echo "Compressing DMG to $OUTPUT_PATH..."
hdiutil convert "$RW_DMG" -format UDZO -imagekey zlib-level=9 -o "$OUTPUT_PATH" >/dev/null

DMG_SIZE="$(du -sh "$OUTPUT_PATH" | awk '{print $1}')"
echo "Built DMG: $OUTPUT_PATH ($DMG_SIZE)"
