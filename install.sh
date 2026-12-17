#!/bin/zsh
# Build Dealflow.app from source, put it in ~/Applications and open it.
# On first launch the app copies its page and starter deals to
# ~/Library/Application Support/Dealflow and adds itself to login items.
set -e
HERE="${0:A:h}"
"$HERE/build.sh"
mkdir -p "$HOME/Applications"
pkill -x Dealflow 2>/dev/null || true
rm -rf "$HOME/Applications/Dealflow.app"
cp -R "$HERE/dist/Dealflow.app" "$HOME/Applications/"
sleep 1
open "$HOME/Applications/Dealflow.app"
echo "Dealflow installed and running."
