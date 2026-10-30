src: research plan (Claude Code, session 2026-08-22), persisted per user request ("attack the main problem, write a plan to persist")
title: Attacking the free-field la estabilidad rápida problem — robustness of monotonicity near the tied line
status: Tier 0 CLOSED; "full resolution" sub-result CLOSED (MonotoneForcesGradientTied.v); Tier 1 CLOSED 2026-08-22 (coq/theories/NearTiedLineLocalStability.v, 0 Admitted, 2 Qed) — this is the one that actually extends proof coverage, not just confirms a boundary; Tier 1's abstract-to-concrete gap CLOSED 2026-08-22 (coq/theories/TiedLineMultiRegionInstance.v, 0 Admitted, 7 Qed); Tier 2 (corrected version — indirect/Lyapunov method, not MVT+Banach) CLOSED 2026-08-22 (coq/theories/LinearizationImpliesLocalStability.v, 0 Admitted, 4 Qed, compiled clean first attempt)

# Context

The paper's own introduction (`manuscript/paper.md:63-88`) states the central open
problem directly: for the **free field** (V unrelated to C), "la estabilidad rápida sigue siendo el
**problema abierto** que motivó todo el marco." The structural reason, spelled out in
`sources/umbral-rapido-lento-cierre-regimen-saciado.md` §5 (lines 59-85): the fixed-point
Jacobian is `D_xF = I + η·D_pb`, and only the *sign* of `D_pb` (via `Cov_w(V,C)`)
decides stability — `η` can never fix a bad sign. The only route that works "for free"
is when `b` is literally a gradient of a convex function (the tied/satiated branch,
`V=cWq^T C`, `c<0`) — now **fully closed in Coq, both directions**, as of 2026-08-21/22
(`coq/theories/BaillonHaddadSatiatedConvergence.v`: `satiated_branch_converges` for
`c<0`, `strict_monotone_gradient_gives_strictly_expansive` for `c>0`). For genuinely
free `V`, `Cov_w(V,C)` can change sign region-to-region with no structural reason not
to — a concrete counterexample already exists (`C=(-1,0,1), V=(-1,10,-1)`, `R=3`,
alternating stability roots, `sources/umbral-rapido-lento-cierre-regimen-saciado.md:330-331`).
> **Update 2026-10-29.** `satiated_branch_converges` and the Opial axiom are gone; Observation 11(a) is proved without Opial in `coq/theories/Observacion11FixedPointExists.v` (`observacion11_a`).

The source doc names the prescribed-but-unattempted path explicitly (§5 line 81, §7
line 333-335): *"la vía de operadores monótonos que el propio paper prescribe en §5,
ítem 1b"* — generalize from "gradient of a convex function" (which forces a symmetric
Jacobian) to "monotone operator" (which only needs the Jacobian's **symmetric part**
negative-(semi)-definite — strictly weaker, and does not require `b` to be a gradient
at all). Nobody had attempted this generalization yet, in prose or in Coq, before this
plan.

**The concrete idea, found by re-deriving rather than following prior sketches**: the
2026-08-21 `PsdRepeller.v` work already proved the exact tool needed, for the opposite
(repelling) direction — `open_ball_repeller`: a coercive matrix `M1` plus a *bounded*
perturbation `M2` (bounded via Cauchy-Schwarz + AM-GM, no eigenvalues) stays coercive.
At the tied point, `D_pb` is symmetric and negative-(semi)-definite (satiation). Perturb
`V = c·Wq^T C + Δ` for small `Δ`: `Cov_w(V,C) = c·Cov_w(C,C) + Cov_w(Δ,C)` (bilinearity
of covariance in its first argument), so `D_pb` picks up a generally **non-symmetric**
term from `Δ` — but monotonicity of `b` only needs the **symmetric part** of `D_pb` to
stay NSD, which is exactly `bil(D_pb, u, u)` for all `u` — the same quadratic-form
language `PsdRepeller.v` and `BaillonHaddadSatiatedConvergence.v` already use, and the
same Cauchy-Schwarz + AM-GM bound already proven to work there. If this goes through, it
shows la estabilidad rápida's local half closes on a genuine **open neighborhood** of the tied line, not
just the line itself — the positive-side mirror of Observación 8 (which shows the *free*
point `V=C` is surrounded by an open ball of *repulsion*).

