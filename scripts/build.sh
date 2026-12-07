#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
out="$PWD/build"
app="$out/Payload/CodexMobile.app"
mkdir -p "$app"
sdk="$(xcrun --sdk iphoneos --show-sdk-path)"
xcrun --sdk iphoneos swiftc -sdk "$sdk" -target arm64-apple-ios26.0 -g -parse-as-library Sources/*.swift -o "$app/CodexMobile"
xcrun dsymutil "$app/CodexMobile" -o "$out/CodexMobile.dSYM"
cat > "$app/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>CodexMobile</string>
<key>CFBundleIdentifier</key><string>org.noxobscura.CodexMobile</string>
<key>CFBundleName</key><string>CodexMobile</string>
<key>CFBundleDisplayName</key><string>Codex Mobile</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>CFBundleVersion</key><string>${GITHUB_RUN_NUMBER:-1}</string>
<key>MinimumOSVersion</key><string>26.0</string>
<key>CFBundleSupportedPlatforms</key><array><string>iPhoneOS</string></array>
<key>LSRequiresIPhoneOS</key><true/>
<key>UIDeviceFamily</key><array><integer>1</integer></array>
<key>UILaunchScreen</key><dict/>
</dict></plist>
PLIST
plutil -lint "$app/Info.plist"
cd "$out"
ditto -c -k --keepParent Payload CodexMobile.ipa
ditto -c -k --keepParent CodexMobile.dSYM CodexMobile.dSYM.zip
unzip -tq CodexMobile.ipa
xcrun dwarfdump --uuid CodexMobile.dSYM
