"""Fly-loop pilot: MaleCNS as p controlling CartPole-v1 (proposal 3.2 of
sources/fly-brain-as-p-exploration-2026-09-16.md).

Honest layers (each transformation lives in exactly one place):
  encoder   : CartPole obs (x, x', theta, theta') -> retina bit pattern over
              the real photoreceptors R1-6/R7/R8 of the graph (declared
              engineering: the pole state is not the fly's natural optic flow).
  connectome: one synchronous signed-CA update over the FULL curated graph per
              brain cycle on the ATTENTION-NORMALIZED connectome
              (col_norm: each neuron's incoming weights are scaled to unit
              absolute l1 -- the faithful graph analog of the paper's
              softmax attention weights w_i, cf. connectome_probe.col_norm):
              drive = Wn.T @ active; next = (drive >= tau).
              The graph is never modified (weights/signs = data).
  decoder   : CartPole action from mean activity of the DNp20 vs DNpe017
              pools (--readout dn, default) or from a fixed seeded
              (Rademacher) projection of the FULL vnc_motor population
              (--readout motor, 708 neurons); both are declared interface
              readouts, not natural motor function.
  valencia  : PPL101 dopamine cells on failure; optional Hebbian plasticity
              on the KC->MBON11 edges that already exist in the graph.

Null control: configuration-model rewiring of W (out-degrees preserved, node
identity kept), run through the identical reading pipeline. If real and
shuffled play indistinguishably, the connectome structure is irrelevant to the
decision (that is the falsifying row of section 7.1).

A signed CSR of the curated graph is cached to artifacts/malecns_signed_csr.npz
after the first full feather read, so later runs start in seconds.

Usage:
  analysis/.venv/bin/python analysis/fly_loop_env.py [--tau 0.2 0.5 1.0]
      [--cycles 3] [--episodes 2] [--cap 60] [--no-null] [--no-colnorm]
      [--plasticity] [--lr 0.05] [--seed 3]
      [--cache artifacts/malecns_signed_csr.npz] [--out fly_loop_pilot.json]
"""

from __future__ import annotations

import argparse
import gc
import json
import time
from pathlib import Path

import numpy as np
import scipy.sparse as sp

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data" / "raw" / "male-cns-connectome"
OUTD = ROOT / "artifacts"

INPUT_TYPES = {"R1-6", "R7", "R8"}
MOTOR_LEFT = {"DNp20"}
MOTOR_RIGHT = {"DNpe017"}
VALENCIA_TYPES = {"PPL101"}
MOTOR_SUPERCLASS = "vnc_motor"
KC_PREFIX = "KC"
MBON_TYPE = "MBON11"
ENCODER_SEED = 17
MOTOR_PROJ_SEED = 21
KFOLDS = 4
DEFAULT_CACHE = OUTD / "malecns_signed_csr.npz"


def _pools_from(pos: dict, nodes: np.ndarray, A: sp.csr_matrix):
    import pandas as pd
    ann = pd.read_feather(DATA / "male-annot.feather")
    traced = ann.loc[ann["status"] == "Traced", "bodyId"].to_numpy()
    typ = ann.set_index("bodyId")["flywireType"].astype(str)
    sup = ann.set_index("bodyId")["superclass"].astype(str)
    pools = {}
    for name, sel in [("input", INPUT_TYPES), ("left", MOTOR_LEFT),
                      ("right", MOTOR_RIGHT), ("valencia", VALENCIA_TYPES)]:
        m = np.isin(np.array([typ.get(int(b), "") for b in traced]), list(sel))
        pools[name] = np.array([pos[int(b)] for b in traced[m]
                                if int(b) in pos], dtype=np.int64)
    mot = np.array([pos[int(b)] for b in traced
                    if sup.get(int(b), "") == MOTOR_SUPERCLASS and int(b) in pos],
                   dtype=np.int64)
    pools["motor"] = mot
    ft_all = typ.reindex(nodes).fillna("").astype(str)
    kc_mask = ft_all.str.startswith(KC_PREFIX).to_numpy()
    m11_mask = (ft_all == MBON_TYPE).to_numpy()
    kc_pos = np.flatnonzero(kc_mask)
    m11_pos = np.flatnonzero(m11_mask)
    sub = A[kc_pos][:, m11_pos].tocoo()
    mb_r = kc_pos[sub.row]
    mb_c = m11_pos[sub.col]
    Wmb = sp.coo_matrix((sub.data, (mb_r, mb_c)), shape=A.shape).tocsr()
    print(f"pools: input={len(pools['input'])}, left/DNp20={len(pools['left'])}, "
          f"right/DNpe017={len(pools['right'])}, valencia={len(pools['valencia'])}, "
          f"KC={len(kc_pos)}, MBON11={len(m11_pos)}, KC->MBON11 edges={Wmb.nnz}")
    return pools, kc_pos, m11_pos, mb_r, mb_c, Wmb


