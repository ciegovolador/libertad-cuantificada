#!/usr/bin/env python3
"""Build artifacts/web/coq/ — an interactive, in-browser Coq environment.

Embeds jsCoq (the real Coq kernel compiled to WASM, same engine `coq/check.sh`
already uses headlessly) so a reader can step through this project's actual
proofs live, in the browser — evaluate one line at a time, see the goal state
change, edit and re-check. Each of the 8 self-contained theories (the two that
`Require Import Libertad.*` — BivectorLagrange, PeriodicTable — need the
cross-file module path wired in and are left for a follow-up) gets its own
static page with its real source pre-loaded in the editor.

Hard constraint, not a bug: jsCoq needs ES modules + a Web Worker, both of
which browsers refuse to load from a bare `file://` page (no valid origin).
This only works served over http(s) — `python3 -m http.server` from
`artifacts/web/` is enough locally. Every generated page says so up front.

What this script does:
  1. `npm install` in `wasm/` if jsCoq isn't there yet (~230 packages, one time).
  2. Copies the runtime pieces actually needed (WASM worker, loader, editor
     CSS/JS, and only the four Coq packages `check.sh` loads — init, coq-base,
     coq-arith, coq-reals, coq-collections; skips jsCoq's own examples/docs)
     into artifacts/web/coq/vendor/jscoq/ — self-contained, like everything
     else in artifacts/.
  3. Writes one HTML page per standalone theory, textarea pre-filled with the
     real file content, plus an index linking all of them.
  4. Uses shared DESIGN.md theme + nav rail for consistency with labs.

Usage:
    python analysis/build_coq_web.py
"""
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WASM_DIR = ROOT / "wasm"
JSCOQ_SRC = WASM_DIR / "node_modules" / "jscoq"
THEORIES_DIR = ROOT / "coq" / "theories"
OUT_DIR = ROOT / "artifacts" / "web" / "coq"
VENDOR_DIR = OUT_DIR / "vendor" / "jscoq"

# Standalone theories only (no `Require Import Libertad.*` — see module docstring).
STANDALONE = [
    "FieldTheory.v", "Pursuit.v", "Continuation.v", "Stage4.v",
    "Bisimulation.v", "Classification.v", "SVDJacobianLyapunov.v", "ThreeReadingTable.v",
]
FEATURED = "Stage4.v"  # richest self-contained proof (Prop. 8, LQ closed form)

PKGS = ["init", "coq-base", "coq-arith", "coq-reals", "coq-collections"]


def ensure_jscoq() -> None:
    if JSCOQ_SRC.exists():
        return
    print("==> Installing jsCoq into wasm/node_modules (one-time, ~230 packages)")
    subprocess.run(["npm", "install"], cwd=WASM_DIR, check=True)


def copy_vendor() -> None:
    if VENDOR_DIR.exists():
        shutil.rmtree(VENDOR_DIR)
    VENDOR_DIR.mkdir(parents=True)

    shutil.copy2(JSCOQ_SRC / "jscoq.js", VENDOR_DIR / "jscoq.js")
    shutil.copytree(JSCOQ_SRC / "dist", VENDOR_DIR / "dist")
    shutil.copytree(JSCOQ_SRC / "backend", VENDOR_DIR / "backend")
    shutil.copytree(JSCOQ_SRC / "frontend" / "classic", VENDOR_DIR / "frontend" / "classic")
    (VENDOR_DIR / "docs").mkdir(parents=True, exist_ok=True)
    shutil.copy2(JSCOQ_SRC / "docs" / "quick-help.html", VENDOR_DIR / "docs" / "quick-help.html")

    pkg_dir = VENDOR_DIR / "coq-pkgs"
    pkg_dir.mkdir(parents=True)
    shutil.copy2(JSCOQ_SRC / "coq-pkgs" / "coq.json", pkg_dir / "coq.json")
    for pkg in PKGS:
        for suffix in (".coq-pkg", ".symb.json"):
            src = JSCOQ_SRC / "coq-pkgs" / f"{pkg}{suffix}"
            if src.exists():
                shutil.copy2(src, pkg_dir / f"{pkg}{suffix}")


