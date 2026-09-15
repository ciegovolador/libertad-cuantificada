"""The reading of the repaired instrument must be a point of the measured
spectrum of the coupled map — PLAN-FALSABILIDAD.md, open question 2.

GapObservableClosesTheTwoFreedoms.v proves (linear 2x2) that whenever the gap
has a rate of its own, that rate annihilates the characteristic polynomial of
the coupled map: gamma IS an eigenvalue, and no measurement of gamma can fall
outside the spectrum (``no_gap_rate_outside_the_spectrum``).  That makes the
instrument checkable without any external system: measure gamma-hat from the
adoption fixed point, measure the spectrum of the Jacobian of the SAME map,
and see whether they agree.

Verdict declared a priori (per the rule closing PLAN-FALSABILIDAD.md):

* The instrument reads gamma-hat = g*lambda'*adopt* = g*lambda' - mu' from the
  logistic's nonzero fixed point.  Linearizing the logistic at that point gives
  the multiplier 1 - eta*gamma-hat along P's identity direction, so the
  prediction is that ``1 - eta*gamma_hat`` is an eigenvalue of the measured
  Jacobian.  The map is not block-triangular (E's culture pulls P back with
  gain eta*mu', and the identity direction depends on p), so the match is
  exact only up to a cross-coupling term that vanishes with mu'.
* Scope: the identification is meaningful only where the adoption eigenvalue
  separates from the identity-drift cluster at 1 - eta*mu', i.e. where gamma-hat
  and mu' are apart (established culture, small norm).  In the collapsed regime
  (adopt* = 0) the clamp makes the adoption multiplier exactly 1 and the reading
  0, which is consistent but vacuous — that regime is not asserted here.
* Negative control: the blind, direction-only instrument would read
  lambda' - mu' for the same field (DirectionOnlyCouplingIsBlind.v).  Its
  prediction must MISS the measured spectrum by a wide margin, or this test
  could not tell the repaired instrument from the broken one.
"""

import sys
from pathlib import Path

import pytest

torch = pytest.importorskip("torch")

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

from lewin_former import LewinFormer, SweepConfig  # noqa: E402

ESTABLISHED = [(2.0, 0.1), (2.5, 0.1), (3.0, 0.1), (2.0, 0.05)]


@pytest.fixture(autouse=True)
def _seed():
    torch.manual_seed(0)
    yield


def settle(lam: float, mu: float) -> tuple[LewinFormer, SweepConfig]:
    cfg = SweepConfig(lambda_identity=lam, mu_norm=mu, seed=0)
    m = LewinFormer(cfg)
    r = m.run(nsteps=300)
    assert r.converged, "the reading is only defined at a settled adoption"
    return m, cfg


def spectrum_residuals(m: LewinFormer, eta: float, gamma: float) -> tuple[float, float]:
    """Distance from the predicted multiplier to the nearest and to the second
    nearest measured eigenvalue."""
    ev = torch.linalg.eigvals(m.coupled_jacobian())
    d = (ev - (1.0 - eta * gamma)).abs().sort().values
    return d[0].item(), d[1].item()


@pytest.mark.parametrize("lam,mu", ESTABLISHED)
def test_gamma_hat_is_a_coupled_eigenvalue(lam, mu):
    m, cfg = settle(lam, mu)
    gamma = m.gamma_hat()
    assert gamma > 0.0
    nearest, second = spectrum_residuals(m, cfg.eta, gamma)
    # lands on the spectrum: residual is the cross-coupling term, O(eta*mu')
    assert nearest < 1e-3
    # and the identification is unambiguous: the next eigenvalue is far
    assert second / nearest > 20.0
    # and it is not the trivial multiplier 1 of the untouched directions
    assert cfg.eta * gamma > 10.0 * nearest


@pytest.mark.parametrize("lam,mu", ESTABLISHED)
def test_blind_reading_misses_the_spectrum(lam, mu):
    # negative control: the direction-only instrument reads lambda' - mu'
    # regardless of the field (mag_fixed_gain); that reading is NOT a point of
    # the measured spectrum, so the test discriminates the two instruments.
    m, cfg = settle(lam, mu)
    repaired, _ = spectrum_residuals(m, cfg.eta, m.gamma_hat())
    blind, _ = spectrum_residuals(m, cfg.eta, lam - mu)
    assert blind > 1e-2
    assert blind / repaired > 20.0


@pytest.mark.parametrize("lam,mu", ESTABLISHED)
def test_gap_functional_is_a_left_eigenvector(lam, mu):
    # direct instantiation of gap_autonomous_iff_left_eigen: the gradient of the
    # gap observable h satisfies h J ~ (1 - eta*gamma) h.  First-order in the
    # cross-coupling (an eigenvector residual), so looser than the eigenvalue.
    m, cfg = settle(lam, mu)
    jac = m.coupled_jacobian()
    h = m.gap_functional()
    pred = 1.0 - cfg.eta * m.gamma_hat()
    assert ((h @ jac - pred * h).norm() / h.norm()).item() < 1e-2


def test_residual_is_the_cross_coupling():
    # the a-priori mechanism for the mismatch is E's pull on P with gain
    # eta*mu'; the residual must shrink with mu' at fixed lambda'.
    residuals = []
    for mu in (0.5, 0.1, 0.05):
        m, cfg = settle(2.0, mu)
        nearest, _ = spectrum_residuals(m, cfg.eta, m.gamma_hat())
        residuals.append(nearest)
    assert residuals[0] > residuals[1] > residuals[2]


def test_residual_is_linear_in_the_step():
    # the multiplier residual is eta * (rate deviation): halving eta halves it,
    # so the rate-level deviation |Delta gamma| = residual/eta is a property of
    # the dynamics, not of the discretization (Apéndice J, "desvío de tasa").
    rates = []
    for eta in (0.1, 0.05, 0.025):
        torch.manual_seed(0)
        cfg = SweepConfig(lambda_identity=3.0, mu_norm=0.1, seed=0, eta=eta)
        m = LewinFormer(cfg)
        m.run(nsteps=int(300 * 0.05 / eta))
        nearest, _ = spectrum_residuals(m, eta, m.gamma_hat())
        rates.append(nearest / eta)
    assert max(rates) / min(rates) < 1.05


@pytest.mark.parametrize("seed", range(6))
def test_reading_lands_on_the_spectrum_across_seeds(seed):
    # the field magnitude g varies ~0.5-1.2 across training seeds, so the
    # reading varies ~1.4-3.5; it must land on the spectrum for every seed,
    # and the blind reading must miss it (except that when g ~ 1 the two
    # readings coincide, which is why the blind margin is only required to be
    # 20x, not 300x).
    torch.manual_seed(seed)
    cfg = SweepConfig(lambda_identity=3.0, mu_norm=0.1, seed=seed)
    m = LewinFormer(cfg)
    m.run(nsteps=500)
    gamma = m.gamma_hat()
    assert gamma > 0.0
    nearest, second = spectrum_residuals(m, cfg.eta, gamma)
    blind, _ = spectrum_residuals(m, cfg.eta, 3.0 - 0.1)
    # rate deviation |Delta gamma| / gamma = nearest / (eta * gamma) under 3 %
    assert nearest / (cfg.eta * gamma) < 0.03
    assert second / nearest > 50.0
    assert blind / nearest > 20.0
