#!/usr/bin/env python3
"""SSE Sync Server for Libertad live formula sync.

Run: python analysis/shared/sync/SyncServer.py
Endpoints:
  GET  /api/sync          - SSE stream
  POST /api/sync/broadcast - Receive formula updates from clients
  GET  /api/sync/poll     - Polling fallback (returns queued messages)
"""

import json
import asyncio
from http.server import HTTPServer, BaseHTTPRequestHandler
from urllib.parse import urlparse
from threading import Lock
from collections import deque
import time

class SyncHandler(BaseHTTPRequestHandler):
    # Shared state across all handler instances
    subscribers = set()
    message_queue = deque(maxlen=50)
    subscribers_lock = Lock()
    queue_lock = Lock()

    def do_GET(self):
        parsed = urlparse(self.path)
        if parsed.path == '/api/sync':
            self._handle_sse()
        elif parsed.path == '/api/sync/poll':
            self._handle_poll()
        else:
            self.send_response(404)
            self.end_headers()

    def do_POST(self):
        parsed = urlparse(self.path)
        if parsed.path == '/api/sync/broadcast':
            self._handle_broadcast()
        else:
            self.send_response(404)
            self.end_headers()

    def _handle_sse(self):
        """Server-Sent Events endpoint."""
        self.send_response(200)
        self.send_header('Content-Type', 'text/event-stream')
        self.send_header('Cache-Control', 'no-cache')
        self.send_header('Connection', 'keep-alive')
        self.send_header('Access-Control-Allow-Origin', '*')
        self.end_headers()

        # Create a queue for this subscriber
        sub_queue = asyncio.Queue()
        with SyncHandler.subscribers_lock:
            SyncHandler.subscribers.add(sub_queue)

        # Send initial connection event
        self.wfile.write(b'data: {"type": "connected"}\n\n')
        self.wfile.flush()

        try:
            while True:
                try:
                    # Wait for message with timeout
                    msg = asyncio.run(asyncio.wait_for(sub_queue.get(), timeout=30.0))
                    self.wfile.write(f"data: {json.dumps(msg)}\n\n".encode())
                    self.wfile.flush()
                except asyncio.TimeoutError:
                    # Send heartbeat
                    self.wfile.write(b': heartbeat\n\n')
                    self.wfile.flush()
        except (BrokenPipeError, ConnectionResetError):
            pass
        finally:
            with SyncHandler.subscribers_lock:
                SyncHandler.subscribers.discard(sub_queue)

    def _handle_poll(self):
        """Polling fallback endpoint - returns queued messages."""
        self.send_response(200)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Access-Control-Allow-Origin', '*')
        self.end_headers()

        with SyncHandler.queue_lock:
            messages = list(SyncHandler.message_queue)
            SyncHandler.message_queue.clear()

        self.wfile.write(json.dumps(messages).encode())

    def _handle_broadcast(self):
        """Receive formula update from client, broadcast to all subscribers."""
        content_length = int(self.headers.get('Content-Length', 0))
        raw = self.rfile.read(content_length).decode('utf-8')
        try:
            msg = json.loads(raw)
        except json.JSONDecodeError:
            self.send_response(400)
            self.end_headers()
            return

        # Add to queue for polling clients
        with SyncHandler.queue_lock:
            SyncHandler.message_queue.append(msg)

        # Broadcast to SSE subscribers
        broadcast_msg = {
            'type': msg.get('type', 'formula_update'),
            'payload': msg.get('payload', {}),
            'ts': msg.get('_ts', int(time.time() * 1000)),
        }

        with SyncHandler.subscribers_lock:
            for q in SyncHandler.subscribers:
                try:
                    q.put_nowait(broadcast_msg)
                except asyncio.QueueFull:
                    pass  # drop if subscriber is slow

        self.send_response(200)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Access-Control-Allow-Origin', '*')
        self.end_headers()
        self.wfile.write(b'{"ok": true}')

    def log_message(self, format, *args):
        # Suppress default logging
        pass


def run_server(port=8765):
    server = HTTPServer(('0.0.0.0', port), SyncHandler)
    print(f'Sync server running on http://0.0.0.0:{port}')
    print(f'  SSE:     http://localhost:{port}/api/sync')
    print(f'  POST:    http://localhost:{port}/api/sync/broadcast')
    print(f'  Poll:    http://localhost:{port}/api/sync/poll')
    server.serve_forever()


if __name__ == '__main__':
    import sys
    import time
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8765
    run_server(port)