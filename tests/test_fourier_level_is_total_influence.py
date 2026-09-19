"""The "average Fourier level" of Apéndice L.4 IS total influence, and the counts check out.

§5 item 11(b) used to prescribe *deciding* whether the numeric invariant separating the two
families of balanced rules -- "el nivel de Fourier promedio" -- is the rule's total influence.
It is, by definition: for a +-1-valued Boolean function the spectrum is a probability
distribution (Parseval, `sum_S fhat(subset)^2 = 1`), so the spectral-sample mean of |S| is exactly

    I[f] = sum_S |subset| fhat(subset)^2

which is O'Donnell's definition of total influence (= average sensitivity). This guard pins
the identification to an enumeration instead of to a reading, because the paper prints the
resulting counts (32 and 24) and a wrong identification would leave them silently unbacked.

Enumerated here, n = 3, all 70 balanced functions:

    I = 1.0 :  6   the dictators +-x_i
    I = 1.5 : 32   the paper's "32 reglas de nivel-promedio 1.5" (Maj3 is one of them)
    I = 2.0 : 30   of which 6 are the linear +-(x_i XOR x_j) ...
    I = 3.0 :  2   +- parity
                   ... leaving 24 NON-LINEAR, the paper's "24 reglas de nivel-promedio 2.0"

That 30 - 6 = 24 is why the paper's two counts use different qualifiers ("32 balanced
non-linear" vs "24"): both families are non-linear, and only the 2.0 one has linear members
to exclude. Verified non-vacuous below by perturbing the identification.
"""

from __future__ import annotations

import itertools

N_VARS = 3
_POINTS = [tuple(1 - 2 * ((m >> i) & 1) for i in range(N_VARS)) for m in range(1 << N_VARS)]
_SUBSETS = [
    subset for k in range(N_VARS + 1) for subset in itertools.combinations(range(N_VARS), k)
]


def _chi(subset: tuple[int, ...], x: tuple[int, ...]) -> int:
    out = 1
    for i in subset:
        out *= x[i]
    return out


def _total_influence(table: dict[tuple[int, ...], int]) -> float:
    """I[f] = sum_S |subset| fhat(subset)^2 -- the spectral-sample mean of |S|."""
    total = 0.0
    for subset in _SUBSETS:
        coeff = sum(table[x] * _chi(subset, x) for x in _POINTS) / len(_POINTS)
        total += len(subset) * coeff * coeff
    return total


def _is_linear(table: dict[tuple[int, ...], int]) -> bool:
    """A parity (possibly negated): exactly one non-zero Fourier coefficient."""
    nonzero = 0
    for subset in _SUBSETS:
        coeff = sum(table[x] * _chi(subset, x) for x in _POINTS) / len(_POINTS)
        if abs(coeff) > 1e-9:
            nonzero += 1
    return nonzero == 1


def _balanced_functions():
    for bits in itertools.product([1, -1], repeat=len(_POINTS)):
        if sum(bits) == 0:
            yield dict(zip(_POINTS, bits, strict=True))


def _census() -> dict[float, list[dict[tuple[int, ...], int]]]:
    out: dict[float, list] = {}
    for table in _balanced_functions():
        out.setdefault(round(_total_influence(table), 6), []).append(table)
    return out


def test_spectrum_is_a_probability_distribution():
    """Parseval: what makes "average level" and "total influence" the same statement."""
    for table in _balanced_functions():
        mass = sum(
            (sum(table[x] * _chi(subset, x) for x in _POINTS) / len(_POINTS)) ** 2
            for subset in _SUBSETS
        )
        assert abs(mass - 1.0) < 1e-9


def test_majority_has_average_level_three_halves():
    maj = {x: (1 if sum(x) > 0 else -1) for x in _POINTS}
    assert abs(_total_influence(maj) - 1.5) < 1e-9


def test_the_two_families_of_appendix_l4_are_total_influence_classes():
    census = _census()
    assert sorted(census) == [1.0, 1.5, 2.0, 3.0]
    assert sum(len(v) for v in census.values()) == 70

    # the surviving family: 32 at level 1.5, all non-linear
    level_15 = census[1.5]
    assert len(level_15) == 32, (
        f"L.4 prints 32 rules at level 1.5; enumeration gives {len(level_15)}"
    )
    assert not any(_is_linear(t) for t in level_15)

    # the failing family: 30 at level 2.0, of which 6 are linear -> 24 non-linear
    level_20 = census[2.0]
    assert len(level_20) == 30
    linear = [t for t in level_20 if _is_linear(t)]
    assert len(linear) == 6, "the +-(x_i XOR x_j) should be exactly 6"
    assert len(level_20) - len(linear) == 24, "L.4 prints 24 non-linear rules at level 2.0"


def test_support_mean_reading_is_indistinguishable_at_n_equals_3():
    """The counts do NOT by themselves pin the invariant -- Parseval does.

    The plausible alternative reading of "nivel de Fourier promedio" is the UNWEIGHTED mean
    of |S| over the spectrum's support. At n = 3 it produces the identical census
    {1.0: 6, 1.5: 32, 2.0: 30, 3.0: 2}, so 32 and 24 are consistent with either reading and
    cannot arbitrate between them. What arbitrates is that the squared coefficients sum to 1
    (Parseval, tested above), which makes the WEIGHTED mean the canonical statistic and makes
    it equal to total influence by definition. Recorded as a test so that nobody later cites
    the counts as evidence for the identification -- and because the two readings are expected
    to diverge at larger n, which is exactly where §5 item 11(b) wants the check made.
    """
    census: dict[float, int] = {}
    for table in _balanced_functions():
        levels = [
            len(subset)
            for subset in _SUBSETS
            if abs(sum(table[x] * _chi(subset, x) for x in _POINTS) / len(_POINTS)) > 1e-9
        ]
        key = round(sum(levels) / len(levels), 6)
        census[key] = census.get(key, 0) + 1
    assert census == {1.0: 6, 1.5: 32, 2.0: 30, 3.0: 2}


def test_guard_is_not_vacuous():
    """A genuinely different statistic must not reproduce the paper's families."""

    def degree(table) -> int:
        return max(
            len(subset)
            for subset in _SUBSETS
            if abs(sum(table[x] * _chi(subset, x) for x in _POINTS) / len(_POINTS)) > 1e-9
        )

    census: dict[int, int] = {}
    for table in _balanced_functions():
        census[degree(table)] = census.get(degree(table), 0) + 1
    assert census.get(1, 0) != 32 and census.get(2, 0) != 24, (
        "degree reproduces the paper's counts, so this guard cannot distinguish it"
    )
