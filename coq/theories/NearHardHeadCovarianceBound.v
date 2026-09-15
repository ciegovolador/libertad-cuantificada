(**********************************************************************)
(* NearHardHeadCovarianceBound.v                                      *)
(*                                                                    *)
(* A near-hard head has (almost) no fluctuation-dissipation response  *)
(* (2026-09-11).  The third regime LifeGPT's heads live in.           *)
(*                                                                    *)
(* Observaciones 10/11 split attention fields by the SIGN of the      *)
(* weighted covariance Cov_w(V, C): reinforced (V tied to C with c>0,  *)
(* expansive) vs satiated (c<0, gradient descent, contractive).  The  *)
(* query-Jacobian of a head is (1/T) Cov_w(v, k) W_q, so that sign is *)
(* the sign of the head's response to its own content.               *)
(*                                                                    *)
(* LifeGPT's gather heads are neither: their weights are near one-hot *)
(* on a POSITION, and a point mass has zero covariance.  This file   *)
(* proves the quantitative version, scalar values and keys:          *)
(*                                                                    *)
(*   |Cov_w(v,k)| <= (1 - w_t) (2 - w_t) D_v D_k <= 2 (1 - w_t) D_v D_k *)
(*                                                                    *)
(* whenever the target key carries weight w_t, the other weights are *)
(* nonnegative and sum to 1 - w_t, and every value / key lies within  *)
(* D_v / D_k of the target's.  The engine is the decomposition        *)
(*                                                                    *)
(*   Cov = sum_i u_i (v_i - v_t)(k_i - k_t) - (vbar - v_t)(kbar - k_t) *)
(*                                                                    *)
(* (cov_decomposition, by induction on the number of rivals) and the  *)
(* copy_error_bound of SoftmaxGatherMargin.v for the mean shifts.     *)
(*                                                                    *)
(* Measured on LifeGPT (analysis/lifegpt_probe.py, per head, 64x64    *)
(* Frobenius norms): the bound holds with ratio <= 0.34 on all 96     *)
(* heads; the hardest gather heads (1 - w_max ~ 0.02-0.04) have       *)
(* |Cov|_F ~ 1.5 against 7-20 for softer ones; and the symmetric part *)
(* is INDEFINITE (max eigenvalue ~ +3.4, min ~ -3.5): no sign, hence  *)
(* neither reinforced nor satiated -- a content-blind field whose     *)
(* response is bounded by its hardness margin.                        *)
(*                                                                    *)
(* Coq.Reals + Lra; finite sums are sum_f_R0 over 0..m (S m rivals).  *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.SoftmaxGatherMargin.

Open Scope R_scope.

(* weighted mean and mixed sum over the rivals, target separate *)
Definition rival_mean (u f : nat -> R) (m : nat) : R :=
  sum_f_R0 (fun i => u i * f i) m.

Definition rival_mixed (u v k : nat -> R) (m : nat) : R :=
  sum_f_R0 (fun i => u i * v i * k i) m.

(* full weighted mean and covariance, target weight w_t *)
Definition head_mean (w_t f_t : R) (u f : nat -> R) (m : nat) : R :=
  w_t * f_t + rival_mean u f m.

Definition head_cov (w_t v_t k_t : R) (u v k : nat -> R) (m : nat) : R :=
  w_t * v_t * k_t + rival_mixed u v k m
  - head_mean w_t v_t u v m * head_mean w_t k_t u k m.

(* the centred rival sum *)
Definition rival_centred (v_t k_t : R) (u v k : nat -> R) (m : nat) : R :=
  sum_f_R0 (fun i => u i * ((v i - v_t) * (k i - k_t))) m.

Lemma rival_centred_expand (v_t k_t : R) (u v k : nat -> R) (m : nat) :
  rival_centred v_t k_t u v k m
  = rival_mixed u v k m - v_t * rival_mean u k m - k_t * rival_mean u v m
    + v_t * k_t * sum_f_R0 u m.
Proof.
  unfold rival_centred, rival_mixed, rival_mean.
  induction m.
  - simpl. ring.
  - simpl. rewrite IHm. ring.
Qed.

(* Cov = sum_i u_i (v_i - v_t)(k_i - k_t) - (vbar - v_t)(kbar - k_t) *)
Theorem cov_decomposition (w_t v_t k_t : R) (u v k : nat -> R) (m : nat) :
  sum_f_R0 u m = 1 - w_t ->
  head_cov w_t v_t k_t u v k m
  = rival_centred v_t k_t u v k m
    - (head_mean w_t v_t u v m - v_t) * (head_mean w_t k_t u k m - k_t).
Proof.
  intro Hsum.
  rewrite rival_centred_expand. rewrite Hsum.
  unfold head_cov, head_mean. ring.
Qed.

Lemma sum_nonneg_upto (u : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> 0 <= u i) -> 0 <= sum_f_R0 u m.
Proof.
  intro Hu.
  replace 0 with (sum_f_R0 (fun _ => 0) m) by (rewrite sum_cte; ring).
  apply sum_Rle. intros i Hi. exact (Hu i Hi).
Qed.

(* |sum_i u_i (v_i - v_t)(k_i - k_t)| <= (1 - w_t) D_v D_k *)
Lemma rival_centred_bound (w_t v_t k_t dv dk : R) (u v k : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> 0 <= u i) ->
  sum_f_R0 u m = 1 - w_t ->
  (forall i, (i <= m)%nat -> Rabs (v i - v_t) <= dv) ->
  (forall i, (i <= m)%nat -> Rabs (k i - k_t) <= dk) ->
  Rabs (rival_centred v_t k_t u v k m) <= (1 - w_t) * (dv * dk).
Proof.
  intros Hu Hsum Hv Hk.
  unfold rival_centred.
  apply Rle_trans with (sum_f_R0 (fun i => Rabs (u i * ((v i - v_t) * (k i - k_t)))) m).
  - apply Rsum_abs.
  - rewrite <- Hsum. rewrite Rmult_comm. rewrite (scal_sum u m (dv * dk)).
    apply sum_Rle. intros i Hi.
    rewrite Rabs_mult. rewrite (Rabs_right (u i) (Rle_ge 0 (u i) (Hu i Hi))).
    replace (dv * dk * u i) with (u i * (dv * dk)) by ring.
    apply Rmult_le_compat_l; [exact (Hu i Hi) |].
    rewrite Rabs_mult.
    assert (H0v : 0 <= Rabs (v i - v_t)) by apply Rabs_pos.
    assert (H0k : 0 <= Rabs (k i - k_t)) by apply Rabs_pos.
    apply Rmult_le_compat; [exact H0v | exact H0k | exact (Hv i Hi) | exact (Hk i Hi)].
Qed.

(* the mean shift is a copy error: |vbar - v_t| <= (1 - w_t) D_v *)
Lemma head_mean_shift (w_t v_t dv : R) (u v : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> 0 <= u i) ->
  sum_f_R0 u m = 1 - w_t ->
  (forall i, (i <= m)%nat -> Rabs (v i - v_t) <= dv) ->
  Rabs (head_mean w_t v_t u v m - v_t) <= (1 - w_t) * dv.
Proof.
  intros Hu Hsum Hv. unfold head_mean, rival_mean.
  apply (copy_error_bound w_t v_t dv u v m Hu Hsum Hv).
Qed.

(* THE BOUND *)
Theorem near_hard_head_covariance_bound (w_t v_t k_t dv dk : R) (u v k : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> 0 <= u i) ->
  sum_f_R0 u m = 1 - w_t ->
  0 <= dv -> 0 <= dk ->
  (forall i, (i <= m)%nat -> Rabs (v i - v_t) <= dv) ->
  (forall i, (i <= m)%nat -> Rabs (k i - k_t) <= dk) ->
  Rabs (head_cov w_t v_t k_t u v k m) <= (1 - w_t) * (2 - w_t) * (dv * dk).
Proof.
  intros Hu Hsum Hdv Hdk Hv Hk.
  rewrite (cov_decomposition w_t v_t k_t u v k m Hsum).
  assert (H1 := rival_centred_bound w_t v_t k_t dv dk u v k m Hu Hsum Hv Hk).
  assert (H2 := head_mean_shift w_t v_t dv u v m Hu Hsum Hv).
  assert (H3 := head_mean_shift w_t k_t dk u k m Hu Hsum Hk).
  (* 1 - w_t >= 0 because it is a sum of nonnegative weights *)
  assert (Hw : 0 <= 1 - w_t) by (rewrite <- Hsum; apply sum_nonneg_upto; exact Hu).
  set (a := rival_centred v_t k_t u v k m) in *.
  set (b := (head_mean w_t v_t u v m - v_t) * (head_mean w_t k_t u k m - k_t)) in *.
  assert (Htri : Rabs (a - b) <= Rabs a + Rabs b).
  { unfold Rminus. apply Rle_trans with (Rabs a + Rabs (- b)).
    - apply Rabs_triang.
    - rewrite Rabs_Ropp. apply Rle_refl. }
  assert (Hprod : Rabs b <= ((1 - w_t) * dv) * ((1 - w_t) * dk)).
  { unfold b. rewrite Rabs_mult.
    apply Rmult_le_compat; [apply Rabs_pos | apply Rabs_pos | exact H2 | exact H3]. }
  assert (Hdd : 0 <= dv * dk) by (apply Rmult_le_pos; assumption).
  assert (Hsq : ((1 - w_t) * dv) * ((1 - w_t) * dk) = (1 - w_t) * (1 - w_t) * (dv * dk)) by ring.
  rewrite Hsq in Hprod.
  assert (Hfinal : (1 - w_t) * (dv * dk) + (1 - w_t) * (1 - w_t) * (dv * dk)
                   = (1 - w_t) * (2 - w_t) * (dv * dk)) by ring.
  lra.
Qed.

Corollary near_hard_head_covariance_bound_simple (w_t v_t k_t dv dk : R) (u v k : nat -> R) (m : nat) :
  0 <= w_t ->
  (forall i, (i <= m)%nat -> 0 <= u i) ->
  sum_f_R0 u m = 1 - w_t ->
  0 <= dv -> 0 <= dk ->
  (forall i, (i <= m)%nat -> Rabs (v i - v_t) <= dv) ->
  (forall i, (i <= m)%nat -> Rabs (k i - k_t) <= dk) ->
  Rabs (head_cov w_t v_t k_t u v k m) <= 2 * (1 - w_t) * (dv * dk).
Proof.
  intros Hwt Hu Hsum Hdv Hdk Hv Hk.
  assert (H := near_hard_head_covariance_bound w_t v_t k_t dv dk u v k m Hu Hsum Hdv Hdk Hv Hk).
  assert (Hw : 0 <= 1 - w_t) by (rewrite <- Hsum; apply sum_nonneg_upto; exact Hu).
  assert (Hdd : 0 <= dv * dk) by (apply Rmult_le_pos; assumption).
  assert (Hgap : (1 - w_t) * (2 - w_t) * (dv * dk) <= 2 * (1 - w_t) * (dv * dk)).
  { assert (Hm : 0 <= (1 - w_t) * w_t * (dv * dk)).
    { apply Rmult_le_pos; [apply Rmult_le_pos; assumption | exact Hdd]. }
    lra. }
  lra.
Qed.

(* and a hard head (w_t = 1) has exactly zero covariance: the point mass *)
Corollary hard_head_has_zero_covariance (v_t k_t dv dk : R) (u v k : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> 0 <= u i) ->
  sum_f_R0 u m = 1 - 1 ->
  0 <= dv -> 0 <= dk ->
  (forall i, (i <= m)%nat -> Rabs (v i - v_t) <= dv) ->
  (forall i, (i <= m)%nat -> Rabs (k i - k_t) <= dk) ->
  head_cov 1 v_t k_t u v k m = 0.
Proof.
  intros Hu Hsum Hdv Hdk Hv Hk.
  assert (H := near_hard_head_covariance_bound_simple 1 v_t k_t dv dk u v k m Rle_0_1 Hu Hsum Hdv Hdk Hv Hk).
  replace (2 * (1 - 1) * (dv * dk)) with 0 in H by ring.
  assert (Habs : Rabs (head_cov 1 v_t k_t u v k m) = 0)
    by (apply Rle_antisym; [exact H | apply Rabs_pos]).
  destruct (Req_dec (head_cov 1 v_t k_t u v k m) 0) as [Hz | Hnz]; [exact Hz | exfalso].
  exact (Rabs_no_R0 _ Hnz Habs).
Qed.
