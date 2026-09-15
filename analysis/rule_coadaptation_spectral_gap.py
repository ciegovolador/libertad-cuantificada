"""Toy rule-coadaptation Markov chain: spectral-gap tractability check.

Companion to ca_bridge_sweep.py, for a different question: sources/
discrete-rules-two-stability-questions-2026-09-01.md proposed the second
eigenvalue (spectral gap) of a mutation-selection Markov chain over rule
PAIRS as a discrete-native analog of Teorema 1's Jacobian-eigenvalue
stability argument, but flagged computing/bounding that gap as "notoriously
difficult except in toy cases" without actually testing that claim. This
script tests it: builds the chain at the paper's own elementary-CA scale
(n=3, 8 neighborhoods, K=256 rules/player, S=65536 rule-pair states) and
extracts the top eigenvalues via a hand-rolled sparse Arnoldi iteration
(no scipy in this environment) instead of dense diagonalization (which
would need ~34GB for the dense transition matrix).

Correctness is verified against a small case (n=2, S=256) where the dense
matrix IS tractable and gives an exact answer via numpy.linalg.eigvals,
before trusting the sparse method at n=3. See
sources/rule-coadaptation-spectral-gap-tractability-2026-09-01.md for the
full writeup and the honest correction this produced (numerically
tractable; a rigorous general bound of Teorema 1's type is a separate,
still-open question).

Fitness/transition model:
    fitness(r_P, r_E) = fraction of the L neighborhoods where the two rule
    tables agree -- a minimal mutual-consistency notion targeting the
    empty (unexplored, "phi") cell of Apendice E.3's F2 row ("la interfaz
    espacial de dos reglas"). Each step, each player independently
    proposes a single-bit-flip mutation (prob mu, split uniformly over L
    bits) or stays (prob 1-mu); the joint proposal is accepted with a
    logistic (Moran/Glauber-type) probability of the fitness improving.

Usage:
    python analysis/rule_coadaptation_spectral_gap.py [--n 3] [--m 20]
"""

from __future__ import annotations

import argparse
import json
import math
import time
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "rule_coadaptation_spectral_gap.json"


def build_kernel(n: int, beta: float = 3.0, mu: float = 0.5):
    L = 2 ** n
    K = 2 ** L
    tables = [[(r >> i) & 1 for i in range(L)] for r in range(K)]

    def fitness(rp: int, re: int) -> float:
        tp, te = tables[rp], tables[re]
        return sum(1 for a, b in zip(tp, te) if a == b) / L

    S = K * K

    def idx(rp: int, re: int) -> int:
        return rp * K + re

    rows: list[list[tuple[int, float]]] = []
    for rp in range(K):
        for re in range(K):
            i = idx(rp, re)
            f0 = fitness(rp, re)
            p_cand = [(rp, 1 - mu)] + [(rp ^ (1 << b), mu / L) for b in range(L)]
            e_cand = [(re, 1 - mu)] + [(re ^ (1 << b), mu / L) for b in range(L)]
            entries: dict[int, float] = {}
            for rp2, wp in p_cand:
                for re2, we in e_cand:
                    f1 = fitness(rp2, re2)
                    accept = 1.0 / (1.0 + math.exp(-beta * (f1 - f0)))
                    w = wp * we
                    j = idx(rp2, re2)
                    entries[j] = entries.get(j, 0.0) + w * accept
                    entries[i] = entries.get(i, 0.0) + w * (1 - accept)
            rows.append(list(entries.items()))
    return S, rows, K, L


def matvec_right(v: np.ndarray, rows: list[list[tuple[int, float]]]) -> np.ndarray:
    out = np.zeros_like(v)
    for i, row in enumerate(rows):
        s = 0.0
        for j, w in row:
            s += w * v[j]
        out[i] = s
    return out


def arnoldi_top_eigs(S: int, rows, m: int = 20, seed: int = 0) -> list[float]:
    rng = np.random.default_rng(seed)
    q = rng.standard_normal(S)
    q /= np.linalg.norm(q)
    Q = np.zeros((S, m))
    H = np.zeros((m, m))
    Q[:, 0] = q
    for k in range(m):
        w = matvec_right(Q[:, k], rows)
        for j in range(k + 1):
            H[j, k] = Q[:, j] @ w
            w = w - H[j, k] * Q[:, j]
        if k + 1 < m:
            hk = np.linalg.norm(w)
            H[k + 1, k] = hk
            if hk < 1e-14:
                break
            Q[:, k + 1] = w / hk
    ritz = np.linalg.eigvals(H)
    return sorted((abs(complex(x)) for x in ritz), reverse=True)


def dense_verify(n: int, beta: float, mu: float) -> dict:
    S, rows, K, L = build_kernel(n, beta, mu)
    P = np.zeros((S, S))
    for i, row in enumerate(rows):
        for j, w in row:
            P[i, j] += w
    eigvals = np.linalg.eigvals(P)
    mags = sorted(np.abs(eigvals), reverse=True)
    return {"S": S, "K": K, "L": L, "top5_dense": [float(x) for x in mags[:5]]}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--n", type=int, default=3)
    ap.add_argument("--m", type=int, default=20)
    ap.add_argument("--beta", type=float, default=3.0)
    ap.add_argument("--mu", type=float, default=0.5)
    ap.add_argument("--verify-n", type=int, default=2,
                     help="small n to cross-check Arnoldi against dense eigvals")
    args = ap.parse_args()

    verify = dense_verify(args.verify_n, args.beta, args.mu)
    S_v, rows_v, _, _ = build_kernel(args.verify_n, args.beta, args.mu)
    arnoldi_v = arnoldi_top_eigs(S_v, rows_v, m=args.m, seed=0)
    verify["top5_arnoldi"] = arnoldi_v[:5]
    verify["arnoldi_matches_dense"] = abs(verify["top5_dense"][1] - arnoldi_v[1]) < 1e-4

    t0 = time.time()
    S, rows, K, L = build_kernel(args.n, args.beta, args.mu)
    t_build = time.time() - t0

    dense_bytes = S * S * 8

    results_by_seed = []
    t0 = time.time()
    for seed in range(3):
        mags = arnoldi_top_eigs(S, rows, m=args.m, seed=seed)
        results_by_seed.append({"seed": seed, "top5": mags[:5], "gap": 1 - mags[1]})
    t_arnoldi = time.time() - t0

    result = {
        "n": args.n, "K": K, "L": L, "S": S,
        "dense_matrix_bytes": dense_bytes,
        "dense_matrix_GB": dense_bytes / 1e9,
        "sparse_kernel_build_seconds": t_build,
        "arnoldi_seconds_for_3_seeds": t_arnoldi,
        "verify_n2": verify,
        "results_by_seed": results_by_seed,
        "gap_stable_across_seeds": max(r["gap"] for r in results_by_seed) - min(r["gap"] for r in results_by_seed) < 1e-3,
    }

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(f"wrote {OUT}")
    print(f"\nn={args.n}: S={S} dense={dense_bytes/1e9:.2f}GB sparse_build={t_build:.1f}s")
    print(f"verify (n={args.verify_n}): dense_2nd={verify['top5_dense'][1]:.6f} "
          f"arnoldi_2nd={arnoldi_v[1]:.6f} matches={verify['arnoldi_matches_dense']}")
    for r in results_by_seed:
        print(f"  seed={r['seed']}: gap={r['gap']:.5f}")
    print(f"gap stable across seeds: {result['gap_stable_across_seeds']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
