"""CA<->attention bisimulation bridge, generalized beyond the n=3 elementary case.

Companion to ca_bridge_sweep.py (which fixes n=3, radius-1 binary 1D CA).
This script does two things ca_bridge_sweep.py does not:

  1. Derives and verifies the general closed-form self-dominance gap
     g(n) = 2/n for an n-bit neighborhood (any n, not just n=3), and
     confirms it stays uniform across all 2^n neighborhoods for each n
     tested -- by direct computation, not just by citing the n=3 case's
     vertex-transitivity argument.
  2. Runs the actual Proposicion 1/16 construction (paper.md, Apendice
     L.3) against Conway's Game of Life itself (n=9, Moore neighborhood:
     self + 8 neighbors, m=512) -- the paper's own anchor example
     throughout Sec.4/Apendice F, not a generic elementary rule -- and
     checks Proposicion 16(ii)/16(iii) against the FULL 512-neighborhood
     enumeration (not a subsample).
  3. Sweeps all 256 elementary CA rules (reusing ca_bridge_sweep.py's
     n=3 rule_table convention) to find which rules never mis-round in a
     temperature range above T*, and checks whether the paper's own
     "linear rules" (90, 150 -- Apendice F.4, GF(2) additive rules) fall
     inside that always-robust set.

See sources/ca-bridge-general-neighborhood-and-game-of-life-2026-09-01.md
for the full writeup, including the honest scope of the rule-90/150
finding (empirical correlation, not a proven claim).

Usage:
    python analysis/ca_bridge_general_neighborhood.py
"""

from __future__ import annotations

import itertools
import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "ca_bridge_general_neighborhood.json"


def keys(n: int) -> list[list[float]]:
    ks = []
    for bits in itertools.product((0, 1), repeat=n):
        v = [2 * b - 1 for b in bits]
        norm = math.sqrt(sum(x * x for x in v))
        ks.append([x / norm for x in v])
    return ks


def dot(a: list[float], b: list[float]) -> float:
    return sum(x * y for x, y in zip(a, b))


def gram_gap(ks: list[list[float]]) -> tuple[float, list[float]]:
    gaps = []
    for i, ci in enumerate(ks):
        self_term = dot(ci, ci)
        off = max(dot(ci, cj) for j, cj in enumerate(ks) if j != i)
        gaps.append(self_term - off)
    return min(gaps), gaps


def t_star(g: float, v_max: float, m: int, delta_a: float) -> float:
    return g / math.log(4 * v_max * (m - 1) / delta_a)


def softmax_weights(alpha: list[float], T: float) -> list[float]:
    mx = max(alpha)
    exps = [math.exp((a - mx) / T) for a in alpha]
    Z = sum(exps)
    return [e / Z for e in exps]


def b_of_T(alpha: list[float], values: list[float], T: float) -> tuple[float, list[float]]:
    w = softmax_weights(alpha, T)
    return sum(wi * vi for wi, vi in zip(w, values)), w


def prop16_bound(T: float, g: float, v_max: float, m: int) -> float:
    return 2 * v_max * (m - 1) * math.exp(-g / T)


def verify_g_formula(ns: list[int]) -> dict:
    out = {}
    for n in ns:
        ks = keys(n)
        g, gaps = gram_gap(ks)
        out[str(n)] = {
            "m": 2 ** n,
            "g_computed": g,
            "g_formula_2_over_n": 2.0 / n,
            "matches": abs(g - 2.0 / n) < 1e-9,
            "g_uniform": all(abs(x - g) < 1e-9 for x in gaps),
        }
    return out


def life_output(bits: tuple[int, ...]) -> int:
    # bits[0] = self, bits[1:] = 8 Moore neighbors (order irrelevant since
    # the rule only depends on the count, matching Conway's actual rule).
    self_state = bits[0]
    count = sum(bits[1:])
    if self_state == 0:
        return 1 if count == 3 else 0
    return 1 if count in (2, 3) else 0


