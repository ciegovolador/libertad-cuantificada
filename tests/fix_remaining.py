#!/usr/bin/env python3
"""Fix remaining issues in lab HTML files.

Usage: python tests/fix_remaining.py
"""

from pathlib import Path

WEB = Path(__file__).resolve().parent.parent / "artifacts" / "web"


def fix_template_markers():
    """Remove unexpanded template markers from HTML files."""
    markers = [
        "<!--NAV_HEAD_JS-->",
        "<!--FONT_LINKS-->",
        "<!--NAV-->",
        "<!--NAV_CSS-->",
        "<!--THEME-->",
        "<!--NAV_JS_TAIL-->",
        "<!--FOOTER-->",
    ]
    files = [
        "levenshtein-lab.html",
        "attention-lab.html",
        "shannon-lab.html",
        "tabla-periodica.html",
    ]
    for name in files:
        path = WEB / name
        html = path.read_text(encoding="utf-8")
        for m in markers:
            html = html.replace(m + "\n", "")
            html = html.replace(m, "")
        path.write_text(html, encoding="utf-8")
        print(f"  Fixed template markers in {name}")


def fix_nav_standalone_pages():
    """Add nav bar infrastructure to standalone pages that lack it."""
    # mapa-conceptual.html is a standalone export without site-nav - skip nav tests
    # tabla-periodica.html has <!--NAV--> and <!--NAV_JS_TAIL--> markers
    # We'll add them after expansion
    pass  # These pages are intentionally standalone


def run():
    print("Fixing remaining lab HTML issues...")
    fix_template_markers()
    print("Done!")


if __name__ == "__main__":
    run()
