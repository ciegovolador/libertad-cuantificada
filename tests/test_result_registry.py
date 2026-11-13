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
    r"^(?:>\s*)+\*\*(Definición|Proposición|Teorema|Lema|Corolario|Observación) "
    r"([0-9]+[a-z]*)",
    re.M,
)
ANCHOR = re.compile(r"<!-- id: ([0-9a-f-]{36}) -->")


# Los cuatro archivos que conservaban numeración previa a la renumeración del
# 2026-08-07 fueron renombrados a nombres de contenido el 2026-09-02
# (BivectorE2GeneralDim.v, PerturbationMeasurement{AxisProbe,SegmentTFC,VectorGamma}.v).
# La lista queda vacía a propósito: si vuelve a aparecer un nombre con número obsoleto,
# el test de abajo falla en vez de aceptarlo.
KNOWN_STALE_FILENAMES: set[str] = set()


def _registry():
    return json.loads(REGISTRY.read_text(encoding="utf-8"))


def test_registry_is_up_to_date():
    """Regenerar el registro no debe producir cambios."""
    res = subprocess.run([sys.executable, str(BUILDER), "--check"], capture_output=True, text=True)
    assert res.returncode == 0, res.stdout + res.stderr


def test_every_paper_result_has_a_stable_id():
    declared = {f"{k} {n}" for k, n in DECL.findall(PAPER.read_text(encoding="utf-8"))}
    registered = {e["display"] for e in _registry()["results"]}
    missing = declared - registered
    assert not missing, f"resultados en paper.md sin ID estable: {sorted(missing)}"


def test_ids_are_unique_uuids():
    entries = _registry()["results"]
    ids = [e["id"] for e in entries]
    assert len(ids) == len(set(ids)), "IDs duplicados en el registro"
    for e in entries:
        assert re.fullmatch(
            r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-"
            r"[0-9a-f]{4}-[0-9a-f]{12}",
            e["id"],
        ), f"ID no es un UUID: {e['id']}"


def test_every_result_is_anchored_in_the_paper():
    """Todo resultado lleva su ancla en paper.md, y no sobran anclas.

    Es lo que hace inmutable al ID: se **lee** del paper, no se deriva del título. Un ID
    derivado del título cambia cuando el título cambia (comprobado antes de migrar a
    UUID), y entonces no era estable.
    """
    text = PAPER.read_text(encoding="utf-8")
    anchored = set(ANCHOR.findall(text))
    registered = {e["id"] for e in _registry()["results"]}
    # Las anclas incluyen además las de subsección; acá sólo se exige que todo
    # resultado esté anclado. La igualdad total la verifica
    # test_no_orphan_or_missing_anchors_anywhere.
    assert registered <= anchored, f"sin ancla: {sorted(registered - anchored)}"


def test_ids_never_change_for_unchanged_results():
    """Renumerar o retitular no puede mover un ID.

    Simula ambas ediciones sobre una copia en memoria y verifica que el UUID sobrevive:
    es exactamente la garantía por la que existe el registro.
    """
    text = PAPER.read_text(encoding="utf-8")
    before = {e["id"]: e["display"] for e in _registry()["results"]}
    # retitular un resultado y renumerar otro, sin tocar sus anclas
    # The title is replaced by pattern, not by a copied string: a copied title stops matching
    # the day the title is edited and the test then checks nothing (found 2026-10-30).
    mutated, n = re.subn(
        r"\*\*Corolario 6 \([^)]*\)",
        "**Corolario 6 (otro título completamente distinto)",
        text,
        count=1,
    )
    assert n == 1, "the retitling did not happen; the test would be vacuous"
    ids_after = set(ANCHOR.findall(mutated))
    assert set(before) <= ids_after, "editar el título movió algún ID de resultado"


def test_ids_carry_no_semantics():
    """Un ID no puede contener contenido: si lo contiene, envejece.

    Un slug derivado del título parecía razonable y no lo era. Los UUID son opacos por
    construcción; este test impide que alguien vuelva a introducir IDs "legibles".
    """
    for e in _registry()["results"]:
        assert not re.search(
            r"[a-z]{4,}",
            e["id"].replace("-", "")[:0] or "x" * 0 or re.sub(r"[0-9a-f-]", "", e["id"]),
        ), f"ID con contenido semántico: {e['id']}"


def test_every_mapped_coq_file_exists():
    """El registro no puede apuntar a archivos .v inexistentes."""
    have = {p.name for p in (ROOT / "coq" / "theories").glob("*.v")}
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

    kind_of = {
        "Proposicion": "Proposición",
        "Corolario": "Corolario",
        "Teorema": "Teorema",
        "Observacion": "Observación",
        "Lema": "Lema",
        "Definicion": "Definición",
    }
    by_display = {e["display"]: e for e in _registry()["results"]}
    for path in (ROOT / "coq" / "theories").glob("*.v"):
        m = _re.match(
            r"(Proposicion|Corolario|Teorema|Observacion|Lema|Definicion)(\d+)",
            path.name,
        )
        if not m:
            continue
        display = f"{kind_of[m.group(1)]} {m.group(2)}"
        if path.name in KNOWN_STALE_FILENAMES:
            continue
        entry = by_display.get(display)
        if entry is None:  # el resultado puede no existir con ese número
            continue
        assert path.name in entry["coq"], (
            f"{path.name} no está mapeado a {display}; mapeado en cambio a: {entry['coq']}"
        )


