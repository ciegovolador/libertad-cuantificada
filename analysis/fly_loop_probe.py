"""Where the environment stops: per-cycle transfer of retinal information to
the motor command, over the MaleCNS and three separated nulls.

Section 5.4 of sources/fly-brain-as-p-exploration-2026-09-16.md closed the
"only 4 DN cells decide" objection (readout = full vnc_motor, 708 cells) and
reported I(E;B)=0 for the real graph, "0.0000" at display precision, against
three single-seed nulls whose order was called "directional, not precise".
This script closes both leftovers and the last honest hatch of 5.2:

  decay  the same deterministic graded reading, but measured at FULL float
         precision per cycle: bulk divergence across observations, motor-pool
         divergence, their ratio (the transfer), and the saturation diagnostics
         that say WHY the command does not move (attenuation vs saturation).
  spike  hatch (b): the graded sigmoid read as a firing PROBABILITY (Bernoulli
         sampling, fly_loop_env.FlyController(stochastic=True)), so the state
         never settles into the attractor that absorbs the retina. Gives d'
         between observations, the paired (common-random-numbers) difference
         and the decision sign-flip rate.

Nulls, separated (fly_loop_env.null_rewire conflates the first two -- it
redraws targets AND permutes weights):
  weights   keep the adjacency, permute the signed weights across edges
  topology  keep out-degrees and each row's weights, redraw the targets
  random    keep the adjacency, redraw magnitudes (permuted) and signs at the
            observed negative rate
each over several seeds, so "real is the most input-insensitive of the four"
becomes a comparison against a distribution instead of against one draw.

Usage:
  analysis/.venv/bin/python analysis/fly_loop_probe.py [--mode decay|spike|both]
      [--obs 8] [--cycles 12] [--trials 8] [--graded 0.3] [--tau 0.5]
      [--seeds 0 1 2] [--out fly_loop_probe.json]
"""

from __future__ import annotations

import argparse
import json
import time
from pathlib import Path

import numpy as np
import scipy.sparse as sp

import fly_loop_env as fle

OUTD = fle.OUTD
OBS_SEED = 101
INIT_SEED = 7
EPS = 1e-12


def sample_obs(n: int) -> np.ndarray:
    """Observations spanning the live region of CartPole-v1 state space.
    Declared engineering, like the encoder itself: fixed seed, identical for
    every topology, drawn before any comparison."""
    rng = np.random.default_rng(OBS_SEED)
    lo = np.array([-2.4, -3.0, -0.20, -3.0])
    hi = np.array([2.4, 3.0, 0.20, 3.0])
    return lo + (hi - lo) * rng.random((n, 4))


def null_weights(W: sp.csr_matrix, seed: int) -> sp.csr_matrix:
    rng = np.random.default_rng(seed)
    B = W.copy()
    B.data = W.data[rng.permutation(W.nnz)]
    return B


def null_topology(W: sp.csr_matrix, seed: int) -> sp.csr_matrix:
    rng = np.random.default_rng(seed)
    n = W.shape[0]
    row = np.repeat(np.arange(n, dtype=np.int64), np.diff(W.indptr))
    col = rng.integers(0, n, size=W.nnz, dtype=np.int64)
    return sp.coo_matrix((W.data.copy(), (row, col)), shape=(n, n)).tocsr()


def null_random(W: sp.csr_matrix, seed: int) -> sp.csr_matrix:
    rng = np.random.default_rng(seed)
    frac_neg = float((W.data < 0).mean())
    mag = rng.permutation(np.abs(W.data))
    sgn = np.where(rng.random(W.nnz) < frac_neg, -1.0, 1.0)
    B = W.copy()
    B.data = mag * sgn
    return B


