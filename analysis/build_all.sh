#!/usr/bin/env bash
# Build every regenerable deliverable in artifacts/, in dependency order.
#
# Orchestrator phases (analysis/build_orchestrator.py):
#   Phase 1: Core web (paper.html + portada)
#   Phase 2: Shared components (JS modules)
#   Phase 3: Labs (11 lab HTML files)
#   Phase 4: Sync infrastructure + embed snippets
#   Phase 5: Reference pages (tabla periódica, mapa conceptual, Coq)
#   Phase 6: Portada (final — reads ELI5 from all labs)
# build_coq_web.py is independent, optional (heavy deps)
#
# Order:
#   1. Figures (fig1, fig2)
#   2. Paper (build_pdf.py -> paper.html, paper.pdf)
#   3. Web site (orchestrator -> artifacts/web/)
#   4. Coq web (optional, heavy jsCoq deps)
#
# Usage:
#   analysis/build_all.sh              # build everything
#   analysis/build_all.sh --html-only  # paper.html only, skip the PDF step (pandoc/typst)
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
    --help|-h)
      sed -n '2,24p' "$0"
      exit 0
      ;;
    --version)
      echo "libertad build_all $(git rev-parse --short HEAD 2>/dev/null || echo unknown) ($(git log -1 --format=%ad --date=short 2>/dev/null || echo ?))"
      exit 0
      ;;
    *) echo "unknown flag: $arg" >&2; exit 1 ;;
  esac
done

log() { printf '\033[1;34m==>\033[0m %s\n' "$1"; }
ok()  { printf '\033[1;32m✓\033[0m %s\n' "$1"; }
warn() { printf '\033[1;33m!\033[0m %s\n' "$1"; }
err() { printf '\033[1;31m✗\033[0m %s\n' "$1" >&2; }

check_dep() {
  if ! command -v "$1" &>/dev/null; then
    echo "ERROR: required dependency '$1' not found." >&2
    case "$1" in
      uv)     echo "  install: curl -LsSf https://astral.sh/uv/install.sh | sh" >&2 ;;
      npm|node) echo "  install: Node.js (it brings npm), e.g. from your package manager or nvm" >&2 ;;
      pandoc|typst) echo "  install: standalone binaries, see analysis/README.md (or use --html-only to skip the PDF)" >&2 ;;
    esac
    exit 1
  fi
}

# Check external binaries needed by the PDF pipeline
if [ "$HTML_ONLY" -eq 0 ]; then
  check_dep pandoc
  check_dep typst
fi
# The .venv below is created with `uv`. A bare "uv: command not found" from
# line 62 reads as a corrupt script instead of a missing precondition -- check
# it up front with the same hint style as pandoc/typst. (This is the exact
# failure that red'd CI deploy on 2026-09-15: publish_web.py re-ran this
# script in a job that never installed uv.)
check_dep uv

# --- 1. Python env (figures + PDF builder) ---------------------------------
# One venv for building AND testing (CONTRIBUTING.md): the dependency list lives in
# analysis/pyproject.toml, and [dev] adds pytest, so a contributor who ran this script
# can run the suite with .venv/bin/pytest without a second environment.
if [ ! -x .venv/bin/python ]; then
  log "Creating .venv (analysis/pyproject.toml, with [dev] for the tests)"
  uv venv --system-site-packages .venv
  uv pip install -p .venv -e "analysis[dev]"
else
  .venv/bin/python -c "import numpy, scipy, matplotlib, markdown, pytest" 2>/dev/null \
    || { log "Installing missing Python deps into .venv"; uv pip install -p .venv -e "analysis[dev]"; }
fi
PY=.venv/bin/python

# --- 2. Node env (KaTeX server-side rendering for the PDF) ------------------
if [ ! -d analysis/node_modules/katex ]; then
  check_dep npm
  log "Installing Node deps (katex) for the PDF builder"
  (cd analysis && npm install)
fi

