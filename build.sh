#!/usr/bin/env bash
# Bouwt Redlight.app in dist/. Met --install komt hij in /Applications en start hij meteen.
set -euo pipefail
cd "$(dirname "$0")"
PATH="$HOME/.blood/bin:$PATH"
app=dist/Redlight.app

rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp icon/Redlight.icns icon/Assets.car "$app/Contents/Resources/"
# Geoptimaliseerd op grootte; het openen is daarmee in de demo even snel als met --release alleen.
blood build redlight.main --release --opt z --lto full -o "$app/Contents/MacOS/Redlight"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key><string>nl.redlight.launcher</string>
    <key>CFBundleDevelopmentRegion</key><string>en</string>
    <key>CFBundleLocalizations</key><array><string>en</string><string>nl</string></array>
    <key>CFBundleName</key><string>Redlight</string>
    <key>CFBundleExecutable</key><string>Redlight</string>
    <key>CFBundleIconFile</key><string>Redlight</string>
    <key>CFBundleIconName</key><string>Redlight</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>0.1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>15.0</string>
    <key>NSAppleEventsUsageDescription</key><string>Redlight uses this for system commands such as emptying the Trash, dark mode and restarting.</string>
    <key>NSBluetoothAlwaysUsageDescription</key><string>Redlight uses this to connect and disconnect your Bluetooth devices.</string>
    <key>NSLocationUsageDescription</key><string>macOS only shows the names of Wi-Fi networks to apps that may use your location. Redlight does not use or store the location itself.</string>
    <key>NSLocationWhenInUseUsageDescription</key><string>macOS only shows the names of Wi-Fi networks to apps that may use your location. Redlight does not use or store the location itself.</string>
    <key>LSUIElement</key><true/>
    <key>LSAppNapIsDisabled</key><true/>
    <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

# Met een vast certificaat blijft de toestemming Toegankelijkheid geldig na een nieuwe build.
# Zonder certificaat ("-") moet je die na elke build opnieuw geven.
identity=${REDLIGHT_IDENTITY:-$(security find-identity -v -p codesigning | sed -n 's/.*"\(Apple Development[^"]*\)".*/\1/p' | head -1)}
codesign --force --options runtime --entitlements Redlight.entitlements --sign "${identity:--}" "$app"
echo "Klaar: $app (ondertekend met ${identity:-ad hoc})"

if [ "${1:-}" = "--install" ]; then
    pkill -x Redlight || true
    rm -rf "/Applications/Redlight.app"
    cp -R "$app" "/Applications/"
    open "/Applications/Redlight.app"
fi
