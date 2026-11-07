#!/usr/bin/env python3
"""Build artifacts/web/coq/ — an interactive, in-browser Coq environment.

Embeds jsCoq (the real Coq kernel compiled to WASM, same engine `coq/check.sh`
already uses headlessly) so a reader can step through this project's actual
proofs live, in the browser — evaluate one line at a time, see the goal state
change, edit and re-check. Each of the theories in ALL_THEORIES below gets its
own static page with its real source pre-loaded in the editor — a curated
subset of the project's `.v` files, not all of them. The subset must carry the files
that back the paper's headline results (2026-10-30: it carried none of them; the review
in `reviews/division/editorial-proyecto-2026-10-30.md` found it).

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

import re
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

# All pages the builder knows about.  Most are self-contained; those that
# `Require Import Libertad.X` need the .coq-pkg bundle or a fallback embedding.
ALL_THEORIES = [
    "FieldTheory.v",
    "Pursuit.v",
    "Continuation.v",
    "RouthHurwitzLQ.v",
    "HopfKappa0Crossing.v",
    "SlowRuleGameLQ.v",
    "Bisimulation.v",
    "Classification.v",
    "SVDJacobianLyapunov.v",
    "ThreeReadingTable.v",
    "PriceAttention.v",
    "RedQueenIndependence.v",
    "RSIRegimeVerificationCircuit.v",
    "RecursiveSelfImprovement.v",
    "ZeroKnowledgeProofSystem.v",
    "BivectorLagrange.v",
    "CliffordModelGeneralM.v",  # Lema 3 and Definición 11 for every m (2026-11-06)
    "PeriodicTable.v",
    "RankOnePrimitives.v",
    "SlowRuleGameFrozenAtFastEquilibrium.v",
    "FastEquilibriumNeedsOriginInHull.v",
    "MomentOrderDecidesTheSlowField.v",
    "GradientTiedReadUniqueness.v",
    "DisonanciaRankChain.v",
    "PsdRepeller.v",
    "SatiatedConvexity.v",
    "GronwallExponentialDecay.v",
    "BendixsonGeneralDim.v",
    "ExplicitRepellerRadius.v",
    "ExpansiveLoopConverse.v",
    "AutomatonBridgeSampledChain.v",
    "Observacion11FixedPointExists.v",
    "Observacion19Margin.v",
    # the headline results (abstract, «Qué es nuevo»), added 2026-10-30
    "FourierWalshGeneralN.v",
    "Observacion16ClosedForm.v",
    "CubePushResponse.v",
    "FreeEnergyRecursionConverges.v",
    "Proposicion24Closed.v",
]
FEATURED = "CubePushResponse.v"  # the push response on cube keys: both halves of the title
INDEX_TITLE = "Coq interactivo — Libertad cuantificada y reglas de autómatas"

# Files that Require Import Libertad.X (browser pages need inline deps since
# they don't load libertad.coq-pkg at runtime).
HAS_DEPS = {
    "SlowRuleGameLQ.v", "ZeroKnowledgeProofSystem.v",
    "GradientTiedReadUniqueness.v", "DisonanciaRankChain.v",
    "PsdRepeller.v", "SatiatedConvexity.v",
    "HopfKappa0Crossing.v", "ExplicitRepellerRadius.v", "ExpansiveLoopConverse.v",
    "AutomatonBridgeSampledChain.v",
    "Observacion11FixedPointExists.v", "Observacion19Margin.v",
    "FourierWalshGeneralN.v", "Observacion16ClosedForm.v", "CubePushResponse.v",
    "FreeEnergyRecursionConverges.v", "Proposicion24Closed.v",
    "CliffordModelGeneralM.v",
}
# "LinearAttention.v" removed 2026-08-21 (deep audit I.6): dead entry — the
# file is never in ALL_THEORIES, so this dependency flag was never read.

# Files with qualified cross-module references that need compiled .vo to work.
# resolve_deps.py will inline the raw source (ok for simple deps), but
# RecursiveSelfImprovement.v references Pursuit's section variables as if the
# section were closed (Require Import behavior), which fails with inlining.
# BivectorLagrange.v and PeriodicTable.v are standalone despite the comment.

# Re-exported for the template
STANDALONE = ALL_THEORIES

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
import lab_theme  # noqa: E402
import nav_map  # noqa: E402
import json  # noqa: E402


def build_coq_nav(current: str) -> str:
    """Build nav rail for Coq pages (not a rail stop itself, but shows the rail)."""
    stops = nav_map.RAIL_STOPS
    dots = []
    for _i, e in enumerate(stops):
        dots.append(
            f'<a href="../{e["slug"]}.html" title="{e["title"]}" '
            f'data-visited-key="{e["slug"]}"></a>'
        )
    return (
        '<nav id="site-nav">'
        '<a class="home" href="../index.html" title="Portada">⌂ Libertad</a>'
        '<span class="arrow disabled">←</span>'
        f'<span class="dots" data-progress="9/9">{"".join(dots)}</span>'
        '<span class="arrow disabled">→</span>'
        '<button id="theme-toggle" title="Modo claro/oscuro">◐</button>'
        "</nav>"
    )


def results_backed_by() -> dict[str, list[str]]:
    """File -> paper results it backs, from manuscript/result-ids.json (whose `coq` field is
    derived from the verification table). The picker used to list 27 bare English file names;
    a newcomer could not tell which proof belongs to which result, or that some back none."""
    data = json.loads((ROOT / "manuscript" / "result-ids.json").read_text(encoding="utf-8"))
    out: dict[str, list[str]] = {}
    for r in data["results"]:
        for f in r["coq"]:
            out.setdefault(f, []).append(r["display"])
    return out


def build_theory_picker(current: str) -> str:
    """Chips linking to every standalone theory, grouped by whether the file backs a numbered
    result of the paper; the chip's tooltip names those results."""
    backed = results_backed_by()
    groups: dict[bool, list[str]] = {True: [], False: []}
    for f in STANDALONE:
        name = f[:-2]
        cls = " current" if name == current else ""
        results = backed.get(f, [])
        tip = ("sostiene: " + ", ".join(results)) if results else "no sostiene ningún resultado numerado del paper"
        # a newcomer looks for a result, not a file: the chip says which results it backs
        label = " · ".join(results) if results else name
        tip = f"{name}.v — {tip}"
        groups[bool(results)].append(
            f'<a class="theory-chip{cls}" href="{name}.html" title="{tip}">{label}</a>')
    return (
        '<div id="theory-picker">'
        f'<span class="label">Demostraciones de resultados del paper:</span>{"".join(groups[True])}'
        '</div><div id="theory-picker-other" class="theory-picker">'
        f'<span class="label">Otros desarrollos (no sostienen ningún resultado numerado):</span>{"".join(groups[False])}'
        "</div>"
    )


