(** * The full real spectral theorem: every real symmetric matrix is
    orthogonally diagonalizable

    Tier D, closure (2026-08-24, continuation). `RealSpectralOneStep.v` closed
    ONE step of the standard induction ("peel one real eigenvalue, restrict to
    the orthogonal complement") for arbitrary dimension. This file repeats that
    step recursively -- structural induction on `n`, since restricting drops the
    dimension by exactly one (`VbasisIndependent.v`'s exact-length fact is what
    makes that "exactly one" true, not "at most one") -- to assemble the FULL
    orthonormal eigenbasis: for ANY real symmetric matrix, an explicit orthogonal
    matrix `B` and an explicit row of eigenvalues `Dg` with `B *m S *m B^T =
    diag_mx Dg`. This is the real spectral theorem in the form Proposición
    14(iv) needs it (to build `S_J^{-1/2}` via `B^T *m diag_mx (sqrt-of-Dg) *m
    B`, not attempted here) -- the theorem itself, not a step of it.

    [dotv_row_mul]: a small generic helper -- `dotv (row p M) (row p' M) =
    (M *m M^T) p p'` -- used repeatedly instead of re-deriving the same
    row/mulmx-entry unfolding by hand at every orthogonality check.

    [row_scale_comb]: another generic helper -- `row j (A *m B) = \sum_p A j p
    *: row p B` -- lets every "row of a product, as a combination of the other
    factor's rows" fact (needed both for orthogonality and for the
    intertwining identity below) be stated and combined at the MATRIX level
    (`mulmxA`, linearity of `*m` over `+`/`*:`) instead of by hand at the
    entrywise/bigop level.

    [real_spectral_theorem]: the main result, by structural induction on `n`.
    Base case `n = 0`: `'M[R]_0` has exactly one inhabitant up to `matrixP`
    (its index type `'I_0` is empty), so `B := 1%:M`, `Dg := 0` work trivially.
    Inductive case `n = m.+1`: `real_spectral_one_step` gives `Bf`, `a0`, `Br`
    (dimension `m`, symmetric); the inductive hypothesis applied to `Br` gives
    `Cm`, `Dm`. `BfLift` is the `m x (m+1)` submatrix of `Bf`'s own rows other
    than `ord0` (the peeled eigenvector's row); `Bnew` keeps `Bf`'s row `ord0`
    and replaces the rest by `Cm *m BfLift` -- geometrically: further rotate
    the already-orthogonal complement basis by the inner diagonalization `Cm`
    found for `Br`. Two matrix identities carry the whole proof: (1)
    `BfLift *m BfLift^T = 1` (orthonormality of `Bf`'s own lift-rows, a
    restriction of `Bf`'s already-known full orthogonality) makes `Bnew`
    orthogonal (`Cm` orthogonal composed with an orthonormal set stays
    orthonormal); (2) `BfLift *m S = Br *m BfLift` (the SAME intertwining
    strategy `RealSpectralOneStep.v` used one level down, via `Bf *m S = Dfull
    *m Bf` turned around using `Bf^T *m Bf = 1` -- `mulmx1C` -- and read off
    row by row with `big_ord_recl`) makes `Bnew *m S = Dnew *m Bnew` for the
    obvious combined block structure, and `Bnew *m S *m Bnew^T = Dnew` follows
    at once from `Bnew`'s own orthogonality -- `Dnew`, unfolded entrywise, is
    exactly `diag_mx Dg` for `Dg := \row_i (if unlift ord0 i is Some j then
    Dm 0 j else a0)`.

    Pure real linear algebra, no complex numbers -- no `rocq-mathcomp-real-closed`
    dependency, same profile as the rest of this Tier A-D thread.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad RealSpectralInduction.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first; must be built after all of Tier A-C, `VbasisIndependent.v`,
    `RealEigenvectorExists.v`, `RestrictSymmetricInstance.v`, and
    `RealSpectralOneStep.v`). *)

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

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Lemma dotv_row_mul (n k : nat) (M : 'M[R]_(k, n.+1)) (p p' : 'I_k) :
  dotv n.+1 (row p M) (row p' M) = (M *m M^T) p p'.
Proof.
rewrite /dotv !mxE.
apply: eq_bigr => c _.
by rewrite !mxE.
Qed.

Lemma row_scale_comb (m p n0 : nat) (A : 'M[R]_(m, p)) (B : 'M[R]_(p, n0)) (j : 'I_m) :
  row j (A *m B) = \sum_(k < p) A j k *: row k B.
Proof.
apply/rowP => l.
rewrite !mxE summxE.
apply: eq_bigr => k _.
by rewrite !mxE.
Qed.

Theorem real_spectral_theorem (n : nat) :
  forall (S : 'M[R]_n), S^T = S ->
  exists (B : 'M[R]_n) (Dg : 'rV[R]_n), B *m B^T = 1%:M /\ B *m S *m B^T = diag_mx Dg.
Proof.
elim: n => [| n IH] S HS.
- exists 1%:M, 0.
  split; first by rewrite trmx1 mulmx1.
  apply/matrixP => i j.
  by case: i.
have [Bf [a0 [Br [HBf [HBrsym Hmatch]]]]] := real_spectral_one_step n S HS.
have [Cm [Dm [HCm HCmBr]]] := IH Br HBrsym.
pose BfLift : 'M[R]_(n, n.+1) := \matrix_(p < n, l < n.+1) Bf (lift ord0 p) l.
pose Bnew : 'M[R]_n.+1 := \matrix_(i < n.+1, l < n.+1)
  (if unlift ord0 i is Some j then (Cm *m BfLift) j l else Bf ord0 l).
pose Dg : 'rV[R]_n.+1 := \row_i (if unlift ord0 i is Some j then Dm 0 j else a0).
have HrowBfLift : forall p : 'I_n, row p BfLift = row (lift ord0 p) Bf.
  move=> p; apply/rowP => l; by rewrite !mxE.
have HBfLift : BfLift *m BfLift^T = 1%:M.
  apply/matrixP => p p'.
  rewrite -(dotv_row_mul n n BfLift p p') (HrowBfLift p) (HrowBfLift p').
  by rewrite (dotv_row_mul n n.+1 Bf) HBf !mxE (inj_eq (@lift_inj n.+1 ord0)).
have HBfLiftOrth : forall p, dotv n.+1 (row ord0 Bf) (row p BfLift) = 0.
  move=> p.
  rewrite (HrowBfLift p) (dotv_row_mul n n.+1 Bf) HBf mxE (negbTE (neq_lift ord0 p)) //.
have HBnewRow : forall x : 'I_n.+1, row x Bnew
    = if unlift ord0 x is Some j then row j (Cm *m BfLift) else row ord0 Bf.
  move=> x; apply/rowP => l; rewrite mxE.
  case: (unliftP ord0 x) => [j Dxj | Dxj].
    rewrite Dxj mxE liftK.
    by rewrite [row j (Cm *m BfLift) 0 l]mxE.
  rewrite Dxj mxE unlift_none.
  by rewrite [row ord0 Bf 0 l]mxE.
have HBnew : Bnew *m Bnew^T = 1%:M.
  apply/matrixP => i i'.
  rewrite -(dotv_row_mul n n.+1 Bnew i i') (HBnewRow i) (HBnewRow i') mxE.
  case: (unliftP ord0 i) => [j Dji | Dji]; case: (unliftP ord0 i') => [j' Dji' | Dji'].
  - rewrite (dotv_row_mul n n (Cm *m BfLift) j j').
    have -> : Cm *m BfLift *m (Cm *m BfLift)^T = Cm *m Cm^T.
      rewrite trmx_mul -(mulmxA Cm BfLift (BfLift^T *m Cm^T)) (mulmxA BfLift BfLift^T Cm^T).
      by rewrite HBfLift mul1mx.
    by rewrite HCm mxE Dji Dji' (inj_eq (@lift_inj n.+1 ord0)).
  - have -> : dotv n.+1 (row j (Cm *m BfLift)) (row ord0 Bf) = 0.
      rewrite (row_scale_comb n n n.+1 Cm BfLift j).
      rewrite (dotv_sum n.+1 n (fun k => Cm j k) (fun k => row k BfLift) (row ord0 Bf)).
      rewrite big1 // => k _.
      by rewrite dotv_sym (HBfLiftOrth k) mulr0.
    by rewrite Dji Dji' eq_sym (negbTE (neq_lift ord0 j)).
  - have -> : dotv n.+1 (row ord0 Bf) (row j' (Cm *m BfLift)) = 0.
      rewrite dotv_sym (row_scale_comb n n n.+1 Cm BfLift j').
      rewrite (dotv_sum n.+1 n (fun k => Cm j' k) (fun k => row k BfLift) (row ord0 Bf)).
      rewrite big1 // => k _.
      by rewrite dotv_sym (HBfLiftOrth k) mulr0.
    by rewrite Dji Dji' (negbTE (neq_lift ord0 j')).
  - rewrite (dotv_row_mul n n.+1 Bf) HBf mxE.
    by rewrite Dji Dji' eqxx.
have HBfTBf : Bf^T *m Bf = 1%:M := mulmx1C HBf.
pose Dfull : 'M[R]_n.+1 := \matrix_(i, i') match unlift ord0 i, unlift ord0 i' with
    | None, None => a0
    | Some j, Some j' => Br j j'
    | _, _ => 0
    end.
have Hinter : Bf *m S = Dfull *m Bf.
  have H1 : Bf *m S *m Bf^T *m Bf = Dfull *m Bf.
    have -> : Bf *m S *m Bf^T = Dfull.
      apply/matrixP => i i'; rewrite [Dfull i i']mxE; exact: Hmatch i i'.
    by [].
  by rewrite -mulmxA HBfTBf mulmx1 in H1.
have HDfullRow0 : forall l : 'I_n.+1, Dfull ord0 l
    = if l == ord0 then a0 else 0.
  move=> l; rewrite mxE unlift_none.
  case: (unliftP ord0 l) => [l' Dl | Dl].
    by rewrite Dl eq_sym (negbTE (neq_lift ord0 l')).
  by rewrite Dl eqxx.
have Hrow0S : row ord0 Bf *m S = a0 *: row ord0 Bf.
  have -> : row ord0 Bf *m S = row ord0 (Bf *m S) := esym (row_mul _ _ _).
  rewrite Hinter (row_scale_comb n.+1 n.+1 n.+1 Dfull Bf ord0).
  rewrite (big_ord_recl n) /=.
  rewrite (HDfullRow0 ord0) eqxx.
  have -> : \sum_(k < n) Dfull ord0 (lift ord0 k) *: row (lift ord0 k) Bf = 0.
    rewrite big1 // => k _.
    by rewrite (HDfullRow0 (lift ord0 k)) eq_sym (negbTE (neq_lift ord0 k)) scale0r.
  by rewrite addr0.
have HDfullLift : forall (p : 'I_n) (l : 'I_n.+1), Dfull (lift ord0 p) l
    = if unlift ord0 l is Some p' then Br p p' else 0.
  move=> p l; rewrite mxE liftK.
  case: (unliftP ord0 l) => [l' Dl | Dl] //.
have HBfLiftS : BfLift *m S = Br *m BfLift.
  apply/row_matrixP => p.
  have -> : row p (BfLift *m S) = row p BfLift *m S := row_mul _ _ _.
  rewrite (HrowBfLift p).
  have -> : row (lift ord0 p) Bf *m S = row (lift ord0 p) (Bf *m S) := esym (row_mul _ _ _).
  rewrite Hinter (row_scale_comb n.+1 n.+1 n.+1 Dfull Bf (lift ord0 p)).
  rewrite (big_ord_recl n) /=.
  rewrite (HDfullLift p ord0) unlift_none scale0r add0r.
  have -> : \sum_(k < n) Dfull (lift ord0 p) (lift ord0 k) *: row (lift ord0 k) Bf
      = \sum_(k < n) Br p k *: row k BfLift.
    apply: eq_bigr => k _.
    by rewrite (HDfullLift p (lift ord0 k)) liftK -(HrowBfLift k).
  by rewrite (row_scale_comb n n n.+1 Br BfLift p).
have HCmCm : Cm^T *m Cm = 1%:M := mulmx1C HCm.
have HCmBrRow : Cm *m Br = diag_mx Dm *m Cm.
  have H1 : Cm *m Br *m Cm^T *m Cm = diag_mx Dm *m Cm.
    by rewrite HCmBr.
  by rewrite -mulmxA HCmCm mulmx1 in H1.
have Hdiagmxrow : forall (m0 : nat) (d : 'rV[R]_m0) (j : 'I_m0),
    row j (diag_mx d) = d 0 j *: row j (1%:M : 'M[R]_m0).
  move=> m0 d j; apply/rowP => l.
  by rewrite !mxE mulr_natr.
have HCmRowEigen : forall j : 'I_n, row j Cm *m Br = Dm 0 j *: row j Cm.
  move=> j.
  have -> : row j Cm *m Br = row j (Cm *m Br) by rewrite row_mul.
  rewrite HCmBrRow.
  have -> : row j (diag_mx Dm *m Cm) = row j (diag_mx Dm) *m Cm by rewrite row_mul.
  by rewrite (Hdiagmxrow n Dm j) -scalemxAl -row_mul mul1mx.
have HeigenRow : forall i : 'I_n.+1, row i Bnew *m S = Dg 0 i *: row i Bnew.
  move=> i; rewrite (HBnewRow i).
  case: (unliftP ord0 i) => [j Dji | Dji].
  - have -> : row j (Cm *m BfLift) *m S = row j (Cm *m BfLift *m S) := esym (row_mul _ _ _).
    have -> : Cm *m BfLift *m S = Cm *m (BfLift *m S) by rewrite mulmxA.
    rewrite HBfLiftS.
    have -> : Cm *m (Br *m BfLift) = (Cm *m Br) *m BfLift by rewrite mulmxA.
    rewrite row_mul row_mul (HCmRowEigen j) -scalemxAl.
    have -> : row j Cm *m BfLift = row j (Cm *m BfLift) by rewrite row_mul.
    by rewrite Dji mxE liftK.
  - by rewrite Hrow0S Dji mxE unlift_none.
have HBnewS : Bnew *m S = diag_mx Dg *m Bnew.
  apply/row_matrixP => i.
  rewrite row_mul (HeigenRow i).
  have -> : row i (diag_mx Dg *m Bnew) = row i (diag_mx Dg) *m Bnew by rewrite row_mul.
  by rewrite (Hdiagmxrow n.+1 Dg i) -scalemxAl -row_mul mul1mx.
exists Bnew, Dg.
split; first exact: HBnew.
by rewrite HBnewS -mulmxA HBnew mulmx1.
Qed.
