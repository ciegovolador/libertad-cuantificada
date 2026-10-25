#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

echo "============================================"
echo "  Libertad — lab test suite runner"
echo "============================================"
echo ""

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'
pass=0
fail=0
# The project venv (build_all.sh / CONTRIBUTING.md) when it exists; plain python3 otherwise.
PY=python3
[ -x .venv/bin/python ] && PY=.venv/bin/python

run_suite() {
    local label="$1" ; shift
    echo "── $label ──────────────────────────────"
    if "$@" 2>&1; then
        echo -e "${GREEN}✓ $label passed${NC}"
        pass=$((pass+1))  # ((pass++)) returns 1 when pass is 0 and kills the script under set -e
    else
        echo -e "${RED}✗ $label FAILED${NC}"
        fail=$((fail+1))
    fi
    echo ""
}

run_suite "HTML structural tests" "$PY" -m pytest tests/test_lab_html.py -q --tb=line
run_suite "JS logic tests"              "$PY" -m pytest tests/test_lab_js_logic.py -q --tb=line
run_suite "Nav layer tests"             "$PY" -m pytest tests/test_nav.py -q --tb=line

echo "============================================"
if [ "$fail" -eq 0 ]; then
    echo -e "${GREEN}All $pass suite(s) passed.${NC}"
else
    echo -e "${RED}$fail suite(s) failed, $pass passed.${NC}"
fi
echo "============================================"
exit "$fail"
