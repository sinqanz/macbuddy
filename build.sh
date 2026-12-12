#!/bin/zsh
# Builds MacBuddy.app (universal: Intel + Apple silicon) and dist/MacBuddy-macos.dmg.
set -euo pipefail
cd "$(dirname "$0")"

APP="build/MacBuddy.app"
rm -rf build dist
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" dist

echo "› Compiling"
for arch in x86_64 arm64; do
  swiftc -O -target "$arch-apple-macos13.0" -o "build/MacBuddy-$arch" Sources/*.swift
done
lipo -create build/MacBuddy-x86_64 build/MacBuddy-arm64 -output "$APP/Contents/MacOS/MacBuddy"
cp Resources/Info.plist "$APP/Contents/Info.plist"

echo "› Checking the pixel art"
"$APP/Contents/MacOS/MacBuddy" --check-sprites

echo "› Drawing the app icon"
"$APP/Contents/MacOS/MacBuddy" --render-icon build/icon-1024.png >/dev/null
ICONSET=build/AppIcon.iconset
mkdir -p "$ICONSET"
for s in 16 32 128 256 512; do
  sips -z $s $s build/icon-1024.png --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) build/icon-1024.png --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"

echo "› Signing (ad hoc)"
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"

echo "› Packaging the disk image"
STAGE=build/dmg
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "MacBuddy" -srcfolder "$STAGE" -ov -format UDZO dist/MacBuddy-macos.dmg >/dev/null

echo "✓ dist/MacBuddy-macos.dmg"
