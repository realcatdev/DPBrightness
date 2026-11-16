#!/bin/bash

set -euo pipefail

PLIST_DEST="$HOME/Library/LaunchAgents/com.dpbrightness.watch.plist"
BIN_PATH="$HOME/Library/Application Support/DPBrightness/dpbrightness"
CTL_PATH="$HOME/Library/Application Support/DPBrightness/brightnessctl.sh"

launchctl bootout gui/$(id -u) "$PLIST_DEST" 2>/dev/null || true
rm -f "$PLIST_DEST" "$BIN_PATH" "$CTL_PATH"
