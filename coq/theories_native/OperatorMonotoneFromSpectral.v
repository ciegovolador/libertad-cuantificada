(** * A Rayleigh (quadratic-form) bound on a symmetric matrix upgrades to the
    operator-norm-squared cross-term bound needed for Baillon-Haddad
    cocoercivity -- via the general real spectral theorem, reused.

    Closes the gap `sources/observacion11-cocoercividad-desde-hessiano-2026-08-27.md`
    documents: `coq/theories_native/OperatorNormAttention.v`'s `hessian_smooth`/
    `hessian_qform_le` (section `HessianSmoothness`) only give the Rayleigh bound
    `0 <= dotp x (Hess x) <= L * nsq x`. Baillon-Haddad's cocoercivity needs the
    STRONGER cross-term bound `nsq (Hess x) <= L * dotp x (Hess x)` -- for a
    general symmetric matrix this is essentially the spectral theorem (`t^2 <=
    L*t` for `t` in `[0,L]`, applied eigenvalue by eigenvalue). This project
    already built a full general-dimension real spectral theorem
    (`real_spectral_theorem`, `RealSpectralInduction.v`) for an unrelated
    problem (Proposicion 14(iv), antisymmetric-matrix eigenvalues) -- this file
    is its first reuse elsewhere.

    [qform_sq_le_qform]: the general lemma, any symmetric `A` and Rayleigh
    bound `L`, dimension `n`. Proof: diagonalize `A = B^T *m diag_mx Dg *m B`
    (`real_spectral_theorem`, `B` orthogonal), read off `0 <= Dg 0 i <= L` for
    each `i` by evaluating the Rayleigh hypothesis at the eigenvector
    `B^T *m delta_mx i 0` (unit norm since `B^T` is orthogonal), then the
    scalar fact `t^2 <= L*t` on `[0,L]` applied termwise in the eigenbasis and
    summed gives the result. No new spectral machinery -- pure instantiation of
    what `real_spectral_theorem` already proves.

    HONEST SCOPE: this is the general operator-theoretic fact only. It does
    NOT specialize to the attention/satiated-branch Hessian `Hess` from
    `OperatorNormAttention.v` -- that instantiation, plus porting the pointwise
    consequence to WASM `Coq.Reals` and assembling the segment-integral step
    (`JacobianSegmentIntegralBound.v`'s technique) into full cocoercivity, is
    separate follow-up work (see the sources doc, Pista B).

    REQUIRES the native Coq + mathcomp toolchain (opam switch [libertad-coq]).
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad OperatorMonotoneFromSpectral.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first; must be built after `OperatorNormAttention.v` and
    `RealSpectralInduction.v` and their own dependency chains). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Libertad.OperatorNormAttention.
Require Import Libertad.GramSchmidtStep.
Require Import Libertad.GramSchmidtList.
Require Import Libertad.GramSchmidtConstruct.
Require Import Libertad.GramSchmidtSpanPreservation.
Require Import Libertad.GramSchmidtOrthonormalMatrix.
Require Import Libertad.OrthogonalComplementBasis.
Require Import Libertad.RestrictSymmetricSubmatrix.
Require Import Libertad.VbasisIndependent.
Require Import Libertad.RealEigenvectorExists.
Require Import Libertad.RestrictSymmetricInstance.
Require Import Libertad.RealSpectralOneStep.
Require Import Libertad.RealSpectralInduction.

Set Implicit Arguments.
Unset Strict Implicit.
Unset Printing Implicit Defensive.

Import Order.TTheory GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section OperatorMonotoneFromSpectral.

Variable n : nat.
Local Notation cV := 'cV[R]_n.
Definition ev_ (i : 'I_n) : cV := delta_mx i 0.

Variable A : 'M[R]_n.
Hypothesis HAsym : A^T = A.
Variable L : R.
Hypothesis HL : forall y : cV, 0 <= dotp y (A *m y) <= L * nsq y.

Lemma orth_nsq_r (M : 'M[R]_n) (HM : M *m M^T = 1%:M) (z : cV) :
  nsq (M^T *m z) = nsq z.
Proof.
by rewrite /nsq (dotpM M) mulmxA HM mul1mx.
Qed.

Lemma orth_nsq_l (M : 'M[R]_n) (HM : M *m M^T = 1%:M) (HMT : M^T *m M = 1%:M) (x : cV) :
  nsq (M *m x) = nsq x.
Proof.
have -> : M *m x = (M^T)^T *m x by rewrite trmxK.
by rewrite orth_nsq_r // trmxK.
Qed.

Lemma diag_mx_col (Dg : 'rV[R]_n) (z : cV) (i : 'I_n) :
  (diag_mx Dg *m z) i 0 = Dg 0 i * z i 0.
Proof. by rewrite mul_diag_mx mxE. Qed.

Lemma delta_col_diag (i : 'I_n) : ev_ i i 0 = 1.
Proof. by rewrite mxE eqxx. Qed.

Lemma delta_col_off (i j : 'I_n) : j != i -> ev_ i j 0 = 0.
Proof. move=> Hji. by rewrite mxE (negPf Hji). Qed.

Lemma nsq_delta (i : 'I_n) : nsq (ev_ i) = 1.
Proof.
rewrite /nsq /dotp (bigD1 i) //= delta_col_diag mulr1.
rewrite big1 ?addr0 // => j Hji.
by rewrite delta_col_off // mulr0.
Qed.

Lemma diag_mx_delta (Dg : 'rV[R]_n) (i : 'I_n) :
  diag_mx Dg *m ev_ i = Dg 0 i *: ev_ i.
Proof.
rewrite -colE.
apply: trmx_inj.
by rewrite tr_col tr_diag_mx row_diag_mx linearZ /= trmx_delta.
Qed.

Theorem qform_sq_le_qform : forall x : cV, nsq (A *m x) <= L * dotp x (A *m x).
Proof.
have [B [Dg [HBBT HBABT]]] := real_spectral_theorem n A HAsym.
have HBTB : B^T *m B = 1%:M := mulmx1C HBBT.
have HAdiag : A = B^T *m diag_mx Dg *m B.
  rewrite -HBABT.
  rewrite !mulmxA HBTB mul1mx.
  by rewrite -mulmxA HBTB mulmx1.
have HDbound : forall i : 'I_n, 0 <= Dg 0 i <= L.
  move=> i.
  have Hunit : nsq (B^T *m ev_ i) = 1.
    by rewrite (orth_nsq_r HBBT) nsq_delta.
  have Heig : A *m (B^T *m ev_ i) = Dg 0 i *: (B^T *m ev_ i).
    have step1 : B *m (B^T *m ev_ i) = ev_ i.
      by rewrite mulmxA HBBT mul1mx.
    rewrite HAdiag -(mulmxA (B^T *m diag_mx Dg) B (B^T *m ev_ i)) step1.
    rewrite -(mulmxA B^T (diag_mx Dg) (ev_ i)) diag_mx_delta.
    by rewrite -scalemxAr.
  have Hrw : dotp (B^T *m ev_ i) (A *m (B^T *m ev_ i)) = Dg 0 i.
    rewrite Heig dotpZ -/(nsq (B^T *m ev_ i)) Hunit.
    by rewrite mulr1.
  have := HL (B^T *m ev_ i).
  by rewrite Hrw Hunit mulr1.
have Hgen : forall z : cV, nsq (diag_mx Dg *m z) <= L * dotp z (diag_mx Dg *m z).
  move=> z.
  rewrite /nsq /dotp mulr_sumr.
  apply: ler_sum => i _.
  rewrite (diag_mx_col Dg z i).
  have /andP [Hlo Hhi] := HDbound i.
  have Ht2 : 0 <= z i 0 * z i 0 by rewrite -expr2 sqr_ge0.
  have Hsq : Dg 0 i * Dg 0 i <= L * Dg 0 i := ler_wpM2r Hlo Hhi.
  have Hfin := ler_wpM2r Ht2 Hsq.
  have -> : Dg 0 i * z i 0 * (Dg 0 i * z i 0) = Dg 0 i * Dg 0 i * (z i 0 * z i 0)
    by rewrite (mulrACA (Dg 0 i) (z i 0) (Dg 0 i) (z i 0)).
  have -> : L * (z i 0 * (Dg 0 i * z i 0)) = L * Dg 0 i * (z i 0 * z i 0)
    by rewrite (mulrCA (z i 0) (Dg 0 i) (z i 0)) (mulrA L (Dg 0 i) (z i 0 * z i 0)).
  exact: Hfin.
move=> x.
pose y : cV := B *m x.
have Hxy : x = B^T *m y.
  by rewrite /y mulmxA HBTB mul1mx.
have HAx : A *m x = B^T *m (diag_mx Dg *m y).
  have stepy : B *m (B^T *m y) = y by rewrite mulmxA HBBT mul1mx.
  rewrite HAdiag Hxy -(mulmxA (B^T *m diag_mx Dg) B (B^T *m y)) stepy.
  by rewrite -(mulmxA B^T (diag_mx Dg) y).
have Hnsq : nsq (A *m x) = nsq (diag_mx Dg *m y).
  by rewrite HAx (orth_nsq_r HBBT).
have Hdotp : dotp x (A *m x) = dotp y (diag_mx Dg *m y).
  have stepy : B *m (B^T *m y) = y by rewrite mulmxA HBBT mul1mx.
  by rewrite HAx Hxy (dotpM B) stepy.
by rewrite Hnsq Hdotp; exact: Hgen.
Qed.

End OperatorMonotoneFromSpectral.
