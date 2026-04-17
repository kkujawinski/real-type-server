# Real Type

A local HTTP service for macOS that simulates real keyboard typing via AppleScript (`osascript`). Send text to `http://localhost:8765/type` and it is keystroked into whatever window currently has focus, one character at a time.

## Why

Some applications (remote desktops, games, older web inputs, DRM-protected fields) ignore synthetic paste or JavaScript-injected input. `osascript` drives macOS System Events, which behaves like a real keyboard and is accepted virtually everywhere.

## Contents

| File | Purpose |
| --- | --- |
| `osascript-typing-server.py` | HTTP server on port 8765 that receives typing requests and dispatches them through `osascript`. |
| `macos-typer.applescript` | Standalone AppleScript that types its first argument. Useful for one-off use without the server. |
| `install-autostart.sh` | Installs a LaunchAgent so the server starts at login and restarts on crash. |
| `uninstall-autostart.sh` | Removes the LaunchAgent. |
| `check-status.sh` | Shows LaunchAgent state, port binding, and recent log lines. |
| `com.user.osascript-typing-server.plist` | Reference LaunchAgent definition (the installer writes its own copy). |

## Requirements

- macOS (tested on recent versions; relies on System Events)
- Python 3 (system Python, Homebrew, or `/opt/homebrew` all work)
- Accessibility permission for the process that runs `osascript`

## Install

```bash
./install-autostart.sh
```

The script detects `python3`, writes `~/Library/LaunchAgents/com.user.osascript-typing-server.plist`, and loads it. After installation, grant Accessibility permission:

> System Settings → Privacy & Security → Accessibility

Add the Python binary reported by the installer (e.g. `/opt/homebrew/bin/python3`). Without this, `keystroke` calls silently fail.

## Usage

Send a POST request with the text to type:

```bash
curl -X POST http://localhost:8765/type \
  -H "Content-Type: application/json" \
  -d '{"text": "Hello, world!", "delay": 50}'
```

Request body:

- `text` (string, required) — the text to type into the focused window
- `delay` (number, optional) — milliseconds between characters, default `50`

Response:

```json
{ "success": true, "typed": 13, "message": "Typed 13 characters" }
```

The server adds a 200ms lead-in so you have time to focus the target window before keystrokes begin.

## Standalone AppleScript

For one-off use without the HTTP server:

```bash
osascript macos-typer.applescript "text to type" 50
```

## Managing the service

```bash
./check-status.sh       # LaunchAgent state + port + recent logs
./uninstall-autostart.sh
```

Logs: `/tmp/osascript-typing-server.log`, `/tmp/osascript-typing-server.error.log`.

Manual control:

```bash
launchctl unload ~/Library/LaunchAgents/com.user.osascript-typing-server.plist
launchctl load   ~/Library/LaunchAgents/com.user.osascript-typing-server.plist
```
