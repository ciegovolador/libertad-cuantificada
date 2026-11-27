"""Tests for the cross-page navigation layer (nav_map.py, lab_theme.py's
NAV_* additions, build_portada.py) added by plan-eng-review's "UX entry
point" pass (2026-07-11/12). Scoped to this change per that review's D3 —
matches the project's established pytest precedent (tests/test_lab_theme.py).
"""

import importlib
import re
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

import lab_theme  # noqa: E402
import nav_map  # noqa: E402
import shared_utils  # noqa: E402

LAB_SLUGS = [
    "campo-lab",
    "sc-lab",
    "meta-lab",
    "continuacion-lab",
    "reglas-lab",
    "ac-lab",
    "ac-blando-lab",
    "levenshtein-lab",
    "attention-lab",
    "lewin-lab",
    "shannon-lab",
]
REFERENCE_SLUGS = ["tabla-periodica", "mapa-conceptual"]
RAIL_SLUGS = LAB_SLUGS + REFERENCE_SLUGS
LAB_MODULES = {
    "campo-lab": "build_campo_lab",
    "sc-lab": "build_sc_lab",
    "meta-lab": "build_meta_lab",
    "continuacion-lab": "build_continuacion_lab",
    "reglas-lab": "build_reglas_lab",
    "ac-lab": "build_ac_lab",
    "ac-blando-lab": "build_ac_blando_lab",
    "levenshtein-lab": "build_levenshtein_lab",
    "attention-lab": "build_attention_lab",
    "lewin-lab": "build_lewin_lab",
    "shannon-lab": "build_shannon_lab",
}


def _render(slug: str) -> str:
    return importlib.import_module(LAB_MODULES[slug]).render()


# ---------------------------------------------------------------- nav_map --


def test_route_has_seven_rail_stops_in_lab_order():
    rail_slugs = [e["slug"] for e in nav_map.RAIL_STOPS]
    assert rail_slugs == RAIL_SLUGS


def test_route_slugs_unique():
    slugs = [e["slug"] for e in nav_map.ROUTE]
    assert len(slugs) == len(set(slugs))


def test_every_entry_has_nonempty_paper_anchor():
    for e in nav_map.ROUTE:
        assert e["paper_anchor"], f"{e['slug']} has an empty paper_anchor"


def test_every_rail_stop_except_last_has_next_phrase():
    for e in nav_map.RAIL_STOPS[:-1]:
        assert e["next_phrase"], f"{e['slug']} has an empty next_phrase"


def test_next_prev_slug_chain():
    assert nav_map.next_slug("campo-lab") == "sc-lab"
    assert nav_map.prev_slug("sc-lab") == "campo-lab"
    assert nav_map.next_slug("sc-lab") == "meta-lab"
    assert nav_map.prev_slug("meta-lab") == "sc-lab"
    assert nav_map.prev_slug("campo-lab") is None
    assert nav_map.next_slug("mapa-conceptual") is None  # last rail stop


def test_entry_for_unknown_slug_raises():
    with pytest.raises(KeyError):
        nav_map.entry_for("does-not-exist")


@pytest.mark.after_build
def test_anchor_drift_paper_html_ids_match_route():
    """Validates that nav_map.py's paper_anchor values match
    actual id attributes in artifacts/web/paper.html (the file links point to).
    """
    paper_html_path = ROOT / "artifacts" / "web" / "paper.html"
    errors = shared_utils.validate_paper_html_anchors(nav_map.ROUTE, paper_html_path)
    assert not errors, "\n".join(errors)


# -------------------------------------------------------------- lab_theme --


def test_nav_html_renders_exactly_six_rail_slugs():
    html = lab_theme.NAV_HTML("meta-lab")
    # 7 labs + tabla-periodica + mapa-conceptual = 9 rail stops
    for slug in LAB_SLUGS + ["tabla-periodica", "mapa-conceptual"]:
        assert f'data-visited-key="{slug}"' in html
    # coq must NOT appear as a dot
    assert 'data-visited-key="coq"' not in html


def test_nav_html_marks_current_stop():
    html = lab_theme.NAV_HTML("reglas-lab")
    assert 'class="current"' in html
    # exactly one dot should carry the current class
    assert html.count('class="current"') == 1


def test_nav_head_js_is_theme_restore_only():
    assert "libertad-theme" in lab_theme.NAV_HEAD_JS
    assert "<script>" in lab_theme.NAV_HEAD_JS


def test_nav_js_tail_references_visited_key():
    assert "libertad-visitado" in lab_theme.NAV_JS_TAIL


def test_nav_js_tail_records_last_route_for_portada_resume():
    """Regression (design/eng pass 2026-07-12): build_portada.py's 'Continuar
    donde quedaste' button reads localStorage 'libertad-ruta', but nothing
    ever wrote that key — the resume feature was dead. NAV_JS_TAIL must
    record the current slug so the portada can resume."""
    assert "libertad-ruta" in lab_theme.NAV_JS_TAIL


def test_portada_coq_card_links_to_directory_index():
    """Regression: coq is artifacts/web/coq/index.html (a directory), not
    coq.html — the flat href 404'd from the portada grid."""
    import build_portada

    html = build_portada.render()
    assert 'href="coq/index.html"' in html
    assert 'href="coq.html"' not in html


# ----------------------------------------------------- build_*_lab.py x6 --


