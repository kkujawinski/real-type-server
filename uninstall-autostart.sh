#!/bin/bash
# Uninstall script for osascript typing server auto-start

set -e

echo "=========================================================="
echo "osascript Typing Server - Auto-Start Uninstallation"
echo "=========================================================="
echo ""

PLIST_NAME="com.user.osascript-typing-server"
PLIST_PATH="$HOME/Library/LaunchAgents/$PLIST_NAME.plist"

if [ ! -f "$PLIST_PATH" ]; then
    echo "❌ LaunchAgent not found. Nothing to uninstall."
    exit 0
fi

echo "Stopping and unloading LaunchAgent..."
launchctl unload "$PLIST_PATH" 2>/dev/null || true

echo "Removing LaunchAgent file..."
rm -f "$PLIST_PATH"

echo "Removing log files..."
rm -f /tmp/osascript-typing-server.log
rm -f /tmp/osascript-typing-server.error.log

echo ""
echo "✅ Uninstallation complete!"
echo ""
echo "The typing server will no longer start automatically."
echo "You can still run it manually with:"
echo "  python3 osascript-typing-server.py"
echo "  or"
echo "  node osascript-typing-server.js"
echo ""
