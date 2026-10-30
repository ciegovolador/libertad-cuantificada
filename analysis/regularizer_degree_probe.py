#!/usr/bin/env python3
"""Which half of the A-repair buys Teorema 1(i): removing the gauge, or changing the penalty?

Companion to `analysis/scale_ray_no_nash_probe.py` (same game F, same seeds, same multistart)
and to `analysis/gauge_quotient_check.py`.

With weight decay mu > 0 every stationary point of the factorized game is BALANCED
(Wq Wq^T = Wk Wk^T: the two stationarity conditions are transposes) and has rank(A) <= 1
(Wq = -Wk M^T / mu with M = -q c^T / T of rank one).  On balanced points |theta|^2/2 = ||A||_*,
and on rank-one A, ||A||_* = ||A||_F.  So the factorized game, quotiented by its gauge, has the
SAME stationary points as the A-game with the degree-1 penalty  mu ||A||_F  (A != 0).

Measured (the degree-2 and factorized rows are read from `artifacts/scale_ray_no_nash_probe.json`):
  factorized   theta = (Wq, Wk),  mu/2 |theta|^2     gauge: yes   penalty degree in A: 1
  A, |A|_F     theta = A,         mu   ||A||_F       gauge: no    penalty degree in A: 1
  A, |A|_F^2   theta = A,         mu/2 ||A||_F^2     gauge: no    penalty degree in A: 2
The third is the instance certified by `certify_theorem1_instance.py`.  Two measurements:
(a) every factorized stationary point, mapped to A, is stationary for the degree-1 game, balanced,
rank one, with |theta|^2/2 = ||A||_F -- Proposicion 23(iv) on the coupled F with live EMA -- and
kappa_0 of the degree-1 game's J there; (b) a multistart on the degree-1 game itself.  If neither
yields kappa_0 > 0 while the degree-2 game does, the repair is bought by the penalty's degree, not
by the quotient.

Usage:   python3 analysis/regularizer_degree_probe.py
Artifact: artifacts/regularizer_degree_probe.json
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
ARTIFACT = ROOT / "artifacts" / "regularizer_degree_probe.json"


class LinearPenaltyGame(probe.Game):
    """theta_X = A_X with penalty mu ||A_X||_F (degree 1), instead of mu/2 ||A_X||_F^2."""

    def g(self, x, v):
        d = self.d
        (cP, *_, qP), (cE, *_, qE) = self.measure(x, v)
        AP, AE = v[:d * d], v[d * d:]
        pen = [probe.MU * A / max(np.linalg.norm(A), 1e-300) for A in (AP, AE)]
        return np.concatenate([(-np.outer(qP, cP) / probe.T).ravel() + pen[0],
                               (-np.outer(qE, cE) / probe.T).ravel() + pen[1]])


def run(game_cls, factorized):
    saved = probe.Game
    probe.Game = game_cls
    try:
        return [r for s in probe.SEEDS for vs in (-1.0, 1.0)
                for r in probe.stationary_points(s, factorized, vs)]
    finally:
        probe.Game = saved


def summary(rows):
    inst = [r for r in rows if r["hurwitz_margin"] < -1e-3 and r["kappa0"] > 1e-3]
    return {"n_points": len(rows),
            "n_kappa0_positive": sum(r["kappa0"] > 1e-3 for r in rows),
            "n_theorem1_i_instances": len(inst),
            "max_kappa0": max((r["kappa0"] for r in rows), default=None),
            "kappa0_sorted": sorted(round(r["kappa0"], 4) for r in rows)}


def quotient_of_factorized(seed: int, vsign: float = -1.0):
    """Factorized stationary points, mapped to A = Wq^T Wk: are they stationary for the degree-1
    A-game (Proposicion 23(iv) on the coupled F, not only on a frozen state), and what is
    kappa_0 of THAT game's J there?"""
    G = probe.Game(seed, True, vsign)
    H = LinearPenaltyGame(seed, False, vsign)
    H.CP, H.CE, H.WvP, H.WvE = G.CP, G.CE, G.WvP, G.WvE          # same instance
    rng = np.random.default_rng(seed + 7)
    d = G.d
    x0 = np.concatenate([np.tile(rng.normal(size=d), 2), np.tile(rng.normal(size=d), 2)])
    Q, _ = G.leaf_basis()
    Qp = np.linalg.pinv(Q)
    n = G.nth
    out, seen = [], set()
    for _ in range(probe.TRIES):
        def joint(z):
            x = x0 + Q @ z[n:]
            return np.concatenate([Qp @ (G.F(x, z[:n]) - x), G.g(x, z[:n])])

        z, ok = probe.newton(joint, np.concatenate([rng.normal(size=n),
                                                     rng.normal(size=Q.shape[1]) * 0.5]))
        if not ok or np.linalg.norm(z[:n]) < 1e-6:
            continue
        v, y = z[:n], z[n:]
        AP, AE = G.rules(v)
        key = round(float(np.linalg.norm(AP) + np.linalg.norm(AE)), 5)
        if key in seen:
            continue
        seen.add(key)
        m = [v[i * d * d:(i + 1) * d * d].reshape(d, d) for i in range(4)]
        a = np.concatenate([AP.ravel(), AE.ravel()])
        x = x0 + Q @ y
        # A player with theta_X = 0 sits on the kink of mu ||A||_F: the degree-1 game is not
        # differentiable there and its J does not exist (Prop. 23 assumes theta_X != 0).  Those
        # points are recorded and set aside, not measured -- a ratio of two 1e-24 singular
        # values is noise, and a finite-difference J across a kink is not a Jacobian.
        trivial = [X for X, A in (("P", AP), ("E", AE)) if np.linalg.norm(A) < 1e-8]
        if trivial:
            out.append({"seed": seed, "value_sign": vsign, "trivial_players": trivial})
            continue

        def gbar(aa):
            yy, _ = probe.newton(lambda q: Qp @ (H.F(x0 + Q @ q, aa) - x0 - Q @ q), y)
            return H.g(x0 + Q @ yy, aa)

        J = probe.jac(gbar, a, 1e-5)
        out.append({"seed": seed, "value_sign": vsign,
                    "imbalance": float(max(np.abs(m[0] @ m[0].T - m[1] @ m[1].T).max(),
                                           np.abs(m[2] @ m[2].T - m[3] @ m[3].T).max())),
                    "rank_one_ratio": float(max(np.linalg.svd(A, compute_uv=False)[1] /
                                                np.linalg.svd(A, compute_uv=False)[0]
                                                for A in (AP, AE))),
                    "half_theta_sq_minus_normA": float(max(
                        abs((m[0] ** 2).sum() / 2 + (m[1] ** 2).sum() / 2 - np.linalg.norm(AP)),
                        abs((m[2] ** 2).sum() / 2 + (m[3] ** 2).sum() / 2 - np.linalg.norm(AE)))),
                    "degree1_residual": float(np.linalg.norm(H.g(x, a))),
                    "kappa0_degree1": float(min(np.linalg.eigvals(J).real))})
    return out


