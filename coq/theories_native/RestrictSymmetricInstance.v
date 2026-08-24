(** * The concrete instance: restrict_intertwine's hypothesis, for real

    Tier C, final assembly, same session (2026-08-24). Everything else in this
    Tier A-C thread is now closed: `GramSchmidtConstruct.v`'s `gram_schmidt`
    orthonormalizes any list unconditionally; `GramSchmidtSpanPreservation.v`'s
    `gram_schmidt_same_span` shows it never changes the span; `OrthogonalComplement
    Basis.v`'s `vbasis`/`vbasis_spans` gives an explicit list spanning the ENTIRE
    orthogonal complement of a nonzero vector; `GramSchmidtOrthonormalMatrix.v`/
    `GramSchmidtSubmxBridge.v` bridge all of that into `mxalgebra.v`'s matrix world.
    This file assembles them into what `RestrictSymmetricSubmatrix.v`'s
    `restrict_intertwine` actually needed as a hypothesis: `B *m S = restrict B S
    *m B`, no longer left abstract.

    [dotv_sum]: `dotv` is linear over an arbitrary finite linear combination (not
    just the two-term case `GramSchmidtStep.v`'s `dotv_linear_l` covers) --
    `mulmx_suml`/`summxE`, mechanical.

    [in_span_orthogonal]: if every element of a list is orthogonal to `u`, so is
    any `in_span` combination of them -- `dotv_sum` plus `big1`.

    [mem_in_span]: any element of a list is trivially `in_span` of that list (a
    Kronecker-delta coefficient witness) -- needed to seed [in_span_orthogonal]
    from list membership rather than an existing combination.

    [orthogonal_complement_invariant']: `S` symmetric, `u` an eigenvector (`u *m S
    = a0 *: u`) -- reproves `OrthogonalComplementInvariant.v`'s fact inline (that
    file's own local `dotv` would otherwise collide by name with
    `GramSchmidtStep.v`'s), so `x` orthogonal to `u` implies `x *m S` is too.

    [eigenvector_complement_intertwine]: the main theorem. For `S` symmetric, `u`
    a real eigenvector, `k` with `u 0 k != 0` (from `OrthogonalComplementBasis.v`'s
    `nonzero_has_nonzero_entry`), and `B := mxof n (gram_schmidt n (vbasis n u k))`:
    `B *m S = restrict B S *m B`. Proof: every row of `B` is orthogonal to `u`
    (via `same_span` back to `vbasis`, whose elements are orthogonal to `u` by
    construction); by [orthogonal_complement_invariant'], so is that row times `S`;
    by `vbasis_spans` (span-COMPLETENESS, not just containment) and `same_span`
    forward, that product is `in_span` of `B`'s own rows again; by `submxP`, some
    row-vector `y` gives `(row i B) *m S = y *m B`; and by `B`'s orthonormality
    (`mxof_gram`), `y *m B *m B^T *m B = y *m B` -- so `(row i B) *m S *m B^T *m B
    = (row i B) *m S` for every row, hence as a whole matrix, `B *m S *m B^T *m B
    = B *m S`, i.e. exactly `restrict B S *m B = B *m S`.

    **This closes the LAST open hypothesis in `RestrictSymmetricSubmatrix.v`'s
    `restrict_intertwine`** for a genuine, explicit instance -- not a fresh
    abstract theorem, but the concrete case Tier C's plan was built for. What is
    still needed beyond this: Tier D itself (the induction on `n`, recursing this
    whole construction on the `(n-1)`-dimensional restricted operator `restrict B
    S`), and the final determinant identity of Proposición 14(iv). Not attempted
    here.

    Pure real linear algebra, no complex numbers -- no `rocq-mathcomp-real-closed`
    dependency, same profile as the rest of this Tier A-C thread.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad RestrictSymmetricInstance.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first; must be built after `GramSchmidtStep.v`, `GramSchmidtList.v`,
    `GramSchmidtConstruct.v`, `GramSchmidtSpanPreservation.v`,
    `GramSchmidtOrthonormalMatrix.v`, `GramSchmidtSubmxBridge.v`,
    `GramSchmidtSubspaceEq.v`, `OrthogonalComplementBasis.v`,
    `RestrictSymmetricSubmatrix.v`). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Libertad.GramSchmidtStep.
Require Import Libertad.GramSchmidtList.
Require Import Libertad.GramSchmidtConstruct.
Require Import Libertad.GramSchmidtSpanPreservation.
Require Import Libertad.GramSchmidtOrthonormalMatrix.
Require Import Libertad.GramSchmidtSubmxBridge.
Require Import Libertad.GramSchmidtSubspaceEq.
Require Import Libertad.OrthogonalComplementBasis.
Require Import Libertad.RestrictSymmetricSubmatrix.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section RestrictSymmetricInstance.

Variable n : nat.

Lemma dotv_sum (m : nat) (F : 'I_m -> R) (G : 'I_m -> 'rV[R]_n) (u : 'rV[R]_n) :
  dotv n (\sum_(i < m) F i *: G i) u = \sum_(i < m) F i * dotv n (G i) u.
Proof.
rewrite /dotv.
have -> : (\sum_(i < m) F i *: G i) *m u^T = \sum_(i < m) F i *: (G i *m u^T).
  rewrite mulmx_suml.
  apply: eq_bigr => i _.
  by rewrite -scalemxAl.
rewrite summxE.
apply: eq_bigr => i _.
by rewrite mxE.
Qed.

Lemma in_span_orthogonal (vs : seq 'rV[R]_n) (u x : 'rV[R]_n) :
  (forall v, v \in vs -> dotv n v u = 0) -> in_span n vs x -> dotv n x u = 0.
Proof.
move=> Hvs [cs [Hsize Heq]].
rewrite Heq dotv_sum.
apply: big1 => i _.
rewrite Hvs ?mulr0 //.
apply: mem_nth; exact: ltn_ord.
Qed.

Lemma in_span_nth (vs : seq 'rV[R]_n) (i0 : 'I_(size vs)) : in_span n vs (nth 0 vs i0).
Proof.
exists [seq (nat_of_ord i0 == j)%:R | j <- iota 0 (size vs)].
split; first by rewrite size_map size_iota.
rewrite (bigD1 i0) //=.
have -> : nth 0 [seq (nat_of_ord i0 == j)%:R | j <- iota 0 (size vs)] i0 = (1:R).
  rewrite (nth_map 0%N); first by rewrite size_iota ltn_ord.
  by rewrite nth_iota ?add0n ?eqxx //; exact: ltn_ord.
rewrite scale1r.
rewrite big1 ?addr0 // => j Hj.
have -> : nth 0 [seq (nat_of_ord i0 == k)%:R | k <- iota 0 (size vs)] j = (0:R).
  rewrite (nth_map 0%N); first by rewrite size_iota ltn_ord.
  rewrite nth_iota; first exact: ltn_ord.
  rewrite add0n.
  case: eqP => [Heq | _] //.
  have Heq' : i0 = j := val_inj Heq.
  by move: Hj; rewrite Heq' eqxx.
by rewrite scale0r.
Qed.

Lemma mem_in_span (vs : seq 'rV[R]_n) (w : 'rV[R]_n) : w \in vs -> in_span n vs w.
Proof.
move/nthP => /(_ 0) [i Hi Hnthi].
have := in_span_nth vs (Ordinal Hi).
by rewrite Hnthi.
Qed.

Lemma orthogonal_complement_invariant' (S : 'M[R]_n) (HSsym : S^T = S)
    (u : 'rV[R]_n) (a0 : R) (Hu_eigen : u *m S = a0 *: u) (x : 'rV[R]_n) :
  dotv n x u = 0 -> dotv n (x *m S) u = 0.
Proof.
rewrite /dotv => Hx0.
have Hut : (u *m S)^T = S^T *m u^T by rewrite trmx_mul.
rewrite HSsym Hu_eigen linearZ in Hut.
rewrite -mulmxA -Hut.
have -> : x *m (a0 *: u^T) = a0 *: (x *m u^T) by rewrite scalemxAr.
by rewrite mxE Hx0 mulr0.
Qed.

Theorem eigenvector_complement_intertwine (S : 'M[R]_n) (HSsym : S^T = S)
    (u : 'rV[R]_n) (a0 : R) (Hu_eigen : u *m S = a0 *: u)
    (k : 'I_n) (Hk : u 0 k != 0) :
  let B := mxof n (gram_schmidt n (vbasis n u k)) in
  B *m S = restrict (size (gram_schmidt n (vbasis n u k))) n B S *m B.
Proof.
move=> B.
have Hortho_list : orthonormal_list n (gram_schmidt n (vbasis n u k)).
  exact: gram_schmidt_orthonormal.
have Hortho : B *m B^T = 1%:M := mxof_gram n (gram_schmidt n (vbasis n u k)) Hortho_list.
have Hss := gram_schmidt_same_span n (vbasis n u k).
have Hvs_orth : forall v, v \in vbasis n u k -> dotv n v u = 0.
  exact: vbasis_all_orthogonal.
have Hws_orth : forall w, w \in gram_schmidt n (vbasis n u k) -> dotv n w u = 0.
  move=> w Hw.
  apply: (in_span_orthogonal (vbasis n u k) u w Hvs_orth).
  case: Hss => [Hfwd Hbwd].
  apply: Hfwd.
  exact: mem_in_span _ _ Hw.
have Hrow_in : forall i : 'I_(size (gram_schmidt n (vbasis n u k))),
    in_span n (gram_schmidt n (vbasis n u k)) ((nth 0 (gram_schmidt n (vbasis n u k)) i) *m S).
  move=> i.
  have Hw_orth : dotv n (nth 0 (gram_schmidt n (vbasis n u k)) i) u = 0.
    apply: Hws_orth; apply: mem_nth; exact: ltn_ord.
  have HwS_orth : dotv n ((nth 0 (gram_schmidt n (vbasis n u k)) i) *m S) u = 0.
    exact: orthogonal_complement_invariant' S HSsym u a0 Hu_eigen
             (nth 0 (gram_schmidt n (vbasis n u k)) i) Hw_orth.
  have Hin_vs : in_span n (vbasis n u k) ((nth 0 (gram_schmidt n (vbasis n u k)) i) *m S).
    exact: vbasis_spans n u k Hk
             ((nth 0 (gram_schmidt n (vbasis n u k)) i) *m S) HwS_orth.
  case: Hss => [Hfwd Hbwd].
  exact: Hbwd.
apply/row_matrixP => i.
have HL : row i (B *m S) = nth 0 (gram_schmidt n (vbasis n u k)) i *m S.
  by rewrite row_mul (row_mxof n (gram_schmidt n (vbasis n u k)) i).
have HR : row i (restrict (size (gram_schmidt n (vbasis n u k))) n B S *m B)
        = nth 0 (gram_schmidt n (vbasis n u k)) i *m S *m B^T *m B.
  by rewrite /restrict -mulmxA row_mul row_mul
             (row_mxof n (gram_schmidt n (vbasis n u k)) i) mulmxA.
rewrite HL HR.
have Hrow := Hrow_in i.
move/(in_span_iff_submx n (gram_schmidt n (vbasis n u k))
        ((nth 0 (gram_schmidt n (vbasis n u k)) i) *m S))/submxP: Hrow => [y Hy].
rewrite Hy.
fold B.
by rewrite -(mulmxA y B B^T) Hortho mulmx1.
Qed.

End RestrictSymmetricInstance.
