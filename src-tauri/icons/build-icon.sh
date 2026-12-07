#!/bin/sh
# Rebuilds the app icon from icon.svg, the full square artwork (macOS rounds the corners):
# 1. renders AppIcon.icon/Assets/background.png at 1024 px with QuickLook,
# 2. makes the PNG and ICO sizes with `tauri icon` (it also adds android and ios folders, which are removed),
# 3. compiles Assets.car and icon.icns from AppIcon.icon (Icon Composer format) with actool.
# macOS 26 draws a light border around apps that only ship a legacy .icns, so the bundle also
# carries Assets.car, selected by CFBundleIconName in ../Info.plist.
set -e
cd "$(dirname "$0")"
out=$(mktemp -d)
qlmanage -t -s 1024 -o "$out" icon.svg >/dev/null
cp "$out/icon.svg.png" AppIcon.icon/Assets/background.png
(cd ../.. && pnpm tauri icon src-tauri/icons/AppIcon.icon/Assets/background.png >/dev/null)
for generated in android ios; do
  if [ -d "$generated" ]; then rm -r "$generated"; fi
done
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun actool "$PWD/AppIcon.icon" \
  --compile "$out" --app-icon AppIcon --platform macosx --target-device mac \
  --minimum-deployment-target 11.0 --output-partial-info-plist "$out/partial.plist" >/dev/null
cp "$out/Assets.car" Assets.car
cp "$out/AppIcon.icns" icon.icns
rm -r "$out"
echo "Rebuilt the app icon from icon.svg"
