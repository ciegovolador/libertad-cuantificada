"""Balanced-non-linear elementary rules: an exact (unproven) survival invariant.

Follow-on to ca_bridge_noise_operator.py: Proposicion 21 (paper.md, Apendice L.4)
proves linear rules never mis-round for any T>0, and non-balanced rules necessarily
mis-round eventually -- but leaves 32 of the 48 empirically never-fail elementary
rules (ca_bridge_general_neighborhood.py) unexplained: balanced-but-not-linear.

This script finds and verifies (does NOT prove) an exact numeric invariant that
separates the 56 balanced-non-linear rules of an elementary 8-neighborhood CA into
survivors and failures with zero exceptions, across five orders of magnitude of T:

    All 56 balanced-non-linear rules have exactly 4 nonzero Walsh-Fourier
    coefficients, all of magnitude 0.5 (Parseval: 4*0.5^2=1). What separates
    survival from failure is which levels |U| those 4 coefficients occupy:
        level-distribution (1,1,2,2) or (1,1,1,3): average level 6/4=1.5 -> ALWAYS survives
        level-distribution (1,2,2,3):               average level 8/4=2.0 -> ALWAYS fails

See sources/balanced-nonaffine-robustness-level-distribution-2026-09-02.md for the
full writeup, including a documented, honest, unsuccessful attempt at finding the
mechanism (Dickson quadratic-form classification only applies to the degree-2 group;
extending the noise-operator factorization to a 4-term sum didn't reduce to a clean
inequality in reasonable effort). This is reported as a verified empirical pattern,
not a theorem.

Usage:
    python analysis/balanced_rule_level_distribution.py
"""

from __future__ import annotations

import itertools
import json
import math
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "balanced_rule_level_distribution.json"

N = 3
M = 2 ** N


def rule_table(rule: int) -> list[int]:
    return [(rule >> i) & 1 for i in range(M)]


def popcount(x: int) -> int:
    return bin(x).count("1")


def chi_U(idx: int, U_mask: int, n: int) -> float:
    bits = [(idx >> b) & 1 for b in range(n)]
    p = 0
    for b in range(n):
        if (U_mask >> b) & 1:
            p ^= bits[b]
    return 1.0 if p == 0 else -1.0


def walsh(values: list[float], n: int) -> dict[int, float]:
    size = 2 ** n
    return {U: sum(values[x] * chi_U(x, U, n) for x in range(size)) / size
            for U in range(size)}


def is_linear(rule: int) -> bool:
    values = [1.0 if b else -1.0 for b in rule_table(rule)]
    w = walsh(values, N)
    nonzero = [U for U in w if abs(w[U]) > 1e-9]
    return len(nonzero) == 1


def level_distribution(rule: int) -> tuple[int, ...]:
    values = [1.0 if b else -1.0 for b in rule_table(rule)]
    w = walsh(values, N)
    return tuple(sorted(popcount(U) for U in w if abs(w[U]) > 1e-9))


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


def any_mis_rounds(rule: int, T: float) -> bool:
    table = rule_table(rule)
    values = [1.0 if b else -1.0 for b in table]
    for istar in range(M):
        alpha = [dot(KS[istar], cj) for cj in KS]
        w = softmax_weights(alpha, T)
        b = sum(wi * vi for wi, vi in zip(w, values))
        rounded = 1.0 if b >= 0 else -1.0
        if rounded != values[istar]:
            return True
    return False


# Exact certificate (2026-11-19): with keys on the cube, b(T) at x* is
# sum_U phi_hat(U) rho^|U| chi_U(x*), rho = tanh(1/(nT)), and rho sweeps (0, 1) as T sweeps
# (0, inf).  A rule never mis-rounds for ANY T > 0 iff phi(x*) * b is > 0 on (0, 1) at every x*
# (or vanishes only where phi(x*) = +1, which rounds right; not needed here).  Counted with
# Sturm sequences over the rationals, so the five sampled temperatures above become all T.
def _trim(p: list[Fraction]) -> list[Fraction]:
    while len(p) > 1 and p[-1] == 0:
        p = p[:-1]
    return p


