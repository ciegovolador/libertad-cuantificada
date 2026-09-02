"""Half a proof, not just a conjecture: failure <=> coordinate-separable.

Follow-on to balanced_rule_level_distribution.py, which found (but could not explain)
an exact survival split among the 56 balanced-non-linear elementary rules by average
Fourier level (1.5 survives, 2.0 fails). This script establishes and verifies the
actual mechanism for one direction:

    A rule fails (mis-rounds eventually) IF it factors as phi(x) = s_i(x_i)*g(rest),
    a single coordinate's sign times a function of the other two variables, with g
    NECESSARILY unbalanced (ghat(empty) != 0). This reduces, via an exact identity,
    to Proposicion 21(iii)'s own already-proven necessary-condition mechanism applied
    to the embedded 2-variable subfunction g, using the SAME noise parameter
    rho(T)=tanh(1/(nT)) (n=3, not a re-normalized 2-variable rho).

Verified computationally, no exceptions:
  - All 24 level-(1,2,2,3) ("always fails") rules ARE coordinate-separable this way.
  - All 32 survivors (level (1,1,2,2) or (1,1,1,3)) are NOT separable for any coordinate.
  - The reduction identity b(T)/phi(istar) = rho(T) * g_rho(rest)/g(rest) matches the
    direct softmax computation to 1e-9.

What remains open (NOT established here): whether coordinate-irreducibility is
SUFFICIENT for survival, only that the known failure mechanism doesn't apply to the
irreducible cases. See
sources/coordinate-separable-rules-necessary-failure-2026-09-02.md.

Usage:
    python analysis/coordinate_separable_rules.py
"""

from __future__ import annotations

import itertools
import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "coordinate_separable_rules.json"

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
    return len([U for U in w if abs(w[U]) > 1e-9]) == 1


def level_distribution(rule: int) -> tuple[int, ...]:
    values = [1.0 if b else -1.0 for b in rule_table(rule)]
    w = walsh(values, N)
    return tuple(sorted(popcount(U) for U in w if abs(w[U]) > 1e-9))


def coordinate_separation(rule: int) -> tuple[int, dict[int, float], float] | None:
    """If phi factors as s_coord(x)*g(rest) for some coordinate bit, return
    (coord_bit, g_values_by_rest_index, g_bias). Else None."""
    values = [1.0 if b else -1.0 for b in rule_table(rule)]
    for coord_bit in (2, 1, 0):
        def sc(idx: int, cb: int = coord_bit) -> float:
            return 2.0 * ((idx >> cb) & 1) - 1.0

        g_vals: dict[int, float] = {}
        consistent = True
        for idx in range(M):
            rest = idx & ~(1 << coord_bit) & 0b111
            gval = values[idx] / sc(idx)
            if rest in g_vals and abs(g_vals[rest] - gval) > 1e-9:
                consistent = False
                break
            g_vals[rest] = gval
        if consistent:
            distinct = sorted(set(g_vals.keys()))
            bias = sum(g_vals[r] for r in distinct) / len(distinct)
            return coord_bit, g_vals, bias
    return None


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


def verify_reduction_identity(rule: int, istar: int, temperatures: list[float]) -> list[dict]:
    sep = coordinate_separation(rule)
    assert sep is not None, f"rule {rule} is not coordinate-separable"
    coord_bit, g_vals, bias = sep
    values = [1.0 if b else -1.0 for b in rule_table(rule)]

    rows = []
    for T in temperatures:
        alpha = [dot(KS[istar], cj) for cj in KS]
        w = softmax_weights(alpha, T)
        b_direct = sum(wi * vi for wi, vi in zip(w, values))
        ratio_direct = b_direct / values[istar]

        theta = 1.0 / (N * T)
        rho = math.tanh(theta)
        rest_star = istar & ~(1 << coord_bit) & 0b111

        def chi_S_2var(idx23: int, Smask: int) -> float:
            bits = [(idx23 >> b) & 1 for b in range(2)]
            p = 0
            for b in range(2):
                if (Smask >> b) & 1:
                    p ^= bits[b]
            return 1.0 if p == 0 else -1.0

        distinct = sorted(set(g_vals.keys()))
        remap = {r: i for i, r in enumerate(distinct)}
        g_hat = {}
        for Smask in range(4):
            g_hat[Smask] = sum(g_vals[r] * chi_S_2var(remap[r], Smask) for r in distinct) / 4
        g_rho = sum(g_hat[S] * (rho ** popcount(S)) * chi_S_2var(remap[rest_star], S)
                    for S in range(4))
        ratio_predicted = rho * g_rho / g_vals[rest_star]
        rows.append({"T": T, "ratio_direct": ratio_direct, "ratio_predicted": ratio_predicted,
                     "matches": abs(ratio_direct - ratio_predicted) < 1e-9})
    return rows


def main() -> int:
    balanced = [r for r in range(256) if popcount(r) == 4]
    nonlinear = [r for r in balanced if not is_linear(r)]
    failures = [r for r in nonlinear if level_distribution(r) == (1, 2, 2, 3)]
    survivors = [r for r in nonlinear if level_distribution(r) != (1, 2, 2, 3)]

    fail_check = []
    for r in failures:
        sep = coordinate_separation(r)
        fail_check.append({"rule": r, "separable": sep is not None,
                            "bias": sep[2] if sep else None,
                            "unbalanced": abs(sep[2]) > 1e-9 if sep else False})
    all_failures_separable_unbalanced = all(
        row["separable"] and row["unbalanced"] for row in fail_check)

    surv_check = []
    for r in survivors:
        sep = coordinate_separation(r)
        surv_check.append({"rule": r, "separable": sep is not None})
    no_survivors_separable = all(not row["separable"] for row in surv_check)

    identity_check = verify_reduction_identity(30, istar=4, temperatures=[1.0, 0.5, 0.3])

    result = {
        "nonlinear_count": len(nonlinear),
        "failures_count": len(failures),
        "survivors_count": len(survivors),
        "all_failures_separable_and_unbalanced": all_failures_separable_unbalanced,
        "no_survivors_separable": no_survivors_separable,
        "reduction_identity_check_rule30": identity_check,
        "failures_detail": fail_check,
    }

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(f"wrote {OUT}")

    print(f"\nnon-linear balanced rules: {len(nonlinear)} "
          f"(failures: {len(failures)}, survivors: {len(survivors)})")
    print(f"ALL failures are (coordinate)x(unbalanced g): {all_failures_separable_unbalanced}")
    print(f"NO survivors are coordinate-separable: {no_survivors_separable}")
    print("\nreduction identity check (Rule 30, istar=4):")
    for row in identity_check:
        print(f"  T={row['T']}: direct={row['ratio_direct']:.6f} "
              f"predicted={row['ratio_predicted']:.6f} matches={row['matches']}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
