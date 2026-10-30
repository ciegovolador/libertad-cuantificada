"""The existence clause of fast stability, on the coupled map F itself.

Coq: coq/theories/FastEquilibriumNeedsOriginInHull.v (16 Qed, 0 Admitted), and the
converse plus uniqueness in coq/theories_native/FastEquilibriumExistsInteriorHull.v
(24 Qed, mathcomp-analysis for the compactness the WASM build lacks).

Fast stability asks three things of x*(theta): that it EXIST, that it be
unique, and that it be globally asymptotically stable.  The project had no
general statement about the first.  Now it does, in one direction: at a fixed
point b = W_v <e>_w = 0, and <e>_w is a convex combination with STRICTLY
POSITIVE softmax weights, so an equilibrium exhibits the origin inside the
regions' convex hull -- and a separating direction certifies that no
equilibrium exists.

This guard pins the three theorems and, importantly, the witness: without
symmetric_pair_has_a_fast_equilibrium the criterion could be vacuous on the
other side (no equilibrium ever exists, making the certificate content-free).
"""

from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
COQ = ROOT / "coq" / "theories" / "FastEquilibriumNeedsOriginInHull.v"
NATIVE = ROOT / "coq" / "theories_native" / "FastEquilibriumExistsInteriorHull.v"


def test_the_criterion_holds_in_both_directions():
    text = COQ.read_text(encoding="utf-8")
    for name in (
        "separated_regions_have_no_fast_equilibrium",  # non-existence certificate
        "fast_equilibrium_puts_origin_in_the_hull",  # the positive form
        "symmetric_pair_has_a_fast_equilibrium",  # not vacuous on the other side
        "freeweight_pos",  # strict positivity does the work
        "freeweight_sums_to_one",
    ):
        assert name in text, name
    assert "\nAdmitted." not in text
    assert "\nAxiom " not in text
    assert "\nHypothesis " not in text


def test_the_scope_limit_is_stated_not_hidden():
    """The general converse (origin in the INTERIOR of the hull => an equilibrium
    exists) needs compactness, which the WASM build lacks, and is NOT proved in this
    file.  The file must say so AND point to where it is proved, so a reader cannot
    mistake one direction for the criterion."""
    text = COQ.read_text(encoding="utf-8")
    assert "NO se prueba" in text
    assert "compacidad" in text
    assert "FastEquilibriumExistsInteriorHull.v" in text
    # and it must not claim fast stability is closed: clause 3 stays open
    assert "estabilidad asintotica" in text and "abierta" in text


def test_the_converse_and_uniqueness_are_proved_natively():
    """The converse and uniqueness, in the native mathcomp block (2026-10-09).
    Compiled by test_coq_native_build.py; this pins the statements and the scope:
    regions GIVEN, not the joint existence on the coupled map."""
    text = NATIVE.read_text(encoding="utf-8")
    for name in (
        "fast_equilibrium_exists",
        "fast_equilibrium_unique",
        "fast_equilibrium_exists_gibbs",
        "fast_equilibrium_exists_for_the_state",
        "fast_equilibrium_state_unique",
        "origin_interior_is_satisfiable",  # the hypothesis is not vacuous
    ):
        assert f"{name} " in text or f"{name}\n" in text, name
    for bad in ("\nAdmitted.", "\nAxiom ", "\nHypothesis ", "admit."):
        assert bad not in text, bad
    assert "Regiones DADAS" in text
    assert "existencia conjunta NO" in text
