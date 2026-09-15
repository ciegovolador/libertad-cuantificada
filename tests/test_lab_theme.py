"""Tests for analysis/lab_theme.py and its use across the 6 interactive labs.

Scoped to this DESIGN.md-application change only (see plan-eng-review,
2026-07-11) — the other 9 analysis/build_*.py scripts remain untested,
matching the project's prior no-tests convention for build scripts in
general. This is the one deliberate exception, per explicit user choice.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

import lab_theme  # noqa: E402

REQUIRED_VARS = [
    "--accent",
    "--accent-soft",
    "--accent-text",
    "--primary",
    "--primary-ink",
    "--primary-soft",
    "--secondary",
    "--secondary-ink",
    "--secondary-soft",
    "--tertiary",
    "--tertiary-ink",
    "--tertiary-soft",
    "--ochre",
    "--ochre-text",
    "--ochre-soft",
    "--wichi",
    "--wichi-soft",
    "--font-display",
    "--font-body",
    "--font-mono",
]

LAB_MODULES = [
    "build_campo_lab",
    "build_meta_lab",
    "build_continuacion_lab",
    "build_reglas_lab",
    "build_ac_blando_lab",
    "build_ac_lab",
]


def test_theme_has_required_vars_light():
    for var in REQUIRED_VARS:
        assert var in lab_theme.CSS_THEME, f"{var} missing from CSS_THEME (light block)"


def test_theme_has_dark_mode_pairs():
    # New format uses @media (prefers-color-scheme: dark) with :root:not([data-theme="light"])
    dark_block = lab_theme.CSS_THEME.split("@media (prefers-color-scheme: dark)")[1]
    dark_block = dark_block.split("@media")[0]
    for var in [
        "--accent",
        "--accent-text",
        "--ochre",
        "--ochre-text",
        "--wichi",
        "--verdict-converge",
        "--verdict-cycle",
        "--verdict-escape",
        "--primary",
        "--primary-ink",
        "--primary-soft",
        "--secondary",
        "--secondary-ink",
        "--secondary-soft",
        "--tertiary",
        "--tertiary-ink",
        "--tertiary-soft",
    ]:
        assert var in dark_block, f"{var} missing from dark-mode :root block"


def test_font_links_reference_fraunces_and_dm_sans():
    assert "Fraunces" in lab_theme.FONT_LINKS
    assert "DM+Sans" in lab_theme.FONT_LINKS
    assert "JetBrains+Mono" in lab_theme.FONT_LINKS


def _render(module_name: str) -> str:
    import importlib

    mod = importlib.import_module(module_name)
    return mod.render()


def test_all_labs_use_shared_theme_and_new_fonts():
    # Theme colors/fonts now live in the shared external site.css (one file,
    # linked by every lab) rather than inlined per page -- CSS_THEME is its
    # single source of truth, checked directly here (same convention as
    # test_theme_light_block_has_required_vars above).
    assert "Fraunces" in lab_theme.CSS_THEME, "missing Fraunces in CSS_THEME"
    assert "DM Sans" in lab_theme.CSS_THEME, "missing DM Sans in CSS_THEME"
    assert "#c9962e" in lab_theme.CSS_THEME, "missing ochre hex in CSS_THEME"
    assert "#2f5d8a" in lab_theme.CSS_THEME, "missing wichí hex in CSS_THEME"
    for name in LAB_MODULES:
        html = _render(name)
        assert "<!--FONT_LINKS-->" not in html, f"{name}: FONT_LINKS placeholder not substituted"
        assert "/*THEME*/" not in html, f"{name}: THEME placeholder not substituted"
        assert "Fraunces" in html, f"{name}: missing Fraunces font link"
        assert "DM+Sans" in html, f"{name}: missing DM Sans font link"
        assert 'href="site.css' in html, (
            f"{name}: not linking to the shared site.css (with cache-busting "
            "href) that carries the theme"
        )
        assert 'href="site.css?v=' in html, (
            f"{name}: site.css href must carry the content hash so a stale SW "
            "cache key misses and the theme can never be pinned old"
        )
        assert "-apple-system,BlinkMacSystemFont" not in html, (
            f"{name}: old system-ui font stack still present"
        )


def test_verdict_classes_use_css_vars_not_hardcoded_hex():
    hardcoded = ["#dff0d8", "#fdf3d0", "#f5d6d0", "#d8e6f5", "#2f6b2f", "#8a6d1a"]
    for name in ["build_meta_lab", "build_reglas_lab"]:
        html = _render(name)
        for hex_code in hardcoded:
            assert hex_code not in html, f"{name}: hardcoded verdict color {hex_code} still present"


def test_dead_ayuda_verdict_class_removed():
    html = _render("build_meta_lab")
    assert "verdict.ayuda" not in html, "dead .verdict.ayuda class should have been deleted"


def test_site_css_matches_css_theme_token_sets():
    """site.css and lab_theme.CSS_THEME are the same palette, hand-duplicated on
    purpose (one file is linked by the single-file pages, the other is inlined
    by build_portada). They must never drift: any token edit happens on CSS_THEME
    and lands in site.css in the same pass. Compare {var: value} sets PER BLOCK
    (light :root, data-theme dark, media dark) so a value change in just one
    block is caught; normalize whitespace so line-wrapping differences (a token
    spread over two lines in the Python string vs one line in the .css file)
    don't count as a change.
    """
    import re

    site_css = (ROOT / "artifacts" / "web" / "site.css").read_text(encoding="utf-8")

    def token_map(text: str) -> dict[str, str]:
        out = {}
        for var, value in re.findall(r"(--[a-z0-9-]+):\s*([^;]+);", text):
            out[var] = re.sub(r"\s+", " ", value).strip()
        return out

    def block_tokens(text: str, start: str, boundaries: tuple[str, ...]) -> dict[str, str]:
        begin = text.index(start)
        ends = [m for m in boundaries if text.find(m, begin) != -1]
        finish = min(text.find(m, begin) for m in ends) if ends else len(text)
        return token_map(text[begin:finish])

    for label, start, boundaries in [
        (
            "light :root",
            ":root {",
            (':root[data-theme="dark"]', "@media (prefers-color-scheme: dark)"),
        ),
        (
            'dark :root[data-theme="dark"]',
            ':root[data-theme="dark"] {',
            ("@media (prefers-color-scheme: dark)",),
        ),
        ("dark media query", "@media (prefers-color-scheme: dark)", ()),
    ]:
        theme_block = block_tokens(lab_theme.CSS_THEME, start, boundaries)
        css_block = block_tokens(site_css, start, boundaries)
        assert theme_block == css_block, (
            f"{label} block disagrees between CSS_THEME (analysis/lab_theme.py) "
            f"and artifacts/web/site.css. Both carry the same palette by hand; "
            f"edit them in the same pass."
        )


def test_site_css_nav_block_mirrors_nav_css():
    """The shared nav rail (lab_theme.NAV_CSS) must be present VERBATIM in both
    mirror files (artifacts/web/site.css and its coq copy). Reference pages
    (mapa-conceptual.html, tabla-periodica.html) carry no inline nav CSS — their
    rail is served only by site.css — so a stale mirror silently reverts the
    Exposición rail register (48px bar, round dots, code-bg toggle, no 44px
    floor) across every lab + reference page while tests stay green
    (2026-09-10; same failure family as the dark-accent incident). Any edit to
    NAV_CSS must land here in the same pass.
    """
    nav = lab_theme.NAV_CSS
    nav_section = nav[nav.index(".skip-link") : nav.index("/* Tour engine UI")].rstrip()
    for rel in ("artifacts/web/site.css", "artifacts/web/coq/site.css"):
        css = (ROOT / rel).read_text(encoding="utf-8")
        assert nav_section in css, (
            f"{rel} drifted from lab_theme.NAV_CSS. The nav rail is mirrored "
            f"here for reference pages; after any edit to NAV_CSS, copy its "
            f"nav section (skip-link → coarse-pointer block) into {rel} in the "
            f"same pass."
        )


def _luminance(hex_color: str) -> float:
    hex_color = hex_color.lstrip("#")
    if len(hex_color) != 6:
        raise ValueError(f"not a 6-digit hex: {hex_color}")

    def linear(c: float) -> float:
        c /= 255.0
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

    r, g, b = (int(hex_color[i : i + 2], 16) for i in (0, 2, 4))
    return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)


def _contrast(a: str, b: str) -> float:
    x, y = sorted((_luminance(a), _luminance(b)), reverse=True)
    return (x + 0.05) / (y + 0.05)


# The -text role tokens exist precisely because the base color doubles as a data
# fill/canvas color (escape, converge, ochre) where darkening would change data
# meaning. Text on the page background must clear WCAG AA (4.5:1); a future
# palette that darkens a base color instead, or forgets the -text variant, is a
# regression to the 2.5:1 captions the 2026-09-09 audit flagged.
TEXT_ROLE_TOKENS_AA_ON_LIGHT_BG = {
    "--ochre-text": 4.5,
    "--verdict-converge-text": 4.5,
    "--verdict-escape-text": 4.5,
}


def _light_block_tokens() -> dict[str, str]:
    begin = lab_theme.CSS_THEME.index(":root {")
    end = lab_theme.CSS_THEME.index(':root[data-theme="dark"]')
    return dict(re.findall(r"(--[a-z0-9-]+):\s*([^;]+);", lab_theme.CSS_THEME[begin:end]))


def test_text_role_tokens_meet_wcag_aa_on_light_bg():
    tokens = _light_block_tokens()
    bg = tokens["--bg"]
    for token, floor in TEXT_ROLE_TOKENS_AA_ON_LIGHT_BG.items():
        assert token in tokens, f"{token} missing from the light theme block"
        ratio = _contrast(tokens[token], bg)
        assert ratio >= floor, (
            f"{token}={tokens[token]} on {bg} is {ratio:.2f}:1, below the "
            f"{floor}:1 floor for small text"
        )
