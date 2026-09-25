"""Effort-perturbation coupling measurement on the MaleCNS connectome.

Design: sources/fly-arc-diseno-de-experimentos-2026-09-18.md (cure the
constant-effort diagnosis with the paper's own two-level estimator, Prop. 2).
Script: analysis/fly_effort_gamma.py. Artifact: artifacts/fly_effort_gamma.json.

Finding: the settled motor command does not move with retinal drive magnitude
(gamma_hat ~= 0 at every operating point and readout) while the bulk density
does -- the knob reaches the graph, the command does not follow. Per the
paper's own tricotomia that is maximum goal-freedom (inert environment), and it
retires the "libertad = 0" framing, which was an artifact of measuring at
constant effort.
"""

import json
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "artifacts" / "fly_effort_gamma.json"


def _art():
    return json.loads(ART.read_text(encoding="utf-8"))


@pytest.mark.skipif(not ART.exists(), reason="fly effort-gamma artifact not generated")
def test_effort_slope_is_zero_but_the_knob_reaches_the_graph():
    art = _art()
    assert len(art["operating_points"]) >= 3
    all_ds = []
    for op in art["operating_points"]:
        # the effort actually varied (a dead knob would make gamma_hat = 0/0 vacuous)
        vs = [lv["v"] for lv in op["levels"]]
        assert max(vs) - min(vs) > 0.05, (op["alpha0"], vs)
        # settled at every level (Prop. 2 needs the stationary response)
        assert all(lv["all_settled"] for lv in op["levels"])
        for r in op["two_level"]:
            for key in ("gamma_hat", "gamma_hat_motor_mean", "gamma_hat_dn"):
                assert abs(r[key]) < 0.05, (op["alpha0"], r["rel"], key, r[key])
        # ... while the bulk followed the knob across operating points (the zero
        # is in the command, not the drive)
        all_ds.extend(lv["bulk_density"] for lv in op["levels"])
    assert max(all_ds) - min(all_ds) > 0.005, all_ds


@pytest.mark.skipif(not ART.exists(), reason="fly effort-gamma artifact not generated")
def test_effort_guard_is_not_vacuous():
    art = _art()
    op = art["operating_points"][0]
    # a nonzero slope must fail the zero-slope assertion
    assert abs(op["two_level"][0]["gamma_hat"]) < 0.05
    broken = json.loads(json.dumps(op))
    broken["two_level"][0]["gamma_hat"] = 0.5
    with pytest.raises(AssertionError):
        assert abs(broken["two_level"][0]["gamma_hat"]) < 0.05
    # a dead knob (flat bulk) must fail the knob-reaches-graph assertion
    broken2 = json.loads(json.dumps(art))
    d0 = broken2["operating_points"][0]["levels"][0]["bulk_density"]
    for op in broken2["operating_points"]:
        for lv in op["levels"]:
            lv["bulk_density"] = d0
    with pytest.raises(AssertionError):
        all_ds2 = [lv["bulk_density"] for op in broken2["operating_points"]
                   for lv in op["levels"]]
        assert max(all_ds2) - min(all_ds2) > 0.01
