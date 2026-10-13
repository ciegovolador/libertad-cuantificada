"""Proposición 23(v), the ray-degree law, at k = 3 on F (`analysis/ray_degree_law_probe.py`).

The law is mechanized (`coq/theories/RayDegreeLaw.v`); this guards the measured instance the
paper cites: three-factor rules with ordinary weight decay (k = 3, m = 2), where the law predicts
the own-ray curvature (2 - k) mu - k^2 Var/(T^2 |theta_X|^2) < 0 at every stationary point.
The gradient check runs live (seconds); the multistart (~20 min) is read from its artifact, and a
regenerated artifact that contradicts the paper fails here.
"""

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
ARTIFACT = ROOT / "artifacts" / "ray_degree_law_probe.json"


def test_three_factor_gradient_is_the_gradient():
    import ray_degree_law_probe as probe

    assert probe.gradient_check() < 1e-6


def test_measured_curvature_is_the_law_and_is_negative():
    out = json.loads(ARTIFACT.read_text(encoding="utf-8"))
    assert out["k"] == 3 and out["penalty_degree"] == 2
    assert out["n_rays"] >= 2
    assert out["max_abs_direct_minus_predicted"] < 1e-4
    assert out["max_direct"] < 0
    assert out["n_theorem1_i_instances"] == 0
