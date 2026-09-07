#!/usr/bin/env python3
"""Generate artifacts/web/index.html — the single entry point hub.

Single self-contained HTML file (vanilla JS/CSS, no deps), opened directly
via file:// or served. Uses the same DESIGN.md palette/fonts as the labs,
and the same localStorage keys for theme + visited tracking.
"""

from pathlib import Path

import template_base

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "index.html"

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
        "52 ideas conectadas con flechas: tocá una y ves de dónde viene. Arrastrá para explorar."
    ),
    "coq": (
        "Demostraciones formales en Coq corriendo en el navegador: elegí una y evaluá paso a paso."
    ),
    "levenshtein-lab": (
        "Distancia de Levenshtein entre sistemas: dos cadenas y el costo mínimo de transformar una en otra."
    ),
    "attention-lab": (
        "Tenés que traducir una frase larguísima pero solo podés recordar 3 palabras: ¿cuáles elegís mirar? El brillo = cuánto pesa cada palabra."
    ),
    "lewin-lab": (
        "Tu identidad (λ′) se transmite al entorno y se satura en una curva-S frente a la norma (μ′): socialización, equilibrio o liderazgo, medidos en |λ| = γ̂ = λ′ − μ′."
    ),
    "shannon-lab": (
        "Entropía de Shannon y redundancia: medí cuánta información pasa realmente por un canal y cuánta se pierde."
    ),
}


def extract_eli5(slug: str) -> str:
    """Return the ELI5 text for a given slug (used by tests)."""
    return ELI5_MAP.get(slug, "")


