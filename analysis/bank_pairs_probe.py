"""Multistability count + delay-and-sign on connectome-derived bank pairs.

WHY THIS EXISTS.  The paper's §5 bets "satiated two-player multistability"
(7/24 on synthetic banks) and "delay-and-sign" (symmetric bc>0 never
destabilized) are marked "no probada contra ningún sistema externo".  The
machinery is bank-agnostic (analysis/delay_general_softmax.py: fixed_point,
blocks, companion_radius, bisect_threshold, bendixson_margin,
flip_invariance_gap); only the banks were synthetic.  This hands it real
wiring: distinct-substrate pairs (worm x larval, worm x malecns-block,
larval-block x malecns-block) plus one shared-bank control.

PREREGISTERED READING (fixed before running):
  - multistability: report the count of pairs with >= 2 distinct settled
    attractors (12 inits, residuo 1e-8, mutual distance > 1e-4 -- the exact
    synthetic protocol).  A nonzero count extends the refutation of global
    fast stability to biological wiring; an all-singleton count would support
    the global stability the paper declares false -- EITHER outcome is
    informative, which is what makes it an experiment and not a demonstration.
  - delay: for each pair, the k=0 threshold, the sup delayed radius below it,
    the threshold at k=1..kmax, the flip gap, and the Bendixson margin.  The
    paper predicts no crossing before the k=0 threshold on same-sign
    couplings; here that is measured, not assumed.

Usage:
  analysis/.venv/bin/python analysis/bank_pairs_probe.py [--out FILE] [--d 4]
Regenerates artifacts/bank_pairs_probe.json (default path).
"""

from __future__ import annotations

import argparse
import json
import sys
import time
from pathlib import Path

import numpy as np

_HERE = Path(__file__).parent
sys.path.insert(0, str(_HERE))

import delay_general_softmax as dgs  # noqa: E402
from connectome_probe import load_larval, load_malecns, load_worm  # noqa: E402
from connectome_tc_probe import project_bank  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "artifacts" / "bank_pairs_probe.json"

STARTS = 12
ITERS = 40000
KMAX = 6


def multistability_on_banks(cp: np.ndarray, ce: np.ndarray, d: int,
                            seed: int, starts: int = STARTS,
                            eta: float = 0.05,
                            iters: int = ITERS) -> dict:
    """The exact synthetic protocol (multistability in delay_general_softmax),
    with the banks handed in instead of generated."""
    x0 = dgs.fixed_point(cp, ce, d, eta=eta)
    rng = np.random.default_rng(seed + 7)
    found = [x0]
    for _ in range(starts):
        y = rng.normal(size=2 * d) * 3.0
        for _ in range(iters):
            pp, ee = dgs.step(y[:d], y[d:], y[d:], y[:d], cp, ce, eta)
            y = np.concatenate([pp, ee])
        if (np.linalg.norm(dgs.pseudo_gradient(y, cp, ce, d)) < 1e-8
                and all(np.linalg.norm(y - f) > 1e-4 for f in found)):
            found.append(y)
    return {"n_fixed_points_found": len(found),
            "distances_from_origin_fixed_point":
                [float(np.linalg.norm(f - x0)) for f in found[1:]]}