def load(signed: bool = True, cache: str | None = None):
    if cache and Path(cache).exists():
        z = np.load(cache)
        nodes = z["nodes"]
        A = sp.csr_matrix((z["data"], z["indices"], z["indptr"]),
                          shape=(len(nodes), len(nodes)))
        pos = {v: i for i, v in enumerate(nodes)}
        print(f"load[cache {cache}]: {A.shape[0]:,} neurons, {A.nnz:,} edges")
        pools, kc_pos, m11_pos, mb_r, mb_c, Wmb = _pools_from(pos, nodes, A)
        return A, Wmb, kc_pos, m11_pos, mb_r, mb_c, pools, nodes
    import pandas as pd
    src = DATA / "malecns-weights.feather"
    if not src.exists() or src.stat().st_size < 1e9:
        raise SystemExit(f"malecns feather missing/partial: {src}")
    t0 = time.time()
    df = pd.read_feather(src)
    ann = pd.read_feather(DATA / "male-annot.feather")
    traced = ann.loc[ann["status"] == "Traced", "bodyId"].to_numpy()
    pre = df["body_pre"].to_numpy()
    post = df["body_post"].to_numpy()
    keep = np.isin(pre, traced) & np.isin(post, traced)
    pre, post = pre[keep], post[keep]
    d = df["weight"].to_numpy(dtype=np.float64)[keep]
    del df, ann
    gc.collect()
    nodes = np.union1d(pre, post)
    pos = {v: i for i, v in enumerate(nodes)}
    r = np.fromiter(map(pos.__getitem__, pre), dtype=np.int64, count=len(pre))
    c = np.fromiter(map(pos.__getitem__, post), dtype=np.int64, count=len(post))
    if signed:
        nt = pd.read_feather(DATA / "male-nt.feather")
        s = nt.loc[nt["body"].isin(nodes)].set_index("body")["consensus_nt"]
        sign_map = {"gaba": -1.0, "histamine": -1.0}
        s = s.map(lambda v: sign_map.get(v, 1.0))
        d = d * s.reindex(pre).to_numpy(dtype=np.float64)
    A = sp.coo_matrix((d, (r, c)), shape=(len(nodes), len(nodes))).tocsr()
    pools, kc_pos, m11_pos, mb_r, mb_c, Wmb = _pools_from(pos, nodes, A)
    print(f"load: {len(nodes):,} neurons, {A.nnz:,} edges ({time.time()-t0:.0f}s)")
    if cache:
        zpath = Path(cache)
        zpath.parent.mkdir(parents=True, exist_ok=True)
        np.savez(zpath, data=A.data, indices=A.indices, indptr=A.indptr,
                 nodes=nodes)
        print(f"saved cache {zpath}")
    return A, Wmb, kc_pos, m11_pos, mb_r, mb_c, pools, nodes


def col_norm(W: sp.csr_matrix) -> sp.csr_matrix:
    s = np.asarray(np.abs(W).sum(axis=0)).ravel()
    d_inv = np.divide(1.0, s, out=np.zeros_like(s), where=s > 0)
    return (W @ sp.diags(d_inv, 0)).tocsr()


def block_at(W: sp.csr_matrix, rows: np.ndarray, cols: np.ndarray) -> sp.csr_matrix:
    vals = np.asarray(W[rows, cols]).ravel()
    return sp.coo_matrix((vals, (rows, cols)), shape=(W.shape[0], W.shape[0])).tocsr()


def null_rewire(W: sp.csr_matrix, seed: int) -> sp.csr_matrix:
    """Configuration-model null: out-degrees and node identity are preserved,
    TARGETS are redrawn uniformly and weights are permuted across edges. It is
    therefore a topology+weight null, not a weight-only null -- fly_loop_probe
    builds the three separated nulls (weights / topology / random weights)."""
    rng = np.random.default_rng(seed)
    N = W.shape[0]
    deg = np.diff(W.indptr)
    n_edges = int(deg.sum())
    row = np.repeat(np.arange(N, dtype=np.int64), deg)
    col = rng.integers(0, N, size=n_edges, dtype=np.int64)
    perm = rng.permutation(n_edges)
    return sp.coo_matrix((W.data[perm], (row, col[perm])),
                         shape=(N, N)).tocsr()