def render() -> str:
    # Build cards for all route entries except portada itself
    cards = []
    num_map = {
        "campo-lab": "①",
        "sc-lab": "②",
        "meta-lab": "③",
        "continuacion-lab": "④",
        "reglas-lab": "⑤",
        "ac-lab": "⑥",
        "ac-blando-lab": "⑦",
        "levenshtein-lab": "⑧",
        "attention-lab": "⑨",
        "lewin-lab": "⑩",
        "shannon-lab": "⑪",
        "tabla-periodica": "⑫",
        "mapa-conceptual": "⑬",
        "coq": "⑭",
    }
    for entry in template_base.nav_map.ROUTE:
        slug = entry["slug"]
        if slug == "portada":
            continue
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
            "levenshtein-lab": "Ap. J",
            "attention-lab": "§5.1–5.3",
            "lewin-lab": "§4.6",
            "shannon-lab": "§5.4",
            "tabla-periodica": "Ap. H",
            "mapa-conceptual": "todo",
            "coq": "Ap. F",
        }
        href = "coq/index.html" if slug == "coq" else f"{slug}.html"
        extra = ""
        if advanced:
            extra = f' <span class="badge">avanzado</span>'
        if coq_warning:
            extra = ' <span class="badge">requiere http://</span>'
        cards.append(f"""
        <a class="card" href="{href}" data-slug="{slug}">
          <span class="card-num">{num}{extra}</span>
          <h3>{entry['title']}</h3>
          <p class="eli5">{ELI5_MAP.get(slug, '')}</p>
        </a>""")

    # Continue-where-left-off banner
    continue_banner = """
    <div id="continue-banner" class="continue-banner" style="display:none">
      <span id="continue-text"></span>
      <a id="continue-link" class="cta" href="#">Continuar →</a>
    </div>"""

    stops_items = []
    for entry in template_base.nav_map.ROUTE:
        k = entry["slug"]
        if k == "portada":
            continue
        v = ELI5_MAP.get(k, entry.get("title", ""))
        n = num_map.get(k, "•")
        stops_items.append(f"    {{slug: '{k}', title: '{v}', num: '{n}'}}")
    stops_str = ",\n".join(stops_items)

    # Primary CTA + two secondary links in secondary-links div
    doors = """
    <div class="hero-actions">
      <a class="cta" href="campo-lab.html">Empezar de cero →</a>
      <div class="secondary-links">
        <a href="paper.html">Leer el paper</a>
        <a href="mapa-conceptual.html">Ir al mapa</a>
      </div>
    </div>"""

    return template_base.render_portada_page(
        title="Libertad cuantificada — portada",
        description="Libertad cuantificada: una exploración interactiva de la libertad como acoplamiento dinámico, con laboratorios, el paper completo y una tabla periódica de sistemas.",
        body_html=f"""
<main id="contenido" tabindex="-1">
<div class="welcome-banner" id="welcome-banner">
  <button class="close-welcome" id="close-welcome" aria-label="Cerrar bienvenida">× <span style="font-size:.85rem; margin-left:.3em;">Entendido</span></button>
  <h2>Bienvenido</h2>
  <p>Esta es una exploración interactiva — podés seguir la ruta guiada de laboratorios o ir directo al mapa completo.</p>
  <a href="campo-lab.html" class="cta">Empezar la ruta &rarr;</a>
</div>
<div class="hero">
  <h1>Libertad cuantificada</h1>
  <p class="tagline">¿Qué significa ser libre, en números? Dos medidas: ¿puedo cambiar el mundo? y ¿puedo seguir siendo yo mientras lo intento?</p>
  {continue_banner}
  {doors}
</div>
<h2 class="grid-title" id="grid">Las trece paradas</h2>
<div class="grid">
  {''.join(cards)}
</div>
<p class="foot">
  <a href="coq/index.html">Coq interactivo</a> · necesitás http://
</p>
</main>
""",
        head_css=r"""
  * { box-sizing: border-box; }
  body { margin:0; background:var(--bg); color:var(--ink);
    font-family:var(--font-body); line-height:1.5; padding-bottom:4rem; }
  .hero { max-width: 1040px; margin: 0 auto; padding: 3.5rem 1.25rem 2rem; }
  .hero h1 { font-family: var(--font-display); font-weight: 500; font-size: clamp(2rem, 4.5vw, 2.6rem);
    line-height: 1.15; margin: 0 0 .5em; max-width: 16ch; }
  .hero .tagline { color: var(--muted); font-size: 1.05rem; max-width: 52ch; margin: 0 0 1.6rem; line-height: 1.6; }
  .hero-actions { display: flex; flex-wrap: wrap; align-items: baseline; gap: 1.4rem; }
  .cta { display: inline-block; background: var(--accent); color: #fff; text-decoration: none;
    font-family: var(--font-display); font-weight: 600; font-size: 1.05rem;
    padding: .7em 1.3em; border-radius: 8px; }
  .cta:hover { opacity: .9; }
  .secondary-links { display: flex; flex-wrap: wrap; gap: 1.2rem; font-size: .92rem; }
  .secondary-links a { color: var(--ink); border-bottom: 1px solid var(--rule); text-decoration: none;
    padding-bottom: .1em; }
  .secondary-links a:hover { border-color: var(--accent); color: var(--accent); }
  .grid-title { max-width: 1040px; margin: 2rem auto 0; padding: 0 1.25rem; font-family: var(--font-display);
    font-size: 1.1rem; color: var(--muted); }
  .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 1px;
    max-width: 1040px; margin: 1rem auto 0; padding: 0 1.25rem;
    background: var(--rule); border: 1px solid var(--rule); border-radius: 10px; overflow: hidden; }
  .card { padding: 1.1rem 1.2rem; text-decoration: none; color: var(--ink); display: flex;
    flex-direction: column; gap: .25rem; background: var(--bg); }
  .card:hover { background: var(--panel); }
  .card-num { font-family: var(--font-display); color: var(--accent); font-size: .82rem;
    font-weight: 600; letter-spacing: .03em; }
  .card h3 { font-family: var(--font-display); font-size: 1rem; font-weight: 500; margin: 0; }
  .card .eli5 { color: var(--muted); font-size: .85rem; margin: .15em 0 0; line-height: 1.5; }
  .card .badge { font-size: .7rem; color: var(--ochre); font-weight: 600;
    text-transform: uppercase; letter-spacing: .04em; }
  .card.visited { background: var(--accent-soft); }
  .card.visited .card-num::after { content: " · visto"; color: var(--ochre); font-weight: 400; }

  .continue-banner { display: flex; align-items: center; justify-content: center; gap: 1rem;
    padding: .75rem 1.25rem; background: var(--accent-soft); border: 1px solid var(--accent);
    border-radius: 8px; margin-bottom: 2rem; font-family: var(--font-display); font-size: .9rem;
    max-width: 1040px; margin-left: auto; margin-right: auto; }
  .continue-banner #continue-text { color: var(--ink); }
  .continue-banner .cta { font-size: .9rem; padding: .45em 1em; }

  .welcome-banner { display: none; position: relative; max-width: 1040px; margin: 0 auto 1.5rem;
    padding: 1.25rem 1.5rem; background: var(--accent-soft); border: 1px solid var(--accent);
    border-radius: 8px; }
  .welcome-banner h2 { font-family: var(--font-display); font-size: 1.15rem; margin: 0 0 .35rem;
    font-weight: 500; }
  .welcome-banner p { font-size: .9rem; color: var(--muted); margin: 0 0 .8rem; line-height: 1.5; }
  .welcome-banner .close-welcome { position: absolute; top: .5rem; right: .6rem; background: none;
    border: none; font-size: 1.2rem; cursor: pointer; color: var(--muted); padding: .6rem .8rem; line-height: 1; min-height: 44px; min-width: 44px; display: inline-flex; align-items: center; justify-content: center; }
  .welcome-banner .close-welcome:hover { color: var(--ink); }
  .welcome-banner .cta { font-size: .9rem; padding: .45em 1em; }

  .foot { max-width: 1040px; margin: 2rem auto 0; padding: 0 1.25rem; font-size: .82rem; color: var(--muted); }
  .foot a { color: var(--accent); }
""",
        body_js=r"""<script>
(function() {
  // STOPS data for continue banner — must be before first use (hoisting)
  var STOPS = [
    """ + stops_str + """
  ];

  // Theme restore (must run before paint)
  var t = localStorage.getItem('libertad-theme');
  if (t) document.documentElement.setAttribute('data-theme', t);

  // Theme toggle (delegated to nav rail's button)
  var themeBtn = document.getElementById('theme-toggle');
  if (themeBtn) {
    themeBtn.addEventListener('click', function() {
      var cur = document.documentElement.getAttribute('data-theme');
      var next = cur === 'dark' ? 'light' : (cur === 'light' ? 'dark' : (matchMedia('(prefers-color-scheme: dark)').matches ? 'light' : 'dark'));
      document.documentElement.setAttribute('data-theme', next);
      localStorage.setItem('libertad-theme', next);
    });
  }

  // Visited cards from localStorage
  var seen = JSON.parse(localStorage.getItem('libertad-visitado') || '{}');
  document.querySelectorAll('.card[data-slug]').forEach(function(card) {
    if (seen[card.dataset.slug]) card.classList.add('visited');
  });

  // Continue banner
  var ruta = localStorage.getItem('libertad-ruta');
  if (ruta) {
    var entry = STOPS.find(function(s) { return s.slug === ruta; });
    if (entry) {
      var banner = document.getElementById('continue-banner');
      var text = document.getElementById('continue-text');
      var link = document.getElementById('continue-link');
      text.textContent = 'Continuar donde quedaste: ' + entry.num + ' ' + entry.title;
      link.href = entry.slug + '.html';
      banner.style.display = 'flex';
    }
  }

  // Welcome banner (first visit only)
  var hasVisited = Object.keys(seen).length > 0;
  if (!hasVisited) {
    document.getElementById('welcome-banner').style.display = 'block';
  }
  document.getElementById('close-welcome').addEventListener('click', function() {
    document.getElementById('welcome-banner').style.display = 'none';
    seen['portada'] = true;
    localStorage.setItem('libertad-visitado', JSON.stringify(seen));
  });
})();
</script>""",
    )


def main() -> int:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(render(), encoding="utf-8")
    print(f"wrote {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())