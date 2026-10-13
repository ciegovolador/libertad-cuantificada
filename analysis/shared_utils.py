"""Shared utilities for the analysis build scripts.

Single source of truth for slug generation, anchor validation, and other
common operations across build_web.py, nav_map.py, and tests.
"""

import re


def slugify(text: str) -> str:
    """Generate a URL-safe slug from heading text.

    Matches build_web.py's original algorithm exactly.
    """
    text = re.sub(r"[^\w\s-]", "", text, flags=re.UNICODE).strip().lower()
    text = re.sub(r"[-\s]+", "-", text)
    return text or "sec"


def compute_paper_anchor(text: str) -> str:
    """Compute the anchor ID that build_web.py's retag_headers() would assign.

    This mirrors the SLUG logic in build_web.py:retag_headers() for consistency
    between validation and actual HTML generation: `F.n` entries get the
    `f-{letter}-{n}` scheme, everything else falls through to slugify()[:80].

    Deliberately NOT mirrored (verified 2026-09-26): retag_headers also matches
    `^(\d+(?:\.\d+)*)[\.\s]` and `^Apéndice\s+([A-Z])\b`, but only to populate
    its sec_map/apx_map lookup tables -- neither affects the slug. Copies of
    those two regexes lived here unused; removing them changes nothing, and
    this note exists so they do not get restored as if they were missing.
    """
    f_match = re.match(r"^(F)\.(\d+)\b", text)

    if f_match:
        return f"f-{f_match.group(1).lower()}-{f_match.group(2)}"
    else:
        return slugify(text)[:80]


def validate_paper_anchors(route: list[dict], paper_path: str) -> list[str]:
    """Validate that all paper_anchor values in route match live headings in paper.md.

    Returns list of error strings (empty if all valid).
    """
    paper = open(paper_path, encoding="utf-8").read()
    headings = re.findall(r"^#{2,3} (.+)$", paper, flags=re.MULTILINE)
    live_anchors = {compute_paper_anchor(h) for h in headings}

    errors = []
    for entry in route:
        anchor = entry.get("paper_anchor", "")
        if anchor and anchor not in live_anchors:
            errors.append(
                f"{entry['slug']}: paper_anchor {anchor!r} not found in "
                f"manuscript/paper.md headings. Heading was probably reworded."
            )
    return errors


def validate_paper_html_anchors(route: list[dict], paper_html_path: str) -> list[str]:
    """Validate that all paper_anchor values in route match actual id attributes
    in the generated paper.html (the file links point to).

    Returns list of error strings (empty if all valid).
    """
    paper_html = open(paper_html_path, encoding="utf-8").read()
    live_ids = set(re.findall(r' id="([^"]+)"', paper_html))

    errors = []
    for entry in route:
        anchor = entry.get("paper_anchor", "")
        if anchor and anchor not in live_ids:
            errors.append(
                f"{entry['slug']}: paper_anchor {anchor!r} not found in "
                f"artifacts/web/paper.html id attributes. "
                f"Paper heading was probably reworded or anchor doesn't match build_web.py's ID generation."
            )
    return errors