def page_html(theory_name: str, source: str) -> str:
    escaped = source.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    nav_html = build_coq_nav(theory_name + ".html")
    theory_picker = build_theory_picker(theory_name)
    return COQ_TEMPLATE.format(
        theory=theory_name,
        source=escaped,
        nav_html=nav_html,
        theory_picker=theory_picker,
        # FONT_LINKS carries the site favicon relative to the site root; this page sits
        # one level down and links ../favicon.svg itself.
        font_links=lab_theme.FONT_LINKS.replace('<link rel="icon" type="image/svg+xml" href="favicon.svg">\n', ""),
        theme="",
        nav_css="",
        nav_head_js=lab_theme.NAV_HEAD_JS,
        nav_js_tail=lab_theme.NAV_JS_TAIL,
    )


RESOLVE_SCRIPT = ROOT / "coq" / "resolve_deps.py"


def resolve_source(f: str) -> str:
    """Return the Coq source to embed in the HTML page.

    Runs resolve_deps.py to inline Require Import Libertad.* dependencies
    into a self-contained source that works in the browser (which doesn't
    load libertad.coq-pkg at runtime).
    """
    src_path = THEORIES_DIR / f
    if f not in HAS_DEPS:
        return src_path.read_text(encoding="utf-8")
    try:
        result = subprocess.run(
            [sys.executable, str(RESOLVE_SCRIPT), str(src_path)],
            capture_output=True,
            text=True,
            check=True,
        )
        return result.stdout
    except Exception:
        return src_path.read_text(encoding="utf-8")


