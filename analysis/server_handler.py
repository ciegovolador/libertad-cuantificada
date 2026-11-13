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

import gzip
import http.server
import socketserver
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WEB_DIR = ROOT / "artifacts" / "web"
PORT = 3000
ERROR_PAGE = WEB_DIR / "404.html"

# paper.html is ~8MB of deliberate server-rendered KaTeX markup (self-contained,
# no CDN). Transfer that raw and the dev preview ships 8MB; served gzip it's
# ~1MB — the same compression a real host (GitHub Pages) applies. Compress the
# text-ish assets at the socket so local preview matches deployed transfer cost.
GZIP_MIN_BYTES = 512
_COMPRESSIBLE = (
    "text/html",
    "text/css",
    "text/javascript",
    "application/javascript",
    "application/json",
)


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

    def _wants_gzip(self) -> bool:
        return "gzip" in self.headers.get("Accept-Encoding", "")

    def end_headers(self):
        # A local preview must show the build just made (2026-11-13: a PDF stayed old for hours). With no
        # Cache-Control a browser caches by heuristic, ~10 % of the file's age, so an old file looks fresh.
        self.send_header("Cache-Control", "no-cache")
        if self._is_coq_path():
            self.send_header("Cross-Origin-Opener-Policy", "same-origin")
            self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        super().end_headers()

    def send_head(self):
        # Serve text-ish assets gzip-compressed when the client asks for it.
        # gzip.compress of the in-memory copy is cheap enough for a dev server,
        # and paper.html (8MB raw -> ~1MB gz) is exactly the transfer the
        # browser waits on. We still call end_headers ourselves AFTER the
        # Content-Encoding/Length are set, so the Coq isolation headers ride
        # along whenever they apply (they don't for non-Coq paths, but the 404
        # path below does not go through here, so the scoping is unchanged).
        if (
            self.command == "GET"
            and self._wants_gzip()
            and self.path != "/"
            and not self._is_coq_path()
        ):
            try:
                direct = Path(WEB_DIR, self.path.lstrip("/"))
                if direct.is_file() and direct.stat().st_size >= GZIP_MIN_BYTES:
                    ctype = self.guess_type(str(direct))
                    if ctype.startswith(_COMPRESSIBLE):
                        body = gzip.compress(direct.read_bytes(), 9)
                        if len(body) < direct.stat().st_size:
                            self.send_response(200)
                            self.send_header("Content-Type", ctype)
                            self.send_header("Content-Encoding", "gzip")
                            self.send_header("Content-Length", str(len(body)))
                            self.send_header("Vary", "Accept-Encoding")
                            self.end_headers()
                            return body
            except OSError:
                pass  # fall through to the stock handler
        return super().send_head()

    def do_GET(self):
        # send_head returns either a body (gzip path), a file object (stock
        # path), or None (error/redirect). Replicate the stock copyfile dance
        # but never call send_head twice.
        head = self.send_head()
        if isinstance(head, bytes):
            self.wfile.write(head)
        elif head:
            self.copyfile(head, self.wfile)
            head.close()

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
            f"ERROR: no {WEB_DIR}/index.html — build the site first (analysis/build_all.sh)",
            file=sys.stderr,
        )
        sys.exit(1)
    port = int(sys.argv[1]) if len(sys.argv) > 1 else PORT
    print(f"serving {WEB_DIR} on http://localhost:{port}  (missing paths -> 404.html)")
    ThreadingHTTPServer(("127.0.0.1", port), LibertadHandler).serve_forever()
