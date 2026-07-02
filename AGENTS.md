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

## Connectors (MCP)
See .mcp.json — project-scoped MCP servers auto-load in Claude Code.
Add more with:  claude mcp add <name> --scope project -- <command>
