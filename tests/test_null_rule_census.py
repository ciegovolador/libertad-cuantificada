"""The null-rule census of Apéndice K.6 has an artifact, and the paper quotes it (2026-11-25).

The linear relay read found that the census of 20 000 draws behind «la regla nula no es rápido-estable
en ninguno de los 14 249…» wrote no artifact, so its three counts were compared with nothing. Now the
script writes `artifacts/null_rule_fast_stability.json`, this test re-derives it, and the zero is
checked with a second seed (a census «0 of N» once fell to seed 7).
"""

import json
import re
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
import null_rule_fast_stability as null_rule  # noqa: E402

STORED = json.loads(
    (ROOT / "artifacts" / "null_rule_fast_stability.json").read_text(encoding="utf-8")
)


def test_the_artifact_is_the_census():
    assert null_rule.as_record(null_rule.census()) == STORED


def test_near_boundary_eigenvalue_is_refined(monkeypatch):
    matrix = np.diag([1 - 1e-12, 0.5])
    monkeypatch.setattr(
        null_rule.np.linalg,
        "eigvals",
        lambda _: np.array([1 + 1e-15, 0.5]),
    )

    assert null_rule.is_fast_stable(matrix)


def _fmt(n: int) -> str:
    return f"{n:,}".replace(",", " ") if n >= 10_000 else str(n)


def test_the_paper_quotes_the_artifact():
    paper = " ".join((ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8").split())
    c = STORED["classes"]
    assert f"En {_fmt(STORED['draws'])} sorteos" in paper
    assert f"ninguno de los {_fmt(c['some Re>=0']['total'])}" in paper
    assert c["some Re>=0"]["fast_stable"] == 0
    left_real, left_cx = c["left, real"], c["left, complex"]
    assert re.search(rf"{left_real['fast_stable']} de {left_real['total']}\b", paper)
    assert re.search(rf"{left_cx['fast_stable']} de {left_cx['total']}\b", paper)


def test_the_zero_holds_with_another_seed():
    c = null_rule.census(n_draws=5_000, seed=7)
    assert c[("some Re>=0", True)] == 0
    assert c[("some Re>=0", False)] > 0
