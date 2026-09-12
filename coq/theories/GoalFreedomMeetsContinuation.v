(**********************************************************************)
(* GoalFreedomMeetsContinuation.v                                     *)
(*                                                                    *)
(* THE TWO FREEDOMS MEET INSIDE THE GAME (2026-09-12).                 *)
(* Observacion 14 says the framework leaves gamma (goal-freedom, the   *)
(* slope of the reaction curve) and |lambda| (continuation) unrelated  *)
(* -- independent by non-specification.  In the satiated two-player    *)
(* game both are computable, and they are tied by the step:            *)
(*                                                                    *)
(*     gamma_max * (1 - |lambda|_slow) = eta.                          *)
(*                                                                    *)
(* gamma_max is the susceptibility of the joint equilibrium to a       *)
(* constant push f on one player's field (the measured reaction        *)
(* curve of §3.2: perturb and read the response); |lambda|_slow is     *)
(* the multiplier of the slowest continuation mode of J = I - eta DG.  *)
(* Measured on the 24 instances: sup |dx*| / |f| = 0.994 / mu, and     *)
(* eta / (1 - rho_slow) = 1 / mu to three decimals.                    *)
(*                                                                    *)
(* This file proves the two inequalities that make the relation a     *)
(* theorem rather than a coincidence (the equality along the slow mode *)
(* is the spectral theorem, measured, not mechanized):                 *)
(*   susceptibility_bounded_by_monotonicity : if G is mu-monotone and  *)
(*     x1, x2 are zeros of G and of G - f, then mu^2 |x1 - x2|^2 <= |f|^2 *)
(*     (fixed_point_lipschitz_in_parameter with G2 := G - f);           *)
(*   freedom_product_is_the_step : with rho := 1 - eta mu the slow     *)
(*     multiplier, (1 - rho)^2 |x1 - x2|^2 <= eta^2 |f|^2.               *)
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

(* THE RELATION: with the slow multiplier rho = 1 - eta mu,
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
