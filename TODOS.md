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
