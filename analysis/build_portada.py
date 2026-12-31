#!/usr/bin/env python3
"""Generate artifacts/web/index.html — the single entry point hub.

Single self-contained HTML file (vanilla JS/CSS, no deps), opened directly
via file:// or served. Uses the same DESIGN.md palette/fonts as the labs,
and the same localStorage keys for theme + visited tracking.
"""

import re
from pathlib import Path

import build_mapa
import lab_theme
import nav_map
import paper_refs
import template_base

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "web" / "index.html"


def _revision() -> str:
    """Read artifacts/web/build.json (written by build_buildinfo.py in Phase 1).

    Tolerates a missing/corrupt file so the builder also works standalone.
    """
    info = try_read_json(ROOT / "artifacts" / "web" / "build.json")
    sha = info.get("git_sha", "")
    date = info.get("git_date", "")
    if not sha:
        return ""
    return f'<span class="revision">revisión {sha}{f" · {date}" if date else ""}</span>'


def try_read_json(path: Path) -> dict:
    try:
        import json

        return json.loads(path.read_text(encoding="utf-8"))
    except Exception:  # noqa: BLE001 — best-effort footer decoration
        return {}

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
        f"{len(build_mapa.parse_nodes(build_mapa.SRC.read_text(encoding='utf-8')))} ideas conectadas con flechas: tocá una y ves de dónde viene. Arrastrá para explorar."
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
        "Tu identidad se transmite al entorno con ganancia λ<sub>cult</sub> y se satura en una curva-S frente a la norma (μ<sub>cult</sub>): socialización, equilibrio o liderazgo, según que R₀ = g·λ<sub>cult</sub>/μ<sub>cult</sub> quede por debajo, en o por encima de 1."
    ),
    "shannon-lab": (
        "Entropía de Shannon y redundancia: medí cuánta información pasa realmente por un canal y cuánta se pierde."
    ),
}


def extract_eli5(slug: str) -> str:
    """Return the ELI5 text for a given slug (used by tests)."""
    return ELI5_MAP.get(slug, "")




FM = paper_refs.front_matter()