**Honest scope, stated up front**: this does **not** solve la estabilidad rápida for arbitrary free `V`
— the counterexample proves that's false in general, and this plan does not promise
otherwise. It extends the *closed* region of V-space from "exactly the tied line" to
"an open neighborhood of it," the correct, achievable generalization matching this
project's own established "simplify by generalising" pattern, not an attempt to resolve
the paper's full motivating question in one pass.

# Ceiling: what full resolution would require, and why it's out of reach

Asked directly ("what does solve the main problem?", 2026-08-22) — worth stating
precisely rather than leaving implicit. "Full resolution" can only mean one of two
things, since "la estabilidad rápida holds for arbitrary free `V`" is already **false** (the
counterexample below proves it, not just leaves it unproven):

1. **A complete phase diagram** — exact necessary-and-sufficient conditions on
   `{V_i,C_i,Wq,Wk}` for la estabilidad rápida. This would need: (a) general-dimension spectral theory
   for non-symmetric real matrices, the same wall this project has repeatedly and
   correctly deferred (Proposición 14(iv), Teorema 1's `P≻0`) — without it, no local
   classification exists for `d>1` fixed points, let alone a global one; (b) a
   uniform-over-the-simplex monotonicity classification (a semialgebraic/LMI-feasibility
   question, well past Cauchy-Schwarz+AM-GM); (c) for whatever's left over (almost
   certainly most of the space, per the counterexample) a full bifurcation map of
   attention's fixed-point dynamics — fixed point vs. cycle vs. chaos as a function of
   `V,C`. No such theory exists for softmax attention in the literature; this is open
   research on the scale of classifying fixed points of a general nonlinear map family,
   not a task with a known finite endpoint. **Not attempted by this plan.**
   **Update, later the same day**: item (a)'s wall itself — genuinely orthogonal work,
   not part of this plan, recorded in the sibling document
   `sources/muro-espectral-numeros-complejos-nativo-2026-08-22.md` — turned out to be
   5/6 closeable once someone actually checked the native (non-WASM) toolchain instead
   of re-citing the deferral: `Proposición 14(iv)`'s eigenvalue-reality/purely-imaginary
   foundations, a Hermitian square root, a real eigenvector, and its orthogonal
   complement's invariance are all now `⊢`, 0 `Admitted`; only the induction assembling
   the full real eigenbasis is left. This does **not** change the verdict above — (b)
   and (c) are untouched and remain open research on their own — but "the same wall this
   project has repeatedly and correctly deferred" is no longer accurate as a blanket
   description of (a); see that document for exactly what's closed and what remains.
2. **The best achievable sufficient conditions, pushed as far as they go** — what
   Tiers 0-2 actually do.

