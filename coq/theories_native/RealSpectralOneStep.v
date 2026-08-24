(** * One full step of the real spectral theorem: an explicit (n+1)x(n+1)
    orthogonal matrix peeling off one real eigenvalue

    Tier D, opening result (2026-08-24). Everything built earlier this session
    (`RealEigenvectorExists.v`'s real eigenvector, `OrthogonalComplementBasis.v`'s
    `vbasis`, `GramSchmidtConstruct.v`'s `gram_schmidt`, `RestrictSymmetricInstance.v`'s
    `eigenvector_complement_intertwine`, and this same session's
    `VbasisIndependent.v` closing the exact-length gap) assembles here into a single
    theorem: for ANY symmetric `(n+1)x(n+1)` real matrix `S`, there is an EXPLICIT
    orthogonal matrix `Bfull` (rows an orthonormal basis of `R^(n+1)`) such that
    `Bfull *m S *m Bfull^T` is `a0` in the `(0,0)` corner, `0` off that corner's row
    and column, and an ordinary symmetric `n x n` matrix (`restrict` of `S`, Tier
    C's already-closed machinery) in the remaining block. This is exactly one
    recursive step of the real spectral theorem's standard induction ("peel one
    eigenvector, restrict to its orthogonal complement, recurse") -- the induction
    itself (Tier D's closure, repeating this step `n+1` times to build a full
    eigenbasis) is NOT attempted here, but this file turns that step, previously
    only prose in the plan file, into a concrete, machine-checked theorem for
    arbitrary dimension `n`.

    PROOF STRATEGY: rather than computing `Bfull *m S *m Bfull^T` entry-by-entry
    via case splits on `dotv`, this file first shows the INTERTWINING identity
    `Bfull *m S = D *m Bfull` for an explicitly-defined block-shaped `D` (the key
    lemma [ymul_Bfull] decomposes `y *m Bfull` for ANY row vector `y` into `y0 *:
    u_hat + y' *m Bn`, mirroring `RestrictSymmetricSubmatrix.v`'s
    `restrict_intertwine` pattern one level up); then `Bfull *m S *m Bfull^T = D *m
    Bfull *m Bfull^T = D` follows at once from [Bfull_orthogonal], and `D`'s
    entries are exactly the claimed block structure by construction.

    KEY DESIGN CHOICE avoiding `castmx` arithmetic almost entirely: the theorem is
    stated for `S : 'M[R]_n.+1` (a successor-shaped dimension), not a generic `n`
    with a side hypothesis `0 < n`. This makes `(n.+1).-1` reduce to `n` BY
    COMPUTATION (no lemma needed), so `vbasis n.+1 u k`'s Gram-Schmidt
    orthonormalization has exactly `n` elements (via `VbasisIndependent.v`'s
    `vbasis_gram_schmidt_size`), and `Bfull` is built by a single `\matrix_(i <
    n.+1, l < n.+1)` case split on `unlift ord0 i` (the standard mathcomp idiom for
    "is this the first row, or the `j`-th of the remaining `n`") instead of
    `col_mx`/`row_mx` block-stacking, which would need `1 + n = n.+1` arithmetic
    casts throughout. The one unavoidable cast (`Bn`, transporting `B`'s row-count
    `size ws` to the literal `n` `VbasisIndependent.v` proves it equals) is applied
    ONCE, up front, and its interaction with `mulmx` is handled by two small
    entrywise helper lemmas ([castmx_row_mulmx], [Bn_S_eq]) rather than a generic
    `castmx`-algebra library.

    Pure real linear algebra, no complex numbers -- no `rocq-mathcomp-real-closed`
    dependency, same profile as the rest of this Tier A-D thread.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad RealSpectralOneStep.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first; must be built after all of Tier A-C plus `VbasisIndependent.v`,
    `RealEigenvectorExists.v`, and `RestrictSymmetricInstance.v`). *)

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

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section RealSpectralOneStep.

Variable n : nat.
Variable S : 'M[R]_n.+1.
Hypothesis HS : S^T = S.
Variable u : 'rV[R]_n.+1.
Hypothesis Hu0 : u != 0.
Variable a0 : R.
Hypothesis Hu_eigen : u *m S = a0 *: u.
Variable k : 'I_n.+1.
Hypothesis Hk : u 0 k != 0.

Definition u_hat : 'rV[R]_n.+1 := normalize n.+1 u.
Definition ws : seq 'rV[R]_n.+1 := gram_schmidt n.+1 (vbasis n.+1 u k).
Definition Bmat : 'M[R]_(size ws, n.+1) := mxof n.+1 ws.

Lemma ws_size : size ws = n.
Proof. exact: vbasis_gram_schmidt_size n.+1 u k Hk. Qed.

