"""PLAN-FALSABILIDAD.md P1.2: does observation delay destabilize the satiated
two-player softmax game?  Apéndice K.13 proves "delay only slows, never
destabilizes, same threshold" for the one-channel LQ reduction; the transfer to
the softmax game itself is measured here, and the reason it holds — the sign
axis of the coupling, DelaySignAxis.v — is checked numerically as well.

Verdict declared a priori in analysis/delay_general_softmax.py (it predicted
the threshold would shrink with k; it does not).  Regenerable artifact:
artifacts/delay_general_softmax.json.
"""

import sys
from pathlib import Path

import numpy as np
import pytest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

import delay_general_softmax as D  # noqa: E402, N812


@pytest.mark.parametrize("d,r,seed", [(2, 4, 0), (3, 5, 1), (4, 7, 2)])
def test_delay_keeps_the_k0_threshold_in_the_softmax_game(d, r, seed):
    row = D.measure(d, r, seed, kmax=4)
    eta0 = row["eta_max_k0"]
    # same threshold for every delay
    assert all(abs(t - eta0) < 2e-4 for t in row["eta_max_k1_to_kmax"])
    # nothing crosses the unit circle before the k=0 threshold
    assert row["sup_radius_below_threshold"] < 1.0
    # and the delayed system is unstable right above it (same, not larger)
    assert row["min_radius_above_threshold"] >= 1.0
    # delay never speeds convergence up
    assert row["min_slowing"] >= -1e-9
    # the flip mode lambda=-1 is exactly delay-invariant
    assert row["max_flip_invariance_gap"] < 1e-9


def test_cross_block_is_not_negligible():
    # the coincidence is not because the coupling is irrelevant: zeroing the
    # cross block B raises the k=0 threshold, so B does set it
    d, r = 2, 4
    cp, ce = D.make_banks(d, r, 0)
    x = D.fixed_point(cp, ce, d)
    with_b = D.bisect_threshold(x, cp, ce, d, 0)
    a, b = D.blocks(x, cp, ce, d, 1.0)

    def radius_no_b(eta):
        return max(abs(np.linalg.eigvals(np.eye(2 * d) + eta * (a - np.eye(2 * d)))))

    lo, hi = 0.01, 30.0
    for _ in range(40):
        mid = (lo + hi) / 2
        if radius_no_b(mid) < 1.0:
            lo = mid
        else:
            hi = mid
    assert lo > with_b * 1.05


def _radius(a1, a2, b1, b2, k):
    a = np.diag([a1, a2])
    b = np.array([[0.0, b1], [b2, 0.0]])
    return D.companion_radius(a, b, k)


def test_sign_axis_dichotomy():
    # same-sign coupling (b1 b2 > 0): a k=0-stable pair is never destabilized
    # by delay; opposite-sign coupling (b1 b2 < 0, the rotational Red Queen):
    # a sizeable fraction is.  Random 2x2 scalar blocks, k <= 6.
    rng = np.random.default_rng(0)
    same_bad = same_tot = opp_bad = opp_tot = 0
    for _ in range(600):
        a1, a2 = rng.uniform(-1, 1, 2)
        m1, m2 = rng.uniform(0, 1, 2)
        s = rng.choice([-1.0, 1.0])
        if _radius(a1, a2, s * m1, s * m2, 0) < 1:
            same_tot += 1
            same_bad += max(_radius(a1, a2, s * m1, s * m2, k) for k in range(1, 7)) > 1
        if _radius(a1, a2, m1, -m2, 0) < 1:
            opp_tot += 1
            opp_bad += max(_radius(a1, a2, m1, -m2, k) for k in range(1, 7)) > 1
    assert same_tot > 200 and same_bad == 0
    assert opp_tot > 200 and opp_bad / opp_tot > 0.15


def test_coq_counterexample_is_numerically_what_it_says():
    # DelaySignAxis.v: a=1/2, b1=-b2=39/50 is stable at k=0 and lambda=0.9+0.6i
    # is a root of the k=1 mode with |lambda|^2 = 1.17
    a, b = 0.5, 0.78
    assert _radius(a, a, b, -b, 0) < 1.0
    assert _radius(a, a, b, -b, 1) > 1.0
    lam = 0.9 + 0.6j
    assert abs(lam**2 - a * lam - 1j * b) < 1e-12
    assert abs(abs(lam) ** 2 - 1.17) < 1e-12


