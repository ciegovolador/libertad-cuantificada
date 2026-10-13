#!/usr/bin/env python3
"""The ray-degree law at k = 3: three-factor rules with ordinary weight decay, on F with live EMA.

Companion to `analysis/scale_ray_no_nash_probe.py` (same F, same seeds, same multistart) and to
`coq/theories/RayDegreeLaw.v`.

Along a player's scale ray s -> s*theta_X, the valence is homogeneous of degree k in theta_X and
the penalty of degree m.  With phi(t) = ln Z(t alpha/T), f(s) = -phi(s^k) + M s^m, and at a ray-
stationary point (k phi' = m M)

    f''(1) = k (m - k) phi' - k^2 phi'',      phi'' = Var_w(alpha)/T^2 > 0,

so m <= k forces the saddle.  Ordinary weight decay has m = 2, so a product of k >= 3 learned
matrices is predicted to have NO myopic Nash, with direct Rayleigh quotient on the own ray

    (2 - k) mu - k^2 Var_w(alpha) / (T^2 |theta_X|^2)       (k = 3:  -mu - 9 Var/(T^2|theta_X|^2)).

Here theta_X = (W1, W2, W3), A_X = W1^T W2 W3, penalty mu/2 |theta|^2.  Measured at every joint
fixed point found (fast fixed point on the leaf of K.1 + slow stationarity): the direct Rayleigh
quotient against the prediction, the full reduced J's quotient on the same ray, kappa_0, and the
number of near-zero eigenvalues of J (the gauge W1 -> O W1, W2 -> O W2 and W2 -> W2 O',
W3 -> O'^T W3 leaves A and the penalty fixed: two copies of so(d) per player).

Usage:   python3 analysis/ray_degree_law_probe.py
Artifact: artifacts/ray_degree_law_probe.json
"""

from __future__ import annotations

import json
import os
from pathlib import Path

for _v in ("OPENBLAS_NUM_THREADS", "OMP_NUM_THREADS", "MKL_NUM_THREADS"):
    os.environ.setdefault(_v, "1")

import numpy as np  # noqa: E402

import scale_ray_no_nash_probe as probe  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
ARTIFACT = ROOT / "artifacts" / "ray_degree_law_probe.json"
K = 3


class ThreeFactorGame(probe.Game):
    """theta_X = (W1, W2, W3), A_X = W1^T W2 W3, penalty mu/2 |theta_X|^2."""

    def __init__(self, seed: int, vsign: float = -1.0):
        super().__init__(seed, False, vsign)
        self.nth = 6 * self.d * self.d

    def mats(self, v):
        d = self.d
        return [v[i * d * d:(i + 1) * d * d].reshape(d, d) for i in range(6)]

    def rules(self, v):
        m = self.mats(v)
        return m[0].T @ m[1] @ m[2], m[3].T @ m[4] @ m[5]

    def g(self, x, v):
        m = self.mats(v)
        out = []
        for (c, *_, q), (W1, W2, W3) in zip(self.measure(x, v), (m[:3], m[3:])):
            G = -np.outer(q, c) / probe.T                   # d(-ln Z)/dA
            out += [W2 @ W3 @ G.T, W1 @ G @ W3.T, W2.T @ W1 @ G]
        return np.concatenate([q.ravel() for q in out]) + probe.MU * v