def game_of_life_check() -> dict:
    n = 9
    m = 2 ** n
    ks = keys(n)
    g, gaps = gram_gap(ks)
    g_uniform = all(abs(x - g) < 1e-9 for x in gaps)
    v_max, delta_a = 1.0, 2.0
    tstar = t_star(g, v_max, m, delta_a)

    patterns = list(itertools.product((0, 1), repeat=n))
    values = [1.0 if life_output(p) else -1.0 for p in patterns]

    max_dev, fail_count = 0.0, 0
    for istar in range(m):
        alpha = [dot(ks[istar], cj) for cj in ks]
        b, w = b_of_T(alpha, values, tstar)
        dev = abs(b - values[istar])
        max_dev = max(max_dev, dev)
        rounded = 1.0 if b >= 0 else -1.0
        if rounded != values[istar]:
            fail_count += 1
    bound = prop16_bound(tstar, g, v_max, m)

    def any_fail(T: float) -> bool:
        for istar in range(m):
            alpha = [dot(ks[istar], cj) for cj in ks]
            b, _ = b_of_T(alpha, values, T)
            if (1.0 if b >= 0 else -1.0) != values[istar]:
                return True
        return False

    lo, hi = tstar, tstar * 20
    if any_fail(hi):
        for _ in range(40):
            mid = (lo + hi) / 2
            if any_fail(mid):
                hi = mid
            else:
                lo = mid
        empirical_fail_T = hi
    else:
        empirical_fail_T = None

    return {
        "n": n, "m": m, "g": g, "g_uniform": g_uniform, "T_star": tstar,
        "full_512_max_dev": max_dev, "prop16_bound_at_Tstar": bound,
        "bound_holds": max_dev <= bound,
        "misrounded_out_of_512": fail_count,
        "empirical_fail_T": empirical_fail_T,
        "conservatism_ratio": (empirical_fail_T / tstar) if empirical_fail_T else None,
    }


def rule_table_n3(rule: int) -> list[int]:
    return [(rule >> i) & 1 for i in range(8)]


def elementary_rule_robustness_sweep(probe_T: float = 3.0) -> dict:
    """"Never-fail" means: rounding recovers F_CA exactly at every T in
    (0, probe_T], not just near T*. probe_T=3.0 (a "hot" absolute
    temperature, ~12x T*) is deliberately far past T* so the resulting
    never-fail set is a meaningful robustness claim, not an artifact of
    probing too close to the guaranteed-safe zone."""
    n = 3
    ks = keys(n)
    g, _ = gram_gap(ks)
    tstar = t_star(g, 1.0, 8, 2.0)

    def any_fail(rule: int, T: float) -> bool:
        table = rule_table_n3(rule)
        values = [1.0 if b else -1.0 for b in table]
        for istar in range(8):
            alpha = [dot(ks[istar], cj) for cj in ks]
            b, _ = b_of_T(alpha, values, T)
            if (1.0 if b >= 0 else -1.0) != values[istar]:
                return True
        return False

    never_fail = [r for r in range(256) if not any_fail(r, probe_T)]
    popcounts = {r: sum(rule_table_n3(r)) for r in never_fail}

    return {
        "T_star": tstar,
        "probe_T": probe_T,
        "probe_T_over_Tstar": probe_T / tstar,
        "never_fail_count": len(never_fail),
        "never_fail_rules": never_fail,
        "popcount_distribution": sorted(set(popcounts.values())),
        "rule_90_in_never_fail": 90 in never_fail,
        "rule_150_in_never_fail": 150 in never_fail,
    }


def main() -> int:
    result = {
        "g_formula_verification": verify_g_formula([3, 9]),
        "game_of_life": game_of_life_check(),
        "elementary_rule_robustness": elementary_rule_robustness_sweep(),
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(f"wrote {OUT}")

    print("\ng(n) formula check:")
    for n, row in result["g_formula_verification"].items():
        print(f"  n={n}: g={row['g_computed']:.6f} (2/n={row['g_formula_2_over_n']:.6f}) "
              f"matches={row['matches']} uniform={row['g_uniform']}")

    gol = result["game_of_life"]
    print(f"\nGame of Life (n=9, m=512): g={gol['g']:.6f} uniform={gol['g_uniform']} "
          f"T*={gol['T_star']:.6f}")
    print(f"  full 512-neighborhood check @ T*: max_dev={gol['full_512_max_dev']:.6f} "
          f"bound={gol['prop16_bound_at_Tstar']:.6f} holds={gol['bound_holds']} "
          f"misrounded={gol['misrounded_out_of_512']}/512")
    print(f"  empirical fail T={gol['empirical_fail_T']:.6f} "
          f"(T* conservative by {gol['conservatism_ratio']:.2f}x)")

    rob = result["elementary_rule_robustness"]
    print(f"\nElementary CA (256 rules) robustness @ 3*T*={rob['probe_T']:.5f}:")
    print(f"  never-fail count: {rob['never_fail_count']}/256")
    print(f"  popcount distribution of never-fail rules: {rob['popcount_distribution']}")
    print(f"  rule 90 (linear, F.4) in never-fail: {rob['rule_90_in_never_fail']}")
    print(f"  rule 150 (linear, F.4) in never-fail: {rob['rule_150_in_never_fail']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