@pytest.mark.parametrize("d,r,seed", [(2, 4, 0), (3, 5, 1), (4, 7, 2), (6, 9, 3)])
def test_softmax_game_sits_inside_the_bendixson_margin(d, r, seed):
    # DelayBendixsonMargin.v: rho + kappa < 1 guarantees delay-safety.  The
    # satiated softmax game satisfies the hypothesis at 0.99 of its k=0
    # threshold, so the measured transfer is the theorem's conclusion.
    cp, ce = D.make_banks(d, r, seed)
    x = D.fixed_point(cp, ce, d)
    eta0 = D.bisect_threshold(x, cp, ce, d, 0)
    a, b = D.blocks(x, cp, ce, d, eta0 * 0.99)
    rho, kappa = D.bendixson_margin(a, b)
    assert rho + kappa < 1.0
    assert kappa < 0.05  # the satiated cross block is almost symmetric


def test_latency_reveals_rotation():
    # below the Bendixson margin nothing happens; adding a rotational cross
    # coupling keeps the synchronous system stable and lets the DELAYED one
    # cross the unit circle: a latency test detects rotation the synchronous
    # spectrum hides (DelayBendixsonMargin.v, contrapositive side measured)
    rows = D.rotation_detector()
    assert all(not r["delay_destabilized"] for r in rows if r["rho_plus_kappa"] < 1.0)
    assert all(r["radius_k0"] < 1.0 for r in rows)
    assert any(r["delay_destabilized"] for r in rows if r["rho_plus_kappa"] > 1.2)


def test_small_gain_is_the_wrong_norm_for_the_softmax_game():
    """The publishability review's D1 route B planned (ii) block small-gain for the
    satiated softmax game.  Measured 2026-09-11: the game is Schur-stable and
    Euclidean-contractive at eta_0/2 in every instance, but the block small-gain
    condition max(a+b, c+d) < 1 fails in most -- small gain is sufficient, never
    necessary, and the titular instance lives in the gap.  The Bendixson margin
    (sym + antisym < 1) is the certificate that does hold, and it is the local
    strong monotonicity of the pseudo-gradient.  The artifact row is checked
    against a fresh computation for one instance so the JSON cannot drift."""
    import json

    art = ROOT / "artifacts" / "delay_general_softmax.json"
    rows = json.loads(art.read_text(encoding="utf-8"))["norm_comparison"]
    assert len(rows) == 24
    assert all(r["spectral_radius"] < 1 for r in rows)
    assert all(r["euclidean_norm"] < 1 for r in rows)
    assert all(r["bendixson_sym_plus_antisym"] < 1 for r in rows)
    failing = [r for r in rows if r["block_small_gain"] >= 1]
    assert len(failing) >= 16, f"block small-gain fails in only {len(failing)}/24 now"
    # the mechanism: the own gain 1 - eta lambda_min(H_P) sits near 1 because the
    # weighted bank covariance has an almost-flat direction in most instances
    assert sum(r["lambda_min_own_hessian_P"] < 0.3 for r in rows) >= 20
    # a symmetric J has rho = ||J||_2; the game is within 1e-2 of that
    assert all(abs(r["spectral_radius"] - r["euclidean_norm"]) < 1e-2 for r in rows)
    fresh = D.contraction_norms(3, 5, 2)
    stored = next(r for r in rows if (r["d"], r["regions"], r["seed"]) == (3, 5, 2))
    for key in ("euclidean_norm", "block_small_gain", "bendixson_sym_plus_antisym"):
        assert abs(fresh[key] - stored[key]) < 1e-6, key
    assert stored["block_small_gain"] >= 1 and stored["euclidean_norm"] < 1