def null_shortcut(W: sp.csr_matrix, seed: int) -> sp.csr_matrix:
    """THE CONTROL THE PATH-LENGTH CLAIM WAS MISSING (E4, 2026-09-18).

    The topology null destroys anatomy GLOBALLY, so attributing its 10^4 larger
    transfer specifically to the monosynaptic retina->motor edges it manufactures
    is one control short: everything else moved too.  This null moves only that.

    It RETARGETS to the motor pool as many retinal out-edges as the topology null
    manufactures in expectation (retina_out * |motor| / n ~= 284), leaving every
    other edge, every weight, and the retina's out-degree untouched.  If synaptic
    depth is what attenuates, this alone should recover most of the gap; if it
    does not, the gap is about global structure and the §5.5 reading is wrong.
    """
    rng = np.random.default_rng(seed)
    n = W.shape[0]
    inp, mot = _POOLS["input"], _POOLS["motor"]
    outdeg = np.diff(W.indptr)
    n_move = int(round(float(outdeg[inp].sum()) * len(mot) / n))

    row = np.repeat(np.arange(n, dtype=np.int64), outdeg)
    col = W.indices.astype(np.int64).copy()
    retinal = np.flatnonzero(np.isin(row, inp))
    chosen = rng.choice(retinal, size=min(n_move, retinal.size), replace=False)
    col[chosen] = rng.choice(mot, size=chosen.size, replace=True)
    return sp.coo_matrix((W.data.copy(), (row, col)), shape=(n, n)).tocsr()


#: set by main() before any null is built; null_shortcut needs the pools.
_POOLS: dict = {}

NULLS = {"weights": null_weights, "topology": null_topology,
         "random": null_random, "shortcut": null_shortcut}


def run_paths(A, pools, hops=4):
    """Synaptic depth from the retina to the motor pool, and the depth the
    configuration-model null manufactures. This is what the transfer numbers
    are made of: a hop the real graph does not have cannot attenuate."""
    inp, mot = pools["input"], pools["motor"]
    n = A.shape[0]
    B = (A != 0).astype(np.int8).tocsr()
    front = np.zeros(n, dtype=bool)
    front[inp] = True
    seen = front.copy()
    reach = []
    for h in range(1, hops + 1):
        nxt = (B.T @ front.astype(np.float32)) > 0
        newly = nxt & ~seen
        seen |= nxt
        reach.append({"hop": h, "nodes_reached": int(nxt.sum()),
                      "motor_new": int(newly[mot].sum()),
                      "motor_cumulative": int(seen[mot].sum())})
        front = newly
        if not newly.any():
            break
    outdeg = np.diff(A.indptr)
    retina_out = int(outdeg[inp].sum())
    return {"retina": int(len(inp)), "motor": int(len(mot)),
            "direct_retina_to_motor_edges": int(B[inp][:, mot].nnz),
            "retina_out_edges": retina_out,
            "expected_direct_edges_topology_null":
                float(retina_out * len(mot) / n),
            "reach": reach}


def controller(Wc, Wmb_c, pools, kc_pos, mb_r, args, stochastic):
    return fle.FlyController(Wc, Wmb_c, pools, kc_pos, mb_r,
                             tau=args.tau, cycles=1, lr=args.lr,
                             plasticity=False, seed=args.seed,
                             graded=args.graded, readout="motor",
                             stochastic=stochastic)


