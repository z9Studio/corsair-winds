#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="CorsairWinds"
APP_VERSION="${APP_VERSION:-0.10.0}"
BUILD_NUMBER="${BUILD_NUMBER:-10}"
UNIVERSAL_BUILD="${UNIVERSAL_BUILD:-0}"
PACKAGE_RELEASE="${PACKAGE_RELEASE:-0}"

for arg in "$@"; do
  case "$arg" in
    --universal) UNIVERSAL_BUILD=1 ;;
    --package) PACKAGE_RELEASE=1 ;;
  esac
done

DIST_DIR="$ROOT_DIR/dist"
APP_BUNDLE="$DIST_DIR/${APP_NAME}.app"
CONTENTS="$APP_BUNDLE/Contents"

cd "$ROOT_DIR"
BUILD_ARGS=(-c release)
if [ "$UNIVERSAL_BUILD" = "1" ]; then
  echo "Building Universal macOS release binary (arm64 + x86_64) v${APP_VERSION}..."
  BUILD_ARGS+=(--arch arm64 --arch x86_64)
else
  echo "Building native macOS release binary v${APP_VERSION}..."
fi

swift build "${BUILD_ARGS[@]}"

BIN_DIR="$(swift build "${BUILD_ARGS[@]}" --show-bin-path)"
BINARY="$BIN_DIR/$APP_NAME"
RESOURCE_BUNDLE="$BIN_DIR/CorsairWinds_CorsairWindsMedia.bundle"

rm -rf "$APP_BUNDLE"
mkdir -p "$CONTENTS/MacOS" "$CONTENTS/Resources"
cp "$BINARY" "$CONTENTS/MacOS/$APP_NAME"
chmod +x "$CONTENTS/MacOS/$APP_NAME"

if [ -d "$RESOURCE_BUNDLE" ]; then
  cp -R "$RESOURCE_BUNDLE" "$CONTENTS/Resources/"
fi

ICON_SRC="$ROOT_DIR/Sources/CorsairWindsMedia/Resources/Art/app_icon.png"
if [ -f "$ICON_SRC" ]; then
  ICONSET_DIR="$DIST_DIR/AppIcon.iconset"
  rm -rf "$ICONSET_DIR"
  swift "$ROOT_DIR/scripts/process_artwork.swift" iconset "$ICON_SRC" "$ICONSET_DIR"
  iconutil -c icns "$ICONSET_DIR" -o "$CONTENTS/Resources/AppIcon.icns"
  rm -rf "$ICONSET_DIR"
fi

cat > "$CONTENTS/Info.plist" << PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleDisplayName</key>
  <string>Corsair Winds: Golden Caribbean</string>
  <key>CFBundleExecutable</key>
  <string>CorsairWinds</string>
  <key>CFBundleIconFile</key>
  <string>AppIcon</string>
  <key>CFBundleIdentifier</key>
  <string>com.z9studio.corsairwinds</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleName</key>
  <string>CorsairWinds</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>${APP_VERSION}</string>
  <key>CFBundleVersion</key>
  <string>${BUILD_NUMBER}</string>
  <key>LSApplicationCategoryType</key>
  <string>public.app-category.strategy-games</string>
  <key>LSMinimumSystemVersion</key>
  <string>14.0</string>
  <key>NSHighResolutionCapable</key>
  <true/>
  <key>NSHumanReadableCopyright</key>
  <string>Copyright © 2026 z9Studio. MIT License.</string>
  <key>NSPrincipalClass</key>
  <string>NSApplication</string>
</dict>
</plist>
PLIST

echo "Applying ad-hoc code signature..."
codesign --force --deep --sign - "$APP_BUNDLE"
codesign --verify --deep --strict "$APP_BUNDLE"
echo "Packaged macOS app at: $APP_BUNDLE (v${APP_VERSION})"

if [ "$PACKAGE_RELEASE" = "1" ]; then
  ARCH_SUFFIX="macOS"
  if [ "$UNIVERSAL_BUILD" = "1" ]; then
    ARCH_SUFFIX="macOS-universal"
  fi
  ZIP_NAME="${APP_NAME}-v${APP_VERSION}-${ARCH_SUFFIX}.zip"
  DMG_NAME="${APP_NAME}-v${APP_VERSION}-${ARCH_SUFFIX}.dmg"
  DMG_STAGE="$DIST_DIR/dmg_stage"

  echo "Packaging release ZIP: $DIST_DIR/$ZIP_NAME"
  rm -f "$DIST_DIR/$ZIP_NAME" "$DIST_DIR/$DMG_NAME" "$DIST_DIR/SHA256SUMS.txt"
  ditto -c -k --sequesterRsrc --keepParent "$APP_BUNDLE" "$DIST_DIR/$ZIP_NAME"

  echo "Packaging release DMG: $DIST_DIR/$DMG_NAME"
  rm -rf "$DMG_STAGE"
  mkdir -p "$DMG_STAGE"
  cp -R "$APP_BUNDLE" "$DMG_STAGE/"
  ln -s /Applications "$DMG_STAGE/Applications"
  hdiutil create \
    -volname "Corsair Winds ${APP_VERSION}" \
    -srcfolder "$DMG_STAGE" \
    -ov \
    -format UDZO \
    "$DIST_DIR/$DMG_NAME" >/dev/null
  rm -rf "$DMG_STAGE"

  (
    cd "$DIST_DIR"
    shasum -a 256 "$DMG_NAME" "$ZIP_NAME" > SHA256SUMS.txt
  )
  echo "Release artifacts ready in $DIST_DIR:"
  cat "$DIST_DIR/SHA256SUMS.txt"
fi
