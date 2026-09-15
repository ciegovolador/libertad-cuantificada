(** * vbasis is linearly independent, so gram_schmidt keeps all n-1 of its vectors

    Tier D, opening piece (2026-08-24). The whole Tier A-C thread
    (`GramSchmidtConstruct.v`, `GramSchmidtSpanPreservation.v`,
    `OrthogonalComplementBasis.v`, `RestrictSymmetricInstance.v`) gives an
    orthonormal matrix `B := mxof n (gram_schmidt n (vbasis n u k))` with `B *m S =
    restrict B S *m B`, for `B : 'M[R]_(size (gram_schmidt n (vbasis n u k)), n)`.
    To run the induction that assembles a FULL real spectral decomposition
    (`RealSpectralTheorem.v`), that row count needs to be EXACTLY `n.-1` -- not just
    `<= n.-1` -- otherwise `B` together with the peeled-off eigenvector spans a
    proper subspace of `R^n`, not all of it, and the induction cannot close. This
    file supplies the missing fact: `vbasis n u k` is linearly independent (in the
    precise, order-respecting sense `GramSchmidtNoDrop.v`'s `indep_list` needs), so
    by `gram_schmidt_size_preserved`, `gram_schmidt` drops nothing.

    [vbasis_nth_coord]: the key algebraic fact -- the `j`-th vector of `vbasis u k`,
    read off at column `lift k j'`, is exactly the Kronecker delta `(j == j')%:R`.
    This is because `vbasis`'s `j`-th vector is `e (lift k j)` (a standard basis
    vector, 1 at column `lift k j`, 0 elsewhere among non-`k` columns) shifted by a
    multiple of `e k` (which only touches column `k`, never any `lift k j'` --
    `neq_lift`). Restated from the same computation `vbasis_orthogonal` in
    `OrthogonalComplementBasis.v` already did, just evaluated at a `lift`-column
    instead of dotted against `u`.

    [vbasis_size]: `size (vbasis n u k) = n.-1` -- `vbasis` is literally `[seq F j |
    j : 'I_n.-1]`, so this is `size_map`/`size_enum_ord`, mechanical.

    [vbasis_indep_list]: the main theorem. Suppose (for contradiction) the `k0`-th
    vector of `vbasis u k` were a combination of the earlier ones. Evaluate that
    combination at column `lift k j0` (`j0` the ordinal with `val j0 = k0`): by
    [vbasis_nth_coord], the LEFT side reads off as exactly `1` (the `k0`-th vector's
    own defining coordinate). Every term on the RIGHT involves an EARLIER vector
    `i < k0`, whose `lift k j0`-coordinate is `(i == j0)%:R = 0` since `val i < k0 =
    val j0` -- so the right side is `0`. `1 = 0` in a field is absurd
    (`oner_neq0`). No rank/dimension-counting machinery needed, just reading off
    one coordinate.

    [vbasis_gram_schmidt_size]: the payoff -- combining [vbasis_indep_list] with
    `GramSchmidtNoDrop.v`'s `gram_schmidt_size_preserved` and [vbasis_size]:
    `size (gram_schmidt n (vbasis n u k)) = n.-1`, unconditionally (given only
    `u 0 k != 0`). This is exactly what `RealSpectralTheorem.v`'s induction step
    needs to build a full `n`-row orthogonal matrix from the peeled eigenvector plus
    this `(n-1)`-row orthonormal complement basis.

    Pure real linear algebra, no complex numbers -- no `rocq-mathcomp-real-closed`
    dependency, same profile as the rest of this Tier A-C/D thread.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad VbasisIndependent.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)` first;
    must be built after `GramSchmidtStep.v`, `GramSchmidtList.v`,
    `GramSchmidtConstruct.v`, `GramSchmidtResidualCombination.v`,
    `GramSchmidtSpanPreservation.v`, `GramSchmidtNoDrop.v`,
    `OrthogonalComplementBasis.v`). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Libertad.GramSchmidtStep.
Require Import Libertad.GramSchmidtList.
Require Import Libertad.GramSchmidtConstruct.
Require Import Libertad.GramSchmidtResidualCombination.
Require Import Libertad.GramSchmidtSpanPreservation.
Require Import Libertad.GramSchmidtNoDrop.
Require Import Libertad.OrthogonalComplementBasis.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section VbasisIndependent.

Variable n : nat.

Lemma vbasis_nth_coord (u : 'rV[R]_n) (k : 'I_n) (j j' : 'I_n.-1) :
  nth 0 (vbasis n u k) (val j) 0 (lift k j') = (j == j')%:R.
Proof.
rewrite /vbasis.
pose i := cast_ord (esym (card_ord n.-1)) j.
have Hval : val j = val i by [].
rewrite Hval nth_image enum_val_ord /i cast_ordKV.
have -> : e n (lift k j) - (u 0 (lift k j) / u 0 k) *: e n k
        = 1 *: e n (lift k j) + (- (u 0 (lift k j) / u 0 k)) *: e n k.
  by rewrite scale1r scaleNr; congr (_ + _).
rewrite !mxE (inj_eq (@lift_inj n k)) eq_sym (negbTE (neq_lift k j')) mulr0 addr0 mul1r.
by [].
Qed.

Lemma vbasis_size (u : 'rV[R]_n) (k : 'I_n) : size (vbasis n u k) = n.-1.
Proof. by rewrite /vbasis size_image card_ord. Qed.

Theorem vbasis_indep_list (u : 'rV[R]_n) (k : 'I_n) (Hk : u 0 k != 0) :
  indep_list n (vbasis n u k).
Proof.
rewrite /indep_list => k0 Hk0 [cs [Hsize Heq]].
have Hvs_size : size (vbasis n u k) = n.-1 := vbasis_size u k.
have Hk0' : ltn k0 n.-1 by rewrite -Hvs_size.
pose j0 := Ordinal Hk0'.
have HL : nth 0 (vbasis n u k) k0 0 (lift k j0) = 1.
  have -> : k0 = val j0 by [].
  by rewrite (vbasis_nth_coord u k j0 j0) eqxx.
have Htake_size : size (take k0 (vbasis n u k)) = k0 := size_takel (ltnW Hk0).
have HR : \sum_(i < size (take k0 (vbasis n u k)))
            (nth 0 cs i) * (nth 0 (take k0 (vbasis n u k)) i 0 (lift k j0)) = 0.
  apply: big1 => i _.
  have Hi_lt : ltn (val i) k0 :=
    eq_ind (size (take k0 (vbasis n u k))) (fun m => ltn (val i) m)
      (ltn_ord i) k0 Htake_size.
  have Hi_lt' : ltn (val i) n.-1 by exact: ltn_trans Hi_lt Hk0'.
  pose ji := Ordinal Hi_lt'.
  have -> : nth 0 (take k0 (vbasis n u k)) i = nth 0 (vbasis n u k) i.
    by apply: nth_take; exact: Hi_lt.
  have -> : nth 0 (vbasis n u k) (nat_of_ord i) = nth 0 (vbasis n u k) (val ji) by [].
  rewrite (vbasis_nth_coord u k ji j0).
  have -> : (ji == j0) = false.
    apply/negP => /eqP Heqji.
    have Hval_eq : val i = k0 := congr1 (@nat_of_ord n.-1) Heqji.
    have Hcontra : leq k0.+1 k0.
      have -> : k0.+1 = (val i).+1 by rewrite Hval_eq.
      exact: Hi_lt.
    by move: Hcontra; rewrite ltnn.
  by rewrite mulr0.
have Heq_scalar : nth 0 (vbasis n u k) k0 0 (lift k j0)
    = \sum_(i < size (take k0 (vbasis n u k)))
        (nth 0 cs i) * (nth 0 (take k0 (vbasis n u k)) i 0 (lift k j0)).
  rewrite {1}Heq summxE.
  apply: eq_bigr => i _.
  by rewrite mxE.
rewrite HL HR in Heq_scalar.
by move: Heq_scalar => /eqP; rewrite oner_eq0.
Qed.

Theorem vbasis_gram_schmidt_size (u : 'rV[R]_n) (k : 'I_n) (Hk : u 0 k != 0) :
  size (gram_schmidt n (vbasis n u k)) = n.-1.
Proof.
by rewrite (gram_schmidt_size_preserved n (vbasis n u k) (vbasis_indep_list u k Hk))
  vbasis_size.
Qed.

End VbasisIndependent.
