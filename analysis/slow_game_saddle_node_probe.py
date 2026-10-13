#!/usr/bin/env python3
"""Where does the slow rule game on F lose stability?  At a saddle-node, not a Hopf.

Companion to `analysis/scale_ray_no_nash_probe.py` and
`sources/rayo-de-escala-sin-nash-miope-2026-10-01.md`.  Gauge-invariant rules A = Wq^T Wk,
-ln Z + weight decay, F with live EMA, relative to the conserved leaf.

Three measurements:

1. SPECTRUM.  At every stationary point the probe finds, J = D_A gbar has a REAL spectrum
   (to finite-difference accuracy).  The direct block mu I - (1/T^2) Cov_w(r) (x) q q^T is
   symmetric -- ln Z is convex in A -- and the low-rank indirect term through x*(A) never
   supplied a rotation.  A Hopf crossing (Apendice K.1) needs a complex pair: none here.

2. WHERE kappa_0 CHANGES SIGN.  Schur: det J = det DG / det H_s, with DG the Jacobian of
   the joint system and H_s its fast block.  A real eigenvalue of J can change sign only at a
   JOINT FOLD (det DG = 0: a genuine slow bifurcation, kappa_0 -> 0 continuously) or at a FAST
   FOLD (det H_s = 0: a pole of J, where fast stability is lost anyway).

3. A SADDLE-NODE INSIDE THE FAST-STABLE REGION.  Continuing a saddle (kappa_0 < 0) in the leaf
   constant kappa_P, the critical real eigenvalue passes through zero at a turning point and
   the branch returns with kappa_0 > 0, the fast layer stable (rho < 1) on both sides.

Usage:   python3 analysis/slow_game_saddle_node_probe.py
Artifact: artifacts/slow_game_saddle_node_probe.json
"""

from __future__ import annotations

import json
import os
from pathlib import Path

# Determinism: multithreaded BLAS changes summation order, which flips Newton
# convergence for starts near a basin boundary -- two runs of the same code found
# 24 and 25 stationary points.  One thread makes the multistart reproducible.
for _v in ("OPENBLAS_NUM_THREADS", "OMP_NUM_THREADS", "MKL_NUM_THREADS"):
    os.environ.setdefault(_v, "1")

import numpy as np  # noqa: E402

import scale_ray_no_nash_probe as pr

ROOT = Path(__file__).resolve().parent.parent
ARTIFACT = ROOT / "artifacts" / "slow_game_saddle_node_probe.json"

T, MU, LAM, BETA = pr.T, pr.MU, pr.LAM, pr.BETA
SEED, VSIGN = 1, 1.0


def model(G: pr.Game, x0):
    uP, uE = (np.linalg.svd(W)[0][:, 0] for W in (G.WvP, G.WvE))
    vP, vE = (np.linalg.svd(W)[2][0] * np.linalg.svd(W)[1][0] for W in (G.WvP, G.WvE))
    nP, nE = np.array([-uP[1], uP[0]]), np.array([-uE[1], uE[0]])
    return dict(CP=G.CP, CE=G.CE, uP=uP, vP=vP, uE=uE, vE=vE, nP=nP, nE=nE,
                kP=float(nP @ x0[0:2]), kE=float(nE @ x0[4:6]))


def cent(q, regs, A):
    a = regs @ A.T @ q / T
    w = np.exp(a - a.max())
    w /= w.sum()
    return w @ regs


def system(z, m):
    """(A_P, A_E, p, e): slow field, W_v c = 0 (via v . c), leaf constraints."""
    AP, AE, p, e = z[0:4].reshape(2, 2), z[4:8].reshape(2, 2), z[8:10], z[10:12]
    cP = cent(p, np.vstack([m["CP"], e]), AP)
    cE = cent(e, np.vstack([m["CE"], p]), AE)
    return np.concatenate([(-np.outer(p, cP) / T + MU * AP).ravel(),
                           (-np.outer(e, cE) / T + MU * AE).ravel(),
                           [m["vP"] @ cP, m["vE"] @ cE, m["nP"] @ p - m["kP"], m["nE"] @ e - m["kE"]]])


