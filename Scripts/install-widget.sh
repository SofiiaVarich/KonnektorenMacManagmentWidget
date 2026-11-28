#!/bin/sh
set -eu
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
cd "$(dirname "$0")/.."
xcrun swift build
bin=$(xcrun swift build --show-bin-path)
stage=$(mktemp -d "$PWD/.build/widget.XXXXXX")
trap 'rm -rf "$stage"' EXIT
app="$stage/Konnektoren.app"
ext="$app/Contents/PlugIns/KonnektorenWidget.appex"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$app/Contents/PlugIns"
cp "$bin/KonnektorenDashboard" "$app/Contents/MacOS/"
ditto "$bin/KonnektorenDashboard_KonnektorenDashboard.bundle" "$app/Contents/Resources/KonnektorenDashboard_KonnektorenDashboard.bundle"
python3 Scripts/widget-project.py "$PWD" "$stage/Widget.xcodeproj"
xcrun xcodebuild -project "$stage/Widget.xcodeproj" -target KonnektorenWidget \
    CONFIGURATION_BUILD_DIR="$stage/products" SYMROOT="$stage/build" -quiet build
ditto "$stage/products/KonnektorenWidget.appex" "$ext"
python3 - "$app" "$ext" "$stage" "$(xcrun --sdk macosx --show-sdk-version)" <<'PY'
import pathlib, plistlib, sys
app, ext, stage = map(pathlib.Path, sys.argv[1:4])
sdk_version = sys.argv[4]
base = dict(CFBundleName='Konnektoren', CFBundleDisplayName='Konnektoren',
            CFBundleVersion='5', CFBundleShortVersionString='1.0', LSMinimumSystemVersion='14.0',
                        CFBundleSupportedPlatforms=['MacOSX'], DTPlatformName='macosx',
                        DTPlatformVersion=sdk_version, DTSDKName=f'macosx{sdk_version}',
            CFBundleInfoDictionaryVersion='6.0', CFBundleDevelopmentRegion='en')
for path, props in [
    (app, dict(CFBundleIdentifier='help.konnektoren.dashboard', CFBundleExecutable='KonnektorenDashboard',
               CFBundlePackageType='APPL', LSUIElement=True,
               CFBundleURLTypes=[dict(CFBundleTypeRole='Viewer', CFBundleURLSchemes=['konnektoren-dashboard'])])),

]:
    (path / 'Contents/Info.plist').write_bytes(plistlib.dumps(base | props))
PY
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
mkdir -p "$HOME/Applications"
destination="$HOME/Applications/Konnektoren.app"
if [ -e "$destination" ]; then
    [ "$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$destination/Contents/Info.plist")" = help.konnektoren.dashboard ]
    mv "$destination" "$stage/previous.app"
fi
if ! ditto "$app" "$destination"; then
    rm -rf "$destination"
    if [ -d "$stage/previous.app" ]; then mv "$stage/previous.app" "$destination"; fi
    exit 1
fi
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$destination"
pluginkit -a "$destination/Contents/PlugIns/KonnektorenWidget.appex"
