#!/usr/bin/env python3
"""The equilibrium-reduced free energy is convex in the prior; second-moment rules run away.

Companion to `coq/theories/ReducedSlowObjectiveIsConvex.v` (subgradient, convexity, runaway)
and `coq/theories/EquilibriumIsIProjection.v` (the equilibrium is the I-projection).

Logits a_i = s_i(Theta) + <q, e_i>, with the minimal second-moment coupling
s_i = <e_i, Theta e_i>.  L(Theta) := min_q ln Z(q; Theta); the player's equilibrium free energy
is -L.  Measured on random configurations of regions:

  1. convexity of L along random lines (second differences >= 0);
  2. envelope: grad L = <e e^T>_{w*}, against central finite differences;
  3. runaway: gradient descent on -L with no penalty keeps increasing tr Theta, and the
     equilibrium attention loses entropy;
  4. repair: with weight decay mu = 0.6 R_E^4 (> R_E^4 / 2), three random starts reach the same
     Theta* = <e e^T>_{w*(Theta*)} / (2 mu).

Usage:   python3 analysis/reduced_slow_objective_check.py
Artifact: artifacts/reduced_slow_objective_check.json
"""

from __future__ import annotations

import json
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
ARTIFACT = ROOT / "artifacts" / "reduced_slow_objective_check.json"


def lnz(a: np.ndarray) -> float:
    m = a.max()
    return float(m + np.log(np.exp(a - m).sum()))


def equilibrium(E: np.ndarray, Theta: np.ndarray):
    """Damped Newton on q -> ln Z(q; Theta); returns the equilibrium weights and L(Theta)."""
    s = np.einsum("id,de,ie->i", E, Theta, E)
    q = np.zeros(E.shape[1])
    for _ in range(200):
        a = s + E @ q
        w = np.exp(a - a.max())
        w /= w.sum()
        g = w @ E
        if np.linalg.norm(g) < 1e-13:
            break
        H = (E * w[:, None]).T @ E - np.outer(g, g)
        step = np.linalg.lstsq(H + 1e-12 * np.eye(len(g)), g, rcond=None)[0]
        t, f0 = 1.0, lnz(s + E @ q)
        while lnz(s + E @ (q - t * step)) > f0 - 1e-4 * t * (g @ step) and t > 1e-12:
            t /= 2
        q = q - t * step
    a = s + E @ q
    w = np.exp(a - a.max())
    w /= w.sum()
    return w, lnz(a)


def second_moment(E: np.ndarray, w: np.ndarray) -> np.ndarray:
    return np.einsum("i,id,ie->de", w, E, E)


def regions(rng, d: int, R: int) -> np.ndarray:
    E = rng.normal(size=(R, d))
    return E - E.mean(0)  # origin interior to the hull, generically


def main(n_lines: int = 400, n_envelope: int = 50, n_games: int = 30, seed: int = 5,
         write: bool = True) -> dict:
    rng = np.random.default_rng(seed)

    negative_second_differences = 0
    for _ in range(n_lines):
        d = int(rng.integers(2, 4))
        E = regions(rng, d, int(rng.integers(d + 2, 8)))
        T0, D = rng.normal(size=(d, d)), rng.normal(size=(d, d))
        vals = [equilibrium(E, T0 + k * 0.3 * D)[1] for k in (-1, 0, 1)]
        negative_second_differences += (vals[0] - 2 * vals[1] + vals[2]) < -1e-9

    envelope_error = 0.0
    for _ in range(n_envelope):
        d = int(rng.integers(2, 4))
        E = regions(rng, d, int(rng.integers(d + 2, 8)))
        Th, D = rng.normal(size=(d, d)) * 0.5, rng.normal(size=(d, d))
        w, _ = equilibrium(E, Th)
        h = 1e-5
        fd = (equilibrium(E, Th + h * D)[1] - equilibrium(E, Th - h * D)[1]) / (2 * h)
        envelope_error = max(envelope_error, abs(fd - float(np.sum(second_moment(E, w) * D))))

    runaway = unique = 0
    min_entropy_ratio = 1.0
    for _ in range(n_games):
        d, R = 2, 5
        E = regions(rng, d, R)
        R4 = float(np.max(np.sum(E**2, 1))) ** 2
        Th = np.zeros((d, d))
        tr0 = 0.0
        for _ in range(300):
            w, _ = equilibrium(E, Th)
            Th = Th + 0.05 * second_moment(E, w)  # gradient descent on -L, no penalty
        runaway += np.trace(Th) > tr0 + 5
        entropy = -float(np.sum(w * np.log(w + 1e-300)))
        min_entropy_ratio = min(min_entropy_ratio, entropy / np.log(R))
        mu = 0.6 * R4
        ends = []
        for _ in range(3):
            Th = rng.normal(size=(d, d)) * 3
            for _ in range(3000):
                w, _ = equilibrium(E, Th)
                Th = Th + 0.2 / R4 * (second_moment(E, w) - 2 * mu * Th)
            ends.append(Th)
        unique += max(float(np.abs(x - ends[0]).max()) for x in ends) < 1e-6

    out = {
        "n_lines": n_lines,
        "negative_second_differences_of_L": int(negative_second_differences),
        "envelope_max_error": envelope_error,
        "n_games": n_games,
        "runaway_without_penalty": int(runaway),
        "min_equilibrium_entropy_ratio_after_runaway": min_entropy_ratio,
        "unique_limit_with_mu_0p6_R4": int(unique),
    }
    if write:
        ARTIFACT.write_text(json.dumps(out, indent=1) + "\n")
    return out


if __name__ == "__main__":
    print(json.dumps(main(), indent=1))
