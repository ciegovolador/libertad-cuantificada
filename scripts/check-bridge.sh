#!/usr/bin/env bash
# ============================================================================
# check-bridge.sh — validate that the Claude Code <-> Claude Science bridge
# is properly set up. Checks directories, git config, MCP servers, etc.
#
# Usage:  ./scripts/check-bridge.sh
# ============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

PASS=0
WARN=0
FAIL=0

pass() { echo "  ✓ $*"; PASS=$((PASS+1)); }
warn() { echo "  ⚠ $*"; WARN=$((WARN+1)); }
fail() { echo "  ✗ $*"; FAIL=$((FAIL+1)); }

echo "Checking Claude Code <-> Claude Science bridge setup..."
echo

# ============================================================================
# 1. Directory structure
# ============================================================================
echo "1. Directory Structure"
if [ -d manuscript ]; then pass "manuscript/ exists"; else fail "manuscript/ missing"; fi
if [ -d analysis ]; then pass "analysis/ exists"; else fail "analysis/ missing"; fi
if [ -d data ]; then pass "data/ exists"; else fail "data/ missing"; fi
if [ -d artifacts ]; then pass "artifacts/ exists"; else fail "artifacts/ missing"; fi
if [ -d .claude/skills ]; then pass ".claude/skills/ exists"; else fail ".claude/skills/ missing"; fi
echo

# ============================================================================
# 2. Bridge configuration files
# ============================================================================
echo "2. Bridge Configuration Files"

if [ -f CLAUDE.md ]; then
  pass "CLAUDE.md exists"
  grep -q "Shared substrate between" CLAUDE.md && pass "  CLAUDE.md has bridge header" || warn "  CLAUDE.md header not found"
else
  fail "CLAUDE.md missing"
fi

if [ -f AGENTS.md ]; then
  pass "AGENTS.md exists"
  if cmp -s CLAUDE.md AGENTS.md 2>/dev/null; then
    pass "  AGENTS.md == CLAUDE.md (mirrors correctly)"
  else
    warn "  AGENTS.md differs from CLAUDE.md (should mirror each other)"
  fi
else
  fail "AGENTS.md missing"
fi

if [ -f .mcp.json ]; then
  pass ".mcp.json exists"
  if grep -q "filesystem" .mcp.json; then
    pass "  filesystem MCP server configured"
  else
    warn "  filesystem MCP server not found in .mcp.json"
  fi
else
  fail ".mcp.json missing"
fi

echo

# ============================================================================
# 3. Git configuration
# ============================================================================
echo "3. Git Configuration"

if [ -d .git ]; then
  pass ".git/ directory present"

  if git rev-parse --git-dir > /dev/null 2>&1; then
    pass "  git repo is valid"
  else
    fail "  git repo is corrupted"
  fi

  if git remote -v | grep -q "origin"; then
    pass "  git remote 'origin' is configured:"
    git remote -v | grep "origin" | head -2 | sed 's/^/    /'
  else
    warn "  git remote 'origin' not configured (run: git remote add origin <url>)"
  fi

  BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown")
  if [ "$BRANCH" = "main" ] || [ "$BRANCH" = "master" ]; then
    pass "  branch: $BRANCH"
  else
    warn "  branch: $BRANCH (expected main or master)"
  fi
else
  fail ".git/ directory missing"
fi
echo

# ============================================================================
# 4. Skills
# ============================================================================
echo "4. Skills"

SKILL_COUNT=0
if [ -d .claude/skills ]; then
  for skill_dir in .claude/skills/*/; do
    if [ -f "$skill_dir/SKILL.md" ]; then
      skill_name=$(basename "$skill_dir")
      pass "$skill_name/SKILL.md exists"
      SKILL_COUNT=$((SKILL_COUNT+1))
    fi
  done

  if [ $SKILL_COUNT -eq 0 ]; then
    fail "  no SKILL.md files found (expected at least one)"
  else
    pass "  ($SKILL_COUNT skills found)"
  fi
fi
echo

# ============================================================================
# 5. Documentation
# ============================================================================
echo "5. Documentation"

if [ -f .claude/docs/CLAUDE_SCIENCE_CONNECTION.md ]; then
  pass ".claude/docs/CLAUDE_SCIENCE_CONNECTION.md exists"
else
  warn ".claude/docs/CLAUDE_SCIENCE_CONNECTION.md missing (run: /claude-science-connection)"
fi

if [ -f scripts/sync.md ]; then
  pass "scripts/sync.md (sync runbook) exists"
else
  warn "scripts/sync.md missing"
fi
echo

# ============================================================================
# 6. Summary
# ============================================================================
TOTAL=$((PASS + WARN + FAIL))
echo "Summary: $PASS passed, $WARN warnings, $FAIL failures"
echo

if [ $FAIL -eq 0 ]; then
  if [ $WARN -eq 0 ]; then
    echo "✓ Bridge is fully configured and ready!"
    echo
    echo "Next steps:"
    echo "  1. In Claude Science (web): grant host access to $ROOT"
    echo "  2. Or use git remote: git remote -v"
    echo "  3. Start coding: edit manuscript/ + analysis/"
    echo "  4. Commit and push: git commit -a && git push"
    exit 0
  else
    echo "⚠ Bridge is mostly set up, but review the warnings above."
    echo
    echo "Recommended fixes:"
    [ ! -f .claude/docs/CLAUDE_SCIENCE_CONNECTION.md ] && echo "  - Run: /claude-science-connection (or create the docs file)"
    [ -z "$(git remote -v | grep origin)" ] && echo "  - Add git remote: git remote add origin <url>"
    exit 0
  fi
else
  echo "✗ Bridge setup incomplete. Fix the failures above."
  echo
  echo "Common fixes:"
  echo "  - Create missing directories: mkdir -p manuscript analysis data artifacts"
  echo "  - Initialize git: git init"
  echo "  - Run cc-science-sync: ./cc-science-sync/init-bridge.sh . --name 'my project'"
  exit 1
fi
