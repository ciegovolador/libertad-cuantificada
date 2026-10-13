"""Proposicion 23(iv): the factorized game, quotiented by its gauge, is the A-game with a
DEGREE-ONE penalty, and the ray saddle survives there.

Two guards:
- `analysis/gauge_quotient_check.py` (numpy, < 1 s) asserts on a constructed stationary point:
  balanced, |theta|^2/2 = ||A||_*, nuclear A-game stationary with negative ray curvature,
  Frobenius-squared A-game not even stationary, zero eigenvalues = orbit dimension.
- `artifacts/regularizer_degree_probe.json` (regenerable, ~40 min) records the coupled-F
  version; this test reads it and fails if a regeneration contradicts what the paper says.
"""

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_gauge_quotient_check_passes():
    r = subprocess.run([sys.executable, str(ROOT / "analysis" / "gauge_quotient_check.py")],
                       capture_output=True, text=True, timeout=120)
    assert r.returncode == 0, r.stdout + r.stderr
    assert "ALL CHECKS PASSED" in r.stdout


def test_regularizer_degree_artifact_matches_the_paper():
    a = json.loads((ROOT / "artifacts" / "regularizer_degree_probe.json").read_text())
    q = a["factorized_mapped_to_A"]
    assert q["n_points"] >= 2                             # both players non-trivial
    assert q["max_imbalance"] < 1e-6                      # stationary => balanced, on F
    assert q["max_rank_one_ratio"] < 1e-6                 # rank one
    assert q["max_half_theta_sq_minus_normA"] < 1e-6      # |theta|^2/2 = ||A||_F
    assert q["max_degree1_residual"] < 1e-6               # stationary for the quotient game
    assert q["max_kappa0_degree1"] < 0                    # and unstable there
    assert a["A_degree1_multistart"]["summary"]["n_theorem1_i_instances"] == 0
    assert a["A_degree2_from_scale_ray_no_nash_probe"]["n_theorem1_i_instances"] >= 1
