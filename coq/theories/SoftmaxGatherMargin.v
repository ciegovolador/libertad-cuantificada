(**********************************************************************)
(* SoftmaxGatherMargin.v                                              *)
(*                                                                    *)
(* A gather head, its temperature margin, and why cooling is free    *)
(* (2026-09-11).  The theorem behind the measured LifeGPT curve.      *)
(*                                                                    *)
(* LifeGPT's neighbourhood heads (analysis/lifegpt_probe.py) are      *)
(* softmax heads whose target key wins by a logit GAP Delta over the  *)
(* other keys.  Proposicion 1 / Apendice F read the CA as the T -> 0  *)
(* limit of attention; this file says what happens at finite T:       *)
(*                                                                    *)
(* 1. gather_weight_lower_bound: with S m competing keys all at least *)
(*    Delta below the target, the target weight satisfies             *)
(*        w_t >= 1 / (1 + (S m) * exp(-Delta/T)).                     *)
(* 2. cooling_never_hurts: under the same gap, the competitors' mass  *)
(*    is nondecreasing in T, so w_t is nonincreasing in T -- lowering *)
(*    the temperature can only sharpen a gather head.  This is the    *)
(*    measured "0.998 at T = 0.5, 1.000 at T = 1".                    *)
(* 3. melting_temperature: w_t >= 1/2 whenever T * ln(S m) <= Delta,  *)
(*    a SUFFICIENT condition, so Delta / ln(S m) is a LOWER bound on  *)
(*    the melting point.  With the true rival count (over a thousand  *)
(*    per head) the per-cell guarantee has median 0.24-0.88 by head, *)
(*    never above the measured crossing; the measured melting points *)
(*    (bisection on w_t=1/2, median by head) are 1.25-2.3, the window *)
(*    where accuracy collapses.  Corrected 2026-10-30: said "upper".  *)
(* 4. copy_error_bound: the head's output differs from the target     *)
(*    value by at most (1 - w_t) * D when all values lie within D of  *)
(*    the target's -- a near-hard head is a copy up to that margin.   *)
(*                                                                    *)
(* Finite sums are Coq's sum_f_R0 over indices 0..m (S m terms), so   *)
(* "m competitors" below always means S m of them.  Coq.Reals + Lra.  *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

(* competitors' Boltzmann mass relative to the target logit ell_t:
   sum_{i<=m} exp((ell_i - ell_t)/T) *)
Definition rival_mass (T ell_t : R) (ell : nat -> R) (m : nat) : R :=
  sum_f_R0 (fun i => exp ((ell i - ell_t) / T)) m.

(* the target's softmax weight *)
Definition target_weight (T ell_t : R) (ell : nat -> R) (m : nat) : R :=
  1 / (1 + rival_mass T ell_t ell m).

Definition has_gap (ell_t delta : R) (ell : nat -> R) (m : nat) : Prop :=
  forall i : nat, (i <= m)%nat -> ell i <= ell_t - delta.

Lemma rival_mass_nonneg (T ell_t : R) (ell : nat -> R) (m : nat) :
  0 <= rival_mass T ell_t ell m.
Proof.
  unfold rival_mass.
  apply cond_pos_sum. intro i. apply Rlt_le. apply exp_pos.
Qed.

(* 1. every competitor is at most exp(-delta/T), so the mass is at most
   (S m) * exp(-delta/T) *)
Lemma rival_mass_upper (T ell_t delta : R) (ell : nat -> R) (m : nat) :
  0 < T -> has_gap ell_t delta ell m ->
  rival_mass T ell_t ell m <= INR (S m) * exp (- delta / T).
Proof.
  intros HT Hgap. unfold rival_mass.
  rewrite Rmult_comm.
  rewrite <- (sum_cte (exp (- delta / T)) m).
  apply sum_Rle. intros i Hi.
  apply Rle_trans with (exp ((ell_t - delta - ell_t) / T)).
  - destruct (Rle_lt_or_eq_dec _ _ (Hgap i Hi)) as [Hlt | Heq].
    + apply Rlt_le. apply exp_increasing.
      apply Rmult_lt_compat_r; [apply Rinv_0_lt_compat; exact HT | lra].
    + rewrite Heq. apply Rle_refl.
  - replace ((ell_t - delta - ell_t) / T) with (- delta / T) by (field; lra).
    apply Rle_refl.
Qed.

Theorem gather_weight_lower_bound (T ell_t delta : R) (ell : nat -> R) (m : nat) :
  0 < T -> has_gap ell_t delta ell m ->
  1 / (1 + INR (S m) * exp (- delta / T)) <= target_weight T ell_t ell m.
Proof.
  intros HT Hgap. unfold target_weight.
  assert (Hup := rival_mass_upper T ell_t delta ell m HT Hgap).
  assert (Hnn := rival_mass_nonneg T ell_t ell m).
  assert (Hpos : 0 < 1 + rival_mass T ell_t ell m) by lra.
  assert (Hpos2 : 0 < 1 + INR (S m) * exp (- delta / T)).
  { assert (0 <= INR (S m) * exp (- delta / T)).
    { apply Rmult_le_pos; [apply pos_INR | apply Rlt_le; apply exp_pos]. }
    lra. }
  unfold Rdiv. rewrite Rmult_1_l, Rmult_1_l.
  apply Rinv_le_contravar; [exact Hpos | lra].
Qed.

(* 2. cooling never hurts: for T1 <= T2 the rival mass can only grow *)
Theorem cooling_never_hurts (T1 T2 ell_t delta : R) (ell : nat -> R) (m : nat) :
  0 < T1 -> T1 <= T2 -> 0 < delta -> has_gap ell_t delta ell m ->
  target_weight T2 ell_t ell m <= target_weight T1 ell_t ell m.
Proof.
  intros HT1 H12 Hd Hgap.
  assert (Hmass : rival_mass T1 ell_t ell m <= rival_mass T2 ell_t ell m).
  { unfold rival_mass. apply sum_Rle. intros i Hi.
    assert (Hneg : ell i - ell_t <= - delta) by (specialize (Hgap i Hi); lra).
    assert (HT2 : 0 < T2) by lra.
    (* (ell_i - ell_t)/T1 <= (ell_i - ell_t)/T2 because the numerator is < 0 *)
    assert (Hq : (ell i - ell_t) / T1 <= (ell i - ell_t) / T2).
    { unfold Rdiv.
      apply Rmult_le_reg_r with (T1 * T2); [apply Rmult_lt_0_compat; assumption |].
      replace ((ell i - ell_t) * / T1 * (T1 * T2)) with ((ell i - ell_t) * T2) by (field; lra).
      replace ((ell i - ell_t) * / T2 * (T1 * T2)) with ((ell i - ell_t) * T1) by (field; lra).
      apply Rmult_le_compat_neg_l; lra. }
    destruct (Rle_lt_or_eq_dec _ _ Hq) as [Hlt | Heq].
    - apply Rlt_le. apply exp_increasing. exact Hlt.
    - rewrite Heq. apply Rle_refl. }
  unfold target_weight.
  assert (Hnn := rival_mass_nonneg T1 ell_t ell m).
  unfold Rdiv. rewrite Rmult_1_l, Rmult_1_l.
  apply Rinv_le_contravar; lra.
Qed.

(* 3. the melting temperature: T * ln(S m) <= delta keeps w_t >= 1/2 *)
Theorem melting_temperature (T ell_t delta : R) (ell : nat -> R) (m : nat) :
  0 < T -> has_gap ell_t delta ell m ->
  T * ln (INR (S m)) <= delta ->
  1 / 2 <= target_weight T ell_t ell m.
Proof.
  intros HT Hgap Hmelt.
  assert (Hup := rival_mass_upper T ell_t delta ell m HT Hgap).
  assert (HSm : 0 < INR (S m)) by (apply lt_0_INR; apply Nat.lt_0_succ).
  (* exp(-delta/T) <= exp(-ln(S m)) = 1/(S m) *)
  assert (Hexp : exp (- delta / T) <= / INR (S m)).
  { rewrite <- (exp_ln (/ INR (S m))); [| apply Rinv_0_lt_compat; exact HSm].
    rewrite ln_Rinv; [| exact HSm].
    destruct (Rle_lt_or_eq_dec (- delta / T) (- ln (INR (S m)))) as [Hlt | Heq].
    - unfold Rdiv. apply Rmult_le_reg_r with T; [exact HT |].
      replace (- delta * / T * T) with (- delta) by (field; lra).
      lra.
    - apply Rlt_le. apply exp_increasing. exact Hlt.
    - rewrite Heq. apply Rle_refl. }
  assert (Hmass : rival_mass T ell_t ell m <= 1).
  { apply Rle_trans with (INR (S m) * exp (- delta / T)); [exact Hup |].
    apply Rle_trans with (INR (S m) * / INR (S m)).
    - apply Rmult_le_compat_l; [apply Rlt_le; exact HSm | exact Hexp].
    - rewrite Rinv_r; [apply Rle_refl | apply Rgt_not_eq; exact HSm]. }
  unfold target_weight.
  assert (Hnn := rival_mass_nonneg T ell_t ell m).
  unfold Rdiv. repeat rewrite Rmult_1_l.
  apply Rinv_le_contravar; lra.
Qed.

(* 4. a near-hard head is a copy up to (1 - w_t) * D *)
Theorem copy_error_bound (w_t v_t d : R) (u v : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> 0 <= u i) ->
  sum_f_R0 u m = 1 - w_t ->
  (forall i, (i <= m)%nat -> Rabs (v i - v_t) <= d) ->
  Rabs (w_t * v_t + sum_f_R0 (fun i => u i * v i) m - v_t) <= (1 - w_t) * d.
Proof.
  intros Hu Hsum Hv.
  assert (Hrw : w_t * v_t + sum_f_R0 (fun i => u i * v i) m - v_t
                = sum_f_R0 (fun i => u i * (v i - v_t)) m).
  { assert (Hsplit : sum_f_R0 (fun i => u i * (v i - v_t)) m
                     = sum_f_R0 (fun i => u i * v i) m - v_t * sum_f_R0 u m).
    { rewrite (scal_sum u m v_t).
      rewrite <- minus_sum.
      apply sum_eq. intros i _. ring. }
    rewrite Hsplit, Hsum. ring. }
  rewrite Hrw.
  apply Rle_trans with (sum_f_R0 (fun i => Rabs (u i * (v i - v_t))) m).
  - apply Rsum_abs.
  - rewrite <- Hsum.
    rewrite Rmult_comm.
    rewrite (scal_sum u m d).
    apply sum_Rle. intros i Hi.
    rewrite Rabs_mult. rewrite (Rabs_right (u i) (Rle_ge 0 (u i) (Hu i Hi))).
    replace (d * u i) with (u i * d) by ring.
    apply Rmult_le_compat_l; [exact (Hu i Hi) | exact (Hv i Hi)].
Qed.