def test_banach_certificate_holds_for_every_instance():
    """BanachOnInvariantBall.v::banach_certified needs, per instance: a centre x_hat,
    contraction factor c < 1 on the ball B(x_hat, rad), and residual
    |F(x_hat) - x_hat| <= (1 - c) rad.  The artifact supplies c and rad from the
    Jacobian norm at the centre and an ESTIMATED Lipschitz constant of the
    Jacobian (the one numerical link); the residual condition holds with
    margin ~1e-9 in all 24 instances.  One row is recomputed so the JSON cannot
    drift from the script."""
    import json

    art = ROOT / "artifacts" / "delay_general_softmax.json"
    rows = json.loads(art.read_text(encoding="utf-8"))["banach_certificates"]
    assert len(rows) == 24
    for r in rows:
        assert 0 < r["contraction_factor_c"] < 1
        assert r["ball_radius"] > 0
        assert r["residual_at_centre"] <= (1 - r["contraction_factor_c"]) * r["ball_radius"]
        assert r["residual_condition_holds"]
        # the certificate's own consistency: c = (1 + |J|)/2, rad = (1 - |J|)/(2 L)
        n0, lip = r["jacobian_norm_at_centre"], r["lipschitz_of_jacobian_estimate"]
        assert abs(r["contraction_factor_c"] - (1 + n0) / 2) < 1e-12
        assert abs(r["ball_radius"] - (1 - n0) / (2 * lip)) < 1e-12
    fresh = D.banach_certificate(2, 4, 3)
    stored = next(r for r in rows if (r["d"], r["regions"], r["seed"]) == (2, 4, 3))
    assert abs(fresh["jacobian_norm_at_centre"] - stored["jacobian_norm_at_centre"]) < 1e-9
    assert (
        abs(fresh["lipschitz_of_jacobian_estimate"] - stored["lipschitz_of_jacobian_estimate"])
        < 1e-9
    )


def test_cocoercive_certificate_holds_and_lipschitz_form_does_not():
    """MonotoneGameClosesH1OnBall.v has two closures.  The Lipschitz form
    (eta L^2 < 2 mu) is true but useless for the instance at eta_0/2: it fails in
    every one of the 24.  The cocoercive form (eta < 2 beta, factor
    1 - 2 eta mu + eta^2 mu/beta) holds in all 24 with the residual condition,
    and the measured k = 0 threshold eta_0 sits at 2 beta within 10 % -- the
    Baillon-Haddad identity beta = 1/L of a gradient flow, inherited because the
    antisymmetric part is ~1 %.  mu beta <= 1 (the file's explicit hypothesis)
    is checked too."""
    import json

    art = ROOT / "artifacts" / "delay_general_softmax.json"
    rows = json.loads(art.read_text(encoding="utf-8"))["monotone_certificates"]
    assert len(rows) == 24
    assert sum(r["lipschitz_form_step_condition"] for r in rows) == 0
    for r in rows:
        assert r["cocoercive_step_condition_eta_lt_2beta"]
        assert 0 < r["mu_estimate"] <= r["lipschitz_estimate"]
        assert 0 < r["mu_beta"] <= 1
        assert 0 < r["contraction_factor_c"] < 1
        assert r["residual_at_centre"] <= (1 - r["contraction_factor_c"]) * r["ball_radius"]
        assert 0.85 < r["eta_0_over_2beta"] < 1.1
        q = (
            1
            - 2 * r["eta"] * r["mu_estimate"]
            + r["eta"] ** 2 * r["mu_estimate"] / r["beta_estimate"]
        )
        assert abs(r["contraction_factor_c"] ** 2 - q) < 1e-12
    fresh = D.monotone_certificate(4, 7, 2)
    stored = next(r for r in rows if (r["d"], r["regions"], r["seed"]) == (4, 7, 2))
    for key in ("mu_estimate", "beta_estimate", "contraction_factor_c"):
        assert abs(fresh[key] - stored[key]) < 1e-9, key