# Import shared theme + nav
sys.path.insert(0, str(ROOT / "analysis"))
import lab_theme
import nav_map


def build_coq_nav(current: str) -> str:
    """Build nav rail for Coq pages (not a rail stop itself, but shows the rail)."""
    stops = nav_map.RAIL_STOPS
    dots = []
    for i, e in enumerate(stops):
        dots.append(
            f'<a href="../{e["slug"]}.html" title="{e["title"]}" '
            f'data-visited-key="{e["slug"]}"></a>'
        )
    return (
        '<nav id="site-nav">'
        '<a class="home" href="../portada.html" title="Portada">⌂ Libertad</a>'
        '<span class="arrow disabled">←</span>'
        f'<span class="dots" data-progress="9/9">{"".join(dots)}</span>'
        '<span class="arrow disabled">→</span>'
        '<button id="theme-toggle" title="Modo claro/oscuro">◐</button>'
        '</nav>'
    )


def page_html(theory_name: str, source: str) -> str:
    escaped = (source.replace("&", "&").replace("<", "<").replace(">", ">"))
    nav_html = build_coq_nav(theory_name + ".html")
    return COQ_TEMPLATE.format(
        theory=theory_name,
        source=escaped,
        nav_html=nav_html,
        font_links=lab_theme.FONT_LINKS,
        theme=lab_theme.CSS_THEME,
        nav_css=lab_theme.NAV_CSS,
        nav_head_js=lab_theme.NAV_HEAD_JS,
        nav_js_tail=lab_theme.NAV_JS_TAIL,
    )


def main() -> int:
    ensure_jscoq()
    copy_vendor()

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for f in STANDALONE:
        src_path = THEORIES_DIR / f
        source = src_path.read_text(encoding="utf-8")
        name = f[:-2]
        html = page_html(name, source)
        (OUT_DIR / f"{name}.html").write_text(html, encoding="utf-8")

    # index.html = the featured theory, so the toolbar link lands on something useful
    shutil.copy2(OUT_DIR / f"{FEATURED[:-2]}.html", OUT_DIR / "index.html")

    print(f"wrote {OUT_DIR} ({len(STANDALONE)} teorías + index -> {FEATURED[:-2]}.html)")
    return 0


