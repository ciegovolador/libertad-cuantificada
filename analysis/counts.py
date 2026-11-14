#!/usr/bin/env python3
"""Counts burned in at build time: every number that describes the tree is computed, never typed.

2026-11-06 (author: «me cansé de los problemas de conteo»): the native block went from 46 to 45 and
the hand-typed «46» had to be hunted in five places of the README, CLAUDE.md and the paper; the day
before, the README still said 237 WASM theories for 242. A guard per number found the drift after
the fact. Here the number is a template value instead:

    Verificación formal en Coq (WASM): <!--#wasm_theories-->242<!--/#--> teorías

The comment is invisible when GitHub or pandoc render the file, so the raw text keeps a readable
number; this script rewrites the number between the markers from `VALUES`, and the build runs it
first (`analysis/build_all.sh`, and in memory in `analysis/build_pdf_typst.py`).

    python3 analysis/counts.py          # rewrite every marker in DOCS
    python3 analysis/counts.py --check  # fail if a marker is stale or names an unknown value
"""
from __future__ import annotations

import json
import re
import sys
from collections.abc import Callable
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
PAPER = ROOT / "manuscript" / "paper.md"
MARKER = re.compile(r"<!--#([a-z_]+)-->(.*?)<!--/#-->", re.S)

DOCS = [
    PAPER,
    ROOT / "README.md",
    ROOT / "CLAUDE.md",
    ROOT / "AGENTS.md",
    ROOT / "CONTRIBUTING.md",
    ROOT / "coq" / "README.md",
    ROOT / "manuscript" / "GUIA_DE_LECTURA.md",
    ROOT / "ERRATA.md",
]

# Formats that cannot hold an HTML comment (YAML, JSON): the count is a phrase this script rewrites and
# checks. CITATION.cff and .zenodo.json said «nueve» by hand while every marker was current, and would
# have gone stale with the tenth volume (2026-11-12).
PLAIN = [ROOT / "CITATION.cff", ROOT / ".zenodo.json"]


def _theories(block: str) -> list[Path]:
    return sorted((ROOT / "coq" / block).glob("*.v"))


def _lines(block: str) -> int:
    return sum(len(p.read_text(encoding="utf-8").splitlines()) for p in _theories(block))


def _ledger_glyphs() -> list[str]:
    """The mark of every Apéndice O row, read as tests/test_coq_table_drift.py reads them."""
    lines = PAPER.read_text(encoding="utf-8").splitlines()
    start = next(i for i, ln in enumerate(lines) if "partición sobre los resultados numerados" in ln)
    glyphs = []
    for line in lines[start:]:
        s = line.strip()
        if s.startswith("|") and "---" not in s:
            if not s.startswith("| Resultado"):
                glyphs.append(s.split("|")[2].strip()[:1])
        elif glyphs and not s.startswith("|"):
            break
    return glyphs


def _bundle_theories() -> int:
    """`ALL_THEORIES` in analysis/build_coq_web.py: the theories the browser bundle ships."""
    import ast

    src = (ROOT / "analysis" / "build_coq_web.py").read_text(encoding="utf-8")
    m = re.search(r"ALL_THEORIES\s*=\s*(\[.*?\])", src, re.S)
    if m is None:
        raise ValueError("build_coq_web.py has no ALL_THEORIES list")
    return len(ast.literal_eval(m.group(1)))


def _registry() -> dict[str, Any]:
    data: dict[str, Any] = json.loads((ROOT / "manuscript" / "result-ids.json").read_text(encoding="utf-8"))
    return data


def _references() -> int:
    text = PAPER.read_text(encoding="utf-8")
    i = text.index("\n## Referencias")
    j = text.index("\n## ", i + 5)
    return sum(1 for ln in text[i:j].split("\n") if re.match(r"^\d+\. ", ln))


_ES = "cero uno dos tres cuatro cinco seis siete ocho nueve diez once doce trece catorce quince".split()
_EN = "zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen".split()


def _volumes() -> int:
    return len(list((ROOT / "manuscript").glob("volumen-*.md")))


