"""Lewin-former: two-player adversarial attention loop with EMA teachers.

Implements ROADMAP.md section 1 — the project's highest-priority empirical
item, never built until now:

    Two nn.Module (P and E), alternating adversarial loop, two EMA teachers.
    Metrics: ||Delta p|| -> 0 (distance to equilibrium), attention entropy
    (field differentiation), student-teacher divergence per side, and gamma-hat
    (regime). Experiments: sweep lambda'/mu' to reproduce socialization vs.
    leadership.

Framework mapping (NUCLEO.md + paper):
    - Each player is a Lewin field-of-attention agent. Its instantaneous
      behavior is  b = (V*N)/C  realized as softmax attention:
          alpha_i  = (W_q p)^T (W_k e_i)          need x condition
          w_i      = softmax(alpha_i / T)          Gibbs weights over regions
          b        = sum_i w_i (W_v e_i)           aggregate of values
      Runtime locomotion:  p_{t+1} = p_t + eta * b_t   (pure attention map).
    - P and E each have private parameters and a region bank; their behaviors
      b^P, b^E are the two sides of the coupled identity-transmission game.
    - lambda' is the IDENTITY: how strongly P's identity is transmitted into the
      surrounding culture / environment u' (E); mu' is the environment NORM:
      both how strongly E's established culture pulls P (the socializing force)
      and how actively E's norm dissolves the adopted identity.
    - Leadership = P's identity transmits into E and SATURATES in a bounded
      logistic S-curve (a finite carrying capacity) -- the growth is NOT an
      explosion.  Culture is established iff g*lambda' > mu' with g = ||b_P||
      the field magnitude: the dimensionless gain R0 = g*lambda'/mu' > 1.
    - Socialization = the identity fades: R0 < 1, E's adopted culture
      dissolves to 0 and P is absorbed into E's norm.
    - The measured |lambda| is the continuation multiplier of P's identity in
      E's culture at the neutral state, 1 + eta*(g*lambda' - mu'), an
      eigenvalue of the coupled Jacobian; it crosses the unit circle exactly at
      R0 = 1 (transcritical), which is the paper's |lambda| = 1 frontier.  The
      gap RATE g*lambda' - mu' is what §4.4's theorem constrains (its
      multipliers 1 -+ eta*rate are coupled eigenvalues); gamma = u'(v) itself
      is not measured here (v is never varied).

Runs on CPU, torch-only, no external training dependency.
"""

from __future__ import annotations

from collections.abc import Sequence
from dataclasses import dataclass, field

import torch
import torch.nn as nn
import torch.nn.functional as F

# ---------------------------------------------------------------------------
# Single Lewin-field player
# ---------------------------------------------------------------------------


class LewinPlayer(nn.Module):
    """A field-of-attention agent (person P or environment E)."""

    def __init__(
        self,
        d: int = 16,
        nregions: int = 8,
        temp: float = 2.0,
        init_w: float = 0.6,
        seed: int | None = None,
    ) -> None:
        super().__init__()
        self.d = d
        self.nregions = nregions
        self.temp = temp
        if seed is not None:
            torch.manual_seed(seed)
        self.Wq = nn.Linear(d, d, bias=False)
        self.Wk = nn.Linear(d, d, bias=False)
        self.Wv = nn.Linear(d, d, bias=False)
        self.conditions = nn.Parameter(torch.randn(nregions, d) * init_w)
        self.values = nn.Parameter(torch.randn(nregions, d) * init_w)
        self.reset_parameters(init_w)

    def reset_parameters(self, init_w: float = 0.6) -> None:
        with torch.no_grad():
            for m in (self.Wq, self.Wk, self.Wv):
                m.weight.mul_(init_w)

    def attend_weights(self, p: torch.Tensor) -> torch.Tensor:
        """Softmax weights w_i over the region bank as a function of state p."""
        q = self.Wq(p)
        k = self.Wk(self.conditions)
        return F.softmax(k @ q / self.temp, dim=0)

    def field(self, p: torch.Tensor) -> torch.Tensor:
        """Instantaneous behavior b = (V*N)/C (attention aggregate of values)."""
        w = self.attend_weights(p)
        return w @ self.values

    def attention_entropy(self, p: torch.Tensor) -> torch.Tensor:
        w = torch.clamp(self.attend_weights(p), min=1e-9)
        return -(w * w.log()).sum()