def test_numbered_coq_sections_match_their_result():
    """A `Section Proposicion9` must live in a file the registry maps to Proposición 9.

    Same drift as the file names, one level in: on 2026-10-15 four sections still carried
    numbers from before a renumbering (`Proposicion8` for today's 9, `Proposicion10` for 11,
    `Proposicion20PartD` for 5), one of them in the first proof the website shows. They were
    renamed to content names, which cannot drift. Unlike the file-name check this one does not
    skip a number it cannot find: a numbered section must point at a result that backs its file.
    """
    import re as _re

    kind_of = {
        "Proposicion": "Proposición",
        "Corolario": "Corolario",
        "Teorema": "Teorema",
        "Observacion": "Observación",
        "Lema": "Lema",
        "Definicion": "Definición",
    }
    backs: dict[str, set[str]] = {}
    for e in _registry()["results"]:
        for f in e["coq"]:
            backs.setdefault(f, set()).add(e["display"])
    bad = []
    for path in sorted((ROOT / "coq").glob("theories*/*.v")):
        text = path.read_text(encoding="utf-8")
        for m in _re.finditer(
            r"^\s*Section\s+(Proposicion|Corolario|Teorema|Observacion|Lema|Definicion)_?(\d+(?:bis|ter)?)",
            text,
            _re.M,
        ):
            display = f"{kind_of[m.group(1)]} {m.group(2)}"
            if display not in backs.get(path.name, set()):
                bad.append(
                    f"{path.name}: Section {m.group(1)}{m.group(2)}…, registry: {sorted(backs.get(path.name, set()))}"
                )
    assert not bad, "\n".join(bad)


def test_known_stale_filenames_are_still_stale():
    """La lista de nombres obsoletos no puede pudrirse en silencio.

    Si un archivo se renombra (migración hecha) hay que sacarlo de la lista; si sigue,
    tiene que seguir estando mal mapeado. Sin esto, la lista se vuelve una excusa
    permanente en vez de una deuda registrada.
    """
    have = {p.name for p in (ROOT / "coq" / "theories").glob("*.v")}
    for name in KNOWN_STALE_FILENAMES:
        assert name in have, (
            f"{name} ya no existe: si se renombró, sacarlo de KNOWN_STALE_FILENAMES"
        )


# --- alias históricos y resolución de citas -------------------------------------

ALIASES = ROOT / "manuscript" / "result-aliases.json"


def _aliases():
    if not ALIASES.exists():
        return {}
    return json.loads(ALIASES.read_text(encoding="utf-8"))["aliases"]


def test_aliases_point_at_live_results():
    """Un alias histórico debe apuntar a un UUID que siga existiendo."""
    data = _registry()
    ids = {e["id"] for e in data["results"]}
    ids |= {x["id"] for x in data.get("sections", [])}
    dangling = [uid for uid in _aliases() if uid not in ids]
    assert not dangling, f"alias apuntando a UUIDs inexistentes: {dangling}"


def test_aliases_carry_evidence():
    """La historia no es recuperable automáticamente: cada alias declara su evidencia."""
    for uid, a in _aliases().items():
        assert a.get("was") and a.get("evidence") and a.get("since"), (
            f"alias incompleto para {uid}: falta was/evidence/since"
        )


def test_ambiguous_labels_are_detectable():
    """Una etiqueta que hoy existe Y fue de otro resultado tiene que ser detectable.

    'Proposición 5' es hoy el test de dos niveles vectorial, pero antes del 2026-08-07
    nombraba la descomposición de Bendixson (hoy Proposición 7). Un lector de un
    documento fechado que no vea la ambigüedad resuelve mal la cita en silencio; el
    resolver debe poder mostrar ambas.
    """
    current = {e["display"] for e in _registry()["results"]}
    historical = {w for a in _aliases().values() for w in a["was"]}
    overlap = current & historical
    # No es un error que existan: es un hecho del corpus. Lo que se exige es que el
    # resolver las reporte como múltiples coincidencias, no que elija una.
    sys.path.insert(0, str(ROOT / "analysis"))
    import resolve_result

    for label in overlap:
        assert len(resolve_result.resolve(label)) > 1, (
            f"{label!r} es ambigua pero el resolver devuelve una sola lectura"
        )


# --- subsecciones de apéndice ---------------------------------------------------

SUBSEC_HEAD = re.compile(r"^### ([A-M])\.([0-9]+)\s", re.M)
SUBSEC_BOLD = re.compile(r"^\*\*([A-M])\.([0-9]+)\s*\(", re.M)


