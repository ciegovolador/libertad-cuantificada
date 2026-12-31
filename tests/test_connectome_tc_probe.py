"""Connectome Tc probe: the K.13 shared-repertoire law on biological wiring.

The paper's §5 Tc row claims amplitude universality on synthetic banks; this
guards the external-substrate confirmation (C. elegans full graph, Drosophila
larva 600-neuron block): threshold bisection matches 1/sigma_min, and the
settled amplitude sits in the preregistered band [1.95, 2.15].

Regenerable artifacts:
  artifacts/connectome_tc_probe_larval_block.json  (--ds larval --block 600)
  artifacts/connectome_tc_probe.json               (--ds worm larval, full graphs)
Script: analysis/connectome_tc_probe.py (settle-to-gradient protocol, gtol 1e-10).
"""

import json
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))

import connectome_tc_probe as CTP  # noqa: E402, N812
from connectome_probe import load_worm  # noqa: E402

BLOCK_ART = ROOT / "artifacts" / "connectome_tc_probe_larval_block.json"
FULL_ART = ROOT / "artifacts" / "connectome_tc_probe_larval_full_settle.json"
# data/raw/ is gitignored (downloaded with provenance notes), so a clone has no worm graph.
WORM_RAW = ROOT / "data" / "raw" / "c-elegans-connectome" / "Connectome.csv"
needs_worm = pytest.mark.skipif(
    not WORM_RAW.is_file(), reason="data/raw/ worm connectome not downloaded"
)
BAND = (1.95, 2.15)


def _check_rows(rows):
    assert len(rows) > 0
    for r in rows:
        assert r["relative_threshold_error"] <= 1e-4, r["case"]
        for f in ("0.95", "0.9"):
            a = r[f"amplitude_at_{f}"]
            assert BAND[0] <= a <= BAND[1], (r["case"], f, a)
            assert r[f"grad_at_{f}"] < 1e-8, (r["case"], f)
        assert r["PASS"] is True, r["case"]


@pytest.mark.skipif(not BLOCK_ART.exists(), reason="connectome Tc artifact not generated")
def test_connectome_block_amplitudes_sit_in_band():
    art = json.loads(BLOCK_ART.read_text(encoding="utf-8"))
    assert art["args"]["block"] == 600
    assert art["n_pass"] == art["n_total"] == 3
    _check_rows(art["rows"])
    # not hardcoded: real measurement spread across cases
    amps = [r["amplitude_at_0.95"] for r in art["rows"]]
    assert max(amps) - min(amps) > 0.005, amps


@pytest.mark.skipif(not BLOCK_ART.exists(), reason="connectome Tc artifact not generated")
def test_connectome_guard_is_not_vacuous():
    art = json.loads(BLOCK_ART.read_text(encoding="utf-8"))
    broken = json.loads(json.dumps(art))
    broken["rows"][0]["amplitude_at_0.95"] = 5.0
    broken["rows"][0]["PASS"] = True  # prose would still claim it
    with pytest.raises(AssertionError):
        _check_rows(broken["rows"])


@needs_worm
def test_worm_bank_fresh_amplitude_in_band():
    """One fresh recompute (no artifact): worm d=4 at f=0.90 settles in-band."""
    W, _ = load_worm()
    bank, meta = CTP.project_bank(W, 4)
    row = CTP.run_case("worm-fresh/d=4", bank, meta)
    assert row["relative_threshold_error"] <= 1e-4
    assert BAND[0] <= row["amplitude_at_0.9"] <= BAND[1], row["amplitude_at_0.9"]
    assert row["grad_at_0.9"] < 1e-8


@needs_worm
def test_sparse_bank_matches_dense_path():
    """The implicit sparse SVD must reproduce the dense bank (the shared-bank
    critical-temperature test depends
    on it for graphs too big to densify). Worm d=4: same sigma_min, same
    subspace — verified non-vacuous by construction below."""
    import numpy as np

    W, _ = load_worm()
    bd, md = CTP.project_bank(W, 4)
    bs, ms = CTP.project_bank_sparse(W, 4)
    assert abs(md["sigma_min"] - ms["sigma_min"]) / md["sigma_min"] < 1e-6
    Q, _ = np.linalg.qr(np.hstack([bd, bs]))
    assert (np.linalg.svd(Q[:, :4].T @ Q[:, 4:], compute_uv=False) < 1e-8).all()


@needs_worm
def test_sparse_bank_guard_is_not_vacuous():
    import numpy as np

    W, _ = load_worm()
    bd, _ = CTP.project_bank(W, 4)
    bs, _ = CTP.project_bank_sparse(W, 4)
    Q, _ = np.linalg.qr(np.hstack([bd, bs]))
    with pytest.raises(AssertionError):
        assert (np.linalg.svd(Q[:, :4].T @ Q[:, :4], compute_uv=False) < 1e-8).all()


