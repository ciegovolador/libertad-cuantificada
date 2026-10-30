"""First probe: run the paper's CA-bridge reading (3) on a real connectome.

Reading (3) from sources/fly-brain-as-p-exploration-2026-09-16.md:
the connectome IS a graph-CA -- each neuron has an arbitrary (graph)
neighborhood given by its presynaptic partners, with the synaptic weight
as the "rule table" (value). The paper's Proposicion 1 (CA = attention at
T->0) was proven for grid neighborhoods; this probe asks whether the
construction extends mechanically to the 3016-neuron larval graph:

  - board E  = activity state of the full connectome
  - pattern P = the active-neuron subset we follow
  - rule      = per-neuron thresholded attention over its presynaptic input

Output:
  - basic graph stats (degree distribution, sparsity, strong comps)
  - whether G_att(T->0) reproduces F_CA for a few local rules on the graph,
    i.e. whether hard attention argmax == hard-threshold graph update.

This is an EXPLORATION probe, not a theorem: it reports the empirical
agreement, it does not claim the paper's Proposicion 1 extends to graphs.
"""

from __future__ import annotations

import json
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data" / "raw" / "larval-drosophila-connectome"
OUT = ROOT / "artifacts" / "fly_brain_probe.json"

print("=== reading larval connectome ===")
# all-all_connectivity_matrix.csv: first column is neuron id, row headers in col 0
mat = np.loadtxt(DATA / "all-all_connectivity_matrix.csv",
                 delimiter=",", skiprows=1)
print(f"raw shape (with id col): {mat.shape}")
W = mat[:, 1:]  # W[i,j] = synapse count from neuron i (pre) to neuron j (post);
                # rows = presynaptic source, cols = postsynaptic target (Winding 2023)
print(f"W shape: {W.shape}, sum(synapses)={W.sum():.0f}, nnz={int(np.count_nonzero(W))}")

# W is directed; check asymmetry (pre->post edges that have no reciprocal)
Wb = W.astype(bool)
diff_nnz = int(np.count_nonzero(Wb & ~Wb.T))
print(f"directed edges (asymmetric vs transpose): {diff_nnz}")

n_deg_out = np.count_nonzero(Wb, axis=1)  # presynaptic partners of i = W[i,:]
n_deg_in = np.count_nonzero(Wb, axis=0)   # postsynaptic targets of i   = W[:,i]
print(f"out-degree: min={n_deg_out.min()} med={np.median(n_deg_out):.0f} max={n_deg_out.max()}")
print(f"in-degree : min={n_deg_in.min()} med={np.median(n_deg_in):.0f} max={n_deg_in.max()}")

# Read reading (3) => CA rule. Each neuron's update b_i = softmax over
# presynaptic partners weighted by affinity (query = own state). At T->0,
# argmax selects the strongest presynaptic input; hard-threshold equivalent.

# Simple graph-CA: binary activity x in {0,1}^N; update = majority of
# presynaptic partners above threshold (classical threshold rule), and the
# attention-at-T->0 analog: b = one-hot over the max-weight presynaptic input.
# Ask whether for a random weight matrix the two coincide (they should not,
# unlike the paper's one-hot-neighborhood construction -- graph neighborhoods
# overlap in arbitrary ways).

rng = np.random.default_rng(0)
N = W.shape[0]
x = (rng.random(N) < 0.1).astype(float)  # 10% active pattern (the "person")

# CA update (graph version of a threshold rule): active if >= k active inputs
k = 2
syn_in = W.T @ x   # presynaptic drive into each neuron (post = column)
f_ca = (syn_in >= k).astype(float)

# Attention at T->0: among the presynaptic partners of each neuron, pick the
# ONE with the strongest synapse that is currently active (neuron "attends" to
# its strongest active input) -> emits that synapse strength. Hard attention
# then activates the neuron if the emitted mass clears the same threshold.
emitted = np.zeros(N)
for i in range(N):
    presyn = np.where(W[:, i] > 0)[0]  # neurons j that synapse onto neuron i
    if len(presyn) == 0:
        continue
    act = presyn[x[presyn] > 0]
    if len(act) >= k:
        best = act[np.argmax(W[act, i])]  # strongest active presynaptic partner of i
        emitted[i] += W[best, i]

g_att = (emitted > 0).astype(float)

agree = float(np.mean(f_ca == g_att))
print(f"\n=== threshold rule vs hard attention on graph ===")
print(f"f_ca active: {int(f_ca.sum())}, g_att active: {int(g_att.sum())}")
print(f"agreement: {agree:.3f}")

# The paper's construction works because one-hot neighborhoods are disjoint
# per rule lookup. On a shared graph the two DAGs of computation differ --
# this disagreement is expected and is the honest scope note.

# --- Class-3 validation: is the connectome-as-CA capable of the paper's
# Wolfram/glider phenomenology, or only damp/spread? Run the graph rule
# (hard-attention update, the T->0 limit) for a few steps from a random
# blow-up pattern and measure activity (does it freeze, spread, or oscillate?).
print("\n=== graph-CA orbit: hard attention, 20 steps, 10% random init ===")
def graph_att_step(state):
    new = np.zeros_like(state)
    for i in range(N):
        presyn = np.where(W[:, i] > 0)[0]
        if len(presyn) == 0:
            continue
        act = presyn[state[presyn] > 0]
        if len(act) >= k:
            best = act[np.argmax(W[act, i])]
            new[i] = W[best, i]
    return new

def graph_thr_step(state):
    return (W.T @ state >= k).astype(float)

g0 = (rng.random(N) < 0.10).astype(float)
for label, step in [("att", graph_att_step), ("thr", graph_thr_step)]:
    g = g0.copy()
    acts = []
    for _ in range(20):
        g = (step(g) > 0).astype(float)
        acts.append(float(g.mean()))
    print(f"{label}: activity orbit = {[round(a, 3) for a in acts[:8]]}... "
          f"final {acts[-1]:.3f}, min {min(acts):.3f}, max {max(acts):.3f}")

result = {
    "n_neurons": int(N),
    "n_synapses_total": float(W.sum()),
    "nnz_edges": int(np.count_nonzero(W)),
    "out_degree": {"min": int(n_deg_out.min()), "median": float(np.median(n_deg_out)),
                   "max": int(n_deg_out.max())},
    "in_degree": {"min": int(n_deg_in.min()), "median": float(np.median(n_deg_in)),
                  "max": int(n_deg_in.max())},
    "graph_ca_attention_agreement": float(agree),
    "note": "exploration probe only; graph neighborhoods overlap, so the paper's "
            "one-hot bisimulation does not trivially extend. See source note §6.",
}

OUT.write_text(json.dumps(result, indent=2), encoding="utf-8")
print(f"\nwrote {OUT}")

if __name__ == "__main__":
    pass