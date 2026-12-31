"""Is the null rule fast-stable on the coupled map F?

At theta = 0 every valence is zero, so attention is uniform for any state, and each player's
behaviour depends only on the region it reads from the other player:
b^P = c_P E + const, b^E = c_E p + const, with c_X = eta * W_v^X / R. F is then affine in
x = (p, p', E, E'), and its linearization is the block matrix built below (exactly, not to
first order).

The scalar case is mechanized in coq/theories/NullRuleFastStability.v: the characteristic
polynomial at z = 1 is -c_P c_E beta_P beta_E, so a same-sign cross value loop gives a real
eigenvalue above 1 and no loop gives eigenvalue 1. This script measures the general-d
statement the paper quotes, sorting draws by the spectrum of the cross value loop W_v^P W_v^E:
some eigenvalue with nonnegative real part (never fast-stable in the census), all in the open
left half-plane and real, or all in it with a complex pair (rarely fast-stable: the first-order expansion in
eta predicts that a complex pair destabilizes, so only second-order damping can save it).

Run: python3 analysis/null_rule_fast_stability.py
"""

import json
from pathlib import Path

import mpmath as mp
import numpy as np

ARTIFACT = Path(__file__).resolve().parent.parent / "artifacts" / "null_rule_fast_stability.json"

SEED = 3
N_DRAWS = 20_000
ETA_MAX = 0.05
EIGENVALUE_REFINEMENT_TOL = 1e-10


def linearization(d, R, lam, mu, beta_p, beta_e, eta, Wv_p, Wv_e):
    identity = np.eye(d)
    Z = np.zeros((d, d))
    Cp = eta * Wv_p / R
    Ce = eta * Wv_e / R
    return np.block(
        [
            [(1 - lam) * identity, lam * identity, Cp, Z],
            [beta_p * identity, (1 - beta_p) * identity, Z, Z],
            [Ce, Z, (1 - mu) * identity, mu * identity],
            [Z, Z, beta_e * identity, (1 - beta_e) * identity],
        ]
    )


CLASSES = ("some Re>=0", "left, complex", "left, real")


def loop_class(A, tol=1e-9):
    ev = np.linalg.eigvals(A)
    if not np.all(ev.real < 0):
        return "some Re>=0"
    if np.all(np.abs(ev.imag) < tol):
        return "left, real"
    return "left, complex"


def is_fast_stable(A):
    eigenvalues = np.linalg.eigvals(A)
    if np.any(np.abs(np.abs(eigenvalues) - 1) < EIGENVALUE_REFINEMENT_TOL):
        with mp.workdps(80):
            precise_A = mp.matrix([[mp.mpf(float(value)) for value in row] for row in A])
            precise_eigenvalues = mp.eig(precise_A, left=False, right=False)
            return max(abs(value) for value in precise_eigenvalues) < 1
    return max(abs(eigenvalues)) < 1


def census(n_draws=N_DRAWS, seed=SEED):
    """Counts of (class of the cross value loop's spectrum, fast-stable) over random draws."""
    rng = np.random.default_rng(seed)
    counts = {(a, b): 0 for a in CLASSES for b in (False, True)}
    for _ in range(n_draws):
        d = int(rng.integers(1, 4))
        R = int(rng.integers(2, 6))
        lam, mu, beta_p, beta_e = rng.uniform(0.05, 1.0, 4)
        eta = rng.uniform(0, ETA_MAX)
        Wv_p = rng.normal(size=(d, d))
        Wv_e = rng.normal(size=(d, d))
        cls = loop_class(Wv_p @ Wv_e)
        A = linearization(d, R, lam, mu, beta_p, beta_e, eta, Wv_p, Wv_e)
        counts[(cls, is_fast_stable(A))] += 1
    return counts


def as_record(c, n_draws=N_DRAWS, seed=SEED):
    return {
        "draws": n_draws,
        "seed": seed,
        "eta_max": ETA_MAX,
        "classes": {
            cls: {"fast_stable": c[(cls, True)], "total": c[(cls, True)] + c[(cls, False)]}
            for cls in CLASSES
        },
    }


def main():
    c = census()
    print(f"draws: {N_DRAWS} (d<=3, R<=5, eta<={ETA_MAX}, seed {SEED})")
    for cls in CLASSES:
        tot = c[(cls, True)] + c[(cls, False)]
        print(f"spec(W_v^P W_v^E) {cls:14s}: fast-stable in {c[(cls, True)]} of {tot}")
    text = json.dumps(as_record(c), indent=2, ensure_ascii=False) + "\n"
    ARTIFACT.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    main()