def test_all_labs_have_nav_before_wrap_div():
    for slug in LAB_SLUGS:
        html = _render(slug)
        nav_pos = html.find('id="site-nav"')
        wrap_pos = html.find('<div class="wrap"')
        assert nav_pos != -1 and wrap_pos != -1
        assert nav_pos < wrap_pos, f"{slug}: nav rail should render before .wrap"


def test_all_labs_theme_restore_is_in_head_not_body_script():
    """D1's FOUC fix: the theme-restore call must happen via NAV_HEAD_JS in
    <head>, and must NOT reappear as a second restore inside the per-lab
    body <script> (that was the original bug — restoring late, after body
    had already rendered light-mode)."""
    for slug in LAB_SLUGS:
        html = _render(slug)
        head_end = html.index("</head>")
        assert "libertad-theme" in html[:head_end], f"{slug}: no theme restore in <head>"
        body_script_start = html.index("<script>", head_end)
        # the body's own script should only WRITE theme (on click), not
        # read-and-restore it a second time
        body_script = html[body_script_start:]
        assert "getItem('libertad-theme')" not in body_script, (
            f"{slug}: body script still restores theme — should only be in NAV_HEAD_JS"
        )


def test_all_labs_footer_has_route_and_paper_and_glossary_links():
    for slug in LAB_SLUGS:
        html = _render(slug)
        entry = nav_map.entry_for(slug)
        assert f'href="paper.html#{entry["paper_anchor"]}"' in html
        # regression vs QA session; anchor corrected 2026-08-21 (deep audit I.3) —
        # glosario moved Apéndice K -> I, the old anchor 404'd site-wide
        assert "apéndice-i-glosario-de-términos-externos" in html
        if nav_map.next_slug(slug):
            assert "Siguiente en la ruta" in html
        if nav_map.prev_slug(slug):
            assert f'href="{nav_map.prev_slug(slug)}.html"' in html


def test_no_unsubstituted_placeholders_in_any_lab():
    placeholders = [
        "<!--FONT_LINKS-->",
        "/*THEME*/",
        "/*NAV_CSS*/",
        "<!--NAV_HEAD_JS-->",
        "<!--NAV-->",
        "<!--NAV_JS_TAIL-->",
        "<!--FOOTER-->",
    ]
    for slug in LAB_SLUGS:
        html = _render(slug)
        for p in placeholders:
            assert p not in html, f"{slug}: unsubstituted placeholder {p!r}"


# --------------------------------------------------------- build_portada --


def test_portada_hero_has_one_primary_cta_and_two_secondary_links(monkeypatch):
    """Design-review fix (2026-07-12): the old three-door emoji-icon grid was
    the AI-slop feature-grid pattern. Replaced with one primary CTA (start
    from zero) + plain secondary links (paper, jump to grid) — asymmetric
    hierarchy instead of three identical boxes. 2026-09-15: README promised a
    PDF download link in the hero that the page never had; added
    "Descargar PDF" as a third secondary link, and asserted it here so the
    promise cannot drift again. Since 2026-10-16 the PDF link appears only when the build
    has a PDF (it is on demand and gitignored; CI builds --html-only), so both states are
    checked: never a dead link, never a missing one."""
    import re

    import build_portada
    import nav_map

    for available in (True, False):
        monkeypatch.setattr(nav_map, "paper_pdf_available", lambda a=available: a)
        html = build_portada.render()
        assert html.count('class="cta"') == 3  # welcome banner + hero CTA + continue banner
        assert html.count('class="secondary-links"') == 1
        m = re.search(r'<div class="secondary-links">(.*?)</div>', html, re.DOTALL)
        assert m and m.group(1).count("<a ") == (3 if available else 2)
        for href in ("paper.html", "mapa-conceptual.html"):
            assert f'href="{href}"' in m.group(1)
        # the link is versioned, paper.pdf?v=<content hash>, so no cache can pin an old copy (2026-11-13)
        assert bool(re.search(r'href="paper\.pdf\?v=[0-9a-f]+"', html)) == available


def test_portada_reuses_all_lab_eli5_texts_verbatim():
    import build_portada

    html = build_portada.render()
    for slug in LAB_SLUGS:
        eli5 = build_portada.extract_eli5(slug)
        assert eli5 in html, f"{slug}'s .eli5 text not found verbatim in portada"


def test_portada_no_unsubstituted_placeholders():
    import build_portada

    html = build_portada.render()
    for p in [
        "<!--FONT_LINKS-->",
        "/*THEME*/",
        "/*NAV_CSS*/",
        "<!--NAV_HEAD_JS-->",
        "<!--NAV-->",
        "<!--CARDS-->",
    ]:
        assert p not in html, f"portada: unsubstituted placeholder {p!r}"


def test_portada_grid_has_one_card_per_route_entry():
    import build_portada

    html = build_portada.render()
    assert html.count('class="card"') == len(nav_map.ROUTE) - 1  # portada has no self-card


def test_portada_cards_have_no_nested_anchors():
    """Regression: a card/door originally contained a nested <a href="paper.pdf">
    inside the outer <a class="door">, which is invalid HTML — browsers
    auto-close the outer anchor early, breaking the flex layout (caught by
    /plan-eng-review's manual QA pass, 2026-07-12, screenshot showed a
    stray floating box). Every card's markup between its opening <a
    class="card" and closing </a> must contain no other <a>."""
    import build_portada

    html = build_portada.render()
    for m in re.finditer(r'<a class="card"[^>]*>(.*?)</a>', html, re.DOTALL):
        assert "<a " not in m.group(1), "card contains a nested <a> tag"
