#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Library/Developer/CommandLineTools}"
profile=release
if [[ ${1:-} == --debug ]]; then
  profile=debug
  CARGO_PROFILE_DEV_DEBUG=0 cargo build --locked --bin quant-linux
else
  cargo build --release --locked --bin quant-linux
fi
mkdir -p dist
stage=$(mktemp -d)
app="$stage/Toolz.app"
mkdir -p "$app/Contents/"{MacOS,Resources}
cp "target/$profile/quant-linux" "$app/Contents/MacOS/Toolz"
cp LICENSE THIRD_PARTY.md "$app/Contents/Resources/"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Toolz</string>
<key>CFBundleIdentifier</key><string>io.github.ycai06.toolz</string>
<key>CFBundleShortVersionString</key><string>1.24.1</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleExecutable</key><string>Toolz</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleIconFile</key><string>Toolz.icns</string>
<key>NSHighResolutionCapable</key><true/>
<key>NSMicrophoneUsageDescription</key><string>Record narration when you choose to use the microphone.</string>
<key>NSLocalNetworkUsageDescription</key><string>Connect to your phone for local transfers.</string>
</dict></plist>
PLIST
sips -s format icns icon.ico --out "$app/Contents/Resources/Toolz.icns"
plutil -lint "$app/Contents/Info.plist"
xattr -cr "$app"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
"$app/Contents/MacOS/Toolz" --check-package
# Keep the signed bundle outside synced folders until archived.
ditto -c -k --keepParent --norsrc "$app" dist/Toolz-macOS.zip
echo "Verified app: $app"
