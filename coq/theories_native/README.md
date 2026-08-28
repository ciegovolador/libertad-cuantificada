Requires the native Coq + mathcomp toolchain (opam switch `libertad-coq`), not part of the jsCoq/WASM bundle, author-time verification only.

## AntisymmetricPurelyImaginary.v (added 2026-08-22)

Proves `antisym_eigenvalue_purely_imaginary`: eigenvalues of a real antisymmetric
matrix are purely imaginary (`Re a = 0`) — the foundational fact Proposición 14(iv)'s
`±iμ_k` claim needs, never mechanized anywhere in this project before. Elementary
proof (no spectral decomposition): one eigenvector, `dot := Σᵢ vᵢ·v̄ᵢ > 0` since
`v≠0`, and a double-sum-index swap using only antisymmetry and that real entries
equal their own conjugate. 0 `Admitted`, 3 `Qed`.

**Extra dependency, this file only**: `rocq-mathcomp-real-closed` (installed
2026-08-22 into the `libertad-coq` switch specifically for this file — no other
native file here needs it). It provides `complex.v`'s `R[i]` construction over any
`rcfType`; since `Coq.Reals.R` is already registered as an `rcfType` via
`Rstruct.v`, `R[i]` here is a genuine `numClosedFieldType` — the complex-number
support `mathcomp/algebra/spectral.v`'s eigenvalue theory (`eigenvalue_closed`
etc.) needs, and which the WASM/jsCoq bundle can never provide (no complex
numbers at all — confirmed against `PsdRepeller.v`'s own header before deciding
to install this).

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad AntisymmetricPurelyImaginary.v`.

## SymmetricRealEigenvalues.v (added 2026-08-22)

Direct companion, same session: `sym_eigenvalue_real` proves eigenvalues of a real
symmetric matrix are real (`a^* = a`) — the next concrete piece Proposición 14(iv)
needs on the way to `S_J^{-1/2}` (a real spectral decomposition needs real eigenvalues
first). Same technique as `AntisymmetricPurelyImaginary.v`, sign flipped (symmetric
`Ac i j = Ac j i` instead of antisymmetric `= -Ac j i` makes the double-sum swap give
`a^*·dot = +a·dot` instead of `= -a·dot`). Compiled clean on the first attempt after
the antisymmetric file's proof shape was already worked out. 0 `Admitted`, 3 `Qed`.
Same extra dependency (`rocq-mathcomp-real-closed`), same non-WASM status.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad SymmetricRealEigenvalues.v`.

## HermitianSquareRootExists.v (added 2026-08-22)

