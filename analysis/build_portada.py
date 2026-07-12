#!/usr/bin/env python3
"""Write artifacts/web/index.html — el punto de entrada único del sitio.

plan-eng-review, 2026-07-11/12, "UX entry point" review, item 3 (T4); moved
to index.html (2026-07-12, design pass) so it's what "/" actually serves
instead of the paper. Hero + tres puertas (empezar de cero / leer el paper /
ya conozco esto) + una grilla de tarjetas, una por parada de nav_map.ROUTE,
reusando cada .eli5 verbatim (extraído del HTML ya renderizado de cada lab —
nunca reescrito a mano acá, para que no haya una segunda copia que pueda
desalinearse).

The paper's web version now lives at paper.html (build_web.py) — "leer el
paper" links there, not to this file. The "⌂ Libertad" link in the shared
rail (lab_theme.NAV_HTML) points back at index.html.

Usage:
    python analysis/build_portada.py
"""
import importlib
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import lab_theme  # noqa: E402
import nav_map  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "index.html"

# Only the 7 has_rail=True stops have a build_*_lab module to import and an
# .eli5 paragraph to extract. tabla-periodica/mapa-conceptual/coq (has_rail=
# False this pass) get a plain description in the grid instead — see
# NO_ELI5_BLURB below.
LAB_MODULES = {
    "campo-lab": "build_campo_lab",
    "sc-lab": "build_sc_lab",
    "meta-lab": "build_meta_lab",
    "continuacion-lab": "build_continuacion_lab",
    "reglas-lab": "build_reglas_lab",
    "ac-lab": "build_ac_lab",
    "ac-blando-lab": "build_ac_blando_lab",
}

NO_ELI5_BLURB = {
    "tabla-periodica": "El mapa epistémico completo: qué está demostrado, qué es conjetura, qué sigue abierto.",
    "mapa-conceptual": "Los 52 objetos del proyecto y sus 69 relaciones, en un grafo que se puede arrastrar.",
    "coq": "Las demostraciones del paper, corriendo de verdad en el navegador (necesita servidor http).",
}

ELI5_RE = re.compile(r'<p class="eli5">(.*?)</p>', re.DOTALL)


def extract_eli5(slug: str) -> str:
    module = importlib.import_module(LAB_MODULES[slug])
    html = module.render()
    m = ELI5_RE.search(html)
    if not m:
        raise RuntimeError(f"no .eli5 paragraph found in {slug}'s rendered HTML")
    # collapse the source's line-wrapping whitespace to single spaces
    return re.sub(r"\s+", " ", m.group(1)).strip()


def build_cards() -> str:
    cards = []
    for entry in nav_map.ROUTE:
        slug = entry["slug"]
        if slug in LAB_MODULES:
            blurb = extract_eli5(slug)
            badge = ""
        else:
            blurb = NO_ELI5_BLURB[slug]
            badge = '<span class="badge">avanzado</span>'
        n = nav_map.ROUTE.index(entry) + 1
        # coq is a directory (artifacts/web/coq/index.html), not a flat page
        href = "coq/index.html" if slug == "coq" else f"{slug}.html"
        cards.append(f"""
    <a class="card" href="{href}" data-visited-key="{slug}">
      <div class="card-head"><span class="num">{n}</span>{badge}</div>
      <h3>{entry["title"]}</h3>
      <p>{blurb}</p>
    </a>""")
    return "".join(cards)


HTML = r"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<!--NAV_HEAD_JS-->
<title>Libertad cuantificada — portada</title>
<!--FONT_LINKS-->
<style>
/*THEME*/
/*NAV_CSS*/
  * { box-sizing: border-box; }
  body { margin:0; background:var(--bg); color:var(--ink);
    font-family:var(--font-body); line-height:1.5; padding-bottom: 4rem; }
  .hero { max-width: 1040px; margin: 0 auto; padding: 3.5rem 1.25rem 2rem; }
  .hero h1 { font-family: var(--font-display); font-weight: 500; font-size: clamp(2rem, 4.5vw, 2.6rem);
    line-height: 1.15; margin: 0 0 .5em; max-width: 16ch; }
  .hero p { color: var(--muted); font-size: 1.05rem; max-width: 52ch; margin: 0 0 1.6rem; }
  .hero-actions { display: flex; flex-wrap: wrap; align-items: baseline; gap: 1.4rem; }
  .cta { display: inline-block; background: var(--accent); color: #fff; text-decoration: none;
    font-family: var(--font-display); font-weight: 600; font-size: 1.05rem;
    padding: .7em 1.3em; border-radius: 8px; }
  .cta:hover { opacity: .9; }
  .cta-sub { color: var(--muted); font-size: .82rem; margin: .5em 0 0; }
  .secondary-links { display: flex; flex-wrap: wrap; gap: 1.2rem; font-size: .92rem; }
  .secondary-links a { color: var(--ink); border-bottom: 1px solid var(--rule); text-decoration: none;
    padding-bottom: .1em; }
  .secondary-links a:hover { border-color: var(--accent); color: var(--accent); }
  .grid-title { max-width: 1040px; margin: 0 auto; padding: 0 1.25rem; font-family: var(--font-display);
    font-size: 1.1rem; color: var(--muted); }
  .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(260px, 1fr)); gap: 1rem;
    max-width: 1040px; margin: 1rem auto 0; padding: 0 1.25rem; }
  .card { border: 1px solid var(--rule); border-radius: 10px; background: var(--panel);
    padding: 1.1rem 1.2rem; text-decoration: none; color: var(--ink); display: block; }
  .card:hover { background: var(--accent-soft); }
  .card-head { display: flex; justify-content: space-between; align-items: center; margin-bottom: .4em; }
  .card .num { font-family: var(--font-display); color: var(--accent); font-weight: 600; }
  .card .badge { font-size: .72rem; background: var(--ochre-soft); color: var(--ochre);
    border-radius: 999px; padding: .15em .6em; }
  .card h3 { font-family: var(--font-display); font-size: 1rem; margin: 0 0 .3em; }
  .card p { color: var(--muted); font-size: .85rem; margin: 0; }
  .card.visited { border-color: var(--wichi); }
  .card.visited .num::after { content: " ✓"; color: var(--wichi); }
  .foot { max-width: 1040px; margin: 2rem auto 0; padding: 0 1.25rem; font-size: .82rem; color: var(--muted); }
  .foot a { color: var(--accent); }
