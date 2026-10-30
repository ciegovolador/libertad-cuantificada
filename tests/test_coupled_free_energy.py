"""Two players, one free energy: reciprocal mutual attention descends a joint partition function.

Coq: coq/theories/CoupledFreeEnergyIsLyapunov.v (the partition split, the cancellation of the
cross terms, the coupled one-step descent, the rescaling that symmetrizes the Jacobian).  This
runs a small live instance of the numerical companion and pins the theorem names and the scope.
"""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
COQ = ROOT / "coq" / "theories" / "CoupledFreeEnergyIsLyapunov.v"


def test_the_coupled_game_descends_one_joint_free_energy():
    import coupled_free_energy_check as check

    out = check.main(
        seeds=1,
        starts=3,
        ode_steps=400,
        map_steps=3000,
        n_reciprocal=3,
        reciprocal_steps=2000,
        reciprocal_long=20000,
        n_nonreciprocal=3,
        nonreciprocal_steps=6000,
        n_sweep=15,
        n_planar=30,
        morse_starts=40,
        cycle_per_cell=0,
        write=False,
    )
    sat = out["satiated_K13"]
    assert sat["identity_max_error"] < 1e-12
    assert sat["ode_Phi_increases"] == 0
    assert sat["map_Phi_increases_eta_0p05"] == 0
    assert sat["max_imaginary_part_of_spectrum"] == 0
    assert sat["stable_vs_hessian_pd_mismatches"] == 0
    assert sat["raw_block_asymmetry_max"] > 1e-4  # the asymmetry is real in raw units ...
    assert sat["rescaled_block_asymmetry_max"] < 1e-8  # ... and a choice of units
    assert sat["eta0_vs_2_over_lambda_max_rel_error"] < 1e-8
    assert out["reciprocal_dissipative"]["Phi_increases"] == 0
    nr = out["nonreciprocal_pursuit_evasion"]
    assert nr["equilibria_with_complex_spectrum"] == nr["reached_equilibrium"] >= 1
    sweep = out["reciprocity_is_not_sign_d1"]
    for row in sweep.values():
        assert row["sign_formula_agrees"] == row["equilibria"] > 0  # c (1 + g pe)(1 + c g pe)
    assert sweep["c=1"]["complex_spectrum"] == 0  # reciprocal: a square
    assert sweep["c=0.2"]["complex_spectrum"] > 0  # same sign, still rotating
    planar = out["planar_divergence_d1"]
    assert planar["trace_vs_minus_variances_max_error"] < 1e-6 and planar["max_trace"] < 0
    morse = out["morse_count_K13"]
    assert morse["poincare_hopf_violations"] == 0
    assert morse["multistable"] == morse["multistable_with_saddles"] == 7


def test_the_theorems_and_the_scope_are_stated():
    text = COQ.read_text(encoding="utf-8")
    for name in (
        "cfe_Z_split",
        "cfe_first_order_split",
        "cfe_share_form",
        "cfe_ascent",
        "cfe_descent",
        "cfe_coupled_step",
        "cfe_coercive",
        "cfe_asymmetry_is_the_preconditioner",
        "cfe_rescaled_symmetric",
        "cfe_rescaled_block_entry",
        "cfe_nonreciprocal_no_real_eigenvalue",
        "cfe_witness",
        "cfe_Phi_ordinal_split",
        "cfe_ordinal_potential",
        "cfe_alternating_step",
        "cfe_own_block_is_variance",
        "cfe_reciprocal_cross_is_square",
        "cfe_same_sign_is_not_reciprocal",
        "cfe_negative_cross_product_rotates",
    ):
        assert f"{name} " in text or f"{name}\n" in text, name
    for bad in ("\nAdmitted.", "\nAxiom ", "\nHypothesis ", "admit."):
        assert bad not in text, bad
    assert "NO estan cubiertas" in text  # the live EMA copies on the coupled map
    assert "conjuntamente convexa" in text
    assert "NO EL SIGNO" in text  # same nominal sign with c != 1 can rotate
