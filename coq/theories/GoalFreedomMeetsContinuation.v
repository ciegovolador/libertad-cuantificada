(**********************************************************************)
(* GoalFreedomMeetsContinuation.v                                     *)
(*                                                                    *)
(* THE TWO FREEDOMS MEET INSIDE THE GAME (2026-09-12).                 *)
(* Observacion 14 says the framework leaves gamma (goal-freedom, the   *)
(* slope of the reaction curve) and |lambda| (continuation) unrelated  *)
(* -- independent by non-specification.  In the satiated two-player    *)
(* game both are computable, and they are tied by the step:            *)
(*                                                                    *)
(*     gamma_max * (1 - (1 - eta mu)) <= eta.                          *)
(*                                                                    *)
(* gamma_max is the susceptibility of the joint equilibrium to a       *)
(* constant push f on one player's field (the measured reaction        *)
(* curve of §3.2: perturb and read the response).  1 - eta mu is the   *)
(* one-step contraction of D_xF = I - eta DG to first order, and its   *)
(* slowest multiplier only when the rotation spares a slow mode: in    *)
(* general the asymptotic product can exceed eta                       *)
(* (OneStepContractionTiesTheFreedoms.v, which proves both sides).     *)
(* Measured on the 24 instances: over random pushes sup |dx*|/|f| =   *)
(* 0.994/mu (below the bound); along the slow mode chi*mu = 1 +- 0.5%. *)
(*                                                                    *)
(* This file proves the two inequalities that make the relation a     *)
(* theorem rather than a coincidence (when the equality holds is      *)
(* SusceptibilityRotationBracket.v: iff the rotation fixes a slow mode):*)
(*   susceptibility_bounded_by_monotonicity : if G is mu-monotone and  *)
(*     x1, x2 are zeros of G and of G - f, then mu^2 |x1 - x2|^2 <= |f|^2 *)
(*     (fixed_point_lipschitz_in_parameter with G2 := G - f);           *)
(*   freedom_product_is_the_step : with rho := 1 - eta mu,             *)
(*     (1 - rho)^2 |x1 - x2|^2 <= eta^2 |f|^2.  rho is DEFINED here, not *)
(*     shown to be the slowest multiplier of the step.                  *)
(* Near the frontier |lambda| -> 1 the world becomes infinitely        *)
(* movable; at T_c the transverse mu vanishes and the pair is          *)
(* infinitely susceptible to asymmetric pushes -- differentiation is   *)
(* the free direction.  sources/libertad-de-meta-encuentra-a-la-       *)
(* continuacion-2026-09-12.md.  Coq.Reals + the project's vectors.     *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Require Import Libertad.MonotoneGameClosesH1OnBall.
Open Scope R_scope.

Section Susceptibility.

Variable n : nat.
Variable G : (nat -> R) -> (nat -> R).
Variable f : nat -> R.                       (* the constant push *)
Variable mu : R.
Hypothesis mu_pos : 0 < mu.

(* the pushed field: G_f x = G x - f *)
Definition pushed (x : nat -> R) : nat -> R := fun i => G x i - f i.

Lemma pushed_diff (x : nat -> R) (i : nat) : vsub (pushed x) (G x) i = - f i.
Proof. unfold vsub, pushed. ring. Qed.

Lemma nsq_pushed_diff (x : nat -> R) : nsq n (vsub (pushed x) (G x)) = nsq n f.
Proof.
  unfold nsq, dotp. apply sum_f_R0_ext. intros i _. rewrite pushed_diff. ring.
Qed.

(* THE BOUND: a zero of G and a zero of the pushed field are at most |f|/mu apart *)
Theorem susceptibility_bounded_by_monotonicity (x1 x2 : nat -> R) :
  mu * nsq n (vsub x1 x2) <= dotp n (vsub (G x1) (G x2)) (vsub x1 x2) ->
  nsq n (G x1) = 0 -> nsq n (pushed x2) = 0 ->
  mu * mu * nsq n (vsub x1 x2) <= nsq n f.
Proof.
  intros Hmono H1 H2.
  rewrite <- (nsq_pushed_diff x2).
  exact (fixed_point_lipschitz_in_parameter n G pushed mu mu_pos x1 x2 Hmono H1 H2).
Qed.

(* THE RELATION: with rho := 1 - eta mu (a definition, not a spectral fact),
   (1 - rho)^2 |dx|^2 <= eta^2 |f|^2  --  goal-freedom times continuation margin is the step *)
Theorem freedom_product_is_the_step (x1 x2 : nat -> R) (eta rho : R) :
  0 < eta -> rho = 1 - eta * mu ->
  mu * nsq n (vsub x1 x2) <= dotp n (vsub (G x1) (G x2)) (vsub x1 x2) ->
  nsq n (G x1) = 0 -> nsq n (pushed x2) = 0 ->
  (1 - rho) * (1 - rho) * nsq n (vsub x1 x2) <= eta * eta * nsq n f.
Proof.
  intros He Hrho Hmono H1 H2.
  assert (H := susceptibility_bounded_by_monotonicity x1 x2 Hmono H1 H2).
  rewrite Hrho.
  replace ((1 - (1 - eta * mu)) * (1 - (1 - eta * mu))) with (eta * eta * (mu * mu)) by ring.
  assert (He2 : 0 <= eta * eta) by nra.
  rewrite Rmult_assoc. apply Rmult_le_compat_l; [exact He2 | exact H].
Qed.

End Susceptibility.

(* ------------------------------------------------------------------ *)
(* THE RED QUEEN COSTS GOAL-FREEDOM AND BUYS NO CONTINUATION           *)
(* (2026-09-12).  Adding an antisymmetric part K (Proposicion 7's       *)
(* rotational Red Queen) to the Jacobian leaves the monotonicity margin *)
(* mu untouched (the quadratic form of K vanishes) while the maximal    *)
(* susceptibility drops below 1/mu: in the isotropic 2x2 case           *)
(* M = mu I + theta J2 it is exactly 1/sqrt(mu^2 + theta^2).  Measured   *)
(* on the softmax instances with a unit antisymmetric K added: chi mu   *)
(* falls from 1 to 0.10-0.38 at theta = 0.8 while mu is unchanged       *)
(* (rotation_costs_freedom in artifacts/delay_general_softmax.json).    *)
(* ------------------------------------------------------------------ *)

Section RedQueen.

Variable n : nat.
Variable S K : nat -> nat -> R.
Hypothesis K_anti : forall d, dotp n d (mv n K d) = 0.

(* the margin does not see the rotation *)
Lemma rotation_keeps_the_margin (d : nat -> R) :
  dotp n d (fun i => mv n S d i + mv n K d i) = dotp n d (mv n S d).
Proof.
  unfold dotp.
  transitivity (sum_f_R0 (fun i => d i * mv n S d i + d i * mv n K d i) n).
  - apply sum_f_R0_ext. intros i _. ring.
  - rewrite sum_f_R0_plus. assert (H := K_anti d). unfold dotp in H. rewrite H. ring.
Qed.

End RedQueen.

(* the isotropic 2x2 law: (mu I + theta J2) x = f  =>  (mu^2 + theta^2) |x|^2 = |f|^2 *)
Theorem rotation_costs_goal_freedom_2d (mu theta x1 x2 f1 f2 : R) :
  mu * x1 + theta * x2 = f1 -> - theta * x1 + mu * x2 = f2 ->
  (mu * mu + theta * theta) * (x1 * x1 + x2 * x2) = f1 * f1 + f2 * f2.
Proof. intros H1 H2. rewrite <- H1, <- H2. ring. Qed.

(* so the susceptibility 1/sqrt(mu^2 + theta^2) is strictly below 1/mu as soon as
   theta <> 0, while the margin mu is unchanged: rotation costs goal-freedom and
   buys no continuation *)
Corollary rotation_strictly_lowers_susceptibility (mu theta x1 x2 f1 f2 : R) :
  0 < mu -> theta <> 0 -> 0 < f1 * f1 + f2 * f2 ->
  mu * x1 + theta * x2 = f1 -> - theta * x1 + mu * x2 = f2 ->
  mu * mu * (x1 * x1 + x2 * x2) < f1 * f1 + f2 * f2.
Proof.
  intros Hmu Hth Hf H1 H2.
  rewrite <- (rotation_costs_goal_freedom_2d mu theta x1 x2 f1 f2 H1 H2).
  assert (Hx : 0 < x1 * x1 + x2 * x2).
  { assert (Hnn : 0 <= x1 * x1 + x2 * x2) by nra.
    destruct Hnn as [H | H]; [exact H |].
    exfalso. assert (Hx1 : x1 = 0) by nra. assert (Hx2 : x2 = 0) by nra.
    subst. lra. }
  assert (Ht : 0 < theta * theta) by (destruct (Rdichotomy _ _ Hth); nra).
  nra.
Qed.
