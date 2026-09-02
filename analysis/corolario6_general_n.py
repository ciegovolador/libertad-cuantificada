"""Corolario 6, generalized: the proof never used n=3, only n=3 was ever STATED.

manuscript/paper.md's Corolario 6 (Apendice L.4) is written for the elementary-CA
case, n=3 (three named coordinates x1,x2,x3). Its proof, though, uses only character
multiplicativity (chi_U = chi_{i} * chi_{U\\i}) and Proposicion 21(iii) -- both already
stated for general n. This script checks whether the theorem, as a mathematical fact
(not just as literally written), holds at Game-of-Life scale (n=9, Moore neighborhood)
too: build a genuinely coordinate-separable rule there (phi(x) = s_i(x_i)*g(rest) for
an explicitly unbalanced g on the remaining n-1 coordinates) and confirm it mis-rounds
at the specific neighborhood the mechanism predicts, across a wide T range.

This is a spot-check, not exhaustive enumeration (2^(2^8) possible g's on 8 remaining
variables makes full enumeration infeasible, unlike the n=3 case's 256 total rules) --
honestly scoped as such. See
sources/corolario6-general-n-2026-09-02.md.

Usage:
    python analysis/corolario6_general_n.py
"""

from __future__ import annotations

import itertools
import json
import math
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "corolario6_general_n.json"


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


def build_separable_rule(n: int, coord_bit: int, seed: int, bias_prob: float
                          ) -> tuple[list[float], dict[int, float]]:
    """phi(x) = s_coord(x) * g(rest), g an explicitly unbalanced random function
    of the other n-1 coordinates."""
    rng = random.Random(seed)
    g_table: dict[int, float] = {}
    for rest in range(2 ** (n - 1)):
        g_table[rest] = 1.0 if rng.random() < bias_prob else -1.0

    def rest_index(idx: int) -> int:
        below = idx & ((1 << coord_bit) - 1)
        above = (idx >> (coord_bit + 1)) << coord_bit
        return above | below

    values = []
    for idx in range(2 ** n):
        x_coord = (idx >> coord_bit) & 1
        s = 2.0 * x_coord - 1.0
        values.append(s * g_table[rest_index(idx)])
    return values, g_table


def run_check(n: int, coord_bit: int, seed: int, bias_prob: float,
              temperatures: list[float]) -> dict:
    values, g_table = build_separable_rule(n, coord_bit, seed, bias_prob)
    g_bias = sum(g_table.values()) / len(g_table)
    assert g_bias != 0.0, (
        f"seed={seed} produced an exactly-balanced g (bias=0) by chance -- "
        f"Corolario 6's hypothesis (g unbalanced) doesn't apply here; pick a different seed")

    minority_rest = next(r for r, v in g_table.items() if (v > 0) != (g_bias > 0))
    istar = (1 << coord_bit) | minority_rest if coord_bit == n - 1 else None
    # place coord bit correctly regardless of position
    istar = minority_rest
    below = istar & ((1 << coord_bit) - 1)
    above = (istar >> coord_bit) << (coord_bit + 1)
    istar = above | (1 << coord_bit) | below

    ks = keys(n)
    rows = []
    for T in temperatures:
        alpha = [dot(ks[istar], cj) for cj in ks]
        w = softmax_weights(alpha, T)
        b = sum(wi * vi for wi, vi in zip(w, values))
        rounded = 1.0 if b >= 0 else -1.0
        rows.append({"T": T, "b": b, "correct": rounded == values[istar]})

    return {
        "n": n, "coord_bit": coord_bit, "g_bias": g_bias, "istar": istar,
        "true_value": values[istar], "sweep": rows,
        "eventually_fails": any(not r["correct"] for r in rows),
    }


def main() -> int:
    result = {}
    result["n3_baseline"] = run_check(3, coord_bit=2, seed=5, bias_prob=0.7,
                                       temperatures=[1.0, 3.0, 10.0])
    result["n9_game_of_life_scale"] = run_check(
        9, coord_bit=8, seed=3, bias_prob=0.7, temperatures=[1.0, 3.0, 10.0, 100.0])
    result["n9_different_coordinate"] = run_check(
        9, coord_bit=4, seed=7, bias_prob=0.6, temperatures=[1.0, 3.0, 10.0, 100.0])
    result["n15_stress"] = run_check(
        15, coord_bit=10, seed=11, bias_prob=0.7, temperatures=[1.0, 10.0, 100.0])

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(f"wrote {OUT}")

    for label, row in result.items():
        print(f"\n{label}: n={row['n']} g_bias={row['g_bias']:.3f} "
              f"eventually_fails={row['eventually_fails']}")
        for r in row["sweep"]:
            print(f"  T={r['T']:<7} b={r['b']:.6f} correct={r['correct']}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
