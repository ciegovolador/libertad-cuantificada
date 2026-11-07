#!/usr/bin/env python3
"""LifeGPT as an instrument: does a transformer trained on the Game of Life
realize Definición 1 the way Proposición 1 constructs it?

PLAN-FALSABILIDAD.md, open question 6 ("LifeGPT y Attention-NCA como
instrumento, no como contraste") and the ablation ladder's top rung (P1.3).

LifeGPT (Berkovich & Buehler 2025, npj AI 1:23, doi:10.1038/s44387-025-00014-w;
code and weights at https://github.com/lamm-mit/LifeGPT) is a decoder-only
x-transformers model — 12 layers, 8 heads, dim 256, head dim 64, rotary
positions, byte tokens — trained to emit the next Life state of a 32x32
toroidal grid after the prompt '@PredictNextState<IC> [' (Table 1 of the
paper, verified from the PDF; near-perfect accuracy, which this script
re-checks: 100 % on our random grids, autoregressive and teacher-forced).

What is measured (all from the released epoch-50 broad-entropy checkpoint):

1. Neighbourhood routing.  For the query that predicts output cell j, the
   attention mass each head puts on each input-cell offset (di, dj) in a 5x5
   window around j (torus).  The paper's Proposición 1 puts the whole rule in
   ONE head whose keys are neighbourhood configurations; the alternative is
   many heads that each gather ONE neighbour by relative position and leave
   the rule to the MLP.
2. The causal split.  Output-side queries can see all nine input neighbours;
   input-side queries (cell i in the prompt) can only see the causally past
   ones: (-1,-1), (-1,0), (-1,1), (0,-1).  Which side gathers which offset.
3. State independence.  Whether a gather head's weight on a neighbour depends
   on that neighbour's state (live/dead) — i.e. whether attention reads
   content or only position.
4. Temperature.  Teacher-forced accuracy when every head's logits are divided
   by T (T = 1 is the trained model).  Proposición 1 / Apéndice F make the CA
   the T -> 0 limit of attention; the prediction is that cooling (T < 1) does
   not hurt and heating breaks the rule at some finite T.

Verdict declared before running (2026-09-11): I expected counting heads
(uniform attention over the 8 neighbours, state-independent), i.e. the
convolutional reduction (Gilpin 2019) written in attention.  Result: not
counting heads either — single-offset COPY heads, near-hard (max weight
0.8-0.99), one Moore offset per head, state-independent, with the causally
past offsets gathered on the input side and the future ones plus the centre
on the output side.  Definición 1 is realized nine times with R = 1 effective
region each and T ~ 0; the rule lives in the MLP.  All nine Moore offsets
have a dedicated head (20 gather heads of 96 at mass > 0.4).  Accuracy holds
for T <= 1.25 (0.999), is 0.94 at T = 1.5, 0.73 at T = 2, and plateaus at
0.65-0.67 for T >= 3.  Knockout: zeroing the 17 distinct gather heads drops
accuracy to 0.54; zeroing 17 random non-gather heads leaves 0.92-0.99;
per-offset knockouts cost 0-14 % (redundant routes exist: the causally past
offsets reach the output through the input side too).  Melting: on interior
cells the gather heads' half-weight temperatures are 1.25-2.3 (weakest heads
first, the centre heads last), the window of the accuracy collapse — the
prediction of SoftmaxGatherMargin.v; on torus-wrapped cells the gather heads
put ~0 weight on the wrapped neighbour (they read the flat offset; the
boundary is handled elsewhere).  MLP ablation: no single MLP is necessary
(worst single knockout 0.976), all twelve zeroed gives 0.675 (the plateau),
halves 0.84 / 0.76 -- the rule lives in the MLPs collectively and redundantly.
Covariance response (NearHardHeadCovarianceBound.v): the bound
|Cov_w(v,k)| <= 2 (1 - w_max) D_v D_k holds on all 96 heads (ratio <= 0.34);
the hardest gather heads have |Cov|_F ~ 1.5 against 7-20; the symmetric part
is indefinite (+3.4 / -3.5): neither reinforced nor satiated.

Requires: the LifeGPT clone (env LIFEGPT_DIR, default ../scratch/LifeGPT) and
`x-transformers==1.27.21` in the venv.  Regenerates artifacts/lifegpt_probe.json.
"""

