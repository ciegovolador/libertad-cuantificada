#!/usr/bin/env python3
"""The free energy is the fast layer's Lyapunov function; the QK-OV loop decides its sign.

Companion to `coq/theories/FreeEnergyIsFastLyapunov.v` (the one-step inequalities, monotonicity,
the EMA identity) and `coq/theories_native/FastEquilibriumExistsInteriorHull.v` (existence and
uniqueness of the equilibrium the orbits are measured against).

One player against GIVEN regions e_i (rows of E), linear value channel:
    p_dot = W_v <e>_w(Mp),   phi(p) = ln Z(Mp),   K = M W_v   (M = W_k^T W_q / T).
Then phi_dot = g^T K g with g = <e>_w.  Measured on random configurations:

  1. dissipative (sym K < 0, K NOT symmetric): phi never increases along the ODE (RK4) nor along
     the recursion at the step bound eta < kappa / (2 |K|^2 R_E^2);
  2. converse: if u^T K u > 0, regions +-a u plus a small spread make the equilibrium linearly
     unstable (spec(K H*) leaves the left half-plane);
  3. EMA teacher: the linearization of (p, p') stays Hurwitz for every lambda', beta, and
     V = phi(p) + (lambda'/beta) phi(p') never increases along the nonlinear ODE.

Usage:   python3 analysis/fast_lyapunov_check.py
Artifact: artifacts/fast_lyapunov_check.json
"""

from __future__ import annotations

import json
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
ARTIFACT = ROOT / "artifacts" / "fast_lyapunov_check.json"


def centroid(E: np.ndarray, q: np.ndarray):
    a = E @ q
    w = np.exp(a - a.max())
    w /= w.sum()
    return w @ E, w


def lnz(E: np.ndarray, q: np.ndarray) -> float:
    a = E @ q
    m = a.max()
    return float(m + np.log(np.exp(a - m).sum()))


def hessian(E: np.ndarray, q: np.ndarray) -> np.ndarray:
    g, w = centroid(E, q)
    return (E * w[:, None]).T @ E - np.outer(g, g)


def equilibrium(E: np.ndarray) -> np.ndarray:
    """Damped Newton on the convex ln Z; its minimizer is the centroid-zero query."""
    q = np.zeros(E.shape[1])
    for _ in range(300):
        g, _ = centroid(E, q)
        if np.linalg.norm(g) < 1e-14:
            break
        step = np.linalg.solve(hessian(E, q), g)
        t, f0 = 1.0, lnz(E, q)
        while lnz(E, q - t * step) > f0 - 1e-4 * t * (g @ step) and t > 1e-12:
            t /= 2
        q = q - t * step
    return q


def random_dissipative(rng, d: int) -> np.ndarray:
    S = rng.normal(size=(d, d))
    S = S @ S.T + 0.3 * np.eye(d)
    A = rng.normal(size=(d, d)) * 2
    return -S + (A - A.T)  # sym K = -S < 0, antisymmetric part of comparable size


def rk4(f, x, dt, steps, V):
    vals = [V(x)]
    for _ in range(steps):
        k1 = f(x)
        k2 = f(x + dt / 2 * k1)
        k3 = f(x + dt / 2 * k2)
        k4 = f(x + dt * k3)
        x = x + dt / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
        vals.append(V(x))
    return x, np.array(vals)


def main(n_configs: int = 60, ode_steps: int = 10000, seed: int = 11, write: bool = True) -> dict:
    rng = np.random.default_rng(seed)
    ode_increase = rec_increase = ode_runs = 0
    ema_lin_unstable = ema_increase = ema_runs = 0
    converse_tested = converse_missed = 0
    max_rel_dist = 0.0
    for _ in range(n_configs):
        d = int(rng.integers(2, 5))
        R = int(rng.integers(d + 2, 9))
        E = rng.normal(size=(R, d))
        E -= E.mean(0)  # origin interior to the hull, generically
        M = rng.normal(size=(d, d)) + 2 * np.eye(d)
        K = random_dissipative(rng, d)
        Wv = np.linalg.solve(M, K)
        qs = equilibrium(E)
        ps = np.linalg.solve(M, qs)
        phi = lambda p: lnz(E, M @ p)  # noqa: E731

        # 1a. ODE
        p0 = rng.normal(size=d) * 5
        pend, f = rk4(lambda p: Wv @ centroid(E, M @ p)[0], p0, 0.02, ode_steps, phi)
        ode_runs += 1
        ode_increase += bool(np.any(np.diff(f) > 1e-9))
        max_rel_dist = max(max_rel_dist, float(np.linalg.norm(pend - ps) / np.linalg.norm(p0 - ps)))

        # 1b. recursion at the step bound
        kappa = float(-np.linalg.eigvalsh((K + K.T) / 2).max())
        RE2 = float(np.max(np.sum(E**2, 1)))
        Kn = float(np.linalg.norm(K, 2))
        eta = 0.9 * min(kappa / (2 * Kn**2 * RE2), 1 / (2 * Kn * RE2))
        p, prev = p0.copy(), np.inf
        for _ in range(ode_steps // 5):
            fv = phi(p)
            if fv > prev + 1e-12:
                rec_increase += 1
                break
            prev = fv
            p = p + eta * Wv @ centroid(E, M @ p)[0]

        # 3. EMA teacher: linearization and nonlinear V
        lam, beta = rng.uniform(0, 3), rng.uniform(0.05, 1)
        B = Wv @ hessian(E, qs) @ M
        J = np.block([[-lam * np.eye(d) + B, lam * np.eye(d)], [beta * np.eye(d), -beta * np.eye(d)]])
        ema_lin_unstable += bool(np.linalg.eigvals(J).real.max() > 1e-12)

        def ema(x):
            p_, pp = x[:d], x[d:]
            return np.concatenate([lam * (pp - p_) + Wv @ centroid(E, M @ p_)[0], beta * (p_ - pp)])

        x0 = np.concatenate([rng.normal(size=d) * 5, rng.normal(size=d) * 5])
        _, v = rk4(ema, x0, 0.02, ode_steps, lambda x: phi(x[:d]) + lam / beta * phi(x[d:]))
        ema_runs += 1
        ema_increase += bool(np.any(np.diff(v) > 1e-9))

        # 2. converse
        Kc = rng.normal(size=(d, d))
        ev, U = np.linalg.eigh((Kc + Kc.T) / 2)
        if ev.max() > 0:
            u = U[:, -1]
            eps = 1e-3
            Ec = np.vstack([3 * u, -3 * u] + [eps * sg * np.eye(d)[j] for j in range(d) for sg in (1, -1)])
            H = hessian(Ec, equilibrium(Ec))
            converse_tested += 1
            converse_missed += bool(np.linalg.eigvals(Kc @ H).real.max() <= 0)

    out = {
        "n_configs": n_configs,
        "ode_runs": ode_runs,
        "ode_phi_increases": ode_increase,
        "recursion_phi_increases": rec_increase,
        "max_relative_distance_at_end_of_ode": max_rel_dist,
        "converse_tested": converse_tested,
        "converse_without_unstable_eigenvalue": converse_missed,
        "ema_linearizations_unstable": ema_lin_unstable,
        "ema_runs": ema_runs,
        "ema_V_increases": ema_increase,
    }
    if write:
        ARTIFACT.write_text(json.dumps(out, indent=1) + "\n")
    return out


if __name__ == "__main__":
    print(json.dumps(main(), indent=1))
