"""Shared theme + nav for the interactive labs (artifacts/web/*-lab.html).

Single source of truth for DESIGN.md's color/typography system, so a future
palette tweak is a one-file change instead of editing the same ~10-line
:root block in all 6 build_*_lab.py scripts. Keeps the existing `--accent`
variable name (DESIGN.md's "rust") rather than renaming it — 18 existing
`var(--accent...)` call sites across the 6 scripts stay untouched.

Also holds the shared nav rail (NAV_CSS, NAV_HTML, NAV_HEAD_JS) — see
nav_map.py for the route data this renders. NAV_HEAD_JS restores the theme
from localStorage in <head>, before first paint: every lab previously did
this in a <script> after <body> opened, causing a visible light-to-dark
flash for dark-mode users on every navigation (plan-eng-review, 2026-07-11/12,
"UX entry point" review, D1). NAV_HTML embeds the #theme-toggle button
itself now — each lab's own body-script IIFE keeps the click handler
(unchanged), it just no longer needs to render the button markup or restore
the initial state; NAV_HEAD_JS does the restore, NAV_HTML does the markup.

Import as a bare module (`import lab_theme`), not `from analysis.lab_theme
import ...` — every build_*_lab.py is invoked as `python analysis/build_x.py`
(see analysis/build_all.sh), which puts this file's own directory at
sys.path[0], so the bare import resolves without any path configuration.
"""

from hashlib import sha256
from pathlib import Path
from typing import Final

import nav_map


def asset_href(rel: str) -> str:
    """A site file's href with its content hash (rel?v=<sha>), so a rebuilt file has a URL no cache has
    seen. Used for the PDFs (2026-11-13): the same reason as site.css, a cached old copy could not be
    told from the new one."""
    f = Path(__file__).resolve().parent.parent / "artifacts" / "web" / rel
    try:
        return f"{rel}?v={sha256(f.read_bytes()).hexdigest()[:10]}"
    except OSError:
        return rel


def site_css_href() -> str:
    """site.css href carrying a content hash (site.css?v=<sha>). The service
    worker matches cache keys on the full URL, so a stale SW's cached copy of
    './site.css' MISSES this key and falls through to the network: a cached
    old theme can never pin a lab page, no matter how inert the SW is."""
    css = Path(__file__).resolve().parent.parent / "artifacts" / "web" / "site.css"
    try:
        h = sha256(css.read_bytes()).hexdigest()[:10]
    except OSError:
        h = "0000000000"
    return f"site.css?v={h}"


def site_css_link() -> str:
    return f'<link rel="stylesheet" href="{site_css_href()}">'


FONT_LINKS: Final = (
    '<link rel="icon" type="image/svg+xml" href="favicon.svg">\n'
    '<link rel="preconnect" href="https://fonts.googleapis.com">\n'
    '<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>\n'
    '<link href="https://fonts.googleapis.com/css2?family=Fraunces:ital,opsz,wght@0,9..144,400;'
    '0,9..144,600;0,9..144,700;1,9..144,500&family=DM+Sans:wght@400;500;700'
    '&family=JetBrains+Mono:wght@400;500&display=swap" '
    'rel="stylesheet">'
)

