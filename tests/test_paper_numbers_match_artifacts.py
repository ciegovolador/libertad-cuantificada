"""Numbers the paper reports about its own instruments must match the artifacts.

Root cause this guards (2026-09-11): a session executing a review's action plan copied
the review's *proposed* values into `manuscript/paper.md` verbatim — «β=0.5» for the
Lewin instrument (the code uses tau = 0.05) and «media sobre 5 semillas, ±0.02» for a
LifeGPT ablation whose artifact holds three draws with SD 0.04. Nothing compared prose
numbers to the JSON they describe, so a fabricated protocol survived until an
independent reviewer read the artifact. Same shape as `test_paper_coq_counts_match_the_tree`:
the paper states a measured number, the repo holds the measurement, they must agree.

Each check reads the paper sentence with a regex anchored on stable wording and
compares the number to the artifact or to the dataclass default the instrument uses.
Verified non-vacuous by injecting each old falsehood back into a copy of the sentence.
"""

from __future__ import annotations

import json
import re
import statistics
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
PAPER = ROOT / "manuscript" / "paper.md"
LIFEGPT = ROOT / "artifacts" / "lifegpt_probe.json"


def _paper() -> str:
    return PAPER.read_text(encoding="utf-8")


def _sweep_config_defaults() -> dict:
    """Read SweepConfig's defaults without importing torch (collection safety)."""
    src = (ROOT / "analysis" / "lewin_former.py").read_text(encoding="utf-8")
    block = src.split("class SweepConfig:", 1)[1].split("\n\n", 1)[0]
    out = {}
    for m in re.finditer(r"^\s+(\w+): (?:int|float) = ([0-9.]+)", block, re.M):
        out[m.group(1)] = float(m.group(2))
    assert {"d", "nregions", "temp", "eta", "tau"} <= out.keys(), out
    return out


# ---------------------------------------------------------------- Lewin sweep (§2.2)

SWEEP_SENTENCE = re.compile(
    r"barrido de J con \$\\beta=\\tau=(?P<tau>[0-9.]+)\$, \$\\eta=(?P<eta>[0-9.]+)\$, "
    r"\$T=(?P<T>[0-9.]+)\$, \$d=(?P<d>\d+),R=(?P<R>\d+)\$"
)


def _check_sweep_sentence(text: str, cfg: dict) -> None:
    m = SWEEP_SENTENCE.search(text)
    assert m, "§2.2 no longer states the sweep parameters in the guarded form"
    got = {k: float(v) for k, v in m.groupdict().items()}
    want = {
        "tau": cfg["tau"],
        "eta": cfg["eta"],
        "T": cfg["temp"],
        "d": cfg["d"],
        "R": cfg["nregions"],
    }
    assert got == want, f"§2.2 sweep parameters {got} != SweepConfig defaults {want}"


def test_sweep_parameters_in_section_2_2_match_the_instrument():
    _check_sweep_sentence(_paper(), _sweep_config_defaults())


def test_sweep_parameter_guard_is_not_vacuous():
    cfg = _sweep_config_defaults()
    bad = r"(barrido de J con $\beta=\tau=0.5$, $\eta=0.05$, $T=2$, $d=16,R=8$; ver §4.6)"
    with pytest.raises(AssertionError):
        _check_sweep_sentence(bad, cfg)


# ---------------------------------------------------------------- LifeGPT (§2.3, F.6.1)

RANDOM_ROW = re.compile(
    r"\| 17 cabezas al azar \| \$(?P<lo>[0-9.]+)\$–\$(?P<hi>[0-9.]+)\$ \| "
    r"(?P<n>\w+) sorteos \(.*?\): media \$(?P<mean>[0-9.]+)\$, DE \$(?P<sd>[0-9.]+)\$ \|"
)
COOL_ROW = re.compile(
    r"\| \$\\le(?P<T>[0-9.]+)\$ \| \$\\ge(?P<acc>[0-9.]+)\$ \| enfriar no daña \|"
)
COOL_BODY = re.compile(r"enfriar \(\$T\\le(?P<T>[0-9.]+)\$, \$\\ge(?P<acc>[0-9.]+)\$\) no daña")
PLATEAU = re.compile(r"calentar \(\$T\\ge(?P<T>[0-9.]+)\$, meseta \$(?P<acc>[0-9.]+)\$\)")
GATHER_ROW = re.compile(
    r"\| 17 cabezas específicas \(las de recolección\) \| \$(?P<acc>[0-9.]+)\$ \|"
)
MLP_ROW = re.compile(r"\| 12 MLP \| \$(?P<acc>[0-9.]+)\$ \|")
WORST_MLP_ROW = re.compile(r"\| Peor MLP solo \| \$(?P<acc>[0-9.]+)\$ \|")