class FlyController:
    def __init__(self, W: sp.csr_matrix, Wmb: sp.csr_matrix, pools: dict,
                 kc_pos: np.ndarray, mb_r: np.ndarray, tau: float,
                 cycles: int, lr: float, plasticity: bool, seed: int,
                 graded: float | None = None, readout: str = "dn",
                 stochastic: bool = False):
        self.W = W
        self.Wmb = Wmb
        self.inp = pools["input"]
        self.l_pool = pools["left"]
        self.r_pool = pools["right"]
        self.kc_pos = kc_pos
        self.mb_r = mb_r
        self.tau = float(tau)
        self.cycles = int(cycles)
        self.lr = float(lr)
        self.plasticity = bool(plasticity)
        self.graded = float(graded) if graded else None
        self.stochastic = bool(stochastic)
        self.noise = np.random.default_rng(seed + 9973)
        self.readout = readout
        rng = np.random.default_rng(ENCODER_SEED)
        self.P = (rng.random((len(self.inp), KFOLDS)) < 0.5).astype(np.float64) * 2 - 1
        self.rng = np.random.default_rng(seed)
        if readout == "motor" and len(pools.get("motor", [])):
            v = np.random.default_rng(MOTOR_PROJ_SEED).choice(
                [-1.0, 1.0], size=len(pools["motor"]))
            self.motor_pool = pools["motor"]
            self.motor_proj = v / np.sqrt(max(1, len(self.motor_pool)))
        else:
            self.motor_pool = None
        if Wmb.nnz:
            co = Wmb.tocoo()
            self.w_src, self.w_dst = co.row, co.col
            self.w_data = co.data.astype(np.float64)
            self.scales = np.ones(co.nnz)
        else:
            self.w_src = self.w_dst = self.w_data = np.zeros(0)
            self.scales = np.ones(0)
        self.active = None
        self.prev_action = 0

    def reset(self) -> None:
        N = self.W.shape[0]
        self.active = (self.rng.random(N) < 0.10).astype(np.float64)
        self.prev_action = None

    def _inject(self, obs) -> np.ndarray:
        x, xd, th, thd = obs
        r = np.array([x / 4.8, np.clip(xd / 5.0, -2, 2),
                      th / 0.418, np.clip(thd / 5.0, -2, 2)], dtype=np.float64)
        return (self.P @ r > 0).astype(np.float64)

    def _step(self, obs):
        bits = self._inject(obs)
        for _ in range(self.cycles):
            drive = self.W.T @ self.active
            if self.plasticity and self.Wmb.nnz:
                d = (self.scales - 1.0) * self.w_data
                inc = sp.csr_matrix((d, (self.w_src, self.w_dst)),
                                    shape=self.W.shape).T @ self.active
                drive = drive + inc
            if self.graded:
                nxt = 1.0 / (1.0 + np.exp(-(drive - self.tau) / self.graded))
                if self.stochastic:
                    # spiking reading: the sigmoid is a firing PROBABILITY, so
                    # the state never settles into the graded fixed point that
                    # absorbs the retina (hatch (b) of section 5.2).
                    nxt = (self.noise.random(nxt.shape[0]) < nxt).astype(np.float64)
            else:
                nxt = (drive >= self.tau).astype(np.float64)
            nxt[self.inp] = bits
            self.active = nxt
        if self.motor_pool is not None:
            margin = float(self.motor_proj @ self.active[self.motor_pool])
            l = 0.5 * margin + 0.5
            r = 1.0 - l
        else:
            l = float(self.active[self.l_pool].mean()) if len(self.l_pool) else 0.0
            r = float(self.active[self.r_pool].mean()) if len(self.r_pool) else 0.0
        prev = self.prev_action
        if l > r:
            self.prev_action = 0
        elif r > l:
            self.prev_action = 1
        sw = prev is not None and self.prev_action != prev
        return float(self.active.mean()), l - r, sw

    def act(self, obs):
        _, lr, sw = self._step(obs)
        if self.prev_action is None:
            self.prev_action = 0
        return self.prev_action, lr, sw

    def on_failure(self) -> None:
        if not self.plasticity or not self.Wmb.nnz:
            return
        act_kc = np.zeros(self.W.shape[0], dtype=bool)
        act_kc[self.kc_pos] = self.active[self.kc_pos] > 0.5
        hit = act_kc[self.w_src]
        if hit.any():
            self.scales[hit] = np.maximum(self.scales[hit] * (1.0 - self.lr), 1e-3)


