#!/bin/sh
set -eu

cd "$(dirname "$0")"
swift build -c release

app="dist/Redragon Battery.app"
mkdir -p "$app/Contents/MacOS"
cp .build/release/RedragonBattery "$app/Contents/MacOS/RedragonBattery"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Redragon Battery</string>
  <key>CFBundleDisplayName</key><string>Redragon Battery</string>
  <key>CFBundleIdentifier</key><string>local.redragon.battery</string>
  <key>CFBundleExecutable</key><string>RedragonBattery</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>CFBundleShortVersionString</key><string>0.1</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$app"
echo "Built $app"