</style>
</head>
<body data-nav-slug="portada">
<!--NAV-->
<div class="hero">
  <h1>¿Qué significa ser libre, en números?</h1>
  <p>Dos medidas: ¿puedo cambiar el mundo? y ¿puedo seguir siendo yo mientras lo
  intento? Un marco matemático las cuantifica — y este sitio te deja jugar con
  cada pieza antes (o en vez) de leer las pruebas.</p>
  <div class="hero-actions">
    <div>
      <a class="cta" href="campo-lab.html" id="door-empezar">Empezar de cero →</a>
      <p class="cta-sub">Siete laboratorios, en el orden que construye intuición
      (más tres paradas extra abajo, para quien ya conoce el terreno).</p>
    </div>
    <div class="secondary-links">
      <a href="paper.html">Leer el paper</a>
      <a href="#grid">Ir directo a la grilla</a>
    </div>
  </div>
</div>

<h2 class="grid-title" id="grid">Las diez paradas</h2>
<div class="grid">
<!--CARDS-->
</div>

<p class="foot">Cada tarjeta tiene su frase en criollo antes de la matemática.
Un <span style="color:var(--wichi)">✓</span> aparece solo a medida que visitás
cada página (guardado en tu navegador, nada se manda a ningún lado).</p>
<script>
(function () {
  "use strict";
  var root = document.documentElement;
  document.getElementById('theme-toggle').addEventListener('click', function () {
    var cur = root.getAttribute('data-theme');
    var next = cur === 'dark' ? 'light' : (cur === 'light' ? 'dark' : (matchMedia('(prefers-color-scheme: dark)').matches ? 'light' : 'dark'));
    root.setAttribute('data-theme', next);
    localStorage.setItem('libertad-theme', next);
  });
  try {
    var seen = JSON.parse(localStorage.getItem('libertad-visitado') || '{}');
    var lastRoute = localStorage.getItem('libertad-ruta');
    document.querySelectorAll('.card[data-visited-key]').forEach(function (c) {
      if (seen[c.dataset.visitedKey]) c.classList.add('visited');
    });
    if (lastRoute && seen[lastRoute]) {
      var btn = document.getElementById('door-empezar');
      var sub = btn ? btn.parentElement.querySelector('.cta-sub') : null;
      var target = document.querySelector('.card[data-visited-key="' + lastRoute + '"]');
      if (btn && sub && target) {
        btn.textContent = 'Continuar donde quedaste →';
        sub.textContent = target.querySelector('h3').textContent;
        btn.setAttribute('href', lastRoute + '.html');
      }
    }
  } catch (e) { /* localStorage unavailable — doors still work, no resume/checks */ }
})();
</script>
</body>
</html>
"""


def _portada_nav() -> str:
    """Portada isn't a rail stop (has_rail entries are the 7 labs), so it
    gets a minimal nav: just the home logo + theme toggle, no dots/arrows."""
    return (
        '<nav id="site-nav">'
        '<a class="home" href="index.html" title="Portada">⌂ Libertad</a>'
        '<span style="flex:1"></span>'
        '<button id="theme-toggle" title="Modo claro/oscuro">◐</button>'
        "</nav>"
    )


def render() -> str:
    return (
        HTML.replace("<!--FONT_LINKS-->", lab_theme.FONT_LINKS)
        .replace("/*THEME*/", lab_theme.CSS_THEME)
        .replace("/*NAV_CSS*/", lab_theme.NAV_CSS)
        .replace("<!--NAV_HEAD_JS-->", lab_theme.NAV_HEAD_JS)
        .replace("<!--NAV-->", _portada_nav())
        .replace("<!--CARDS-->", build_cards())
    )


def main() -> int:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(render(), encoding="utf-8")
    print(f"wrote {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
