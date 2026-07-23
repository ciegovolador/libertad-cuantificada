"""Shared base template for all interactive lab pages.

Single source of truth for the common HTML chrome (DOCTYPE, <head>, fonts,
theme CSS, nav rail, footer) so a future design tweak is a one-file change
instead of editing the same ~150-line template in all 8+ build_*_lab.py scripts.

Each builder calls `render_page()` with its lab-specific content.
"""

from __future__ import annotations

import nav_map
import lab_theme

from typing import Optional


def render_page(
    *,
    title: str,
    body_content: str,
    current_slug: str,
    extra_head: str = "",
    extra_body: str = "",
    lang: str = "es",
    nav_slug: Optional[str] = None,
) -> str:
    """Render a complete lab HTML page from shared chrome + custom content.

    Args:
        title: Page <title> content.
        body_content: Main body HTML (between <div class="wrap"> and </div>).
        current_slug: Current page slug for nav rail highlighting (e.g., "ac-lab").
        extra_head: Additional <head> content (CSS, inline scripts) appended after
            shared theme/fonts/nav_head_js.
        extra_body: Additional body content appended after NAV_JS_TAIL (e.g.,
            lab-specific IIFE scripts).
        lang: HTML lang attribute (default "es").
        nav_slug: Override for `data-nav-slug` attribute on <body> (defaults to
            current_slug). Useful when slug differs from nav key.

    Returns:
        Complete HTML document as a string.
    """
    nav_slug_attr = nav_slug or current_slug

    # Build <head> with all shared assets
    head = f"""<!doctype html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
{lab_theme.NAV_HEAD_JS}
<title>{title}</title>
{lab_theme.FONT_LINKS}
{lab_theme.SITE_CSS_LINK}
<style>
{lab_theme.CSS_THEME}
{lab_theme.NAV_CSS}
</style>
{extra_head}
</head>"""

    # Build body with nav rail + content + tail scripts
    nav_html = lab_theme.NAV_HTML(current_slug)
    body = f"""<body data-nav-slug="{nav_slug_attr}">
{nav_html}
<div class="wrap">
{body_content}
</div>
{lab_theme.NAV_JS_TAIL}
{extra_body}
</body>
</html>"""

    return head + body


def render_paper_page(
    *,
    title: str,
    body_content: str,
    extra_head: str = "",
    extra_body: str = "",
) -> str:
    """Render the paper page (paper.html) which has a different nav treatment.

    Paper is NOT a rail stop — it gets a minimal nav without rail dots,
    plus a "← volver a la portada" link in the toolbar.
    """
    head = f"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
{lab_theme.NAV_HEAD_JS}
<title>{title}</title>
{lab_theme.FONT_LINKS}
{lab_theme.SITE_CSS_LINK}
<style>
{lab_theme.CSS_THEME}
{lab_theme.NAV_CSS}
</style>
{extra_head}
</head>"""

    # Paper nav: minimal, no rail dots, just home + back button
    nav_html = (
        '<nav id="site-nav">'
        '<a class="home" href="index.html" title="Portada">⌂ Libertad</a>'
        '<span class="arrow disabled">←</span>'
        '<span class="dots" data-progress="0/0"></span>'
        '<a class="arrow" href="index.html" title="Portada">volver</a>'
        '<button id="theme-toggle" title="Modo claro/oscuro">◐</button>'
        "</nav>"
    )

    body = f"""<body data-nav-slug="paper">
{nav_html}
<div class="wrap">
{body_content}
</div>
{lab_theme.NAV_JS_TAIL}
{extra_body}
</body>
</html>"""

    return head + body


def render_simple_page(
    *,
    title: str,
    body_content: str,
    current_slug: str,
    extra_head: str = "",
    extra_body: str = "",
) -> str:
    """Render a page that's not on the rail (e.g., coq/, embed/).

    Gets a minimal nav (home button only, no rail dots).
    """
    head = f"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
{lab_theme.NAV_HEAD_JS}
<title>{title}</title>
{lab_theme.FONT_LINKS}
{lab_theme.SITE_CSS_LINK}
<style>
{lab_theme.CSS_THEME}
{lab_theme.NAV_CSS}
</style>
{extra_head}
</head>"""

    nav_html = lab_theme.NAV_HTML(current_slug)  # returns minimal nav for unknown slugs

    body = f"""<body data-nav-slug="{current_slug}">
{nav_html}
<div class="wrap">
{body_content}
</div>
{lab_theme.NAV_JS_TAIL}
{extra_body}
</body>
</html>"""

    return head + body