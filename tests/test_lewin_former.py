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
    m = make(lam=2.0, mu=0.1)
    r = m.run(nsteps=200)
    assert r.lambda_mag > 1.0
    assert r.phase == "leadership"


def test_trichotomy_monotone_in_lambda_prime():
    # measured |lambda| rises monotonically with lambda' at fixed mu'
    vals = []
    for lam in (1.0, 1.5, 2.0):
        r = make(lam=lam, mu=0.5).run(nsteps=150)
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
def test_gamma_equals_lambda():
    r = make().run(nsteps=150)
    assert pytest.approx(r.gamma_hat) == r.lambda_mag


def test_gamma_hat_is_bounded():
    r = make(lam=2.5, mu=0.0).run(nsteps=150)
    assert 0.0 <= r.gamma_hat <= 2.5 + 1e-3