CSS_THEME: Final = r"""  :root {
    --bg:#fbfaf7; --panel:#ffffff; --ink:#1a1a1a; --muted:#6b6255; --rule:#e3e1da;
    --accent:#8a3b2f; --accent-soft:#f4e6e1; --accent-text:#fff; --code-bg:#f1efe9;
    --primary:#8a3b2f; --primary-ink:#fff; --primary-soft:#f4e6e1;
    --secondary:#6b4a2f; --secondary-ink:#fff; --secondary-soft:#f2ece4;
    --tertiary:#5a6b3d; --tertiary-ink:#fff; --tertiary-soft:#eef1e6;
    --ochre:#c9962e; --ochre-soft:#f7ecd4; --ochre-text:#7d6118;
    --wichi:#2f5d8a; --wichi-soft:#e2eaf2;
    --verdict-converge:#6ec66e; --verdict-converge-text:#2e7d32;
    --verdict-converge-soft:#e8f5e8;
    --verdict-cycle:#2f5d8a; --verdict-cycle-soft:#e2eaf2;
    --verdict-escape:#e0a08a; --verdict-escape-text:#8a3b2f; --verdict-escape-soft:#f4e6e1;
    --font-display: 'Fraunces', Georgia, serif;
    --font-body: 'DM Sans', -apple-system, sans-serif;
    --font-mono: 'JetBrains Mono', ui-monospace, 'SF Mono', Menlo, Consolas, monospace;
  }
  :root[data-theme="dark"] {
    --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
    --accent:#a8b78c; --accent-soft:#252e1e; --accent-text:#141c0e; --code-bg:#211f1a;
    --primary:#a8b78c; --primary-ink:#141c0e; --primary-soft:#252e1e;
    --secondary:#e0a08a; --secondary-ink:#2b120e; --secondary-soft:#3a2620;
    --tertiary:#c9a17e; --tertiary-ink:#241a10; --tertiary-soft:#31281f;
    --ochre:#e0bb6a; --ochre-soft:#3a3016; --ochre-text:#e0bb6a;
    --wichi:#8ab0d8; --wichi-soft:#1c2c3a;
    --verdict-converge:#6ec66e; --verdict-converge-text:#6ec66e;
    --verdict-converge-soft:#1a3a1a;
    --verdict-cycle:#8ab0d8; --verdict-cycle-soft:#1c2c3a;
    --verdict-escape:#e0a08a; --verdict-escape-text:#e0a08a; --verdict-escape-soft:#3a2620;
  }
  @media (prefers-color-scheme: dark) {
    :root:not([data-theme="light"]) {
      --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
      --accent:#a8b78c; --accent-soft:#252e1e; --accent-text:#141c0e; --code-bg:#211f1a;
    --primary:#a8b78c; --primary-ink:#141c0e; --primary-soft:#252e1e;
    --secondary:#e0a08a; --secondary-ink:#2b120e; --secondary-soft:#3a2620;
    --tertiary:#c9a17e; --tertiary-ink:#241a10; --tertiary-soft:#31281f;
--ochre:#e0bb6a; --ochre-soft:#3a3016; --ochre-text:#e0bb6a;
      --wichi:#8ab0d8; --wichi-soft:#1c2c3a;
      --verdict-converge:#6ec66e; --verdict-converge-text:#6ec66e;
      --verdict-converge-soft:#1a3a1a;
      --verdict-cycle:#8ab0d8; --verdict-cycle-soft:#1c2c3a;
      --verdict-escape:#e0a08a; --verdict-escape-text:#e0a08a; --verdict-escape-soft:#3a2620;
    }
  }"""

