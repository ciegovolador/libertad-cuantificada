"""The CA<->attention bridge kernel IS the Bonami-Beckner noise operator.

Verifies sources/ca-bridge-noise-operator-fourier-analysis-2026-09-01.md's central
claim: for the cube-key construction of Proposicion 1/16 (paper.md, Apendice L.3),
    b(T) = (T_rho f)(i*),   rho = tanh(1/(n*T))
where T_rho is the standard Bonami-Beckner noise operator on Boolean functions
(O'Donnell, "Analysis of Boolean Functions", Cambridge University Press, 2014):
(T_rho f)^(S) = rho^|S| * f^(S) on the Fourier-Walsh side.

This explains, rather than just reports, an empirical finding from
ca_bridge_general_neighborhood.py: affine (GF(2)-linear/parity-type) rules --
Fourier mass concentrated on one level s -- satisfy b(T)/f(i*) = tanh(1/(nT))^s > 0
for EVERY T>0 (no threshold needed, strictly stronger than Proposicion 16(iii)'s
finite T* for this subclass); and non-balanced, non-constant rules necessarily
mis-round at sufficiently large (finite) T, since b(T) -> f^(empty) (the rule's
bias) as T->infinity, which has the wrong sign at the minority-value neighborhood
whenever the rule isn't balanced.

Usage:
    python analysis/ca_bridge_noise_operator.py
"""

from __future__ import annotations

import itertools
import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "ca_bridge_noise_operator.json"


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


def chi_S(idx: int, S_mask: int, n: int) -> float:
    bits = [(idx >> b) & 1 for b in range(n)]
    p = 0
    for b in range(n):
        if (S_mask >> b) & 1:
            p ^= bits[b]
    return 1.0 if p == 0 else -1.0


def popcount(x: int) -> int:
    return bin(x).count("1")


def walsh_hadamard_coeffs(values: list[float], n: int) -> dict[int, float]:
    N = 2 ** n
    return {S: sum(values[x] * chi_S(x, S, n) for x in range(N)) / N for S in range(N)}


def b_direct(ks, values, istar: int, T: float) -> float:
    alpha = [dot(ks[istar], cj) for cj in ks]
    w = softmax_weights(alpha, T)
    return sum(wi * vi for wi, vi in zip(w, values))


def b_noise_operator(coeffs: dict[int, float], istar: int, n: int, T: float) -> float:
    rho = math.tanh(1.0 / (n * T))
    return sum(c * (rho ** popcount(S)) * chi_S(istar, S, n) for S, c in coeffs.items())


def verify_identity_general(n: int, rule_values: list[float], istar: int,
                             temperatures: list[float]) -> list[dict]:
    ks = keys(n)
    coeffs = walsh_hadamard_coeffs(rule_values, n)
    rows = []
    for T in temperatures:
        bd = b_direct(ks, rule_values, istar, T)
        bn = b_noise_operator(coeffs, istar, n, T)
        rows.append({"T": T, "b_direct": bd, "b_noise_operator": bn,
                     "matches": abs(bd - bn) < 1e-9})
    return rows


def affine_ratio_stays_positive(n: int, s: int, temperatures: list[float]) -> list[dict]:
    rows = []
    for T in temperatures:
        theta = 1.0 / (n * T)
        ratio = math.tanh(theta) ** s
        rows.append({"T": T, "ratio": ratio, "positive": ratio > 0})
    return rows


def unbalanced_rule_eventually_fails(n: int, rule: int, temperatures: list[float]) -> dict:
    ks = keys(n)
    table = [(rule >> i) & 1 for i in range(2 ** n)]
    values = [1.0 if b else -1.0 for b in table]
    f_hat_empty = sum(values) / len(values)
    minority = [i for i in range(2 ** n)
                if values[i] != (1.0 if f_hat_empty > 0 else -1.0)]
    if not minority:
        return {"rule": rule, "balanced_or_constant": True}
    istar = minority[0]
    rows = []
    for T in temperatures:
        b = b_direct(ks, values, istar, T)
        rounded = 1.0 if b >= 0 else -1.0
        rows.append({"T": T, "b": b, "correct": rounded == values[istar]})
    eventually_fails = any(not r["correct"] for r in rows if r["T"] >= 1.0)
    return {
        "rule": rule, "f_hat_empty": f_hat_empty, "istar": istar,
        "true_value": values[istar], "sweep": rows,
        "eventually_fails": eventually_fails,
        "b_converges_to_f_hat_empty": abs(rows[-1]["b"] - f_hat_empty) < 0.01,
    }


def main() -> int:
    result = {}

    # 1. General identity, non-affine rule 110 (already in paper.md, Apendice F.2)
    n3 = 3
    ks3 = keys(n3)
    table110 = [(110 >> i) & 1 for i in range(8)]
    values110 = [1.0 if b else -1.0 for b in table110]
    result["rule_110_identity_check"] = verify_identity_general(
        n3, values110, istar=5, temperatures=[1.0, 0.5, 0.25, 0.1])

    # 2. Affine ratio positivity, wide T range, n=3
    result["affine_ratio_n3"] = {
        str(s): affine_ratio_stays_positive(3, s, [0.3, 1, 3, 10, 30, 100, 1000, 1e6])
        for s in [1, 2, 3]
    }

    # 3. Cross-scale check at n=9 (Game of Life scale)
    n9 = 9
    ks9 = keys(n9)

    def chi_values(S_mask, n):
        return [chi_S(idx, S_mask, n) for idx in range(2 ** n)]

    result["affine_identity_n9"] = {}
    for s in [1, 3, 5, 9]:
        S_mask = (1 << s) - 1
        vals = chi_values(S_mask, n9)
        rows = verify_identity_general(n9, vals, istar=37, temperatures=[0.05, 0.2, 1.0])
        result["affine_identity_n9"][str(s)] = rows

    # 4. Unbalanced rule necessarily fails
    result["unbalanced_rule_1"] = unbalanced_rule_eventually_fails(
        3, rule=1, temperatures=[0.25, 1, 3, 10, 30, 100, 1000])

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(f"wrote {OUT}")

    print("\nRule 110 (non-affine) identity check:")
    for row in result["rule_110_identity_check"]:
        print(f"  T={row['T']}: direct={row['b_direct']:.6f} "
              f"noise_op={row['b_noise_operator']:.6f} matches={row['matches']}")

    print("\nAffine ratio positivity (n=3), never crosses zero:")
    for s, rows in result["affine_ratio_n3"].items():
        all_pos = all(r["positive"] for r in rows)
        print(f"  s={s}: positive at every T in sweep = {all_pos}")

    print("\nCross-scale identity check (n=9, Game of Life scale):")
    for s, rows in result["affine_identity_n9"].items():
        all_match = all(r["matches"] for r in rows)
        print(f"  s={s}: identity matches at every T = {all_match}")

    ur = result["unbalanced_rule_1"]
    print(f"\nUnbalanced rule 1: f_hat(empty)={ur['f_hat_empty']}, "
          f"eventually_fails={ur['eventually_fails']}, "
          f"b converges to f_hat(empty)={ur['b_converges_to_f_hat_empty']}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
