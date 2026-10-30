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

# The sweep parameters left §2.2's notation note when the instrument got its own symbols
# (λ_cult, μ_cult, 2026-10-15); their one carrier is now Apéndice J's description of the run.
SWEEP_SENTENCE = re.compile(
    r"barrido usa \$\\beta=\\tau=(?P<tau>[0-9.]+)\$, \$\\eta=(?P<eta>[0-9.]+)\$, "
    r"\$T=(?P<T>[0-9.]+)\$, \$d=(?P<d>\d+)\$, \$R=(?P<R>\d+)\$"
)


def _check_sweep_sentence(text: str, cfg: dict) -> None:
    m = SWEEP_SENTENCE.search(text)
    assert m, "Apéndice J no longer states the sweep parameters in the guarded form"
    got = {k: float(v) for k, v in m.groupdict().items()}
    want = {
        "tau": cfg["tau"],
        "eta": cfg["eta"],
        "T": cfg["temp"],
        "d": cfg["d"],
        "R": cfg["nregions"],
    }
    assert got == want, f"Apéndice J sweep parameters {got} != SweepConfig defaults {want}"


def test_sweep_parameters_in_appendix_j_match_the_instrument():
    _check_sweep_sentence(_paper(), _sweep_config_defaults())


def test_sweep_parameter_guard_is_not_vacuous():
    cfg = _sweep_config_defaults()
    bad = r"barrido usa $\beta=\tau=0.5$, $\eta=0.05$, $T=2$, $d=16$, $R=8$"
    with pytest.raises(AssertionError):
        _check_sweep_sentence(bad, cfg)


# ---------------------------------------------------------------- LifeGPT (§2.3, F.6.1)

RANDOM_ROW = re.compile(
    r"\| 17 cabezas al azar \| \$(?P<lo>[0-9.]+)\$–\$(?P<hi>[0-9.]+)\$ \| "
    r"(?P<n>\w+) sorteos \(.*?\): media \$(?P<mean>[0-9.]+)\$, (?:DE|desviación estándar) \$(?P<sd>[0-9.]+)\$ \|"
)
COOL_ROW = re.compile(
    r"\| \$\\le(?P<T>[0-9.]+)\$ \| \$\\ge(?P<acc>[0-9.]+)\$ \| enfriar no daña \|"
)
# The temperature numbers have ONE carrier: the F.6.1 table. They used to be repeated in
# §2.3's prose, and the guards pinned both copies; §2.3 now states the direction
# qualitatively and points at F.6.1, so a second pattern would only pin a copy that no
# longer exists. Both guards read the table rows.
# The plateau row must name BOTH endpoints: naming only the floor ("meseta 0.65")
# understated two of its three points (0.6702, 0.6732, 0.654).
PLATEAU = re.compile(
    r"\| \$\\ge(?P<T>[0-9.]+)\$ \| meseta \$(?P<lo>[0-9.]+)\$–\$(?P<hi>[0-9.]+)\$ \| calentar destruye \|"
)
GATHER_ROW = re.compile(
    r"\| 17 cabezas específicas \(las de recolección\) \| \$(?P<acc>[0-9.]+)\$ \|"
)
MLP_ROW = re.compile(r"\| 12 MLP \| \$(?P<acc>[0-9.]+)\$ \|")
WORST_MLP_ROW = re.compile(r"\| Peor MLP solo \| \$(?P<acc>[0-9.]+)\$ \|")

WORDS = {
    "una": 1,
    "dos": 2,
    "tres": 3,
    "cuatro": 4,
    "cinco": 5,
    "nueve": 9,
    "diecinueve": 19,
    "veinte": 20,
}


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
    for rx in (COOL_ROW,):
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
    T, lo, hi = float(m["T"]), float(m["lo"]), float(m["hi"])  # noqa: N806
    hot = [v for t, v in temps.items() if t >= T]
    assert hot, f"no measurement at T >= {T}"
    assert lo == round(min(hot), 2), f"plateau floor {lo} vs measured min {min(hot)}"
    assert hi == round(max(hot), 2), f"plateau ceiling {hi} vs measured max {max(hot)}"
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


# ------------------------------------------------- LifeGPT gather counts (§2.3, F.6.1)
#
# Root cause this guards (2026-09-17): the referee review of 2026-09-13 flagged that
# "20/17/9" does not compose, and the response deferred it as "data not derivable in the
# repo". The data was in artifacts/lifegpt_probe.json all along. Three denominators had
# been collapsed into one: 20 counts (head, offset) READINGS, 17 counts distinct HEADS,
# and 9 counts MOORE OFFSETS -- and the 20th reading sits on (2,-1), outside the Moore
# neighbourhood. §2.3 called 20 a head count; F.6.1 put all twenty inside Moore. The
# accuracy rows above were guarded; the counts describing the same artifact were not.

