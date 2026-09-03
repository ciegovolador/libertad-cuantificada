#!/usr/bin/env python3
r"""Sobre claves de cubo, el softmax es un PRODUCTO de monedas independientes.

Para C_j = s(j)/sqrt(n), s(j) in {-1,+1}^n, y consulta N cualquiera:

    w(N) = prod_l  P(s_l = +-1),   con  E[s_l] = tanh( N_l / (T sqrt n) ),  independientes.

De ahí, exactamente y para TODA consulta N (no sólo vértices):

    E_w[C]        = tanh( N/(T sqrt n) ) / sqrt(n)
    Cov_w(C,C)    = diag( (1 - tanh^2(N_l/(T sqrt n))) / n )        <- SIEMPRE diagonal
    b(N)          = (1/sqrt n) M tanh( N/(T sqrt n) )               <- para V = M C

La última es la forma cerrada de la conducta: la capa de atención sobre claves de cubo
ES, exactamente, una capa tanh. Generaliza a n dimensiones la fórmula de la Observación 7
(R=2, C=+-1), y con M diagonal el sistema se DESACOPLA en n copias independientes de ella.

Uso: python3 analysis/medida_producto_claves_cubo.py
"""
import itertools

import numpy as np


def cube(n):
    pts = np.array(list(itertools.product([-1, 1], repeat=n)), dtype=float)
    return pts, pts / np.sqrt(n)


def weights(C, N, T):
    w = np.exp((C @ N) / T)
    return w / w.sum()


def check_product_measure(n, T, seed, trials=5):
    """max error en media y covarianza contra la predicción de producto."""
    _, C = cube(n)
    rng = np.random.default_rng(seed)
    worst_mean = worst_cov = 0.0
    for _ in range(trials):
        N = rng.normal(size=n) * rng.choice([0.2, 1.0, 4.0])
        w = weights(C, N, T)
        t = np.tanh(N / (T * np.sqrt(n)))
        worst_mean = max(worst_mean, float(np.abs(w @ C - t / np.sqrt(n)).max()))
        cov = ((w[:, None, None] * (C - w @ C)[:, :, None])
               * (C - w @ C)[:, None, :]).sum(axis=0)
        worst_cov = max(worst_cov, float(np.abs(cov - np.diag((1 - t ** 2) / n)).max()))
    return worst_mean, worst_cov


def check_behaviour_closed_form(n, T, seed, trials=5):
    """b(N) = (1/sqrt n) M tanh(N/(T sqrt n)) para V = M C."""
    _, C = cube(n)
    rng = np.random.default_rng(seed)
    M = rng.normal(size=(n, n))
    V = C @ M.T
    worst = 0.0
    for _ in range(trials):
        N = rng.normal(size=n) * rng.choice([0.2, 1.0, 4.0])
        pred = (M @ np.tanh(N / (T * np.sqrt(n)))) / np.sqrt(n)
        worst = max(worst, float(np.abs(weights(C, N, T) @ V - pred).max()))
    return worst


def check_decoupling(n, T, seed):
    """Con M diagonal, el Jacobiano de b es diagonal: n sistemas 1-D independientes."""
    _, C = cube(n)
    rng = np.random.default_rng(seed)
    m = rng.normal(size=n)
    V = C @ np.diag(m).T
    p = rng.normal(size=n)
    h, J = 1e-6, np.zeros((n, n))
    for l in range(n):
        e = np.zeros(n)
        e[l] = h
        J[:, l] = (weights(C, p + e, T) @ V - weights(C, p - e, T) @ V) / (2 * h)
    return float(np.abs(J - np.diag(np.diag(J))).max())


if __name__ == "__main__":
    print("medida producto (media y covarianza), consultas ARBITRARIAS:")
    for n, T in ((3, 0.7), (4, 0.9), (5, 1.3)):
        me, cv = check_product_measure(n, T, seed=n)
        print(f"  n={n} T={T:<4} err media={me:.2e}  err cov={cv:.2e}")
    print("\nforma cerrada de la conducta b = (1/sqrt n) M tanh(N/(T sqrt n)):")
    for n, T in ((3, 0.7), (4, 0.9), (5, 1.3), (6, 0.5)):
        print(f"  n={n} T={T:<4} err={check_behaviour_closed_form(n, T, seed=n):.2e}")
    print("\ndesacople con M diagonal (fuera de la diagonal del Jacobiano):")
    for n, T in ((3, 0.8), (4, 0.8), (5, 1.1)):
        print(f"  n={n} T={T:<4} {check_decoupling(n, T, seed=n):.2e}")
