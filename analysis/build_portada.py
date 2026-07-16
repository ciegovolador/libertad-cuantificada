#!/usr/bin/env python3
"""Generate artifacts/web/portada.html — the single entry point hub.

Single self-contained HTML file (vanilla JS/CSS, no deps), opened directly
via file:// or served. Uses the same DESIGN.md palette/fonts as the labs,
and the same localStorage keys for theme + visited tracking.
"""

from pathlib import Path

import lab_theme
import nav_map

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "portada.html"

# ELI5 text for each slug in nav_map.ROUTE (except portada itself)
# Sourced from each lab's .eli5 or the paper
ELI5_MAP = {
    "campo-lab": (
        "Mover un punto por un campo de fuerzas y ver cómo su intención se vuelve conducta."
    ),
    "sc-lab": (
        "Dos libertades: ¿puedo cambiar el mundo? ¿puedo seguir siendo yo mientras lo intento?"
    ),
    "meta-lab": (
        "Corrés tras una meta que se mueve: a veces la alcanzás, a veces empatás, a veces correr más te aleja."
    ),
    "continuacion-lab": (
        "Editá una matriz y mirá si el sistema se calma, oscila o escapa: la identidad bajo transformación."
    ),
    "reglas-lab": (
        "Cada jugador reescribe su propia regla: el umbral exacto donde la cooperación se vuelve carrera sin fin."
    ),
    "ac-lab": (
        "256 reglas simples, un tablero: fractales, ciclos, caos — y el Cañón de Gliders que nunca para."
    ),
    "ac-blando-lab": (
        "El mismo autómata, pero a temperatura: las reglas se deshielan y el caos ordenado se vuelve borroso."
    ),
    "tabla-periodica": (
        "Una tabla tipo Mendeleev para sistemas acoplados: cada celda dice si existe, si es teorema, o si nadie miró."
    ),
    "mapa-conceptual": (
        "52 ideas conectadas por 69 flechas: arrastrá, filtrá, tocá un nodo para ver su definición exacta."
    ),
    "coq": (
        "Demostraciones formales en Coq corriendo en el navegador: elegí una y evaluá paso a paso."
    ),
}


def extract_eli5(slug: str) -> str:
    """Return the ELI5 text for a given slug (used by tests)."""
    return ELI5_MAP.get(slug, "")


def render() -> str:
    # Build cards for all route entries except portada itself
    cards = []
    num_map = {
        "portada": "⌂",
        "campo-lab": "①",
        "sc-lab": "②",
        "meta-lab": "③",
        "continuacion-lab": "④",
        "reglas-lab": "⑤",
        "ac-lab": "⑥",
        "ac-blando-lab": "⑦",
        "tabla-periodica": "⑧",
        "mapa-conceptual": "⑨",
        "coq": "⑩",
    }
    for entry in nav_map.ROUTE:
        slug = entry["slug"]
        num = num_map.get(slug, "•")
        advanced = slug in ("tabla-periodica", "mapa-conceptual")
        coq_warning = slug == "coq"

        advanced_pill = '<span class="pill adv">avanzado</span>' if advanced else ""
        coq_warn = '<span class="pill warn">⚠ necesita http://</span>' if coq_warning else ""
        paper_section_map = {
            "campo-lab": "§2.1–2.2",
            "sc-lab": "§2.2–3",
            "meta-lab": "§3",
            "continuacion-lab": "§4.1–4.4",
            "reglas-lab": "§4.5",
            "ac-lab": "Ap. I, H, G",
            "ac-blando-lab": "Ap. I",
            "tabla-periodica": "Ap. H",
            "mapa-conceptual": "todo",
            "coq": "Ap. F",
        }
        href = "coq/index.html" if slug == "coq" else f"{slug}.html"
        cards.append(f"""
        <article class="card" data-slug="{slug}">
          <div class="card-top">
            <span class="num">{num}</span>
            {advanced_pill}
          </div>
          <h3>{entry['title']}</h3>
          <p class="eli5">{ELI5_MAP.get(slug, '')}</p>
          <div class="card-bottom">
            <span class="section">{paper_section_map.get(slug, '')}</span>
            <a class="go" href="{href}" data-slug="{slug}">Ir →</a>
          </div>
          <div class="visited-mark" aria-hidden="true">✓</div>
          {coq_warn}
        </article>""")

    # Continue-where-left-off banner
    continue_banner = """
    <div id="continue-banner" class="continue-banner" style="display:none">
      <span id="continue-text"></span>
      <a id="continue-link" class="cta" href="#">Continuar →</a>
    </div>"""

    # Primary CTA + two secondary links in secondary-links div
    doors = """
    <div class="doors">
      <a class="door primary cta" href="campo-lab.html" data-slug="campo-lab">
        <span class="door-icon">▶</span>
        <span class="door-label">Empezar de cero</span>
        <span class="door-desc">primera parada: el campo y la conducta</span>
      </a>
      <div class="secondary-links">
        <a class="door secondary" href="paper.html" target="_blank" rel="noopener">
          <span class="door-icon">📄</span>
          <span class="door-label">Leer el paper</span>
          <span class="door-desc">versión rigurosa · PDF disponible</span>
        </a>
        <a class="door secondary" href="mapa-conceptual.html" data-slug="mapa-conceptual">
          <span class="door-icon">🗺</span>
          <span class="door-label">Ya conozco esto</span>
          <span class="door-desc">llevame al mapa completo</span>
        </a>
      </div>
    </div>"""

    html = f"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<!--NAV_HEAD_JS-->
