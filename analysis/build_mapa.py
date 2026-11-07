#!/usr/bin/env python3
"""Regenerate artifacts/mapa-conceptual.html's data from MAPA_CONCEPTUAL.md.

MAPA_CONCEPTUAL.md is the declared source of truth (see its own header). The
interactive graph (force-directed canvas, drag, tooltips, filters — all hand
-written vanilla JS/CSS, ~455 lines, no external libs) is the *engine*, kept
verbatim in `analysis/mapa_engine.js` (a self-contained IIFE). This script
parses the two families of pipe-tables in the markdown ("## Objetos (nodos)" /
"## Relaciones (aristas)", one sub-table per cluster), rebuilds the
`nodes`/`edges` JS arrays, and substitutes them into the engine's data
placeholders (`var nodes = [];` / `var edges = [];`), then wraps everything in
the template shell.

The engine lives in its own file so it is a tracked source (it can never be
silently lost by a page rebuild). Incident 2026-09-07: an earlier version of
this builder regenerated the whole body from a `BODY` constant that had no
engine, so any good run produced a dead 100x90 canvas — the interactive graph
vanished and no test noticed. `analysis/mapa_engine.js` + the guard in
`tests/test_lab_html.py` close that hole.

Usage:
    python analysis/build_mapa.py
"""

import json
import re
import sys
from pathlib import Path

import paper_refs
import template_base

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "MAPA_CONCEPTUAL.md"
OUT = ROOT / "artifacts" / "web" / "mapa-conceptual.html"
ENGINE = ROOT / "analysis" / "mapa_engine.js"
ENGINE_CSS = ROOT / "analysis" / "mapa_engine.css"
TITLE = paper_refs.front_matter()["title"]

# Cluster display name (as it appears in "### Name") -> short id used by the
# graph's CLUSTERS array (see the <script> in mapa-conceptual.html).
CLUSTER_MAP = [
    ("Núcleo", "nucleo"),
    ("Etapa 4", "etapa4"),
    ("Clifford", "clifford"),
    ("Discreto", "discreto"),
    ("Información", "info"),
    ("Frontera abierta", "frontera"),
    ("Meta", "meta"),
]

MARK_TO_STATUS = {
    "✓": "proven",
    "~": "conjecture",
    "≈": "heuristic",
    "∅": "open",
    "—": "refuted",
    "★": "core",
}


def cluster_id(display_name: str) -> str:
    for prefix, cid in CLUSTER_MAP:
        if display_name.startswith(prefix):
            return cid
    raise ValueError(f"unmapped cluster: {display_name!r}")


def split_row(line: str) -> list[str]:
    """Split a markdown table row on unescaped '|', stripping cells."""
    line = line.strip()
    if line.startswith("|"):
        line = line[1:]
    if line.endswith("|"):
        line = line[:-1]
    # backtick-quoted cells can contain '|' only inside code spans, which this
    # doc doesn't do across our columns — plain split is safe here.
    return [c.strip() for c in line.split("|")]


def clean_cell(text: str) -> str:
    """Strip one layer of backtick/markdown emphasis the graph doesn't need
    (labels are already short); keep backslash-escapes as-is."""
    return text.strip()


def parse_sections(md_text: str, section_title_prefix: str):
    """Yield (cluster_display_name, [row, ...]) for each '### X' table under
    the given '## <section_title_prefix>...' heading, up to the next '## '."""
    m = re.search(rf"^## {re.escape(section_title_prefix)}.*?$", md_text, re.M)
    if not m:
        raise ValueError(f"section not found: {section_title_prefix}")
    rest = md_text[m.end() :]
    nxt = re.search(r"^## ", rest, re.M)
    body = rest[: nxt.start()] if nxt else rest

    for cm in re.finditer(r"^### (.+)$", body, re.M):
        cluster = cm.group(1).strip()
        start = cm.end()
        nxt_cluster = re.search(r"^### ", body[start:], re.M)
        block = body[start : start + nxt_cluster.start()] if nxt_cluster else body[start:]
        rows = [
            split_row(line)
            for line in block.splitlines()
            if line.strip().startswith("|") and not re.match(r"^\|[-\s|]+\|$", line.strip())
        ]
        if rows and rows[0][0].lower() in ("id", "relación"):
            rows = rows[1:]  # drop header row
        yield cluster, rows


