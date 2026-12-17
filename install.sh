#!/bin/zsh
# Build Dealflow.app, copy the page and deals into ~/Library/Application Support/Dealflow,
# start it at login (LaunchAgent), and open it.
set -e
HERE="${0:A:h}"
SUP="$HOME/Library/Application Support/Dealflow"
APP="$HOME/Applications/Dealflow.app"

mkdir -p "$SUP/deals" "$APP/Contents/MacOS"
cp "$HERE/dealflow.html" "$SUP/index.html"
cp -n "$HERE"/deals/*.json "$SUP/deals/" 2>/dev/null || true

# Build with the default SDK; if the compiler and SDK don't match, try the other installed SDKs.
build() { local a=(); [ -n "$1" ] && a=(-sdk "$1"); swiftc -O "${a[@]}" -o "$APP/Contents/MacOS/Dealflow" "$HERE/Dealflow.swift" -framework Cocoa -framework WebKit 2>/dev/null; }
if ! build ""; then
  ok=0
  setopt nullglob
  for s in /Library/Developer/CommandLineTools/SDKs/MacOSX*.*.sdk(On) /Applications/Xcode*.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX*.sdk; do
    if build "$s"; then ok=1; break; fi
  done
  [ $ok = 1 ] || { echo "Build failed. Install Xcode Command Line Tools: xcode-select --install"; exit 1; }
fi
cat > "$APP/Contents/Info.plist" <<'PL'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>com.dealflow.widget</string>
<key>CFBundleName</key><string>Dealflow</string>
<key>CFBundleExecutable</key><string>Dealflow</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
PL
codesign --force --sign - "$APP"

AGENT="$HOME/Library/LaunchAgents/com.dealflow.widget.plist"
cat > "$AGENT" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>com.dealflow.widget</string>
<key>ProgramArguments</key><array><string>$APP/Contents/MacOS/Dealflow</string></array>
<key>RunAtLoad</key><true/>
<key>LimitLoadToSessionType</key><string>Aqua</string>
</dict></plist>
PL
launchctl unload "$AGENT" 2>/dev/null || true
pkill -x Dealflow 2>/dev/null || true
launchctl load -w "$AGENT"
echo "Dealflow installed and running."
