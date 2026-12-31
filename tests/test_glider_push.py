"""The glider image of the second freedom is measured, not assumed (2026-11-12).

`analysis/glider_push.py`: every single-cell push that touches a glider destroys it. The paper's §2.3
and §1 say so; this keeps the number regenerable and catches a change in the measurement.
"""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
import glider_push  # noqa: E402


def test_no_touching_push_leaves_a_glider():
    out = glider_push.push_outcomes(24)
    assert sum(out.values()) == 22
    assert out["glider"] == 0 and out["vacío"] == 9 and out["otro"] == 13, dict(out)


def test_the_detector_sees_an_untouched_glider():
    """Not vacuous: with no push at all, the glider is still there after the same run."""
    import numpy as np

    g = np.zeros((24, 24), np.uint8)
    for r, c in glider_push.GLIDER:
        g[r + 10, c + 10] = 1
    b = g.copy()
    for _ in range(600):
        b = glider_push.step(b)
    assert int(b.sum()) == 5
