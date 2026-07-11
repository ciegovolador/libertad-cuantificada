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


def page_html(theory_name: str, source: str, nav: str) -> str:
    escaped = (source.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;"))
    return TEMPLATE.format(theory=theory_name, source=escaped, nav=nav)


def build_nav(current: str) -> str:
    items = []
    for f in STANDALONE:
        label = f[:-2]
        if f == current:
            items.append(f'<span class="cur">{label}</span>')
        else:
            items.append(f'<a href="{label}.html">{label}</a>')
    return " · ".join(items)


def main() -> int:
    ensure_jscoq()
    copy_vendor()

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for f in STANDALONE:
        src_path = THEORIES_DIR / f
        source = src_path.read_text(encoding="utf-8")
        name = f[:-2]
        nav = build_nav(f)
        html = page_html(name, source, nav)
        (OUT_DIR / f"{name}.html").write_text(html, encoding="utf-8")

    # index.html = the featured theory, so the toolbar link lands on something useful
    shutil.copy2(OUT_DIR / f"{FEATURED[:-2]}.html", OUT_DIR / "index.html")

    print(f"wrote {OUT_DIR} ({len(STANDALONE)} teorías + index -> {FEATURED[:-2]}.html)")
    return 0


TEMPLATE = """<!doctype html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="content-type" content="text/html;charset=utf-8" />
<title>Coq interactivo — {theory}</title>
<link rel="stylesheet" type="text/css" href="vendor/jscoq/dist/frontend/index.css">
<style>
  body {{ margin: 0; font-family: -apple-system, sans-serif; }}
  #banner {{
    background: #2a2417; color: #f2ecd8; padding: .6rem 1rem; font-size: 13px;
    display: flex; gap: 1rem; align-items: center; flex-wrap: wrap;
  }}
  #banner code {{ background: rgba(255,255,255,.12); padding: .1em .4em; border-radius: 4px; }}
  #banner a {{ color: #e0c07a; }}
  #nav {{ padding: .5rem 1rem; font-size: 13px; background: #f1efe9; border-bottom: 1px solid #ddd; }}
  #nav a {{ color: #8a3b2f; text-decoration: none; margin: 0 .2em; }}
  #nav .cur {{ font-weight: 700; margin: 0 .2em; }}
  #doc-title {{ padding: .8rem 1rem .2rem; font-size: 15px; color: #444; }}
  .CodeMirror-lines {{ padding-bottom: 40vh !important; }}
</style>
</head>
<body class="jscoq-main">
  <div id="banner">
    ⚠ Este entorno corre un kernel de Coq real compilado a WASM — necesita servirse por
    <b>http</b>, no funciona abriendo el archivo con doble-click (<code>file://</code>
    bloquea el Worker que usa). Desde la raíz del repo:
    <code>cd artifacts/web &amp;&amp; python3 -m http.server</code>, después abrí
    <code>http://localhost:8000/coq/</code>.
    <a href="../index.html">← volver al paper</a>
  </div>
  <div id="nav">{nav}</div>
  <div id="doc-title"><code>coq/theories/{theory}.v</code> — click en cualquier línea y
  usá los botones del panel (o Alt+↓/↑) para avanzar/retroceder la prueba paso a paso.</div>
  <div id="ide-wrapper" class="toggled" data-filename="{theory}.v">
    <div id="code-wrapper">
      <div id="document">
        <textarea id="coq-code">{source}</textarea>
      </div>
    </div>
  </div>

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

    JsCoq.start(jscoq_ids, jscoq_opts);
  </script>
</body>
</html>
"""


if __name__ == "__main__":
    raise SystemExit(main())