GATHER_DETAIL = re.compile(
    r"(?P<readings>\w+) lecturas de recolección —(?P<heads>\d+) cabezas distintas de "
    r"sus (?P<total>\d+), (?P<dupes>\w+) de ellas con dos desplazamientos cada una— "
    r"ponen más de \$0\.4\$ de su masa en un único desplazamiento de entrada: "
    r"(?P<moore>\w+) caen en los (?P<offsets>\w+) del vecindario de Moore"
)


def _word(v: str) -> int:
    """Spanish number words as written in prose (sentence-initial ones are capitalised)."""
    return WORDS.get(v.lower()) or int(v)


def _gather_facts(art: dict) -> dict:
    """Derive the counts from the probe instead of trusting either prose site."""
    gh = art["gather_heads"]
    heads = {(h["layer"], h["head"]) for h in gh}
    dupes = len(gh) - len(heads)
    moore = [h for h in gh if max(abs(c) for c in h["offset"]) <= 1]
    cov = art["moore_coverage"]
    return {
        "readings": len(gh),
        "heads": len(heads),
        "dupes": dupes,
        "moore_readings": len(moore),
        "outside": len(gh) - len(moore),
        "moore_offsets": len(cov),
        "moore_all_covered": all(cov.values()),
        "min_mass": min(h["mass"] for h in gh),
    }


def _check_lifegpt_counts(text: str, art: dict) -> None:
    f = _gather_facts(art)
    assert f["heads"] == art["knockout"]["n_gather_heads_distinct"], (
        "artifact disagrees with itself on the distinct-head count"
    )
    assert f["readings"] == art["n_gather_heads"]
    assert f["min_mass"] > 0.4, f"a gather reading holds only {f['min_mass']} of its mass"

    # The gather counts have ONE carrier: F.6.1. §2.3 used to repeat them and this guard
    # pinned both copies -- including the heads-vs-readings distinction (17 distinct heads,
    # 20 readings; three heads carry two offsets each), which is the error this test exists
    # to catch. GATHER_DETAIL below pins both numbers against the artifact, so the
    # distinction stays guarded at the place that now states it.
    m = GATHER_DETAIL.search(text)
    assert m, "F.6.1 no longer states the gather counts in the guarded form"
    assert _word(m["readings"]) == f["readings"]
    assert int(m["heads"]) == f["heads"]
    assert _word(m["dupes"]) == f["dupes"], (
        f"F.6.1 says {m['dupes']} heads carry two offsets, the probe has {f['dupes']}"
    )
    assert _word(m["moore"]) == f["moore_readings"], (
        f"F.6.1 puts {m['moore']} readings in Moore, the probe has "
        f"{f['moore_readings']} ({f['outside']} outside)"
    )
    assert _word(m["offsets"]) == f["moore_offsets"] and f["moore_all_covered"]
    assert f["outside"] == 0 or "fuera del vecindario" in text, (
        "a gather reading lands outside Moore and no prose says so"
    )


def test_lifegpt_gather_counts_match_the_probe_artifact():
    _check_lifegpt_counts(_paper(), _lifegpt())


def test_lifegpt_gather_count_guard_is_not_vacuous():
    art = _lifegpt()
    text = _paper()
    # the error the referee caught: readings reported as a head count. It was found in
    # §2.3, which used to repeat these numbers; F.6.1 is now their only carrier, so the
    # same defect is injected there.
    bad = text.replace(
        "—17 cabezas distintas de sus 96,",
        "—20 cabezas distintas de sus 96,",
        1,
    )
    assert bad != text, "the head count is no longer stated in the injectable form"
    with pytest.raises(AssertionError):
        _check_lifegpt_counts(bad, art)
    # the F.6.1 error: all twenty readings placed inside the Moore neighbourhood
    bad = text.replace(
        "diecinueve caen en los nueve del vecindario de Moore",
        "veinte caen en los nueve del vecindario de Moore",
        1,
    )
    with pytest.raises(AssertionError):
        _check_lifegpt_counts(bad, art)
    # and a wrong duplicate count
    bad = text.replace(
        "tres de ellas con dos desplazamientos", "dos de ellas con dos desplazamientos", 1
    )
    with pytest.raises(AssertionError):
        _check_lifegpt_counts(bad, art)