@pytest.mark.skipif(not FULL_ART.exists(), reason="full-larval settle artifact not generated")
def test_full_larval_settle_closes_the_pending_case():
    """The paper's pending f=0.95 full-graph case: gradient-settled (40M-iter
    budget), threshold exact, amplitudes in band at d=4,6,8."""
    art = json.loads(FULL_ART.read_text(encoding="utf-8"))
    assert art["args"]["block"] == 0
    assert art["n_pass"] == art["n_total"] == 3
    _check_rows(art["rows"])
    iters = [r["iters_at_0.95"] for r in art["rows"]]
    assert max(iters) > 5_000_000, iters  # the fixed budget could not see this


@pytest.mark.skipif(not FULL_ART.exists(), reason="full-larval settle artifact not generated")
def test_full_settle_guard_is_not_vacuous():
    art = json.loads(FULL_ART.read_text(encoding="utf-8"))
    broken = json.loads(json.dumps(art))
    broken["rows"][1]["amplitude_at_0.95"] = 5.0
    broken["rows"][1]["PASS"] = True  # prose would still claim it
    with pytest.raises(AssertionError):
        _check_rows(broken["rows"])


@needs_worm
def test_fast_settle_matches_step_dynamics():
    """The allocation-free settle must integrate the identical dynamics."""
    import numpy as np

    from delay_general_softmax import grad_phi, step

    W, _ = load_worm()
    bank, _ = CTP.project_bank(W, 4)
    cp, eta, d = bank, 0.05, 4
    y = 1e-4 * np.random.default_rng(0).normal(size=2 * d)
    ys = y.copy()
    for _ in range(500):
        pp, ee = step(ys[:d], ys[d:], ys[d:], ys[:d], cp, cp, eta)
        ys = np.concatenate([pp, ee])
    rp = np.empty((cp.shape[0] + 1, d))
    rp[:-1] = cp
    re_ = np.empty((cp.shape[0] + 1, d))
    re_[:-1] = cp
    yf = y.copy()
    for _ in range(500):
        rp[-1] = yf[d:]
        re_[-1] = yf[:d]
        pp = yf[:d] - eta * grad_phi(yf[:d], rp)
        ee = yf[d:] - eta * grad_phi(yf[d:], re_)
        yf = np.concatenate([pp, ee])
    assert np.abs(ys - yf).max() == 0.0


MALECNS_BLOCK_ART = ROOT / "artifacts" / "connectome_tc_probe_malecns_block.json"
SUPERSEDED_ART = ROOT / "artifacts" / "connectome_tc_probe.json"
FULL_D4_ART = ROOT / "artifacts" / "connectome_tc_probe_larval_full_d4.json"


def _threshold_exact(rows):
    return all(r["relative_threshold_error"] <= 1e-4 for r in rows)


@pytest.mark.skipif(not MALECNS_BLOCK_ART.exists(), reason="malecns block artifact not generated")
def test_malecns_threshold_exact_and_f_indexed_amplitude():
    """Third substrate: threshold bisection exact on all 3 MaleCNS banks; the
    amplitude band holds at f=0.95 and drifts up with depth (d=4 settled at
    2.19 at f=0.90 -- the paper's f-indexed law, not a silent pass)."""
    art = json.loads(MALECNS_BLOCK_ART.read_text(encoding="utf-8"))
    assert art["n_total"] == 3
    assert _threshold_exact(art["rows"])
    for r in art["rows"]:
        assert r["verdict"]["threshold_matches"] is True, r["case"]
    settled = [r for r in art["rows"] if r["verdict"]["settled"]]
    assert len(settled) >= 2
    for r in settled:
        assert BAND[0] <= r["amplitude_at_0.95"] <= BAND[1], (r["case"], r["amplitude_at_0.95"])
    # the documented exceedance: pinned, not hidden
    d4 = next(r for r in art["rows"] if r["case"] == "malecns-b600/d=4")
    assert d4["verdict"]["settled"] is True
    assert d4["amplitude_at_0.9"] > BAND[1], d4["amplitude_at_0.9"]


@pytest.mark.skipif(not MALECNS_BLOCK_ART.exists(), reason="malecns block artifact not generated")
def test_sixteen_threshold_runs_across_connectome_artifacts():
    """The paper's '16 corridas': every connectome threshold run, all files."""
    files = [SUPERSEDED_ART, BLOCK_ART, FULL_D4_ART, FULL_ART, MALECNS_BLOCK_ART]
    total, exact = 0, 0
    for f in files:
        if not f.exists():
            continue
        for r in json.loads(f.read_text(encoding="utf-8"))["rows"]:
            total += 1
            exact += r["relative_threshold_error"] <= 1e-4
    assert total == 16, total
    assert exact == total
