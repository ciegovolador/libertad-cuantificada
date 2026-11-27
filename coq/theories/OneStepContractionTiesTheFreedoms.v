(**********************************************************************)
(* OneStepContractionTiesTheFreedoms.v                                *)
(*                                                                    *)
(* WHICH MULTIPLIER THE STEP TIES TO THE SUSCEPTIBILITY.               *)
(*                                                                    *)
(* Let M = S + A, S symmetric with monotonicity margin mu > 0, A       *)
(* antisymmetric, and iterate x -> x - eta M x.  The susceptibility    *)
(* chi of the equilibrium to a constant push is at most 1/mu           *)
(* (SusceptibilityRotationBracket.v, srb_lower).                       *)
(*                                                                    *)
(* (a) step_nsq_slow_mode_lower, step_nsq_upper : on a slow mode v      *)
(*     (S v = mu v) one step keeps at least 1 - 2 eta mu of |v|^2, and  *)
(*     on every x at most 1 - 2 eta mu + eta^2 L^2, where |M x| <= L|x|.*)
(*     So the one-step contraction c (|x - eta M x| <= c |x|) is       *)
(*     1 - eta mu to first order in eta, whatever A does.              *)
(* (b) one_step_tie_sharp : for any such c and every eta >= 0,          *)
(*     c >= 1 - eta mu and chi (1 - c) <= eta (Cauchy-Schwarz on a     *)
(*     slow mode), with no condition on the step.                      *)
(*     The step ties the susceptibility to the ONE-STEP contraction,   *)
(*     in every strongly monotone linearized game.                     *)
(* (c) The asymptotic multiplier (the slowest eigenvalue of the step)  *)
(*     is a different object when A moves the slow mode.  The witness  *)
(*     M = [[1, 3/2], [0, 1]] has margin exactly 1/4 (cx_margin,        *)
(*     cx_margin_attained), every eigenvalue of the step equal to       *)
(*     1 - eta (cx_step_spectrum), and a push of size 1 that moves the  *)
(*     equilibrium by sqrt(13)/2 (cx_push).  So chi (1 - |lambda|) with *)
(*     |lambda| = 1 - eta is at least (sqrt 13 / 2) eta > eta           *)
(*     (cx_tie_fails_for_the_asymptotic_multiplier): the bound          *)
(*     chi (1 - |lambda|) <= eta does not hold for the eigenvalue in    *)
(*     general.  It holds when the rotation vanishes on a slow mode:   *)
(*     every asymptotic rate r then has r >= 1 - eta mu, so            *)
(*     chi (1 - r) <= eta (asymptotic_tie_when_rotation_spares_a_slow_ *)
(*     mode).  Even there it need not be an equality: in               *)
(*     cx2_rotating_plane_* a rotating plane decays more slowly than    *)
(*     the spared slow mode.                                           *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.SusceptibilityRotationBracket.
Open Scope R_scope.

Section OneStep.

Variable n : nat.
Variables S A : nat -> nat -> R.
Hypothesis HA_anti : forall i j, A i j = - A j i.
Variable mu : R.
Hypothesis mu_pos : 0 < mu.
Hypothesis Hmono : forall x, mu * nsq n x <= qform n S x.

Definition os_step (eta : R) (x : nat -> R) : nat -> R :=
  fun i => x i - eta * mv n (srb_M S A) x i.

Lemma os_step_nsq (eta : R) (x : nat -> R) :
  nsq n (os_step eta x)
  = nsq n x - 2 * eta * qform n S x + eta * eta * nsq n (mv n (srb_M S A) x).
Proof.
  unfold os_step. rewrite srb_nsq_sub. rewrite (srb_qform_M n S A HA_anti x). ring.
Qed.

Lemma os_qform_slow_mode (v : nat -> R) :
  (forall i, (i <= n)%nat -> mv n S v i = mu * v i) -> qform n S v = mu * nsq n v.
Proof.
  intro Hs. unfold qform, nsq, dotp.
  rewrite (sum_f_R0_ext _ (fun i => mu * (v i * v i)) n)
    by (intros i Hi; rewrite (Hs i Hi); ring).
  rewrite sum_f_R0_scal. reflexivity.
Qed.

(* (a) one step keeps at least 1 - 2 eta mu of a slow mode *)
Theorem step_nsq_slow_mode_lower (eta : R) (v : nat -> R) :
  (forall i, (i <= n)%nat -> mv n S v i = mu * v i) ->
  (1 - 2 * eta * mu) * nsq n v <= nsq n (os_step eta v).
Proof.
  intro Hs. rewrite os_step_nsq, (os_qform_slow_mode v Hs).
  pose proof (nsq_nonneg n (mv n (srb_M S A) v)) as H.
  assert (0 <= eta * eta * nsq n (mv n (srb_M S A) v)) by (apply Rmult_le_pos; nra).
  lra.
Qed.

(* (a) and at most 1 - 2 eta mu + eta^2 L^2 of any x *)
Theorem step_nsq_upper (eta L : R) (x : nat -> R) :
  0 <= eta ->
  nsq n (mv n (srb_M S A) x) <= L * L * nsq n x ->
  nsq n (os_step eta x) <= (1 - 2 * eta * mu + eta * eta * (L * L)) * nsq n x.
Proof.
  intros He HL. rewrite os_step_nsq.
  pose proof (Hmono x) as Hm.
  assert (H1 : 2 * eta * (mu * nsq n x) <= 2 * eta * qform n S x)
    by (apply Rmult_le_compat_l; lra).
  assert (H2 : eta * eta * nsq n (mv n (srb_M S A) x) <= eta * eta * (L * L * nsq n x))
    by (apply Rmult_le_compat_l; [nra | exact HL]).
  nra.
Qed.

(* (b) sharp, for every step size: on a slow mode <v, step v> = (1 - eta mu) |v|^2, so by
   Cauchy-Schwarz every one-step contraction c has c >= |1 - eta mu|, and chi (1 - c) <= eta *)
Theorem one_step_tie_sharp (eta c chi : R) (v : nat -> R) :
  0 <= c -> 0 <= eta ->
  (forall x, nsq n (os_step eta x) <= c * c * nsq n x) ->
  (forall i, (i <= n)%nat -> mv n S v i = mu * v i) -> 0 < nsq n v ->
  0 <= chi -> chi * mu <= 1 ->
  1 - eta * mu <= c /\ chi * (1 - c) <= eta.
Proof.
  intros Hc He Hstep Hs Hv Hchi Hchimu.
  assert (Hdot : dotp n v (os_step eta v) = (1 - eta * mu) * nsq n v).
  { unfold os_step. rewrite srb_dotp_lin_r, (srb_qform_M n S A HA_anti v).
    rewrite (os_qform_slow_mode v Hs). unfold nsq. ring. }
  pose proof (cauchy_schwarz n v (os_step eta v)) as Hcs.
  rewrite Hdot in Hcs. pose proof (Hstep v) as Hsv.
  assert (Hsq : (1 - eta * mu) * (1 - eta * mu) * (nsq n v * nsq n v)
                <= c * c * (nsq n v * nsq n v)).
  { assert (nsq n v * nsq n (os_step eta v) <= nsq n v * (c * c * nsq n v))
      by (apply Rmult_le_compat_l; lra).
    nra. }
  assert (Hq2 : (1 - eta * mu) * (1 - eta * mu) <= c * c).
  { apply (Rmult_le_reg_r (nsq n v * nsq n v)); [nra | exact Hsq]. }
  assert (Hqc : 1 - eta * mu <= c) by nra.
  split; [exact Hqc |].
  destruct (Rle_or_lt (1 - c) 0) as [Hneg | Hpos]; [nra |].
  assert (chi * (1 - c) <= chi * (eta * mu)) by (apply Rmult_le_compat_l; lra).
  nra.
Qed.

(* (b') the asymptotic multiplier, where the rotation spares a slow mode: the orbit of
   that mode decays exactly as (1 - eta mu)^k, so no asymptotic rate r with
   |x_k| <= C r^k |x_0| for every orbit can be faster than 1 - eta mu, and then
   chi (1 - r) <= eta *)
Lemma os_mv_scal (M : nat -> nat -> R) (t : R) (x : nat -> R) (i : nat) :
  mv n M (fun j => t * x j) i = t * mv n M x i.
Proof.
  unfold mv. rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros j _. ring.
Qed.

Theorem slow_mode_orbit (eta : R) (v : nat -> R) (k : nat) :
  (forall i, (i <= n)%nat -> mv n S v i = mu * v i /\ mv n A v i = 0) ->
  forall i, (i <= n)%nat ->
  os_step eta (fun j => (1 - eta * mu) ^ k * v j) i = (1 - eta * mu) ^ (Datatypes.S k) * v i.
Proof.
  intros H i Hi. unfold os_step. rewrite os_mv_scal.
  rewrite srb_mv_split. destruct (H i Hi) as [H1 H2]. rewrite H1, H2. simpl. ring.
Qed.

Lemma os_rate_scalar (q r C : R) :
  0 < q -> 0 <= r -> (forall k, q ^ k <= C * r ^ k) -> q <= r.
Proof.
  intros Hq Hr Hk.
  destruct (Rle_or_lt q r) as [Hle | Hlt]; [exact Hle | exfalso].
  assert (HC : 1 <= C) by (pose proof (Hk 0%nat) as H0; simpl in H0; lra).
  assert (Habs : Rabs (r / q) < 1).
  { rewrite Rabs_right.
    - apply (Rmult_lt_reg_r q); [exact Hq |]. unfold Rdiv.
      rewrite Rmult_assoc, Rinv_l by lra. lra.
    - unfold Rdiv. apply Rle_ge, Rmult_le_pos; [exact Hr | left; apply Rinv_0_lt_compat; exact Hq]. }
  destruct (pow_lt_1_zero (r / q) Habs (/ C)) as [N HN];
    [apply Rinv_0_lt_compat; lra |].
  specialize (HN N (Nat.le_refl N)). specialize (Hk N).
  rewrite Rabs_right in HN by (apply Rle_ge, pow_le; unfold Rdiv;
    apply Rmult_le_pos; [exact Hr | left; apply Rinv_0_lt_compat; exact Hq]).
  unfold Rdiv in HN. rewrite Rpow_mult_distr, pow_inv in HN.
  assert (HqN : 0 < q ^ N) by (apply pow_lt; exact Hq).
  apply (Rmult_lt_compat_l (C * q ^ N)) in HN; [| nra].
  replace (C * q ^ N * (r ^ N * / q ^ N)) with (C * r ^ N) in HN by (field; lra).
  replace (C * q ^ N * / C) with (q ^ N) in HN by (field; lra).
  lra.
Qed.

Theorem asymptotic_tie_when_rotation_spares_a_slow_mode (eta r C chi : R) (v : nat -> R) :
  0 < eta -> eta * mu < 1 -> 0 <= r ->
  (forall i, (i <= n)%nat -> mv n S v i = mu * v i /\ mv n A v i = 0) -> 0 < nsq n v ->
  (* r is an asymptotic rate of the step: every orbit obeys |x_k|^2 <= C r^(2k) |x_0|^2 *)
  (forall (xs : nat -> nat -> R),
     (forall k i, (i <= n)%nat -> xs (Datatypes.S k) i = os_step eta (xs k) i) ->
     forall k, nsq n (xs k) <= C * (r * r) ^ k * nsq n (xs 0%nat)) ->
  0 <= chi -> chi * mu <= 1 ->
  1 - eta * mu <= r /\ chi * (1 - r) <= eta.
Proof.
  intros He Hem Hr Hv Hvpos Hrate Hchi Hchimu.
  set (q := 1 - eta * mu).
  assert (Hq : 0 < q) by (unfold q; lra).
  pose (xs := fun k j => q ^ k * v j).
  assert (Horb : forall k i, (i <= n)%nat -> xs (Datatypes.S k) i = os_step eta (xs k) i).
  { intros k i Hi. unfold xs. symmetry. exact (slow_mode_orbit eta v k Hv i Hi). }
  assert (Hnsq : forall k, nsq n (xs k) = (q * q) ^ k * nsq n v).
  { intro k. unfold xs, nsq, dotp. rewrite <- sum_f_R0_scal. apply sum_f_R0_ext.
    intros i _. rewrite Rpow_mult_distr. ring. }
  assert (Hqr : q * q <= r * r).
  { apply (os_rate_scalar (q * q) (r * r) C); [nra | nra |].
    intro k. pose proof (Hrate xs Horb k) as Hk. rewrite !Hnsq in Hk. simpl in Hk.
    apply (Rmult_le_reg_r (nsq n v)); [exact Hvpos |]. lra. }
  assert (Hqr1 : q <= r) by nra.
  split; [exact Hqr1 |].
  destruct (Rle_or_lt (1 - r) 0) as [Hneg | Hpos]; [nra |].
  assert (chi * (1 - r) <= chi * (eta * mu)) by (apply Rmult_le_compat_l; unfold q in Hqr1; lra).
  nra.
Qed.

End OneStep.

(* (c) the witness: the asymptotic multiplier does not obey the tie *)
Section Witness.

(* M = [[1, 3/2], [0, 1]], acting on (x1, x2) *)
Definition cx_M1 (x1 x2 : R) : R := x1 + 3/2 * x2.
Definition cx_M2 (x1 x2 : R) : R := x2.

Lemma cx_margin (x1 x2 : R) :
  1/4 * (x1 * x1 + x2 * x2) <= x1 * cx_M1 x1 x2 + x2 * cx_M2 x1 x2.
Proof. unfold cx_M1, cx_M2. pose proof (Rle_0_sqr (x1 + x2)) as H. unfold Rsqr in H. nra. Qed.

(* the margin 1/4 is the best one: equality at (1, -1) *)
Lemma cx_margin_attained :
  1/4 * (1 * 1 + (-1) * (-1)) = 1 * cx_M1 1 (-1) + (-1) * cx_M2 1 (-1).
Proof. unfold cx_M1, cx_M2. lra. Qed.

(* every eigenvalue of the step I - eta M is 1 - eta:
   det(z I - (I - eta M)) = (z - (1 - eta))^2 for all z *)
Lemma cx_step_spectrum (eta z : R) :
  (z - (1 - eta)) * (z - (1 - eta)) - (- (- eta * (3/2))) * 0
  = (z - (1 - eta)) * (z - (1 - eta)).
Proof. ring. Qed.

(* and e1 is its eigenvector: (I - eta M) e1 = (1 - eta) e1 *)
Lemma cx_step_eigenvector (eta : R) :
  1 - eta * cx_M1 1 0 = (1 - eta) * 1 /\ 0 - eta * cx_M2 1 0 = (1 - eta) * 0.
Proof. unfold cx_M1, cx_M2. split; ring. Qed.

(* the push f = (0, 1), of norm 1, moves the equilibrium to x = (-3/2, 1), |x|^2 = 13/4 *)
Lemma cx_push : cx_M1 (-3/2) 1 = 0 /\ cx_M2 (-3/2) 1 = 1.
Proof. unfold cx_M1, cx_M2. split; lra. Qed.

Theorem cx_tie_fails_for_the_asymptotic_multiplier (eta : R) :
  0 < eta ->
  (* |x|^2 (1 - (1 - eta))^2 > |f|^2 eta^2 : the product exceeds the step *)
  ((-3/2) * (-3/2) + 1 * 1) * ((1 - (1 - eta)) * (1 - (1 - eta)))
  > (0 * 0 + 1 * 1) * (eta * eta)
  (* while the margin's multiplier 1 - eta/4 is not that eigenvalue *)
  /\ 1 - eta * (1/4) <> 1 - eta.
Proof. intro He. split; nra. Qed.

(* the equality needs more than a spared slow mode: with M = diag(1, [[1, 2], [-2, 1]])
   the margin is 1, the rotation vanishes on e1 (multiplier 1 - eta), and on the rotating
   plane one step multiplies every norm by sqrt((1 - eta)^2 + 4 eta^2) > 1 - eta.  The
   slowest mode is the rotating one, so chi (1 - |lambda|) < eta there. *)
Lemma cx2_rotating_plane_rate (eta y1 y2 : R) :
  let z1 := y1 - eta * (y1 + 2 * y2) in
  let z2 := y2 - eta * (- 2 * y1 + y2) in
  z1 * z1 + z2 * z2 = ((1 - eta) * (1 - eta) + 4 * (eta * eta)) * (y1 * y1 + y2 * y2).
Proof. simpl. ring. Qed.

Lemma cx2_rotating_plane_is_slower (eta : R) :
  0 < eta -> (1 - eta) * (1 - eta) < (1 - eta) * (1 - eta) + 4 * (eta * eta).
Proof. intro He. nra. Qed.

End Witness.
