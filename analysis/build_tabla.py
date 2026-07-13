#!/usr/bin/env python3
"""Render artifacts/tabla-periodica.html from sources/tabla-periodica-extensiva.md.

Honest scope, read before touching this file: the previous artifacts/tabla-periodica.html
was hand-authored with a short annotation *per cell* (e.g. "regla 128 → vacío") plus a
footnote-style note. The markdown source only gives that level of detail as one prose
paragraph *per row* (covering all six columns together, under "Notas:") — there is no
per-cell structure to parse it into automatically. Rather than fake per-cell splits by
guessing where a sentence boundary maps to a column, this builder is honestly scoped to
what the source actually structures:
  - the compact per-block mark tables (fila x destino -> marks), parsed exactly
  - the per-row prose note, shown as an expandable <details> under each row
If you want the richer per-cell annotations back, the fix is upstream: restructure
sources/tabla-periodica-extensiva.md's notes into a per-cell format first, then extend
this parser — not hand-edit the HTML again (it would just drift from the source again).

Usage:
    python analysis/build_tabla.py            # writes artifacts/tabla-periodica.html
"""
import re
from pathlib import Path

import lab_theme
import nav_map

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "sources" / "tabla-periodica-extensiva.md"
OUT = ROOT / "artifacts" / "tabla-periodica.html"

COLS = ["vacío", "atractor-fijo", "ciclo", "c-marginal", "caos-acotado", "escape"]
MARK_CLASS = {"⊢": "proven", "~": "conj", "≈": "heur", "∅": "void", "—": "imp"}
MARK_LABEL = {
    "⊢": "demostrable", "~": "conjetura", "≈": "heurística / empírico",
    "∅": "vacío", "—": "imposible por construcción",
}

# Row ID -> lab slug for cross-linking proven (⊢) cells
ROW_LAB_LINK = {
    "F1": "ac-lab", "F2": "ac-lab", "F3": "meta-lab", "F4": "meta-lab",
    "F5": "continuacion-lab", "F6": "reglas-lab", "F7": "reglas-lab", "F8": "reglas-lab",
}