def parse_nodes(md_text: str):
    nodes = []
    for cluster_name, rows in parse_sections(md_text, "Objetos (nodos)"):
        cid = cluster_id(cluster_name)
        for row in rows:
            if len(row) < 5:
                continue
            nid, label, mark, note, ref = row[:5]
            nid = clean_cell(nid).strip("`")
            label = clean_cell(label).strip("`")
            status = MARK_TO_STATUS.get(mark.strip(), "open")
            nodes.append(
                {
                    "id": nid,
                    "label": label,
                    "cluster": cid,
                    "status": status,
                    "note": clean_cell(note),
                    "ref": clean_cell(ref),
                }
            )
    return nodes


def parse_edges(md_text: str):
    edges = []
    for _cluster_name, rows in parse_sections(md_text, "Relaciones (aristas)"):
        for row in rows:
            if len(row) < 3:
                continue
            rel, mark, note = row[:3]
            rm = re.match(r"`?(.+?)\s*→\s*(.+?)`?$", clean_cell(rel))
            if not rm:
                continue
            src, dst = rm.group(1).strip("`").strip(), rm.group(2).strip("`").strip()
            status = MARK_TO_STATUS.get(mark.strip(), "open")
            edges.append([src, dst, status, clean_cell(note)])
    return edges


def substitute_array(html: str, var_name: str, data) -> str:
    # Match the entire array including nested structures
    # Use a more sophisticated pattern that can handle nested brackets
    pattern = re.compile(rf"(?:  var {var_name} = |var {var_name} = |    var {var_name} = )(\[.*?\n\s*\]\s*;)", re.DOTALL)
    match = pattern.search(html)
    if not match:
        raise ValueError(f"could not locate `var {var_name} = [...]` block in template")
    replacement = f"  var {var_name} = " + json.dumps(data, ensure_ascii=False, indent=4) + ";"
    # re-indent json.dumps' 4-space output to match the file's 2-space nodes/edges style
    replacement = "\n".join(("  " + ln if ln.strip() else ln) for ln in replacement.splitlines())
    # Replace just the array part (group 1)
    return html[:match.start(1)] + replacement + html[match.end(1):]


