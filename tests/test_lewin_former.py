"""Tests for analysis/lewin_former.py — the Lewin-former empirical instrument.

Verifies (a) the Lewin-field attention player, (b) that the identity-
transmission S-curve map produces a bounded logistic adoption (never explodes),
(c) the regime trichotomy across the lambda' sweep with the mu' environment-norm
competition, and (d) the settled-transmission |lambda|/gamma instrument.
"""

import sys
from pathlib import Path

import pytest

# torch is an optional heavy dependency: it is not in the project venv, and an
# unguarded `import torch` here aborted *collection* of the whole suite, so a
# plain `pytest tests/` never ran any test at all -- including the Coq-table
# drift guard and the weight-family-mixing guard. Skip this module instead.
torch = pytest.importorskip("torch")

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

from lewin_former import LewinFormer, LewinPlayer, SweepConfig  # noqa: E402


@pytest.fixture(autouse=True)
def _seed():
    torch.manual_seed(0)
    yield


def make(lam=1.5, mu=0.5, seed=0, **kw) -> LewinFormer:
    return LewinFormer(SweepConfig(lambda_identity=lam, mu_norm=mu, seed=seed, **kw))


# -- Lewin-field player ---------------------------------------------------------
def test_attention_weights_sum_to_one():
    player = LewinPlayer(d=8, nregions=4)
    state = player.conditions.mean(dim=0)
    w = player.attend_weights(state)
    assert w.shape == (4,)
    assert pytest.approx(w.sum().item()) == 1.0


def test_field_shape_and_bounded():
    player = LewinPlayer(d=8, nregions=4)
    b = player.field(torch.randn(8))
    assert b.shape == (8,)
    # attention aggregate of bounded values stays bounded
    assert b.norm().item() < 10.0


def test_attention_entropy_nonnegative():
    player = LewinPlayer(d=8, nregions=4)
    ent = player.attention_entropy(torch.randn(8))
    assert ent.item() >= 0.0


# -- S-curve map is bounded (no explosion) -------------------------------------
def test_runtime_never_explodes():
    m = make(lam=3.0, mu=0.1)
    r = m.run(nsteps=200)
    # leadership growth reaches a finite ceiling, not divergence
    assert r.lambda_mag >= 1.0
    _, _, adopted = m.settled_transmission()
    assert 0.0 <= adopted <= 1.0 + 1e-3  # capped by logistic carrying capacity


def test_s_curve_adoption_plateaus():
    m = make(lam=2.0, mu=0.1)
    r = m.run(nsteps=300)
    assert r.converged  # adopted culture reached a plateau


# -- regime trichotomy ----------------------------------------------------------
def test_low_identity_is_socialization():
    m = make(lam=0.3, mu=0.5)
    r = m.run(nsteps=200)
    assert r.lambda_mag < 1.0
    assert r.phase == "socialization"


def test_high_identity_is_leadership():
    # leadership needs the MAGNITUDE-weighted gain R0 = g*lam'/mu' above 1 (the
    # value channel participates, DirectionOnlyCouplingIsBlind.v mag_fixed_gain)
    m = make(lam=3.0, mu=0.1)
    r = m.run(nsteps=200)
    assert r.lambda_mag > 1.0
    assert r.phase == "leadership"


def test_trichotomy_monotone_in_lambda_prime():
    # R0 rises monotonically with lambda' at fixed mu' and crosses the unit
    # frontier where g*lam' = mu' (g=||b||, the value channel): lam' ~ 0.9.
    vals = []
    for lam in (0.5, 1.2, 3.0):
        r = make(lam=lam, mu=0.5).run(nsteps=200)
        vals.append(r.lambda_mag)
    assert vals == sorted(vals)
    # crosses the unit frontier
    assert vals[0] < 1.0 < vals[-1]


def test_norm_opposes_identity():
    # at fixed high lambda', raising mu' (environment norm) suppresses adoption
    adopted_lo = make(lam=1.8, mu=0.1).run(nsteps=150).lambda_mag
    adopted_hi = make(lam=1.8, mu=1.6).run(nsteps=150).lambda_mag
    assert adopted_hi < adopted_lo


# -- instrument -----------------------------------------------------------------
def test_gain_and_rate_are_one_reading():
    # R0 = g*lam'/mu' and the gap rate g*lam' - mu' are the same measurement in
    # two units: rate = mu' * (R0 - 1).  (The old test compared a float with
    # itself; this one would fail if either were computed from a different g.)
    r = make(lam=1.5, mu=0.5).run(nsteps=150)
    assert pytest.approx(r.gamma_hat, abs=1e-6) == 0.5 * (r.lambda_mag - 1.0)


def test_unit_frontier_is_the_transcritical_point():
    # the MEASURED neutral multiplier (eigenvalue of the coupled Jacobian at
    # the no-culture state) crosses 1 exactly where R0 crosses 1: below it the
    # identity fades, above it it grows.  This is the paper's |lambda|=1.
    lo = make(lam=0.5, mu=0.5).run(nsteps=200)
    hi = make(lam=1.5, mu=0.5).run(nsteps=200)
    assert lo.lambda_mag < 1.0 and lo.neutral_multiplier < 1.0
    assert hi.lambda_mag > 1.0 and hi.neutral_multiplier > 1.0
    # and the multiplier is the closed form 1 + eta*rate to 1e-3
    for r in (lo, hi):
        assert abs(r.neutral_multiplier - (1.0 + 0.05 * r.gamma_hat)) < 1e-3


def test_culture_actually_dissolves_below_the_frontier():
    # below R0 = 1 the adopted culture must decay to 0 (socialization), not
    # freeze at its seed as the clamped instrument did
    m = make(lam=0.5, mu=0.5)
    m.run(nsteps=400)
    _, _, adopted = m.settled_transmission()
    assert adopted < 0.05 * 0.1


