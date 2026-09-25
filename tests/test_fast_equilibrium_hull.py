"""The existence clause of fast stability, on the coupled map F itself.

Coq: coq/theories/FastEquilibriumNeedsOriginInHull.v (13 Qed, 0 Admitted)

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


def test_the_criterion_holds_in_both_directions():
    text = COQ.read_text(encoding="utf-8")
    for name in (
        "separated_regions_have_no_fast_equilibrium",   # non-existence certificate
        "fast_equilibrium_puts_origin_in_the_hull",     # the positive form
        "symmetric_pair_has_a_fast_equilibrium",        # not vacuous on the other side
        "freeweight_pos",                               # strict positivity does the work
        "freeweight_sums_to_one",
    ):
        assert name in text, name
    assert "\nAdmitted." not in text
    assert "\nAxiom " not in text
    assert "\nHypothesis " not in text


def test_the_scope_limit_is_stated_not_hidden():
    """The general converse (origin in the INTERIOR of the hull => an equilibrium
    exists) is true but needs compactness, and is NOT proved here.  The file must
    say so, so a reader cannot mistake one direction for the criterion."""
    text = COQ.read_text(encoding="utf-8")
    assert "NO se prueba" in text
    assert "compacidad" in text
    # and it must not claim fast stability is closed
    assert "unicidad y estabilidad" in text
