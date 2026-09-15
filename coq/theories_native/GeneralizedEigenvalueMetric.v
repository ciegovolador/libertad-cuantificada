(** * The generalized eigenvalue problem Aw = i*mu*S*w has purely imaginary mu

    Continuation of the Tier A-D thread (2026-08-24, same session), the piece
    Proposicion 14(iv) actually needs, now that `PositiveDefiniteInverseSqrt.v`
    gives a real symmetric `S^{-1/2}`: for `A` antisymmetric and `S` symmetric
    positive-definite, the GENERALIZED eigenvalue problem `w *m A = a *: (w *m
    S)` (the "eigenvalues of A in the S-metric" the paper's own phrase names)
    has a genuine nonzero solution with `a` purely imaginary, `a = i*mu` for
    real `mu`. This is exactly the `+-i*mu_k` claim (iv) uses, for the ACTUAL
    generalized problem, not just the auxiliary ordinary one
    `AntisymmetricPurelyImaginary.v` already closed for `S^{-1/2}*A*S^{-1/2}`.

    THE ARGUMENT: reduce to the already-closed ordinary case by conjugation,
    then transport the solution back. `Si := Sinvhalf n B Dg` (from
    `PositiveDefiniteInverseSqrt.v`) is real symmetric; `Ap := Si *m A *m Si`
    is genuinely antisymmetric (`Ap_antisym`, from `Si` symmetric and `A`
    antisymmetric, pure transpose algebra). Embedding into `C := R[i]`,
    `eigenvalue_closed` gives SOME complex eigenvalue/eigenvector pair for
    `Ap`'s complexification (existence, free for any square matrix over an
    algebraically closed field); `AntisymmetricPurelyImaginary.v`'s own
    theorem, applied to that pair, gives `a + a^* = 0`, i.e. `a` purely
    imaginary. Writing `a = i*mu` (real/imaginary-part extraction, same style
    as `RealEigenvectorExists.v`), TRANSPORT the eigenvector `v` of `Ap` back
    to `w := v *m Si` (complexified): the key identity making this work is
    `Si *m Si *m S = 1` (`Sinvhalf_sqr_S`) complexified to `Sic *m Sic *m Sc =
    1%:M` -- from `v *m Sic *m Ac *m Sic = a *: v` (unfolding `v *m Apc = a *:
    v` via `map_mxM`), right-multiplying by `Sic` then by `Sc` and using that
    complexified "left inverse" identity TWICE turns this into exactly `w *m
    Ac = a *: (w *m Sc)` -- and the SAME identity gives `w != 0` from `v != 0`
    (if `w` were `0`, `v = v *m (Sic *m Sic *m Sc) = w *m (Sic *m Sc) = 0`,
    contradiction).

    Pure algebra throughout -- no spectral decomposition needed for THIS
    file's own argument (it reuses `PositiveDefiniteInverseSqrt.v`'s and
    `AntisymmetricPurelyImaginary.v`'s already-closed results rather than
    re-deriving spectral facts), but needs `rocq-mathcomp-real-closed`
    transitively (through those two).

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq],
    with [rocq-mathcomp-real-closed] installed. Does NOT compile under
    [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad GeneralizedEigenvalueMetric.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first; must be built after all of Tier A-C, `VbasisIndependent.v`,
    `RealEigenvectorExists.v`, `RestrictSymmetricInstance.v`,
    `RealSpectralOneStep.v`, `RealSpectralInduction.v`,
    `PositiveDefiniteInverseSqrt.v`, and `AntisymmetricPurelyImaginary.v`). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra spectral.
From mathcomp.real_closed Require Import complex.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.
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
Require Import Libertad.PositiveDefiniteInverseSqrt.
Require Import Libertad.AntisymmetricPurelyImaginary.
Require Import Libertad.AntisymmetricDeterminantIdentity.

Import GRing.Theory Num.Theory Order.Theory.
Local Open Scope ring_scope.

Section GeneralizedEigenvalueMetric.

Variable n : nat.
Local Notation C := R[i].
Variable S : 'M[R]_n.
Hypothesis HS : S^T = S.
Variable A : 'M[R]_n.
Hypothesis HA : forall i j, A i j = - A j i.
Variable B : 'M[R]_n.
Variable Dg : 'rV[R]_n.
Hypothesis HBBT : B *m B^T = 1%:M.
Hypothesis HBSBT : B *m S *m B^T = diag_mx Dg.
Hypothesis HPD : forall x : 'rV[R]_n, x != 0 -> 0 < dotv n (x *m S) x.
Hypothesis Hn : ltn 0 n.

Definition Si : 'M[R]_n := Sinvhalf n B Dg.

Lemma Si_sym : Si^T = Si.
Proof. exact: Sinvhalf_sym n B Dg. Qed.

Lemma Si_sqr_S : Si *m Si *m S = 1%:M.
Proof. exact: Sinvhalf_sqr_S HBBT HBSBT HPD. Qed.

Definition Ap : 'M[R]_n := Si *m A *m Si.

Lemma HAT : A^T = - A.
Proof. apply/matrixP => i j; rewrite !mxE; exact: HA j i. Qed.

Lemma ApT_eq : Ap^T = - Ap.
Proof.
have -> : Ap^T = Si^T *m (A^T *m Si^T).
  rewrite /Ap (trmx_mul (Si *m A) Si) (trmx_mul Si A).
  by [].
rewrite !Si_sym HAT /Ap.
by rewrite mulNmx mulmxN mulmxA.
Qed.