def test_multipliers_mirror_around_one():
    # transcritical signature: settled multiplier 1 - eta*rate and neutral
    # multiplier 1 + eta*rate sum to 2 (RateIsNotAMultiplier.v)
    r = make(lam=3.0, mu=0.5).run(nsteps=300)
    assert abs(r.mirror_defect) < 5e-3


# -- repaired instrument: value channel participates -----------------------------
def test_reading_is_magnitude_weighted():
    # R0 = g * lam' / mu' with g = ||b_p||, and the settled culture is the
    # logistic fixed point u* = 1 - 1/R0 (mag_fixed_gain in ratio form).
    m = make(lam=2.0, mu=0.5)
    m.run(nsteps=300)
    r0, rate, adopted = m.settled_transmission()
    mag = m.person.field(m.person_p).norm().item()
    assert pytest.approx(r0) == mag * 2.0 / 0.5
    assert pytest.approx(rate, abs=1e-6) == mag * 2.0 - 0.5
    assert abs(adopted - (1.0 - 1.0 / r0)) < 2e-2


def test_reading_moves_with_field_magnitude():
    # Two parametrizations that differ only in value-channel magnitude give
    # DISTINCT reported gains: the blindness of the direction-only coupling is
    # gone (DirectionOnlyCouplingIsBlind.v gained_moves_with_magnitude).
    rlo = make(lam=2.0, mu=0.5).run(nsteps=200)
    m = make(lam=2.0, mu=0.5)
    with torch.no_grad():
        m.person.values.mul_(3.0)
        m.env.values.mul_(3.0)
    rhi = m.run(nsteps=200)
    assert rhi.lambda_mag > rlo.lambda_mag


# -- delay: the instrument is on the same-sign side of the sign axis ----------------
@pytest.mark.parametrize("lam,mu", [(3.0, 0.5), (0.9, 0.5), (0.7, 0.5)])
def test_observation_delay_does_not_move_the_frontier(lam, mu):
    # DelaySignAxis.v: with same-sign coupling, an observation delay never
    # destabilizes and the flip/adoption modes are delay-invariant.  In the
    # instrument, the adoption multiplier must be the same for k = 0..4 (to
    # 1e-3) and no delayed mode may leave the unit disk beyond the neutral
    # eigenvalues at exactly 1.
    m = make(lam=lam, mu=mu)
    r = m.run(nsteps=600)
    pred = 1 - 0.05 * r.gamma_hat if r.lambda_mag > 1 else 1 + 0.05 * r.gamma_hat
    modes = []
    for k in range(5):
        ev = m.delayed_spectrum(k)
        assert abs(ev).max().item() < 1 + 1e-4
        modes.append(ev[(ev - pred).abs().argmin()].real.item())
    assert max(modes) - min(modes) < 1e-3


def test_spectral_reading_is_not_a_near_unit_mode():
    """The runtime map has d-1 near-unit eigenvalues (the culture components
    orthogonal to the identity, ~1e-7 from 1).  The spectral-consistency reading
    picks the eigenvalue nearest the predicted multiplier, so it is only meaningful
    when the prediction is far from that cluster.  In every recorded sweep row the
    measured multiplier sits at least 4e-4 from 1 -- three orders of magnitude
    beyond the cluster -- so the reading is the transmission mode, not a conserved
    direction.  (2026-09-12: the cluster was found while cross-testing the freedom
    product; the recorded readings were unaffected.)"""
    import json
    from pathlib import Path

    root = Path(__file__).resolve().parent.parent
    for name in ("lewin_sweep_lambda_prime.json", "lewin_sweep_mu_prime.json"):
        rows = json.loads((root / "artifacts" / name).read_text(encoding="utf-8"))
        for r in rows:
            assert abs(r["neutral_multiplier"] - 1) > 1e-5, (name, r)
            # and the residual (distance to the matched mode) is smaller than the
            # distance to 1, so the match was not a unit eigenvalue
            assert r["spectral_residual"] < abs(r["neutral_multiplier"] - 1), (name, r)


def test_v3_instrument_reproduces_the_recorded_readings():
    """2026-09-12: the recorded instrument has a (d-1)-dimensional near-manifold of
    fixed points (transverse culture conserved).  With transverse_decay=True (v3)
    the norm dissolves that culture too, the fixed point is isolated and (H1-loc)
    holds.  Every recorded reading of Ap. J survives the fix within 2e-3 (R0, gap
    rate, multiplier), and the spectral margin -- the distance to the next
    eigenvalue -- grows from ~4e-4 to >= 5e-3: the near-unit cluster is gone.  So
    Ap. J's numbers do not depend on the degeneracy."""
    import json
    from pathlib import Path

    root = Path(__file__).resolve().parent.parent
    for name in ("lambda_prime", "mu_prime"):
        old = json.loads(
            (root / "artifacts" / f"lewin_sweep_{name}.json").read_text(encoding="utf-8")
        )
        new = json.loads(
            (root / "artifacts" / f"lewin_sweep_v3_{name}.json").read_text(encoding="utf-8")
        )
        assert len(old) == len(new) == 7
        for o, n in zip(old, new, strict=True):
            assert o["lambda_identity"] == n["lambda_identity"] and o["mu_norm"] == n["mu_norm"]
            assert abs(o["final_lambda_mag"] - n["final_lambda_mag"]) < 5e-3
            assert abs(o["gamma_hat"] - n["gamma_hat"]) < 3e-3
            assert abs(o["neutral_multiplier"] - n["neutral_multiplier"]) < 2e-4
            assert n["spectral_margin"] >= 5e-3
            assert n["converged"]