def test_ema_observation_never_destabilizes_and_the_weighted_norm_prediction():
    """EmaObservationNeverDestabilizes.v: in the scalar channel, reading the
    opponent through an EMA copy is Schur-stable for every tau in (0, 1] under the
    delay margin |a| + |b| < 1.  Measured on the game: the 4-component system
    (p, e, pbar, ebar) is Schur-stable in every instance and every tau, and its
    eta-threshold is never below the instantaneous one (ratio >= 1).  The
    prediction written before measuring -- contraction in a Euclidean norm with a
    single block weight on the copies -- holds in most but NOT all instances
    (66/72); the number is recorded as measured, and the test pins that it is
    not 72."""
    import json

    art = ROOT / "artifacts" / "delay_general_softmax.json"
    rows = json.loads(art.read_text(encoding="utf-8"))["ema_extended"]
    assert len(rows) == 144
    assert all(r["spectral_radius"] < 1 for r in rows)
    assert all(r["eta_threshold_ratio_ext_over_instant"] >= 1 - 1e-6 for r in rows)
    assert max(r["eta_threshold_ratio_ext_over_instant"] for r in rows) < 1.3
    contracting = sum(r["best_block_weighted_norm"] < 1 for r in rows)
    assert 120 <= contracting < 144, contracting  # the prediction is mostly right, not always
    # the scalar-channel theorem's hypothesis, checked on the Coq witness numbers
    a, b, tau = 0.9, 0.05, 0.3
    m = np.array([[a, b], [tau, 1 - tau]])
    assert abs(a) + abs(b) < 1 and max(abs(np.linalg.eigvals(m))) < 1
    fresh = D.ema_extended_certificate(2, 4, 0, 0.05, 0.5)
    stored = next(
        r
        for r in rows
        if (r["d"], r["regions"], r["seed"], r["tau"]) == (2, 4, 0, 0.05)
        and abs(r["eta"] - fresh["eta"]) < 1e-9
    )
    assert abs(fresh["spectral_radius"] - stored["spectral_radius"]) < 1e-9


def test_perturbed_baillon_haddad_bound_holds_and_is_tight():
    """PerturbedBaillonHaddad.v: beta >= 1/(sqrt L + kappa/sqrt mu)^2 for
    DG = S + K.  Checked against the EXACT local cocoercivity constant at the
    fixed point in all 24 instances; tight to better than 94 % because the
    antisymmetric part is < 1 % of L -- which is why the measured beta is 1/L
    and the delay threshold eta_0 is 2/L."""
    import json

    art = ROOT / "artifacts" / "delay_general_softmax.json"
    rows = json.loads(art.read_text(encoding="utf-8"))["cocoercivity_bounds"]
    assert len(rows) == 24
    for r in rows:
        assert r["bound_holds"]
        assert 0.9 < r["tightness"] <= 1 + 1e-9
        assert r["kappa_local"] < 0.01 * r["L_local"]
        assert abs(r["beta_local_exact"] - r["one_over_L"]) < 0.02 * r["one_over_L"]
        assert 0 < r["mu_local"] < r["L_local"]
    fresh = D.cocoercivity_bound(6, 9, 3)
    stored = next(r for r in rows if (r["d"], r["regions"], r["seed"]) == (6, 9, 3))
    assert (
        abs(fresh["perturbed_baillon_haddad_bound"] - stored["perturbed_baillon_haddad_bound"])
        < 1e-9
    )


def test_shared_repertoire_breaks_symmetry_when_attention_exceeds_flattest_variance():
    """SharedRepertoireSymmetryBreaking.v, measured on 48 identical-bank instances.
    The symmetric equilibrium is a potential-game point (kappa = 0) and a saddle
    whenever w_partner > lambda_min(H); every saddle is Schur-unstable and (all but
    a marginal one) breaks symmetry under a 1e-6 perturbation, landing on an
    asymmetric fixed point (gradient ~ 1e-13); every non-saddle is stable and keeps
    the symmetry."""
    import json

    art = ROOT / "artifacts" / "delay_general_softmax.json"
    rows = json.loads(art.read_text(encoding="utf-8"))["symmetry_breaking"]
    assert len(rows) == 48
    assert all(r["kappa_at_symmetric_point"] < 1e-10 for r in rows)  # potential game
    saddles = [r for r in rows if r["saddle"]]
    assert 30 <= len(saddles) <= 46, len(saddles)
    for r in rows:
        if r["sufficient_condition_w_gt_lambda_min"]:
            assert r["saddle"]
        if r["saddle"]:
            assert r["spectral_radius_eta_0_02"] > 1
        else:
            assert r["spectral_radius_eta_0_02"] < 1 and r["final_asymmetry"] < 1e-2
        assert (
            r["final_gradient_norm"] < 1e-4
        )  # one slow escape (transverse -0.011) is still settling at 3e4 steps
    broke = sum(r["final_asymmetry"] > 1e-2 for r in saddles)
    assert broke >= len(saddles) - 1
    fresh = D.symmetry_breaking(2, 4, 0)
    stored = next(r for r in rows if (r["d"], r["regions"], r["seed"]) == (2, 4, 0))
    assert abs(fresh["lambda_min_transverse"] - stored["lambda_min_transverse"]) < 1e-9
    assert fresh["saddle"] and fresh["final_asymmetry"] > 1


