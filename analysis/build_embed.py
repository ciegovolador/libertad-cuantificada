#!/usr/bin/env python3
"""Generate embed snippets gallery and JSON manifest for all labs.

Produces artifacts/web/embed/:
  - index.html — copy-paste embed gallery (iframe + web component for each lab)
  - data.json   — machine-readable embed metadata (URLs, presets, dimensions)
  - EmbedBuilder.js — client-side embed snippet generator (copied from shared/)

Usage:
    python analysis/build_embed.py
"""

import json
import os
import re
import shutil
import subprocess
from pathlib import Path

import lab_theme
import nav_map

FONT_LINKS = lab_theme.FONT_LINKS.replace(
    '<link rel="icon" type="image/svg+xml" href="favicon.svg">',
    '<link rel="icon" type="image/svg+xml" href="../favicon.svg">',
)

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "artifacts" / "web" / "embed"
SHARED_COMPONENTS = ROOT / "analysis" / "shared" / "components"


def _origin_remote() -> str | None:
    """Best-effort https origin of the gh-pages deploy target, e.g.
    https://github.com/ciegovolador/libertad.git -> (owner, repo)."""
    try:
        url = subprocess.run(
            ["git", "remote", "get-url", "origin"],
            capture_output=True, text=True, cwd=ROOT,
        ).stdout.strip()
    except Exception:
        return None
    if not url:
        return None
    url = url.replace("git@github.com:", "https://github.com/").replace(".git", "")
    m = re.match(r"https://github\.com/([^/]+)/([^/]+)", url)
    if not m:
        return None
    owner, repo = m.group(1), m.group(2)
    return f"https://{owner}.github.io/{repo}"


# Canonical embed base URL — the site publishes to GitHub Pages behind a
# custom domain. Overridable with LIBERTAD_BASE_URL.
BASE_URL = os.environ.get("LIBERTAD_BASE_URL") or "https://libertadcuantificada.com"
if BASE_URL.endswith("/"):
    BASE_URL = BASE_URL.rstrip("/")

PRESETS: dict[str, list[dict]] = {
    "ac-lab": [
        {"name": "Regla 30 (caos)", "params": {"rule": 30}},
        {"name": "Regla 90 (Sierpi\u0144ski)", "params": {"rule": 90}},
        {"name": "Regla 110 (universal)", "params": {"rule": 110}},
        {"name": "Regla 150 (aditiva)", "params": {"rule": 150}},
    ],
    "campo-lab": [
        {"name": "Bajo T (colapso)", "params": {"temperature": 0.1}},
        {"name": "T=1 (equilibrio)", "params": {"temperature": 1}},
        {"name": "Alto T (difuso)", "params": {"temperature": 4}},
    ],
    "meta-lab": [
        {"name": "Zen\u00f3n (\u03b3<1)", "params": {"gamma": 0.5}},
        {"name": "Cinta (\u03b3=1)", "params": {"gamma": 1}},
        {"name": "Reina Roja (\u03b3>1)", "params": {"gamma": 1.5}},
    ],
    "continuacion-lab": [
        {"name": "Autovector |\u03bb|<1", "params": {"tab": "eig"}},
        {"name": "Bilateral \u03b3=0.5", "params": {"tab": "bilateral", "gamma": 0.5}},
    ],
    "shannon-lab": [
        {"name": "Canal binario sim\u00e9trico", "params": {"channel": "bsc", "p": 0.1}},
        {"name": "Canal Z", "params": {"channel": "z", "p": 0.3}},
    ],
}

LAB_WIDTHS: dict[str, int] = {
    "ac-lab": 800,
    "ac-blando-lab": 800,
    "attention-lab": 900,
    "campo-lab": 700,
    "continuacion-lab": 750,
    "levenshtein-lab": 850,
    "meta-lab": 700,
    "reglas-lab": 750,
    "sc-lab": 700,
    "shannon-lab": 800,
    "tabla-periodica": 900,
    "mapa-conceptual": 850,
}
LAB_HEIGHTS: dict[str, int] = {
    "ac-lab": 650,
    "ac-blando-lab": 600,
    "attention-lab": 700,
    "campo-lab": 550,
    "continuacion-lab": 600,
    "levenshtein-lab": 700,
    "meta-lab": 600,
    "reglas-lab": 650,
    "sc-lab": 600,
    "shannon-lab": 650,
    "tabla-periodica": 750,
    "mapa-conceptual": 700,
}


def lab_title(slug: str) -> str:
    for e in nav_map.ROUTE:
        if e["slug"] == slug:
            return e["title"]
    return slug


