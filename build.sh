#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
out="${1:-$PWD/build}"
app="$out/TerminalHere.app"
menu="$app/Contents/PlugIns/TerminalHereMenu.appex"
if [[ -e "$app" || -L "$app" ]]; then
  echo "目标已存在，请指定另一个构建目录。"; exit 1
fi
mkdir -p "$out"
tmp="$(mktemp -d "$out/temp.XXXXXXXX")"
trap 'rm -rf "$tmp"' EXIT
tag="-DTH_BUILD_TAG=\"$(uuidgen | tr A-Z a-z)\""
flags=("$tag" -mmacosx-version-min=14.0 -fobjc-arc -Wall -O2 -framework AppKit -framework Foundation)
plutil -lint App.plist Menu.plist Sandbox.entitlements
xcrun clang "$tag" -fobjc-arc -framework Foundation Tests.m -o "$tmp/tests"
"$tmp/tests"
mkdir -p "$tmp/AppIcon.iconset"
xcrun clang "${flags[@]}" Icon.m -o "$tmp/icon"
"$tmp/icon" "$tmp/AppIcon.iconset"
iconutil -c icns "$tmp/AppIcon.iconset" -o "$tmp/AppIcon.icns"
xcrun clang "${flags[@]}" -framework FinderSync App.m -o "$tmp/TerminalHere"
xcrun clang "${flags[@]}" -framework FinderSync -fapplication-extension -Wl,-e,_NSExtensionMain FinderMenu.m -o "$tmp/TerminalHereMenu"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$menu/Contents/MacOS"
cp App.plist "$app/Contents/Info.plist"
cp Menu.plist "$menu/Contents/Info.plist"
cp "$tmp/AppIcon.icns" "$app/Contents/Resources/"
cp "$tmp/TerminalHere" "$app/Contents/MacOS/"
cp "$tmp/TerminalHereMenu" "$menu/Contents/MacOS/"
codesign --force --sign - --timestamp=none --entitlements Sandbox.entitlements --generate-entitlement-der "$menu"
codesign --force --sign - --timestamp=none --options runtime "$app"
codesign --verify --deep --strict --verbose=2 "$app"
echo "$app"