# ---------------------------------------------------------------------------
# Appendix J's crossing budget (A3, second half, 2026-09-18)
#
# The referee's complaint was not that the number was wrong but that it was
# INTERPOLATED: no sweep row has rate = 0, so "crosses 1 exactly where R0
# crosses 1" was read off between grid rows, inside a misalignment budget two
# orders of magnitude larger than the residual quoted.  The bisected measurement
# replaces it, and every figure the paper now prints about it lives in the
# artifact -- including the ones that would silently rot if the instrument were
# re-run with a different sweep (the configuration count, the mu' range, the
# scaling exponent).
# ---------------------------------------------------------------------------

CROSSING = ROOT / "artifacts" / "lewin_crossing_budget.json"

#: Appendix J's paragraph, and the two prose sites that quote its constant.
CROSSING_BODY = re.compile(
    r"18 cruces y (?P<runs>\d+) corridas, sobre \$\\mu_\{\\mathrm\{cult\}\}\\in\[0\.1,\\,2\.2\]\$ \(un\s*\n?"
    r"rango de \$(?P<span>\d+)\\times\$\).*?"
    r"escala como \$\\mu_\{\\mathrm\{cult\}\}\^\{(?P<exponent>[0-9.]+)\}\$.*?"
    r"entre \$(?P<lo>[0-9.]+)\$ y \$(?P<hi>[0-9.]+)\\times10\^\{-4\}\$ en las "
    r"(?P<configs>\d+) configuraciones, un\s*\n?\$\\pm(?P<spread>[0-9.]+)\\,\\%\$ alrededor de "
    r"\$(?P<centre>[0-9.]+)\\times10\^\{-4\}\$, con desplazamiento peor de\s*\n?"
    r"\$(?P<worst>[0-9.]+)\\times10\^\{-5\}\$ en unidades de multiplicador contra un presupuesto "
    r"de hasta \$(?P<budget>[0-9.]+)\$",
    re.S,
)
CROSSING_CONSISTENCY = re.compile(
    r"las dos variantes del instrumento dan el mismo desplazamiento a menos del\s*\n?"
    r"\$(?P<variants>[0-9.]+)\\,\\%\$.*?reproduce el valor biseccionado a\s*\n?"
    r"menos del \$(?P<linear>[0-9.]+)\\,\\%\$",
    re.S,
)
CROSSING_TABLE = re.compile(
    r"Las (?P<rows>\d+) filas impresas arriba se releyeron con esa regla independiente: las\s*\n?"
    r"dos reglas eligen el mismo autovalor en las (?P<agree>\d+)"
)
CROSSING_HANDOFF = re.compile(
    r"su fila más cercana a la frontera está a\s*\n?\$(?P<widths>\d+)\\times\$ el borde medido "
    r"de esa ventana \(\$(?P<edge>[0-9.]+)\\times10\^\{-6\}\$ en unidades de"
)


def _crossing() -> dict:
    return json.loads(CROSSING.read_text(encoding="utf-8"))


def _crossing_facts(art: dict) -> dict:
    rs = art["records"]
    lam_scan = [r for r in rs if r["axis"] == "lam" and r["seed"] == 0 and r["transverse_decay"]]
    by_mu = {r["mu_norm"]: r for r in lam_scan}
    rec_scan = {
        r["mu_norm"]: r
        for r in rs
        if r["axis"] == "lam" and r["seed"] == 0 and not r["transverse_decay"]
    }
    return {
        "configs": len(rs),
        "runs": sum(r["runs"] for r in rs),
        "span": round(max(by_mu) / min(by_mu)),
        "spent_lo": min(r["spent"] for r in rs),
        "spent_hi": max(r["spent"] for r in rs),
        "worst_multiplier": art["summary"]["worst_displacement_multiplier"],
        "budget_hi": max(r["budget_multiplier"] for r in rs),
        "exponent": art["summary"]["mu_scaling_exponent_v3"],
        "variant_gap": max(
            abs(by_mu[k]["displacement_axis"] - rec_scan[k]["displacement_axis"])
            / abs(by_mu[k]["displacement_axis"])
            for k in by_mu
        ),
        "linear_gap": max(
            abs(r["linearized_displacement_axis"] - r["displacement_axis"])
            / abs(r["displacement_axis"])
            for r in rs
        ),
        "same_sign": len({r["displacement_axis"] > 0 for r in rs if r["axis"] == "lam"}) == 1,
        "table_rows": len(art["appendix_j_rows"]),
        "table_agree": sum(1 for t in art["appendix_j_rows"] if t["selection_agrees"]),
        "handoff_multiplier": art["handoff"]["window_half_width_multiplier"],
        "row_in_widths": art["summary"]["closest_printed_row_in_handoff_widths"],
    }


