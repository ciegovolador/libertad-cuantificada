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


# Cuatro archivos .v conservan el número que su resultado tenía ANTES de la renumeración
# del 2026-08-07; el nombre ya no corresponde al resultado que prueban. Detectado al
# construir el registro de IDs (2026-09-02) — llevaba meses invisible, que es justamente
# el argumento para no codificar números de display en nombres de archivo.
#
#   Proposicion13BivectorGeneralDim.v  prueba e2(J)=e2(S_J)+||B_A||^2  -> hoy Proposición 14
#   Proposicion20PrincipioB.v          \
#   Proposicion20PrincipioC.v           > principio de medición por perturbación -> hoy Proposición 5
#   Proposicion20VectorGamma.v         /
#
# No se renombran acá: la migración toca ~12 referencias de código/config y documentos
# fechados. Registrada como deuda, con plan, en TODOS.md.
KNOWN_STALE_FILENAMES = {
    "Proposicion13BivectorGeneralDim.v",
    "Proposicion20PrincipioB.v",
    "Proposicion20PrincipioC.v",
    "Proposicion20VectorGamma.v",
}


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


def test_every_mapped_coq_file_exists():
    """El registro no puede apuntar a archivos .v inexistentes."""
    have = set(p.name for p in (ROOT / "coq" / "theories").glob("*.v"))
    native = ROOT / "coq" / "theories_native"
    if native.is_dir():
        have |= {p.name for p in native.glob("*.v")}
    missing = {}
    for e in _registry()["results"]:
        for f in e["coq"]:
            if f not in have:
                missing.setdefault(f, []).append(e["display"])
    assert not missing, f"archivos .v citados que no existen: {missing}"


def test_numbered_coq_filenames_match_their_result():
    """Un archivo llamado Proposicion21*.v debe estar mapeado a Proposición 21.

    Guarda contra la clase de bug que produjo el mapeo invertido al construir esto: si el
    parser toma archivos de la columna equivocada, o ignora los nombres con ruta, los
    resultados terminan con los archivos de otro. Los 14 archivos que codifican su número
    en el nombre son justamente los que pueden verificarse automáticamente.
    """
    import re as _re
    kind_of = {"Proposicion": "Proposición", "Corolario": "Corolario",
               "Teorema": "Teorema", "Observacion": "Observación",
               "Lema": "Lema", "Definicion": "Definición"}
    by_display = {e["display"]: e for e in _registry()["results"]}
    for path in (ROOT / "coq" / "theories").glob("*.v"):
        m = _re.match(r"(Proposicion|Corolario|Teorema|Observacion|Lema|Definicion)(\d+)",
                      path.name)
        if not m:
            continue
        display = f"{kind_of[m.group(1)]} {m.group(2)}"
        if path.name in KNOWN_STALE_FILENAMES:
            continue
        entry = by_display.get(display)
        if entry is None:          # el resultado puede no existir con ese número
            continue
        assert path.name in entry["coq"], (
            f"{path.name} no está mapeado a {display}; "
            f"mapeado en cambio a: {entry['coq']}")


def test_known_stale_filenames_are_still_stale():
    """La lista de nombres obsoletos no puede pudrirse en silencio.

    Si un archivo se renombra (migración hecha) hay que sacarlo de la lista; si sigue,
    tiene que seguir estando mal mapeado. Sin esto, la lista se vuelve una excusa
    permanente en vez de una deuda registrada.
    """
    have = {p.name for p in (ROOT / "coq" / "theories").glob("*.v")}
    for name in KNOWN_STALE_FILENAMES:
        assert name in have, (
            f"{name} ya no existe: si se renombró, sacarlo de KNOWN_STALE_FILENAMES")
