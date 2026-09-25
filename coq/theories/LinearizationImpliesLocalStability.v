(**********************************************************************)
(* LinearizationImpliesLocalStability.v                                *)
(*                                                                      *)
(* The corrected Tier 2 of sources/campo-libre-ataque-plan-2026-08-22.md *)
(* (the free-field la estabilidad rapida attack). What was originally sketched for Tier  *)
(* 2 -- turn Tier 1's Jacobian bound into a GLOBAL Lipschitz bound via   *)
(* the mean-value inequality, then invoke Banach's fixed-point theorem  *)
(* -- was found, on closer reading of `NearTiedLineLocalStability.v`'s  *)
(* own header, to answer a harder question than what Tier 1 actually    *)
(* proves: that file's Hcoercive/Hpert/HL are hypotheses AT A GIVEN     *)
(* POINT, not a family holding uniformly as p ranges over a             *)
(* neighborhood -- so there is no uniform-in-p Jacobian bound on hand    *)
(* to feed a mean-value argument.                                       *)
(*                                                                      *)
(* What Tier 1 (`near_tied_line_local_stability`) and its instance       *)
(* (`TiedLineMultiRegionInstance.v`) DO give: the LINEARIZATION of the   *)
(* softmax field at a fixed point is a strict quadratic-form contraction *)
(* -- exactly the hypothesis the discrete-time indirect/Lyapunov method  *)
(* needs. This file supplies that method: a linear part that contracts  *)
(* (`Hlinear_contraction`) plus an explicit bound on how far the real    *)
(* nonlinear field can deviate from its own linearization near the fixed *)
(* point (`HRem_bound`, a standard o(|x|) remainder bound, imported as   *)
(* an explicit hypothesis -- deriving it from the softmax field's own    *)
(* calculus is a separate, harder differentiability project, matching    *)
(* this file's convention of taking Baillon-Haddad's cocoercivity,       *)
(* Brouwer's compactness, and Opial's convergence as explicit imported   *)
(* hypotheses elsewhere in this codebase) together imply the ACTUAL      *)
(* nonlinear discrete step strictly contracts too, on an explicit ball   *)
(* of radius `rho` around the fixed point -- genuine local asymptotic    *)
(* stability of the fixed point for the real (not linearized) dynamics,  *)
(* not just of its linear approximation.                                *)
(*                                                                      *)
(* Proof technique: expand `nsq(step_nl x)` exactly as `nsq_step_expand` *)
(* does for the purely linear step (same style, generalized to allow an  *)
(* extra additive remainder term), then bound the cross term via a       *)
(* division-free Cauchy-Schwarz/AM-GM completing-the-square identity     *)
(* (`dot_young`, the same style `TiedLineMultiRegionInstance.v`'s         *)
(* `dot_prod_upper_bound` and `PsdRepeller.v`'s `outer_perturbation_bound` *)
(* already use, but for two arbitrary vectors rather than bounded ones). *)
(*                                                                      *)
(* Verification: run                                                    *)
(* `./coq/check.sh theories/LinearizationImpliesLocalStability.v`.      *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.RankOnePrimitives.
Require Import Libertad.PsdRepeller.
Open Scope R_scope.

(* --- general lincomb expansion, proved before any Section opens --- *)

Section Lincomb.
Variable n : nat.

Lemma nsq_lincomb (u v : Vec) (a b : R) :
  nsq n (fun i => a * u i + b * v i)
  = a * a * nsq n u + 2 * a * b * dot n u v + b * b * nsq n v.
Proof.
  unfold nsq, dot.
  assert (E1 : sum_f_R0 (fun i => (a * u i + b * v i) * (a * u i + b * v i)) n
             = sum_f_R0 (fun i => a * a * (u i * u i) + 2 * a * b * (u i * v i)
                                   + b * b * (v i * v i)) n).
  { apply sum_f_R0_ext. intros i _. ring. }
  rewrite E1.
  assert (E2 : sum_f_R0 (fun i => a * a * (u i * u i) + 2 * a * b * (u i * v i)
                                   + b * b * (v i * v i)) n
             = sum_f_R0 (fun i => a * a * (u i * u i)) n
               + sum_f_R0 (fun i => 2 * a * b * (u i * v i)) n
               + sum_f_R0 (fun i => b * b * (v i * v i)) n).
  { transitivity (sum_f_R0 (fun i => a * a * (u i * u i) + 2 * a * b * (u i * v i)) n
                  + sum_f_R0 (fun i => b * b * (v i * v i)) n).
    - apply sum_f_R0_plus.
    - f_equal. apply sum_f_R0_plus. }
  rewrite E2, sum_f_R0_scal_l, sum_f_R0_scal_l, sum_f_R0_scal_l.
  ring.
Qed.

(* Division-free Cauchy-Schwarz/AM-GM: for ANY real s (no sign needed),
   completing the square in nsq n (fun i => s*u i - v i) >= 0 gives this
   directly -- the same mechanism `dot_prod_upper_bound`
   (TiedLineMultiRegionInstance.v) and `outer_perturbation_bound`
   (PsdRepeller.v) already use, generalized to unbounded u, v. *)
Lemma dot_young (u v : Vec) (s : R) :
  2 * s * dot n u v <= s * s * nsq n u + nsq n v.
Proof.
  assert (H0 : nsq n (fun i => s * u i + (-1) * v i) >= 0) by apply nsq_nonneg.
  rewrite (nsq_lincomb u v s (-1)) in H0.
  nra.
Qed.

End Lincomb.

Section LinearizationImpliesLocalStability.

Variable n : nat.
Variable M : Mat.
Variable Rem : Vec -> Vec.
Variable eta delta eps rho : R.

Hypothesis Heta_pos : eta > 0.
Hypothesis Hdelta_pos : delta > 0.
(* Tier 1's own conclusion, at the fixed point this file studies -- feed
   it `near_tied_line_strict_contraction`/`tied_line_multi_region_local_
   stability`'s explicit ratio 1 - eta*(2*(r0-DC) - eta*L*L) here. *)
Hypothesis Hlinear_contraction :
  forall x : Vec, nsq n (step n M eta x) <= (1 - delta) * nsq n x.
Hypothesis Hrho_pos : rho > 0.
Hypothesis Heps_nonneg : eps >= 0.
(* The standard o(|x|) remainder bound: how far the real nonlinear field's
   deviation from the fixed point can differ from its own linearization,
   inside the ball of radius rho. Imported as an explicit hypothesis --
   deriving it from the softmax field's own calculus is a separate,
   harder differentiability project (see this file's header). *)
Hypothesis HRem_bound :
  forall x : Vec, nsq n x < rho * rho -> nsq n (Rem x) <= eps * eps * nsq n x.
(* The one genuinely new condition this file needs: the linear
   contraction margin must dominate both eta's own growth factor and the
   remainder's size. *)
Hypothesis Hshrink : (1 + eta * eta) * (1 - delta + eps * eps) < 1.

(* The actual nonlinear step near the fixed point: linear part plus the
   remainder, both scaled by eta exactly as the discrete update rule
   x_{k+1} = x_k + eta*(M x_k + Rem x_k) requires. *)
Definition step_nl (x : Vec) : Vec := fun i => step n M eta x i + eta * Rem x i.

Lemma nsq_step_nl_expand (x : Vec) :
  nsq n (step_nl x)
  = nsq n (step n M eta x) + 2 * eta * dot n (step n M eta x) (Rem x)
    + eta * eta * nsq n (Rem x).
Proof.
  unfold nsq, step_nl, dot.
  assert (E1 : sum_f_R0 (fun i => (step n M eta x i + eta * Rem x i)
                                   * (step n M eta x i + eta * Rem x i)) n
             = sum_f_R0 (fun i => step n M eta x i * step n M eta x i
                                   + 2 * eta * (step n M eta x i * Rem x i)
                                   + eta * eta * (Rem x i * Rem x i)) n).
  { apply sum_f_R0_ext. intros i _. ring. }
  rewrite E1.
  assert (E2 : sum_f_R0 (fun i => step n M eta x i * step n M eta x i
                                   + 2 * eta * (step n M eta x i * Rem x i)
                                   + eta * eta * (Rem x i * Rem x i)) n
             = sum_f_R0 (fun i => step n M eta x i * step n M eta x i) n
               + sum_f_R0 (fun i => 2 * eta * (step n M eta x i * Rem x i)) n
               + sum_f_R0 (fun i => eta * eta * (Rem x i * Rem x i)) n).
  { transitivity (sum_f_R0 (fun i => step n M eta x i * step n M eta x i
                                      + 2 * eta * (step n M eta x i * Rem x i)) n
                  + sum_f_R0 (fun i => eta * eta * (Rem x i * Rem x i)) n).
    - apply sum_f_R0_plus.
    - f_equal. apply sum_f_R0_plus. }
  rewrite E2, sum_f_R0_scal_l, sum_f_R0_scal_l.
  ring.
Qed.

(* The main theorem: the fixed point (x=0) is a genuine locally
   asymptotically stable fixed point of the ACTUAL nonlinear discrete
   map on the ball of radius rho, not just of its linearization. *)
Theorem linearization_implies_local_stability :
  forall x : Vec, vnonzero n x -> nsq n x < rho * rho ->
    nsq n (step_nl x) < nsq n x.
Proof.
  intros x Hx Hxrho.
  assert (Hxpos : 0 < nsq n x) by (apply vnonzero_nsq_pos, Hx).
  assert (Hlin := Hlinear_contraction x).
  assert (Hrem := HRem_bound x Hxrho).
  assert (Hexpand := nsq_step_nl_expand x).
  assert (Hyoung := dot_young n (step n M eta x) (Rem x) eta).
  assert (He2 : 0 <= 1 + eta * eta) by nra.
  assert (HAB : nsq n (step n M eta x) + nsq n (Rem x)
                <= (1 - delta + eps * eps) * nsq n x) by nra.
  assert (Hscaled : (1 + eta * eta) * (nsq n (step n M eta x) + nsq n (Rem x))
                   <= (1 + eta * eta) * ((1 - delta + eps * eps) * nsq n x)).
  { apply Rmult_le_compat_l; [exact He2 | exact HAB]. }
  assert (Hshrinkx : (1 + eta * eta) * (1 - delta + eps * eps) * nsq n x < nsq n x).
  { assert (Hlt : (1 + eta * eta) * (1 - delta + eps * eps) * nsq n x < 1 * nsq n x).
    { apply Rmult_lt_compat_r; [exact Hxpos | exact Hshrink]. }
    lra. }
  nra.
Qed.

End LinearizationImpliesLocalStability.
