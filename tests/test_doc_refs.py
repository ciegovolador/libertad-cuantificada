"""NUCLEO.md cita el paper por ID estable, no por número escrito a mano.

Antes (2026-10-15) NUCLEO §0–11 citaba por número, y una lectura encontró «D.9» (el
Apéndice D había pasado a L), «§5 ítem 9» (la lista había pasado al Apéndice N),
«Definición 1/8» (8 ya era otro resultado) y «Apéndice L, Observación 6» (vive en K.11).
Ningún test podía ver el último caso: el número existía, con otro contenido. Con la cita
por UUID esa clase deja de ser posible: el ID nombra el contenido, la etiqueta se regenera
(analysis/doc_refs.py), y un resultado borrado deja un ID desconocido que falla.
"""

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

import doc_refs  # noqa: E402

TOOL = ROOT / "analysis" / "doc_refs.py"


def test_nucleo_cites_the_paper_only_by_current_id():
    res = subprocess.run([sys.executable, str(TOOL), "--check"], capture_output=True, text=True)
    assert res.returncode == 0, res.stdout + res.stderr


def test_sync_rewrites_a_stale_label_and_rejects_an_unknown_id():
    table = doc_refs.entries()
    uid, (full, short) = next((k, v) for k, v in table.items() if v[0].startswith("Proposición"))
    fixed, errors = doc_refs.sync(f"ver [Proposición 999](ref:{uid}) y [999][{uid[:8]}]", table)
    assert fixed.startswith(f"ver [{full}][{uid[:8]}] y [{short}][{uid[:8]}]") and not errors
    assert f"[{uid[:8]}]: ref:{uid}" in fixed  # the generated definition block
    _, errors = doc_refs.sync("[Proposición 6](ref:00000000-0000-4000-8000-000000000000)", table)
    assert errors
    _, errors = doc_refs.sync("[Proposición 6][00000000]", table)
    assert errors


def test_detector_sees_every_hand_written_form_and_nothing_else():
    for bare in ("la Proposición 6", "Prop. 7", "Apéndice K", "Ap. J", "Apéndice K.4", "ver K.4",
                 "§4.5", "paper §5", "Proposiciones 3 y 4", "Apéndice N, ítem 9"):
        assert doc_refs.hand_written(f"- x {bare}.\n"), bare
    for fine in ("[Proposición 6](ref:187a887c-180d-49e7-8fdb-640275124ece)(ii)", "[Proposición 6][187a887c](ii)",
                 "este §5", "`sources/x.md` §4.2", "decía «Proposición 6»", "el Hecho 5",
                 "`Teorema1Assembled.v`"):
        assert not doc_refs.hand_written(f"- x {fine}.\n"), fine


def test_every_registered_kind_is_citable():
    """Resultados, subsecciones, secciones e ítems: todo lo que NUCLEO necesita citar tiene ID."""
    displays = {full for full, _ in doc_refs.entries().values()}
    for example in ("Teorema 1", "Apéndice K.4", "§4.5", "Apéndice F", "Apéndice N, ítem 1"):
        assert example in displays, example