# Exposición register — the shared *scaffold* layer for lab/reference pages
# (the portada carries its own register markup in build_portada.py). Injected
# by template_base.render_lab_page / render_reference_page AFTER each lab's
# head_css and after MOBILE_CSS, so at equal specificity these rules win the
# cascade and every stop reads as the same exhibition-poster register: mono
# kicker under an accent rule, Fraunces display title, muted lead + citation,
# one column width. Approved register: K2 light / K3 dark (2026-09-08).
REGISTER_CSS: Final = r"""  .wrap { max-width: 1120px; margin: 0 auto; padding: 3rem 2rem 6rem; }
  .lab-kicker { margin: 0 0 2rem; border-top: 4px solid var(--accent);
    padding-top: 1.4rem; font-family: var(--font-mono); font-size: .72rem;
    letter-spacing: .18em; text-transform: uppercase; color: var(--muted); }
  .lab-kicker .stop-n { color: var(--accent); font-weight: 500; }
  .wrap > h1 { font-family: var(--font-display); font-weight: 600; line-height: 1.05;
    font-size: clamp(1.9rem, 4.5vw, 2.9rem); margin: 0 0 1rem;
    max-width: 24ch; color: var(--ink);
    border-bottom: 3px solid var(--ink); padding-bottom: .8rem; }
  .wrap > .eli5 { color: var(--muted); font-size: 1.04rem; line-height: 1.55;
    max-width: 60ch; margin: 0 0 1.2rem; font-style: normal; background: transparent;
    box-shadow: none; border: 0; padding: 0; border-radius: 0; }
  .wrap > .sub { font-family: var(--font-mono); font-size: .82rem; line-height: 1.5;
    letter-spacing: .01em; color: var(--muted); max-width: 68ch; margin: 0 0 1.6rem;
    font-style: normal; }
  .wrap > .wrap-hr, .wrap > hr { border: 0; border-top: 1px solid var(--rule);
    margin: 2.2rem 0; }
  .wrap > h2 { font-family: var(--font-display); font-weight: 500; font-size: 1.35rem;
    margin: 2.2rem 0 .9rem; }
  .wrap p.note { color: var(--muted); font-size: .9rem; line-height: 1.55; }
  .wrap p.note a { color: var(--accent); text-decoration: underline;
    text-underline-offset: .15em; padding-block: .25em; }
  @media (max-width: 720px) {
    .wrap { padding: 2rem 1rem 4rem; }
    .wrap > h1 { font-size: 1.7rem; }
    .lab-kicker { border-top-width: 2px; }
  }"""

