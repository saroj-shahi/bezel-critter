#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Resources/Info.plist)"
RELEASE_DIR="$ROOT_DIR/build/release"
ZIP_NAME="BezelCritter-${VERSION}.zip"
ZIP_PATH="$RELEASE_DIR/$ZIP_NAME"
SHA_PATH="${ZIP_PATH}.sha256"

PUBLISH=false
for arg in "$@"; do
  case "$arg" in
    --publish) PUBLISH=true ;;
    *)
      echo "Usage: scripts/release.sh [--publish]" >&2
      exit 1
      ;;
  esac
done

./build.sh --release

rm -rf "$RELEASE_DIR"
mkdir -p "$RELEASE_DIR"

ditto -c -k --sequesterRsrc --keepParent "$ROOT_DIR/build/BezelCritter.app" "$ZIP_PATH"
shasum -a 256 "$ZIP_PATH" | awk '{print $1 "  " "'"$ZIP_NAME"'"}' > "$SHA_PATH"

echo "Built release archive:"
echo "  $ZIP_PATH"
echo "  $SHA_PATH"
cat "$SHA_PATH"

if [[ "$PUBLISH" == true ]]; then
  TAG="v${VERSION}"
  echo "Publishing GitHub release ${TAG}..."
  gh release create "$TAG" "$ZIP_PATH" "$SHA_PATH" \
    --title "Bezel Critter ${TAG}" \
    --generate-notes
fi
