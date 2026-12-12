#!/bin/zsh
# Builds a release binary and wraps it in Ebb.app (menu bar only, no Dock icon).
set -euo pipefail
cd "${0:A:h}/.."
swift build -c release
app=build/Ebb.app
rm -rf "$app" && mkdir -p "$app/Contents/MacOS"
mkdir -p "$app/Contents/Resources"
cp .build/release/TicUsage "$app/Contents/MacOS/Ebb"
cp assets/claude.svg assets/openai.png "$app/Contents/Resources/"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>me.jordanjakisa.ebb</string>
<key>CFBundleName</key><string>Ebb</string>
<key>CFBundleExecutable</key><string>Ebb</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$app"
echo "Built $app"
