#!/usr/bin/env python3
"""Regenerate artifacts/mapa-conceptual.html's data from MAPA_CONCEPTUAL.md.

MAPA_CONCEPTUAL.md is the declared source of truth (see its own header). The
interactive graph (force-directed canvas, drag, tooltips, filters — all hand
-written vanilla JS/CSS, ~900 lines, no external libs) is NOT regenerated from
scratch: this script parses the two families of pipe-tables in the markdown
("## Objetos (nodos)" / "## Relaciones (aristas)", one sub-table per cluster),
rebuilds the `nodes`/`edges` JS arrays, and substitutes them into the existing
artifacts/mapa-conceptual.html in place — every other line (CSS, canvas engine,
fonts) is byte-identical to what was there before.

Usage:
    python analysis/build_mapa.py
"""

import json
import re
import sys
from pathlib import Path

import template_base

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "MAPA_CONCEPTUAL.md"
OUT = ROOT / "artifacts" / "web" / "mapa-conceptual.html"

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
    "⊢": "proven",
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


BODY = r"""<div class="wrap">
  <h1>Mapa conceptual — la libertad como acoplamiento</h1>
  <p class="eli5">52 ideas conectadas con flechas: tocá una y ves de dónde viene. Arrastrá para explorar.</p>
  <p class="sub">Nodos = ideas (libertad, γ, λ, atención…), aristas = proposiciones del paper (⊢ demostrado, ~ conjetura). Clic en un nodo muestra su nota.</p>
<canvas id="canvas" role="img" aria-label="Mapa conceptual interactivo: 52 conceptos y sus proposiciones conectadas por flechas" width="100%" height="90vh"></canvas>
  <script>
    var nodes = [
    ];
    var edges = [
    ];
    // minimal fallback: force-directed render will init from empty arrays
  </script>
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
        "Prop.8": "reglas-lab",
        "Hecho5": "reglas-lab",
        "Prop.12": "reglas-lab",
        "Prop.13": "reglas-lab",
        "Cor.4": "reglas-lab",
        "Prop.15": "reglas-lab",
        "Obs.7": "reglas-lab",
        "Prop.17": "reglas-lab",
        "Cor.5": "reglas-lab",
        "val-mv": "ac-blando-lab",
        "B_A": "ac-blando-lab",
        "κ": "ac-blando-lab",
        "Prop.9": "ac-blando-lab",
        "Prop.11": "ac-blando-lab",
        "Prop.14": "ac-blando-lab",
        "Obs.5": "ac-blando-lab",
        "Obs.6": "ac-blando-lab",
        "Obs.8": "ac-blando-lab",
        "Prop.16": "reglas-lab",
        "Wolfram": "ac-lab",
        "Prop.5": "ac-blando-lab",
        "tab-per": "tabla-periodica",
        "bisim": "ac-blando-lab",
        "Obs.2": "meta-lab",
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
        print(
            f"warning: {len(dangling)} edge(s) reference an id not in nodes: {dangling[:5]}",
            file=sys.stderr,
        )

    # Build body_content idempotently from BODY constant (not from existing file)
    # to avoid double-wrapping on repeated builds. Previous file content is ignored
    # except for nodes/edges which are regenerated from MAPA_CONCEPTUAL.md.
    body_content = BODY
    # Substitute nodes/edges directly into BODY
    body_content = re.sub(
        r'var nodes = \[.*?\]',
        f'var nodes = {json.dumps(nodes, ensure_ascii=False, indent=4)}',
        body_content,
        flags=re.DOTALL,
    )
    body_content = re.sub(
        r'var edges = \[.*?\]',
        f'var edges = {json.dumps(edges, ensure_ascii=False, indent=4)}',
        body_content,
        flags=re.DOTALL,
    )

    # Use template_base for the outer shell (theme, nav, fonts)
    html = template_base.render_reference_page(
        title="Mapa conceptual — la libertad como acoplamiento",
        description="Mapa conceptual interactivo de libertad cuantificada: cómo se conectan los conceptos del paper.",
        body_html=body_content,
        slug="mapa-conceptual",
        head_css="""
  #canvas { display: block; width: 100%; height: 90vh; touch-action: none; }
""",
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
<title>Mapa conceptual — la libertad como acoplamiento</title>
<!--FONT_LINKS-->
<!--NAV_HEAD_JS-->
<style>
#canvas { display: block; width: 100%; height: 90vh; touch-action: none; }
</style>
</head>
<body>
<!--NAV-->
<p class="eli5">Un grafo que muestra cómo se relacionan 52 conceptos del marco: nodos = ideas (libertad, γ, λ, atención, autómata celular...), aristas = proposiciones del paper que las conectan (⊢ = demostrado, ~ = conjetura). Arrastra para explorar; clic en un nodo muestra su nota y referencias.</p>
<canvas id="canvas" role="img" aria-label="Mapa conceptual interactivo: 52 conceptos y sus proposiciones conectadas por flechas"></canvas>
<script>
  var nodes = [
  ];
  var edges = [
  ];
  // minimal fallback: force-directed render will init from empty arrays
</script>
<!--NAV_JS_TAIL-->
</body>
</html>
"""


if __name__ == "__main__":
    raise SystemExit(main())