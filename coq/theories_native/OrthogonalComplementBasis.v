(** * An explicit basis of the orthogonal complement of a nonzero vector

    Tier C, same session (2026-08-23). Every earlier file in this Tier A-C thread
    (`GramSchmidtSpanPreservation.v`, `GramSchmidtSubspaceEq.v`, ...) works with an
    ARBITRARY list `vs`. To actually apply any of it to `RestrictSymmetricSubmatrix.v`'s
    `restrict_intertwine`, an ACTUAL list is needed: `n-1` vectors that (a) are all
    orthogonal to a given nonzero `u`, and (b) together span its ENTIRE orthogonal
    complement (not just some subspace of it -- span containment alone isn't enough,
    equality is needed for `OrthogonalComplementInvariant.v`'s `S`-invariance to
    transfer). This file builds that list by direct construction (Gaussian
    elimination against a nonzero coordinate of `u`), not via `mxalgebra.v`'s
    `kermx`/`row_base`.

    [e i]: the `i`-th standard basis row vector.

    [basis_expand]: `x = \sum_j (x 0 j) *: (e j)` -- any vector is its own coordinate
    expansion in the standard basis (a general, reusable fact, not specific to this
    file's construction).

    [nonzero_has_nonzero_entry]: `u != 0` gives an explicit `k` with `u 0 k != 0` --
    finite-domain contrapositive reasoning, no choice axiom needed (`'I_n` is a
    decidable finite type).

    [dotv_e]: `dotv (e i) v = v 0 i` -- the standard basis pairs with `dotv` exactly
    like the Kronecker delta.

    [vbasis u k]: for `k` with `u 0 k != 0`, the list `[e (lift k j) - (u 0 (lift k
    j) / u 0 k) *: e k | j : 'I_n.-1]` -- `n-1` vectors indexed by `'I_n.-1` via
    `lift k` (the standard mathcomp bijection onto `'I_n \ {k}`), each the standard
    basis vector at a non-`k` position with its `k`-th coordinate eliminated against
    `u`'s constraint (`dotv x u = 0`).

    [vbasis_orthogonal]: every element of `vbasis u k` is orthogonal to `u` --
    direct algebra via `dotv_linear_l`/`dotv_e`, cancelling the eliminated
    coordinate exactly.

    [vbasis_key_coord]: for `x` with `dotv x u = 0`, `x`'s `k`-th coordinate is
    determined by the others: `x 0 k = - (\sum_j x 0 (lift k j) * u 0 (lift k j)) /
    u 0 k` -- found via `bigD1_ord` (mathcomp's own lemma for splitting a sum over
    `'I_n` at an arbitrary point `k`, reindexing the rest via `lift k`; this was the
    sum-splitting tool the header below used to say was missing -- it already
    existed in `fintype.v`, just not under a name this file's author had checked
    for yet) applied to `dotv x u = 0`'s own coordinate sum.

    [vbasis_basis_split]: `x = (x 0 k) *: e k + \sum_j (x 0 (lift k j)) *: e (lift
    k j)` -- `basis_expand` combined with the same `bigD1_ord` split, isolating the
    `k`-th term of `x`'s own coordinate expansion.

    [vbasis_spans_eq]: the algebraic payoff -- for `x` with `dotv x u = 0`,
    `x = \sum_j (x 0 (lift k j)) *: (e (lift k j) - (u 0 (lift k j) / u 0 k) *: e
    k)`, i.e. `x` IS the `vbasis` linear combination with coefficients `x 0 (lift k
    j)`. Substitutes [vbasis_key_coord] into [vbasis_basis_split] and regroups via
    `sumrB`/`scaler_suml`/`mulr_suml` (splitting a sum of vector differences,
    factoring a fixed vector out of a scalar-weighted sum, factoring a fixed scalar
    out of a sum, respectively) -- pure bigop algebra, no coordinate-by-coordinate
    `rowP` comparison needed at all.

    [in_span_of_ord_sum]: the general reusable bridge from an `'I_m`-indexed sum
    identity to [GramSchmidtSpanPreservation.v]'s `in_span` (which is itself indexed
    by `'I_(size vs)` for an explicit list `vs` built via `[seq G j | j <- enum
    'I_m]`) -- via `nth_map`/`nth_ord_enum`, the same index-conversion idiom
    `GramSchmidtSubmxBridge.v` established.

    [vbasis_spans]: the main theorem -- `dotv x u = 0 -> in_span n (vbasis u k) x`.
    `vbasis u k` spans the ENTIRE orthogonal complement of `u`, not just a subspace
    of it. Combined with [vbasis_all_orthogonal] (every element IS in the
    complement) and `GramSchmidtConstruct.v`'s `gram_schmidt_orthonormal`
    (orthonormalizing `vbasis u k` stays orthonormal, unconditionally), this gives
    everything `RestrictSymmetricSubmatrix.v`'s `restrict_intertwine` needs an
    actual instance of, not just an abstract hypothesis.

    **Debugging note worth keeping**: an earlier pass through this exact
    combination hit what looked for a long time like a reproducible Coq/mathcomp
    ENVIRONMENT bug -- an `apply: eq_bigr`-based derivation, once `Qed`-closed,
    appeared to corrupt the very next vernacular command regardless of its content
    (even an unrelated `1 + 1 = 2` dummy lemma), with the error "Cannot apply lemma
    eq_bigr" attributed to that unrelated command. It was NOT an environment bug: a
    bigop's INDEX BOUND (e.g. `size [seq G j | j <- enum 'I_m]`) must be rewritten
    all the way down to a literal matching form (`size_map` alone is not enough;
    `size_enum_ord` is also needed) before `eq_bigr`/`apply:` can unify a goal
    against it -- otherwise `eq_bigr` fails to apply, and Coq's batch-mode error
    reporting, for reasons not fully understood, attributes that failure to
    whatever command follows rather than to the failing line itself. Once the
    missing `size_enum_ord` step was found (by writing the SAME lemma shape as a
    minimal, isolated, single-purpose helper -- `in_span_of_ord_sum` -- rather than
    inline within a larger proof), everything closed on the first subsequent
    attempt. The broader lesson: when an error's reported LOCATION makes no sense
    (a working, self-contained lemma "corrupting" an unrelated later one), suspect
    the location is wrong before suspecting the toolchain -- isolate the smallest
    reproducible unit and re-derive it from scratch rather than trusting the error
    site.

    Pure real linear algebra, no complex numbers -- no `rocq-mathcomp-real-closed`
    dependency, same profile as the rest of this Tier A-C thread.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad OrthogonalComplementBasis.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)` first;
    must be built after `GramSchmidtStep.v` and `GramSchmidtList.v`). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Libertad.GramSchmidtStep.
