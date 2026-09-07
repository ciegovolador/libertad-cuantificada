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

from typing import Final

import nav_map
from typing import Final

SITE_CSS_LINK: Final = '<link rel="stylesheet" href="site.css">'


FONT_LINKS: Final = (
    '<link rel="icon" type="image/svg+xml" href="favicon.svg">\n'
    '<link rel="preconnect" href="https://fonts.googleapis.com">\n'
    '<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>\n'
    '<link href="https://fonts.googleapis.com/css2?family=Fraunces:ital,opsz,wght@0,9..144,400;'
    '0,9..144,600;0,9..144,700;1,9..144,500&family=DM+Sans:wght@400;500;700&display=swap" '
    'rel="stylesheet">'
)

CSS_THEME: Final = r"""  :root {
    --bg:#fbfaf7; --panel:#ffffff; --ink:#1a1a1a; --muted:#6b6255; --rule:#e3e1da;
    --accent:#8a3b2f; --accent-soft:#f4e6e1; --code-bg:#f1efe9;
    --ochre:#c9962e; --ochre-soft:#f7ecd4;
    --wichi:#2f5d8a; --wichi-soft:#e2eaf2;
    --verdict-converge:#6ec66e; --verdict-converge-text:#2e7d32;
    --verdict-converge-soft:#e8f5e8;
    --verdict-cycle:#2f5d8a; --verdict-cycle-soft:#e2eaf2;
    --verdict-escape:#e0a08a; --verdict-escape-text:#8a3b2f; --verdict-escape-soft:#f4e6e1;
    --font-display: 'Fraunces', Georgia, serif;
    --font-body: 'DM Sans', -apple-system, sans-serif;
  }
  @media (prefers-color-scheme: dark) {
    :root:not([data-theme="light"]) {
      --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
      --accent:#e0a08a; --accent-soft:#3a2620; --code-bg:#211f1a;
      --ochre:#e0bb6a; --ochre-soft:#3a3016;
      --wichi:#8ab0d8; --wichi-soft:#1c2c3a;
      --verdict-converge:#6ec66e; --verdict-converge-text:#6ec66e;
      --verdict-converge-soft:#1a3a1a;
      --verdict-cycle:#8ab0d8; --verdict-cycle-soft:#1c2c3a;
      --verdict-escape:#e0a08a; --verdict-escape-text:#e0a08a; --verdict-escape-soft:#3a2620;
    }
  }"""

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
    color: var(--ink); padding: .5em .9em; border-radius: 0 0 8px 0; text-decoration: none;
    z-index: 100; }
  .skip-link:focus { left: 0; }
  #site-nav { position: sticky; top: 0; z-index: 50; display: flex; align-items: center;
    gap: .6rem; height: 48px; padding: 0 1rem; background: var(--panel);
    border-bottom: 1px solid var(--rule); font-family: var(--font-body); font-size: .85rem; }
  #site-nav .home { font-family: var(--font-display); font-weight: 600; color: var(--accent);
    text-decoration: none; white-space: nowrap; }
  /* Dots: compact for 12+ stops. 7px dots, .25em gaps. */
  #site-nav .nav-track { display: flex; flex: 1; justify-content: center; align-items: center;
    position: relative; }
  #site-nav .dots { display: flex; align-items: center; gap: .25em; }
  #site-nav .dots a { width: 7px; height: 7px; border-radius: 999px; background: var(--rule);
    display: inline-block; text-decoration: none; transition: transform .15s, background .15s; }
  #site-nav .dots a:hover { transform: scale(1.4); }
  #site-nav .dots a.visited { background: var(--ochre); }
  #site-nav .dots a.current { background: var(--accent); width: 10px; height: 10px;
    transform: scale(1.2); }
  /* Progress bar underneath dots */
  #site-nav .progress-bar { position: absolute; bottom: -3px; left: 10%; right: 10%;
    height: 2px; background: var(--rule); border-radius: 1px; overflow: hidden; }
  #site-nav .progress-bar .fill { height: 100%; background: var(--accent);
    transition: width .3s ease; border-radius: 1px; }
  #site-nav .progress-text { display: none; }
  #site-nav .arrow { color: var(--ink); text-decoration: none; padding: .3em .5em; border-radius: 6px;
    white-space: nowrap; }
  #site-nav .arrow:hover { background: var(--code-bg); }
  #site-nav .arrow.disabled { color: var(--rule); pointer-events: none; }
  #site-nav #theme-toggle { border-radius: 8px; border: 1px solid var(--rule);
    background: var(--code-bg); color: var(--ink); cursor: pointer; padding: .35em .6em; }
  #site-nav #theme-toggle, #site-nav .arrow { min-height: 44px; min-width: 44px;
    display: inline-flex; align-items: center; justify-content: center; }
  @media (max-width: 600px) {
    #site-nav .dots a:not(.current) { display: none; }
    #site-nav .progress-bar { display: none; }
    #site-nav .progress-text { display: inline; color: var(--muted); font-size: .78rem;
      white-space: nowrap; }
  }
  /* Coarse pointers (touch/tablet): the rail is a big-tap surface. */
  @media (pointer: coarse) {
    #site-nav { height: 64px; gap: .4rem; }
    #site-nav .arrow { min-width: 56px; min-height: 56px; }
    #site-nav #theme-toggle { min-height: 56px; min-width: 56px; }
    #site-nav .dots a { width: 12px; height: 12px; }
    #site-nav .dots a.current { width: 16px; height: 16px; }
  }"""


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
