#!/usr/bin/env python3
"""Build artifacts/web/404.html — the themed error page for the dev server.

serve_web.sh serves through analysis/server_handler.py, which returns this
file (with a real 404 status) for any missing path. Generated through the
same template/nav/theme as every other page so the served tree stays
regenerable. Rebuilt whenever the orchestrator runs (Phase 1).
"""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

import template_base  # noqa: E402

OUT = ROOT / "artifacts" / "web" / "404.html"

BODY = """
<main id="contenido" tabindex="-1">
<div class="wrap" style="max-width:60rem;margin:4rem auto;padding:0 1.25rem">
  <p class="kicker">error 404</p>
  <h1>Esa página no existe</h1>
  <p>El enlace que seguiste apunta a una dirección que no está (o no se construyó todavía).</p>
  <p>¿Era otra la que buscabas?</p>
  <p>
    <a class="cta" href="index.html">Volver a la portada →</a>
  </p>
  <ul>
    <li><a href="campo-lab.html">Empezar la ruta desde el primer laboratorio</a></li>
    <li><a href="paper.html">Leer el paper</a></li>
    <li><a href="mapa-conceptual.html">Ir al mapa conceptual</a></li>
  </ul>
  <p class="muted" style="color:var(--muted);font-size:.9em">
    Si creés que esto es un error nuestro, contános qué dirección buscabas en
    <a href="https://github.com/ciegovolador/libertad/issues">los issues del proyecto</a>.
  </p>
</div>
</main>
"""


def main() -> int:
    html = template_base.render_page(
        title="Página no encontrada — libertad cuantificada",
        description="La página buscada no existe en libertad cuantificada.",
        body_html=BODY,
        current_slug="portada",
    )
    OUT.write_text(html, encoding="utf-8")
    print(f"wrote {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
