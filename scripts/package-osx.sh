#!/bin/bash
# v2block: stop at the first command that fails, so that no package goes out without a file
set -e

Arch="$1"
OutputPath="$2"
Version="$3"

# v2block: a wget that tries again, and gets by git what raw.githubusercontent.com refuses
source "$(dirname "$0")/github-download.sh"

FileName="v2rayN-${Arch}.zip"
wget -nv -O $FileName "https://github.com/2dust/v2rayN-core-bin/raw/refs/heads/master/$FileName"
7z x $FileName
cp -rf v2rayN-${Arch}/* $OutputPath

# v2block: bundle patterniha/Xray-core instead of the upstream core shipped in v2rayN-core-bin
case "$Arch" in
  macos-64)    XrayAsset="Xray-macos-64.zip" ;;
  macos-arm64) XrayAsset="Xray-macos-arm64-v8a.zip" ;;
esac
wget -nv -O xray-core.zip "https://github.com/patterniha/Xray-core/releases/latest/download/$XrayAsset"
7z x -y -oxray-core xray-core.zip
mkdir -p "$OutputPath/bin/xray"
cp -f xray-core/xray "$OutputPath/bin/xray/xray"
chmod +x "$OutputPath/bin/xray/xray"

# v2block: bundle patterniha/Aether in bin/aether and Psiphon's server list in bin (package-aether.sh); a failed checksum
# or signature check fails the package, so a broken or foreign download never ships
bash "$(cd "$(dirname "$0")" && pwd)/package-aether.sh" "$Arch" "$OutputPath/bin" || exit 1

# v2block: bundle FDeghy geo files and Iran rule-sets
wget -nv -O "$OutputPath/bin/geosite.dat" "https://github.com/FDeghy/Iran-v2ray-rules/releases/latest/download/geosite.dat"
wget -nv -O "$OutputPath/bin/geoip.dat" "https://github.com/FDeghy/Iran-v2ray-rules/releases/latest/download/geoip.dat"
mkdir -p "$OutputPath/bin/srss"
wget -nv -O "$OutputPath/bin/srss/geosite-category-ir.srs" "https://raw.githubusercontent.com/chocolate4u/Iran-sing-box-rules/rule-set/geosite-category-ir.srs"
wget -nv -O "$OutputPath/bin/srss/geoip-ir.srs" "https://raw.githubusercontent.com/chocolate4u/Iran-sing-box-rules/rule-set/geoip-ir.srs"

PackagePath="v2rayN-Package-${Arch}"
mkdir -p "$PackagePath/v2block.app/Contents/Resources"
cp -rf "$OutputPath" "$PackagePath/v2block.app/Contents/MacOS"
cp -f "$PackagePath/v2block.app/Contents/MacOS/v2rayN.icns" "$PackagePath/v2block.app/Contents/Resources/AppIcon.icns"
echo "When this file exists, app will not store configs under this folder" > "$PackagePath/v2block.app/Contents/MacOS/NotStoreConfigHere.txt"
chmod +x "$PackagePath/v2block.app/Contents/MacOS/v2block"

cat >"$PackagePath/v2block.app/Contents/Info.plist" <<-EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleLocalizations</key>
  <array>
    <string>zh-Hans</string>
    <string>zh-Hant</string>
    <string>en</string>
    <string>fa</string>
    <string>fr</string>
    <string>ru</string>
    <string>hu</string>
  </array>
  <key>CFBundleDisplayName</key>
  <string>v2block</string>
  <key>CFBundleExecutable</key>
  <string>v2block</string>
  <key>CFBundleIconFile</key>
  <string>AppIcon</string>
  <key>CFBundleIconName</key>
  <string>AppIcon</string>
  <key>CFBundleIdentifier</key>
  <string>v7vc.v2block</string>
  <key>CFBundleName</key>
  <string>v2block</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>${Version}</string>
  <key>CSResourcesFileMapped</key>
  <true/>
  <key>NSHighResolutionCapable</key>
  <true/>
  <key>NSLocalNetworkUsageDescription</key>
  <string>v2block needs local network access to connect to devices and services on your network, such as a self-hosted subscription server, router, or NAS.</string>
  <key>LSMinimumSystemVersion</key>
  <string>13.6</string>
</dict>
</plist>
EOF

# v2block: 8 tries instead of 5 to unmount the disk image, as an Intel Mac can keep it busy for a while
create-dmg \
    --volname "v2block Installer" \
    --window-size 700 420 \
    --icon-size 100 \
    --icon "v2block.app" 160 185 \
    --hide-extension "v2block.app" \
    --app-drop-link 500 185 \
    --hdiutil-retries 8 \
    "v2block-${Arch}.dmg" \
    "$PackagePath/v2block.app"
