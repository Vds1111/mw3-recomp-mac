#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/Modern Warfare 3.app"
MACOS="$APP/Contents/MacOS"
RES="$APP/Contents/Resources"

cd "$ROOT"

if [ ! -f "build-mw3mp/mw3mp" ]; then
    echo "Building mw3mp binary via build.sh..."
    TITLE=mp ./build.sh
fi

echo "Compiling native macOS 4-tab launcher..."
swiftc -O macos/mw3_launcher.swift -o /tmp/mw3-settings-ui

rm -rf "$APP"
mkdir -p "$MACOS" "$RES"

cp build-mw3mp/mw3mp "$MACOS/mw3mp-bin"
if [ -f "build-mw3sp/mw3sp" ]; then cp build-mw3sp/mw3sp "$MACOS/mw3sp-bin"; fi
cp /tmp/mw3-settings-ui "$MACOS/mw3-settings-ui"

if [ -f "mw3.icns" ]; then
    cp "mw3.icns" "$RES/mw3.icns"
elif [ -f "$HOME/Desktop/mw3.icns" ]; then
    cp "$HOME/Desktop/mw3.icns" "$RES/mw3.icns"
fi

if [ -d "mw3" ]; then
    cp -R "mw3" "$RES/mw3"
fi

if [ -d "mw2/game" ]; then
    mkdir -p "$RES/mw2"
    cp -R "mw2/game" "$RES/mw2/game"
    ln -sf "mw2/game" "$RES/game"
    ln -sf "../Resources/mw2/game" "$MACOS/game"
fi

cat << 'SH' > "$MACOS/mw3mp"
#!/bin/bash
DIR="$(cd "$(dirname "$0")" && pwd)"
RES="$(cd "$DIR/../Resources" && pwd)"
SAVE_DIR="$HOME/Documents/MW3 Save"
mkdir -p "$SAVE_DIR"
cd "$RES"

"$DIR/mw3-settings-ui"

if [ -f "$SAVE_DIR/.env" ]; then
    set -a
    source "$SAVE_DIR/.env"
    set +a
fi

export MVK_CONFIG_USE_METAL_ARGUMENT_BUFFERS=1
export MVK_CONFIG_SYNCHRONOUS_QUEUE_SUBMITS=0
export MVK_CONFIG_PRESENT_WITH_COMMAND_BUFFER=0
unset MTL_HUD_ENABLED

if [ -f "$DIR/midas_shim.dylib" ]; then
    export DYLD_INSERT_LIBRARIES="$DIR/midas_shim.dylib"
fi

MODE="mp"
if [ -f "$SAVE_DIR/.launch_mode" ]; then MODE="$(cat "$SAVE_DIR/.launch_mode")"; fi
if [ "$MODE" = "sp" ]; then
    if [ ! -f "$DIR/mw3sp-bin" ] || [ ! -f "$RES/mw3/tu0/default.xex" ]; then
        osascript -e 'display alert "Single Player / Spec Ops Not Installed" message "Place decrypted default.xex in mw3/tu0/default.xex and run TITLE=sp ./build.sh first."'
        exit 1
    fi
    exec "$DIR/mw3sp-bin" "$RES/mw3/tu0/default.xex"
else
    exec "$DIR/mw3mp-bin" "$RES/mw3/tu0/default_mp.xex"
fi
SH
chmod +x "$MACOS/mw3mp"

cat << 'PLIST' > "$APP/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>Modern Warfare 3</string>
    <key>CFBundleDisplayName</key>
    <string>Modern Warfare 3</string>
    <key>CFBundleIdentifier</key>
    <string>com.vds1111.mw3recomp</string>
    <key>CFBundleVersion</key>
    <string>1.0.419</string>
    <key>CFBundleExecutable</key>
    <string>mw3mp</string>
    <key>CFBundleIconFile</key>
    <string>mw3.icns</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST

codesign --force --deep --sign - "$APP"
echo "Built standalone $APP"
