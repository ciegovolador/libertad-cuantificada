"""The finite Fourier-Walsh library, and Proposicion 21 at general n.

Coq:    coq/theories/FourierWalshGeneralN.v (21 Qed, 0 Admitted)
Script: analysis/fourierwalsh_general_n_check.py (independent brute-force cube sum)

The gap this closes was stated in the ledger as "una librería de Fourier-Walsh
finito que este proyecto no tiene".  The missing piece was a single step -- the
cube sum of a coordinatewise product factorizes -- and the per-coordinate atoms
already existed.  This guard pins that the Coq file keeps the three clauses and
that the numerical cross-check still runs clean.
"""

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
COQ = ROOT / "coq" / "theories" / "FourierWalshGeneralN.v"
SCRIPT = ROOT / "analysis" / "fourierwalsh_general_n_check.py"


def test_the_three_clauses_are_present_at_general_n():
    text = COQ.read_text(encoding="utf-8")
    for name in (
        "fwcube_fubini",                        # the missing library piece itself
        "prop21i_general_n",                    # (i)  noise operator, every n
        "prop21ii_ratio_general_n",             # (ii) linear rules, no threshold
        "prop21ii_positive_general_n",
        "prop21iii_mean_dominates_general_n",   # (iii) quantitative minority bound
    ):
        assert name in text, name
    assert "\nAdmitted." not in text
    assert "\nAxiom " not in text
    assert "\nHypothesis " not in text


def test_the_master_lemma_is_not_assumed_away():
    """fwcube_fubini must be a Theorem with a real proof, not a hypothesis: the
    whole point is that the cube sum is enumerated independently of the product
    structure, so the factorization has content."""
    text = COQ.read_text(encoding="utf-8")
    assert "Theorem fwcube_fubini" in text
    # the cube is enumerated by flat_map, not defined as a product
    assert "Fixpoint fwcube" in text and "flat_map" in text


def test_numerical_cross_check_still_passes():
    r = subprocess.run([sys.executable, str(SCRIPT)], capture_output=True, text=True,
                       cwd=str(ROOT), timeout=600)
    assert r.returncode == 0, r.stderr[-2000:]
    assert "OK" in r.stdout, r.stdout[-2000:]
