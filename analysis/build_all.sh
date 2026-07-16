#!/usr/bin/env bash
# Build every regenerable deliverable in artifacts/, in dependency order.
#
# Dependency graph (validated by tests/test_nav.py):
#   build_web.py       -> must run FIRST (generates paper.html with paper_anchors)
#   build_*_lab.py     -> must run AFTER build_web.py (consume paper_anchors via nav_map)
#   build_portada.py   -> must run LAST (consumes ELI5 texts from all labs)
#   build_mapa.py, build_tabla.py -> can run after labs (reference pages)
#   build_coq_web.py   -> independent, optional (heavy deps)
#
# Order:
#   1. Figures (fig1, fig2)
#   2. Paper (build_pdf.py -> paper.html, paper.pdf)
#   3. build_web.py    (generates paper.html with paper_anchors for nav_map)
#   4. Labs (7 labs)   (inject paper_anchors into paper.html, need nav_map)
#   5. Mapa + Tabla    (reference pages, nav rail enabled)
#   6. Portada         (reads ELI5 from all labs via build_portada.extract_eli5)
#   7. Copy cross-linked assets to artifacts/web/
#   8. Coq web (optional)
#
# Usage:
#   analysis/build_all.sh              # build everything
#   analysis/build_all.sh --html-only  # paper.html only, skip the Chromium PDF step
#   analysis/build_all.sh --verify-coq # also run coq/check.sh over every theories/*.v
#   analysis/build_all.sh --skip-coq-web  # skip the interactive Coq page (saves the
#                                          # one-time ~140MB jsCoq npm install)

set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."   # repo root

HTML_ONLY=0
VERIFY_COQ=0
SKIP_COQ_WEB=0
for arg in "$@"; do
  case "$arg" in
    --html-only) HTML_ONLY=1 ;;
    --verify-coq) VERIFY_COQ=1 ;;
    --skip-coq-web) SKIP_COQ_WEB=1 ;;
    *) echo "unknown flag: $arg" >&2; exit 1 ;;
  esac
done

log() { printf '\033[1;34m==>\033[0m %s\n' "$1"; }
ok()  { printf '\033[1;32m✓\033[0m %s\n' "$1"; }
warn() { printf '\033[1;33m!\033[0m %s\n' "$1"; }

check_dep() {
  if ! command -v "$1" &>/dev/null; then
    echo "ERROR: required dependency '$1' not found." >&2
    exit 1
  fi
}

# Check external binaries needed by the PDF pipeline
if [ "$HTML_ONLY" -eq 0 ]; then
  check_dep pandoc
  check_dep typst
fi

# --- 1. Python env (figures + PDF builder) ---------------------------------
if [ ! -x .venv/bin/python ]; then
  log "Creating .venv (numpy, matplotlib, markdown)"
  uv venv --system-site-packages .venv
  uv pip install -p .venv numpy matplotlib markdown
else
  .venv/bin/python -c "import numpy, matplotlib, markdown" 2>/dev/null \
    || { log "Installing missing Python deps into .venv"; uv pip install -p .venv numpy matplotlib markdown; }
fi
PY=.venv/bin/python

# --- 2. Node env (KaTeX server-side rendering for the PDF) ------------------
if [ ! -d analysis/node_modules/katex ]; then
  log "Installing Node deps (katex) for the PDF builder"
  (cd analysis && npm install)
fi

# --- 2b. Chromium for the PDF step (skip entirely if --html-only) ----------
if [ "$HTML_ONLY" -eq 0 ] && [ -z "${CHROME:-}" ]; then
  found="$(find "$HOME/.cache/ms-playwright" -maxdepth 2 -type d -name 'chromium-*' 2>/dev/null \
    | sort -V | tail -1)/chrome-linux64/chrome"
  if [ -x "$found" ]; then
    export CHROME="$found"
  else
    log "No cached Chromium found; installing via Playwright (one-time, ~180MB)"
    npx --yes playwright install chromium
    found="$(find "$HOME/.cache/ms-playwright" -maxdepth 2 -type d -name 'chromium-*' 2>/dev/null \
      | sort -V | tail -1)/chrome-linux64/chrome"
    export CHROME="$found"
  fi
  log "Using Chromium: $CHROME"
fi

# --- 3. Figures --------------------------------------------------------------
log "Figure 1: tricotomía del acoplamiento"
"$PY" analysis/fig_tricotomia.py
ok "artifacts/fig1_tricotomia.{png,svg}"

log "Figure 2: regímenes de Wolfram (\u00a78)"
"$PY" analysis/fig_ca_regimes.py
ok "artifacts/fig2_ca_regimes.{png,svg}"

