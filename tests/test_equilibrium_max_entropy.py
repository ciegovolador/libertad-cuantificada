"""The fast equilibrium is an I-projection; its attention and free energy ignore the rules.

Coq: coq/theories/EquilibriumIsIProjection.v (the identities, no uniqueness needed) and
coq/theories_native/FastEquilibriumExistsInteriorHull.v (existence and uniqueness, with a prior).
This runs the numerical companion live (about a second) and pins the theorem names.
"""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
COQ = ROOT / "coq" / "theories" / "EquilibriumIsIProjection.v"
NATIVE = ROOT / "coq" / "theories_native" / "FastEquilibriumExistsInteriorHull.v"


def test_equilibrium_is_rule_independent_and_an_I_projection():
    import equilibrium_max_entropy_check as check

    out = check.main(n_configs=60, write=False)
    assert out["max_weight_change_across_rules_and_temperature"] < 1e-10
    assert out["max_identity_error"] < 1e-8
    assert out["n_competitors_compared"] >= 100  # the comparison is not vacuous
    assert out["n_I_projection_violations"] == 0


def test_the_theorems_are_stated():
    text = COQ.read_text(encoding="utf-8")
    for name in (
        "mej_gibbs",
        "equilibrium_lnZ_is_entropy",
        "equilibrium_is_the_I_projection",
        "equilibrium_free_energy_is_rule_independent",
        "equilibrium_is_max_entropy",
        "mej_pm_is_equilibrium",
    ):
        assert name in text, name
    for bad in ("\nAdmitted.", "\nAxiom ", "\nHypothesis "):
        assert bad not in text, bad
    native = NATIVE.read_text(encoding="utf-8")
    assert "feq_logit" in native and "(s : 'I_k -> R)" in native  # existence with a prior
