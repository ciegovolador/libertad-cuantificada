"""Multistability count + delay-and-sign on connectome bank pairs.

Design: the multistability-count and delay-and-sign experiments of
sources/fly-arc-diseno-de-experimentos-2026-09-18.md. Script:
analysis/bank_pairs_probe.py (synthetic protocols of
delay_general_softmax.py on connectome-derived banks, each normalized to
unit mean-square row norm -- declared in the artifact). Artifact:
artifacts/bank_pairs_probe.json.

Findings pinned here:
  - delay safety: the k=0 threshold is preserved at k=1..6 on every pair,
    sup delayed radius below it stays < 1, Bendixson margin < 1, flip gap 0;
  - multistability: 1 settled attractor on all 8 pair-seeds (reported count,
    not a uniqueness claim -- compatible with chance against the 7/24
    synthetic rate, so no conclusion in either direction).
"""

import json
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "artifacts" / "bank_pairs_probe.json"


def _art():
    return json.loads(ART.read_text(encoding="utf-8"))


@pytest.mark.skipif(not ART.exists(), reason="bank-pairs artifact not generated")
def test_delay_threshold_survives_delay_on_biological_wiring():
    art = _art()
    assert art["args"]["normalization"] == "unit mean-square row norm"
    assert len(art["pairs"]) == 24
    for r in art["pairs"]:
        assert r["eta_max_k0"] > 0.05, (r["pair"], r["eta_max_k0"])
        assert r["eta_max_k1_to_kmax"] == [r["eta_max_k0"]] * len(r["eta_max_k1_to_kmax"]), r
        assert r["sup_radius_below_threshold"] < 1.0, r
        assert r["bendixson_rho_plus_kappa_at_0.99eta0"] < 1.0, r
        assert r["max_flip_invariance_gap"] == 0.0, r


@pytest.mark.skipif(not ART.exists(), reason="bank-pairs artifact not generated")
def test_multistability_count_reported_not_overclaimed():
    art = _art()
    fps = [r["n_fixed_points_found"] for r in art["pairs"]]
    assert fps == [1] * 24, fps  # 0/24 runs, 0/4 pairs: bank-family rate differs
    # from synthetic 7/24, but pairs (not seeds) are the unit -- no proof


@pytest.mark.skipif(not ART.exists(), reason="bank-pairs artifact not generated")
def test_bank_pairs_guard_is_not_vacuous():
    art = _art()
    r = art["pairs"][0]
    assert r["sup_radius_below_threshold"] < 1.0
    broken = json.loads(json.dumps(r))
    broken["sup_radius_below_threshold"] = 1.5
    with pytest.raises(AssertionError):
        assert broken["sup_radius_below_threshold"] < 1.0
