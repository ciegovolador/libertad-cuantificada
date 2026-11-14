"""Proposición 10's protocol is executed, not only described (2026-11-12, `analysis/k11_protocol.py`).

K.11 said «se mide por protocolo» while the estimator «no está construido». On Proposición 9's game
the protocol recovers the closed-form A and the regime of Proposición 9(iv) in every case, including
the cycle and escape regimes.
"""

import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
import k11_protocol as k  # noqa: E402


def test_the_protocol_recovers_the_antisymmetric_part_and_the_regime():
    out = k.sweep()
    assert out["regime_agree"] == out["pairs"] == 447
    assert out["max_A_error"] < 1e-8
    assert set(out["regimes"]) == {"convergente", "ciclo", "escape"}


def test_the_estimate_is_not_the_closed_form_copied():
    """Not vacuous: with a wrong G the estimate misses the closed form."""
    a, b = 0.3, -0.4
    th0 = np.zeros(2)
    x0 = k.settle(a, b, th0)
    D = np.column_stack([(k.settle(a, b, th0 + 1e-3 * e) - x0) / 1e-3 for e in np.eye(2)])
    wrong = np.eye(2) @ D
    assert abs((wrong[0, 1] - wrong[1, 0]) / 2 - k.exact_a12(a, b)) > 0.1
