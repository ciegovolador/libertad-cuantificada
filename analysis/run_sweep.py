"""Run the lambda'/mu' sweep reproducing the regime trichotomy.

Sweeps the identity lambda' (how strongly P's identity transmits into the
environment's culture) and the environment norm mu' (how strongly E's norm
dissolves the adopted identity), recording the regime each lands in per
NUCLEO.md: socialization (R0<1), equilibrium (R0=1), leadership (R0>1), with
R0 = g*lambda'/mu' the dimensionless continuation gain and g = ||b_p|| the
value-channel magnitude.  R0 = 1 is the transcritical point where the
neutral state's multiplier 1 + eta*(g*lambda' - mu') crosses the unit circle
(RateIsNotAMultiplier.v); the additive rate g*lambda' - mu' is reported too,
because it is what the spectral test constrains (GapObservableClosesTheTwo
Freedoms.v), but "rate = 1" is not a frontier of the dynamics.  Leadership is
a BOUNDED logistic S-curve, not an explosion.  The magnitude factor makes the
reading move with the value channel (DirectionOnlyCouplingIsBlind.v).

Usage:
    python analysis/run_sweep.py              # default identity sweep
    python analysis/run_sweep.py --axis mu    # sweep the environment norm
    python analysis/run_sweep.py --json       # dump machine-readable results
    python analysis/run_sweep.py --out artifacts/lewin_sweep.json
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from lewin_former import RunResult, SweepConfig, sweep

_SYS = Path(__file__).parent
sys.path.insert(0, str(_SYS))


def build_sweep(axis: str, transverse_decay: bool = False) -> list[SweepConfig]:
    if axis == "lam":
        # identity swept across the transmission frontier at fixed norm.  With
        # g=||b|| ~0.55 the frontier R0 = g*lambda'/mu' = 1 sits at lambda' ~0.9.
        return [
            SweepConfig(lambda_identity=lam, mu_norm=0.5, seed=0, transverse_decay=transverse_decay)
            for lam in (0.5, 0.7, 0.9, 1.0, 1.2, 1.5, 3.0)
        ]
    # environment-norm swept against a fixed strong identity.  With g ~0.55,
    # lambda'=3.0 gives g*lambda' ~1.65, so the frontier R0 = 1 sits at
    # mu' ~1.65 and culture dissolves past it.  (3.0, 0.5) is shared with the
    # identity sweep.  mu'=0 is excluded on purpose: without a norm nothing
    # pulls P back (dp = mu'*(e-p) = 0), so P drifts forever, the adoption
    # never settles, and R0 is undefined.
    return [
        SweepConfig(lambda_identity=3.0, mu_norm=mu, seed=0, transverse_decay=transverse_decay)
        for mu in (0.5, 1.0, 1.4, 1.65, 1.9, 2.2, 2.6)
    ]


def summarize(results: list[RunResult]) -> list[dict[str, object]]:
    out: list[dict[str, object]] = []
    for r in results:
        out.append(
            {
                "lambda_identity": r.config.lambda_identity,
                "mu_norm": r.config.mu_norm,
                "final_lambda_mag": round(r.lambda_mag, 4),
                "gamma_hat": round(r.gamma_hat, 4),
                "field_mag": round(r.field_mag, 4),
                "neutral_multiplier": round(r.neutral_multiplier, 5),
                "mirror_defect": float(f"{r.mirror_defect:.1e}"),
                "predicted_gain": round(
                    max(r.field_mag * r.config.lambda_identity - r.config.mu_norm, 0.0), 4
                ),
                "spectral_residual": float(f"{r.spectral_residual:.2e}"),
                "spectral_margin": float(f"{r.spectral_margin:.2e}"),
                "phase": r.phase,
                "converged": r.converged,
            }
        )
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json", action="store_true", help="print machine-readable results")
    parser.add_argument(
        "--axis",
        choices=("lam", "mu"),
        default="lam",
        help="sweep identity lambda' or environment norm mu' (default: lam)",
    )
    parser.add_argument("--nsteps", type=int, default=2000, help="steps per run")
    parser.add_argument("--v3", action="store_true", help="transverse culture decay (isolated fixed point; 2026-09-12)")
    parser.add_argument(
        "--out", type=Path, default=None, help="write results (newline-delimited JSON)"
    )
    args = parser.parse_args()

    cfg = build_sweep(args.axis, transverse_decay=args.v3)
    results = sweep(cfg, nsteps=args.nsteps)
    summary = summarize(results)
    if args.out is not None:
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(json.dumps(summary, indent=2) + "\n")
    if args.json:
        print(json.dumps(summary, indent=2))
    else:
        if args.axis == "lam":
            header = f"{'lambda-prime':>12} {'|lambda|':>10} {'gamma':>8} {'phase':<12} conv"
            key = "lambda_identity"
        else:
            header = f"{'mu-prime':>10} {'|lambda|':>10} {'gamma':>8} {'phase':<12} conv"
            key = "mu_norm"
        print(header)
        for s in summary:
            print(
                f"{s[key]:>10.1f} {s['final_lambda_mag']:>10.3f} "
                f"{s['gamma_hat']:>8.3f} {s['phase']:<12} {str(s['converged']):>5}"
            )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