def test_symmetry_breaking_is_a_supercritical_pitchfork_in_repertoire_strength():
    """Scanning the bank scale s of one identical-bank instance: the shared identity
    is stable above a critical strength (lambda_min(H) = w_partner) and breaks
    below it, continuously, with |p - e| ~ (-lambda_min(T))^k, k ~ 1/2.  Hot pairs
    differentiate, cold pairs conform.  The sign of lambda_min(T) decides
    asymmetry in every scanned point."""
    import json

    art = ROOT / "artifacts" / "delay_general_softmax.json"
    pf = json.loads(art.read_text(encoding="utf-8"))["pitchfork"]
    rows = pf["rows"]
    assert len(rows) == 25
    for t in rows:
        assert (t["asymmetry"] > 1e-2) == (t["lambda_min_transverse"] < 0)
        assert abs(t["attention_on_partner"] - 1 / (pf["regions"] + 1)) < 0.01
    # monotone: stronger repertoire -> more stable transverse mode
    tm = [t["lambda_min_transverse"] for t in rows]
    assert all(b > a for a, b in zip(tm, tm[1:], strict=False))
    assert 0.4 < pf["pitchfork_exponent"] < 0.7, pf["pitchfork_exponent"]
    assert pf["n_fit_points"] >= 3


def test_global_uniqueness_fails_in_the_satiated_game():
    """the fast-stability hypothesis asks for a UNIQUE, globally stable fast equilibrium.  In the satiated
    two-player softmax game that is false: 7 of the 24 generic instances have at
    least two stable fixed points reachable from random starts (and with identical
    banks the swap symmetry forces a mirror pair whenever the symmetric point is a
    saddle, SharedRepertoireSwapSymmetry.v).  Every closure of 2026-09-11 is local
    -- on a ball -- and unaffected; the paper's Teorema 1 row must say local."""
    import json

    art = ROOT / "artifacts" / "delay_general_softmax.json"
    rows = json.loads(art.read_text(encoding="utf-8"))["multistability"]
    assert len(rows) == 24
    multi = [r for r in rows if r["n_fixed_points_found"] > 1]
    assert 4 <= len(multi) <= 20, len(multi)
    assert all(min(r["distances_from_origin_fixed_point"]) > 1 for r in multi)
    fresh = D.multistability(2, 4, 0)
    assert fresh["n_fixed_points_found"] >= 2


def test_critical_temperature_is_the_smallest_singular_value_of_the_repertoire():
    """SharedIdentityCriticalTemperature.v: for a centered shared bank the shared
    identity is a saddle iff sigma_min(C) < T.  The predicted critical strength
    1/sigma_min(C) matches a bisection of the transverse operator to 1e-6 in
    twelve instances (d = 2, 3, 4, 6), the origin is an exact fixed point, and
    5 % below threshold the pair has already differentiated."""
    import json

    art = ROOT / "artifacts" / "delay_general_softmax.json"
    rows = json.loads(art.read_text(encoding="utf-8"))["critical_temperature"]
    assert len(rows) == 12
    for r in rows:
        assert (
            abs(r["predicted_critical_strength"] - r["bisected_critical_strength"])
            < 1e-6 * r["predicted_critical_strength"]
        )
        assert r["origin_gradient_norm"] < 1e-12
        assert r["asymmetry_at_0_95_critical"] > 0.1
        # universal amplitude: |p - e| = A sqrt(1 - (s/s_c)^2) with A ~ 2.0-2.1, i.e.
        # half-split a = |p - e|/2 obeys a^2 ~ 1 - sigma_min^2 / T^2, independent of d, R, bank
        assert 1.95 < r["asymmetry_at_0_95_critical"] / (1 - 0.95**2) ** 0.5 < 2.15
    fresh = D.critical_temperature(2, 4, 2)
    assert abs(fresh["sigma_min"] - rows[2]["sigma_min"]) < 1e-12


