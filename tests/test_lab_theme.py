"""Tests for analysis/lab_theme.py and its use across the 6 interactive labs.

Scoped to this DESIGN.md-application change only (see plan-eng-review,
2026-07-11) — the other 9 analysis/build_*.py scripts remain untested,
matching the project's prior no-tests convention for build scripts in
general. This is the one deliberate exception, per explicit user choice.
"""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

import lab_theme  # noqa: E402

REQUIRED_VARS = [
    "--accent",
    "--accent-soft",
    "--ochre",
    "--ochre-soft",
    "--wichi",
    "--wichi-soft",
    "--font-display",
    "--font-body",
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
        "--ochre",
        "--wichi",
        "--verdict-converge",
        "--verdict-cycle",
        "--verdict-escape",
    ]:
        assert var in dark_block, f"{var} missing from dark-mode :root block"


def test_font_links_reference_fraunces_and_dm_sans():
    assert "Fraunces" in lab_theme.FONT_LINKS
    assert "DM+Sans" in lab_theme.FONT_LINKS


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
        assert "<!--FONT_LINKS-->" not in html, (
            f"{name}: FONT_LINKS placeholder not substituted"
        )
        assert "/*THEME*/" not in html, f"{name}: THEME placeholder not substituted"
        assert "Fraunces" in html, f"{name}: missing Fraunces font link"
        assert "DM+Sans" in html, f"{name}: missing DM Sans font link"
        assert 'href="site.css"' in html, (
            f"{name}: not linking to the shared site.css that carries the theme"
        )
        assert "-apple-system,BlinkMacSystemFont" not in html, (
            f"{name}: old system-ui font stack still present"
        )


def test_verdict_classes_use_css_vars_not_hardcoded_hex():
    hardcoded = ["#dff0d8", "#fdf3d0", "#f5d6d0", "#d8e6f5", "#2f6b2f", "#8a6d1a"]
    for name in ["build_meta_lab", "build_reglas_lab"]:
        html = _render(name)
        for hex_code in hardcoded:
            assert hex_code not in html, (
                f"{name}: hardcoded verdict color {hex_code} still present"
            )


def test_dead_ayuda_verdict_class_removed():
    html = _render("build_meta_lab")
    assert "verdict.ayuda" not in html, (
        "dead .verdict.ayuda class should have been deleted"
    )
