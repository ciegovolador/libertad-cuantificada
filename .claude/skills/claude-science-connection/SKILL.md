---
name: claude-science-connection
description: Connect Claude Code (terminal/IDE) and Claude Science (web) via the cc-science-sync bridge. Covers host access setup, git sync, and troubleshooting.
---

# Claude Science Connection

Bridge between Claude Code (terminal/IDE) and Claude Science (web). Both operate on the same files; **git is the source of truth**.

## Quick Start

1. **In Claude Science (web):** Grant host access to this folder or use git remote
**Project rule: never commit or push unless the user asks in that turn.** The pushes below are
what a sync looks like once the user has asked for one, not a routine.

2. **In Claude Code (terminal):** Always `git pull` before work; `git push` after, when the user asks
3. **In Claude Science:** Always `/git pull` at start of session, `/git push` after, when the user asks

## Connection Methods

### Method A: Direct Host Access (Fast)

If Claude Science and Claude Code are on the same machine:

1. In Claude Science: Settings → Host Access → Grant read-write to `/home/m/Documents/lab/libertad/`
2. In Claude Science: `/sync pull` to fetch latest
3. Work: Edit, run scripts, generate artifacts
4. In Claude Science, when the user asks: `/git push` to sync back

**Pros:** Instant file sync, no manual copy step  
**Cons:** Requires local Claude Science or network filesystem access

### Method B: Git Remote Sync

If direct filesystem access unavailable:

1. In Claude Science: `/git clone https://github.com/ciegovolador/libertad.git` (or whichever remote)
2. Before work in Claude Code: `git pull`
3. Work on manuscript/analysis in Claude Code
4. After work, when the user asks: `git commit && git push`
5. In Claude Science: `/git pull` to fetch, then generate artifacts
6. In Claude Science, when the user asks: `/git push` (or download artifacts manually)
7. Back in Claude Code: `git pull` to sync

**Pros:** Works over the internet, standard git workflow  
**Cons:** Requires manual sync discipline

## Shared Files & Directories

| Path | Purpose | Writable by | Notes |
|------|---------|-------------|-------|
| `manuscript/` | Paper source | Both | Markdown; the PDF is built only on request (don't commit it) |
| `analysis/` | Analysis scripts | Both | Python/R; generate `data/` and `artifacts/` |
| `data/raw/` | Raw input data | Claude Code only | Gitignored; keep provenance notes elsewhere |
| `artifacts/` | Generated figures, tables, reports | Both | Output of Claude Science; commit these |
| `.claude/skills/` | Portable skills | Claude Code (primary) | Auto-loaded in IDE; documented-only in Claude Science |
| `CLAUDE.md` / `AGENTS.md` | Project conventions | Claude Code | Both tools read this; stay in sync |
| `.mcp.json` | MCP server config | Claude Code | Enables filesystem access |

## Daily Workflow

### Starting a Session (Claude Code)
```bash
cd /home/m/Documents/lab/libertad
git pull   # fetch any changes from Claude Science
git status # verify your workspace

# Edit files
vim manuscript/paper.md
python analysis/build_web.py
```

### Starting a Session (Claude Science)
```
/git pull  # fetch any changes from Claude Code

# Generate figures/tables
/run-analysis ...
/save-plot artifacts/my-figure.png
```

### Ending a Session (Claude Code)
Commit and push only when the user asks for it in that turn (CLAUDE.md, «No commit without explicit
ask»). Then stage the files you changed **by name**, never `git add -A`: the tree holds other
sessions' untracked files, and one commit would sweep them in.
```bash
git add <the files you changed>
git commit -m "describe what changed"
git push   # send to Claude Science (only when the user asks)
```

### Ending a Session (Claude Science)
```
/git commit -m "analysis: generated new figures"
/git push   # send to Claude Code (only when the user asks)
```

## Validation

Check that the bridge is properly set up:

```bash
# In Claude Code terminal:
scripts/check-bridge.sh
```

This verifies:
- `.mcp.json` is present and valid
- `.claude/skills/` is populated
- `CLAUDE.md` ≈ `AGENTS.md`
- Git remote is configured
- `manuscript/`, `analysis/`, `artifacts/`, `data/` directories exist

## Troubleshooting

### Host Access Not Working

**Problem:** Claude Science says "Permission denied" or "Cannot read /home/m/..."

**Solutions:**
1. Check permissions: `ls -ld /home/m/Documents/lab/libertad/` (should be readable)
2. Reload Claude Science (browser refresh or restart)
3. Re-grant permissions in Claude Science settings
4. Fall back to Method B (git remote sync)

### Files Out of Sync

**Problem:** Claude Code has newer changes than Claude Science, or vice versa

**Solution:**
1. In **Claude Code**: `git status` → what changed?
2. In **Claude Science**: `/git status` → what changed?
3. Decide: who has the "real" version?
4. In Claude Code, when the user asks: `git pull && git push` to sync
5. In Claude Science: `/git pull` to fetch
6. Or manually copy files and commit on both sides

### Merge Conflicts

**Problem:** Both Claude Code and Claude Science edited the same file

**Solution (in Claude Code):**
```bash
git pull  # shows conflict markers
# Edit the file to resolve conflicts
git add resolved-file.md
git commit -m "merge: resolved conflict in resolved-file.md"
git push
```

Then in Claude Science: `/git pull` to see the resolved version.

### Claude Science Can't Find a Script or Data File

**Problem:** `/run-analysis script.py` fails with "file not found"

**Solutions:**
1. Verify file exists: `ls /home/m/Documents/lab/libertad/analysis/script.py`
2. In Claude Science: `/git pull` to fetch latest
3. Check that host access is granted (or use git clone instead)
4. Verify the path is correct (Claude Science may have a different working directory)

## Pro Tips

1. **Always pull before work.** This avoids merge conflicts: `git pull` (Claude Code) or `/git pull` (Claude Science)
2. **Commit early, push often.** Don't let changes pile up.
3. **Use descriptive commit messages.** Helps both tools understand what changed: `git commit -m "analysis: fixed typo in Figure 3 caption"` instead of `git commit -m "fix"`
4. **Regenerate artifacts from scripts.** Don't hand-edit `.png` or `.csv` files in artifacts/; regenerate them from `analysis/` so they're auditable.
5. **Keep `data/raw/` on Claude Code side.** It's gitignored, so download raw datasets only in the terminal.

## Reference

- **Full docs:** `.claude/docs/CLAUDE_SCIENCE_CONNECTION.md`
- **Bridge tool:** `cc-science-sync/` (scaffolding tool, not committed to git)
- **Project conventions:** `CLAUDE.md` and `AGENTS.md`
- **MCP config:** `.mcp.json` (filesystem access for Claude Code)
