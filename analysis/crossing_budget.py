"""Where the measured crossing actually sits, and how much room the theory gives it.

Second half of demand A3 of the 2026-09-13 referee review.  The first half
(alignment is satisfiable in the interior, not only on the frontier) closed in
`coq/theories/AlignedGapInTheInterior.v`.  This is the other half, and it is
measurement, not algebra:

    "acotar el desplazamiento del cruce medido contra el termino O(eta*mu')"

THE COMPLAINT.  Appendix J claims the measured multiplier "crosses 1 exactly
where R0 crosses 1".  But no row of either recorded sweep has rate = 0: the
crossing is read off by INTERPOLATING between grid rows (lambda' = 0.7 with
rate -0.104 and lambda' = 0.9 with rate +0.008).  Meanwhile the misalignment
term that the same appendix concedes -- E pulls P with gain eta*mu', so the
block-triangular factorisation that makes the gap rate an eigenvalue is only
approximate -- is O(eta*mu'), which at mu' = 0.5 is 2.5e-2 in multiplier units:
110x LARGER than the 2.3e-4 residual the table reports at its closest
row.  An agreement quoted at 1e-4 inside a budget of 1e-2 is not evidence; the
budget has to be compared against the thing it bounds.

WHAT THIS SCRIPT DOES.  It stops interpolating.  For each (mu', seed) it
bisects, in lambda', the two crossings separately:

    lambda'_rate  root of   rate(lambda') = g(lambda')*lambda' - mu'
                            (the PREDICTED frontier: R0 = 1, the transcritical
                             point of the closed form)
    lambda'_mult  root of   lam0(lambda') - 1
                            (the MEASURED frontier: the coupled Jacobian's own
                             continuation multiplier crossing the unit circle)

Each evaluation is a full instrument run (train + settle + differentiate), so
the two roots are located with no interpolation anywhere.  The displacement

    D_lambda := lambda'_mult - lambda'_rate

is then reported in three units, against the budget the theory allows:

    lambda' units      |D_lambda|            budget  mu'/g
    rate units         eta-free: g*D_lambda  budget  mu'
    multiplier units   eta*g*D_lambda        budget  eta*mu'

The ratio rho = |D_lambda| / (mu'/g) = |eta*g*D_lambda| / (eta*mu') is the same
number in all three, and it is the answer to A3: how much of the a-priori
misalignment budget the measured crossing actually spends.

WHY THE BUDGET IS SLACK (the mechanism, which the mu' scan tests).  The
coupling that moves the crossing is not eta*mu' flat: the cross term enters
through the culture E has actually adopted, and the crossing is TRANSCRITICAL,
so the adopted culture u* = 1 - 1/R0 vanishes exactly there.  The O(eta*mu')
bound is a worst case taken far from the frontier; at the frontier the term it
bounds is switched off by the bifurcation itself.  If that is right, D_lambda
must not grow like mu' -- the scan over mu' measures the exponent instead of
assuming it.

INSTRUMENTS.  Both are measured, because they differ exactly where it matters:

  * ``transverse_decay=False`` -- the instrument of record (Appendix J).  Its
    fixed point is a (d-1)-dimensional near-manifold: 15 of 32 eigenvalues sit
    within ~1e-8 of 1 (in double; float32 storage reports ~1e-7).  Near the
    crossing the genuine transmission mode ALSO approaches 1, so the cluster is
    its second-nearest neighbour -- the identification degrades precisely at the
    point A3 asks about.  ``identified`` records, per reading, whether the
    selected eigenvalue still beats the cluster.
  * ``transverse_decay=True`` -- the v3 instrument (2026-09-12): mu' also
    dissolves the transverse culture, the fixed point is isolated, and the
    nearest competitor sits at ~2.4e-2.  This is the clean object for a
    crossing measurement, and the recorded instrument is kept alongside it so
    the number can be compared to the table that is actually printed.

At the multiplier crossing the two instruments part company, and that is a
result rather than a nuisance: the recorded instrument's transmission mode
passes through 1, which is exactly where its conserved near-manifold lives, so
the two become numerically degenerate (both within 2e-9 of 1, the overlap split
across a two-dimensional eigenspace) and NO rule can separate them there.  The
crossing is still LOCATED by both -- the displacement agrees to under 1% -- but
it is CERTIFIED only by v3.  The recorded instrument cannot, in principle,
certify its own reading at its own frontier.

PRECISION.  Training stays in float32 -- this must be the recorded instrument,
not a differently-seeded double-precision one (torch's RNG stream is
dtype-dependent, and float64 training lands on g = 0.753 instead of 0.565).
Only the Jacobian is cast to float64 before the eigendecomposition, which
removes the float32 storage quantisation of the multiplier (1.19e-7 near 1,
i.e. 4e-6 in lambda' units -- of the same order as the effect) without changing
the instrument.  ``lam0_f32`` reproduces ``RunResult.neutral_multiplier`` for
cross-checking.

Usage:
    python analysis/crossing_budget.py --smoke          # one config, fast
    python analysis/crossing_budget.py                  # full: both axes, mu' scan, seeds
    python analysis/crossing_budget.py --out artifacts/lewin_crossing_budget.json
"""