def run_episode(ctrl: FlyController, cap: int, seed: int) -> dict:
    import gymnasium as gym
    w = gym.make("CartPole-v1")
    obs, _ = w.reset(seed=seed)
    ctrl.reset()
    hist = [0, 0]
    dens = []
    readouts = []
    switches = []
    steps = 0
    for _ in range(cap):
        dens.append(ctrl.active.mean())
        a, lr, sw = ctrl.act(obs)
        hist[a] += 1
        readouts.append(lr)
        switches.append(sw)
        obs, _, term, trunc, _ = w.step(a)
        steps += 1
        if term or trunc:
            ctrl.on_failure()
            break
    w.close()
    return {"steps": steps, "actions": hist, "density_final": float(dens[-1]),
            "density_mean": float(np.mean(dens)),
            "readout_mean": float(np.mean(np.abs(readouts))),
            "switch_frac": float(np.mean(switches))}


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--tau", type=float, nargs="+", default=None)
    ap.add_argument("--cycles", type=int, default=3)
    ap.add_argument("--episodes", type=int, default=2)
    ap.add_argument("--cap", type=int, default=60)
    ap.add_argument("--no-null", action="store_true")
    ap.add_argument("--no-colnorm", action="store_false", dest="colnorm")
    ap.add_argument("--plasticity", action="store_true")
    ap.add_argument("--graded", type=float, default=None,
                    help="finite attention temperature for graded (sigmoid) "
                         "updates; None = hard CA threshold")
    ap.add_argument("--stochastic", action="store_true",
                    help="sample the graded update as Bernoulli firing "
                         "(non-equilibrium reading); requires --graded")
    ap.add_argument("--lr", type=float, default=0.05)
    ap.add_argument("--readout", choices=["dn", "motor"], default="dn",
                    help="dn: DNp20-DNpe017 pools (4 cells); motor: seeded "
                         "Rademacher projection of full vnc_motor (708)")
    ap.add_argument("--seed", type=int, default=3)
    ap.add_argument("--cache", type=str, default=str(DEFAULT_CACHE))
    ap.add_argument("--out", type=str, default="fly_loop_pilot.json")
    args = ap.parse_args()
    if args.tau is None:
        args.tau = [0.2, 0.5, 1.0] if args.colnorm else [2.0]

    A, Wmb, kc_pos, m11_pos, mb_r, mb_c, pools, nodes = load(cache=args.cache)
    W_base = A
    controls = {"real": W_base}
    if not args.no_null:
        controls["shuffled"] = null_rewire(W_base, args.seed)
    if args.colnorm:
        controls = {k: col_norm(W) for k, W in controls.items()}
        print("reading: attention-normalized (col l1, signs kept)")
    else:
        print("reading: raw signed weights (absolute threshold)")
    Wmb_by = {
        "real": Wmb,
        "shuffled": block_at(controls["shuffled"], mb_r, mb_c),
    }
    results = []
    t0 = time.time()
    for cname, Wc in controls.items():
        Wmb_c = Wmb_by[cname]
        for tau in args.tau:
            ctrl = FlyController(Wc, Wmb_c, pools, kc_pos, mb_r,
                                 tau, args.cycles, args.lr, args.plasticity,
                                 args.seed, graded=args.graded,
                                 readout=args.readout,
                                 stochastic=args.stochastic)
            eps = [run_episode(ctrl, args.cap, args.seed + i)
                   for i in range(args.episodes)]
            res = {"control": cname, "tau": tau, "episodes": eps,
                   "median_steps": float(np.median([e["steps"] for e in eps])),
                   "mean_action0": float(np.mean([e["actions"][0] for e in eps])),
                   "mean_density": float(np.mean([e["density_mean"] for e in eps])),
                   "mean_readout": float(np.mean([e["readout_mean"] for e in eps])),
                   "mean_switch": float(np.mean([e["switch_frac"] for e in eps]))}
            results.append(res)
            print(f"[{cname} tau={tau}] median {res['median_steps']:.0f} steps, "
                  f"action0 {res['mean_action0']:.2f}, "
                  f"density {res['mean_density']:.3f}, "
                  f"readout {res['mean_readout']:.4f}, "
                  f"switches {res['mean_switch']:.3f}", flush=True)
    out = {"args": vars(args), "results": results,
           "n_neurons": int(W_base.shape[0]), "nnz": int(W_base.nnz),
           "note": "structure matters iff real != shuffled under identical loop"}
    OUTF = OUTD / args.out
    OUTF.write_text(json.dumps(out, indent=1), encoding="utf-8")
    print(f"wrote {OUTF} in {time.time()-t0:.0f}s")


if __name__ == "__main__":
    main()