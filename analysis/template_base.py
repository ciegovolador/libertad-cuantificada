"""Shared template base for lab pages.

Eliminates ~300 lines of duplicated HTML boilerplate across 8 builders.
Each builder provides: TITLE, CSS, BODY_CONTENT, and optionally FOOTER.
"""

from typing import TypedDict


class LabPage(TypedDict):
    title: str
    css: str
    body_content: str
    slug: str  # for NAV_HTML and data-nav-slug
    footer: str | None


def render_page(page: LabPage, lab_theme_module) -> str:
    """Render a complete lab HTML page from structured parts."""
    slug = page["slug"]
    title = page["title"]
    css = page["css"]
    body = page["body_content"]
    footer = page.get("footer", "")

    # Get shared components from lab_theme
    nav_html = lab_theme_module.NAV_HTML(slug)
    nav_js_tail = lab_theme_module.NAV_JS_TAIL
    font_links = lab_theme_module.FONT_LINKS
    theme_css = lab_theme_module.CSS_THEME
    nav_head_js = lab_theme_module.NAV_HEAD_JS

    return f"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
{nav_head_js}
{font_links}
<style>
{theme_css}
{css}
</style>
</head>
<body data-nav-slug="{slug}">
{nav_html}
<main id="main">
{body}
</main>
{footer}
{nav_js_tail}
</body>
</html>"""
