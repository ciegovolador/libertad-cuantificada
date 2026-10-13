"""The slow rule game on F loses stability at a saddle-node, not at a Hopf crossing.

Script:   analysis/slow_game_saddle_node_probe.py
Artifact: artifacts/slow_game_saddle_node_probe.json
Source:   sources/rayo-de-escala-sin-nash-miope-2026-10-01.md

1. The spectrum of J is real at every stationary point found (gauge-invariant rules A):
   no complex pair, so the Hopf crossing of Apendice K.1 has no instance in this class.
2. Along a one-parameter family (the leaf constant), a real eigenvalue of J passes through
   zero at a turning point -- saddle on one side, kappa_0 > 0 on the other -- with the
   fast layer stable (rho < 1) and its block regular (det H_s != 0) the whole way: a
   saddle-node of the slow game inside the fast-stable region, not a fast-fold pole.
"""

import json
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "artifacts" / "slow_game_saddle_node_probe.json"

pytestmark = pytest.mark.skipif(not ART.exists(), reason="saddle-node artifact not generated")


def _art():
    return json.loads(ART.read_text(encoding="utf-8"))


def test_the_slow_jacobian_has_a_real_spectrum():
    art = _art()
    assert art["spectrum_summary"]["n_points"] >= 10
    # a split of the mu-multiplet by finite differences is ~1e-3; a genuine rotation
    # strong enough to support a Hopf crossing would be O(kappa_0) or larger
    assert art["spectrum_summary"]["max_abs_imag"] < 1e-3


def test_a_real_eigenvalue_crosses_zero_at_a_fast_stable_fold():
    s = _art()["neighbouring_branch_fold"]["summary"]
    assert abs(s["critical_eig_at_turn"]) < 2e-3  # through zero AT the fold
    assert s["before_fold_critical_eig_max"] < 0 < s["after_fold_critical_eig_min"]
    assert s["n_before"] >= 3 and s["n_after"] >= 3
    assert s["second_eig_min_near_fold"] > 5e-3  # only ONE eigenvalue crosses
    assert s["rho_max_near_fold"] < 1  # fast layer stable on both sides


def test_the_fold_is_slow_not_a_fast_fold_pole():
    window = _art()["neighbouring_branch_fold"]["arc_near_fold"]
    assert len({r["det_Hs"] > 0 for r in window}) == 1  # det H_s never crosses zero
    assert min(abs(r["det_Hs"]) for r in window) > 1e-4


def test_the_saddle_own_branch_folds_where_the_fast_layer_is_unstable():
    """Pinned so the prose cannot drift back: continued WITHOUT branch jumps, the saddle's
    own branch reaches a saddle-to-saddle fold with rho > 1.  The fast-stable saddle-node
    is on a NEIGHBOURING branch."""
    s = _art()["saddle_branch"]["summary"]
    assert s["rho_max_near_fold"] > 1
    assert s["before_fold_critical_eig_max"] < 0 and s["after_fold_critical_eig_min"] < 0