def newton(f, x):
    for _ in range(60):
        r = f(x)
        if np.linalg.norm(r) < 1e-13:
            return x, True
        x = x - np.linalg.lstsq(pr.jac(f, x), r, rcond=None)[0]
        if not np.all(np.isfinite(x)):
            return x, False
    return x, bool(np.linalg.norm(f(x)) < 1e-10)


def blocks(z, m):
    Jg = pr.jac(lambda q: system(q, m), z)
    J = Jg[:8, :8] - Jg[:8, 8:] @ np.linalg.solve(Jg[8:, 8:], Jg[8:, :8])
    return J, float(np.linalg.det(Jg)), float(np.linalg.det(Jg[8:, 8:]))


def rho_leaf(z, m, eta=pr.ETA):
    AP, AE = z[0:4].reshape(2, 2), z[4:8].reshape(2, 2)

    def F(x):
        p, pp, e, ee = x[0:2], x[2:4], x[4:6], x[6:8]
        cP = cent(p, np.vstack([m["CP"], e]), AP)
        cE = cent(e, np.vstack([m["CE"], p]), AE)
        return np.concatenate([(1 - LAM) * p + LAM * pp + eta * m["uP"] * (m["vP"] @ cP),
                               (1 - BETA) * pp + BETA * p,
                               (1 - LAM) * e + LAM * ee + eta * m["uE"] * (m["vE"] @ cE),
                               (1 - BETA) * ee + BETA * e])

    x = np.concatenate([z[8:10], z[8:10], z[10:12], z[10:12]])
    DF = pr.jac(F, x)
    cols = []
    for u, n, off in ((m["uP"], m["nP"], 0), (m["uE"], m["nE"], 4)):
        for v in ([*u, 0, 0], [0, 0, *u], [LAM * n[0], LAM * n[1], -BETA * n[0], -BETA * n[1]]):
            c = np.zeros(8)
            c[off:off + 4] = v
            cols.append(c)
    Q = np.array(cols).T
    R = np.linalg.lstsq(Q, DF @ Q, rcond=None)[0]
    return float(max(abs(np.linalg.eigvals(R))))


def stationary_points(seed, vsign):
    G = pr.Game(seed, False, vsign)
    rng = np.random.default_rng(seed + 7)
    x0 = np.concatenate([np.tile(rng.normal(size=2), 2), np.tile(rng.normal(size=2), 2)])
    m = model(G, x0)
    Q, _ = G.leaf_basis()
    Qp = np.linalg.pinv(Q)
    out = []
    for _ in range(pr.TRIES):
        def joint(zz):
            x = x0 + Q @ zz[8:]
            return np.concatenate([Qp @ (G.F(x, zz[:8]) - x), G.g(x, zz[:8])])

        zz, ok = pr.newton(joint, np.concatenate([rng.normal(size=8) * 1.5, rng.normal(size=6) * 0.5]))
        if not ok or np.linalg.norm(zz[:8]) < 1e-6:
            continue
        x = x0 + Q @ zz[8:]
        z = np.concatenate([zz[:8], x[0:2], x[4:6]])
        z, ok = newton(lambda q: system(q, m), z)          # same point, in the explicit system
        if ok and all(np.linalg.norm(z - f) > 1e-6 for f in out):
            out.append(z)
    return m, out


def spectrum_survey():
    rows = []
    for seed in pr.SEEDS:
        for vs in (-1.0, 1.0):
            m, pts = stationary_points(seed, vs)
            for z in pts:
                ev = np.linalg.eigvals(blocks(z, m)[0])
                # imaginary parts relative to the eigenvalue spacing: a split of a near-
                # degenerate cluster (the mu-multiplet) is finite-difference noise, not rotation
                rows.append({"seed": seed, "value_sign": vs, "kappa0": float(ev.real.min()),
                             "max_abs_imag": float(abs(ev.imag).max())})
    return rows