Lemma Ap_antisym_gen : forall i j, Ap j i = - Ap i j.
Proof.
move=> i j.
have H : Ap^T i j = (- Ap) i j by rewrite ApT_eq.
by move: H; rewrite !mxE.
Qed.

Lemma Ap_antisym : forall i j, Ap i j = - Ap j i.
Proof. move=> i j; exact: Ap_antisym_gen j i. Qed.

Definition Apc : 'M[C]_n := map_mx (real_complex R) Ap.
Definition Ac : 'M[C]_n := map_mx (real_complex R) A.
Definition Sc : 'M[C]_n := map_mx (real_complex R) S.
Definition Sic : 'M[C]_n := map_mx (real_complex R) Si.

Lemma Apc_eq : Apc = Sic *m Ac *m Sic.
Proof.
rewrite /Apc /Ap (map_mxM (real_complex R) (Si *m A) Si)
  (map_mxM (real_complex R) Si A).
by [].
Qed.

Lemma Sic_sqr_Sc : Sic *m Sic *m Sc = 1%:M.
Proof.
have H := Si_sqr_S.
have -> : (1%:M : 'M[C]_n) = map_mx (real_complex R) (1%:M : 'M[R]_n).
  by rewrite map_mx1.
rewrite -H /Sic /Sc (map_mxM (real_complex R) (Si *m Si) S)
  (map_mxM (real_complex R) Si Si).
by [].
Qed.

Theorem generalized_eigenvector_purely_imaginary :
  exists (w : 'rV[C]_n) (mu : R),
    w != 0 /\ w *m Ac = ('i * (real_complex R mu)) *: (w *m Sc).
Proof.
have [a Ha] := eigenvalue_closed Apc Hn.
have [v Hv Hv0] := elimT eigenvalueP Ha.
have Hpi := antisym_eigenvalue_purely_imaginary n Ap Ap_antisym a v Hv Hv0.
have [mu Hmu] : exists mu : R, a = 'i * (real_complex R mu).
  clear Ha Hv Hv0.
  case: a Hpi => [x y] Hpi.
  exists y.
  have Hx0 : x = 0.
    move: Hpi => /eqP; rewrite eq_complex /= => /andP [Hre _].
    move: Hre; rewrite -mulr2n mulrn_eq0 /=.
    by move/eqP.
  rewrite Hx0; apply/eqP; rewrite eq_complex /=.
  apply/andP; split; apply/eqP.
    by rewrite mul0r mul1r subr0.
  by rewrite mul0r add0r mul1r.
pose w : 'rV[C]_n := v *m Sic.
exists w, mu.
have Hv_eq : v *m Sic *m Ac *m Sic = a *: v.
  have -> : v *m Sic *m Ac *m Sic = v *m (Sic *m Ac *m Sic).
    by rewrite !mulmxA.
  by rewrite -Apc_eq Hv.
have Hw0 : w != 0.
  apply/negP => /eqP Hw0.
  move/negP: Hv0; apply.
  apply/eqP.
  have -> : v = v *m (Sic *m Sic *m Sc).
    by rewrite Sic_sqr_Sc mulmx1.
  have -> : v *m (Sic *m Sic *m Sc) = w *m (Sic *m Sc).
    by rewrite -/w !mulmxA.
  by rewrite Hw0 mul0mx.
split; first exact: Hw0.
have H1 : w *m Ac *m Sic = a *: v.
  have -> : w *m Ac *m Sic = v *m Sic *m Ac *m Sic by [].
  exact: Hv_eq.
have H2 : w *m Ac *m Sic *m Sic = a *: w.
  rewrite H1.
  by rewrite -/w scalemxAl.
have H3 : w *m Ac *m (Sic *m Sic) = a *: w.
  by rewrite -H2 !mulmxA.
have H4 : w *m Ac *m (Sic *m Sic) *m Sc = (a *: w) *m Sc.
  by rewrite H3.
have H5 : w *m Ac *m (Sic *m Sic *m Sc) = a *: (w *m Sc).
  have -> : w *m Ac *m (Sic *m Sic *m Sc) = w *m Ac *m (Sic *m Sic) *m Sc.
    by rewrite !mulmxA.
  by rewrite H4 -scalemxAl.
rewrite Sic_sqr_Sc mulmx1 in H5.
by rewrite -Hmu.
Qed.

(** [proposicion14iv_determinant_identity]: THE final assembly -- Proposicion
    14(iv) itself, `det J = det S_J * prod_k(1+mu_k^2)` for `J := S + A`,
    stated in this file's own notation (`S` symmetric positive-definite,
    `A` antisymmetric). One line: `det_S_congruent`
    (`PositiveDefiniteInverseSqrt.v`) gives `det(S+A) = det S * det(1+Ap)`
    for `Ap := Si*A*Si`; `antisym_det_one_plus`
    (`AntisymmetricDeterminantIdentity.v`), applied to `Ap` (antisymmetric
    by `Ap_antisym`), gives `det(1+Ap) = prod_k(1+mu_k^2)` for an explicit
    real list. Substituting closes the identity completely -- no further
    hypothesis needed beyond what this section already assumes. *)

Theorem proposicion14iv_determinant_identity :
  exists ms : seq R,
    \det (S + A) = \det S * \prod_(m <- ms) (1 + m ^+ 2).
Proof.
have [ms Hms] := antisym_det_one_plus n Ap Ap_antisym.
exists ms.
rewrite (det_S_congruent n S B Dg HBBT HBSBT HPD A).
by rewrite -/Ap Hms.
Qed.

End GeneralizedEigenvalueMetric.
