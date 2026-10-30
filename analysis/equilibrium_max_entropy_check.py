#!/usr/bin/env python3
"""The fast equilibrium is an I-projection, and its attention does not depend on the rules.

Companion to `coq/theories/EquilibriumIsIProjection.v` (the identities) and
`coq/theories_native/FastEquilibriumExistsInteriorHull.v` (existence and uniqueness).

Logits a_i = s_i + <q, e_i>, with s a prior (s = 0 is standard attention) and q the effective
query W_k^T W_q p / T: rules, temperature and state enter only through q.  At a fast equilibrium
with W_v injective the Gibbs centroid of the regions is zero.  Measured on random configurations:

  1. rule/temperature independence: for 3 random (A, T) per configuration, the state p that
     realises the equilibrium query gives the SAME attention weights;
  2. ln Z(q*) = H(w*) + <s>_w*   (with s = 0: the equilibrium free energy is -H_max);
  3. I-projection: KL(w* || pi_s) <= KL(v || pi_s) for other centroid-zero distributions v
     (exponential tilts of random priors, all strictly positive).

Usage:   python3 analysis/equilibrium_max_entropy_check.py
Artifact: artifacts/equilibrium_max_entropy_check.json
"""

from __future__ import annotations

import json
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
ARTIFACT = ROOT / "artifacts" / "equilibrium_max_entropy_check.json"


def equilibrium(E: np.ndarray, s: np.ndarray):
    """Newton on q -> ln sum_i exp(s_i + <q, e_i>), whose gradient is the Gibbs centroid."""
    def lnz(q):
        a = s + E @ q
        m = a.max()
        return m + np.log(np.exp(a - m).sum())

    q = np.zeros(E.shape[1])
    for _ in range(500):
        a = s + E @ q
        w = np.exp(a - a.max())
        w /= w.sum()
        g = w @ E
        if np.linalg.norm(g) < 1e-13:
            break
        H = (E * w[:, None]).T @ E - np.outer(g, g)
        step = np.linalg.lstsq(H + 1e-12 * np.eye(len(q)), g, rcond=None)[0]
        t, f0 = 1.0, lnz(q)
        while lnz(q - t * step) > f0 - 1e-4 * t * (g @ step) and t > 1e-12:
            t /= 2  # backtracking: ln Z is convex in q, so a decrease always exists
        q -= t * step
    lnZ = lnz(q)
    return q, np.exp(s + E @ q - lnZ), lnZ


def kl(w: np.ndarray, p: np.ndarray) -> float:
    return float(np.sum(w * np.log(w / p)))


def main(n_configs: int = 300, seed: int = 3, write: bool = True) -> dict:
    rng = np.random.default_rng(seed)
    indep = ident = 0.0
    n_compared = violations = 0
    for _ in range(n_configs):
        d = int(rng.integers(2, 5))
        R = int(rng.integers(d + 2, 9))
        E = rng.normal(size=(R, d))
        E -= E.mean(0)  # centred: the origin is interior to the hull generically
        q, w, lnZ = equilibrium(E, np.zeros(R))
        for _ in range(3):
            A = rng.normal(size=(d, d))
            T = rng.uniform(0.2, 3.0)
            p = np.linalg.solve(A, q * T)  # the state that realises q under rules A at T
            a = E @ (A @ p) / T
            w2 = np.exp(a - a.max())
            w2 /= w2.sum()
            indep = max(indep, float(np.abs(w2 - w).max()))
        ident = max(ident, abs(lnZ + float(np.sum(w * np.log(w)))))
        s = rng.normal(size=R)
        pi = np.exp(s) / np.exp(s).sum()
        _, w, lnZ = equilibrium(E, s)
        ident = max(ident, abs(-lnZ - (kl(w, pi) - float(np.log(np.exp(s).sum())))))
        for _ in range(5):
            _, v, _ = equilibrium(E, rng.normal(size=R) * 2)
            if np.all(v > 0) and np.abs(v @ E).max() < 1e-10:
                n_compared += 1
                violations += kl(v, pi) < kl(w, pi) - 1e-10
    out = {
        "n_configs": n_configs,
        "max_weight_change_across_rules_and_temperature": indep,
        "max_identity_error": ident,
        "n_competitors_compared": n_compared,
        "n_I_projection_violations": int(violations),
    }
    if write:
        ARTIFACT.write_text(json.dumps(out, indent=1) + "\n")
    return out


if __name__ == "__main__":
    print(json.dumps(main(), indent=1))