def iframe_snippet(slug: str, w: int, h: int) -> str:
    return (
        f'<iframe src="{BASE_URL}/{slug}.html" width="{w}" height="{h}" '
        f'frameborder="0" scrolling="no" allow="fullscreen" '
        f'style="border:1px solid var(--rule,#e3e1da);border-radius:8px;background:var(--panel,white);">'
        f"</iframe>"
    )


def preview_src(slug: str) -> str:
    """Same-origin URL for the gallery's live preview pane — works served from
    any origin (localhost dev, GitHub Pages, custom domain) regardless of the
    canonical BASE_URL, and never depends on the deploy target being alive."""
    return f"../{slug}.html"


def markdown_block(slug: str, title: str, w: int, h: int) -> str:
    iframe = iframe_snippet(slug, w, h)
    return (
        f"## {title}\n\n"
        f"**URL directa:** [{BASE_URL}/{slug}.html]({BASE_URL}/{slug}.html)\n\n"
        f"### Iframe (funciona en todas partes)\n"
        f"```html\n{iframe}\n```\n\n"
        f"### Web Component (Shadow DOM)\n"
        f"```html\n"
        f"<libertad-{slug}\n"
        f'  width="{w}"\n'
        f'  height="{h}"\n'
        f'  theme="auto">\n'
        f"</libertad-{slug}>\n"
        f"\n"
        f'<script type="module">\n'
        f"  import {{ defineLibertadLab }} from '{BASE_URL}/shared/components/LibertadLabElement.js';\n"
        f"  defineLibertadLab('{slug}');\n"
        f"</script>\n"
        f"```\n\n"
        f"> Incluye este script una vez por p\u00e1gina para web components:\n"
        f"> ```html\n"
        f"> <script type=\"module\">\n"
        f">   import {{ defineAllLibertadLabs }} from '{BASE_URL}/shared/components/LibertadLabElement.js';\n"
        f">   defineAllLibertadLabs();\n"
        f"> </script>\n"
        f"> ```\n"
    )


