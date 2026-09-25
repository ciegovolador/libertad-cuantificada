"""Effort-perturbation coupling measurement on the real connectome (the paper's own prescription).

WHY THIS EXISTS.  sources/fly-arc-diseno-de-experimentos-2026-09-18.md diagnosed
that the whole fly arc measured at CONSTANT effort (varying the PATTERN), which is
exactly the regime where Observacion 2 says the slope is unrecoverable -- the
reported I(E;B)=0 is the theorem's prediction about the design, not a fact about
the fly.  Proposicion 2 gives the minimum viable design: two LEVELS,
gammahat = 1 + Delta sdot / Delta v.  The arc ran one.  This runs two.

EFFORT KNOB.  v = drive STRENGTH into the retina (scalar multiplier alpha on the
injected retinal pattern), pattern FIXED per run.  Varying the pattern at fixed
alpha would repeat the original error; varying alpha at fixed pattern is the
magnitude the design doc prescribes (two levels, v2 = 1.2 * v1).  v is MEASURED (mean
injected retinal activity), never assumed -- mirroring analysis/gamma_two_level.py.

RESPONSE.  u = settled motor-pool readout (margin mean over the last 3 of 12
brain cycles, graded sigmoid reading, environment stationary by construction:
no plasticity, same init).  sdot = u - v, gammahat = Delta u / Delta v.

PREREGISTERED READING (fixed before running):
  - a gamma(v) CURVE across operating points (free / filo / captive regimes) --
    any reproducible nonzero slope retires the "libertad = 0" framing, which is
    today an artifact of measuring at constant effort;
  - flat zero slope at every operating point would keep it (and falsify the
    hope that varying magnitude rescues the measurement).

Usage:
  analysis/.venv/bin/python analysis/fly_effort_gamma.py [--out FILE]
Regenerates artifacts/fly_effort_gamma.json (default path).
"""

from __future__ import annotations

import argparse
import json
import sys
import time
from pathlib import Path

import numpy as np
import scipy.sparse as sp

_HERE = Path(__file__).parent
sys.path.insert(0, str(_HERE))

import fly_loop_env as fle  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "fly_effort_gamma.json"

OBS_SEED = 101
N_OBS = 6
CYCLES = 12
OPERATING_POINTS = (0.7, 1.0, 1.4)
REL_STEPS = (0.20, 0.10, 0.05)


class EffortController(fle.FlyController):
    """Same loop, but the retinal drive has a magnitude knob.

    Only _inject is overridden (bits -> alpha * bits); _step, the graded
    reading, the thresholds and the readout are untouched, so this is the
    same instrument with one added perilla, not a new one.
    """

    def __init__(self, *args, alpha: float = 1.0, **kwargs):
        super().__init__(*args, **kwargs)
        self.alpha = float(alpha)

    def _inject(self, obs) -> np.ndarray:
        return self.alpha * super()._inject(obs)


def sample_obs(n: int) -> np.ndarray:
    rng = np.random.default_rng(OBS_SEED)
    lo = np.array([-2.4, -3.0, -0.20, -3.0])
    hi = np.array([2.4, 3.0, 0.20, 3.0])
    return lo + (hi - lo) * rng.random((n, 4))