def saddle_node():
    """Adaptive pseudo-arclength from the saddle at dkP = 0 -- no natural-parameter steps,
    which jump between nearby branches (they did: two codes, same start, different
    branches at dkP = -0.55).  The step shrinks whenever the corrector struggles or the
    tangent turns sharply; a turning point is a sign change of the tangent's lambda part."""
    m, pts = stationary_points(SEED, VSIGN)
    sad = [z for z in pts if np.linalg.eigvals(blocks(z, m)[0]).real.min() < 0
           and rho_leaf(z, m) < 1]
    z = sad[0]
    base = dict(m)

    def H(w):
        m["kP"] = base["kP"] + w[-1]
        return system(w[:-1], m)

    def tangent(w, prev=None):
        ns = np.linalg.svd(pr.jac(H, w))[2][-1]
        return -ns if (prev is not None and ns @ prev < 0) else ns

    w = np.concatenate([z, [0.0]])
    t = tangent(w)
    t = t if t[-1] < 0 else -t
    ev = np.linalg.eigvals(blocks(w[:-1], m)[0])
    crit = ev[np.argmin(ev.real)]
    ds, arc, turns = 0.01, [], []
    for step in range(20000):
        ok = False
        while ds >= 1e-5:
            wp = w + ds * t
            for it in range(25):
                r = np.concatenate([H(wp), [t @ (wp - (w + ds * t))]])
                wp = wp - np.linalg.solve(np.vstack([pr.jac(H, wp), t]), r)
                if np.linalg.norm(r) < 1e-12:
                    break
            tn = tangent(wp, t)
            if np.linalg.norm(r) < 1e-10 and tn @ t > np.cos(0.05):
                ok = True
                break
            ds /= 2
        if not ok:
            break
        if np.sign(tn[-1]) != np.sign(t[-1]):
            turns.append(len(arc))
        w, t = wp, tn
        ds = min(ds * 1.3 if it < 4 else ds, 0.05)
        J, dG, dH = blocks(w[:-1], m)
        ev = np.linalg.eigvals(J)
        crit = ev[np.argmin(abs(ev - crit))]
        arc.append({"dkP": float(w[-1]), "critical_eig": float(crit.real),
                    "second_lowest_real": float(np.sort(ev.real)[1]),
                    "rho_leaf": rho_leaf(w[:-1], m), "det_Hs": dH, "norm_A": float(np.linalg.norm(w[:8]))})
        if turns and len(arc) > turns[0] + 40:
            break
    assert turns, "no turning point reached"
    k = turns[0]
    window = arc[max(0, k - 40):k + 40]
    turn = min(window, key=lambda r: r["dkP"])
    before, after = arc[max(0, k - 40):k], arc[k:k + 40]
    return {"arc_near_fold": window, "n_arc_steps_to_fold": k, "turning_point": turn,
            "path_from_start": {"rho_max": max(r["rho_leaf"] for r in arc[:k]),
                                "det_Hs_sign_changes": sum(
                                    (a["det_Hs"] > 0) != (b["det_Hs"] > 0) for a, b in zip(arc[:k], arc[1:k]))},
            "summary": {
                "fold_dkP": turn["dkP"],
                "critical_eig_at_turn": turn["critical_eig"],
                "before_fold_critical_eig_max": max(r["critical_eig"] for r in before),
                "after_fold_critical_eig_min": min(r["critical_eig"] for r in after),
                "second_eig_min_near_fold": min(r["second_lowest_real"] for r in window),
                "rho_max_near_fold": max(r["rho_leaf"] for r in window),
                "n_before": len(before), "n_after": len(after)}}