from __future__ import annotations

import argparse
import json
import math
import sys
import time
from dataclasses import dataclass, replace
from pathlib import Path

import torch

_HERE = Path(__file__).parent
sys.path.insert(0, str(_HERE))

from lewin_former import LewinFormer, SweepConfig  # noqa: E402

# The near-unit cluster of the recorded instrument lives at |ev - 1| ~ 1e-8 in
# double.  nontrivial_eigs() drops only |ev - 1| <= 1e-9 (the exactly-trivial
# ones past the saturation clamp); the same threshold is used here so the
# double-precision reading selects from the same set as the float32 one.
_TRIVIAL = 1e-9


@dataclass(frozen=True)
class Reading:
    """One full instrument run, read at both frontiers."""

    lambda_identity: float
    mu_norm: float
    seed: int
    transverse_decay: bool
    g: float  # ||b_P|| at the settled state
    rate: float  # g*lambda' - mu'   (predicted frontier: rate = 0)
    r0: float  # g*lambda'/mu'     (same frontier: R0 = 1)
    adopted: float  # u*, the culture E has actually adopted
    lam0: float  # measured multiplier of the transmission mode (EIGENVECTOR rule)
    lam0_nearest: float  # the instrument's own rule: eigenvalue nearest 1 + eta*rate
    lam0_f32: float  # the same nearest-rule reading as recorded by RunResult
    overlap: float  # |<culture-along-identity, eigenvector>| of the selected mode
    overlap_second: float  # the runner-up's overlap: the margin of the NEW rule
    selection_agrees: bool  # the two rules pick the same eigenvalue
    predicted: float  # 1 + eta*rate
    residual: float  # lam0 - predicted
    margin: float  # |lam0 - (nearest OTHER eigenvalue)|
    # the two identification criteria, kept apart on purpose.  By DISTANCE the
    # transmission mode is not identifiable at the crossing on the recorded
    # instrument -- the near-unit cluster is closer to it than the prediction is,
    # which is the whole reason the eigenvector rule exists.  By EIGENVECTOR it
    # is, and that is the criterion this measurement rests on.
    identified_by_distance: bool  # margin > |residual|
    identified_by_eigenvector: bool  # overlap > 2 * runner-up overlap
    converged: bool


