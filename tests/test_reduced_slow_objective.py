"""The equilibrium-reduced free energy is convex in the prior; second-moment rules run away.

Coq: coq/theories/ReducedSlowObjectiveIsConvex.v (subgradient, convexity, smoothness bound,
runaway).  This runs a small live instance of the numerical companion and pins the theorem
names and the correction the file carries.
"""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
COQ = ROOT / "coq" / "theories" / "ReducedSlowObjectiveIsConvex.v"


def test_reduced_objective_is_convex_runs_away_and_weight_decay_repairs_it():
    import reduced_slow_objective_check as check

    out = check.main(n_lines=40, n_envelope=5, n_games=3, write=False)
    assert out["negative_second_differences_of_L"] == 0
    assert out["envelope_max_error"] < 1e-7
    assert out["runaway_without_penalty"] == 3
    assert out["unique_limit_with_mu_0p6_R4"] == 3


def test_the_theorems_and_the_correction_are_stated():
    text = COQ.read_text(encoding="utf-8")
    for name in (
        "rso_joint_ascent",
        "rso_joint_descent",
        "rso_subgradient",
        "rso_convex",
        "rso_upper",
        "rso_runaway",
        "rso_second_moment_runaway",
        "rso_pm_witness",
    ):
        assert f"{name} " in text or f"{name}\n" in text, name
    for bad in ("\nAdmitted.", "\nAxiom ", "\nHypothesis ", "admit."):
        assert bad not in text, bad
    assert "infla la funcion de" in text  # the corrected reading
    assert "Regiones DADAS" in text or "regiones DADAS" in text
