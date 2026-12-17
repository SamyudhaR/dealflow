#!/bin/zsh
# Build dist/Dealflow.app (Apple silicon + Intel) with the page and starter deals inside,
# and zip it as dist/Dealflow.zip for sharing.
set -e
HERE="${0:A:h}"
APP="$HERE/dist/Dealflow.app"
rm -rf "$HERE/dist"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/deals"

# Use the default SDK; if the compiler and SDK don't match, try the other installed SDKs.
compile() { # $1 = target, $2 = output, $3 = sdk (optional)
  local a=(); [ -n "$3" ] && a=(-sdk "$3")
  swiftc -O -target "$1" "${a[@]}" -o "$2" "$HERE/Dealflow.swift" -framework Cocoa -framework WebKit 2>/dev/null
}
build() {
  compile arm64-apple-macos12 "$HERE/dist/arm64" "$1" && compile x86_64-apple-macos12 "$HERE/dist/x86_64" "$1"
}
if ! build ""; then
  ok=0
  setopt nullglob
  for s in /Library/Developer/CommandLineTools/SDKs/MacOSX*.*.sdk(On) /Applications/Xcode*.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX*.sdk; do
    if build "$s"; then ok=1; break; fi
  done
  [ $ok = 1 ] || { echo "Build failed. Install the Xcode Command Line Tools: xcode-select --install"; exit 1; }
fi
lipo -create -output "$APP/Contents/MacOS/Dealflow" "$HERE/dist/arm64" "$HERE/dist/x86_64"
rm "$HERE/dist/arm64" "$HERE/dist/x86_64"

cp "$HERE/dealflow.html" "$APP/Contents/Resources/index.html"
cp "$HERE"/deals/[0-9]*.json "$APP/Contents/Resources/deals/"
cat > "$APP/Contents/Info.plist" <<'PL'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>com.dealflow.widget</string>
<key>CFBundleName</key><string>Dealflow</string>
<key>CFBundleExecutable</key><string>Dealflow</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.1</string>
<key>LSMinimumSystemVersion</key><string>12.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
PL
codesign --force --deep --sign - "$APP"
(cd "$HERE/dist" && ditto -c -k --norsrc --noextattr --keepParent Dealflow.app Dealflow.zip)
echo "Built $APP and dist/Dealflow.zip"