def test_paper_ratios_match_the_artifact():
    """The ratios the paper quotes in K.4/K.13/§5/§6.4 are recomputed from the
    artifact blocks, so the prose cannot drift from the JSON (the 2026-09-12 audit
    found three numbers with no artifact behind them; they now have one)."""
    import json

    art = json.loads(
        (ROOT / "artifacts" / "delay_general_softmax.json").read_text(encoding="utf-8")
    )
    nc = art["norm_comparison"]
    assert sum(r["euclidean_norm"] < 1 for r in nc) == 24  # "24 de 24"
    assert sum(r["block_small_gain"] < 1 for r in nc) == 4  # "4 de 24"
    own = [1 - r["eta"] * r["lambda_min_own_hessian_P"] for r in nc]
    assert 0.55 < min(own) and max(own) < 1  # "de 0.58 a 0.99"
    assert (
        all(r["spectral_radius"] < 1 for r in art["ema_extended"])
        and len(art["ema_extended"]) == 144
    )
    assert (
        sum(r["n_fixed_points_found"] > 1 for r in art["multistability"]) == 7
    )  # "siete de veinticuatro"
    sb = art["symmetry_breaking"]
    assert sum(r["saddle"] for r in sb) == 42 and len(sb) == 48
    ct, ua = art["critical_temperature"], art["universal_amplitude"]
    assert len(ct) + len(ua) == 36  # "universal en 36 instancias"
    amps = [r["asymmetry_at_0_95_critical"] / (1 - 0.95**2) ** 0.5 for r in ct] + [
        r["amplitude_at_0.95"] for r in ua
    ]
    assert 1.95 < min(amps) and max(amps) < 2.15
    obs = [r[f"amplitude_at_{f}"] for r in ua for f in (0.95, 0.90)]
    assert len(obs) == 48
    assert min(obs) >= 2.009 and max(obs) <= 2.127, (min(obs), max(obs))  # §5 "[2.009,2.127]"
    cb = art["cocoercivity_bounds"]
    assert min(r["tightness"] for r in cb) > 0.93  # "94–100 %"
    assert (
        max(r["antisymmetric_part_structural_residual"] for r in cb) < 1e-9
    )  # "K = ½(w_e^P − w_p^E)(I+epᵀ)"
    assert (
        max(abs(r["beta_local_exact"] / r["one_over_L"] - 1) for r in cb) < 0.02
    )  # "β = 1/L a 2 %"
    rb = art["random_block_survey"]
    assert (
        rb["large"]["symmetric_destabilized"] == 0 and rb["moderate"]["symmetric_destabilized"] == 0
    )
    assert rb["large"]["general_destabilized"] == 113  # "113 de 400"
    below = rb["large"]["below_margin_total"] + rb["moderate"]["below_margin_total"]
    below_bad = (
        rb["large"]["below_margin_destabilized"] + rb["moderate"]["below_margin_destabilized"]
    )
    above = rb["large"]["margin_1_to_1_25_total"] + rb["moderate"]["margin_1_to_1_25_total"]
    above_bad = (
        rb["large"]["margin_1_to_1_25_destabilized"]
        + rb["moderate"]["margin_1_to_1_25_destabilized"]
    )
    assert (below, below_bad, above, above_bad) == (288, 0, 119, 0)  # "0 de 288 … 0 de 119"
    mono = art["monotone_certificates"]
    assert (
        0.9 < min(r["eta_0_over_2beta"] for r in mono)
        and max(r["eta_0_over_2beta"] for r in mono) < 1.1
    )  # "η₀ = 2β a 10 %"


