#!/usr/bin/env python3
"""
Simple HTTP server that calls osascript for keyboard typing
This is the simplest and most reliable option for macOS
"""

from http.server import HTTPServer, BaseHTTPRequestHandler
import json
import subprocess
import sys

PORT = 8765

class OSAScriptHandler(BaseHTTPRequestHandler):
    
    def do_OPTIONS(self):
        """Handle CORS preflight requests"""
        self.send_response(200)
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type')
        self.end_headers()
    
    def do_POST(self):
        """Handle typing requests"""
        if self.path == '/type':
            try:
                # Read request body
                content_length = int(self.headers['Content-Length'])
                post_data = self.rfile.read(content_length)
                data = json.loads(post_data.decode('utf-8'))
                
                text = data.get('text', '')
                delay = data.get('delay', 50) / 1000.0  # Convert ms to seconds
                
                print(f"Typing: {repr(text[:50])}{'...' if len(text) > 50 else ''}")
                print(f"Delay: {delay * 1000}ms per character")
                
                # Escape text for AppleScript (escape quotes and backslashes)
                escaped_text = text.replace('\\', '\\\\').replace('"', '\\"')
                
                # Build AppleScript
                applescript = f'''
tell application "System Events"
    delay 0.2
    set textToType to "{escaped_text}"
    set charDelay to {delay}
    
    repeat with i from 1 to length of textToType
        set currentChar to character i of textToType
        keystroke currentChar
        if charDelay > 0 then
            delay charDelay
        end if
    end repeat
end tell
'''
                
                # Execute osascript
                result = subprocess.run(
                    ['osascript', '-e', applescript],
                    capture_output=True,
                    text=True,
                    timeout=30
                )
                
                if result.returncode != 0:
                    raise Exception(f"osascript failed: {result.stderr}")
                
                # Send success response
                self.send_response(200)
                self.send_header('Content-Type', 'application/json')
                self.send_header('Access-Control-Allow-Origin', '*')
                self.end_headers()
                
                response = {
                    'success': True,
                    'typed': len(text),
                    'message': f'Typed {len(text)} characters'
                }
                self.wfile.write(json.dumps(response).encode('utf-8'))
                
                print(f"✓ Successfully typed {len(text)} characters")
                
            except Exception as e:
                print(f"✗ Error: {str(e)}")
                self.send_response(500)
                self.send_header('Content-Type', 'application/json')
                self.send_header('Access-Control-Allow-Origin', '*')
                self.end_headers()
                
                response = {
                    'success': False,
                    'error': str(e)
                }
                self.wfile.write(json.dumps(response).encode('utf-8'))
        else:
            self.send_response(404)
            self.end_headers()
    
    def log_message(self, format, *args):
        """Suppress default logging"""
        pass

def run_server(port=PORT):
    server_address = ('127.0.0.1', port)
    httpd = HTTPServer(server_address, OSAScriptHandler)
    
    print("=" * 60)
    print("osascript Keyboard Typing Service")
    print("=" * 60)
    print(f"Server running on http://localhost:{port}")
    print("Using osascript (AppleScript) for keyboard control")
    print("")
    print("⚠️  IMPORTANT: Grant Accessibility permissions to:")
    print("   - Terminal (or your terminal app)")
    print("   - osascript (/usr/bin/osascript)")
    print("")
    print("System Settings → Privacy & Security → Accessibility")
    print("=" * 60)
    print("")
    print("Waiting for typing requests...")
    print("Press Ctrl+C to stop")
    print("")
    
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\n\nShutting down server...")
        httpd.shutdown()

if __name__ == '__main__':
    run_server()