def render() -> str:
    # Build cards for all route entries except portada itself
    cards = []
    nums = [f"{i:02d}" for i in range(1, 15)]
    num_map = {
        slug: num
        for slug, num in zip(
            [e["slug"] for e in template_base.nav_map.ROUTE if e["slug"] != "portada"],
            nums,
        )
    }

    def _volumes() -> list[tuple[str, str, str]]:
        vols = []
        for p in sorted((ROOT / "manuscript").glob("volumen-*.md")):
            n = int(re.match(r"volumen-(\d+)-", p.name).group(1))
            m = re.search(r'^title:\s*"(.+)"', p.read_text(encoding="utf-8"), re.M)
            vols.append((str(n), p.stem, m.group(1) if m else p.stem))
        return sorted(vols, key=lambda x: int(x[0]))

    def _monografias() -> list[tuple[str, str]]:
        out = []
        for p in sorted((ROOT / "artifacts" / "web" / "monografias").glob("*.pdf")):
            name = p.stem.replace("-", " ").capitalize()
            out.append((p.name, name))
        return out
    for entry in template_base.nav_map.ROUTE:
        slug = entry["slug"]
        if slug == "portada":
            continue
        num = num_map.get(slug, "•")
        if slug == "coq":
            num = "✓"
        # The paper sections each card covers, cited by stable id (manuscript/result-ids.json)
        # and rendered to the current number when the page is built. A hand-typed number
        # here once sent the automata lab to the glossary and two labs to sections that
        # do not exist.
        paper_section_map = {
            "campo-lab": "[[ref:794b329a-77e5-4c7e-ad97-6d70d7634ea3]]–[[ref:71c3ff50-b662-4b20-a910-4687d21959e8]]",
            "sc-lab": "[[ref:71c3ff50-b662-4b20-a910-4687d21959e8]], [[ref:3680067f-018e-4eb9-9463-2700e93dbe6d]]",
            "meta-lab": "[[ref:3680067f-018e-4eb9-9463-2700e93dbe6d]]",
            "continuacion-lab": "[[ref:05638003-1e15-4d0b-a1c2-74ceb340a599]]–[[ref:196f61aa-1cae-4a97-b660-5b160800d6ec]]",
            "reglas-lab": "[[ref:3c0c1930-2ea5-4fd5-8483-fe65521c9445]]",
            "ac-lab": "[[ref:4acf3771-9b2c-449f-bbc1-9f7b64d5dc70]], [[ref:f70f4550-1d54-4342-88d8-60c0ed1937bd]]",
            "ac-blando-lab": "[[ref:4acf3771-9b2c-449f-bbc1-9f7b64d5dc70]], [[ref:a6c36731-9442-42b9-accb-18a347274c1b]]",
            "levenshtein-lab": "[[ref:7ffad3e3-1e6b-4a7b-82c7-856576d9fd8e]], [[ref:0421e09e-1b1b-4d91-b112-28880ab1477a]]",
            "attention-lab": "[[ref:794b329a-77e5-4c7e-ad97-6d70d7634ea3]]",
            "lewin-lab": "[[ref:492e28a6-c2ba-49ea-8110-9f4a94250178]], [[ref:c0ad7abb-8ca3-4674-92cc-32427243d0a3]]",
            "shannon-lab": "[[ref:ab92906d-5b40-408a-b2e0-c4d40190b7fa]]",
            "tabla-periodica": "[[ref:e8c0507c-68e5-4c6c-91e6-506667d0cc5c]]",
            "mapa-conceptual": "todo",
            "coq": "[[ref:b6bb104b-d67c-4610-8e8c-160c254100ff]], [[ref:e6c74be4-df72-4f92-848f-f2a48ded379f]]",
        }
        meta = "avanzado" if slug in ("tabla-periodica", "mapa-conceptual") else ""
        if slug == "coq":
            meta = "necesita http://"
        section = paper_section_map.get(slug, "")
        if section and meta:
            ref = f'<small class="card-ref"><span class="meta">{meta}</span> · {section}</small>'
        elif section:
            ref = f'<small class="card-ref">{section}</small>'
        else:
            ref = f'<small class="card-ref"><span class="meta">{meta}</span></small>' if meta else ""
        href = "coq/index.html" if slug == "coq" else f"{slug}.html"
        cards.append(f"""
        <a class="card" href="{href}" data-slug="{slug}">
          <span class="card-num">{num}</span>
          <h3>{entry['title']}</h3>{ref}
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

    # Primary CTA + secondary links
    pdf = f'\n        <a href="{lab_theme.asset_href("paper.pdf")}">Descargar PDF' + (" (desactualizado)" if nav_map.paper_pdf_stale() else "") + '</a>' if nav_map.paper_pdf_available() else ""
    doors = f"""
      <a class="cta" href="campo-lab.html">Empezar de cero →</a>
      <div class="secondary-links">
        <a href="serie.html">Leer la serie</a>
        <a href="paper.html">Leer el paper</a>{pdf}
        <a href="mapa-conceptual.html">Ir al mapa</a>
      </div>"""

    vols = _volumes()
    monografias = _monografias()
    vol_items = "".join(
        f'<a class="deliverable" href="{stem}.html"><span class="deliverable-n">{n}</span><span>{title}</span></a>'
        for n, stem, title in vols
    )
    downloads = "".join(
        x
        for x in [
            f'<a class="deliverable deliverable-main" href="{lab_theme.asset_href("paper.pdf")}"><span>Paper (PDF)</span></a>' if nav_map.paper_pdf_available() else "",
            *(f'<a class="deliverable" href="{lab_theme.asset_href(f"volumenes/{stem}.pdf")}"><span>Volumen {n} (PDF)</span></a>' for n, stem, _ in vols if (ROOT / "artifacts/web/volumenes" / f"{stem}.pdf").exists()),
            *(f'<a class="deliverable" href="{lab_theme.asset_href(f"monografias/{name}")}"><span>{label} (PDF)</span></a>' for name, label in monografias),
        ]
    )

    return template_base.render_portada_page(
        title=f"{FM['title']} — portada",
        description=f"{FM['title']}. Paper, serie de volúmenes, monografías, laboratorios interactivos y verificación en Coq.",
        body_html=f"""
<main id="contenido" tabindex="-1">
<div class="wrap">
  <div class="welcome-banner" id="welcome-banner">
    <button class="close-welcome" id="close-welcome" aria-label="Cerrar bienvenida">Entendido</button>
    <h2>Bienvenido</h2>
    <p>Podés entrar por la serie (texto corto), por el paper (referencia completa), por un laboratorio o por las demostraciones.</p>
    <a href="serie.html" class="cta">Empezar por la serie &rarr;</a>
  </div>
  <p class="kicker">{FM["title"]}</p>
  <div class="masthead">
    <h1>Libertad <span class="tag">cuantificada</span></h1>
    <div class="plate">
      <p>¿Qué significa ser libre, en números?<br>Dos medidas:</p>
      <p><span class="accent-chip" style="background: var(--primary)"></span>¿puedo cambiar el mundo?</p>
      <p><span class="accent-chip" style="background: var(--secondary)"></span>¿puedo seguir siendo yo mientras lo intento?</p>
    </div>
  </div>
  {continue_banner}
  <div class="hero-actions">{doors}</div>

  <hr class="rule">
  <div class="deliverables">
    <section class="deliverable-block">
      <p class="index-title">La serie · {len(vols)} volúmenes</p>
      <p class="block-lead">Textos cortos, en orden. Cada uno se lee solo y remite al paper.</p>
      <div class="deliverable-list">{vol_items}</div>
      <p class="block-more"><a href="serie.html">Ver la serie completa →</a></p>
    </section>
    <section class="deliverable-block">
      <p class="index-title">Paper y monografías</p>
      <p class="block-lead">La referencia completa y los cortes autocontenidos por tema.</p>
      <div class="deliverable-list">
        <a class="deliverable deliverable-main" href="paper.html"><span>Paper completo</span></a>
        {''.join(f'<a class="deliverable" href="{lab_theme.asset_href(f"monografias/{name}")}"><span>{label}</span></a>' for name, label in monografias)}
        <a class="deliverable" href="mapa-conceptual.html"><span>Mapa conceptual</span></a>
        <a class="deliverable" href="tabla-periodica.html"><span>Tabla periódica</span></a>
      </div>
    </section>
  </div>

  <hr class="rule">
  <p class="index-title">Laboratorios y demostraciones · {len(template_base.nav_map.RAIL_STOPS)} paradas</p>
  <p class="block-lead">Cada laboratorio corre una idea del paper. La última parada abre las demostraciones en Coq.</p>
  <div class="index">
    {''.join(cards)}
  </div>

  <details class="downloads">
    <summary>Descargas (PDF)</summary>
    <div class="deliverable-list">{downloads or '<span class="muted">Los PDF se generan con <code>./analysis/build_all.sh</code>.</span>'}</div>
  </details>

  <footer class="site-footer">
    {_revision()}
    <span>¿Encontraste un error o una prueba que no cierra?</span>
    <a href="https://github.com/ciegovolador/libertad/issues">Reportarlo en los issues →</a>
  </footer>
</div>
</main>
""",
        head_css=r"""
  * { box-sizing: border-box; }
  body { margin:0; background:var(--bg); color:var(--ink);
    font-family:var(--font-body); line-height:1.5; }
  .wrap { max-width: 1120px; margin: 0 auto; padding: 3rem 2rem 6rem; }
  body[data-nav-slug="portada"] #site-nav .nav-track,
  body[data-nav-slug="portada"] #site-nav .arrow { display: none; }
  body[data-nav-slug="portada"] #site-nav { justify-content: space-between; }
  .kicker { font-family: var(--font-mono); font-size: .72rem; letter-spacing: .18em;
    text-transform: uppercase; color: var(--secondary); margin: 0 0 1rem; }
  .masthead { border-top: 3px solid var(--primary); padding-top: 1.6rem;
    display: flex; justify-content: space-between; align-items: flex-start; gap: 2rem; }
  .masthead h1 { font-family: var(--font-display); font-weight: 500;
    font-size: clamp(2.6rem, 6vw, 4rem); line-height: 1.02; margin: 0 0 1.2rem; max-width: 14ch; }
  .masthead h1 .tag { color: var(--primary); }
  .plate { flex: 0 0 300px; border-left: 1px solid var(--rule); padding-left: 1.4rem;
    font-size: .95rem; color: var(--muted); }
  .plate p { margin: 0 0 1rem; }
  .accent-chip { display: inline-block; width: 14px; height: 14px; border-radius: 50%;
    margin-right: .5rem; vertical-align: -2px; }
  .rule { border: 0; border-top: 1px solid var(--rule); margin: 2.6rem 0; }
  .index-title { font-family: var(--font-mono); font-size: .72rem; letter-spacing: .18em;
    text-transform: uppercase; color: var(--muted); margin: 0 0 1.6rem; }
  .index { display: grid; grid-template-columns: 1fr 1fr; gap: 0 3.5rem; }
  .card { display: grid; grid-template-columns: 3.5rem 1fr auto; grid-template-areas:
    "num title ref" ". eli5 eli5"; gap: .1rem .6rem; align-items: baseline;
    padding: .9rem 0; border-bottom: 1px solid var(--rule); text-decoration: none;
    color: var(--ink); }
  .card:hover { color: var(--tertiary); }
  .card:hover .card-num, .card:hover .card-ref { color: var(--tertiary); }
  .card:focus-visible { outline: 2px solid var(--accent); outline-offset: 2px; }
  .card-num { grid-area: num; font-family: var(--font-mono); font-size: .72rem;
    color: var(--primary); }
  .card h3 { grid-area: title; font-family: var(--font-display); font-weight: 500;
    font-size: 1.18rem; margin: 0; }
  .card-ref { grid-area: ref; font-size: .8rem; color: var(--muted); justify-self: end; }
  .card-ref .meta { color: var(--ochre-text); }
  .card .eli5 { grid-area: eli5; color: var(--muted); font-size: .85rem; margin: .2rem 0 0; }
  .card.visited .card-num::after { content: " · visto"; color: var(--ochre-text); font-weight: 400; }

  .hero-actions { display: flex; flex-wrap: wrap; align-items: baseline; gap: 1.4rem;
    margin-top: 1.8rem; }
  .block-lead { color: var(--muted); font-size: .95rem; margin: -.8rem 0 1rem; max-width: 52rem; }
  .deliverables { display: grid; grid-template-columns: 1fr 1fr; gap: 2.4rem; align-items: start; }
  .deliverable-block { min-width: 0; }
  .deliverable-list { display: flex; flex-direction: column; }
  .deliverable { display: flex; gap: .8rem; align-items: baseline; padding: .55rem 0;
    border-bottom: 1px solid var(--rule); color: var(--ink); text-decoration: none; font-size: .94rem; }
  .deliverable:hover { color: var(--tertiary); }
  .deliverable-main { font-family: var(--font-display); font-size: 1.06rem; font-weight: 500; }
  .deliverable-n { font-family: var(--font-mono); font-size: .72rem; color: var(--primary); min-width: 1.2rem; }
  .block-more { margin: .9rem 0 0; font-size: .9rem; }
  .block-more a { color: var(--secondary); text-decoration: none; border-bottom: 1px solid var(--rule); }
  .downloads { margin-top: 2.2rem; border-top: 1px solid var(--rule); padding-top: 1rem; }
  .downloads summary { cursor: pointer; font-family: var(--font-mono); font-size: .72rem;
    letter-spacing: .12em; text-transform: uppercase; color: var(--muted); }
  .downloads .deliverable-list { margin-top: .8rem; }
  .muted { color: var(--muted); font-size: .9rem; }
  .site-footer { margin-top: 4rem; padding-top: 1.2rem; border-top: 1px solid var(--rule);
    font-size: .88rem; color: var(--muted); display: flex; flex-wrap: wrap; gap: .6rem 1rem;
    align-items: baseline; }
  .site-footer a { color: var(--secondary); }
  .cta { display: inline-block; background: var(--primary); color: var(--primary-ink);
    text-decoration: none; font-family: var(--font-display); font-weight: 600; font-size: 1.05rem;
    padding: .8em 1.8em; border-radius: 2px; }
  .cta:hover { opacity: .9; }
  .secondary-links { display: flex; flex-wrap: wrap; gap: 1.2rem; font-size: .92rem; }
  .secondary-links a { color: var(--ink); border-bottom: 1px solid var(--rule); text-decoration: none;
    padding-bottom: .1em; }
  .secondary-links a:hover { border-color: var(--secondary); color: var(--secondary); }

  .continue-banner { display: flex; align-items: center; justify-content: center; gap: 1rem;
    padding: .75rem 1.25rem; background: var(--primary-soft); border: 1px solid var(--primary);
    border-radius: 2px; margin: 2rem 0; font-family: var(--font-display); font-size: .9rem; }
  .continue-banner #continue-text { color: var(--ink); }
  .continue-banner .cta { font-size: .9rem; padding: .45em 1em; }

  .welcome-banner { display: none; position: relative; margin-bottom: 1.5rem;
    padding: 1.25rem 1.5rem; background: var(--primary-soft); border: 1px solid var(--primary);
    border-radius: 2px; }
  .welcome-banner h2 { font-family: var(--font-mono); font-size: .72rem; letter-spacing: .18em;
    text-transform: uppercase; color: var(--secondary); margin: 0 0 .5rem; font-weight: 400; }
  .welcome-banner p { font-size: .9rem; color: var(--muted); margin: 0 0 .8rem; line-height: 1.5;
    max-width: 52ch; }
  .welcome-banner .close-welcome { position: absolute; top: .5rem; right: .6rem; background: none;
    border: none; font-size: 1.2rem; cursor: pointer; color: var(--muted); padding: .6rem .8rem; line-height: 1; min-height: 44px; min-width: 44px; display: inline-flex; align-items: center; justify-content: center; font-family: var(--font-body); }
  .welcome-banner .close-welcome:hover { color: var(--ink); }
  .welcome-banner .cta { font-size: .9rem; padding: .45em 1em; }

  @media (max-width: 720px) {
    .masthead { flex-direction: column; gap: 1rem; }
    .plate { flex: none; border-left: 0; padding-left: 0; }
    .index { grid-template-columns: 1fr; }
    .deliverables { grid-template-columns: 1fr; gap: 1.6rem; }
    .card { grid-template-columns: 2.6rem 1fr auto; }
  }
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