def _check_crossing(text: str, art: dict) -> None:
    f = _crossing_facts(art)
    assert f["same_sign"], "the displacement sign is no longer systematic on the lambda' axis"

    m = CROSSING_BODY.search(text)
    assert m, "Appendix J no longer states the crossing budget in the guarded form"
    assert int(m["configs"]) == f["configs"], (
        f"Ap. J says {m['configs']} configurations, the artifact holds {f['configs']}"
    )
    assert int(m["runs"]) == f["runs"]
    assert int(m["span"]) == f["span"]
    assert float(m["exponent"]) == round(f["exponent"], 2), (
        f"Ap. J says the displacement scales as mu'^{m['exponent']}, "
        f"the artifact measures {f['exponent']:.4f}"
    )
    # the spent-budget window, in units of 1e-4, must BRACKET the measurement and
    # not be wider than the measurement by more than a rounding step
    lo, hi = float(m["lo"]), float(m["hi"])
    assert lo <= f["spent_lo"] * 1e4 <= lo + 0.01, (lo, f["spent_lo"])
    assert hi - 0.01 <= f["spent_hi"] * 1e4 <= hi, (hi, f["spent_hi"])
    centre = float(m["centre"]) * 1e-4
    assert abs(centre - 0.5 * (f["spent_lo"] + f["spent_hi"])) < 1e-6
    spread = float(m["spread"]) / 100.0
    assert max(abs(f["spent_hi"] / centre - 1), abs(f["spent_lo"] / centre - 1)) <= spread
    # a printed figure: it must ROUND to the measurement, not merely bound it
    assert round(f["worst_multiplier"] * 1e5, 2) == float(m["worst"]), (
        m["worst"],
        f["worst_multiplier"],
    )
    assert float(m["budget"]) <= f["budget_hi"], "Ap. J claims a budget the sweep never reaches"

    m = CROSSING_CONSISTENCY.search(text)
    assert m, "Appendix J no longer states the two cross-checks in the guarded form"
    assert f["variant_gap"] * 100 <= float(m["variants"]), (f["variant_gap"], m["variants"])
    assert f["linear_gap"] * 100 <= float(m["linear"]), (f["linear_gap"], m["linear"])

    m = CROSSING_TABLE.search(text)
    assert m, "Appendix J no longer states the re-read of its own printed rows"
    assert int(m["rows"]) == f["table_rows"] == int(m["agree"]) == f["table_agree"], (
        f"Ap. J says {m['agree']} of {m['rows']} rows agree; the artifact has "
        f"{f['table_agree']} of {f['table_rows']}"
    )

    # the clearance of the printed table from the handoff window.  Both figures are
    # bisected, so the paper must not round the clearance UP: a claim of more room
    # than measured is the defect this whole section exists to prevent.
    m = CROSSING_HANDOFF.search(text)
    assert m, "Appendix J no longer states the clearance of its table from the handoff"
    assert int(m["widths"]) <= f["row_in_widths"] < int(m["widths"]) + 1, (
        m["widths"],
        f["row_in_widths"],
    )
    assert round(f["handoff_multiplier"] * 1e6, 1) == float(m["edge"]), (
        m["edge"],
        f["handoff_multiplier"],
    )


@pytest.mark.skipif(not CROSSING.exists(), reason="crossing-budget artifact not generated")
def test_crossing_budget_numbers_match_the_artifact():
    _check_crossing(_paper(), _crossing())