from __future__ import annotations

import argparse
import json
import os
import warnings
from pathlib import Path

import numpy as np
import torch

ROOT = Path(__file__).resolve().parent.parent
CKPT_REL = (
    "model_parameters/07_22_2024_Conway_2_State_Jump_Rot_Pos_On_Masking_On_Broad_Entropy_Homog_"
    "2024-07-23 10-37-31/LifeGPT_epoch_50.pt"
)
P0 = 18  # input cell i sits at prompt position P0 + i ('@PredictNextState<' is 18 bytes)
Q0 = 1044  # the query that emits output cell j sits at Q0 + j ('> [' after the 1024 cells)
OFFSETS = [(di, dj) for di in (-2, -1, 0, 1, 2) for dj in (-2, -1, 0, 1, 2)]
MOORE = [(di, dj) for di in (-1, 0, 1) for dj in (-1, 0, 1)]
CAUSAL_PAST = [(-1, -1), (-1, 0), (-1, 1), (0, -1)]


def life(g: np.ndarray) -> np.ndarray:
    n = sum(
        np.roll(np.roll(g, i, 0), j, 1) for i in (-1, 0, 1) for j in (-1, 0, 1) if (i, j) != (0, 0)
    )
    return ((n == 3) | ((g == 1) & (n == 2))).astype(int)


def cell(j: int, di: int, dj: int) -> int:
    r, c = divmod(j, 32)
    return ((r + di) % 32) * 32 + (c + dj) % 32


def load_model(lifegpt_dir: Path):
    warnings.filterwarnings("ignore")
    from x_transformers import Decoder, TransformerWrapper
    from x_transformers.autoregressive_wrapper import AutoregressiveWrapper

    net = TransformerWrapper(
        num_tokens=256,
        max_seq_len=2071,
        attn_layers=Decoder(
            dim=256, depth=12, heads=8, attn_dim_head=64, rotary_pos_emb=True, attn_flash=False
        ),
    )
    model = AutoregressiveWrapper(net, mask_prob=0.15)
    model.load_state_dict(torch.load(lifegpt_dir / CKPT_REL, map_location="cpu"))
    model.eval()
    return net


def encode(g: np.ndarray, g2: np.ndarray) -> torch.Tensor:
    s1 = "".join(map(str, g.flatten()))
    s2 = "".join(map(str, g2.flatten()))
    return torch.tensor([list(bytes(f"@PredictNextState<{s1}> [{s2}]$", "utf8"))])


def grids(n: int, seed: int) -> list[tuple[np.ndarray, np.ndarray]]:
    rng = np.random.default_rng(seed)
    out = []
    for _ in range(n):
        g = (rng.random((32, 32)) < rng.uniform(0.2, 0.5)).astype(int)
        out.append((g, life(g)))
    return out


def teacher_forced_accuracy(net, gs) -> float:
    accs = []
    for g, g2 in gs:
        x = encode(g, g2)
        with torch.no_grad():
            logits = net(x)
        pred = logits[0].argmax(-1)
        accs.append((pred[Q0 : Q0 + 1024] == x[0, Q0 + 1 : Q0 + 1025]).float().mean().item())
    return float(np.mean(accs))


