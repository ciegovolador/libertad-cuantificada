"""Generic connectome probe: run the paper's CA-bridge reading (3) on any graph.

Read reading (3) from sources/fly-brain-as-p-exploration-2026-09-16.md: the
connectome IS a graph-CA -- each neuron has an arbitrary (graph) neighborhood
given by its presynaptic partners, with the synaptic weight as the rule value.

Both semantics of Proposicion 1 (CA = attention at T->0) are tested on the
SAME graph, exactly as in fly_brain_probe.py:

  - threshold CA : neuron fires iff (signed) drive from active presyn >= k
        drive_i = sum_j W[j,i] * x[j]
  - hard attention: neuron fires iff >= k distinct active presynaptic partners
        count_i  = sum_j (W[j,i] != 0) * x[j]

For an unsigned count matrix with all weights >= 1, drive >= count, so the two
differ where multi-synapse pairs exist (agreement < 1). For a signed matrix
(exc/inh) the discrepancy is structural: drive can be negative, count cannot.

Uniform implementation using scipy.sparse so it scales 2952 -> 166k neurons
without the dense (N,N) array needing N^2 bytes.

Datasets:
  larval : data/raw/larval-drosophila-connectome/all-all_connectivity_matrix.csv
           (dense CSV, counts only; reproduces fly_brain_probe.json)
  worm   : data/raw/c-elegans-connectome/Connectome.csv
           (edge list, signs exc/inh; Cook 2019-derived mirror)
malecns: data/raw/male-cns-connectome/malecns-weights.feather
            (MaleCNS v1.0 full connection graph, 166k+ neurons; provenance in README.md)

Usage: analysis/.venv/bin/python analysis/connectome_probe.py --ds larval|worm|malecns
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

import numpy as np
import scipy.sparse as sp
from scipy.sparse.linalg import eigs

ROOT = Path(__file__).resolve().parent.parent
OUTDIR = ROOT / "artifacts"
DATA = ROOT / "data" / "raw"


def load_larval() -> tuple[sp.sparray, dict]:
    mat = np.loadtxt(DATA / "larval-drosophila-connectome" / "all-all_connectivity_matrix.csv",
                     delimiter=",", skiprows=1)
    W = mat[:, 1:]
    print(f"larval: W shape {W.shape}, sum(synapses)={W.sum():.0f}, nnz={int(np.count_nonzero(W))}")
    return sp.csr_matrix(W), {"n_neurons": int(W.shape[0])}


def load_worm() -> tuple[sp.sparray, dict]:
    src = DATA / "c-elegans-connectome" / "Connectome.csv"
    ids: dict[str, int] = {}
    rows: list[tuple[int, int, float]] = []
    sign = {"exc": 1.0, "inh": -1.0}
    n_exc = n_inh = 0
    with open(src) as f:
        next(f)  # header 'co,Neuron,Target,Number of Connections,Neurotransmitter'
        for line in f:
            _, pre, post, w, nt = line.strip().split(",")
            w = float(w)
            s = sign.get(nt.strip(), 1.0)
            if s > 0:
                n_exc += 1
            else:
                n_inh += 1
            rows.append((_id(pre, ids), _id(post, ids), s * w))
    N = len(ids)
    r = np.array([x[0] for x in rows])
    c = np.array([x[1] for x in rows])
    d = np.array([x[2] for x in rows])
    print(f"worm: {N} neurons, {len(rows)} edges ({n_exc} exc, {n_inh} inh), "
          f"sum(signed W)={d.sum():.0f}")
    # rows = presynaptic source, cols = postsynaptic target (same convention as larval)
    return sp.csr_matrix((d, (r, c)), shape=(N, N)), {"n_neurons": int(N), "signed": True}


def _id(name: str, ids: dict[str, int]) -> int:
    if name not in ids:
        ids[name] = len(ids)
    return ids[name]


def load_malecns(signed: bool = False) -> tuple[sp.sparray, dict]:
    import pandas as pd
    src = DATA / "male-cns-connectome" / "malecns-weights.feather"
    if not src.exists() or src.stat().st_size < 1e9:
        raise SystemExit(f"malecns feather missing/partial: {src} "
                         f"({src.stat().st_size if src.exists() else 0} bytes)")
    print("reading full male-cns connection graph (151.8M rows, segment level)...")
    df = pd.read_feather(src)
    print(f"feather: {len(df):,} rows, columns={list(df.columns)}")
    ann = pd.read_feather(DATA / "male-cns-connectome" / "male-annot.feather")
    traced = ann.loc[ann["status"] == "Traced", "bodyId"].values
    print(f"curated neurons (status='Traced'): {len(traced):,}")
    pre = df["body_pre"].to_numpy()
    post = df["body_post"].to_numpy()
    d = df["weight"].to_numpy(dtype=np.float64)
    keep = np.isin(pre, traced) & np.isin(post, traced)
    print(f"edges kept (both endpoints curated neurons): {int(keep.sum()):,} of {len(df):,}")
    pre, post, d = pre[keep], post[keep], d[keep]
    nodes = np.union1d(pre, post)  # sorted unique across both roles
    pos = {v: i for i, v in enumerate(nodes)}
    r = np.fromiter(map(pos.__getitem__, pre), dtype=np.int64, count=len(pre))
    c = np.fromiter(map(pos.__getitem__, post), dtype=np.int64, count=len(post))
    if signed:
        nt = pd.read_feather(DATA / "male-cns-connectome" / "male-nt.feather")
        sign_map = {"gaba": -1.0, "histamine": -1.0}
        s = nt.loc[nt["body"].isin(nodes)].set_index("body")["consensus_nt"]
        s = s.map(lambda v: sign_map.get(v, 1.0 if v != "unclear" else 1.0))
        d = d * s.reindex(pre).to_numpy()
        n_inh_neu = int((s.reindex(np.unique(pre)) < 0).sum())
        n_inh_edges = int((d < 0).sum())
        print(f"signed male-cns: {n_inh_neu:,} inhibitory source neurons, "
              f"{n_inh_edges:,} inhibitory edges", flush=True)
    from scipy.sparse import coo_matrix
    A = coo_matrix((d, (r, c)), shape=(len(nodes), len(nodes))).tocsr()
    print(f"malecns: {A.shape[0]:,} curated neurons, {A.nnz:,} weighted edges "
          f"(nnz after aggregation), sum={A.sum():.3e}")
    return A, {"n_neurons": int(A.shape[0])}


LOADERS = {"larval": load_larval, "worm": load_worm, "malecns": load_malecns}


def spectral_radius(W: sp.sparray, which: str, label: str) -> float:
    try:
        rho = eigs(W, k=1, which=which, return_eigenvectors=False, tol=1e-6, maxiter=2000)
        v = float(abs(rho[0]))
        print(f"{label}: spectral radius (largest {'mag' if which=='LM' else 'real'}) = {v:.4f}")
        return v
    except Exception as e:  # ARPACK can fail on edge matrices; fall back to power iteration
        print(f"{label}: eigs failed ({e}); using 500-step power iteration")
        rng = np.random.default_rng(1)
        x = rng.standard_normal(W.shape[1])
        x /= np.linalg.norm(x)
        prev = 1.0
        for _ in range(500):
            y = W @ x
            nrm = np.linalg.norm(y)
            if nrm == 0:
                return 0.0
            x = y / nrm
            frac = nrm
            if abs(frac - prev) / max(prev, 1e-12) < 1e-9:
                break
            prev = frac
        rho2 = float(frac)
        print(f"{label}: power-iteration |rho| ~ {rho2:.4f}")
        return rho2


def col_norm(W: sp.sparray) -> sp.sparray:
    """Attention normalization per reading (3): each neuron's incoming affinity
    weights sum to 1 (the softmax denominators), i.e. W columns are scaled to
    unit l1 norm. This is the faithful graph analog of the paper's b=sum w_i V_i
    with w_i the softmax attention weights. All-zero columns (pure-source
    neurons) are left at zero: they receive no attention, so no normalization."""
    s = np.asarray(np.abs(W).sum(axis=0)).ravel()
    z = np.where(s > 0)[0]
    with np.errstate(divide="ignore"):
        d_inv = np.where(s > 0, 1.0 / s, 0.0)
    Wn = W @ sp.diags(d_inv, 0)
    return Wn.tocsr()


def run(ds: str, signed: bool = False) -> dict:
    if ds == "malecns":
        W, meta = load_malecns(signed=signed)
        if signed:
            meta["signed"] = True
    else:
        W, meta = LOADERS[ds]()
    return _run(W=W, meta=meta, ds=ds)


def _run(W: sp.sparray, meta: dict, ds: str) -> dict:
    W = W.tocsr().astype(np.float64)
    N = W.shape[0]
    knob = meta.get("signed", False)
    Wb = (W != 0).astype(np.float64)  # adjacency mask

    n_deg_out = np.diff(Wb.indptr)            # presynaptic partners of i = row i
    n_deg_in = np.asarray(Wb.sum(axis=0)).ravel()  # postsynaptic targets of i
    nnz = int(W.nnz)
    density = nnz / (N * N)

    rng = np.random.default_rng(0)
    k = 2
    x = (rng.random(N) < 0.10).astype(np.float64)  # 10% active "person"

    drive = W.T @ x                     # signed sum of active presyn weights into j
    count = Wb.T @ x                    # number of distinct active presyn into j
    f_ca = (drive >= k).astype(np.float64)
    g_att = (count >= k).astype(np.float64)
    agree = float(np.mean(f_ca == g_att))
    print(f"\nthreshold(+{k}) vs hard-attention(count>={k}): "
          f"f_ca active={int(f_ca.sum())}, g_att active={int(g_att.sum())}, "
          f"agreement={agree:.3f}")

    # class-3 orbit: 20 steps from a fresh 10% blow-up, both rules.
    g0 = (rng.random(N) < 0.10).astype(np.float64)
    orbits = {}
    for label, step in [("thr", lambda s: (W.T @ s >= k).astype(np.float64)),
                        ("att", lambda s: (Wb.T @ s >= k).astype(np.float64))]:
        g = g0.copy()
        acts = []
        for _ in range(20):
            g = step(g)
            acts.append(float(g.mean()))
        orbits[label] = {"first8": [round(a, 4) for a in acts[:8]],
                         "final": float(acts[-1]), "min": float(min(acts)),
                         "max": float(max(acts))}
        print(f"orbit[{label}]: first8={orbits[label]['first8']} "
              f"final={orbits[label]['final']:.3f} min={orbits[label]['min']:.3f} "
              f"max={orbits[label]['max']:.3f}")

    signed = knob
    result = {
        "dataset": ds,
        "n_neurons": N,
        "n_synapses_total": float(W.sum() if not signed else float(np.abs(W.data).sum())),
        "n_signed_sum": float(W.sum()) if signed else None,
        "nnz_edges": nnz,
        "density": density,
        "signed": signed,
        "out_degree": {"min": int(n_deg_out.min()), "median": float(np.median(n_deg_out)),
                       "max": int(n_deg_out.max())},
        "in_degree": {"min": int(n_deg_in.min()), "median": float(np.median(n_deg_in)),
                      "max": int(n_deg_in.max())},
        "graph_ca_attention_agreement": agree,
        "orbits": orbits,
    }

    if signed:
        for label, what, wmat in [
            ("abs", "unsigned magnitudes", sp.csr_matrix((np.abs(W.data), W.indices, W.indptr), shape=W.shape)),
            ("sgn", "signed exc/inh", W)]:
            rho = spectral_radius(wmat, "LM", f"{ds}[{label}]")
            result[f"spectral_radius_{label}"] = rho
        for label, what, wmat in [
            ("abs", "unsigned magnitudes", sp.csr_matrix((np.abs(W.data), W.indices, W.indptr), shape=W.shape)),
            ("sgn", "signed exc/inh", W)]:
            cn = col_norm(wmat)
            rho = spectral_radius(cn, "LM", f"{ds}[colnorm-{label}]")
            result[f"spectral_radius_colnorm_{label}"] = rho
    else:
        rho = spectral_radius(W, "LM", ds)
        result["spectral_radius"] = rho
        cn = col_norm(W)
        rho = spectral_radius(cn, "LM", f"{ds}[colnorm]")
        result["spectral_radius_colnorm"] = rho

    OUT = OUTDIR / f"connectome_probe_{ds}.json"
    OUT.write_text(json.dumps(result, indent=2, sort_keys=True), encoding="utf-8")
    print(f"\nwrote {OUT}")
    return result


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--ds", choices=sorted(LOADERS), required=True)
    ap.add_argument("--signed", action="store_true",
                    help="apply neurotransmitter signs (male-cns uses consensus_nt)")
    args = ap.parse_args()
    run(args.ds, signed=args.signed)


if __name__ == "__main__":
    main()