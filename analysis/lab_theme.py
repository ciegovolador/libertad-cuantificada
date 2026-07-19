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

import nav_map

FONT_LINKS = (
    '<link rel="icon" type="image/svg+xml" href="favicon.svg">\n'
    '<link rel="preconnect" href="https://fonts.googleapis.com">\n'
    '<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>\n'
    '<link href="https://fonts.googleapis.com/css2?family=Fraunces:ital,opsz,wght@0,9..144,400;'
    '0,9..144,600;0,9..144,700;1,9..144,500&family=DM+Sans:wght@400;500;700&display=swap" '
    'rel="stylesheet">'
)

CSS_THEME = r"""  :root {
    --bg:#fbfaf7; --panel:#ffffff; --ink:#1a1a1a; --muted:#6b6255; --rule:#e3e1da;
    --accent:#8a3b2f; --accent-soft:#f4e6e1; --code-bg:#f1efe9;
    --ochre:#c9962e; --ochre-soft:#f7ecd4;
    --wichi:#2f5d8a; --wichi-soft:#e2eaf2;
    --verdict-converge:#6ec66e; --verdict-converge-soft:#e8f5e8;
    --verdict-cycle:#2f5d8a; --verdict-cycle-soft:#e2eaf2;
    --verdict-escape:#e0a08a; --verdict-escape-soft:#f4e6e1;
    --font-display: 'Fraunces', Georgia, serif;
    --font-body: 'DM Sans', -apple-system, sans-serif;
  }
  @media (prefers-color-scheme: dark) {
    :root:not([data-theme="light"]) {
      --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
      --accent:#e0a08a; --accent-soft:#3a2620; --code-bg:#211f1a;
      --ochre:#e0bb6a; --ochre-soft:#3a3016;
      --wichi:#8ab0d8; --wichi-soft:#1c2c3a;
      --verdict-converge:#6ec66e; --verdict-converge-soft:#1a3a1a;
      --verdict-cycle:#8ab0d8; --verdict-cycle-soft:#1c2c3a;
      --verdict-escape:#e0a08a; --verdict-escape-soft:#3a2620;
    }
  }"""

# Inline <head> script, before any CSS/body content — restores data-theme
# from localStorage BEFORE first paint. Fixes the FOUC flash (D1): the
# per-lab body-script IIFE used to do this restore itself, always after
# <body> had already started rendering in the light-mode default.
NAV_HEAD_JS = (
    "<script>(function(){"
    "var t=localStorage.getItem('libertad-theme');"
    "if(t)document.documentElement.setAttribute('data-theme',t);"
    "})();</script>"
)

NAV_CSS = r"""  #site-nav { position: sticky; top: 0; z-index: 50; display: flex; align-items: center;
    gap: .6rem; height: 48px; padding: 0 1rem; background: var(--panel);
    border-bottom: 1px solid var(--rule); font-family: var(--font-body); font-size: .85rem; }
  #site-nav .home { font-family: var(--font-display); font-weight: 600; color: var(--accent);
    text-decoration: none; white-space: nowrap; }
  #site-nav .dots { display: flex; align-items: center; gap: .35em; flex: 1; justify-content: center; }
  #site-nav .dots a { width: 9px; height: 9px; border-radius: 999px; background: var(--rule);
    display: inline-block; text-decoration: none; }
  #site-nav .dots a.visited { background: var(--ochre); }
  #site-nav .dots a.current { background: var(--accent); width: 12px; height: 12px; }
  #site-nav .arrow { color: var(--ink); text-decoration: none; padding: .3em .5em; border-radius: 6px; }
  #site-nav .arrow:hover { background: var(--code-bg); }
  #site-nav .arrow.disabled { color: var(--rule); pointer-events: none; }
  #site-nav #theme-toggle { border-radius: 8px; border: 1px solid var(--rule);
    background: var(--code-bg); color: var(--ink); cursor: pointer; padding: .35em .6em; }
  @media (max-width: 560px) {
    #site-nav .dots a:not(.current) { display: none; }
    #site-nav .dots::before { content: attr(data-progress); color: var(--muted); font-size: .8rem; }
  }"""


