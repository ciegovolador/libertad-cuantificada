#!/usr/bin/env python3
"""Tc = sigma_min(C) on connectome-derived shared repertoires.

The paper's K.13 bet ("Repertorio compartido no implica identidad compartida"):
two agents with the same centered repertoire C share identity only below
T_c = sigma_min(C); above, the symmetric equilibrium is a saddle and they
differentiate with ||p-e||^2/4 ~= 1-(T_c/T)^2.  Measured on synthetic banks
(paper §5: threshold exact to 1e-6 in 12 instances, amplitude in [2.01,2.13]
over 24 instances) but marked "no probada contra ningún sistema externo".

This probe runs the EXACT protocol of analysis/delay_general_softmax.py
(critical_temperature + universal_amplitude) with banks built from real
biological graphs instead of RNG:

  bank = top-d right-singular-component projection of the (column-centered)
         connectome adjacency, i.e. rows of C_centered @ V_d.

The law under test is about whatever bank it is handed (the derivation uses
only centering), so a real-data bank is a valid test; the external content is
that C comes from C. elegans / larval Drosophila wiring, not a generator.

Preregistered falsifiers (same bands as the paper):
  - |bisected_critical_strength - 1/sigma_min| / (1/sigma_min) > 1e-4
  - amplitude = asymmetry/sqrt(1-f^2) outside [1.95, 2.15] at f in {0.95, 0.90}
  - asymmetry ~ 0 where the transverse operator says saddle (stable symmetric
    pair above T_c)

Usage:
  analysis/.venv/bin/python analysis/connectome_tc_probe.py [--out FILE]
Regenerates artifacts/connectome_tc_probe.json (default path).
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

from connectome_probe import load_larval, load_malecns, load_worm  # noqa: E402
from delay_general_softmax import (  # noqa: E402
    hess_phi,
    pseudo_gradient,
)

OUT = ROOT / "artifacts" / "connectome_tc_probe.json"
AMP_BAND = (1.95, 2.15)
REL_TOL = 1e-4


def project_bank(W, d: int) -> tuple[np.ndarray, dict]:
    """Column-centered connectome -> top-d right-singular bank (r x d)."""
    A = np.asarray(W.todense() if hasattr(W, "todense") else W, dtype=np.float64)
    A = A - A.mean(axis=0)
    U, S, _ = np.linalg.svd(A, full_matrices=False)
    assert S[d - 1] > 1e-10, f"rank-deficient projection at d={d}"
    bank = (U[:, :d] * S[:d])  # rows = regions in R^d
    bank = bank - bank.mean(axis=0)  # exact centering (linear combo: ~free)
    smin = float(np.linalg.svd(bank, compute_uv=False).min())
    return bank, {"n_regions": int(bank.shape[0]), "d": d,
                  "sigma_min": smin,
                  "top_singular_values": [float(x) for x in S[:d]]}


def project_bank_sparse(W, d: int, seed: int = 0, tol: float = 1e-6,
                        maxiter: int | None = None,
                        method: str = "randomized") -> tuple[np.ndarray, dict]:
    """Same contract as project_bank, without densifying.

    Two routes for the top-d right-singular triplets of the implicitly
    column-centered operator C = A - 1 m^T:
      randomized (default): Halko-Tropp power iteration -- gap-independent,
        a handful of passes; the only route that converges on connectome
        spectra (ARPACK stalls on their clustered top end);
      arpack: svds, kept for cross-checking on small graphs.
    Needed past ~10k neurons (MaleCNS is 164k^2 dense = 200 GB).
    """
    import scipy.sparse as sp
    from scipy.sparse.linalg import LinearOperator, svds

    A = W.tocsr() if hasattr(W, "tocsr") else sp.csr_matrix(W)
    n = A.shape[0]
    assert A.shape[0] == A.shape[1], "square connectome expected"
    col_sum = np.asarray(A.sum(axis=0)).ravel()
    m = col_sum / n  # column means; C = A - 1 m^T

    # C = A - 1 m^T, nunca formada. Las cuatro caras se dan EXPLICITAS: la ruta
    # randomizada evalua C.T @ Y con Y de (n,p), y el matmat por defecto de scipy
    # aplica rmatvec columna a columna -- ahi `m * y.sum()` es (n,) contra un y de
    # (n,1), que NO falla: difunde a (n,n) y revienta al reshape ("cannot reshape
    # array of size 89401 into shape (299,1)"). Un bloque de dos dimensiones no es
    # un vector con una columna de mas.
    ones = np.ones(n)

    def matvec(x):
        x = np.asarray(x).reshape(-1)
        return A @ x - m @ x

    def rmatvec(y):
        y = np.asarray(y).reshape(-1)
        return A.T @ y - m * y.sum()

    def matmat(X):
        X = np.asarray(X)
        return A @ X - np.outer(ones, m @ X)

    def rmatmat(Y):
        Y = np.asarray(Y)
        return A.T @ Y - np.outer(m, Y.sum(axis=0))

    C = LinearOperator((n, n), matvec=matvec, rmatvec=rmatvec,
                       matmat=matmat, rmatmat=rmatmat, dtype=np.float64)
    if method == "randomized":
        rng = np.random.default_rng(seed)
        p, qit = d + 16, 5  # tuned on larval: smin rel err ~1e-9 vs dense
        Y = C @ rng.normal(size=(n, p))
        for _ in range(qit):
            Y, _ = np.linalg.qr(Y)
            Z, _ = np.linalg.qr(C.T @ Y)
            Y = C @ Z
        Q, _ = np.linalg.qr(Y)
        B = (C.T @ Q).T  # p x n projection; never forms C
        Uq, S, Vt = np.linalg.svd(B, full_matrices=False)
        U, S, Vt = (Q @ Uq)[:, :d + 1], S[:d + 1], Vt[:d + 1, :]
        order = np.argsort(S)[::-1]
        S, U, Vt = S[order], U[:, order], Vt[order, :]
    else:
        k = d + 1  # one spare: the top-d cut must not sit on a tie
        rng = np.random.default_rng(seed)
        v0 = rng.normal(size=n)
        U, S, Vt = svds(C, k=k, which="LM", v0=v0,
                        maxiter=(maxiter or n), tol=tol)
        order = np.argsort(S)[::-1]
        S, U = S[order], U[:, order]
    assert S[d - 1] > 1e-10, f"rank-deficient projection at d={d}"
    assert S[d - 1] > S[d] * (1.0 + 1e-6), (
        f"top-{d} cut sits on a near-tie: {S[d-1]:.6g} vs {S[d]:.6g}")
    bank = U[:, :d] * S[:d]
    bank = bank - bank.mean(axis=0)
    smin = float(np.linalg.svd(bank, compute_uv=False).min())
    return bank, {"n_regions": int(bank.shape[0]), "d": d,
                  "sigma_min": smin,
                  "top_singular_values": [float(x) for x in S[:d]],
                  "path": f"sparse-{method}"}
    """Same contract as project_bank, without densifying.

    C = A - 1 m^T (column-centered) never materializes: svds runs on a
    LinearOperator whose matvec/rmatvec apply the centering implicitly.
    Needed past ~10k neurons (MaleCNS is 164k^2 dense = 200 GB).
    """
    import scipy.sparse as sp
    from scipy.sparse.linalg import LinearOperator, svds

    A = W.tocsr() if hasattr(W, "tocsr") else sp.csr_matrix(W)
    n = A.shape[0]
    assert A.shape[0] == A.shape[1], "square connectome expected"
    col_sum = np.asarray(A.sum(axis=0)).ravel()
    m = col_sum / n  # column means; C = A - 1 m^T

    # C = A - 1 m^T, nunca formada. Las cuatro caras se dan EXPLICITAS: la ruta
    # randomizada evalua C.T @ Y con Y de (n,p), y el matmat por defecto de scipy
    # aplica rmatvec columna a columna -- ahi `m * y.sum()` es (n,) contra un y de
    # (n,1), que NO falla: difunde a (n,n) y revienta al reshape ("cannot reshape
    # array of size 89401 into shape (299,1)"). Un bloque de dos dimensiones no es
    # un vector con una columna de mas.
    ones = np.ones(n)

    def matvec(x):
        x = np.asarray(x).reshape(-1)
        return A @ x - m @ x

    def rmatvec(y):
        y = np.asarray(y).reshape(-1)
        return A.T @ y - m * y.sum()

    def matmat(X):
        X = np.asarray(X)
        return A @ X - np.outer(ones, m @ X)

    def rmatmat(Y):
        Y = np.asarray(Y)
        return A.T @ Y - np.outer(m, Y.sum(axis=0))

    C = LinearOperator((n, n), matvec=matvec, rmatvec=rmatvec,
                       matmat=matmat, rmatmat=rmatmat, dtype=np.float64)
    k = d + 1  # one spare: the top-d cut must not sit on a tie
    rng = np.random.default_rng(seed)
    v0 = rng.normal(size=n)
    U, S, Vt = svds(C, k=k, which="LM", v0=v0,
                    maxiter=(maxiter or n), tol=tol)
    order = np.argsort(S)[::-1]
    S, U = S[order], U[:, order]
    assert S[d - 1] > 1e-10, f"rank-deficient projection at d={d}"
    assert S[d - 1] > S[d] * (1.0 + 1e-6), (
        f"top-{d} cut sits on a near-tie: {S[d-1]:.6g} vs {S[d]:.6g}")
    bank = U[:, :d] * S[:d]
    bank = bank - bank.mean(axis=0)
    smin = float(np.linalg.svd(bank, compute_uv=False).min())
    return bank, {"n_regions": int(bank.shape[0]), "d": d,
                  "sigma_min": smin,
                  "top_singular_values": [float(x) for x in S[:d]],
                  "path": "sparse-svds"}


def transverse_min(cp: np.ndarray, sc: float) -> float:
    """Smallest eigenvalue of the transverse operator at scale sc (T = 1/sc)."""
    d = cp.shape[1]
    C = sc * cp
    p = np.zeros(d)
    reg = np.vstack([C, p])
    a = reg @ p
    w = np.exp(a - a.max())
    w /= w.sum()
    h = hess_phi(p, reg)
    return float(np.linalg.eigvalsh(h - w[-1] * (np.eye(d) + np.outer(p, p))).min())


def settle(cp: np.ndarray, eta: float, seed: int = 0,
           max_iters: int = 5000000, check_every: int = 20000,
           gtol: float = 1e-10) -> tuple[np.ndarray, int, float]:
    """Integrate the symmetric pair to gradient convergence (paper's own
    multistability criterion is gradient < 1e-8; we use 1e-10).  Fixed iter
    budgets under-measure slow transverse escapes: at f=0.95 the growth rate
    is eta*|tmin| ~ 1e-5/iter, so 80k iters cannot grow a 1e-4 seed to O(1).

    No per-step allocation: the two region buffers are filled once and only
    the opponent row is rewritten, so 164k-region banks cost one matvec per
    half-step instead of two 5 MB vstacks.  Bit-identical dynamics to
    delay_general_softmax.step (same affinities, same softmax, same update).
    """
    from delay_general_softmax import grad_phi  # noqa: E402
    d = cp.shape[1]
    rp = np.empty((cp.shape[0] + 1, d))
    rp[:-1] = cp
    re_ = np.empty((cp.shape[0] + 1, d))
    re_[:-1] = cp
    y = 1e-4 * np.random.default_rng(seed).normal(size=2 * d)
    done = 0
    for done in range(0, max_iters, check_every):
        for _ in range(check_every):
            rp[-1] = y[d:]
            re_[-1] = y[:d]
            pp = y[:d] - eta * grad_phi(y[:d], rp)
            ee = y[d:] - eta * grad_phi(y[d:], re_)
            y = np.concatenate([pp, ee])
        if float(np.linalg.norm(pseudo_gradient(y, cp, cp, d))) < gtol:
            done += check_every
            break
    g = float(np.linalg.norm(pseudo_gradient(y, cp, cp, d)))
    return y, done, g


def run_case(name: str, bank: np.ndarray, meta: dict,
             eta: float = 0.05, max_iters: int = 5000000) -> dict:
    d = bank.shape[1]
    smin = meta["sigma_min"]
    predicted = 1.0 / smin
    lo, hi = 0.05 * predicted, 20.0 * predicted
    for _ in range(60):
        mid = (lo + hi) / 2
        if transverse_min(bank, mid) < 0:
            lo = mid
        else:
            hi = mid
    rel_err = abs(lo - predicted) / predicted
    # asymmetry just below threshold (paper uses 0.95 * bisected)
    cp = 0.95 * lo * bank
    y, iters_095, grad_095 = settle(cp, eta, max_iters=max_iters)
    asym_095 = float(np.linalg.norm(y[:d] - y[d:]))
    origin_res = float(np.linalg.norm(pseudo_gradient(np.zeros(2 * d), cp, cp, d)))
    amps = {}
    for f in (0.95, 0.90):
        C = f * predicted * bank
        z, iters_f, grad_f = settle(C, eta, max_iters=max_iters)
        a = float(np.linalg.norm(z[:d] - z[d:]))
        amps[f"asymmetry_at_{f}"] = a
        amps[f"amplitude_at_{f}"] = a / float(np.sqrt(1 - f * f))
        amps[f"iters_at_{f}"] = iters_f
        amps[f"grad_at_{f}"] = grad_f
    verdict = {
        "threshold_matches": bool(rel_err <= REL_TOL),
        "amplitudes_in_band": bool(all(AMP_BAND[0] <= amps[f"amplitude_at_{f}"] <= AMP_BAND[1]
                                       for f in (0.95, 0.90))),
        "differentiates_below_threshold": bool(asym_095 > 1e-3),
        "settled": bool(all(amps[f"grad_at_{f}"] < 1e-8 for f in (0.95, 0.90))),
    }
    return {"case": name, **meta, "d_regions_dim": d,
            "predicted_critical_strength": predicted,
            "bisected_critical_strength": float(lo),
            "relative_threshold_error": rel_err,
            "origin_gradient_norm": origin_res,
            "asymmetry_at_0_95_critical": asym_095, **amps,
            "verdict": verdict,
            "PASS": all(verdict.values())}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--out", type=Path, default=OUT)
    ap.add_argument("--ds", nargs="+", default=["worm", "larval"],
                    choices=["worm", "larval", "malecns", "synthetic"])
    ap.add_argument("--dims", nargs="+", type=int, default=[4, 6, 8])
    ap.add_argument("--sparse", action="store_true",
                    help="top-d bank via implicit sparse SVD (for graphs too big "
                         "to densify); validated against the dense path on larval")
    ap.add_argument("--block", type=int, default=0,
                    help="use only the first N neurons (0 = full graph); "
                         "same wiring, smaller bank, declared in output")
    ap.add_argument("--max-iters", type=int, default=5000000)
    ap.add_argument("--tol", type=float, default=1e-6,
                    help="ARPACK tolerance for the sparse bank path")
    ap.add_argument("--method", choices=["randomized", "arpack"],
                    default="randomized",
                    help="sparse top-d eigensolver (randomized is gap-independent)")
    ap.add_argument("--svds-maxiter", type=int, default=None,
                    help="ARPACK iteration cap (default: matrix dimension)")
    args = ap.parse_args()

    cases = []
    if "worm" in args.ds:
        W, m = load_worm()
        for d in args.dims:
            bank, meta = project_bank(W, d)
            cases.append((f"worm-full/d={d}", bank, {**meta, "substrate": "c-elegans",
                                                      "n_neurons": m["n_neurons"]}))
    if "larval" in args.ds:
        W, m = load_larval()
        if args.block:
            W = W[:args.block, :args.block]
            m = {**m, "n_neurons": args.block, "block": args.block}
        for d in args.dims:
            proj = project_bank_sparse if args.sparse else project_bank
            bank, meta = (proj(W, d, tol=args.tol, maxiter=args.svds_maxiter,
                               method=args.method)
                          if args.sparse else proj(W, d))
            cases.append((f"larval-{'full' if not args.block else f'b{args.block}'}/d={d}",
                          bank, {**meta, "substrate": "drosophila-larva",
                                 "n_neurons": m["n_neurons"]}))
    if "malecns" in args.ds:
        W, m = load_malecns()
        if args.block:
            W = W[:args.block, :args.block]
            m = {**m, "n_neurons": args.block, "block": args.block}
        for d in args.dims:
            bank, meta = project_bank_sparse(W, d, tol=args.tol,
                                             maxiter=args.svds_maxiter,
                                             method=args.method)
            cases.append((f"malecns-{'full' if not args.block else f'b{args.block}'}/d={d}",
                          bank,
                          {**meta, "substrate": "drosophila-malecns",
                           "n_neurons": m["n_neurons"]}))
    if "synthetic" in args.ds:
        from delay_general_softmax import make_banks
        for d in args.dims:
            cp0, _ = make_banks(d, max(d + 1, 6), seed=0)
            cp0 = cp0 - cp0.mean(axis=0)
            smin = float(np.linalg.svd(cp0, compute_uv=False).min())
            cases.append((f"synthetic-control/d={d}", cp0,
                          {"substrate": "synthetic-control", "sigma_min": smin,
                           "n_regions": int(cp0.shape[0]), "d": d}))

    import numpy as _np
    import scipy as _sp

    def write_payload(rows):
        payload = {"protocol": "delay_general_softmax.critical_temperature + universal_amplitude; "
                               "banks = top-d right-singular projection of column-centered connectome",
                   "args": {"ds": args.ds, "dims": args.dims, "block": args.block,
                            "max_iters": args.max_iters, "eta": 0.05,
                            "seed_dynamics": 0, "gtol": 1e-10,
                            "tol": args.tol, "svds_maxiter": args.svds_maxiter,
                            "method": args.method,
                            "numpy": _np.__version__, "scipy": _sp.__version__},
                   "bands": {"relative_threshold_tolerance": REL_TOL,
                             "amplitude_band": list(AMP_BAND)},
                   "rows": rows,
                   "n_pass": sum(r["PASS"] for r in rows), "n_total": len(rows)}
        args.out.write_text(json.dumps(payload, indent=1) + "\n")
        return payload

    rows = []
    for name, bank, meta in cases:
        row = run_case(name, bank, meta, max_iters=args.max_iters)
        rows.append(row)
        flag = "PASS" if row["PASS"] else "FAIL"
        print(f"[{flag}] {name}: pred={row['predicted_critical_strength']:.6f} "
              f"bis={row['bisected_critical_strength']:.6f} "
              f"rel={row['relative_threshold_error']:.2e} "
              f"amp095={row['amplitude_at_0.95']:.4f} amp090={row['amplitude_at_0.9']:.4f}",
              flush=True)
        # partial write per case: a later case must never take earlier ones down
        write_payload(rows)

    payload = write_payload(rows)
    print(f"wrote {args.out}: {payload['n_pass']}/{payload['n_total']} PASS", flush=True)
    return 0 if payload["n_pass"] == payload["n_total"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
