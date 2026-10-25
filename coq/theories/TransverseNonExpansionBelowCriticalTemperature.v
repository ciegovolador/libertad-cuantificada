(**********************************************************************)
(* TransverseNonExpansionBelowCriticalTemperature.v                   *)
(*                                                                    *)
(* THE DYNAMICAL HALF OF PROPOSICION 22(iii) (2026-10-16).             *)
(*                                                                    *)
(* SharedIdentityCriticalTemperature.v proves that below T_c the       *)
(* transverse quadratic form is NONNEGATIVE. The paper also says the   *)
(* symmetric equilibrium does not EXPAND transversally, and that needs *)
(* a step: |v - eta T_op v|^2 = |v|^2 - 2 eta <v,T_op v>               *)
(*                                 + eta^2 |T_op v|^2.                 *)
(* Proved here, with no spectral theorem:                              *)
(*                                                                    *)
(*  selfadjoint_form_bounded_nonexpansive : a self-adjoint linear map *)
(*      M with -|x|^2 <= <x, M x> <= |x|^2 for every x does not expand *)
(*      (polarization: with u = M v, 4|u|^2 = 4<v, M u>               *)
(*       <= |v+u|^2 + |v-u|^2 = 2|v|^2 + 2|u|^2).                      *)
(*  no_transverse_expansion_below_critical_temperature : M = I-eta T_op;*)
(*      the upper bound is (iii) itself, the lower one is              *)
(*      eta <x, T_op x> <= 2|x|^2 for every x, the variational form of *)
(*      eta lambda_max(T_op) <= 2 (as sigma_min is variational in the  *)
(*      sibling file).                                                 *)
(*  no_transverse_expansion_with_explicit_step : a step read off the   *)
(*      bank suffices, eta * sum_k |c_k|^2 <= 2 N T^2 (Cauchy-Schwarz  *)
(*      on each <c_k, x>^2).                                           *)
(* Coq.Reals, finite sums; no Admitted.                                *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.SharedRepertoireSymmetryBreaking.
Require Import Libertad.SharedRepertoireSwapSymmetry.
Require Import Libertad.SymmetricExpansionIsInstability.
Require Import Libertad.SharedIdentityCriticalTemperature.
Open Scope R_scope.

Section NonExpansion.

Variable n : nat.
Variable M : (nat -> R) -> (nat -> R).
Hypothesis M_adj : forall u w, dotp n (M u) w = dotp n u (M w).
Hypothesis M_add : forall a b i, M (fun j => a j + b j) i = M a i + M b i.
Hypothesis M_sub : forall a b i, M (fun j => a j - b j) i = M a i - M b i.
Hypothesis M_form_le : forall x, dotp n x (M x) <= nsq n x.
Hypothesis M_form_ge : forall x, - nsq n x <= dotp n x (M x).

Lemma dp_add_l (x y z : nat -> R) :
  dotp n (fun i => x i + y i) z = dotp n x z + dotp n y z.
Proof.
  unfold dotp. rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma dp_sub_l (x y z : nat -> R) :
  dotp n (fun i => x i - y i) z = dotp n x z - dotp n y z.
Proof.
  unfold dotp. rewrite <- sum_f_R0_minus. apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma dp_add_r (x y z : nat -> R) :
  dotp n z (fun i => x i + y i) = dotp n z x + dotp n z y.
Proof.
  unfold dotp. rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma dp_sub_r (x y z : nat -> R) :
  dotp n z (fun i => x i - y i) = dotp n z x - dotp n z y.
Proof.
  unfold dotp. rewrite <- sum_f_R0_minus. apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma dp_ext_r (z f g : nat -> R) :
  (forall i, f i = g i) -> dotp n z f = dotp n z g.
Proof. intro H. unfold dotp. apply sum_f_R0_ext. intros i _. rewrite H. reflexivity. Qed.

(* a self-adjoint linear map whose form lies between -|x|^2 and |x|^2 does not expand *)
Theorem selfadjoint_form_bounded_nonexpansive (v : nat -> R) :
  nsq n (M v) <= nsq n v.
Proof.
  set (u := M v).
  set (V := nsq n v). set (U := nsq n u).
  set (a := dotp n v (M v)). set (b := dotp n u (M u)).
  set (c := dotp n v (M u)). set (e := dotp n u (M v)).
  set (s := dotp n v u).
  assert (Hp := M_form_le (fun i => v i + u i)).
  assert (Hm := M_form_ge (fun i => v i - u i)).
  assert (Ep : dotp n (fun i => v i + u i) (M (fun i => v i + u i)) = a + c + e + b).
  { rewrite (dp_ext_r _ _ (fun i => M v i + M u i)) by (intro i; apply M_add).
    rewrite dp_add_l, dp_add_r, dp_add_r. unfold a, b, c, e. ring. }
  assert (Em : dotp n (fun i => v i - u i) (M (fun i => v i - u i)) = a - c - e + b).
  { rewrite (dp_ext_r _ _ (fun i => M v i - M u i)) by (intro i; apply M_sub).
    rewrite dp_sub_l, dp_sub_r, dp_sub_r. unfold a, b, c, e. ring. }
  assert (Np : nsq n (fun i => v i + u i) = V + 2 * s + U).
  { unfold nsq. rewrite dp_add_l, dp_add_r, dp_add_r.
    unfold V, U, s, nsq. rewrite (dotp_sym n u v). ring. }
  assert (Nm : nsq n (fun i => v i - u i) = V - 2 * s + U).
  { unfold nsq. rewrite dp_sub_l, dp_sub_r, dp_sub_r.
    unfold V, U, s, nsq. rewrite (dotp_sym n u v). ring. }
  assert (Ee : e = U).
  { unfold e, U, nsq, u. reflexivity. }
  assert (Ec : c = U).
  { unfold c, U, nsq, u. rewrite <- M_adj. reflexivity. }
  rewrite Ep, Np in Hp. rewrite Em, Nm in Hm.
  fold u U. lra.
Qed.

End NonExpansion.

(* ---- the instance: the transverse step of Proposicion 22 at the origin ---- *)

Section TransverseStep.

Variable d R_ : nat.
Variable C : nat -> nat -> R.
Variable T eta : R.
Hypothesis T_pos : 0 < T.
Hypothesis eta_pos : 0 < eta.

Let Top (v : nat -> R) : nat -> R := mvT d (Hcov R_ C T) zerov (/ Nreg R_) v.

Lemma mv_add_vec (H : nat -> nat -> R) (a b : nat -> R) (i : nat) :
  mv d H (fun j => a j + b j) i = mv d H a i + mv d H b i.
Proof. unfold mv. rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros j _. ring. Qed.

Lemma mv_sub_vec (H : nat -> nat -> R) (a b : nat -> R) (i : nat) :
  mv d H (fun j => a j - b j) i = mv d H a i - mv d H b i.
Proof. unfold mv. rewrite <- sum_f_R0_minus. apply sum_f_R0_ext. intros j _. ring. Qed.

Lemma tstep_add (a b : nat -> R) (i : nat) :
  tstep d R_ C T eta (fun j => a j + b j) i = tstep d R_ C T eta a i + tstep d R_ C T eta b i.
Proof.
  unfold tstep, mvT. rewrite !mvB_at_origin. rewrite mv_add_vec. ring.
Qed.

Lemma tstep_sub (a b : nat -> R) (i : nat) :
  tstep d R_ C T eta (fun j => a j - b j) i = tstep d R_ C T eta a i - tstep d R_ C T eta b i.
Proof.
  unfold tstep, mvT. rewrite !mvB_at_origin. rewrite mv_sub_vec. ring.
Qed.

Lemma tstep_form (x : nat -> R) :
  dotp d x (tstep d R_ C T eta x) = nsq d x - eta * dotp d x (Top x).
Proof.
  unfold tstep, Top, nsq, dotp.
  rewrite <- sum_f_R0_scal, <- sum_f_R0_minus. apply sum_f_R0_ext. intros i _. ring.
Qed.

(* Proposicion 22(iii), the dynamical half: below the critical temperature and with a step
   no larger than 2 over the top of the transverse form (eta * <x, T_op x> <= 2 |x|^2 for
   every x, the variational form of eta * lambda_max <= 2), the transverse step does not
   expand, for EVERY direction v. *)
Theorem no_transverse_expansion_below_critical_temperature (v : nat -> R) :
  (forall x, T * T * nsq d x <= sum_f_R0 (fun k => dotp d (C k) x * dotp d (C k) x) R_) ->
  (forall x, eta * dotp d x (Top x) <= 2 * nsq d x) ->
  nsq d (tstep d R_ C T eta v) <= nsq d v.
Proof.
  intros Hiii Hstep.
  apply (selfadjoint_form_bounded_nonexpansive d (tstep d R_ C T eta)).
  - intros u w. apply tstep_adjoint.
  - apply tstep_add.
  - apply tstep_sub.
  - intro x. rewrite tstep_form.
    assert (Hq : 0 <= dotp d x (Top x)).
    { unfold Top. apply (stable_below_critical_temperature d R_ C T T_pos x (Hiii x)). }
    assert (0 <= eta * dotp d x (Top x)) by (apply Rmult_le_pos; lra).
    lra.
  - intro x. rewrite tstep_form. assert (H2 := Hstep x). lra.
Qed.

(* an explicit step that suffices, read off the bank: by Cauchy-Schwarz each
   <c_k, x>^2 <= |c_k|^2 |x|^2, so eta * sum_k |c_k|^2 <= 2 N T^2 bounds the top of the form *)
Lemma bank_form_le (x : nat -> R) :
  sum_f_R0 (fun k => dotp d (C k) x * dotp d (C k) x) R_
  <= sum_f_R0 (fun k => nsq d (C k)) R_ * nsq d x.
Proof.
  apply Rle_trans with (sum_f_R0 (fun k => nsq d x * nsq d (C k)) R_).
  - apply sum_Rle. intros k _. rewrite (Rmult_comm (nsq d x)). apply cauchy_schwarz.
  - rewrite sum_f_R0_scal. lra.
Qed.

Theorem no_transverse_expansion_with_explicit_step (v : nat -> R) :
  (forall x, T * T * nsq d x <= sum_f_R0 (fun k => dotp d (C k) x * dotp d (C k) x) R_) ->
  eta * sum_f_R0 (fun k => nsq d (C k)) R_ <= 2 * Nreg R_ * (T * T) ->
  nsq d (tstep d R_ C T eta v) <= nsq d v.
Proof.
  intros Hiii Hbank.
  apply no_transverse_expansion_below_critical_temperature; [exact Hiii |].
  intro x. unfold Top. rewrite transverse_form_at_origin.
  assert (HN := Nreg_pos R_). assert (HNi : 0 < / Nreg R_) by (apply Rinv_0_lt_compat; lra).
  assert (HT2 : 0 < T * T) by nra.
  assert (E : sum_f_R0 (fun k => dotp d (CT C T k) x * dotp d (CT C T k) x) R_
              = / (T * T) * sum_f_R0 (fun k => dotp d (C k) x * dotp d (C k) x) R_).
  { rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros k _. rewrite dotp_CT. field. lra. }
  rewrite E.
  set (S := sum_f_R0 (fun k => dotp d (C k) x * dotp d (C k) x) R_).
  set (B := sum_f_R0 (fun k => nsq d (C k)) R_).
  assert (HS : S <= B * nsq d x) by (unfold S, B; apply bank_form_le).
  assert (Hx := nsq_nonneg d x).
  assert (HB : 0 <= B) by (unfold B; apply cond_pos_sum; intro k; apply nsq_nonneg).
  (* eta * /N * (/T^2 * S - |x|^2) <= eta * /N * /T^2 * B * |x|^2 <= 2 |x|^2 *)
  assert (H1 : / (T * T) * S <= / (T * T) * (B * nsq d x)).
  { apply Rmult_le_compat_l; [left; apply Rinv_0_lt_compat; lra | exact HS]. }
  assert (H2 : eta * B * nsq d x <= 2 * Nreg R_ * (T * T) * nsq d x).
  { apply Rmult_le_compat_r; [exact Hx | exact Hbank]. }
  assert (H3 : eta * (/ Nreg R_ * (/ (T * T) * (B * nsq d x))) <= 2 * nsq d x).
  { replace (eta * (/ Nreg R_ * (/ (T * T) * (B * nsq d x))))
      with (/ Nreg R_ * / (T * T) * (eta * B * nsq d x)) by ring.
    apply Rle_trans with (/ Nreg R_ * / (T * T) * (2 * Nreg R_ * (T * T) * nsq d x)).
    - apply Rmult_le_compat_l; [| exact H2].
      apply Rmult_le_pos; left; [exact HNi | apply Rinv_0_lt_compat; lra].
    - right. field. split; lra. }
  assert (H4 : eta * (/ Nreg R_ * (/ (T * T) * S - nsq d x))
               <= eta * (/ Nreg R_ * (/ (T * T) * (B * nsq d x)))).
  { apply Rmult_le_compat_l; [lra |]. apply Rmult_le_compat_l; [lra |]. lra. }
  lra.
Qed.

End TransverseStep.