Third piece, same session, this one built directly on mathcomp's OWN spectral theorem
(`mathcomp/algebra/spectral.v`'s `orthomx_spectralP`/`spectralmx`/`spectral_diag`,
already proven in the library, not re-derived) rather than hand-rolled algebra. For
`S` real symmetric, embedded as `Sc`, constructs `Sc_half` with `Sc_half *m Sc_half =
Sc` (`Sc_half_sqr`, unconditional — `sqrtc`'s squaring identity needs no positivity)
and, given `D`'s entries nonneg (`SDge0`, matching `S` positive-semidefinite),
`Sc_half \is hermsymmx` (`Sc_half_hermsym`). 0 `Admitted`, 6 `Qed`.

**Honest scope, stated in the file's own header**: this is NOT yet the `S_J^{-1/2}`
Proposición 14(iv) needs — Hermitian is not real. `Sc_half`'s conjugate-transpose
equals itself; that does not mean its imaginary part vanishes. Genuine realness needs
the classical real spectral theorem (real orthonormal eigenbasis, typically via a
Rayleigh-quotient compactness argument) — strictly more machinery than pure algebra,
not attempted here.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad HermitianSquareRootExists.v`.

## RealEigenvectorExists.v (added 2026-08-22)

Fourth piece, same session. `HermitianSquareRootExists.v`'s header predicted this would
need real analysis (a Rayleigh-quotient compactness argument) — **that prediction was
wrong**, corrected here rather than left standing: `real_eigenvector_exists` proves a
real symmetric matrix `S` has a genuine real eigenvector, via a purely algebraic
argument. Take any (complex) eigenvector `v` of `Sc` for its real eigenvalue `a0`
(existence: mathcomp's `eigenvalue_closed`; realness of `a0`: this session's technique
from `SymmetricRealEigenvalues.v`, re-derived inline as `sc_eigval_real` to stay
self-contained). Write `v = u + i*w` via real/imaginary parts (`rvRe`/`rvIm`, entrywise
`complex.Re`/`complex.Im`). Since `Sc` is real and `a0` is real, matching real and
imaginary parts of `v *m Sc = a0 *: v` gives **both** `u *m S = a0 *: u` **and**
`w *m S = a0 *: w` as genuine real equations (`real_eigenvector_exists`'s core lemma,
`Hueq`). Since `v ≠ 0`, `u` and `w` can't both be zero — whichever is nonzero is the real
eigenvector. No compactness, no derivatives, no Lagrange multipliers — the same
real/imaginary-part-extraction style `AntisymmetricPurelyImaginary.v` and
`SymmetricRealEigenvalues.v` already used, one level up. 0 `Admitted`, 6 `Qed`.

**Honest scope, updated**: this gives ONE real eigenvector per real eigenvalue, not a
full orthonormal eigenbasis. The genuine real spectral theorem (needed for `S_J^{-1/2}`
itself) still needs an inductive argument — peel off this eigenvector, restrict to its
orthogonal complement (S-invariant since S is symmetric — a standard fact, not yet
formalized here), recurse on dimension `n-1`. Not attempted in this file. But the piece
that looked hardest (finding *a* real eigenvector at all) turned out to be pure algebra,
not analysis — the remaining induction is comparatively standard, mechanical work.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad RealEigenvectorExists.v`.

## OrthogonalComplementInvariant.v (added 2026-08-22)

Fifth piece, same session — the structural fact that makes an induction-based real
spectral theorem legal in the first place. `orthogonal_complement_invariant`: for `S`
real symmetric and `u` a real eigenvector (`u *m S = a0 *: u`, from
`RealEigenvectorExists.v`), any `x` orthogonal to `u` (standard real inner product,
`dotv x u = 0`) has `x *m S` ALSO orthogonal to `u` — i.e. `S` maps `u`'s orthogonal
complement into itself, so restricting `S` there gives a well-defined symmetric operator
one dimension down (the recursive step a full spectral theorem needs). Pure algebra:
transpose the eigen-equation using `S` symmetric, no induction machinery assembled yet.
0 `Admitted`, 3 `Qed`, compiled in two rounds (fastest of the five files this session —
no complex-number notation traps, since this file is pure real linear algebra, no
`rocq-mathcomp-real-closed` dependency unlike the other four).

**Honest scope**: this is the key LEMMA the induction needs, not the induction itself.
Assembling the full real spectral decomposition (recurse on `n-1` via this complement,
Gram-Schmidt orthonormalize, build the eigenbasis) is not attempted here.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad OrthogonalComplementInvariant.v`.

## GramSchmidtStep.v (added 2026-08-22)

Sixth piece, same session — Tier A of the induction plan in
`sources/muro-espectral-numeros-complejos-nativo-2026-08-22.md` §7 (the real spectral
decomposition still needs, beyond a single real eigenvector: an explicit orthonormal
basis). `mathcomp/algebra/spectral.v`'s own Gram-Schmidt (`schmidt`) is written for `C`
over a `numClosedFieldType` (`conjC`/`dotmx`); this closes the atomic real step instead
of adapting that whole recursive process at once: `gram_schmidt_project` (given a unit
vector `e`, the residual of any `v` after subtracting its projection onto `e` is
orthogonal to `e` — no square root anywhere, that only enters normalization) and
`normalize_unit` (normalizing a nonzero vector gives a genuine unit vector). 0
`Admitted`, 7 `Qed` at the time (later 8, see the `normalize_preserves_orthogonal`
entry below). Pure real algebra, no `rocq-mathcomp-real-closed` dependency, same
profile as `OrthogonalComplementInvariant.v`.

**Debugging note worth keeping**: the longest stretch of this file's iteration wasn't a
genuine canonical-structure conflict (despite looking exactly like one — `mulVf`,
`divff`, even bare `mulrC` all failed to pattern-match with confusing errors) — it was a
plain goal-ordering mixup with `sqr_sqrtr`'s side condition (`0 <= x`) after `rewrite`:
assumed the side condition came last, it actually came first, so the closing tactic for
the main equation kept getting applied to the wrong goal. Isolating each goal with
`idtac` before touching it (rather than trusting bullet/indentation assumptions) found
it immediately.

**Still not attempted**: Tiers B (the full recursive process over a list of vectors), C
(restricting `S` to a `(n-1)`-dimensional matrix via the resulting basis), D (the
induction on `n` itself). See the plan file for the tiered scope.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad GramSchmidtStep.v`.

## GramSchmidtList.v (added 2026-08-22)

Seventh piece, same session — Tier B of the plan in
`sources/muro-espectral-numeros-complejos-nativo-2026-08-22.md` §7. `Require Import
Libertad.GramSchmidtStep` (the first cross-file import among this session's native
files — reuses Tier A's `gram_schmidt_project`/`dotv_linear_l`/`dotv_sym` directly rather
than duplicating them). Generalizes Tier A's atomic step (orthogonal to one unit vector)
to a whole orthonormal list: `orthonormal_list es` (pairwise-orthonormal, defined
recursively head-by-head), `project_all v es` (fold Tier A's subtraction step across the
list), and the main theorem `project_all_orthogonal`: if `es` is orthonormal,
`project_all v es` stays orthogonal to EVERY element of `es`, not just the last one
folded over. 0 `Admitted`, 4 `Qed` — closed in two rounds, much faster than Tier A once
the right proof shape was found (a standalone helper, `project_all_preserves_orth`, for
"orthogonality to one fixed vector survives folding over any list also orthogonal to
it," used both for the head case and, applied recursively, to justify the tail).

**Still not assembled**: the actual `Fixpoint` that CONSTRUCTS an orthonormalized list
from an arbitrary input list (this file proves the invariant such a construction would
need, not the construction itself), and Tiers C (restrict `S` to `n-1` dimensions) and D
(the induction on `n`).

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad GramSchmidtList.v`.

## GramSchmidtStep.v — `normalize_preserves_orthogonal` added (2026-08-22)

`GramSchmidtStep.v`'s own header, and every doc that copied its lemma list (this file,
`NUCLEO.md`, `sources/coq-verification-table.md`, the `sources/muro-espectral-...` plan),
had cited a lemma `normalize_preserves_orthogonal` as already closed there — it wasn't;
the file only had 7 lemmas, none by that name. Caught while building
`GramSchmidtConstruct.v` below, which genuinely needs it. Added: `dotv w e = 0 -> dotv
(normalize w) e = 0`, one line (`normalize w` is a scalar multiple of `w`, so this is
`dotv_scale_l` plus the hypothesis). File recompiled clean; `GramSchmidtList.v` and
`GramSchmidtConstruct.v` recompiled after it (stale-`.vo` "inconsistent assumptions"
error the first time — fixed by rebuilding in dependency order, not a proof bug).

## GramSchmidtConstruct.v (added 2026-08-22)

Eighth piece, same session — Tier B's actual construction, the part
`GramSchmidtList.v` (the "seventh piece") explicitly left unassembled. `gs_step es v`:
project `v` off everything already built (`project_all`) and, if the residual is
nonzero, normalize and append it (drop it if the residual is zero, i.e. `v` was linearly
dependent on `es` — makes the construction total on any input list, not just an
independent one). `gram_schmidt vs := foldl gs_step [::] vs` processes a whole list left
to right. Main theorem `gram_schmidt_orthonormal`: the output is always an
`orthonormal_list`, for any input `vs`. 0 `Admitted`, 4 `Qed`.

Proof structure: `gram_schmidt_foldl_orthonormal` generalizes over the fold's
accumulator and shows one `gs_step` preserves `orthonormal_list`
(`gs_step_orthonormal`), which needed one new structural lemma,
`orthonormal_list_rcons` (appending a unit vector orthogonal to everything already in an
orthonormal list keeps it orthonormal) — built from `GramSchmidtList.v`'s
`project_all_orthogonal` and `GramSchmidtStep.v`'s `normalize_unit`/
`normalize_preserves_orthogonal` (the latter added alongside this file, see above).

**Honest scope**: gives a genuine orthonormal list, not yet a proof that it spans the
same subspace as the input (span preservation — needed so Tier C's restricted matrix
uses a full basis of the orthogonal complement, not just some orthonormal sublist of
it). Not attempted here. Tiers C (restrict `S` to `n-1` dimensions) and D (the induction
on `n` itself) remain unstarted. Pure real linear algebra, no
`rocq-mathcomp-real-closed` dependency.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad GramSchmidtConstruct.v`
(must be built after `GramSchmidtStep.v` and `GramSchmidtList.v`, in that order).

## RestrictSymmetricSubmatrix.v (added 2026-08-22)

Ninth piece, same session — Tier C of the plan in `sources/muro-espectral-numeros-
complejos-nativo-2026-08-22.md` §7. Given `B : 'M[R]_(m,n)` (rows an orthonormal list,
e.g. `GramSchmidtConstruct.v`'s output) and `S : 'M[R]_n`, `restrict B S := B *m S *m
B^T`. `restrict_sym`: `restrict B S` is symmetric whenever `S` is — unconditional, pure
transpose algebra, no orthonormality needed. `restrict_intertwine`: IF `B *m S = restrict
B S *m B` (every row of `B *m S` is the SAME combination of `B`'s rows that `restrict B S`
computes), THEN `restrict B S` genuinely acts as `S` does on that subspace:
`(y *m B) *m S = (y *m restrict B S) *m B` for any coefficients `y`. `orthonormal_rows_
reconstruct`: for `B` with orthonormal rows, a vector already in `B`'s row space is
recovered exactly via `B^T *m B` — the fact that would let a later file actually derive
`restrict_intertwine`'s hypothesis rather than assume it. 0 `Admitted`, 3 `Qed`, all three
compiled clean on the first attempt.

**Honest scope, stated plainly**: `restrict_intertwine`'s hypothesis is NOT derived here —
deriving it needs `B *m B^T = 1%:M` (orthonormal rows) AND that `B`'s row space actually
equals the full orthogonal complement (not just sits inside it), which is Tier B's
still-open span-preservation gap (`GramSchmidtConstruct.v`'s header). Left as an explicit
hypothesis so the dependency shows in the type, not only in prose. Pure real linear
algebra, no `rocq-mathcomp-real-closed` dependency.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad RestrictSymmetricSubmatrix.v`.

## GramSchmidtResidualCombination.v (added 2026-08-22)

Tenth piece, same session — the lower half of Tier B's still-open span-preservation
gap (noted in `GramSchmidtConstruct.v`'s header, and in `RestrictSymmetricSubmatrix.v`'s
as the blocker for `restrict_intertwine`'s hypothesis). `project_all_affine`:
`project_all v es` is ALWAYS `v` minus some explicit `R`-linear combination of `es`'s
elements — proved by induction mirroring `project_all`'s own `foldl` recursion,
building the coefficient list explicitly rather than proving mere existence
abstractly (`big_ord_recl`/`lift0`/`eq_bigr` to split the head term off an
`'I_(size es)`-indexed sum). `project_all_zero_combination`: direct corollary — if a
residual `project_all v es` is EVER `0`, `v` itself is an explicit combination of
`es`. Read contrapositively: `gs_step` (`GramSchmidtConstruct.v`) drops a vector
exactly when it was already linearly dependent on what came before, never otherwise —
the "no-drop for independent input" fact span preservation needs. 0 `Admitted`, 2
`Qed`, both compiled clean on the first attempt.

**Honest scope**: gives the tool ("a vanishing residual forces dependence"), not the
finished corollary ("`gram_schmidt` on a linearly independent list keeps the same
length, hence by a rank argument its row space equals the input's span"). That last
step needs a whole-list linear-independence Prop (this file gives "one vector
dependent on a fixed list", not that) and a dimension-count argument tying the
seq-based list to an actual `mxalgebra.v` subspace — not attempted here. Pure real
linear algebra, no `rocq-mathcomp-real-closed` dependency.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad GramSchmidtResidualCombination.v`
(must be built after `GramSchmidtStep.v` and `GramSchmidtList.v`).

## GramSchmidtSpanPreservation.v (added 2026-08-23)

Eleventh piece — the upper half of Tier B's span-preservation gap, DROPPED case.
Defines `in_span vs x` (explicit `R`-linear combination witness, no `mxalgebra.v`
subspace machinery — stays in the seq/bigop world the whole thread has used) and
`same_span` (mutual `in_span` containment). `in_span_rcons_l`: extending a list only
grows what it spans. `in_span_rcons_dep`: if `x` is spanned by `rcons base v` AND `v`
is already spanned by `base`, then `x` was already spanned by `base` alone (substitute
`v`'s own combination into `x`'s — needed `big_ord_recr`/`nth_rcons` to peel off the
last element of an `'I_(size (rcons base v))`-indexed sum, `nth_map`/`nth_iota` to
unwind the mapped-coefficient witness, `scaler_sumr`/`scalerA`/`scalerDl` for the
distribution algebra). `gs_step_same_span_dropped`: assembles both into the theorem —
when `gs_step` drops `v` (residual against `es` already `0`), `same_span es base`
extends to `same_span es (rcons base v)` unchanged. 0 `Admitted`, 3 `Qed`.

**Debugging note worth keeping**: `nth_map`/`nth_iota` are conditional rewrites (an
index-bound side condition); in this mathcomp version `rewrite lemma` here puts that
side condition as goal 1 (current) and the rewritten main goal as goal 2, the OPPOSITE
of what `first`/`last` intuition suggests at a glance — same class of goal-ordering
trap as `GramSchmidtStep.v`'s `sqr_sqrtr` lesson. Cost two wrong guesses (`last by ...`
first, then `first by rewrite add0n` swapped with the side-condition close) before a
`Show.` probe on a standalone reproduction settled which goal was which — same fix as
before: isolate the goal state directly rather than trust ordering assumptions.

**Extended same day**: `in_span_add`/`in_span_scale` (span is closed under addition and
scalar multiplication — general span algebra, not specific to the dropped case) and
`in_span_rcons_r` (the appended vector of an extended list is trivially in that list's
own span, fixed after a first attempt hit a numeral-literal type-inference ambiguity —
`nseq (size vs) 0`/`1` needed explicit `:R` annotations since nothing pinned their type
in isolation).

**CLOSED IN FULL, same day**: `in_span_rcons_split` (the decomposition lemma — converse
of `in_span_rcons_dep`: split an element of `in_span (rcons vs y)` into an `in_span vs`
part plus a multiple of `y`); `same_span_kept_generic` (the KEPT case's reusable
combinatorial content, decoupled from `project_all`/`normalize` specifics: given `v=w+s`
with `s` spanned by `es`, and `nw=c*:w` for `c!=0`, appending `nw` to `es` spans exactly
what appending `v` to `base` spans); `gs_step_same_span_kept` (the concrete wrapper,
supplying `w:=project_all v es`, `c:=(sqrt(dotv w w))^-1` matching `normalize`'s own
definition); `gs_step_same_span` (both cases assembled: one `gs_step` never changes the
span, dropped or kept); `gram_schmidt_foldl_same_span`/`gram_schmidt_same_span` (the
top-level theorem Tier B's plan asked for: `gram_schmidt` never changes what its input
spans — the FULL span-preservation result, unconditional, no independence hypothesis
needed). 0 `Admitted`, 12 `Qed` total in the file.

**Debugging notes from finishing this file**: (1) calling a lemma from a DIFFERENT
file's section (e.g. `project_all_affine`, `project_all_zero_combination`,
`in_span_rcons_split`) needs that lemma's own explicit args supplied positionally when
used via bare `have ... := lemma arg` — `exact:`/`apply:` unify more flexibly, but bare
`:=` fills arguments purely positionally, so a hypothesis proof passed alone can
silently fill the WRONG (earlier, unrelated-looking) parameter slot instead of erroring
clearly. (2) Even `apply: lemma Hproof.` failed here ("Cannot apply lemma") when
`Hproof` was meant to skip past other explicit arguments — fixed by writing every
argument out explicitly, `apply: (lemma a b c Hproof).`, rather than trusting partial
unification to insert it correctly.

**Honest scope, updated**: Tier B's span preservation is now closed IN FULL —
`gram_schmidt vs` always spans exactly what `vs` spans, no independence hypothesis
needed.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad GramSchmidtSpanPreservation.v`
(must be built after `GramSchmidtStep.v`, `GramSchmidtList.v`, `GramSchmidtConstruct.v`,
`GramSchmidtResidualCombination.v`).

## GramSchmidtOrthonormalMatrix.v (added 2026-08-23)

Twelfth piece, same session — the ORTHONORMALITY half of the bridge
`RestrictSymmetricSubmatrix.v`'s `restrict_intertwine` needs (`B *m B^T = 1%:M` for a
matrix `B` built from an orthonormal list). `mxof vs`: stack a `seq 'rV[R]_n` into an
`'M[R]_(size vs, n)` matrix, one row per element. `orthonormal_list_dotv`:
`orthonormal_list`'s recursive definition restated as an INDEX-based statement
(`dotv (vs`_i) (vs`_j) = (i==j)%:R` for `i j : 'I_(size vs)`), by induction splitting
each index via `unliftP` (the standard mathcomp idiom for peeling one element off an
`'I_n.+1`-indexed argument — matches `orthonormal_list`'s own head/tail recursion
exactly). `mxof_gram`: the payoff, `orthonormal_list vs -> mxof vs *m (mxof vs)^T =
1%:M`, by unfolding matrix multiplication's entry formula (literally `dotv` once
expanded) and applying `orthonormal_list_dotv` entrywise. 0 `Admitted`, 2 `Qed`.

**Debugging notes**: (1) the base case (`vs=[::]`) needs `case: i` directly on the
still-abstract `'I_0` variable to close via absurdity — destructuring it into an
explicit `[i Hi]` pair first and then trying to `rewrite ltn0` on `Hi` hits a dependent
rewrite error, since the goal's remaining `forall j, ...` still depends on `Hi`'s exact
type; `case` handles that generalization automatically where a manual rewrite doesn't.
(2) after `unliftP`'s case split plus `/=`, the simplifier ALREADY reduces
`(e::es')`_(lift ord0 i')` down to `es'`_(0+i')` (and even fully decides the
`lift ord0 i' == ord0` boolean literal, since it's plain nat arithmetic under the hood)
— so a `have -> :` written against the pre-simplification form silently doesn't match
anything; a `Show.` probe on a standalone reproduction settled the actual post-`/=`
goal shape before finishing the proof, rather than guessing it a second time.

**Honest scope**: this closes ONLY the orthonormality half of the bridge. It does NOT
close the SPAN half — that `mxof (gram_schmidt vs)`'s row space equals a target
subspace exactly, which needs connecting `GramSchmidtSpanPreservation.v`'s `same_span`
to `mxalgebra.v`'s row-space/rank, plus a rank argument that an independent list
spanning a known-dimension space has exactly that many elements. Not attempted here.
Pure real linear algebra, no `rocq-mathcomp-real-closed` dependency.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad GramSchmidtOrthonormalMatrix.v`
(must be built after `GramSchmidtStep.v` and `GramSchmidtList.v`).

## GramSchmidtNoDrop.v (added 2026-08-23)

Thirteenth piece, same session — closes the remaining half of the "gram_schmidt's
output is a genuine basis" question WITHOUT touching `mxalgebra.v`'s rank machinery at
all. `indep_list vs`: each element is not an `R`-linear combination of the elements
BEFORE it (the exact order `gram_schmidt`'s `foldl` checks against).
`gram_schmidt_take_step`: `gram_schmidt` on a `k.+1`-prefix is exactly one more
`gs_step` applied to `gram_schmidt` of the `k`-prefix (`take_nth`/`foldl_rcons`).
`gram_schmidt_size_preserved`: under `indep_list`, no `gs_step` along the way ever
drops a vector — doing so would (via `GramSchmidtResidualCombination.v`'s
`project_all_zero_combination` and `GramSchmidtSpanPreservation.v`'s
`gram_schmidt_same_span`) exhibit exactly the combination `indep_list` rules out.
Proved by induction on the prefix length, reusing everything already built rather than
a fresh rank argument. 0 `Admitted`, 2 `Qed`.

**Debugging note**: writing `k < size vs` directly for two PLAIN `nat`s failed with a
confusing type error ("k has type nat, expected Order.Preorder.sort") — the same
`order.v`-import notation-override warning seen at every file's header
(`Notation "_ < _" was already used in scope nat_scope`) turns out to be load-bearing
here: the infix `<`/`<=` bound in `nat_scope` itself had been silently redefined to the
generic order-theoretic version. `%N` scope annotation did NOT fix it (the override
lives IN `nat_scope`, so annotating with it changes nothing); the fix was writing
`ltn k (size vs)`/`leq k (size vs)` as direct function applications instead of infix
notation, sidestepping the ambiguous notation entirely. Also hit the now-familiar
argument-order trap calling a same-file lemma (`gram_schmidt_take_step`) via
`rewrite (lemma Hproof)` — fixed by supplying `vs k` explicitly before the proof term.

**Honest scope**: closes the LENGTH half. Still needed to fully discharge
`RestrictSymmetricSubmatrix.v`'s `restrict_intertwine` hypothesis: instantiating this
with `vs :=` an actual basis of `kermx(u^\top)` (the dimension count is free per the
plan file, but an EXPLICIT basis list still needs producing from it) and the final
translation from "same span + same length + orthonormal" to the matrix identity
`B *m S = restrict B S *m B` itself. Not attempted here. Pure real linear algebra, no
`rocq-mathcomp-real-closed` dependency.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad GramSchmidtNoDrop.v`
(must be built after `GramSchmidtStep.v`, `GramSchmidtList.v`, `GramSchmidtConstruct.v`,
`GramSchmidtResidualCombination.v`, `GramSchmidtSpanPreservation.v`).

## GramSchmidtSubmxBridge.v (added 2026-08-23)

Fourteenth piece, same session — connects `GramSchmidtSpanPreservation.v`'s
`in_span`/`same_span` (seq-based, explicit-combination) to `mxalgebra.v`'s `submx`
(matrix-based row-space containment), the missing link needed to eventually state
"`gram_schmidt`'s output has the same row space as a reference subspace" in
`mxalgebra.v`'s own terms, which `RestrictSymmetricSubmatrix.v`'s `restrict_intertwine`
hypothesis is phrased in. `mul_row_mxof`: `D *m mxof vs = \sum_i D 0 i *: (vs`_i)` — a
row-matrix product against the stacked list is literally the linear combination
`in_span` already uses, packaged as a matrix instead of a `seq R` (the purely
mechanical fact that makes the rest trivial). `in_span_iff_submx`: the main theorem,
`in_span vs x <-> (x <= mxof vs)%MS`, via `submxP`'s own characterization. 0
`Admitted`, 2 `Qed`.

**Debugging notes**: (1) repeated the exact `first`/`last` goal-ordering mistake from
earlier sessions on THIS file's own first attempt — `rewrite (nth_map i); last by
rewrite size_enum_ord ltn_ord.` targeted the wrong goal again; caught and fixed to
`first`. (2) `size_enum_ord`/`nth_enum_ord` (both from `fintype.v`) needed care: the
LEMMA STATEMENT'S ordinal-bound argument (`n` in `nth_enum_ord`) turned out to be
IMPLICIT (inferred from context, unlike `n` in most of this project's own files, which
is always explicit from a `Section ... Variable n` closure) — supplying it explicitly
first shifted every later positional argument into the wrong slot, producing confusing
type errors ("term has type nat, expected Finite.sort..."). (3) `nth_enum_ord`'s
`:> nat` conclusion and the goal's own `\val (...)` display are propositionally but not
syntactically identical, so a direct `rewrite (nth_enum_ord ...)` failed to match even
once the arguments were right — the actual fix was a different, better-suited existing
lemma, `nth_ord_enum : nth i0 (enum 'I_n) i = i` (ordinal-level equality directly, no
`val_inj` detour needed at all).

**Honest scope**: this is the CONNECTIVE lemma only. Turning `same_span`/
`gram_schmidt_size_preserved` into an actual `mxalgebra.v` subspace EQUALITY for a
concrete `vs` (e.g. a basis of `kermx u^T`), and then into `restrict_intertwine`'s
hypothesis itself, is NOT attempted here. Pure real linear algebra, no
`rocq-mathcomp-real-closed` dependency.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad GramSchmidtSubmxBridge.v`
(must be built after `GramSchmidtStep.v`, `GramSchmidtList.v`,
`GramSchmidtSpanPreservation.v`, `GramSchmidtOrthonormalMatrix.v`).

## GramSchmidtSubspaceEq.v (added 2026-08-23)

Fifteenth piece, same session — lifts `GramSchmidtSubmxBridge.v`'s single-vector
bridge to whole LISTS: `same_span vs ws` translates into the genuine `mxalgebra.v`
subspace equality `(mxof vs == mxof ws)%MS` — the form `restrict_intertwine`'s
eventual derivation needs to actually reach for. `row_mxof`: extracting a row of the
stacked matrix gives back the original list element (`rowP`/`mxE`, mechanical).
`same_span_mxof_submx`: if everything `in_span vs` is also `in_span ws`, then
`(mxof vs <= mxof ws)%MS`, via `row_subP` (submx reduces to a per-row check) and
`row_sub` (a row is trivially in its OWN matrix's row space — so each `vs`_i` is
trivially `in_span vs`, hence by the hypothesis `in_span ws`, hence `<= mxof ws` via
`in_span_iff_submx`) — no elementary-basis-vector witness needed anywhere.
`same_span_mxof_eqmx`: both directions combined into mathcomp's own boolean subspace
equality. 0 `Admitted`, 3 `Qed`, **all three compiled clean on the first attempt** —
the payoff of the debugging lessons accumulated across the previous four files in this
thread (argument-order conventions, `first`/`last` goal ordering, implicit vs explicit
section-generalized arguments) finally paying off with zero iteration needed.

**Honest scope**: still an ABSTRACT bridge — applies to any `vs`/`ws` with
`same_span`, not yet the CONCRETE instance `RestrictSymmetricSubmatrix.v` needs
(`vs := gram_schmidt` of an explicit basis of `kermx u^T`, `ws :=` that same basis,
giving `(mxof (gram_schmidt vs) == mxof vs)%MS` via `GramSchmidtSpanPreservation.v`'s
`gram_schmidt_same_span`). Producing that concrete basis list, and the final step from
this subspace equality to `restrict_intertwine`'s actual hypothesis
(`B *m S = restrict B S *m B`), are not attempted here. Pure real linear algebra, no
`rocq-mathcomp-real-closed` dependency.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad GramSchmidtSubspaceEq.v`
(must be built after `GramSchmidtStep.v`, `GramSchmidtList.v`,
`GramSchmidtSpanPreservation.v`, `GramSchmidtOrthonormalMatrix.v`,
`GramSchmidtSubmxBridge.v`).

## OrthogonalComplementBasis.v (added 2026-08-23)

Sixteenth piece, same session — starts producing the ACTUAL explicit list every
earlier file in this thread needed a stand-in for: `n-1` vectors orthogonal to a given
nonzero `u`, by direct Gaussian-elimination construction (no `mxalgebra.v`
`kermx`/`row_base`). `e i`: the `i`-th standard basis row vector. `basis_expand`:
`x = \sum_j (x 0 j) *: (e j)` — general coordinate-expansion fact, reusable beyond
this file. `nonzero_has_nonzero_entry`: `u != 0` gives an explicit `k` with
`u 0 k != 0` (finite-domain contrapositive, no choice axiom). `dotv_e`: `dotv (e i) v
= v 0 i` — the standard basis pairs with `dotv` like a Kronecker delta. `vbasis u k`:
`[e (lift k j) - (u 0 (lift k j) / u 0 k) *: e k | j : 'I_n.-1]` — `n-1` vectors
indexed via `lift k` (mathcomp's standard bijection onto `'I_n \ {k}`), each a
standard basis vector at a non-`k` position with its `k`-th coordinate eliminated
against `u`'s constraint. `vbasis_orthogonal`/`vbasis_all_orthogonal`: every element
is orthogonal to `u` — direct algebra, the eliminated coordinate cancels exactly. 0
`Admitted`, 5 `Qed`.

**Debugging notes**: (1) `e`, being a named `Definition` wrapping `\matrix_`/`\row_`
notation rather than that notation appearing literally in the goal, needs an explicit
`/e` unfold before `mxE` can see through it — `rewrite mxE` alone silently does
nothing to an un-unfolded `e i` application. (2) two separate `i == j` vs `j == i`
orientation mismatches (`bigD1`'s residual side-condition uses one order, the goal's
own `\row_` term uses the other) needed `eq_sym` before `negbTE` could close them —
same root cause as several earlier files' `dotv_sym` needs, just showing up in a new
combinator (`bigD1`/`big1`) this time. (3) `(a/b)*b = a` (needed to cancel the
constructed vector's eliminated coordinate) is NOT `mulfK`'s exact shape (`mulfK` is
`(a*b)/b=a`, the other order) — closed instead via `-mulrA (mulVf Hk) mulr1`,
reassociating and cancelling `b^-1*b=1` directly rather than searching further for an
exact-match lemma name.

**Extended same day**: `vbasis_key_coord` (for `x` with `dotv x u = 0`, `x`'s `k`-th
coordinate is determined by the rest: `x 0 k = -(\sum_j x 0 (lift k j) * u 0 (lift k
j))/u 0 k`, via `bigD1_ord` — mathcomp's own sum-splitting lemma for an arbitrary
point `k`, which turned out to already exist in `fintype.v` under a name not checked
for on the first pass, so an earlier draft of this note claiming it needed a new
lemma was wrong) and `vbasis_basis_split` (`x = (x 0 k) *: e k + \sum_j (x 0 (lift k
j)) *: e (lift k j)`, via `basis_expand` + `bigD1_ord`).

**CLOSED IN FULL, same day**: `vbasis_spans_eq` (the algebraic payoff — for `x` with
`dotv x u = 0`, `x` IS the `vbasis` linear combination with coefficients `x 0 (lift
k j)`, via `sumrB`/`scaler_suml`/`mulr_suml` — pure bigop algebra, no `rowP`
coordinate comparison needed), `in_span_of_ord_sum` (the general reusable bridge
from an `'I_m`-indexed sum identity to `GramSchmidtSpanPreservation.v`'s `in_span`,
via the same `nth_map`/`nth_ord_enum` idiom `GramSchmidtSubmxBridge.v` established),
and `vbasis_spans` (the main theorem: `dotv x u = 0 -> in_span n (vbasis u k) x` —
`vbasis u k` spans the ENTIRE orthogonal complement, not just a subspace of it). 0
`Admitted`, 10 `Qed` total in the file.

**Debugging note worth keeping**: an earlier pass through this exact combination
looked for a long time like a reproducible Coq/mathcomp ENVIRONMENT bug — an
`apply: eq_bigr`-based derivation, once `Qed`-closed, appeared to corrupt the very
next vernacular command regardless of its content (even an unrelated `1 + 1 = 2`
dummy lemma), with the error "Cannot apply lemma eq_bigr" attributed to that
unrelated command. It was NOT an environment bug: a bigop's index bound (e.g. `size
[seq G j | j <- enum 'I_m]`) must be rewritten all the way down to a literal
matching form (`size_map` alone is not enough; `size_enum_ord` is also needed)
before `eq_bigr`/`apply:` can unify against it — otherwise `eq_bigr` fails, and
Coq's batch-mode error reporting, for reasons not fully understood, attributes that
failure to whatever command follows rather than to the failing line itself. Found by
writing the same lemma shape as a minimal, isolated, single-purpose helper
(`in_span_of_ord_sum`) instead of inline within a larger proof — everything closed
on the first subsequent attempt once the missing `size_enum_ord` step was added.
The broader lesson: when an error's reported location makes no sense (a working,
self-contained lemma "corrupting" an unrelated later one), suspect the location is
wrong before suspecting the toolchain. Pure real linear algebra, no
`rocq-mathcomp-real-closed` dependency.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad OrthogonalComplementBasis.v`
(must be built after `GramSchmidtStep.v`, `GramSchmidtList.v`, and
`GramSchmidtSpanPreservation.v`).

## RestrictSymmetricInstance.v (added 2026-08-24)

Seventeenth piece, same session — the final assembly. Every earlier file in this
Tier A-C thread is now closed; this one puts them together into what
`RestrictSymmetricSubmatrix.v`'s `restrict_intertwine` actually needed as a
hypothesis (`B *m S = restrict B S *m B`) for a genuine, explicit instance — not
left abstract, not a fresh theorem, the concrete case Tier C's plan was built for
from the start. `dotv_sum`: `dotv` is linear over an arbitrary finite combination
(`mulmx_suml`/`summxE`, generalizing `GramSchmidtStep.v`'s two-term
`dotv_linear_l`). `in_span_orthogonal`: if every element of a list is orthogonal to
`u`, so is any `in_span` combination. `mem_in_span`/`in_span_nth`: any element of a
list is trivially `in_span` of that list (Kronecker-delta witness). `orthogonal_
complement_invariant'`: reproves `OrthogonalComplementInvariant.v`'s fact inline
(avoiding a `dotv` name collision between that file's own local definition and
`GramSchmidtStep.v`'s). `eigenvector_complement_intertwine`: the main theorem — for
`S` symmetric, `u` a real eigenvector, `k` with `u 0 k != 0`, and `B := mxof n
(gram_schmidt n (vbasis n u k))`, genuinely `B *m S = restrict B S *m B`. Proof:
every row of `B` is orthogonal to `u` (via `same_span` back to `vbasis`, whose
elements are orthogonal to `u` by construction); by `orthogonal_complement_
invariant'`, so is that row times `S`; by `vbasis_spans` (span-COMPLETENESS) and
`same_span` forward, that product is `in_span` of `B`'s own rows again; by
`submxP`, some row-vector `y` gives `(row i B) *m S = y *m B`; and by `B`'s
orthonormality, `y *m B *m B^T *m B = y *m B` — so this holds for every row, hence
as a whole matrix via `row_matrixP`. 0 `Admitted`, 6 `Qed`.

**Debugging notes, several new lesson classes**: (1) a numeral-literal type-inference
ambiguity resurfaced (`= 1`/`= 0` without a type annotation defaulted to a spurious
`forall t : pzSemiRingType` quantifier instead of `R`) — fixed with explicit `(1:R)`/
`(0:R)`. (2) ordinal equality from `case: eqP` is a NAT-level fact
(`nat_of_ord i0 = nat_of_ord j`), not directly usable to `rewrite` an ORDINAL-typed
hypothesis (`j != i0`) — `rewrite`'s pattern matcher doesn't see through the
`nat_of_ord`/`val` coercion gap even though they're the same function; fixed via
`val_inj` to lift the nat equality back to an ordinal equality first. (3) `index`/
`index_mem`-based reasoning hit the SAME `order.v` notation-override issue as
`GramSchmidtNoDrop.v`, but this time neither `ltn` (function form) nor `%N`
(scope annotation) could bridge to `index_mem`'s own stored statement — sidestepped
entirely by using `nthP`'s existential instead of computing `index w vs` by hand.
(4) every lemma imported from a DIFFERENT file's section needs ALL of that lemma's
explicit arguments supplied (not just the hypothesis) — this project's running
pattern, hit repeatedly here (`in_span_orthogonal`, `orthogonal_complement_
invariant'`, `vbasis_spans`). (5) a `let B := ... in` goal-binder, once introduced
via `move=> B`, doesn't automatically get RE-FOLDED into further rewrites that
produce its unfolded value (e.g. from `submxP`'s witness) — `fold B.` re-folds it
explicitly. (6) `mulmxA`/`-mulmxA` without explicit arguments can grab the wrong
(outermost) association among several nested matrix products — supplying the three
matrices explicitly (`-(mulmxA y B B^T)`) pins the exact regrouping intended.

**This closes the LAST open hypothesis in `RestrictSymmetricSubmatrix.v`'s
`restrict_intertwine`**, for a genuine instance. What is still needed beyond this:
Tier D itself (the induction on `n`, recursing this whole construction on the
`(n-1)`-dimensional restricted operator `restrict B S`), and the final determinant
identity of Proposición 14(iv). Not attempted here. Pure real linear algebra, no
`rocq-mathcomp-real-closed` dependency.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad RestrictSymmetricInstance.v`
(from coq/theories_native/, must be built after `GramSchmidtStep.v`,
`GramSchmidtList.v`, `GramSchmidtConstruct.v`, `GramSchmidtSpanPreservation.v`,
`GramSchmidtOrthonormalMatrix.v`, `GramSchmidtSubmxBridge.v`,
`GramSchmidtSubspaceEq.v`, `OrthogonalComplementBasis.v`,
`RestrictSymmetricSubmatrix.v`).

## VbasisIndependent.v (added 2026-08-24, new session)

Opens Tier D. Closes the exact-length gap `GramSchmidtNoDrop.v`'s own header had
left open: `vbasis u k`'s elements form, restricted to their `lift k j` columns,
literally an identity submatrix (`vbasis_nth_coord`: the `j`-th vector read off
at column `lift k j'` is the Kronecker delta `(j==j')%:R`), so a linear
combination of a prefix can never reproduce a later element — `vbasis_indep_list`
(`indep_list`, `GramSchmidtNoDrop.v`'s order-respecting notion), no rank
argument. Combined with `gram_schmidt_size_preserved`: `gram_schmidt (vbasis u
k)` has EXACTLY `n-1` elements (`vbasis_gram_schmidt_size`), not just `<= n-1` —
the fact `RealSpectralOneStep.v`'s induction step needs to type at all. 0
`Admitted`, 4 `Qed`.

**New debugging-lesson classes**: (1) `nth`/`size` on the "colon" image-notation
form `[seq F i | i : T]` (used by `vbasis`'s own definition) does NOT unfold the
same way as the "arrow" form `[seq F i | i <- enum T]` this project had used
everywhere else (`in_span_of_ord_sum`, etc.) — the colon form desugars through
`image`/`image_mem`/`enum_mem`, so `size_map`/`size_enum_ord`/`nth_map`/
`nth_ord_enum` silently fail to match; the right lemmas are `size_image`/
`card_ord` (for size) and `nth_image`/`enum_val_ord`/`cast_ordKV` (for `nth`,
via an explicit `cast_ord` between `'I_n` and `'I_(card A)`). (2) `ltn`/`leq`
used as bare function application (`ltn m n`) elaborates through an extra
`PredOfSimpl.coerce`/`SimplRel` wrapper (`ltn := SimplRel (fun m => leq
m.+1)`) that does NOT syntactically match library lemmas (`ltnn`, etc.) stated
via the `<`/`<=` NOTATION, which desugars straight to `leq` with no wrapper —
`rewrite ltnn` silently fails ("does not match any subterm") against a
bare-`ltn`-shaped hypothesis even though the two sides are fully convertible.
Fix: re-ascribe the fact to the notation-free `leq`-shaped type via a `have H :
leq a.+1 b := <bare-ltn-term>.` (`:=` ascription checks by full conversion, not
syntactic pattern matching), then `rewrite ltnn` on `H` works. This is a
DIFFERENT bug from the established `order.v`-shadowing lesson (bare `<`/`<=`
resolving to `Order.lt`/`Order.le`) — that one is about which relation gets
PARSED; this one is about which TERM SHAPE a correctly-parsed `ltn`/`leq`
application produces, and it bites even with no `order.v` notation clash in
sight. (3) rewriting a derived nat-inequality fact whose bound term (`size (take
k0 vs)`) is ALSO used, unreduced, as another in-scope variable's own dependent
type index triggers a "Dependent type error" from `ssrmatching` even on a
freshly-stated goal (not just an existing hypothesis) — sidestepped via
`eq_ind` (plain term-level transport) instead of any `rewrite` variant.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad VbasisIndependent.v`
(must be built after `GramSchmidtStep.v`, `GramSchmidtList.v`,
`GramSchmidtConstruct.v`, `GramSchmidtResidualCombination.v`,
`GramSchmidtSpanPreservation.v`, `GramSchmidtNoDrop.v`,
`OrthogonalComplementBasis.v`).

## RealSpectralOneStep.v (added 2026-08-24, new session)

Nineteenth piece — the first full step of the real spectral theorem's standard
induction, for arbitrary dimension. For ANY symmetric `S : 'M[R]_n.+1`, an
EXPLICIT orthogonal matrix `Bfull` (built by a single `\matrix_(i < n.+1, l <
n.+1)` case split on `unlift ord0 i` — row `ord0` is the normalized peeled
eigenvector `u_hat`, row `lift ord0 j` is the `j`-th row of the Tier C basis
`Bn`) such that `Bfull *m S *m Bfull^T` is, entry by entry, `a0` at `(0,0)`,
`0` off that row/column, and `restrict B S` (Tier C, unconditional now that
`VbasisIndependent.v` fixes its exact size) in the remaining `n x n` block —
"peel one real eigenvector, restrict to the orthogonal complement" made fully
explicit and machine-checked, not a numeric instance. `real_spectral_one_step`
(the final wrapper) needs only `S` and `S^T = S` — `u`, `a0`, `k` are found
internally via `RealEigenvectorExists.v`/`OrthogonalComplementBasis.v`. 0
`Admitted`, 13 `Qed`.

**Proof strategy, avoiding `castmx` arithmetic almost entirely**: stated for
`S : 'M[R]_n.+1` (successor-shaped), not generic `n` with `0 < n`, so
`(n.+1).-1` reduces to `n` BY COMPUTATION and `Bfull` needs no `col_mx`/`row_mx`
block-stacking (which would need `1 + n = n.+1` casts throughout). The one
unavoidable cast — `size (gram_schmidt (vbasis u k))` to the literal `n`
`VbasisIndependent.v` proves it equals — is applied once, handled by two small
generic helpers (`castmx_row_mulmx`, `castmx_col_mulmx`: casting commutes with
`mulmx` on one side; `castmx_mulmx_share`: casting the SAME shared dimension on
both factors of a product cancels entirely, via `reindex_onto` along the
bijection `cast_ord`) rather than a general `castmx`-algebra library. Rather
than computing `Bfull *m S *m Bfull^T` entry-by-entry via `dotv` case splits,
the proof first shows the intertwining identity `Bfull *m S = D *m Bfull` for
an explicitly block-shaped `D` (`Bfull_S_eq`, via `big_ord_recl` splitting
every sum into its `ord0` term plus the rest — the standard mathcomp idiom for
peeling one row off an `'I_n.+1`-indexed sum); then `Bfull *m S *m Bfull^T = D`
follows at once from `Bfull`'s own orthogonality (`Bfull_orthogonal`).

**Debugging notes**: two proofs of `castmx`-composed nat equalities that are
PROPOSITIONALLY but not SYNTACTICALLY the same (`etrans ws_size erefl` vs.
`ws_size` — the first reduces by `iota` since its second `etrans` argument is
literally `erefl`, the second does not, since its second argument is an
opaque proof term) needed a generic `cast_ord_pi` helper (`eq_irrelevance` on
nat, an `eqType`, then `rewrite` the now-unified proof) rather than trying to
name the exact composed proof term by hand. `reindex_onto`'s cancellation
hypothesis must be supplied as a direct function argument
(`reindex_onto h h' (fun j _ => cast_ordK ws_size j)`), not left for `rewrite`
to spin off as a separate goal via `; last first.` — the latter attaches the
tactic to the wrong subgoal silently.

**Still open**: the recursion itself (repeat this step on `restrict B S`,
dimension `n`, down to `0`, to assemble the full orthonormal eigenbasis) and
the final determinant identity of Proposición 14(iv). Neither attempted here.
Pure real linear algebra, no `rocq-mathcomp-real-closed` dependency.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad RealSpectralOneStep.v`
(must be built after all of Tier A-C plus `VbasisIndependent.v`,
`RealEigenvectorExists.v`, and `RestrictSymmetricInstance.v`).

## RealSpectralInduction.v (added 2026-08-24, same session — Tier D closed in full)

Twentieth piece. Repeats `RealSpectralOneStep.v`'s single step by STRUCTURAL
induction on `n` (not course-of-values — restricting drops the dimension by
exactly one, thanks to `VbasisIndependent.v`'s exact-length fact, so Coq's own
structural recursor suffices) to give the classical real spectral theorem,
unconditionally: for ANY symmetric `S : 'M[R]_n`, an explicit orthogonal `B`
and eigenvalue row `Dg` with `B *m S *m B^T = diag_mx Dg`. 0 `Admitted`, 3
`Qed` (two are small reusable generic helpers; the third is the theorem
itself).

`dotv_row_mul`: `dotv (row p M) (row p' M) = (M *m M^T) p p'` — used
repeatedly instead of re-deriving the same row/mulmx-entry unfolding by hand
at every orthogonality check. `row_scale_comb`: `row j (A *m B) = \sum_k A j
k *: row k B` — lets "row of a product, as a combination of the other
factor's rows" be stated and combined at the MATRIX level (`mulmxA`,
linearity of `*m`) instead of by hand at the entrywise/bigop level, both for
orthogonality checks and for the intertwining identity.

`real_spectral_theorem`: base case `n = 0` trivial (`'I_0` empty, so
`matrixP`'s condition is vacuous; `B := 1%:M`, `Dg := 0`). Inductive case
`n = m.+1`: `real_spectral_one_step` gives `Bf`, `a0`, `Br` (dimension `m`,
symmetric — its own symmetry now exported from `RealSpectralOneStep.v`'s
wrapper via `restrict_sym`); the inductive hypothesis applied to `Br` gives
`Cm`, `Dm`. `BfLift` is the `m x (m+1)` submatrix of `Bf`'s rows other than
`ord0`; `Bnew` keeps `Bf`'s row `ord0` and replaces the rest by `Cm *m
BfLift` — geometrically, further rotate the already-orthogonal complement
basis by the inner diagonalization `Cm` found for `Br`. Two matrix identities
carry the whole proof: (1) `BfLift *m BfLift^T = 1` (a restriction of `Bf`'s
own already-known orthogonality) makes `Bnew` orthogonal; (2) `BfLift *m S =
Br *m BfLift` (the SAME intertwining strategy `RealSpectralOneStep.v` used
one level down, via `Bf *m S = Dfull *m Bf` turned around using `Bf^T *m Bf
= 1` — `mulmx1C` — and read off row by row with `big_ord_recl`) makes every
row of `Bnew` a genuine eigenvector of `S` (`HeigenRow`: `a0` for row `ord0`,
the matching entry of `Dm` for the rest — because `Cm` orthogonally
diagonalizing `Br` means `Cm`'s OWN rows are `Br`'s eigenvectors,
`HCmRowEigen`), which gives `Bnew *m S = diag_mx Dg *m Bnew` directly (row by
row, no entrywise bigop case-split needed) and `Bnew *m S *m Bnew^T =
diag_mx Dg` follows at once from `Bnew`'s own orthogonality.

**New debugging-lesson classes**: (1) `rewrite !mxE` on a goal mixing `row i
M` (row access) with a `pose`d matrix `M`'s OWN `\matrix_` definition can
over-eagerly unfold `M`'s internals before simplifying the OUTER `row` layer
that was actually the target, leaving mismatched terms ("No applicable
tactic" / "does not match any subterm") — fixed by peeling one `row`-of-a-
product layer at a time with the directed pair `-row_mul`/`row_mul`, or with
the explicit term `esym (row_mul _ _ _)` whenever `rewrite row_mul` finds a
second, unintended matching occurrence elsewhere in the same goal (this
happens often: a term like `row j (Cm *m BfLift) *m S` has row_mul-shaped
subterms on BOTH sides of a stated equality, and plain `rewrite row_mul`
picks whichever occurs first, not necessarily the intended one). (2) an
unannotated `0` in `(row p M *m S) 0 l` elaborated to the generic ring-zero
coerced into an ordinal, not `ord0` — the established numeral-ambiguity class
from earlier files, but triggered here by a `have ->`'s own bidirectional
elaboration rather than a bare missing type annotation; fixed by writing
`ord0` explicitly. (3) `scalemxAl : a *: (A *m B) = (a *: A) *m B` — the
OPPOSITE association from what the name suggests at a glance (it's "scalar
commutes to the LEFT factor", not "scalar distributes across the product").
(4) `mulmx1C`'s only explicit argument is the hypothesis itself — the
dimension and both matrices are implicit, inferred from it — so passing the
dimension positionally (`mulmx1C n.+1 Bf Bf^T HBf`) fails with a confusing
"term has type nat, expected a proof" error, since it lands in the hypothesis
slot; the fix is simply `mulmx1C HBf`.

**This closes Tier D of the plan file in full**: the classical real spectral
theorem, for arbitrary dimension, no hypothesis beyond symmetry. What
Proposición 14(iv) still needs beyond this: the final determinant identity
`det J = det S_J · Π_k(1+μ_k^2)`, and assembling `real_spectral_theorem`
applied to `S_J` (which also needs `S_J` positive-definite, to take square
roots of its eigenvalues and build `S_J^{-1/2}`) with
`AntisymmetricPurelyImaginary.v` (already closed) for `B := S_J^{-1/2} A
S_J^{-1/2}`. Neither attempted here. Pure real linear algebra, no
`rocq-mathcomp-real-closed` dependency.

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad RealSpectralInduction.v`
(must be built after all of Tier A-C plus `VbasisIndependent.v`,
`RealEigenvectorExists.v`, `RestrictSymmetricInstance.v`, and
`RealSpectralOneStep.v`).

## PositiveDefiniteInverseSqrt.v (added 2026-08-24, same session)

Twenty-first piece, built directly on `RealSpectralInduction.v`'s freshly
closed `real_spectral_theorem`. Given `S` symmetric with a `B`/`Dg` from that
theorem AND positive-definiteness (`forall x, x != 0 -> 0 < dotv n (x *m S)
x`), constructs the real symmetric inverse square root Proposición 14(iv)
needs: `Sinvhalf := B^T *m diag_mx (1/sqrt Dg) *m B`, with
`Sinvhalf_sqr_S : Sinvhalf *m Sinvhalf *m S = 1%:M` — a genuine two-sided
inverse, not merely a matrix named that. 0 `Admitted`, 10 `Qed`.

`eigenvalues_pos`: the spectral payoff of positive-definiteness — every entry
of `Dg` is strictly positive. Proof: `row i B` is a unit vector (`B`
orthogonal — `dotv_rowB`/`HrowB_unit`), and positive-definiteness applied to
it, transported through the intertwining identity `B *m S = diag_mx Dg *m B`
(re-derived here for `B` itself, same strategy `RealSpectralOneStep.v`/
`RealSpectralInduction.v` already used), reads off exactly `Dg 0 i`.
`sqrtDginv`: `1/sqrt(Dg 0 i)` entrywise, well-defined precisely because
`eigenvalues_pos` makes every square root nonzero. `Sinvhalf_sym`:
`Sinvhalf^T = Sinvhalf` — pure transpose algebra (`diag_mx` is always
symmetric, `tr_diag_mx`). `HS_eq`: `S = B^T *m diag_mx Dg *m B` — the reverse
of the spectral theorem's own conjugation identity, via `B^T *m B = 1%:M`
(`mulmx1C`). `HDD`/`HDD2`: the diagonal collapses `diag_mx sqrtDginv *m
diag_mx sqrtDginv = diag_mx (1/Dg)` (`mulmx_diag` plus `(sqrt d)^-1 *
(sqrt d)^-1 = d^-1` for `d > 0`, `sqr_sqrtr`) and `diag_mx (1/Dg) *m diag_mx
Dg = 1%:M`. `Sinvhalf_sqr_S`: assembles all of the above — expand both
`Sinvhalf` factors, cancel the two inner `B *m B^T = 1%:M` occurrences via
`HBBT`, collapse the diagonal product via `HDD`, substitute `HS_eq`, cancel
the remaining diagonal product via `HDD2`, cancel the outer `B^T *m B =
1%:M` via `HBTB`.

Pure real linear algebra, no complex numbers — no `rocq-mathcomp-real-closed`
dependency (unlike the generalized-eigenvalue wrapper this sets up for).

REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad PositiveDefiniteInverseSqrt.v`
(must be built after all of Tier A-C plus `VbasisIndependent.v`,
`RealEigenvectorExists.v`, `RestrictSymmetricInstance.v`,
`RealSpectralOneStep.v`, and `RealSpectralInduction.v`).

## GeneralizedEigenvalueMetric.v (added 2026-08-24, same session)

Twenty-second piece, closing the ACTUAL `+-i*mu_k` claim Proposición 14(iv)
uses — not just the auxiliary ordinary eigenvalue problem
`AntisymmetricPurelyImaginary.v` already had closed for
`S^{-1/2}*A*S^{-1/2}`, but the genuine GENERALIZED eigenvalue problem `w *m A
= a *: (w *m S)` for `A` antisymmetric and `S` symmetric positive-definite —
"eigenvalues of A in the S-metric", the paper's own phrase. Main theorem:
`generalized_eigenvector_purely_imaginary`. 0 `Admitted`, 5 `Qed`.

Strategy: reduce to the already-closed ordinary case by conjugation, then
transport the solution back. `Si := Sinvhalf n B Dg`
(`PositiveDefiniteInverseSqrt.v`) is real symmetric; `Ap := Si *m A *m Si` is
genuinely antisymmetric (`Ap_antisym`, pure transpose algebra from `Si`
symmetric and `A` antisymmetric). Embedding into `C := R[i]`,
`eigenvalue_closed` gives SOME complex eigenpair for `Ap`'s
complexification (free existence, any square matrix over an algebraically
closed field); `AntisymmetricPurelyImaginary.v`'s own theorem, applied to
that pair, gives the eigenvalue is purely imaginary, `a = i*mu` (real/
imaginary-part extraction via `eq_complex`, same style as
`RealEigenvectorExists.v`). Transport the eigenvector `v` of `Ap` back to `w
:= v *m Sic` (complexified `Si`): the key identity making this work is
`Sinvhalf_sqr_S` complexified (`Sic_sqr_Sc : Sic *m Sic *m Sc = 1%:M`), used
TWICE — once to turn `v *m Sic *m Ac *m Sic = a *: v` (the unfolded
`v *m Apc = a *: v`) into exactly `w *m Ac = a *: (w *m Sc)`, and once (by
contradiction) to show `w != 0` follows from `v != 0` (if `w` were `0`,
`v = v *m (Sic *m Sic *m Sc) = w *m (Sic *m Sc) = 0`).

**Debugging notes**: `map_mxM` and similar lemmas with implicit dimension
arguments sometimes need those made EXPLICIT via full application
(`map_mxM (real_complex R) (Si *m A) Si`) rather than bare `rewrite
map_mxM`, when the same lemma could match at more than one nesting level in
a chained product — `rewrite` then picks an unintended occurrence.
Extracting "is this complex number purely imaginary" from `a + a^* = 0`
(`a := Complex x y`) needs `eq_complex` unfolded to the real-coordinate
equation `x + x == 0` first, then `-mulr2n mulrn_eq0` to actually conclude
`x = 0` — `ring`/`field` don't fire on this shape directly. Building the
explicit witness `Complex 0 y = 'i * (real_complex R y)` needs `eq_complex`'s
two `Re`/`Im` component goals discharged separately by hand
(`mul0r`/`mul1r`/`subr0`/`add0r`) — `ring` has no ring structure registered
over `complex.type`'s raw carrier at this point in the proof.

**This closes the last foundational block Proposición 14(iv) needs for the
real generalized eigenvalue problem.** What remains: only the final
determinant identity `det J = det S_J * Π_k(1+mu_k^2)` itself — assembling
everything into that one algebraic substitution. This is now the last piece.

REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq],
with [rocq-mathcomp-real-closed] installed. Does NOT compile under
[coq/check.sh] (jsCoq/WASM bundle).

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad GeneralizedEigenvalueMetric.v`
(must be built after all of Tier A-C plus `VbasisIndependent.v`,
`RealEigenvectorExists.v`, `RestrictSymmetricInstance.v`,
`RealSpectralOneStep.v`, `RealSpectralInduction.v`,
`PositiveDefiniteInverseSqrt.v`, and `AntisymmetricPurelyImaginary.v`).

Also adds `proposicion14iv_determinant_identity` (see
`AntisymmetricDeterminantIdentity.v` below, on which this file additionally
depends): the one-line final assembly of `det_S_congruent`
(`PositiveDefiniteInverseSqrt.v`) with `antisym_det_one_plus`
(`AntisymmetricDeterminantIdentity.v`) applied to `Ap` (antisymmetric via
`Ap_antisym`, above) — `det(S+A) = det S * Π_k(1+mu_k^2)`, exactly
Proposición 14(iv) as stated in the paper, no hypothesis left open.

## AntisymmetricDeterminantIdentity.v (added 2026-08-24, same session — the actual hard part)

Twenty-third piece, and the one that turned out to be genuinely new
mathematics rather than assembly. `AntisymmetricPurelyImaginary.v` (closed
2026-08-22) only gives that each INDIVIDUAL eigenvalue of a real
antisymmetric matrix is purely imaginary. The determinant identity
`det(1+A) = Π_k(1+mu_k^2)` needs the FULL characteristic polynomial's root
MULTISET (with multiplicity) to pair up as `±i*mu_k` (at most one unpaired
zero) — a strictly stronger structural fact, with no ready-made mathcomp
lemma. 0 `Admitted`, 13 `Qed`.

`map_horner_char_poly_mx`/`horner_char_poly`: a small generic bridge this
project didn't have before — `(char_poly M).[c] = det(c*I - M)`. Proof:
`char_poly_mx M`'s entries are literally `X *+ (i==j) - (M i j)%:P`;
evaluating each at `c` via the ring-homomorphism `horner_eval c`, and using
that `det` commutes with any ring hom (`det_map_mx`), gives exactly
`c*I - M`.

`prod_const_C`: `Π_(z<-s) x = x^(size s)`, a two-line induction, needed to
factor `(-1)^n` out of `Π_(z<-r)(-1-z)`.

`cancel2_perm`: `perm_eq (x::y::s) (y::x::t) -> perm_eq s t` — cancelling a
swapped pair of elements from both sides of a `perm_eq`. Built from
`perm_catCA` (a 2-element swap is itself a valid permutation) plus
`perm_cons` (which cancels one matching HEAD element at a time — note
`perm_sym`/`symmetric` in this mathcomp version is a BOOLEAN equality
`perm_eq x y = perm_eq y x`, not an implication, so getting `perm_eq b a`
from `H : perm_eq a b` needs `move: H; rewrite perm_sym` — not `perm_sym H`
directly, which mis-elaborates by feeding `H` into the wrong argument slot).

`neg_self0`: `z = -z -> z = 0` — `2z=0` and `2≠0` in characteristic zero.

`purely_imag_witness`/`one_sub_sqr_imag`: extracting a real witness `mu`
from `z + z^* = 0` (same style as `RealEigenvectorExists.v`/
`GeneralizedEigenvalueMetric.v`), and `1 - (i*mu)^2 = (1+mu^2)%:C`.

`prod_one_plus_pairs`: THE new combinatorial theorem. For any list `r` of
complex numbers, each purely imaginary and closed under negation as a
MULTISET (`perm_eq r [seq -z | z <- r]`), there is a real list `ms` with
`Π_(z<-r)(1+z) = (Π_(m<-ms)(1+m^2))%:C`. Proof: strong induction on
`size r` via `ltn_ind`. Nonempty `z0::r1`: since the multiset is
negation-closed, `z0` itself lands in the negated multiset, giving two
cases — (a) `z0 = -z0` (so `z0=0`): drop it, recurse, contributes `1`;
(b) `w := -z0 ∈ r1`: remove `w` via `rem`/`perm_to_rem`, giving `r2`
(`size r1 - 1`); a chain of `perm_eq` manipulations (matching `z0::w::r2`
against `w::z0::[seq-z|z<-r2]`, both derived from the hypothesis on
`z0::r1`) plus `cancel2_perm` shows `r2` is ALSO negation-closed, letting
the induction recurse (two shorter each time). Multiply by
`(1+z0)(1+w) = (1+z0)(1-z0) = 1-z0^2 = 1+mu^2` and prepend `mu` to `ms`.

`Ac2`/`char_poly_self_conj2`: the complexification, and the fact its own
characteristic polynomial is self-conjugate — it's literally the image,
under the real embedding, of the REAL polynomial `char_poly A`
(`map_char_poly`), and `conjc` fixes every real-embedded coefficient
(`conjc_real`).

`char_poly_normal_form`: `char_poly Ac2` factors as an explicit product
over its own root list `r`, via `closed_field_poly_normal` (full root list
with multiplicity, over an algebraically closed field) plus monicity
(`char_poly_monic`) to discard the leading-coefficient scalar.

`root_purely_imaginary`: every element of that root list, being (by
`eigenvalue_root_char`) an eigenvalue of `Ac2`, is purely imaginary —
directly reusing `AntisymmetricPurelyImaginary.v`'s theorem, the one place
this file leans on the earlier session's individual-eigenvalue result
rather than re-deriving it.

`root_list_conj_invariant`: the root list, conjugated entrywise, equals
itself AS A MULTISET (`perm_eq [seq z^* | z<-r] r`) — mathcomp's own
`prod_XsubC_eq` (equal products of monic linear factors force their root
lists to be permutations of each other — unique factorization) applied to
`char_poly_self_conj2`, after converting the polynomial identity from
"map_poly of a product" to "product over a mapped list" via `big_map`/
`map_prod_XsubC`.

`antisym_det_one_plus`: the main theorem, assembling everything. Combine
`root_purely_imaginary` with `root_list_conj_invariant` (conjugation
becomes negation, since every root is purely imaginary) to get
`prod_one_plus_pairs`'s exact hypotheses; extract `ms`. Relate
`Π_(z<-r)(1+z)` to `det(1%:M+Ac2)` by evaluating the factored `char_poly
Ac2` at `X=-1` two ways — as `Π(-1-z) = (-1)^n·Π(1+z)` (`prod_const_C` plus
factoring `-1` out of each term) and as `det((-1)%:M-Ac2) = (-1)^n·det(1%:M+Ac2)`
(`horner_char_poly` plus `detZ`) — cancel the common nonzero `(-1)^n`
(`mulfI`), then transport the resulting complex equation back down to a
REAL equation via `det_map_mx` (det commutes with the embedding) and
injectivity of `real_complex` (its own definitional unfolding, a one-line
`case`).

**This closes Proposición 14(iv) in full.** Pure algebra plus mathcomp's
own polynomial/complex-field machinery — needs `rocq-mathcomp-real-closed`
(same as `AntisymmetricPurelyImaginary.v`).

REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq],
with [rocq-mathcomp-real-closed] installed. Does NOT compile under
[coq/check.sh] (jsCoq/WASM bundle).

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad AntisymmetricDeterminantIdentity.v`
(must be built after `AntisymmetricPurelyImaginary.v`).

## OperatorMonotoneFromSpectral.v (added 2026-08-27)

Reuses `RealSpectralInduction.v`'s `real_spectral_theorem` (built for
Proposición 14(iv), an unrelated problem) for a second, independent purpose:
`OperatorNormAttention.v`'s `hessian_smooth`/`hessian_qform_le` only give a
Rayleigh (quadratic-form) bound on the satiated-branch Hessian, `0 <= dotp x
(Hess x) <= L * nsq x`. Baillon-Haddad cocoercivity (the imported hypothesis
`cocoercive_gradient` in `coq/theories/BaillonHaddadSatiatedConvergence.v`,
Observación 11's `c<0` branch) needs the STRONGER cross-term bound `nsq(Hess
x) <= L * dotp x (Hess x)` — for a general symmetric matrix this is
essentially the spectral theorem (`t^2 <= L*t` for `t` in `[0,L]`, applied
eigenvalue by eigenvalue).

`qform_sq_le_qform`: the general lemma, proved by diagonalizing via
`real_spectral_theorem` (`A = B^T *m diag_mx Dg *m B`), reading off `0 <= Dg
0 i <= L` at each eigenvector `B^T *m delta_mx i 0`, then summing the
elementary scalar fact `t^2 <= L*t` termwise in the eigenbasis. Pure
instantiation of an already-proven theorem — no new spectral machinery.
0 `Admitted`.

**HONEST SCOPE, found via the 2026-08-27 "full project research" audit
(see `sources/observacion11-cocoercividad-desde-hessiano-2026-08-27.md`)**:
this is the general operator-theoretic fact only, NOT yet specialized to the
concrete attention Hessian `Hess`, NOT yet ported to WASM `Coq.Reals`, and
NOT yet assembled with `JacobianSegmentIntegralBound.v`'s segment-integral
technique into a full proof of `cocoercive_gradient`/`monotone_gradient`.
Those three steps are the next session's concrete, well-scoped follow-up —
the sources doc lays out the exact chain (§2, "Pista B").

REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq] (no
extra dependency beyond what `OperatorNormAttention.v`/`RealSpectralInduction.v`
already need — no `rocq-mathcomp-real-closed`, no complex numbers). Does NOT
compile under [coq/check.sh] (jsCoq/WASM bundle).

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad OperatorMonotoneFromSpectral.v`
(must be built after `OperatorNormAttention.v` and `RealSpectralInduction.v`
and their own dependency chains).

## HessianOperatorMonotone.v (added 2026-08-27)

Specializes `OperatorMonotoneFromSpectral.v`'s generic `qform_sq_le_qform` to
the concrete satiated-branch Hessian `Hess` (`OperatorNormAttention.v`).
`hessian_smooth`/`hessian_qform_le` only give the Rayleigh bound `0 <= dotp x
(Hess x) <= L*nsq x`; this file adds `Hess_sym` (symmetry, by conjugation +
`CCov` symmetric since its two covariance families coincide), `Hess_psd`
(pointwise PSD, directly from `hess_qform`'s sum-of-squares form), and
assembles `hess_cross_term_le`: the STRONGER pointwise cross-term bound
`nsq(Hess x) <= L*dotp x(Hess x)` that Baillon-Haddad cocoercivity actually
needs. 0 `Admitted`, native `coqc` clean.

**Honest scope**: still a single-point (pointwise) bound, native mathcomp
only. NOT yet ported to WASM `Coq.Reals`, and NOT yet assembled with the
segment-integral step into the full two-point cocoercivity conclusion — see
`sources/observacion11-cocoercividad-desde-hessiano-2026-08-27.md`, Pista B,
for the exact remaining chain.

REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

Verify: `cd coq/theories_native && eval $(opam env --switch=libertad-coq) && coqc -R . Libertad HessianOperatorMonotone.v`
(must be built after `OperatorNormAttention.v` and `OperatorMonotoneFromSpectral.v`).
