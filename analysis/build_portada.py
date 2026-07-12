#!/usr/bin/env python3
"""Write artifacts/web/portada.html — el punto de entrada único del sitio.

plan-eng-review, 2026-07-11/12, "UX entry point" review, item 3 (T4). Hero +
tres puertas (empezar de cero / leer el paper / ya conozco esto) + una
grilla de 9 tarjetas, una por parada de nav_map.ROUTE, reusando cada .eli5
verbatim (extraído del HTML ya renderizado de cada lab — nunca reescrito a
mano acá, para que no haya una segunda copia que pueda desalinearse).

index.html (el paper) no se toca ni se renombra — sigue siendo el paper;
esta es la entrada nueva a la que apuntan README y el link "⌂ Libertad" del
rail compartido (lab_theme.NAV_HTML).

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
OUT = ROOT / "artifacts" / "web" / "portada.html"

# Only the 6 has_rail=True stops have a build_*_lab module to import and an
# .eli5 paragraph to extract. tabla-periodica/mapa-conceptual/coq (has_rail=
# False this pass) get a plain description in the grid instead — see
# NO_ELI5_BLURB below.
LAB_MODULES = {
    "campo-lab": "build_campo_lab",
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
        cards.append(f"""
    <a class="card" href="{slug}.html" data-visited-key="{slug}">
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
  .hero { max-width: 780px; margin: 0 auto; padding: 3rem 1.25rem 1.5rem; text-align: center; }
  .hero h1 { font-family: var(--font-display); font-size: 2rem; margin: 0 0 .5em; }
  .hero p { color: var(--muted); font-size: 1.05rem; max-width: 60ch; margin: 0 auto 2rem; }
  .doors { display: flex; gap: 1rem; flex-wrap: wrap; justify-content: center; margin: 0 auto 3rem;
    max-width: 900px; padding: 0 1.25rem; }
  .door { flex: 1 1 220px; border: 1px solid var(--rule); border-radius: 10px; background: var(--panel);
    padding: 1.4rem 1.2rem; text-decoration: none; color: var(--ink); text-align: center; }
  .door:hover { background: var(--accent-soft); }
  .door .icon { font-size: 1.6rem; display: block; margin-bottom: .4em; }
  .door h2 { font-family: var(--font-display); font-size: 1.05rem; margin: 0 0 .3em; }
  .door p { color: var(--muted); font-size: .85rem; margin: 0; }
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
</div>

<div class="doors">
  <a class="door" href="campo-lab.html" id="door-empezar">
    <span class="icon">🌱</span>
    <h2>Empezar de cero</h2>
    <p>Seis laboratorios interactivos, en el orden que construye intuición.</p>
  </a>
  <a class="door" href="index.html">
    <span class="icon">📄</span>
    <h2>Leer el paper</h2>
    <p>La versión rigurosa (también hay PDF para descargar en su barra).</p>
  </a>
  <a class="door" href="#grid">
    <span class="icon">🗺️</span>
    <h2>Ya conozco esto</h2>
    <p>Llevame directo a la grilla — quiero elegir yo.</p>
  </a>
</div>

<h2 class="grid-title" id="grid">Las nueve paradas</h2>
<div class="grid">
<!--CARDS-->
</div>

<p class="foot">Cada tarjeta tiene su frase en criollo antes de la matemática.
Los checks <span style="color:var(--wichi)">●</span> se llenan solos a medida
que visitás cada página (guardado en tu navegador, nada se manda a ningún
lado).</p>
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
      var target = document.querySelector('.card[data-visited-key="' + lastRoute + '"]');
      if (btn && target) {
        btn.querySelector('h2').textContent = 'Continuar donde quedaste';
        btn.querySelector('p').textContent = target.querySelector('h3').textContent;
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
    """Portada isn't a rail stop (has_rail entries are the 6 labs), so it
    gets a minimal nav: just the home logo + theme toggle, no dots/arrows."""
    return (
        '<nav id="site-nav">'
        '<a class="home" href="portada.html" title="Portada">⌂ Libertad</a>'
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
