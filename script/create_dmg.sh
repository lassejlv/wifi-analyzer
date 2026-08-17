#!/usr/bin/env bash
set -euo pipefail

APP_NAME="WiFi Analyzer"
SCHEME="WiFiAnalyzer"
PROJECT="WiFiAnalyzer.xcodeproj"
VOLUME_NAME="WiFi Analyzer"
CONFIGURATION="${CONFIGURATION:-Release}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENTITLEMENTS="$ROOT_DIR/WiFiAnalyzer/WiFiAnalyzer.entitlements"
DERIVED_DATA="$ROOT_DIR/DerivedData"
DIST_DIR="$ROOT_DIR/dist"
BUILD_ARCH="$(uname -m)"
APP_BUNDLE="$DERIVED_DATA/Build/Products/$CONFIGURATION/$APP_NAME.app"
OUTPUT_DMG="${1:-$DIST_DIR/WiFi-Analyzer.dmg}"
STAGING_DIR="$(mktemp -d "${TMPDIR:-/tmp}/wifi-analyzer-dmg.XXXXXX")"

cleanup() {
  rm -rf -- "$STAGING_DIR"
}
trap cleanup EXIT

mkdir -p "$(dirname "$OUTPUT_DMG")"

xcodebuild \
  -project "$ROOT_DIR/$PROJECT" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -destination "platform=macOS,arch=$BUILD_ARCH" \
  -derivedDataPath "$DERIVED_DATA" \
  build

if [[ ! -d "$APP_BUNDLE" ]]; then
  echo "error: app bundle was not created at $APP_BUNDLE" >&2
  exit 1
fi

if [[ -n "${DEVELOPER_ID_APPLICATION:-}" ]]; then
  codesign \
    --force \
    --deep \
    --options runtime \
    --timestamp \
    --entitlements "$ENTITLEMENTS" \
    --sign "$DEVELOPER_ID_APPLICATION" \
    "$APP_BUNDLE"
fi

codesign --verify --deep --strict --verbose=2 "$APP_BUNDLE"

ditto "$APP_BUNDLE" "$STAGING_DIR/$APP_NAME.app"
ln -s /Applications "$STAGING_DIR/Applications"

hdiutil create \
  -volname "$VOLUME_NAME" \
  -srcfolder "$STAGING_DIR" \
  -format UDZO \
  -imagekey zlib-level=9 \
  -ov \
  "$OUTPUT_DMG"

if [[ -n "${DEVELOPER_ID_APPLICATION:-}" ]]; then
  codesign \
    --force \
    --timestamp \
    --sign "$DEVELOPER_ID_APPLICATION" \
    "$OUTPUT_DMG"
  codesign --verify --strict --verbose=2 "$OUTPUT_DMG"
fi

hdiutil verify "$OUTPUT_DMG"

if [[ -n "${NOTARYTOOL_PROFILE:-}" ]]; then
  if [[ -z "${DEVELOPER_ID_APPLICATION:-}" ]]; then
    echo "error: NOTARYTOOL_PROFILE requires DEVELOPER_ID_APPLICATION" >&2
    exit 2
  fi

  xcrun notarytool submit \
    "$OUTPUT_DMG" \
    --keychain-profile "$NOTARYTOOL_PROFILE" \
    --wait
  xcrun stapler staple "$OUTPUT_DMG"
  xcrun stapler validate "$OUTPUT_DMG"
fi

echo "Created $OUTPUT_DMG"