# Station register — the Exposición skin for the labs' shared component
# vocabulary. Appended AFTER per-lab inline CSS (and after REGISTER_CSS) so
# equal-specificity rules here win the cascade: boxes, pills and 8px+ radii
# become hairline editorial chrome, data becomes mono, color keeps its token
# meaning (verdicts, accents). Single source: edit here, not per-lab CSS.
STATION_CSS: Final = r"""  .tabs { gap: 1.75rem; border-bottom: 1px solid var(--rule); margin: 0 0 1.5rem;
    padding-bottom: 0; }
  .tabs button { padding: .45rem 0; border: 0; border-radius: 0; background: transparent;
    color: var(--muted); font-size: .86rem; letter-spacing: .02em; cursor: pointer;
    box-shadow: none; }
  .tabs button.active { color: var(--accent); font-weight: 500;
    box-shadow: inset 0 -2px 0 var(--accent); }
  .panel { display: none; border: 0; border-radius: 0; background: transparent;
    padding: .2rem 0 1.6rem; box-shadow: none; }
  .panel.active { display: block; }
  .solo-tabs { gap: .4rem; flex-wrap: wrap; }
  .solo-btn, .step-btn { background: transparent; border: 1px solid var(--rule);
    border-radius: 2px; color: var(--ink); }
  .solo-btn:hover, .step-btn:hover { border-color: var(--accent); color: var(--accent); }
  .solo-btn.active { background: transparent; color: var(--accent);
    border-color: var(--accent); }
  .controls { font-size: .84rem; }
  .controls label { color: var(--muted); }
  input[type=number], input[type=text], select { border-radius: 2px;
    border: 1px solid var(--rule); background: transparent; }
  input[type=range] { accent-color: var(--accent); height: 4px; }
  input[type=range]::-webkit-slider-thumb { -webkit-appearance: none; width: 18px; height: 18px;
    background: var(--ink); border: 2px solid var(--panel); border-radius: 0; cursor: pointer; }
  input[type=range]::-moz-range-thumb { width: 18px; height: 18px;
    background: var(--ink); border: 2px solid var(--panel); border-radius: 0; cursor: pointer; }
  .verdict.cycle { animation: verdictBreathe 2.4s ease-in-out infinite; }
  @keyframes verdictBreathe { 0%,100%{opacity:.85} 50%{opacity:1} }
  button.act { border-radius: 2px; border: 0; background: var(--accent);
    color: var(--accent-text); }
  button.act.secondary { background: transparent; border: 1px solid var(--rule);
    color: var(--ink); }
  button.act:hover { opacity: .86; }
  .preset { border-radius: 2px; border: 1px solid var(--rule);
    background: transparent; }
  .preset:hover { background: var(--accent-soft); }
  .readout { gap: .6rem 1.4rem; }
  .readout div { background: transparent; border-radius: 0; padding: .4em 0;
    border-bottom: 1px solid var(--rule); }
  .readout b { font-family: var(--font-mono); font-weight: 500; font-size: 1.05rem;
    letter-spacing: .01em; }
  .result-item { border-bottom: 1px solid var(--rule); }
  .result-value { font-family: var(--font-mono); font-size: .92rem; }
  table th { font-family: var(--font-mono); font-size: .7rem; letter-spacing: .09em;
    text-transform: uppercase; color: var(--muted); font-weight: 500;
    border-bottom: 1px solid var(--rule); }
  table th, table td { border-left: 0; border-right: 0; }
  table td { border-bottom: 1px solid var(--rule); }
  table.cor1 th, table.cor1 td { border: 0; border-bottom: 1px solid var(--rule); }
  table.cor1 tr.hit { background: var(--accent-soft); }
  .mat-row { border-bottom: 1px solid var(--rule); }
  .mat-label, .seq-label { font-family: var(--font-mono); font-size: .78rem;
    color: var(--muted); letter-spacing: .02em; }
  .chip { border-radius: 2px; border: 1px solid var(--rule); background: transparent;
    font-family: var(--font-mono); font-size: .74rem; letter-spacing: .03em; }
  .warning-banner { border-radius: 2px; border: 0; border-left: 3px solid var(--accent);
    background: transparent; }
  .verdict { border-radius: 2px; font-family: var(--font-display); letter-spacing: .02em;
    line-height: 1.55; border: 2px solid var(--ink); }
  canvas { border-radius: 2px; border: 2px solid var(--ink); background: var(--panel);
    box-shadow: 3px 3px 0 var(--ink); }
  .legend, .heatmap-labels { font-family: var(--font-mono); font-size: .74rem;
    color: var(--muted); }
  .channel-matrix, .seq-tokens { border-top: 1px solid var(--rule); }
  .grid { gap: 1rem 1.5rem; }
  @media (max-width: 720px) {
    .tabs { flex-wrap: wrap; gap: .75rem 1.25rem; }
    .readout { grid-template-columns: 1fr; }
  }
  .verdict.cycle { animation: verdictBreathe 2.4s ease-in-out infinite; }
  @keyframes verdictBreathe { 0%,100%{opacity:.85} 50%{opacity:1} }
  [data-theme="dark"] canvas { box-shadow: 3px 3px 0 rgba(234,230,221,.12); }
  [data-theme="dark"] .verdict { border-color: rgba(234,230,221,.2); }"""

# Inline <head> script, before any CSS/body content — restores data-theme
# from localStorage BEFORE first paint. Fixes the FOUC flash (D1): the
# per-lab body-script IIFE used to do this restore itself, always after
# <body> had already started rendering in the light-mode default.
NAV_HEAD_JS: Final = (
    "<script>(function(){"
    "var t=localStorage.getItem('libertad-theme');"
    "if(t)document.documentElement.setAttribute('data-theme',t);"
    "})();</script>"
)

