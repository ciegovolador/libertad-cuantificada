"""Toda fila de toda tabla Markdown del repo renderiza con las columnas de su cabecera.

Por qué existe. El 2026-09-24/25, siete revisores independientes de alto esfuerzo leyeron
`manuscript/paper.md` entero buscando contradicciones y ninguno vio que **dieciocho filas
de nueve tablas estaban rotas**: un `|` sin escapar dentro de matemática —`$|\\lambda|=1$`—
parte la celda en tres, y la tabla que un árbitro mira primero (el ledger §6.4) era una de
las afectadas. Un `awk -F'|' '{print NF}'` lo encuentra en un segundo. La lección quedó
escrita ese día —«para integridad de formato, un chequeo determinista gana a cualquier
número de lectores cuidadosos»— y este archivo es esa lección hecha guarda, en vez de una
oración en un review que nadie vuelve a correr.

Al automatizarlo apareció lo que la pasada a mano no había mirado: el mismo defecto estaba
en `coq/TEST_SUMMARY.md` (60 filas) y en `sources/coq-verification-table.md` (45), es decir
en las dos tablas que **registran qué está demostrado**. Arreglar sólo el paper habría
dejado el defecto exactamente donde más caro sale — el mismo modo de fallo que
`retraction-must-reach-every-table`.

Alcance. Se saltea `review/` (superficie de otra sesión concurrente) y los artefactos
generados. Los reviews fechados de julio/agosto que siguen rotos están en
`known-broken-tables.txt` con su número de filas: son registro histórico, no prosa viva, y
el registro hace que **no puedan crecer** sin que esto falle. Una entrada que ya no
corresponde también falla, para que el registro no se vuelva folklore.
"""
from __future__ import annotations

import re
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
REGISTRY = ROOT / "tests" / "known-broken-tables.txt"

SKIP_DIRS = {".git", "node_modules", "graphify-out", "review"}
SKIP_PREFIXES = ("artifacts/web/",)

UNESCAPED_PIPE = re.compile(r"(?<!\\)\|")
SEPARATOR = re.compile(r"\|[ :|-]+\|?")


def _markdown_files() -> list[Path]:
    out = []
    for path in sorted(ROOT.rglob("*.md")):
        rel = path.relative_to(ROOT)
        if SKIP_DIRS & set(rel.parts):
            continue
        if str(rel).startswith(SKIP_PREFIXES):
            continue
        out.append(path)
    return out


def broken_rows(text: str) -> list[tuple[int, int, int]]:
    """(línea 1-based, pipes de la fila, pipes de la cabecera) por cada fila desalineada."""
    lines = text.split("\n")
    bad: list[tuple[int, int, int]] = []
    i = 0
    while i < len(lines):
        is_header = (
            lines[i].startswith("|")
            and i + 1 < len(lines)
            and SEPARATOR.fullmatch(lines[i + 1].strip()) is not None
        )
        if not is_header:
            i += 1
            continue
        width = len(UNESCAPED_PIPE.findall(lines[i]))
        j = i + 2
        while j < len(lines) and lines[j].startswith("|"):
            got = len(UNESCAPED_PIPE.findall(lines[j]))
            if got != width:
                bad.append((j + 1, got, width))
            j += 1
        i = j
    return bad


def _registry() -> dict[str, int]:
    known: dict[str, int] = {}
    for line in REGISTRY.read_text(encoding="utf-8").split("\n"):
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        path, _, count = line.partition(" ")
        known[path] = int(count)
    return known


def test_every_markdown_table_renders_with_its_header_columns():
    known = _registry()
    found = {}
    for path in _markdown_files():
        bad = broken_rows(path.read_text(encoding="utf-8", errors="replace"))
        if bad:
            found[str(path.relative_to(ROOT))] = bad

    problems = []
    for rel, bad in sorted(found.items()):
        allowed = known.get(rel)
        if allowed is None:
            problems.append(
                f"{rel}: {len(bad)} fila(s) rotas, ninguna reconocida. "
                f"Primeras: {bad[:3]} (línea, pipes de la fila, pipes de la cabecera). "
                "Escapá el `|` de la matemática como `\\vert`/`\\Vert`, o cerrá la celda."
            )
        elif len(bad) > allowed:
            problems.append(
                f"{rel}: {len(bad)} filas rotas, el registro reconoce {allowed}. "
                f"Nuevas desde {bad[allowed:][:3]}"
            )
        elif len(bad) < allowed:
            problems.append(
                f"{rel}: {len(bad)} filas rotas pero el registro dice {allowed} — "
                "bajá el número en tests/known-broken-tables.txt"
            )

    for rel, allowed in sorted(known.items()):
        if rel not in found:
            problems.append(
                f"{rel}: entrada obsoleta en tests/known-broken-tables.txt "
                f"({allowed} filas reconocidas, 0 rotas hoy) — borrala"
            )

    assert not problems, "Tablas Markdown rotas:\n  " + "\n  ".join(problems)


@pytest.mark.parametrize(
    "table,expected",
    [
        ("| a | b |\n|---|---|\n| 1 | 2 |\n", 0),
        ("| a | b |\n|---|---|\n| $|x|$ | 2 |\n", 1),        # el defecto real del paper
        ("| a | b |\n|---|---|\n| 1 |\n", 1),                 # celda faltante
        ("| a | b |\n|---|---|\n| $\\vert x\\vert$ | 2 |\n", 0),  # la corrección
    ],
)
def test_detector_is_not_vacuous(table, expected):
    assert len(broken_rows(table)) == expected