Definition Bn : 'M[R]_(n, n.+1) := castmx (ws_size, erefl n.+1) Bmat.
Definition Brest : 'M[R]_n := restrict n n.+1 Bn S.

Definition Bfull : 'M[R]_n.+1 := \matrix_(i < n.+1, l < n.+1)
  (if unlift ord0 i is Some j then Bn j l else u_hat 0 l).

Definition D : 'M[R]_n.+1 := \matrix_(i < n.+1, i' < n.+1)
  match unlift ord0 i, unlift ord0 i' with
  | None, None => a0
  | Some j, Some j' => Brest j j'
  | _, _ => 0
  end.

Lemma Bfull_row0 (l : 'I_n.+1) : Bfull ord0 l = u_hat 0 l.
Proof. by rewrite mxE unlift_none. Qed.

Lemma Bfull_lift (j : 'I_n) (l : 'I_n.+1) : Bfull (lift ord0 j) l = Bn j l.
Proof. by rewrite mxE liftK. Qed.

Lemma Hortho_list : orthonormal_list n.+1 ws.
Proof. exact: gram_schmidt_orthonormal n.+1 _. Qed.

Lemma HBB : Bmat *m Bmat^T = 1%:M.
Proof. exact: mxof_gram n.+1 ws Hortho_list. Qed.

Lemma Bn_BnT : Bn *m Bn^T = 1%:M.
Proof.
rewrite /Bn trmx_cast.
apply/matrixP => i j.
have -> : (castmx (ws_size, erefl n.+1) Bmat *m castmx (erefl n.+1, ws_size) Bmat^T) i j
        = (Bmat *m Bmat^T) (cast_ord (esym ws_size) i) (cast_ord (esym ws_size) j).
  rewrite !mxE.
  apply: eq_bigr => l _.
  by rewrite !castmxE !cast_ord_id.
rewrite HBB !mxE.
by rewrite (inj_eq (@cast_ord_inj n (size ws) (esym ws_size))).
Qed.

Lemma Hu_hat_unit : dotv n.+1 u_hat u_hat = 1.
Proof. exact: normalize_unit n.+1 u Hu0. Qed.

Lemma Hu_hat_eigen : u_hat *m S = a0 *: u_hat.
Proof.
rewrite /u_hat /normalize -scalemxAl Hu_eigen scalerA scalerA.
by rewrite mulrC.
Qed.

Lemma ws_orth_u : forall w, w \in ws -> dotv n.+1 w u = 0.
Proof.
move=> w Hw.
have Hvs_orth : forall v, v \in vbasis n.+1 u k -> dotv n.+1 v u = 0
  := vbasis_all_orthogonal n.+1 u k Hk.
have Hin_vs : in_span n.+1 (vbasis n.+1 u k) w.
  case: (gram_schmidt_same_span n.+1 (vbasis n.+1 u k)) => [Hfwd _].
  apply: Hfwd.
  exact: mem_in_span n.+1 ws w Hw.
exact: in_span_orthogonal n.+1 (vbasis n.+1 u k) u w Hvs_orth Hin_vs.
Qed.

Lemma Bn_row_orth (j : 'I_n) : dotv n.+1 (row j Bn) u_hat = 0.
Proof.
have -> : row j Bn = nth 0 ws (cast_ord (esym ws_size) j).
  apply/rowP => l.
  by rewrite mxE /Bn castmxE !cast_ord_id /Bmat mxE.
rewrite /u_hat /normalize dotv_sym dotv_scale_l dotv_sym.
have -> : dotv n.+1 (nth 0 ws (cast_ord (esym ws_size) j)) u = 0.
  apply: ws_orth_u; apply: mem_nth; rewrite ltn_ord //.
by rewrite mulr0.
Qed.

Lemma ymul_Bfull (y : 'rV[R]_n.+1) (l : 'I_n.+1) :
  (y *m Bfull) 0 l = y 0 ord0 * u_hat 0 l
                      + ((\row_j y 0 (lift ord0 j) : 'rV[R]_n) *m Bn) 0 l.
Proof.
rewrite !mxE (big_ord_recl n) /=.
congr (_ + _).
  by rewrite Bfull_row0 mxE.
apply: eq_bigr => j _.
by rewrite mxE Bfull_lift.
Qed.

Theorem Bfull_orthogonal : Bfull *m Bfull^T = 1%:M.
Proof.
apply/matrixP => i i'.
have -> : (Bfull *m Bfull^T) i i' = dotv n.+1 (row i Bfull) (row i' Bfull).
  rewrite /dotv !mxE.
  apply: eq_bigr => l _.
  by rewrite !mxE.
have HrowE : forall x : 'I_n.+1, row x Bfull
    = if unlift ord0 x is Some j then row j Bn else u_hat.
  move=> x; apply/rowP => l.
  rewrite mxE.
  case: (unliftP ord0 x) => [j Dj | Dj].
    by rewrite Dj Bfull_lift mxE.
  by rewrite Dj Bfull_row0.
rewrite (HrowE i) (HrowE i') mxE.
case: (unliftP ord0 i) => [j Dj | Dj]; case: (unliftP ord0 i') => [j' Dj' | Dj'].
- have -> : dotv n.+1 (row j Bn) (row j' Bn) = (j == j')%:R.
    have := Bn_BnT.
    move/matrixP => /(_ j j'); rewrite !mxE => <-.
    rewrite /dotv mxE; apply: eq_bigr => l _; by rewrite !mxE.
  by rewrite Dj Dj' (inj_eq (@lift_inj n.+1 ord0)).
- rewrite (Bn_row_orth j).
  by rewrite Dj Dj' eq_sym (negbTE (neq_lift ord0 j)).
- rewrite dotv_sym (Bn_row_orth j').
  by rewrite Dj Dj' (negbTE (neq_lift ord0 j')).
- by rewrite Dj Dj' eqxx Hu_hat_unit.
Qed.

Lemma castmx_row_mulmx (q r : nat) (A : 'M[R]_(size ws, q)) (C : 'M[R]_(q, r)) :
  castmx (ws_size, erefl q) A *m C = castmx (ws_size, erefl r) (A *m C).
Proof.
apply/matrixP => i l.
have -> : (castmx (ws_size, erefl q) A *m C) i l
        = (A *m C) (cast_ord (esym ws_size) i) l.
  rewrite !mxE.
  apply: eq_bigr => j _.
  by rewrite castmxE cast_ord_id.
by rewrite castmxE cast_ord_id.
Qed.

Lemma castmx_col_mulmx (p q : nat) (C : 'M[R]_(p, q)) (A : 'M[R]_(q, size ws)) :
  C *m castmx (erefl q, ws_size) A = castmx (erefl p, ws_size) (C *m A).
Proof.
apply/matrixP => i l.
have -> : (C *m castmx (erefl q, ws_size) A) i l
        = (C *m A) i (cast_ord (esym ws_size) l).
  rewrite !mxE.
  apply: eq_bigr => j _.
  by rewrite castmxE cast_ord_id.
by rewrite castmxE cast_ord_id.
Qed.

Lemma cast_ord_pi (m0 n0 : nat) (e1 e2 : m0 = n0) (i : 'I_m0) :
  cast_ord e1 i = cast_ord e2 i.
Proof. by rewrite (eq_irrelevance e1 e2). Qed.

Lemma Brest_eq : Brest = castmx (ws_size, ws_size)
  (restrict (size ws) n.+1 Bmat S).
Proof.
rewrite /Brest /restrict /Bn.
rewrite trmx_cast (castmx_row_mulmx n.+1 n.+1 Bmat S).
rewrite (castmx_col_mulmx n n.+1 (castmx (ws_size, erefl n.+1) (Bmat *m S)) Bmat^T).
rewrite (castmx_row_mulmx n.+1 (size ws) (Bmat *m S) Bmat^T).
rewrite castmx_comp.
apply/matrixP => i l.
rewrite !castmxE.
by rewrite (cast_ord_pi _ _ _ (esym ws_size)) (cast_ord_pi _ _ _ (esym ws_size)).
Qed.

Lemma castmx_mulmx_share (p r : nat) (A : 'M[R]_(p, size ws)) (B : 'M[R]_(size ws, r)) :
  castmx (erefl p, ws_size) A *m castmx (ws_size, erefl r) B = A *m B.
Proof.
apply/matrixP => i l.
rewrite !mxE.
rewrite (reindex_onto (cast_ord (esym ws_size)) (cast_ord ws_size)
  (fun j _ => cast_ordK ws_size j)).
apply: eq_big => [j | j _].
  by rewrite cast_ordKV eqxx.
by rewrite !castmxE !cast_ord_id.
Qed.

Lemma Bn_S_eq : Bn *m S = Brest *m Bn.
Proof.
have Hinter := eigenvector_complement_intertwine n.+1 S HS u a0 Hu_eigen k Hk.
rewrite -/ws -/Bmat in Hinter.
have HLHS : Bn *m S = castmx (ws_size, erefl n.+1) (restrict (size ws) n.+1 Bmat S *m Bmat).
  by rewrite /Bn (castmx_row_mulmx n.+1 n.+1 Bmat S) Hinter.
have HRHS : Brest *m Bn = castmx (ws_size, erefl n.+1) (restrict (size ws) n.+1 Bmat S *m Bmat).
  rewrite Brest_eq.
  have -> : castmx (ws_size, ws_size) (restrict (size ws) n.+1 Bmat S)
          = castmx (erefl n, ws_size)
              (castmx (ws_size, erefl (size ws)) (restrict (size ws) n.+1 Bmat S)).
    rewrite castmx_comp.
    apply/matrixP => i l.
    rewrite !castmxE /=.
    by rewrite ?(cast_ord_pi _ _ _ (esym ws_size)).
  rewrite /Bn (castmx_mulmx_share n n.+1 (castmx (ws_size, erefl (size ws))
    (restrict (size ws) n.+1 Bmat S)) Bmat).
  exact: (castmx_row_mulmx (size ws) n.+1 (restrict (size ws) n.+1 Bmat S) Bmat).
by rewrite HLHS HRHS.
Qed.

Theorem Bfull_S_eq : Bfull *m S = D *m Bfull.
Proof.
apply/matrixP => i l.
rewrite !mxE.
case: (unliftP ord0 i) => [j Dji | Dji]; rewrite Dji.
- have -> : \sum_j0 Bfull (lift ord0 j) j0 * S j0 l = (Bn *m S) j l.
    rewrite mxE; apply: eq_bigr => j0 _; by rewrite Bfull_lift.
  rewrite Bn_S_eq.
  rewrite (big_ord_recl n (fun j0 => D (lift ord0 j) j0 * Bfull j0 l)) /=.
  have -> : D (lift ord0 j) ord0 = 0 by rewrite mxE liftK unlift_none.
  rewrite mul0r add0r mxE.
  apply: eq_bigr => j0 _.
  have -> : D (lift ord0 j) (lift ord0 j0) = Brest j j0.
    by rewrite mxE liftK liftK.
  by rewrite Bfull_lift.
- have -> : \sum_j0 Bfull ord0 j0 * S j0 l = (u_hat *m S) 0 l.
    rewrite mxE; apply: eq_bigr => j0 _; by rewrite Bfull_row0 mxE.
  rewrite Hu_hat_eigen mxE.
  rewrite (big_ord_recl n (fun j0 => D ord0 j0 * Bfull j0 l)) /=.
  have -> : D ord0 ord0 = a0 by rewrite mxE !unlift_none.
  have -> : \sum_(i0 < n) D ord0 (lift ord0 i0) * Bfull (lift ord0 i0) l = 0.
    rewrite big1 // => i0 _.
    have -> : D ord0 (lift ord0 i0) = 0 by rewrite mxE unlift_none liftK.
    by rewrite mul0r.
  by rewrite addr0 Bfull_row0.
Qed.

Theorem Bfull_conjugate_S : Bfull *m S *m Bfull^T = D.
Proof. by rewrite Bfull_S_eq -mulmxA Bfull_orthogonal mulmx1. Qed.

Theorem real_spectral_one_step_core :
  exists Bf : 'M[R]_n.+1, Bf *m Bf^T = 1%:M /\ Bf *m S *m Bf^T = D.
Proof. exists Bfull; split; [exact: Bfull_orthogonal | exact: Bfull_conjugate_S]. Qed.

End RealSpectralOneStep.

Theorem real_spectral_one_step (n : nat) (S : 'M[R]_n.+1) (HS : S^T = S) :
  exists (Bf : 'M[R]_n.+1) (a0 : R) (Br : 'M[R]_n),
    Bf *m Bf^T = 1%:M /\ Br^T = Br /\
    forall i i' : 'I_n.+1,
      (Bf *m S *m Bf^T) i i' =
        match unlift ord0 i, unlift ord0 i' with
        | None, None => a0
        | Some j, Some j' => Br j j'
        | _, _ => 0
        end.
Proof.
have Ssym : forall i j, S i j = S j i.
  move=> i j; by rewrite -{1}HS mxE.
have [u [Hu0 [a0 Hu_eigen]]] := real_eigenvector_exists n.+1 S Ssym isT.
have [k Hk] := nonzero_has_nonzero_entry n.+1 u Hu0.
exists (Bfull n u k Hk), a0, (Brest n S u k Hk).
split.
  exact: Bfull_orthogonal n u Hu0 k Hk.
split.
  exact: restrict_sym n n.+1 (Bn n u k Hk) S HS.
move=> i i'.
have -> : (Bfull n u k Hk *m S *m (Bfull n u k Hk)^T) i i'
        = D n S u a0 k Hk i i'.
  by rewrite (Bfull_conjugate_S n S HS u Hu0 a0 Hu_eigen k Hk).
by rewrite mxE.
Qed.
