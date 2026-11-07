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

from typing import Final

import lab_theme
import nav_map
import paper_refs

# Shared CSS for icon-plus-text buttons. The icon SVGs are injected by
# CANVAS_GUARD_JS (a JS enhancer re-applies them when a run/pause button
# swaps its label via textContent), so this is the only source of truth.
LAB_ICON_CSS: Final = r"""
  button.act, .preset, .seq-btn, .step-btn { display: inline-flex;
    align-items: center; gap: .45em; justify-content: center; }
  .btn-ic { flex: 0 0 auto; width: 1.1em; height: 1.1em; }
  .btn-ic + span { line-height: 1.2; }
"""

# Runs before the lab's own body script. If a <canvas> can't provide a 2D
# context (unsupported browser, resource exhaustion), replace it with a
# visible fallback instead of letting the lab fail into a silent blank box.
CANVAS_GUARD_JS: Final = """<script>
 (function () {
   var canvases = document.querySelectorAll('canvas');
   for (var i = 0; i < canvases.length; i++) {
     var c = canvases[i];
     var ok = false;
     try { ok = !!c.getContext('2d'); } catch (e) { ok = false; }
     if (!ok) {
       c.style.display = 'none';
       var fb = document.createElement('div');
       fb.className = 'canvas-fallback';
       fb.textContent = 'Este laboratorio necesita un navegador con soporte de canvas 2D.';
       c.parentNode.insertBefore(fb, c.nextSibling);
     }
   }
 })();
  // Canvas-first on narrow screens: labs with a single canvas lead with the
  // moving thing. Multi-canvas labs (sc/ac/continuacion/attention/levenshtein)
  // keep their own tab/scene ordering — skipping avoids reordering surprises.
  (function () {
    if (window.matchMedia('(max-width: 640px)').matches &&
        document.querySelectorAll('canvas').length === 1) {
      var c = document.querySelector('canvas');
      if (c && c.parentNode && c.parentNode.firstChild !== c) {
        c.parentNode.insertBefore(c, c.parentNode.firstChild);
      }
    }
  })();
  // Icon vocabulary for primary controls: prepend a recognizable glyph to
  // run/pause/reset/step buttons. Icon + existing text label together — the
  // toddler reads the shape, the reader the word. Matched on id, then on
  // label text, so labs that never touch textContent keep their icon.
  // A MutationObserver re-applies when a run button toggles Correr/Pausar.
  (function () {
    var ICONS = {
      play: '<svg class="btn-ic" viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M8 5.5v13l11-6.5z" fill="currentColor"/></svg>',
      pause: '<svg class="btn-ic" viewBox="0 0 24 24" aria-hidden="true" focusable="false"><rect x="7" y="6" width="3.6" height="12" rx="1" fill="currentColor"/><rect x="13.4" y="6" width="3.6" height="12" rx="1" fill="currentColor"/></svg>',
      reset: '<svg class="btn-ic" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false"><path d="M4 12a8 8 0 1 1 2.34 5.66"/><path d="M4 4v5h5"/></svg>',
      step: '<svg class="btn-ic" viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M6 6v12l7-6z" fill="currentColor"/><path d="M15.5 6v12" stroke="currentColor" stroke-width="2.2"/></svg>',
      sondear: '<svg class="btn-ic" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false"><circle cx="11" cy="11" r="6.5"/><path d="M20 20l-4.6-4.6"/></svg>'
    };
    function iconFor(btn) {
      var id = btn.id || '';
      if (/reset|clear/.test(id) || /reiniciar|limpiar/.test(btn.textContent)) return ICONS.reset;
      if (/step/.test(id) || /dar un paso|^paso/.test(btn.textContent.trim())) return ICONS.step;
      if (/sondear|probar/.test(id) || /sondear|probar/.test(btn.textContent)) return ICONS.sondear;
      if (/pause|pausar/.test(btn.textContent)) return ICONS.pause;
      if (/run|play/.test(id) || /correr|seguir|continuar|ejecutar/.test(btn.textContent)) return ICONS.play;
      return '';
    }
    function decorate(btn) {
      if (!btn || btn.querySelector('.btn-ic') || btn.getAttribute('data-no-ic')) return;
      var ic = iconFor(btn);
      if (ic) btn.insertAdjacentHTML('afterbegin', ic);
    }
    var btns = document.querySelectorAll('button.act, button.preset, .seq-btn, .step-btn, button[class*="tab"], .tabs button');
    for (var i = 0; i < btns.length; i++) decorate(btns[i]);
    var obs = new MutationObserver(function (mut) {
      for (var j = 0; j < mut.length; j++) {
        if (mut[j].type === 'characterData') {
          var b = mut[j].target.parentNode;
          while (b && b.nodeName !== 'BUTTON') b = b.parentNode;
          if (b && b.querySelector('.btn-ic')) { b.querySelector('.btn-ic').remove(); decorate(b); }
        }
      }
    });
    var target = document.body || document.documentElement;
    obs.observe(target, { childList: true, subtree: true, characterData: true });
  })();
  </script>
  """

