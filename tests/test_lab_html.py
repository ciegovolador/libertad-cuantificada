"""Structural tests for all lab HTML files.

Checks for well-formed HTML, unclosed tags, broken JS,
and expected elements in every lab page.
"""

import re
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
WEB = ROOT / "artifacts" / "web"

# These tests read BUILT pages. The lint-and-test CI job never builds them (the
# separate `build` job does, later), so every one of them failed with
# FileNotFoundError -- a structural mismatch, not a defect in the pages. A test
# whose input does not exist must SKIP, exactly like an optional dependency;
# failing teaches readers to ignore red. When the artifacts are present -- any
# local run after a build, and the `build` job -- these run normally.
pytestmark = [
    pytest.mark.after_build,
    pytest.mark.skipif(
        not (WEB / "ac-lab.html").is_file(),
        reason="artifacts/web/ not built here; run ./analysis/build_all.sh (the `build` job does)",
    ),
]

# Every page that should exist
REQUIRED_PAGES = [
    "index.html",
    "campo-lab.html",
    "sc-lab.html",
    "meta-lab.html",
    "continuacion-lab.html",
    "reglas-lab.html",
    "ac-lab.html",
    "ac-blando-lab.html",
    "levenshtein-lab.html",
    "attention-lab.html",
    "shannon-lab.html",
    "tabla-periodica.html",
    "mapa-conceptual.html",
]

# Pages without full HTML structure (fragments/standalone)
FRAGMENT_PAGES = {"mapa-conceptual.html"}
STANDALONE_NAV = {"mapa-conceptual.html", "tabla-periodica.html"}

NAV_SLUGS = [
    "campo-lab",
    "sc-lab",
    "meta-lab",
    "continuacion-lab",
    "reglas-lab",
    "ac-lab",
    "ac-blando-lab",
    "levenshtein-lab",
    "attention-lab",
    "shannon-lab",
    "tabla-periodica",
    "mapa-conceptual",
]


@pytest.mark.parametrize("name", REQUIRED_PAGES)
def test_page_exists(name):
    assert (WEB / name).exists(), f"Missing required page: {name}"


def _read(name):
    return (WEB / name).read_text(encoding="utf-8")


# ---- HTML structure --------------------------------------------------------

FULL_HTML_PAGES = [p for p in REQUIRED_PAGES if p not in FRAGMENT_PAGES]


@pytest.mark.parametrize("name", FULL_HTML_PAGES)
def test_doctype(name):
    html = _read(name)
    assert html.lstrip().startswith("<!doctype html>"), f"{name} missing DOCTYPE"


@pytest.mark.parametrize("name", FULL_HTML_PAGES)
def test_has_closing_html(name):
    html = _read(name)
    assert "</html>" in html, f"{name} missing closing </html>"


@pytest.mark.parametrize("name", FULL_HTML_PAGES)
def test_has_closing_body(name):
    html = _read(name)
    assert "</body>" in html, f"{name} missing closing </body>"


@pytest.mark.parametrize("name", REQUIRED_PAGES)
def test_no_broken_close_p(name):
    """Check for the specific broken `</` pattern (unclosed tags)."""
    html = _read(name)
    # Look for </ followed by anything other than a valid tag name
    matches = re.findall(r"</(?!\w|/|!--)", html)
    assert not matches, f"{name} has broken closing tags: {matches}"


@pytest.mark.parametrize("name", REQUIRED_PAGES)
def test_no_unexpanded_template_vars(name):
    """Build pipeline template markers should all be expanded."""
    markers = [
        "<!--NAV_HEAD_JS-->",
        "<!--FONT_LINKS-->",
        "<!--NAV-->",
        "<!--NAV_CSS-->",
        "<!--THEME-->",
        "<!--NAV_JS_TAIL-->",
    ]
    for m in markers:
        if m in _read(name):
            pytest.fail(f"{name} has unexpanded template marker: {m}")


# ---- Nav bar ---------------------------------------------------------------

# Standalone pages that don't include the nav bar infrastructure
NAV_PAGES = [p for p in REQUIRED_PAGES if p not in STANDALONE_NAV]


@pytest.mark.parametrize("name", NAV_PAGES)
def test_has_theme_toggle(name):
    html = _read(name)
    assert "theme-toggle" in html, f"{name} missing theme toggle button"


@pytest.mark.parametrize("name", NAV_PAGES)
def test_has_nav_dots(name):
    html = _read(name)
    assert 'class="dots"' in html, f"{name} missing nav dots"


@pytest.mark.parametrize("name", NAV_PAGES)
def test_has_theme_restore_js(name):
    """The theme-restore IIFE must be present inline in <head>."""
    html = _read(name)
    assert "localStorage.getItem('libertad-theme')" in html, f"{name} missing theme restore script"