WORDS = {"dos": 2, "tres": 3, "cuatro": 4, "cinco": 5}


def _lifegpt():
    if not LIFEGPT.exists():
        pytest.skip("artifacts/lifegpt_probe.json not present")
    return json.loads(LIFEGPT.read_text(encoding="utf-8"))


def _check_lifegpt(text: str, art: dict) -> None:
    ko = art["knockout"]
    draws = ko["random_non_gather_heads_knocked_out"]

    m = RANDOM_ROW.search(text)
    assert m, "F.6.1 random-knockout row no longer in the guarded form"
    n = WORDS.get(m["n"]) or int(m["n"])
    assert n == len(draws), f"paper says {n} draws, artifact has {len(draws)}"
    assert float(m["lo"]) == round(min(draws), 2) and float(m["hi"]) == round(max(draws), 2)
    assert float(m["mean"]) == round(statistics.mean(draws), 2)
    assert float(m["sd"]) == round(statistics.stdev(draws), 2)

    m = GATHER_ROW.search(text)
    assert m and float(m["acc"]) == round(ko["gather_heads_knocked_out"], 2)
    mlp = art["mlp_ablation"]
    m = MLP_ROW.search(text)
    assert m and float(m["acc"]) == round(mlp["all_mlps_zeroed"], 2)
    m = WORST_MLP_ROW.search(text)
    assert m and float(m["acc"]) == round(min(mlp["single_mlp_zeroed"]), 2)

    temps = {float(k): v for k, v in art["accuracy_vs_attention_temperature"].items()}
    for rx in (COOL_ROW, COOL_BODY):
        m = rx.search(text)
        assert m, f"cooling claim not found for {rx.pattern[:30]}"
        T, acc = float(m["T"]), float(m["acc"])  # noqa: N806
        cold = [v for t, v in temps.items() if t <= T]
        assert cold, f"no measured temperature <= {T}"
        # the stated lower bound must hold, and be the tightest 3-decimal bound
        assert min(cold) >= acc, f"claimed >= {acc} but measured {min(cold)} at T <= {T}"
        assert min(cold) < acc + 0.001, f"claimed >= {acc} is looser than measured {min(cold)}"
    m = PLATEAU.search(text)
    assert m, "plateau claim not found"
    T, acc = float(m["T"]), float(m["acc"])  # noqa: N806
    hot = [v for t, v in temps.items() if t >= T]
    assert hot and acc == round(min(hot), 2), (
        f"plateau {acc} vs measured min {min(hot)} at T >= {T}"
    )
    # the protocol sentence must not invent training seeds for a borrowed checkpoint
    assert not re.search(r"\d+ semillas", text), (
        "paper claims N seeds; the probe uses public checkpoints"
    )


def test_lifegpt_numbers_match_the_probe_artifact():
    _check_lifegpt(_paper(), _lifegpt())


def test_lifegpt_guard_is_not_vacuous():
    art = _lifegpt()
    text = _paper()
    # inject the fabricated protocol back in
    bad = text.replace("tres sorteos", "cinco sorteos", 1)
    with pytest.raises(AssertionError):
        _check_lifegpt(bad, art)
    bad = re.sub(r"\\ge0\.998", r"\\ge0.999", text)
    with pytest.raises(AssertionError):
        _check_lifegpt(bad, art)
    bad = text.replace("meseta $0.65$", "meseta $0.70$", 1)
    with pytest.raises(AssertionError):
        _check_lifegpt(bad, art)