# --- 4. Paper (the main deliverables) -----------------------------------------
if [ "$HTML_ONLY" -eq 1 ]; then
  log "Paper: manuscript/paper.md -> artifacts/paper.html (HTML only, no PDF)"
  "$PY" analysis/build_pdf.py --html
  ok "artifacts/paper.html"
else
  log "Paper: manuscript/paper.md -> artifacts/paper.{html,pdf}"
  "$PY" analysis/build_pdf.py
  ok "artifacts/paper.pdf"
fi

# --- 5. Web paper (MUST run before labs for paper_anchors) --------------------
log "Web version: manuscript/paper.md -> artifacts/web/paper.html (interactivo)"
"$PY" analysis/build_web.py
ok "artifacts/web/paper.html"

# --- 6. Labs (consume paper_anchors from nav_map) -----------------------------
log "Laboratorio de AC: artifacts/web/ac-lab.html (1D elemental + Juego de la Vida)"
"$PY" analysis/build_ac_lab.py
ok "artifacts/web/ac-lab.html"

log "Laboratorios de conceptos: campo, S/C, meta, continuación, reglas, AC blando"
"$PY" analysis/build_campo_lab.py
"$PY" analysis/build_sc_lab.py
"$PY" analysis/build_meta_lab.py
"$PY" analysis/build_continuacion_lab.py
"$PY" analysis/build_reglas_lab.py
"$PY" analysis/build_ac_blando_lab.py
ok "artifacts/web/{campo,sc,meta,continuacion,reglas,ac-blando}-lab.html"

# --- 7. Reference pages (nav rail enabled) ------------------------------------
log "Mapa conceptual: MAPA_CONCEPTUAL.md -> artifacts/mapa-conceptual.html"
"$PY" analysis/build_mapa.py
ok "artifacts/mapa-conceptual.html"

log "Tabla periódica: sources/tabla-periodica-extensiva.md -> artifacts/tabla-periodica.html"
"$PY" analysis/build_tabla.py
ok "artifacts/tabla-periodica.html"

# --- 8. Portada (MUST run last - reads ELI5 from all labs) --------------------
log "Portada: artifacts/web/index.html (punto de entrada único, home page)"
"$PY" analysis/build_portada.py
ok "artifacts/web/index.html"

# --- 9. Copy cross-linked deliverables into artifacts/web/ --------------------
# The toolbar's links use same-directory relative paths so they work
# both opened directly (file://) and served (python3 -m http.server), from either
# artifacts/ or artifacts/web/ as root. A "../" link works from file:// but 404s
# the moment someone serves artifacts/web/ as its own root — it tries to escape
# above the served directory. Same-directory paths have no such failure mode.
[ -f artifacts/paper.pdf ] && cp artifacts/paper.pdf artifacts/web/paper.pdf
cp artifacts/mapa-conceptual.html artifacts/web/mapa-conceptual.html
cp artifacts/tabla-periodica.html artifacts/web/tabla-periodica.html
cp analysis/simulation.js artifacts/web/simulation.js
ok "artifacts/web/{paper.pdf,mapa-conceptual.html,tabla-periodica.html,simulation.js} (copias para la barra de navegación)"

# --- 10. Optional: Coq interactive web (heavy deps) ---------------------------
if [ "$SKIP_COQ_WEB" -eq 0 ]; then
  log "Coq interactivo: coq/theories/*.v -> artifacts/web/coq/ (jsCoq en el navegador)"
  "$PY" analysis/build_coq_web.py
  ok "artifacts/web/coq/"
fi

# --- 10b. Build .coq-pkg if coqc available (enables cross-file Require Import) ---
if [ "$SKIP_COQ_WEB" -eq 0 ]; then
  log "Coq package: building libertad.coq-pkg (if coqc available)"
  "$PY" analysis/build_coq_pkg.py
fi

# --- 11. Optional: Coq verification (not an artifact, a correctness check) ---
if [ "$VERIFY_COQ" -eq 1 ]; then
  log "Coq: checking every coq/theories/*.v with coq/check.sh"
  fail=0
  for f in coq/theories/*.v; do
    name="$(basename "$f")"
    if (cd coq && ./check.sh "theories/$name" >/tmp/coq_check_"$name".log 2>&1); then
      ok "coq/theories/$name"
    else
      echo "✗ coq/theories/$name — see /tmp/coq_check_$name.log" >&2
      fail=1
    fi
  done
  [ "$fail" -eq 0 ] || { echo "Coq verification FAILED for one or more files." >&2; exit 1; }
fi

echo
log "Done. Everything in artifacts/ is now regenerable by this script."
