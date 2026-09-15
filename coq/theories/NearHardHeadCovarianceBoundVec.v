(**********************************************************************)
(* NearHardHeadCovarianceBoundVec.v                                   *)
(*                                                                    *)
(* The near-hard-head covariance bound in the dimension where it is   *)
(* measured (2026-09-11).  NearHardHeadCovarianceBound.v is scalar;   *)
(* LifeGPT's heads have 64-dimensional values and keys.  A bilinear   *)
(* form is bounded by bounding its contractions: for directions x, y  *)
(* with |x|, |y| <= 1, the contracted covariance x^T Cov_w(v, k) y IS  *)
(* the scalar covariance of the projected sequences x.v_i and y.k_i   *)
(* (bilinearity), and Cauchy-Schwarz turns the vector diameters       *)
(* |v_i - v_t| <= D_v, |k_i - k_t| <= D_k into projected diameters, so *)
(*                                                                    *)
(*   | x^T Cov_w(v,k) y |  <=  (1 - w_t) (2 - w_t) D_v D_k             *)
(*                                                                    *)
(* for every pair of unit directions -- i.e. the operator norm of the *)
(* covariance obeys the scalar bound.  The measured Frobenius ratio   *)
(* <= 0.34 on LifeGPT (analysis/lifegpt_probe.py) is the same fact    *)
(* with the Frobenius norm, which dominates the operator norm.        *)
(*                                                                    *)
(* Vectors are nat -> R on coordinates 0..dd (dotp / nsq / the        *)
(* Cauchy-Schwarz theorem of BendixsonGeneralDim.v, imported).        *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.SoftmaxGatherMargin.
Require Import Libertad.NearHardHeadCovarianceBound.

Open Scope R_scope.

Section VecBound.

Variable dd : nat.  (* coordinates 0..dd *)

(* a vector sequence: index i (the key), then coordinate a *)
Definition vkeydiff (v : nat -> nat -> R) (t : nat) (i : nat) : nat -> R :=
  fun a => v i a - v t a.

(* projected scalar sequence along a direction x *)
Definition proj (x : nat -> R) (v : nat -> nat -> R) (i : nat) : R :=
  dotp dd x (v i).

Lemma dotp_sub_right (x a b : nat -> R) :
  dotp dd x (fun c => a c - b c) = dotp dd x a - dotp dd x b.
Proof.
  unfold dotp. rewrite <- minus_sum. apply sum_eq. intros i _. ring.
Qed.

(* |x . d| <= D when |x|^2 <= 1 and |d|^2 <= D^2, D >= 0 *)
Lemma projected_diameter (x d : nat -> R) (D : R) :
  0 <= D -> nsq dd x <= 1 -> nsq dd d <= D * D ->
  Rabs (dotp dd x d) <= D.
Proof.
  intros HD Hx Hd.
  assert (Hcs := cauchy_schwarz dd x d).
  assert (Hnx := nsq_nonneg dd x).
  assert (Hnd := nsq_nonneg dd d).
  assert (Hsq : dotp dd x d * dotp dd x d <= D * D).
  { apply Rle_trans with (nsq dd x * nsq dd d); [exact Hcs |].
    apply Rle_trans with (1 * nsq dd d).
    - apply Rmult_le_compat_r; [exact Hnd | exact Hx].
    - rewrite Rmult_1_l. exact Hd. }
  assert (Hab : Rabs (dotp dd x d) <= Rabs D)
    by (apply Rsqr_le_abs_0; unfold Rsqr; exact Hsq).
  rewrite (Rabs_right D (Rle_ge 0 D HD)) in Hab.
  exact Hab.
Qed.

(* THE VECTOR BOUND: every contraction of the covariance obeys the scalar bound *)
Theorem near_hard_head_covariance_bound_vec
  (w_t Dv Dk : R) (u : nat -> R) (v k : nat -> nat -> R) (t m : nat) (x y : nat -> R) :
  (forall i, (i <= m)%nat -> 0 <= u i) ->
  sum_f_R0 u m = 1 - w_t ->
  0 <= Dv -> 0 <= Dk ->
  nsq dd x <= 1 -> nsq dd y <= 1 ->
  (forall i, (i <= m)%nat -> nsq dd (vkeydiff v t i) <= Dv * Dv) ->
  (forall i, (i <= m)%nat -> nsq dd (vkeydiff k t i) <= Dk * Dk) ->
  Rabs (head_cov w_t (proj x v t) (proj y k t) u (proj x v) (proj y k) m)
    <= (1 - w_t) * (2 - w_t) * (Dv * Dk).
Proof.
  intros Hu Hsum HDv HDk Hx Hy Hv Hk.
  apply near_hard_head_covariance_bound; try assumption.
  - intros i Hi. unfold proj.
    replace (dotp dd x (v i) - dotp dd x (v t)) with (dotp dd x (vkeydiff v t i))
      by (unfold vkeydiff; rewrite dotp_sub_right; reflexivity).
    apply projected_diameter; [exact HDv | exact Hx | exact (Hv i Hi)].
  - intros i Hi. unfold proj.
    replace (dotp dd y (k i) - dotp dd y (k t)) with (dotp dd y (vkeydiff k t i))
      by (unfold vkeydiff; rewrite dotp_sub_right; reflexivity).
    apply projected_diameter; [exact HDk | exact Hy | exact (Hk i Hi)].
Qed.

End VecBound.