**A concrete result found while scoping Tier 1, which bounds Tier 1's own ambition**:
is there a *bigger* exactly-monotone-but-not-gradient family hiding inside the
linear-tied case `V_i=AC_i` (Observación 10's own setup), not just a small
perturbation of the known line? No — provable in a few lines. Monotonicity of `b` at a
point reduces to `x^T A·Σ·Wq·x ≤ 0` for all `x`, `Σ:=Cov_w(C,C)⪰0`. Requiring this as
`Σ` ranges over enough rank-1 directions `uu^T` forces `Au` to be a non-positive
multiple of `Wq^Tu` for every realizable `u`; since `A` is linear, this forces every
vector in a spanning set to be an eigenvector of the same map, which (via
`all_vectors_eigen_scalar`, already proven in `GradientTiedReadUniqueness.v`) forces
`A=-λWq^T` for a single scalar `λ>0` — exactly Observación 10's tied-gradient line.
**Within the linear-tied family, monotonicity required everywhere reachable collapses
back onto the line already known; there is no undiscovered wider exact family there.**
Consequence for Tier 1: it must stay **local in `p`** (a bounded operating region `K`,
matching Apéndice K.3's own bounded-`K` convention — not "for all `p∈R^d`", which the
argument above shows would force exact tied structure again, defeating the point).
Pushing Tier 1 to hold globally-in-`p` is not a stronger version of the same result —
per the argument above it would silently collapse back to zero new ground. Tier 1's
correct target is: an open neighborhood in **both** `V`-space and a bounded `p`-region,
not "all of `R^d`".

# Prerequisite gap found during scoping (not previously flagged anywhere)

The fluctuation-dissipation identity `D_pb = (1/T)Cov_w(V,C)·Wq` is currently mechanized
**only in scalar form** (`coq/theories/FluctuationDissipation.v`, `d=1`, `N : R` not a
vector) — matching Observación 9's own `d=1`-only scope
(`manuscript/paper.md:3206-3216`). The **general-dimension** Jacobian identity for
arbitrary (non-tied) `V` has never been mechanized: `AntisymmetricFD_Bivector.v` only
covers `d=2` (bivector reading), and `OperatorNormAttention.v`'s `HessianSmoothness`
section only covers the tied case (`V:=C`, second derivative of `φ`). Tier 0 below
closes this using an already-proven technique from this exact codebase
(`Proposicion20PrincipioB.v`'s `principio_b_axis_reconstruction`: Jacobian entries
reconstructed one axis at a time via `derivable_pt_lim` restricted to a line, reusing
`Pursuit.v`/`Ranalysis1` — the same per-axis technique generalizes directly to `D_pb`).

# Implementation, tiered by honesty about difficulty

**Tier 0 — general-dimension fluctuation-dissipation identity (prerequisite).**
New file `coq/theories/FluctuationDissipationGeneralDim.v`. Generalize
`FluctuationDissipation.v`'s `fluctuation_dissipation` theorem (currently `d=1`) to
general `d`: `D_pb(p) = (1/T)·Cov_w(V,C)(p)·Wq`, computed axis-by-axis exactly as
`Proposicion20PrincipioB.v:43-54` does for `Γ` (`along`/`derivable_pt_lim`), reusing
`Pursuit.v`/`Ranalysis1` and this project's existing `sum_f_R0` softmax-weight algebra
(`weight`, `Zpart`, `Susc_eq_weighted_avg` patterns from `FluctuationDissipation.v`
itself, generalized from scalar `N` to vector `p`). Mechanical but load-bearing —
nothing in Tier 1 can be stated precisely without it.

**Tier 1 — local monotonicity survives perturbation (the new mathematical content).**
New file `coq/theories/SatiatedNeighborhoodMonotone.v`, built directly on Tier 0 plus
`PsdRepeller.v`'s `outer_perturbation_bound`/`cauchy_schwarz_vec` technique (reused, not
re-derived a third time). Statement, deliberately **local in `p` too** (bounded region
`K`, not all of `R^d` — see the "Ceiling" section above for why a global-in-`p` version
would collapse back to exact tied structure and add nothing): given `V = c·Wq^T C + Δ`
(`c<0`, tied structure plus perturbation), a coercivity margin `r0` for
`c·Wq^T Cov_w(C,C)(p) Wq` holding uniformly over `p∈K` (reusing `wcov_psd`/
`wcov_pd_of_span` from `SatiatedConvexity.v`), and a norm bound `DC` on `Δ`'s
contribution via Cauchy-Schwarz + AM-GM with `DC < r0` — the symmetric part of `D_pb(p)`
stays negative-definite for every `p∈K`, hence `b` is a genuinely monotone (not
necessarily gradient) operator on `K`, for `V` in an open neighborhood of the tied line.

