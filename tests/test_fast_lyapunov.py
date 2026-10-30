"""The free energy is the fast layer's Lyapunov function; the QK-OV loop decides its sign.

Coq: coq/theories/FreeEnergyIsFastLyapunov.v (one-step descent and ascent, monotonicity of the
attention field, the EMA identity, the dissipation budget).  This runs a small live instance of
the numerical companion and pins the theorem names and the stated scope.
"""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
COQ = ROOT / "coq" / "theories" / "FreeEnergyIsFastLyapunov.v"


def test_dissipative_loop_makes_the_free_energy_a_lyapunov_function():
    import fast_lyapunov_check as check

    out = check.main(n_configs=6, ode_steps=1500, write=False)
    assert out["ode_runs"] == 6
    assert out["ode_phi_increases"] == 0
    assert out["recursion_phi_increases"] == 0
    assert out["ema_V_increases"] == 0
    assert out["ema_linearizations_unstable"] == 0
    assert out["converse_tested"] >= 1  # the converse is not vacuous
    assert out["converse_without_unstable_eigenvalue"] == 0


def test_the_theorems_and_the_scope_are_stated():
    text = COQ.read_text(encoding="utf-8")
    for name in (
        "fel_ascent",
        "fel_descent",
        "fel_centroid_monotone",
        "fel_equilibrium_is_global_min",
        "fel_dissipative_step",
        "fel_expansive_orbit_never_descends",
        "fel_dissipation_budget",
        "fel_ema_lyapunov",
        "fel_ema_dissipates",
        "fel_pullback_monotone",
        "fel_pm_witness",
    ):
        assert f"{name} " in text or f"{name}\n" in text, name
    for bad in ("\nAdmitted.", "\nAxiom ", "\nHypothesis ", "admit."):
        assert bad not in text, bad
    assert "Regiones DADAS" in text
    assert "NO esta cubierto" in text  # the coupled map F