def delay_on_banks(cp: np.ndarray, ce: np.ndarray, d: int,
                   kmax: int = KMAX) -> dict:
    """The exact synthetic protocol (measure in delay_general_softmax),
    with the banks handed in instead of generated."""
    import numpy as _np

    x = dgs.fixed_point(cp, ce, d)
    eta0 = dgs.bisect_threshold(x, cp, ce, d, 0)
    sub, above, slow, flip = [], [], [], []
    for k in range(1, kmax + 1):
        rs = [dgs.companion_radius(*dgs.blocks(x, cp, ce, d, eta0 * f), k)
              for f in _np.linspace(0.02, 0.999, 60)]
        sub.append(max(rs))
        above.append(dgs.companion_radius(*dgs.blocks(x, cp, ce, d, eta0 * 1.001), k))
        a, b = dgs.blocks(x, cp, ce, d, eta0 * 0.5)
        slow.append(dgs.companion_radius(a, b, k) - dgs.companion_radius(a, b, 0))
        flip.append(abs(dgs.flip_invariance_gap(a, b, k)))
    a0, b0 = dgs.blocks(x, cp, ce, d, eta0 * 0.99)
    rho, kappa = dgs.bendixson_margin(a0, b0)
    return {"eta_max_k0": round(eta0, 5),
            "bendixson_rho_plus_kappa_at_0.99eta0": round(rho + kappa, 5),
            "bendixson_kappa": round(kappa, 5),
            "eta_max_k1_to_kmax":
                [round(dgs.bisect_threshold(x, cp, ce, d, k), 5)
                 for k in range(1, kmax + 1)],
            "sup_radius_below_threshold": round(max(sub), 5),
            "min_radius_above_threshold": round(min(above), 5),
            "min_slowing": round(min(slow), 6),
            "max_flip_invariance_gap": float(f"{max(flip):.1e}")}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--out", type=Path, default=OUT)
    ap.add_argument("--d", type=int, default=4)
    ap.add_argument("--kmax", type=int, default=KMAX)
    ap.add_argument("--seeds", type=int, nargs="+", default=[0])
    args = ap.parse_args()

    t0 = time.time()
    d = args.d
    print("loading substrates...", flush=True)
    Ww, _ = load_worm()
    Wl, _ = load_larval()
    Wm, _ = load_malecns()
    Wm = Wm[:600, :600]
    banks = {}
    for name, W in (("worm", Ww), ("larval", Wl), ("malecns-b600", Wm)):
        b, meta = project_bank(W, d)
        b = b - b.mean(axis=0)
        # Scale is synapse-count units, shape is the biology: normalize each
        # bank to unit mean-square row norm so pairs at eta=0.05 compare
        # shapes, not units.  (Unit top singular value was tried first and
        # left every pair marginal at the eta floor: what sets the dynamical
        # scale is the row norm -- gradient and Hessian magnitudes -- not the
        # spectral edge.)  The Tc work already splits scale (sigma_min ->
        # threshold) from shape (amplitude ratio); this is the same split.
        # Declared here and in the artifact, not hidden.
        msq = float((b * b).mean())
        banks[name] = b / np.sqrt(msq)
        print(f"bank {name}: {b.shape}, sigma_min={meta['sigma_min']:.4f}, "
              f"mean row norm={np.sqrt(msq):.4f}", flush=True)

    pairs = [("worm", "larval"), ("worm", "malecns-b600"),
             ("larval", "malecns-b600"), ("larval", "larval")]
    out = {"protocol": "synthetic multistability + delay-measure protocols of "
                       "delay_general_softmax.py on connectome-derived banks, "
                       "each bank normalized to unit top singular value",
           "args": {"d": d, "kmax": args.kmax, "seeds": args.seeds,
                    "starts": STARTS, "iters": ITERS,
                    "normalization": "unit mean-square row norm"},
           "pairs": []}
    for a, b in pairs:
        for seed in args.seeds:
            cp, ce = banks[a], banks[b]
            ms = multistability_on_banks(cp, ce, d, seed)
            dl = delay_on_banks(cp, ce, d, args.kmax)
            rec = {"pair": f"{a}x{b}", "seed": seed, **ms, **dl}
            out["pairs"].append(rec)
            print(f"[{rec['pair']} s={seed}] fixed_points={ms['n_fixed_points_found']} "
                  f"eta0={dl['eta_max_k0']} sup_below={dl['sup_radius_below_threshold']} "
                  f"eta_k1..k{args.kmax}={dl['eta_max_k1_to_kmax']} "
                  f"rho+kappa={dl['bendixson_rho_plus_kappa_at_0.99eta0']}",
                  flush=True)
    args.out.write_text(json.dumps(out, indent=1) + "\n", encoding="utf-8")
    print(f"wrote {args.out} in {time.time()-t0:.0f}s")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
