"""The dev server must answer missing paths with the themed 404 page, not the
raw http.server text that once read as "broken" (the Errors gap in the
2026-09-16 /devex-review pass). This guard runs the actual themed handler on
an ephemeral port and asserts BOTH the 404 status AND the page body — a bare
status check would pass the day the handler stops serving the themed page.

Also guards the share/installability surface: build.json (build revision) must
match the revision printed on the portada and served by serve_web.sh, and the
webmanifest must be linked from the layout template."""

import gzip
import json
import threading
from dataclasses import dataclass, field
from http import HTTPStatus
from pathlib import Path
from urllib.request import Request, urlopen

import pytest

# Every test here serves or reads artifacts/web/ as build_all.sh leaves it (the 404 page,
# index.html, the Coq bundle), so CI runs them in the `build` job, after the build.
pytestmark = pytest.mark.after_build

ROOT = Path(__file__).resolve().parent.parent
sys_path_setup_done = False
if str(ROOT / "analysis") not in __import__("sys").path:
    __import__("sys").path.insert(0, str(ROOT / "analysis"))


@dataclass
class _Result:
    status: int = 0
    body: str = field(default="")
    raw: bytes = field(default=b"")
    headers: dict = field(default_factory=dict)


@pytest.fixture()
def error_page_html() -> str:
    page = ROOT / "artifacts" / "web" / "404.html"
    assert page.is_file(), "build_404.py must run before this test (orchestrator Phase 1)"
    return page.read_text(encoding="utf-8")


def _serve_once(path: str, headers: dict | None = None) -> _Result:
    import server_handler  # noqa: WPS433  (needs analysis/ on sys.path)

    port = _free_port()
    httpd = server_handler.ThreadingHTTPServer(("127.0.0.1", port), server_handler.LibertadHandler)
    httpd.daemon_threads = True
    res = _Result()
    thread = threading.Thread(target=httpd.handle_request, daemon=True)
    thread.start()
    try:
        try:
            req = Request(f"http://127.0.0.1:{port}{path}", headers=headers or {})
            with urlopen(req, timeout=5) as resp:
                res.status = resp.status
                res.raw = resp.read()
                res.body = res.raw.decode("utf-8", "replace")
                res.headers = {k.lower(): v for k, v in resp.headers.items()}
        except Exception as exc:  # noqa: BLE001 — status errors arrive as HTTPError
            res.status = getattr(exc, "code", 0)
            res.raw = getattr(exc, "read", lambda: b"")()
            res.body = (
                res.raw.decode("utf-8", "replace") if isinstance(res.raw, bytes) else str(res.raw)
            )
            hdr = getattr(exc, "headers", None)
            res.headers = {k.lower(): v for k, v in hdr.items()} if hdr else {}
    finally:
        httpd.server_close()
        thread.join(timeout=2)
    return res


def _free_port() -> int:
    import socket

    with socket.socket() as s:
        s.bind(("127.0.0.1", 0))
        return s.getsockname()[1]


def test_404_page_is_generated_and_themed(error_page_html: str) -> None:
    assert "Esa página no existe" in error_page_html
    assert 'href="index.html"' in error_page_html
    assert "Volver a la portada" in error_page_html


def test_missing_path_returns_themed_404_not_http_server_text() -> None:
    res = _serve_once("/esta-pagina-no-existe.html")
    assert res.status == HTTPStatus.NOT_FOUND
    assert "Esa página no existe" in res.body
    assert "File not found" not in res.body  # the old stock http.server text


def test_existing_page_still_served_through_the_handler() -> None:
    res = _serve_once("/index.html")
    assert res.status == HTTPStatus.OK
    assert "Libertad" in res.body


def test_text_assets_are_gzip_served_when_requested() -> None:
    """paper.html is ~8MB of deliberate server-rendered KaTeX markup; the dev
    server must ship it gzip'd (like a real host would) so the preview transfer
    matches the deployed cost. Assert the encoding header AND a decodable body
    — a header-only check would pass if send_head stopped compressing."""
    res = _serve_once("/paper.html", headers={"Accept-Encoding": "gzip"})
    assert res.status == HTTPStatus.OK
    assert res.headers.get("content-encoding") == "gzip"
    body = gzip.decompress(res.raw)
    assert b"katex" in body


def test_gzip_keeps_the_404_path_working() -> None:
    """The 404 page is served through send_error, not send_head; gzip must not
    change how missing paths answer (the Errors gap this file guards)."""
    res = _serve_once("/esta-pagina-no-existe.html", headers={"Accept-Encoding": "gzip"})
    assert res.status == HTTPStatus.NOT_FOUND
    assert "Esa página no existe" in res.body


def test_coq_served_with_sharedarraybuffer_isolation() -> None:
    """/coq/ answers with its own isolated origin (COOP+COEP) so the jsCoq WASM
    worker gets SharedArrayBuffer. On a non-isolated page it logs "SharedArray
    Buffer is not available -- interrupts disabled" and the interrupt button
    dies; serving an extra plain text 404 page would not exercise this."""
    res = _serve_once("/coq/index.html")
    assert res.status == HTTPStatus.OK, "build_coq_web.py must have run"
    assert res.headers.get("cross-origin-opener-policy") == "same-origin"
    assert res.headers.get("cross-origin-embedder-policy") == "require-corp"


def test_non_coq_pages_are_not_isolation_capped() -> None:
    """COEP=require-corp would block the cross-origin Google Fonts on every
    non-Coq page, so the headers must NOT leak outside /coq/ (checked on the
    themed 404 too — its end_headers path does not skip the scoping)."""
    for path in ("/index.html", "/campo-lab.html", "/pagina-no-existe"):
        res = _serve_once(path)
        assert not res.headers.get("cross-origin-embedder-policy"), path
        assert not res.headers.get("cross-origin-opener-policy"), path


def test_portada_footer_offers_an_issue_link() -> None:
    index = ROOT / "artifacts" / "web" / "index.html"
    assert "github.com/ciegovolador/libertad/issues" in index.read_text(encoding="utf-8")


def test_portada_revision_matches_build_json() -> None:
    """The footer revision is the same sha build.json declares — a stale
    display (or a build that skipped build_buildinfo) fails loudly."""
    build_json = ROOT / "artifacts" / "web" / "build.json"
    index = ROOT / "artifacts" / "web" / "index.html"
    assert build_json.is_file(), (
        "build_buildinfo.py must run before this test (orchestrator Phase 1)"
    )
    sha = json.loads(build_json.read_text(encoding="utf-8"))["git_sha"]
    assert sha, "build.json has no git_sha (not a git checkout?)"
    assert f"revisión {sha}" in index.read_text(encoding="utf-8")


def test_manifest_is_linked_and_installed() -> None:
    """site.webmanifest exists, is linked by the layout template on a real
    generated page, and is cached by the service worker for offline use."""
    manifest = ROOT / "artifacts" / "web" / "site.webmanifest"
    assert manifest.is_file(), "build_manifest.py must run before this test (orchestrator Phase 1)"
    assert json.loads(manifest.read_text(encoding="utf-8"))["name"]
    index = ROOT / "artifacts" / "web" / "index.html"
    assert '<link rel="manifest" href="site.webmanifest">' in index.read_text(encoding="utf-8")
    sw = (ROOT / "artifacts" / "web" / "sw.js").read_text(encoding="utf-8")
    assert "'./site.webmanifest'" in sw
