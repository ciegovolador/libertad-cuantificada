(*
 * Teorema 1(i), item (d): local exponential stability of the NONLINEAR
 * slow-game ODE near a fixed point, from stability of its linearization
 * -- the "Lyapunov linearization reduction" every file in this chain
 * (GronwallExponentialDecay.v, LyapunovQuadraticDerivative.v,
 * Teorema1LocalStabilityAssembled.v) has honestly flagged as the one
 * remaining classical, unmechanized step.
 *
 * Standard scope, matching how "linearization implies local asymptotic
 * stability" is actually proved (Lyapunov's indirect method): NOT full
 * Hartman-Grobman topological conjugacy, just exponential decay of the
 * SAME quadratic Lyapunov function V, now for a curve solving the
 * PERTURBED ODE theta' = -J theta + R(theta) (R the nonlinear remainder,
 * R(0)=0 implicitly since R only ever appears evaluated at theta(t)),
 * given the remainder's contribution to V' is a bounded FRACTION mu<1 of
 * the dissipation theta^T Q theta -- the standard way to state "R is a
 * small enough perturbation of the linear part" without needing to
 * construct Frechet differentiability or an o(|.|) remainder bound from
 * scratch (this project has never built multivariate differentiability
 * beyond PerturbationMeasurementAxisProbe.v's per-axis partial derivatives, which
 * give existence of J := Gamma at the fixed point, but not, by themselves,
 * a uniform
 * remainder estimate -- importing the CONSEQUENCE as a hypothesis matches
 * this project's own Hecho 5/Borkar convention, same as Pursuit.v's
 * Hderiv and PerturbationMeasurementSegmentTFC.v's Hchain).
 *
 * Key generalization this file rests on: LyapunovQuadraticDerivative.v's
 * BigA/BigB/BigA_eq_BigB/inner_deriv/derivable_pt_lim_sum_f_R0 turn out
 * to be ODE-INDEPENDENT -- they only need P symmetric and theta
 * differentiable, never HODE/HLyap/Q. Only BigA_after_ODE substitutes
 * the specific linear ODE. So the nonlinear case is NOT a fresh proof:
 * define thetaprime_lin i t := -sum_j J_ij theta_j t (the "as if linear"
 * derivative, satisfying the ORIGINAL linear ODE by construction/
 * reflexivity), split thetaprime = thetaprime_lin + R(theta) (BigA_split,
 * one sum_f_R0_plus each level), and BigA_after_ODE applies to
 * thetaprime_lin VERBATIM, unchanged, imported not re-derived. The extra
 * cross term CrossR falls out of the split for free.
 *)

Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.GronwallExponentialDecay.
Require Import Libertad.LyapunovRayleighSandwich.
Require Import Libertad.LyapunovQuadraticDerivative.
Open Scope R_scope.

Section Teorema1NonlinearPerturbation.

Variable n : nat.
Variable theta thetaprime : nat -> R -> R.
Variable J P Q : nat -> nat -> R.
Variable Rem : nat -> (nat -> R) -> R. (* the nonlinear remainder, coordinate i *)
Variable b c mu : R.

Hypothesis HPsym : forall i j, (i <= n)%nat -> (j <= n)%nat -> P i j = P j i.
Hypothesis Hderiv : forall i, (i <= n)%nat ->
  forall t, derivable_pt_lim (theta i) t (thetaprime i t).

(* the PERTURBED (nonlinear) slow-game ODE *)
Hypothesis HODE_nl : forall i, (i <= n)%nat ->
  forall t, thetaprime i t
    = - sum_f_R0 (fun j => J i j * theta j t) n + Rem i (fun l => theta l t).

Hypothesis Hcert : lyap_certificate n J P Q b c.

Definition CrossR (t : R) : R :=
  sum_f_R0 (fun i => sum_f_R0 (fun j => Rem i (fun l => theta l t) * P i j * theta j t) n) n.

Hypothesis Hmu0 : 0 <= mu.
Hypothesis Hmu1 : mu < 1.
(* the key perturbation hypothesis: R's contribution to V' (2*CrossR --
   both the BigA and BigB cross terms carry it, the same reason Q doubles
   the linear part via J^T P + P J) is a bounded fraction of the
   dissipation -- see the file header for why this, not an o(|.|)
   remainder estimate, is the right level of import here *)
Hypothesis Hcross : forall t, 2 * CrossR t <= mu * qform n Q (fun i => theta i t).

Definition thetaprime_lin (i : nat) (t : R) : R := - sum_f_R0 (fun j => J i j * theta j t) n.

Lemma thetaprime_split (i : nat) (Hi : (i <= n)%nat) (t : R) :
  thetaprime i t = thetaprime_lin i t + Rem i (fun l => theta l t).
Proof. unfold thetaprime_lin. exact (HODE_nl i Hi t). Qed.

Lemma BigA_split (t : R) :
  BigA n theta thetaprime P t = BigA n theta thetaprime_lin P t + CrossR t.