def read(cfg: SweepConfig, nsteps: int | None = None) -> Reading:
    """Run the instrument once and read both frontiers off the same run.

    WHICH EIGENVALUE IS THE TRANSMISSION MODE.  ``LewinFormer.neutral_multiplier``
    picks the one nearest the predicted 1 + eta*rate.  That rule cannot be used to
    LOCATE the crossing on the instrument of record: there the fixed point is a
    near-manifold whose cluster sits at |ev - 1| ~ 3e-9, and as the crossing is
    approached the genuine mode's own distance to 1 shrinks past the residual, so
    the rule hands off to a cluster member.  Measured handoff window on the
    recorded instrument at mu' = 0.5: |lambda' - lambda'_cross| < 2e-4 -- exactly
    the interval A3 asks about, and it reads out as a displacement of EXACTLY
    zero, because the selected eigenvalue stops depending on lambda'.

    So the mode is selected here by its EIGENVECTOR instead: the transmission mode
    is the one whose right eigenvector carries the culture coordinate along P's
    identity direction.  That rule is continuous through the crossing (overlap
    stays ~0.72 across it), needs no prediction to point at, and therefore cannot
    manufacture agreement with the prediction it is being compared to.  Both
    readings are recorded; ``selection_agrees`` marks where the instrument's own
    rule would have given the same answer (it does, everywhere outside the
    handoff window -- including at all 13 configurations of Appendix J's tables).
    """
    model = LewinFormer(cfg)
    result = model.run(nsteps=nsteps or cfg.nepochs)
    state = torch.cat([model.person_p, model.env_p])
    r0, rate, adopted = model.settled_transmission(state)

    neutral = model.neutral_state(state)
    jac = model.coupled_jacobian(neutral).double()
    eigs, vecs = torch.linalg.eig(jac)
    predicted = 1.0 + cfg.eta * rate

    # The eigenvector rule selects from the FULL spectrum.  The trivial-eigenvalue
    # filter exists only to keep the nearest-to-prediction rule off the conserved
    # directions; applied here it would delete the transmission mode itself at the
    # multiplier crossing, where lam0 - 1 passes through zero -- the same handoff
    # in a new disguise.  It is unnecessary: the conserved directions are culture
    # ORTHOGONAL to P's identity, so their overlap with the probe is ~0 (the
    # recorded runner-up is 0.00-0.06 against 0.70-0.96).
    culture = neutral[cfg.d :].double()
    probe = torch.cat([torch.zeros(cfg.d, dtype=torch.float64), culture / culture.norm()])
    overlaps = (vecs.conj().transpose(0, 1) @ probe.to(vecs.dtype)).abs() / vecs.norm(dim=0)
    ranked = overlaps.argsort(descending=True)
    i = int(ranked[0])
    lam0 = eigs[i].real.item()
    overlap_second = overlaps[int(ranked[1])].item() if ranked.numel() > 1 else 0.0

    # the instrument's own rule, reproduced exactly: filter, then nearest
    keep = (eigs - 1.0).abs() > _TRIVIAL
    eigs_n = eigs[keep] if bool(keep.any()) else eigs
    lam0_nearest = eigs_n[int((eigs_n - predicted).abs().argmin())].real.item()
    others = torch.cat([eigs[:i], eigs[i + 1 :]])
    margin = (others - lam0).abs().min().item() if others.numel() else float("nan")

    return Reading(
        lambda_identity=cfg.lambda_identity,
        mu_norm=cfg.mu_norm,
        seed=cfg.seed,
        transverse_decay=cfg.transverse_decay,
        g=result.field_mag,
        rate=rate,
        r0=r0,
        adopted=adopted,
        lam0=lam0,
        lam0_nearest=lam0_nearest,
        lam0_f32=result.neutral_multiplier,
        overlap=overlaps[i].item(),
        overlap_second=overlap_second,
        selection_agrees=lam0_nearest == lam0,
        predicted=predicted,
        residual=lam0 - predicted,
        margin=margin,
        identified_by_distance=margin > abs(lam0 - predicted),
        identified_by_eigenvector=overlaps[i].item() > 2.0 * overlap_second,
        converged=result.converged,
    )


class Instrument:
    """Cached evaluator: one run per parameter value, reused by both bisections."""

    def __init__(self, base: SweepConfig, axis: str, nsteps: int | None = None):
        if axis not in ("lam", "mu"):
            raise ValueError(f"axis must be 'lam' or 'mu', got {axis!r}")
        self.base = base
        self.axis = axis
        self.nsteps = nsteps
        self._cache: dict[float, Reading] = {}
        self.runs = 0

    def at(self, x: float) -> Reading:
        key = round(float(x), 12)
        if key not in self._cache:
            kw = {"lambda_identity": key} if self.axis == "lam" else {"mu_norm": key}
            self._cache[key] = read(replace(self.base, **kw), self.nsteps)
            self.runs += 1
        return self._cache[key]

    def readings(self) -> list[Reading]:
        return [self._cache[k] for k in sorted(self._cache)]


