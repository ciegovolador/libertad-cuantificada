"""The satiated branch's myopic slow rule-game field is identically zero.

Theorem: coq/theories/SlowRuleGameFrozenAtFastEquilibrium.v (13 Qed, 0 Admitted).
Source:  sources/juego-lento-congelado-en-el-equilibrio-2026-09-24.md
Script:  analysis/slow_field_frozen_probe.py
Artifact: artifacts/slow_field_frozen_probe.json

Finding: on the satiated branch (V_i = c Wq^T C_i) the fast equilibrium b = 0 IS
the condition <C>_w = 0 whenever Wq is invertible, and every slow gradient is a
multiple of <C>_w -- so gbar == 0, J = 0, det J = 0, and the Hopf crossing of
Apendice K.1 (which needs det J > 0) has no instance on that branch.  Since the
satiated branch is the only regime where the paper closes fast stability
GLOBALLY (Observacion 11), the regime that satisfies the bridge hypothesis is
exactly the regime with no slow game to bifurcate.

The invertibility hypothesis is load-bearing: with Wq singular the slow field is
nonzero by ten orders of magnitude.  That is what the second test pins, and it
is what makes the first one non-vacuous.
"""

import json
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "artifacts" / "slow_field_frozen_probe.json"
COQ = ROOT / "coq" / "theories" / "SlowRuleGameFrozenAtFastEquilibrium.v"


def _art():
    return json.loads(ART.read_text(encoding="utf-8"))


@pytest.mark.skipif(not ART.exists(), reason="satiated slow-field artifact not generated")
def test_slow_field_vanishes_when_the_rule_is_invertible():
    art = _art()
    rows = [c for c in art["cases"] if not c["singular"]]
    assert len(rows) >= 3, "need several instances, not one"
    for c in rows:
        # the point really is a fast equilibrium (otherwise the claim is vacuous)
        assert c["residual_fast_equilibrium"] < 1e-11, c
        assert c["rank_Wq_P"] == c["d"], c
        # ... and there the centroid and the whole slow field are zero
        assert c["centroid_norm"] < 1e-9, c
        assert c["slow_field_norm"] < 1e-9, c
    assert art["max_slow_field_norm_invertible"] < 1e-9


@pytest.mark.skipif(not ART.exists(), reason="satiated slow-field artifact not generated")
def test_the_invertibility_hypothesis_is_load_bearing():
    """With Wq singular the same construction gives a NONZERO slow field."""
    art = _art()
    rows = [c for c in art["cases"] if c["singular"]]
    assert len(rows) >= 3
    for c in rows:
        assert c["residual_fast_equilibrium"] < 1e-11, c  # still a fast equilibrium
        assert c["rank_Wq_P"] < c["d"], c
        assert c["centroid_norm"] > 1e-3, c
        assert c["slow_field_norm"] > 1e-3, c
    # the two regimes must be separated by orders of magnitude, not by a tolerance
    assert art["min_slow_field_norm_singular"] > 1e6 * art["max_slow_field_norm_invertible"]


def test_the_coq_file_carries_its_own_counterexample():
    """AGENTS.md: a caveat that carries weight keeps its counterexample INSIDE the
    file, so that pruning the hypothesis breaks the build."""
    text = COQ.read_text(encoding="utf-8")
    for name in (
        "satiated_equilibrium_forces_zero_centroid",
        "satiated_slow_field_vanishes",
        "identity_rule_is_injective",   # the hypothesis is satisfiable
        "w_is_fast_equilibrium",        # the witness really is at equilibrium
        "w_slow_field_nonzero",         # ... and its slow field is not zero
        "w_WqT_not_injective",          # ... for exactly the stated reason
    ):
        assert name in text, name
    # the header says "0 Admitted" in prose, so match the vernacular, not the word
    assert "\nAdmitted." not in text
    assert "\nAxiom " not in text
    assert "\nHypothesis " not in text


@pytest.mark.skipif(not ART.exists(), reason="slow-field artifact not generated")
def test_free_field_slow_game_is_frozen_and_its_jacobian_is_zero():
    """The root cause, wider than the satiated branch: at ANY fixed point of the
    full map of paper 2.2 the teacher equals the player, the lambda' term cancels,
    and the condition collapses to b = W_v <e>_w = 0.  With W_v invertible the
    whole myopic slow field vanishes -- free Wq/Wk/Wv, no satiated tie."""
    art = _art()
    rows = art["free_field_cases"]
    assert len(rows) >= 3, "need several free-field instances"
    for c in rows:
        assert c["p_star_norm"] > 0.5, ("fixed point must be NON-trivial; p=0 on a "
                                        "centred bank makes b=0 hold vacuously", c)
        assert c["centroid_norm"] < 1e-8, c
        assert c["slow_field_norm"] < 1e-7, c
        assert c["slow_jacobian_norm"] < 1e-6, c


@pytest.mark.skipif(not ART.exists(), reason="slow-field artifact not generated")
def test_the_zero_jacobian_is_a_cancellation_not_a_pair_of_zeros():
    """J = grad^2_{theta theta}F + grad^2_{theta x}F . D_theta x*.  The source
    `lectura-anti-atada-umbral-rapido-lento-reina-roja.md` 7.2 computes only the
    second term and finds it nonzero -- correct, but it is exactly minus the
    first.  If both terms were separately ~0 the finding would be trivial; they
    are not, so this test pins the cancellation itself."""
    art = _art()
    for c in art["free_field_cases"]:
        assert c["chain_rule_term_norm"] > 1.0, ("the chain-rule term must be LARGE, "
                                                 "otherwise there is no cancellation", c)
        assert c["direct_term_norm"] > 1.0, c
        # they cancel by many orders of magnitude
        assert c["cancellation_residual"] < 1e-6 * c["chain_rule_term_norm"], c
    assert art["min_free_chain_rule_term_norm"] > 1.0
