"""The Proposicion 21 noise operator IS a Shannon binary symmetric channel (BSC).

The Bonami-Beckner noise operator T_rho, by its own textbook definition, is
(T_rho f)(x) := E_y[f(y)] where y is a rho-correlated copy of x: each coordinate of x
independently kept with probability (1+rho)/2 and flipped with probability (1-rho)/2.
That IS the definition of passing x through a Binary Symmetric Channel with crossover
probability p := (1-rho)/2, applied independently per coordinate (n independent channel
uses). Proposicion 21(i) (paper.md, Apendice L.4) already identifies the CA-bridge
kernel as T_rho with rho=tanh(1/(nT)) -- this script verifies, and makes operational,
that the identity is not just formal: b(T) really does equal the expected rule output
after the true neighborhood index is corrupted by an explicit BSC(p(T)), verified
against both an exact enumeration and independent Monte Carlo sampling.

p(T) = (1 - tanh(1/(nT))) / 2. Channel capacity (per coordinate, BSC): C(p) = 1 -
H2(p) bits, H2 the binary entropy function; total capacity over n independent uses is
n*C(p). As T->0, p->0, capacity->n (the channel is essentially perfect, matching
Proposicion 1's exact hard-CA limit). As T->infinity, p->0.5, capacity->0 (the channel
carries no information, matching Proposicion 21(iii)'s bias-only collapse).

See sources/noise-operator-bsc-channel-2026-09-02.md for the full writeup and honest
scope (the BSC identity is exact; T*'s specific capacity value is just a computed
number under this channel, not claimed to be a canonical threshold like 50% capacity).

Usage:
    python analysis/noise_operator_bsc_channel.py
"""

from __future__ import annotations

import itertools
import json
import math
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "noise_operator_bsc_channel.json"

N = 3
M = 2 ** N


def rule_table(rule: int) -> list[int]:
    return [(rule >> i) & 1 for i in range(M)]


def keys(n: int) -> list[list[float]]:
    ks = []
    for bits in itertools.product((0, 1), repeat=n):
        v = [2 * b - 1 for b in bits]
        norm = math.sqrt(sum(x * x for x in v))
        ks.append([x / norm for x in v])
    return ks


def dot(a: list[float], b: list[float]) -> float:
    return sum(x * y for x, y in zip(a, b))


def softmax_weights(alpha: list[float], T: float) -> list[float]:
    mx = max(alpha)
    exps = [math.exp((a - mx) / T) for a in alpha]
    Z = sum(exps)
    return [e / Z for e in exps]


KS = keys(N)


def b_direct(values: list[float], istar: int, T: float) -> float:
    alpha = [dot(KS[istar], cj) for cj in KS]
    w = softmax_weights(alpha, T)
    return sum(wi * vi for wi, vi in zip(w, values))


def p_of_T(T: float, n: int = N) -> float:
    theta = 1.0 / (n * T)
    rho = math.tanh(theta)
    return (1.0 - rho) / 2.0


def bsc_exact(values: list[float], istar: int, p: float, n: int = N) -> float:
    total = 0.0
    for y in range(2 ** n):
        d = bin(y ^ istar).count("1")
        prob = (p ** d) * ((1 - p) ** (n - d))
        total += prob * values[y]
    return total


def bsc_monte_carlo(values: list[float], istar: int, p: float, n: int,
                     trials: int, seed: int) -> float:
    rng = random.Random(seed)
    total = 0.0
    for _ in range(trials):
        y = istar
        for bit in range(n):
            if rng.random() < p:
                y ^= (1 << bit)
        total += values[y]
    return total / trials


def H2(p: float) -> float:
    if p <= 0 or p >= 1:
        return 0.0
    return -p * math.log2(p) - (1 - p) * math.log2(1 - p)


def main() -> int:
    rule = 110  # non-affine, already named in the paper (Apendice F.2, Cook 2004)
    table = rule_table(rule)
    values = [1.0 if b else -1.0 for b in table]
    istar = 5

    temperatures = [1.0, 0.5, 0.25]
    identity_check = []
    for T in temperatures:
        p = p_of_T(T)
        bd = b_direct(values, istar, T)
        be = bsc_exact(values, istar, p)
        bmc = bsc_monte_carlo(values, istar, p, N, trials=400000, seed=1)
        identity_check.append({
            "T": T, "p": p, "b_direct": bd, "bsc_exact": be, "bsc_monte_carlo": bmc,
            "matches_exact": abs(bd - be) < 1e-9,
        })

    capacity_curve = []
    for T in [1.0, 0.5, 0.25, 0.2526]:
        p = p_of_T(T)
        cap_per_bit = 1 - H2(p)
        capacity_curve.append({
            "T": T, "p": p, "capacity_per_coordinate_bits": cap_per_bit,
            "total_capacity_bits": N * cap_per_bit, "max_possible_bits": N,
        })

    result = {
        "rule": rule, "istar": istar, "n": N,
        "identity_check": identity_check,
        "capacity_curve": capacity_curve,
    }

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(f"wrote {OUT}")

    print("\nb(T) = E[phi(y)] under BSC(p(T)), y = istar corrupted per-coordinate:")
    for row in identity_check:
        print(f"  T={row['T']}: p={row['p']:.4f} direct={row['b_direct']:.6f} "
              f"bsc_exact={row['bsc_exact']:.6f} matches={row['matches_exact']}")

    print("\nchannel capacity vs T:")
    for row in capacity_curve:
        print(f"  T={row['T']}: p={row['p']:.4f} capacity={row['total_capacity_bits']:.4f} "
              f"/ {row['max_possible_bits']} bits")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