def _bracket(inst: Instrument, f, guess: float, *, lo_floor: float = 1e-3) -> tuple[float, float]:
    """Expand a bracket around ``guess`` until f changes sign across it."""
    lo, hi = 0.75 * guess, 1.25 * guess
    for _ in range(12):
        flo, fhi = f(inst.at(lo)), f(inst.at(hi))
        if flo == 0.0:
            return lo, lo
        if fhi == 0.0:
            return hi, hi
        if flo * fhi < 0.0:
            return lo, hi
        lo = max(lo_floor, lo - 0.5 * (hi - lo))
        hi = hi + 0.5 * (hi - lo)
    raise RuntimeError(f"no sign change bracketing {guess} on axis {inst.axis}")


def bisect_root(inst: Instrument, f, guess: float, tol: float) -> tuple[float, float]:
    """Bisect f to ``tol`` on the instrument's axis.  Returns (root, halfwidth)."""
    lo, hi = _bracket(inst, f, guess)
    if lo == hi:
        return lo, 0.0
    flo = f(inst.at(lo))
    while hi - lo > tol:
        mid = 0.5 * (lo + hi)
        fmid = f(inst.at(mid))
        if fmid == 0.0:
            return mid, 0.0
        if flo * fmid < 0.0:
            hi = mid
        else:
            lo, flo = mid, fmid
    return 0.5 * (lo + hi), 0.5 * (hi - lo)


def crossing(
    base: SweepConfig,
    axis: str,
    guess: float,
    tol: float = 1e-6,
    nsteps: int | None = None,
) -> dict[str, object]:
    """Locate both frontiers on ``axis`` by bisection and spend the budget."""
    inst = Instrument(base, axis, nsteps)
    t0 = time.time()

    x_rate, hw_rate = bisect_root(inst, lambda r: r.rate, guess, tol)
    x_mult, hw_mult = bisect_root(inst, lambda r: r.lam0 - 1.0, guess, tol)

    at_rate = inst.at(round(x_rate, 12))
    at_mult = inst.at(round(x_mult, 12))
    g = at_rate.g
    mu = at_rate.mu_norm if axis == "lam" else x_rate
    eta = base.eta

    displacement = x_mult - x_rate
    # d(rate)/d(axis) at the crossing: +g on the lambda' axis, -1 on the mu' axis.
    slope = g if axis == "lam" else -1.0
    d_rate = slope * displacement
    d_mult = eta * d_rate
    budget_axis = abs(mu / slope)  # the O(eta*mu') term, carried to this axis
    # First-order cross-check: the residual at the predicted crossing, converted
    # to axis units, must reproduce the bisected displacement.
    linearized = -at_rate.residual / (eta * slope)

    return {
        "axis": axis,
        "transverse_decay": base.transverse_decay,
        "seed": base.seed,
        "mu_norm": mu,
        "lambda_identity": base.lambda_identity if axis == "mu" else x_rate,
        "eta": eta,
        "g_at_crossing": g,
        "tol": tol,
        "crossing_rate": x_rate,
        "crossing_rate_halfwidth": hw_rate,
        "crossing_multiplier": x_mult,
        "crossing_multiplier_halfwidth": hw_mult,
        "displacement_axis": displacement,
        "displacement_rate": d_rate,
        "displacement_multiplier": d_mult,
        "budget_axis": budget_axis,
        "budget_rate": mu,
        "budget_multiplier": eta * mu,
        "spent": abs(displacement) / budget_axis,
        "linearized_displacement_axis": linearized,
        "adopted_at_crossing": at_rate.adopted,
        "residual_at_rate_crossing": at_rate.residual,
        "margin_at_rate_crossing": at_rate.margin,
        "identified_by_distance_at_rate_crossing": at_rate.identified_by_distance,
        "identified_by_distance_at_mult_crossing": at_mult.identified_by_distance,
        "identified_by_eigenvector_at_rate_crossing": at_rate.identified_by_eigenvector,
        "identified_by_eigenvector_at_mult_crossing": at_mult.identified_by_eigenvector,
        "overlap_at_rate_crossing": at_rate.overlap,
        "overlap_second_at_rate_crossing": at_rate.overlap_second,
        # the instrument's own nearest-to-prediction rule, at the crossing: where
        # this is False it has handed off to the near-unit cluster and would read
        # a displacement of zero.  Recorded, not used.
        "selection_agrees_at_rate_crossing": at_rate.selection_agrees,
        "selection_agrees_at_mult_crossing": at_mult.selection_agrees,
        "lam0_nearest_at_rate_crossing": at_rate.lam0_nearest,
        "converged": at_rate.converged and at_mult.converged,
        "runs": inst.runs,
        "seconds": round(time.time() - t0, 1),
    }


