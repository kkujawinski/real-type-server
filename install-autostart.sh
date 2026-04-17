#!/bin/bash
# Install script for osascript typing server auto-start
# This sets up the server to run automatically on macOS startup

set -e  # Exit on error

echo "=========================================================="
echo "osascript Typing Server - Auto-Start Installation"
echo "=========================================================="
echo ""

# Detect which server script to use
SCRIPT_PATH=""
SCRIPT_TYPE=""

if [ -f "osascript-typing-server.py" ]; then
    SCRIPT_PATH="$(pwd)/osascript-typing-server.py"
    SCRIPT_TYPE="python"
    PROGRAM="/usr/local/bin/python3"
    
    # Check for alternative Python locations
    if [ ! -f "/usr/local/bin/python3" ]; then
        if [ -f "/opt/homebrew/bin/python3" ]; then
            PROGRAM="/opt/homebrew/bin/python3"
        elif [ -f "/usr/bin/python3" ]; then
            PROGRAM="/usr/bin/python3"
        else
            echo "❌ Python3 not found. Please install Python3 first."
            exit 1
        fi
    fi
    
elif [ -f "osascript-typing-server.js" ]; then
    SCRIPT_PATH="$(pwd)/osascript-typing-server.js"
    SCRIPT_TYPE="node"
    PROGRAM="/usr/local/bin/node"
    
    # Check for alternative Node locations
    if [ ! -f "/usr/local/bin/node" ]; then
        if [ -f "/opt/homebrew/bin/node" ]; then
            PROGRAM="/opt/homebrew/bin/node"
        elif command -v node &> /dev/null; then
            PROGRAM="$(which node)"
        else
            echo "❌ Node.js not found. Please install Node.js first."
            exit 1
        fi
    fi
else
    echo "❌ No typing server script found!"
    echo "Please ensure osascript-typing-server.py or osascript-typing-server.js is in the current directory."
    exit 1
fi

echo "✓ Found server script: $SCRIPT_PATH"
echo "✓ Using program: $PROGRAM"
echo ""

# Make script executable
chmod +x "$SCRIPT_PATH"

# Get current username
USERNAME=$(whoami)
PLIST_NAME="com.user.osascript-typing-server"
PLIST_PATH="$HOME/Library/LaunchAgents/$PLIST_NAME.plist"

# Create LaunchAgents directory if it doesn't exist
mkdir -p "$HOME/Library/LaunchAgents"

# Create the plist file
echo "Creating LaunchAgent configuration..."

cat > "$PLIST_PATH" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$PLIST_NAME</string>
    
    <key>ProgramArguments</key>
    <array>
        <string>$PROGRAM</string>
        <string>$SCRIPT_PATH</string>
    </array>
    
    <key>RunAtLoad</key>
    <true/>
    
    <key>KeepAlive</key>
    <true/>
    
    <key>StandardOutPath</key>
    <string>/tmp/osascript-typing-server.log</string>
    
    <key>StandardErrorPath</key>
    <string>/tmp/osascript-typing-server.error.log</string>
    
    <key>WorkingDirectory</key>
    <string>$HOME</string>
    
    <key>EnvironmentVariables</key>
    <dict>
        <key>PATH</key>
        <string>/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
    </dict>
</dict>
</plist>
EOF

echo "✓ Created: $PLIST_PATH"
echo ""

# Load the LaunchAgent
echo "Loading LaunchAgent..."
launchctl unload "$PLIST_PATH" 2>/dev/null || true  # Unload if already loaded
launchctl load "$PLIST_PATH"

echo "✓ LaunchAgent loaded and started"
echo ""

# Check if it's running
sleep 2
if lsof -i :8765 &> /dev/null; then
    echo "✅ SUCCESS! Server is running on port 8765"
else
    echo "⚠️  Server may not have started. Check logs:"
    echo "   tail -f /tmp/osascript-typing-server.log"
    echo "   tail -f /tmp/osascript-typing-server.error.log"
fi

echo ""
echo "=========================================================="
echo "Installation Complete!"
echo "=========================================================="
echo ""
echo "The typing server will now:"
echo "  • Start automatically when you log in"
echo "  • Restart automatically if it crashes"
echo "  • Run on port 8765"
echo ""
echo "Useful commands:"
echo "  • Check status:    launchctl list | grep osascript-typing-server"
echo "  • View logs:       tail -f /tmp/osascript-typing-server.log"
echo "  • Stop service:    launchctl unload $PLIST_PATH"
echo "  • Start service:   launchctl load $PLIST_PATH"
echo "  • Uninstall:       ./uninstall-autostart.sh"
echo ""
echo "⚠️  Remember to grant Accessibility permissions:"
echo "   System Settings → Privacy & Security → Accessibility"
echo "   Add: $PROGRAM"
echo "=========================================================="
