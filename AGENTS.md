# Project: libertad

Shared substrate between **Claude Code** (terminal/IDE) and **Claude Science**
(web). Both operate on these files; git is the source of truth.

## Layout
- manuscript/   paper source (LaTeX/Markdown)
- analysis/     analysis scripts (Python/R)
- data/         inputs (raw/ is gitignored; keep provenance notes)
- artifacts/    figures/tables/reports exported from Claude Science
- .claude/skills/  portable skills (SKILL.md), auto-loaded by Claude Code

## Conventions
- Work in the `.md` sources. Do **not** build or regenerate the PDF (or run
  `analysis/build_pdf.py`) unless explicitly asked — the PDF is an on-demand artifact.
- Every figure/table is regenerable from analysis/ + data/.
- Cite real identifiers (DOIs, accessions); never recalled values.
- Keep AGENTS.md == CLAUDE.md (same content, two filenames).
- **When a review/audit finds a gap — a missing proof, an unverified hypothesis, an
  unclosed (H1)-style condition — default to fixing the root cause, not to stating the
  gap more clearly.** A scope caveat ("this doesn't cover case X yet") is a fallback for
  when the real fix is out of scope for the current pass, not the first move. Example
  that set this rule: the 2026-07-28 coherence review flagged (H1) as unclosed for real
  softmax attention; the fast fix was a disclaimer sentence at the top of §4.5, and the
  user held that edit specifically to work on closing (H1) itself instead. Ask before
  falling back to a disclaimer if closing the root cause looks reachable.

## Token efficiency
lean-ctx has been **uninstalled**. Use native tools with these habits:
- **Read narrow**: `Read` with `offset`/`limit` for the section you need, not whole files. After
  an `Edit`, trust the harness's file-state tracking — don't re-read to verify.
- **Search, don't dump**: `Grep` with `-l` (names) or `-c` (counts) to locate; add `-n` + a small
  `head` only when you need lines. Use `Glob` to find files.
- **Filter shell output**: `git diff --stat` / `--name-only` / `--oneline` / `-p <path>` (never
  bare `git diff`); pipe `| head` / `| wc -l`; `grep -c`; `jq '.field'`; `du -sh`. Prefer
  `--quiet`/`--short`; avoid commands that print megabytes.
- **Offload big reads to subagents**: for search/review across many files, spawn **Explore** or a
  general-purpose agent — it reads in its own context and returns only the conclusion; the bulk
  never enters the main window.
- **Prune the thread**: `/compact` when it grows; keep durable facts in `NUCLEO.md` so they aren't
  re-derived.
- If you want an auditable helper later, prefer scoped open-source tools that **don't wrap the
  shell or proxy API traffic** (e.g. Serena/LSP for code, ast-grep, repomix) — never a global
  shell interceptor.

## Connectors (MCP)
See .mcp.json — project-scoped MCP servers auto-load in Claude Code.
Add more with:  claude mcp add <name> --scope project -- <command>

## Design System
Always read DESIGN.md before making any visual or UI decisions in `artifacts/web/`.
Font choices, colors, and aesthetic direction for the labs and book are defined
there — the paper itself (`manuscript/paper.md`/`artifacts/paper.pdf`) is explicitly
out of scope for DESIGN.md and keeps its own existing typesetting. Do not deviate
from DESIGN.md without explicit user approval. In QA mode, flag any lab HTML that
still uses the old `-apple-system` font stack or a rust-only color scheme instead of
the 3-accent system.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- For codebase questions, first run `graphify query "<question>"` when graphify-out/graph.json exists. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).

## Coq Interactive (WASM)

The `artifacts/web/coq/` directory contains an interactive Coq environment running in the browser via **jsCoq** (Coq compiled to WebAssembly).

### Dependency-free WASM path (recommended)

No native `coqc` or `opam` installation required. The WASM bundle is regenerable
via `./analysis/build_all.sh` (or the `build_coq_web.py` step alone) — it is
gitignored, not committed, so it must be built once before serving locally:

```bash
# Just serve the artifacts/web/coq/ directory
cd artifacts/web/coq && python3 -m http.server 8080
# Open http://localhost:8080
```

Or use the project's build script (which handles the jsCoq npm dependencies):

```bash
./analysis/build_all.sh --skip-coq-web  # skip Coq (faster)
./analysis/build_all.sh  # includes Coq (requires Node/npm for jsCoq)
```

The `build_coq_web.py` script:
1. Runs `npm install` in `analysis/` (installs jsCoq ~140MB)
2. Compiles `.v` files from `coq/theories/` to jsCoq format
3. Outputs to `artifacts/web/coq/`

### Native Coq path (optional, for development)

If you want to verify proofs natively before browser testing:

```bash
# Requires opam + coq (Coq 8.17+)
cd coq && ./check.sh theories/MyTheorem.v
```

The WASM bundle in `artifacts/web/coq/` is the **canonical artifact** — it works offline, requires no native toolchain, and is what readers interact with. Native `coqc` is only for author-time proof development.

### Coq verification table

The detailed Coq verification table (formerly §6.4 of paper.md) now lives in
`sources/coq-verification-table.md`. Per STYLE_GUIDE.md §VIII (no internal file
paths in finished prose), §6.4 carries only the compact symbol summary (⊢/◐/∅)
itself — no path to the source file in the paper's own text.
