(**********************************************************************)
(* TwoRegionRealizesRankOne.v                                          *)
(*                                                                     *)
(* Mechanizes the realizability step of Observacion 10 (Apendice G.12   *)
(* of manuscript/paper.md): the rank-1 covariances that a field of      *)
(* Definicion 1 actually REALIZES already span Sym(d).                  *)
(*                                                                     *)
(* Why this file exists, and why it is not a duplicate of              *)
(* GradientTiedReadUniqueness.v.  That file proves the algebra: IF the  *)
(* symmetry of A (u u^T) Wq holds for every u, THEN it holds for every  *)
(* symmetric Sigma (rank1_symmetry_extends_via_span), and hence         *)
(* A = c Wq^T with c unique.  Its hypothesis quantifies over every      *)
(* outer square u u^T -- but the paper's statement only ever gets to    *)
(* observe the covariances a real two-player field PRODUCES, namely     *)
(* Cov_w(C,C) with w a softmax over the valencias.  Whether those       *)
(* realizable covariances reach the u u^T was, until now, the step the  *)
(* paper itself declared unmechanized: un argumento de realizabilidad  *)
(* combinatoria, no de algebra lineal.                                  *)
(*                                                                     *)
(* They do, and R = 2 suffices.  With two regions the weighted          *)
(* covariance collapses to                                             *)
(*                                                                     *)
(*     Cov_w(C,C) = w1 w2 (x - y)(x - y)^T,                             *)
(*                                                                     *)
(* a STRICTLY POSITIVE multiple of an arbitrary outer square: the       *)
(* softmax weights are positive because exp is, and x - y ranges over   *)
(* all of R^d because rank(Wk) = d makes the conditions free.  The      *)
(* symmetry condition is linear and homogeneous in Sigma, so the        *)
(* positive factor divides out and the realizable family carries the    *)
(* same information as the full {u u^T}.                                *)
(*                                                                     *)
(* Nothing here is assumed that the paper claims to prove.  The softmax *)
(* half is real: sm2 IS the two-region softmax and its positivity is     *)
(* derived from exp_pos.  The freedom of the conditions is real too --   *)
(* section 5 does not stop at "the conditions are free", it exhibits the *)
(* REGIONS e1, e2 that realize a prescribed direction, from a two-sided  *)
(* witness for Wk in exactly the form GradientTiedReadUniqueness.v uses  *)
(* for Wq.  For a square matrix that witness and rank(Wk) = d are the    *)
(* same hypothesis; only the derivation of one from the other needs a    *)
(* rank/SVD library this WASM build does not carry.                      *)
(*                                                                     *)
(* Verification: run                                                   *)
(* `./coq/check.sh theories/TwoRegionRealizesRankOne.v`.                *)
(**********************************************************************)

Require Import Reals Lra Lia Arith.
Require Import Libertad.RankOnePrimitives.
Require Import Libertad.GradientTiedReadUniqueness.
Open Scope R_scope.

(* ================================================================== *)
(* 1. The two-region softmax, with its weights proved positive.        *)
(*    No hypothesis on T is needed: exp is positive everywhere, so the *)
(*    partition function is positive whatever the temperature.         *)
(* ================================================================== *)

Definition sm2 (a1 a2 T : R) : R :=
  exp (a1 / T) / (exp (a1 / T) + exp (a2 / T)).

Lemma sm2_denom_pos (a1 a2 T : R) : 0 < exp (a1 / T) + exp (a2 / T).
Proof.
  pose proof (exp_pos (a1 / T)). pose proof (exp_pos (a2 / T)). lra.
Qed.

Lemma sm2_pos (a1 a2 T : R) : 0 < sm2 a1 a2 T.
Proof.
  unfold sm2. apply Rdiv_lt_0_compat.
  - apply exp_pos.
  - apply sm2_denom_pos.
Qed.

Lemma sm2_complementary (a1 a2 T : R) : sm2 a1 a2 T + sm2 a2 a1 T = 1.
Proof.
  unfold sm2.
  pose proof (sm2_denom_pos a1 a2 T) as Hd.
  field. lra.
Qed.

(* ================================================================== *)
(* 2. The two-region weighted covariance, and its collapse to a        *)
(*    scaled outer square.                                             *)
(* ================================================================== *)

Definition vdiff (x y : Vec) : Vec := fun i => x i - y i.

Definition cov2 (w1 w2 : R) (x y : Vec) : Mat :=
  fun i j =>
    w1 * (x i * x j) + w2 * (y i * y j)
    - (w1 * x i + w2 * y i) * (w1 * x j + w2 * y j).

(* Cov_w(C,C) = w1 w2 (x-y)(x-y)^T.  The only input is w1 + w2 = 1;    *)
(* the cross terms cancel by 1 - w1 = w2 and 1 - w2 = w1.              *)
Theorem cov2_is_scaled_outer (w1 w2 : R) (x y : Vec) (n : nat) :
  w1 + w2 = 1 ->
  Meq n (cov2 w1 w2 x y) (mscale (w1 * w2) (outer (vdiff x y) (vdiff x y))).
Proof.
  intros Hsum i j _ _.
  unfold cov2, mscale, outer, vdiff.
  replace w2 with (1 - w1) by lra. ring.
Qed.

(* The realizable family reaches every outer square, up to a strictly  *)
(* positive factor.  Taking y = 0 makes x - y = x, so x itself is the  *)
(* arbitrary direction.                                                *)
Theorem outer_square_is_realizable (n : nat) (u : Vec) (a1 a2 T : R) :
  let w1 := sm2 a1 a2 T in
  let w2 := sm2 a2 a1 T in
  0 < w1 * w2 /\
  Meq n (cov2 w1 w2 u (fun _ => 0)) (mscale (w1 * w2) (outer u u)).
Proof.
  intros w1 w2. split.
  - apply Rmult_lt_0_compat; apply sm2_pos.
  - assert (Hsum : w1 + w2 = 1) by apply sm2_complementary.
    intros i j Hi Hj.
    rewrite (cov2_is_scaled_outer w1 w2 u (fun _ => 0) n Hsum i j Hi Hj).
    unfold mscale, outer, vdiff. ring.
Qed.

(* ================================================================== *)
(* 3. Pulling a scalar through A Sigma Wq, and dividing it out of a    *)
(*    symmetry statement.  This is what makes the positive factor      *)
(*    w1 w2 harmless.                                                  *)
(* ================================================================== *)

Lemma mmul3_mscale (n : nat) (A S Wq : Mat) (c : R) (i j : nat) :
  mmul n (mmul n A (mscale c S)) Wq i j
  = c * (mmul n (mmul n A S) Wq i j).
Proof.
  unfold mmul, mscale.
  transitivity (sum_f_R0 (fun k => c * (sum_f_R0 (fun r => A i r * S r k) n * Wq k j)) n).
  - apply sum_f_R0_ext. intros k _.
    transitivity ((c * sum_f_R0 (fun r => A i r * S r k) n) * Wq k j).
    + f_equal. rewrite <- (sum_f_R0_scal_l (fun r => A i r * S r k) c n).
      apply sum_f_R0_ext. intros r _. ring.
    + ring.
  - rewrite <- (sum_f_R0_scal_l
                  (fun k => sum_f_R0 (fun r => A i r * S r k) n * Wq k j) c n).
    reflexivity.
Qed.

Lemma symmetry_of_scaled (n : nat) (A S Wq : Mat) (c : R) :
  c <> 0 ->
  Meq n (transp (mmul n (mmul n A (mscale c S)) Wq))
        (mmul n (mmul n A (mscale c S)) Wq) ->
  Meq n (transp (mmul n (mmul n A S) Wq))
        (mmul n (mmul n A S) Wq).
Proof.
  intros Hc H i j Hi Hj.
  specialize (H i j Hi Hj). unfold transp in *.
  rewrite (mmul3_mscale n A S Wq c j i) in H.
  rewrite (mmul3_mscale n A S Wq c i j) in H.
  apply (Rmult_eq_reg_l c); [exact H | exact Hc].
Qed.

Lemma symmetry_transport (n : nat) (A S S' Wq : Mat) :
  Meq n S S' ->
  Meq n (transp (mmul n (mmul n A S) Wq))
        (mmul n (mmul n A S) Wq) ->
  Meq n (transp (mmul n (mmul n A S') Wq))
        (mmul n (mmul n A S') Wq).
Proof.
  intros HS H.
  assert (Hm : forall i j, (i <= n)%nat -> (j <= n)%nat ->
                 mmul n (mmul n A S) Wq i j = mmul n (mmul n A S') Wq i j).
  { intros i j Hi Hj. unfold mmul.
    apply sum_f_R0_ext. intros k Hk.
    assert (Hkn : (k <= n)%nat) by lia.
    f_equal. apply sum_f_R0_ext. intros r Hr.
    assert (Hrn : (r <= n)%nat) by lia.
    rewrite (HS r k Hrn Hkn). reflexivity. }
  intros i j Hi Hj. unfold transp in *.
  rewrite <- (Hm j i Hj Hi). rewrite <- (Hm i j Hi Hj).
  apply (H i j Hi Hj).
Qed.

(* ================================================================== *)
(* 4. The payoff.  Symmetry observed on the covariances a two-region   *)
(*    field actually produces already forces symmetry on all of        *)
(*    Sym(d) -- which is the hypothesis from which                     *)
(*    GradientTiedReadUniqueness.v concludes A = c Wq^T with c unique. *)
(* ================================================================== *)

Theorem two_region_symmetry_covers_every_outer_square (n : nat) (A Wq : Mat)
  (H : forall (x y : Vec) (a1 a2 T : R),
         Meq n (transp (mmul n (mmul n A (cov2 (sm2 a1 a2 T) (sm2 a2 a1 T) x y)) Wq))
               (mmul n (mmul n A (cov2 (sm2 a1 a2 T) (sm2 a2 a1 T) x y)) Wq)) :
  forall u : Vec,
    Meq n (transp (mmul n (mmul n A (outer u u)) Wq))
          (mmul n (mmul n A (outer u u)) Wq).
Proof.
  intro u.
  (* Any valencias will do; pick a1 = a2 = T = 0, so both weights are 1/2. *)
  pose (w1 := sm2 0 0 0). pose (w2 := sm2 0 0 0).
  assert (Hpos : 0 < w1 * w2).
  { unfold w1, w2. apply Rmult_lt_0_compat; apply sm2_pos. }
  assert (Hcov := cov2_is_scaled_outer w1 w2 u (fun _ => 0) n).
  assert (Hsum : w1 + w2 = 1).
  { unfold w1, w2. apply sm2_complementary. }
  specialize (Hcov Hsum).
  (* cov2 w1 w2 u 0 = (w1 w2) (u u^T), because vdiff u 0 = u. *)
  assert (Hcov' : Meq n (cov2 w1 w2 u (fun _ => 0)) (mscale (w1 * w2) (outer u u))).
  { intros i j Hi Hj. rewrite (Hcov i j Hi Hj).
    unfold mscale, outer, vdiff. ring. }
  (* The observed symmetry, transported onto the scaled outer square. *)
  assert (Hobs := H u (fun _ => 0) 0 0 0).
  assert (Hscaled : Meq n
            (transp (mmul n (mmul n A (mscale (w1 * w2) (outer u u))) Wq))
            (mmul n (mmul n A (mscale (w1 * w2) (outer u u))) Wq)).
  { apply (symmetry_transport n A (cov2 w1 w2 u (fun _ => 0))
                                (mscale (w1 * w2) (outer u u)) Wq Hcov' Hobs). }
  apply (symmetry_of_scaled n A (outer u u) Wq (w1 * w2)); [lra | exact Hscaled].
Qed.

(* Composed with rank1_symmetry_extends_via_span, this closes the gap: *)
(* what a real two-region field lets you observe is exactly as strong  *)
(* as symmetry on all of Sym(d).                                       *)
Theorem realizable_symmetry_extends_to_sym (n : nat) (A Wq : Mat)
  (H : forall (x y : Vec) (a1 a2 T : R),
         Meq n (transp (mmul n (mmul n A (cov2 (sm2 a1 a2 T) (sm2 a2 a1 T) x y)) Wq))
               (mmul n (mmul n A (cov2 (sm2 a1 a2 T) (sm2 a2 a1 T) x y)) Wq)) :
  forall Sigma : Mat, Msym n Sigma ->
    Meq n (transp (mmul n (mmul n A Sigma) Wq))
          (mmul n (mmul n A Sigma) Wq).
Proof.
  apply rank1_symmetry_extends_via_span.
  apply two_region_symmetry_covers_every_outer_square. exact H.
Qed.

(* ================================================================== *)
(* 5. The conditions are free BECAUSE the regions are.                 *)
(*                                                                     *)
(*    Sections 1-4 quantify over the conditions x, y directly.  But a  *)
(*    field of Definicion 1 does not get to name its conditions: it    *)
(*    names REGIONS e_i, and reads C_i = Wk e_i off them.  Quantifying *)
(*    over x and y is therefore only legitimate if every prescribed    *)
(*    condition is actually reachable that way, which is what          *)
(*    rank(Wk) = d buys.  Rather than leave that as a note, we take    *)
(*    the right-inverse witness (equivalent to rank(Wk) = d for a      *)
(*    square Wk, and the same device the parent file uses for Wq) and  *)
(*    EXHIBIT the two regions.                                         *)
(* ================================================================== *)

Section ConditionsAreFree.

Variable n : nat.
Variable Wk Wkinv : Mat.
Hypothesis Wk_right_inv : Meq n (mmul n Wk Wkinv) delta.

(* Every prescribed condition C is read off an actual region. *)
Theorem every_condition_comes_from_a_region (C : Vec) :
  forall i, (i <= n)%nat -> mvec n Wk (mvec n Wkinv C) i = C i.
Proof.
  intros i Hi.
  rewrite (mvec_compose n Wk Wkinv C i).
  rewrite (mvec_ext n (mmul n Wk Wkinv) delta Wk_right_inv C i Hi).
  apply mvec_id. exact Hi.
Qed.

Lemma zero_region_gives_zero_condition (i : nat) :
  mvec n Wk (fun _ => 0) i = 0.
Proof.
  unfold mvec. apply sum_f_R0_zero. intros k _. ring.
Qed.

(* The statement the paper actually needs: for any direction u and any  *)
(* valencias, TWO REGIONS exist whose realized covariance is a strictly *)
(* positive multiple of u u^T.  No condition is named directly.         *)
Theorem regions_realize_every_outer_square (u : Vec) (a1 a2 T : R) :
  exists e1 e2 : Vec,
    (forall i, (i <= n)%nat -> mvec n Wk e1 i = u i)
    /\ (forall i, (i <= n)%nat -> mvec n Wk e2 i = 0)
    /\ 0 < sm2 a1 a2 T * sm2 a2 a1 T
    /\ Meq n (cov2 (sm2 a1 a2 T) (sm2 a2 a1 T) (mvec n Wk e1) (mvec n Wk e2))
             (mscale (sm2 a1 a2 T * sm2 a2 a1 T) (outer u u)).
Proof.
  exists (mvec n Wkinv u), (fun _ => 0).
  assert (H1 : forall i, (i <= n)%nat -> mvec n Wk (mvec n Wkinv u) i = u i)
    by (apply every_condition_comes_from_a_region).
  assert (H2 : forall i, (i <= n)%nat -> mvec n Wk (fun _ => 0) i = 0)
    by (intros i _; apply zero_region_gives_zero_condition).
  assert (Hsum : sm2 a1 a2 T + sm2 a2 a1 T = 1) by apply sm2_complementary.
  assert (Hpos : 0 < sm2 a1 a2 T * sm2 a2 a1 T)
    by (apply Rmult_lt_0_compat; apply sm2_pos).
  repeat split; try assumption.
  intros i j Hi Hj.
  unfold cov2, mscale, outer.
  rewrite (H1 i Hi), (H1 j Hj), (H2 i Hi), (H2 j Hj).
  replace (sm2 a2 a1 T) with (1 - sm2 a1 a2 T) by lra. ring.
Qed.

End ConditionsAreFree.

(* ================================================================== *)
(* 6. The composition -- WITHOUT it, sections 4 and 5 are two          *)
(*    unrelated theorems.                                              *)
(*                                                                     *)
(*    Section 4's hypothesis quantifies over CONDITIONS x, y directly, *)
(*    so Wk never appears in it: it says nothing about what a field    *)
(*    can actually observe. Section 5 exhibits the regions but nothing *)
(*    uses it. The claim that what a real two-region field lets you    *)
(*    observe is as strong as symmetry on all of Sym(d) is only        *)
(*    earned once the two are joined, which is what follows: the       *)
(*    hypothesis below ranges over REGIONS e1, e2, and Wk appears in   *)
(*    it, so the statement is about a field of Definicion 1 rather     *)
(*    than about conditions somebody got to name.                      *)
(*                                                                     *)
(*    The temperature is universally quantified under 0 < T and the    *)
(*    proof instantiates at T = 1.  This matters: sm2 a1 a2 0 reduces  *)
(*    to 1/2 only because Coq defines x/0 as 0, and T = 0 is not a     *)
(*    temperature any field has.  Requiring 0 < T WEAKENS the          *)
(*    hypothesis and therefore STRENGTHENS the theorem.                *)
(* ================================================================== *)

Theorem regions_symmetry_extends_to_sym
  (n : nat) (A Wq Wk Wkinv : Mat)
  (Hinv : Meq n (mmul n Wk Wkinv) delta)
  (H : forall (e1 e2 : Vec) (a1 a2 T : R),
         0 < T ->
         Meq n (transp (mmul n (mmul n A
                 (cov2 (sm2 a1 a2 T) (sm2 a2 a1 T)
                       (mvec n Wk e1) (mvec n Wk e2))) Wq))
               (mmul n (mmul n A
                 (cov2 (sm2 a1 a2 T) (sm2 a2 a1 T)
                       (mvec n Wk e1) (mvec n Wk e2))) Wq)) :
  forall Sigma : Mat, Msym n Sigma ->
    Meq n (transp (mmul n (mmul n A Sigma) Wq))
          (mmul n (mmul n A Sigma) Wq).
Proof.
  apply rank1_symmetry_extends_via_span.
  intro u.
  destruct (regions_realize_every_outer_square n Wk Wkinv Hinv u 0 0 1)
    as [e1 [e2 [_ [_ [Hpos Hcov]]]]].
  assert (Hobs := H e1 e2 0 0 1 Rlt_0_1).
  assert (Hscaled : Meq n
      (transp (mmul n (mmul n A
          (mscale (sm2 0 0 1 * sm2 0 0 1) (outer u u))) Wq))
      (mmul n (mmul n A
          (mscale (sm2 0 0 1 * sm2 0 0 1) (outer u u))) Wq)).
  { apply (symmetry_transport n A
             (cov2 (sm2 0 0 1) (sm2 0 0 1) (mvec n Wk e1) (mvec n Wk e2))
             (mscale (sm2 0 0 1 * sm2 0 0 1) (outer u u)) Wq Hcov Hobs). }
  apply (symmetry_of_scaled n A (outer u u) Wq (sm2 0 0 1 * sm2 0 0 1));
    [ lra | exact Hscaled ].
Qed.