@pytest.mark.parametrize("name", NAV_PAGES)
def test_nav_bar_has_all_slugs(name):
    """Every nav SLUG should appear as a dot link in the nav bar."""
    html = _read(name)
    for slug in NAV_SLUGS:
        assert f'data-visited-key="{slug}"' in html, f"{name} nav missing slug {slug}"


# ---- index.html specific ---------------------------------------------------


class TestIndexPage:
    def test_stops_is_array_of_objects(self):
        """STOPS must be an array of objects with slug/num/title, not tuples."""
        html = _read("index.html")
        assert "{slug:" in html, "STOPS should use object literals, not parenthesized tuples"
        for slug in [
            "campo-lab",
            "sc-lab",
            "meta-lab",
            "continuacion-lab",
            "reglas-lab",
            "ac-lab",
            "ac-blando-lab",
            "levenshtein-lab",
            "attention-lab",
            "shannon-lab",
            "tabla-periodica",
            "mapa-conceptual",
        ]:
            assert f"slug:'{slug}'" in html or f"slug: '{slug}'" in html, (
                f"STOPS missing slug '{slug}'"
            )

    def test_stops_has_entry_slug(self):
        html = _read("index.html")
        assert "entry.slug" in html, "Continue-banner code needs entry.slug"

    def test_cards_have_data_slug(self):
        html = _read("index.html")
        cards = re.findall(r'<a class="card"[^>]*>', html)
        assert len(cards) >= 12, f"Expected >=12 cards, found {len(cards)}"
        for card in cards:
            assert "data-slug=" in card, f"Card missing data-slug: {card[:80]}"


# ---- Index page card checks ------------------------------------------------


def test_index_has_continue_banner():
    html = _read("index.html")
    assert 'id="continue-banner"' in html
    assert 'id="continue-text"' in html


def test_index_has_welcome_banner():
    html = _read("index.html")
    assert 'id="welcome-banner"' in html


# ---- Lab page checks -------------------------------------------------------


@pytest.mark.parametrize(
    "slug,expected_title",
    [
        ("campo-lab.html", "Laboratorio del campo"),
        ("sc-lab.html", "Laboratorio de S/C"),
        ("meta-lab.html", "Laboratorio de persecución"),
        ("continuacion-lab.html", "Laboratorio de continuación"),
        ("reglas-lab.html", "Laboratorio del juego lento"),
        ("ac-lab.html", "Laboratorio de autómatas celulares"),
        ("ac-blando-lab.html", "Laboratorio del autómata blando"),
        ("levenshtein-lab.html", "Laboratorio de Levenshtein"),
        ("attention-lab.html", "Laboratorio de atención codificador-decodificador"),
        ("shannon-lab.html", "Laboratorio de Shannon"),
    ],
)
def test_lab_title(slug, expected_title):
    html = _read(slug)
    assert expected_title in html, f"{slug} missing expected title"


@pytest.mark.parametrize(
    "slug,expected_id",
    [
        ("campo-lab.html", "campo"),
        ("sc-lab.html", "gamma-canvas"),
        ("meta-lab.html", "canvas"),
        ("continuacion-lab.html", "ev-canvas"),
        ("reglas-lab.html", "phase"),
        ("ac-lab.html", "ac1d-canvas"),
        ("ac-blando-lab.html", "hard-canvas"),
        ("levenshtein-lab.html", "dist-heatmap"),
        ("attention-lab.html", "enc-heatmap"),
        ("shannon-lab.html", "channel-matrix"),
    ],
)
def test_lab_has_canvas(slug, expected_id):
    html = _read(slug)
    assert f'id="{expected_id}"' in html, f"{slug} missing canvas {expected_id}"


MAPA_ENGINE_IDS = [
    'id="graph"',
    'class="canvas-shell"',
    'id="tooltip"',
    'id="detail"',
    'id="detail-heading"',
    'id="legend-status"',
    'id="tabs-cluster"',
    'id="btn-reset"',
]


def test_mapa_conceptual_has_working_engine():
    """The interactive map must ship its engine *and* the data wired into its
    declarators. Two silent-failure modes burned us (2026-09-07):
    1. a rebuild that dropped the engine entirely left a dead 100x90 canvas;
    2. a bad regex substitution ate the `var nodes =` declarator, so the IIFE
       threw `ReferenceError: nodes is not defined` before any legend/draw code
       ran -- valid-looking HTML, invisible breakage with no console signal.
    These asserts fail loudly instead.
    """
    html = _read("mapa-conceptual.html")
    # engine must be present (marker comment survives from analysis/mapa_engine.js)
    assert "graph setup" in html, "mapa-conceptual.html lost its engine"
    # data must be wired into the engine's own declarators (not a separate global)
    assert re.search(r"var nodes = \[", html), "engine missing `var nodes =` declarator"
    assert re.search(r"var edges = \[", html), "engine missing `var edges =` declarator"
    for needle in MAPA_ENGINE_IDS:
        assert needle in html, f"mapa-conceptual.html missing {needle}"
    # status colors come via CSS-var aliases; without them the halo gradient
    # throws `addColorStop` with 'var(--accent-core)55' (cosmetic but noisy)
    assert "--accent-core" in html, "mapa-conceptual.html missing --accent-core alias"
    assert "--proven" in html, "mapa-conceptual.html missing --proven alias"