def _loglog_slope(xs: list[float], ys: list[float]) -> float:
    """Least-squares exponent of y ~ x**k, for the mu' scaling test.

    A displacement can come back EXACTLY zero -- both bisections converge to the
    same midpoint when the true separation is under the tolerance.  That is a
    result, not a failure, so such points are dropped from the fit and the fit is
    reported only if three survive; the zeros stay in the records.
    """
    pairs = [(x, y) for x, y in zip(xs, ys, strict=True) if x > 0 and y > 0]
    if len(pairs) < 3:
        return float("nan")
    lx = [math.log(x) for x, _ in pairs]
    ly = [math.log(y) for _, y in pairs]
    n = len(lx)
    mx, my = sum(lx) / n, sum(ly) / n
    num = sum((a - mx) * (b - my) for a, b in zip(lx, ly, strict=True))
    den = sum((a - mx) ** 2 for a in lx)
    return num / den if den else float("nan")


#: the 13 distinct configurations of Appendix J's two sweep tables
_TABLE_ROWS = [(lam, 0.5) for lam in (0.5, 0.7, 0.9, 1.0, 1.2, 1.5, 3.0)] + [
    (3.0, mu) for mu in (1.0, 1.4, 1.65, 1.9, 2.2, 2.6)
]


def table_selection_check(transverse_decay: bool = False) -> list[dict[str, object]]:
    """Does the handoff contaminate any row Appendix J actually prints?

    The crossing measurement had to replace the instrument's eigenvalue-selection
    rule; that raises the question of whether the printed table is affected too.
    Each recorded configuration is re-read with both rules and the answer stated
    per row, rather than assumed from the fact that the rows sit far from R0 = 1.
    """
    out: list[dict[str, object]] = []
    for lam, mu in _TABLE_ROWS:
        r = read(
            SweepConfig(lambda_identity=lam, mu_norm=mu, seed=0, transverse_decay=transverse_decay)
        )
        out.append(
            {
                "lambda_identity": lam,
                "mu_norm": mu,
                "r0": r.r0,
                "rate": r.rate,
                "lam0_overlap": r.lam0,
                "lam0_nearest": r.lam0_nearest,
                "lam0_f32_recorded": r.lam0_f32,
                "selection_agrees": r.selection_agrees,
                "overlap": r.overlap,
                "overlap_second": r.overlap_second,
            }
        )
    return out


def handoff_edge(
    base: SweepConfig, axis: str, crossing_at: float, tol: float = 1e-6
) -> dict[str, object]:
    """How wide is the window where the instrument's own rule loses the mode?

    Bisects, on the same axis, the point at which ``selection_agrees`` flips: far
    from the crossing the nearest-to-prediction rule picks the transmission mode,
    close to it the conserved cluster wins.  Approached from BELOW the crossing,
    where the mode is still clearly separated, so the search starts in the region
    the recorded table lives in.  Reported in axis units and, multiplied by
    eta*g, in multiplier units -- which is what makes it comparable to the
    |lambda_0 - 1| of a printed row.
    """
    inst = Instrument(base, axis, None)
    lo, hi = crossing_at - 0.25 * abs(crossing_at), crossing_at  # agrees .. disagrees
    if inst.at(lo).selection_agrees == inst.at(hi).selection_agrees:
        return {"edge_axis": float("nan"), "reason": "no flip across the bracket"}
    while hi - lo > tol:
        mid = 0.5 * (lo + hi)
        if inst.at(mid).selection_agrees:
            lo = mid
        else:
            hi = mid
    edge = 0.5 * (lo + hi)
    at = inst.at(round(lo, 12))
    width = abs(crossing_at - edge)
    return {
        "axis": axis,
        "transverse_decay": base.transverse_decay,
        "mu_norm": at.mu_norm,
        "crossing_at": crossing_at,
        "edge_at": edge,
        "window_half_width_axis": width,
        "window_half_width_multiplier": base.eta * at.g * width,
        "runs": inst.runs,
    }