COQ_TEMPLATE = """<!doctype html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="content-type" content="text/html;charset=utf-8" />
<title>Coq interactivo — {theory} — libertad cuantificada</title>
<link rel="stylesheet" type="text/css" href="vendor/jscoq/dist/frontend/index.css">
{font_links}
<style>
{theme}
{nav_css}
  :root {{
    --bg:#fbfaf7; --panel:#ffffff; --ink:#1a1a1a; --muted:#666; --rule:#e3e1da;
    --accent:#8a3b2f; --accent-soft:#f4e6e1; --code-bg:#f1efe9;
    --coq-bg:#fafafa; --coq-panel:#ffffff; --coq-border:#e3e1da;
  }}
  :root[data-theme="dark"] {{
    --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
    --accent:#e0a08a; --accent-soft:#3a2620; --code-bg:#211f1a;
    --coq-bg:#1c1a15; --coq-panel:#24211a; --coq-border:#332f27;
  }}
  @media (prefers-color-scheme: dark) {{
    :root:not([data-theme="light"]) {{
      --bg:#15130f; --panel:#1c1a15; --ink:#eae6dd; --muted:#a39c8c; --rule:#332f27;
      --accent:#e0a08a; --accent-soft:#3a2620; --code-bg:#211f1a;
      --coq-bg:#1c1a15; --coq-panel:#24211a; --coq-border:#332f27;
    }}
  }}
  * {{ box-sizing: border-box; }}
  body {{ margin: 0; background: var(--bg); color: var(--ink);
    font-family: var(--font-body); line-height: 1.5; min-height: 100vh; }}
  .shell {{ display: grid; grid-template-columns: 280px 1fr; gap: 0; height: 100vh; }}
  @media (max-width: 1150px) {{ .shell {{ grid-template-columns: 1fr; }} }}
  
  /* Nav rail (shared) - already injected via NAV_CSS */
  
  main {{ padding: 1rem; overflow: auto; background: var(--bg); }}
  #banner {{
    background: var(--accent); color: #fff; padding: .5rem 1rem; font-size: .9rem;
    display: flex; gap: 1rem; align-items: center; flex-wrap: wrap; border-radius: 0 0 8px 8px;
    margin: 0 -1rem 1rem -1rem; padding-left: 1rem; padding-right: 1rem;
  }}
  #banner code {{ background: rgba(0,0,0,.15); padding: .1em .4em; border-radius: 4px; }}
  #banner a {{ color: #ffe0b2; font-weight: 600; }}
  #doc-title {{ padding: .5rem 1rem .2rem; font-size: .95rem; color: var(--muted); }}
  
  /* Coq IDE layout */
  .coq-shell {{ display: grid; grid-template-columns: 1fr 380px; gap: 1rem; height: calc(100vh - 160px); min-height: 500px; }}
  @media (max-width: 1000px) {{ .coq-shell {{ grid-template-columns: 1fr; grid-template-rows: 1fr auto; }} }}
  .coq-editor {{ background: var(--coq-bg); border: 1px solid var(--coq-border); border-radius: 8px; overflow: hidden; display: flex; flex-direction: column; }}
  .coq-editor .CodeMirror {{ height: 100% !important; font-size: 14px; line-height: 1.5; }}
  .coq-state {{ background: var(--coq-panel); border: 1px solid var(--coq-border); border-radius: 8px; padding: 1rem; overflow: auto; font-size: .9rem; line-height: 1.6; }}
  .coq-state h3 {{ margin: 0 0 .8rem; font-size: .95rem; font-weight: 600; color: var(--accent); }}
  .coq-state .goal {{ white-space: pre-wrap; font-family: var(--font-body); color: var(--ink); }}
  
  /* jsCoq customizations */
  .jscoq-main {{ min-height: 100vh; }}
  #ide-wrapper {{ background: transparent !important; }}
  #code-wrapper {{ height: 100% !important; }}
  .CodeMirror {{ background: var(--coq-bg) !important; color: var(--ink) !important; }}
  .CodeMirror-gutters {{ background: var(--coq-bg) !important; border-right: 1px solid var(--coq-border) !important; }}
  .CodeMirror-linenumber {{ color: var(--muted) !important; }}
  .CodeMirror-cursor {{ border-left: 2px solid var(--accent) !important; }}
  .CodeMirror-selected {{ background: var(--accent-soft) !important; }}
  .CodeMirror-activeline-background {{ background: var(--accent-soft) !important; }}
  .cm-header {{ color: var(--muted) !important; }}
  .cm-comment {{ color: var(--muted) !important; font-style: italic; }}
  .cm-keyword {{ color: var(--accent) !important; font-weight: 600; }}
  .cm-def {{ color: #2f5d8a !important; }}
  .cm-variable {{ color: var(--ink) !important; }}
  .cm-number {{ color: #c9962e !important; }}
  .cm-string {{ color: #8a3b2f !important; }}
  .cm-operator {{ color: var(--accent) !important; }}
  .cm-bracket {{ color: var(--muted) !important; }}
  
  /* State panel styles */
  .coq-state .goal-hyp {{ margin-bottom: .8rem; padding-bottom: .8rem; border-bottom: 1px solid var(--coq-border); }}
  .coq-state .goal-hyp:last-child {{ border-bottom: none; margin-bottom: 0; padding-bottom: 0; }}
  .coq-state .goal-tag {{ color: var(--accent); font-weight: 600; margin-right: .5rem; }}
  .coq-state .hyp-tag {{ color: var(--muted); font-weight: 500; margin-right: .5rem; }}
  
  @media (max-width: 1000px) {{
    .coq-state {{ border-top: 1px solid var(--coq-border); border-radius: 0 0 8px 8px; }}
  }}
</style>
</head>
<body class="jscoq-main" data-nav-slug="coq">
{nav_head_js}
<div class="shell">
  {nav_html}
  <main>
    <div id="banner">
      ⚠ Este entorno corre un kernel de Coq real compilado a WASM — necesita servirse por
      <b>http</b>, no funciona abriendo el archivo con doble-click (<code>file://</code>
      bloquea el Worker que usa). Desde la raíz del repo:
      <code>cd artifacts/web && python3 -m http.server</code>, después abrí
      <code>http://localhost:8000/coq/</code>.
      <a href="../paper.html" target="_blank" rel="noopener">← volver al paper</a>
    </div>
    <div id="doc-title"><code>coq/theories/{theory}.v</code> — click en cualquier línea y usá los botones del panel (o Alt+↓/↑) para avanzar/retroceder la prueba paso a paso.</div>
    <div class="coq-shell">
      <div class="coq-editor">
        <div id="code-wrapper">
          <div id="document">
            <textarea id="coq-code">{source}</textarea>
          </div>
        </div>
      </div>
      <aside class="coq-state" aria-label="Estado de la prueba">
        <h3>Estado de la prueba</h3>
        <div class="goal" id="coq-goal">Cargando kernel Coq…</div>
      </aside>
    </div>
  </main>
  <div id="right-rail"></div>
</div>
<script>
{nav_js_tail}
</script>
<script type="module">
import {{ JsCoq }} from './vendor/jscoq/jscoq.js';

var jscoq_ids  = ['coq-code'];
var jscoq_opts = {{
    node_modules_path: ['./vendor/'],
    prelude:       true,
    implicit_libs: true,
    editor:        {{ mode: {{ 'company-coq': true }}, keyMap: 'default' }},
    init_pkgs:     ['init'],
    all_pkgs:      ['coq']
}};

var cm = null;
var coq = null;

async function init() {{
  try {{
    coq = await JsCoq.start(jscoq_ids, jscoq_opts);
    cm = coq.editors['coq-code'];
    setupStatePanel();
  }} catch (e) {{
    document.getElementById('coq-goal').textContent = 'Error cargando Coq: ' + e.message;
    console.error(e);
  }}
}}

function setupStatePanel() {{
  if (!cm) return;
  
  function updateGoal() {{
    try {{
      var state = cm.getDoc().getCoqState ? cm.getDoc().getCoqState() : null;
      var goalEl = document.getElementById('coq-goal');
      if (state && state.goals && state.goals.length > 0) {{
        var g = state.goals[0];
        var lines = [];
        if (g.name) lines.push('<span class="goal-tag">' + g.name + '</span> : ' + g.type);
        else lines.push('<span class="goal-tag">Goal</span> : ' + g.type);
        if (g.hypotheses && g.hypotheses.length > 0) {{
          lines.push('<hr style="margin:.5rem 0;border-color:var(--coq-border)">');
          g.hypotheses.forEach(function(h) {{
            lines.push('<span class="hyp-tag">' + h.name + '</span> : ' + h.type);
          }});
        }}
        goalEl.innerHTML = lines.join('<br>');
      }} else if (state && state.message) {{
        goalEl.textContent = state.message;
      }} else {{
        goalEl.textContent = 'Sin objetivos — la prueba está completa.';
      }}
    }} catch (e) {{
      console.warn('Goal update error:', e);
    }}
  }}
  
  // Update on cursor activity
  cm.on('cursorActivity', updateGoal);
  cm.on('changes', updateGoal);
  
  // Initial
  setTimeout(updateGoal, 500);
}}

init();
</script>
{nav_js_tail}
</body>
</html>
"""


if __name__ == "__main__":
    raise SystemExit(main())