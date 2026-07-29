"""Shared base HTML template for all build scripts.

Single source of truth for the common HTML shell (DOCTYPE, <head>, fonts,
theme CSS, nav rail, footer scaffolding). Each builder becomes a content
provider only — no more duplicated 300-line templates.

Usage:
    from template_base import render_page
    html = render_page(
        title="My Page",
        body_html="<main>...</main>",
        current_slug="my-slug",
        head_css="<style>...</style>",
        body_js="<script>...</script>",
    )
"""

from typing import Optional

import lab_theme
import nav_map


def render_page(
    title: str,
    body_html: str = "",
    current_slug: str = "",
    *,
    head_css: str = "",
    head_js: str = "",
    body_js: str = "",
    include_nav: bool = True,
    include_site_css: bool = True,
    extra_head: str = "",
    # Backwards compat alias
    body_content: str = None,
) -> str:
    """Render a complete self-contained HTML page.

    Args:
        title: Page <title> content.
        body_html: The main body content (inside <body>).
        current_slug: Current nav slug (for nav rail highlighting).
        head_css: Additional <style> content for <head>.
        head_js: Additional <script> content for <head> (before body).
        body_js: Additional <script> content for end of <body>.
        include_nav: Whether to include the shared nav rail.
        include_site_css: Whether to include <link rel="stylesheet" href="site.css">.
        extra_head: Any additional raw HTML to inject in <head>.
        body_content: Deprecated alias for body_html (for backwards compat).
    """
    if body_content is not None and body_html == "":
        body_html = body_content
    elif body_content is not None:
        # Both provided, body_html takes precedence
        pass
    # Build the nav rail (or empty string if not included)
    nav_html = lab_theme.NAV_HTML(current_slug) if include_nav else ""

    # Build the site.css link
    site_css_link = lab_theme.SITE_CSS_LINK if include_site_css else ""

    # Build the nav head JS (theme restore before paint)
    nav_head_js = lab_theme.NAV_HEAD_JS

    # Build the nav tail JS (visited tracking, progress bar)
    nav_js_tail = lab_theme.NAV_JS_TAIL if include_nav else ""

    html = f"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
{nav_head_js}
{head_js}
<title>{title}</title>
{lab_theme.FONT_LINKS}
{site_css_link}
<style>
{lab_theme.CSS_THEME}
{lab_theme.NAV_CSS}
{head_css}
</style>
{extra_head}
</head>
<body data-nav-slug="{current_slug}">
{nav_html}
{body_html}
{nav_js_tail}
{body_js}
</body>
</html>
"""
    return html


def render_lab_page(
    title: str,
    body_html: str,
    slug: str,
    *,
    head_css: str = "",
    body_js: str = "",
    footer_html: str = "",
) -> str:
    """Convenience wrapper for lab pages with standard footer.

    Args:
        title: Page title.
        body_html: Main content (without footer).
        slug: Current lab slug (must be in nav_map.RAIL_STOPS).
        head_css: Additional CSS for <head>.
        body_js: Additional JS for end of <body>.
        footer_html: Footer content (prev/next/glossary links).
    """
    entry = nav_map.entry_for(slug)
    nxt = nav_map.next_slug(slug)
    prv = nav_map.prev_slug(slug)

    next_link = (
        f'<a href="{nxt}.html">Siguiente en la ruta \u2192 {nav_map.entry_for(nxt)["title"]}</a>'
        if nxt
        else ""
    )
    prev_link = f'<a href="{prv}.html">\u2190 {nav_map.entry_for(prv)["title"]}</a>' if prv else ""

    if footer_html == "":
        footer_html = (
            '<p class="note">'
            + (prev_link + " \u00b7 " if prev_link else "")
            + (next_link + " \u00b7 " if next_link else "")
            + f'<a href="paper.html#{entry["paper_anchor"]}">volver a su secci\u00f3n del paper</a> \u00b7 '
            + '<a href="paper.html#ap\u00e9ndice-k-glosario-de-t\u00e9rminos-externos">glosario</a>'
            + "</p>"
        )

    full_body = f'<div class="wrap">{body_html}{footer_html}</div>'

    return render_page(
        title=title,
        body_html=full_body,
        current_slug=slug,
        head_css=head_css,
        body_js=body_js,
        include_nav=True,
        include_site_css=True,
    )


def render_paper_page(
    title: str,
    body_html: str,
    *,
    head_css: str = "",
    body_js: str = "",
    current_slug: str = "paper",
) -> str:
    """Render the paper.html page (no nav rail, but includes theme/toggle)."""
    return render_page(
        title=title,
        body_html=body_html,
        current_slug=current_slug,
        head_css=head_css,
        body_js=body_js,
        include_nav=False,
        include_site_css=False,  # paper has its own embedded styles
    )


def render_portada_page(
    title: str,
    body_html: str,
    *,
    head_css: str = "",
    body_js: str = "",
) -> str:
    """Render the portada/index.html page (special nav without rail dots)."""
    return render_page(
        title=title,
        body_html=body_html,
        current_slug="portada",
        head_css=head_css,
        body_js=body_js,
        include_nav=True,
        include_site_css=False,
    )


def render_coq_page(
    title: str,
    body_html: str,
    *,
    head_css: str = "",
    body_js: str = "",
) -> str:
    """Render Coq page (no nav rail, no site.css)."""
    return render_page(
        title=title,
        body_html=body_html,
        current_slug="coq",
        head_css=head_css,
        body_js=body_js,
        include_nav=False,
        include_site_css=False,
    )


def render_reference_page(
    title: str,
    body_html: str,
    slug: str,
    *,
    head_css: str = "",
    body_js: str = "",
) -> str:
    """Render reference pages (mapa-conceptual, tabla-periodica) with nav rail."""
    return render_page(
        title=title,
        body_html=f'<div class="wrap">{body_html}</div>',
        current_slug=slug,
        head_css=head_css,
        body_js=body_js,
        include_nav=True,
        include_site_css=True,
    )