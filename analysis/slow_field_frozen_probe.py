#!/usr/bin/env python3
"""Does the myopic slow rule-game field vanish on the satiated branch?

Numerical companion to `coq/theories/SlowRuleGameFrozenAtFastEquilibrium.v` and to
`sources/juego-lento-congelado-en-el-equilibrio-2026-09-24.md`.

The claim, proved there and measured here.  With
    alpha_j = p^T M C_j,  M = Wq^T Wk,   phi(p) = ln sum_j exp(alpha_j / T)
the three gradients are all multiples of the weighted region centroid
<C>_w = sum_j w_j C_j:

    grad_p  phi = (1/T) M <C>_w
    grad_Wq phi = (1/T) Wk <C>_w p^T
    grad_Wk phi = (1/T) Wq p <C>_w^T

On the SATIATED branch (Observacion 10/11) the value channel is V_i = c Wq^T C_i,
so the behaviour is b = c Wq^T <C>_w and the fast equilibrium of p' = p + eta b
is exactly Wq^T <C>_w = 0.  If Wq is INVERTIBLE that forces <C>_w = 0, hence every
slow gradient vanishes: the slow game is frozen, gbar == 0, J = 0, det J = 0 --
so the Hopf crossing of Apendice K.1 (which needs det J > 0) has no instance there.

If Wq is SINGULAR the fast equilibrium admits <C>_w in ker(Wq^T) \\ {0} and the
slow field does NOT vanish -- so the invertibility hypothesis is load-bearing,
not cosmetic.  Both branches are measured below.

Usage: python3 analysis/slow_field_frozen_probe.py
Artifact: artifacts/slow_field_frozen_probe.json
"""

from __future__ import annotations

import json
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
ARTIFACT = ROOT / "artifacts" / "slow_field_frozen_probe.json"

T = 1.0
C_SAT = -1.0


def make_bank(d: int, r: int, seed: int) -> np.ndarray:
    """A region bank with 0 strictly inside its convex hull (Observacion 11)."""
    rng = np.random.default_rng(seed)
    while True:
        c = rng.normal(size=(r, d))
        c -= c.mean(axis=0)
        c += 0.1 * rng.normal(size=(r, d))
        if np.linalg.matrix_rank(c - c[0]) == d:
            return c


def weights(p: np.ndarray, regions: np.ndarray, Wq: np.ndarray, Wk: np.ndarray) -> np.ndarray:
    a = (regions @ (Wq.T @ Wk).T @ p) / T
    w = np.exp(a - a.max())
    return w / w.sum()


def centroid(p, regions, Wq, Wk) -> np.ndarray:
    return weights(p, regions, Wq, Wk) @ regions


def behaviour(p, regions, Wq, Wk) -> np.ndarray:
    """b = sum_i w_i V_i with the satiated V_i = c Wq^T C_i."""
    return C_SAT * (Wq.T @ centroid(p, regions, Wq, Wk))


def slow_gradients(p, regions, Wq, Wk):
    """(grad_Wq phi, grad_Wk phi) -- both multiples of the centroid."""
    cbar = centroid(p, regions, Wq, Wk)
    return np.outer(Wk @ cbar, p) / T, np.outer(Wq @ p, cbar) / T


def fast_fixed_point(cp, ce, d, WqP, WkP, WqE, WkE, eta=0.02, iters=400_000, tol=1e-15):
    p = np.zeros(d)
    e = np.zeros(d)
    for _ in range(iters):
        p2 = p + eta * behaviour(p, np.vstack([cp, e]), WqP, WkP)
        e2 = e + eta * behaviour(e, np.vstack([ce, p]), WqE, WkE)
        if max(np.abs(p2 - p).max(), np.abs(e2 - e).max()) < tol:
            return p2, e2
        p, e = p2, e2
    return p, e