def settle(ctrl: EffortController, obs: np.ndarray, cycles: int,
           pools: dict) -> dict:
    """Run to stationarity; read the motor response off the settled state."""
    ctrl.reset()
    margins = []
    for _ in range(cycles):
        _, mar, _ = ctrl._step(obs)
        margins.append(mar)
    margins = np.asarray(margins)
    tail = margins[-3:]
    # measured effort: mean injected retinal activity (knob x pattern load)
    v = float(ctrl.alpha * (ctrl._inject(obs) > 0).mean())
    u = float(tail.mean())
    return {"v": v, "u": u, "sdot": u - v,
            "tail_std": float(tail.std()),
            "settled": bool(tail.std() < 0.05 * max(abs(u), 1e-9)),
            "u_motor_mean": float(ctrl.active[ctrl.motor_pool].mean()),
            "u_dn_diff": float(ctrl.active[pools["left"]].mean()
                               - ctrl.active[pools["right"]].mean())
            if len(pools["left"]) and len(pools["right"]) else 0.0,
            "bulk_density": float(ctrl.active.mean())}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--out", type=Path, default=OUT)
    ap.add_argument("--tau", type=float, default=0.5)
    ap.add_argument("--graded", type=float, default=0.3)
    ap.add_argument("--cycles", type=int, default=CYCLES)
    ap.add_argument("--seed", type=int, default=3)
    ap.add_argument("--cache", type=str, default=str(fle.DEFAULT_CACHE))
    ap.add_argument("--obs", type=int, default=N_OBS)
    args = ap.parse_args()

    t0 = time.time()
    A, Wmb, kc_pos, m11_pos, mb_r, mb_c, pools, nodes = fle.load(cache=args.cache)
    Wn = fle.col_norm(A)
    Wmb_c = fle.block_at(Wn, mb_r, mb_c)
    print(f"graph: {Wn.shape[0]:,} neurons, {Wn.nnz:,} edges; "
          f"retina={len(pools['input'])}, motor={len(pools['motor'])}", flush=True)
    obs_list = sample_obs(args.obs)

    def point(alpha: float, oi: int):
        c = EffortController(Wn, Wmb_c, pools, kc_pos, mb_r,
                             tau=args.tau, cycles=1, lr=0.05,
                             plasticity=False, seed=args.seed,
                             graded=args.graded, readout="motor",
                             alpha=alpha)
        return settle(c, obs_list[oi], args.cycles, pools)

    ops = []
    for a0 in OPERATING_POINTS:
        levels = []
        for rel in (0.0, *REL_STEPS):
            per_obs = [point(a0 * (1.0 + rel), oi) for oi in range(args.obs)]
            v = float(np.mean([p["v"] for p in per_obs]))
            u = float(np.mean([p["u"] for p in per_obs]))
            levels.append({"rel": rel, "alpha": a0 * (1.0 + rel),
                           "v": v, "u": u, "sdot": u - v,
                           "u_std_over_obs": float(np.std([p["u"] for p in per_obs])),
                           "u_motor_mean": float(np.mean([p["u_motor_mean"] for p in per_obs])),
                           "u_dn_diff": float(np.mean([p["u_dn_diff"] for p in per_obs])),
                           "bulk_density": float(np.mean([p["bulk_density"] for p in per_obs])),
                           "all_settled": bool(all(p["settled"] for p in per_obs))})
        base = levels[0]
        recs = []
        for lv in levels[1:]:
            dv = lv["v"] - base["v"]
            gh = (lv["u"] - base["u"]) / dv if abs(dv) > 1e-12 else None
            gh_mm = ((lv["u_motor_mean"] - base["u_motor_mean"]) / dv
                     if abs(dv) > 1e-12 else None)
            gh_dn = ((lv["u_dn_diff"] - base["u_dn_diff"]) / dv
                     if abs(dv) > 1e-12 else None)
            recs.append({"rel": lv["rel"], "dv": dv, "gamma_hat": gh,
                         "gamma_hat_motor_mean": gh_mm,
                         "gamma_hat_dn": gh_dn,
                         "freedom_hat": 1.0 - gh if gh is not None else None})
        ops.append({"alpha0": a0, "v0": base["v"], "u0": base["u"],
                    "sdot0": base["sdot"], "levels": levels, "two_level": recs})
        ghs = [r["gamma_hat"] for r in recs if r["gamma_hat"] is not None]
        print(f"[alpha0={a0}] v0={base['v']:.4f} u0={base['u']:+.4f} "
              f"gamma_hat={[f'{g:+.3f}' for g in ghs]}", flush=True)

    # Observacion 2, demonstrated on the connectome: one level is one number.
    payload = {
        "protocol": "effort-perturbation measurement of sources/fly-arc-diseno-de-experimentos-2026-09-18.md: "
                    "effort = retinal drive MAGNITUDE (pattern fixed), two levels, "
                    "gamma_hat = Delta u / Delta v; graded reading, stationary env",
        "args": {"tau": args.tau, "graded": args.graded, "cycles": args.cycles,
                 "seed": args.seed, "n_obs": args.obs,
                 "operating_points": list(OPERATING_POINTS),
                 "rel_steps": list(REL_STEPS)},
        "operating_points": ops,
        "note_single_level": ("at one level sdot is a single number; the slope is "
                              "not in the data -- Observacion 2 as arithmetic"),
    }
    args.out.write_text(json.dumps(payload, indent=1) + "\n", encoding="utf-8")
    print(f"wrote {args.out} in {time.time()-t0:.0f}s")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
