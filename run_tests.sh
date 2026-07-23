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

run_suite() {
    local label="$1" ; shift
    echo "── $label ──────────────────────────────"
    if "$@" 2>&1; then
        echo -e "${GREEN}✓ $label passed${NC}"
        ((pass++))
    else
        echo -e "${RED}✗ $label FAILED${NC}"
        ((fail++))
    fi
    echo ""
}

run_suite "HTML structural tests (167)" python -m pytest tests/test_lab_html.py -q --tb=line
run_suite "JS logic tests (47)"         python -m pytest tests/test_lab_js_logic.py -q --tb=line
run_suite "Nav layer tests"             python -m pytest tests/test_nav.py -q --tb=line

echo "============================================"
if [ "$fail" -eq 0 ]; then
    echo -e "${GREEN}All $pass suite(s) passed.${NC}"
else
    echo -e "${RED}$fail suite(s) failed, $pass passed.${NC}"
fi
echo "============================================"
exit "$fail"
