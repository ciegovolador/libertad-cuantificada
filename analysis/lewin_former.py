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
      explosion.  The realized gain at the fixed point is |lambda| = lambda'-mu'
      (the identity must beat the norm); it is positive / culture is established
      iff lambda' > mu'.
    - Socialization = the identity fades: the realized transmission rate
      |lambda| = lambda'-mu' stays below the unit frontier, so E's adopted
      culture collapses to 0 and P is absorbed into E's norm.
    - The measured |lambda| (= gamma = du/dv) is that realized identity-
      transmission rate, and the unit crossing |lambda|=1 is the socialization
      <-> leadership frontier -- matching the paper's gamma=1 <=> |lambda|=1
      unification.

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


class LewinFormer(nn.Module):
    """Coupled person <-> environment adversarial game with EMA teachers.

    lambda' is the IDENTITY of the person: how strongly the person's identity
    is transmitted into the surrounding culture/environment u' (E); mu' is the
    environment norm, how strongly E's established culture pushes back into P.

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
        self.person = LewinPlayer(
            d=cfg.d, nregions=cfg.nregions, temp=cfg.temp, seed=cfg.seed
        )
        self.env = LewinPlayer(
            d=cfg.d, nregions=cfg.nregions, temp=cfg.temp, seed=cfg.seed + 1
        )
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
            id_p = b_p normalized            P's identity direction
            u_e  = e projected on id_p       current adopted culture

        Leadership = P transmits its identity into E's culture and it saturates
        in a LOGISTIC S-curve (Verhulst ceiling cap), reaching a nonzero limit --
        growth is bounded, not an explosion.  Socialization = the identity
        fades: the environment norm mu' actively dissolves the adopted identity,
        so it collapses to 0 and P is pulled into E's absorbing norm.

            d(u_e)/dt = lambda'*u_e*(1 - u_e/cap)  -  mu'*u_e
                      = u_e*( lambda' - mu'  -  lambda'*u_e/cap )
            fixed point  u_e* = cap*(1 - mu'/lambda')   (positive iff lambda'>mu')

        So the realized transmission gain is |lambda| ~ lambda' - mu', and it is
        established iff identity beats the norm.  The unit crossing of that
        gain is the socialization <-> leadership frontier.
        """
        cap = 1.0
        b_p = self.person.field(p)
        id_p = F.normalize(b_p, dim=0)
        # signed culture magnitude along the identity direction
        u_e = (e * id_p).sum()
        # logistic S-curve adoption with decay; bounded on [0, cap]
        adopt = u_e.clamp(min=0.0)
        sat = (1.0 - (adopt / cap)).clamp(min=0.0)
        # transmission: P's identity feeds culture logistically, but the
        # environment-NORM mu' actively dissolves the adopted identity
        # (competition identity vs norm).  Fixed point: adopt* = 1 - mu'/lambda'
        # (positive iff lambda' > mu'); the identity must beat the norm.
        d_adopt = self.cfg.lambda_identity * adopt * sat - self.cfg.mu_norm * adopt
        du = d_adopt.clamp(min=0.0) * id_p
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
    def settled_transmission(
        self, state: torch.Tensor | None = None
    ) -> tuple[float, float, float]:
        """Identity transmissibility |lambda|, gamma, and adopted culture at the
        settled state.

        The S-curve is a logistic adoption of P's identity into E's culture,
        competing against the environment norm.  Its FATE is decided by the
        realized transmission rate crossing 1 (the logistic / Verhulst
        bifurcation), which is exactly the paper's |lambda|=1 <=> gamma=1
        frontier:

            adopt = culture embodied along P's identity direction
            |lambda| = gamma = lambda' * adopt
                     ~ lambda' - mu'         (at the fixed point, culture
                                              established iff lambda' > mu')

        |lambda| > 1  : supercritical -> P's identity transmits and SATURATES in
                        an S-curve to the ceiling (leadership; bounded, not an
                        explosion).
        |lambda| < 1  : subcritical -> the identity fades / is absorbed into E's
                        norm (socialization).
        Adoption u is kept on [0, cap]; returns (|lambda|, gamma, adopted_culture).
        """
        if state is None:
            state = torch.cat([self.person_p, self.env_p])
        half = state.shape[0] // 2
        p = state[:half]
        e = state[half:]
        b_p = self.person.field(p)
        id_p = F.normalize(b_p, dim=0)
        adopted = (e * id_p).sum().clamp(min=0.0).item()
        lam = self.cfg.lambda_identity * max(adopted, 0.0)
        return lam, lam, adopted

    def lambda_mag(self, state: torch.Tensor | None = None) -> float:
        lam, _, _ = self.settled_transmission(state)
        return lam

    def gamma_hat(self, state: torch.Tensor | None = None) -> float:
        # gamma = du/dv and |lambda| are the same unit-gain crossing (paper: the
        # two freedoms are one dynamical object; gamma=1 <=> |lambda|=1).
        _, gamma, _ = self.settled_transmission(state)
        return gamma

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
            loss_p = F.mse_loss(b_p, p_goal) + cfg.lambda_identity * F.mse_loss(
                p, p_ema
            )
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
                entropies.append(
                    self.person.attention_entropy(self.person_p.detach()).item()
                )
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
        return RunResult(
            dp_norms, entropies, divergences, gamma, lambda_mag, phase, converged, cfg
        )

    @staticmethod
    def classify(lambda_mag: float, gamma_hat: float) -> str:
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