def run_decay(ctrl, obs_list, cycles):
    """Per-cycle state and motor margin for every observation, same init."""
    a0 = None
    ctrl.reset()
    a0 = ctrl.active.copy()
    states = np.zeros((len(obs_list), cycles, len(ctrl.motor_pool)))
    margins = np.zeros((len(obs_list), cycles))
    bulk = np.zeros((len(obs_list), cycles, 1))
    full = []
    for i, obs in enumerate(obs_list):
        ctrl.active = a0.copy()
        traj = []
        for k in range(cycles):
            _, mar, _ = ctrl._step(obs)
            states[i, k] = ctrl.active[ctrl.motor_pool]
            margins[i, k] = mar
            traj.append(ctrl.active.copy())
        full.append(traj)
        bulk[i, :, 0] = [t.mean() for t in traj]
    # divergence across observations, per cycle
    d_bulk, d_motor = [], []
    for k in range(cycles):
        stack = np.stack([full[i][k] for i in range(len(obs_list))])
        d_bulk.append(float(np.abs(stack - stack.mean(0)).mean()))
        d_motor.append(float(np.abs(states[:, k] - states[:, k].mean(0)).mean()))
    spread = [float(margins[:, k].std()) for k in range(cycles)]
    # saturation diagnostics on the last cycle: how many motor cells are live?
    last = states[:, -1]
    live = float(np.mean((last > 1e-6) & (last < 1 - 1e-6)))
    return {"d_bulk": d_bulk, "d_motor": d_motor, "margin_spread": spread,
            "margin_mean": float(np.abs(margins[:, -1]).mean()),
            "margin_min": float(margins[:, -1].min()),
            "margin_max": float(margins[:, -1].max()),
            "transfer_final": float(d_motor[-1] / max(d_bulk[-1], EPS)),
            "motor_live_frac": live,
            "motor_mean": float(last.mean()),
            "decisions": [int(m > 0) for m in margins[:, -1]],
            "density_final": float(np.mean([t[-1] for t in bulk[:, :, 0]]))}


def run_spike(ctrl, obs_list, cycles, trials, base_seed):
    """Bernoulli firing: readout distribution per observation, common random
    numbers across observations so the paired difference isolates the signal.

    Also records the per-cycle HAMMING distance between observations under
    those common draws, in the bulk and at the motor pool. That separates the
    two ways a zero readout difference can arise: the retina never flips a
    single unit anywhere (sub-quantal input), or it flips thousands in the
    bulk and the avalanche dies before the command (subcritical propagation).
    They are different claims about the brain, so they are measured, not
    inferred."""
    ctrl.reset()
    a0 = ctrl.active.copy()
    out = np.zeros((len(obs_list), trials))
    dens = np.zeros((len(obs_list), trials))
    n_obs = len(obs_list)
    ham_bulk = np.zeros((trials, cycles))
    ham_motor = np.zeros((trials, cycles))
    for t in range(trials):
        traj = np.zeros((n_obs, cycles, ctrl.W.shape[0]), dtype=bool)
        for i, obs in enumerate(obs_list):
            ctrl.noise = np.random.default_rng(base_seed + 1000 * t)
            ctrl.active = a0.copy()
            for k in range(cycles):
                _, mar, _ = ctrl._step(obs)
                traj[i, k] = ctrl.active > 0.5
            out[i, t] = mar
            dens[i, t] = ctrl.active.mean()
        pairs = [(i, j) for i in range(n_obs) for j in range(i + 1, n_obs)]
        for k in range(cycles):
            hb = [int((traj[i, k] != traj[j, k]).sum()) for i, j in pairs]
            hm = [int((traj[i, k][ctrl.motor_pool]
                       != traj[j, k][ctrl.motor_pool]).sum())
                  for i, j in pairs]
            ham_bulk[t, k] = float(np.mean(hb))
            ham_motor[t, k] = float(np.mean(hm))
        del traj
    mu = out.mean(1)
    sd = out.std(1)
    pairs_d, pairs_flip, paired = [], [], []
    for i in range(len(obs_list)):
        for j in range(i + 1, len(obs_list)):
            pool = np.sqrt(0.5 * (sd[i] ** 2 + sd[j] ** 2))
            pairs_d.append(abs(mu[i] - mu[j]) / max(pool, EPS))
            flips = np.sign(out[i]) != np.sign(out[j])
            pairs_flip.append(float(flips.mean()))
            paired.append(float(np.abs(out[i] - out[j]).mean()))
    dec = np.array([[int(v > 0) for v in row] for row in out])
    p1 = dec.mean()
    h = 0.0 if p1 in (0.0, 1.0) else float(
        -p1 * np.log2(p1) - (1 - p1) * np.log2(1 - p1))
    return {"hamming_bulk_per_cycle": ham_bulk.mean(0).tolist(),
            "hamming_motor_per_cycle": ham_motor.mean(0).tolist(),
            "readout_mean_per_obs": mu.tolist(),
            "readout_std_per_obs": sd.tolist(),
            "between_obs_std": float(mu.std()),
            "within_obs_std": float(sd.mean()),
            "dprime_mean": float(np.mean(pairs_d)),
            "dprime_max": float(np.max(pairs_d)),
            "paired_absdiff_mean": float(np.mean(paired)),
            "sign_flip_rate": float(np.mean(pairs_flip)),
            "decision_entropy_bits": h,
            "density_mean": float(dens.mean())}