def NAV_HTML(current_slug: str) -> str:  # noqa: N802
    """Render the shared nav rail for `current_slug`. See nav_map.RAIL_STOPS."""
    stops = nav_map.RAIL_STOPS
    # Special case: portada is the hub, not a rail stop. Show all 9 dots
    # without a "current" marker; client-side JS in NAV_JS_TAIL will
    # apply visited/current from localStorage after page load.
    if current_slug == "portada":
        dots = []
        for _i, e in enumerate(stops):
            dots.append(
                f'<a href="{e["slug"]}.html" title="{e["title"]}" '
                f'data-visited-key="{e["slug"]}"></a>'
            )
        return (
            '<nav id="site-nav">'
            '<a class="home" href="index.html" title="Portada">⌂ Libertad</a>'
            '<span class="arrow disabled">←</span>'
            f'<span class="dots" data-progress="0/{len(stops)}">{"".join(dots)}</span>'
            '<span class="arrow disabled">→</span>'
            '<button id="theme-toggle" title="Modo claro/oscuro">◐</button>'
            "</nav>"
        )

    # Special case: slugs not in RAIL_STOPS (e.g., "coq") get a minimal nav
    if current_slug not in [e["slug"] for e in stops]:
        return (
            '<nav id="site-nav">'
            '<a class="home" href="index.html" title="Portada">⌂ Libertad</a>'
            '<span class="arrow disabled">←</span>'
            f'<span class="dots" data-progress="0/{len(stops)}"></span>'
            '<span class="arrow disabled">→</span>'
            '<button id="theme-toggle" title="Modo claro/oscuro">◐</button>'
            "</nav>"
        )

    idx = next(i for i, e in enumerate(stops) if e["slug"] == current_slug)
    dots = []
    for _i, e in enumerate(stops):
        cls = "current" if e["slug"] == current_slug else ""
        dots.append(
            f'<a href="{e["slug"]}.html" class="{cls}" title="{e["title"]}" '
            f'data-visited-key="{e["slug"]}"></a>'
        )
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
    # Prefetch hints for adjacent pages (improves perceived navigation speed)
    prefetch_html = ""
    if prev_e:
        prefetch_html += f'<link rel="prefetch" href="{prev_e}.html">'
    if next_e:
        prefetch_html += f'<link rel="prefetch" href="{next_e}.html">'
    return (
        '<nav id="site-nav">'
        '<a class="home" href="index.html" title="Portada">⌂ Libertad</a>'
        f"{prev_html}"
        f'<span class="dots" data-progress="{idx + 1}/{len(stops)}">{"".join(dots)}</span>'
        f"{next_html}"
        '<button id="theme-toggle" title="Modo claro/oscuro">◐</button>'
        "</nav>" + prefetch_html
    )


# Appended near the end of each lab's existing body-script IIFE — marks this
# page visited in localStorage and paints the rail's visited/current dots.
# Also registers a service worker for offline support (when served over HTTP/HTTPS;
# file:// protocol doesn't support service workers due to browser security).
NAV_JS_TAIL = r"""
  (function () {
    try {
      var seen = JSON.parse(localStorage.getItem('libertad-visitado') || '{}');
      seen[document.body.dataset.navSlug] = true;
      localStorage.setItem('libertad-visitado', JSON.stringify(seen));
      localStorage.setItem('libertad-ruta', document.body.dataset.navSlug);
      document.querySelectorAll('#site-nav .dots a[data-visited-key]').forEach(function (a) {
        if (seen[a.dataset.visitedKey] && !a.classList.contains('current')) {
          a.classList.add('visited');
        }
      });
    } catch (e) { /* localStorage unavailable — nav still works, just no checks */ }
    // Service worker for offline support (only works over HTTP/HTTPS, not file://)
    if ('serviceWorker' in navigator && location.protocol !== 'file:') {
      navigator.serviceWorker.register('sw.js', {scope: './'}).catch(function() {});
    }
  })();"""