Require Import Libertad.GramSchmidtList.
Require Import Libertad.GramSchmidtSpanPreservation.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section OrthogonalComplementBasis.

Variable n : nat.

Definition e (i : 'I_n) : 'rV[R]_n := \row_j (i == j)%:R.

Lemma basis_expand (x : 'rV[R]_n) :
  x = \sum_(j < n) (x 0 j) *: (e j).
Proof.
apply/rowP => k.
rewrite summxE.
under eq_bigr => j _ do rewrite mxE mxE.
rewrite (bigD1 k) //= eqxx mulr1.
rewrite big1 ?addr0 // => j Hj.
by rewrite (negbTE Hj) mulr0.
Qed.

Lemma nonzero_has_nonzero_entry (u : 'rV[R]_n) : u != 0 -> exists k : 'I_n, u 0 k != 0.
Proof.
move=> Hu.
case E: [exists k, u 0 k != 0]; first by move/existsP: E.
have Hz : u = 0.
  apply/rowP => j; rewrite mxE.
  apply/eqP; apply/negPn/negP => Hj.
  have: [exists k, u 0 k != 0] by apply/existsP; exists j.
  by rewrite E.
by rewrite Hz eqxx in Hu.
Qed.

Lemma dotv_e (i : 'I_n) (v : 'rV[R]_n) : dotv n (e i) v = v 0 i.
Proof.
rewrite /dotv mxE (bigD1 i) //= /e !mxE eqxx mul1r.
rewrite big1 ?addr0 // => j Hj.
by rewrite /e mxE eq_sym (negbTE Hj) mul0r.
Qed.

Lemma vbasis_key_coord (u x : 'rV[R]_n) (k : 'I_n) (Hk : u 0 k != 0)
    (Hx : dotv n x u = 0) :
  x 0 k = - (\sum_(j < n.-1) x 0 (lift k j) * u 0 (lift k j)) / u 0 k.
Proof.
have Hgen : \sum_(j < n) x 0 j * u 0 j = dotv n x u.
  rewrite /dotv mxE.
  apply: eq_bigr => j _.
  by rewrite mxE.
have Hsum : \sum_(j < n) x 0 j * u 0 j = 0 by rewrite Hgen Hx.
move: Hsum; rewrite (bigD1_ord k) //= => Hsum.
have Hxk : x 0 k * u 0 k = - (\sum_(i < n.-1) x 0 (lift k i) * u 0 (lift k i)).
  by apply/eqP; rewrite -addr_eq0; apply/eqP.
by rewrite -Hxk mulfK.
Qed.

Lemma vbasis_basis_split (x : 'rV[R]_n) (k : 'I_n) :
  x = (x 0 k) *: (e k) + \sum_(j < n.-1) (x 0 (lift k j)) *: (e (lift k j)).
Proof.
by rewrite [LHS]basis_expand (bigD1_ord k).
Qed.

Definition vbasis (u : 'rV[R]_n) (k : 'I_n) : seq 'rV[R]_n :=
  [seq (e (lift k j)) - ((u 0 (lift k j)) / (u 0 k)) *: (e k) | j : 'I_n.-1].

Lemma vbasis_orthogonal (u : 'rV[R]_n) (k : 'I_n) (Hk : u 0 k != 0) (j : 'I_n.-1) :
  dotv n (e (lift k j) - ((u 0 (lift k j)) / (u 0 k)) *: (e k)) u = 0.
Proof.
have -> : e (lift k j) - ((u 0 (lift k j)) / (u 0 k)) *: (e k)
        = 1 *: e (lift k j) + (- (u 0 (lift k j) / u 0 k)) *: e k.
  by rewrite scale1r scaleNr; congr (_ + _).
rewrite dotv_linear_l !dotv_e mul1r mulNr.
by rewrite -mulrA (mulVf Hk) mulr1 subrr.
Qed.

Lemma vbasis_all_orthogonal (u : 'rV[R]_n) (k : 'I_n) (Hk : u 0 k != 0) :
  forall x, x \in vbasis u k -> dotv n x u = 0.
Proof.
move=> x /mapP [j _ ->].
exact: vbasis_orthogonal.
Qed.

Lemma vbasis_spans_eq (u x : 'rV[R]_n) (k : 'I_n) (Hk : u 0 k != 0)
    (Hx : dotv n x u = 0) :
  x = \sum_(j < n.-1) (x 0 (lift k j)) *: (e (lift k j) - (u 0 (lift k j) / u 0 k) *: e k).
Proof.
have -> : \sum_(j < n.-1) (x 0 (lift k j)) *: (e (lift k j) - (u 0 (lift k j) / u 0 k) *: e k)
        = \sum_(j < n.-1) (x 0 (lift k j)) *: e (lift k j)
          - \sum_(j < n.-1) (x 0 (lift k j) * (u 0 (lift k j) / u 0 k)) *: e k.
  rewrite -sumrB.
  apply: eq_bigr => j _.
  by rewrite scalerBr scalerA.
have -> : \sum_(j < n.-1) (x 0 (lift k j) * (u 0 (lift k j) / u 0 k)) *: e k
        = (\sum_(j < n.-1) x 0 (lift k j) * u 0 (lift k j)) / u 0 k *: e k.
  rewrite -scaler_suml; congr (_ *: _).
  rewrite mulr_suml.
  apply: eq_bigr => j _.
  by rewrite mulrA.
have Hxk := vbasis_key_coord u x k Hk Hx.
rewrite -scaleNr -mulNr -Hxk.
by rewrite {1}(vbasis_basis_split x k) addrC.
Qed.

Lemma in_span_of_ord_sum (m : nat) (F : 'I_m -> R) (G : 'I_m -> 'rV[R]_n) (x : 'rV[R]_n) :
  x = \sum_(j < m) (F j) *: (G j) ->
  in_span n [seq G j | j <- enum 'I_m] x.
Proof.
move=> Hx.
exists [seq F j | j <- enum 'I_m].
split; first by rewrite !size_map.
rewrite size_map size_enum_ord Hx.
apply: eq_bigr => i _.
congr (_ *: _).
- rewrite (nth_map i); first by rewrite size_enum_ord ltn_ord.
  by rewrite nth_ord_enum.
- rewrite (nth_map i); first by rewrite size_enum_ord ltn_ord.
  by rewrite nth_ord_enum.
Qed.

Theorem vbasis_spans (u : 'rV[R]_n) (k : 'I_n) (Hk : u 0 k != 0) (x : 'rV[R]_n) :
  dotv n x u = 0 -> in_span n (vbasis u k) x.
Proof.
move=> Hx.
rewrite /vbasis.
exact: (in_span_of_ord_sum n.-1 (fun j => x 0 (lift k j))
          (fun j => e (lift k j) - (u 0 (lift k j) / u 0 k) *: e k) x
          (vbasis_spans_eq u x k Hk Hx)).
Qed.

End OrthogonalComplementBasis.
