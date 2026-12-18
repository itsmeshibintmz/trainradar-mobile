#!/usr/bin/env bash
# Package a release device build for personal signing with a sideloading tool.
set -euo pipefail
cd "$(dirname "$0")/.."
app=build/ios/iphoneos/Runner.app
plist="$app/Info.plist"
version=$(awk '/^version:/{print $2}' pubspec.yaml)
name=$(plutil -extract CFBundleShortVersionString raw "$plist")
code=$(plutil -extract CFBundleVersion raw "$plist")
test "$name+$code" = "$version"
test "$(plutil -extract CFBundleIdentifier raw "$plist")" = com.itsmeshibintmz.trainradar
test "$(plutil -extract DTPlatformName raw "$plist")" = iphoneos
test ! -e "$app/embedded.mobileprovision"
test ! -e "$app/Runner.debug.dylib"
test ! -e "$app/_CodeSignature"
for binary in Runner Frameworks/App.framework/App Frameworks/Flutter.framework/Flutter; do
  xcrun lipo -verify_arch arm64 "$app/$binary"
done
out="$PWD/build/releases/v$name"
mkdir -p "$out"
stage=$(mktemp -d "$out/ipa.XXXXXX")
trap 'rm -rf "$stage"' EXIT
mkdir "$stage/Payload"
ditto --norsrc --noextattr "$app" "$stage/Payload/Runner.app"
ipa="TrainRadar-v$name-unsigned.ipa"
(cd "$stage" && zip -qry "$ipa" Payload && unzip -tq "$ipa")
mv "$stage/$ipa" "$out/$ipa"
(cd "$out" && shasum -a 256 "$ipa" > "$ipa.sha256")
echo "Packaged $out/$ipa"