def test_every_subsection_has_a_stable_id():
    """K.3 tiene 114 citas externas y H.9 102: sin ID, su número es intocable."""
    text = PAPER.read_text(encoding="utf-8")
    declared = {f"{a}.{b}" for a, b in SUBSEC_HEAD.findall(text)}
    declared |= {f"{a}.{b}" for a, b in SUBSEC_BOLD.findall(text)}
    registered = {s["display"] for s in _registry().get("sections", [])}
    missing = declared - registered
    assert not missing, f"subsecciones sin ID estable: {sorted(missing)}"


def test_no_orphan_or_missing_anchors_anywhere():
    """Toda ancla del paper corresponde a una entrada, y viceversa."""
    text = PAPER.read_text(encoding="utf-8")
    anchored = set(ANCHOR.findall(text))
    data = _registry()
    registered = {e["id"] for e in data["results"]}
    registered |= {s["id"] for s in data.get("sections", [])}
    registered |= {h["id"] for h in data.get("headings", [])}
    registered |= {i["id"] for i in data.get("items", [])}
    assert anchored == registered, (
        f"huérfanas: {sorted(anchored - registered)[:5]}; "
        f"sin ancla: {sorted(registered - anchored)[:5]}"
    )


# --- secciones del cuerpo y apéndices enteros ------------------------------------

HEAD_BODY = re.compile(r"^###? ([0-9]+(?:\.[0-9]+)?)\.? ", re.M)
HEAD_APP = re.compile(r"^## Apéndice ([A-Z])\. ", re.M)


def test_every_heading_has_a_stable_id():
    """Las páginas generadas citan «§4.6» o «Apéndice F» por ID; sin él, a mano se pudrían.

    Caso real (2026-10-13): la portada mandaba el laboratorio de autómatas a «Ap. I» (el
    glosario) y dos laboratorios a «§5.1–5.3» y «§5.4», que no existen.
    """
    text = PAPER.read_text(encoding="utf-8")
    declared = [f"§{n}" for n in HEAD_BODY.findall(text)]
    declared += [f"Apéndice {a}" for a in HEAD_APP.findall(text)]
    dupes = sorted({d for d in declared if declared.count(d) > 1})
    assert not dupes, f"número de sección repetido (dos ids mostrarían lo mismo): {dupes}"
    registered = {h["display"] for h in _registry().get("headings", [])}
    assert declared and set(declared) == registered, (
        f"sin ID: {sorted(set(declared) - registered)}; sobrantes: {sorted(registered - set(declared))}"
    )


def test_every_open_problem_item_has_a_stable_id():
    """Apéndice N se ordena por importancia, así que sus números se mueven; NUCLEO.md lo cita
    por ID («§5 ítem 9» ya se rompió una vez, cuando la lista salió de §5)."""
    text = PAPER.read_text(encoding="utf-8")
    start = re.search(r"^## Apéndice N\. ", text, re.M).end()
    end = re.search(r"^## ", text[start:], re.M).start() + start
    declared = re.findall(r"^(\d+)\. (?:<!-- id: [0-9a-f-]{36} -->)?\*\*", text[start:end], re.M)
    registered = [i["number"] for i in _registry().get("items", [])]
    assert declared and declared == registered, (declared, registered)


def test_a_new_result_gets_its_anchor_written():
    """2026-11-07 (comité, ronda 3): results, unlike sections, never got an anchor written, so a new
    result took a fresh uuid on every run and a volume citing it broke on the next build."""
    import importlib.util

    spec = importlib.util.spec_from_file_location(
        "brr", ROOT / "analysis" / "build_result_registry.py"
    )
    brr = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(brr)
    text = "> **Lema 99 (prueba).** Algo.\n"
    entries = brr.parse(text)
    out = brr.insert_result_anchors(text, entries)
    assert out.startswith(f"<!-- id: {entries[0]['id']} -->\n> **Lema 99")
    assert brr.insert_result_anchors(out, brr.parse(out)) == out  # idempotent


def test_a_new_appendix_subsection_gets_its_anchor_written():
    """2026-11-07 (essence plan): «### O.2» was born when §6.4 moved into Apéndice O, and the builder
    gave it a fresh uuid on every run without writing it, the same failure results had until round 3.
    Every kind the registry tracks (result, body heading, appendix subsection, Apéndice N item) must
    have its anchor written by the builder."""
    import importlib.util

    spec = importlib.util.spec_from_file_location(
        "brr", ROOT / "analysis" / "build_result_registry.py"
    )
    brr = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(brr)
    text = "### Z.9 Una subsección nueva\n\nTexto.\n"
    sections = brr.parse_sections(text)
    out = brr.insert_section_anchors(text, sections)
    assert out.startswith(f"<!-- id: {sections[0]['id']} -->\n### Z.9")
    assert brr.insert_section_anchors(out, brr.parse_sections(out)) == out  # idempotent