# Appended after each lab's own CSS in the same <style> block, so at equal
# specificity the mobile rules win the cascade. Gives the labs that had zero
# @media of their own an intentional small-viewport layout.
MOBILE_CSS: Final = r"""
  @media (max-width: 640px) {
    body { padding: 1.25rem .75rem 3.5rem; }
    h1 { font-size: 1.3rem; }
    .tabs { flex-wrap: wrap; }
    input[type=range] { width: 100%; }
    .readout { grid-template-columns: repeat(2, 1fr); }
  }
  /* Coarse pointers (touch/tablet): toddler-safe targets, 64px floor on the
     controls that matter. Mouse stays at the existing compact sizes. */
  @media (pointer: coarse) {
    button.act, .cta, .preset, .seq-btn, .step-btn { min-height: 64px;
      font-size: 1.02rem; padding: .8em 1.2em; }
    input[type=range] { height: 44px; }
    input[type=range]::-webkit-slider-thumb { width: 30px; height: 30px; }
    input[type=range]::-moz-range-thumb { width: 30px; height: 30px; }
    .tabs button, .tabs a, .tabs label { min-height: 56px; padding: .6em 1em; }
    select, button:not(.act) { min-height: 56px; }
    #site-nav .arrow { min-width: 56px; min-height: 56px; }
    #site-nav .dots a { width: 12px; height: 12px; }
    #site-nav .dots a.current { width: 16px; height: 16px; }
    .readout { font-size: .95rem; }
    .readout b { font-size: 1.15rem; }
  }"""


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
    description: str = "",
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
        description: Page <meta name="description"> + og:description content.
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
    site_css_link = lab_theme.site_css_link() if include_site_css else ""

    # When site.css is linked it owns the theme + nav tokens (single source).
    # Only self-contained pages (no site.css link) inline them.
    inline_theme = "" if include_site_css else lab_theme.CSS_THEME
    inline_nav = "" if include_site_css else lab_theme.NAV_CSS

    # Build the nav head JS (theme restore before paint)
    nav_head_js = lab_theme.NAV_HEAD_JS

    # Build the nav tail JS (visited tracking, progress bar)
    nav_js_tail = lab_theme.NAV_JS_TAIL if include_nav else ""

    # Meta description + Open Graph (only when a description is provided)
    meta_html = ""
    if description:
        meta_html = (
            f'<meta name="description" content="{description}">\n'
            f'<meta property="og:title" content="{title}">\n'
            f'<meta property="og:description" content="{description}">\n'
            '<meta property="og:type" content="website">\n'
            '<meta property="og:site_name" content="Libertad cuantificada">\n'
            '<meta property="og:locale" content="es_ES">\n'
        )

    # Skip-link: first element in <body>, only when the nav rail is present.
    skip_link = (
        '<a class="skip-link" href="#contenido">Saltar al contenido</a>\n'
        if include_nav
        else ""
    )

    html = f"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="theme-color" content="#fbfaf7">
