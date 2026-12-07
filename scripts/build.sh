#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
readonly bundle_id='org.noxobscura.CodexMobile'
configured_bundle_id="$(sed -n 's/^bundleID: //p' xtool.yml | tr -d '\r')"
if [[ "$configured_bundle_id" != "$bundle_id" ]]; then
    printf 'Expected bundleID %s in xtool.yml, got %s\n' "$bundle_id" "$configured_bundle_id" >&2
    exit 1
fi
version="${APP_VERSION:-1.0}"
build_number="${APP_BUILD_NUMBER:-${GITHUB_RUN_NUMBER:-1}}"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?$ || ! "$build_number" =~ ^[1-9][0-9]*$ ]]; then
    printf 'Expected a numeric APP_VERSION and a positive APP_BUILD_NUMBER\n' >&2
    exit 1
fi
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
<key>CFBundleIdentifier</key><string>$bundle_id</string>
<key>CFBundleName</key><string>CodexMobile</string>
<key>CFBundleDisplayName</key><string>Codex Mobile</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>$build_number</string>
<key>MinimumOSVersion</key><string>26.0</string>
<key>CFBundleSupportedPlatforms</key><array><string>iPhoneOS</string></array>
<key>LSRequiresIPhoneOS</key><true/>
<key>UIDeviceFamily</key><array><integer>1</integer></array>
<key>UILaunchScreen</key><dict/>
</dict></plist>
PLIST
plutil -lint "$app/Info.plist"
test "$(plutil -extract CFBundleIdentifier raw "$app/Info.plist")" = "$bundle_id"
cd "$out"
ditto -c -k --keepParent Payload CodexMobile.ipa
ditto -c -k --keepParent CodexMobile.dSYM CodexMobile.dSYM.zip
unzip -tq CodexMobile.ipa
xcrun dwarfdump --uuid CodexMobile.dSYM
