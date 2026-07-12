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

## Token efficiency (native — replaces lean-ctx)
lean-ctx is **disabled** (security incident, 2026-07-03). **Override the global lean-ctx
preference: do not use `ctx_*` tools.** Get the same token savings with native tools + these habits:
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
