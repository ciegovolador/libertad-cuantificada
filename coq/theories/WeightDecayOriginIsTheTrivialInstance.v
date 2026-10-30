(**********************************************************************)
(* WeightDecayOriginIsTheTrivialInstance.v                             *)
(*                                                                     *)
(* Con weight decay, el origen de las reglas es un estacionario         *)
(* hiperbolico y un Nash miope estricto: la instancia TRIVIAL del       *)
(* Teorema 1(i). Las obstrucciones de la Proposicion 23 son sobre los   *)
(* estacionarios NO triviales, y este archivo dice por que la palabra   *)
(* "no trivial" no es decorativa.                                       *)
(*                                                                     *)
(* 1. Sobre el mapa acoplado F, en dimension d general, con W_v         *)
(*    inyectiva: en todo punto fijo de F el campo lento miope se anula  *)
(*    (fixed_point_of_F_freezes_the_slow_game, SlowRuleGameFrozenAt...), *)
(*    asi que el campo regularizado mu*theta - grad ln Z vale EXACTAMENTE *)
(*    mu*theta (reg_field_is_mu_theta_at_fixed_points). Consecuencias:  *)
(*    el unico estacionario es theta = 0 (reg_stationary_is_the_origin) *)
(*    y, a lo largo de cualquier rama de puntos fijos, la diferencia de  *)
(*    campos es mu por la diferencia de reglas (reg_field_is_linear_on_  *)
(*    the_branch): el Jacobiano del juego es J = mu I, kappa_0 = mu > 0, *)
(*    y el Teorema 1(i) aplica.                                          *)
(*                                                                     *)
(* 2. Nash miope estricto. Con el estado congelado, el objetivo propio  *)
(*    es F(theta) = -ln sum_j exp(a_j) + (mu/2) n2, con a_j = alpha_j/T, *)
(*    n2 = ||theta||^2. En el origen las regiones estan centradas        *)
(*    (equilibrio rapido con pesos uniformes y W_v inyectiva), las      *)
(*    valencias bilineales suman cero para TODO theta, y                 *)
(*    lse_le_log_count_plus_square da ln Z <= ln R + 2 max a_j^2: un     *)
(*    termino cuartico en theta, que mu n2/2 domina cerca de 0           *)
(*    (origin_is_strict_local_min).                                      *)
(*                                                                     *)
(* HIPOTESIS DECLARADAS en 2: que las valencias sumen cero y la cota    *)
(* |alpha_j| <= P n2/2 (Cauchy-Schwarz sobre la forma bilineal, K.4)    *)
(* entran como hipotesis sobre los numeros a_j, no se derivan aqui de  *)
(* las matrices.                                                        *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.SlowRuleGameFrozenAtFastEquilibrium.
Open Scope R_scope.

(* ================================================================== *)
(* 1. El campo regularizado en los puntos fijos de F.                  *)
(* ================================================================== *)

(* slow field of -ln Z + (mu/2)||theta||^2: mu*theta - grad ln Z *)
Definition regWq (nR d : nat) (mu : R) (Wq Wk Evec : nat -> nat -> R) (T : R) (p : nat -> R)
  : nat -> nat -> R :=
  fun i k => mu * Wq i k - freegradWq nR d Wq Wk Evec T p i k.

Definition regWk (nR d : nat) (mu : R) (Wq Wk Evec : nat -> nat -> R) (T : R) (p : nat -> R)
  : nat -> nat -> R :=
  fun i k => mu * Wk i k - freegradWk nR d Wq Wk Evec T p i k.

Section AtFixedPoints.

Variables (nR d : nat) (mu : R) (Wq Wk Wv Evec : nat -> nat -> R) (T lam eta beta : R)
          (p pt : nat -> R).
Hypothesis Heta : eta <> 0.
Hypothesis Hbeta : beta <> 0.
Hypothesis Hinj : Wv_injective d Wv.
Hypothesis Hteacher : forall k, (k <= d)%nat -> pt k = (1 - beta) * pt k + beta * p k.
Hypothesis Hstate : forall k, (k <= d)%nat ->
  p k = (1 - lam) * p k + lam * pt k + eta * freeb nR d Wq Wk Wv Evec T p k.

Theorem reg_field_is_mu_theta_at_fixed_points :
  (forall i k, (i <= d)%nat -> (k <= d)%nat -> regWq nR d mu Wq Wk Evec T p i k = mu * Wq i k)
  /\ (forall i k, (i <= d)%nat -> (k <= d)%nat -> regWk nR d mu Wq Wk Evec T p i k = mu * Wk i k).
Proof.
  destruct (fixed_point_of_F_freezes_the_slow_game nR d Wq Wk Wv Evec T lam eta beta p pt
              Heta Hbeta Hinj Hteacher Hstate) as [Gq Gk].
  split; intros i k Hi Hk; unfold regWq, regWk.
  - rewrite (Gq i k Hi Hk). ring.
  - rewrite (Gk i k Hi Hk). ring.
Qed.

Theorem reg_stationary_is_the_origin (Hmu : mu <> 0) :
  (forall i k, (i <= d)%nat -> (k <= d)%nat -> regWq nR d mu Wq Wk Evec T p i k = 0) ->
  (forall i k, (i <= d)%nat -> (k <= d)%nat -> regWk nR d mu Wq Wk Evec T p i k = 0) ->
  (forall i k, (i <= d)%nat -> (k <= d)%nat -> Wq i k = 0 /\ Wk i k = 0).
Proof.
  intros Sq Sk i k Hi Hk.
  destruct reg_field_is_mu_theta_at_fixed_points as [Eq Ek].
  assert (A : mu * Wq i k = 0) by (rewrite <- (Eq i k Hi Hk); apply Sq; assumption).
  assert (B : mu * Wk i k = 0) by (rewrite <- (Ek i k Hi Hk); apply Sk; assumption).
  apply Rmult_integral in A. apply Rmult_integral in B.
  split; [destruct A | destruct B]; [contradiction | assumption | contradiction | assumption].
Qed.

End AtFixedPoints.

(* Along any branch of fixed points, the field is the linear map mu * theta:
   its Jacobian is mu I. *)
Theorem reg_field_is_linear_on_the_branch
  (nR d : nat) (mu : R) (Wq1 Wk1 Wq2 Wk2 Wv Evec : nat -> nat -> R) (T lam eta beta : R)
  (p1 pt1 p2 pt2 : nat -> R) :
  eta <> 0 -> beta <> 0 -> Wv_injective d Wv ->
  (forall k, (k <= d)%nat -> pt1 k = (1 - beta) * pt1 k + beta * p1 k) ->
  (forall k, (k <= d)%nat ->
     p1 k = (1 - lam) * p1 k + lam * pt1 k + eta * freeb nR d Wq1 Wk1 Wv Evec T p1 k) ->
  (forall k, (k <= d)%nat -> pt2 k = (1 - beta) * pt2 k + beta * p2 k) ->
  (forall k, (k <= d)%nat ->
     p2 k = (1 - lam) * p2 k + lam * pt2 k + eta * freeb nR d Wq2 Wk2 Wv Evec T p2 k) ->
  forall i k, (i <= d)%nat -> (k <= d)%nat ->
    regWq nR d mu Wq1 Wk1 Evec T p1 i k - regWq nR d mu Wq2 Wk2 Evec T p2 i k
      = mu * (Wq1 i k - Wq2 i k)
    /\ regWk nR d mu Wq1 Wk1 Evec T p1 i k - regWk nR d mu Wq2 Wk2 Evec T p2 i k
      = mu * (Wk1 i k - Wk2 i k).
Proof.
  intros He Hb Hi T1 S1 T2 S2 i k Hik Hkk.
  destruct (reg_field_is_mu_theta_at_fixed_points nR d mu Wq1 Wk1 Wv Evec T lam eta beta p1 pt1
              He Hb Hi T1 S1) as [E1q E1k].
  destruct (reg_field_is_mu_theta_at_fixed_points nR d mu Wq2 Wk2 Wv Evec T lam eta beta p2 pt2
              He Hb Hi T2 S2) as [E2q E2k].
  rewrite (E1q i k Hik Hkk), (E2q i k Hik Hkk), (E1k i k Hik Hkk), (E2k i k Hik Hkk).
  split; ring.
Qed.

(* ================================================================== *)
(* 2. El origen es un Nash miope estricto.                             *)
(* ================================================================== *)

Lemma wdo_exp_upper (x : R) : x <= / 2 -> exp x <= 1 + x + 2 * x * x.
Proof.
  intro Hx.
  assert (H1 : 1 - x <= exp (- x)) by (pose proof (exp_ineq1_le (- x)) as H; lra).
  assert (Hpos1 : 0 < 1 - x) by lra.
  assert (Hprod : exp x * exp (- x) = 1)
    by (rewrite <- exp_plus; replace (x + - x) with 0 by ring; apply exp_0).
  assert (Hex : 0 < exp x) by apply exp_pos.
  assert (Hle : exp x * (1 - x) <= 1) by (rewrite <- Hprod; apply Rmult_le_compat_l; lra).
  assert (Hq : 1 <= (1 + x + 2 * x * x) * (1 - x)).
  { assert (E : (1 + x + 2 * x * x) * (1 - x) = 1 + x * x * (1 - 2 * x)) by ring.
    rewrite E. assert (0 <= x * x * (1 - 2 * x)).
    { apply Rmult_le_pos; [| lra]. pose proof (Rle_0_sqr x) as Hs. unfold Rsqr in Hs. exact Hs. }
    lra. }
  apply (Rmult_le_reg_r (1 - x)); [exact Hpos1 | lra].
Qed.

Lemma ln_le_of_le_wdo (x y : R) : 0 < x -> x <= y -> ln x <= ln y.
Proof.
  intros Hx Hxy. destruct (Rle_lt_or_eq_dec x y Hxy) as [Hlt | Heq].
  - left. apply ln_increasing; assumption.
  - rewrite Heq. right. reflexivity.
Qed.

Lemma ln_le_x_minus_1_wdo (y : R) : 0 < y -> ln y <= y - 1.
Proof.
  intro Hy. pose proof (exp_ineq1_le (ln y)) as H. rewrite exp_ln in H by exact Hy. lra.
Qed.

Lemma sum_le_pointwise (f g : nat -> R) (n : nat) :
  (forall j, (j <= n)%nat -> f j <= g j) -> sum_f_R0 f n <= sum_f_R0 g n.
Proof.
  induction n as [| n IH]; intro H; simpl.
  - apply H; lia.
  - apply Rplus_le_compat; [apply IH; intros j Hj; apply H; lia | apply H; lia].
Qed.

Lemma sum_split3 (a : nat -> R) (n : nat) :
  sum_f_R0 (fun j => 1 + a j + 2 * a j * a j) n
  = INR (S n) + sum_f_R0 a n + 2 * sum_f_R0 (fun j => a j * a j) n.
Proof.
  induction n as [| n IH]; simpl.
  - ring.
  - rewrite IH. destruct n; simpl; ring.
Qed.

(* log-sum-exp of centred, small numbers is ln R plus a square *)
Theorem lse_le_log_count_plus_square (a : nat -> R) (n : nat) (M : R) :
  sum_f_R0 a n = 0 ->
  (forall j, (j <= n)%nat -> a j <= / 2) ->
  (forall j, (j <= n)%nat -> a j * a j <= M) ->
  ln (sum_f_R0 (fun j => exp (a j)) n) <= ln (INR (S n)) + 2 * M.
Proof.
  intros H0 Hhalf HM.
  assert (HR : 0 < INR (S n)) by (apply lt_0_INR; lia).
  assert (Hup : sum_f_R0 (fun j => exp (a j)) n
                <= INR (S n) + 2 * sum_f_R0 (fun j => a j * a j) n).
  { apply Rle_trans with (sum_f_R0 (fun j => 1 + a j + 2 * a j * a j) n).
    - apply sum_le_pointwise. intros j Hj. apply wdo_exp_upper, Hhalf, Hj.
    - rewrite sum_split3, H0. lra. }
  assert (Hsq : sum_f_R0 (fun j => a j * a j) n <= INR (S n) * M).
  { replace (INR (S n) * M) with (sum_f_R0 (fun _ => M) n).
    - apply sum_le_pointwise. intros j Hj. apply HM, Hj.
    - clear. induction n as [| n IH]; [simpl; ring |].
      replace (sum_f_R0 (fun _ : nat => M) (S n)) with (sum_f_R0 (fun _ : nat => M) n + M) by reflexivity.
      rewrite IH, (S_INR (S n)). ring. }
  assert (Hpos : 0 < sum_f_R0 (fun j => exp (a j)) n).
  { clear. induction n as [| n IH]; simpl; [apply exp_pos |].
    pose proof (exp_pos (a (S n))). lra. }
  assert (HM0 : 0 <= M) by (pose proof (HM 0%nat ltac:(lia)); nra).
  assert (Hb : sum_f_R0 (fun j => exp (a j)) n <= INR (S n) * (1 + 2 * M)) by nra.
  assert (Hln := ln_le_of_le_wdo (sum_f_R0 (fun j => exp (a j)) n) (INR (S n) * (1 + 2 * M)) Hpos Hb).
  rewrite ln_mult in Hln; [| exact HR | lra].
  assert (Hl1 : ln (1 + 2 * M) <= 2 * M).
  { assert (Hlt : 0 < 1 + 2 * M) by lra.
    pose proof (ln_le_x_minus_1_wdo (1 + 2 * M) Hlt). lra. }
  lra.
Qed.

(* The origin is a strict local minimum of the player's own objective with the
   state frozen: centred valences of size at most K*n2 make ln Z exceed ln R by at
   most 2 (K n2)^2, which (mu/2) n2 beats once K^2 n2 < mu/4. *)
Theorem origin_is_strict_local_min (a : nat -> R) (n : nat) (mu K n2 : R) :
  0 < n2 -> 0 <= K -> K * n2 <= / 2 -> K * K * n2 < mu / 4 ->
  sum_f_R0 a n = 0 ->
  (forall j, (j <= n)%nat -> - (K * n2) <= a j <= K * n2) ->
  - ln (INR (S n)) < - ln (sum_f_R0 (fun j => exp (a j)) n) + mu / 2 * n2.
Proof.
  intros Hn2 HK Hhalf Hsmall H0 Hb.
  assert (HKn : 0 <= K * n2) by (apply Rmult_le_pos; lra).
  assert (Hsq : forall j, (j <= n)%nat -> a j * a j <= (K * n2) * (K * n2)).
  { intros j Hj. destruct (Hb j Hj). nra. }
  assert (Hle : forall j, (j <= n)%nat -> a j <= / 2).
  { intros j Hj. destruct (Hb j Hj). lra. }
  pose proof (lse_le_log_count_plus_square a n ((K * n2) * (K * n2)) H0 Hle Hsq) as Hl.
  assert (Hq : 2 * ((K * n2) * (K * n2)) < mu / 2 * n2).
  { replace (2 * ((K * n2) * (K * n2))) with (2 * (K * K * n2) * n2) by ring.
    replace (mu / 2 * n2) with (2 * (mu / 4) * n2) by field.
    apply Rmult_lt_compat_r; [exact Hn2 | lra]. }
  lra.
Qed.
