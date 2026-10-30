"""The first measurement of gamma in this project, by the paper's own estimator.

WHY THIS EXISTS.  The framework defines freedom-of-goal as L = 1 - gamma with
gamma = u'(v), proves gamma is NOT identifiable at constant effort (Observacion 2),
and gives the two-level estimator that does identify it (Proposicion 2):

    gammahat := 1 + Delta sdot / Delta v,     sdot = u(v) - v

and then never runs it.  Appendix J's own status box says so: "gamma = u'(v) no se
mide aqui: el instrumento nunca varia v".  So the paper's title quantity has a
protocol and no measurement.  This closes that.

THE INSTRUMENT, AND WHY IT IS A FAIR TEST.  The Lewin-former was built to realize
R0 = g*lambda'/mu', not to expose a reaction curve.  But it has one, and it was
not put there for this: the settled adopted culture obeys

    u*(v) = cap * (1 - mu' / (v * lambda'))      for v*lambda' > mu',   else 0

where v := g = ||b_P|| is P's field magnitude -- how hard the person pushes.  That
is an effort, and u* is the environment's response to it.  So the instrument
realizes u(v) as a SIDE EFFECT of realizing R0, which is the standard the paper
sets for its own bets: a system nobody built to produce the number producing it.

Ground truth is therefore available in closed form,

    gamma(v) = u*'(v) = mu' / (lambda' * v^2),        u*''(v) = -2*mu' / (lambda' * v^3),

so this measures three things at once:
  1. does the estimator recover gamma on a trained instrument at all;
  2. is the Proposicion 2 bias really gamma(xi) - gamma(v0) = O(Delta v), with the
     constant the unobserved curvature u'' predicts;
  3. Observacion 2, demonstrated rather than cited: one effort level pins nothing.

HOW EFFORT IS VARIED.  b = w @ values and the softmax weights w depend only on
Wq, Wk and the conditions -- not on the values.  Scaling P's value bank by alpha
therefore scales b by exactly alpha and leaves its direction untouched: a clean
effort knob on the value channel, which is where W_v lives.  The person's own
dynamics shift with it, so v is not alpha*g0 exactly; v is MEASURED at the settled
state, never assumed.

Usage:
    python3 analysis/gamma_two_level.py --out artifacts/gamma_two_level.json
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import torch

_HERE = Path(__file__).parent
sys.path.insert(0, str(_HERE))

from lewin_former import LewinFormer, SweepConfig  # noqa: E402


def reaction_point(cfg: SweepConfig, alpha: float, nsteps: int) -> tuple[float, float]:
    """Settle the instrument with P's value channel scaled by alpha.

    Returns the MEASURED (v, u): the person's effort v = ||b_P|| and the culture
    the environment settled on, both read off the same run.
    """
    model = LewinFormer(cfg)
    model.run(nsteps=nsteps)
    with torch.no_grad():
        model.person.values.mul_(alpha)
    # re-settle the runtime map with the scaled value channel
    state = torch.cat([model.person_p, model.env_p])
    model.person_p, model.env_p = state[: cfg.d], state[cfg.d :]
    for _ in range(nsteps):
        model.step_runtime()
    _, _, adopted = model.settled_transmission()
    v = model.person.field(model.person_p).norm().item()
    return v, adopted


def gamma_closed_form(v: float, cfg: SweepConfig) -> float:
    """u*'(v) = mu' / (lambda' v^2) where the culture is established, else 0."""
    if v * cfg.lambda_identity <= cfg.mu_norm:
        return 0.0
    return cfg.mu_norm / (cfg.lambda_identity * v * v)


def curvature_closed_form(v: float, cfg: SweepConfig) -> float:
    if v * cfg.lambda_identity <= cfg.mu_norm:
        return 0.0
    return -2.0 * cfg.mu_norm / (cfg.lambda_identity * v**3)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--out", type=Path, default=None)
    ap.add_argument("--lam", type=float, default=3.0)
    ap.add_argument("--mu", type=float, default=0.5)
    ap.add_argument("--seed", type=int, default=0)
    ap.add_argument("--nsteps", type=int, default=400)
    ap.add_argument(
        "--deltas",
        type=float,
        nargs="+",
        default=[0.40, 0.20, 0.10, 0.05, 0.025],
        help="relative effort steps for the two-level test (bias should shrink with these)",
    )
    args = ap.parse_args()
    torch.set_num_threads(4)

    cfg = SweepConfig(lambda_identity=args.lam, mu_norm=args.mu, seed=args.seed)

    # the operating point: effort unscaled
    v0, u0 = reaction_point(cfg, 1.0, args.nsteps)
    records = []
    for rel in args.deltas:
        # two levels bracketing the operating point, as Proposicion 2 prescribes
        v1, u1 = reaction_point(cfg, 1.0, args.nsteps)
        v2, u2 = reaction_point(cfg, 1.0 + rel, args.nsteps)
        dv = v2 - v1
        if abs(dv) < 1e-12:
            continue
        # sdot = u(v) - v, so gammahat = 1 + Delta sdot / Delta v = Delta u / Delta v
        sdot1, sdot2 = u1 - v1, u2 - v2
        gammahat = 1.0 + (sdot2 - sdot1) / dv
        truth_v1 = gamma_closed_form(v1, cfg)
        # Proposicion 2: E[gammahat] = gamma(xi) for some xi in (v1, v2); the bias
        # against gamma(v1) is u''(xi)*Delta v/2 to first order
        predicted_bias = 0.5 * curvature_closed_form(v1, cfg) * dv
        records.append(
            {
                "relative_step": rel,
                "v1": v1,
                "v2": v2,
                "delta_v": dv,
                "u1": u1,
                "u2": u2,
                "sdot1": sdot1,
                "sdot2": sdot2,
                "gamma_hat": gammahat,
                "gamma_closed_form_at_v1": truth_v1,
                "bias": gammahat - truth_v1,
                "predicted_bias_first_order": predicted_bias,
                "freedom_hat": 1.0 - gammahat,
            }
        )

    # Observacion 2, demonstrated: at ONE level sdot is a single number, and any
    # gamma whatsoever is consistent with it -- the slope simply is not in the data.
    single_level = {
        "v": v0,
        "u": u0,
        "sdot": u0 - v0,
        "note": (
            "one level gives one number; u(v0) and v0 fix the LEVEL of the reaction, "
            "not its slope. Every gamma is consistent with this observation, which is "
            "Observacion 2 as an arithmetic fact rather than a citation."
        ),
    }

    # Richardson: the bias is first order in Delta v, so halving the step and
    # taking 2*g(h/2) - g(h) cancels it.  This is what turns "a few percent at the
    # smallest step we could afford" into an actual estimate of gamma(v1).
    richardson = None
    if len(records) >= 2:
        fine, coarse = records[-1], records[-2]
        if abs(coarse["delta_v"] - 2 * fine["delta_v"]) < 0.25 * abs(coarse["delta_v"]):
            value = 2 * fine["gamma_hat"] - coarse["gamma_hat"]
            richardson = {
                "gamma_hat_extrapolated": value,
                "from_steps": [coarse["relative_step"], fine["relative_step"]],
                "closed_form_at_v1": fine["gamma_closed_form_at_v1"],
                "relative_error": abs(value - fine["gamma_closed_form_at_v1"])
                / abs(fine["gamma_closed_form_at_v1"]),
                "freedom_hat": 1.0 - value,
            }

    payload = {
        "config": {
            "lambda_identity": cfg.lambda_identity,
            "mu_norm": cfg.mu_norm,
            "seed": cfg.seed,
            "d": cfg.d,
            "nregions": cfg.nregions,
            "temp": cfg.temp,
            "nsteps": args.nsteps,
        },
        "operating_point": single_level,
        "two_level": records,
        "richardson": richardson,
        "summary": {
            "gamma_hat_at_smallest_step": records[-1]["gamma_hat"] if records else None,
            "closed_form_at_operating_point": gamma_closed_form(v0, cfg),
            "freedom_hat_at_smallest_step": records[-1]["freedom_hat"] if records else None,
            "bias_shrinks_with_step": all(
                abs(records[i]["bias"]) >= abs(records[i + 1]["bias"]) - 1e-9
                for i in range(len(records) - 1)
            )
            if len(records) > 1
            else None,
            "bias_over_predicted_ratio": [
                r["bias"] / r["predicted_bias_first_order"]
                for r in records
                if r["predicted_bias_first_order"]
            ],
            "gamma_hat_extrapolated": richardson["gamma_hat_extrapolated"] if richardson else None,
            "extrapolated_relative_error": richardson["relative_error"] if richardson else None,
        },
    }
    text = json.dumps(payload, indent=1)
    if args.out:
        args.out.write_text(text + "\n", encoding="utf-8")
        print(f"wrote {args.out}")
    for r in records:
        print(
            f"step={r['relative_step']:.3f} dv={r['delta_v']:+.4e} "
            f"gamma_hat={r['gamma_hat']:+.6f} truth={r['gamma_closed_form_at_v1']:+.6f} "
            f"bias={r['bias']:+.2e} predicted={r['predicted_bias_first_order']:+.2e} "
            f"L_hat={r['freedom_hat']:+.6f}"
        )
    print(json.dumps(payload["summary"], indent=1))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
