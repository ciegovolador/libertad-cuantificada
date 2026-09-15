"""CA<->attention bisimulation bridge: a worked numeric instance of Apendice L.

Verifies Proposicion 16/17/18 (paper.md, Apendice L.3) against a real,
enumerable elementary cellular automaton, the way lewin_former.py + run_sweep.py
verify the continuous softmax instance for Apendice J. No training, no torch:
this is a finite, fully enumerable combinatorial object (8 neighborhoods,
m=8), so every number here is either exact or a Monte Carlo estimate with a
reported standard error -- never a recalled or assumed value.

Setup (paper.md Proposicion 1 / Apendice L.3 construction):
    - Radius-1 binary 1D CA: each cell's next state depends on
      (left, center, right) in {0,1}^3 -- 8 possible neighborhoods.
    - Keys C_i in R^3: each neighborhood's bit-triple mapped to {-1,+1}^3
      and normalized to a unit vector (a vertex of the normalized cube).
      This is "any family of distinct unit vectors" from Proposicion 16(i),
      so g>0 is guaranteed, not assumed.
    - Values V_i in {-1,+1}: the elementary-CA rule's output bit for
      neighborhood i, embedded as +1/-1 (so V_max=1, delta_A=2).
    - Query N = C_{i*} for the true (accessed) neighborhood i*: exactly the
      Proposicion 1 / Proposicion 16 construction (N=C_{i*}, not an
      independent query), so alpha_i = <C_{i*}, C_i>.

Hand-derived checkpoint (reproduced by this script, not just asserted):
  the 8 keys are the vertices of a normalized {-1,+1}^3 cube. Two keys at
  Hamming distance k in the bit-triple have <C_i,C_j> = (3-2k)/3. The
  self-dominance gap g = min_i(1 - max_{j!=i}<C_i,C_j>) = 1 - 1/3 = 2/3,
  achieved uniformly (every neighborhood has exactly 3 bit-flip neighbors
  at distance 1, the closest non-self key). g is IDENTICAL for all 8
  neighborhoods because the hypercube is vertex-transitive.

Usage:
    python analysis/ca_bridge_sweep.py [--rule 110] [--trials 4000]
"""

from __future__ import annotations

import argparse
import itertools
import json
import math
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "ca_bridge_sweep.json"

M = 8  # number of neighborhoods, radius-1 binary


def neighborhoods() -> list[tuple[int, int, int]]:
    return list(itertools.product((0, 1), repeat=3))


def pattern_index(left: int, center: int, right: int) -> int:
    # Wolfram convention: MSB = left, LSB = right.
    return left * 4 + center * 2 + right


def rule_table(rule: int) -> list[int]:
    """rule in [0,255] -> output bit for pattern_index 0..7 (Wolfram numbering)."""
    return [(rule >> i) & 1 for i in range(8)]


def keys() -> list[list[float]]:
    ks = []
    for left, center, right in neighborhoods():
        v = [2 * left - 1, 2 * center - 1, 2 * right - 1]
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


def softmax_weights(alpha: list[float], T: float) -> list[float]:
    mx = max(alpha)
    exps = [math.exp((a - mx) / T) for a in alpha]
    Z = sum(exps)
    return [e / Z for e in exps]


def b_of_T(alpha: list[float], values: list[float], T: float) -> tuple[float, list[float]]:
    w = softmax_weights(alpha, T)
    b = sum(wi * vi for wi, vi in zip(w, values))
    return b, w


def prop16_bound(T: float, g: float, v_max: float, m: int) -> float:
    return 2 * v_max * (m - 1) * math.exp(-g / T)


def t_star(g: float, v_max: float, m: int, delta_a: float) -> float:
    return g / math.log(4 * v_max * (m - 1) / delta_a)


def kantorovich_exact(w: list[float], values: list[float], istar: int) -> float:
    return sum(wi * (0.0 if values[i] == values[istar] else 1.0) for i, wi in enumerate(w))


def kantorovich_bound(T: float, g: float, m: int, rho_max: float = 1.0) -> float:
    return rho_max * (m - 1) * math.exp(-g / T)


def run_scalar_checks(rule: int) -> dict:
    ks = keys()
    g, gaps = gram_gap(ks)
    table = rule_table(rule)
    values = [1.0 if b else -1.0 for b in table]
    v_max = 1.0
    delta_a = 2.0
    tstar = t_star(g, v_max, M, delta_a)

    T_sweep = [round(x, 5) for x in [2.0, 1.0, 0.5, 0.3, tstar, 0.2, 0.1, 0.05, 0.02]]
    per_T = []
    for T in T_sweep:
        max_dev = 0.0
        max_kant = 0.0
        rounding_exact = True
        for istar in range(M):
            alpha = [dot(ks[istar], cj) for cj in ks]
            b, w = b_of_T(alpha, values, T)
            dev = abs(b - values[istar])
            max_dev = max(max_dev, dev)
            kant = kantorovich_exact(w, values, istar)
            max_kant = max(max_kant, kant)
            if T < tstar:
                rounded = 1.0 if b >= 0 else -1.0
                if rounded != values[istar]:
                    rounding_exact = False
        bound16 = prop16_bound(T, g, v_max, M)
        bound17 = kantorovich_bound(T, g, M)
        per_T.append({
            "T": T,
            "max_dev_over_neighborhoods": max_dev,
            "prop16_bound": bound16,
            "bound_holds": max_dev <= bound16 + 1e-12,
            "max_kantorovich": max_kant,
            "prop17_bound": bound17,
            "kant_bound_holds": max_kant <= bound17 + 1e-12,
            "below_tstar": T < tstar,
            "rounding_recovers_F_CA_exactly": rounding_exact if T < tstar else None,
        })

    return {
        "rule": rule,
        "rule_table_msb_to_lsb": table,
        "g": g,
        "g_per_neighborhood": gaps,
        "g_uniform": all(abs(x - g) < 1e-12 for x in gaps),
        "v_max": v_max,
        "delta_A": delta_a,
        "m": M,
        "t_star": tstar,
        "sweep": per_T,
    }