VALUES: dict[str, Callable[[], int | str]] = {
    "wasm_theories": lambda: len(_theories("theories")),
    "wasm_lines": lambda: _lines("theories"),
    "native_theories": lambda: len(_theories("theories_native")),
    "native_lines": lambda: _lines("theories_native"),
    "hypothesis_files": lambda: sum(
        1 for f in _theories("theories") if re.search(r"^Hypothesis ", f.read_text(encoding="utf-8"), re.M)
    ),
    "ledger_rows": lambda: len(_ledger_glyphs()),
    "ledger_full": lambda: _ledger_glyphs().count("⊢"),
    "ledger_partial": lambda: _ledger_glyphs().count("◐"),
    "ledger_none": lambda: _ledger_glyphs().count("∅"),
    "numbered_results": lambda: len(_registry()["results"]),
    "volumes": lambda: len(list((ROOT / "manuscript").glob("volumen-*.md"))),
    "references": _references,
    "bundle_theories": _bundle_theories,
    # counts the prose writes in words (comité, ronda 3, 2026-11-07: «otros diez problemas» stood for
    # the eleven items of Apéndice N)
    "volumes_es": lambda: _ES[_volumes()],
    "volumes_en": lambda: _EN[_volumes()],
    "open_problems_es": lambda: _ES[len(_registry()["items"])],
}


def render(text: str, values: dict[str, int | str] | None = None) -> tuple[str, list[str]]:
    """Fill every marker; return (text, unknown names)."""
    values = values if values is not None else {k: f() for k, f in VALUES.items()}
    unknown: list[str] = []

    def fill(m: re.Match[str]) -> str:
        name = m.group(1)
        if name not in values:
            unknown.append(name)
            return m.group(0)
        return f"<!--#{name}-->{values[name]}<!--/#-->"

    return MARKER.sub(fill, text), unknown


def render_plain(text: str, values: dict[str, int | str] | None = None) -> str:
    """Rewrite «<number word> volúmenes» to the current count, for files without markers."""
    word = values["volumes_es"] if values is not None else VALUES["volumes_es"]()
    return re.sub(r"\b(?:" + "|".join(_ES[2:]) + r") volúmenes\b", f"{word} volúmenes", text)


def in_code(text: str) -> list[str]:
    """Markers inside a fenced block or an inline code span, where the comment renders literally."""
    code = re.findall(r"(?ms)^```.*?^```|`[^`\n]*`", text)
    return [m.group(1) for block in code for m in MARKER.finditer(block)]


def strip(text: str) -> str:
    """The text a reader sees: markers removed, numbers kept (for guards that parse prose)."""
    return MARKER.sub(lambda m: m.group(2), text)


def main() -> int:
    check = "--check" in sys.argv
    values = {k: f() for k, f in VALUES.items()}
    status = 0
    for path in DOCS:
        if not path.exists():
            continue
        text = path.read_text(encoding="utf-8")
        new, unknown = render(text, values)
        for name in in_code(text):
            print(f"{path.relative_to(ROOT)}: marcador «{name}» dentro de código, donde el comentario se ve")
            status = 1
        for name in unknown:
            print(f"{path.relative_to(ROOT)}: marcador desconocido «{name}»")
            status = 1
        if new != text:
            if check:
                print(f"{path.relative_to(ROOT)}: conteos desactualizados (correr analysis/counts.py)")
                status = 1
            else:
                path.write_text(new, encoding="utf-8")
                print(f"{path.relative_to(ROOT)}: conteos actualizados")
    for path in PLAIN:
        if not path.exists():
            continue
        text = path.read_text(encoding="utf-8")
        new = render_plain(text, values)
        if new != text:
            if check:
                print(f"{path.relative_to(ROOT)}: conteos desactualizados (correr analysis/counts.py)")
                status = 1
            else:
                path.write_text(new, encoding="utf-8")
                print(f"{path.relative_to(ROOT)}: conteos actualizados")
    return status


if __name__ == "__main__":
    raise SystemExit(main())
