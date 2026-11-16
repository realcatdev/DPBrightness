#!/bin/bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_PATH="/tmp/dpbrightness-build"
BIN_PATH="$HOME/Library/Application Support/DPBrightness/dpbrightness"
CTL_PATH="$HOME/Library/Application Support/DPBrightness/brightnessctl.sh"
PLIST_SOURCE="$ROOT_DIR/com.dpbrightness.watch.plist"
PLIST_DEST="$HOME/Library/LaunchAgents/com.dpbrightness.watch.plist"

mkdir -p "$(dirname "$BIN_PATH")"
swiftc "$ROOT_DIR/monitor-brightness.swift" -o "$BUILD_PATH"
cp "$BUILD_PATH" "$BIN_PATH"
cp "$ROOT_DIR/brightnessctl.sh" "$CTL_PATH"
chmod +x "$BIN_PATH"
chmod +x "$CTL_PATH"

mkdir -p "$HOME/Library/LaunchAgents"
cat > "$PLIST_DEST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.dpbrightness.watch</string>
  <key>ProgramArguments</key>
  <array>
    <string>$BIN_PATH</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <true/>
</dict>
</plist>
EOF

launchctl bootout gui/$(id -u) "$PLIST_DEST" 2>/dev/null || true
launchctl bootstrap gui/$(id -u) "$PLIST_DEST"
launchctl enable gui/$(id -u)/com.dpbrightness.watch
launchctl kickstart -k gui/$(id -u)/com.dpbrightness.watch