def run_case(d: int, r: int, seed: int, singular: bool) -> dict:
    rng = np.random.default_rng(seed + 9_000)
    cp, ce = make_bank(d, r, seed), make_bank(d, r, seed + 100)
    if singular:
        WqP = rng.normal(size=(d, d - 1)) @ rng.normal(size=(d - 1, d))
        WqE = rng.normal(size=(d, d - 1)) @ rng.normal(size=(d - 1, d))
    else:
        WqP = np.eye(d) + 0.3 * rng.normal(size=(d, d))
        WqE = np.eye(d) + 0.3 * rng.normal(size=(d, d))
    WkP = WkE = np.eye(d)

    p, e = fast_fixed_point(cp, ce, d, WqP, WkP, WqE, WkE)
    rp, re = np.vstack([cp, e]), np.vstack([ce, p])
    gq_p, gk_p = slow_gradients(p, rp, WqP, WkP)
    gq_e, gk_e = slow_gradients(e, re, WqE, WkE)
    gbar = np.concatenate([gq_p.ravel(), gk_p.ravel(), gq_e.ravel(), gk_e.ravel()])

    return {
        "d": d,
        "regions": r,
        "seed": seed,
        "singular": singular,
        "rank_Wq_P": int(np.linalg.matrix_rank(WqP)),
        "residual_fast_equilibrium": float(
            max(
                np.linalg.norm(behaviour(p, rp, WqP, WkP)),
                np.linalg.norm(behaviour(e, re, WqE, WkE)),
            )
        ),
        "centroid_norm": float(
            max(np.linalg.norm(centroid(p, rp, WqP, WkP)),
                np.linalg.norm(centroid(e, re, WqE, WkE)))
        ),
        "slow_field_norm": float(np.linalg.norm(gbar)),
    }



# ---------------------------------------------------------------------------
# The FREE field: no satiated tie at all.  Keys C_i = W_k e_i, values
# V_i = W_v e_i, W_q/W_k/W_v independent.  At a fixed point of the full map of
# paper 2.2 the teacher equals the player, so the lambda' term cancels and the
# condition is b = W_v <e>_w = 0; W_v invertible then forces <e>_w = 0 and both
# slow gradients (multiples of <e>_w) vanish.  Measured at NON-TRIVIAL fixed
# points found by a root solve -- iterating from p = 0 on a centred bank is a
# degenerate test, because there b = 0 holds trivially and the point is a
# repeller anyway.
#
# Also measured: the slow Jacobian J = D_theta gbar splits as
#     J = grad^2_{theta theta} F  +  grad^2_{theta x} F . D_theta x*
# and `sources/lectura-anti-atada-umbral-rapido-lento-reina-roja.md` 7.2 computes
# only the SECOND term, finding it nonzero.  Both terms are individually large
# and cancel to solver precision, so J = 0 -- that is what makes the Hopf
# crossing of K.1 (which needs det J > 0) impossible on F.
# ---------------------------------------------------------------------------


def _free_setup(d: int, r: int, seed: int):
    rng = np.random.default_rng(seed)
    Wq = np.eye(d) + 0.4 * rng.normal(size=(d, d))
    Wk = np.eye(d) + 0.4 * rng.normal(size=(d, d))
    Wv = np.eye(d) + 0.4 * rng.normal(size=(d, d))
    E = rng.normal(size=(r, d))
    E -= E.mean(axis=0)
    E += 0.25 * rng.normal(size=(1, d))   # off-centre so the equilibrium is not p = 0
    return Wq, Wk, Wv, E


def _free_ebar(p, Wq, Wk, E):
    a = (E @ Wk.T) @ (Wq @ p) / T
    w = np.exp(a - a.max())
    w /= w.sum()
    return w @ E


def _free_field(p, Wq, Wk, E):
    """the two myopic slow gradients, flattened"""
    eb = _free_ebar(p, Wq, Wk, E)
    return np.concatenate([(np.outer(Wk @ eb, p) / T).ravel(),
                           (np.outer(Wq @ p, eb) / T).ravel()])


def _free_pstar(Wq, Wk, E, guess):
    from scipy.optimize import fsolve
    sol = fsolve(lambda p: _free_ebar(p, Wq, Wk, E), guess, full_output=True)
    p = sol[0]
    return p, bool(sol[2] == 1 and np.linalg.norm(_free_ebar(p, Wq, Wk, E)) < 1e-8)


