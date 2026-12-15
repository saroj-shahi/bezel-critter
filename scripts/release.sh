#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Resources/Info.plist)"
APP_PATH="$ROOT_DIR/build/BezelCritter.app"
RELEASE_DIR="$ROOT_DIR/build/release"
DMG_NAME="BezelCritter-${VERSION}.dmg"
DMG_PATH="$RELEASE_DIR/$DMG_NAME"
DMG_SHA_PATH="${DMG_PATH}.sha256"
ZIP_NAME="BezelCritter-${VERSION}.zip"
ZIP_PATH="$RELEASE_DIR/$ZIP_NAME"
ZIP_SHA_PATH="${ZIP_PATH}.sha256"

PUBLISH=false
for arg in "$@"; do
  case "$arg" in
    --publish) PUBLISH=true ;;
    *)
      echo "Usage: scripts/release.sh [--publish]" >&2
      echo "Optional env vars:" >&2
      echo "  SIGN_IDENTITY   Developer ID Application signing identity" >&2
      echo "  NOTARY_PROFILE  xcrun notarytool keychain profile name" >&2
      exit 1
      ;;
  esac
done

./build.sh --release

if [[ -n "${SIGN_IDENTITY:-}" ]]; then
  echo "Signing ${APP_PATH} with ${SIGN_IDENTITY}..."
  codesign --force --deep --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP_PATH"
  codesign --verify --deep --strict "$APP_PATH"
fi

rm -rf "$RELEASE_DIR"
mkdir -p "$RELEASE_DIR"

ditto -c -k --sequesterRsrc --keepParent "$APP_PATH" "$ZIP_PATH"

if [[ -n "${SIGN_IDENTITY:-}" && -n "${NOTARY_PROFILE:-}" ]]; then
  echo "Submitting ${ZIP_NAME} for notarization (profile: ${NOTARY_PROFILE})..."
  xcrun notarytool submit "$ZIP_PATH" --keychain-profile "$NOTARY_PROFILE" --wait
  echo "Stapling notarization ticket to ${APP_PATH}..."
  xcrun stapler staple "$APP_PATH"
  rm -f "$ZIP_PATH"
  ditto -c -k --sequesterRsrc --keepParent "$APP_PATH" "$ZIP_PATH"
fi

"$ROOT_DIR/scripts/build-dmg.sh" --skip-build --app "$APP_PATH" --output "$DMG_PATH"

if [[ -n "${SIGN_IDENTITY:-}" ]]; then
  echo "Signing ${DMG_PATH} with ${SIGN_IDENTITY}..."
  codesign --force --timestamp --sign "$SIGN_IDENTITY" "$DMG_PATH"
  codesign --verify --strict "$DMG_PATH"
fi

if [[ -n "${SIGN_IDENTITY:-}" && -n "${NOTARY_PROFILE:-}" ]]; then
  echo "Submitting ${DMG_NAME} for notarization (profile: ${NOTARY_PROFILE})..."
  xcrun notarytool submit "$DMG_PATH" --keychain-profile "$NOTARY_PROFILE" --wait
  echo "Stapling notarization ticket to ${DMG_PATH}..."
  xcrun stapler staple "$DMG_PATH"
fi

DMG_SHA256="$(shasum -a 256 "$DMG_PATH" | awk '{print $1}')"
echo "${DMG_SHA256}  ${DMG_NAME}" > "$DMG_SHA_PATH"

ZIP_SHA256="$(shasum -a 256 "$ZIP_PATH" | awk '{print $1}')"
echo "${ZIP_SHA256}  ${ZIP_NAME}" > "$ZIP_SHA_PATH"

echo "Built release artifacts:"
echo "  $DMG_PATH"
echo "  $DMG_SHA_PATH"
echo "  $ZIP_PATH"
echo "  $ZIP_SHA_PATH"
cat "$DMG_SHA_PATH"
cat "$ZIP_SHA_PATH"

if [[ "$PUBLISH" == true ]]; then
  TAG="v${VERSION}"
  echo "Publishing GitHub release ${TAG}..."
  gh release create "$TAG" "$DMG_PATH" "$DMG_SHA_PATH" "$ZIP_PATH" "$ZIP_SHA_PATH" \
    --title "Bezel Critter ${TAG}" \
    --generate-notes
fi