def _rem(a: list[Fraction], b: list[Fraction]) -> list[Fraction]:
    a = a[:]
    while len(a) >= len(b) and any(a):
        q = a[-1] / b[-1]
        shift = len(a) - len(b)
        for i, c in enumerate(b):
            a[i + shift] -= q * c
        a = _trim(a)
        if len(a) < len(b):
            break
    return _trim(a)


def _ev(p: list[Fraction], x: Fraction) -> Fraction:
    return sum((c * x**i for i, c in enumerate(p)), Fraction(0))


def _sign_changes(seq: list[Fraction]) -> int:
    signs = [v > 0 for v in seq if v != 0]
    return sum(a != b for a, b in zip(signs, signs[1:], strict=False))


def _roots_in(p: list[Fraction], lo: Fraction, hi: Fraction) -> int:
    """Distinct real roots of p in the half-open interval (lo, hi]."""
    p = _trim(p)
    if len(p) == 1:
        return 0
    dp = _trim([i * c for i, c in enumerate(p)][1:])
    seq = [p, dp]
    while len(seq[-1]) > 1 or seq[-1][0] != 0:
        r = _rem(seq[-2], seq[-1])
        if len(r) == 1 and r[0] == 0:
            break
        seq.append([-c for c in r])
    return _sign_changes([_ev(q, lo) for q in seq]) - _sign_changes([_ev(q, hi) for q in seq])


def exact_never_mis_rounds(rule: int) -> bool:
    values = [1 if b else -1 for b in rule_table(rule)]
    w = {U: Fraction(sum(values[x] * int(chi_U(x, U, N)) for x in range(M)), M) for U in range(M)}
    for x in range(M):
        p = [Fraction(0)] * (N + 1)
        for U in range(M):
            p[popcount(U)] += values[x] * w[U] * int(chi_U(x, U, N))
        p = _trim(p)
        if _ev(p, Fraction(1, 2)) <= 0 or _roots_in(p, Fraction(0), Fraction(1)) - (_ev(p, Fraction(1)) == 0) > 0:
            return False
    return True


def main() -> int:
    balanced = [r for r in range(256) if popcount(r) == 4]
    linear = [r for r in balanced if is_linear(r)]
    nonlinear = [r for r in balanced if not is_linear(r)]

    by_dist: dict[tuple[int, ...], list[int]] = {}
    for r in nonlinear:
        by_dist.setdefault(level_distribution(r), []).append(r)

    temperatures = [3, 10, 100, 1000, 100000]
    sweep = {}
    for dist, rules in by_dist.items():
        avg_level = sum(dist) / len(dist)
        fails_by_T = {T: sum(1 for r in rules if any_mis_rounds(r, T)) for T in temperatures}
        sweep[str(dist)] = {
            "rules": rules,
            "count": len(rules),
            "avg_level": avg_level,
            "fails_by_T": fails_by_T,
            "always_survives": all(v == 0 for v in fails_by_T.values()),
            "always_fails": all(v == len(rules) for v in fails_by_T.values()),
            "exact_survivors_all_T": sum(exact_never_mis_rounds(r) for r in rules),
        }

    result = {
        "balanced_total": len(balanced),
        "linear_count": len(linear),
        "nonlinear_count": len(nonlinear),
        "temperatures": temperatures,
        "by_level_distribution": sweep,
        "exact_nonlinear_survivors_all_T": sum(exact_never_mis_rounds(r) for r in nonlinear),
        "exact_linear_survivors_all_T": sum(exact_never_mis_rounds(r) for r in linear),
    }

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(f"wrote {OUT}")

    print(f"\nbalanced rules: {len(balanced)} (linear: {len(linear)}, non-linear: {len(nonlinear)})")
    for dist_str, row in sweep.items():
        verdict = "ALWAYS SURVIVES" if row["always_survives"] else (
            "ALWAYS FAILS" if row["always_fails"] else "MIXED")
        print(f"  level_dist={dist_str} avg_level={row['avg_level']:.2f} "
              f"count={row['count']} -> {verdict} (fails_by_T={row['fails_by_T']})")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