def test_jacobian_ball_and_closed_form_certificates():
    """JacobianBoundsOnBallGiveMonotoneCocoercive.v: with mu, L, kappa of DG bounded on
    the ball, beta = 1/(sqrt L + kappa/sqrt mu)^2 is a theorem (modulo the segment
    average), so beta is no longer sampled.  Two certificates per instance: sampled
    ball bounds (beta_link must lie below the sampled function-level beta; the
    continuity bound mu_ball >= mu(x_hat) - L_J rad must hold), and the closed-form
    one where nothing on the ball is sampled (L_DG <= 16 R_c^3, rad = mu / 2 L_DG):
    it holds in all 24 instances at eta = eta_0/2 except one, which closes at
    eta_0/4."""
    import json

    art = json.loads(
        (ROOT / "artifacts" / "delay_general_softmax.json").read_text(encoding="utf-8")
    )
    jb = art["jacobian_ball_certificates"]
    assert len(jb) == 24
    for r in jb:
        assert r["beta_link_below_sampled"]
        assert r["mu_ball_vs_continuity_bound"] >= 0
        assert (
            r["step_condition_eta_lt_2beta_link"]
            and r["residual_condition_holds"]
            and r["mu_beta_le_one"]
        )
        assert 0 < r["mu_ball"] <= r["mu_at_centre"] + 1e-12
    cf = art["closed_form_certificates"]
    assert len(cf) == 24 and all(r["certificate_holds"] for r in cf)
    assert sum(r["eta_fraction_of_eta_0"] == 0.5 for r in cf) >= 22
    assert all(r["ball_radius"] > 0 and r["mu_ball"] >= r["mu_centre"] / 2 - 1e-12 for r in cf)
    fresh = D.closed_form_ball_certificate(2, 4, 0)
    assert fresh["certificate_holds"] and fresh["eta_fraction_of_eta_0"] == 0.25


def test_jacobian_formula_matches_finite_differences():
    """The one hand-derived fact left in the the local fast-stability hypothesis chain is the Jacobian field
    DG of the explicit softmax game (blocks(): own covariance H = Cov_w(C, C) and
    cross w_e (I + (e - b) p^T)).  This pins it against a central finite difference
    of step() at random points -- not at the fixed point, where b = 0 hides the
    (e - b) p^T term -- in every dimension the instances use."""
    for d, r, seed in ((2, 4, 1), (3, 5, 2), (4, 7, 0), (6, 9, 3)):
        cp, ce = D.make_banks(d, r, seed)
        rng = np.random.default_rng(seed + 9)
        eta = 0.3
        for _ in range(3):
            x = rng.normal(size=2 * d) * 0.7
            a, b = D.blocks(x, cp, ce, d, eta)
            j = a + b
            h = 1e-6
            num = np.zeros((2 * d, 2 * d))
            for k in range(2 * d):
                dx = np.zeros(2 * d)
                dx[k] = h
                xp, xm = x + dx, x - dx
                fp = np.concatenate(D.step(xp[:d], xp[d:], xp[d:], xp[:d], cp, ce, eta))
                fm = np.concatenate(D.step(xm[:d], xm[d:], xm[d:], xm[:d], cp, ce, eta))
                num[:, k] = (fp - fm) / (2 * h)
            assert np.abs(num - j).max() < 1e-6 * max(1.0, np.abs(j).max()), (d, r, seed)


def test_goal_freedom_times_continuation_margin_is_the_step():
    """GoalFreedomMeetsContinuation.v: the susceptibility of the joint equilibrium to a
    constant push is at most 1/mu (theorem), 1/mu = eta/(1 - rho_slow) for the
    symmetric Jacobian, and a push along the slow mode SATURATES it: chi mu = 1 to
    0.5 % in 24/24.  So gamma_max (1 - |lambda|_slow) = eta: the two freedoms are
    tied by the step inside the game.  A push on one player alone stays below the
    bound and moves the other player by at most 0.22/mu."""
    import json

    rows = json.loads(
        (ROOT / "artifacts" / "delay_general_softmax.json").read_text(encoding="utf-8")
    )["susceptibility"]
    assert len(rows) == 24
    for r in rows:
        assert r["chi_random_max"] * r["mu"] <= 1 + 1e-3
        assert r["chi_E_random_max"] * r["mu"] <= 0.25
        assert abs(r["one_over_mu"] / r["eta_over_one_minus_rho_slow"] - 1) < 1e-3
        assert 0.995 < r["chi_slow_mode_times_mu"] < 1.005
    fresh = D.susceptibility(2, 4, 0)
    stored = rows[0]
    assert abs(fresh["chi_slow_mode_times_mu"] - stored["chi_slow_mode_times_mu"]) < 1e-9