# ---------------------------------------------------------------------------
# The coupled two-player system
# ---------------------------------------------------------------------------


@dataclass
class SweepConfig:
    d: int = 16
    nregions: int = 8
    temp: float = 2.0
    eta: float = 0.05  # runtime step for the attention map
    tau: float = 0.05  # EMA teacher rate
    nepochs: int = 300  # training epochs of self-distillation
    lr: float = 0.05  # optimizer learning rate
    lambda_identity: float = 1.0  # lambda': identity (identity transmission gain)
    mu_norm: float = 1.0  # mu': environment norm (adoption decay / pull)
    seed: int = 0
    # 2026-09-12: the recorded instrument (False) lets the culture components
    # orthogonal to P's identity persist untouched, so its fixed point is a
    # (d-1)-dimensional near-manifold (15 of 32 eigenvalues within 1e-7 of 1) and
    # (H1-loc) fails for it.  With True the norm mu' also dissolves that transverse
    # culture (e_perp' = (1 - eta mu') e_perp), the fixed point is isolated and the
    # spectral readings are made on a proper (H1-loc) object.  Off by default so
    # Ap. J's recorded numbers stay reproducible; the v3 sweep lives in
    # artifacts/lewin_sweep_v3_*.json.
    transverse_decay: bool = False


@dataclass
class RunResult:
    dp_norms: list[float]
    entropies: list[float]
    divergences: list[float]
    gamma_hat: float
    lambda_mag: float
    phase: str
    converged: bool
    config: SweepConfig = field(default_factory=lambda: SweepConfig())
    # value-channel magnitude g = ||b_p|| at the settled state: the reading is
    # g*lambda'*adopt ~ g*lambda' - mu' (mag_fixed_gain)
    field_mag: float = float("nan")
    # measured continuation multiplier at the neutral state (eigenvalue of the
    # coupled Jacobian nearest 1 + eta*rate) and its mirror defect against the
    # settled-state multiplier: (lambda_0 + lambda_*) - 2 (RateIsNotAMultiplier.v)
    neutral_multiplier: float = float("nan")
    mirror_defect: float = float("nan")
    # spectral consistency (GapObservableClosesTheTwoFreedoms.v): distance from
    # the predicted multiplier 1 - eta*gamma to the nearest eigenvalue of the
    # measured coupled Jacobian, and to the second nearest (identification margin)
    spectral_residual: float = float("nan")
    spectral_margin: float = float("nan")


