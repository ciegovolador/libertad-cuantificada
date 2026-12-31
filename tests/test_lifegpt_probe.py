"""LifeGPT as an instrument (PLAN-FALSABILIDAD.md open question 6 / P1.3 rung 5).

The measurements need the LifeGPT clone with its 51 MB checkpoint
(https://github.com/lamm-mit/LifeGPT, env LIFEGPT_DIR) and x-transformers;
both are author-time tooling, so the module skips without them — and, as with
the Coq toolchains, LIBERTAD_REQUIRE_LIFEGPT=1 turns the skip into a failure
so that a run you intend to trust cannot pass on a screen of `s`.

What is asserted is the mechanistic finding of analysis/lifegpt_probe.py:
Definición 1 is realized as single-offset, near-hard, state-independent
gather heads covering the whole Moore neighbourhood, with the rule downstream;
and Proposición 1's T -> 0 reading: cooling does not hurt, heating breaks it.
"""

import os
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

LIFEGPT = Path(os.environ.get("LIFEGPT_DIR", ROOT.parent / "scratch" / "LifeGPT"))
REQUIRE = os.environ.get("LIBERTAD_REQUIRE_LIFEGPT") == "1"


def _available() -> bool:
    try:
        import x_transformers  # noqa: F401
    except ImportError:
        return False
    import lifegpt_probe as lp

    return (LIFEGPT / lp.CKPT_REL).exists()


if not _available():
    if REQUIRE:
        pytest.fail(
            "LIBERTAD_REQUIRE_LIFEGPT=1 but the LifeGPT checkpoint or x-transformers is missing"
        )
    pytest.skip("LifeGPT checkpoint / x-transformers not available", allow_module_level=True)

import lifegpt_probe as lp  # noqa: E402


@pytest.fixture(scope="module")
def probe():
    net = lp.load_model(LIFEGPT)
    gs = lp.grids(2, seed=40)
    out_mass, in_mass, live_w, dead_w = lp.routing(net, gs, stride=8)
    return net, gs, out_mass, in_mass, live_w, dead_w


def test_checkpoint_plays_life(probe):
    net, gs, *_ = probe
    assert lp.teacher_forced_accuracy(net, gs) > 0.995


def test_every_moore_offset_has_a_dedicated_gather_head(probe):
    _, _, out_mass, in_mass, _, _ = probe
    covered = set()
    for lay in range(12):
        for h in range(8):
            o = int(out_mass[lay, h].argmax())
            if out_mass[lay, h, o] > 0.4:
                covered.add(lp.OFFSETS[o])
            o2 = int(in_mass[lay, h].argmax())
            if in_mass[lay, h, o2] > 0.4:
                covered.add(lp.CAUSAL_PAST[o2])
    assert set(lp.MOORE) <= covered


def test_gather_heads_are_near_hard_and_state_independent(probe):
    _, _, out_mass, _, live_w, dead_w = probe
    hard = 0
    for lay in range(12):
        for h in range(8):
            o = int(out_mass[lay, h].argmax())
            if lp.OFFSETS[o] in lp.MOORE and lp.OFFSETS[o] != (0, 0) and out_mass[lay, h, o] > 0.75:
                hard += 1
                # weight on a live neighbour ~ weight on a dead one: position, not content
                assert abs(live_w[lay, h] - dead_w[lay, h]) < 0.03
    assert hard >= 4


def test_causal_split_of_the_neighbourhood(probe):
    # the causally past offsets are gathered on the input side by some head
    _, _, _, in_mass, _, _ = probe
    best = {
        o: max(in_mass[lay, h, k] for lay in range(12) for h in range(8))
        for k, o in enumerate(lp.CAUSAL_PAST)
    }
    assert best[(-1, 0)] > 0.9 and best[(0, -1)] > 0.6 and best[(-1, -1)] > 0.6


def test_cooling_keeps_the_rule_and_heating_breaks_it(probe):
    import x_transformers.x_transformers as xt

    net, gs, *_ = probe
    attns = [m for m in net.modules() if isinstance(m, xt.Attention)]
    base = attns[0].attend.scale
    acc = {}
    for temp in (0.5, 1.0, 2.0, 5.0):
        for a in attns:
            a.attend.scale = base / temp
        acc[temp] = lp.teacher_forced_accuracy(net, gs)
    for a in attns:
        a.attend.scale = base
    assert acc[0.5] > 0.99 and acc[1.0] > 0.99
    assert acc[2.0] < 0.9 and acc[5.0] < 0.8