def test_rotation_costs_goal_freedom_and_buys_no_continuation():
    """GoalFreedomMeetsContinuation.v (RedQueen): adding theta * K antisymmetric to
    the Jacobian leaves mu unchanged (rotation_keeps_the_margin) and lowers the
    maximal susceptibility strictly below 1/mu for theta > 0, monotonically, with
    the isotropic law 1/sqrt(1 + (theta/mu)^2) as lower envelope."""
    import json

    blocks_ = json.loads(
        (ROOT / "artifacts" / "delay_general_softmax.json").read_text(encoding="utf-8")
    )["rotation_costs_freedom"]
    assert len(blocks_) == 4
    for b in blocks_:
        rows = b["rows"]
        assert abs(rows[0]["chi_max_times_mu"] - 1) < 1e-3  # kappa ~ 1 % already costs 1e-5
        vals = [r["chi_max_times_mu"] for r in rows]
        assert all(
            y < x for x, y in zip(vals, vals[1:], strict=False)
        )  # strictly decreasing in theta
        assert all(abs(r["mu_ratio"] - 1) < 1e-6 for r in rows)  # margin untouched
        assert all(
            r["chi_max_times_mu"] >= r["isotropic_envelope"] for r in rows if r["theta"] > 0
        )  # the game has kappa ~ 1 % of its own
        assert rows[-1]["chi_max_times_mu"] < 0.4
    fresh = D.rotation_costs_freedom(2, 4, 1)
    assert (
        abs(fresh["rows"][-1]["chi_max_times_mu"] - blocks_[0]["rows"][-1]["chi_max_times_mu"])
        < 1e-9
    )


def test_susceptibility_bracket_holds_and_the_paper_quotes_it():
    """SusceptibilityRotationBracket.v, measured: 1/sqrt(1+r^2) <= chi mu <= 1 on every
    instance, |DG v|^2 = mu^2|v|^2 + |Av|^2 on the slow mode, and the range the paper
    quotes for Observacion 25 (0,9996 to 1, r < 0,1) is the artifact's."""
    import json

    rows = json.loads(
        (ROOT / "artifacts" / "delay_general_softmax.json").read_text(encoding="utf-8")
    )["susceptibility_bracket"]
    assert len(rows) == 24
    for row in rows:
        assert row["lower_end"] - 1e-12 <= row["chi_times_mu"] <= 1 + 1e-12
        assert row["pythagoras_residual"] < 1e-12
    assert min(r["chi_times_mu"] for r in rows) >= 0.9996
    assert max(r["r_rotation_on_slow_mode"] for r in rows) < 0.1
    fresh = D.susceptibility_bracket(2, 4, 4)
    stored = next(r for r in rows if (r["d"], r["regions"], r["seed"]) == (2, 4, 4))
    assert abs(fresh["chi_times_mu"] - stored["chi_times_mu"]) < 1e-9
    paper = (ROOT / "manuscript" / "paper.md").read_text(encoding="utf-8")
    assert "entre $0{,}9996$ y $1$, con $r_G<0{,}1$" in paper
    # the asymptotic margin agrees with eta m_G to 4e-4, and the environment's own response (the
    # slope of section 3.2) stays between 0,012/m_G and 0,21/m_G (2026-11-25: Observacion 25 had
    # read the joint susceptibility as that slope)
    sus = json.loads(
        (ROOT / "artifacts" / "delay_general_softmax.json").read_text(encoding="utf-8")
    )["susceptibility"]
    assert max(abs(x["eta_over_one_minus_rho_slow"] * x["mu"] - 1) for x in sus) < 4e-4
    env = [x["chi_E_random_max"] * x["mu"] for x in sus]
    assert 0.012 <= min(env) and max(env) <= 0.215
    assert "coincide con $\\eta m_G$ hasta $4\\cdot10^{-4}$" in paper
    assert "entre $0{,}012/m_G$ y $0{,}21/m_G$" in paper
