"""Run the lambda'/mu' sweep reproducing the regime trichotomy.

Sweeps the identity lambda' (how strongly P's identity transmits into the
environment's culture) and the environment norm mu' (how strongly E's norm
dissolves the adopted identity), recording the regime each lands in per
NUCLEO.md: socialization (|lambda|<1), equilibrium (|lambda|=1), leadership
(|lambda|>1).  The realized gain is |lambda| ~ lambda' - mu' at the S-curve
fixed point; leadership is a BOUNDED logistic S-curve, not an explosion.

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


def build_sweep(axis: str) -> list[SweepConfig]:
    if axis == "lam":
        # identity swept across the transmission frontier at fixed low norm.
        return [
            SweepConfig(lambda_identity=lam, mu_norm=0.5, seed=0)
            for lam in (1.0, 1.2, 1.4, 1.5, 1.6, 1.8, 2.0)
        ]
    # environment-norm swept against a fixed strong identity.
    return [
        SweepConfig(lambda_identity=2.0, mu_norm=mu, seed=0)
        for mu in (0.0, 0.5, 1.0, 1.2, 1.4, 1.6, 1.8)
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
    parser.add_argument(
        "--out", type=Path, default=None, help="write results (newline-delimited JSON)"
    )
    args = parser.parse_args()

    cfg = build_sweep(args.axis)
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