def test_gather_heads_are_causally_necessary(probe):
    # zeroing the gather heads destroys the rule; zeroing as many random other
    # heads does not (the mechanistic claim is causal, not correlational)
    net, gs, out_mass, in_mass, _, _ = probe
    gather = []
    for lay in range(12):
        for h in range(8):
            o = int(out_mass[lay, h].argmax())
            if out_mass[lay, h, o] > 0.4:
                gather.append({"layer": lay, "head": h, "offset": list(lp.OFFSETS[o])})
            o2 = int(in_mass[lay, h].argmax())
            if in_mass[lay, h, o2] > 0.4:
                gather.append({"layer": lay, "head": h, "offset": list(lp.CAUSAL_PAST[o2])})
    res = lp.knockout_ablation(net, gs, gather, trials=2)
    assert res["gather_heads_knocked_out"] < 0.7
    assert min(res["random_non_gather_heads_knocked_out"]) > 0.85


def test_melting_temperatures_bracket_the_accuracy_collapse(probe):
    # SoftmaxGatherMargin.v: a gather head keeps w_t >= 1/2 up to T_m = gap/ln m.
    # The measured T_m of the Moore gather heads must sit inside the window in
    # which the accuracy collapses (cooling is free, T >= 3 is the plateau).
    net, gs, out_mass, _, _, _ = probe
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
                        "offset": list(lp.OFFSETS[o]),
                    }
                )
    melt = lp.melting_temperatures(net, gs, gather, stride=6)
    tms = [m["melting_T_median"] for m in melt]
    assert tms and min(tms) > 1.0 and max(tms) < 3.0
    assert min(tms) < 1.6  # the weakest head melts where the collapse begins
    # the theorem's guarantee is sufficient: cell by cell it never exceeds the measured crossing
    assert all(m["guarantee_never_exceeds_melting"] for m in melt)
    assert all(m["guaranteed_T_median"] < m["melting_T_median"] for m in melt)


def test_rule_lives_in_the_mlps_collectively(probe):
    net, gs, *_ = probe
    res = lp.mlp_ablation(net, gs)
    assert res["all_mlps_zeroed"] < 0.8
    assert min(res["single_mlp_zeroed"]) > 0.9  # redundant: no single MLP is necessary


def test_near_hard_heads_obey_the_covariance_bound(probe):
    # NearHardHeadCovarianceBound.v: |Cov_w(v,k)| <= 2 (1 - w_max) D_v D_k, and the
    # symmetric part has no definite sign (neither reinforced nor satiated)
    net, gs, out_mass, _, _, _ = probe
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
                        "offset": list(lp.OFFSETS[o]),
                    }
                )
    res = lp.covariance_response(net, gs, gather, stride=64)
    assert res["gather_heads"]["max_bound_ratio"] <= 1.0
    assert res["other_heads"]["max_bound_ratio"] <= 1.0
    assert (
        res["gather_heads"]["mean_max_eig_sym"] > 0 and res["gather_heads"]["mean_min_eig_sym"] < 0
    )
    # the hardest heads respond least: covariance grows with 1 - w_max
    rows = sorted(res["per_gather_head"], key=lambda r: r["one_minus_wmax"])
    assert rows[0]["cov_fro"] < rows[-1]["cov_fro"]


def test_gather_heads_are_sequence_offset_heads_and_row_wrap_is_the_gap(probe):
    # hard gathers cover all 8 toroidal neighbours for most cells (column wrap
    # is free: flat offsets +-31/+-33), and what they miss sits on the row wrap
    net, gs, out_mass, in_mass, _, _ = probe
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
                        "offset": list(lp.OFFSETS[o]),
                    }
                )
            o2 = int(in_mass[lay, h].argmax())
            if in_mass[lay, h, o2] > 0.4:
                gather.append(
                    {
                        "layer": lay,
                        "head": h,
                        "side": "input",
                        "offset": list(lp.CAUSAL_PAST[o2]),
                    }
                )
    res = lp.toroidal_coverage(net, gs, gather)
    assert res["cells_fully_covered"] > 0.7 * 1024
    assert res["misses_on_rows_0_and_31"] >= 0.25 * res["misses_total"]