def neighbouring_branch_fold():
    """The fast-stable saddle-node, on the branch NEXT to the saddle's.

    Natural-parameter continuation (fixed dkP steps) from the same saddle crosses onto a
    neighbouring branch near dkP ~ -0.52 (where rho briefly exceeds 1); which neighbour it
    lands on depends on rounding, so it is pinned here: W_v built from its exact rank-one
    factors, 111 steps to dkP = -0.55, single-threaded.  The fold itself is then verified
    LOCALLY by fine pseudo-arclength (ds = 0.002), tracking the critical eigenvalue.  What
    this does NOT show: that the fold is on the saddle's own branch (it is not)."""
    G = pr.Game(SEED, False, VSIGN)
    rng = np.random.default_rng(SEED)
    rng.normal(size=(3, 2)); rng.normal(size=(3, 2))
    fac = []
    for _ in range(2):
        u = rng.normal(size=(2, 1))[:, 0]
        v = rng.normal(size=(1, 2))[0] / np.sqrt(2)
        fac.append((VSIGN * u, v))
    rng0 = np.random.default_rng(SEED + 7)
    x0 = np.concatenate([np.tile(rng0.normal(size=2), 2), np.tile(rng0.normal(size=2), 2)])
    (uP, vP), (uE, vE) = fac
    nP, nE = np.array([-uP[1], uP[0]]), np.array([-uE[1], uE[0]])
    m = dict(CP=G.CP, CE=G.CE, uP=uP, vP=vP, uE=uE, vE=vE, nP=nP, nE=nE,
             kP=float(nP @ x0[0:2]), kE=float(nE @ x0[4:6]))
    _, pts = stationary_points(SEED, VSIGN)
    z = [q for q in pts if np.linalg.eigvals(blocks(q, m)[0]).real.min() < 0][0]
    base = dict(m)
    for lam in np.linspace(0, -0.55, 111):
        m["kP"] = base["kP"] + lam
        z, ok = newton(lambda q: system(q, m), z)
        assert ok, lam

    def H(w):
        m["kP"] = base["kP"] + w[-1]
        return system(w[:-1], m)

    def tangent(w, prev=None):
        ns = np.linalg.svd(pr.jac(H, w))[2][-1]
        return -ns if (prev is not None and ns @ prev < 0) else ns

    w = np.concatenate([z, [-0.55]])
    t = tangent(w)
    t = t if t[-1] < 0 else -t
    ev = np.linalg.eigvals(blocks(w[:-1], m)[0])
    crit = ev[np.argmin(ev.real)]
    arc, turn_at = [], None
    for step in range(1200):
        wp = w + 0.002 * t
        for _ in range(30):
            r = np.concatenate([H(wp), [t @ (wp - (w + 0.002 * t))]])
            wp = wp - np.linalg.solve(np.vstack([pr.jac(H, wp), t]), r)
            if np.linalg.norm(r) < 1e-12:
                break
        tn = tangent(wp, t)
        if turn_at is None and np.sign(tn[-1]) != np.sign(t[-1]):
            turn_at = len(arc)
        w, t = wp, tn
        J, dG, dH = blocks(w[:-1], m)
        ev = np.linalg.eigvals(J)
        crit = ev[np.argmin(abs(ev - crit))]
        arc.append({"dkP": float(w[-1]), "critical_eig": float(crit.real),
                    "second_lowest_real": float(np.sort(ev.real)[1]),
                    "rho_leaf": rho_leaf(w[:-1], m), "det_Hs": dH})
        if turn_at is not None and len(arc) > turn_at + 60:
            break
    assert turn_at is not None, "no turning point on the neighbouring branch"
    window = arc[max(0, turn_at - 60):turn_at + 60]
    before, after = arc[max(0, turn_at - 60):turn_at], arc[turn_at:turn_at + 60]
    turn = min(window, key=lambda r: r["dkP"])
    return {"start_at_dkP_minus_0_55": {"kappa0": float(np.linalg.eigvals(blocks(z, m)[0]).real.min()),
                                        "rho_leaf": rho_leaf(z, m)},
            "arc_near_fold": window, "turning_point": turn,
            "summary": {"fold_dkP": turn["dkP"], "critical_eig_at_turn": turn["critical_eig"],
                        "before_fold_critical_eig_max": max(r["critical_eig"] for r in before),
                        "after_fold_critical_eig_min": min(r["critical_eig"] for r in after),
                        "second_eig_min_near_fold": min(r["second_lowest_real"] for r in window),
                        "rho_max_near_fold": max(r["rho_leaf"] for r in window),
                        "det_Hs_max_near_fold": max(r["det_Hs"] for r in window),
                        "n_before": len(before), "n_after": len(after)}}


def main() -> None:
    spec = spectrum_survey()
    sn = saddle_node()
    nb = neighbouring_branch_fold()
    out = {"spectrum": spec,
           "spectrum_summary": {"n_points": len(spec),
                                "max_abs_imag": max(r["max_abs_imag"] for r in spec)},
           "saddle_branch": sn,
           "neighbouring_branch_fold": nb}
    text = json.dumps(out, indent=2)
    ARTIFACT.write_text(text + "\n", encoding="utf-8")
    print(json.dumps({"spectrum": out["spectrum_summary"], "saddle_branch": sn["summary"],
                      "neighbouring_branch_fold": nb["summary"]}, indent=2))


if __name__ == "__main__":
    main()