def main() -> int:
    ensure_jscoq()
    copy_vendor()

    # Build the .coq-pkg (works even without coqc — includes .v files as fallback)
    subprocess.run(
        [sys.executable, str(ROOT / "analysis" / "build_coq_pkg.py")], capture_output=True
    )
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    for f in ALL_THEORIES:
        name = f[:-2]
        source = resolve_source(f)
        html = page_html(name, source)
        (OUT_DIR / f"{name}.html").write_text(html, encoding="utf-8")

    # index.html = the featured theory
    # The landing page is the featured proof under the work's title, not a file name.
    featured = (OUT_DIR / f"{FEATURED[:-2]}.html").read_text(encoding="utf-8")
    featured = re.sub(r"<title>.*?</title>", f"<title>{INDEX_TITLE}</title>", featured, count=1)
    featured = re.sub(r'(<meta property="og:title" content=")[^"]*(")', rf"\g<1>{INDEX_TITLE}\g<2>", featured, count=1)
    (OUT_DIR / "index.html").write_text(featured, encoding="utf-8")

    # site.css — the Coq pages link it, but it must be *inside* the output dir
    # (the coq/ tree is served standalone, per ../AGENTS.md). Sync it.
    site_css = ROOT / "artifacts" / "web" / "site.css"
    if site_css.exists():
        shutil.copy2(site_css, OUT_DIR / "site.css")
    else:
        print("warning: no site.css to copy into coq output", file=sys.stderr)

    print(f"wrote {OUT_DIR} ({len(ALL_THEORIES)} teorías + index -> {FEATURED[:-2]}.html)")
    return 0


