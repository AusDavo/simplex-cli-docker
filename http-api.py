#!/usr/bin/env python3
"""Simple HTTP API wrapper for simplex-chat CLI."""

import subprocess
import json
from http.server import HTTPServer, BaseHTTPRequestHandler
import urllib.parse
import hmac
import os

# Callers must send this in an X-Api-Token header. With no token configured,
# /send refuses everything rather than running open.
API_TOKEN = os.environ.get('SIMPLEX_API_TOKEN', '')

class SimplexAPIHandler(BaseHTTPRequestHandler):
    def _send_response(self, status, data):
        self.send_response(status)
        self.send_header('Content-Type', 'application/json')
        self.end_headers()
        self.wfile.write(json.dumps(data).encode())

    def do_POST(self):
        if self.path == '/send':
            supplied = self.headers.get('X-Api-Token', '')
            if not API_TOKEN or not hmac.compare_digest(supplied.encode(), API_TOKEN.encode()):
                self._send_response(401, {'error': 'unauthorized'})
                return

            content_length = int(self.headers.get('Content-Length', 0))
            body = self.rfile.read(content_length).decode()

            try:
                data = json.loads(body)
                group = data.get('group', '')
                message = data.get('message', '')

                if not group or not message:
                    self._send_response(400, {'error': 'group and message required'})
                    return

                # Send message via simplex-chat CLI
                cmd = f"#'{group}' {message}"
                result = subprocess.run(
                    ['simplex-chat', '-e', cmd],
                    capture_output=True,
                    text=True,
                    timeout=30
                )

                self._send_response(200, {
                    'success': True,
                    'stdout': result.stdout,
                    'stderr': result.stderr
                })
            except json.JSONDecodeError:
                self._send_response(400, {'error': 'Invalid JSON'})
            except subprocess.TimeoutExpired:
                self._send_response(500, {'error': 'Command timeout'})
            except Exception as e:
                self._send_response(500, {'error': str(e)})
        else:
            self._send_response(404, {'error': 'Not found'})

    def do_GET(self):
        if self.path == '/health':
            self._send_response(200, {'status': 'ok'})
        else:
            self._send_response(404, {'error': 'Not found'})

    def log_message(self, format, *args):
        print(f"[HTTP API] {args[0]}")

if __name__ == '__main__':
    port = 5226
    server = HTTPServer(('0.0.0.0', port), SimplexAPIHandler)
    print(f"SimpleX HTTP API listening on port {port}")
    server.serve_forever()
