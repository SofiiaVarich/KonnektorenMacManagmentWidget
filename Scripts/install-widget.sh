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
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$ext/Contents/MacOS" "$ext/Contents/Resources"
cp "$bin/KonnektorenDashboard" "$app/Contents/MacOS/"
ditto "$bin/KonnektorenDashboard_KonnektorenDashboard.bundle" "$app/Contents/Resources/KonnektorenDashboard_KonnektorenDashboard.bundle"
cp Resources/links.json "$ext/Contents/Resources/"
xcrun swiftc -parse-as-library -application-extension -target "$(uname -m)-apple-macosx14.0" \
    -sdk "$(xcrun --sdk macosx --show-sdk-path)" Catalog/*.swift Widget/KonnektorenWidget.swift \
    -o "$ext/Contents/MacOS/KonnektorenWidget"
python3 - "$app" "$ext" "$stage" <<'PY'
import pathlib, plistlib, sys
app, ext, stage = map(pathlib.Path, sys.argv[1:])
base = dict(CFBundleName='Konnektoren', CFBundleDisplayName='Konnektoren',
            CFBundleVersion='1', CFBundleShortVersionString='1.0', LSMinimumSystemVersion='14.0',
            CFBundleInfoDictionaryVersion='6.0', CFBundleDevelopmentRegion='en')
for path, props in [
    (app, dict(CFBundleIdentifier='help.konnektoren.dashboard', CFBundleExecutable='KonnektorenDashboard',
               CFBundlePackageType='APPL', LSUIElement=True,
               CFBundleURLTypes=[dict(CFBundleTypeRole='Viewer', CFBundleURLSchemes=['konnektoren-dashboard'])])),
    (ext, dict(CFBundleIdentifier='help.konnektoren.dashboard.widget', CFBundleExecutable='KonnektorenWidget',
               CFBundlePackageType='XPC!', NSExtension=dict(NSExtensionPointIdentifier='com.apple.widgetkit-extension'))),
]:
    (path / 'Contents/Info.plist').write_bytes(plistlib.dumps(base | props))
(stage / 'widget-entitlements.plist').write_bytes(plistlib.dumps({'com.apple.security.app-sandbox': True}))
PY
codesign --force --sign - --entitlements "$stage/widget-entitlements.plist" "$ext"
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
