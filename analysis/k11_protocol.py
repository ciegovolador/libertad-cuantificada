#!/usr/bin/env python3
"""Proposición 10's protocol, executed (2026-11-12): the rules' Red Queen is measured, not felt.

Apéndice K.11 promised «se mide por protocolo» while the estimator of B_A «no está construido». The
protocol is run here on Proposición 9's linear-quadratic pursuit-evasion game, where every quantity has
a closed form to check against:
- the fast layer re-equilibrates by iterating x_P <- a x_E + th_P, x_E <- b x_P + th_E (never by the
  closed form);
- each rule axis is probed, th' = th0 + D e_l, and the settled states give the estimate of D_th x*;
- each player differentiates its own objective twice for its block of G and H;
- Sigma = G·D_th x*, A = (Sigma - Sigma^T)/2, S_J = H + (Sigma + Sigma^T)/2, J = S_J + A.

The estimate is compared with the closed form A_12 = (a - b - 2)/(2 Delta), Delta = 1 - a b, and the
regime read from the estimated J (sign of tr J with det J > 0) with Proposición 9(iv): convergent iff
b - a < 2. Guard: tests/test_k11_protocol.py.

    python3 analysis/k11_protocol.py
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

import numpy as np


def settle(a: float, b: float, th: np.ndarray, tol: float = 1e-13, cap: int = 200000) -> np.ndarray:
    x = np.zeros(2)
    for _ in range(cap):
        new = np.array([a * x[1] + th[0], b * x[0] + th[1]])
        if np.max(np.abs(new - x)) < tol:
            return new
        x = new
    raise RuntimeError("the fast layer did not settle")


def protocol(a: float, b: float, th0: np.ndarray | None = None, step: float = 1e-3) -> dict[str, Any]:
    th0 = np.zeros(2) if th0 is None else th0
    x0 = settle(a, b, th0)
    D = np.column_stack([(settle(a, b, th0 + step * e) - x0) / step for e in np.eye(2)])
    G = np.array([[0.0, a - 1.0], [b + 1.0, 0.0]])  # rows th_P, th_E; each from its own objective
    H = np.eye(2)
    S = G @ D
    A = (S - S.T) / 2
    SJ = H + (S + S.T) / 2
    return {"A12": A[0, 1], "J": SJ + A, "B_norm": abs(A[0, 1])}


def exact_a12(a: float, b: float) -> float:
    return (a - b - 2.0) / (2.0 * (1.0 - a * b))


def regime(J: np.ndarray) -> str:
    tr, det = np.trace(J), np.linalg.det(J)
    if det <= 0:
        return "otro"
    return "convergente" if tr > 1e-9 else ("ciclo" if abs(tr) <= 1e-9 else "escape")


def exact_regime(a: float, b: float) -> str:
    d = b - a
    return "convergente" if d < 2 - 1e-12 else ("ciclo" if abs(d - 2) <= 1e-12 else "escape")


def sweep(n: int = 21) -> dict[str, Any]:
    """Slopes on a grid with |a b| < 1 (the fast layer settles), plus the exact cycle line b = a + 2."""
    worst, agree, total = 0.0, 0, 0
    seen: dict[str, int] = {}
    pts = [(a, b) for a in np.linspace(-0.95, 0.95, n) for b in np.linspace(-0.95, 0.95, n)]
    pts += [(a, a + 2.0) for a in (-1.4, -1.2) if abs(a * (a + 2.0)) < 1]  # exact cycle, b - a = 2
    pts += [(-1.5, 0.6), (-1.6, 0.55), (-1.3, 0.75), (-2.0, 0.45)]  # escape, b - a > 2
    for a, b in pts:
        if abs(a * b) >= 0.98:
            continue
        r = protocol(a, b, th0=np.array([0.3, -0.2]))
        worst = max(worst, abs(r["A12"] - exact_a12(a, b)))
        total += 1
        agree += regime(r["J"]) == exact_regime(a, b)
        seen[exact_regime(a, b)] = seen.get(exact_regime(a, b), 0) + 1
    return {"pairs": total, "regime_agree": agree, "max_A_error": worst, "regimes": seen}


ARTIFACT = Path(__file__).resolve().parent.parent / "artifacts" / "k11_protocol.json"


def record() -> dict[str, Any]:
    out = sweep()
    return {
        "pairs": int(out["pairs"]),
        "regime_agree": int(out["regime_agree"]),
        "max_A_error": float(out["max_A_error"]),
        "regimes": {k: int(v) for k, v in sorted(out["regimes"].items())},
    }


if __name__ == "__main__":
    rec = record()
    print(rec)
    ARTIFACT.write_text(json.dumps(rec, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
