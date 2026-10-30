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
SEPARATOR = re.compile(r"\|?\s*:?-{1,}:?\s*(\|\s*:?-{1,}:?\s*)*\|?")
FENCE = re.compile(r"^\s{0,3}(```|~~~)")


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


def _normalise(line: str) -> str | None:
    """La fila tal como la ve GFM, o None si no puede ser fila de tabla.

    Quita hasta tres espacios de indentacion (GFM los permite) y los `>` de blockquote.
    La primera version exigia `line.startswith("|")` en la columna cero, y por eso no veia
    NI la tabla indentada de `sources/cuadro-comparativo-teorias.md` NI la tabla dentro de
    un blockquote de `manuscript/paper.md` — dos tablas enteras invisibles a una guarda
    escrita para tablas.
    """
    stripped = line.lstrip()
    if len(line) - len(stripped) > 3 and not stripped.startswith(">"):
        return None
    while stripped.startswith(">"):
        stripped = stripped[1:].lstrip()
    return stripped if stripped.startswith("|") else None


def cell_count(row: str) -> int:
    """Las CELDAS que GFM ve, no los pipes.

    El defecto que la version por pipes no podia ver: una fila con un `|` interno de mas
    **y** sin `|` de cierre tiene el mismo numero de pipes que la cabecera y una celda de
    mas, y GFM **descarta** la sobrante en silencio. Paso en `coq/TEST_SUMMARY.md` filas
    69/94/95/96 y en `sources/coq-verification-table.md` 36/38; la celda perdida de la 69
    era la atribucion de arte previo de `Proposicion21RuidoPositividad.v`.
    """
    parts = UNESCAPED_PIPE.split(row)
    if parts and not parts[0].strip():
        parts = parts[1:]
    if parts and not parts[-1].strip():
        parts = parts[:-1]
    return len(parts)


def broken_rows(text: str) -> list[tuple[int, int, int]]:
    """(linea 1-based, celdas de la fila, celdas de la cabecera) por cada desalineada.

    Una cabecera cuyo propio numero de celdas no coincide con el del separador se reporta
    ella misma: antes eso hacia que TODA fila correcta saliera marcada y la cabecera —la
    verdadera culpable— no apareciera nunca.
    """
    lines = text.split("\n")
    bad: list[tuple[int, int, int]] = []
    i, fenced = 0, False
    while i < len(lines):
        if FENCE.match(lines[i]):
            fenced = not fenced
            i += 1
            continue
        if fenced:
            i += 1
            continue
        head = _normalise(lines[i])
        nxt = _normalise(lines[i + 1]) if i + 1 < len(lines) else None
        if head is None or nxt is None or SEPARATOR.fullmatch(nxt.strip()) is None:
            i += 1
            continue
        width, sep_width = cell_count(head), cell_count(nxt)
        if width != sep_width:
            bad.append((i + 1, width, sep_width))
            width = sep_width
        j = i + 2
        while j < len(lines):
            if FENCE.match(lines[j]):
                break
            row = _normalise(lines[j])
            if row is None:
                # GFM ends a table only at a blank line or another block (heading, fence,
                # a blockquote boundary); any other line is RENDERED as a row of the table.
                # Breaking here hid ~200 rows of coq-verification-table.md behind one
                # wrapped row (found 2026-10-25), and a paper proof line rendered as a
                # table cell.
                stripped = lines[j].strip()
                inner = stripped.lstrip(">").strip()
                if not stripped or not inner or inner.startswith("#") or FENCE.match(inner):
                    break
                if stripped.startswith(">") != lines[i].lstrip().startswith(">"):
                    break
                bad.append((j + 1, 1, width))
                j += 1
                continue
            got = cell_count(row)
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
                f"Primeras: {bad[:3]} (línea, celdas de la fila, celdas de la cabecera). "
                "Escapá el `|` de la matemática como `\\vert`/`\\Vert`, o cerrá la fila con `|`."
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
        ("| a | b |\n|---|---|\n| $|x|$ | 2 |\n", 1),  # el defecto del paper
        ("| a | b |\n|---|---|\n| $\\vert x\\vert$ | 2 |\n", 0),  # su correccion
        ("| a | b |\n|---|---|\n| 1 |\n", 1),  # celda faltante
        # Las cuatro que la version por PIPES no veia:
        ("| a | b |\n|---|---|\n| 1 | 2 | 3\n", 1),  # celda de MAS, mismos pipes
        ("   | a | b |\n   |---|---|\n   | 1 | 2 | 3\n", 1),  # tabla indentada
        ("> | a | b |\n> |---|---|\n> | 1 | 2 |\n", 0),  # tabla en blockquote
        ("```\n| a | b |\n|---|---|\n| $|x|$ | 2 |\n```\n", 0),  # dentro de un fence
        ("| $|x|$ | b |\n|---|---|\n| 1 | 2 |\n", 1),  # la CABECERA es la rota
        ("| a | b |\n|---|---|\n| 1 | 2 |\nsigue la fila\n| 3 | 4 |\n", 1),  # linea sin pipe DENTRO
        ("| a | b |\n|---|---|\n| 1 | 2 |\n\nparrafo\n", 0),  # tras linea en blanco: no
        ("> | a | b |\n> |---|---|\n> | 1 | 2 |\n> *(Dem.)*\n", 1),  # el caso del paper
        ("> | a | b |\n> |---|---|\n> | 1 | 2 |\n>\n> *(Dem.)*\n", 0),  # su correccion
    ],
)
def test_detector_is_not_vacuous(table, expected):
    assert len(broken_rows(table)) == expected


def test_cell_count_is_not_a_pipe_count():
    """La distincion que hizo falta: mismos pipes, distinta cantidad de celdas."""
    assert cell_count("| a | b |") == 2
    assert cell_count("| a | b | c") == 3  # mismos 3 pipes que la anterior
    assert cell_count("| $\\vert x\\vert$ | b |") == 2