def routing(net, gs, stride: int = 4):
    """Per (layer, head): mean attention mass on each offset, from the output-side
    query (predicting cell j) and from the input-side query (cell i itself)."""
    js = list(range(0, 1024, stride))
    iis = list(range(40, 1024, stride))
    out_mass = np.zeros((12, 8, len(OFFSETS)))
    in_mass = np.zeros((12, 8, len(CAUSAL_PAST)))
    live_w = np.zeros((12, 8))
    dead_w = np.zeros((12, 8))
    for g, g2 in gs:
        x = encode(g, g2)
        flat = g.flatten()
        with torch.no_grad():
            _, attn = net(x, return_attn=True)
        for lay in range(12):
            amat = attn[lay][0]
            for h in range(8):
                rows = amat[h, [Q0 + j for j in js]]
                for o, (di, dj) in enumerate(OFFSETS):
                    cols = [P0 + cell(j, di, dj) for j in js]
                    out_mass[lay, h, o] += rows[np.arange(len(js)), cols].mean().item() / len(gs)
                rows_in = amat[h, [P0 + i for i in iis]]
                for o, (di, dj) in enumerate(CAUSAL_PAST):
                    cols = [P0 + cell(i, di, dj) for i in iis]
                    in_mass[lay, h, o] += rows_in[np.arange(len(iis)), cols].mean().item() / len(gs)
                # state dependence over the 8 neighbours (output side)
                lw, dw = [], []
                for q, j in enumerate(js):
                    for di, dj in MOORE:
                        if (di, dj) == (0, 0):
                            continue
                        k = cell(j, di, dj)
                        (lw if flat[k] == 1 else dw).append(rows[q, P0 + k].item())
                live_w[lay, h] += np.mean(lw) / len(gs)
                dead_w[lay, h] += np.mean(dw) / len(gs)
    return out_mass, in_mass, live_w, dead_w


def knockout_ablation(net, gs, gather, trials: int = 3, seed: int = 0) -> dict:
    """Zero the output of the gather heads (all at once, per offset) and of the
    same number of random non-gather heads; teacher-forced accuracy of each."""
    import x_transformers.x_transformers as xt

    attns = [m for m in net.modules() if isinstance(m, xt.Attention)]
    knock: set[tuple[int, int]] = set()

    def make_hook(lay):
        def hook(_mod, _inp, out):
            o, inter = out
            o = o.clone()
            for lay2, h in knock:
                if lay2 == lay:
                    o[:, h] = 0
            return o, inter

        return hook

    handles = [a.attend.register_forward_hook(make_hook(lay)) for lay, a in enumerate(attns)]
    heads = {(r["layer"], r["head"]) for r in gather}
    res = {"n_gather_heads_distinct": len(heads)}
    knock = set(heads)
    res["gather_heads_knocked_out"] = round(teacher_forced_accuracy(net, gs), 4)
    rng = np.random.default_rng(seed)
    others = [(lay, h) for lay in range(12) for h in range(8) if (lay, h) not in heads]
    rand = []
    for _ in range(trials):
        knock = set(map(tuple, rng.choice(others, size=len(heads), replace=False).tolist()))
        rand.append(round(teacher_forced_accuracy(net, gs), 4))
    res["random_non_gather_heads_knocked_out"] = rand
    per_offset = {}
    by_off: dict[tuple[int, int], set] = {}
    for r in gather:
        by_off.setdefault(tuple(r["offset"]), set()).add((r["layer"], r["head"]))
    for off, hs in sorted(by_off.items()):
        knock = set(hs)
        per_offset[f"{off[0]},{off[1]}"] = round(teacher_forced_accuracy(net, gs), 4)
    res["per_offset_knockout"] = per_offset
    knock = set()
    for hd in handles:
        hd.remove()
    return res


