(**********************************************************************)
(* SharedIdentityCriticalTemperature.v                                *)
(*                                                                    *)
(* THE CRITICAL TEMPERATURE OF A SHARED IDENTITY IS THE SMALLEST      *)
(* SINGULAR VALUE OF THE SHARED REPERTOIRE (2026-09-11, night).        *)
(*                                                                    *)
(* Setting: two players with the same CENTERED bank c_0..c_R           *)
(* (sum_k c_k = 0), each reading the other as one more region, logits *)
(* <q, c>/T.  Then p = e = 0 is a fixed point of the explicit game     *)
(* (origin_is_fixed: every weight is exp 0 = 1 and the mean of the     *)
(* regions vanishes), the softmax weights there are uniform, 1/N with  *)
(* N = R + 2 regions, and the weighted covariance is                   *)
(*        H = (1/N) sum_k (c_k/T)(c_k/T)^T                             *)
(* (hand Hessian of log-sum-exp, as in the sibling files).  With x = 0 *)
(* the partner term B = I + x x^T is I, so the transverse operator of   *)
(* SharedRepertoireSymmetryBreaking.v is                               *)
(*        T_op = H - (1/N) I,   q_T(v) = (1/N) ( sum_k <c_k,v>^2 / T^2 - |v|^2 ) *)
(* (transverse_form_at_origin, by a double sum swap).  Hence:           *)
(*   shared identity is a saddle  <=>  exists v: sum_k <c_k,v>^2 < T^2 |v|^2 *)
(*                                <=>  sigma_min(C) < T,                *)
(* i.e.  T_c = sigma_min(C).  Hot pairs (T > sigma_min) differentiate,  *)
(* cold pairs conform.  Measured: predicted and bisected thresholds     *)
(* agree to 4 decimals in d = 2, 3, 4, 6 (critical_temperature in       *)
(* artifacts/delay_general_softmax.json).                              *)
(*                                                                    *)
(*  saddle_above_critical_temperature : the exists-v form, giving the  *)
(*      expanding direction via expanding_direction of the sibling.     *)
(*  stable_below_critical_temperature : the converse inequality gives   *)
(*      q_T(v) >= 0 for every v (nonnegative transverse form).          *)
(* The step from "exists v with the strict inequality" to              *)
(* "sigma_min(C) < T" is the definition of the smallest singular value *)
(* as min_v sum_k <c_k,v>^2 / |v|^2 (variational; not needed here).    *)
(* Coq.Reals, finite sums; no derivatives, no spectral theorem.        *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.SharedRepertoireSymmetryBreaking.
Require Import Libertad.SharedRepertoireSwapSymmetry.
Require Import Libertad.SymmetricExpansionIsInstability.
Open Scope R_scope.

Section Critical.

Variable d : nat.                       (* coordinates 0..d *)
Variable R_ : nat.                      (* bank regions 0..R_ *)
Variable C : nat -> nat -> R.           (* C k = region k, as a d-vector *)
Hypothesis centered : forall i, (i <= d)%nat -> sum_f_R0 (fun k => C k i) R_ = 0.
Variable T : R.
Hypothesis T_pos : 0 < T.

Definition zerov : nat -> R := fun _ => 0.
Definition Nreg : R := INR (S R_) + 1.     (* R_+1 bank regions plus the partner *)

Lemma Nreg_pos : 0 < Nreg.
Proof. unfold Nreg. assert (H := pos_INR (S R_)). lra. Qed.

(* ---- 1. the origin is a fixed point of the explicit game ---- *)

Lemma dotp_zero_l (v : nat -> R) : dotp d zerov v = 0.
Proof.
  unfold dotp, zerov. transitivity (sum_f_R0 (fun _ : nat => 0) d).
  - apply sum_f_R0_ext. intros i _. ring.
  - apply sum_f_R0_zero_const.
Qed.

(* the game with logits <q, c>/T is the game with bank C/T *)
Definition CT : nat -> nat -> R := fun k i => C k i / T.

Lemma centered_T : forall i, (i <= d)%nat -> sum_f_R0 (fun k => CT k i) R_ = 0.
Proof.
  intros i Hi. unfold CT.
  transitivity (sum_f_R0 (fun k => / T * C k i) R_).
  - apply sum_f_R0_ext. intros k _. unfold Rdiv. ring.
  - rewrite sum_f_R0_scal, (centered i Hi). ring.
Qed.

Theorem origin_is_fixed : is_game_fixed d R_ CT zerov zerov.
Proof.
  assert (Hnum : forall i, (i <= d)%nat -> znum d R_ CT zerov zerov i = 0).
  { intros i Hi. unfold znum.
    rewrite (sum_f_R0_ext (fun k => exp (dotp d zerov (CT k)) * CT k i) (fun k => CT k i) R_)
      by (intros k _; rewrite dotp_zero_l, exp_0; ring).
    rewrite (centered_T i Hi). unfold zerov. ring. }
  split; intros i Hi; unfold GP, GE, softmean; rewrite (Hnum i Hi); unfold Rdiv; ring.
Qed.

(* ---- 2. the transverse form at the origin ---- *)

(* weighted covariance at the origin: uniform weights 1/N, mean 0 *)
Definition Hcov : nat -> nat -> R := fun i j => / Nreg * sum_f_R0 (fun k => CT k i * CT k j) R_.

(* pull a factor out of a finite sum, on either side *)
Lemma sum_pull_l (f : nat -> R) (c : R) (k : nat) :
  sum_f_R0 (fun i => c * f i) k = c * sum_f_R0 f k.
Proof. apply sum_f_R0_scal. Qed.

Lemma qform_Hcov (v : nat -> R) :
  qform d Hcov v = / Nreg * sum_f_R0 (fun k => dotp d (CT k) v * dotp d (CT k) v) R_.
Proof.
  unfold qform, dotp, mv, Hcov.
  set (D := fun k => sum_f_R0 (fun j => CT k j * v j) d).
  (* inner: sum_j (/N sum_k c_ki c_kj) v_j = sum_k (/N * CT k i) * D k *)
  assert (Hin : forall i, sum_f_R0 (fun j => / Nreg * sum_f_R0 (fun k => CT k i * CT k j) R_ * v j) d
                          = sum_f_R0 (fun k => / Nreg * CT k i * D k) R_).
  { intro i.
    transitivity (sum_f_R0 (fun j => sum_f_R0 (fun k => / Nreg * CT k i * (CT k j * v j)) R_) d).
    - apply sum_f_R0_ext. intros j _.
      transitivity (sum_f_R0 (fun k => (/ Nreg * v j) * (CT k i * CT k j)) R_).
      + rewrite sum_pull_l. ring.
      + apply sum_f_R0_ext. intros k _. ring.
    - rewrite sum_f_R0_swap. apply sum_f_R0_ext. intros k _.
      unfold D. rewrite <- sum_pull_l. reflexivity. }
  transitivity (sum_f_R0 (fun i => sum_f_R0 (fun k => v i * (/ Nreg * CT k i * D k)) R_) d).
  - apply sum_f_R0_ext. intros i _. rewrite Hin. rewrite sum_pull_l. reflexivity.
  - rewrite sum_f_R0_swap.
    transitivity (sum_f_R0 (fun k => / Nreg * D k * sum_f_R0 (fun i => CT k i * v i) d) R_).
    + apply sum_f_R0_ext. intros k _.
      rewrite <- sum_pull_l. apply sum_f_R0_ext. intros i _. ring.
    + rewrite <- sum_pull_l. apply sum_f_R0_ext. intros k _. unfold D. ring.
Qed.

Lemma mvB_at_origin (v : nat -> R) (i : nat) : mvB d zerov v i = v i.
Proof. unfold mvB. rewrite dotp_zero_l. ring. Qed.

(* q_T(v) at the origin with w = 1/N: (1/N)(sum_k <c_k/T, v>^2 - |v|^2) *)
Theorem transverse_form_at_origin (v : nat -> R) :
  dotp d v (mvT d Hcov zerov (/ Nreg) v)
  = / Nreg * (sum_f_R0 (fun k => dotp d (CT k) v * dotp d (CT k) v) R_ - nsq d v).
Proof.
  rewrite transverse_form, qform_Hcov, dotp_zero_l. ring.
Qed.

(* ---- 3. the criterion ---- *)

Lemma dotp_CT (k : nat) (v : nat -> R) : dotp d (CT k) v = / T * dotp d (C k) v.
Proof.
  unfold dotp, CT. rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros i _. unfold Rdiv. ring.
Qed.

(* sum_k <c_k, v>^2 < T^2 |v|^2  =>  the shared identity has an expanding direction *)
Theorem saddle_above_critical_temperature (v : nat -> R) (eta : R) :
  0 < eta ->
  sum_f_R0 (fun k => dotp d (C k) v * dotp d (C k) v) R_ < T * T * nsq d v ->
  nsq d v < nsq d (fun i => v i - eta * mvT d Hcov zerov (/ Nreg) v i).
Proof.
  intros He Hlt.
  apply expanding_direction; [exact He |].
  rewrite transverse_form_at_origin.
  assert (E : sum_f_R0 (fun k => dotp d (CT k) v * dotp d (CT k) v) R_
              = / (T * T) * sum_f_R0 (fun k => dotp d (C k) v * dotp d (C k) v) R_).
  { rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros k _. rewrite dotp_CT.
    field. lra. }
  rewrite E.
  assert (HN := Nreg_pos). assert (HT2 : 0 < / (T * T)) by (apply Rinv_0_lt_compat; nra).
  assert (Hbr : / (T * T) * sum_f_R0 (fun k => dotp d (C k) v * dotp d (C k) v) R_ - nsq d v < 0).
  { apply Rmult_lt_reg_l with (T * T); [nra |].
    replace (T * T * (/ (T * T) * sum_f_R0 (fun k => dotp d (C k) v * dotp d (C k) v) R_ - nsq d v))
      with (sum_f_R0 (fun k => dotp d (C k) v * dotp d (C k) v) R_ - T * T * nsq d v) by (field; lra).
    lra. }
  assert (HNi : 0 < / Nreg) by (apply Rinv_0_lt_compat; exact HN).
  nra.
Qed.

(* the converse inequality for every v makes the transverse form nonnegative *)
Theorem stable_below_critical_temperature (v : nat -> R) :
  T * T * nsq d v <= sum_f_R0 (fun k => dotp d (C k) v * dotp d (C k) v) R_ ->
  0 <= dotp d v (mvT d Hcov zerov (/ Nreg) v).
Proof.
  intro Hge. rewrite transverse_form_at_origin.
  assert (E : sum_f_R0 (fun k => dotp d (CT k) v * dotp d (CT k) v) R_
              = / (T * T) * sum_f_R0 (fun k => dotp d (C k) v * dotp d (C k) v) R_).
  { rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros k _. rewrite dotp_CT. field. lra. }
  rewrite E.
  assert (HN := Nreg_pos). assert (HNi : 0 < / Nreg) by (apply Rinv_0_lt_compat; exact HN).
  assert (Hbr : 0 <= / (T * T) * sum_f_R0 (fun k => dotp d (C k) v * dotp d (C k) v) R_ - nsq d v).
  { apply Rmult_le_reg_l with (T * T); [nra |].
    replace (T * T * (/ (T * T) * sum_f_R0 (fun k => dotp d (C k) v * dotp d (C k) v) R_ - nsq d v))
      with (sum_f_R0 (fun k => dotp d (C k) v * dotp d (C k) v) R_ - T * T * nsq d v) by (field; lra).
    lra. }
  nra.
Qed.

End Critical.

(* ------------------------------------------------------------------ *)
(* The blow-up: above T_c the linearized iteration along v grows       *)
(* exponentially (SymmetricExpansionIsInstability.v), because the      *)
(* transverse step operator is self-adjoint.                           *)
(* ------------------------------------------------------------------ *)

Section Blowup.

Variable d R_ : nat.
Variable C : nat -> nat -> R.
Variable T eta : R.
Hypothesis T_pos : 0 < T.
Hypothesis eta_pos : 0 < eta.

(* the transverse step  v -> v - eta T_op v  at the origin *)
Definition tstep (v : nat -> R) : nat -> R :=
  fun i => v i - eta * mvT d (Hcov R_ C T) zerov (/ Nreg R_) v i.

Lemma Hcov_sym (i j : nat) : Hcov R_ C T i j = Hcov R_ C T j i.
Proof. unfold Hcov. f_equal. apply sum_f_R0_ext. intros k _. ring. Qed.

Lemma mvH_adjoint (u w : nat -> R) :
  dotp d (mv d (Hcov R_ C T) u) w = dotp d u (mv d (Hcov R_ C T) w).
Proof.
  rewrite (dotp_sym d (mv d (Hcov R_ C T) u) w).
  rewrite (dotp_mv_transp d (Hcov R_ C T) w u).
  rewrite (dotp_sym d u (mv d (transp (Hcov R_ C T)) w)).
  rewrite (dotp_sym d u (mv d (Hcov R_ C T) w)).
  unfold dotp. apply sum_f_R0_ext. intros i _. f_equal.
  unfold mv, transp. apply sum_f_R0_ext. intros j _. rewrite (Hcov_sym i j). reflexivity.
Qed.

Lemma dotp_tstep_l (u w : nat -> R) :
  dotp d (tstep u) w
  = dotp d u w - eta * (dotp d (mv d (Hcov R_ C T) u) w - / Nreg R_ * dotp d u w).
Proof.
  unfold tstep, mvT, dotp.
  transitivity (sum_f_R0 (fun i => u i * w i
                                   - eta * (mv d (Hcov R_ C T) u i * w i - / Nreg R_ * (u i * w i))) d).
  - apply sum_f_R0_ext. intros i _. rewrite mvB_at_origin. ring.
  - rewrite sum_f_R0_minus, sum_f_R0_scal, sum_f_R0_minus, sum_f_R0_scal. reflexivity.
Qed.

Lemma dotp_tstep_r (u w : nat -> R) :
  dotp d u (tstep w)
  = dotp d u w - eta * (dotp d u (mv d (Hcov R_ C T) w) - / Nreg R_ * dotp d u w).
Proof.
  unfold tstep, mvT, dotp.
  transitivity (sum_f_R0 (fun i => u i * w i
                                   - eta * (u i * mv d (Hcov R_ C T) w i - / Nreg R_ * (u i * w i))) d).
  - apply sum_f_R0_ext. intros i _. rewrite mvB_at_origin. ring.
  - rewrite sum_f_R0_minus, sum_f_R0_scal, sum_f_R0_minus, sum_f_R0_scal. reflexivity.
Qed.

Lemma tstep_adjoint (u w : nat -> R) : dotp d (tstep u) w = dotp d u (tstep w).
Proof. rewrite dotp_tstep_l, dotp_tstep_r, mvH_adjoint. reflexivity. Qed.

(* THE BLOW-UP THEOREM: above the critical temperature, the linearized
   iterates along a direction the repertoire under-covers grow like r^k *)
Theorem linearized_blowup_above_critical_temperature (v : nat -> R) :
  0 < nsq d v ->
  sum_f_R0 (fun k => dotp d (C k) v * dotp d (C k) v) R_ < T * T * nsq d v ->
  exists r : R, 1 < r /\ forall k : nat, r ^ k * nsq d v <= nsq d (powJ tstep k v).
Proof.
  intros Hv Hlt.
  assert (Hexp : nsq d v < nsq d (tstep v)).
  { unfold tstep. apply (saddle_above_critical_temperature d R_ C T T_pos v eta eta_pos Hlt). }
  exists (ratio d tstep v). split.
  - exact (ratio_gt_one d tstep v Hv Hexp).
  - intro k. exact (symmetric_expansion_grows_exponentially d tstep tstep_adjoint v Hv Hexp k).
Qed.

End Blowup.
