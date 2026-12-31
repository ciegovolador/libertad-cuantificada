"""Every volume result leads to its refutable form in the paper (2026-11-06).

The editorial strategy (`reviews/division/estrategia-editorial-2026-11-06.md`, §3) makes the paper the
place where the series is refuted. The committee read of that day found volumes 6, 7 and 8 stating
proved results that the paper did not state as numbered results, and Observación 6 without the
«two rule coordinates» the volume and the Coq both had. Nothing linked a volume row to the paper.
Each volume closes on «En el paper»: a row per result, citing the paper by id, with label and
Apéndice O mark refreshed by `analysis/donde_refutarlo.py`. Since the layer rule of the same day
(STYLE_GUIDE §XXV) the volume names no Coq theorem: that link is the paper's Apéndice O.
"""

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
import donde_refutarlo as dr  # noqa: E402

PAPER = (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")


def test_every_volume_row_names_its_paper_result_with_the_current_mark():
    r = subprocess.run(
        [sys.executable, str(ROOT / "analysis" / "donde_refutarlo.py"), "--check"],
        capture_output=True,
        text=True,
    )
    assert r.returncode == 0, r.stdout


def test_volume_paper_citations_are_by_current_id():
    r = subprocess.run(
        [sys.executable, str(ROOT / "analysis" / "doc_refs.py"), "--check"],
        capture_output=True,
        text=True,
    )
    assert r.returncode == 0, r.stdout


def test_refutation_column_detector_is_not_vacuous():
    vol = (
        "\n## 9. En el paper\n\n| Resultado | En el paper |\n|---|---|\n"
        "| 1, algo | sin cita |\n| 2 | [Proposición 7][b207168f] ◐ |\n\n## Lo que sigue\n"
    )
    new, errors = dr.render(vol, PAPER)
    # a row that cites no paper result fails
    assert any("sin resultado del paper" in e for e in errors)
    # the label and the mark are refreshed from the id
    assert "[Proposición 2][b207168f] ⊢" in new
    weaker = PAPER.replace("| Proposición 2 | ⊢ |", "| Proposición 2 | ◐ |", 1)
    assert weaker != PAPER
    assert "[Proposición 2][b207168f] ◐" in dr.render(vol, weaker)[0]


def test_the_old_four_column_table_converts():
    old = (
        "\n## 9. Verificación\n\n| Resultado | Teorema | Archivo | En el paper |\n|---|---|---|---|\n"
        "| 2 | `proposicion2_noisy` | `Y.v` | [Proposición 2][b207168f] ⊢ |\n\n## Lo que sigue\n"
    )
    new, errors = dr.render(old, PAPER)
    assert not errors
    assert "| 2 | [Proposición 2][b207168f] ⊢ |" in new and ".v" not in new