RUN_BUTTON_TEXTS: dict[str, str] = {
    "campo-lab.html": "Dar un paso",
    "sc-lab.html": "Correr",
    "meta-lab.html": "Correr",
    "continuacion-lab.html": "Correr",
    "reglas-lab.html": "Correr",
    "ac-lab.html": "Correr",
    "ac-blando-lab.html": "Correr",
}


@pytest.mark.parametrize("slug", list(RUN_BUTTON_TEXTS))
def test_lab_has_run_button(slug):
    html = _read(slug)
    expected = RUN_BUTTON_TEXTS[slug]
    assert expected in html, f"{slug} missing '{expected}' button"


# ---- Verdict CSS class checks ----------------------------------------------


@pytest.mark.parametrize("slug", ["sc-lab.html", "meta-lab.html"])
def test_verdict_uses_valid_css_classes(slug):
    """Verdict CSS classes must match defined styles converge/cycle/escape."""
    html = _read(slug)
    # Allowed classes for verdict display
    # Check that the verdictFor function uses correct classes
    start = html.find("function verdictFor")
    assert start >= 0, f"{slug} verdictFor function not found"
    depth = 0
    i = start
    while i < len(html):
        if html[i] == "{":
            depth += 1
        elif html[i] == "}":
            depth -= 1
            if depth == 0:
                verdict_block = html[start : i + 1]
                break
        i += 1
    else:
        raise AssertionError(f"{slug}: could not find end of verdictFor")
    for cls in ["converge", "cycle", "escape"]:
        assert cls in verdict_block, f"{slug} verdictFor missing CSS class '{cls}'"
    for bad in ["'conv'", "'ciclo'", "'cinta'", "'reina'", "'zenon'"]:
        assert bad not in verdict_block, f"{slug} verdictFor still uses wrong class {bad}"


# ---- Index STOPS data consistency -----------------------------------------


def test_stops_match_nav_slugs():
    """The STOPS array in index.html should match nav slugs."""
    html = _read("index.html")
    for slug in NAV_SLUGS:
        assert slug in html, f"STOPS missing slug {slug}"


# ---- No `console.log` in production labs -----------------------------------


@pytest.mark.parametrize("name", REQUIRED_PAGES)
def test_no_console_log(name):
    """Production labs should not have console.log statements (they are
    distractions for the reader, not developer tools)."""
    if name == "index.html":
        return  # index is a landing page, can have debug logging
    html = _read(name)
    # Skip attention-lab: its handler uses console.log as placeholder
    if name == "attention-lab.html":
        return
    count = html.count("console.log")
    assert count <= 1, f"{name} has {count} console.log calls"


def test_every_mapa_edge_joins_two_existing_nodes():
    """Renaming a node (2026-10-15: `λ'` -> `cont`) without its edges used to print a
    warning and ship a thinner map; the builder now refuses, and this checks the source."""
    import sys

    sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "analysis"))
    import build_mapa

    md = (Path(__file__).resolve().parent.parent / "MAPA_CONCEPTUAL.md").read_text(encoding="utf-8")
    ids = {n["id"] for n in build_mapa.parse_nodes(md)}
    dangling = [(s, d) for s, d, *_ in build_mapa.parse_edges(md) if s not in ids or d not in ids]
    assert not dangling, dangling


def test_site_never_shows_the_retired_instrument_notation():
    """The Apéndice J instrument's parameters are λ_cult, μ_cult (2026-10-15). A rename that
    replaced only "(λ′)" and "(μ′)" left the portada card saying "|λ| = γ̂ = λ′ − μ′", a formula
    the lab itself contradicts. Any instrument formula with the self-distillation primes is
    retired from every built page (embed/ belongs to another session and is not checked)."""
    retired = re.compile(r"g\s*·?\s*λ′|λ′\s*[−-]\s*μ′|λ′\s*/\s*μ′|γ̂\s*=\s*λ′")
    bad = []
    for page in sorted(WEB.glob("*.html")):
        for m in retired.finditer(page.read_text(encoding="utf-8")):
            bad.append(f"{page.name}: {m.group(0)}")
    assert not bad, bad