class LewinFormer(nn.Module):
    """Coupled person <-> environment adversarial game with EMA teachers.

    lambda' is the IDENTITY of the person: how strongly the person's identity
    is transmitted into the surrounding culture/environment u' (E); mu' is the
    environment norm, how strongly E's established culture pushes back into P.
    These are the paper's transmission and dissolution rates (lambda_cult, mu_cult,
    §4.6), NOT the slow-copy rigidities lambda', mu' of §2.2, which this sweep holds
    fixed: the names collide, the objects do not (2026-11-12, essence pass).

    Leadership is the regime where P's identity ASYMPTOTICALLY TRANSMITS into E
    and saturates in an S-curve (a finite carrying capacity) -- the growth is
    bounded, NOT an explosion.  Socialization is the regime where P's identity
    dissolves into E (transmission below threshold, identity fades into the
    environment's absorbing norm).  The runtime map is therefore globally
    BOUNDED (logistic saturating locomotion), so it can never diverge; the
    measured |lambda|/gamma is the identity-transmissibility loop gain, whose
    unit crossing marks the socialization <-> leadership frontier.
    """

    def __init__(self, cfg: SweepConfig):
        super().__init__()
        self.cfg = cfg
        self.person = LewinPlayer(d=cfg.d, nregions=cfg.nregions, temp=cfg.temp, seed=cfg.seed)
        self.env = LewinPlayer(d=cfg.d, nregions=cfg.nregions, temp=cfg.temp, seed=cfg.seed + 1)
        # runtime state of P (identity) and E (culture); set by run()
        self.person_p: torch.Tensor = torch.zeros(cfg.d)
        self.env_p: torch.Tensor = torch.zeros(cfg.d)
        self._trained_p: torch.Tensor = torch.zeros(cfg.d)
        self._trained_e: torch.Tensor = torch.zeros(cfg.d)

    # -- runtime coupled attention map ------------------------------------------
    def runtime_state(self, p: torch.Tensor, e: torch.Tensor) -> torch.Tensor:
        """One runtime step of the identity-transmission S-curve map.

        p is the person's identity vector; e is the culture/adoption state of
        the environment (how much of the identity E has embodied).

            b_p  = P.field(p)                P's own identity action
            g    = ||b_p||                   field magnitude (where W_v lives)
            id_p = b_p normalized            P's identity direction
            u_e  = e projected on id_p       current adopted culture

        Leadership = P transmits its identity into E's culture and it saturates
        in a LOGISTIC S-curve (Verhulst ceiling cap), reaching a nonzero limit --
        growth is bounded, not an explosion.  Socialization = the identity
        fades: the environment norm mu' actively dissolves the adopted identity,
        so it collapses to 0 and P is pulled into E's absorbing norm.

            d(u_e)/dt = lambda'*g*u_e*(1 - u_e/cap)  -  mu'*u_e
                      = u_e*( g*lambda' - mu'  -  g*lambda'*u_e/cap )
            fixed point  u_e* = cap*(1 - mu'/(g*lambda'))   (positive iff g*lambda' > mu')

        The culture is established iff the identity beats the norm weighted by
        the field magnitude, g*lambda' > mu' -- a transcritical bifurcation at
        the RATIO R0 := g*lambda'/mu' = 1.  The gap rate g*lambda' - mu' is the
        slope at the neutral state u=0 (and its negative at u*), so the two
        Euler multipliers 1 +- eta*(g*lambda'-mu') mirror around 1
        (RateIsNotAMultiplier.v).
        The magnitude g = ||b_p|| is where W_v lives, so the reading now moves
        with the value channel; with the direction-only coupling (g forced to 1)
        the reading degenerates to lambda' - mu' regardless of the field
        (DirectionOnlyCouplingIsBlind.v: mag_fixed_gain).  The unit crossing of
        that gain is the socialization <-> leadership frontier.
        """
        cap = 1.0
        b_p = self.person.field(p)
        mag = b_p.norm().clamp(min=1e-6)
        id_p = b_p / mag
        # signed culture magnitude along the identity direction
        u_e = (e * id_p).sum()
        # logistic S-curve adoption with decay; bounded on [0, cap]
        adopt = u_e.clamp(min=0.0)
        sat = (1.0 - (adopt / cap)).clamp(min=0.0)
        # transmission: P's identity feeds culture logistically, but the
        # environment-NORM mu' actively dissolves the adopted identity
        # (competition identity vs norm).  Fixed point: adopt* = 1 - mu'/(g*lam')
        # (positive iff g*lam' > mu'); the identity must beat the norm, weighted
        # by the field magnitude g=||b_p|| -- the value channel now participates.
        d_adopt = self.cfg.lambda_identity * mag * adopt * sat - self.cfg.mu_norm * adopt
        # NOT clamped: when the norm wins (g*lam' < mu') the adopted culture
        # must actually dissolve toward 0 (socialization), and the neutral
        # state u=0 is then stable with multiplier 1 + eta*(g*lam' - mu') < 1.
        # The earlier clamp froze u at its seed instead, which made the
        # collapsed regime unmeasurable (RateIsNotAMultiplier.v).
        du = d_adopt * id_p
        if self.cfg.transverse_decay:
            # the norm dissolves the culture that is not P's identity: no conserved
            # transverse directions, an isolated fixed point (v3 instrument)
            du = du - self.cfg.mu_norm * (e - u_e * id_p)
        # environment-norm: E's established culture pulls P back (socializing force)
        dp = self.cfg.mu_norm * (e - p)
        p_new = p + self.cfg.eta * (b_p + dp)
        e_new = e + self.cfg.eta * du
        return torch.cat([p_new, e_new])

    def coupled_field(self, state: torch.Tensor) -> torch.Tensor:
        """The full runtime map as a function of the joint state (P,E)."""
        half = state.shape[0] // 2
        p = state[:half]
        e = state[half:]
        return self.runtime_state(p, e)

    def step_runtime(self) -> None:
        with torch.no_grad():
            state = torch.cat([self.person_p, self.env_p])
            state = self.coupled_field(state)
            self.person_p = state[: self.cfg.d]
            self.env_p = state[self.cfg.d :]

    # -- instrument -----------------------------------------------------------------
    def neutral_state(self, state: torch.Tensor | None = None) -> torch.Tensor:
        """The joint state with P as given and E holding no culture along P's
        identity direction (a tiny seed keeps the clamp differentiable)."""
        if state is None:
            state = torch.cat([self.person_p, self.env_p])
        half = state.shape[0] // 2
        p = state[:half]
        b_p = self.person.field(p)
        id_p = b_p / b_p.norm().clamp(min=1e-6)
        return torch.cat([p, 1e-4 * id_p]).detach()

    def settled_transmission(self, state: torch.Tensor | None = None) -> tuple[float, float, float]:
        """Continuation gain of P's identity in E's culture.

        Returns (R0, rate, adopted):

            adopt = culture embodied along P's identity direction
            g     = ||b_p||                           value-channel magnitude
            rate  = g*lambda' - mu'                   slope of the adoption
                                                      logistic at u=0 (the GAP
                                                      RATE of §4.4's theorem)
            R0    = g*lambda' / mu'                   dimensionless gain; the
                                                      transcritical frontier is
                                                      R0 = 1 (culture established
                                                      iff R0 > 1, u* = 1 - 1/R0)

        R0 is the paper's |lambda| in the only sense that survives a change of
        clock: the Euler multiplier at the neutral state is 1 + eta*rate, which
        crosses the unit circle exactly at R0 = 1, whereas "rate = 1" moves with
        the time unit (RateIsNotAMultiplier.v).  R0 is the S/C form of
        Definicion 2: identity transmission over norm.

        The factor g = ||b_p|| (where W_v lives) makes the reading move with
        the value channel (DirectionOnlyCouplingIsBlind.v, mag_fixed_gain);
        the direction-only coupling reads lambda' - mu' for ANY field.

        gamma = u'(v) is NOT measured by this instrument: v is never varied
        (NUCLEO §6, no-introspection).  What the spectral test measures is that
        the gap rate is a point of the coupled spectrum.
        """
        if state is None:
            state = torch.cat([self.person_p, self.env_p])
        half = state.shape[0] // 2
        p = state[:half]
        e = state[half:]
        b_p = self.person.field(p)
        mag = b_p.norm().clamp(min=1e-6).item()
        id_p = b_p / max(b_p.norm().item(), 1e-6)
        adopted = (e * id_p).sum().clamp(min=0.0).item()
        rate = mag * self.cfg.lambda_identity - self.cfg.mu_norm
        r0 = mag * self.cfg.lambda_identity / max(self.cfg.mu_norm, 1e-9)
        return r0, rate, adopted

    def lambda_mag(self, state: torch.Tensor | None = None) -> float:
        """Dimensionless continuation gain R0 = g*lambda'/mu' (frontier at 1)."""
        r0, _, _ = self.settled_transmission(state)
        return r0

    def gamma_hat(self, state: torch.Tensor | None = None) -> float:
        """The gap rate g*lambda' - mu' -- the rate of the gap's own dynamics
        (GapObservableClosesTheTwoFreedoms.v), whose Euler multipliers
        1 -+ eta*rate are eigenvalues of the coupled Jacobian at the settled
        and neutral states.  Not u'(v)."""
        _, rate, _ = self.settled_transmission(state)
        return rate

    @staticmethod
    def nontrivial_eigs(jac: torch.Tensor) -> torch.Tensor:
        """Eigenvalues of the runtime Jacobian WITHOUT the trivial unit ones.

        The culture state e only moves along P's identity direction, so its d-1
        orthogonal components are conserved by E's own update and enter P only
        through the weak norm pull eta*mu'(e - p): the runtime map has d-1
        NEAR-unit eigenvalues (|ev - 1| ~ 1e-7 at the settled states of Ap. J, 15 of
        32 at d=16), and past the saturation clamp (u = cap) they become exactly 1.
        Found 2026-09-12 while cross-testing the freedom product.  The eigenvalue
        selection below matched the genuine transmission mode in every recorded
        configuration (|pred - 1| >= 4e-4 >> 1e-7; test_spectral_reading_is_not_a_
        near_unit_mode), but the cluster is the second-nearest neighbour near
        R0 = 1, so exact-unit eigenvalues are excluded here and the caveat is
        stated in Ap. J: the instrument's fixed point is a near-manifold, its linear
        response along those directions is not meaningful, and (H1-loc) does not
        hold for it."""
        eigs = torch.linalg.eigvals(jac)
        keep = (eigs - 1.0).abs() > 1e-9
        return eigs[keep] if bool(keep.any()) else eigs

    def neutral_multiplier(self, state: torch.Tensor | None = None) -> float:
        """MEASURED continuation multiplier: the non-trivial eigenvalue of the
        coupled Jacobian at the neutral state nearest the predicted 1 + eta*rate.
        |neutral_multiplier| > 1 iff P's identity grows in E's culture."""
        rate = self.gamma_hat(state)
        eigs = self.nontrivial_eigs(self.coupled_jacobian(self.neutral_state(state)))
        i = (eigs - (1.0 + self.cfg.eta * rate)).abs().argmin()
        return eigs[i].real.item()

    def coupled_jacobian(self, state: torch.Tensor | None = None) -> torch.Tensor:
        """Jacobian of the coupled runtime map at ``state`` (default: the
        current (P,E) state).  Its eigenvalues are the measured spectrum the
        reading of ``settled_transmission`` must land on
        (GapObservableClosesTheTwoFreedoms.v: a gap rate is always a coupled
        eigenvalue)."""
        if state is None:
            state = torch.cat([self.person_p, self.env_p])
        return torch.autograd.functional.jacobian(self.coupled_field, state.detach().clone())

    def coupled_blocks(
        self, state: torch.Tensor | None = None
    ) -> tuple[torch.Tensor, torch.Tensor]:
        """Own-state block A and observed-other block B of the runtime map,
        i.e. the split x_{t+1} = A x_t + B x_{t-k} that an observation delay k
        induces (DelaySignAxis.v).  P uses the OBSERVED e for its norm pull and
        for the culture it adopts; E uses the OBSERVED p for the identity it
        adopts."""
        if state is None:
            state = torch.cat([self.person_p, self.env_p])
        state = state.detach().clone()
        d = self.cfg.d
        cfg = self.cfg

        def f(cur: torch.Tensor, obs: torch.Tensor) -> torch.Tensor:
            p, e = cur[:d], cur[d:]
            po, eo = obs[:d], obs[d:]
            b_p = self.person.field(p)
            b_po = self.person.field(po)
            mag_o = b_po.norm().clamp(min=1e-6)
            id_o = b_po / mag_o
            u_o = (e * id_o).sum().clamp(min=0.0)
            sat_o = (1.0 - u_o).clamp(min=0.0)
            d_adopt = cfg.lambda_identity * mag_o * u_o * sat_o - cfg.mu_norm * u_o
            p_new = p + cfg.eta * (b_p + cfg.mu_norm * (eo - p))
            du_o = d_adopt * id_o
            if cfg.transverse_decay:
                du_o = du_o - cfg.mu_norm * (e - (e * id_o).sum() * id_o)
            e_new = e + cfg.eta * du_o
            return torch.cat([p_new, e_new])

        a = torch.autograd.functional.jacobian(lambda c: f(c, state), state)
        b = torch.autograd.functional.jacobian(lambda o: f(state, o), state)
        return a, b

    def delayed_spectrum(self, k: int, state: torch.Tensor | None = None) -> torch.Tensor:
        """Eigenvalues of the companion matrix of x_{t+1} = A x_t + B x_{t-k}."""
        a, b = self.coupled_blocks(state)
        n = a.shape[0]
        if k == 0:
            return torch.linalg.eigvals(a + b)
        m = torch.zeros(n * (k + 1), n * (k + 1))
        m[:n, :n] = a
        m[:n, n * k :] = b
        m[n:, :-n] = torch.eye(n * k)
        return torch.linalg.eigvals(m)

    def gap_functional(self, state: torch.Tensor | None = None) -> torch.Tensor:
        """Gradient of the gap observable (adopted culture along P's identity
        direction) with respect to the joint state.  This is the ``h`` of
        GapObservableClosesTheTwoFreedoms.v: the gap has its own rate iff ``h``
        is a left eigenvector of ``coupled_jacobian``."""
        if state is None:
            state = torch.cat([self.person_p, self.env_p])
        s = state.detach().clone().requires_grad_(True)
        half = s.shape[0] // 2
        p = s[:half]
        e = s[half:]
        b_p = self.person.field(p)
        id_p = b_p / b_p.norm().clamp(min=1e-6)
        adopted = (e * id_p).sum()
        (h,) = torch.autograd.grad(adopted, s)
        return h

    # -- training (self-distillation with lambda'/mu') --------------------------
    def train_loop(self) -> tuple[list[float], list[float]]:
        cfg = self.cfg
        opt = torch.optim.SGD(
            [
                *self.person.parameters(),
                *self.env.parameters(),
            ],
            lr=cfg.lr,
        )
        p = torch.randn(cfg.d) * 0.5
        e = torch.randn(cfg.d) * 0.5
        # EMA identity teachers (slow copies of the parameters/state)
        divergences: list[float] = []
        entropies: list[float] = []
        # goal: P drives its state toward a reference direction; E opposes it.
        p_goal = torch.randn(cfg.d) * 0.5
        e_goal = torch.randn(cfg.d) * 0.5
        p_ema = p.clone()
        e_ema = e.clone()
        for _ in range(cfg.nepochs):
            b_p = self.person.field(p)
            b_e = self.env.field(e)
            # person loss: pursue goal, but don't dissolve (identity via +
            # lambda' * distance to own EMA prior)
            loss_p = F.mse_loss(b_p, p_goal) + cfg.lambda_identity * F.mse_loss(p, p_ema)
            # env loss: oppose person (adversarial), hold to its own identity via
            # mu' * distance to its EMA prior (the environment norm).
            loss_e = F.mse_loss(b_e, e_goal - p) + cfg.mu_norm * F.mse_loss(e, e_ema)
            loss = loss_p + loss_e
            opt.zero_grad()
            loss.backward()
            opt.step()
            with torch.no_grad():
                p_ema = (1 - cfg.tau) * p_ema + cfg.tau * p.detach()
                e_ema = (1 - cfg.tau) * e_ema + cfg.tau * e.detach()
                divergences.append(F.mse_loss(p, p_ema.detach()).item())
                entropies.append(self.person.attention_entropy(p.detach()).item())
        self._trained_p = p.detach()
        self._trained_e = e.detach()
        return divergences, entropies

    # -- run ----------------------------------------------------------------------
    def run(self, nsteps: int = 1000) -> RunResult:
        cfg = self.cfg
        # 1) train the attention weights under lambda'/mu' self-distillation
        divergences, entropies_train = self.train_loop()
        # 2) run the runtime attention map and record metrics
        self.person_p = self._trained_p.clone()
        id_p = F.normalize(self.person.field(self._trained_p), dim=0)
        # seed E's culture with a small positive component along P's identity so
        # the logistic S-curve can escape the neutral zero fixed point when
        # supercritical (without it, u=0 is a stable absorbing state for any
        # lambda'); well below the ceiling cap=1.
        self.env_p = 0.05 * id_p
        dp_norms: list[float] = []
        entropies: list[float] = []
        adopted_traj: list[float] = []
        pstar_ema = self.person_p.clone()
        for _t in range(nsteps):
            self.step_runtime()
            with torch.no_grad():
                pstar_ema = (1 - 0.01) * pstar_ema + 0.01 * self.person_p
                dp_norms.append((self.person_p - pstar_ema).norm().item())
                entropies.append(self.person.attention_entropy(self.person_p.detach()).item())
                adopted_traj.append((self.env_p * id_p).sum().clamp(min=0.0).item())
        # 3) measure the instrument at the settled (S-curve ceiling) state
        lambda_mag = self.lambda_mag()
        gamma = self.gamma_hat()
        _, _, adopted = self.settled_transmission()
        phase = self.classify(lambda_mag, gamma)
        # S-curve settles when the adopted culture plateaus (stops changing)
        tail_span = max(8, nsteps // 10)
        tail = adopted_traj[-tail_span:]
        converged = (max(tail) - min(tail)) < 1e-2
        # 4) the reading against the measured spectrum of the same map: the
        # predicted multiplier 1 - eta*rate (settled, if culture established;
        # 1 + eta*rate if it collapsed) must be a coupled eigenvalue
        field_mag = self.person.field(self.person_p).norm().item()
        eigs = self.nontrivial_eigs(self.coupled_jacobian())
        pred = 1.0 - cfg.eta * gamma if lambda_mag > 1.0 else 1.0 + cfg.eta * gamma
        dist = (eigs - pred).abs().sort().values
        lam0 = self.neutral_multiplier()
        lam_star = eigs[(eigs - pred).abs().argmin()].real.item()
        mirror = (lam0 + lam_star) - 2.0 if lambda_mag > 1.0 else float("nan")
        return RunResult(
            dp_norms,
            entropies,
            divergences,
            gamma,
            lambda_mag,
            phase,
            converged,
            cfg,
            field_mag=field_mag,
            neutral_multiplier=lam0,
            mirror_defect=mirror,
            spectral_residual=dist[0].item(),
            spectral_margin=dist[1].item(),
        )

    @staticmethod
    def classify(lambda_mag: float, gamma_hat: float) -> str:
        # thresholds on the dimensionless gain R0 = g*lam'/mu'; the dynamical
        # frontier is R0 = 1 (transcritical), the band is a reading convention
        if lambda_mag < 0.85:
            return "socialization"
        if lambda_mag > 1.15:
            return "leadership"
        return "equilibrium"


def sweep(configs: Sequence[SweepConfig], nsteps: int | None = None) -> list[RunResult]:
    results: list[RunResult] = []
    for cfg in configs:
        model = LewinFormer(cfg)
        results.append(model.run(nsteps=nsteps or cfg.nepochs))
    return results