def main() -> None:
    quot = [r for s in probe.SEEDS for r in quotient_of_factorized(s)]
    deg1 = run(LinearPenaltyGame, False)
    prev = json.loads((ROOT / "artifacts" / "scale_ray_no_nash_probe.json").read_text())
    both = [r for r in quot if "trivial_players" not in r]
    out = {"params": {"T": probe.T, "lam": probe.LAM, "beta": probe.BETA, "eta": probe.ETA,
                      "mu": probe.MU, "d": probe.D, "seeds": list(probe.SEEDS)},
           "factorized_mapped_to_A": {
               "n_points_found": len(quot),
               "n_points_with_a_trivial_player": len(quot) - len(both),
               "n_points": len(both),
               "max_imbalance": max(r["imbalance"] for r in both),
               "max_rank_one_ratio": max(r["rank_one_ratio"] for r in both),
               "max_half_theta_sq_minus_normA": max(r["half_theta_sq_minus_normA"] for r in both),
               "max_degree1_residual": max(r["degree1_residual"] for r in both),
               "max_kappa0_degree1": max(r["kappa0_degree1"] for r in both),
               "points": quot},
           "A_degree1_multistart": {"summary": summary(deg1), "points": deg1},
           "A_degree2_from_scale_ray_no_nash_probe": prev["A_summary"],
           "factorized_from_scale_ray_no_nash_probe": prev["factorized_summary"]}
    text = json.dumps(out, indent=2)
    ARTIFACT.write_text(text + "\n", encoding="utf-8")
    print(json.dumps({k: (v if k != "factorized_mapped_to_A" else
                          {kk: vv for kk, vv in v.items() if kk != "points"})
                      for k, v in out.items() if k != "A_degree1_multistart"}, indent=2))
    print(json.dumps(out["A_degree1_multistart"]["summary"], indent=2))


if __name__ == "__main__":
    main()
