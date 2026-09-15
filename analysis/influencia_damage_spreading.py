#!/usr/bin/env python3
"""Comprueba que influencia total == tasa de damage spreading, en las 256 reglas de 3 bits.

    I[f] = sum_U |U| fhat(U)^2   ==   E_x[ #{l : f(x) != f(x + e_l)} ]

Es la identidad que conecta el dialecto de Fourier booleano de Apendice L.4 con el
dialecto dinamico (damage spreading, Derrida-Weisbuch 1986) que el paper ya usa para
Lambda en Apendice F.3. Ver sources/nivel-fourier-es-influencia-damage-spreading-2026-09-03.md
"""
import itertools

import numpy as np

N = 3
PTS = np.array(list(itertools.product([0, 1], repeat=N)))
SGN = 2 * PTS - 1.0
SUBS = [frozenset(c) for r in range(N + 1) for c in itertools.combinations(range(N), r)]


def _chi(U, S):
    return np.prod(S[:, list(U)], axis=1) if U else np.ones(len(S))


def influence(f):
    fh = {U: (f * _chi(U, SGN)).mean() for U in SUBS}
    return sum(len(U) * fh[U] ** 2 for U in SUBS)


def damage_rate(f):
    total = 0.0
    for j, x in enumerate(PTS):
        for l in range(N):
            y = x.copy()
            y[l] ^= 1
            total += f[j] != f[int("".join(map(str, y)), 2)]
    return total / len(PTS)


if __name__ == "__main__":
    worst = 0.0
    for rule in range(256):
        f = np.array([1.0 if (rule >> i) & 1 else -1.0 for i in range(8)])
        worst = max(worst, abs(influence(f) - damage_rate(f)))
    print(f"256 reglas: max|influencia - damage| = {worst:.2e}")
    print("\nreglas nombradas en el paper:")
    for r in (150, 90, 30, 110):
        f = np.array([1.0 if (r >> i) & 1 else -1.0 for i in range(8)])
        print(f"  regla {r:>3}: I = {influence(f):.2f}")
