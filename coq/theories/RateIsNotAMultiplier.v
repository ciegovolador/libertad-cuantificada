(**********************************************************************)
(* RateIsNotAMultiplier.v                                             *)
(*                                                                    *)
(* The instrument of Apendice J reads a RATE and the paper compares   *)
(* it with a MULTIPLIER frontier (2026-09-11, second pass).           *)
(*                                                                    *)
(* The adoption scalar of the Lewin-former obeys the logistic with    *)
(* decay                                                              *)
(*     du/dt = a u (1 - u) - m u,        a = g*lambda', m = mu'        *)
(* (analysis/lewin_former.py, runtime_state), Euler step eta.  It has *)
(* two fixed points, u = 0 (no culture) and u_star = 1 - m/a (culture     *)
(* established), and the instrument reports |lambda| := a u_star = a - m. *)
(* The paper then calls |lambda| = 1 "the frontier" and classifies   *)
(* socialization / leadership on either side of it.                   *)
(*                                                                    *)
(* This file shows that frontier is a unit artifact, and where the    *)
(* real one is.                                                       *)
(*                                                                    *)
(* 1. exact_taylor: f(u+h) = f(u) + f'(u) h - a h^2 with               *)
(*    f'(u) = a - m - 2 a u — the slope, without an analysis library. *)
(* 2. slopes_mirror: f'(0) = a - m and f'(u_star) = -(a - m), so the two  *)
(*    Euler multipliers 1 + eta f'(0) and 1 + eta f'(u_star) are mirror   *)
(*    images around 1 (multipliers_sum_to_two): the exchange-of-      *)
(*    stability signature of a transcritical bifurcation.  These are  *)
(*    the two numbers the spectral test of                            *)
(*    tests/test_gamma_hat_on_coupled_spectrum.py finds in the        *)
(*    measured Jacobian (settled state: 1 - eta(a-m); neutral state:  *)
(*    1 + eta(a-m)).                                                  *)
(* 3. transcritical_frontier: for a, m, eta > 0 the neutral multiplier *)
(*    exceeds 1 iff a > m iff u_star > 0.  The dynamical frontier — the   *)
(*    only place where a multiplier crosses the unit circle — is      *)
(*    a = m, i.e. the RATIO a/m = 1, not the difference a - m = 1.    *)
(* 4. additive_reading_is_not_time_invariant: rescaling time by s > 0 *)
(*    (a, m -> s a, s m; eta -> eta/s) leaves every multiplier fixed  *)
(*    and leaves a/m fixed, but moves a - m.  Witness inside the file:*)
(*    a = 2, m = 1 sits ON the paper's frontier a - m = 1; the same   *)
(*    dynamics in half the time unit (s = 2) reads a - m = 2.  So    *)
(*    "the reading crosses 1" is a statement about the clock, not the *)
(*    game, while a/m = 2 both times.                                 *)
(* 3b. culture_multiplier_stable: with a > m and 0 < eta (a - m) < 2   *)
(*    the multiplier at u_star is inside (-1, 1): the established       *)
(*    culture is the state that stays.                                *)
(* 5. additive_frontier_moves_with_the_norm: a - m = 1 iff             *)
(*    a/m = 1 + 1/m — the additive frontier is a different ratio for  *)
(*    every norm.  This is why Apendice J's "frontera en g lambda' = *)
(*    1 + mu'" depends on mu'.                                        *)
(*                                                                    *)
(* Consequence for the paper: the reading that carries the paper's   *)
(* |lambda| = 1 meaning (a mode on the unit circle, Definicion 5) is  *)
(* the basic-reproduction ratio R0 := a/m = g lambda'/mu' — the S/C   *)
(* form of Definicion 2, identity transmission over norm — with the  *)
(* transcritical point at R0 = 1.  Every configuration of the current *)
(* Apendice J tables has R0 > 1: culture is established in all of    *)
(* them, and the "socialization" rows are rows where the ADDITIVE    *)
(* reading is below 1, not rows where the identity fails to transmit. *)
(*                                                                    *)
(* Honest scope: the scalar adoption channel (the logistic the        *)
(* instrument implements), Euler step; the coupled map's other modes  *)
(* are not touched.  Coq.Reals + Lra only.                            *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

(* the adoption vector field and its slope *)
Definition logistic_decay (a m u : R) : R := a * u * (1 - u) - m * u.
Definition logistic_decay_slope (a m u : R) : R := a - m - 2 * a * u.
Definition culture_fixed_point (a m : R) : R := 1 - m / a.
Definition euler_multiplier (eta slope : R) : R := 1 + eta * slope.

(* 1. the slope, by exact second-order expansion *)
Lemma exact_taylor (a m u h : R) :
  logistic_decay a m (u + h)
  = logistic_decay a m u + logistic_decay_slope a m u * h - a * h * h.
Proof. unfold logistic_decay, logistic_decay_slope. ring. Qed.

(* both fixed points are fixed points *)
Lemma neutral_is_fixed (a m : R) : logistic_decay a m 0 = 0.
Proof. unfold logistic_decay. ring. Qed.

Lemma culture_is_fixed (a m : R) :
  a <> 0 -> logistic_decay a m (culture_fixed_point a m) = 0.
Proof. intro Ha. unfold logistic_decay, culture_fixed_point. field. exact Ha. Qed.

(* the instrument's reading a * u_star is the additive rate a - m *)
Lemma reading_is_additive_rate (a m : R) :
  a <> 0 -> a * culture_fixed_point a m = a - m.
Proof. intro Ha. unfold culture_fixed_point. field. exact Ha. Qed.

(* 2. the two slopes mirror each other *)
Lemma slope_at_neutral (a m : R) : logistic_decay_slope a m 0 = a - m.
Proof. unfold logistic_decay_slope. ring. Qed.

Lemma slope_at_culture (a m : R) :
  a <> 0 -> logistic_decay_slope a m (culture_fixed_point a m) = - (a - m).
Proof. intro Ha. unfold logistic_decay_slope, culture_fixed_point. field. exact Ha. Qed.

Theorem multipliers_sum_to_two (a m eta : R) :
  a <> 0 ->
  euler_multiplier eta (logistic_decay_slope a m 0)
  + euler_multiplier eta (logistic_decay_slope a m (culture_fixed_point a m)) = 2.
Proof.
  intro Ha. unfold euler_multiplier.
  rewrite slope_at_neutral, (slope_at_culture a m Ha). ring.
Qed.

(* 3. the dynamical frontier is a = m, i.e. a / m = 1 *)
Theorem transcritical_frontier (a m eta : R) :
  0 < a -> 0 < m -> 0 < eta ->
  (euler_multiplier eta (logistic_decay_slope a m 0) > 1 <-> a > m)
  /\ (culture_fixed_point a m > 0 <-> a > m)
  /\ (a > m <-> a / m > 1).
Proof.
  intros Ha Hm He.
  unfold euler_multiplier, culture_fixed_point. rewrite slope_at_neutral.
  repeat split; intro H.
  - nra.
  - nra.
  - assert (Hq : m / a < 1) by lra.
    apply Rmult_lt_reg_r with (/ a); [apply Rinv_0_lt_compat; exact Ha |].
    unfold Rdiv in Hq. rewrite Rinv_r; [lra | lra].
  - assert (Hq : m / a < 1).
    { unfold Rdiv. rewrite <- (Rinv_r a); [| lra].
      apply Rmult_lt_compat_r; [apply Rinv_0_lt_compat; exact Ha | exact H]. }
    lra.
  - unfold Rdiv. rewrite <- (Rinv_r m); [| lra].
    apply Rmult_lt_compat_r; [apply Rinv_0_lt_compat; exact Hm | exact H].
  - apply Rmult_lt_reg_r with (/ m); [apply Rinv_0_lt_compat; exact Hm |].
    rewrite Rinv_r; [| lra]. unfold Rdiv in H. exact H.
Qed.

(* 3b. past the frontier the established culture is the state that stays: with a > m and
   0 < eta (a - m) < 2 its Euler multiplier lies strictly inside the unit interval *)
Theorem culture_multiplier_stable (a m eta : R) :
  0 < a -> 0 < m -> a > m -> 0 < eta -> eta * (a - m) < 2 ->
  Rabs (euler_multiplier eta (logistic_decay_slope a m (culture_fixed_point a m))) < 1.
Proof.
  intros Ha Hm Ham He Hs.
  unfold euler_multiplier. rewrite (slope_at_culture a m) by lra.
  assert (Hp : 0 < eta * (a - m)) by (apply Rmult_lt_0_compat; lra).
  unfold Rabs; destruct (Rcase_abs _); nra.
Qed.

(* 4. time rescaling: multipliers and the ratio are invariant, the
   additive reading is not *)
Definition rescale_rate (s r : R) : R := s * r.
Definition rescale_step (s eta : R) : R := eta / s.

Lemma multiplier_is_time_invariant (a m eta s u : R) :
  s <> 0 ->
  euler_multiplier (rescale_step s eta)
    (logistic_decay_slope (rescale_rate s a) (rescale_rate s m) u)
  = euler_multiplier eta (logistic_decay_slope a m u).
Proof.
  intro Hs. unfold euler_multiplier, rescale_step, rescale_rate, logistic_decay_slope.
  field. exact Hs.
Qed.

Lemma ratio_is_time_invariant (a m s : R) :
  s <> 0 -> m <> 0 -> rescale_rate s a / rescale_rate s m = a / m.
Proof. intros Hs Hm. unfold rescale_rate. field. split; assumption. Qed.

Theorem additive_reading_is_not_time_invariant (a m s : R) :
  s <> 1 -> a <> m ->
  rescale_rate s a - rescale_rate s m <> a - m.
Proof.
  intros Hs Ham. unfold rescale_rate.
  intro H.
  assert (Hz : (s - 1) * (a - m) = 0) by lra.
  destruct (Rmult_integral _ _ Hz) as [H1 | H2]; lra.
Qed.

(* the witness: a = 2, m = 1 is ON the additive frontier; in half the
   time unit the same game reads 2 — while a / m = 2 in both clocks *)
Lemma witness_on_additive_frontier : (2 : R) - 1 = 1.
Proof. ring. Qed.

Lemma witness_leaves_it_under_rescaling :
  rescale_rate 2 2 - rescale_rate 2 1 = 2.
Proof. unfold rescale_rate. ring. Qed.

Lemma witness_ratio_unchanged :
  rescale_rate 2 2 / rescale_rate 2 1 = (2 : R) / 1.
Proof. unfold rescale_rate. field. Qed.

(* 5. the additive frontier is a different ratio for every norm *)
Theorem additive_frontier_moves_with_the_norm (a m : R) :
  m <> 0 -> (a - m = 1 <-> a / m = 1 + 1 / m).
Proof.
  intro Hm. split; intro H.
  - unfold Rdiv. rewrite <- (Rmult_1_l (/ m)) at 2.
    replace a with (1 + m) by lra. field. exact Hm.
  - assert (Ha : a = (1 + 1 / m) * m).
    { rewrite <- H. field. exact Hm. }
    rewrite Ha. field_simplify; [lra | exact Hm].
Qed.
