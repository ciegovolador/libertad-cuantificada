#!/usr/bin/env python3
"""Does a reading delay destabilize a 2x2 scalar block?  The sign-axis sweep of Apéndice K.13.

The block reads the other coordinate with a delay of k steps:

    x1_{t+1} = a1 x1_t + b1 x2_{t-k},   x2_{t+1} = a2 x2_t + b2 x1_{t-k},

with characteristic polynomial (z^{k+1} - a1 z^k)(z^{k+1} - a2 z^k) - b1 b2 = 0.
Draws a_i uniform in (-1, 1) and |b_i| uniform in (0, 1), with the sign of b1 b2 split
evenly; keeps the blocks stable at k = 0 and asks whether some k in 1..KMAX puts a root
on or outside the unit circle.  The paper proves the same-sign side never does for
a1 = a2 (mechanized); this sweep measures both sides with a1, a2 free.

Output: artifacts/delay_sign_axis_sweep.json.  Deterministic (fixed seed).
"""

from __future__ import annotations

import json
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "delay_sign_axis_sweep.json"
SEED = 20260911
DRAWS = 40000
KMAX = 6
TOL = 1e-9


def radius(a1: float, a2: float, b1: float, b2: float, k: int) -> float:
    p1 = np.zeros(k + 2)
    p1[0], p1[1] = 1.0, -a1
    p2 = np.zeros(k + 2)
    p2[0], p2[1] = 1.0, -a2
    poly = np.polymul(p1, p2)
    poly[-1] -= b1 * b2
    return float(max(abs(np.roots(poly))))


def sweep(seed: int = SEED, draws: int = DRAWS) -> dict[str, dict[str, float]]:
    rng = np.random.default_rng(seed)
    out: dict[str, dict[str, float]] = {
        "same_sign": {"stable_k0": 0, "destabilized": 0},
        "opposite_sign": {"stable_k0": 0, "destabilized": 0},
    }
    for n in range(draws):
        a1, a2 = rng.uniform(-1, 1, 2)
        m1, m2 = rng.uniform(0, 1, 2)
        s1 = rng.choice([-1.0, 1.0])
        s2 = s1 if n % 2 == 0 else -s1
        b1, b2 = s1 * m1, s2 * m2
        if radius(a1, a2, b1, b2, 0) >= 1 - TOL:
            continue
        side = out["same_sign" if b1 * b2 > 0 else "opposite_sign"]
        side["stable_k0"] += 1
        side["destabilized"] += any(
            radius(a1, a2, b1, b2, k) >= 1 - TOL for k in range(1, KMAX + 1)
        )
    return out


def main() -> None:
    res = sweep()
    for side in res.values():
        side["pct"] = round(100 * side["destabilized"] / side["stable_k0"], 1)
    payload = {"seed": SEED, "draws": DRAWS, "kmax": KMAX, "result": res}
    text = json.dumps(payload, indent=2, sort_keys=True)
    OUT.write_text(text + "\n", encoding="utf-8")
    print(text)


if __name__ == "__main__":
    main()