def run_free_case(d: int, r: int, seed: int, h: float = 1e-5) -> dict | None:
    Wq, Wk, Wv, E = _free_setup(d, r, seed)
    p0, ok = _free_pstar(Wq, Wk, E, np.ones(d) * 0.3)
    if not ok:
        return None            # leg B: no fast equilibrium in this instance
    chain, direct, total = [], [], []
    for a in range(d):
        for b in range(d):
            Wp = Wq.copy(); Wp[a, b] += h
            Wm = Wq.copy(); Wm[a, b] -= h
            pp, o1 = _free_pstar(Wp, Wk, E, p0)
            pm, o2 = _free_pstar(Wm, Wk, E, p0)
            if not (o1 and o2):
                return None
            total.append((_free_field(pp, Wp, Wk, E) - _free_field(pm, Wm, Wk, E)) / (2 * h))
            chain.append((_free_field(pp, Wq, Wk, E) - _free_field(pm, Wq, Wk, E)) / (2 * h))
            direct.append((_free_field(p0, Wp, Wk, E) - _free_field(p0, Wm, Wk, E)) / (2 * h))
    Jt, Jc, Jd = np.array(total).T, np.array(chain).T, np.array(direct).T
    return {
        "d": d, "regions": r, "seed": seed,
        "p_star_norm": float(np.linalg.norm(p0)),
        "behaviour_norm": float(np.linalg.norm(Wv @ _free_ebar(p0, Wq, Wk, E))),
        "centroid_norm": float(np.linalg.norm(_free_ebar(p0, Wq, Wk, E))),
        "slow_field_norm": float(np.linalg.norm(_free_field(p0, Wq, Wk, E))),
        "slow_jacobian_norm": float(np.linalg.norm(Jt)),
        "chain_rule_term_norm": float(np.linalg.norm(Jc)),
        "direct_term_norm": float(np.linalg.norm(Jd)),
        "cancellation_residual": float(np.linalg.norm(Jc + Jd)),
        "cond_Wv": float(np.linalg.cond(Wv)),
    }


def main() -> None:
    cases = [(2, 4, 0), (3, 5, 2), (3, 6, 3)]
    rows = [run_case(d, r, s, singular) for singular in (False, True) for (d, r, s) in cases]

    free_rows = [r for r in (run_free_case(d, rr, s2) for (d, rr, s2)
                             in [(2, 4, 0), (3, 5, 1), (3, 6, 4), (4, 6, 2)]) if r]

    invertible = [x for x in rows if not x["singular"]]
    singular = [x for x in rows if x["singular"]]
    out = {
        "what": "satiated branch: does the myopic slow field vanish at the fast equilibrium?",
        "coq": "coq/theories/SlowRuleGameFrozenAtFastEquilibrium.v",
        "source": "sources/juego-lento-congelado-en-el-equilibrio-2026-09-24.md",
        "temperature": T,
        "c_satiated": C_SAT,
        "cases": rows,
        "free_field_cases": free_rows,
        "max_free_slow_field_norm": max(x["slow_field_norm"] for x in free_rows),
        "max_free_slow_jacobian_norm": max(x["slow_jacobian_norm"] for x in free_rows),
        "min_free_chain_rule_term_norm": min(x["chain_rule_term_norm"] for x in free_rows),
        "max_slow_field_norm_invertible": max(x["slow_field_norm"] for x in invertible),
        "min_slow_field_norm_singular": min(x["slow_field_norm"] for x in singular),
        "max_fast_residual": max(x["residual_fast_equilibrium"] for x in rows),
    }
    # serialize first: a partial write on an int64 left a truncated artifact once
    text = json.dumps(out, indent=2)
    ARTIFACT.write_text(text + "\n")

    print(f"{'Wq':>12} {'d':>2} {'R':>2} {'seed':>4} {'|b|':>10} {'|<C>_w|':>10} {'|gbar|':>10}")
    for x in rows:
        label = "singular" if x["singular"] else "invertible"
        print(f"{label:>12} {x['d']:>2} {x['regions']:>2} {x['seed']:>4} "
              f"{x['residual_fast_equilibrium']:10.2e} {x['centroid_norm']:10.3e} "
              f"{x['slow_field_norm']:10.3e}")
    print(f"\nmax |gbar| with Wq invertible : {out['max_slow_field_norm_invertible']:.3e}")
    print(f"min |gbar| with Wq singular    : {out['min_slow_field_norm_singular']:.3e}")
    print(f"\n--- free field (no satiated tie), at NON-TRIVIAL fixed points ---")
    print(f"{'d':>2} {'R':>2} {'|p*|':>9} {'|<e>_w|':>10} {'|gbar|':>10} {'||J||':>10} "
          f"{'||chain||':>11} {'||direct||':>11} {'||sum||':>10}")
    for x in free_rows:
        print(f"{x['d']:>2} {x['regions']:>2} {x['p_star_norm']:9.4f} {x['centroid_norm']:10.2e} "
              f"{x['slow_field_norm']:10.2e} {x['slow_jacobian_norm']:10.2e} "
              f"{x['chain_rule_term_norm']:11.2e} {x['direct_term_norm']:11.2e} "
              f"{x['cancellation_residual']:10.2e}")
    print(f"\nartifact -> {ARTIFACT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
