#!/usr/bin/env python3
r"""Cov_w(V,C) = ((1-rho^2)/n) * M  para V = M C sobre claves de cubo.

Consecuencia de la Observación 16 más una simetría del cubo: la covarianza ponderada de
las propias claves es un múltiplo escalar de la identidad,

    Cov_w(C,C) = ((1-rho^2)/n) I,      rho = tanh(1/(nT)),

**independiente del vecindario de consulta i***. Luego, para transporte lineal V = M C,

    Cov_w(V,C) = M Cov_w(C,C) = ((1-rho^2)/n) M.

De ahí, sobre esta familia de claves:
  * la parte antisimétrica (rotación) se anula  <=>  M es simétrica;
  * el criterio local de estabilidad de la Observación 9 vale  <=>  M es definida negativa.
La rama saciada del paper (V_i = c W_q^T C_i, c<0) es el rayo M = cI de ese cono.

Uso: python3 analysis/cov_transporte_claves_cubo.py
"""
import itertools

import numpy as np


def _cube(n):
    pts = np.array(list(itertools.product([-1, 1], repeat=n)), dtype=float)
    return pts, pts / np.sqrt(n)


def cov(V, C, T, i):
    w = np.exp((C @ C[i]) / T)
    w /= w.sum()
    return ((w[:, None, None] * (V - w @ V)[:, :, None])
            * (C - w @ C)[:, None, :]).sum(axis=0)


def sigma_is_scalar(n, T):
    """max |Cov_w(C,C) - sigma I| sobre todos los i*, y |sigma - (1-rho^2)/n|."""
    _, C = _cube(n)
    sigma = (1 - np.tanh(1 / (n * T)) ** 2) / n
    worst = max(np.abs(cov(C, C, T, i) - sigma * np.eye(n)).max() for i in range(len(C)))
    return worst, sigma


def cov_equals_sigma_M(n, T, M):
    """max |Cov_w(MC,C) - sigma M| sobre todos los i*."""
    _, C = _cube(n)
    sigma = (1 - np.tanh(1 / (n * T)) ** 2) / n
    V = C @ M.T
    return max(np.abs(cov(V, C, T, i) - sigma * M).max() for i in range(len(C)))


def stability_separation(n, T, seed):
    """Devuelve el máximo autovalor de la parte simétrica, por tipo de M."""
    rng = np.random.default_rng(seed)
    _, C = _cube(n)
    Q = rng.normal(size=(n, n))
    out = {}
    for name, M in (("sim. def. negativa", -(Q @ Q.T + 0.3 * np.eye(n))),
                    ("sim. def. positiva", +(Q @ Q.T + 0.3 * np.eye(n))),
                    ("no simétrica", Q)):
        V = C @ M.T
        out[name] = max(np.linalg.eigvalsh((cov(V, C, T, i) + cov(V, C, T, i).T) / 2).max()
                        for i in range(len(C)))
    return out


if __name__ == "__main__":
    print("Cov_w(C,C) = sigma I, sigma = (1-rho^2)/n  (error máximo sobre todos los i*):")
    for n, T in ((3, 0.6), (4, 0.6), (4, 1.5), (5, 0.9)):
        err, sig = sigma_is_scalar(n, T)
        print(f"  n={n} T={T:<4} sigma={sig:.8f}  err={err:.2e}")

    print("\nCov_w(MC,C) = sigma M, con M arbitraria:")
    rng = np.random.default_rng(0)
    for n, T in ((3, 0.7), (4, 0.9), (5, 1.3)):
        print(f"  n={n} T={T:<4} err={cov_equals_sigma_M(n, T, rng.normal(size=(n, n))):.2e}")

    print("\nseparación del criterio local (máx autovalor de la parte simétrica):")
    for n, T in ((3, 0.4), (4, 1.2)):
        for name, v in stability_separation(n, T, seed=n).items():
            print(f"  n={n} T={T:<4} {name:<20} {v:+.4f}  {'≺0' if v < 0 else 'no ≺0'}")
