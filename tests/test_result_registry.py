"""El registro de IDs estables no puede desincronizarse del paper.

Contexto: `manuscript/result-ids.json` separa el ID estable de un resultado (slug
derivado del contenido) de su etiqueta de display (el número, mutable). Ese
desacoplamiento sólo sirve si el registro se mantiene al día: si alguien agrega,
renombra o renumera un resultado en `paper.md` y el registro no lo refleja, las citas por
ID quedan colgando y volvemos al problema que el registro existe para resolver.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAPER = ROOT / "manuscript" / "paper.md"
REGISTRY = ROOT / "manuscript" / "result-ids.json"
BUILDER = ROOT / "analysis" / "build_result_registry.py"

DECL = re.compile(
    r"^> \*\*(Definición|Proposición|Teorema|Lema|Corolario|Observación) "
    r"([0-9]+[a-z]*)", re.M)


def _registry():
    return json.loads(REGISTRY.read_text(encoding="utf-8"))


def test_registry_is_up_to_date():
    """Regenerar el registro no debe producir cambios."""
    res = subprocess.run(
        [sys.executable, str(BUILDER), "--check"],
        capture_output=True, text=True)
    assert res.returncode == 0, res.stdout + res.stderr


def test_every_paper_result_has_a_stable_id():
    declared = {f"{k} {n}" for k, n in DECL.findall(PAPER.read_text(encoding="utf-8"))}
    registered = {e["display"] for e in _registry()["results"]}
    missing = declared - registered
    assert not missing, f"resultados en paper.md sin ID estable: {sorted(missing)}"


def test_ids_are_unique_and_stable_shaped():
    entries = _registry()["results"]
    ids = [e["id"] for e in entries]
    assert len(ids) == len(set(ids)), "IDs duplicados en el registro"
    for e in entries:
        assert re.fullmatch(r"[a-z]+(-[a-z0-9]+)+", e["id"]), f"ID mal formado: {e['id']}"


def test_ids_do_not_embed_another_results_number():
    """Un ID que cita el número de OTRO resultado reintroduce el acoplamiento.

    Es exactamente lo que el registro existe para romper: si ese otro resultado se
    renumera, el ID queda engañoso. Hay tres títulos así en el paper; van por OVERRIDES.
    """
    offenders = [
        e["id"] for e in _registry()["results"]
        if re.search(r"(proposicion|teorema|observacion|corolario|lema|definicion)-?[0-9]",
                     e["id"])
    ]
    assert not offenders, f"IDs que embeben el número de otro resultado: {offenders}"
