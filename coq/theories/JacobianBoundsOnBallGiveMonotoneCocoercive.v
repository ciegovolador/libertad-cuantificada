(**********************************************************************)
(* JacobianBoundsOnBallGiveMonotoneCocoercive.v                       *)
(*                                                                    *)
(* THE MISSING LINK, named and reduced (2026-09-12): from pointwise    *)
(* Jacobian bounds on a ball to the function-level hypotheses of       *)
(* MonotoneGameClosesH1OnBall.v.                                       *)
(*                                                                    *)
(* That file closes la estabilidad rapida locally from two FUNCTION-level facts on the  *)
(* ball -- <G x - G y, x - y> >= mu |x - y|^2 (monotone) and             *)
(* >= beta |G x - G y|^2 (cocoercive).  What one can compute is the     *)
(* JACOBIAN: DG = S + K with mu I <= S <= L I symmetric and |K| <= kappa *)
(* antisymmetric, pointwise.  The bridge between the two is the         *)
(* fundamental theorem of calculus along the segment [y, x] of a convex *)
(* ball:                                                               *)
(*      G x - G y = Mbar (x - y),   Mbar := int_0^1 DG(y + t (x - y)) dt, *)
(* and Mbar inherits the pointwise bounds because the symmetric and     *)
(* antisymmetric parts average separately and the bounds are convex.   *)
(*                                                                    *)
(* This file takes that ONE analytic fact as its hypothesis            *)
(* (segment_average) -- stated without integrals: for every pair in the *)
(* ball there is a matrix Mbar = Sbar + Kbar with the pointwise bounds   *)
(* and G x - G y = Mbar (x - y) -- and proves the rest:                  *)
(*   monotone_on_ball   : <G x - G y, x - y> >= mu |x - y|^2              *)
(*   cocoercive_on_ball : <G x - G y, x - y> >= beta |G x - G y|^2 with   *)
(*                        beta = 1 / (sqrt L + kappa / sqrt mu)^2       *)
(*                        (PerturbedBaillonHaddad.v applied to Mbar)    *)
(*   la estabilidad rapida local for the step x - eta G x, eta < 2 beta, via              *)
(*   cocoercive_fixed_point_certified.                                  *)
(* So the whole chain -- Jacobian bounds on the ball + residual at the  *)
(* centre => existence, uniqueness, contraction -- is mechanized modulo *)
(* the segment-average identity -- itself proved in                    *)
(* SegmentAverageFromJacobian.v from the chain rule for DG -- and the    *)
(* ball bounds themselves follow from the centre values                 *)
(* by continuity (mu_ball >= mu(x_hat) - L_J r) with L_J the Lipschitz  *)
(* constant of DG, measured in analysis/delay_general_softmax.py        *)
(* (jacobian_ball_certificate) and not yet bounded in closed form.      *)
(* Coq.Reals + this project's dotp/nsq/mv.                              *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Require Import Libertad.BanachOnInvariantBall.
Require Import Libertad.PerturbedBaillonHaddad.
Require Import Libertad.MonotoneGameClosesH1OnBall.
Open Scope R_scope.

Section Link.

Variable n : nat.
Variable G : (nat -> R) -> (nat -> R).
Variable xh : nat -> R.
Variable r : R.
Hypothesis r_pos : 0 < r.
(* pointwise Jacobian bounds on the ball, sqrt-free: mu = m^2, L = s^2 *)
Variable s m kappa : R.
Hypothesis s_pos : 0 < s.
Hypothesis m_pos : 0 < m.
Hypothesis kappa_nonneg : 0 <= kappa.

(* THE ONE ANALYTIC HYPOTHESIS: the segment average of the Jacobian *)
Hypothesis segment_average :
  forall x y, in_ball n xh r x -> in_ball n xh r y ->
  exists Sb Kb : nat -> nat -> R,
    (forall i j, Sb i j = Sb j i) /\
    (forall d, dotp n d (mv n Kb d) = 0) /\
    (forall d, m * m * nsq n d <= qform n Sb d) /\
    (forall d, qform n Sb d <= s * s * nsq n d) /\
    (forall d, nsq n (mv n Kb d) <= kappa * kappa * nsq n d) /\
    (forall i, (i <= n)%nat -> G x i - G y i = mv n Sb (vsub x y) i + mv n Kb (vsub x y) i).

(* the difference G x - G y, as a vector, equals Mbar (x - y) on 0..n *)
Lemma diff_as_mvM (x y : nat -> R) (Sb Kb : nat -> nat -> R)
  (Hid : forall i, (i <= n)%nat -> G x i - G y i = mv n Sb (vsub x y) i + mv n Kb (vsub x y) i) :
  nsq n (vsub (G x) (G y)) = nsq n (mvM n Sb Kb (vsub x y))
  /\ dotp n (vsub (G x) (G y)) (vsub x y) = dotp n (mvM n Sb Kb (vsub x y)) (vsub x y).
Proof.
  split.
  - unfold nsq, dotp. apply sum_f_R0_ext. intros i Hi. unfold vsub at 1 2, mvM. rewrite (Hid i Hi). reflexivity.
  - unfold dotp. apply sum_f_R0_ext. intros i Hi. unfold vsub at 1, mvM. rewrite (Hid i Hi). reflexivity.
Qed.

Theorem monotone_on_ball (x y : nat -> R) :
  in_ball n xh r x -> in_ball n xh r y ->
  m * m * nsq n (vsub x y) <= dotp n (vsub (G x) (G y)) (vsub x y).
Proof.
  intros Hx Hy.
  destruct (segment_average x y Hx Hy) as [Sb [Kb [Hsym [Hanti [Hlo [Hhi [Hk Hid]]]]]]].
  destruct (diff_as_mvM x y Sb Kb Hid) as [_ E2]. rewrite E2.
  rewrite (dotp_mvM n Sb Kb Hanti (vsub x y)).
  apply Hlo.
Qed.

Definition beta_link : R := / ((s + kappa / m) * (s + kappa / m)).

Lemma beta_link_pos : 0 < beta_link.
Proof.
  unfold beta_link. apply Rinv_0_lt_compat.
  assert (H : 0 < s + kappa / m).
  { unfold Rdiv. assert (0 <= kappa * / m) by (apply Rmult_le_pos; [exact kappa_nonneg | left; apply Rinv_0_lt_compat; exact m_pos]). lra. }
  nra.
Qed.

Theorem cocoercive_on_ball (x y : nat -> R) :
  in_ball n xh r x -> in_ball n xh r y ->
  beta_link * nsq n (vsub (G x) (G y)) <= dotp n (vsub (G x) (G y)) (vsub x y).
Proof.
  intros Hx Hy.
  destruct (segment_average x y Hx Hy) as [Sb [Kb [Hsym [Hanti [Hlo [Hhi [Hk Hid]]]]]]].
  destruct (diff_as_mvM x y Sb Kb Hid) as [E1 E2]. rewrite E1, E2.
  assert (Hpbh := perturbed_baillon_haddad n Sb Kb Hsym Hanti s m kappa s_pos m_pos kappa_nonneg Hlo Hhi Hk (vsub x y)).
  set (c := (s + kappa / m) * (s + kappa / m)) in *.
  assert (Hc : 0 < c).
  { unfold c. assert (H : 0 < s + kappa / m).
    { unfold Rdiv. assert (0 <= kappa * / m) by (apply Rmult_le_pos; [exact kappa_nonneg | left; apply Rinv_0_lt_compat; exact m_pos]). lra. }
    nra. }
  unfold beta_link. fold c.
  apply Rmult_le_reg_l with c; [exact Hc |].
  replace (c * (/ c * nsq n (mvM n Sb Kb (vsub x y)))) with (nsq n (mvM n Sb Kb (vsub x y))) by (field; lra).
  exact Hpbh.
Qed.

(* THE CHAIN: Jacobian bounds on the ball + step condition + residual => la estabilidad rapida local *)
Theorem jacobian_bounds_give_local_H1 (eta : R) :
  0 < eta -> eta < 2 * beta_link -> m * m * beta_link <= 1 ->
  nrm n (vsub (stepF G eta xh) xh) <= (1 - ccoco (m * m) beta_link eta) * r ->
  (exists p, in_ball n xh r p /\ nsq n (vsub (stepF G eta p) p) = 0) /\
  (forall p q, in_ball n xh r p -> in_ball n xh r q ->
     nsq n (vsub (stepF G eta p) p) = 0 -> nsq n (vsub (stepF G eta q) q) = 0 ->
     nsq n (vsub p q) = 0).
Proof.
  intros He Hstep Hmb Hres.
  exact (cocoercive_fixed_point_certified n G xh r (m * m) beta_link eta r_pos
           (Rmult_lt_0_compat m m m_pos m_pos) beta_link_pos He (Rlt_le _ _ Hstep)
           monotone_on_ball cocoercive_on_ball Hmb Hstep Hres).
Qed.

End Link.