def _body_html(nnodes: int, nedges: int) -> str:
    return f"""<div class="wrap">
  <header class="masthead">
    <span class="eyebrow">mapa conceptual</span>
    <h1>Mapa conceptual — {TITLE}</h1>
    <p class="eli5" style="font-family: var(--font-display); font-style: italic; font-size: 1.05rem; color: var(--ink); background: var(--accent-soft); border-radius: 8px; padding: .8em 1em; margin: 0 0 1rem; max-width: 70ch;">Imaginá un mapa donde cada punto es una idea clave del paper y cada línea dice cómo se relacionan. Arrastrá, hacé click, explorá: así se ve la libertad matemática hecha visible.</p>
    <p class="dek">{nnodes} objetos del proyecto y {nedges} relaciones entre ellos, en el vocabulario epistémico de las tablas del [[ref:e8c0507c-68e5-4c6c-91e6-506667d0cc5c]] del paper: <code>✓</code> demostrado, <code>~</code> conjetura, <code>≈</code> heurística/analogía, <code>∅</code> abierto, <code>—</code> revisado y refutado. Es el eje de qué está demostrado; la verificación en Coq (⊢, ◐, ∅) es otro eje y está en el [[ref:e6c74be4-df72-4f92-848f-f2a48ded379f]], así que un resultado puede ser ✓ acá y ◐ allá. Arrastrá los nodos, pasá el mouse por una arista para ver el enunciado exacto, hacé click en un nodo para aislar su vecindario.</p>
  </header>

  <div class="stage">
    <div class="canvas-shell">
      <canvas id="graph" aria-label="Grafo de conceptos del proyecto libertad"></canvas>
      <div class="canvas-toolbar">
        <button class="tbtn" id="btn-reset" type="button">Reiniciar vista</button>
      </div>
      <div class="tooltip" id="tooltip" role="status" aria-live="polite"></div>
      <div class="hint" id="hint">click en un nodo para enfocar · click en el fondo para soltar</div>
    </div>

    <aside class="panel">
      <div>
        <h2>Estado epistémico</h2>
        <div id="legend-status"></div>
      </div>
      <div class="divider"></div>
      <div>
        <h2>Racimos</h2>
        <div class="tabs" id="tabs-cluster"></div>
      </div>
      <div class="divider"></div>
      <div>
        <h2 id="detail-heading">Selección</h2>
        <div class="detail" id="detail"><span class="empty">Ningún nodo seleccionado — tocá cualquier punto del mapa.</span></div>
      </div>
    </aside>
  </div>

  <footer>
    <span>Fuente de verdad: <code class="src">MAPA_CONCEPTUAL.md</code> (tabla en texto plano) — esta vista es una regeneración manual de esa tabla, no al revés. Cada arista cita la proposición/observación que la sostiene (o que la refuta).</span>
    <span class="src">libertad · 2026-07-09</span>
  </footer>
  <!--MAPA_SCRIPT-->
</div>"""


