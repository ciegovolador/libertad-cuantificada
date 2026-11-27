#!/usr/bin/env python3
"""Does observation delay destabilize the satiated two-player SOFTMAX game?

PLAN-FALSABILIDAD.md P1.2.  The paper (Apéndice K.13, "Retardo en la
observación") proves, for the one-channel LQ reduction of the satiated branch,
that reading the other player's state with a k-step delay never destabilizes:
the difference channel d' = (1-rho) d - rho d_{-k} is Schur-stable for
0 < rho < 1 and every k >= 1, the SAME threshold as k = 0 — delay only slows.
The paper marks the transfer to the softmax game itself as not formalized.
This script measures it.

The instance (Observación 11, the satiated branch, taken literally):

    phi_P(p; e) = ln sum_i exp(<p, c_i>)      regions = own bank  U  {e}
    p' = p - eta * grad phi_P(p; e_{t-k})       (V_i = -C_i, W_q = W_k = I, T = 1)

and symmetrically for E with p_{t-k} as its extra region.  Each player's bank
has 0 in the interior of its convex hull (coercivity) and spans R^d affinely
(strict convexity), so Observación 11's hypotheses hold for each player at
fixed opponent.

Verdict declared a priori.  Linearizing at the joint fixed point x*,

    x_{t+1} = A x_t + B x_{t-k},   A = own-state block,  B = cross block,

with characteristic equation det(lambda^{k+1} I - lambda^k A - B) = 0.  The LQ
channel is the scalar case A = 1-rho, B = rho.  In the softmax game B is a
matrix -eta * Cov-like cross term and A = I - eta H with H = Cov_w(C, C); the
delayed threshold coincides with the k = 0 one only when B lies in the
"one-channel" position relative to A.  Prediction written before measuring:
the stability threshold in eta shrinks with k (delay DOES destabilize the
softmax game) unless the cross block is aligned with the own block — either
outcome is informative, and the k = 0 threshold is measured, not assumed.
(The prediction was wrong; see RESULT below.)

What is measured (all regenerable, artifacts/delay_general_softmax.json):
  * the k = 0 threshold eta_0 (bisection on the spectral radius at x*);
  * for k = 1..kmax, the sup of the delayed spectral radius over eta < eta_0
    (must stay < 1 for "delay never destabilizes") and its value just above
    eta_0 (must be >= 1 for "same threshold");
  * rho_k - rho_0 at eta_0/2 (delay must not speed convergence up);
  * the flip-invariance gap: |det(.)| at lambda = -1 is the same for every k.

RESULT (2026-09-11, 24 instances d=2..6, R=4..9, k<=10): the transfer HOLDS,
and the ROOT CAUSE is now a theorem plus a measured hypothesis: the satiated
game sits inside the Bendixson margin of DelayBendixsonMargin.v --
rho + kappa < 1 in all 24 instances at 0.99 eta_0 (kappa <= 0.01: the cross
block is almost symmetric), so delay-safety follows from the theorem.
Same threshold for every k, nothing crosses earlier, delay only slows.  The
"same threshold" half has a structural reason found here: A is block-diagonal
and B block-off-diagonal, so S=diag(I,-I) conjugates A+B into A-B and the
flip mode lambda=-1 does not see the delay (even k: A+B; odd k: A-B).  The
"nothing crosses earlier" half (no Neimark-Sacker before the flip) is measured,
not proved.

UPDATE (2026-10-10, Proposicion 25): both halves now follow at every equilibrium.
The game is a preconditioned gradient flow of the joint log-partition function
Phi (union of both banks plus the encounter, counted once), so the Jacobian is
D H with H symmetric and D the positive block-scalar ratios Z/Z_P, Z/Z_E.  In the
units D^(1/2) the own and cross blocks are EXACTLY symmetric (kappa = 0, see
analysis/coupled_free_energy_check.py), so DelaySymmetricBlocksSafe.v applies to
the instance and the measured margin rho + kappa < 1 is not needed.
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent


def make_banks(d: int, r: int, seed: int) -> tuple[np.ndarray, np.ndarray]:
    """Two region banks with 0 strictly inside each convex hull."""
    rng = np.random.default_rng(seed)
    banks = []
    for _ in range(2):
        while True:
            c = rng.normal(size=(r, d))
            c -= c.mean(axis=0)  # centroid at 0 -> 0 inside the hull
            c += 0.1 * rng.normal(size=(r, d))
            if np.linalg.matrix_rank(c - c[0]) == d:
                banks.append(c)
                break
    return banks[0], banks[1]


def grad_phi(x: np.ndarray, regions: np.ndarray) -> np.ndarray:
    a = regions @ x
    w = np.exp(a - a.max())
    w /= w.sum()
    return w @ regions


def hess_phi(x: np.ndarray, regions: np.ndarray) -> np.ndarray:
    a = regions @ x
    w = np.exp(a - a.max())
    w /= w.sum()
    mean = w @ regions
    return (regions * w[:, None]).T @ regions - np.outer(mean, mean)


def step(p: np.ndarray, e_obs: np.ndarray, e: np.ndarray, p_obs: np.ndarray, cp, ce, eta):
    """One step of the satiated game; the opponent enters as an extra region,
    observed with whatever delay the caller applies."""
    regions_p = np.vstack([cp, e_obs])
    regions_e = np.vstack([ce, p_obs])
    return p - eta * grad_phi(p, regions_p), e - eta * grad_phi(e, regions_e)


def fixed_point(cp, ce, d, eta=0.05, iters=20000, tol=1e-13) -> np.ndarray:
    p = np.zeros(d)
    e = np.zeros(d)
    for _ in range(iters):
        p2, e2 = step(p, e, e, p, cp, ce, eta)
        if max(np.abs(p2 - p).max(), np.abs(e2 - e).max()) < tol:
            p, e = p2, e2
            break
        p, e = p2, e2
    return np.concatenate([p, e])


def blocks(x: np.ndarray, cp, ce, d, eta):
    """Own-state block A and cross (delayed) block B of the linearization."""
    p, e = x[:d], x[d:]
    regions_p = np.vstack([cp, e])
    regions_e = np.vstack([ce, p])
    hp = hess_phi(p, regions_p)
    he = hess_phi(e, regions_e)
    # d/de of grad_p phi_P(p; e): only the last region depends on e
    ap = regions_p @ p
    wp = np.exp(ap - ap.max())
    wp /= wp.sum()
    ae = regions_e @ e
    we = np.exp(ae - ae.max())
    we /= we.sum()
    # grad = sum_i w_i c_i ; c_last = e ; dw_i/de = w_i (delta_{i,last} - w_last) * p
    cross_pe = wp[-1] * np.eye(d) + np.outer((regions_p - wp @ regions_p)[-1], wp[-1] * p)
    cross_ep = we[-1] * np.eye(d) + np.outer((regions_e - we @ regions_e)[-1], we[-1] * e)
    a = np.zeros((2 * d, 2 * d))
    b = np.zeros((2 * d, 2 * d))
    a[:d, :d] = np.eye(d) - eta * hp
    a[d:, d:] = np.eye(d) - eta * he
    b[:d, d:] = -eta * cross_pe
    b[d:, :d] = -eta * cross_ep
    return a, b


def companion_radius(a: np.ndarray, b: np.ndarray, k: int) -> float:
    n = a.shape[0]
    if k == 0:
        return max(abs(np.linalg.eigvals(a + b)))
    m = np.zeros((n * (k + 1), n * (k + 1)))
    m[:n, :n] = a
    m[:n, n * k :] = b
    m[n:, :-n] = np.eye(n * k)
    return max(abs(np.linalg.eigvals(m)))


def threshold(x, cp, ce, d, k, eta_grid) -> float:
    """Largest eta on the grid with spectral radius < 1 (all lower ones too)."""
    last = 0.0
    for eta in eta_grid:
        a, b = blocks(x, cp, ce, d, eta)
        if companion_radius(a, b, k) < 1.0:
            last = eta
        else:
            break
    return last


def flip_invariance_gap(a: np.ndarray, b: np.ndarray, k: int) -> float:
    """|det(lambda^{k+1} I - lambda^k A - B)| at lambda = -1, minus the k = 0
    value.  Zero for every k: with A block-diagonal and B block-off-diagonal,
    S = diag(I, -I) gives S (A + B) S = A - B, so the flip mode lambda = -1 is
    delay-invariant (even k sees A + B, odd k sees A - B, same spectrum)."""
    n = a.shape[0]
    sign = (-1.0) ** (k + 1)
    delayed = np.linalg.det(sign * np.eye(n) - ((-1.0) ** k) * a - b)
    return abs(delayed) - abs(np.linalg.det(-np.eye(n) - a - b))


def bisect_threshold(x, cp, ce, d, k, lo=0.01, hi=30.0, iters=45) -> float:
    for _ in range(iters):
        mid = (lo + hi) / 2
        a, b = blocks(x, cp, ce, d, mid)
        if companion_radius(a, b, k) < 1.0:
            lo = mid
        else:
            hi = mid
    return lo


def measure(d: int, r: int, seed: int, kmax: int) -> dict[str, object]:
    cp, ce = make_banks(d, r, seed)
    x = fixed_point(cp, ce, d)
    eta0 = bisect_threshold(x, cp, ce, d, 0)
    sub = []  # sup of the delayed spectral radius strictly below the k=0 threshold
    above = []  # delayed spectral radius just above it
    slow = []  # rho_k - rho_0 at half threshold (delay must not speed up)
    flip = []
    for k in range(1, kmax + 1):
        rs = [
            companion_radius(*blocks(x, cp, ce, d, eta0 * f), k)
            for f in np.linspace(0.02, 0.999, 60)
        ]
        sub.append(max(rs))
        above.append(companion_radius(*blocks(x, cp, ce, d, eta0 * 1.001), k))
        a, b = blocks(x, cp, ce, d, eta0 * 0.5)
        slow.append(companion_radius(a, b, k) - companion_radius(a, b, 0))
        flip.append(abs(flip_invariance_gap(a, b, k)))
    a0, b0 = blocks(x, cp, ce, d, eta0 * 0.99)
    rho, kappa = bendixson_margin(a0, b0)
    return {
        "d": d,
        "regions": r,
        "seed": seed,
        "eta_max_k0": round(eta0, 5),
        "bendixson_rho_plus_kappa_at_0.99eta0": round(rho + kappa, 5),
        "bendixson_kappa": round(kappa, 5),
        "eta_max_k1_to_kmax": [
            round(bisect_threshold(x, cp, ce, d, k), 5) for k in range(1, kmax + 1)
        ],
        "sup_radius_below_threshold": round(max(sub), 5),
        "min_radius_above_threshold": round(min(above), 5),
        "min_slowing": round(min(slow), 6),
        "max_flip_invariance_gap": float(f"{max(flip):.1e}"),
    }


def bendixson_margin(a: np.ndarray, b: np.ndarray) -> tuple[float, float]:
    """(rho, kappa) of the blocks: numerical radius of the symmetric parts of
    A +- B and operator norms of the antisymmetric parts (DelayBendixsonMargin.v:
    rho + kappa < 1 guarantees delay-safety)."""
    sa, ka = (a + a.T) / 2, (a - a.T) / 2
    sb, kb = (b + b.T) / 2, (b - b.T) / 2
    rho = max(
        max(abs(np.linalg.eigvalsh(sa + sb))),
        max(abs(np.linalg.eigvalsh(sa - sb))),
    )
    kappa = np.linalg.norm(ka, 2) + np.linalg.norm(kb, 2)
    return float(rho), float(kappa)


def contraction_norms(d: int, r: int, seed: int, eta: float | None = None) -> dict[str, float]:
    """Four local certificates at the joint fixed point, at eta = eta_0/2 unless given:
    rho(J) (what the fast-stability hypothesis asks locally), ||J||_2 (Euclidean contraction of the joint
    map), ||sym J|| + ||antisym J|| (the Bendixson margin, DelayBendixsonMargin.v),
    and the block small-gain gain max(a+b, c+d) with a = ||I - eta H_P||_2,
    b = eta ||D_e b^P||_2 (CoupledSmallGain*.v).  Measured 2026-09-11 after the
    publishability review's D1: the block small-gain condition FAILS in 20 of 24
    instances where the game is Schur-stable and Euclidean-contractive -- small
    gain is sufficient, never necessary, and the satiated softmax game lives in
    the gap.  The reason: a = 1 - eta lambda_min(H_P) is within 0.05 of 1 while
    the cross gain eta w_e (1 + |e-b||p|) exceeds eta lambda_min(H_P)."""
    cp, ce = make_banks(d, r, seed)
    x = fixed_point(cp, ce, d)
    if eta is None:
        eta = bisect_threshold(x, cp, ce, d, 0) / 2
    a, b = blocks(x, cp, ce, d, eta)
    j = a + b
    n2 = lambda m: float(np.linalg.norm(m, 2))  # noqa: E731
    sym, anti = (j + j.T) / 2, (j - j.T) / 2
    p, e = x[:d], x[d:]
    regions_p = np.vstack([cp, e])
    hp = hess_phi(p, regions_p)
    ap = regions_p @ p
    wp = np.exp(ap - ap.max())
    wp /= wp.sum()
    return {
        "d": d,
        "regions": r,
        "seed": seed,
        "eta": float(eta),
        "spectral_radius": float(max(abs(np.linalg.eigvals(j)))),
        "euclidean_norm": n2(j),
        "bendixson_sym_plus_antisym": n2(sym) + n2(anti),
        "block_small_gain": max(n2(a[:d, :d]) + n2(b[:d, d:]), n2(a[d:, d:]) + n2(b[d:, :d])),
        "lambda_min_own_hessian_P": float(np.linalg.eigvalsh(hp).min()),
        "attention_weight_on_E": float(wp[-1]),
    }


def banach_certificate(d: int, r: int, seed: int, eta: float | None = None, samples: int = 64) -> dict[str, float]:
    """The numbers BanachOnInvariantBall.v's `banach_certified` consumes, for one
    instance: a computed centre x_hat (the iterated fixed point), its residual
    |F(x_hat) - x_hat|, the Euclidean Jacobian norm at the centre, an ESTIMATED
    Lipschitz constant L_J of x -> J(x) (finite differences along random
    directions inside the ball; an estimate, not a bound -- the one link that
    stays numerical), and the ball radius rad and factor c they buy:
        c   := (1 + |J(x_hat)|) / 2,   rad := (1 - |J(x_hat)|) / (2 L_J)
    so that |J(x)| <= |J(x_hat)| + L_J rad = c on B(x_hat, rad), and the theorem's
    residual condition |F(x_hat) - x_hat| <= (1 - c) rad is checked."""
    cp, ce = make_banks(d, r, seed)
    x = fixed_point(cp, ce, d)
    if eta is None:
        eta = bisect_threshold(x, cp, ce, d, 0) / 2
    a, b = blocks(x, cp, ce, d, eta)
    j0 = a + b
    n0 = float(np.linalg.norm(j0, 2))
    p, e = x[:d], x[d:]
    fx = np.concatenate(step(p, e, e, p, cp, ce, eta))
    residual = float(np.linalg.norm(fx - x))
    rng = np.random.default_rng(seed + 1000)
    rad0 = (1 - n0) / 2  # probe scale: directions of length up to this
    lip = 0.0
    for _ in range(samples):
        v = rng.normal(size=2 * d)
        v *= rng.uniform(0.1, 1.0) * rad0 / np.linalg.norm(v)
        a1, b1 = blocks(x + v, cp, ce, d, eta)
        lip = max(lip, float(np.linalg.norm((a1 + b1) - j0, 2)) / float(np.linalg.norm(v)))
    lip = max(lip, 1e-12)
    c = (1 + n0) / 2
    rad = (1 - n0) / (2 * lip)
    return {
        "d": d,
        "regions": r,
        "seed": seed,
        "eta": float(eta),
        "jacobian_norm_at_centre": n0,
        "residual_at_centre": residual,
        "lipschitz_of_jacobian_estimate": lip,
        "contraction_factor_c": c,
        "ball_radius": rad,
        "residual_condition_holds": bool(residual <= (1 - c) * rad),
    }


def pseudo_gradient(x: np.ndarray, cp, ce, d: int) -> np.ndarray:
    """G(p, e) = (grad_p phi_P(p; e), grad_e phi_E(e; p)); the step is x - eta G(x)."""
    p, e = x[:d], x[d:]
    return np.concatenate([grad_phi(p, np.vstack([cp, e])), grad_phi(e, np.vstack([ce, p]))])


def monotone_certificate(d: int, r: int, seed: int, eta: float | None = None,
                         radius: float | None = None, pairs: int = 400) -> dict[str, float]:
    """The numbers MonotoneGameClosesH1OnBall.v consumes, per instance, on the ball
    B(x_hat, rad): the strong-monotonicity constant mu, the cocoercivity constant
    beta and the Lipschitz constant L of the pseudo-gradient G, all ESTIMATED
    over random pairs (the one numerical link).  Two certificates:
      * Lipschitz form  (monotone_game_fixed_point_certified): eta L^2 < 2 mu,
        factor 1 - 2 eta mu + eta^2 L^2.  FAILS at eta_0/2 in every instance --
        the bound ignores that the game is nearly a gradient flow.
      * Cocoercive form (cocoercive_fixed_point_certified): eta < 2 beta,
        factor 1 - 2 eta mu + eta^2 mu / beta.  HOLDS 24/24, and the measured
        k = 0 threshold eta_0 is 2 beta within 10 % (Baillon-Haddad: beta = 1/L for a
        gradient; here beta ~ 1/L because the antisymmetric part is ~1 %).
    The residual condition |F(x_hat) - x_hat| <= (1 - c) rad closes the ball."""
    cp, ce = make_banks(d, r, seed)
    x = fixed_point(cp, ce, d)
    if eta is None:
        eta = bisect_threshold(x, cp, ce, d, 0) / 2
    if radius is None:
        radius = banach_certificate(d, r, seed, eta)["ball_radius"]
    rng = np.random.default_rng(seed + 2000)
    mu, beta, lip = np.inf, np.inf, 0.0
    for _ in range(pairs):
        u = rng.normal(size=2 * d)
        v = rng.normal(size=2 * d)
        u *= rng.uniform(0, 1) * radius / np.linalg.norm(u)
        v *= rng.uniform(0, 1) * radius / np.linalg.norm(v)
        a, b = x + u, x + v
        dg = pseudo_gradient(a, cp, ce, d) - pseudo_gradient(b, cp, ce, d)
        dd = a - b
        n2, g2 = float(dd @ dd), float(dg @ dg)
        if n2 < 1e-20 or g2 < 1e-20:
            continue
        mu = min(mu, float(dg @ dd) / n2)
        beta = min(beta, float(dg @ dd) / g2)
        lip = max(lip, float(np.sqrt(g2 / n2)))
    fx = x - eta * pseudo_gradient(x, cp, ce, d)
    residual = float(np.linalg.norm(fx - x))
    q_lip = 1 - 2 * eta * mu + eta * eta * lip * lip
    q_coco = 1 - 2 * eta * mu + eta * eta * mu / beta
    c = float(np.sqrt(max(q_coco, 0.0)))
    return {
        "d": d,
        "regions": r,
        "seed": seed,
        "eta": float(eta),
        "eta_0": float(2 * eta),
        "ball_radius": float(radius),
        "mu_estimate": float(mu),
        "beta_estimate": float(beta),
        "lipschitz_estimate": float(lip),
        "mu_beta": float(mu * beta),
        "lipschitz_form_step_condition": bool(eta * lip * lip < 2 * mu),
        "lipschitz_form_factor_sq": float(q_lip),
        "cocoercive_step_condition_eta_lt_2beta": bool(eta < 2 * beta),
        "eta_0_over_2beta": float(2 * eta / (2 * beta)),
        "contraction_factor_c": c,
        "residual_at_centre": residual,
        "residual_condition_holds": bool(residual <= (1 - c) * radius),
    }


def ema_extended_jacobian(a: np.ndarray, b: np.ndarray, d: int, tau: float) -> np.ndarray:
    """Linearization of the game in which each player reads the other's EMA copy
    (state (p, e, pbar, ebar); pbar' = (1-tau) pbar + tau p).  The frozen copies
    were carencia (i) of the Teorema 1 row; here they move."""
    n = 2 * d
    j = np.zeros((2 * n, 2 * n))
    j[:n, :n] = a
    j[:d, n + d:] = b[:d, d:]
    j[d:n, n:n + d] = b[d:, :d]
    j[n:, :n] = tau * np.eye(n)
    j[n:, n:] = (1 - tau) * np.eye(n)
    return j


def ema_extended_certificate(d: int, r: int, seed: int, tau: float, eta_frac: float = 0.5) -> dict[str, float]:
    """Prediction written before measuring (PLAN-FALSABILIDAD §12.2): the
    4-component system contracts in a block-weighted Euclidean norm for eta < 2 beta
    and tau small.  Measured: Schur-stable in every instance and every tau, the
    eta-threshold of the extended system is never below the instantaneous one
    (EMA observation, like delay, never destabilizes), and a single block weight
    w on the copies gives ||D J D^-1||_2 < 1 in most but not all instances at
    eta_0/2 -- the honest number is recorded, not the prediction."""
    cp, ce = make_banks(d, r, seed)
    x = fixed_point(cp, ce, d)
    eta0 = bisect_threshold(x, cp, ce, d, 0)
    eta = eta_frac * eta0
    a, b = blocks(x, cp, ce, d, eta)
    j = ema_extended_jacobian(a, b, d, tau)
    n = 2 * d
    rho = float(max(abs(np.linalg.eigvals(j))))
    best_norm, best_w = np.inf, 1.0
    for w in np.logspace(-3, 3, 61):
        dm = np.concatenate([np.ones(n), np.sqrt(w) * np.ones(n)])
        nrm = float(np.linalg.norm((j * dm[:, None]) / dm[None, :], 2))
        if nrm < best_norm:
            best_norm, best_w = nrm, float(w)
    lo, hi = 0.01, 30.0
    for _ in range(40):
        mid = (lo + hi) / 2
        a2, b2 = blocks(x, cp, ce, d, mid)
        if max(abs(np.linalg.eigvals(ema_extended_jacobian(a2, b2, d, tau)))) < 1:
            lo = mid
        else:
            hi = mid
    return {
        "d": d,
        "regions": r,
        "seed": seed,
        "tau": tau,
        "eta": float(eta),
        "spectral_radius": rho,
        "best_block_weighted_norm": best_norm,
        "best_weight": best_w,
        "eta_threshold_ratio_ext_over_instant": float(lo / eta0),
    }


def cocoercivity_bound(d: int, r: int, seed: int, eta: float | None = None) -> dict[str, float]:
    """PerturbedBaillonHaddad.v at the joint fixed point: with DG = S + K
    (S symmetric, mu I <= S <= L I; K antisymmetric, |K| <= kappa) the
    cocoercivity constant obeys beta >= 1 / (sqrt L + kappa / sqrt mu)^2, which
    is Baillon-Haddad's 1/L at kappa = 0.  beta_loc is the EXACT local constant
    (1 / lambda_max of the pencil (M^T M, S)); the bound is compared to it."""
    cp, ce = make_banks(d, r, seed)
    x = fixed_point(cp, ce, d)
    if eta is None:
        eta = bisect_threshold(x, cp, ce, d, 0) / 2
    a, b = blocks(x, cp, ce, d, eta)
    m = (np.eye(2 * d) - (a + b)) / eta  # the pseudo-gradient's Jacobian DG
    sym, anti = (m + m.T) / 2, (m - m.T) / 2
    ev = np.linalg.eigvalsh(sym)
    mu, lam = float(ev.min()), float(ev.max())
    kappa = float(np.linalg.norm(anti, 2))
    chol = np.linalg.cholesky(sym)
    inv = np.linalg.inv(chol)
    beta_loc = float(1 / np.linalg.eigvalsh(inv @ (m.T @ m) @ inv.T).max())
    bound = float(1 / (np.sqrt(lam) + kappa / np.sqrt(mu)) ** 2)
    # SharedRepertoireSymmetryBreaking.v: at a fixed point the antisymmetric part is
    # exactly (w_e^P - w_p^E)/2 times [[0, I + e p^T], [-(I + e p^T)^T, 0]]
    p, e = x[:d], x[d:]
    rp = np.vstack([cp, e])
    wp = np.exp(rp @ p)
    wp /= wp.sum()
    re_ = np.vstack([ce, p])
    we = np.exp(re_ @ e)
    we /= we.sum()
    c = 0.5 * (wp[-1] - we[-1]) * (np.eye(d) + np.outer(e, p))
    k_pred = np.zeros((2 * d, 2 * d))
    k_pred[:d, d:] = c
    k_pred[d:, :d] = -c.T
    k_residual = float(np.linalg.norm(anti - k_pred))
    return {
        "d": d,
        "regions": r,
        "seed": seed,
        "eta": float(eta),
        "mu_local": mu,
        "L_local": lam,
        "kappa_local": kappa,
        "beta_local_exact": beta_loc,
        "perturbed_baillon_haddad_bound": bound,
        "one_over_L": float(1 / lam),
        "bound_holds": bool(bound <= beta_loc + 1e-12),
        "tightness": float(bound / beta_loc),
        "attention_weight_P_on_E": float(wp[-1]),
        "attention_weight_E_on_P": float(we[-1]),
        "antisymmetric_part_structural_residual": k_residual,
    }


def symmetry_breaking(d: int, r: int, seed: int, eta: float = 0.05, iters: int = 30000) -> dict[str, float]:
    """SharedRepertoireSymmetryBreaking.v, measured.  Identical banks C_P = C_E:
    the symmetric fixed point p = e = x is a potential-game equilibrium (kappa = 0)
    and it is a SADDLE when lambda_min(H - w B) < 0, B = I + x x^T, w = attention on
    the partner -- in particular whenever w > lambda_min(H) (B >= I).  The pair
    then differentiates: a 1e-6 perturbation lands at an asymmetric fixed point."""
    cp, _ = make_banks(d, r, seed)
    ce = cp.copy()
    x = fixed_point(cp, ce, d)
    p = x[:d]
    regions = np.vstack([cp, p])
    w = np.exp(regions @ p)
    w /= w.sum()
    w_partner = float(w[-1])
    h = hess_phi(p, regions)
    lam_min = float(np.linalg.eigvalsh(h).min())
    t = h - w_partner * (np.eye(d) + np.outer(p, p))
    t_min = float(np.linalg.eigvalsh(t).min())
    a, b = blocks(x, cp, ce, d, 0.02)
    rho = float(max(abs(np.linalg.eigvals(a + b))))
    kappa = float(np.linalg.norm(((a + b) - (a + b).T) / 2, 2))
    y = x + 1e-6 * np.random.default_rng(seed).normal(size=2 * d)
    for _ in range(iters):
        pp, ee = step(y[:d], y[d:], y[d:], y[:d], cp, ce, eta)
        y = np.concatenate([pp, ee])
    return {
        "d": d,
        "regions": r,
        "seed": seed,
        "symmetric_fixed_point_norm": float(np.linalg.norm(p)),
        "attention_on_partner": w_partner,
        "lambda_min_H": lam_min,
        "lambda_min_transverse": t_min,
        "kappa_at_symmetric_point": kappa,
        "spectral_radius_eta_0_02": rho,
        "sufficient_condition_w_gt_lambda_min": bool(w_partner > lam_min),
        "saddle": bool(t_min < 0),
        "final_asymmetry": float(np.linalg.norm(y[:d] - y[d:])),
        "final_gradient_norm": float(np.linalg.norm(pseudo_gradient(y, cp, ce, d))),
    }


def pitchfork_scan(d: int = 2, r: int = 4, seed: int = 2, scales=None, eta: float = 0.05, iters: int = 80000) -> dict[str, object]:
    """Scan the repertoire strength s (bank scaled by s; s ~ inverse temperature) of
    one identical-bank instance through the symmetry-breaking threshold.  At the
    symmetric point the weights are near-uniform, w_partner ~ 1/(R+1), while
    lambda_min(H) grows like s^2, so cold (large s) pairs keep the shared identity
    and hot (small s) pairs differentiate; the onset is a supercritical pitchfork,
    |p - e| ~ (-lambda_min(T))^k with k ~ 1/2, continuous at the threshold."""
    cp0, _ = make_banks(d, r, seed)
    if scales is None:
        scales = list(np.linspace(0.40, 1.00, 25))
    rows = []
    for sc in scales:
        cp = sc * cp0
        ce = cp.copy()
        x = fixed_point(cp, ce, d)
        p = x[:d]
        reg = np.vstack([cp, p])
        w = np.exp(reg @ p)
        w /= w.sum()
        h = hess_phi(p, reg)
        tmin = float(np.linalg.eigvalsh(h - w[-1] * (np.eye(d) + np.outer(p, p))).min())
        y = x + 1e-4 * np.random.default_rng(1).normal(size=2 * d)
        for _ in range(iters):
            pp, ee = step(y[:d], y[d:], y[d:], y[:d], cp, ce, eta)
            y = np.concatenate([pp, ee])
        rows.append({"scale": float(sc), "lambda_min_transverse": tmin,
                     "asymmetry": float(np.linalg.norm(y[:d] - y[d:])),
                     "attention_on_partner": float(w[-1]), "lambda_min_H": float(np.linalg.eigvalsh(h).min())})
    pts = [(t["lambda_min_transverse"], t["asymmetry"]) for t in rows
           if t["lambda_min_transverse"] < 0 and t["asymmetry"] > 1e-3 and -t["lambda_min_transverse"] < 0.06]
    exponent = float(np.polyfit(np.log([-t for t, _ in pts]), np.log([a for _, a in pts]), 1)[0]) if len(pts) >= 3 else float("nan")
    return {"d": d, "regions": r, "seed": seed, "rows": rows, "pitchfork_exponent": exponent, "n_fit_points": len(pts)}


def multistability(d: int, r: int, seed: int, starts: int = 12, eta: float = 0.05, iters: int = 40000) -> dict[str, object]:
    """Does the asymmetric-bank instance have ONE fixed point?  Iterate the game from
    random initial states (scale 3) and collect distinct converged points
    (gradient < 1e-8, mutual distance > 1e-4).  Measured 2026-09-11 night: 7 of 24
    instances have at least two stable fixed points -- global uniqueness, which
    the fast-stability hypothesis asks for, is false in the family; every theorem of the day is local (on
    a ball) and stays valid."""
    cp, ce = make_banks(d, r, seed)
    x0 = fixed_point(cp, ce, d)
    rng = np.random.default_rng(seed + 7)
    found = [x0]
    for _ in range(starts):
        y = rng.normal(size=2 * d) * 3.0
        for _ in range(iters):
            pp, ee = step(y[:d], y[d:], y[d:], y[:d], cp, ce, eta)
            y = np.concatenate([pp, ee])
        if np.linalg.norm(pseudo_gradient(y, cp, ce, d)) < 1e-8 and all(np.linalg.norm(y - f) > 1e-4 for f in found):
            found.append(y)
    return {"d": d, "regions": r, "seed": seed, "n_fixed_points_found": len(found),
            "distances_from_origin_fixed_point": [float(np.linalg.norm(f - x0)) for f in found[1:]]}


def critical_temperature(d: int, r: int, seed: int, eta: float = 0.05, iters: int = 80000) -> dict[str, float]:
    """SharedIdentityCriticalTemperature.v, measured.  Centered shared bank: the
    origin is the symmetric fixed point, weights are uniform there, and the
    transverse form is (1/N)(sum_k <c_k, v>^2 / T^2 - |v|^2), so the shared identity
    is a saddle iff sigma_min(C) < T -- T_c = sigma_min(C).  With the bank scaled by
    s (s = 1/T) the predicted critical strength is 1/sigma_min(C); it is compared
    with a bisection on lambda_min of the transverse operator, and the asymmetry
    just below threshold is recorded."""
    cp0, _ = make_banks(d, r, seed)
    cp0 = cp0 - cp0.mean(axis=0)
    smin = float(np.linalg.svd(cp0, compute_uv=False).min())
    predicted = 1 / smin

    def tmin(sc: float) -> float:
        cp = sc * cp0
        p = np.zeros(d)
        reg = np.vstack([cp, p])
        w = np.exp(reg @ p)
        w /= w.sum()
        h = hess_phi(p, reg)
        return float(np.linalg.eigvalsh(h - w[-1] * (np.eye(d) + np.outer(p, p))).min())

    lo, hi = 0.05, 20.0
    for _ in range(60):
        mid = (lo + hi) / 2
        if tmin(mid) < 0:
            lo = mid
        else:
            hi = mid
    sc = 0.95 * lo
    cp = sc * cp0
    ce = cp.copy()
    y = 1e-4 * np.random.default_rng(0).normal(size=2 * d)
    for _ in range(iters):
        pp, ee = step(y[:d], y[d:], y[d:], y[:d], cp, ce, eta)
        y = np.concatenate([pp, ee])
    origin_residual = float(np.linalg.norm(pseudo_gradient(np.zeros(2 * d), cp, ce, d)))
    return {"d": d, "regions": r, "seed": seed, "sigma_min": smin, "predicted_critical_strength": predicted,
            "bisected_critical_strength": float(lo), "origin_gradient_norm": origin_residual,
            "asymmetry_at_0_95_critical": float(np.linalg.norm(y[:d] - y[d:]))}


def random_block_survey(n: int = 400, dim: int = 3, kmax: int = 6, seed: int = 11) -> dict[str, object]:
    """Regenerable source for K.13's block counts.  Random k=0-stable block pairs
    (A own, B cross, dim x dim) at two draw scales: how many are destabilized by
    some delay k <= kmax when the blocks are (i) symmetric with the numerical range
    of A +- B inside (-1, 1) (DelaySymmetricBlocksSafe.v's hypothesis: never) and
    (ii) general with rho(A + B) < 1 (rotation inside a player: sometimes); and, for
    the general ones, the destabilization rate below and just above the Bendixson
    margin rho + kappa < 1 (DelayBendixsonMargin.v: never below)."""
    rng = np.random.default_rng(seed)
    out: dict[str, object] = {"n": n, "dim": dim, "kmax": kmax}
    for label, scale in (("large", 1.0 / dim), ("moderate", 1.0 / (2 * dim))):
        def draw(symmetric: bool):
            while True:
                a = rng.normal(size=(dim, dim)) * scale
                b = rng.normal(size=(dim, dim)) * scale
                if symmetric:
                    a, b = (a + a.T) / 2, (b + b.T) / 2
                    if max(abs(np.linalg.eigvalsh(a + b)).max(), abs(np.linalg.eigvalsh(a - b)).max()) < 1:
                        return a, b
                elif companion_radius(a, b, 0) < 1:
                    return a, b

        sym_bad = 0
        for _ in range(n):
            a, b = draw(True)
            sym_bad += max(companion_radius(a, b, k) for k in range(1, kmax + 1)) > 1
        gen_bad = below_tot = below_bad = above_tot = above_bad = 0
        for _ in range(n):
            a, b = draw(False)
            bad = max(companion_radius(a, b, k) for k in range(1, kmax + 1)) > 1
            gen_bad += bad
            rho, kappa = bendixson_margin(a, b)
            if rho + kappa < 1:
                below_tot += 1
                below_bad += bad
            elif rho + kappa < 1.25:
                above_tot += 1
                above_bad += bad
        out[label] = {"scale": scale, "symmetric_destabilized": int(sym_bad), "general_destabilized": int(gen_bad),
                      "below_margin_total": int(below_tot), "below_margin_destabilized": int(below_bad),
                      "margin_1_to_1_25_total": int(above_tot), "margin_1_to_1_25_destabilized": int(above_bad)}
    return out


def universal_amplitude(cases=None, fracs=(0.95, 0.90), eta: float = 0.05, iters: int = 120000) -> list[dict[str, float]]:
    """The amplitude law below T_c on more centered instances (d up to 8): with
    f = sigma_min(C)/T, |p - e| / sqrt(1 - f^2) should be ~2 independent of d, R, bank."""
    if cases is None:
        cases = [(d, r, seed) for d, r in ((2, 4), (3, 6), (4, 7), (5, 8), (6, 9), (8, 12)) for seed in range(4)]
    rows = []
    for d, r, seed in cases:
        cp0, _ = make_banks(d, r, seed)
        cp0 = cp0 - cp0.mean(axis=0)
        sc = 1 / float(np.linalg.svd(cp0, compute_uv=False).min())
        row = {"d": d, "regions": r, "seed": seed}
        for f in fracs:
            cp = f * sc * cp0
            ce = cp.copy()
            y = 1e-4 * np.random.default_rng(0).normal(size=2 * d)
            for _ in range(iters):
                pp, ee = step(y[:d], y[d:], y[d:], y[:d], cp, ce, eta)
                y = np.concatenate([pp, ee])
            asym = float(np.linalg.norm(y[:d] - y[d:]))
            row[f"asymmetry_at_{f}"] = asym
            row[f"amplitude_at_{f}"] = asym / float(np.sqrt(1 - f * f))
        rows.append(row)
    return rows


def jacobian_ball_certificate(d: int, r: int, seed: int, eta: float | None = None,
                              radius: float | None = None, samples: int = 200) -> dict[str, float]:
    """JacobianBoundsOnBallGiveMonotoneCocoercive.v, measured.  On the ball B(x_hat, rad):
    pointwise Jacobian bounds mu_ball = min lambda_min(sym DG), L_ball = max lambda_max
    (sym DG), kappa_ball = max |antisym DG| over random points (an estimate; the ball
    minimum is approached, not bounded).  The file then GIVES beta_link =
    1/(sqrt L + kappa/sqrt mu)^2 as a theorem (modulo the segment average), so beta is
    no longer sampled: it is compared with the sampled function-level beta of
    monotone_certificate, which must be >= beta_link.  Consistency of the continuity
    route: mu_ball >= mu(x_hat) - L_J rad with L_J the (estimated) Lipschitz constant
    of DG from banach_certificate."""
    cp, ce = make_banks(d, r, seed)
    x = fixed_point(cp, ce, d)
    if eta is None:
        eta = bisect_threshold(x, cp, ce, d, 0) / 2
    bc = banach_certificate(d, r, seed, eta)
    if radius is None:
        radius = bc["ball_radius"]
    rng = np.random.default_rng(seed + 4000)
    mus, ls, ks = [], [], []
    for _ in range(samples + 1):
        v = rng.normal(size=2 * d)
        v *= (rng.uniform(0, 1) if _ else 0.0) * radius / np.linalg.norm(v)
        a, b = blocks(x + v, cp, ce, d, eta)
        m = (np.eye(2 * d) - (a + b)) / eta
        sym, anti = (m + m.T) / 2, (m - m.T) / 2
        ev = np.linalg.eigvalsh(sym)
        mus.append(float(ev.min()))
        ls.append(float(ev.max()))
        ks.append(float(np.linalg.norm(anti, 2)))
    mu_c, mu_ball, l_ball, k_ball = mus[0], min(mus), max(ls), max(ks)
    beta_link = 1 / (np.sqrt(l_ball) + k_ball / np.sqrt(mu_ball)) ** 2
    mono = monotone_certificate(d, r, seed, eta, radius)
    q = 1 - 2 * eta * mu_ball + eta * eta * mu_ball / beta_link
    c = float(np.sqrt(max(q, 0.0)))
    return {
        "d": d, "regions": r, "seed": seed, "eta": float(eta), "ball_radius": float(radius),
        "mu_at_centre": mu_c, "mu_ball": mu_ball, "L_ball": l_ball, "kappa_ball": k_ball,
        "beta_link_from_jacobian": float(beta_link),
        "beta_sampled_function_level": mono["beta_estimate"],
        "beta_link_below_sampled": bool(beta_link <= mono["beta_estimate"] + 1e-9),
        "mu_ball_vs_continuity_bound": mu_ball - (mu_c - bc["lipschitz_of_jacobian_estimate"] * radius),
        "step_condition_eta_lt_2beta_link": bool(eta < 2 * beta_link),
        "mu_beta_le_one": bool(mu_ball * beta_link <= 1),
        "contraction_factor_c": c,
        "residual_condition_holds": bool(bc["residual_at_centre"] <= (1 - c) * radius),
    }


def closed_form_ball_certificate(d: int, r: int, seed: int, lipschitz_factor: float = 16.0) -> dict[str, float]:
    """The certificate with NO sampling on the ball.  Only the centre is computed
    (mu, L, kappa of DG at x_hat, exact eigenvalues); the ball bounds come from a
    closed-form Lipschitz constant of DG, L_DG <= lipschitz_factor * R_c^3 with R_c the
    largest region norm on the ball (the third-cumulant bound of log-sum-exp with
    regions in a ball of radius R_c is 8 R_c^3; the partner region and the cross
    block are budgeted with another factor 2 -- a hand bound, measured to hold with
    ~100x slack: L_DG / R_c^3 <= 0.16 in the 24 instances).  Radius
    rad = mu / (2 L_DG) keeps mu_ball >= mu/2; then beta_link, the step condition and
    the residual condition are checked at eta = eta_0/2 and, failing that, eta_0/4."""
    cp, ce = make_banks(d, r, seed)
    x = fixed_point(cp, ce, d)
    p, e = x[:d], x[d:]
    eta0 = bisect_threshold(x, cp, ce, d, 0)
    a, b = blocks(x, cp, ce, d, 1.0)
    m = np.eye(2 * d) - (a + b)  # DG at the centre (eta = 1)
    sym, anti = (m + m.T) / 2, (m - m.T) / 2
    ev = np.linalg.eigvalsh(sym)
    mu, lam, kappa = float(ev.min()), float(ev.max()), float(np.linalg.norm(anti, 2))
    rc = max(np.linalg.norm(cp, axis=1).max(), np.linalg.norm(ce, axis=1).max(),
             np.linalg.norm(p) + 1, np.linalg.norm(e) + 1)
    l_dg = lipschitz_factor * rc ** 3
    rad = mu / (2 * l_dg)
    mu_b, l_b, k_b = mu - l_dg * rad, lam + l_dg * rad, kappa + l_dg * rad
    beta = 1 / (np.sqrt(l_b) + k_b / np.sqrt(mu_b)) ** 2
    res = float(np.linalg.norm(pseudo_gradient(x, cp, ce, d)))  # |F x_hat - x_hat| / eta
    out = {"d": d, "regions": r, "seed": seed, "R_c": float(rc), "L_DG_closed_form": float(l_dg),
           "ball_radius": float(rad), "mu_centre": mu, "mu_ball": float(mu_b), "L_ball": float(l_b),
           "kappa_ball": float(k_b), "beta_link": float(beta), "gradient_norm_at_centre": res}
    for frac in (0.5, 0.25, 0.125):
        eta = frac * eta0
        q = 1 - 2 * eta * mu_b + eta * eta * mu_b / beta
        c = float(np.sqrt(max(q, 0.0)))
        holds = (eta < 2 * beta) and (mu_b * beta <= 1) and (eta * res <= (1 - c) * rad)
        out.update({"eta": float(eta), "eta_fraction_of_eta_0": frac, "contraction_factor_c": c,
                    "certificate_holds": bool(holds)})
        if holds:
            break
    return out


def susceptibility(d: int, r: int, seed: int, eta: float = 0.05, force: float = 1e-3,
                   directions: int = 6, iters: int = 60000) -> dict[str, float]:
    """GoalFreedomMeetsContinuation.v, measured.  Push player P's field by a constant
    force f (G_P -> G_P - f), iterate to the new joint equilibrium, and read the
    susceptibility chi = |dx*| / |f| (goal-freedom: how far a unit effort moves the
    world) against the continuation margin: the theorem gives chi <= 1/mu, and for
    a symmetric Jacobian 1/mu = eta / (1 - rho_slow) with rho_slow the slowest
    multiplier of J = I - eta DG.  Measured: the bound is tight (chi mu -> 1 along the
    slow mode) -- gamma_max (1 - |lambda|_slow) = eta."""
    cp, ce = make_banks(d, r, seed)
    x0 = fixed_point(cp, ce, d)
    a, b = blocks(x0, cp, ce, d, eta)
    j = a + b
    m = (np.eye(2 * d) - j) / eta
    mu = float(np.linalg.eigvalsh((m + m.T) / 2).min())
    rho_slow = float(max(np.linalg.eigvals(j).real))
    rng = np.random.default_rng(seed + 77)
    chi_full, chi_e = 0.0, 0.0
    for _ in range(directions):
        f = rng.normal(size=d)
        f *= force / np.linalg.norm(f)
        y = x0.copy()
        for _ in range(iters):
            g = pseudo_gradient(y, cp, ce, d)
            g[:d] -= f
            y = y - eta * g
        dx = y - x0
        chi_full = max(chi_full, float(np.linalg.norm(dx) / force))
        chi_e = max(chi_e, float(np.linalg.norm(dx[d:]) / force))
    # the slow-mode push on the JOINT field saturates the bound: f along the mu-eigenvector
    # of sym DG (both players), with a smaller force so the linear response dominates
    v = np.linalg.eigh((m + m.T) / 2)[1][:, 0]
    small = force / 10
    fj = v * small
    y = x0.copy()
    for _ in range(iters):
        y = y - eta * (pseudo_gradient(y, cp, ce, d) - fj)
    chi_slow = float(np.linalg.norm(y - x0) / small)
    return {"d": d, "regions": r, "seed": seed, "eta": eta, "mu": mu, "rho_slow": rho_slow,
            "one_over_mu": 1 / mu, "eta_over_one_minus_rho_slow": eta / (1 - rho_slow),
            "chi_random_max": chi_full, "chi_E_random_max": chi_e, "chi_slow_mode": chi_slow,
            "chi_slow_mode_times_mu": chi_slow * mu}


def susceptibility_bracket(d: int, r: int, seed: int) -> dict[str, float]:
    """SusceptibilityRotationBracket.v, measured.  Linearize the pseudo-gradient at the
    fixed point, DG = S + A (S symmetric, A antisymmetric), mu = lambda_min(S) with
    slow mode v.  The theorem brackets the maximal linear susceptibility
    chi = ||DG^-1|| between 1/sqrt(mu^2 + |Av|^2) and 1/mu, with equality on the right
    iff the rotation A annihilates a slow mode: 1/sqrt(1 + r^2) <= chi mu <= 1,
    r = |Av| / mu."""
    cp, ce = make_banks(d, r, seed)
    x0 = fixed_point(cp, ce, d)
    a, b = blocks(x0, cp, ce, d, 1.0)
    m = np.eye(2 * d) - (a + b)
    sym, anti = (m + m.T) / 2, (m - m.T) / 2
    w, vecs = np.linalg.eigh(sym)
    mu, v = float(w[0]), vecs[:, 0]
    chi = float(np.linalg.norm(np.linalg.inv(m), 2))
    rot = float(np.linalg.norm(anti @ v) / mu)
    return {"d": d, "regions": r, "seed": seed, "mu": mu, "chi_times_mu": chi * mu,
            "r_rotation_on_slow_mode": rot, "lower_end": float(1 / np.sqrt(1 + rot**2)),
            "pythagoras_residual": float(abs(np.linalg.norm(m @ v) ** 2 - mu**2 - np.linalg.norm(anti @ v) ** 2))}


def rotation_costs_freedom(d: int, r: int, seed: int, thetas=(0.0, 0.05, 0.1, 0.2, 0.4, 0.8)) -> dict[str, object]:
    """GoalFreedomMeetsContinuation.v, RedQueen section, measured: add theta * K (K a
    unit-norm random antisymmetric matrix, Proposicion 7's rotational Red Queen) to
    the pseudo-gradient's Jacobian at the fixed point.  The monotonicity margin mu
    (lambda_min of the symmetric part) is untouched, and the maximal linear
    susceptibility ||M^-1|| falls below 1/mu: rotation costs goal-freedom and buys
    no continuation.  The isotropic law 1/sqrt(1 + (theta/mu)^2) is the lower
    envelope."""
    cp, ce = make_banks(d, r, seed)
    x = fixed_point(cp, ce, d)
    a, b = blocks(x, cp, ce, d, 1.0)
    m = np.eye(2 * d) - (a + b)
    sym = (m + m.T) / 2
    mu = float(np.linalg.eigvalsh(sym).min())
    rng = np.random.default_rng(seed)
    k = rng.normal(size=(2 * d, 2 * d))
    k = (k - k.T) / 2
    k /= np.linalg.norm(k, 2)
    rows = []
    for theta in thetas:
        mt = m + theta * k
        rows.append({"theta": theta,
                     "chi_max_times_mu": float(np.linalg.norm(np.linalg.inv(mt), 2) * mu),
                     "mu_ratio": float(np.linalg.eigvalsh((mt + mt.T) / 2).min() / mu),
                     "isotropic_envelope": float(1 / np.sqrt(1 + (theta / mu) ** 2))})
    return {"d": d, "regions": r, "seed": seed, "mu": mu, "rows": rows}


def rotation_detector(
    d: int = 3, r: int = 5, seed: int = 1, thetas=(0.0, 0.1, 0.2, 0.3, 0.4, 0.6, 1.0)
) -> list[dict]:
    """Latency as a rotation detector.  Take the satiated game's Schur-stable
    blocks at 0.7 eta_0 and add theta * K with K a unit-norm antisymmetric
    bipartite (rotational) cross coupling.  The synchronous (k = 0) system
    stays stable for every theta here; the delayed one crosses the unit
    circle once rho + kappa is well past 1 -- so a delay can reveal a
    rotational part that the synchronous spectrum hides
    (DelayBendixsonMargin.v: rho + kappa < 1 forbids this)."""
    cp, ce = make_banks(d, r, seed)
    x = fixed_point(cp, ce, d)
    eta0 = bisect_threshold(x, cp, ce, d, 0)
    a, b = blocks(x, cp, ce, d, eta0 * 0.7)
    rng = np.random.default_rng(0)
    g = rng.normal(size=(d, d))
    kk = np.zeros((2 * d, 2 * d))
    kk[:d, d:] = g
    kk[d:, :d] = -g.T
    kk /= np.linalg.norm(kk, 2)
    out = []
    for theta in thetas:
        bt = b + theta * kk
        rho, kappa = bendixson_margin(a, bt)
        r0 = companion_radius(a, bt, 0)
        rk = max(companion_radius(a, bt, k) for k in range(1, 7))
        out.append(
            {
                "theta": theta,
                "rho_plus_kappa": round(rho + kappa, 4),
                "radius_k0": round(float(r0), 4),
                "max_radius_k1_6": round(float(rk), 4),
                "delay_destabilized": bool(r0 < 1 and rk > 1),
            }
        )
    return out


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--seeds", type=int, default=6)
    ap.add_argument("--kmax", type=int, default=10)
    ap.add_argument("--out", type=Path, default=None)
    args = ap.parse_args()
    rows = []
    for d, r in ((2, 4), (3, 5), (4, 7), (6, 9)):
        for seed in range(args.seeds):
            row = measure(d, r, seed, args.kmax)
            rows.append(row)
            print(row)
    detector = rotation_detector()
    for row in detector:
        print(row)
    norms = [contraction_norms(d, r, seed) for d, r in ((2, 4), (3, 5), (4, 7), (6, 9)) for seed in range(args.seeds)]
    for row in norms:
        print(row)
    certs = [banach_certificate(d, r, seed) for d, r in ((2, 4), (3, 5), (4, 7), (6, 9)) for seed in range(args.seeds)]
    for row in certs:
        print(row)
    mono = [monotone_certificate(d, r, seed) for d, r in ((2, 4), (3, 5), (4, 7), (6, 9)) for seed in range(args.seeds)]
    for row in mono:
        print(row)
    ema = [ema_extended_certificate(d, r, seed, tau, frac)
           for d, r in ((2, 4), (3, 5), (4, 7), (6, 9)) for seed in range(args.seeds)
           for tau in (0.05, 0.2, 0.5) for frac in (0.5, 0.25)]
    if args.out:
        args.out.write_text(
            json.dumps({"instances": rows, "rotation_detector": detector, "norm_comparison": norms,
                        "banach_certificates": certs, "monotone_certificates": mono,
                        "ema_extended": ema,
                        "cocoercivity_bounds": [cocoercivity_bound(d, r, seed) for d, r in ((2, 4), (3, 5), (4, 7), (6, 9)) for seed in range(args.seeds)],
                        "symmetry_breaking": [symmetry_breaking(d, r, seed) for d, r in ((2, 4), (3, 5), (4, 7), (6, 9)) for seed in range(12)],
                        "pitchfork": pitchfork_scan(),
                        "multistability": [multistability(d, r, seed) for d, r in ((2, 4), (3, 5), (4, 7), (6, 9)) for seed in range(args.seeds)],
                        "critical_temperature": [critical_temperature(d, r, seed) for d, r in ((2, 4), (3, 5), (4, 7), (6, 9)) for seed in range(3)],
                        "universal_amplitude": universal_amplitude(),
                        "random_block_survey": random_block_survey(),
                        "jacobian_ball_certificates": [jacobian_ball_certificate(d, r, seed) for d, r in ((2, 4), (3, 5), (4, 7), (6, 9)) for seed in range(args.seeds)],
                        "closed_form_certificates": [closed_form_ball_certificate(d, r, seed) for d, r in ((2, 4), (3, 5), (4, 7), (6, 9)) for seed in range(args.seeds)],
                        "susceptibility": [susceptibility(d, r, seed) for d, r in ((2, 4), (3, 5), (4, 7), (6, 9)) for seed in range(args.seeds)],
                        "susceptibility_bracket": [susceptibility_bracket(d, r, seed) for d, r in ((2, 4), (3, 5), (4, 7), (6, 9)) for seed in range(args.seeds)],
                        "rotation_costs_freedom": [rotation_costs_freedom(d, r, seed) for d, r, seed in ((2, 4, 1), (3, 5, 2), (4, 7, 0), (6, 9, 3))]}, indent=2) + "\n"
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
