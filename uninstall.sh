#!/bin/sh
LABEL="io.github.macsolutionnerd.f6light"
DIR="$HOME/Library/Application Support/F6Light"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
[ -x "$DIR/f6light" ] && "$DIR/f6light" --unmap
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
rm -rf "$DIR"
echo "F6Light is removed. F6 is back to its macOS default."