**Tier 2 — global existence + convergence for the perturbed operator (harder, deferred
pending Tier 1's result).** Monotonicity alone (unlike gradient-of-convex) does not
hand over Baillon-Haddad for free — needs monotone-operator fixed-point theory
(Minty-Browder existence, or a generalized resolvent/proximal-point convergence
argument), a genuinely different classical fact from Opial's KM convergence, imported
as an explicit hypothesis (same convention as Brouwer/Opial/Baillon-Haddad elsewhere).
**Do not start Tier 2 until Tier 1 is done and checked against the actual literature
for the right named theorem** — verify before claiming, same discipline as the
Kalman/Levenshtein thread.

**Explicit non-goals**: no attempt to characterize arbitrary free `V` in general (the
counterexample forecloses that); no attempt at a full necessary-and-sufficient phase
diagram (see "Ceiling" section — open research, not a finite task); no attempt to make
Tier 1 hold for `p` ranging over all of `R^d` (provably collapses to the known tied
line, see "Ceiling" section); no attempt at a *global* mixing-time/rate bound; no
`manuscript/paper.md` prose changes until a tier is proven.

# Progress log

**2026-08-22: Tier 0 closed.** `coq/theories/FluctuationDissipationGeneralDim.v`, 0
`Admitted`, 17 `Qed`, `check.sh` exit 0. Proves `fluctuation_dissipation_general_dim`:
entry-wise, `∂b_k/∂p_l = (1/T)(Cov_w(V,C)Wq)_{k,l}`, general dimension, genuinely free
`V`. One implementation deviation from the original sketch, worth recording: the file
does NOT `Require Import Libertad.FluctuationDissipation` and reuse its objects via
Coq's automatic Section-variable generalization, as first considered — that path was
dropped as too fragile (the exact argument order Coq assigns to auto-generalized
definitions from another file is easy to get wrong and hard to verify without
compiling), in favor of a fully self-contained re-derivation mirroring
`FluctuationDissipation.v`'s own proof shape, adapted for an AFFINE (not purely linear)
exponent along the coordinate line. Also hit and fixed: `functional_extensionality` is
not available in this WASM build (`Coq.Logic.FunctionalExtensionality` not loaded) —
replaced everywhere it was needed with a small local lemma,
`derivable_pt_lim_pointwise_eq`, that transports a `derivable_pt_lim` fact across two
functions agreeing at every point (a pointwise hypothesis, not a function-equality
one) — a reusable pattern worth remembering for any future vector-calculus file in
this build. `sources/coq-verification-table.md`'s fluctuation-dissipation row,
`coq/README.md`, `coq/TEST_SUMMARY.md`, `_CoqProject` all updated.

**2026-08-22: "full resolution" sub-result closed** (user asked to "go full resolution,
trying all the options"). Per the Ceiling section above, full resolution of the
unrestricted free-field problem is open research and was not attempted. What WAS
attempted and closed: the sharpest achievable full-resolution result on the natural
restricted sub-problem — within the linear-tied family `V_i=AC_i` (Observación 10's own
object), is "monotone" (weaker than "gradient", doesn't require symmetry) a strictly
bigger class? `coq/theories/MonotoneForcesGradientTied.v`
(`monotone_forces_scalar_transport`, 0 `Admitted`, 11 `Qed`) proves NO — monotonicity
required for every realizable rank-1 covariance forces `A=cWq^T`, `c<=0`, the exact
tied line already known. This is a genuine strengthening of Observación 10 (monotone
and gradient coincide there), proved via two pieces of algebra new to this project
(Cauchy-Schwarz equality case; "quadratic nonpositive for all real t pins both
coefficients," evaluated at the vertex, division-free in the closing inequality) —
neither needs eigenvalues, this does NOT touch the deferred spectral wall. Debugging
notes worth keeping: (a) `induction n` broke repeatedly when `set`-bound local
definitions (`z0`, `D`, `K`) built from the SAME `n` were already in context — fixed by
extracting general bilinearity lemmas (`dotv_affine_l/r`, `dotv_add_r`,
`dotv_scal_sub_r`) with fully abstract coefficients BEFORE any such `set`, then
instantiating without further induction; (b) a `set`-bound `lam` was shadowed by a
freshly-written raw expression in a later `assert`, which `lra` could not see through
(local `let`-bindings are not unfolded by `lra`/`nra`'s preprocessing) — fixed by using
the bound name consistently; (c) a genuine arithmetic bug (a missing `nsqv n y` factor
in the key product identity) was caught by the compiler, not assumed away; (d) a
duplicate `exists c` copy-pasted from `GradientTiedReadUniqueness.v`'s ORIGINAL theorem
(which has a single existential, unlike this one's `exists c, c<=0 /\ ...`) caused an
opaque "not the right number of missing arguments" error, found only by isolating each
proof block into standalone probe lemmas sharing the same Section context.
`sources/coq-verification-table.md`'s Observación 10 row, `coq/README.md`,
`coq/TEST_SUMMARY.md`, `_CoqProject` all updated.

**2026-08-22: Tier 1 closed — the result that actually moves the needle.** User feedback,
verbatim: "u need something that move the needle, do the important thing" — correct
push-back: `MonotoneForcesGradientTied.v` only confirmed a boundary (no bigger family
exists), it didn't extend proof coverage. Tier 1 does: `coq/theories/
NearTiedLineLocalStability.v` (`near_tied_line_local_stability`, `near_tied_line_
strict_contraction`, 0 `Admitted`, 2 `Qed`, **both proved on the first compile attempt,
no debugging cycle needed** — the abstract-combinator design was right the first time)
generalizes Observación 9's local-stability threshold (`FluctuationDissipation.v`,
currently `d=1` only, per its own `coq-verification-table.md` row) to general dimension,
near the tied line. Key design choice: does NOT try to bound the spectral radius of the
(generally non-symmetric) Jacobian `D_pb` directly -- that is exactly the deferred
spectral wall. Instead reuses the explicit-threshold Lyapunov/norm style Observación 6/9
already use in their own proofs (never a bare eigenvalue claim): `M1` (tied-satiated
part) `r0`-coercive, `M2` (perturbation) bounded by `DC<r0`, `L` a Lipschitz/operator-norm
bound on the sum -- gives strict contraction for `eta` below the explicit threshold
`2(r0-DC)/L^2`. Reuses `PsdRepeller.v`'s own `nsq_step_expand`/`bil_matadd` (built for
the repelling case) sign-flipped for the contracting case -- exactly the kind of
"simplify by generalising" reuse this project has repeatedly found productive.
Registrations, `sources/coq-verification-table.md`'s Observación 9 row (added as an
explicitly-labeled complement, NOT a claim that Observación 9 itself is now
general-dimension -- that row's own scalar scope is unchanged), `coq/README.md`,
`coq/TEST_SUMMARY.md` all updated.

**Infrastructure note, unrelated to the math but worth recording**: mid-session, `./coq/
check.sh` started failing nondeterministically with "Cannot find a physical path bound
to logical path Reals/Arith/Prelude" -- root cause was a corrupted `/tmp/jscoq` package
cache from running `check.sh` concurrently with a background full-suite `pytest` run
(both processes racing to extract into the same shared cache directory). Fixed by
`rm -rf /tmp/jscoq` and not running Coq checks concurrently with the background test
suite. Also found and fixed in passing: the 4 base jsCoq packages (`coq-base`,
`coq-arith`, `coq-reals`, `coq-collections`) were missing from `wasm/` (only
`libertad.coq-pkg` was present) -- restored by copying from `wasm/node_modules/
jscoq/coq-pkgs/`. The 4 pytest failures this caused (`PriceAttention.v`,
`RelaxationGlobalContraction.v`, `SlowRuleGameLQ.v`, `Teorema1InstabilityGrowth.v`) were
confirmed transient -- all 4 recompile clean now, no code regression.

**2026-08-22: Tier 1's abstract-to-concrete gap closed.** `NearTiedLineLocalStability.v`
takes `M1`/`M2`/`Hcoercive`/`Hpert`/`HL` as abstract hypotheses at a given point — it
never assembles them from the real multi-region `Σ_C/E(Δ)` average, and its own header
says so explicitly. `coq/theories/TiedLineMultiRegionInstance.v`
(`tied_line_multi_region_local_stability`, 0 `Admitted`, 7 `Qed`) closes exactly that:
instantiates `M1tied`/`M2pert` against concrete region-indexed `Ctilde`/`Dtilde` data and
DERIVES the perturbation bound (`Hpert_instance`) from elementary per-region
Cauchy-Schwarz+AM-GM — `Hcoercive`/`HL` stay explicit hypotheses on the concrete objects
(same convention as `open_ball_repeller`; turning "the `C_i` affinely span" into a
numeric margin, or bounding an operator-norm sum, needs eigenvalues/compactness this WASM
build doesn't have). The crux technical fix, worth recording: an EARLIER attempt at this
exact assembly (flagged in `PsdRepeller.v`'s own header, 2026-08-21) used an unnormalized
region SUM, which is false for more than one region — summing `Rm+1` copies of a
per-region bound scales with `Rm+1`, it doesn't stay fixed. The fix here divides by
`INR(Rm+1)` (the region count) so the two factors of `(Rm+1)` — one from summing `Rm+1`
per-region bounds, one from the averaging denominator — cancel exactly, giving a bound
genuinely independent of region count (`sum_f_R0_const` + explicit field-equality step).
Registrations (`_CoqProject`, `coq/README.md`, `coq/TEST_SUMMARY.md`,
`sources/coq-verification-table.md`'s Observación 9 complement row) all updated;
`tests/test_coq_table_drift.py` re-run, 2 passed; full suite re-run clean, 366 passed.

**Not started**: Tier 2 (global convergence for the perturbed operator, needs
monotone-operator fixed-point theory, a different classical import from Baillon-Haddad).
**Literature scoping done 2026-08-22** (not yet attempted in Coq): in finite dimension,
the natural route is likely simpler than "import Minty-Browder" — this project already
has precedent (`RelaxationGlobalContraction.v`, `MVT_cor2`, confirmed present in this
WASM `Coq.Reals` build) for turning a pointwise derivative/Jacobian bound into a genuine
GLOBAL Lipschitz bound via the mean-value inequality, then closing existence+uniqueness+
convergence via Banach's fixed-point theorem — no need for the heavier
maximal-monotone-operator machinery Minty-Browder is built for, which targets general
Banach/Hilbert-space existence-of-a-zero questions this project's finite-dimensional,
fully explicit setting doesn't need. Concretely: `NearTiedLineLocalStability.v`'s
per-point contraction bound, IF it in fact holds uniformly for `M1(p)+M2(p)` (the
Jacobian evaluated at every `p∈K`, not just one frozen point — matching the Tier 1 prose
above, "for every `p∈K`"), already gives a uniform operator-norm bound `<1` on the
Jacobian across `K`; the missing piece is a vector-valued (`R^n→R^n`) mean-value
inequality connecting that Jacobian bound to an actual global Lipschitz bound on the
nonlinear step map itself, the same "restrict to a line, differentiate along it" idea
`FluctuationDissipationGeneralDim.v`'s `along` technique and `RelaxationGlobalContraction.v`'s
`MVT_cor2` application both already use, just not yet composed for a genuinely
multivariate (not axis-restricted) segment. This is a real, nontrivial new lemma, not a
one-line corollary — the honest next Coq target for Tier 2, not yet attempted.

**Correction to the above, found on re-reading what Tier 1 actually proves (not what
the Tier-1 prose above aspired to)**: `NearTiedLineLocalStability.v`'s own header already
discloses this precisely — `Hcoercive`/`Hpert`/`HL` are hypotheses **at a given point**
(matching Observación 9's own "local stability of a GIVEN fixed point" scope), not a
family holding uniformly as `p` ranges over `K`. `TiedLineMultiRegionInstance.v`
instantiates that single-point statement against real region data; it does not (and was
never claimed to) produce a Jacobian bound valid over a neighborhood in `p`. So the
MVT→global-Lipschitz→Banach route sketched just above solves a DIFFERENT, harder problem
(uniform-in-`p` monotonicity on `K`, the full ambition in this plan's own Tier 1
paragraph) than what Tier 1 + its instance actually deliver (linearized stability at one
point, presumably the known fixed point `p*=0` from Observación 6). The right-sized Tier
2, matching what's actually on hand: **the indirect/Lyapunov method** — a linearization
that is a strict norm-contraction at a fixed point implies the fixed point is a genuine
*locally asymptotically stable fixed point of the nonlinear discrete map itself* (not
just of its linear approximation), with an explicit basin of attraction. This is the
standard finite-dimensional fact underlying "linearize and check the linear part
contracts" arguments (the discrete-time analogue of Hartman–Grobman / Lyapunov's
indirect method), genuinely smaller and more honest than importing a global MVT+Banach
argument for a uniform-in-`p` claim nobody has actually established yet. Not yet
attempted; this is the corrected next target, not the MVT one above (kept for the record
of what was considered and ruled out, not because it's wrong math — it answers a
question this project hasn't actually proven the premise of).

**2026-08-22: Tier 2 (corrected version) CLOSED.** `coq/theories/LinearizationImpliesLocalStability.v`
(`linearization_implies_local_stability`, 0 `Admitted`, 4 `Qed`, compiled clean on the
first attempt) proves the indirect/Lyapunov-method statement scoped above. Precise
content: given (a) `Hlinear_contraction` — the linear part `step n M eta` strictly
contracts in quadratic form for every `x` (feed this Tier 1's own explicit ratio
`1 - eta*(2*(r0-DC) - eta*L*L)`, i.e. `delta := eta*(2*(r0-DC) - eta*L*L)`), and (b)
`HRem_bound` — an explicit `o(|x|)`-style bound `nsq(Rem x) <= eps^2 * nsq(x)` on the
nonlinear field's remainder, valid inside a ball of radius `rho` (imported as a
hypothesis, matching the project's Baillon-Haddad/Brouwer/Opial convention — deriving it
from the softmax field's own calculus is a separate, harder differentiability project,
not attempted here), and (c) one genuinely new explicit condition tying the two together,
`Hshrink : (1 + eta^2) * (1 - delta + eps^2) < 1` — the ACTUAL nonlinear discrete step
`step_nl x := step n M eta x + eta * Rem x` strictly contracts too, for every nonzero `x`
with `nsq(x) < rho^2`. This is genuine local asymptotic stability of the fixed point for
the real dynamics, not just its linearization — the corrected, right-sized Tier 2.
> **Update 2026-10-29.** Observation 19 no longer rests on `HRem_bound`: `coq/theories/Observacion19RealDynamics.v` derives the nonlinear contraction from the softmax field itself, and `coq/theories/Observacion19Margin.v` derives the margin `r0` from admissibility and takes `p*` from Observation 11 (`observacion19`).

Proof mechanics, worth recording: `nsq_step_nl_expand` expands `nsq(step_nl x)` via the
exact same four-step `sum_f_R0_ext`/`sum_f_R0_plus`/`sum_f_R0_scal_l`/`ring` pattern
`PsdRepeller.v`'s `nsq_step_expand` already established (just with an extra additive
`eta*Rem x` term). The cross term `2*eta*dot(step,Rem)` is bounded via a new
division-free Cauchy-Schwarz/AM-GM lemma, `dot_young (u v : Vec) (s : R) : 2*s*dot n u v
<= s*s*nsq n u + nsq n v`, proved for ANY real `s` (no positivity hypothesis needed at
all) by completing the square in `nsq n (fun i => s*u i + (-1)*v i) >= 0` — a genuine
generalization of `dot_prod_upper_bound` (`TiedLineMultiRegionInstance.v`) and
`outer_perturbation_bound` (`PsdRepeller.v`) from bounded vectors to arbitrary ones,
reusing the same completing-the-square mechanism, factored through a new general helper
`nsq_lincomb (u v : Vec) (a b : R) : nsq n (fun i => a*u i + b*v i) = a*a*nsq n u +
2*a*b*dot n u v + b*b*nsq n v` (itself the two-coefficient generalization of
`nsq_step_expand`'s specific `a=1` case). The final combination — multiplying two
already-derived inequalities by the nonnegative factor `1+eta^2`, then invoking
`Hshrink` — was done via explicit `Rmult_le_compat_l`/`Rmult_lt_compat_r` steps rather
than trusting `nra` to find the multiplicative certificate on its own; the very last step
(substituting the expanded/bounded pieces together) closed with a single final `nra`.
Registrations (`_CoqProject`, `coq/README.md`, `coq/TEST_SUMMARY.md`) updated;
`tests/test_coq_table_drift.py` re-run.

This closes the free-field attack plan's own scoped ambition end to end: Tier 0
(general-dimension fluctuation-dissipation identity) → Tier 1 (linearized local
stability, general dimension, near the tied line) → the abstract-to-concrete instance
(real multi-region data) → Tier 2 (the linearization result implies genuine nonlinear
local asymptotic stability). The explicit non-goals stated at the top of this plan still
stand unchanged: this does not solve la estabilidad rápida for arbitrary free `V` (the counterexample
still stands), and no attempt was made at a full phase diagram or a global-in-`p`
result — see the "Ceiling" section above, unchanged by any of today's work.

# Verification

- Each tier's new file: `./coq/check.sh theories/<file>.v`, 0 `Admitted`, exit 0.
- `tests/test_coq_table_drift.py` after each `_CoqProject`/table registration.
- Full suite before considering any tier done.
- `sources/coq-verification-table.md` gets a new row only once a tier is actually
  proved.
- If Tier 1 succeeds, the natural landing spot in `manuscript/paper.md` is a new
  sub-item alongside Observación 11 in Apéndice K.13, not a new top-level Observación
  number — decide exact framing with the user once there's a real result to describe.
