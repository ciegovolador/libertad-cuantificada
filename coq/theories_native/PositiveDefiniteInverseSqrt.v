(** * A real symmetric positive-definite matrix has a real symmetric
    inverse square root

    Continuation of the Tier A-D thread (2026-08-24, same session), now built
    ON TOP of `RealSpectralInduction.v`'s freshly-closed classical real
    spectral theorem. This is the next concrete piece Proposicion 14(iv)
    needs: the paper's own argument reduces the generalized eigenvalue
    problem `A w = i*mu*S_J*w` (A antisymmetric, S_J symmetric positive-
    definite) to the ORDINARY antisymmetric eigenvalue problem for
    `S_J^{-1/2}*A*S_J^{-1/2}` -- which needs `S_J^{-1/2}` to actually EXIST,
    be REAL, be SYMMETRIC (so the conjugated operator stays antisymmetric),
    and genuinely satisfy `S_J^{-1/2}*S_J^{-1/2}*S_J = 1`. None of that was
    available before `real_spectral_theorem`; this file builds it directly
    from that theorem plus positive-definiteness, no further spectral
    machinery needed.

    [pos_def]: `forall x, x != 0 -> 0 < dotv n (x *m S) x` -- the standard
    positive-definiteness condition, stated via `GramSchmidtStep.v`'s `dotv`.

    [eigenvalues_pos]: the SPECTRAL payoff of positive-definiteness -- every
    entry of `real_spectral_theorem`'s `Dg` is strictly positive. Proof: `row
    i B` is a unit vector (`B` orthogonal), and `pos_def` applied to it, after
    transporting `x *m S` along `B *m S = diag_mx Dg *m B` (the SAME
    intertwining identity `RealSpectralInduction.v`'s inductive step used,
    re-derived here for `B` itself rather than the recursively-built `Bnew`),
    reads off exactly `Dg 0 i`.

    [Sinvhalf]: `B^T *m diag_mx (sqrt-of-Dg-inverse) *m B` -- well-defined
    precisely because [eigenvalues_pos] makes every entry of `Dg` positive,
    hence its square root nonzero and invertible.

    [Sinvhalf_sym]: `Sinvhalf^T = Sinvhalf` -- `diag_mx` is always symmetric
    (`tr_diag_mx`), so this is pure transpose algebra.

    [Sinvhalf_sqr_S]: `Sinvhalf *m Sinvhalf *m S = 1%:M` -- THE key identity:
    `Sinvhalf` is a genuine two-sided inverse square root of `S`, not merely a
    matrix that happens to be called that. Proof: expand both `Sinvhalf`
    factors via `B^T *m (...) *m B`, cancel the two inner `B *m B^T = 1%:M`
    occurrences, collapse `diag_mx (sqrt Dg)^{-1} *m diag_mx (sqrt Dg)^{-1}`
    into `diag_mx (Dg^{-1})` (`mulmx_diag` plus `(sqrt d)^{-1} * (sqrt d)^{-1}
    = d^{-1}` for `d > 0`), substitute `S = B^T *m diag_mx Dg *m B` (the
    reverse of `B *m S *m B^T = diag_mx Dg`, using `B^T *m B = 1%:M` --
    `mulmx1C`), and cancel `diag_mx (Dg^{-1}) *m diag_mx Dg = diag_mx 1 =
    1%:M`.

    Pure real linear algebra, no complex numbers -- no `rocq-mathcomp-real-closed`
    dependency, same profile as most of this Tier A-D thread (unlike the
    generalized-eigenvalue wrapper this file sets up for, which will need it).

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad PositiveDefiniteInverseSqrt.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first; must be built after all of Tier A-C, `VbasisIndependent.v`,
    `RealEigenvectorExists.v`, `RestrictSymmetricInstance.v`,
    `RealSpectralOneStep.v`, and `RealSpectralInduction.v`). *)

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
Require Import Libertad.OrthogonalComplementBasis.
Require Import Libertad.RestrictSymmetricSubmatrix.
Require Import Libertad.VbasisIndependent.
Require Import Libertad.RealEigenvectorExists.
Require Import Libertad.RestrictSymmetricInstance.
Require Import Libertad.RealSpectralOneStep.
Require Import Libertad.RealSpectralInduction.

Import GRing.Theory Num.Theory Order.Theory.
Local Open Scope ring_scope.

Section PositiveDefiniteInverseSqrt.

Variable n : nat.
Variable S : 'M[R]_n.
Hypothesis HS : S^T = S.
Variable B : 'M[R]_n.
Variable Dg : 'rV[R]_n.
Hypothesis HBBT : B *m B^T = 1%:M.
Hypothesis HBSBT : B *m S *m B^T = diag_mx Dg.
Hypothesis HPD : forall x : 'rV[R]_n, x != 0 -> 0 < dotv n (x *m S) x.

Lemma HBTB : B^T *m B = 1%:M.
Proof. exact: mulmx1C HBBT. Qed.

Lemma dotv_rowB (i j : 'I_n) : dotv n (row i B) (row j B) = (B *m B^T) i j.
Proof.
rewrite /dotv !mxE.
apply: eq_bigr => c _.
by rewrite !mxE.
Qed.

Lemma HrowB_unit (i : 'I_n) : dotv n (row i B) (row i B) = 1.
Proof. by rewrite dotv_rowB HBBT mxE eqxx. Qed.

Lemma HrowB_nonzero (i : 'I_n) : row i B != 0.
Proof.
apply/negP => /eqP Hz.
have := HrowB_unit i.
rewrite Hz /dotv trmx0 mulmx0 mxE.
by move/eqP; rewrite eq_sym oner_eq0.
Qed.

Lemma HBS_intertwine : B *m S = diag_mx Dg *m B.
Proof.
have H1 : B *m S *m B^T *m B = diag_mx Dg *m B.
  by rewrite HBSBT.
by rewrite -mulmxA HBTB mulmx1 in H1.
Qed.

Lemma eigenvalues_pos (i : 'I_n) : 0 < Dg 0 i.
Proof.
have Heq : row i B *m S = Dg 0 i *: row i B.
  have -> : row i B *m S = row i (B *m S) := esym (row_mul _ _ _).
  rewrite HBS_intertwine.
  have -> : row i (diag_mx Dg *m B) = row i (diag_mx Dg) *m B := row_mul _ _ _.
  have -> : row i (diag_mx Dg) = Dg 0 i *: row i (1%:M : 'M[R]_n).
    apply/rowP => l; by rewrite !mxE mulr_natr.
  by rewrite -scalemxAl -row_mul mul1mx.
have Hpd := HPD (row i B) (HrowB_nonzero i).
rewrite Heq dotv_scale_l (HrowB_unit i) mulr1 in Hpd.
exact: Hpd.
Qed.

Definition sqrtDginv : 'rV[R]_n := \row_i (Num.sqrt (Dg 0 i))^-1.

Lemma sqrtDginv_pos (i : 'I_n) : 0 < sqrtDginv 0 i.
Proof.
rewrite mxE invr_gt0 sqrtr_gt0.
exact: eigenvalues_pos.
Qed.

Definition Sinvhalf : 'M[R]_n := B^T *m diag_mx sqrtDginv *m B.

Theorem Sinvhalf_sym : Sinvhalf^T = Sinvhalf.
Proof.
rewrite /Sinvhalf !trmx_mul trmxK tr_diag_mx.
by rewrite -mulmxA.
Qed.

Lemma HS_eq : S = B^T *m diag_mx Dg *m B.
Proof.
have H1 : B^T *m (B *m S *m B^T) = B^T *m diag_mx Dg.
  by rewrite HBSBT.
have H1' : B^T *m B *m S *m B^T = B^T *m diag_mx Dg.
  by rewrite -H1 !mulmxA.
rewrite HBTB mul1mx in H1'.
have H2 : S *m B^T *m B = B^T *m diag_mx Dg *m B.
  by rewrite H1'.
move: H2.
by rewrite -mulmxA HBTB mulmx1.
Qed.

Lemma HDD : diag_mx sqrtDginv *m diag_mx sqrtDginv = diag_mx (\row_i (Dg 0 i)^-1).
Proof.
rewrite mulmx_diag.
congr diag_mx.
apply/rowP => i.
rewrite !mxE -invfM -expr2.
by rewrite (sqr_sqrtr (ltW (eigenvalues_pos i))).
Qed.

Lemma HDD2 : diag_mx (\row_i (Dg 0 i)^-1) *m diag_mx Dg = 1%:M.
Proof.
rewrite mulmx_diag.
apply/matrixP => i j.
rewrite !mxE.
case: (i == j); last by rewrite mulr0n.
by rewrite mulr1n mulVf //; exact: lt0r_neq0 (eigenvalues_pos i).
Qed.

Theorem Sinvhalf_sqr_S : Sinvhalf *m Sinvhalf *m S = 1%:M.
Proof.
have Hcore : Sinvhalf *m Sinvhalf = B^T *m diag_mx (\row_i (Dg 0 i)^-1) *m B.
  rewrite /Sinvhalf.
  have -> : B^T *m diag_mx sqrtDginv *m B *m (B^T *m diag_mx sqrtDginv *m B)
      = B^T *m diag_mx sqrtDginv *m (B *m B^T) *m diag_mx sqrtDginv *m B.
    by rewrite !mulmxA.
  rewrite HBBT mulmx1.
  have -> : B^T *m diag_mx sqrtDginv *m diag_mx sqrtDginv *m B
          = B^T *m (diag_mx sqrtDginv *m diag_mx sqrtDginv) *m B.
    by rewrite mulmxA.
  by rewrite HDD.
rewrite Hcore HS_eq.
have -> : B^T *m diag_mx (\row_i (Dg 0 i)^-1) *m B *m (B^T *m diag_mx Dg *m B)
    = B^T *m (diag_mx (\row_i (Dg 0 i)^-1) *m (B *m B^T) *m diag_mx Dg) *m B.
  by rewrite !mulmxA.
rewrite HBBT.
have -> : diag_mx (\row_i (Dg 0 i)^-1) *m 1%:M *m diag_mx Dg
    = diag_mx (\row_i (Dg 0 i)^-1) *m diag_mx Dg.
  by rewrite mulmx1.
rewrite HDD2.
have -> : B^T *m (1%:M : 'M[R]_n) *m B = B^T *m B.
  by rewrite mulmx1.
exact: HBTB.
Qed.

(** [Shalf]: the actual (non-inverse) real symmetric square root, built the
    same way as [Sinvhalf] but with `sqrt Dg` directly instead of its
    inverse. [Shalf_sqr_S]: `Shalf *m Shalf = S` -- the companion identity to
    [Sinvhalf_sqr_S], needed for the determinant factorization
    `det(S+A) = det S * det(I + Sinvhalf*A*Sinvhalf)` that Proposicion
    14(iv)'s own proof uses (`S = Shalf *m Shalf`, so `S + A = Shalf *m (1 +
    Sinvhalf*A*Sinvhalf) *m Shalf` once `Shalf *m Sinvhalf = 1%:M` is known
    -- [Shalf_Sinvhalf] below). *)

Definition sqrtDg : 'rV[R]_n := \row_i Num.sqrt (Dg 0 i).

Definition Shalf : 'M[R]_n := B^T *m diag_mx sqrtDg *m B.

Theorem Shalf_sym : Shalf^T = Shalf.
Proof.
rewrite /Shalf !trmx_mul trmxK tr_diag_mx.
by rewrite -mulmxA.
Qed.

Lemma HDD_half : diag_mx sqrtDg *m diag_mx sqrtDg = diag_mx Dg.
Proof.
rewrite mulmx_diag.
congr diag_mx.
apply/rowP => i.
rewrite !mxE -expr2.
by rewrite (sqr_sqrtr (ltW (eigenvalues_pos i))).
Qed.

Theorem Shalf_sqr_S : Shalf *m Shalf = S.
Proof.
have Hcore : Shalf *m Shalf = B^T *m diag_mx Dg *m B.
  rewrite /Shalf.
  have -> : B^T *m diag_mx sqrtDg *m B *m (B^T *m diag_mx sqrtDg *m B)
      = B^T *m diag_mx sqrtDg *m (B *m B^T) *m diag_mx sqrtDg *m B.
    by rewrite !mulmxA.
  rewrite HBBT mulmx1.
  have -> : B^T *m diag_mx sqrtDg *m diag_mx sqrtDg *m B
          = B^T *m (diag_mx sqrtDg *m diag_mx sqrtDg) *m B.
    by rewrite mulmxA.
  by rewrite HDD_half.
by rewrite Hcore -HS_eq.
Qed.

Lemma HDD_cross : diag_mx sqrtDg *m diag_mx sqrtDginv = 1%:M.
Proof.
rewrite mulmx_diag.
apply/matrixP => i j.
rewrite !mxE.
case: (i == j); last by rewrite mulr0n.
rewrite mulr1n divff //.
apply: lt0r_neq0; rewrite sqrtr_gt0.
exact: eigenvalues_pos.
Qed.

Theorem Shalf_Sinvhalf : Shalf *m Sinvhalf = 1%:M.
Proof.
rewrite /Shalf /Sinvhalf.
have -> : B^T *m diag_mx sqrtDg *m B *m (B^T *m diag_mx sqrtDginv *m B)
    = B^T *m diag_mx sqrtDg *m (B *m B^T) *m diag_mx sqrtDginv *m B.
  by rewrite !mulmxA.
rewrite HBBT mulmx1.
have -> : B^T *m diag_mx sqrtDg *m diag_mx sqrtDginv *m B
        = B^T *m (diag_mx sqrtDg *m diag_mx sqrtDginv) *m B.
  by rewrite mulmxA.
rewrite HDD_cross.
have -> : B^T *m (1%:M : 'M[R]_n) *m B = B^T *m B.
  by rewrite mulmx1.
exact: HBTB.
Qed.

Theorem Sinvhalf_Shalf : Sinvhalf *m Shalf = 1%:M.
Proof. exact: mulmx1C Shalf_Sinvhalf. Qed.

(** [S_congruent_factor]: the exact matrix identity Proposicion 14(iv)'s own
    demostracion uses -- `S + A = Shalf *m (1%:M + Ap) *m Shalf` where
    `Ap := Sinvhalf *m A *m Sinvhalf` is the conjugated antisymmetric operator
    already built in `GeneralizedEigenvalueMetric.v`. Proof: expand the RHS,
    cancel the two `Shalf *m Sinvhalf = 1%:M` occurrences flanking `A`, and
    use `Shalf_sqr_S` for the remaining `Shalf *m Shalf` term. *)

Theorem S_congruent_factor (A : 'M[R]_n) :
  S + A = Shalf *m (1%:M + Sinvhalf *m A *m Sinvhalf) *m Shalf.
Proof.
rewrite mulmxDr mulmxDl mulmx1.
have -> : Shalf *m (Sinvhalf *m A *m Sinvhalf) *m Shalf
        = (Shalf *m Sinvhalf) *m A *m (Sinvhalf *m Shalf).
  by rewrite !mulmxA.
rewrite Shalf_Sinvhalf Sinvhalf_Shalf mul1mx mulmx1.
by rewrite Shalf_sqr_S.
Qed.

(** [det_S_congruent]: taking determinants of [S_congruent_factor] and using
    multiplicativity plus [Shalf_sqr_S] collapses the two `det Shalf` factors
    into `det S` directly -- `det(S+A) = det S * det(1 + Sinvhalf*A*Sinvhalf)`,
    exactly Proposicion 14(iv)'s claimed factorization, for `S := S_J`. *)

Theorem det_S_congruent (A : 'M[R]_n) :
  \det (S + A) = \det S * \det (1%:M + Sinvhalf *m A *m Sinvhalf).
Proof.
rewrite (S_congruent_factor A).
rewrite (det_mulmx (Shalf *m (1%:M + Sinvhalf *m A *m Sinvhalf)) Shalf).
rewrite (det_mulmx Shalf (1%:M + Sinvhalf *m A *m Sinvhalf)).
rewrite mulrAC -(det_mulmx Shalf Shalf) Shalf_sqr_S.
by rewrite mulrC.
Qed.

End PositiveDefiniteInverseSqrt.