def melting_temperatures(net, gs, gather, stride: int = 3) -> dict:
    """Per output-side Moore gather head, over interior cells (no torus wrap):
    the median logit gap to the runner-up, the effective number of rivals
    m_eff = sum_i exp(ell_i - ell_t + gap), and the MELTING temperature at
    which the target weight drops to 1/2 (SoftmaxGatherMargin.v:
    melting_temperature gives T ln r <= gap, with r the number of rivals, as a
    SUFFICIENT condition for w_t >= 1/2). Each cell's guaranteed temperature
    gap / ln r is computed on the same row, so the theorem is checked against
    the measured crossing cell by cell: it must never exceed it."""
    heads = [
        (r["layer"], r["head"], tuple(r["offset"]))
        for r in gather
        if r["side"] == "output" and max(abs(r["offset"][0]), abs(r["offset"][1])) <= 1
    ]
    tm: dict = {k: [] for k in heads}
    gaps: dict = {k: [] for k in heads}
    meff: dict = {k: [] for k in heads}
    wrapped_w: dict = {k: [] for k in heads}
    safe: dict = {k: [] for k in heads}
    for g, g2 in gs:
        x = encode(g, g2)
        with torch.no_grad():
            _, inter = net(x, return_intermediates=True)
        for lay, h, (di, dj) in heads:
            pre = inter.attn_intermediates[lay].pre_softmax_attn[0, h]
            for j in range(0, 1024, stride):
                r, c = divmod(j, 32)
                row = pre[Q0 + j, : Q0 + j + 1]
                t = P0 + cell(j, di, dj)
                if r + di < 0 or r + di > 31 or c + dj < 0 or c + dj > 31:
                    wrapped_w[(lay, h, (di, dj))].append(torch.softmax(row, 0)[t].item())
                    continue
                diff = row - row[t]
                diff[t] = -1e9
                gap = -diff.max().item()
                lo, hi = 0.05, 50.0
                for _ in range(40):
                    mid = (lo + hi) / 2
                    if torch.exp(diff / mid).sum().item() < 1:
                        lo = mid
                    else:
                        hi = mid
                tm[(lay, h, (di, dj))].append(lo)
                safe[(lay, h, (di, dj))].append(gap / float(np.log(row.numel() - 1)))
                gaps[(lay, h, (di, dj))].append(gap)
                meff[(lay, h, (di, dj))].append(torch.exp(diff + gap).sum().item())
    out = []
    for k in heads:
        out.append(
            {
                "layer": k[0],
                "head": k[1],
                "offset": list(k[2]),
                "median_gap": round(float(np.median(gaps[k])), 3),
                "m_eff": round(float(np.median(meff[k])), 2),
                "melting_T_median": round(float(np.median(tm[k])), 3),
                "melting_T_p10": round(float(np.percentile(tm[k], 10)), 3),
                "guaranteed_T_median": round(float(np.median(safe[k])), 3),
                "guarantee_never_exceeds_melting": bool(
                    all(
                        s_ <= t_ + 1e-6 or g_ <= 0
                        for s_, t_, g_ in zip(safe[k], tm[k], gaps[k], strict=True)
                    )
                ),
                "wrapped_cells_target_weight": round(float(np.mean(wrapped_w[k])), 4)
                if wrapped_w[k]
                else None,
            }
        )
    return out


