"""Is the rounding-survival invariant just linear separability?  No -- and that
is what keeps Route B from collapsing into classical threshold logic.

Apéndice L.4 separates the balanced rules on n = 3 into two families by their
average Fourier level, which is total influence (Parseval): 32 rules at I = 1.5
survive rounding, 24 non-linear ones at I = 2.0 fail.  The obvious worry when
positioning that against the literature is that "survives" is secretly "is a
linear threshold function", in which case Chow (1961), Winder, and Servedio's
low-weight-approximation machinery would already own the question.

This census settles it by enumeration: it cross-tabulates total influence against
linear separability over all 70 balanced functions on 3 variables.  Separability
is decided exactly, by LP feasibility of  f(x)*(<w,x> - theta) >= 1  over the 8
points -- not by search over a weight grid.

Result (see the table it prints): the two properties do NOT line up.  Only 8 of
the 32 survivors are threshold functions; the other 24 are not.  So the invariant
is not linear separability wearing a different hat, and the threshold-logic
literature does not frame this question.

Usage:  python3 analysis/boolean_ltf_census.py
"""

from __future__ import annotations

import collections
import itertools

import numpy as np
from scipy.optimize import linprog

N_VARS = 3
_POINTS = [tuple(1 - 2 * ((m >> i) & 1) for i in range(N_VARS)) for m in range(1 << N_VARS)]
_SUBSETS = [s for k in range(N_VARS + 1) for s in itertools.combinations(range(N_VARS), k)]


def _chi(subset: tuple[int, ...], x: tuple[int, ...]) -> int:
    out = 1
    for i in subset:
        out *= x[i]
    return out


def total_influence(table: dict[tuple[int, ...], int]) -> float:
    """I[f] = sum_S |S| fhat(S)^2 -- the spectral-sample mean of |S|."""
    return sum(
        len(subset) * (sum(table[x] * _chi(subset, x) for x in _POINTS) / len(_POINTS)) ** 2
        for subset in _SUBSETS
    )


def is_threshold_function(table: dict[tuple[int, ...], int]) -> bool:
    """Exact separability: LP feasibility of f(x)*(<w,x> - theta) >= 1."""
    rows, rhs = [], []
    for x in _POINTS:
        s = table[x]
        rows.append([-s * x[0], -s * x[1], -s * x[2], s])
        rhs.append(-1.0)
    out = linprog(
        c=[0, 0, 0, 0],
        A_ub=np.array(rows),
        b_ub=np.array(rhs),
        bounds=[(None, None)] * 4,
        method="highs",
    )
    return out.status == 0


def main() -> None:
    census: collections.Counter = collections.Counter()
    for bits in itertools.product([1, -1], repeat=len(_POINTS)):
        if sum(bits) != 0:
            continue
        table = dict(zip(_POINTS, bits, strict=True))
        census[(round(total_influence(table), 4), is_threshold_function(table))] += 1

    print(f"balanced functions on n={N_VARS}: {sum(census.values())}")
    print("  I[f]  | threshold? | count")
    for key in sorted(census):
        print(f"  {key[0]:>4}  |  {str(key[1]):>5}     |  {census[key]}")
    survivors_ltf = census[(1.5, True)]
    survivors_not = census[(1.5, False)]
    print(
        f"\nof the {survivors_ltf + survivors_not} survivors (I=1.5), "
        f"{survivors_ltf} are threshold functions and {survivors_not} are not "
        "-- the invariant is not linear separability."
    )


if __name__ == "__main__":
    main()
