"""The -ln Z rule game has no non-trivial myopic Nash, and F needs leaf-relative fast stability.

Theorem: coq/theories/ScaleRayNoMyopicNash.v (27 Qed, 0 Admitted).
Source:  sources/rayo-de-escala-sin-nash-miope-2026-10-01.md
Script:  analysis/scale_ray_no_nash_probe.py
Artifact: artifacts/scale_ray_no_nash_probe.json

Three claims, one test each, plus the re-derivation that keeps the artifact honest:

1. With W_v singular, l.(beta p + lam p') is conserved by the FULL coupled map for
   every l in ker W_v^T, so rho(D_xF) >= 1 on the whole space.
2. With factorized rules (W_q, W_k), at every non-trivial stationary point the
   direct own-Hessian along the scale ray is -4 Var_w(alpha)/T^2 (per unit |theta|^2):
   the Coq theorem, read off the numbers.  The FULL reduced J need not be: the indirect
   term through x*(theta) can rescue the ray (it does at one point), but kappa_0 < 0 holds.
3. With gauge-invariant rules W̄ = W_q^T W_k (the paper's \\overline W) the sign is not forced, and joint fixed
   points with a Hurwitz fast layer and kappa_0 > 0 exist: Teorema 1(i) has an
   instance on F (relative to the leaf).
"""

import json
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "artifacts" / "scale_ray_no_nash_probe.json"
COQ = ROOT / "coq" / "theories" / "ScaleRayNoMyopicNash.v"

pytestmark = pytest.mark.skipif(not ART.exists(), reason="scale-ray artifact not generated")


def _art():
    return json.loads(ART.read_text(encoding="utf-8"))


def test_singular_value_channel_conserves_a_leaf_of_the_full_map():
    leaf = _art()["leaf"]
    assert leaf["steps"] >= 1000
    assert leaf["max_invariant_drift"] < 1e-10, leaf
    # ... hence an eigenvalue exactly 1 of D_xF: fast stability fails on the full space
    assert leaf["closest_eigenvalue_to_one"] < 1e-6, leaf


def test_factorized_stationary_points_are_never_myopic_nash():
    art = _art()
    rows = art["factorized"]
    assert len(rows) >= 3, "need several stationary points, not one"
    for r in rows:
        assert r["joint_residual"] < 1e-9, r  # really a joint fixed point
        assert r["rays"], r
        for ray in r["rays"]:
            assert ray["var_alpha"] > 1e-8, ray  # non-constant valences: the hypothesis
            # the mechanized identity, to finite-difference accuracy
            assert abs(ray["direct"] - ray["predicted"]) < 1e-5 * max(1.0, abs(ray["predicted"])), (
                ray
            )
            assert ray["direct"] < 0, ray
    s = art["factorized_summary"]
    assert s["max_direct_minus_predicted"] < 1e-5
    # measured, not proved: no point is (i).  NOT asserted: that the full J is negative on
    # the ray -- the indirect term rescues it at one point, which is what the prose now says.
    assert s["max_kappa0"] < 0
    assert s["max_ray_full"] > 0, "the counterexample the prose cites has disappeared"


def test_gauge_invariant_rules_give_theorem_1_i_an_instance_on_the_coupled_map():
    art = _art()
    inst = [
        r for r in art["gauge_invariant_A"] if r["hurwitz_margin"] < -1e-3 and r["kappa0"] > 1e-3
    ]
    assert len(inst) >= 1, "no instance of Teorema 1(i) on F"
    for r in inst:
        assert r["joint_residual"] < 1e-9, r
    assert art["A_summary"]["n_theorem1_i_instances"] == len(inst)


def test_coq_file_states_what_the_probe_measures():
    src = COQ.read_text(encoding="utf-8")
    for name in (
        "ray_second_derivative",
        "stationary_point_is_not_a_local_min_on_the_ray",
        "value_kernel_gives_a_conserved_leaf",
        "valence_is_homogeneous_of_degree_two",
    ):
        assert f"Theorem {name}" in src, name
    assert "Admitted." not in src


def test_value_sign_leaves_the_slow_game_untouched():
    """W_v -> -W_v keeps the joint fixed point and J; only the fast Jacobian flips."""
    by = {}
    for r in _art()["gauge_invariant_A"]:
        by.setdefault((r["seed"], r["norm_theta"]), {})[r["value_sign"]] = r
    pairs = [v for v in by.values() if len(v) == 2]
    assert len(pairs) >= 3
    for v in pairs:
        assert abs(v[-1.0]["kappa0"] - v[1.0]["kappa0"]) < 1e-6, v


CERT = ROOT / "artifacts" / "certify_theorem1_instance.json"


def test_theorem_1_i_instance_is_certified_live():
    """Re-run the interval-arithmetic proof (about a second), not just read the JSON."""
    import sys

    sys.path.insert(0, str(ROOT / "analysis"))
    import certify_theorem1_instance as cert

    out = cert.certify()
    assert out["krawczyk_contained"], out
    assert out["leaf_functional_conserved"] and out["leaf_invariance_consistent"], out
    assert out["fast"]["lyapunov_P_positive"] and out["fast"]["P_minus_RtPR_positive"], out
    assert out["slow"]["lyapunov_P_positive"] and out["slow"]["PJ_plus_JtP_positive"], out
    assert out["certified"]


@pytest.mark.skipif(not CERT.exists(), reason="certificate artifact not generated")
def test_the_certifier_can_fail():
    """A certifier that passes everything proves nothing: at eta = 0.01 the flipped
    value sign has rho > 1 on the leaf and must NOT certify."""
    controls = json.loads(CERT.read_text(encoding="utf-8"))["controls"]
    by = {(c["value_sign"], c["eta"]): c for c in controls}
    assert by[(1.0, 0.01)]["certified"]
    assert not by[(-1.0, 0.01)]["certified"]
    assert by[(-1.0, 0.01)]["rho_leaf_midpoint"] > 1


def test_factorized_rules_carry_an_unbroken_rotation_gauge():
    """Weight decay breaks the scale gauge but NOT the rotation (Wq, Wk) -> (O Wq, O Wk):
    J has an exact zero eigenvalue at every factorized stationary point (d = 2), so
    kappa_0 <= 0 and Teorema 1(i) never applies to factorized rules."""
    art = _art()
    for r in art["factorized"]:
        assert r["min_abs_eig"] < 1e-6, r
    src = COQ.read_text(encoding="utf-8")
    assert "Theorem rg_rotation_gauge_is_a_zero_eigenvector" in src
    assert "Theorem rg_rotation_direction_is_nonzero" in src
    general = (ROOT / "coq" / "theories" / "RotationGaugeGeneralDim.v").read_text(encoding="utf-8")
    assert "Theorem rgd_rotation_gauge_is_a_zero_eigenvector" in general
    assert "Admitted." not in general
