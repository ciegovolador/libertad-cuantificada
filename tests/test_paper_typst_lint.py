"""Cheap lint for the one Pandoc->Typst failure mode that broke the PDF build on
2026-09-12: an UNBALANCED square bracket inside an inline math span inside a
pipe-table cell (`$\\tau\\in(0,1]$`, a half-open interval).  Pandoc escapes the
lone `]` as `\\]`, which is not a valid escape inside Typst math, so the bracket
closes the table cell instead and the rest of the document is parsed as math
(615 errors from one character).  Balanced brackets (`$\\mathcal{F}[q]$`) and
prose outside tables are fine.  Fix at the source: write `0<\\tau\\le1`, or move
the bracket out of math.  The full build is on-demand (see CLAUDE.md); this guard
is what makes the failure visible without running it."""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAPER = ROOT / "manuscript" / "paper.md"

MATH = re.compile(r"\$([^$]+)\$")


def _offenders(text: str) -> list[tuple[int, str]]:
    out = []
    for lineno, line in enumerate(text.splitlines(), 1):
        if not line.startswith("| "):
            continue
        for m in MATH.finditer(line):
            body = m.group(1)
            if body.count("[") != body.count("]"):
                out.append((lineno, body[:60]))
    return out


def test_no_bracket_delimited_math_in_table_cells():
    bad = _offenders(PAPER.read_text(encoding="utf-8"))
    assert not bad, (
        f"math spans in table cells ending/starting with a bracket break the Typst build: {bad}"
    )


def test_lint_is_not_vacuous():
    assert _offenders("| a | $\\tau\\in(0,1]$ |\n") == [(1, "\\tau\\in(0,1]")]
    assert _offenders("| a | $[0,1)$ |\n")
    assert not _offenders("| a | $[1,2]$ |\n")
    assert not _offenders("prose $\\tau\\in(0,1]$ outside a table\n")
    assert not _offenders("| a | $\\mathcal{F}[q]$ |\n")