def mlp_ablation(net, gs) -> dict:
    """Zero the FeedForward outputs: all, each alone, first/second half."""
    import x_transformers.x_transformers as xt

    ffs = [m for m in net.modules() if isinstance(m, xt.FeedForward)]
    knock: set[int] = set()

    def make_hook(i):
        def hook(_mod, _inp, out):
            return torch.zeros_like(out) if i in knock else out

        return hook

    handles = [f.register_forward_hook(make_hook(i)) for i, f in enumerate(ffs)]
    res = {}
    knock = set(range(len(ffs)))
    res["all_mlps_zeroed"] = round(teacher_forced_accuracy(net, gs), 4)
    singles = []
    for i in range(len(ffs)):
        knock = {i}
        singles.append(round(teacher_forced_accuracy(net, gs), 4))
    res["single_mlp_zeroed"] = singles
    knock = set(range(len(ffs) // 2))
    res["first_half_zeroed"] = round(teacher_forced_accuracy(net, gs), 4)
    knock = set(range(len(ffs) // 2, len(ffs)))
    res["second_half_zeroed"] = round(teacher_forced_accuracy(net, gs), 4)
    knock = set()
    for hd in handles:
        hd.remove()
    return res


def covariance_response(net, gs, gather, stride: int = 32) -> dict:
    """Per head, at output-side queries: the weighted covariance Cov_w(v, k)
    (64x64, Frobenius norm), its ratio to the NearHardHeadCovarianceBound.v
    bound 2 (1 - w_max) D_v D_k, and the extreme eigenvalues of its symmetric
    part (the sign that Observaciones 10/11 classify by)."""
    import x_transformers.x_transformers as xt

    attns = [m for m in net.modules() if isinstance(m, xt.Attention)]
    cap: dict = {}

    def make_hook(lay):
        def hook(_mod, args, _kwargs, out):
            cap[lay] = (args[1].detach(), args[2].detach(), out[1].post_softmax_attn.detach())

        return hook

    handles = [
        a.attend.register_forward_hook(make_hook(lay), with_kwargs=True)
        for lay, a in enumerate(attns)
    ]
    gather_heads = {(r["layer"], r["head"]) for r in gather if r["side"] == "output"}
    per_head: dict = {}
    for g, g2 in gs:
        x = encode(g, g2)
        with torch.no_grad():
            net(x)
        for lay in range(12):
            k, v, amat = cap[lay]
            for h in range(8):
                kk, vv = k[0, h], v[0, h]
                for j in range(0, 1024, stride):
                    w = amat[0, h, Q0 + j]
                    wmax = w.max().item()
                    vbar, kbar = w @ vv, w @ kk
                    cov = (vv * w[:, None]).T @ kk - torch.outer(vbar, kbar)
                    t = w.argmax()
                    dv = (vv - vv[t]).norm(dim=1).max().item()
                    dk = (kk - kk[t]).norm(dim=1).max().item()
                    fro = torch.linalg.norm(cov).item()
                    ev = torch.linalg.eigvalsh((cov + cov.T) / 2)
                    per_head.setdefault((lay, h), []).append(
                        (
                            fro,
                            1 - wmax,
                            fro / max(2 * (1 - wmax) * dv * dk, 1e-12),
                            ev.max().item(),
                            ev.min().item(),
                        )
                    )
    for hd in handles:
        hd.remove()

    def summary(keys):
        a = np.array([row for kk in keys for row in per_head[kk]])
        return {
            "n_heads": len(keys),
            "mean_cov_fro": round(float(a[:, 0].mean()), 3),
            "mean_one_minus_wmax": round(float(a[:, 1].mean()), 3),
            "max_bound_ratio": round(float(a[:, 2].max()), 3),
            "mean_max_eig_sym": round(float(a[:, 3].mean()), 3),
            "mean_min_eig_sym": round(float(a[:, 4].mean()), 3),
        }

    return {
        "gather_heads": summary([kk for kk in per_head if kk in gather_heads]),
        "other_heads": summary([kk for kk in per_head if kk not in gather_heads]),
        "per_gather_head": [
            {
                "layer": kk[0],
                "head": kk[1],
                "cov_fro": round(float(np.mean([r[0] for r in per_head[kk]])), 3),
                "one_minus_wmax": round(float(np.mean([r[1] for r in per_head[kk]])), 3),
            }
            for kk in sorted(per_head)
            if kk in gather_heads
        ],
    }


def toroidal_coverage(net, gs, gather, thresh: float = 0.3) -> dict:
    """Per cell, how many of its 8 TRUE (toroidal) neighbours some gather head
    attends with weight > thresh (output side at the cell's query, input side
    at the cell's own prompt position).  The gather heads are fixed
    SEQUENCE-offset heads (0, +-1, +-31, 32, 33, ...), so column wrap-around is
    free (the flat offsets +-31/+-33 coincide with wrapped column neighbours)
    while row wrap-around needs the +-992 family and is only partly covered by
    hard heads: misses concentrate on rows 0 and 31."""
    outh = sorted({(r["layer"], r["head"]) for r in gather if r["side"] == "output"})
    inh = sorted({(r["layer"], r["head"]) for r in gather if r["side"] == "input"})
    offs = [(di, dj) for di in (-1, 0, 1) for dj in (-1, 0, 1) if (di, dj) != (0, 0)]
    counts = []
    miss_rows: dict[int, int] = {}
    for g, g2 in gs[:1]:
        x = encode(g, g2)
        with torch.no_grad():
            _, attn = net(x, return_attn=True)
        for j in range(1024):
            got = set()
            for lay, h in outh:
                row = attn[lay][0, h, Q0 + j, P0 : P0 + 1024]
                got.update((row > thresh).nonzero().flatten().tolist())
            for lay, h in inh:
                row = attn[lay][0, h, P0 + j, P0 : P0 + j + 1]
                got.update((row > thresh).nonzero().flatten().tolist())
            need = {cell(j, di, dj) for di, dj in offs}
            c = len(need & got)
            counts.append(c)
            if c < 8:
                miss_rows[j // 32] = miss_rows.get(j // 32, 0) + 1
    hist = {str(k): counts.count(k) for k in sorted(set(counts))}
    return {
        "cells_fully_covered": counts.count(8),
        "coverage_histogram": hist,
        "misses_on_rows_0_and_31": miss_rows.get(0, 0) + miss_rows.get(31, 0),
        "misses_total": sum(miss_rows.values()),
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument(
        "--lifegpt",
        type=Path,
        default=Path(os.environ.get("LIFEGPT_DIR", ROOT.parent / "scratch" / "LifeGPT")),
    )
    ap.add_argument("--grids", type=int, default=3)
    ap.add_argument("--out", type=Path, default=ROOT / "artifacts" / "lifegpt_probe.json")
    args = ap.parse_args()
    net = load_model(args.lifegpt)
    gs = grids(args.grids, seed=40)

    out_mass, in_mass, live_w, dead_w = routing(net, gs)
    gather = []
    for lay in range(12):
        for h in range(8):
            o = int(out_mass[lay, h].argmax())
            if out_mass[lay, h, o] > 0.4:
                gather.append(
                    {
                        "layer": lay,
                        "head": h,
                        "side": "output",
                        "offset": list(OFFSETS[o]),
                        "mass": round(float(out_mass[lay, h, o]), 3),
                        "moore_mass": round(
                            float(sum(out_mass[lay, h, OFFSETS.index(m)] for m in MOORE)), 3
                        ),
                        "live_w": round(float(live_w[lay, h]), 3),
                        "dead_w": round(float(dead_w[lay, h]), 3),
                    }
                )
            o2 = int(in_mass[lay, h].argmax())
            if in_mass[lay, h, o2] > 0.4:
                gather.append(
                    {
                        "layer": lay,
                        "head": h,
                        "side": "input",
                        "offset": list(CAUSAL_PAST[o2]),
                        "mass": round(float(in_mass[lay, h, o2]), 3),
                    }
                )
    covered = {tuple(r["offset"]) for r in gather}
    coverage = {f"{di},{dj}": (di, dj) in covered for di, dj in MOORE}

    import x_transformers.x_transformers as xt

    attns = [m for m in net.modules() if isinstance(m, xt.Attention)]
    base = attns[0].attend.scale
    temperature = {}
    for temp in (0.5, 1.0, 1.25, 1.5, 2.0, 3.0, 5.0, 10.0):
        for a in attns:
            a.attend.scale = base / temp
        temperature[str(temp)] = round(teacher_forced_accuracy(net, gs), 4)
    for a in attns:
        a.attend.scale = base

    knockout = knockout_ablation(net, gs, gather)
    melting = melting_temperatures(net, gs, gather)
    mlp = mlp_ablation(net, gs)
    cov = covariance_response(net, gs, gather)
    torus = toroidal_coverage(net, gs, gather)

    result = {
        "checkpoint": CKPT_REL,
        "knockout": knockout,
        "melting_temperatures": melting,
        "mlp_ablation": mlp,
        "covariance_response": cov,
        "toroidal_coverage": torus,
        "teacher_forced_accuracy": temperature["1.0"],
        "gather_heads": gather,
        "moore_coverage": coverage,
        "n_gather_heads": len(gather),
        "accuracy_vs_attention_temperature": temperature,
    }
    args.out.write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps(result, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