# --- 2b. Counts and generated citations, burned in before anything renders ---
# Every count that describes the tree (theories, lines, Apéndice O rows) is a template value
# (analysis/counts.py), and each volume's «En el paper» column is generated
# (analysis/donde_refutarlo.py); both run first so no build ships a stale number (2026-11-06).
log "Counts and the «Dónde refutarlo» column"
"$PY" analysis/counts.py
"$PY" analysis/donde_refutarlo.py
"$PY" analysis/doc_refs.py
ok "counts, refutation column and paper citations current"

# --- 3. Figures --------------------------------------------------------------
log "Figure 1: tricotomía del acoplamiento"
"$PY" analysis/fig_tricotomia.py
ok "artifacts/fig1_tricotomia.{png,svg}"

log "Figure 2: regímenes de Wolfram (Apéndice F)"
"$PY" analysis/fig_ca_regimes.py
ok "artifacts/fig2_ca_regimes.{png,svg}"

# --- 4. Paper (the main deliverables) -----------------------------------------
if [ "$HTML_ONLY" -eq 1 ]; then
  log "Paper: manuscript/paper.md -> artifacts/paper.html (HTML only, no PDF)"
  "$PY" analysis/build_pdf.py --html
  ok "artifacts/paper.html"
  # no PDF on the site in this mode, not even an older one: a page would link a PDF older than itself
  rm -f artifacts/web/paper.pdf artifacts/web/volumenes/*.pdf
  warn "--html-only: el sitio queda sin PDF (ni uno viejo)"
else
  log "Paper: manuscript/paper.md -> artifacts/paper.{html,pdf}"
  "$PY" analysis/build_pdf.py
  ok "artifacts/paper.pdf"
  log "Serie: manuscript/volumen-*.md -> artifacts/volumenes/*.pdf (ERRATA.md: cada edición los incluye)"
  "$PY" analysis/build_pdf_typst.py manuscript/volumen-*.md
  ok "artifacts/volumenes/"
  log "Monografías: cortadas de manuscript/paper.md -> artifacts/monografias/*.pdf"
  "$PY" analysis/monographs.py --write
  "$PY" analysis/build_pdf_typst.py artifacts/monografias/*.md
  ok "artifacts/monografias/"
fi

# --- 5. Web site (orchestrator: paper, shared components, 11 labs, 
#                   sync/embed, reference pages, portada) -----------------------
# Dependency order enforced inside build_orchestrator.py:
#   web (paper.html, paper_anchors) -> labs -> portada -> reference pages
log "Web site: build_orchestrator.py -> artifacts/web/ (paper + labs + portada + sync + embed)"
ORCH_ARGS=()
[ "$SKIP_COQ_WEB" -eq 1 ] && ORCH_ARGS+=(--skip build_coq_web.py)
# ${a[@]+"${a[@]}"}: an empty array under `set -u` aborts on bash < 4.4 (macOS /bin/bash 3.2).
"$PY" analysis/build_orchestrator.py ${ORCH_ARGS[@]+"${ORCH_ARGS[@]}"}
ok "artifacts/web/ (papel + 11 laboratorios + sync + embed + portada + páginas de referencia)"

# The PDFs reach the site from build_pdf_typst.py itself (paper and volumes), marked «Borrador» unless
# HEAD is an edition tag. The edition rule (ERRATA.md) is enforced by publish_web.py, which refuses to
# publish a draft PDF. Until 2026-11-13 this step copied only for a tagged clean tree, so the local site
# kept an untracked 2026-10-30 build forever: no edition had ever been tagged.

# --- 6. Coq interactive web: built by the orchestrator (Phase 5) above, unless
# --skip-coq-web passed --skip build_coq_web.py. It used to be re-run here as well,
# which doubled the slowest step of a full build for identical output.

# --- 6b. Build .coq-pkg if coqc available (enables cross-file Require Import) ---
if [ "$SKIP_COQ_WEB" -eq 0 ]; then
  log "Coq package: building libertad.coq-pkg (if coqc available)"
  "$PY" analysis/build_coq_pkg.py
fi

# --- 7. Optional: Coq verification (not an artifact, a correctness check) ---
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
