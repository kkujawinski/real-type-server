#!/bin/bash
# Check status of osascript typing server auto-start service

echo "=========================================================="
echo "osascript Typing Server - Status Check"
echo "=========================================================="
echo ""

PLIST_NAME="com.user.osascript-typing-server"
PLIST_PATH="$HOME/Library/LaunchAgents/$PLIST_NAME.plist"

# Check if plist exists
if [ ! -f "$PLIST_PATH" ]; then
    echo "❌ LaunchAgent NOT installed"
    echo ""
    echo "To install auto-start, run:"
    echo "  ./install-autostart.sh"
    exit 0
fi

echo "✓ LaunchAgent installed at:"
echo "  $PLIST_PATH"
echo ""

# Check if loaded
if launchctl list | grep -q "$PLIST_NAME"; then
    echo "✓ Service is LOADED"
    
    # Get PID if running
    SERVICE_INFO=$(launchctl list | grep "$PLIST_NAME")
    echo "  $SERVICE_INFO"
else
    echo "❌ Service is NOT loaded"
    echo ""
    echo "To load it, run:"
    echo "  launchctl load $PLIST_PATH"
    exit 0
fi

echo ""

# Check if port is in use
if lsof -i :8765 &> /dev/null; then
    echo "✓ Server is RUNNING on port 8765"
    echo ""
    PROCESS_INFO=$(lsof -i :8765 | grep LISTEN)
    echo "  $PROCESS_INFO"
else
    echo "❌ Server is NOT running on port 8765"
    echo ""
    echo "Check error logs:"
    echo "  tail -f /tmp/osascript-typing-server.error.log"
fi

echo ""
echo "=========================================================="
echo "Logs:"
echo "=========================================================="

# Show recent log entries
if [ -f "/tmp/osascript-typing-server.log" ]; then
    echo ""
    echo "Recent output (last 10 lines):"
    echo "---"
    tail -10 /tmp/osascript-typing-server.log
else
    echo "No output log found"
fi

if [ -f "/tmp/osascript-typing-server.error.log" ]; then
    if [ -s "/tmp/osascript-typing-server.error.log" ]; then
        echo ""
        echo "Recent errors (last 10 lines):"
        echo "---"
        tail -10 /tmp/osascript-typing-server.error.log
    fi
else
    echo "No error log found"
fi

echo ""
echo "=========================================================="
echo "Useful commands:"
echo "=========================================================="
echo "  View live output:  tail -f /tmp/osascript-typing-server.log"
echo "  View live errors:  tail -f /tmp/osascript-typing-server.error.log"
echo "  Restart service:   launchctl unload $PLIST_PATH && launchctl load $PLIST_PATH"
echo "  Stop service:      launchctl unload $PLIST_PATH"
echo "  Uninstall:         ./uninstall-autostart.sh"
echo "=========================================================="