@pytest.mark.skipif(not CROSSING.exists(), reason="crossing-budget artifact not generated")
def test_crossing_budget_guard_is_not_vacuous():
    art = _crossing()
    text = _paper()
    # the shape of the original defect: a claim stated more tightly than measured
    bad = text.replace(
        r"entre $1.98$ y $2.15\times10^{-4}$", r"entre $1.98$ y $2.00\times10^{-4}$", 1
    )
    assert bad != text, "the injection no longer matches the paper"
    with pytest.raises(AssertionError):
        _check_crossing(bad, art)
    # a scaling exponent copied from the hypothesis instead of the measurement
    bad = text.replace(
        r"escala como $\mu_{\mathrm{cult}}^{0.96}$", r"escala como $\mu_{\mathrm{cult}}^{2.00}$", 1
    )
    with pytest.raises(AssertionError):
        _check_crossing(bad, art)
    # a configuration count that outruns the sweep
    bad = text.replace("18 cruces y 595 corridas", "36 cruces y 595 corridas", 1)
    with pytest.raises(AssertionError):
        _check_crossing(bad, art)
    # and the re-read of the printed table silently losing a row
    bad = text.replace(
        "dos reglas eligen el mismo autovalor en las 13",
        "dos reglas eligen el mismo autovalor en las 12",
        1,
    )
    with pytest.raises(AssertionError):
        _check_crossing(bad, art)
    # and a clearance rounded up in the paper's favour
    bad = text.replace(r"$76\times$ el borde medido", r"$77\times$ el borde medido", 1)
    assert bad != text, "the clearance injection no longer matches the paper"
    with pytest.raises(AssertionError):
        _check_crossing(bad, art)


# ---------------------------------------------------------------------------
# gamma, measured (2026-09-18)
#
# §4.6 used to say gamma is never measured. It now quotes two numbers from
# `analysis/gamma_two_level.py`: the Richardson-extrapolated estimate against the
# closed form, and how close the measured Proposición-2 bias gets to the
# (1/2)u''*Delta v it predicts. Both live in the artifact; neither should be
# re-typed by hand, and the second is the one that would rot silently if the
# sweep changed, because it is a convergence claim and not a single value.
# ---------------------------------------------------------------------------

GAMMA = ROOT / "artifacts" / "gamma_two_level.json"

#: the passage is inside a blockquote, so every line break carries a "> " prefix
_BRK = r"[\s>]*"
GAMMA_BODY = re.compile(
    r"\$\\hat\\gamma=(?P<hat>[0-9.]+)\$ contra"
    + _BRK
    + r"\$(?P<truth>[0-9.]+)\$ en forma cerrada.*?"
    r"error relativo" + _BRK + r"\$(?P<err>[0-9.]+)\\times10\^\{-4\}\$\).*?"
    r"predicho subiendo a \$(?P<ratio>[0-9.]+)\$",
    re.S,
)


def _gamma() -> dict:
    return json.loads(GAMMA.read_text(encoding="utf-8"))


def _check_gamma(text: str, art: dict) -> None:
    rich = art["richardson"]
    ratios = art["summary"]["bias_over_predicted_ratio"]

    # the artifact must agree with itself before the paper is compared to it
    assert art["summary"]["bias_shrinks_with_step"], "the bias no longer shrinks with the step"
    assert ratios == sorted(ratios), (
        f"bias/predicted must approach 1 monotonically as the step halves; got {ratios}"
    )
    assert ratios[-1] <= 1.0, "a measured bias above its own first-order prediction"

    m = GAMMA_BODY.search(text)
    assert m, "§4.6 no longer states the gamma measurement in the guarded form"
    assert round(rich["gamma_hat_extrapolated"], 4) == float(m["hat"])
    assert round(rich["closed_form_at_v1"], 4) == float(m["truth"])
    assert round(rich["relative_error"] * 1e4, 1) == float(m["err"]), (
        m["err"],
        rich["relative_error"],
    )
    # the paper rounds the ratio DOWN: it must not claim more convergence than measured
    assert float(m["ratio"]) <= ratios[-1] < float(m["ratio"]) + 0.01, (m["ratio"], ratios[-1])


@pytest.mark.skipif(not GAMMA.exists(), reason="gamma artifact not generated")
def test_gamma_measurement_matches_the_artifact():
    _check_gamma(_paper(), _gamma())


@pytest.mark.skipif(not GAMMA.exists(), reason="gamma artifact not generated")
def test_gamma_guard_is_not_vacuous():
    art = _gamma()
    text = _paper()
    bad = text.replace(r"$\hat\gamma=0.5491$", r"$\hat\gamma=0.5497$", 1)
    assert bad != text, "the injection no longer matches the paper"
    with pytest.raises(AssertionError):
        _check_gamma(bad, art)
    # a convergence ratio claimed better than measured
    bad = text.replace("predicho subiendo a $0.97$", "predicho subiendo a $0.99$", 1)
    assert bad != text
    with pytest.raises(AssertionError):
        _check_gamma(bad, art)
    # and an artifact whose bias stops converging
    broken = json.loads(json.dumps(art))
    broken["summary"]["bias_over_predicted_ratio"] = [0.9, 0.8, 0.7]
    with pytest.raises(AssertionError):
        _check_gamma(text, broken)