def main() -> int:
    if not OUT.exists():
        print(
            f"info: {OUT} does not exist — creating from minimal built-in template.",
            file=sys.stderr,
        )
        OUT.parent.mkdir(parents=True, exist_ok=True)
        OUT.write_text(MINIMAL_TEMPLATE, encoding="utf-8")

    md_text = SRC.read_text(encoding="utf-8")

    nodes = parse_nodes(md_text)
    edges = parse_edges(md_text)

    # Add lab cross-links to nodes that have a corresponding lab
    lab_for_node = {
        "P": "campo-lab",
        "E": "campo-lab",
        "b": "campo-lab",
        "γ": "meta-lab",
        "𝓛": "meta-lab",
        "λ'": "continuacion-lab",
        "Λ": "continuacion-lab",
        "filo": "meta-lab",
        "no-int": "meta-lab",
        "J": "reglas-lab",
        "Teo1": "reglas-lab",
        "RR": "reglas-lab",
        "lq": "reglas-lab",
        "Hecho5": "reglas-lab",
        "retro": "reglas-lab",
        "det-m2": "reglas-lab",
        "arbol": "reglas-lab",
        "pb": "reglas-lab",
        "noid-A": "reglas-lab",
        "sondeo-reglas": "reglas-lab",
        "escalas": "reglas-lab",
        "val-mv": "ac-blando-lab",
        "B_A": "ac-blando-lab",
        "κ": "ac-blando-lab",
        "conflicto": "ac-blando-lab",
        "lagrange": "ac-blando-lab",
        "ortonorm": "ac-blando-lab",
        "lecturas-lq": "ac-blando-lab",
        "grado2-Hw": "ac-blando-lab",
        "muestreo": "ac-blando-lab",
        "dim-gral": "reglas-lab",
        "Wolfram": "ac-lab",
        "ac-atencion": "ac-blando-lab",
        "tab-per": "tabla-periodica",
        "bisim": "ac-blando-lab",
        "noid": "meta-lab",
        "Leven": "ac-lab",
        "still": "ac-lab",
        "H(w)": "campo-lab",
        "empow": "meta-lab",
        "combi": "tabla-periodica",
    }
    for node in nodes:
        lab = lab_for_node.get(node["id"])
        if lab:
            node["lab_link"] = lab

    node_ids = {n["id"] for n in nodes}
    dangling = [(s, d) for s, d, _, _ in edges if s not in node_ids or d not in node_ids]
    if dangling:
        # An edge to a missing node draws nothing and says nothing: renaming a node id
        # (e.g. `λ'` -> `cont`) without its edges used to ship a silently thinner map.
        raise SystemExit(f"{len(dangling)} edge(s) reference an id not in nodes: {dangling[:5]}")

    # Build body_content idempotently from the engine + data (not from the
    # existing file) to avoid double-wrapping on repeated builds. Previous
    # file content is ignored except for nodes/edges which are regenerated
    # from MAPA_CONCEPTUAL.md.
    #
    # The interactive engine lives in analysis/mapa_engine.js (a tracked source,
    # see module docstring). It is a single IIFE that declares `nodes`/`edges`
    # in its own scope, so the regenerated data must be substituted into its
    # placeholders — the engine cannot read a separately-injected global.
    #
    # NOTE: the replacement goes through a lambda (not a plain string) so that
    # backslashes inside notes stay literal. re.sub() processes backslash
    # escapes IN the replacement string: a note containing `\|λ\|` renders as
    # `\"` in the JSON, and the plain-string replacement collapses the escaped
    # backslash into a quote — producing invalid JSON that kills the whole
    # script (silent: no console error, no drawing). A function replacement
    # bypasses that escape processing.
    engine = ENGINE.read_text(encoding="utf-8")
    # Substitute regenerated data into the engine's empty arrays.
    nodes_json = json.dumps(nodes, ensure_ascii=False, indent=4)
    edges_json = json.dumps(edges, ensure_ascii=False, indent=4)
    engine_js = re.sub(
        r"var nodes = \[\n  \];",
        lambda _m: f"var nodes = {nodes_json}",
        engine,
        count=1,
    )
    engine_js = re.sub(
        r"var edges = \[\n  \];",
        lambda _m: f"var edges = {edges_json}",
        engine_js,
        count=1,
    )
    script = "<script>\n" + engine_js + "\n</script>"

    body_content = _body_html(len(nodes), len(edges)).replace("<!--MAPA_SCRIPT-->", script)

    # Use template_base for the outer shell (theme, nav, fonts). Mapa-specific
    # layout (canvas-shell, panel, toolbar, tooltip, legend) lives in
    # analysis/mapa_engine.css so it too is a tracked source.
    html = template_base.render_reference_page(
        title=f"Mapa conceptual — {TITLE}",
        description="Mapa conceptual interactivo de Libertad cuantificada: cómo se conectan los conceptos del paper.",
        body_html=body_content,
        slug="mapa-conceptual",
        head_css=ENGINE_CSS.read_text(encoding="utf-8"),
    )

    OUT.write_text(html, encoding="utf-8")
    print(
        f"wrote {OUT}  ({len(nodes)} nodos, {len(edges)} aristas, "
        f"{len(dangling)} aristas colgantes)"
    )
    return 0


MINIMAL_TEMPLATE = """<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Mapa conceptual</title>
<!--FONT_LINKS-->
<!--NAV_HEAD_JS-->
<style>
#canvas { display: block; width: 100%; height: 90vh; touch-action: none; }
</style>
</head>
<body>
<!--NAV-->
<p class="eli5">Un grafo que muestra cómo se relacionan los conceptos del marco: nodos = ideas (libertad, γ, λ, atención, autómata celular...), aristas = proposiciones del paper que las conectan (✓ = demostrado, ~ = conjetura). Arrastra para explorar; clic en un nodo muestra su nota y referencias.</p>
<canvas id="canvas" role="img" aria-label="Mapa conceptual interactivo: 52 conceptos y sus proposiciones conectadas por flechas"></canvas>
<script>
  var nodes = [
  ];
  var edges = [
  ];
  // engine (analysis/mapa_engine.js) is injected by main(); this is only the
  // fallback shell used when the output file does not exist yet.
</script>
<!--NAV_JS_TAIL-->
</body>
</html>
"""


if __name__ == "__main__":
    raise SystemExit(main())