def run_gain_sweep(A, Wmb, kc_pos, mb_r, mb_c, pools, obs_list, args):
    """E0: is the attenuation a fact about the brain or about the normalisation?

    `col_norm` sets every column's l1 mass to 1, which FABRICATES rho = 1 -- the
    exploration note says so itself.  Unit per-hop gain with fan-in averaging
    produces geometric decay over synaptic depth BY CONSTRUCTION, so "la barrera
    es anatomica" may be a property of the reading.  Here the normalised matrix
    is rescaled by g (so rho ~= g) and the transfer re-measured.

    Decision rule, fixed before running: if transfer(g)/transfer(1) tracks g^3 --
    three hops being the measured retina->motor depth -- the barrier is the gain,
    not the anatomy, and §5.5's title has to be rewritten.  If transfer stays
    flat in g, the anatomical reading survives.
    """
    Wn0 = fle.col_norm(A)
    out = []
    for g in args.gains:
        Wn = Wn0 * g
        Wmb_c = fle.block_at(Wn, mb_r, mb_c)
        ctrl = controller(Wn, Wmb_c, pools, kc_pos, mb_r, args, False)
        rec = run_decay(ctrl, obs_list, args.cycles)
        del ctrl, Wn, Wmb_c
        out.append({"gain": float(g), "transfer_final": rec["transfer_final"],
                    "d_bulk_final": rec["d_bulk"][-1],
                    "d_motor_final": rec["d_motor"][-1],
                    "motor_live_frac": rec["motor_live_frac"],
                    "density_final": rec["density_final"]})
        print(f"[gain {g:.2f}] transfer={rec['transfer_final']:.3e} "
              f"d_bulk={rec['d_bulk'][-1]:.3e} "
              f"live={rec['motor_live_frac']:.3f} "
              f"density={rec['density_final']:.3f}", flush=True)

    base = next((r for r in out if abs(r["gain"] - 1.0) < 1e-12), None)
    if base and base["transfer_final"] > 0:
        for r in out:
            r["transfer_ratio_to_unit_gain"] = r["transfer_final"] / base["transfer_final"]
            r["cubic_prediction"] = r["gain"] ** 3
    return {"gains": out, "note": "E0: transfer vs global gain; cubic_prediction is "
            "g^3, the geometric-decay-over-three-hops null hypothesis."}


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--mode", choices=["decay", "spike", "both", "paths", "gain"],
                    default="both")
    ap.add_argument("--gains", type=float, nargs="+",
                    default=[0.5, 0.9, 1.0, 1.1, 1.5, 2.0])
    ap.add_argument("--obs", type=int, default=8)
    ap.add_argument("--cycles", type=int, default=12)
    ap.add_argument("--trials", type=int, default=8)
    ap.add_argument("--graded", type=float, default=0.3)
    ap.add_argument("--tau", type=float, default=0.5)
    ap.add_argument("--lr", type=float, default=0.05)
    ap.add_argument("--seed", type=int, default=3)
    ap.add_argument("--seeds", type=int, nargs="+", default=[0, 1, 2])
    ap.add_argument("--nulls", nargs="+", default=list(NULLS),
                    choices=list(NULLS))
    ap.add_argument("--cache", type=str, default=str(fle.DEFAULT_CACHE))
    ap.add_argument("--out", type=str, default="fly_loop_probe.json")
    args = ap.parse_args()

    obs_list = sample_obs(args.obs)
    A, Wmb, kc_pos, m11_pos, mb_r, mb_c, pools, nodes = fle.load(cache=args.cache)
    print(f"probe: {args.obs} obs x {args.cycles} cycles, motor pool "
          f"{len(pools['motor'])}, T={args.graded}, tau={args.tau}")

    _POOLS.update(pools)

    if args.mode == "gain":
        rec = run_gain_sweep(A, Wmb, kc_pos, mb_r, mb_c, pools, obs_list, args)
        p = OUTD / ("fly_loop_gain.json" if args.out == "fly_loop_probe.json"
                    else args.out)
        p.write_text(json.dumps(rec, indent=1) + "\n", encoding="utf-8")
        print(json.dumps(rec["gains"], indent=1))
        print(f"wrote {p}")
        return

    if args.mode == "paths":
        rec = run_paths(A, pools)
        p = OUTD / ("fly_loop_paths.json" if args.out == "fly_loop_probe.json"
                    else args.out)
        p.write_text(json.dumps(rec, indent=1), encoding="utf-8")
        print(json.dumps(rec, indent=1))
        print(f"wrote {p}")
        return

    jobs = [("real", None, None)]
    for name in args.nulls:
        for s in args.seeds:
            jobs.append((f"null_{name}", name, s))

    results = []
    t0 = time.time()
    for label, kind, s in jobs:
        Wc = A if kind is None else NULLS[kind](A, s)
        Wn = fle.col_norm(Wc)
        Wmb_c = Wmb if kind is None else fle.block_at(Wn, mb_r, mb_c)
        rec = {"control": label, "null_seed": s}
        if args.mode in ("decay", "both"):
            ctrl = controller(Wn, Wmb_c, pools, kc_pos, mb_r, args, False)
            rec["decay"] = run_decay(ctrl, obs_list, args.cycles)
            del ctrl
        if args.mode in ("spike", "both"):
            ctrl = controller(Wn, Wmb_c, pools, kc_pos, mb_r, args, True)
            rec["spike"] = run_spike(ctrl, obs_list, args.cycles,
                                     args.trials, args.seed)
            del ctrl
        del Wc, Wn
        results.append(rec)
        d = rec.get("decay", {})
        k = rec.get("spike", {})
        print(f"[{label}{'' if s is None else f' s={s}'}] "
              f"d_bulk={d.get('d_bulk', [float('nan')])[-1]:.3e} "
              f"d_motor={d.get('d_motor', [float('nan')])[-1]:.3e} "
              f"live={d.get('motor_live_frac', float('nan')):.3f} | "
              f"spike d'={k.get('dprime_mean', float('nan')):.2e} "
              f"flip={k.get('sign_flip_rate', float('nan')):.3f} "
              f"H={k.get('decision_entropy_bits', float('nan')):.3f} "
              f"ham={k.get('hamming_bulk_per_cycle', [float('nan')])[-1]:.0f}"
              f"/{k.get('hamming_motor_per_cycle', [float('nan')])[-1]:.1f}",
              flush=True)

    out = {"args": vars(args), "obs": obs_list.tolist(), "results": results,
           "n_neurons": int(A.shape[0]), "nnz": int(A.nnz),
           "motor_pool": int(len(pools["motor"])),
           "note": "decay: where retinal variation stops (full precision). "
                   "spike: does non-equilibrium firing let it through?"}
    p = OUTD / args.out
    p.write_text(json.dumps(out, indent=1), encoding="utf-8")
    print(f"wrote {p} in {time.time()-t0:.0f}s")


if __name__ == "__main__":
    main()