<link rel="manifest" href="site.webmanifest">
{nav_head_js}
{head_js}
{meta_html}<title>{title}</title>
{lab_theme.FONT_LINKS}
{site_css_link}
<style>
{inline_theme}
{inline_nav}
{head_css}
</style>
{extra_head}
</head>
<body data-nav-slug="{current_slug}">
{skip_link}{nav_html}
{body_html}
{nav_js_tail}
{body_js}
</body>
</html>
"""
    # Stable paper references ([[ref:<uuid>]]) become the current result number here,
    # so a renumbering of the paper cannot leave a page citing the wrong object.
    # and [[vol:<8 hex>]] becomes a link to that volume's page (analysis/volume_refs.py)
    import volume_refs

    return volume_refs.resolve_tokens(paper_refs.resolve(html))


def render_lab_page(
    title: str,
    body_html: str,
    slug: str,
    *,
    head_css: str = "",
    body_js: str = "",
    footer_html: str = "",
    description: str = "",
) -> str:
    """Convenience wrapper for lab pages with the Exposición register scaffold.

    Args:
        title: Page title.
        body_html: Main content (without footer).
        slug: Current lab slug (must be in nav_map.RAIL_STOPS).
        head_css: Additional CSS for <head>.
        body_js: Additional JS for end of <body>.
        footer_html: Footer content (prev/next/glossary links).
        description: Page meta/OG description.

    Register scaffold (K2/K3, 2026-09-08): a mono kicker (`la libertad como
    acoplamiento · parada NN de 13`) is prepended to the body and REGISTER_CSS
    is appended after MOBILE_CSS so the shared exhibition-poster typography
    wins the cascade over each lab's own head_css.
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
            + '<a href="paper.html#ap\u00e9ndice-i-glosario-de-t\u00e9rminos-externos">glosario</a>'
            + "</p>"
        )

    kicker = register_kicker(slug)

    full_body = (
        f'<div class="wrap" id="contenido" tabindex="-1">{kicker}{body_html}{footer_html}</div>'
    )

    return render_page(
        title=title,
        body_html=full_body,
        current_slug=slug,
        head_css=head_css + LAB_ICON_CSS + MOBILE_CSS + lab_theme.REGISTER_CSS + lab_theme.STATION_CSS,
        body_js=CANVAS_GUARD_JS + body_js,
        include_nav=True,
        include_site_css=True,
        description=description,
    )


def render_paper_page(
    title: str,
    body_html: str,
    *,
    head_css: str = "",
    body_js: str = "",
    current_slug: str = "paper",
    description: str = "",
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
        description=description,
    )


def render_portada_page(
    title: str,
    body_html: str,
    *,
    head_css: str = "",
    body_js: str = "",
    description: str = "",
) -> str:
    """Render the portada/index.html page (cover nav: dots/progress hidden via CSS)."""
    return render_page(
        title=title,
        body_html=body_html,
        current_slug="portada",
        head_css=head_css,
        body_js=body_js,
        include_nav=True,
        include_site_css=False,
        description=description,
    )


def render_coq_page(
    title: str,
    body_html: str,
    *,
    head_css: str = "",
    body_js: str = "",
    description: str = "",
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
        description=description,
    )


def register_kicker(slug: str) -> str:
    """Exposición-register kicker line for a lab/secondary stop: the same
    binder claim the portada leads with, plus the stop's numbered position."""
    stops = nav_map.RAIL_STOPS
    try:
        n = [s["slug"] for s in stops].index(slug) + 1
    except ValueError:
        return ""
    return (
        f'<p class="lab-kicker">{paper_refs.front_matter()["title"]} · '
        f'parada <span class="stop-n">{n:02d}</span> de {len(stops)}</p>'
    )


def render_reference_page(
    title: str,
    body_html: str,
    slug: str,
    *,
    head_css: str = "",
    body_js: str = "",
    description: str = "",
) -> str:
    """Render reference pages (mapa-conceptual, tabla-periodica) with nav rail and standard footer."""
    entry = nav_map.entry_for(slug)
    nxt = nav_map.next_slug(slug)
    prv = nav_map.prev_slug(slug)

    next_link = (
        f'<a href="{nxt}.html">Siguiente en la ruta \u2192 {nav_map.entry_for(nxt)["title"]}</a>'
        if nxt
        else ""
    )
    prev_link = f'<a href="{prv}.html">\u2190 {nav_map.entry_for(prv)["title"]}</a>' if prv else ""

    footer_html = (
        '<p class="note">'
        + (prev_link + " \u00b7 " if prev_link else "")
        + (next_link + " \u00b7 " if next_link else "")
        + f'<a href="paper.html#{entry["paper_anchor"]}">volver a su secci\u00f3n del paper</a> \u00b7 '
        + '<a href="paper.html#ap\u00e9ndice-i-glosario-de-t\u00e9rminos-externos">glosario</a>'
        + "</p>"
    )

    kicker = register_kicker(slug)

    full_body = (
        f'<div class="wrap" id="contenido" tabindex="-1">{kicker}{body_html}{footer_html}</div>'
    )

    return render_page(
        title=title,
        body_html=full_body,
        current_slug=slug,
        head_css=head_css + LAB_ICON_CSS + MOBILE_CSS + lab_theme.REGISTER_CSS + lab_theme.STATION_CSS,
        body_js=CANVAS_GUARD_JS + body_js,
        include_nav=True,
        include_site_css=True,
        description=description,
    )