def esc(s: str) -> str:
    return (s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;"))


def parse_block(md: str, heading: str):
    m = re.search(rf"^## \d+\. {re.escape(heading)}.*?$", md, re.M)
    start = m.end()
    nxt = re.search(r"^## \d+\.", md[start:], re.M)
    body = md[start:start + nxt.start()] if nxt else md[start:]

    intro_m = re.search(r"^(.*?)(?=^\| fila)", body, re.M | re.S)
    intro = intro_m.group(1).strip() if intro_m else ""

    rows = []
    for line in body.splitlines():
        line = line.strip()
        if not line.startswith("| **F"):
            continue
        cells = [c.strip() for c in line.strip("|").split("|")]
        fm = re.match(r"\*\*(F\d+)\*\*\s*(.*)", cells[0])
        rows.append({"id": fm.group(1), "desc": fm.group(2), "marks": cells[1:]})

    notes = {}
    for nm in re.finditer(r"^- \*\*(F\d+)\*\*\s*(.*?)(?=^- \*\*F\d+\*\*|\Z)", body, re.M | re.S):
        notes[nm.group(1)] = re.sub(r"\s+", " ", nm.group(2)).strip()

    return intro, rows, notes


def marks_html(cell: str, row_id: str = "") -> str:
    marks = cell.split()
    if not marks:
        return ""
    lab = ROW_LAB_LINK.get(row_id)
    out = []
    for m in marks:
        cls = MARK_CLASS.get(m, "void")
        title = esc(MARK_LABEL.get(m, m))
        if m == "⊢" and lab:
            out.append(
                f'<a href="{lab}.html" class="b b-{cls}" title="{title} → probalo en el lab">{m}</a>'
            )
        else:
            out.append(
                f'<span class="b b-{cls}" title="{title}">{m}</span>'
            )
    return "".join(out)


def table_html(title: str, tag: str, intro: str, rows: list, notes: dict) -> str:
    thead = "".join(f"<th>{c}</th>" for c in COLS)
    body_rows = []
    for r in rows:
        cells = "".join(f'<td class="cell">{marks_html(m, r["id"])}</td>' for m in r["marks"])
        note = notes.get(r["id"], "")
        note_html = (
            f'<details><summary>nota</summary><p>{esc(note)}</p></details>' if note else ""
        )
        body_rows.append(
            f'<tr><th>{r["id"]} · {esc(r["desc"])}{note_html}</th>{cells}</tr>'
        )
    return (
        f'<h2>{title} <span class="tag">{tag}</span></h2>'
        f'<p class="sub">{esc(intro)}</p>'
        f'<div class="scroll"><table><thead><tr><th class="corner"></th>{thead}</tr></thead>'
        f'<tbody>{"".join(body_rows)}</tbody></table></div>'
    )


def main() -> int:
    md = SRC.read_text(encoding="utf-8")
    introA, rowsA, notesA = parse_block(md, "Bloque A")
    introB, rowsB, notesB = parse_block(md, "Bloque B")

    html = TEMPLATE.format(
        font_links=lab_theme.FONT_LINKS,
        theme=lab_theme.CSS_THEME,
        nav_css=lab_theme.NAV_CSS,
        nav_head_js=lab_theme.NAV_HEAD_JS,
        nav_html=lab_theme.NAV_HTML("tabla-periodica"),
        nav_js_tail=lab_theme.NAV_JS_TAIL,
        blockA=table_html("Bloque A — reglas discretas (autómatas)",
                           "escape = — en todo el bloque", introA, rowsA, notesA),
        blockB=table_html("Bloque B — reglas continuas (mapas suaves / atención)",
                           "escape sí aplica", introB, rowsB, notesB),
    )
    OUT.write_text(html, encoding="utf-8")
    print(f"wrote {OUT}  ({len(rowsA)} filas bloque A, {len(rowsB)} filas bloque B)")
    return 0


TEMPLATE = """<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
{nav_head_js}
<title>Tabla periódica de sistemas acoplados por reglas</title>
{font_links}
<style>
/*THEME*/
/*NAV_CSS*/
  :root {{
    --bg:#fbfbf9; --ink:#141414; --muted:#6b6a66; --line:#e4e3dc; --surface:#ffffff;
    --accent:#8a3b2f; --accent-soft:#f4e6e1;
    --ochre:#c9962e; --ochre-soft:#f7ecd4;
    --wichi:#2f5d8a; --wichi-soft:#e2eaf2;
    --proven-bg:#e6f4ea; --proven-bd:#2e7d32; --proven-tx:#1b5e20;
    --heur-bg:#eceff3; --heur-bd:#5b6b7c; --heur-tx:#3d4a57;
    --conj-bg:#fdf3d7; --conj-bd:#c99a12; --conj-tx:#8a6a00;
    --void-bg:#f7ecec; --void-bd:#c26b6b; --void-tx:#9c3535;
    --imp-bg:#efeeea; --imp-bd:#b9b6ad; --imp-tx:#8a877e;
    --font-display: 'Fraunces', Georgia, serif;
    --font-body: 'DM Sans', -apple-system, sans-serif;
  }}
  @media (prefers-color-scheme: dark) {{
    :root:not([data-theme="light"]) {{
      --bg:#151513; --ink:#f2f1ec; --muted:#a3a199; --line:#333229; --surface:#1e1e1b;
      --accent:#e0a08a; --accent-soft:#3a2620;
      --ochre:#e0bb6a; --ochre-soft:#3a3016;
      --wichi:#8ab0d8; --wichi-soft:#1c2c3a;
      --proven-bg:#17301d; --proven-bd:#4caf72; --proven-tx:#93d6a6;
      --heur-bg:#20262d; --heur-bd:#7c8da0; --heur-tx:#a9b6c4;
      --conj-bg:#332a12; --conj-bd:#d8b23c; --conj-tx:#eccf7a;
      --void-bg:#2b1a1a; --void-bd:#b96a6a; --void-tx:#e79b9b;
      --imp-bg:#242320; --imp-bd:#55524a; --imp-tx:#8f8c83;
    }}
  }}
  :root[data-theme="dark"] {{
    --bg:#151513; --ink:#f2f1ec; --muted:#a3a199; --line:#333229; --surface:#1e1e1b;
    --accent:#e0a08a; --accent-soft:#3a2620;
    --ochre:#e0bb6a; --ochre-soft:#3a3016;
    --wichi:#8ab0d8; --wichi-soft:#1c2c3a;
    --proven-bg:#17301d; --proven-bd:#4caf72; --proven-tx:#93d6a6;
    --heur-bg:#20262d; --heur-bd:#7c8da0; --heur-tx:#a9b6c4;
    --conj-bg:#332a12; --conj-bd:#d8b23c; --conj-tx:#eccf7a;
    --void-bg:#2b1a1a; --void-bd:#b96a6a; --void-tx:#e79b9b;
    --imp-bg:#242320; --imp-bd:#55524a; --imp-tx:#8f8c83;
  }}
  * {{ box-sizing: border-box; }}
  body {{ margin:0; background:var(--bg); color:var(--ink);
    font-family:var(--font-body);
    line-height:1.5; padding:2rem 1.25rem 4rem; }}
  .wrap {{ max-width: 1100px; margin: 0 auto; }}
  h1 {{ font-family:var(--font-display); font-size: 1.6rem; margin: 0 0 .3em; }}
  h2 {{ font-family:var(--font-display); font-size: 1.15rem; margin: 2em 0 .2em; }}
  .tag {{ font-size: .7rem; font-weight: 400; color: var(--muted); border: 1px solid var(--line);
          border-radius: 999px; padding: .15em .7em; margin-left: .5em; }}
  .sub {{ color: var(--muted); font-size: .92rem; max-width: 70ch; }}
  .eli5 {{ font-family: var(--font-display); font-style: italic; font-size: 1.05rem;
    color: var(--ink); background: var(--accent-soft); border-radius: 8px;
    padding: .8em 1em; margin: 0 0 1rem; max-width: 70ch; }}
  .legend {{ display: flex; gap: 1.2rem; flex-wrap: wrap; font-size: .85rem; margin: 1rem 0; }}
  .legend span {{ display: inline-flex; align-items: center; gap: .4em; }}
  .chip {{ width: 1em; height: 1em; border-radius: 4px; display: inline-block; }}
  .c-proven {{ background: var(--proven-bg); border: 1.5px solid var(--proven-bd); }}
  .c-conj {{ background: var(--conj-bg); border: 1.5px solid var(--conj-bd); }}
  .c-heur {{ background: var(--heur-bg); border: 1.5px solid var(--heur-bd); }}
  .c-void {{ background: var(--void-bg); border: 1.5px solid var(--void-bd); }}
  .c-imp {{ background: var(--imp-bg); border: 1.5px solid var(--imp-bd); }}
  .scroll {{ overflow-x: auto; }}
  table {{ border-collapse: collapse; width: 100%; margin: .8em 0 1.5em; font-size: .88rem; }}
  th, td {{ border: 1px solid var(--line); padding: .5em .6em; text-align: left; vertical-align: top; }}
  thead th {{ background: var(--surface); font-weight: 600; font-size: .82rem; }}
  th.corner {{ background: transparent; border: none; }}
  tbody th {{ font-weight: 600; white-space: nowrap; background: var(--surface); }}
  td.cell {{ text-align: center; white-space: nowrap; }}
  .b {{ display: inline-block; width: 1.5em; height: 1.5em; line-height: 1.5em; border-radius: 5px;
        margin: 0 .1em; font-weight: 700; cursor: help; }}
  .b-proven {{ background: var(--proven-bg); color: var(--proven-tx); border: 1px solid var(--proven-bd); }}
  .b-conj {{ background: var(--conj-bg); color: var(--conj-tx); border: 1px solid var(--conj-bd); }}
  .b-heur {{ background: var(--heur-bg); color: var(--heur-tx); border: 1px solid var(--heur-bd); }}
  .b-void {{ background: var(--void-bg); color: var(--void-tx); border: 1px solid var(--void-bd); }}
  .b-imp {{ background: var(--imp-bg); color: var(--imp-tx); border: 1px solid var(--imp-bd); }}
  details {{ margin-top: .3em; font-weight: 400; }}
  details summary {{ cursor: pointer; color: var(--muted); font-size: .78rem; }}
  details p {{ font-size: .82rem; color: var(--ink); font-weight: 400; white-space: normal;
               max-width: 42ch; margin: .4em 0 0; }}
  #theme-toggle {{ position: fixed; top: 1rem; right: 1rem; border-radius: 8px; border: 1px solid var(--line);
                    background: var(--surface); color: var(--ink); cursor: pointer; padding: .4em .6em; }}
</style>
</head>
<body data-nav-slug="tabla-periodica">
<!--NAV-->
<div class="wrap">
  <h1>Tabla periódica de sistemas acoplados por reglas</h1>
  <p class="eli5">Una tabla como la de los elementos químicos, pero para "reglas que interactúan": cada celda dice si sabemos qué pasa cuando dos reglas corren juntas — o si es un misterio.</p>
  <p class="sub">Mapa epistémico, por <b>bloques</b>. Columnas = seis <b>destinos
  cualitativos</b> (qué atractor; si la trayectoria queda acotada). Filas = estructura de
  la regla (discreta/continua × estática/adaptativa × homogénea/heterogénea). Cada celda
  afirma <i>existe un ejemplar de esta combinación, con este estatus epistémico</i> — una
  marca por afirmación, varias marcas = varias afirmaciones. El detalle completo de cada
  fila está en la nota expandible bajo su nombre.</p>
  <div class="legend">
    <span><i class="chip c-proven"></i> ⊢ demostrable</span>
    <span><i class="chip c-conj"></i> ~ conjetura</span>
    <span><i class="chip c-heur"></i> ≈ heurística / empírico</span>
    <span><i class="chip c-void"></i> ∅ vacío</span>
    <span><i class="chip c-imp"></i> — imposible por construcción</span>
  </div>
  {blockA}
  {blockB}
</div>
<!--NAV_JS_TAIL-->
</body>
</html>
"""


def render() -> str:
    md = SRC.read_text(encoding="utf-8")
    introA, rowsA, notesA = parse_block(md, "Bloque A")
    introB, rowsB, notesB = parse_block(md, "Bloque B")

    html = TEMPLATE.format(
        font_links=lab_theme.FONT_LINKS,
        theme=lab_theme.CSS_THEME,
        nav_css=lab_theme.NAV_CSS,
        nav_head_js=lab_theme.NAV_HEAD_JS,
        nav_html=lab_theme.NAV_HTML("tabla-periodica"),
        nav_js_tail=lab_theme.NAV_JS_TAIL,
        blockA=table_html("Bloque A — reglas discretas (autómatas)",
                           "escape = — en todo el bloque", introA, rowsA, notesA),
        blockB=table_html("Bloque B — reglas continuas (mapas suaves / atención)",
                           "escape sí aplica", introB, rowsB, notesB),
    )
    return html


if __name__ == "__main__":
    raise SystemExit(main())