NAV_CSS: Final = r"""  .skip-link { position: absolute; left: -9999px; top: 0; background: var(--panel);
    color: var(--ink); padding: .5em .9em; border-radius: 0 0 2px 0; text-decoration: none;
    z-index: 100; }
  .skip-link:focus { left: 0; }
  /* Masthead rail: the Exposición register reads the stops as a numbered
     index, so the rail is editorial chrome — page-bg strip, hairline rule,
     square index ticks, no progress gizmos. DOM/markup untouched (tests
     demand .dots a/.current/.visited/.arrow/#theme-toggle). */
  #site-nav { position: sticky; top: 0; z-index: 50; display: flex; align-items: center;
    gap: .7rem; height: 44px; padding: 0 clamp(1rem, 4vw, 2.5rem); background: var(--bg);
    border-bottom: 1px solid var(--rule); font-family: var(--font-body); font-size: .85rem; }
  #site-nav .home { font-family: var(--font-display); font-weight: 600; color: var(--accent);
    text-decoration: none; white-space: nowrap; padding: .4em 0; }
  #site-nav .nav-track { display: flex; flex: 1; justify-content: center; align-items: center;
    position: relative; }
  #site-nav .dots { display: flex; align-items: center; gap: .3em; }
  #site-nav .dots a { width: 4px; height: 4px; border-radius: 1px; background: var(--rule);
    display: inline-block; text-decoration: none; transition: transform .15s, background .15s; }
  #site-nav .dots a:hover { transform: scale(1.4); }
  #site-nav .dots a.visited { background: var(--ochre); }
  #site-nav .dots a.current { background: var(--accent); width: 7px; height: 7px;
    transform: scale(1.1); }
  #site-nav .progress-bar { position: absolute; bottom: -2px; left: 10%; right: 10%;
    height: 1px; background: var(--rule); overflow: hidden; }
  #site-nav .progress-bar .fill { height: 100%; background: var(--accent);
    transition: width .3s ease; }
  #site-nav .progress-text { display: none; }
  #site-nav .arrow { color: var(--ink); text-decoration: none; padding: .3em .5em; border-radius: 2px;
    white-space: nowrap; }
  #site-nav .arrow:hover { background: var(--accent-soft); }
  #site-nav .arrow.disabled { color: var(--rule); pointer-events: none; }
  #site-nav #theme-toggle { border-radius: 2px; border: 1px solid var(--rule);
    background: transparent; color: var(--ink); cursor: pointer; padding: .35em .7em;
    font-family: var(--font-mono); font-size: .7rem; letter-spacing: .08em;
    text-transform: uppercase; }
  #site-nav #theme-toggle, #site-nav .arrow { min-height: 44px; min-width: 44px;
    display: inline-flex; align-items: center; justify-content: center; }
  @media (max-width: 600px) {
    #site-nav .dots a:not(.current) { display: none; }
    #site-nav .progress-bar { display: none; }
    #site-nav .progress-text { display: inline; color: var(--muted); font-size: .7rem;
      font-family: var(--font-mono); letter-spacing: .08em; white-space: nowrap; }
  }
  /* Coarse pointers (touch/tablet): the rail is a big-tap surface. */
  @media (pointer: coarse) {
    #site-nav { height: 64px; gap: .4rem; }
    #site-nav .arrow { min-width: 56px; min-height: 56px; }
    #site-nav #theme-toggle { min-height: 56px; min-width: 56px; }
    #site-nav .dots a { width: 12px; height: 12px; border-radius: 2px; }
    #site-nav .dots a.current { width: 16px; height: 16px; }
  }
  /* Tour engine UI (runtime nodes from shared/components/TourEngine.js). Without
     this block the first-visit tour renders unstyled on every page. Fixed
     positioning keeps the highlight out of document flow — its +8px halo would
     otherwise widen the document and cause horizontal scroll on mobile. */
  .tour-highlight { position: fixed; z-index: 1000; pointer-events: none;
    border: 2px solid var(--accent); border-radius: 2px;
    box-shadow: 0 0 0 9999px rgba(16, 16, 16, .32); }
  .tour-tooltip { position: fixed; z-index: 1001; max-width: 22rem;
    background: var(--panel); color: var(--ink); border: 1px solid var(--rule);
    border-radius: 2px; box-shadow: 0 12px 32px rgba(0, 0, 0, .28);
    font-family: var(--font-body); font-size: .9rem; line-height: 1.5; }
  .tour-tooltip-header { display: flex; justify-content: space-between;
    align-items: center; padding: .7rem .9rem .2rem; }
  .tour-step-counter { font-family: var(--font-mono); font-size: .68rem;
    letter-spacing: .1em; text-transform: uppercase; color: var(--muted); }
  .tour-close { background: none; border: none; color: var(--muted);
    font-size: 1.05rem; cursor: pointer; padding: .2rem .35rem; }
  .tour-close:hover { color: var(--ink); }
  .tour-tooltip-body { padding: 0 .9rem; }
  .tour-tooltip-body p { margin: .25rem 0 .5rem; }
  .tour-dots { display: flex; align-items: center; justify-content: center;
    gap: .3rem; padding: .35rem 0 .1rem; }
  .tour-dot { width: 7px; height: 7px; border-radius: 50%;
    background: var(--rule); }
  .tour-dot.done { background: var(--ochre); }
  .tour-dot.current { background: var(--accent); transform: scale(1.3); }
  .tour-tooltip-footer { display: flex; align-items: center; gap: .4rem;
    padding: .35rem .9rem .7rem; }
  .tour-tooltip-footer button { border: 1px solid var(--rule);
    background: var(--code-bg); color: var(--ink); border-radius: 2px;
    font-family: var(--font-body); font-size: .8rem; padding: .35em .75em;
    cursor: pointer; }
  .tour-tooltip-footer button:hover { background: var(--panel); }
  .tour-tooltip-footer button:disabled { opacity: .45; cursor: default; }
  .tour-tooltip-footer .tour-next:not(:disabled) { border-color: var(--primary);
    color: var(--primary); font-weight: 600; }
  .tour-tooltip-footer .tour-skip { margin-left: auto; }"""


