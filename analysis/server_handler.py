#!/usr/bin/env python3
"""Local HTTP server for artifacts/web with a real 404 page.

serve_web.sh used to call `python3 -m http.server` directly, which answers any
missing path with the stock "Error response / File not found" text — no way
home, which reads as broken to a reader who typo'd a lab URL. This handler
serves artifacts/web/404.html (generated, themed, with links back) with the
correct 404 status for every missing path, and keeps the default behavior for
everything else.

Usage:
    python analysis/server_handler.py [PORT]
"""

import http.server
import socketserver
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WEB_DIR = ROOT / "artifacts" / "web"
PORT = 3000
ERROR_PAGE = WEB_DIR / "404.html"


class LibertadHandler(http.server.SimpleHTTPRequestHandler):
    """Serves WEB_DIR; missing paths get the themed 404 instead of raw text."""

    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(WEB_DIR), **kwargs)

    def _is_coq_path(self) -> bool:
        # /coq/ must be an isolated origin for SharedArrayBuffer (the jsCoq WASM
        # worker needs it; without COOP+COEP the page logs "SharedArrayBuffer is
        # not available -- interrupts disabled"). Scope it narrowly: every other
        # page loads Google Fonts cross-origin, and require-corp would block them.
        return self.path == "/coq" or self.path.startswith("/coq/")

    def end_headers(self):
        if self._is_coq_path():
            self.send_header("Cross-Origin-Opener-Policy", "same-origin")
            self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        super().end_headers()

    def send_error(self, code, message=None, explain=None):
        if code == 404 and ERROR_PAGE.is_file():
            try:
                body = ERROR_PAGE.read_bytes()
                self.send_response(code)
                self.send_header("Content-Type", "text/html; charset=utf-8")
                self.send_header("Content-Length", str(len(body)))
                self.end_headers()
                self.wfile.write(body)
                return
            except OSError:
                pass  # fall back to the default error page if the write fails
        super().send_error(code, message, explain)


class ThreadingHTTPServer(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True
    allow_reuse_address = True


if __name__ == "__main__":
    if not (WEB_DIR / "index.html").is_file():
        print(
            f"ERROR: no {WEB_DIR}/index.html — build the site first "
            "(analysis/build_all.sh)",
            file=sys.stderr,
        )
        sys.exit(1)
    port = int(sys.argv[1]) if len(sys.argv) > 1 else PORT
    print(f"serving {WEB_DIR} on http://localhost:{port}  (missing paths -> 404.html)")
    ThreadingHTTPServer(("127.0.0.1", port), LibertadHandler).serve_forever()