def simulate_hard(board: list[int], table: list[int]) -> list[int]:
    N = len(board)
    out = [0] * N
    for i in range(N):
        left, center, right = board[(i - 1) % N], board[i], board[(i + 1) % N]
        out[i] = table[pattern_index(left, center, right)]
    return out


def simulate_soft_step(board: list[int], ks: list[list[float]], values: list[float], T: float,
                        rng: random.Random) -> list[int]:
    N = len(board)
    out = [0] * N
    for i in range(N):
        left, center, right = board[(i - 1) % N], board[i], board[(i + 1) % N]
        istar = pattern_index(left, center, right)
        alpha = [dot(ks[istar], cj) for cj in ks]
        w = softmax_weights(alpha, T)
        r = rng.random()
        acc = 0.0
        chosen = len(w) - 1
        for idx, wi in enumerate(w):
            acc += wi
            if r <= acc:
                chosen = idx
                break
        out[i] = 1 if values[chosen] > 0 else 0
    return out


def run_trajectory_check(rule: int, T: float, N: int, k_max: int, c_disc: float,
                          trials: int, seed: int) -> dict:
    ks = keys()
    table = rule_table(rule)
    values = [1.0 if b else -1.0 for b in table]
    g, _ = gram_gap(ks)
    eps = (M - 1) * math.exp(-g / T)
    bound = (c_disc / (1 - c_disc) ** 2) * N * N * eps

    rng = random.Random(seed)
    disc_sum = 0.0
    disc_sq_sum = 0.0
    for _ in range(trials):
        c0 = [rng.randint(0, 1) for _ in range(N)]
        hard = list(c0)
        soft = list(c0)
        acc = 0.0
        weight = 1.0
        for k in range(k_max + 1):
            dist = sum(1 for a, b in zip(hard, soft) if a != b)
            acc += weight * dist
            weight *= c_disc
            hard = simulate_hard(hard, table)
            soft = simulate_soft_step(soft, ks, values, T, rng)
        disc_sum += acc
        disc_sq_sum += acc * acc

    mean = disc_sum / trials
    var = disc_sq_sum / trials - mean * mean
    se = math.sqrt(max(var, 0.0) / trials)

    return {
        "rule": rule, "T": T, "N": N, "k_max": k_max, "c_disc": c_disc, "trials": trials,
        "g": g, "epsilon_T": eps,
        "D_T_bound": bound,
        "D_T_estimate": mean,
        "D_T_stderr": se,
        "bound_holds_within_noise": mean - 3 * se <= bound,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--rule", type=int, default=110)
    ap.add_argument("--rule2", type=int, default=30)
    ap.add_argument("--trials", type=int, default=4000)
    ap.add_argument("--N", type=int, default=12)
    ap.add_argument("--k-max", type=int, default=40)
    ap.add_argument("--c-disc", type=float, default=0.9)
    ap.add_argument("--seed", type=int, default=7)
    args = ap.parse_args()

    scalar_110 = run_scalar_checks(args.rule)
    scalar_30 = run_scalar_checks(args.rule2)

    g, _ = gram_gap(keys())
    tstar = t_star(g, 1.0, M, 2.0)
    traj_below = run_trajectory_check(args.rule, T=tstar * 0.7, N=args.N, k_max=args.k_max,
                                       c_disc=args.c_disc, trials=args.trials, seed=args.seed)
    traj_above = run_trajectory_check(args.rule, T=1.2, N=args.N, k_max=args.k_max,
                                       c_disc=args.c_disc, trials=args.trials, seed=args.seed + 1)

    result = {
        "scalar_checks": {str(args.rule): scalar_110, str(args.rule2): scalar_30},
        "trajectory_checks": {
            "below_t_star_(0.7*t_star)": traj_below,
            "above_t_star_(T=1.2)": traj_above,
        },
    }

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(f"wrote {OUT}")

    print(f"\ng = {g:.6f} (hand-derived: 2/3 = {2/3:.6f})")
    print(f"T* = {tstar:.6f}")
    for rule_num, sc in ((args.rule, scalar_110), (args.rule2, scalar_30)):
        print(f"\nrule {rule_num}: g_uniform={sc['g_uniform']}")
        for row in sc["sweep"]:
            print(f"  T={row['T']:<8} max_dev={row['max_dev_over_neighborhoods']:.5f} "
                  f"bound16={row['prop16_bound']:.5f} holds={row['bound_holds']} "
                  f"kant={row['max_kantorovich']:.5f} bound17={row['prop17_bound']:.5f} "
                  f"holds={row['kant_bound_holds']} "
                  f"rounding_exact={row['rounding_recovers_F_CA_exactly']}")

    for label, tc in result["trajectory_checks"].items():
        print(f"\n{label}: D_T est={tc['D_T_estimate']:.4f} +/- {tc['D_T_stderr']:.4f} "
              f"bound={tc['D_T_bound']:.4f} holds={tc['bound_holds_within_noise']}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