def _dot_html(stops: list[nav_map.NavEntry], current_slug: str | None = None) -> str:
    """Build dot links for all stops. `current_slug` gets 'current' class."""
    parts: list[str] = []
    for e in stops:
        cls = "current" if current_slug and e["slug"] == current_slug else ""
        parts.append(
            f'<a href="{e["slug"]}.html" class="{cls}" title="{e["title"]}" '
            f'data-visited-key="{e["slug"]}"></a>'
        )
    return "".join(parts)


def NAV_HTML(current_slug: str) -> str:  # noqa: N802
    """Render the shared nav rail for `current_slug`. See nav_map.RAIL_STOPS."""
    stops = nav_map.RAIL_STOPS
    n = len(stops)

    # Progress bar width = visited fraction (computed client-side, but
    # we embed the data attribute so JS can update it). Show only on
    # non-portada pages where current_slug is a real stop.
    if current_slug == "portada":
        dots = _dot_html(stops)
        track = (
            f'<span class="nav-track">'
            f'<span class="progress-text">0/{n}</span>'
            f'<span class="dots">{"".join(dots)}</span>'
            f'<span class="progress-bar" data-pct="0"><span class="fill" style="width:0%"></span></span>'
            f"</span>"
        )
        return (
            '<nav id="site-nav">'
            '<a class="home" href="index.html" title="Portada">⌂ Libertad</a>'
            '<span class="arrow disabled">←</span>'
            f"{track}"
            '<span class="arrow disabled">→</span>'
            '<button id="theme-toggle" aria-label="Cambiar tema claro/oscuro" title="Modo claro/oscuro">◐</button>'
            "</nav>"
        )

    if current_slug not in [e["slug"] for e in stops]:
        track = (
            f'<span class="nav-track">'
            f'<span class="progress-text">0/{n}</span>'
            f'<span class="dots"></span>'
            f'<span class="progress-bar" data-pct="0"><span class="fill" style="width:0%"></span></span>'
            f"</span>"
        )
        return (
            '<nav id="site-nav">'
            '<a class="home" href="index.html" title="Portada">⌂ Libertad</a>'
            '<span class="arrow disabled">←</span>'
            f"{track}"
            '<span class="arrow disabled">→</span>'
            '<button id="theme-toggle" aria-label="Cambiar tema claro/oscuro" title="Modo claro/oscuro">◐</button>'
            "</nav>"
        )

    idx = next(i for i, e in enumerate(stops) if e["slug"] == current_slug)
    pct = round((idx + 1) / n * 100)
    dots = _dot_html(stops, current_slug)
    prev_e = nav_map.prev_slug(current_slug)
    next_e = nav_map.next_slug(current_slug)
    prev_html = (
        f'<a class="arrow" href="{prev_e}.html" title="Anterior">←</a>'
        if prev_e
        else '<span class="arrow disabled">←</span>'
    )
    next_html = (
        f'<a class="arrow" href="{next_e}.html" title="Siguiente">→</a>'
        if next_e
        else '<span class="arrow disabled">→</span>'
    )

    track = (
        f'<span class="nav-track">'
        f'<span class="progress-text">{idx + 1}/{n}</span>'
        f'<span class="dots">{dots}</span>'
        f'<span class="progress-bar" data-pct="{pct}">'
        f'<span class="fill" style="width:{pct}%"></span></span>'
        f"</span>"
    )

    prefetch_html = ""
    if prev_e:
        prefetch_html += f'<link rel="prefetch" href="{prev_e}.html">'
    if next_e:
        prefetch_html += f'<link rel="prefetch" href="{next_e}.html">'

    return (
        '<nav id="site-nav">'
        '<a class="home" href="index.html" title="Portada">⌂ Libertad</a>'
        f"{prev_html}"
        f"{track}"
        f"{next_html}"
        '<button id="theme-toggle" aria-label="Cambiar tema claro/oscuro" title="Modo claro/oscuro">◐</button>'
        "</nav>" + prefetch_html
    )


