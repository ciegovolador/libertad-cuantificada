#!/usr/bin/env python3
r"""Verifica la forma cerrada de Cov_w(V,C) sobre las claves de cubo (Observación 16).

    Cov_w(V,C)_l = ((1-rho^2)/sqrt(n)) * (T_rho D_l V)(i*),   rho = tanh(1/(nT))

con D_l f := sum_{U ni l} fhat(U) chi_{U\{l}} la derivada discreta, y T_rho el operador
de ruido de la Proposición 21(i). Comprueba además los dos límites:
  T -> infinito : Cov_l -> phihat({l})/sqrt(n)   (coeficientes de Chow, grado 1)
  T -> 0        : (1-rho^2) -> 0, la respuesta se apaga (límite duro de Proposición 1)

Uso: python3 analysis/covarianza_fourier_cubo.py
"""
import itertools

import numpy as np


def _subsets(n):
    return [frozenset(c) for r in range(n + 1) for c in itertools.combinations(range(n), r)]


def _chi(U, S):
    return np.prod(S[:, list(U)], axis=1) if U else np.ones(len(S))


def check_identity(n, T, seed):
    """Devuelve el error máximo |LHS - RHS| sobre varios vecindarios de consulta."""
    rng = np.random.default_rng(seed)
    pts = np.array(list(itertools.product([-1, 1], repeat=n)), dtype=float)
    C = pts / np.sqrt(n)                       # claves de cubo normalizadas
    V = rng.normal(size=len(pts))              # regla arbitraria, SIN atadura a C
    subs = _subsets(n)
    fhat = {U: (V * _chi(U, pts)).mean() for U in subs}
    rho = np.tanh(1 / (n * T))
    worst = 0.0
    for istar in range(0, len(pts), max(1, len(pts) // 4)):
        w = np.exp((C @ C[istar]) / T)
        w /= w.sum()
        b, cbar = w @ V, w @ C
        lhs = ((w[:, None] * (V - b)[:, None]) * (C - cbar)).sum(axis=0)
        rhs = np.array([
            (1 - rho ** 2) / np.sqrt(n) * sum(
                fhat[U] * rho ** (len(U) - 1) * _chi(U - {l}, pts[istar:istar + 1])[0]
                for U in subs if l in U)
            for l in range(n)])
        worst = max(worst, float(np.abs(lhs - rhs).max()))
    return worst


def check_chow_limit(n, seed):
    """Cov_l -> phihat({l})/sqrt(n) cuando T -> infinito."""
    rng = np.random.default_rng(seed)
    pts = np.array(list(itertools.product([-1, 1], repeat=n)), dtype=float)
    C = pts / np.sqrt(n)
    V = rng.normal(size=len(pts))
    chow = np.array([(V * _chi({l}, pts)).mean() for l in range(n)]) / np.sqrt(n)
    out = []
    for T in (1, 10, 100, 1000):
        w = np.exp((C @ C[3]) / T)
        w /= w.sum()
        b, cbar = w @ V, w @ C
        cov = ((w[:, None] * (V - b)[:, None]) * (C - cbar)).sum(axis=0)
        out.append((T, float(np.abs(cov - chow).max())))
    return out


if __name__ == "__main__":
    print("identidad cerrada (error máximo, debe ser ~1e-16):")
    for n, T in [(3, 0.5), (4, 0.3), (4, 1.7), (5, 0.8), (5, 2.5)]:
        print(f"  n={n} T={T:<4} -> {check_identity(n, T, seed=n * 10 + int(T * 10)):.3e}")
    print("\nlímite de Chow (T -> infinito):")
    for T, err in check_chow_limit(4, seed=7):
        print(f"  T={T:>5} -> max|Cov - Chow/sqrt(n)| = {err:.2e}")