<title>Libertad cuantificada — portada</title>
<!--FONT_LINKS-->
<link rel="icon" type="image/svg+xml" href="favicon.svg">
<style>
/*THEME*/
/*NAV_CSS*/
  :root {{
    --bg:#fbfaf7; --panel:#ffffff; --ink:#1a1a1a; --muted:#6b6255; --rule:#e3e1da;
    --accent:#8a3b2f; --accent-soft:#f4e6e1;
    --ochre:#c9962e; --ochre-soft:#f7ecd4;
    --wichi:#2f5d8a; --wichi-soft:#e2eaf2;
    --font-display: 'Fraunces', Georgia, serif;
    --font-body: 'DM Sans', -apple-system, sans-serif;
  }}
  :root[data-theme="dark"] {{
    --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
    --accent:#e0a08a; --accent-soft:#3a2620;
    --ochre:#e0bb6a; --ochre-soft:#3a3016;
    --wichi:#8ab0d8; --wichi-soft:#1c2c3a;
  }}
  @media (prefers-color-scheme: dark) {{
    :root:not([data-theme="light"]) {{
      --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
      --accent:#e0a08a; --accent-soft:#3a2620;
      --ochre:#e0bb6a; --ochre-soft:#3a3016;
      --wichi:#8ab0d8; --wichi-soft:#1c2c3a;
    }}
  }}
  * {{ box-sizing: border-box; }}
  body {{ margin:0; background:var(--bg); color:var(--ink);
    font-family:var(--font-body); line-height:1.6; padding: 0; }}
  .wrap {{ max-width: 980px; margin: 0 auto; padding: 2rem 1.25rem 4rem; }}
  header.hero {{ text-align: center; margin-bottom: 2.5rem; }}
  header.hero h1 {{ font-family: var(--font-display); font-size: clamp(2rem, 5vw, 2.8rem);
    line-height: 1.2; margin: 0 0 .5rem; font-weight: 700; }}
  header.hero .tagline {{ font-family: var(--font-display); font-style: italic; font-size: clamp(1.1rem, 2.5vw, 1.35rem);
    color: var(--muted); margin: 0 0 1.5rem; max-width: 60ch; margin-left: auto; margin-right: auto; }}
  .doors {{ display: flex; flex-direction: column; gap: 1rem; margin: 2rem auto 3rem; max-width: 520px; }}
  .door {{ display: flex; align-items: center; gap: 1rem; padding: 1.25rem 1.5rem; border-radius: 12px;
    text-decoration: none; border: 2px solid var(--rule); background: var(--panel);
    transition: border-color .2s, background .2s, transform .1s; }}
  .door:active {{ transform: scale(0.99); }}
  .door.primary {{ border-color: var(--accent); background: var(--accent-soft); }}
  .door.primary:hover {{ border-color: var(--accent); background: var(--accent); color: #fff; }}
  .door.secondary:hover {{ border-color: var(--accent); background: var(--accent-soft); }}
  .secondary-links {{ display: flex; flex-direction: column; gap: 1rem; width: 100%; }}
  .door-icon {{ font-size: 1.5rem; line-height: 1; flex-shrink: 0; }}
  .door-label {{ font-family: var(--font-display); font-size: 1.15rem; font-weight: 600; color: var(--ink); }}
  .door.primary .door-label {{ color: var(--accent); }}
  .door.primary:hover .door-label {{ color: #fff; }}
  .door-desc {{ font-size: .9rem; color: var(--muted); }}
  .door.primary:hover .door-desc {{ color: rgba(255,255,255,.85); }}

  .grid {{ display: grid; grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
    gap: 1.25rem; margin-top: 2rem; }}
  .card {{ position: relative; border: 1px solid var(--rule); border-radius: 12px;
    background: var(--panel); padding: 1.25rem; display: flex; flex-direction: column;
    min-height: 220px; transition: border-color .2s, box-shadow .2s; }}
  .card:hover {{ border-color: var(--accent); box-shadow: 0 8px 24px var(--shadow); }}
  .card-top {{ display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: .5rem; }}
  .card .num {{ font-family: var(--font-display); font-size: 1.5rem; font-weight: 700; color: var(--accent); line-height: 1; }}
  .pill {{ font-size: .65rem; font-weight: 600; padding: .15em .55em; border-radius: 999px;
    text-transform: uppercase; letter-spacing: .04em; }}
  .pill.adv {{ background: var(--ochre-soft); color: var(--ochre); border: 1px solid var(--ochre); }}
  .pill.warn {{ background: var(--accent-soft); color: var(--accent); border: 1px solid var(--accent); }}
  .card h3 {{ font-family: var(--font-display); font-size: 1.1rem; margin: 0 0 .5rem; font-weight: 600; }}
  .card .eli5 {{ font-family: var(--font-display); font-style: italic; font-size: .92rem;
    color: var(--ink); line-height: 1.5; margin: 0 0 1rem; flex: 1; }}
  .card-bottom {{ display: flex; justify-content: space-between; align-items: center; margin-top: auto; }}
  .card .section {{ font-size: .78rem; color: var(--muted); font-family: var(--font-body); }}
  .card .go {{ font-family: var(--font-display); font-size: .9rem; color: var(--accent);
    text-decoration: none; font-weight: 500; }}
  .card .go:hover {{ text-decoration: underline; }}
  .visited-mark {{ position: absolute; top: .75rem; right: .75rem; font-size: 1.2rem;
    color: var(--ochre); opacity: 0; transition: opacity .3s; pointer-events: none; }}
  .card.visited .visited-mark {{ opacity: 1; }}
  .continue-banner {{ display: flex; align-items: center; justify-content: center; gap: 1rem;
    padding: 1rem 1.5rem; background: var(--accent-soft); border: 2px solid var(--accent);
    border-radius: 10px; margin-bottom: 2rem; font-family: var(--font-display); }}
  .continue-banner #continue-text {{ color: var(--ink); }}
  .cta {{ display: inline-block; background: var(--accent); color: #fff; padding: .6em 1.2em;
    border-radius: 8px; text-decoration: none; font-weight: 600; font-family: var(--font-body); }}
  .cta:hover {{ opacity: .9; }}

  @media (max-width: 560px) {{
    .door {{ flex-direction: column; text-align: center; gap: .5rem; }}
    .door-label {{ font-size: 1rem; }}
  }}
</style>
</head>
<body>
<!--NAV-->
<div class="wrap">
  <header class="hero">
    <h1>Libertad cuantificada</h1>
    <p class="tagline">¿Qué significa ser libre, en números? Dos medidas: ¿puedo cambiar el mundo? y ¿puedo seguir siendo yo mientras lo intento?</p>
  </header>
  {continue_banner}
  {doors}
  <div class="grid" id="grid">
    {''.join(cards)}
  </div>
  <p style="text-align:center; color:var(--muted); font-size:.85rem; margin-top:2.5rem;">
    Coq interactivo → <a href="coq/index.html" target="_blank" rel="noopener" style="color:var(--accent);">coq/index.html</a>
    <span class="pill warn" style="margin-left:.5rem;">⚠ necesita http://</span>
  </p>
</div>
<script>
(function() {{
  // Theme restore (must run before paint)
  var t = localStorage.getItem('libertad-theme');
  if (t) document.documentElement.setAttribute('data-theme', t);

  // Theme toggle (delegated to nav rail's button)
  var themeBtn = document.getElementById('theme-toggle');
  if (themeBtn) {{
    themeBtn.addEventListener('click', function() {{
      var cur = document.documentElement.getAttribute('data-theme');
      var next = cur === 'dark' ? 'light' : (cur === 'light' ? 'dark' : (matchMedia('(prefers-color-scheme: dark)').matches ? 'light' : 'dark'));
      document.documentElement.setAttribute('data-theme', next);
      localStorage.setItem('libertad-theme', next);
    }});
  }}

  // Visited cards from localStorage
  var seen = JSON.parse(localStorage.getItem('libertad-visitado') || '{{}}');
  document.querySelectorAll('.card[data-slug]').forEach(function(card) {{
    if (seen[card.dataset.slug]) card.classList.add('visited');
  }});

  // Continue banner
  var ruta = localStorage.getItem('libertad-ruta');
  if (ruta) {{
    var entry = STOPS.find(function(s) {{ return s.slug === ruta; }});
    if (entry) {{
      var banner = document.getElementById('continue-banner');
      var text = document.getElementById('continue-text');
      var link = document.getElementById('continue-link');
      text.textContent = 'Continuar donde quedaste: ' + entry.num + ' ' + entry.title;
      link.href = entry.slug + '.html';
      banner.style.display = 'flex';
    }}
  }}

  // STOPS data for continue banner
  var STOPS = {list(ELI5_MAP.items())};
}})();
</script>
</body>
</html>"""

    # Replace placeholders
    html = html.replace("<!--FONT_LINKS-->", lab_theme.FONT_LINKS)
    html = html.replace("/*THEME*/", lab_theme.CSS_THEME)
    html = html.replace("/*NAV_CSS*/", lab_theme.NAV_CSS)
    html = html.replace("<!--NAV_HEAD_JS-->", lab_theme.NAV_HEAD_JS)
    html = html.replace("<!--NAV-->", lab_theme.NAV_HTML("portada"))
    # Note: NAV_JS_TAIL not needed on portada (no slug to mark visited)
    return html


def main() -> int:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(render(), encoding="utf-8")
    print(f"wrote {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