# Appended near the end of each lab's existing body-script IIFE — marks this
# page visited in localStorage and paints the rail's visited/current dots.
# Also registers a service worker for offline support (when served over HTTP/HTTPS;
# file:// protocol doesn't support service workers due to browser security).
NAV_JS_TAIL: Final = r"""<script>
  (function () {
    try {
      var seen = JSON.parse(localStorage.getItem('libertad-visitado') || '{}');
      seen[document.body.dataset.navSlug] = true;
      localStorage.setItem('libertad-visitado', JSON.stringify(seen));
      // Only remember *traversable* pages as the continue-route — portada/paper
      // would clobber `libertad-ruta` and hide the portada's resume banner.
      var slug = document.body.dataset.navSlug;
      if (slug && slug !== 'portada' && slug !== 'paper' && slug !== 'coq') {
        localStorage.setItem('libertad-ruta', slug);
      }
      var totalDots = 0, visitedCount = 0;
      document.querySelectorAll('#site-nav .dots a[data-visited-key]').forEach(function (a) {
        totalDots++;
        if (seen[a.dataset.visitedKey] && !a.classList.contains('current')) {
          a.classList.add('visited');
        }
        if (seen[a.dataset.visitedKey]) visitedCount++;
      });
      // Update progress bar and text
      var pct = totalDots > 0 ? Math.round(visitedCount / totalDots * 100) : 0;
      var bar = document.querySelector('#site-nav .progress-bar');
      if (bar) { var fill = bar.querySelector('.fill'); if (fill) fill.style.width = pct + '%'; }
      var pt = document.querySelector('#site-nav .progress-text');
      if (pt) pt.textContent = visitedCount + '/' + totalDots;
    } catch (e) { /* localStorage unavailable — nav still works, just no checks */ }
    // Service worker for offline support (only works over HTTP/HTTPS, not file://)
    if ('serviceWorker' in navigator && location.protocol !== 'file:') {
      navigator.serviceWorker.register('sw.js', {scope: './'}).catch(function() {});
    }
  })();
  // First-visit tour auto-start. Labs get a per-lab lesson tour (fires once
  // per stop); portada/paper keep the global first-visit tour.
  (function () {
    try {
      var slug = document.body && document.body.dataset.navSlug;
      import('./shared/components/TourEngine.js').then(function (m) {
        if (slug && slug !== 'portada' && slug !== 'paper' && slug !== 'coq') {
          m.TourEngine.maybeAutoStartForLab(slug);
        } else {
          m.TourEngine.maybeAutoStart();
        }
      }).catch(function () {});
    } catch (e) {}
  })();
</script>"""
