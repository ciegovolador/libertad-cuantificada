(**********************************************************************)
(* DisonanciaRankChain.v (WASM)                                       *)
(*                                                                     *)
(* WASM-portable (no mathcomp) port of                                *)
(* coq/theories_native/DisonanciaRankChain.v: closes the two links     *)
(* sources/disonancia-rango-ape-demostrado.md's Sec 7 declared NOT     *)
(* mechanized -- rank(XY) <= rank(X) propagated to the cross block,    *)
(* and the final substitution A_PE = J_PE under S_J = 0 -- ending in   *)
(* rank(A_PE) <= 1 for the paper's 2x2 blocks (Sec 8.5-8.6).           *)
(*                                                                     *)
(* Scope decision: everything here is specialized to the 2x2 case      *)
(* (n = 1 in this project's sum_f_R0 convention), matching the source  *)
(* file's own DP, DE, QP, JEP : R^(2x2).  This lets the singular-       *)
(* matrix step be proved by an EXPLICIT adjugate/determinant formula   *)
(* instead of a general rank/SVD library (which this project's WASM    *)
(* build does not have) -- the same kind of scope trade this project's *)
(* RankOnePrimitives.v documents for its own rank facts.  The rank(XY) *)
(* <= rank(X) step itself reuses RankOnePrimitives.v's                 *)
(* rank_le_1_mmul_right/left directly, exactly as that file's header   *)
(* says it exists to let this file do.                                 *)
(*                                                                     *)
(* Verification: run                                                  *)
(* `./coq/check.sh theories/DisonanciaRankChain.v`.                    *)
(**********************************************************************)

Require Import Reals Lra Lia Arith.
Require Import Libertad.RankOnePrimitives.
Open Scope R_scope.

(* ================================================================== *)
(* 0. Small helpers, local to this file (see GradientTiedReadUniqueness.v *)
(*    for the same pattern: kept out of RankOnePrimitives.v so that     *)
(*    file stays exactly the targeted kit its own header describes).    *)
(* ================================================================== *)

Definition Zmat : Mat := fun _ _ => 0.
Definition Msub (M P : Mat) : Mat := fun i j => M i j - P i j.

Lemma delta_sym (i k : nat) : delta i k = delta k i.
Proof.
  unfold delta.
  destruct (Nat.eq_dec k i) as [Heq1 | Hne1]; destruct (Nat.eq_dec i k) as [Heq2 | Hne2];
    try reflexivity; exfalso; lia.
Qed.

Lemma delta01 : delta 0%nat 1%nat = 0.
Proof. apply delta_offdiag. lia. Qed.

Lemma delta10 : delta 1%nat 0%nat = 0.
Proof. apply delta_offdiag. lia. Qed.

Lemma mmul_id_l (n : nat) (M : Mat) : Meq n (mmul n delta M) M.
Proof.
  intros i j Hi Hj. unfold mmul.
  apply (sum_delta (fun k => M k j) i n Hi).
Qed.

Lemma mmul_id_r (n : nat) (M : Mat) : Meq n (mmul n M delta) M.
Proof.
  intros i j Hi Hj. unfold mmul.
  transitivity (sum_f_R0 (fun k => delta j k * M i k) n).
  - apply sum_f_R0_ext. intros k _. rewrite (delta_sym k j). ring.
  - apply sum_delta. exact Hj.
Qed.

Lemma mmul_assoc (n : nat) (M P Q : Mat) :
  Meq n (mmul n (mmul n M P) Q) (mmul n M (mmul n P Q)).
Proof.
  intros i j Hi Hj. unfold mmul.
  transitivity (sum_f_R0 (fun k => sum_f_R0 (fun l => M i l * P l k) n * Q k j) n).
  - apply sum_f_R0_ext. intros k _. reflexivity.
  - transitivity (sum_f_R0 (fun k => sum_f_R0 (fun l => M i l * P l k * Q k j) n) n).
    + apply sum_f_R0_ext. intros k _. symmetry. apply sum_f_R0_scal_r.
    + transitivity (sum_f_R0 (fun l => sum_f_R0 (fun k => M i l * P l k * Q k j) n) n).
      * apply sum_f_R0_swap.
      * apply sum_f_R0_ext. intros l _.
        transitivity (sum_f_R0 (fun k => M i l * (P l k * Q k j)) n).
        -- apply sum_f_R0_ext. intros k _. ring.
        -- apply sum_f_R0_scal_l.
Qed.

Lemma mmul_zero_l (n : nat) (M : Mat) : Meq n (mmul n Zmat M) Zmat.
Proof.
  intros i j Hi Hj. unfold mmul, Zmat. apply sum_f_R0_zero. intros k _. ring.
Qed.

Lemma mmul_zero_r (n : nat) (M : Mat) : Meq n (mmul n M Zmat) Zmat.
Proof.
  intros i j Hi Hj. unfold mmul, Zmat. apply sum_f_R0_zero. intros k _. ring.
Qed.

Lemma mmul1_unfold (M P : Mat) (i j : nat) :
  mmul 1 M P i j = M i 0%nat * P 0%nat j + M i 1%nat * P 1%nat j.
Proof. unfold mmul. simpl. ring. Qed.

(* Five-term regrouping: A1 (A2 A3 A4) A5 = ((A1 A2) A3) (A4 A5).       *)
Lemma mmul5_regroup (n : nat) (A1 A2 A3 A4 A5 : Mat) :
  Meq n (mmul n (mmul n A1 (mmul n (mmul n A2 A3) A4)) A5)
        (mmul n (mmul n (mmul n A1 A2) A3) (mmul n A4 A5)).
Proof.
  assert (F1 : Meq n (mmul n A1 (mmul n (mmul n A2 A3) A4))
                      (mmul n A1 (mmul n A2 (mmul n A3 A4)))).
  { apply mmul_ext_r. apply mmul_assoc. }
  assert (F2 : Meq n (mmul n A1 (mmul n A2 (mmul n A3 A4)))
                      (mmul n (mmul n A1 A2) (mmul n A3 A4))).
  { apply Meq_sym. apply mmul_assoc. }
  assert (G : Meq n (mmul n A1 (mmul n (mmul n A2 A3) A4))
                     (mmul n (mmul n A1 A2) (mmul n A3 A4))).
  { apply (Meq_trans n (mmul n A1 (mmul n (mmul n A2 A3) A4))
                        (mmul n A1 (mmul n A2 (mmul n A3 A4)))
                        (mmul n (mmul n A1 A2) (mmul n A3 A4))).
    - exact F1.
    - exact F2. }
  assert (H1 : Meq n (mmul n (mmul n A1 (mmul n (mmul n A2 A3) A4)) A5)
                      (mmul n (mmul n (mmul n A1 A2) (mmul n A3 A4)) A5)).
  { apply mmul_ext_l. exact G. }
  assert (F3 : Meq n (mmul n (mmul n (mmul n A1 A2) (mmul n A3 A4)) A5)
                      (mmul n (mmul n A1 A2) (mmul n (mmul n A3 A4) A5))).
  { apply mmul_assoc. }
  assert (F4 : Meq n (mmul n (mmul n A3 A4) A5) (mmul n A3 (mmul n A4 A5))).
  { apply mmul_assoc. }
  assert (F5 : Meq n (mmul n (mmul n A1 A2) (mmul n (mmul n A3 A4) A5))
                      (mmul n (mmul n A1 A2) (mmul n A3 (mmul n A4 A5)))).
  { apply mmul_ext_r. exact F4. }
  assert (F6 : Meq n (mmul n (mmul n A1 A2) (mmul n A3 (mmul n A4 A5)))
                      (mmul n (mmul n (mmul n A1 A2) A3) (mmul n A4 A5))).
  { apply Meq_sym. apply mmul_assoc. }
  assert (H2 : Meq n (mmul n (mmul n (mmul n A1 A2) (mmul n A3 A4)) A5)
                      (mmul n (mmul n (mmul n A1 A2) A3) (mmul n A4 A5))).
  { apply (Meq_trans n (mmul n (mmul n (mmul n A1 A2) (mmul n A3 A4)) A5)
                        (mmul n (mmul n A1 A2) (mmul n (mmul n A3 A4) A5))
                        (mmul n (mmul n (mmul n A1 A2) A3) (mmul n A4 A5))).
    - exact F3.
    - apply (Meq_trans n (mmul n (mmul n A1 A2) (mmul n (mmul n A3 A4) A5))
                          (mmul n (mmul n A1 A2) (mmul n A3 (mmul n A4 A5)))
                          (mmul n (mmul n (mmul n A1 A2) A3) (mmul n A4 A5))).
      + exact F5.
      + exact F6. }
  apply (Meq_trans n (mmul n (mmul n A1 (mmul n (mmul n A2 A3) A4)) A5)
                      (mmul n (mmul n (mmul n A1 A2) (mmul n A3 A4)) A5)
                      (mmul n (mmul n (mmul n A1 A2) A3) (mmul n A4 A5))).
  - exact H1.
  - exact H2.
Qed.

(* ================================================================== *)
(* 1. A singular 2x2 real matrix is an outer product (rank <= 1).      *)
(*    Constructive, by explicit case split -- the from-scratch          *)
(*    replacement for general rank theory, specialized to 2x2.         *)
(* ================================================================== *)

Lemma det2_zero_rank_le_1 (M : Mat) :
  M 0%nat 0%nat * M 1%nat 1%nat - M 0%nat 1%nat * M 1%nat 0%nat = 0 ->
  rank_le_1 1 M.
Proof.
  intro Hdet.
  destruct (Req_dec (M 0%nat 0%nat) 0) as [Ha0 | Hane0].
  - destruct (Req_dec (M 0%nat 1%nat) 0) as [Hb0 | Hbne0].
    + exists (fun k => if Nat.eq_dec k 0%nat then 0 else 1),
             (fun k => if Nat.eq_dec k 0%nat then M 1%nat 0%nat else M 1%nat 1%nat).
      intros i j Hi Hj.
      assert (Hi' : (i = 0 \/ i = 1)%nat) by lia.
      assert (Hj' : (j = 0 \/ j = 1)%nat) by lia.
      unfold outer.
      destruct Hi' as [Hi0 | Hi0]; destruct Hj' as [Hj0 | Hj0]; subst; simpl;
        try rewrite Ha0; try rewrite Hb0; ring.
    + assert (Hc0 : M 1%nat 0%nat = 0).
      { assert (Hh : M 0%nat 1%nat * M 1%nat 0%nat = 0) by (rewrite Ha0 in Hdet; lra).
        destruct (Rmult_integral _ _ Hh) as [Hcon | Hgood].
        - exfalso. apply Hbne0. exact Hcon.
        - exact Hgood. }
      exists (fun k => if Nat.eq_dec k 0%nat then M 0%nat 1%nat else M 1%nat 1%nat),
             (fun k => if Nat.eq_dec k 0%nat then 0 else 1).
      intros i j Hi Hj.
      assert (Hi' : (i = 0 \/ i = 1)%nat) by lia.
      assert (Hj' : (j = 0 \/ j = 1)%nat) by lia.
      unfold outer.
      destruct Hi' as [Hi0 | Hi0]; destruct Hj' as [Hj0 | Hj0]; subst; simpl;
        try rewrite Ha0; try rewrite Hc0; ring.
  - exists (fun k => if Nat.eq_dec k 0%nat then 1 else M 1%nat 0%nat / M 0%nat 0%nat),
           (fun k => if Nat.eq_dec k 0%nat then M 0%nat 0%nat else M 0%nat 1%nat).
    intros i j Hi Hj.
    assert (Hi' : (i = 0 \/ i = 1)%nat) by lia.
    assert (Hj' : (j = 0 \/ j = 1)%nat) by lia.
    unfold outer.
    destruct Hi' as [Hi0 | Hi0]; destruct Hj' as [Hj0 | Hj0]; subst; simpl.
    + ring.
    + ring.
    + field. exact Hane0.
    + assert (Hd : M 1%nat 1%nat = M 0%nat 1%nat * M 1%nat 0%nat / M 0%nat 0%nat).
      { assert (Had : M 0%nat 0%nat * M 1%nat 1%nat = M 0%nat 1%nat * M 1%nat 0%nat) by lra.
        rewrite <- Had. field. exact Hane0. }
      rewrite Hd. field. exact Hane0.
Qed.

(* ================================================================== *)
(* 2. Congruence forces singularity, or Q was already zero              *)
(*    (Step 1 / Sec 2 of the source, contrapositive form).             *)
(* ================================================================== *)

Lemma congruence_zero_forces_det_or_zero (D Q : Mat) :
  Meq 1 (mmul 1 (mmul 1 (transp D) Q) D) Zmat ->
  D 0%nat 0%nat * D 1%nat 1%nat - D 0%nat 1%nat * D 1%nat 0%nat = 0 \/ Mzero 1 Q.
Proof.
  intro H0.
  destruct (Req_dec (D 0%nat 0%nat * D 1%nat 1%nat - D 0%nat 1%nat * D 1%nat 0%nat) 0)
    as [Hdet | Hdetne].
  - left. exact Hdet.
  - right.
    pose (Dinv := fun i j : nat =>
      match i, j with
      | 0%nat, 0%nat =>
          D 1%nat 1%nat / (D 0%nat 0%nat * D 1%nat 1%nat - D 0%nat 1%nat * D 1%nat 0%nat)
      | 0%nat, S _ =>
          - D 0%nat 1%nat / (D 0%nat 0%nat * D 1%nat 1%nat - D 0%nat 1%nat * D 1%nat 0%nat)
      | S _, 0%nat =>
          - D 1%nat 0%nat / (D 0%nat 0%nat * D 1%nat 1%nat - D 0%nat 1%nat * D 1%nat 0%nat)
      | S _, S _ =>
          D 0%nat 0%nat / (D 0%nat 0%nat * D 1%nat 1%nat - D 0%nat 1%nat * D 1%nat 0%nat)
      end : R).
    assert (D_Dinv : Meq 1 (mmul 1 D Dinv) delta).
    { intros i j Hi Hj.
      assert (Hi' : (i = 0 \/ i = 1)%nat) by lia.
      assert (Hj' : (j = 0 \/ j = 1)%nat) by lia.
      rewrite mmul1_unfold.
      destruct Hi' as [Hi0 | Hi0]; destruct Hj' as [Hj0 | Hj0]; subst;
        unfold Dinv; simpl.
      - rewrite delta_diag. field. exact Hdetne.
      - rewrite delta01. field. exact Hdetne.
      - rewrite delta10. field. exact Hdetne.
      - rewrite delta_diag. field. exact Hdetne. }
    assert (DTinv_D : Meq 1 (mmul 1 (transp Dinv) (transp D)) delta).
    { intros i j Hi Hj.
      assert (Hswap : mmul 1 (transp Dinv) (transp D) i j = mmul 1 D Dinv j i).
      { unfold mmul, transp. simpl. ring. }
      rewrite Hswap, (D_Dinv j i Hj Hi), (delta_sym j i). reflexivity. }
    assert (Step1 : Meq 1
               (mmul 1 (mmul 1 (mmul 1 (transp Dinv) (transp D)) Q) (mmul 1 D Dinv))
               (mmul 1 (mmul 1 delta Q) delta)).
    { apply (Meq_trans 1
               (mmul 1 (mmul 1 (mmul 1 (transp Dinv) (transp D)) Q) (mmul 1 D Dinv))
               (mmul 1 (mmul 1 delta Q) (mmul 1 D Dinv))
               (mmul 1 (mmul 1 delta Q) delta)).
      - apply mmul_ext_l. apply mmul_ext_l. exact DTinv_D.
      - apply mmul_ext_r. exact D_Dinv. }
    assert (Step2 : Meq 1 (mmul 1 (mmul 1 delta Q) delta) Q).
    { apply (Meq_trans 1 (mmul 1 (mmul 1 delta Q) delta) (mmul 1 Q delta) Q).
      - apply mmul_ext_l. apply mmul_id_l.
      - apply mmul_id_r. }
    assert (Conj_eq_Q : Meq 1
               (mmul 1 (mmul 1 (mmul 1 (transp Dinv) (transp D)) Q) (mmul 1 D Dinv)) Q).
    { apply (Meq_trans 1
               (mmul 1 (mmul 1 (mmul 1 (transp Dinv) (transp D)) Q) (mmul 1 D Dinv))
               (mmul 1 (mmul 1 delta Q) delta) Q).
      - exact Step1.
      - exact Step2. }
    assert (Regroup := mmul5_regroup 1 (transp Dinv) (transp D) Q D Dinv).
    assert (Final : Meq 1
               (mmul 1 (mmul 1 (transp Dinv) (mmul 1 (mmul 1 (transp D) Q) D)) Dinv) Q).
    { apply (Meq_trans 1
               (mmul 1 (mmul 1 (transp Dinv) (mmul 1 (mmul 1 (transp D) Q) D)) Dinv)
               (mmul 1 (mmul 1 (mmul 1 (transp Dinv) (transp D)) Q) (mmul 1 D Dinv))
               Q).
      - exact Regroup.
      - exact Conj_eq_Q. }
    assert (Zero1 : Meq 1
               (mmul 1 (mmul 1 (transp Dinv) (mmul 1 (mmul 1 (transp D) Q) D)) Dinv)
               (mmul 1 (mmul 1 (transp Dinv) Zmat) Dinv)).
    { apply mmul_ext_l. apply mmul_ext_r. exact H0. }
    assert (Zero2 : Meq 1 (mmul 1 (mmul 1 (transp Dinv) Zmat) Dinv) Zmat).
    { apply (Meq_trans 1 (mmul 1 (mmul 1 (transp Dinv) Zmat) Dinv) (mmul 1 Zmat Dinv) Zmat).
      - apply mmul_ext_l. apply mmul_zero_r.
      - apply mmul_zero_l. }
    assert (Qzero : Meq 1 Q Zmat).
    { apply (Meq_trans 1 Q
               (mmul 1 (mmul 1 (transp Dinv) (mmul 1 (mmul 1 (transp D) Q) D)) Dinv)
               Zmat).
      - apply Meq_sym. exact Final.
      - apply (Meq_trans 1
                 (mmul 1 (mmul 1 (transp Dinv) (mmul 1 (mmul 1 (transp D) Q) D)) Dinv)
                 (mmul 1 (mmul 1 (transp Dinv) Zmat) Dinv) Zmat).
        + exact Zero1.
        + exact Zero2. }
    intros i j Hi Hj. exact (Qzero i j Hi Hj).
Qed.

(* ================================================================== *)
(* 3. The chain, on the paper's 2x2 blocks (Sec 8.5-8.6)               *)
(* ================================================================== *)

Section DisonanciaChain.

Variable DP DE QP JEP : Mat.

Hypothesis QP_neq0 : ~ Mzero 1 QP.

Definition JPP : Mat := mscale (-1) (mmul 1 (mmul 1 (transp DP) QP) DP).
Definition JPE : Mat := mscale (-1) (mmul 1 (mmul 1 (transp DP) QP) DE).

Hypothesis SJ_PP : Meq 1 JPP Zmat.
Hypothesis SJ_cross : Meq 1 JEP (mscale (-1) (transp JPE)).

Definition APE : Mat := mscale (1 / 2) (Msub JPE (transp JEP)).

(* Steps 1-2 (Sec 2-3 of the source): rank(J_PE) <= 1. *)
Theorem rank_JPE_le1 : rank_le_1 1 JPE.
Proof.
  assert (H0 : Meq 1 (mmul 1 (mmul 1 (transp DP) QP) DP) Zmat).
  { intros i j Hi Hj. assert (H := SJ_PP i j Hi Hj). unfold JPP, mscale, Zmat in *. lra. }
  assert (Hdp : DP 0%nat 0%nat * DP 1%nat 1%nat - DP 0%nat 1%nat * DP 1%nat 0%nat = 0).
  { destruct (congruence_zero_forces_det_or_zero DP QP H0) as [Hdet | HQzero].
    - exact Hdet.
    - exfalso. apply QP_neq0. exact HQzero. }
  assert (Hrank_DP : rank_le_1 1 DP) by exact (det2_zero_rank_le_1 DP Hdp).
  unfold JPE.
  apply rank_le_1_scale.
  apply rank_le_1_mmul_right.
  apply rank_le_1_mmul_right.
  apply rank_le_1_transp.
  exact Hrank_DP.
Qed.

(* Step 3 (Sec 4): under S_J = 0 fully, A_PE *is* J_PE, exactly. *)
Theorem APE_eq_JPE : Meq 1 APE JPE.
Proof.
  intros i j Hi Hj.
  unfold APE, mscale, Msub, transp.
  assert (Hji := SJ_cross j i Hj Hi).
  unfold mscale, transp in Hji.
  rewrite Hji. field.
Qed.

(* Conclusion (Sec 5): rank(A_PE) <= 1, end to end. *)
Theorem rank_APE_le1 : rank_le_1 1 APE.
Proof.
  destruct rank_JPE_le1 as [u [v Huv]].
  exists u, v.
  apply (Meq_trans 1 APE JPE (outer u v)).
  - exact APE_eq_JPE.
  - exact Huv.
Qed.

End DisonanciaChain.
