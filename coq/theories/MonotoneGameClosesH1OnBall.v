(**********************************************************************)
(* MonotoneGameClosesH1OnBall.v                                       *)
(*                                                                    *)
(* ONE hypothesis in the RIGHT norm closes the fast layer on a ball   *)
(* (2026-09-11, evening).  Root cause of the D1 impasse: the route to  *)
(* Teorema 1 was stated as block small-gain (a derivative-free         *)
(* hypothesis in the block max-norm), which the satiated softmax game *)
(* violates in 20/24 instances while contracting in Euclidean norm    *)
(* (EuclideanContractionWithoutBlockSmallGain.v).  The Euclidean       *)
(* contraction of x -> x - eta G(x) is, at the function level, STRONG  *)
(* MONOTONICITY of the pseudo-gradient G on the ball:                  *)
(*      <G x - G y, x - y> >= mu |x - y|^2,   |G x - G y| <= L |x - y|. *)
(* No derivatives are taken anywhere: the Jacobian-Lipschitz link that *)
(* the a-posteriori certificate seemed to need disappears when the     *)
(* hypothesis is placed on G itself -- which is also what the small-   *)
(* gain files assumed (Lipschitz constants of the maps), just in the   *)
(* norm the instance actually satisfies.                               *)
(*                                                                    *)
(* Results (general dimension, Coq.Reals, this project's dotp/nsq):    *)
(*  monotone_step_contracts:  |F x - F y|^2 <= (1 - 2 eta mu + eta^2 L^2) *)
(*      |x - y|^2 on the ball, F := id - eta G.                          *)
(*  contraction_factor_lt_one: the factor is < 1 iff eta L^2 < 2 mu.     *)
(*  monotone_game_fixed_point_certified: with residual                  *)
(*      |F xh - xh| <= (1 - c) r, c := sqrt(1 - 2 eta mu + eta^2 L^2),   *)
(*      F has a unique fixed point in B(xh, r)  [BanachOnInvariantBall]. *)
(*  fixed_point_lipschitz_in_parameter: the fast half of the global Lipschitz condition -- two         *)
(*      operators G1, G2 (two parameter values) with zeros x1, x2, G1    *)
(*      mu-monotone: mu^2 |x1 - x2|^2 <= |G2 x2 - G1 x2|^2, i.e. the     *)
(*      fast equilibrium is (1/mu)-Lipschitz in the perturbation of G.   *)
(*  lyapunov_rate_from_monotonicity: the same mu is the exponential     *)
(*      rate of V = |x - x*|^2 along the flow dx/dt = -G(x): the         *)
(*      algebraic core of the ODE half of la estabilidad rapida, in the Euclidean norm    *)
(*      where LyapunovGlobalStability.v's certificate DOES apply.        *)
(*                                                                    *)
(*  monotone_cocoercive_step_contracts / cocoercive_fixed_point_certified: *)
(*      the SHARP version.  The Lipschitz bound above needs eta L^2 < 2 mu, *)
(*      which the instance at eta_0/2 fails (measured: eta ~ 0.3-1.9,     *)
(*      mu ~ 0.04-0.33, L ~ 1-3).  With beta-COCOERCIVITY,                 *)
(*      <G x - G y, x - y> >= beta |G x - G y|^2 (Baillon-Haddad gives     *)
(*      beta = 1/L for gradients; here beta is measured, ~ 1/L since kappa *)
(*      is small), the factor is 1 - 2 eta mu + eta^2 mu / beta for        *)
(*      eta <= 2 beta -- and the measured k = 0 threshold eta_0 IS 2 beta   *)
(*      within 10 % in all 24 (artifact key eta_0_over_2beta: 0.91-1.02;  *)
(*      1.0000-1.0003 against the exact local beta of cocoercivity_bounds). *)
(*                                                                    *)
(* What stays numerical: mu, beta on the ball for the softmax instance  *)
(* (estimated by sampling, analysis/delay_general_softmax.py            *)
(* monotone_certificate).  sources/small-gain-es-la-norma-equivocada-   *)
(* 2026-09-11.md.                                                       *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Require Import Libertad.BanachOnInvariantBall.
Open Scope R_scope.

Section Monotone.

Variable n : nat.
Variable G : (nat -> R) -> (nat -> R).
Variable xh : nat -> R.
Variable r mu L eta : R.
Hypothesis r_pos : 0 < r.
Hypothesis mu_pos : 0 < mu.
Hypothesis eta_pos : 0 < eta.
Hypothesis mu_le_L : mu <= L.

Hypothesis Hmono : forall x y, in_ball n xh r x -> in_ball n xh r y ->
  mu * nsq n (vsub x y) <= dotp n (vsub (G x) (G y)) (vsub x y).
Hypothesis Hlip : forall x y, in_ball n xh r x -> in_ball n xh r y ->
  nsq n (vsub (G x) (G y)) <= L * L * nsq n (vsub x y).

Definition stepF (x : nat -> R) : nat -> R := fun i => x i - eta * G x i.

(* |d - eta g|^2 = |d|^2 - 2 eta <g, d> + eta^2 |g|^2 *)
Lemma nsq_monotone_step_expand (x y : nat -> R) :
  nsq n (vsub (stepF x) (stepF y))
  = nsq n (vsub x y) - 2 * eta * dotp n (vsub (G x) (G y)) (vsub x y)
    + eta * eta * nsq n (vsub (G x) (G y)).
Proof.
  unfold nsq, dotp, stepF, vsub.
  transitivity (sum_f_R0 (fun i => (x i - y i) * (x i - y i)
                                   - 2 * eta * ((G x i - G y i) * (x i - y i))
                                   + eta * eta * ((G x i - G y i) * (G x i - G y i))) n).
  - apply sum_f_R0_ext. intros i _. ring.
  - rewrite sum_f_R0_plus, sum_f_R0_minus, sum_f_R0_scal, sum_f_R0_scal. reflexivity.
Qed.

Definition qfac : R := 1 - 2 * eta * mu + eta * eta * L * L.

Theorem monotone_step_contracts (x y : nat -> R) :
  in_ball n xh r x -> in_ball n xh r y ->
  nsq n (vsub (stepF x) (stepF y)) <= qfac * nsq n (vsub x y).
Proof.
  intros Hx Hy. rewrite nsq_monotone_step_expand. unfold qfac.
  assert (Hm := Hmono x y Hx Hy). assert (Hl := Hlip x y Hx Hy).
  assert (He2 : 0 <= eta * eta) by nra.
  assert (H1 : - 2 * eta * dotp n (vsub (G x) (G y)) (vsub x y) <= - 2 * eta * (mu * nsq n (vsub x y)))
    by nra.
  assert (H2 : eta * eta * nsq n (vsub (G x) (G y)) <= eta * eta * (L * L * nsq n (vsub x y)))
    by (apply Rmult_le_compat_l; assumption).
  nra.
Qed.

Lemma qfac_nonneg : 0 <= qfac.
Proof.
  unfold qfac.
  (* (1 - eta mu)^2 + eta^2 (L^2 - mu^2) *)
  assert (H : 0 <= (1 - eta * mu) * (1 - eta * mu)) by apply Rle_0_sqr.
  assert (H2 : 0 <= eta * eta * (L * L - mu * mu)) by (apply Rmult_le_pos; nra).
  nra.
Qed.

Theorem contraction_factor_lt_one : eta * L * L < 2 * mu <-> qfac < 1.
Proof. unfold qfac. split; intro H; nra. Qed.

Definition cfac : R := sqrt qfac.

Lemma cfac_sq : cfac * cfac = qfac.
Proof. unfold cfac. apply sqrt_sqrt. apply qfac_nonneg. Qed.

Lemma cfac_nonneg : 0 <= cfac.
Proof. apply sqrt_pos. Qed.

Lemma cfac_lt_one : eta * L * L < 2 * mu -> cfac < 1.
Proof.
  intro H. apply contraction_factor_lt_one in H. unfold cfac.
  rewrite <- sqrt_1. apply sqrt_lt_1; [apply qfac_nonneg | lra | exact H].
Qed.

(* THE CLOSURE: unique fixed point of the step in the ball, from the
   step-size condition and the residual at the centre *)
Theorem monotone_game_fixed_point_certified :
  eta * L * L < 2 * mu ->
  nrm n (vsub (stepF xh) xh) <= (1 - cfac) * r ->
  (exists p, in_ball n xh r p /\ nsq n (vsub (stepF p) p) = 0) /\
  (forall p q, in_ball n xh r p -> in_ball n xh r q ->
     nsq n (vsub (stepF p) p) = 0 -> nsq n (vsub (stepF q) q) = 0 -> nsq n (vsub p q) = 0).
Proof.
  intros Hstep Hres.
  apply (banach_certified n stepF xh r cfac r_pos cfac_nonneg (cfac_lt_one Hstep)); [| exact Hres].
  intros x y Hx Hy. rewrite cfac_sq. apply monotone_step_contracts; assumption.
Qed.

(* a fixed point of the step is a zero of G (eta > 0) *)
Lemma step_fixed_iff_zero (p : nat -> R) :
  nsq n (vsub (stepF p) p) = 0 <-> nsq n (G p) = 0.
Proof.
  unfold nsq, dotp, stepF, vsub.
  assert (E : sum_f_R0 (fun i => (p i - eta * G p i - p i) * (p i - eta * G p i - p i)) n
              = eta * eta * sum_f_R0 (fun i => G p i * G p i) n).
  { rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros i _. ring. }
  rewrite E. split; intro H.
  - apply Rmult_integral in H. destruct H as [H | H]; [| exact H].
    apply Rmult_integral in H. destruct H as [H | H]; lra.
  - rewrite H. ring.
Qed.

(* the ODE half: along dx/dt = -G(x), V = |x - x*|^2 has rate -2 mu.
   The algebraic core (the derivative of V is -2 <G x - G x*, x - x*> once
   G x* = 0); mu is the same constant. *)
Lemma lyapunov_rate_from_monotonicity (x xs : nat -> R) :
  in_ball n xh r x -> in_ball n xh r xs ->
  - 2 * dotp n (vsub (G x) (G xs)) (vsub x xs) <= - 2 * mu * nsq n (vsub x xs).
Proof. intros Hx Hs. assert (H := Hmono x xs Hx Hs). lra. Qed.

End Monotone.

(* ------------------------------------------------------------------ *)
(* The sharp version: cocoercivity instead of a Lipschitz constant.    *)
(* ------------------------------------------------------------------ *)

Section Cocoercive.

Variable n : nat.
Variable G : (nat -> R) -> (nat -> R).
Variable xh : nat -> R.
Variable r mu beta eta : R.
Hypothesis r_pos : 0 < r.
Hypothesis mu_pos : 0 < mu.
Hypothesis beta_pos : 0 < beta.
Hypothesis eta_pos : 0 < eta.
Hypothesis eta_le : eta <= 2 * beta.

Hypothesis Hmono : forall x y, in_ball n xh r x -> in_ball n xh r y ->
  mu * nsq n (vsub x y) <= dotp n (vsub (G x) (G y)) (vsub x y).
Hypothesis Hcoco : forall x y, in_ball n xh r x -> in_ball n xh r y ->
  beta * nsq n (vsub (G x) (G y)) <= dotp n (vsub (G x) (G y)) (vsub x y).

Definition qcoco : R := 1 - 2 * eta * mu + eta * eta * mu / beta.

Theorem monotone_cocoercive_step_contracts (x y : nat -> R) :
  in_ball n xh r x -> in_ball n xh r y ->
  nsq n (vsub (stepF G eta x) (stepF G eta y)) <= qcoco * nsq n (vsub x y).
Proof.
  intros Hx Hy. rewrite nsq_monotone_step_expand. unfold qcoco.
  set (D := nsq n (vsub x y)). set (P := dotp n (vsub (G x) (G y)) (vsub x y)).
  set (Gg := nsq n (vsub (G x) (G y))).
  assert (Hm := Hmono x y Hx Hy). assert (Hc := Hcoco x y Hx Hy). fold D P Gg in Hm, Hc.
  assert (HD := nsq_nonneg n (vsub x y)). fold D in HD.
  (* eta^2 Gg <= eta^2 P / beta *)
  assert (H1 : eta * eta * Gg <= eta * eta * P / beta).
  { unfold Rdiv. apply Rmult_le_reg_r with beta; [exact beta_pos |].
    replace (eta * eta * P * / beta * beta) with (eta * eta * P) by (field; lra).
    replace (eta * eta * Gg * beta) with (eta * eta * (beta * Gg)) by ring.
    apply Rmult_le_compat_l; [nra | exact Hc]. }
  (* - P * eta (2 - eta/beta) <= - mu D * eta (2 - eta/beta), the bracket >= 0 *)
  assert (Hbr : 0 <= 2 - eta / beta).
  { unfold Rdiv. apply Rmult_le_reg_r with beta; [exact beta_pos |].
    replace ((2 - eta * / beta) * beta) with (2 * beta - eta) by (field; lra). lra. }
  assert (H2 : - (P * (eta * (2 - eta / beta))) <= - (mu * D * (eta * (2 - eta / beta)))).
  { apply Ropp_le_contravar. apply Rmult_le_compat_r; [| exact Hm].
    apply Rmult_le_pos; lra. }
  (* assemble: D - 2 eta P + eta^2 Gg <= D - 2 eta P + eta^2 P/beta = D - P eta (2 - eta/beta) *)
  assert (Heq : D - 2 * eta * P + eta * eta * P / beta = D - P * (eta * (2 - eta / beta))) by (unfold Rdiv; ring).
  assert (Heq2 : D - mu * D * (eta * (2 - eta / beta)) = (1 - 2 * eta * mu + eta * eta * mu / beta) * D) by (unfold Rdiv; ring).
  lra.
Qed.

(* mu * beta <= 1 is forced by mono + coco + Cauchy-Schwarz at any pair with
   G x <> G y (mu beta P^2 <= P^2); we take it as the explicit hypothesis it is
   -- measured 0.02-0.6 in the instances *)
Hypothesis mu_beta_le_one : mu * beta <= 1.

Lemma qcoco_nonneg : 0 <= qcoco.
Proof.
  unfold qcoco.
  assert (Heq : 1 - 2 * eta * mu + eta * eta * mu / beta
                = (1 - eta * mu) * (1 - eta * mu) + eta * eta * mu * (1 - mu * beta) / beta)
    by (field; lra).
  rewrite Heq.
  apply Rplus_le_le_0_compat; [apply Rle_0_sqr |].
  unfold Rdiv. apply Rmult_le_pos; [| left; apply Rinv_0_lt_compat; exact beta_pos].
  apply Rmult_le_pos; [nra | lra].
Qed.

Definition ccoco : R := sqrt qcoco.

Lemma ccoco_sq : ccoco * ccoco = qcoco.
Proof. apply sqrt_sqrt. apply qcoco_nonneg. Qed.

Lemma ccoco_lt_one : eta < 2 * beta -> ccoco < 1.
Proof.
  intro H. unfold ccoco. rewrite <- sqrt_1. apply sqrt_lt_1; [apply qcoco_nonneg | lra |].
  unfold qcoco.
  (* 1 - 2 eta mu + eta^2 mu/beta = 1 - eta mu (2 - eta/beta) < 1 *)
  assert (Hbr : 0 < 2 - eta / beta).
  { unfold Rdiv. apply Rmult_lt_reg_r with beta; [exact beta_pos |].
    replace ((2 - eta * / beta) * beta) with (2 * beta - eta) by (field; lra). lra. }
  assert (Hp : 0 < eta * mu * (2 - eta / beta)) by (repeat apply Rmult_lt_0_compat; lra).
  unfold Rdiv in *. lra.
Qed.

Theorem cocoercive_fixed_point_certified :
  eta < 2 * beta ->
  nrm n (vsub (stepF G eta xh) xh) <= (1 - ccoco) * r ->
  (exists p, in_ball n xh r p /\ nsq n (vsub (stepF G eta p) p) = 0) /\
  (forall p q, in_ball n xh r p -> in_ball n xh r q ->
     nsq n (vsub (stepF G eta p) p) = 0 -> nsq n (vsub (stepF G eta q) q) = 0 ->
     nsq n (vsub p q) = 0).
Proof.
  intros Hstep Hres.
  apply (banach_certified n (stepF G eta) xh r ccoco r_pos (sqrt_pos _) (ccoco_lt_one Hstep)); [| exact Hres].
  intros x y Hx Hy. rewrite ccoco_sq. apply monotone_cocoercive_step_contracts; assumption.
Qed.

End Cocoercive.

(* ------------------------------------------------------------------ *)
(* the fast half of the global Lipschitz condition: the equilibrium is (1/mu)-Lipschitz in the        *)
(* parameter.  Two operators G1 (parameter theta) and G2 (theta'),     *)
(* zeros x1 and x2, G1 mu-monotone between them.                       *)
(* ------------------------------------------------------------------ *)

Section ParameterLipschitz.

Variable n : nat.
Variable G1 G2 : (nat -> R) -> (nat -> R).
Variable mu : R.
Hypothesis mu_pos : 0 < mu.

Lemma dotp_vsub_l (a b c : nat -> R) :
  dotp n (vsub a b) c = dotp n a c - dotp n b c.
Proof. unfold dotp, vsub. rewrite <- sum_f_R0_minus. apply sum_f_R0_ext. intros i _. ring. Qed.

Theorem fixed_point_lipschitz_in_parameter (x1 x2 : nat -> R) :
  mu * nsq n (vsub x1 x2) <= dotp n (vsub (G1 x1) (G1 x2)) (vsub x1 x2) ->
  nsq n (G1 x1) = 0 -> nsq n (G2 x2) = 0 ->
  mu * mu * nsq n (vsub x1 x2) <= nsq n (vsub (G2 x2) (G1 x2)).
Proof.
  intros Hmono H1 H2.
  set (d := vsub x1 x2) in *.
  (* <G1 x1 - G1 x2, d> = <G2 x2 - G1 x2, d>, both zeros dropping out *)
  assert (Hz1 : dotp n (G1 x1) d = 0) by (rewrite dotp_sym; apply nsq_zero_dotp_zero; exact H1).
  assert (Hz2 : dotp n (G2 x2) d = 0) by (rewrite dotp_sym; apply nsq_zero_dotp_zero; exact H2).
  assert (Heq : dotp n (vsub (G1 x1) (G1 x2)) d = dotp n (vsub (G2 x2) (G1 x2)) d).
  { rewrite !dotp_vsub_l. lra. }
  rewrite Heq in Hmono.
  assert (Hcs := cauchy_schwarz n (vsub (G2 x2) (G1 x2)) d).
  assert (Hnn := nsq_nonneg n d). assert (Hgn := nsq_nonneg n (vsub (G2 x2) (G1 x2))).
  destruct Hnn as [Hpos | Hzero].
  - (* (mu |d|^2)^2 <= <.,d>^2 <= |G2x2 - G1x2|^2 |d|^2, divide by |d|^2 *)
    assert (Hd0 : 0 <= dotp n (vsub (G2 x2) (G1 x2)) d) by nra.
    assert (Hsq : mu * nsq n d * (mu * nsq n d)
                  <= nsq n (vsub (G2 x2) (G1 x2)) * nsq n d).
    { apply Rle_trans with (dotp n (vsub (G2 x2) (G1 x2)) d * dotp n (vsub (G2 x2) (G1 x2)) d);
        [| exact Hcs].
      apply Rmult_le_compat; try nra. }
    apply Rmult_le_reg_r with (nsq n d); [exact Hpos | nra].
  - rewrite <- Hzero. nra.
Qed.

End ParameterLipschitz.

(* ------------------------------------------------------------------ *)
(* The audit of 2026-09-12 noted that mu_beta_le_one is assumed where  *)
(* it can be derived: monotonicity, cocoercivity and Cauchy-Schwarz at *)
(* ANY pair whose images differ force mu * beta <= 1.  So the Section  *)
(* hypothesis is not an extra assumption on the game -- it only rules  *)
(* out the degenerate case in which G is constant on the ball.         *)
(* ------------------------------------------------------------------ *)

Section MuBetaDerived.

Variable n : nat.
Variable G : (nat -> R) -> (nat -> R).
Variable mu beta : R.
Hypothesis mu_pos : 0 < mu.
Hypothesis beta_pos : 0 < beta.

Theorem mu_beta_le_one_of_nondegenerate (x y : nat -> R) :
  mu * nsq n (vsub x y) <= dotp n (vsub (G x) (G y)) (vsub x y) ->
  beta * nsq n (vsub (G x) (G y)) <= dotp n (vsub (G x) (G y)) (vsub x y) ->
  0 < nsq n (vsub (G x) (G y)) ->
  mu * beta <= 1.
Proof.
  intros Hm Hc Hg.
  set (P := dotp n (vsub (G x) (G y)) (vsub x y)) in *.
  set (D := nsq n (vsub x y)) in *. set (Gg := nsq n (vsub (G x) (G y))) in *.
  assert (Hcs := cauchy_schwarz n (vsub (G x) (G y)) (vsub x y)). fold P Gg D in Hcs.
  assert (HD := nsq_nonneg n (vsub x y)). fold D in HD.
  (* P > 0 from cocoercivity and Gg > 0; then mu D <= P and beta Gg <= P give
     mu beta D Gg <= P^2 <= Gg D, and D > 0 since P > 0 forces D > 0 *)
  assert (HP : 0 < P) by nra.
  assert (HDpos : 0 < D).
  { destruct HD as [HD | HD]; [exact HD |]. exfalso. rewrite <- HD in Hcs. nra. }
  assert (Hprod : mu * beta * (D * Gg) <= P * P).
  { replace (mu * beta * (D * Gg)) with ((mu * D) * (beta * Gg)) by ring.
    apply Rmult_le_compat; try nra. }
  assert (Hpos : 0 < D * Gg) by (apply Rmult_lt_0_compat; assumption).
  apply Rmult_le_reg_r with (D * Gg); [exact Hpos |].
  rewrite Rmult_1_l. apply Rle_trans with (P * P); [exact Hprod | lra].
Qed.

End MuBetaDerived.
