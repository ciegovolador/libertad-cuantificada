"""Guard for analysis/loss_audit.py -- the tool must be non-vacuous.

A loss audit that never fires reads exactly like a clean tree. Each test here
injects a defect the project has ACTUALLY suffered and asserts the tool reports
it, plus the two false positives that made earlier hand-rolled audits useless.
"""

import importlib.util
import pathlib

import pytest

SPEC = importlib.util.spec_from_file_location(
    "loss_audit", pathlib.Path(__file__).resolve().parents[1] / "analysis" / "loss_audit.py"
)
la = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(la)

PARA = (
    "El teorema vale bajo una rama local de equilibrios rapidos alrededor del "
    "estacionario. La version global es falsa en un entorno abierto de parametros, "
    "no en un punto aislado del espacio. Tres regimenes la cierran para un solo "
    "jugador y ninguno trata el mapa acoplado de dos jugadores."
)


def test_detects_a_deleted_sentence():
    """Non-vacuity: the whole point of the tool."""
    new = PARA.replace(
        "La version global es falsa en un entorno abierto de parametros, "
        "no en un punto aislado del espacio. ",
        "",
    )
    lost = la.lost_chunks(PARA, new, {})
    assert len(lost) == 1
    assert "version global es falsa" in lost[0]


def test_detects_a_truncated_paragraph_tail():
    """The documented sed -n 'N,Mp' bug: the tail vanishes, silently."""
    new = PARA[: PARA.index("Tres regimenes")]
    lost = la.lost_chunks(PARA, new, {})
    assert any("Tres regimenes" in c for c in lost)


def test_reflow_is_not_loss():
    """A line diff called this 95 false positives; windows must not."""
    reflowed = PARA.replace(" ", "\n", 12)
    assert la.lost_chunks(PARA, reflowed, {}) == []


def test_reordering_is_not_loss():
    sentences = [s.strip() for s in PARA.split(". ") if s.strip()]
    assert la.lost_chunks(PARA, ". ".join(reversed(sentences)), {}) == []


def test_declared_rename_is_not_loss():
    old = "Bajo (H1) el teorema vale, y (H1) global es falsa en un abierto de parametros."
    new = (
        "Bajo la estabilidad rapida el teorema vale, y la estabilidad rapida "
        "global es falsa en un abierto de parametros."
    )
    assert la.lost_chunks(old, new, {"(H1)": "la estabilidad rapida"}) == []


def test_a_rename_inside_a_long_sentence_is_NOT_reported():
    """DOCUMENTED LIMIT, not a bug -- and the reason this tool is not a change audit.

    The question asked is "did a claim disappear", not "did text change". A rename
    inside a long sentence leaves other 8-word windows intact, so it passes even
    undeclared. Anything that must detect CHANGE needs a diff, not this. The limit
    is pinned here so nobody later reads a clean audit as "nothing was altered".
    """
    old = "Bajo (H1) el teorema vale, y (H1) global es falsa en un abierto de parametros."
    new = (
        "Bajo la estabilidad rapida el teorema vale, y la estabilidad rapida "
        "global es falsa en un abierto de parametros."
    )
    assert la.lost_chunks(old, new, {}) == []


def test_a_rename_that_consumes_a_short_chunk_IS_reported():
    """The same rename in a chunk too short to have a surviving window does fire."""
    old = "La fila de (H4) queda refutada por el rayo."
    new = "La fila de la acotacion casi segura queda refutada por el rayo."
    assert la.lost_chunks(old, new, {}) != []
    assert la.lost_chunks(old, new, {"(H4)": "la acotacion casi segura"}) == []


def test_a_rename_does_not_hide_a_deletion_in_the_same_file():
    """The dangerous case: a real deletion riding along with a declared rename."""
    old = (
        "Bajo (H1) el teorema vale en la bola calculada. La version global es "
        "falsa en un entorno abierto de parametros, no en un punto aislado."
    )
    new = "Bajo la estabilidad rapida el teorema vale en la bola calculada."
    lost = la.lost_chunks(old, new, {"(H1)": "la estabilidad rapida"})
    assert any("entorno abierto" in c for c in lost)


@pytest.mark.parametrize("prose", [True, False])
def test_code_files_chunk_by_line(prose):
    old = "(* la estabilidad rapida se cierra aqui, con su constante explicita *)\nLemma foo : True.\n"
    assert la.lost_chunks(old, old, {}, prose=prose) == []