COQ_TEMPLATE = """<!doctype html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="es">
<head>
<meta http-equiv="content-type" content="text/html;charset=utf-8" />
<meta name="theme-color" content="#fbfaf7">
<meta name="description" content="Verificación interactiva de las pruebas formales de Libertad cuantificada en Coq (jsCoq/WASM).">
<meta property="og:title" content="Coq interactivo — {theory} — Libertad cuantificada">
<meta property="og:description" content="Verificación interactiva de las pruebas formales de Libertad cuantificada en Coq (jsCoq/WASM).">
<meta property="og:type" content="website">
<meta property="og:locale" content="es_ES">
<title>Coq interactivo — {theory} — Libertad cuantificada</title>
<link rel="stylesheet" type="text/css" href="vendor/jscoq/dist/frontend/index.css">
<link rel="icon" type="image/svg+xml" href="../favicon.svg">
{font_links}
<link rel="stylesheet" href="site.css">
<style>
{theme}
{nav_css}
  :root {{
    --coq-bg:#fafafa; --coq-panel:#ffffff; --coq-border:#e3e1da;
  }}
  :root[data-theme="dark"] {{
    --coq-bg:#1c1a15; --coq-panel:#24211a; --coq-border:#332f27;
  }}
  @media (prefers-color-scheme: dark) {{
    :root:not([data-theme="light"]) {{
      --coq-bg:#1c1a15; --coq-panel:#24211a; --coq-border:#332f27;
    }}
  }}
  body {{ min-height: 100vh; }}
  /* #site-nav is the shared full-width top bar (see lab_theme.NAV_CSS) used
     across every lab page — it is NOT a sidebar. .shell used to be a
     `280px 1fr` grid that squeezed the whole page (nav + main) into a
     280px-wide first column, since a horizontal top bar was never meant to
     size itself against a sidebar track. Single-column flow: nav on top,
     main takes the rest of the viewport height. */
  .shell {{ display: flex; flex-direction: column; height: 100vh; }}
.shell main {{ flex: 1; min-height: 0; }}
  /* Nav rail (shared) - already injected via NAV_CSS */
  main {{ padding: 1rem; overflow: auto; background: var(--bg); }}
  #banner {{
    background: var(--accent); color: #fff; padding: .5rem 1rem; font-size: .9rem;
    display: flex; gap: 1rem; align-items: center; justify-content: space-between; flex-wrap: wrap;
    border-radius: 0 0 8px 8px; margin: 0 -1rem 1rem -1rem; padding-left: 1rem; padding-right: 1rem;
  }}
  #banner.dismissed {{ display: none; }}
  #banner code {{ background: rgba(0,0,0,.15); padding: .1em .4em; border-radius: 4px; }}
  #banner a {{ color: #ffe0b2; font-weight: 600; }}
  #banner-dismiss {{
    background: rgba(0,0,0,.15); color: #fff; border: none; border-radius: 999px;
    width: 22px; height: 22px; flex-shrink: 0; cursor: pointer; font-size: .85rem; line-height: 1;
  }}
  #banner-dismiss:hover {{ background: rgba(0,0,0,.3); }}
  #doc-title {{ padding: .5rem 1rem .2rem; font-size: .95rem; color: var(--muted); }}
  #doc-title kbd {{ background: var(--code-bg); border: 1px solid var(--rule); border-radius: 4px;
    padding: .05em .4em; font-family: monospace; font-size: .85em; }}

  #theory-picker, #theory-picker-other {{ padding: .3rem 1rem .8rem; display: flex; flex-wrap: wrap; gap: .4rem; align-items: center; }}
  #theory-picker .label, #theory-picker-other .label {{ font-size: .85rem; color: var(--muted); margin-right: .2rem; }}
  .theory-chip {{ font-size: .82rem; padding: .2rem .6rem; border-radius: 999px; border: 1px solid var(--rule);
    color: var(--muted); text-decoration: none; background: var(--panel); }}
  .theory-chip:hover {{ border-color: var(--accent); color: var(--accent); }}
  .theory-chip.current {{ background: var(--accent-soft); color: var(--accent); border-color: var(--accent); font-weight: 600; }}

  /* Coq IDE layout */
  .coq-shell {{ position: relative; display: grid; grid-template-columns: 1fr 380px; gap: 1rem; height: calc(100vh - 200px); min-height: 500px; }}
  @media (max-width: 1000px) {{ .coq-shell {{ grid-template-columns: 1fr; grid-template-rows: 1fr auto; }} }}
  .coq-editor {{ background: var(--coq-bg); border: 1px solid var(--coq-border); border-radius: 8px; overflow: hidden; display: flex; flex-direction: column; }}
  .coq-editor .CodeMirror {{ height: 100% !important; font-size: 14px; line-height: 1.5; }}
  .coq-state {{ background: var(--coq-panel); border: 1px solid var(--coq-border); border-radius: 8px; padding: 1rem; overflow: auto; font-size: .9rem; line-height: 1.6; display: flex; flex-direction: column; }}
  .coq-state h3 {{ margin: 1rem 0 .6rem; font-size: .85rem; font-weight: 600; color: var(--accent); text-transform: uppercase; letter-spacing: .04em; }}
  .coq-state h3:first-of-type {{ margin-top: 0; }}
  .coq-state .goal {{ white-space: pre-wrap; font-family: var(--font-mono, monospace); font-size: .85rem; color: var(--ink); }}

  /* Facade: jsCoq's own toolbar buttons + goal/message panes, reparented into
     our chrome via mountCustomLayout() at runtime. We keep jsCoq's icons and
     click wiring (see #buttons button[name=...] in vendor CSS) but everything
     else — its floating panel, help pane, packages pane, logo/menu — stays
     hidden inside the never-shown #panel-wrapper. Coq drives the state;
     we own every pixel around it. */
  #coq-toolbar {{ display: flex; gap: .3rem; padding-bottom: .8rem; border-bottom: 1px solid var(--coq-border); }}
  #coq-toolbar #buttons {{ display: flex; gap: .3rem; }}
  #coq-toolbar button {{
    background-color: var(--code-bg) !important; border: 1px solid var(--coq-border) !important;
    border-radius: 6px; padding: 6px !important; opacity: .85; box-sizing: content-box;
  }}
  #coq-toolbar button:hover {{ border-color: var(--accent) !important; opacity: 1; }}
  #coq-toolbar button:disabled {{ opacity: .25 !important; }}

  #goal-mount .splash-image, #goal-mount .quick-links {{ display: none; }}
  #goal-mount .splash-above, #goal-mount .splash-below {{
    font-family: var(--font-body); font-size: .85rem; color: var(--muted); white-space: normal;
  }}
  #goal-mount pre, #goal-mount .goal-text {{ font-family: var(--font-mono, monospace); }}

  #query-mount {{ flex: 1; overflow: auto; font-size: .8rem; }}
  #query-mount > div {{ padding: .25rem 0; border-bottom: 1px solid var(--coq-border); color: var(--muted); }}
  #query-mount > div:last-child {{ border-bottom: none; }}
#query-mount > div.Error {{ color: #b0453a; }}
  #query-mount > div.Warning {{ color: #a3792e; }}
  #query-mount > div.Info {{ color: var(--ink); }}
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

  /* Loading overlay */
  #coq-loading {{
    position: absolute; inset: 0; z-index: 20; display: flex; flex-direction: column;
    align-items: center; justify-content: center; gap: .8rem; background: var(--bg);
    border-radius: 8px; color: var(--muted); font-size: .9rem;
  }}
  #coq-loading.hidden {{ display: none; }}
  #coq-loading .spinner {{
    width: 32px; height: 32px; border-radius: 50%;
    border: 3px solid var(--rule); border-top-color: var(--accent);
    animation: coq-spin .8s linear infinite;
  }}
  @keyframes coq-spin {{ to {{ transform: rotate(360deg); }} }}

  /* Error state */
  #coq-error {{
    position: absolute; inset: 0; z-index: 21; display: none; flex-direction: column;
    align-items: center; justify-content: center; gap: .8rem; background: var(--bg);
    border-radius: 8px; padding: 2rem; text-align: center;
  }}
  #coq-error.visible {{ display: flex; }}
  #coq-error p {{ color: var(--ink); max-width: 32em; margin: 0; }}
  #coq-error button {{
    background: var(--accent); color: #fff; border: none; border-radius: 6px;
    padding: .5rem 1.2rem; font-size: .9rem; cursor: pointer;
  }}
  #coq-error button:hover {{ opacity: .9; }}
</style>
</head>
<body class="jscoq-main" data-nav-slug="coq">
<a class="skip-link" href="#coq-main">Saltar al contenido</a>
{nav_head_js}
<div class="shell">
  {nav_html}
  <main id="coq-main" tabindex="-1">
    <div id="banner">
      <span>⚠ Este entorno corre un kernel de Coq real compilado a WASM — necesita servirse por
      <b>http</b>, no funciona abriendo el archivo con doble-click (<code>file://</code>
      bloquea el Worker que usa). Desde la raíz del repo:
      <code>analysis/serve_web.sh start</code>, después abrí
      <code>http://localhost:3000/coq/</code>.
      <a href="../paper.html" target="_blank" rel="noopener">← volver al paper</a></span>
      <button id="banner-dismiss" title="Ya lo sé, no mostrar de nuevo">✕</button>
    </div>
    <script>
      if (localStorage.getItem('libertad-coq-banner-dismissed') === '1') {{
        document.write('<style>#banner{{display:none}}</style>');
      }}
    </script>
    <h1 id="coq-h1">Las demostraciones, verificadas en tu navegador</h1>
    <p id="coq-purpose">Cada página carga un archivo de Coq —un verificador de demostraciones— y lo
    corre acá mismo: avanzás línea a línea y Coq confirma cada paso. Abajo, primero los archivos que
    sostienen resultados numerados del paper (pasá el mouse para ver cuáles); después, desarrollos
    que no sostienen ninguno.</p>
    <div id="doc-title"><code>coq/theories/{theory}.v</code> — click en cualquier línea y usá los botones del panel (o <kbd>Alt</kbd>+<kbd>↓</kbd>/<kbd>↑</kbd>) para avanzar/retroceder la prueba paso a paso.</div>
    {theory_picker}
    <div class="coq-shell" id="ide-wrapper">
      <div id="coq-loading">
        <div class="spinner"></div>
        <span>Cargando el kernel de Coq (WASM)…</span>
      </div>
      <div id="coq-error">
        <p><strong>No se pudo cargar Coq.</strong> Esto suele pasar si la página se abrió con
        doble-click en vez de servirse por http — mirá el aviso de arriba — o por un problema
        de red al bajar los paquetes WASM. Abrí la consola del navegador para el detalle.</p>
        <button id="coq-retry">Reintentar</button>
      </div>
      <div class="coq-editor">
        <div id="code-wrapper">
          <div id="document">
            <textarea id="coq-code">{source}</textarea>
          </div>
        </div>
      </div>
      <div class="coq-state">
        <div id="coq-toolbar"></div>
        <h3>Goals</h3>
        <div class="goal" id="goal-mount"></div>
        <h3>Mensajes</h3>
        <div id="query-mount"></div>
      </div>
    </div>
  </main>
</div>
<script>
var bannerDismiss = document.getElementById('banner-dismiss');
if (bannerDismiss) {{
  bannerDismiss.addEventListener('click', function () {{
    localStorage.setItem('libertad-coq-banner-dismissed', '1');
    document.getElementById('banner').classList.add('dismissed');
  }});
}}
{nav_js_tail}
</script>
<script type="module">
import {{ JsCoq }} from './vendor/jscoq/jscoq.js';

var jscoq_ids  = ['coq-code'];
var jscoq_opts = {{
    node_modules_path: ['./vendor/'],
    prelude:       true,
    implicit_libs: true,
    wrapper_id:    'ide-wrapper',
    editor:        {{ mode: {{ 'company-coq': true }}, keyMap: 'default' }},
    init_pkgs:     ['init'],
    all_pkgs:      ['coq']
}};

var coq = null;

function setLoading(on) {{
  var el = document.getElementById('coq-loading');
  if (el) el.classList.toggle('hidden', !on);
}}

function setError(on) {{
  var el = document.getElementById('coq-error');
  if (el) el.classList.toggle('visible', on);
}}

// Facade: jsCoq's CoqManager builds its own toolbar + Goals/Messages panel
// (CoqLayoutClassic) and injects it as a floating child of #ide-wrapper —
// that's the disconnected purple/dark chrome from the old layout. We don't
// theme that panel; we take it apart. Its buttons, goal pane, and message
// log are plain DOM nodes with their click handlers already attached
// (CoqManager wires them via `layout.onAction`/`layout.buttons`), so moving
// them into our own containers keeps them fully functional — Coq drives
// the state, we own the pixels.
function mountCustomLayout(coq) {{
  var layout = coq && coq.layout;
  if (!layout) return;
  if (layout.panel) layout.panel.style.display = 'none';
  var toolbarMount = document.getElementById('coq-toolbar');
  var goalMount = document.getElementById('goal-mount');
  var queryMount = document.getElementById('query-mount');
  if (toolbarMount && layout.buttons) toolbarMount.appendChild(layout.buttons);
  if (goalMount && layout.proof) goalMount.appendChild(layout.proof);
  if (queryMount && layout.query) queryMount.appendChild(layout.query);
}}

async function init() {{
  setLoading(true);
  setError(false);
  try {{
    var wrapper = document.getElementById('ide-wrapper');
    if (!wrapper) {{
      console.error('ide-wrapper element not found');
      setLoading(false);
      setError(true);
      return;
    }}
    coq = await JsCoq.start(jscoq_ids, jscoq_opts);
    mountCustomLayout(coq);
    setLoading(false);
  }} catch (e) {{
    console.error('Error cargando Coq:', e);
    setLoading(false);
    setError(true);
  }}
}}

var retryBtn = document.getElementById('coq-retry');
if (retryBtn) {{
  retryBtn.addEventListener('click', function () {{ location.reload(); }});
}}

if (document.readyState === 'loading') {{
  document.addEventListener('DOMContentLoaded', function() {{
    setTimeout(init, 100);
  }});
}} else {{
  setTimeout(init, 100);
}}
</script>
</body>
</html>
"""


if __name__ == "__main__":
    raise SystemExit(main())