Proof.
  unfold BigA, CrossR.
  rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros i Hi.
  rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros j Hj.
  rewrite (thetaprime_split i Hi t). ring.
Qed.

Lemma BigA_thetaprime_lin_eq (t : R) :
  BigA n theta thetaprime_lin P t = - QF1 n theta J P t.
Proof.
  apply BigA_after_ODE.
  intros i Hi s. unfold thetaprime_lin. reflexivity.
Qed.

(* ---- headline: V'(t) = -theta(t)^T Q theta(t) + CrossR(t) --------------- *)

Theorem V_deriv_nl (t : R) :
  derivable_pt_lim (V n theta P) t
    (- sum_f_R0 (fun i => sum_f_R0 (fun j => theta i t * Q i j * theta j t) n) n + 2 * CrossR t).
Proof.
  unfold V.
  assert (Houter := derivable_pt_lim_sum_f_R0
    (fun i s => sum_f_R0 (fun j => theta i s * P i j * theta j s) n)
    (fun i t => sum_f_R0 (fun j => thetaprime i t * P i j * theta j t + theta i t * P i j * thetaprime j t) n)
    t n
    (fun i Hi => inner_deriv n theta thetaprime P Hderiv i Hi t)).
  assert (Hrw : sum_f_R0 (fun i => sum_f_R0 (fun j =>
                  thetaprime i t * P i j * theta j t + theta i t * P i j * thetaprime j t) n) n
              = - sum_f_R0 (fun i => sum_f_R0 (fun j => theta i t * Q i j * theta j t) n) n
                + 2 * CrossR t).
  { assert (Hsplit : sum_f_R0 (fun i => sum_f_R0 (fun j =>
                        thetaprime i t * P i j * theta j t + theta i t * P i j * thetaprime j t) n) n
                    = BigA n theta thetaprime P t + BigB n theta thetaprime P t).
    { unfold BigA, BigB. rewrite <- sum_f_R0_plus.
      apply sum_f_R0_ext. intros i _. apply sum_f_R0_plus. }
    rewrite Hsplit, <- (BigA_eq_BigB n theta thetaprime P HPsym t),
            (BigA_split t), (BigA_thetaprime_lin_eq t).
    assert (HQ : sum_f_R0 (fun i => sum_f_R0 (fun j => theta i t * Q i j * theta j t) n) n
               = QF1 n theta J P t + QF2 n theta J P t).
    { unfold QF1, QF2. rewrite <- sum_f_R0_plus.
      apply sum_f_R0_ext. intros i Hi. rewrite <- sum_f_R0_plus.
      apply sum_f_R0_ext. intros j Hj.
      destruct Hcert as [HLyap _ _ _ _].
      rewrite <- (HLyap i j Hi Hj). ring. }
    rewrite HQ, (QF1_eq_QF2 n theta J P HPsym t). ring. }
  rewrite <- Hrw. exact Houter.
Qed.

(* ---- assembly: V decays exponentially at the reduced rate (1-mu)*lyap_rate,
        under the nonlinear ODE ------------------------------------------- *)

Lemma V_is_qform (t : R) : V n theta P t = qform n P (fun i => theta i t).
Proof.
  unfold V, qform, dotp, mv.
  apply sum_f_R0_ext. intros i Hi.
  rewrite <- (sum_f_R0_scal (fun j => P i j * theta j t) (theta i t) n).
  apply sum_f_R0_ext. intros j Hj. ring.
Qed.

Theorem theorema1d_nonlinear_decay (t : R) (Ht : 0 <= t) :
  V n theta P t <= V n theta P 0 * exp (- ((1 - mu) * lyap_rate b c) * t).
Proof.
  destruct Hcert as [HLyap HubP HlbQ Hb Hc].
  apply (gronwall_exp_decay (V n theta P)
           (fun s => - sum_f_R0 (fun i => sum_f_R0 (fun j => theta i s * Q i j * theta j s) n) n
                      + 2 * CrossR s)
           ((1 - mu) * lyap_rate b c)).
  - intros s _. exact (V_deriv_nl s).
  - intros s _.
    assert (Hqq : sum_f_R0 (fun i => sum_f_R0 (fun j => theta i s * Q i j * theta j s) n) n
                = qform n Q (fun i => theta i s)).
    { unfold qform, dotp, mv.
      apply sum_f_R0_ext. intros i Hi.
      rewrite <- (sum_f_R0_scal (fun j => Q i j * theta j s) (theta i s) n).
      apply sum_f_R0_ext. intros j Hj. ring. }
    rewrite Hqq.
    assert (Hqform : V n theta P s = qform n P (fun i => theta i s)) by (apply V_is_qform).
    assert (Hsandwich := lyap_rayleigh_sandwich n P Q b c Hb (Rlt_le _ _ Hc) HubP HlbQ
                            (fun i => theta i s)).
    pose proof (Hcross s) as Hc1.
    assert (H1mu : 0 <= 1 - mu) by lra.
    nra.
  - exact Ht.
Qed.

End Teorema1NonlinearPerturbation.
