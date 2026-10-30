#!/usr/bin/env python3
"""Does Teorema 1 have an instance on the coupled map F itself?

Numerical companion to `coq/theories/ScaleRayNoMyopicNash.v` and to
`sources/rayo-de-escala-sin-nash-miope-2026-10-01.md`.

The object is F of paper 2.2 with the EMA teachers LIVE, x = (p, p', e, e'):
    p+  = (1-lam) p + lam p' + eta Wv^P <r>_w ,   p'+ = (1-beta) p' + beta p
and symmetrically for e, where P attends to the regions [C_P ; e] and E to [C_E ; p].
The slow objective is the paper's -ln Z plus weight decay mu/2 |theta|^2.

Three measurements, one per claim:

1. LEAVES.  With Wv singular, every l with l^T Wv = 0 makes l.(beta p + lam p')
   a conserved quantity of F (`value_kernel_gives_a_conserved_leaf`), so D_xF has
   an eigenvalue 1 on the full space.  Measured: drift of the invariant along a
   trajectory, and the eigenvalue.  Together with the frozen-game theorem
   (Wv injective => gbar == 0) this is why fast stability has to be stated
   RELATIVE TO THE LEAF; the leaf does not depend on theta because Wv never learns.

2. FACTORIZED RULES theta = (Wq, Wk).  At every non-trivial joint fixed point
   (fast fixed point on the leaf + slow stationarity) the Rayleigh quotient of the
   DIRECT own-Hessian along the player's scale ray equals -4 Var_w(alpha)/(T^2|theta_X|^2)
   (`ray_second_derivative`): no point is a myopic Nash.  Measured also: the FULL
   reduced Jacobian J (through x*(theta)) along the same ray, and kappa_0 = min Re spec J.

3. GAUGE-INVARIANT RULES A = Wq^T Wk with penalty mu/2 ||A||_F^2.  Degree 1 instead of 2: no
   forced sign.  NOTE (2026-10-08): this changes the PENALTY as well as removing the gauge.  The
   factorized game's own quotient carries mu ||A||_F (Proposicion 23(iv)), which keeps the ray
   saddle; `regularizer_degree_probe.py` separates the two.
   Fast stability on the leaf is decided by the continuous-time behaviour Jacobian
   M (restricted to range Wv^P x range Wv^E) being Hurwitz -- which, like J, does
   not depend on (eta, lam, beta).  An instance of Teorema 1(i) on F is a joint
   fixed point with max Re spec M < 0 and kappa_0 > 0.

Usage:   python3 analysis/scale_ray_no_nash_probe.py
Artifact: artifacts/scale_ray_no_nash_probe.json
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

ROOT = Path(__file__).resolve().parent.parent
ARTIFACT = ROOT / "artifacts" / "scale_ray_no_nash_probe.json"

T = 1.0
LAM, BETA, ETA, MU = 0.3, 0.3, 0.1, 0.05
D, R, RV = 2, 3, 1
SEEDS = range(12)
TRIES = 25


# ----------------------------------------------------------------- numerics


def jac(f, x, h=1e-7):
    f0 = f(x)
    J = np.zeros((f0.size, x.size))
    for i in range(x.size):
        dx = np.zeros_like(x)
        dx[i] = h
        J[:, i] = (f(x + dx) - f(x - dx)) / (2 * h)
    return J


def newton(f, x, tol=1e-12, it=200):
    for _ in range(it):
        r = f(x)
        n = np.linalg.norm(r)
        if not np.isfinite(n):
            return x, False
        if n < tol:
            return x, True
        dx = np.linalg.lstsq(jac(f, x), -r, rcond=None)[0]
        t = 1.0
        while t > 1e-4 and not np.linalg.norm(f(x + t * dx)) < n:
            t /= 2
        x = x + t * dx
    return x, bool(np.linalg.norm(f(x)) < 1e-9)


# ----------------------------------------------------------------- the game


class Game:
    """F with live EMA; `factorized` picks theta_X = (Wq, Wk) or theta_X = A."""

    def __init__(self, seed: int, factorized: bool, vsign: float = -1.0, d=D, r=R, rv=RV):
        rng = np.random.default_rng(seed)
        self.d, self.factorized, self.vsign = d, factorized, vsign
        self.CP = rng.normal(size=(r, d))
        self.CE = rng.normal(size=(r, d))

        def lowrank():
            return vsign * (rng.normal(size=(d, rv)) @ rng.normal(size=(rv, d))) / np.sqrt(d)

        self.WvP, self.WvE = lowrank(), lowrank()
        self.nth = (4 if factorized else 2) * d * d

    def rules(self, v):
        d = self.d
        m = [v[i * d * d:(i + 1) * d * d].reshape(d, d) for i in range(self.nth // (d * d))]
        return (m[0].T @ m[1], m[2].T @ m[3]) if self.factorized else (m[0], m[1])

    def measure(self, x, v):
        """per player: (centroid, weights, valences, regions, own state)"""
        p, _, e, _ = np.split(x, 4)
        AP, AE = self.rules(v)
        out = []
        for q, regs, A in ((p, np.vstack([self.CP, e]), AP), (e, np.vstack([self.CE, p]), AE)):
            a = regs @ A.T @ q / T
            w = np.exp(a - a.max())
            w /= w.sum()
            out.append((w @ regs, w, a * T, regs, q))
        return out

    def F(self, x, v):
        p, pp, e, ee = np.split(x, 4)
        (cP, *_), (cE, *_) = self.measure(x, v)
        return np.concatenate([(1 - LAM) * p + LAM * pp + ETA * self.WvP @ cP,
                               (1 - BETA) * pp + BETA * p,
                               (1 - LAM) * e + LAM * ee + ETA * self.WvE @ cE,
                               (1 - BETA) * ee + BETA * e])

    def g(self, x, v):
        """myopic slow field of -ln Z + mu/2 |theta|^2, each player in its own rules"""
        d = self.d
        (cP, *_, qP), (cE, *_, qE) = self.measure(x, v)
        if not self.factorized:
            return np.concatenate([(-np.outer(qP, cP) / T).ravel(),
                                   (-np.outer(qE, cE) / T).ravel()]) + MU * v
        m = [v[i * d * d:(i + 1) * d * d].reshape(d, d) for i in range(4)]
        gP = [-np.outer(m[1] @ cP, qP) / T, -np.outer(m[0] @ qP, cP) / T]
        gE = [-np.outer(m[3] @ cE, qE) / T, -np.outer(m[2] @ qE, cE) / T]
        return np.concatenate([q.ravel() for q in gP + gE]) + MU * v

    def leaf_basis(self):
        d, rows = self.d, []
        for Wv, off in ((self.WvP, 0), (self.WvE, 2 * d)):
            _, S, Vt = np.linalg.svd(Wv.T)
            for n in Vt[int(np.sum(S > 1e-9)):]:
                r = np.zeros(4 * d)
                r[off:off + d], r[off + d:off + 2 * d] = BETA * n, LAM * n
                rows.append(r)
        _, _, Vt = np.linalg.svd(np.array(rows))
        return Vt[len(rows):].T, np.array(rows)


def hurwitz_margin(G, x, v, h=1e-7):
    """max Re spec of the behaviour Jacobian on range(Wv^P) x range(Wv^E)"""
    d = G.d

    def beh(pe):
        xx = np.concatenate([pe[:d], pe[:d], pe[d:], pe[d:]])
        (cP, *_), (cE, *_) = G.measure(xx, v)
        return np.concatenate([G.WvP @ cP, G.WvE @ cE])

    UP = np.linalg.svd(G.WvP)[0][:, :RV]
    UE = np.linalg.svd(G.WvE)[0][:, :RV]
    B = np.block([[UP, np.zeros((d, RV))], [np.zeros((d, RV)), UE]])
    p, _, e, _ = np.split(x, 4)
    return float(max(np.linalg.eigvals(B.T @ jac(beh, np.concatenate([p, e]), h) @ B).real))


def stationary_points(seed: int, factorized: bool, vsign: float = -1.0):
    G = Game(seed, factorized, vsign)
    rng = np.random.default_rng(seed + 7)
    d = G.d
    x0 = np.concatenate([np.tile(rng.normal(size=d), 2), np.tile(rng.normal(size=d), 2)])
    Q, _ = G.leaf_basis()
    Qp = np.linalg.pinv(Q)
    n = G.nth
    found = {}
    for _ in range(TRIES):
        def joint(z):
            x = x0 + Q @ z[n:]
            return np.concatenate([Qp @ (G.F(x, z[:n]) - x), G.g(x, z[:n])])

        z, ok = newton(joint, np.concatenate([rng.normal(size=n) * (1.0 if factorized else 1.5),
                                              rng.normal(size=Q.shape[1]) * 0.5]))
        if not ok or np.linalg.norm(z[:n]) < 1e-6:
            continue
        key = round(float(np.linalg.norm(z[:n])), 5)
        if key in found:
            continue
        v, y = z[:n], z[n:]
        x = x0 + Q @ y

        def gbar(vv):
            yy, _ = newton(lambda q: Qp @ (G.F(x0 + Q @ q, vv) - x0 - Q @ q), y)
            return G.g(x0 + Q @ yy, vv)

        J = jac(gbar, v, 1e-5)
        DF = jac(lambda zz: G.F(zz, v), x, 1e-6)
        row = {"seed": seed, "value_sign": vsign, "norm_theta": key,
               "rho_leaf": float(max(abs(np.linalg.eigvals(Qp @ DF @ Q)))),
               "joint_residual": float(np.linalg.norm(joint(z))),
               "kappa0": float(min(np.linalg.eigvals(J).real)),
               "hurwitz_margin": hurwitz_margin(G, x, v),
               "hurwitz_margin_coarse_h": hurwitz_margin(G, x, v, h=1e-5),
               "max_weight": float(max(m[1].max() for m in G.measure(x, v)))}
        if factorized:
            # the ROTATION gauge (Wq, Wk) -> (O Wq, O Wk) leaves A and the weight decay
            # invariant, so J has an exact zero eigenvalue at every stationary point with
            # non-zero rules (`rg_rotation_gauge_is_a_zero_eigenvector`): kappa_0 <= 0 always.
            row["min_abs_eig"] = float(min(abs(np.linalg.eigvals(J))))
            Jdir = jac(lambda vv: G.g(x, vv), v, 1e-5)
            half = n // 2
            rays = []
            for X, (lo, hi), m in (("P", (0, half), G.measure(x, v)[0]),
                                   ("E", (half, n), G.measure(x, v)[1])):
                s = np.zeros_like(v)
                s[lo:hi] = v[lo:hi]
                nn = float(s @ s)
                if nn < 1e-12:
                    continue
                w, a = m[1], m[2]
                var = float(w @ a ** 2 - (w @ a) ** 2)
                rays.append({"player": X, "direct": float(s @ Jdir @ s / nn),
                             "predicted": -4 * var / T ** 2 / nn,
                             "full": float(s @ J @ s / nn), "var_alpha": var})
            row["rays"] = rays
        found[key] = row
    return list(found.values())


def leaf_conservation(seed: int = 0, steps: int = 2000):
    G = Game(seed, factorized=False)
    rng = np.random.default_rng(seed + 3)
    _, L = G.leaf_basis()
    v = rng.normal(size=G.nth)
    x = rng.normal(size=4 * G.d) * 0.5
    inv0 = L @ x
    drift = 0.0
    for _ in range(steps):
        x = G.F(x, v)
        drift = max(drift, float(np.abs(L @ x - inv0).max()))
    ev = np.linalg.eigvals(jac(lambda z: G.F(z, v), x))
    return {"seed": seed, "steps": steps, "max_invariant_drift": drift,
            "closest_eigenvalue_to_one": float(min(abs(ev - 1.0)))}


def main() -> None:
    fact = [r for s in SEEDS for r in stationary_points(s, True)]
    # the value channel's SIGN leaves every joint fixed point and J unchanged (W_v c = 0 and
    # the slow field never sees W_v) and negates the fast behaviour Jacobian M exactly.
    agp = [r for s in SEEDS for vs in (-1.0, 1.0) for r in stationary_points(s, False, vs)]
    rays = [ray for r in fact for ray in r["rays"]]
    inst = [r for r in agp if r["hurwitz_margin"] < -1e-3 and r["kappa0"] > 1e-3]
    out = {
        "params": {"T": T, "lam": LAM, "beta": BETA, "eta": ETA, "mu": MU,
                   "d": D, "regions_bank": R, "rank_Wv": RV, "seeds": list(SEEDS)},
        "leaf": leaf_conservation(),
        "factorized": fact,
        "factorized_summary": {
            "n_points": len(fact),
            "max_direct_minus_predicted": max(abs(r["direct"] - r["predicted"]) for r in rays),
            "max_ray_full": max(r["full"] for r in rays),
            "max_kappa0": max(r["kappa0"] for r in fact),
            "max_min_abs_eig": max(r["min_abs_eig"] for r in fact),
        },
        "gauge_invariant_A": agp,
        "A_summary": {
            "n_points": len(agp),
            "n_theorem1_i_instances": len(inst),
            "instances_min_max_weight": min((r["max_weight"] for r in inst), default=None),
            "n_soft_points_max_weight_below_0_9": sum(r["max_weight"] < 0.9 for r in agp),
            "n_soft_instances": sum(r["max_weight"] < 0.9 for r in inst),
        },
    }
    text = json.dumps(out, indent=2)          # serialize first: a failed dump must not truncate
    ARTIFACT.write_text(text + "\n", encoding="utf-8")
    print(json.dumps({"leaf": out["leaf"], "factorized": out["factorized_summary"],
                      "A": out["A_summary"]}, indent=2))


if __name__ == "__main__":
    main()
