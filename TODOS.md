# TODOs

## 2026-08-28 (3rd pass): Observaciones 5 and 14 closed — two small (a)-candidates from a third, systematically-swept full-project audit

A third `/full-project-audit` invocation the same day, deliberately not re-treading
Observación 11/12 (already closed and audited earlier that day), did a systematic sweep of
the WHOLE `sources/coq-verification-table.md` looking for other "Observación-12-shaped" gaps
(a row marked `∅`/`◐` whose own text names a dependency already `⊢` elsewhere). Most
candidates turned out to need genuinely new infrastructure, not assembly — a thinner haul
than round 2, reported honestly as such. Two SEPARATE small (a)-candidates surfaced instead
(not dependency-assembly, just individually small/bounded):

**`coq/theories/Observacion5GradWvZero.v`** — the table's own words: "hecho de cálculo
trivial (la exponencial normalizadora no depende de $W_v$), nunca mecanizado; el propio
puntero de prueba del paper (Apéndice G.7) también es una sola oración de prosa." Formalizes
$\mathcal F_X=-\ln Z_X$, $Z_X=\sum_j\exp(\alpha_j/T)$, $\alpha_j=(W_qp)^\top(W_ke_j)$ — $W_v$
never appears — and shows the derivative along an ARBITRARY curve of $W_v$-variation is 0
(`derivable_pt_lim_const`, one line: `Fcal`'s own Coq term never mentions the curve at all).
Compiled clean first try after fixing `dotp`/`mv`'s post-section-close argument order (same
lesson as the Observación 11 pass: don't guess, check the flattened signature).

**`coq/theories/Observacion14GenericIndependence.v`** — the table's own words:
"`RedQueenIndependence.v:195-220` re-expone el mismo argumento en un comentario al explicar
por qué NO aplica al modelo LQ, pero nunca mecaniza la construcción en sí." Verified: that
comment (there labelled "Observación 4," the pre-renumbering name) genuinely only USES the
independence claim argumentatively — never builds the witness. Built it: `u(x):=gamma*x` has
`u'(v)=gamma` for every `v` (re-derived the `const_mul_deriv2` pattern locally rather than
importing `SatiatedDescentLemma.v` for one small lemma); one-hot-at-0 vectors give
`⟨V1P,V1E⟩=s` for any target value (stronger than the paper's own "sign" phrasing). Compiled
clean first try.

Both registered at the usual points (`_CoqProject`, `coq/README.md`, `coq/TEST_SUMMARY.md`,
`sources/coq-verification-table.md`, both rows `∅` → `⊢`). `manuscript/paper.md` not touched
— neither Observación carries a Coq-status marker there. Drift test passes.

## 2026-08-28 (2nd pass): Observación 12's assembly gap closed — third blocker found by a second, broadened full-project audit

After the two Observación 11 passes earlier the same day, a second `/full-project-audit`
invocation (deliberately broadened past Observación 11, which had just been closed and
audited) found one genuine new item: `sources/coq-verification-table.md:30`'s Observación 12
row was `∅ no intentado`, but its own text says it depends only on Proposición 15(i)/(ii) —
already `⊢` in `BivectorLagrange.v` — "pero el ensamblaje no está hecho." Category (a),
bounded, known technique.

`coq/theories/AggregateWedgeNormObservacion12.v` closes it, more simply than the paper's own
demonstration: the paper proves the identity via Pythagoras over the orthonormal `Λ²` basis
(`{δ_{i*}∧δ_i}`, Proposición 15(ii), with the `i=i*` term killed by 15(i)). This file instead
notices that wedge BILINEARITY means the aggregate bivector `Σ_i w_i(δ_{i*}∧δ_i)` is literally
the SINGLE wedge `δ_{i*}∧w` — already implicit in `BivectorLagrange.v`'s `wcoef` component
formula, no extra lemma needed to move between the two representations (`w` itself, as a
`nat -> R` function, IS `Σ_i w_i δ_i`). That collapses the whole assembly to one application
of `lagrange_identity` (Proposición 17, already `⊢`) to the pair `(delta i*, w)`, plus one new
three-line "picking" lemma (`ip_delta_left`, the mirror image of the file's own
`ip_delta_self`): `⟨δ_{i*}, w⟩ = w_{i*}`. `observacion12_aggregate_wedge_norm`:
`‖δ_{i*}∧w‖² = ‖w‖² - w_{i*}²`, general dimension. 0 `Admitted`, `check.sh` code 0, compiled
clean first try (no debugging notes this pass — the proof mirrors `wedge_sq_unit_at_miss`'s
own structure almost exactly).

**Honest scope**: proves the EQUALITY half of Observación 12 only. The paper's follow-on bound
(`≤ 1-w_{i*}`, the "masa fuera de blanco") is a separate, elementary probability-simplex fact
— needs a "single term of a nonnegative sum is bounded by the sum restricted to the other
indices" lemma this file doesn't build (checked: no such lemma already exists project-wide;
the closest is `sum_sq_le_sq_sum`-style "sum of squares ≤ square of sum" reasoning, which gives
a WEAKER, un-sharp bound here because it doesn't exclude the `i*` term correctly — verified by
hand before deciding not to force it). Not attempted, not claimed closed.

Registered at 3 of the usual points (`_CoqProject`, `coq/README.md`, `coq/TEST_SUMMARY.md`,
`sources/coq-verification-table.md` row 30 updated from `∅` to `⊢`). `manuscript/paper.md`
checked and left untouched — its own Observación 12 text never carries a `⊢`/`◐`/`∅` Coq-status
marker (unlike Teorema 1/Observaciones 8/10/11/Apéndices K.3/K.14 in §6.4's summary), so there
was nothing stale to fix there.

## 2026-08-28: P1 from the full-project audit — `cocoercive_gradient` discharged LITERALLY, both branches of Observación 11 now ⊢ end to end

`SatiatedDescentLemma.v` (2026-08-27) proved `satiated_cocoercive`, the exact mathematical
content `BaillonHaddadSatiatedConvergence.v`'s `Hypothesis cocoercive_gradient` needs — but
left the `Hypothesis` itself still abstract/imported, same as `SatiatedGradientMonotone.v` had
left `monotone_gradient` for the `c>0` branch until `SatiatedBranchExpansive.v` closed it.
Same fix applied here: `coq/theories/SatiatedCocoercivityDischarge.v` re-derives
`BaillonHaddadSatiatedConvergence.v`'s short final assembly step locally (`nsq`/`dist2`/`S`/
`S_diff_pointwise`/`S_diff_nsq`/`dist2_gradient_step_expand`/`dotp_sym`, ~5 lemmas, same
proofs) to avoid the documented `Vec`/`dotp`/`vsub` name collision under `check.sh`'s
flattening, and applies it directly to the concrete `grad`/`satiated_cocoercive` this project
already has. `satiated_cocoercive_gives_nonexpansive`: no `Hypothesis` left uninstantiated in
this chain. 0 `Admitted`, `coqc` native code 0, `./coq/check.sh` code 0.

**Debugging notes worth keeping** (fed back into `attack-coq-gap/SKILL.md`):
- A `Theorem`/`Lemma` inside a closed `Section` generalizes over ONLY the section
  variables/hypotheses it actually transitively uses, in declaration order — not the full
  declared list. Guessing the post-close argument order from the `Section` header is
  unreliable; `Lc` turned out to need only `T bq RE2` (dropping `nR d Ccal Wq`), and
  `satiated_cocoercive` needed `nR d Ccal Wq T HT bq RE2 hq hRE bq0` (dropping `RE2_0`).
  Fix: append `Check <name>.` to the `resolve_deps.py`-flattened source and run it through
  native `coqc` (`eval $(opam env --switch=libertad-coq --set-switch)`) to print the exact
  post-flatten signature rather than guessing — much faster than iterating against
  `check.sh`'s terse jsCoq error output, which doesn't give line numbers usefully.
- `unfold nsq, dist2` (or any `unfold a, b` where unfolding `b` reveals a fresh occurrence
  of `a`) runs as ONE PASS PER NAME IN ORDER, not iteratively — `a` doesn't get a second
  pass after `b` exposes a new `a`-shaped term. Symptom: `nra`/`lra` fails with "Cannot
  find witness" because two syntactically-different-but-propositionally-equal terms didn't
  get unified. Fix: order the `unfold` list so names that REVEAL others come first
  (`unfold dist2, nsq`, not `unfold nsq, dist2`, when `dist2 := nsq (vsub _ _)`).
- `field; lra` on a goal like `2/L = 2*r` (`r := 1/L`) can fail with "Cannot find witness"
  when `L` is behind a local `set`-bound abbreviation rather than a bare `Variable` — even
  with the positivity hypothesis in context. `unfold r, Rdiv; ring` sidesteps it entirely:
  division is just multiplication by an opaque `/L` atom for `ring`'s purposes, so no
  nonzero-ness side condition is ever needed for this particular identity.
- Native `coqc` (opam switch `libertad-coq`) is much faster to iterate against than
  `./coq/check.sh` (WASM/jsCoq) for debugging — same `resolve_deps.py`-flattened source
  works for both; use native for the debug loop, confirm with `check.sh` (the canonical
  WASM-parity check) once it compiles clean.

Registered at 3 of the usual 5 points (`_CoqProject`, `coq/README.md`, `coq/TEST_SUMMARY.md`,
`sources/coq-verification-table.md`) — **note**: `analysis/build_coq_web.py`'s `ALL_THEORIES`
and, it turns out, `coq/README.md`'s tree listing had ALREADY fallen behind for the whole
2026-08-27 batch (`SatiatedGradientMonotone.v` through `ConstantStepTrackingLemma.v`, 7 files)
before this pass — `coq/README.md` is now current through this file, but `ALL_THEORIES` still
needs a sweep for those 7 files plus this one if any of them are meant to ship in the browser
Coq bundle (none currently are — they're `Coq.Reals`-only proof-development files, not
featured in `artifacts/web/coq/`). Flagging, not fixing — out of scope for this bounded pass.

`NUCLEO.md`'s Observación 11 bullet and `sources/coq-verification-table.md`'s Observación 11
row both updated to say both branches are ⊢ end to end (Opial/fixed-point-existence remain the
only imported facts, for the KM-iteration convergence itself, not the nonexpansivity step).

## 2026-08-27 (3rd pass): `cocoercive_gradient` CLOSED for the real field — the actual Baillon-Haddad descent lemma, not the `Susc_w` shortcut

Continuation of the same day's `SatiatedCocoercivity.v` entry below: that file built a real,
verified Lipschitz bound (`susc_w_lipschitz_pair_bound`) but, on reaching the final assembly
step, found its own shortcut plan didn't actually give cocoercivity — `Susc_w` bounds
`<w, Cbar(y)-Cbar(x)>`, not `<Δgrad, y-x>` against `‖Δgrad‖²`; they differ by an extra `Wq^⊤`
adjoint step. User said "keep working until you have something meaningful" — this pass built
the ACTUAL route instead: `coq/theories/SatiatedDescentLemma.v`, 0 `Admitted`, `check.sh` code
0, 494 lines, 21 lemmas/theorems.

**The key realization**: `phi(p) := ln(Zpartvec p)` — the field's own log-sum-exp — has
`Susc p0 u t0` (already built, already closing `monotone_gradient`) as EXACTLY its directional
derivative along `alongu p0 u` (`phi_along_deriv`, ordinary chain rule through
`Zpart_along_deriv` + `ln`'s derivative — nothing new mathematically). That single fact turns
`Susc_deriv_nonneg`/`Susc_deriv_le` (already proved months- err, hours-ago) into convexity and
smoothness of `phi` along every line, which is exactly what the descent lemma needs.

**The chain**: (1) `phi_along_deriv` as above. (2) `susc_pointwise_lower`/`susc_pointwise_upper`
extend the ALREADY-PROVEN endpoint facts to hold at every `t∈[0,1]` pointwise (needed as the
derivative-sign hypothesis for step 3), via `derive_increasing_interv_var` applied to the
sub-interval `[0,t]` instead of `[0,1]`. (3) `descent_lower`/`descent_upper` — the descent
lemma itself, `0 <= phi(y)-phi(x)-Susc(x,u,0) <= (L/2)*dotv u u` — integrated WITHOUT
`RiemannInt`: apply `derive_increasing_interv_var` to `phi(alongu p0 u t) - Susc(0)*t ∓ (L/2)*t²`
(the "linear-plus-shifted-quadratic" trick — sidesteps the `vector_TFC`/segment-integral route
this same source doc flagged as necessary in earlier passes). (4) `bregman_sharp` — the
classical "`g` minimized at `x`" trick (`g(z):=phi(z)-⟨grad(a),z⟩`, never built as a Coq object,
only its algebraic identity used) at the auxiliary point `w:=b-(1/L)*Δgrad`, sharpens the plain
`>=0` Bregman bound to `>=‖Δgrad‖²/(2L)`. (5) `satiated_cocoercive` — sum step 4's bound at
`(x,y)` and `(y,x)` (standard symmetrization) to get `cocoercive_gradient`'s EXACT statement
shape: `dotp(Δgrad)(vsub x y) >= (1/L)*dotp(Δgrad)(Δgrad)`, `L:=bq*RE2/T²` (same smoothness
constants as `SatiatedHessianPointwiseBound.v`). New connecting piece: `susc0_eq_gradpair`
(`Susc(p0,u,0) = dotp(grad p0)(u)`, via `dotv_adjoint`), reusing
`SatiatedMonotoneGradientDischarge.v`'s `grad`/`Vec`/`dotp`/`vsub`/`WqT` literally.

**Debugging lessons, new this pass** (in addition to the 8 already logged): (9) a `Lemma`
defined inside a `Section` gets EVERY section variable it transitively depends on prepended
when the section closes — but ONLY the ones it actually uses, not all of them; calling it from
a different file needs the EXACT minimal-dependency list, not a copy-paste of the full section
variable list (caught repeatedly: `Susc_deriv`/`Susc_deriv_nonneg` needed `nR d Ccal Wq T`
(+`HT` for the first, not the second); `dotv_adjoint`/`dotv_comm` needed only `d`).
(10) A `Definition` inside a Section that itself calls ANOTHER Section-local identifier (e.g.
`grad` calling `WqT`) gets that inner call's dependency generalized too — but `WqT` itself,
called BARE from outside, needs its own `Wq` argument applied explicitly (`WqT Wq`, not `WqT`) —
its type shows as `(nat->nat->R)->nat->nat->R` when you get this wrong, a distinctive tell.
(11) `intros i _` silently discards a hypothesis (`i <= k`) that a later `lia`/`apply` call
needs — always `intros i Hi` and use `Hi` explicitly unless truly unused; this bit twice in one
proof (`HVA0`/`HVB0`-style nonnegativity asserts) before being caught.
(12) `lra` cannot multiply a hypothesis by a variable coefficient: if `HA` contains an atom
`/L * X` and a separate fact relates `X` to `Y` linearly, `lra` CANNOT derive a fact about
`/L * Y` from them — it treats `/L * X` and `/L * Y` as two unrelated opaque atoms (it never
multiplies out). Fix: compute the SCALED relation explicitly as its own `assert` (`rewrite <-
(the X-Y fact); field`) before calling `lra` — this was the root cause of two separate
"Cannot find witness" failures in this file's final assembly steps.

**Honest scope, matching the `c>0` branch's own status** (`SatiatedMonotoneGradientDischarge.v`):
proves `cocoercive_gradient`'s exact mathematical content, general dimension and region count,
for this project's own field — but does not literally replace
`BaillonHaddadSatiatedConvergence.v`'s abstract `Hypothesis` (wiring the two `Section`
conventions together is the same small mechanical connection already flagged, not closed, for
the `c>0` branch). `manuscript/paper.md` §6.4's Observación 11 status paragraph updated to match
(both branches now derived, neither branch's dynamics import a classical hypothesis; Opial
remains cited for the Krasnoselskii-Mann iteration's own convergence, a separate piece).

## 2026-08-27 (2nd pass): reused the Proposición 14(iv) spectral theorem to attack Observación 11's remaining gap — one generic piece closed, native, 0 `Admitted`

Follow-up to the "full project research" audit earlier today (see the fork's findings,
summarized in the chat, not persisted as a separate file): the audit's highest-leverage
finding was that `BaillonHaddadSatiatedConvergence.v`'s `cocoercive_gradient`/
`monotone_gradient` hypotheses (Observación 11, both branches) cite the exact same
MVT/segment-integral gap that `JacobianSegmentIntegralBound.v` already closed generically
for `DampedWiringKMConvergence.v` — but nobody had wired the satiated-branch side up, even
though φ's Hessian is a fully concrete, closed-form object
(`sources/umbral-rapido-lento-cierre-regimen-saciado.md` Lema 4:
`∇²φ(p)=W_q^⊤Cov_w(C,C)W_q/T²`).

**What was actually found on closer analysis, not assumed from the audit's estimate**:
wiring this up needs more than a mechanical port. `hessian_smooth`/`hessian_qform_le`
(`OperatorNormAttention.v`) only prove a Rayleigh (quadratic-form) bound `⟨x,Hess x⟩≤L‖x‖²`.
Baillon–Haddad's cocoercivity needs the STRONGER cross-term bound `‖Hess x‖²≤L⟨x,Hess x⟩` —
for a general symmetric matrix this is essentially the spectral theorem (`t²≤Lt` for
`t∈[0,L]`, eigenvalue by eigenvalue) — the same kind of "wall" this project has spent real
effort on before. Full derivation, worked by hand and verified before writing any Coq:
`sources/observacion11-cocoercividad-desde-hessiano-2026-08-27.md`.

**Closed 2026-08-27**: this project already built a full general-dimension real spectral
theorem (`real_spectral_theorem`, `coq/theories_native/RealSpectralInduction.v`) for a
totally different problem (Proposición 14(iv), antisymmetric-matrix eigenvalues, closed
2026-08-24) — never reused anywhere else until now. New file
`coq/theories_native/OperatorMonotoneFromSpectral.v`: `qform_sq_le_qform` — for any
symmetric `A` with a Rayleigh bound `0≤⟨x,Ax⟩≤L‖x‖²`, proves `‖Ax‖²≤L⟨x,Ax⟩`, by
diagonalizing `A=B^⊤·diag(Dg)·B` via `real_spectral_theorem`, reading off `0≤Dg_i≤L` at
each eigenvector `B^⊤·δ_i`, and summing the elementary scalar fact `t²≤Lt`. 0 `Admitted`,
native `coqc` clean (opam switch `libertad-coq`). Registered in `theories_native/README.md`.

**Honest scope, not overclaimed**: this is the general operator-theoretic lemma only.
NOT YET done: (1) specializing `A:=Hess T` (needs proving `Hess` symmetric — short, CCov is
already symmetric by construction — and instantiating `L` from `hessian_smooth`); (2)
porting the resulting pointwise cross-term bound to WASM `Coq.Reals` (same porting
technique `AttentionNonExpansiveGeneralDim.v` already used twice); (3) assembling it with
`vector_TFC` (`Proposicion20PrincipioC.v`) plus the segment-integral/polarization technique
`JacobianSegmentIntegralBound.v` already built, to get the full cocoercivity conclusion for
`cocoercive_gradient`, and the simpler PSD-only version for `monotone_gradient` (which
doesn't need this file's spectral result at all — pure PSD + segment integral suffices,
lower risk, not started either). All three are mechanical/instantiation work, not open
research questions — the exact chain is laid out in the sources doc §2–3. Stopped here
deliberately after several rounds of real mathcomp syntax debugging (ring-vs-GRing
notation mismatches, explicit-vs-implicit argument order for `mulrCA`/`mulrACA`/`mulrA`,
`have [H1 H2] :=` vs `have /andP [H1 H2] :=` for chained `<=` — all resolved, documented in
case the next session hits the same class of issue) rather than risk an unverified rush
through the remaining three steps.

`sources/coq-verification-table.md`'s Observación 11 row updated with this status.

**Continued, same day**: specialized `qform_sq_le_qform` to the concrete attention Hessian.
New file `coq/theories_native/HessianOperatorMonotone.v`: `Hess_sym` (`Hess T` is
symmetric — conjugation preserves symmetry, `CCov` symmetric since its two covariance
families coincide), `Hess_psd` (pointwise PSD, directly from `hess_qform`'s sum-of-squares
form), and `hess_cross_term_le` — the concrete payoff, `nsq(Hess x) <= L*dotp x(Hess x)`
for the REAL attention Hessian, not just an abstract symmetric matrix. 0 `Admitted`, native
`coqc` clean. Registered in `theories_native/README.md`.

**What's left for Observación 11's `cocoercive_gradient` to close for real** (all mechanical
instantiation, not open research — same honest-scope note as before, now one step more
precise): (1) port `Hess`/`CCov`/`hess_cross_term_le`'s pointwise conclusion to WASM
`Coq.Reals` (`AttentionNonExpansiveGeneralDim.v`'s porting technique, reusable); (2)
express the Hessian as a genuine function of the segment point `p` (needs the *softmax*
weights `w(p)` as an explicit formula, not an abstract fixed `w` — this is new WASM
infrastructure, not previously needed since `hessian_smooth` only ever used `w` as a fixed
section parameter); (3) wire `Gamma := Hess(·)` into `Proposicion20PrincipioC.v`'s
`vector_TFC` plus a linearity-through-`RiemannInt` argument (simpler than
`JacobianSegmentIntegralBound.v`'s polarization trick, since only the *quadratic form*, not
the full operator norm, needs to pass through the integral) to get the two-point
cocoercivity conclusion. Stopped here deliberately: step (2) is new setup work whose size
isn't yet known (unlike steps (1)/(3), which are direct applications of existing
techniques) — better to scope it properly next session than rush it.

**Continued, same day (3rd pass)**: attacked step (2) directly, and found a cheaper route
than feared. `FluctuationDissipationGeneralDim.v` (Tier 0 of the free-field attack plan,
closed 2026-08-22) already computes exactly the directional derivative needed — but only
along COORDINATE lines (`p0+t*e_l`). Nothing in its proof chain actually uses `e_l`'s
coordinate structure (it's only ever used as "some fixed vector" via `mv Wq (e_ l)`), so
generalizing to an arbitrary direction `u` is mechanical adaptation, not new math. New file
`coq/theories/FluctuationDissipationGeneralDirection.v`:
`fluctuation_dissipation_general_direction` — Tier 0's own Jacobian identity, for any fixed
direction `u`, not just axes. 0 `Admitted`, `./coq/check.sh` exit 0. Registered in
`_CoqProject` and `coq/TEST_SUMMARY.md`.

**Precise honest scope, stated so the next session doesn't have to re-derive this**: this
file gives the FIRST directional derivative (at t=0) — the same thing Tier 0 already gave,
just for general direction instead of axes. What `cocoercive_gradient`/`monotone_gradient`
actually need is the SECOND derivative along the segment (the Hessian acting in direction
`u`, not just the gradient) — a further differentiation of THIS file's own derivative
formula (differentiate `weight_along_deriv`/`Susc` again), comparable in size to this file
itself, NOT attempted this session. A cheaper assembly route was identified but not
executed: instead of building the full matrix-valued Jacobian for `vector_TFC`, define the
SCALAR `g(t) := <grad phi (alongu p0 u t), u>` and use Coq.Reals' own 1D derivative-implies-
monotone lemma (`derive_increasing_interv` or equivalent, `Ranalysis`) from `g'(t) >= 0` —
avoids constructing a full matrix Jacobian object, but still needs `g'(t)` in closed form,
i.e. the same second-derivative computation either way.

**Continued, same day (4th pass) — `monotone_gradient` (Observación 11's `c>0` branch)
CLOSED for the real field, not imported.** Turned out the "cheaper assembly route"
sketched above needed no second derivative at all, once the actual target was worked
through by hand: `grad phi(p) = Wq^T*Cbar(p)/T` (`Cbar := behaviorvec` with `Vcal :=
Ccal`), and `monotone_gradient` wants `<grad phi(y)-grad phi(x), y-x> >= 0`. Setting
`u := y-x`, `w := mv Wq u`, this is `<Cbar(y)-Cbar(x), w>/T >= 0`. The key find: `Susc`
— a quantity `FluctuationDissipationGeneralDirection.v` *already* defines and already has
a closed form for (`Susc_eq_weighted_avg`) — turns out to equal, once the test vector is
identified with `w = mv Wq u` (the SAME direction the line runs along, not an independent
vector), exactly `<w, Cbar(alongu p0 u t)>/T` — i.e. `Susc` IS the scalar function whose
`t=0` vs `t=1` comparison is the whole target. So the only new work was showing `Susc`
itself is non-decreasing: `Susc_deriv` (differentiates `Susc`'s own closed form via
`weight_along_deriv`, already stated at general `t0` — a product-rule application, one
derivative level, not two) and `Susc_deriv_nonneg` (the derivative collapses by pure
algebra — expand a square, same "weighted variance >= 0" idiom as `SatiatedConvexity.v`'s
`wcov_psd`/`PopoviciuVarianceBound.v`, no Cauchy-Schwarz) give `Susc' >= 0` everywhere,
then `Coq.Reals.MVT`'s own `derive_increasing_interv_var` (standard library, not
re-derived) gives `Susc(0) <= Susc(1)` directly — no `vector_TFC`, no
`JacobianSegmentIntegralBound.v`, no matrix-Jacobian object at all.

New file `coq/theories/SatiatedGradientMonotone.v`: `satiated_gradient_monotone`, general
dimension and region count, 0 `Admitted`, `./coq/check.sh` exit 0. Registered in
`_CoqProject`/`TEST_SUMMARY.md`.

**Debugging note for next time** (many rounds of real Coq.Reals mechanics, all resolved,
worth remembering): `unfold f, g, h.` unfolds all three SIMULTANEOUSLY in one pass — if
unfolding `g` reveals a fresh occurrence of `f` that wasn't there before, that occurrence
is NOT caught by the same `unfold` call (need a second, separate `unfold f.` afterward).
Also hit: `ring` treats `sum_f_R0 (g p0) nR` and `sum_f_R0 (fun j => g p0 j) nR` as
different opaque atoms (eta-difference), even though extensionally equal — keep both
sides of a `ring`-closed equality eta-consistent. And a left-associated product `(a*b)*b`
does not `apply Rmult_le_pos` into `(0<=a*b, 0<=b)` the way you want — `rewrite
Rmult_assoc` first to regroup as `a*(b*b)`.

**Honest scope, precise**: this does NOT literally instantiate
`BaillonHaddadSatiatedConvergence.v`'s `Hypothesis monotone_gradient` (translating between
that file's `Vec`/`dotp` convention and this one's `nat -> R`/`dotv` — same underlying
objects, different Section wiring — is a small remaining connection, not attempted).
`cocoercive_gradient` (the `c<0` branch, the one that actually matters most for
Observación 11's headline convergence claim) is NOT closed by this — it needs the
stronger cross-term bound from `HessianOperatorMonotone.v`, ported to WASM, which is a
materially harder undertaking (the cross-term, unlike the PSD-only fact used here, isn't
available as a byproduct of something already built).

**Continued, same day (5th pass) — the wiring step, followed through.** Built `grad`
explicitly as a genuine `Vec -> Vec` function (`grad p := mv Wq^T (Cbar p) / T`, `WqT k l
:= Wq l k` — the literal gradient formula, transpose and all) and proved
`monotone_gradient_discharged : forall x y, dotp d (vsub (grad x) (grad y)) (vsub x y) >=
0` — the EXACT statement shape `BaillonHaddadSatiatedConvergence.v`'s `monotone_gradient`
hypothesis needs, for genuinely arbitrary `x, y` (not just the `alongu`-parametrized
family `SatiatedGradientMonotone.v` states its own theorem for). New piece:
`dotv_adjoint` (`<Mu,v> = <u,M^Tv>`, double-sum swap) bridges `SatiatedGradientMonotone.v`'s
form (built without a transpose, since it works with `Cbar`'s own directional derivative)
to `grad`'s literal transposed formula. New file
`coq/theories/SatiatedMonotoneGradientDischarge.v`, 0 `Admitted`, `./coq/check.sh` exit 0.

**Found, and worth recording rather than glossing over**: literally substituting this
into `BaillonHaddadSatiatedConvergence.v`'s own `Hypothesis` — so that file's
`monotone_gradient_gives_expansive` becomes hypothesis-free for the real field — turns out
to be blocked by exactly the kind of naming collision this project has hit before
(`check.sh` inlines dependencies as flat, unnamespaced source): both files independently
define `Vec`/`dotp`/`vsub`/`sum_f_R0_ext` at top level, so `Require Import`-ing both into
one combining file collides. That's why `monotone_gradient_discharged` re-derives those
locally (matching the shape, not literally reusing the names) instead of importing
`BaillonHaddadSatiatedConvergence.v` outright. Resolving this for real needs either
reorganizing that file to take `grad` as a genuine parameter (a real edit to an existing,
already-verified file) or carefully managing the collision in a combining file — neither
attempted. Until then, `monotone_gradient_discharged` stands as an independently verified
fact of the identical mathematical content, not a literal substitution — cite it as such.

**Continued, same day (6th pass) — the collision resolved, chain closed end to end.**
Rather than edit `BaillonHaddadSatiatedConvergence.v` (real risk to an already-verified
file) or fight the `Vec`/`dotp`/`vsub`/`sum_f_R0_ext` collision inside a combining
`Require Import` of both files, re-derived that file's own SHORT final assembly step
locally: `vadd`/`vscal`/`nsq`/`dist2`/`F`/`F_diff_nsq`/`dist2_gradient_step_expand_add`/
`dotp_sym`/`nsq_nonneg` — 9 small lemmas, identical proofs, ~50 lines — then applied it
DIRECTLY to this project's own `grad`/`monotone_gradient_discharged`. New file
`coq/theories/SatiatedBranchExpansive.v`: `satiated_step_expansive` — the satiated-branch
step `F(eta,x) := x + eta*grad(x)` is expansive between any two points, for any `eta>=0`,
for the REAL field, general dimension and region count. 0 `Admitted`, `./coq/check.sh`
exit 0. Registered in `_CoqProject`/`TEST_SUMMARY.md`.

**This is a genuine, root-to-leaf closure**: from the softmax weight definitions through
to the expansivity conclusion, there is no imported/classical hypothesis anywhere in this
specific chain (Brouwer/Opial stay imported, but for the separate Krasnoselskii-Mann
convergence claim, not this expansivity fact). `paper.md`'s §6.4 text updated to say so —
the old wording ("con las hipótesis clásicas de cada una importadas... mismo estatus que
Brouwer/Opial") was true for both branches of Observación 11 until today; now only the
`c<0` branch (`cocoercive_gradient`, the more important one — global convergence, not just
expansivity) still imports. WASM theory count also refreshed (73→77 theories,
17231→18279 lines; native 29→31, the two files from this session's earlier passes).

**Debugging notes, same class of issue seen before, worth remembering**: `nra` sometimes
fails ("Cannot find witness") on goals built from this project's own transparent
`Definition`s (like `dotp`) even when the underlying inequality is a trivial "product of
two nonnegatives" fact — `nra` appears to try unfolding the definition rather than
treating it as an opaque atom, and chokes on the resulting `sum_f_R0` recursion over a
symbolic bound. Fix: don't rely on `nra` for such goals — build the product-nonnegativity
fact explicitly via `Rmult_le_pos`/`Rle_ge`/`Rge_le`, then close the final linear
combination with `lra` (which treats the `dotp` terms as opaque atoms correctly).

**Overall status of Observación 11 after this session's 6 passes**: `c>0` branch (total
expansivity) — fully closed, no imports, for the real field. `c<0` branch (global
convergence via cocoercivity) — still open; needs `HessianOperatorMonotone.v`'s cross-term
bound ported to WASM plus a genuine second-derivative computation along the segment,
materially harder than anything closed today (see the 3rd-pass entry above for the exact
scoping). That remains the next concrete piece if this thread continues.

**Continued, same day (7th pass) — closed "Pista B step 1" (the WASM Rayleigh port),**
**which turned out cheaper than the 3rd-pass entry above feared.** Realized `Susc_deriv`'s
own RHS (already built, already used for `c>0`) IS the Hessian's quadratic form in
direction `u`, up to a `1/T` factor — `Susc_deriv_nonneg` already proved the LOWER half
(`>=0`, PSD) via the identity `sum w_j(c_j-s)c_j = sum w_j(c_j-s)^2`. This pass proves the
UPPER half via the OTHER standard identity for the same quantity (`= sum w_j*c_j^2 - s^2
<= sum w_j*c_j^2`) plus a per-region Cauchy-Schwarz bound (`dotv_cauchy_schwarz`, new,
division-free construction — `sfr0_nonneg`/`sfr0_nonneg_zero`/`quad_in_t_nonneg_gen`/
`dotv_cauchy_schwarz`, same technique as `BendixsonGeneralDim.v`'s own `cauchy_schwarz`,
re-derived locally to avoid that file's incompatible matrix convention). New file
`coq/theories/SatiatedHessianPointwiseBound.v`: `Susc_deriv_le`, 0 `Admitted`,
`./coq/check.sh` exit 0. Registered in `_CoqProject`/`TEST_SUMMARY.md`.

**Debugging notes, same recurring classes, worth remembering once more**: (1) `induction`
on a Section variable FAILS silently into an unprovable goal ("incomplete proof", no clear
error) when OTHER hypotheses in context also mention that variable (here: `hq`/`hRE`/
`bq0`/`RE2_0` all mention `d`) — fix: prove the general fact for a FRESH, explicitly-bound
parameter first (`quad_in_t_nonneg_gen (... ) (k : nat)`), then specialize at the point of
use (`apply quad_in_t_nonneg_gen` after `unfold dotv`) rather than inducting on the
Section's own bound directly. (2) `set` reliably fails to fold a locally-defined function
applied at a BOUND variable inside a `sum_f_R0` (e.g. `set (c := fun j => ... )` does NOT
turn `... j ...` inside a sum into `c j`) — this is the SAME class of failure hit in the
3rd-pass `Susc_deriv_nonneg` entry; the fix there (drop `set`, write every term out in
full) is the one to reach for immediately next time, not re-discover.

**Precise remaining scope for `cocoercive_gradient`, now narrower**: both halves of the
pointwise Rayleigh bound are closed in WASM. What's left is genuinely the ASSEMBLY across
two points (segment integral, `vector_TFC`-style — this specific pointwise `u`-direction
bound isn't quite enough on its own; cocoercivity needs the CROSS-TERM form, "Pista B step
3" `HessianOperatorMonotone.v`'s `hess_cross_term_le`, ported and integrated) — smaller
than the full undertaking looked three passes ago, but still not a quick add-on.

**Continued, same day (8th pass) — worked out a genuine shortcut avoiding `vector_TFC`**
**entirely, verified by hand, NOT yet implemented (deliberately).** Full derivation:
`sources/observacion11-cocoercividad-desde-hessiano-2026-08-27.md` §5. Short version:
generalize `Susc` to an arbitrary, direction-decoupled test vector `w` (current `Susc`
always uses `w := Wq*u`, tied to the segment direction) — the derivative formula still
follows from `weight_along_deriv` unchanged (it doesn't care what multiplies the weights
afterward), and collapses to a weighted COVARIANCE `Cov_w(Ctilde, <w,C>)/T`, bounded via
Cauchy-Schwarz by `Susc_deriv_le`'s already-proven factor times a new, SIMPLER one (no
`Wq` involved — direct Cauchy-Schwarz on `C_j` itself). Setting `w := Δgrad` at the end and
integrating in `t` gives an `L`-Lipschitz bound on `‖Δgrad‖`, which combined with
`monotone_gradient_discharged` gives cocoercivity via the standard argument the source doc
already states in prose. This avoids building a matrix Jacobian object or `vector_TFC`
altogether — genuinely cheaper than the route this file's earlier passes were aiming at.

**Implemented same day, later pass — `coq/theories/SatiatedCocoercivity.v`, 0 `Admitted`,
`check.sh` code 0. Does NOT close `cocoercive_gradient`; the shortcut sketched above turned
out to have a real gap.** Built and verified all the pieces this entry called for:
`weighted_cauchy_schwarz_gen` (Step A, a genuine new division-free weighted Cauchy-Schwarz),
`Susc_w`/`Susc_w_deriv` (Step B, the generic-`w` derivative, ported from `Susc_deriv`),
`Susc_w_deriv_signed_bound` (Step C, the signed bound via Cauchy-Schwarz + `Susc_deriv_le` +
a new `Var_w(<w,C>) <= RE2*<w,w>` bound — needed `sqrt`, not the division-free route hoped
for, since a signed bound from a squared one needs a square root somewhere), and
`susc_w_lipschitz` (Step D, the signed 1D integration — resolved by applying
`derive_increasing_interv_var` TWICE, to `Susc_w ∓ M*t`, each one-signed by construction,
rather than needing a genuinely new signed MVT variant as originally feared).

**Where the plan broke, found only once Step D compiled and Step E was attempted**: setting
`w := Δgrad` and combining with `monotone_gradient_discharged` does NOT give cocoercivity.
`susc_w_lipschitz` bounds `<w, Cbar(y)-Cbar(x)>`; cocoercivity needs `<Δgrad, y-x>` bounded
below by `dotv Δgrad Δgrad / L` — these are different quantities related by an extra `Wq^T`
adjoint step that changes which vector gets squared, not interchangeable by substitution.
The actual Baillon–Haddad route needs the DESCENT LEMMA instead (integrate `Susc_deriv_le`'s
Hessian bound along the segment to bound `phi(y)-phi(x)-<grad phi(x),y-x>` itself, then the
"g minimized at x" trick) — a different, harder 1D integral argument than the `Susc_w`
shortcut, not attempted here. What shipped instead: `susc_w_lipschitz_pair_bound`, an honest,
general, reusable Lipschitz bound on `<w, Cbar(y)-Cbar(x)>` for ANY `w` — real new content,
just not the closure this entry was chasing. `cocoercive_gradient` remains an imported
classical hypothesis in `BaillonHaddadSatiatedConvergence.v`. Next attempt, if any: the
descent-lemma route above, reusing `Susc_deriv_le` (already proved) rather than `Susc_w`.

## 2026-08-27: closed the paper.md staleness flagged at the end of the 2026-08-24 entry below

The 2026-08-24 "CLOSED (the generic step)" entry below flagged that the 2026-08-25 must-do
edit's new §6.4 K.3 clause said the literal threshold "sigue **∅**" — true when written,
stale by the time `AttentionNonExpansivePaperThreshold.v` closed it later the same day.
Fixed at the root: `manuscript/paper.md`'s §6.4 **◐** paragraph (K.3 entry) now says the
literal threshold (concrete $W_q,W_k,W_v,R_E$ instantiation) is **⊢** as of 2026-08-25,
leaving only "differentiating *softmax* itself" as **∅** — matching
`sources/coq-verification-table.md`, which already had this right. Also fixed the WASM
theory count at `paper.md:1109` (72/17054 → 73/17231 — `_CoqProject` had grown by one file,
`AttentionNonExpansivePaperThreshold.v`, since the count was last taken). Verified before
editing, not just trusted from `TODOS.md`: re-ran `./coq/check.sh` on all four
2026-08-24/25 files (`AttentionNonExpansiveGeneralDim.v`, `DampedWiringKMConvergence.v`,
`JacobianSegmentIntegralBound.v`, `AttentionNonExpansivePaperThreshold.v`) — all exit 0,
0 `Admitted`, and recomputed the file/line count directly from `_CoqProject` rather than
trusting either the paper's stale figure or the TODOS narrative.

## 2026-08-25: the deep review's must-do paper edits executed — 4 of 6 were no-ops or wrong to apply

**Full account: `sources/action-plan-deep-review-2026-08-24.md`.** This refers to the
6-item "must-do" edit list (what the review itself labeled its top-priority tier) from
`reviews/deep-review-integrated-findings-2026-08-24.md`. User said "complete [the must-do
list], defer the unified two-relaxation-axes section until fully backed... do not
overclaim or introduce something unproved." Before touching `paper.md`, verified each of
the 6 must-do items against the actual current file content (a dedicated fork did the
first pass, then hand-verified the highest-stakes claims directly) rather than trusting
the review's own description. Finding: **the review was working from a stale view of the
paper** — 4 of 6 items were either already satisfied (Observación 9 already states the
general-$R$ criterion with correct honest scope; Apéndice K.3 already has the full
Krasnoselskii-Mann/Brouwer/Opial treatment in prose; Apéndice E.3/§6.4 already cross-warn
about the two badge systems) or targeted a stale citation (Prop 13(iv), from before a
renumbering — that content is now Proposición 14(iv) and is fully **closed** as of
2026-08-24; marking it ◐ would have been a false claim in the wrong direction, exactly
what "don't overclaim" also forbids). Only 2 real fixes survived: the stale WASM theory
count in §6.4 (69/16229 → 72/17054, `paper.md:1109`) and a missing Apéndice K.3 entry in
§6.4's **◐** paragraph (`paper.md:1132-1137`, describing the abstract-vs-literal-threshold
Coq status accurately). Both applied. The unified "Two Relaxation Axes" §4.5.x section
stays deferred per explicit instruction, pending real Coq backing for the linear-attention
axis (the review's other, unbuilt relaxation axis).

## 2026-08-22: attacking the free-field (H1) problem — persisted research plan, in progress

**Full plan: `sources/campo-libre-ataque-plan-2026-08-22.md`.** User asked to "attack the
main problem" (the free-field (H1) open question that motivated the whole framework —
`manuscript/paper.md:63-88`) and have the plan persist across sessions. Tiered,
honestly-scoped approach: **Tier 0 CLOSED 2026-08-22** —
`coq/theories/FluctuationDissipationGeneralDim.v` (0 `Admitted`, 17 `Qed`) generalizes
the scalar-only fluctuation-dissipation identity (`FluctuationDissipation.v`, `d=1`) to
general dimension, entry by entry, for genuinely free `V`, using the `along`
coordinate-line-restriction idea from `Proposicion20PrincipioB.v` (re-derived, not
imported, to avoid fragile cross-file Section-generalization assumptions); also found
that `functional_extensionality` isn't available in this WASM build and fixed it with a
small reusable local lemma (`derivable_pt_lim_pointwise_eq`). **Tier 1** (next step, not
started) shows local monotonicity of `b` survives a bounded perturbation `Δ` away
from the tied line `V=cWq^T C` (`c<0`), reusing `PsdRepeller.v`'s Cauchy-Schwarz+AM-GM
`open_ball_repeller` technique sign-flipped for the attracting case — would close (H1)'s
local half on an open *neighborhood* of the tied line, not just the line itself (mirror
of Observación 8's repelling open ball). **Tier 2** (deferred, needs literature
verification first) would need monotone-operator fixed-point theory (Minty-Browder or
similar), a different classical import from Baillon-Haddad/Opial. Explicit non-goal:
this does NOT solve (H1) for arbitrary free `V` — a concrete counterexample already
shows that's false in general (`C=(-1,0,1), V=(-1,10,-1)`, alternating stability,
`sources/umbral-rapido-lento-cierre-regimen-saciado.md:330-331`); this only extends the
closed region from a line to a neighborhood.

**Update 2026-08-22, "full resolution" pass**: user asked to push further ("go full
resolution, trying all the options"). Full resolution of the unrestricted free-field
problem stays open research (see the plan's own "Ceiling" section — needs the deferred
spectral wall plus a hard uniform-simplex classification plus a full bifurcation map,
none of which is a finite task). What WAS fully resolved: the natural restricted
sub-question, within the linear-tied family `V_i=AC_i` (Observación 10's own object) —
`coq/theories/MonotoneForcesGradientTied.v` (0 `Admitted`, 11 `Qed`) proves "monotone"
and "gradient" coincide exactly there (monotonicity required everywhere realizable
forces `A=cWq^T`, `c<=0`, the same tied line), via two new pieces of Cauchy-Schwarz-style
algebra, no eigenvalues, no spectral wall touched. Registrations, `sources/
coq-verification-table.md`'s Observación 10 row, and the plan file all updated.

**Update 2026-08-22, Tier 1 (the actual needle-mover)**: user correctly pushed back that
the uniqueness result above didn't extend proof coverage. `coq/theories/
NearTiedLineLocalStability.v` (0 `Admitted`, 2 `Qed`, both proved on first try) does:
generalizes Observación 9's local-stability threshold (currently `d=1` only) to general
dimension near the tied line, via an explicit Lyapunov/norm threshold (same style
Observación 6/9 already use) instead of eigenvalues — does not touch the deferred
spectral wall. Full details and the exact statement in `sources/
campo-libre-ataque-plan-2026-08-22.md`'s progress log. Also fixed in passing: a
corrupted `/tmp/jscoq` build cache (from running Coq checks concurrently with a
background test suite) that caused 4 unrelated tests to fail transiently — confirmed no
real regression, root-caused and documented in the plan file.

**Update 2026-08-22, Tier 1's abstract-to-concrete gap closed**: `NearTiedLineLocalStability.v`
only took its `M1`/`M2`/`Hcoercive`/`Hpert`/`HL` as abstract hypotheses — never assembled
from the real multi-region `Σ_C/E(Δ)` average, by its own header's admission.
`coq/theories/TiedLineMultiRegionInstance.v` (0 `Admitted`, 7 `Qed`) closes that: derives
the perturbation bound from real per-region Cauchy-Schwarz+AM-GM data, fixing (correctly
this time, with an explicit `INR(Rm+1)` normalization) the exact region-count bug
`PsdRepeller.v`'s own header had flagged as unresolved on 2026-08-21. Full suite re-run
clean (366 passed) after registering. **Literature scoping for Tier 2 also done**: the
right classical tool is very likely the mean-value inequality (already used successfully
in this codebase, `RelaxationGlobalContraction.v`'s `MVT_cor2`) turning a uniform
Jacobian bound into a global Lipschitz bound, then Banach's fixed-point theorem — simpler
than importing Minty-Browder, which targets a heavier general-Banach-space existence
question this finite-dimensional setting doesn't need. **Correction, same session**: on
closer reading, `NearTiedLineLocalStability.v`'s own header already scopes
`Hcoercive`/`Hpert`/`HL` to a *given point*, not uniformly over a `p`-neighborhood — so
MVT+Banach solves a harder problem than what Tier 1 actually proved. The right-sized
Tier 2 is the indirect/Lyapunov method instead: a linearization that strictly contracts
at a fixed point implies the fixed point is locally asymptotically stable for the actual
NONLINEAR discrete map, with an explicit basin. **Update 2026-08-22, closed**:
`coq/theories/LinearizationImpliesLocalStability.v` (0 `Admitted`, 4 `Qed`, compiled
clean first attempt) proves it — given Tier 1's linear contraction plus an explicit
imported `o(|x|)` remainder bound on the nonlinear field's deviation from its
linearization, the ACTUAL nonlinear discrete step strictly contracts on an explicit ball
around the fixed point. This closes the free-field attack plan's full scoped chain: Tier
0 → Tier 1 → the multi-region instance → Tier 2 (corrected). Full suite re-verified. See
the plan file's progress log for the exact statement and proof mechanics.

## 2026-08-21: paper-wide renumbering, deep-audit-review fixes, Brouwer+Opial combinator — open items

**Full account: `reviews/deep-audit-2026-08-21.md`** (all HIGH/MEDIUM/most-LOW findings
addressed same day) **and the "Vectorization Audit" artifact** (2026-08-20, its #1
recommendation — the generic convergence primitive — is what got built). Three concrete
follow-ups this pass identified but did not close:

1. **CLOSED 2026-08-24 (abstract-threshold form).** Bridged `attention_nonexpansive`
   (mathcomp native, `coq/theories_native/OperatorNormAttention.v`) into the WASM
   `Coq.Reals` convention: new file `coq/theories/AttentionNonExpansiveGeneralDim.v`
   re-derives the whole chain (`weighted_cauchy_schwarz_uncentered`, `covmat`/`varv`/
   `varc`/`cov_mul`/`opnorm2_le_cov`, matrix composition/scaling algebra, and
   `attention_nonexpansive` itself) against `BendixsonGeneralDim.v`'s `dotp`/`nsq`/`mv`,
   general in dimension `d` and region count `m`. Same porting technique
   `LyapunovRayleighSandwich.v` already used once for the Teorema 1 certificate —
   precedent held. New file `coq/theories/DampedWiringKMConvergence.v` then ASSEMBLES it
   with `KrasnoselskiiMannConvergence.v`'s combinator into one theorem
   (`damped_wiring_km_convergence`) — closing (H1) for the damped-wiring regime, general
   dimension, given the paper's K.3 threshold on `T`. Both files: 0 `Admitted`, `coqc`
   native code 0, `./coq/check.sh` code 0 (the actual jsCoq/WASM bundle). One real wrinkle:
   `check.sh` inlines dependencies as flat source (no module namespacing), so a direct
   `Require Import Libertad.KrasnoselskiiMannConvergence` collided with
   `BendixsonGeneralDim.v`'s own `dotp`/`nsq` (`dotp already exists`) — resolved by
   re-deriving KM's small iteration/convergence machinery locally against the shared
   `dotp d`/`nsq d`, matching `BaillonHaddadSatiatedConvergence.v`'s own documented choice
   to do the same for the same reason. Full writeup:
   `sources/wasm-mathcomp-puente-attention-nonexpansive-km-2026-08-24.md`.
   **CLOSED 2026-08-25 — the general-dimension damped-wiring Coq formalization (the
   review's item D3) is now fully done.** New file
   `coq/theories/AttentionNonExpansivePaperThreshold.v`
   ports the LITERAL threshold too: `var_le_second_moment` (weighted centered-variance <=
   second-moment bound, polarization proof, new to the WASM side), `Vv`/`Cc`/`Vbar`/`Cbar`/
   `varv_bound`/`varc_bound`/`attention_nonexpansive_paper` — exactly the paper's own
   $T\ge\|W_q\|\|W_k\|\|W_v\|R_E^2$ statement, general dimension, both toolchains, 0
   `Admitted`. **This closes the last piece of that Coq-formalization work** — only the
   pre-existing, separately-flagged gaps remain (differentiating softmax itself;
   Brouwer/Opial themselves).
   **Paper staleness flagged, not fixed**: the 2026-08-25 must-do edit to `paper.md`'s §6.4
   (see the entry above this one) added a K.3 clause saying the literal threshold "sigue
   **∅**" — that was accurate when written, is no longer accurate now, and was NOT
   re-edited this session per the standing "paper last" instruction. Whoever next touches
   `paper.md` should update that one clause (`§6.4`, the K.3 entry) from ∅ to ⊢ for the
   literal-threshold half.
2. **CLOSED 2026-08-21.** Shown: the satiated-branch map `S(x):=x-(2/L)∇φ(x)` satisfies
   `nonexpansive` via Baillon–Haddad — `coq/theories/BaillonHaddadSatiatedConvergence.v`
   (new file, 0 `Admitted`). Turned out to need one more imported hypothesis than
   "assembly, not new math" suggested: Baillon–Haddad's own cocoercivity content (needs
   integrating the Hessian bound along a segment — real analysis this WASM `Coq.Reals`
   build doesn't have) and the existence of φ's unique minimizer are both imported as
   explicit hypotheses, matching the Brouwer/Opial convention already in
   `KrasnoselskiiMannConvergence.v`. What's genuinely new: the algebraic reduction
   itself, `cocoercive_gradient_gives_nonexpansive` (cocoercivity ⟹ nonexpansive, general
   dimension, division-free induction) — this exact step never existed in this project's
   Coq before today, and both the source doc and the paper's own Observación 11 proof
   sketch explicitly flag it as unmechanized prose. `satiated_branch_converges` wires it
   together with Opial for the full global-convergence conclusion. Registered in
   `_CoqProject`/`coq/README.md`/`coq/TEST_SUMMARY.md`;
   `sources/coq-verification-table.md`'s Observación 11 row and `paper.md`'s §6.4/§7.1
   status lines updated. **Update 2026-08-22**: the `c>0` branch (expansividad total,
   §6 of the source doc) is now mechanized too, same file, section `ExpansiveBranch` —
   `monotone_gradient_gives_expansive`/`strict_monotone_gradient_gives_strictly_expansive`,
   needing only elementary gradient monotonicity (weaker than cocoercivity, no `L`)
   imported as a hypothesis. Both branches of Observación 11 are now closed in Coq.
   Registrations and status lines updated again for this extension.
4. **CLOSED 2026-08-24 (the generic step) — was the highest-leverage open item, found via
   a missing-connections pass.** Three separate hypotheses, in three separate files, cited
   the SAME underlying gap almost verbatim: `DampedWiringKMConvergence.v`'s
   `jacobian_bound_implies_nonexpansive` (item 1 above), `BaillonHaddadSatiatedConvergence.v`'s
   `cocoercive_gradient` and `monotone_gradient` (item 2 above, both branches) — all three
   are the same mean-value-theorem/segment-integral argument ("Jacobian/Hessian bound at
   every point of a segment implies a global Lipschitz/nonexpansive/cocoercive conclusion
   between the segment's endpoints"). New file `coq/theories/JacobianSegmentIntegralBound.v`
   closes this generically, reusing `Proposicion20PrincipioC.v`'s `vector_TFC`
   (`u(v2)-u(v1) = Gammabar·(v2-v1)`, `Gammabar := ∫₀¹ Gamma(seg(t))dt`, built on
   `Coq.Reals.RiemannInt`, confirmed loading clean under `check.sh`). Core new result:
   `gammabar_opnorm2_le` — pointwise `opnorm2_le<=1` on the Jacobian along a segment implies
   `opnorm2_le<=1` for the segment-AVERAGED Jacobian too, proved via polarization
   (`∫nsq(F(t)-w)dt = ∫nsq(F(t))dt - nsq(w) >= 0`, no square roots, same style as this
   project's other Cauchy-Schwarz arguments), needing a from-scratch generic "pull a finite
   sum through RiemannInt" combinator (`sum_integrable_gen`/`sum_integral_eq_gen`,
   generalizing `PrincipioC.v`'s own file-specific version). Composed with `vector_TFC`:
   `nonexpansive_from_jacobian_bound` — given a map's Jacobian satisfies `opnorm2_le<=1` at
   every point of a segment and the map is C¹ via that Jacobian, the map itself is
   nonexpansive between the segment's endpoints — PROVED, not cited. 0 `Admitted`, `coqc`
   native code 0, `./coq/check.sh` code 0. Full writeup:
   `sources/mvt-segmento-hueco-convergente-2026-08-24.md`.
   **Still open, honestly**: this closes the segment-integral STEP itself, not the three
   hypotheses automatically — wiring it into any of the three needs a CONCRETE Jacobian
   formula + a proof the concrete map (softmax attention, or the satiated-branch gradient
   step) is C¹ via that Jacobian, i.e. actually differentiating softmax/the gradient step,
   which stays a separate, already-flagged gap elsewhere in this project ("differentiating
   softmax isn't mechanized"). None of the three files were edited to use this new lemma
   in this pass. Genuine remaining walls, NOT part of this same opportunity: Brouwer
   (general topology, no precedent here) and Opial (functional-analysis weak convergence,
   no precedent here) stay cited as-is.
5. **Proposición 14(iv)** (todo `m`, autovalores de una matriz antisimétrica en la métrica
   de `S_J`) and **Teorema 1(i)'s `P≻0` existence** are the two genuine
   general-spectral-theory-wall items this project has structurally deferred — per the
   Vectorization Audit's own recommendation, not worth a dedicated push without first
   scoping whether mathcomp's spectral theory is worth importing project-wide.
   **Update 2026-08-22**: actually investigated feasibility for `P≻0` rather than just
   re-stating the gap — both classical proof routes are genuinely blocked by this WASM
   build's own infrastructure, not just unattempted: the closed-form
   `P=∫₀^∞e^{Jᵀt}Qe^{Jt}dt` needs Coquelicot (no improper integrals in `Coq.Reals`-only,
   confirmed against `Continuation.v`/`PopoviciuVarianceBound.v`'s own notes), and the
   algebraic Sylvester-operator route needs complex eigenvalues of `J`, entirely absent
   from this build (same limit `PsdRepeller.v`'s header documents) — "`J` positive-stable"
   can't even be *stated* here in its usual spectral form. Given that, closed via the
   "explicit imported-hypothesis citation" option named above:
   `coq/theories/Teorema1LocalStabilityAssembled.v`'s header and
   `sources/coq-verification-table.md`'s Teorema 1 row now cite Horn & Johnson (1991),
   *Topics in Matrix Analysis*, §2.2, doi:10.1017/CBO9780511840371, for the classical
   Lyapunov-equation-solvability fact `lyap_certificate` already stood in for anonymously.
   No new proof content — this is a citation fix, not a mechanization — but it closes the
   specific gap this item names precisely as it was scoped.
   **Update 2026-08-22, later**: user said "install whatever you need" — actually
   installed the missing infrastructure rather than stopping at the citation fix.
   `rocq-mathcomp-real-closed` (opam, switch `libertad-coq`) provides `complex.v`'s `R[i]`
   construction over any `rcfType`; since `Coq.Reals.R` is already an `rcfType`
   (`Rstruct.v`), `R[i]` is now a genuine `numClosedFieldType` in this project's native
   toolchain — the complex-number support `mathcomp/algebra/spectral.v`'s eigenvalue
   theory needs, confirmed absent from both the WASM bundle (no complex numbers at all)
   and the previously-installed native packages (no `complex.v` was present before this).
   Used it to close `coq/theories_native/AntisymmetricPurelyImaginary.v`
   (`antisym_eigenvalue_purely_imaginary`, 0 `Admitted`, 3 `Qed`, native mathcomp only —
   does not compile under `check.sh`/WASM): eigenvalues of a real antisymmetric matrix are
   purely imaginary, the foundational fact `Proposición 14(iv)`'s own `±iμ_k` claim
   assumes and that had never been mechanized anywhere in this project. Elementary proof
   (no spectral decomposition) — one eigenvector, a positive dot-product argument, and a
   double-sum index swap using only antisymmetry — took substantial iteration against the
   actual `coqc` (many rounds of real compiler errors, not guessed API names; see the
   file's own history for the specific mathcomp naming/notation-scope traps hit along the
   way, e.g. `^*` resolving to the generic `Num.conj` structure projection under
   `ring_scope` rather than `complex.v`'s own `conjc`, which broke naive `rewrite lemma`
   chains until routed through `conj_Creal`/`complex_realP` instead). `Proposición 14(iv)`
   itself is still NOT fully closed — the determinant identity needs $S_J^{-1/2}$ (a
   symmetric-positive-definite matrix square root, real spectral-decomposition
   infrastructure not yet built) on top of this new building block — but the piece that
   was purely "does this project even have complex numbers" is now resolved, for real,
   not by further deferral.
   **Update 2026-08-22, still later**: closed the direct prerequisite of $S_J^{-1/2}$
   too, same session — `coq/theories_native/SymmetricRealEigenvalues.v`
   (`sym_eigenvalue_real`, 0 `Admitted`, 3 `Qed`) proves eigenvalues of a real symmetric
   matrix are real, reusing `AntisymmetricPurelyImaginary.v`'s exact proof shape with the
   sign flipped (symmetric `Ac i j = Ac j i` instead of antisymmetric `= -Ac j i` turns
   the double-sum-swap sign from `-` to `+`) — compiled clean on the **first** attempt,
   no debugging cycle needed, since the technique was already worked out. Still missing
   for $S_J^{-1/2}$ itself: real orthonormal eigenvectors (a genuine real spectral
   decomposition, not just eigenvalue reality), not yet attempted. All of this now also
   written up properly as a `sources/` file per the integration process:
   `sources/muro-espectral-numeros-complejos-nativo-2026-08-22.md`.
   **Update 2026-08-22, "go for it"**: pushed one step further — instead of hand-rolling
   a real spectral decomposition from scratch, built directly on mathcomp's OWN spectral
   theorem (`mathcomp/algebra/spectral.v`'s `orthomx_spectralP`/`spectralmx`/
   `spectral_diag`, already proven in the library). `coq/theories_native/
   HermitianSquareRootExists.v` (`Sc_half_sqr`, `Sc_half_hermsym`, 0 `Admitted`, 6 `Qed`)
   constructs a **complex Hermitian** square root of any real symmetric `S`:
   `Sc_half*mSc_half=Sc` unconditionally (`sqrtc`'s squaring identity needs no
   positivity), and `Sc_half` Hermitian given `D`'s entries nonneg. Honestly scoped in
   the file's own header: Hermitian is not real — this does NOT yet give the actual
   `S_J^{-1/2}`, but narrows what's missing to exactly "real orthonormal eigenvectors,
   not just Hermitian symmetry," rather than a full spectral theorem from zero. All
   three native files, `sources/coq-verification-table.md`, `NUCLEO.md`, and the sources
   file above updated in sync.
   **Update 2026-08-22, "go for it" once more — the prediction above was wrong**:
   `coq/theories_native/RealEigenvectorExists.v` (`real_eigenvector_exists`, 0
   `Admitted`, 6 `Qed`) proves a real symmetric matrix has a real eigenvector using pure
   algebra, not the Rayleigh-quotient/compactness argument `HermitianSquareRootExists.v`'s
   header predicted would be needed. The move: take any complex eigenvector `v=u+i*w` of
   `Sc` for its real eigenvalue `a0`; since `Sc` and `a0` are both real, matching real and
   imaginary parts of `v*mSc=a0*:v` gives BOTH `u*mS=a0*:u` AND `w*mS=a0*:w` as genuine
   real equations; `v≠0` forces one of `u,w` nonzero, giving the real eigenvector
   directly. Same real/imaginary-extraction style as the first two files, one level up —
   this was the longest single-lemma iteration of the whole session (many rounds against
   real `coqc` errors, mostly `mxE` unfolding transparent `pose`-bound names more eagerly
   than intended, and `apply/`-view direction mismatches), genuinely fought for and
   verified, not guessed. Corrected, not just noted: the "needs real analysis" framing in
   `HermitianSquareRootExists.v`'s own header and every doc that copied it (`NUCLEO.md`,
   `sources/coq-verification-table.md`, the `sources/muro-espectral-...` file) all
   updated to say so plainly, not just append a caveat. Still open: this gives ONE real
   eigenvector, not a full eigenbasis — the induction (orthogonal-complement restriction,
   standard but not yet formalized) for the complete real spectral decomposition is the
   next piece, not attempted.
   **Update 2026-08-22, "go for it" a sixth time**: closed the ONE structural lemma the
   induction actually needs — `coq/theories_native/OrthogonalComplementInvariant.v`
   (`orthogonal_complement_invariant`, 0 `Admitted`, 3 `Qed`, compiled in two rounds, the
   fastest of the five files this session) proves that for `S` real symmetric and `u` a
   real eigenvector, `u`'s orthogonal complement is `S`-invariant (any `x` orthogonal to
   `u` has `x*mS` orthogonal to `u` too) — pure algebra, transposing the eigen-equation
   via `S` symmetric. This is the fact that makes "restrict to the orthogonal complement
   and recurse" legal in the first place. Notably: pure real linear algebra, no complex
   numbers anywhere, so unlike the other four files this session it does NOT need
   `rocq-mathcomp-real-closed`.
   **Update 2026-08-22, "write a plan, prioritize, execute"**: wrote a proper tiered
   plan for the remaining induction (`sources/muro-espectral-numeros-complejos-nativo-
   2026-08-22.md` §7, Tiers A-D, same style as `campo-libre-ataque-plan-2026-08-22.md`)
   and executed the highest-priority piece: `coq/theories_native/GramSchmidtStep.v`
   (`gram_schmidt_project`, `normalize_unit`, 0 `Admitted`, 7 `Qed` at the time) closes
   the atomic real Gram-Schmidt step —
   `mathcomp/algebra/spectral.v`'s own `schmidt` is complex-only. Worth recording: the
   longest stretch of debugging looked exactly like a canonical-structure/HB diamond
   issue (`mulVf`, `divff`, even bare `mulrC` all failed to pattern-match) but was
   actually a goal-ordering mixup with `sqr_sqrtr`'s side condition after `rewrite` —
   isolating each goal with `idtac` rather than trusting bullet-order assumptions found
   it in one check. Tiers B (full recursive process), C (restrict `S` to `n-1`
   dimensions), D (the induction on `n` itself) not started.
   **Update 2026-08-22, "keep working"**: closed Tier B, the orthogonality-preservation
   invariant the full recursive process needs — `coq/theories_native/GramSchmidtList.v`
   (`project_all_orthogonal`, 0 `Admitted`, 4 `Qed`, closed in two rounds, much faster than
   Tier A). First cross-file import among this session's native files
   (`Require Import Libertad.GramSchmidtStep`, reusing `gram_schmidt_project` directly).
   Generalizes the atomic step to a whole orthonormal list: projecting `v` off `es` in
   sequence (`project_all`) leaves the residual orthogonal to every element of `es`, not
   just the last one folded over. Still not assembled: the actual `Fixpoint` that
   constructs an orthonormalized list from an arbitrary input (this file proves the
   invariant such a construction would need, not the construction itself). Tiers C
   (restrict `S` to `n-1` dimensions) and D (the induction on `n` itself) still not
   started.
   **Update 2026-08-22, "keep working" again**: built that missing `Fixpoint` —
   `coq/theories_native/GramSchmidtConstruct.v` (`gram_schmidt_orthonormal`, 0
   `Admitted`, 4 `Qed`) is Tier B fully assembled, not just its invariant. `gs_step`
   projects `v` off everything already built and appends its normalization (dropping
   it if the residual is zero, so the construction is total on any input list, not
   only a linearly independent one); `gram_schmidt := foldl gs_step [::]`. Needed one
   new lemma in `GramSchmidtStep.v`, `normalize_preserves_orthogonal` — this project's
   own docs (`NUCLEO.md`, this file, `coq/theories_native/README.md`,
   `sources/coq-verification-table.md`) had already been citing it as closed there
   since Tier A, but it was never actually written (the file had 7 lemmas, none by
   that name); caught while this file needed it for real, fixed with a one-line proof.
   Rebuilding `GramSchmidtList.v`/`GramSchmidtConstruct.v` after that edit hit a stale
   `.vo` "inconsistent assumptions" error — not a proof bug, just needed a rebuild in
   dependency order (Step, then List, then Construct). Still open: span preservation
   (that the output spans the same subspace as the input — needed before Tier C can
   call this a full basis of the orthogonal complement) and Tiers C/D themselves.
   **Update 2026-08-22, "keep working" a third time**: closed Tier C —
   `coq/theories_native/RestrictSymmetricSubmatrix.v` (`restrict_sym`,
   `restrict_intertwine`, `orthonormal_rows_reconstruct`, 0 `Admitted`, 3 `Qed`, all
   compiled clean first try). `restrict B S := B *m S *m B^T` is symmetric whenever `S`
   is (unconditional). `restrict_intertwine`: given `B *m S = restrict B S *m B`,
   `restrict B S` genuinely acts as `S` on the subspace `B`'s rows span. Deliberately
   left that hypothesis unproved rather than faked — deriving it needs `B *m B^T =
   1%:M` plus `B`'s row space equaling the FULL orthogonal complement, i.e. Tier B's
   still-open span-preservation gap; `orthonormal_rows_reconstruct` is the piece a
   later file would use to actually close it once span preservation lands. Full
   clean rebuild of all 9 native files in dependency order confirmed 0 errors. Tier D
   (the induction on `n` itself) still not started; span preservation for Tier B
   still open.
   **Update 2026-08-22, "keep working" a fourth time**: closed the lower half of Tier
   B's span-preservation gap — `coq/theories_native/GramSchmidtResidualCombination.v`
   (`project_all_affine`, `project_all_zero_combination`, 0 `Admitted`, 2 `Qed`, both
   compiled clean first try). `project_all_affine`: the residual `project_all v es` is
   always `v` minus an explicit `R`-linear combination of `es` (induction mirroring
   `project_all`'s own `foldl`, building the coefficient list, not just proving
   existence — needed `big_ord_recl`/`lift0`/`eq_bigr` to split the head off an
   `'I_(size es)`-indexed sum, the trickiest step, compiled first try anyway).
   Corollary `project_all_zero_combination`: if the residual is ever `0`, `v` itself is
   an explicit combination of `es` — contrapositively, `gs_step` only ever drops a
   vector that was already dependent on what came before. Full clean rebuild of all 10
   native files in dependency order, 0 errors. Still open: the finished corollary (a
   whole-list independence notion plus a rank/dimension argument tying the list to an
   actual subspace — not attempted) and Tier D entirely.
   **Update 2026-08-23, "keep working" a fifth time**: closed the DROPPED-case half of
   Tier B's span preservation — `coq/theories_native/GramSchmidtSpanPreservation.v`
   (`in_span`, `same_span`, `in_span_rcons_l`, `in_span_rcons_dep`,
   `gs_step_same_span_dropped`, 0 `Admitted`, 3 `Qed`). Defines span directly via
   explicit combinations (no `mxalgebra.v` subspace machinery) and proves that when
   `gs_step` discards a vector (its residual against `es` was already `0`), the span is
   unchanged. Took several failed compile attempts to land, all from the same class of
   bug as `GramSchmidtStep.v`'s `sqr_sqrtr` lesson: `nth_map`/`nth_iota` conditional
   rewrites put their index-bound side condition as goal 1 and the rewritten main goal
   as goal 2 in this mathcomp version — backwards from `first`/`last` intuition — cost
   two wrong guesses before a `Show.` probe on a standalone reproduction settled it.
   Full clean rebuild of all 11 native files in dependency order, 0 errors. **Honest
   scope**: only the DROPPED case is closed; the KEPT case (parallel argument through
   `project_all_affine`) and the top-level `foldl` assembly are not attempted. Tier D
   entirely unstarted.
   **Update 2026-08-23, "keep working" a sixth time**: extended the same file with a
   general span-algebra toolkit: `in_span_add`/`in_span_scale` (span closed under
   addition and scaling) and `in_span_rcons_r` (the appended vector of an extended list
   is trivially in that list's own span). 0 `Admitted`, 6 `Qed` total now. One fix
   needed: `in_span_rcons_r`'s witness `nseq (size vs) 0`/`1` first failed with a
   numeral-literal type-inference ambiguity (nothing pinned the type of a bare `0`/`1`
   in an isolated statement) — fixed with explicit `:R` annotations. Full clean rebuild
   of all 11 native files, 0 errors. Scoped this turn's ambition down deliberately:
   these three lemmas are genuinely useful regardless of how the KEPT case gets
   assembled, and are lower-risk than attempting the full KEPT-case theorem (which
   additionally needs a decomposition lemma — the converse of `in_span_rcons_dep`'s
   substitution — not yet built) in one sitting. Still open: that decomposition lemma,
   the KEPT case itself, the top-level `foldl` assembly, and Tier D entirely.
   **Update 2026-08-23, "keep working" a seventh time — CLOSED IN FULL**: built the
   decomposition lemma (`in_span_rcons_split`) that turn-6's note said was still
   missing, then used it plus the existing toolkit to close everything that was left:
   `same_span_kept_generic` (the KEPT case's reusable combinatorial content — given
   `v=w+s` with `s` spanned by `es`, and `nw=c*:w` for `c!=0`, appending `nw` to `es`
   spans what appending `v` to `base` spans), `gs_step_same_span_kept` (the concrete
   wrapper matching `normalize`'s own definition), `gs_step_same_span` (both `gs_step`
   cases assembled), and `gram_schmidt_foldl_same_span`/`gram_schmidt_same_span` — THE
   theorem Tier B's plan asked for from the start: `gram_schmidt` never changes what its
   input spans, unconditionally, no independence hypothesis needed. 0 `Admitted`, 12
   `Qed` total in the file (up from 6). Two argument-order bugs this round, same root
   cause as before but a new manifestation: calling a lemma from a DIFFERENT file's
   section via bare `have := lemma arg` fills parameters purely positionally (no
   unification against later context), so a hypothesis proof supplied alone can
   silently target the wrong earlier slot — and even `apply: lemma Hproof.` failed
   ("Cannot apply lemma") for the same reason once, fixed by spelling out every
   argument explicitly (`apply: (lemma a b c Hproof).`) rather than trusting partial
   inference. Full clean rebuild of all 11 native files in dependency order, 0 errors.
   **What's still open, precisely**: bridging this file's `in_span`/`same_span`
   (seq-based) to `mxalgebra.v`'s row-space/rank (matrix-based) so `RestrictSymmetric
   Submatrix.v`'s `restrict_intertwine` hypothesis can actually be derived — needs a
   rank argument (orthonormal + spans a known `(n-1)`-dim space ⟹ exactly `n-1`
   elements) not attempted yet — and Tier D (the induction on `n`) entirely.
   **Update 2026-08-23, "keep working" an eighth time**: closed HALF of that bridge —
   `coq/theories_native/GramSchmidtOrthonormalMatrix.v` (`mxof`, `orthonormal_list_dotv`,
   `mxof_gram`, 0 `Admitted`, 2 `Qed`). `mxof vs` stacks a seq into a matrix; `mxof_gram`
   proves `orthonormal_list vs -> mxof vs *m (mxof vs)^T = 1%:M` — exactly the `B*mB^T=1`
   hypothesis `RestrictSymmetricSubmatrix.v`'s `orthonormal_rows_reconstruct` needs.
   Built via `orthonormal_list_dotv`, restating the recursive `orthonormal_list`
   definition as an index-based statement using `unliftP` (peel one index off an
   `'I_n.+1` argument — matches `orthonormal_list`'s head/tail recursion exactly). Two
   new debugging lessons: (1) the `vs=[::]` base case needs `case: i` directly on the
   still-abstract `'I_0` — destructuring it first (`[i Hi]`) then rewriting `Hi`'s type
   hits a dependent-rewrite error, since the goal's remaining `forall j` still depends
   on it; `case` generalizes automatically where manual rewriting doesn't. (2) after
   `unliftP` plus `/=`, the simplifier already reduces `(e::es')`_(lift ord0 i')` down
   to `es'`_(0+i')` and even decides the `lift ord0 i' == ord0` boolean outright (plain
   nat arithmetic) — a `have ->` written against the pre-simplified form silently
   doesn't match; a `Show.` probe settled the actual goal shape first. Full clean
   rebuild of all 12 native files, 0 errors. **Still open**: the SPAN half of the
   bridge (row space of `mxof (gram_schmidt vs)` equals a target subspace exactly — the
   rank argument for "independent list spanning a known-dimension space has exactly
   that many elements") and Tier D entirely.
   **Update 2026-08-23, "keep working" a ninth time**: closed that remaining half
   WITHOUT touching `mxalgebra.v`'s rank machinery — `coq/theories_native/
   GramSchmidtNoDrop.v` (`indep_list`, `gram_schmidt_take_step`,
   `gram_schmidt_size_preserved`, 0 `Admitted`, 2 `Qed`). `indep_list vs`: each element
   isn't a combination of the ones before it (the order `gram_schmidt`'s `foldl`
   checks). Main theorem: under `indep_list`, no `gs_step` ever drops a vector — doing
   so would exhibit exactly the combination `indep_list` rules out, via
   `project_all_zero_combination` and `gram_schmidt_same_span` (both already proven) —
   reusing everything built rather than a fresh rank argument. One new debugging
   lesson: writing `k < size vs` for two plain `nat`s failed with a confusing type
   error; the `order.v`-import warning seen at every file's header
   ("Notation `_<_` already used in scope nat_scope") turned out to be load-bearing —
   the infix operator bound INSIDE `nat_scope` had been silently redefined to the
   generic order-theoretic version, so `%N` annotation didn't help (the override lives
   in the scope itself); fixed by calling `ltn`/`leq` as direct functions instead of
   infix notation. Full clean rebuild of all 13 native files, 0 errors. **Still open**:
   producing an EXPLICIT basis list of `kermx(u^\top)` (dimension count is free, the
   list itself isn't) and the final translation of "same span + same length +
   orthonormal" into the matrix identity `restrict_intertwine` needs. Tier D entirely
   unstarted.
   **Update 2026-08-23, "keep working" a tenth time**: built the `in_span`↔`submx`
   connective lemma — `coq/theories_native/GramSchmidtSubmxBridge.v` (`mul_row_mxof`,
   `in_span_iff_submx`, 0 `Admitted`, 2 `Qed`), linking `in_span`/`same_span` (seq-based)
   to `mxalgebra.v`'s `(x<=A)%MS` (matrix row-space containment) via `submxP`. Three
   debugging rounds: (1) the recurring `first`/`last` mixup on a `nth_map` conditional
   rewrite, same class as before; (2) `nth_enum_ord`'s ordinal-bound argument turned out
   IMPLICIT (unlike this whole project's convention of always-explicit `n` from a
   `Section ... Variable n` closure) — supplying it positionally shifted every later
   argument into the wrong slot; (3) `nth_enum_ord`'s `:>nat` conclusion and the goal's
   own `\val (...)` form are propositionally but not syntactically identical, so even
   correctly-instantiated `rewrite (nth_enum_ord ...)` failed to match — fixed by
   switching to a better-suited existing lemma, `nth_ord_enum` (ordinal-level equality
   directly, no `val_inj` detour). Full clean rebuild of all 14 native files, 0 errors
   (the automated all-in-one rebuild command hit the 2-minute tool timeout partway
   through — not a compile failure, just slow; re-ran the last file alone and confirmed
   0 errors across every log). **Still open**: turning `same_span`/
   `gram_schmidt_size_preserved` into an actual `mxalgebra.v` subspace EQUALITY for a
   concrete `vs` (a basis of `kermx u^\top` — the dimension count is free, an explicit
   list isn't), and then into `restrict_intertwine`'s hypothesis itself. Tier D
   entirely unstarted.
   **Update 2026-08-23, "keep working" an eleventh time**: lifted the single-vector
   bridge to whole lists — `coq/theories_native/GramSchmidtSubspaceEq.v` (`row_mxof`,
   `same_span_mxof_submx`, `same_span_mxof_eqmx`, 0 `Admitted`, 3 `Qed`). Main result:
   `same_span vs ws -> (mxof vs == mxof ws)%MS` — `same_span` (this whole thread's
   seq-based span-equality result) translated into an actual `mxalgebra.v` subspace
   equality, the form `restrict_intertwine` needs. Via `row_subP` (submx reduces to a
   per-row check) and `row_sub` (a row is trivially in its own matrix's row space, no
   elementary-basis-vector construction needed). **All three lemmas compiled clean on
   the first attempt** — no debugging iteration needed this round, the payoff of the
   argument-order/goal-ordering/implicit-argument lessons accumulated across the
   previous four files in this same thread. Full clean rebuild of all 15 native files,
   0 errors (the full sequential rebuild again hit the 2-minute tool timeout partway
   through — same as last time, not a failure — the final two files were re-run
   individually and confirmed clean). **Still open**: producing an EXPLICIT basis list
   of `kermx(u^\top)` and the final step from this abstract subspace-equality bridge to
   `restrict_intertwine`'s actual hypothesis (`B *m S = restrict B S *m B`) for that
   concrete instance. Tier D entirely unstarted.
   **Update 2026-08-23, "keep working" a twelfth time**: started producing that
   EXPLICIT list by direct construction, not `mxalgebra.v`'s `kermx`/`row_base` —
   `coq/theories_native/OrthogonalComplementBasis.v` (`e`, `basis_expand`,
   `nonzero_has_nonzero_entry`, `dotv_e`, `vbasis`, `vbasis_orthogonal`/
   `vbasis_all_orthogonal`, 0 `Admitted`, 5 `Qed`). `vbasis u k` (for `k` with
   `u 0 k != 0`): `n-1` vectors indexed via `lift k` (mathcomp's standard bijection
   onto `'I_n \ {k}`), each a standard basis vector with its `k`-th coordinate
   eliminated against `u`'s orthogonality constraint — genuinely orthogonal to `u`,
   proven directly. Three debugging rounds: (1) `e`, a named `Definition` wrapping
   `\row_` notation, needs an explicit `/e` unfold before `mxE` sees through it — a
   bare `rewrite mxE` silently does nothing to an un-unfolded application; (2) two
   `i==j` vs `j==i` orientation mismatches from `bigD1`/`big1`'s residual side
   conditions needed `eq_sym` before `negbTE` closed them, same root cause as earlier
   `dotv_sym` needs in a new combinator; (3) `(a/b)*b=a` isn't `mulfK`'s exact shape
   (that's `(a*b)/b=a`, the other order) — closed via `-mulrA (mulVf Hk) mulr1`
   instead of hunting for an exact-name match. Full clean rebuild of all 16 native
   files, 0 errors. **Honest scope, IN PROGRESS**: only the orthogonality half is
   closed. The harder half — `vbasis u k` SPANS the entire complement, not just that
   its elements individually lie in it — needs a sum-splitting lemma over `'I_n`
   around the excluded point `k`, not built yet (the hand-derivation is worked out and
   recorded in the plan file). Tier D entirely unstarted.
   **Update 2026-08-23, "keep working" a thirteenth time**: built the two pieces
   the span-completeness proof needs — `vbasis_key_coord` (for `x` with `dotv x u =
   0`, `x`'s `k`-th coordinate is determined by the rest, via `bigD1_ord` —
   mathcomp's own sum-splitting lemma, which turned out to already exist; the
   previous update's claim that this needed a new lemma to be built was wrong) and
   `vbasis_basis_split` (`x = (x 0 k)*:e k + \sum_j (x 0 (lift k j))*:e (lift k j)`,
   via `basis_expand`+`bigD1_ord`).
   **Update 2026-08-24, "keep working, fix it"**: the previous update's "environment
   bug" was WRONG — fixed it for real, and it turned out to be an ordinary, findable
   proof gap. Root cause: a bigop's index bound (`size [seq G j|j<-enum 'I_m]`) needs
   rewriting all the way down to a literal form — `size_map` alone isn't enough,
   `size_enum_ord` is also needed — before `eq_bigr`/`apply:` can unify against it;
   without that, `eq_bigr` fails, and Coq's batch-mode error reporting attributes the
   failure to whatever command comes NEXT rather than the actual failing line (which
   is what made it look like a "corrupted elaborator state" bug). Found by writing
   the combination as a minimal, isolated helper (`in_span_of_ord_sum`) instead of
   inline — closed on the first attempt after adding the missing `size_enum_ord`.
   Closed `coq/theories_native/OrthogonalComplementBasis.v` IN FULL: `vbasis_spans_eq`
   (`x` IS the `vbasis` linear combination, for `x` with `dotv x u=0` — pure bigop
   algebra via `sumrB`/`scaler_suml`/`mulr_suml`, no `rowP` coordinate comparison),
   `in_span_of_ord_sum` (general `'I_m`-sum → `in_span` bridge, reusing
   `GramSchmidtSubmxBridge.v`'s `nth_map`/`nth_ord_enum` idiom), and `vbasis_spans`
   (the main theorem: `dotv x u=0 -> in_span n (vbasis u k) x` — `vbasis u k` spans
   the ENTIRE orthogonal complement). 0 `Admitted`, 10 `Qed` total. Full clean rebuild
   of all 16 native files, 0 errors. **Lesson for next time**: when an error's
   reported location makes no sense (a self-contained lemma "corrupting" an unrelated
   later one), suspect the location before suspecting the toolchain. Tier D entirely
   unstarted; next real gap is producing the final matrix-identity translation
   (`restrict_intertwine`'s hypothesis) for the concrete `vbasis`/`gram_schmidt`
   instance.
   **Update 2026-08-24, "keep working" again — THE LAST HYPOTHESIS CLOSED**: built
   `coq/theories_native/RestrictSymmetricInstance.v` (`dotv_sum`,
   `in_span_orthogonal`, `mem_in_span`/`in_span_nth`,
   `orthogonal_complement_invariant'`, `eigenvector_complement_intertwine`, 0
   `Admitted`, 6 `Qed`), assembling this ENTIRE Tier A-C thread into
   `RestrictSymmetricSubmatrix.v`'s `restrict_intertwine` hypothesis
   (`B *m S = restrict B S *m B`) proven for a genuine instance: `S` symmetric, `u`
   a real eigenvector, `k` with `u 0 k != 0`, `B := mxof n (gram_schmidt n (vbasis n
   u k))`. No longer an abstract hypothesis left dangling — a proven fact for the
   concrete case this whole plan was built for. Six NEW debugging-lesson classes
   hit and resolved (numeral-literal type ambiguity again, ordinal-vs-nat equality
   rewrite mismatch fixed via `val_inj`, `index`/`index_mem` hitting the same
   `order.v` notation-override bug as `GramSchmidtNoDrop.v` — sidestepped entirely
   via `nthP`'s existential instead of computing `index` by hand, the
   always-explicit-arguments convention, `let`-binders needing explicit `fold`
   after a substitution reintroduces the unfolded form, and bare `mulmxA`/`-mulmxA`
   grabbing the wrong association among several nested products — fixed by
   supplying the three matrices explicitly). Full clean rebuild of all 17 native
   files, 0 errors. **What's genuinely still open**: Tier D itself (the induction on
   `n`, recursing this construction on the `(n-1)`-dimensional `restrict B S`), and
   the final determinant identity of Proposición 14(iv). Not attempted.

## 2026-08-24: Tier D opened — VbasisIndependent.v + RealSpectralOneStep.v

Continuation of the same Tier A-D thread, new session. Two files, both 0
`Admitted`, added to `coq/theories_native/`:

1. **`VbasisIndependent.v`** (4 `Qed`) closes the exact-length gap
   `GramSchmidtNoDrop.v`'s own header had left open ("instantiating this with
   `vs:=` an actual basis of `kermx(u^\top)`... not built here"): `vbasis u k` is
   linearly independent (`vbasis_indep_list`), proved by reading a single column
   (`lift k j`) of each list element — the vectors form an identity submatrix
   there, no rank machinery — so `gram_schmidt (vbasis u k)` has EXACTLY `n-1`
   elements (`vbasis_gram_schmidt_size`), not just `<= n-1`. Without this, Tier
   D's induction cannot even type: the peeled eigenvector plus an
   under-length complement basis wouldn't span all of `R^n`.
   Debugging notes worth keeping: (a) `nth`/`size` on the `[seq F i | i : T]`
   ("colon") image-notation form does NOT match `size_map`/`size_enum_ord`/
   `nth_map`/`nth_ord_enum` the way the `[seq F i | i <- enum T]` ("arrow") form
   does — it desugars through `image_mem`/`enum_mem`, needing `size_image`/
   `card_ord`/`nth_image`/`enum_val_ord`/`cast_ordKV` instead (a DIFFERENT
   family of fintype.v lemmas, not the one this project had used everywhere
   else so far). (b) `ltn`/`leq` used as bare function application (`ltn m n`)
   elaborates through an extra `PredOfSimpl.coerce` wrapper that does NOT
   syntactically match library lemmas (`ltnn`, etc.) stated via the `<`/`<=`
   NOTATION (which desugars straight to `leq`, no wrapper) — `rewrite ltnn`
   silently fails to match a bare-`ltn`-shaped hypothesis even though the two
   are convertible. Fix: `have H : leq a.+1 b := <bare-ltn-shaped-term>.`
   (ascription checks via full conversion, not syntactic matching), then
   `rewrite ltnn` on the re-shaped `H` works.
2. **`RealSpectralOneStep.v`** (13 `Qed`) — the actual new theorem: for ANY
   symmetric `S : 'M[R]_n.+1`, an EXPLICIT orthogonal `Bfull` with
   `Bfull *m S *m Bfull^T` equal, entrywise, to `a0` at `(0,0)`, `0` off that
   row/column, and `restrict B S` (Tier C) in the remaining `n x n` block — one
   full step of the real spectral theorem's standard induction ("peel one
   eigenvector, restrict to the orthogonal complement, recurse"), for
   arbitrary dimension `n`, not a numeric instance. Final wrapper
   `real_spectral_one_step` needs only `S` and `S^T = S`.
   Key design choice: state the theorem for `'M[R]_n.+1` (successor-shaped),
   not generic `n` with `0 < n` — makes `(n.+1).-1` reduce to `n` by
   computation, so `Bfull` is built by a single `\matrix_(i < n.+1, l < n.+1)`
   case split on `unlift ord0 i` instead of `col_mx`/`row_mx` block-stacking,
   which would need `1 + n = n.+1` arithmetic casts throughout. The one
   unavoidable cast (`size ws` -> the literal `n`) uses two small generic
   helpers (`castmx_row_mulmx`, `castmx_col_mulmx`, `castmx_mulmx_share`) proven
   once via `castmxE`/`cast_ord_id`/`reindex_onto`, rather than a general
   `castmx`-algebra library. Proof strategy: prove the intertwining identity
   `Bfull *m S = D *m Bfull` for an explicitly block-shaped `D` first
   (`big_ord_recl` splits every sum into the `ord0` term plus the rest), then
   `Bfull *m S *m Bfull^T = D` falls out of `Bfull`'s own orthogonality —
   avoids ever computing the conjugation entrywise via `dotv` case splits.
   Full clean rebuild of all 19 native files (dependency order recomputed from
   scratch, not trusted from a prior session) passes, 0 errors.
   **What's genuinely still open**: the recursion itself (repeat this one step
   on `restrict B S`, dimension `n`, down to `0`, to assemble the full
   orthonormal eigenbasis) and the final determinant identity of Proposición
   14(iv). Neither attempted — but the piece that was blocking even STATING
   the recursion with correct dimensions is now closed. Docs updated:
   `sources/coq-verification-table.md` (Proposición 14 row), `NUCLEO.md`,
   `sources/muro-espectral-numeros-complejos-nativo-2026-08-22.md` §7's
   `status:` line, this entry. Nothing committed (never commit without

   **UPDATE, same session, "keep working" again — TIER D CLOSED IN FULL**:
   built `coq/theories_native/RealSpectralInduction.v` (0 `Admitted`, 3 `Qed`),
   doing exactly the recursion the previous update left open. By STRUCTURAL
   induction on `n` (not course-of-values — restricting drops the dimension by
   exactly one, so plain structural induction on Coq's own recursor suffices):
   base case `n = 0` trivial (`'I_0` empty, `matrixP` vacuous, `B := 1%:M`,
   `Dg := 0`); inductive step combines `real_spectral_one_step`'s peeled
   eigenvector `Bf`/`a0`/`Br` with the inductive hypothesis applied to `Br`
   (`Cm`/`Dm`), via a NEW combined orthogonal matrix `Bnew` that keeps `Bf`'s
   row `ord0` and left-multiplies `Bf`'s remaining rows by `Cm`. Result: the
   real spectral theorem, unconditional, arbitrary dimension: for any
   symmetric `S : 'M[R]_n`, an explicit orthogonal `B` and eigenvalue row `Dg`
   with `B *m S *m B^T = diag_mx Dg`.
   Two reusable generic lemmas did most of the work and are worth keeping in
   mind for future matrix-algebra proofs in this project: `dotv_row_mul`
   (`dotv (row p M) (row p' M) = (M *m M^T) p p'`) and `row_scale_comb`
   (`row j (A *m B) = \sum_k A j k *: row k B`) — proving these ONCE and
   reusing them turned what would have been repeated ad-hoc bigop unfolding
   into short, direct rewrites everywhere else.
   New debugging-lesson classes hit and resolved: (a) `rewrite !mxE` on a goal
   mixing `row i M` (row access) with a `pose`d matrix `M`'s OWN `\matrix_`
   definition can over-eagerly unfold `M`'s internals before simplifying the
   OUTER `row` layer, leaving mismatched terms ("No applicable tactic" /
   "does not match any subterm") — fixed by using the directed pair
   `-row_mul`/`row_mul` (peel exactly one `row`-of-a-product layer at a time)
   instead of blanket `!mxE`, and by using the explicit term
   `esym (row_mul _ _ _)` instead of `rewrite row_mul` whenever the goal has a
   SECOND, unintended occurrence the rewrite could latch onto instead. (b) an
   unannotated `0` in `(row p M *m S) 0 l` elaborated to the generic ring-zero
   coerced into an ordinal, not `ord0` — the same numeral-ambiguity class
   already known in this project, but triggered here by a `have ->`'s
   bidirectional elaboration rather than a bare missing type annotation; fixed
   by writing `ord0` explicitly. (c) `scalemxAl : a *: (A *m B) = (a *: A) *m
   B` — the OPPOSITE association from what the name suggests at a glance; (d)
   `mulmx1C`'s only explicit argument is the hypothesis itself (dimension and
   both matrices are implicit, inferred from it) — passing the dimension by
   hand fails with a confusing "term has type nat, expected a proof" error,
   since it lands in the hypothesis slot.
   Full clean rebuild of all 20 native files (dependency order recomputed
   fresh) passes, 0 errors. Docs updated again: `sources/coq-verification-
   table.md` (Proposición 14 row), `NUCLEO.md`,
   `sources/muro-espectral-numeros-complejos-nativo-2026-08-22.md` §7. **What
   remains for Proposición 14(iv)**: the final determinant identity
   `det J = det S_J · Π_k(1+μ_k^2)`, and assembling `real_spectral_theorem`
   applied to `S_J` (needs `S_J` positive-definite too, for the eigenvalue
   square roots `S_J^{-1/2}` needs) with `AntisymmetricPurelyImaginary.v`
   (already closed) for `B := S_J^{-1/2} A S_J^{-1/2}`. Neither attempted —
   but the classical real spectral theorem both of them need is now fully
   closed. Nothing committed (never commit without
   explicit ask).

   **UPDATE, same session, "keep working" a third time — S_J^{-1/2} REAL AND
   THE GENERALIZED PROBLEM BOTH CLOSED**: built two more files on top of
   `real_spectral_theorem`, both 0 `Admitted`:

   `PositiveDefiniteInverseSqrt.v` (10 `Qed`): given `S` symmetric with
   `real_spectral_theorem`'s own `B`/`Dg` AND positive-definiteness
   (`forall x, x != 0 -> 0 < dotv n (x *m S) x`), `eigenvalues_pos` reads off
   that every entry of `Dg` is strictly positive (substitute a unit row of
   `B` into positive-definiteness, transported through the intertwining
   identity `B *m S = diag_mx Dg *m B` the same way `RealSpectralOneStep.v`/
   `RealSpectralInduction.v` already used twice). `Sinvhalf := B^T *m
   diag_mx (1/sqrt Dg) *m B` is then well-defined, symmetric
   (`Sinvhalf_sym`), and the payoff `Sinvhalf_sqr_S : Sinvhalf *m Sinvhalf
   *m S = 1%:M` — a genuine two-sided inverse square root, not just a matrix
   called that — falls out of expanding both factors, cancelling the two
   inner `B *m B^T = 1` occurrences, collapsing the diagonal product via
   `mulmx_diag` plus `(sqrt d)^-1 * (sqrt d)^-1 = d^-1` for `d > 0`, and
   substituting `S = B^T *m diag_mx Dg *m B` (the reverse of the spectral
   identity, via `B^T *m B = 1` — `mulmx1C`) to cancel the remaining
   diagonal product to `1`.

   `GeneralizedEigenvalueMetric.v` (5 `Qed`): closes the ACTUAL claim
   Proposición 14(iv) needs — not just the auxiliary ordinary problem
   `AntisymmetricPurelyImaginary.v` already had, but the real generalized
   eigenvalue problem `w *m A = a *: (w *m S)` for `A` antisymmetric, `S`
   symmetric positive-definite ("eigenvalues of A in the S-metric", the
   paper's own phrase). Strategy: reduce to the closed ordinary case by
   conjugation and transport back. `Ap := Si *m A *m Si` (`Si :=
   Sinvhalf`) is genuinely antisymmetric (pure transpose algebra, using `Si`
   symmetric); `eigenvalue_closed` gives SOME complex eigenpair for `Ap`'s
   complexification (free existence over an algebraically closed field);
   `antisym_eigenvalue_purely_imaginary` (already closed), applied to that
   pair, gives the eigenvalue is purely imaginary, `a = i*mu`. Transport the
   eigenvector `v` back to `w := v *m Sic` (complexified `Si`) — the key
   identity making this work is `Sinvhalf_sqr_S` complexified (`Sic *m Sic
   *m Sc = 1`), used TWICE: once to turn `v *m Sic *m Ac *m Sic = a *: v`
   into `w *m Ac = a *: (w *m Sc)` directly, and once (by contradiction) to
   show `w != 0` follows from `v != 0`.

   New debugging notes: `map_mxM`/other lemmas with implicit dimension
   arguments sometimes need those made EXPLICIT via full application
   (`map_mxM (real_complex R) (Si *m A) Si`) rather than bare `rewrite
   map_mxM`, when the same lemma name could match at more than one nesting
   level in a chained product; extracting "is this complex number purely
   imaginary" from `a + a^* = 0` for `a := Complex x y` needs `eq_complex`
   unfolded to `x + x == 0` (not simplified further automatically) then
   `-mulr2n mulrn_eq0` to actually conclude `x = 0` (`ring`/`field` alone
   don't fire on this shape without the `mulrn_eq0` step first); building an
   explicit `Complex 0 y = 'i * (real_complex R y)` witness needs
   `eq_complex`'s two `Re`/`Im` component goals discharged separately by
   hand (`mul0r`/`mul1r`/`subr0`/`add0r`), `ring` has no ring structure
   registered over `complex.type`'s raw carrier here.

   Full clean rebuild of all 22 native files (dependency order recomputed
   fresh again) passes, 0 errors. Docs updated: `sources/coq-verification-
   table.md` (Proposición 14 row), `NUCLEO.md`. **What remains for
   Proposición 14(iv)**: ONLY the final determinant identity `det J = det
   S_J * Π_k(1+mu_k^2)` for general `m` — assembling everything above into
   that one algebraic substitution. This is now the last piece. Nothing
   committed (never commit without explicit ask).

   **UPDATE, same session, "keep working" a fourth time — PROPOSICIÓN
   14(iv) FULLY CLOSED**: built `AntisymmetricDeterminantIdentity.v` (0
   `Admitted`, 13 `Qed`), the piece that turned out to be genuinely hard —
   not bookkeeping. `AntisymmetricPurelyImaginary.v` (closed 2026-08-22)
   only shows each INDIVIDUAL eigenvalue of an antisymmetric matrix is
   purely imaginary; the determinant identity needs the FULL characteristic
   polynomial's root multiset (with multiplicity) to pair up as `+-i*mu_k`
   with at most one unpaired zero — a genuinely different, harder fact, not
   available anywhere in mathcomp ready-made.

   The chain: `closed_field_poly_normal` gives the complete root list `r`
   (with multiplicity, as an explicit `seq`) via algebraic closure over
   `C`; each element, being a root of `char_poly` (`root_prod_XsubC`), is an
   eigenvalue (`eigenvalue_root_char`), hence purely imaginary (reusing
   `antisym_eigenvalue_purely_imaginary` directly — the only place this new
   file leans on the earlier individual-eigenvalue result). `char_poly` is
   the image, under the real embedding, of an actual real polynomial
   (`map_char_poly`), hence self-conjugate (`conjc_real`); `prod_XsubC_eq`
   (equal products of monic linear factors force their root lists to be
   PERMUTATIONS of each other — unique factorization) converts that
   self-conjugacy into: the root list `r`, as a MULTISET, is invariant under
   negation. The new combinatorial theorem `prod_one_plus_pairs` (strong
   induction on `size r` via `ltn_ind`) turns that multiset-invariance into
   the explicit product `Π_k(1+mu_k^2)`: at each step, either the head is
   its own negation (drop it, contributes `1+0=1`) or its negation lives
   elsewhere in the list (remove both via `rem`/`perm_to_rem`, contribute
   `(1+z)(1-z) = 1+mu^2`, recurse two shorter) — built from scratch, no
   comparable lemma existed in mathcomp. Finally, evaluating the factored
   `char_poly` at `X=-1` two ways (as `Π(-1-z) = (-1)^n·Π(1+z)`, and as
   `det((-1)·I - A_c)` via a new bridge lemma `horner_char_poly` — "det
   commutes with polynomial evaluation," itself new to this project) and
   cancelling `(-1)^n != 0` transports the result back down from `C` to a
   genuine real equation.

   `GeneralizedEigenvalueMetric.v`'s new `proposicion14iv_determinant_identity`
   (6 `Qed` added there) is the one-line final assembly: `det_S_congruent`
   (`PositiveDefiniteInverseSqrt.v`, already closed) gives
   `det(S+A) = det S * det(1+Ap)` for `Ap := Sinvhalf*A*Sinvhalf`;
   `antisym_det_one_plus` applied to `Ap` (antisymmetric via `Ap_antisym`,
   already available) gives `det(1+Ap) = Π_k(1+mu_k^2)`; substituting closes
   **Proposición 14(iv) exactly as stated in the paper** —
   `det(S+A) = det S * Π_k(1+mu_k^2)` for `S` symmetric positive-definite
   and `A` antisymmetric, no hypothesis left open.

   Full clean rebuild of all 23 native files (dependency order recomputed
   fresh) passes, 0 errors. Docs updated: `sources/coq-verification-
   table.md` (Proposición 14 row, symbol flipped ◐→⊢), `NUCLEO.md`,
   `coq/theories_native/README.md`. **The entire Tier A-D thread from
   `sources/muro-espectral-numeros-complejos-nativo-2026-08-22.md` is now
   closed.** Nothing committed (never commit without explicit ask).

## 2026-08-09: SESSION HANDOFF — tracking theorem/reviews shipped, H.10/K.9/Apéndice B extensions shipped — CLOSED 2026-08-19

**Full account: `sources/SNAPSHOT-2026-08-09-session-handoff.md` — read that file first,
it has everything.** Short version: commits `7de8407` and `85ee47e` (pushed to
`origin/experiment/virtud-satiation-conditions-as-capabilities`) shipped the K.14 tracking
theorem, responses to two independent reviews, a new H.10 bisimulation corollary, a K.9
matrix generalization of Proposición 9, and κ₀ as a 4th scale in Apéndice B. The
antisymmetric-FD open question is closed (`AntisymmetricFD_Bivector.v`, see NUCLEO.md).

**Update 2026-08-19: vectorized γ integrated, the last open item here.** The "deliberately
not integrated, pending a scope decision" vectorization of γ is now in `manuscript/paper.md`
as **Proposición 5** (Apéndice B), alongside a new general **Principio (medición por
perturbación)** unifying it with the two pre-existing instances (K.11, Apéndice C) — the
"I want to simplify by generalising" ask from this same 2026-08-09 session, finally acted
on. **Update 2026-08-20/21: mechanized in Coq**, parts (b)/(c)/(d) of the Principio —
`Proposicion20VectorGamma.v`, `Proposicion20PrincipioB.v`, `Proposicion20PrincipioC.v`
(the vector TFC itself, Proposición 5's own headline claim) — tracked as ⊢ in
`sources/coq-verification-table.md` (only part (a), a one-line algebraic triviality, stays
unmechanized by design). This closes out the SESSION HANDOFF entry entirely — nothing from
2026-08-09 remains open.

## 2026-07-31: linear-reading restructure of manuscript/paper.md — DONE, committed

**Full account: `reviews/linear-reading-restructure-2026-07-31.md`.** All 13 items from
the Opus structural audit are complete: prose trims, relocations to `sources/` (with a
STYLE_GUIDE §VIII violation found and fixed along the way — don't cite `sources/*.md`
paths in the body), and the big one — folding §4.5.7/§4.5.7bis into Apéndice K.2/K.3 as a
merge (not a renumber), retiring the last `bis` suffix with zero cascading renumbering.
**Committed** in `6720649` (on top of `d32c870`, `10a3d35`, `0515e5e`) — closed, stale
"not committed yet" note removed 2026-08-21 (dozens of paper commits have landed since).

## 2026-07-14: project-wide cleanup (ghost dir, unused imports, CI, NUCLEO, Coq register)

- **Ghost directory `coq/tests/`** — removed malformed tree entry `ThreeReadingTests.v\n<parameter`,
  staged for deletion.
- **`PursuitTests.v` Admitted** — replaced with proper proof of `derivable_pt` for affine function.
- **`_CoqProject`** — added `PriceAttention.v` and `RedQueenIndependence.v`.
- **`build_coq_web.py` STANDALONE** — added `PriceAttention.v` and `RedQueenIndependence.v`.
- **Unused imports/variables** — fixed 6 ruff warnings across 4 analysis files.
- **CI** — added Coq 8.18, replaced deprecated `@v1`→`@v2`, added Python lint job.
- **`NUCLEO.md`** — added §14 entry for gaps-demostrados and Coq verification.
- **`TODOS.md`** — updated.
- **Rename:** `WorkbenchGaps.v` → `RedQueenIndependence.v`, `workbench-gaps.md` → `gaps-demostrados.md`.

## New thread, next session: J.11 candidate (Orban 2026) + social digital twins + implementation search

**What:** User wants to continue the Apéndice J bridge-building thread (J.1–J.10 now
in the paper) with: (a) David Orban, "Civilizational Metamaterials: Engineering
Coordination Under Capability Gradients and Structural Turbulence," arXiv:2606.00235
(verified real, accepted AGI-26/Springer LNAI) — user described it as reaching "the
same formula from a different place, more focused on implementation." **Verified via
abstract only, not the full paper**: Orban's core result is
$R_{\text{eff}}=\beta(1-\rho)(1-\tau)(1-\gamma\rho\tau)$ with threshold $R_{\text{eff}}=1$
separating self-healing from self-destabilizing institutional dynamics — same
qualitative pattern (threshold-at-1 phase transition) as J.6/J.7's existing precedents
(Theocharis 1960, Lotka-Volterra), NOT literally the same formula as $(V\cdot N)/C$.
Honest framing if pursued: a new J.11 in the "precedent, not identification" register
of J.6/J.7, not a stronger claim. (b) Social digital twins as an implementation
domain — real research area confirmed (e.g. MDPI "Integrating Social Dimensions into
Urban Digital Twins"), not yet connected to anything in this paper. (c) User also
asked to "look for other cases" (more independent-discovery precedents) — not started.

**Why not done tonight:** this session already ran five independent rigor rounds on
the V·N/Levenshtein/Kalman thread (four found real errors, all fixed, final commit
`442a67c`). Starting a sixth deep thread on a paper only read at the abstract level,
this late, risks the same overclaim-then-correct cycle with less budget left to catch
it. Better to start fresh next session with full attention on reading Orban's actual
derivation before claiming any structural connection.

**Depends on / blocked by:** reading arXiv:2606.00235 in full (PDF/HTML, not just
abstract) before drafting anything — same "verify before claiming" discipline the
Kalman/Levenshtein thread needed.

**More leads found (2026-07-13, verified by search, not read in full):**
- **Social digital twins — implementation domain, not a formula-precedent.** "Integrating
  Social Dimensions into Urban Digital Twins: A Review and Proposed Framework for Social
  Digital Twins," MDPI, Feb 2025 (review/framework paper — a place to *apply* S/C, not a
  matching derivation). "Towards an LLM-Powered Social Digital Twinning Platform,"
  Springer — LLM agents simulating coupled social systems, structurally close to this
  paper's coupled-two-player setup; could be a concrete implementation target. "Agentic
  Digital Twins: A Taxonomy of Capabilities for Understanding Possible Futures,"
  arXiv:2601.18799 — capability-gradient taxonomy, same genre as Orban's framing.
- **Strongest "other case" found: $R_0$ in epidemiology.** The basic reproduction number
  is literally the dominant eigenvalue of the next-generation operator, with threshold
  $R_0=1$ separating stable (disease-free equilibrium) from unstable — structurally
  identical to this paper's own $\rho(J)\gtrless1$ criterion (Apéndice B/Proposición 6).
  Arguably cleaner and more famous than Theocharis (J.6) or Lotka-Volterra (J.7), same
  "precedent, not identification" register. Candidate for J.12, or folded alongside J.6/
  J.7 as a third precedent for the same threshold-at-1 pattern. Not read in full/formalized
  — needs the exact next-generation-operator construction verified before drafting.

## Demonstrability pass — CLOSED for now (2026-07-12, commit `6ab4d00`)

## NEGATIVE RESULT: "optionalidad" metric does not support J.8's combine-rules claim (2026-07-12)

**What was tested:** J.8 claims combining simpler building-block tokens (here: two
elementary Wolfram CA rules) should increase combinatorial complexity/optionality. The
uncommitted ac-lab AC1D "combinar con Regla B" feature added an "optionalidad" readout
(count of distinct rows visited) meant to visualize this. Ran a standalone probe (not
via Fable — its session hit a rate limit mid-task) reimplementing the same step function
and metric outside the repo, comparing rule-alone vs. rule-combined runs across 6 rule
pairs (90+30, 110+150, 128+90, 30+110, 150+90, 110+30), width 81, 200 generations,
alternating period k∈{4,8}.

**Result — does NOT support the claim, and one case actively contradicts it:**
```
      pair  alone A  alone B  combined(k=4)  combined(k=8)
  90+30        201      201            201            201
 110+150       201      201            201            201
 128+90          2      201              2              2
  30+110       201      201            201            201
 150+90        201      201            201            201
 110+30        201      201            201            201
```
For every chaotic/Class-3-4 rule pair, "distinct rows visited" saturates at
generations+1 (201) whether alone or combined — the metric doesn't discriminate at all
in that regime, because almost every row differs from every prior row regardless of
rule. In the one case where it does discriminate (rule 128, which converges to empty),
combining with rule 90 did NOT raise optionality — it stayed locked at 2, same as rule
128 alone. A degenerate rule combined with a complex one just wins; complexity did not
emerge from the combination.

**Why, and what NOT to do next:** "count of distinct rows visited" is too weak an
operationalization of J.8's claim — it's closer to a saturating novelty counter than a
combinatorial-complexity measure. It does NOT mean J.8's underlying claim is false; it
means this particular empirical test of it was uninformative-to-negative. Do NOT cite
this experiment as support for J.8 in the paper. Do NOT quietly re-run more rule pairs
hoping for a better result (that's the exact overclaim-then-walk-back pattern this
session already had to correct twice via referee passes) — if this gets revisited, it
needs a genuinely different metric (something closer to Kolmogorov complexity of the
row-sequence, or an actual computation of the empowerment integral $\mathfrak E$ from
Apéndice G, not a distinct-states counter) before trying again.

**Status of the uncommitted ac-lab feature:** the "combinar con Regla B" mechanic and
readouts are still sitting uncommitted in `analysis/build_ac_lab.py` /
`artifacts/web/ac-lab.html`. Given this negative result, the "optionalidad" framing in
that readout's caption is now known to be empirically unsupported — needs a decision
(fix the caption to not claim what the probe just disproved, or revert the feature)
before committing. Ask the user.

## Demonstrability pass — CLOSED for now (2026-07-12, commit `6ab4d00`)

Second Fable review rated every J.8/J.9 claim 1–5 on provability. Promoted the two
that hit 4–5 (J.8's ECI/rho correction, J.9's 1D Levenshtein metric + Prop 14
corollary) to real Lema/Proposición with proofs. Everything else in J.8/J.9 (product
space as formal instance of $E$, Theocharis threshold in product-space dynamics, the
Johari taxonomy, the unknown-unknown blind-spot bound) rated 1/5 — genuinely needs new
machinery (environment-class axioms, a dynamic product-space model, an agent
estimation model) this paper doesn't have. Left as explicitly-labeled conjecture/
taxonomy, not further pushed — pushing those without the missing machinery would be
manufacturing false rigor, which the review explicitly warned against.

## Referee report — CLOSED (2026-07-12)

Fable's referee review of J.8/J.9/§4.5 is fully resolved: must-fix items in `b149998`,
remaining should-fix/nitpicks in `2f3628a`. Nothing outstanding from that pass.

## THREE NEW LABS REQUESTED — DONE (built and shipped; stale entry corrected 2026-08-18)

Originally logged 2026-07-12 as "not built, spec only." Verified 2026-08-18: all three
are fully built and shipped — `analysis/build_levenshtein_lab.py`,
`build_attention_lab.py`, `build_shannon_lab.py` all exist, are wired into
`analysis/nav_map.py` (`has_rail: True`) and `analysis/build_portada.py`, covered by
`tests/test_nav.py` (`LAB_MODULES`/`LAB_SLUGS`), and render real output at
`artifacts/web/levenshtein-lab.html`, `attention-lab.html`, `shannon-lab.html`. Whoever
built these never updated this file — leaving this note so no future session re-scopes
already-finished work.

## SESSION HANDOFF — CLOSED (2026-07-12, all commits landed by 2026-07-13)

**Where things stand:** the "conceptual root gaps" the user flagged turned out to be
about `manuscript/paper.md`'s own foundational framing, not the web layer. Substantial
progress was made — see below — but this thread is NOT finished. Pick up here.

**What got done this session, in order:**
1. campo-lab's first-5-seconds orientation gap — **fixed** (rewrote `.eli5`, added
   "empezá acá" note above canvas, both in `analysis/build_campo_lab.py`, committed
   in `de9d0d0`).
2. campo-lab's raw underscore notation (`α_i`, `W_q=W_k=I`) — **fixed**, wrapped in
   `<sub>` tags, matches site convention (also in `de9d0d0`).
3. User's core insight: *Levenshtein distance* and *economic complexity* (Hidalgo/
   Hausmann) should be fundamental to the paper, framed as "V·N is available/missing
   tokens." Clarified through discussion into a precise mapping — **drafted into
   `manuscript/paper.md` Apéndice J as J.8 and J.9** (not yet committed — see
   uncommitted changes below):
   - **J.8**: economic complexity (ECI, product space — Hausmann & Hidalgo 2009,
     Hidalgo et al. 2007) as the empirical grounding for $C$ (sustrato), extending
     the network-science citations already in §1 (Barabási-Albert, Hidalgo via
     Borondo et al. 2014).
   - **J.9**: Levenshtein edit distance as the concrete candidate for TWO existing
     open problems — I.1's "métrica de bisimulación tipo Kantorovich" at $T>0$, and
     I.4's reachability-of-a-goal-state question. Also reframes $S=V\cdot N$ via the
     Johari-window 2×2 (known/unknown × known/unknown): $V,N$ = the known-side cells
     (agent's own *perception*); $C$ = **unknown-known** (the real substrate/hardware,
     only accessible through $S$'s perception of it — surfaces $\hat C$ vs $C$ as a
     formalizable gap); the environment $E$ = **unknown-unknown** (true blind-spot
     risk, tied to §2.2's auto-destilación $\lambda',\mu'$ — explains why Reina Roja
     can blindside even a correctly-measuring agent).
   - **Critical correction mid-session** (user caught this, don't re-lose it): the
     lab can freely posit a "forma objetivo" $C'$ as a pedagogical device, but the
     THEORY must never posit $C'$ as externally given — that's metaphysics/third-party
     design, exactly what Definición 7 avoids by classifying destinos from the
     orbit's own behavior. J.9 now opens with an explicit warning, renames the
     comparison object $C'\to\tilde C$ throughout (a *measurement tool*, never a
     postulated goal), and states the real claim: the only theory-legitimate question
     is whether the orbit reaches Definición 7's **atractor-fijo** destino at all —
     not whether it hits a prescribed $\tilde C$ (that stronger question is what I.4
     already leaves open). 5 new references added (Hausmann & Hidalgo 2009, Hidalgo
     et al. 2007, Levenshtein 1966, Luft & Ingham 1955, Rumsfeld 2002), ref list
     renumbered 1–83.
4. `ac-lab.html` (Juego de la Vida tab) — **implemented and committed as
   uncommitted work** (see below): added the Gosper Glider Gun preset (36 cells,
   the canonical "rule that keeps generating shapes forever") and a "forma objetivo"
   mechanic — pick a target shape, it's drawn as a wichí outline (not alive cells),
   live Hamming-distance readout, explicitly captioned as the computable case of
   J.9's Levenshtein proposal, with a disclaimer matching the metaphysics fix above
   ("el tablero no 'sabe' que existe ni la busca").

**Update (same day, later):** all of the above is now committed (`de9d0d0`, `9b28302`,
`00c8126`, `7f5fd66`). `sc-lab.html` Scene 4 also got the forma-objetivo + Hamming
readout (`7f5fd66`) — the "already developed labs, plural" request is now satisfied
for both ac-lab (2D/Conway) and sc-lab (1D). **User clarified the still-open thread is
specifically the PAPER's conceptual/theoretical writing, not more lab code** — the labs
are considered done for now. Next session should stay in `manuscript/paper.md` itself.

**Update (same day, later still):** "rules that change shape" resolved and landed —
§4.5 now opens with a bridge paragraph connecting el juego lento de reglas to Lewin's
locomoción/espacio vital from §2.1 (commit `348251e`): the rule-space walk is a
second-order recorrido through possible shapes of the espacio vital, Definición 7's six
destinos apply one level up, ties to J.9's $\tilde C$ (measurement candidate, never a
goal). No new theorem — just made an existing connection explicit, per user's direction.

**Not yet done / open threads for next session (paper-focused):**
- J.8/J.9 (and now the §4.5 bridge paragraph) are drafted but the user hasn't done a
  full read-through of the actual written prose yet (only discussed the concepts live).
  Good next step: read `manuscript/paper.md`'s Apéndice J.8/J.9 and the new §4.5 opening
  paragraph together and sanity-check tone/accuracy.
- J.8/J.9 are still "propuesta, no desarrollada" by design (matches J.1–J.7's own
  epistemic status) — but the user hasn't done a final read-through of the drafted
  paper prose itself (only reviewed the *concepts* via chat, not the actual written
  paragraphs). Worth a read-aloud/review pass before considering this settled.
- The original placeholder below (superseded by this entry, kept for history) never
  got more specific than what's captured above — if the user has MORE conceptual
  gaps beyond J.8/J.9, those are still uncaptured.

**Depends on / blocked by:** nothing technical — just needs the user's continued
attention next session.

## Add ELI5 onboarding to mapa-conceptual.html and tabla-periodica.html — **DONE (2026-07-13)**

**What:** Same treatment as the 6 interactive labs (`/qa`, 2026-07-11,
commit `badff43`) — a one-sentence, jargon-free callout before the existing
technical intro paragraph.

**Done:** Both pages already had `.eli5` callouts — verified complete.

## Paper→lab chips + toolbar target="_blank" fix — **DONE (2026-07-13)**

**What:** "▶ probalo en el lab" chips post-heading in the paper (§2, §3,
§4.1, §4.5, Ap. H, Ap. I), generated from `analysis/nav_map.py`'s route
data — not hand-written into `paper.md`. Also remove `target="_blank"` from
the paper's own toolbar (`build_web.py:424-433`) so navigating to a lab
doesn't spawn a new tab and disable the back button, except for the PDF link.

**Done:** `build_web.py` injects chips via `inject_paper_lab_chips()`; toolbar
`target="_blank"` removed from lab links (kept only for PDF). Verified 12
chips injected, only PDF link opens in new tab.

## Mapa/tabla cross-links to labs + extend nav rail to 9 dots — DONE (stale entry corrected 2026-08-18)

Verified 2026-08-18: both parts are done. `build_tabla.py` has a `ROW_LAB_LINK` dict
driving `<a href="{lab}.html">` on proven (⊢) cells; `build_mapa.py` has an explicit
lab-cross-link dict mapping ~25 node IDs to lab slugs. `nav_map.py` has `has_rail: True`
for both `tabla-periodica` and `mapa-conceptual` (its own header comment at the top of
the file, claiming they're still "TODO'd," is itself stale and worth a one-line fix next
time that file is touched).

## Set up Graphify as a dev tool for this repo

**What:** Index `/home/m/Documents/lab/libertad` with Graphify
(github.com/Graphify-Labs/graphify) so future Claude Code sessions can query
it — same category as `gbrain`, referenced in this project's own skill
tooling preamble.

**Why:** User-requested mid-review (2026-07-11/12), explicitly unrelated to
the UX navigation plan it interrupted. Repo description: "AI coding
assistant skill... turn any folder of code, SQL schemas, R scripts, shell
scripts, docs, papers, images, or videos into a queryable knowledge graph."

**Pros:** Could meaningfully speed up future sessions navigating this
repo's paper/labs/Coq/reviews sprawl — the repo has genuinely dense
cross-references (52 concepts, 69 relations per `NUCLEO.md`).

**Cons:** Unverified setup cost/requirements (auth? indexing time? does it
work offline?) — not yet investigated.

**Context:** github.com/Graphify-Labs/graphify, homepage graphify.com.

**Depends on / blocked by:** None — independent of the UX work.