def gradient_check(seed: int = 0) -> float:
    """g against a finite difference of -ln Z + mu/2 |theta|^2 (own block, frozen state)."""
    G = ThreeFactorGame(seed)
    rng = np.random.default_rng(1)
    x, v = rng.normal(size=4 * G.d), rng.normal(size=G.nth)

    def own_objective(vv, X):
        (_, w, a, *_) = G.measure(x, vv)[X]
        lnZ = np.log(np.sum(np.exp(a / probe.T - (a / probe.T).max()))) + (a / probe.T).max()
        half = G.nth // 2
        th = vv[X * half:(X + 1) * half]
        return -lnZ + probe.MU / 2 * th @ th

    num = np.concatenate([probe.jac(lambda vv: np.array([own_objective(vv, X)]), v, 1e-6)[0]
                          [X * G.nth // 2:(X + 1) * G.nth // 2] for X in (0, 1)])
    return float(np.max(np.abs(num - G.g(x, v))))


def stationary_points(seed: int, vsign: float = -1.0):
    G = ThreeFactorGame(seed, vsign)
    rng = np.random.default_rng(seed + 7)
    d, n = G.d, G.nth
    x0 = np.concatenate([np.tile(rng.normal(size=d), 2), np.tile(rng.normal(size=d), 2)])
    Q, _ = G.leaf_basis()
    Qp = np.linalg.pinv(Q)
    found, trivial = {}, 0
    for _ in range(probe.TRIES):
        def joint(z):
            x = x0 + Q @ z[n:]
            return np.concatenate([Qp @ (G.F(x, z[:n]) - x), G.g(x, z[:n])])

        z, ok = probe.newton(joint, np.concatenate([rng.normal(size=n),
                                                     rng.normal(size=Q.shape[1]) * 0.5]))
        if not ok or np.linalg.norm(z[:n]) < 1e-6:
            continue
        key = round(float(np.linalg.norm(z[:n])), 5)
        if key in found:
            continue
        v, y = z[:n], z[n:]
        x = x0 + Q @ y

        def gbar(vv):
            yy, _ = probe.newton(lambda q: Qp @ (G.F(x0 + Q @ q, vv) - x0 - Q @ q), y)
            return G.g(x0 + Q @ yy, vv)

        J = probe.jac(gbar, v, 1e-5)
        Jdir = probe.jac(lambda vv: G.g(x, vv), v, 1e-5)
        half = n // 2
        rays = []
        for X, (lo, hi) in enumerate(((0, half), (half, n))):
            s = np.zeros_like(v)
            s[lo:hi] = v[lo:hi]
            nn = float(s @ s)
            if nn < 1e-12:
                continue
            _, w, a, *_ = G.measure(x, v)[X]
            var = float(w @ a ** 2 - (w @ a) ** 2)
            rays.append({"player": "PE"[X], "norm_sq": nn, "var_alpha": var,
                         "direct": float(s @ Jdir @ s / nn),
                         "predicted": (2 - K) * probe.MU - K ** 2 * var / probe.T ** 2 / nn,
                         "full": float(s @ J @ s / nn)})
        if len(rays) < 2:
            trivial += 1
        eig = np.linalg.eigvals(J)
        found[key] = {"seed": seed, "value_sign": vsign, "norm_theta": key,
                      "joint_residual": float(np.linalg.norm(joint(z))),
                      "kappa0": float(min(eig.real)),
                      "n_near_zero_eigs": int(np.sum(np.abs(eig) < 1e-4)),
                      "hurwitz_margin": probe.hurwitz_margin(G, x, v),
                      "rays": rays}
    return list(found.values()), trivial


def main() -> None:
    gerr = gradient_check()
    rows, n_trivial = [], 0
    for s in probe.SEEDS:
        for vs in (-1.0, 1.0):
            r, t = stationary_points(s, vs)
            rows += r
            n_trivial += t
    rays = [ray for r in rows for ray in r["rays"]]
    out = {
        "k": K, "penalty_degree": 2,
        "gradient_check_max_abs_error": gerr,
        "n_points": len(rows),
        "n_points_with_a_zero_player": n_trivial,
        "n_rays": len(rays),
        "max_abs_direct_minus_predicted": max((abs(q["direct"] - q["predicted"]) for q in rays),
                                              default=None),
        "max_direct": max((q["direct"] for q in rays), default=None),
        "n_full_ray_positive": sum(q["full"] > 1e-6 for q in rays),
        "max_kappa0": max((r["kappa0"] for r in rows), default=None),
        "n_kappa0_positive": sum(r["kappa0"] > 1e-3 for r in rows),
        "n_theorem1_i_instances": sum(r["kappa0"] > 1e-3 and r["hurwitz_margin"] < -1e-3
                                      for r in rows),
        "near_zero_eig_counts": sorted(r["n_near_zero_eigs"] for r in rows),
        "points": rows,
    }
    text = json.dumps(out, indent=1)
    ARTIFACT.write_text(text + "\n")
    print(json.dumps({k: v for k, v in out.items() if k != "points"}, indent=1))


if __name__ == "__main__":
    main()
