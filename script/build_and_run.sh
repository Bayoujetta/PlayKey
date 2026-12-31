#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
mode=${1:-run}
name=PlayKey
id=com.ttdev.playkey
flags=(-O)
identity="Developer ID Application: Tracy Thomas (5A44865843)"
timestamp=--timestamp
case "$mode" in
  --test)
    swiftc -D TESTING PlayKey/AppDelegate.swift Tests/ModeTests.swift -o build/tests
    exec build/tests ;;
  --missing-spotify)
    name=PlayKeyMissing
    id+=.missing
    flags+=(-D MISSING_SPOTIFY)
    identity=-
    timestamp=--timestamp=none ;;
  run|--verify)
    if pgrep -x noTunes >/dev/null; then echo "Quit noTunes before running PlayKey."; exit 1; fi
    if pgrep -x PlayKey >/dev/null; then
      osascript -e 'quit app id "com.ttdev.playkey"'
      sleep 1
    fi ;;
  --build) ;;
  *) echo "Use --build, --test, --verify or --missing-spotify"; exit 2 ;;
esac
app="$PWD/build/$name.app"
contents="$app/Contents"
resources="$contents/Resources"
mkdir -p "$contents/MacOS" "$resources" build/AppIcon.iconset
swiftc -parse-as-library -swift-version 5 -target "$(uname -m)-apple-macosx13.0" "${flags[@]}" PlayKey/AppDelegate.swift -o "$contents/MacOS/$name"
sed -e "s/\$(EXECUTABLE_NAME)/$name/g" -e "s/\$(PRODUCT_NAME)/$name/g" \
    -e "s/\$(PRODUCT_BUNDLE_IDENTIFIER)/$id/g" -e 's/$(MARKETING_VERSION)/1.0.0/g' \
    -e 's/$(MACOSX_DEPLOYMENT_TARGET)/13.0/g' PlayKey/Info.plist > "$contents/Info.plist"
plutil -replace CFBundleIconFile -string AppIcon.icns "$contents/Info.plist"
cp PlayKey/Assets.xcassets/*.imageset/*.png "$resources/"
for image in PlayKey/Assets.xcassets/AppIcon.appiconset/*.png; do
  size=${image##*-}
  cp "$image" "build/AppIcon.iconset/icon_${size%%[.@]*}x$size"
done
iconutil -c icns build/AppIcon.iconset -o "$resources/AppIcon.icns"
codesign --force --entitlements PlayKey/PlayKey.entitlements --options runtime "$timestamp" --sign "$identity" "$app"
codesign --verify --strict --verbose "$app"
case "$mode" in
  run|--verify) open "$app" ;;
esac
if [[ $mode == --verify ]]; then sleep 1; pgrep -x PlayKey; fi
