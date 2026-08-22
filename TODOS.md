# TODOs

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

1. **Bridge `attention_nonexpansive_paper` (mathcomp native,
   `coq/theories_native/OperatorNormAttention.v`) into the WASM `Coq.Reals` convention**
   that `coq/theories/KrasnoselskiiMannConvergence.v` uses — without this port, Apéndice
   K.3's `N`-general convergence stays `◐` even though the generic combinator itself is
   now `⊢`. Same kind of port `LyapunovRayleighSandwich.v` already did once for the
   Teorema 1 certificate — precedent exists, not a new technique.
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
3. **Proposición 14(iv)** (todo `m`, autovalores de una matriz antisimétrica en la métrica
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
   `rocq-mathcomp-real-closed`. Still open, honestly: the induction itself (recursing on
   dimension `n-1`, Gram-Schmidt orthonormalization, assembling the full eigenbasis) —
   mechanical, standard, not the hard part anymore, but not yet attempted.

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