def _line(r: dict[str, object]) -> str:
    return (
        f"{'v3 ' if r['transverse_decay'] else 'rec'} axis={r['axis']} "
        f"mu={float(r['mu_norm']):.3f} seed={r['seed']} "
        f"rate@{float(r['crossing_rate']):.6f} mult@{float(r['crossing_multiplier']):.6f} "
        f"D={float(r['displacement_axis']):+.3e} "
        f"spent={float(r['spent']):.2e} "
        f"ovl={float(r['overlap_at_rate_crossing']):.2f}/{float(r['overlap_second_at_rate_crossing']):.2f} "
        f"({r['runs']} runs, {r['seconds']}s)"
    )


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--out", type=Path, default=None, help="write JSON here")
    ap.add_argument("--tol", type=float, default=1e-6, help="bisection tolerance on the axis")
    ap.add_argument("--smoke", action="store_true", help="one config, coarse tolerance")
    ap.add_argument(
        "--mus",
        type=float,
        nargs="+",
        default=[0.1, 0.25, 0.5, 1.0, 1.65, 2.2],
        help="mu' values for the lambda'-axis scan (the O(mu') scaling test)",
    )
    ap.add_argument("--seeds", type=int, nargs="+", default=[0, 1, 2])
    args = ap.parse_args()

    torch.set_num_threads(4)
    g0 = 0.565  # only the initial bracket guess; every number below is measured

    records: list[dict[str, object]] = []

    def take(rec: dict[str, object]) -> dict[str, object]:
        records.append(rec)
        print(_line(rec), flush=True)
        return rec

    if args.smoke:
        take(
            crossing(
                SweepConfig(mu_norm=0.5, seed=0, transverse_decay=True),
                axis="lam",
                guess=0.5 / g0,
                tol=1e-4,
            )
        )
    else:
        # (1) lambda'-axis crossing across mu', on both instruments: the scaling test.
        for td in (True, False):
            for mu in args.mus:
                take(
                    crossing(
                        SweepConfig(mu_norm=mu, seed=0, transverse_decay=td),
                        axis="lam",
                        guess=mu / g0,
                        tol=args.tol,
                    )
                )
        # (2) seed spread at the recorded sweep's own norm.
        for seed in args.seeds[1:]:
            for td in (True, False):
                take(
                    crossing(
                        SweepConfig(mu_norm=0.5, seed=seed, transverse_decay=td),
                        axis="lam",
                        guess=0.5 / g0,
                        tol=args.tol,
                    )
                )
        # (3) the other axis of Appendix J: identity fixed at 3.0, norm swept.
        for td in (True, False):
            take(
                crossing(
                    SweepConfig(lambda_identity=3.0, seed=0, transverse_decay=td),
                    axis="mu",
                    guess=3.0 * g0,
                    tol=args.tol,
                )
            )

    handoff: dict[str, object] = {}
    if not args.smoke:
        # the recorded instrument at the recorded sweep's own norm, where the
        # printed table lives: how close to its frontier can a row sit?
        rate_cross = next(
            float(r["crossing_rate"])
            for r in records
            if r["axis"] == "lam"
            and not r["transverse_decay"]
            and r["mu_norm"] == 0.5
            and r["seed"] == 0
        )
        handoff = handoff_edge(
            SweepConfig(mu_norm=0.5, seed=0, transverse_decay=False), "lam", rate_cross
        )
        print(f"handoff half-width: {handoff}", flush=True)

    table = [] if args.smoke else table_selection_check(transverse_decay=False)
    for t in table:
        if not t["selection_agrees"]:
            print(
                f"  TABLE ROW AFFECTED: lam'={t['lambda_identity']} mu'={t['mu_norm']}", flush=True
            )

    if args.out:  # records first: the summary must never be what loses a long run
        args.out.write_text(
            json.dumps({"records": records, "appendix_j_rows": table, "handoff": handoff}, indent=1)
            + "\n",
            encoding="utf-8",
        )

    summary: dict[str, object] = {
        "worst_spent": max(r["spent"] for r in records),
        "worst_displacement_multiplier": max(abs(r["displacement_multiplier"]) for r in records),
        "all_identified_by_eigenvector": all(
            r["identified_by_eigenvector_at_rate_crossing"]
            and r["identified_by_eigenvector_at_mult_crossing"]
            for r in records
        ),
        # False by design on the recorded instrument: see Reading's note.
        "all_identified_by_distance": all(
            r["identified_by_distance_at_rate_crossing"]
            and r["identified_by_distance_at_mult_crossing"]
            for r in records
        ),
        # Where the eigenvector rule fails, it fails for a reason that is itself
        # the finding: at the MULTIPLIER crossing of the RECORDED instrument the
        # transmission mode has passed through 1 and is numerically degenerate
        # with the conserved near-manifold that lives there (both at |ev-1| ~ 2e-9,
        # one overlap split across a 2-dimensional eigenspace).  Nothing can
        # separate them at that point because they coincide; v3, which dissolves
        # the manifold, keeps its competitor at 2.4e-2 and identifies cleanly.
        # So the crossing is located by both and CERTIFIED only by v3.
        "eigenvector_failures_are_recorded_instrument_at_multiplier_crossing_only": all(
            (not r["transverse_decay"]) and r["identified_by_eigenvector_at_rate_crossing"]
            for r in records
            if not (
                r["identified_by_eigenvector_at_rate_crossing"]
                and r["identified_by_eigenvector_at_mult_crossing"]
            )
        ),
        "all_identified_by_eigenvector_v3": all(
            r["identified_by_eigenvector_at_rate_crossing"]
            and r["identified_by_eigenvector_at_mult_crossing"]
            for r in records
            if r["transverse_decay"]
        ),
        "worst_overlap": min(float(r["overlap_at_rate_crossing"]) for r in records),
        "worst_overlap_runner_up": max(
            float(r["overlap_second_at_rate_crossing"]) for r in records
        ),
        "all_converged": all(r["converged"] for r in records),
        "appendix_j_rows_unaffected": all(t["selection_agrees"] for t in table) if table else None,
    }
    if table and handoff.get("window_half_width_multiplier"):
        closest = min(abs(float(t["lam0_overlap"]) - 1.0) for t in table)
        summary["closest_printed_row_from_1"] = closest
        summary["closest_printed_row_in_handoff_widths"] = closest / float(
            handoff["window_half_width_multiplier"]
        )
    scan = [r for r in records if r["axis"] == "lam" and r["seed"] == 0 and r["transverse_decay"]]
    if len(scan) > 2:
        summary["mu_scaling_exponent_v3"] = _loglog_slope(
            [float(r["mu_norm"]) for r in scan],
            [abs(float(r["displacement_axis"])) for r in scan],
        )
    scan0 = [
        r for r in records if r["axis"] == "lam" and r["seed"] == 0 and not r["transverse_decay"]
    ]
    if len(scan0) > 2:
        summary["mu_scaling_exponent_recorded"] = _loglog_slope(
            [float(r["mu_norm"]) for r in scan0],
            [abs(float(r["displacement_axis"])) for r in scan0],
        )

    payload = {
        "records": records,
        "appendix_j_rows": table,
        "handoff": handoff,
        "summary": summary,
    }
    text = json.dumps(payload, indent=1)  # serialize first: a mid-dump error truncates the file
    if args.out:
        args.out.write_text(text + "\n", encoding="utf-8")
        print(f"wrote {args.out}")
    print(json.dumps(summary, indent=1))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