def build_embed():
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    lab_slugs = [s for s in nav_map.ALL_LAB_SLUGS]

    # --- JSON manifest ---
    manifest: list[dict] = []
    for slug in lab_slugs:
        w = LAB_WIDTHS.get(slug, 800)
        h = LAB_HEIGHTS.get(slug, 600)
        entry = {
            "slug": slug,
            "title": lab_title(slug),
            "url": f"{BASE_URL}/{slug}.html",
            "iframe": iframe_snippet(slug, w, h),
            "width": w,
            "height": h,
            "presets": PRESETS.get(slug, []),
        }
        manifest.append(entry)
    (OUT_DIR / "data.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2))
    print(f"  embed/data.json — {len(manifest)} labs")

    # --- Markdown embed docs ---
    md_parts = [
        "# Libertad — Embeds\n\n"
        "Copia y pega estos snippets para incrustar cualquier laboratorio en tu sitio.\n"
    ]
    for slug in lab_slugs:
        w = LAB_WIDTHS.get(slug, 800)
        h = LAB_HEIGHTS.get(slug, 600)
        md_parts.append(markdown_block(slug, lab_title(slug), w, h))

    md_parts.append(
        "\n---\n## Presets por laboratorio\n\n"
    )
    for slug, presets in PRESETS.items():
        if presets:
            md_parts.append(f"### {lab_title(slug)}\n")
            for p in presets:
                params_str = "&".join(f"{k}={v}" for k, v in p["params"].items())
                url = f"{BASE_URL}/{slug}.html?{params_str}"
                md_parts.append(f"- [{p['name']}]({url}) — `{params_str}`")
            md_parts.append("")

    (OUT_DIR / "README.md").write_text("\n".join(md_parts))
    print(f"  embed/README.md — embed documentation")

    # --- HTML gallery page ---
    cards_html = []
    for slug in lab_slugs:
        w = LAB_WIDTHS.get(slug, 800)
        h = LAB_HEIGHTS.get(slug, 600)
        title = lab_title(slug)
        iframe = iframe_snippet(slug, w, h)
        webcomp_src = (
            f'<libertad-{slug}\n'
            f'  width="{w}"\n'
            f'  height="{h}"\n'
            f'  theme="auto">\n'
            f"</libertad-{slug}>"
        )
        cards_html.append(f"""<div class="card" data-slug="{slug}">
  <h2>{title}</h2>
  <div class="tabs">
    <button class="tab active" data-tab="iframe">Iframe</button>
    <button class="tab" data-tab="webcomp">Web Component</button>
  </div>
  <div class="preview"><iframe src="{preview_src(slug)}" width="{w}" height="{h}" frameborder="0" scrolling="no" allow="fullscreen" style="border:none;background:var(--panel,white);"></iframe></div>
  <pre class="code iframe active">{html_escape(iframe)}</pre>
  <pre class="code webcomp">{html_escape(webcomp_src)}</pre>
  <div class="meta">
    <span>{w}\u00d7{h}</span>
    <a href="{preview_src(slug)}" target="_blank">Abrir directo \u2197</a>
  </div>
</div>""")

    page = f"""<!doctype html>
<html lang="es">
<head>
 <meta charset="utf-8">
 <meta name="viewport" content="width=device-width,initial-scale=1">
 <meta name="theme-color" content="#fbfaf7">
 <meta name="description" content="Embeds: snippets iframe/web-component para incrustar los laboratorios de libertad cuantificada en otros sitios.">
 <meta property="og:title" content="Libertad — Embeds">
 <meta property="og:description" content="Embeds: snippets iframe/web-component para incrustar los laboratorios de libertad cuantificada en otros sitios.">
 <meta property="og:type" content="website">
 <meta property="og:locale" content="es_ES">
 {lab_theme.NAV_HEAD_JS}
<title>Libertad — Embeds</title>
{FONT_LINKS}
<link rel="stylesheet" href="../site.css">
<style>
{lab_theme.CSS_THEME}
{lab_theme.NAV_CSS}
body {{ padding: 1.5rem 1.25rem 4rem; }}
.wrap {{ max-width: 960px; margin: 0 auto; }}
h1 {{ font-family: var(--font-display); font-size: 1.6rem; margin: 0 0 .2em; }}
.sub {{ color: var(--muted); font-size: .92rem; max-width: 70ch; margin: 0 0 1.5rem; }}
.card {{ background: var(--panel); border: 1px solid var(--rule); border-radius: 10px;
  padding: 1.25rem; margin-bottom: 1.5rem; }}
.card h2 {{ font-family: var(--font-display); font-size: 1.15rem; margin: 0 0 .75rem; }}
.tabs {{ display: flex; gap: .35rem; margin-bottom: .75rem; }}
.tab {{ background: var(--code-bg); border: 1px solid var(--rule); border-radius: 6px;
  padding: .35rem .75rem; cursor: pointer; font-family: var(--font-body); font-size: .85rem; color: var(--ink); }}
.tab.active {{ background: var(--accent); color: white; border-color: var(--accent); }}
.preview {{ border: 1px solid var(--rule); border-radius: 8px; overflow: hidden; margin-bottom: .75rem; }}
.preview iframe {{ width: 100%; border: none; }}
.code {{ display: none; background: var(--code-bg); border: 1px solid var(--rule);
  border-radius: 6px; padding: .85rem; font-size: .8rem; overflow-x: auto; white-space: pre-wrap; }}
.code.active {{ display: block; }}
.meta {{ display: flex; justify-content: space-between; margin-top: .6rem;
  font-size: .85rem; color: var(--muted); }}
.meta a {{ color: var(--accent); text-decoration: none; }}
</style>
</head>
<body data-nav-slug="embed">
<a class="skip-link" href="#contenido">Saltar al contenido</a>
{lab_theme.NAV_HTML("coq")}
<div class="wrap" id="contenido" tabindex="-1">
<h1>Incrustar los laboratorios</h1>
<p class="sub">Copi\u00e1 y peg\u00e1 estos snippets en cualquier p\u00e1gina HTML para incrustar los laboratorios interactivos de Libertad. Todos los embeds funcionan con iframe cl\u00e1sico y como Web Component con Shadow DOM.</p>
{"".join(cards_html)}
</div>
<script>
{lab_theme.NAV_JS_TAIL};
document.querySelectorAll('.card').forEach(function(card) {{
  card.querySelectorAll('.tab').forEach(function(tab) {{
    tab.addEventListener('click', function() {{
      var kind = tab.dataset.tab;
      card.querySelectorAll('.tab').forEach(function(t) {{ t.classList.remove('active'); }});
      tab.classList.add('active');
      card.querySelectorAll('.code').forEach(function(c) {{ c.classList.remove('active'); }});
      card.querySelector('.code.' + kind).classList.add('active');
    }});
  }});
}});
</script>
</body>
</html>"""
    (OUT_DIR / "index.html").write_text(page)
    print(f"  embed/index.html — gallery page")

    # --- Copy EmbedBuilder.js ---
    src = SHARED_COMPONENTS / "EmbedBuilder.js"
    if src.exists():
        shutil.copy2(src, OUT_DIR / "EmbedBuilder.js")
        print(f"  embed/EmbedBuilder.js — copied")

    print("  \u2713 embed build complete")


def html_escape(s: str) -> str:
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


if __name__ == "__main__":
    build_embed()
