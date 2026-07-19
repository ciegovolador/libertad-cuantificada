(**********************************************************************)
(* Sigmoid saturation bound: Finette's "cost of failure" claim, made   *)
(* quantitative for DPO's gradient weight.                             *)
(*                                                                     *)
(* Corresponds to: sources/finette-cost-of-failure-learning-rate.md    *)
(* §2 (DPO extrapolation) — the claim that DPO's gradient weight        *)
(* sigma(r_l - r_w) vanishes as the reward gap (r_w - r_l) grows, i.e. *)
(* as the "cost of failure" (how badly y_l loses to y_w) increases.    *)
(*                                                                     *)
(* What is formalized here, honestly:                                 *)
(*   - The elementary bound sigma(x) <= exp(x) for ALL real x (not     *)
(*     just x<=0), proved from scratch via 1+exp(-x) >= exp(-x).       *)
(*   - The DPO corollary: the gradient weight, as a function of the    *)
(*     reward GAP g:=r_w-r_l, is bounded above by exp(-g) -- an        *)
(*     explicit exponential decay rate, not just "approaches 0."       *)
(*                                                                     *)
(* What is NOT formalized here, and why:                               *)
(*   - The full DPO loss/gradient derivation (log-sigmoid derivative   *)
(*     algebra) -- only the saturation bound on the resulting weight   *)
(*     is proved; deriving that this weight IS the gradient coefficient*)
(*     of the DPO loss would need a differentiation framework beyond   *)
(*     what Coq.Reals gives cheaply here, and is standard calculus     *)
(*     already correct in the source material, not the novel part.    *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section Sigmoid.

Definition sigmoid (x : R) : R := 1 / (1 + exp (- x)).

(* 1 + exp(-x) > 0 always, so sigmoid is well-defined (no division by  *)
(* zero) for every real x.                                             *)
Lemma sigmoid_denom_pos (x : R) : 1 + exp (- x) > 0.
Proof.
  pose proof (exp_pos (- x)).
  lra.
Qed.

(* The core bound: sigmoid(x) <= exp(x) for ALL x, not just x <= 0.    *)
(* Proof: 1 + exp(-x) >= exp(-x) (since 1 > 0), both sides positive,   *)
(* so 1/(1+exp(-x)) <= 1/exp(-x) = exp(x) (exp(-x)*exp(x) = exp(0) = 1)*)
Theorem sigmoid_le_exp (x : R) : sigmoid x <= exp x.
Proof.
  unfold sigmoid.
  pose proof (exp_pos (- x)) as Hpos.
  assert (Hinv : / (1 + exp (- x)) <= / exp (- x)).
  { apply Rinv_le_contravar; lra. }
  assert (Heq : / exp (- x) = exp x).
  { pose proof (exp_Ropp (- x)) as H.
    rewrite Ropp_involutive in H.
    rewrite H. reflexivity. }
  unfold Rdiv. rewrite Rmult_1_l.
  rewrite <- Heq. exact Hinv.
Qed.

(* Sigmoid is always strictly positive: never literally reaches zero,  *)
(* only approaches it -- "the gradient never fully dies, it decays     *)
(* exponentially fast," matching the source material's own framing.   *)
Theorem sigmoid_pos (x : R) : sigmoid x > 0.
Proof.
  unfold sigmoid.
  apply Rdiv_lt_0_compat; [lra | apply sigmoid_denom_pos].
Qed.

End Sigmoid.

(**********************************************************************)
(* DPO corollary: the gradient weight as a function of the reward gap  *)
(* g := r_w - r_l ("how much better the winner beat the loser," i.e.   *)
(* Finette's "cost of failure" for y_l) decays at least as fast as     *)
(* exp(-g).                                                             *)
(**********************************************************************)

Section DPOGradientWeight.

Definition dpo_gradient_weight (gap : R) : R := sigmoid (- gap).

(* The gradient weight is bounded by exp(-gap): an EXPLICIT exponential*)
(* decay rate in the reward gap, not merely "tends to 0." This is the  *)
(* quantitative version of Finette's claim as it appears in DPO.       *)
Theorem dpo_weight_decays_exponentially (gap : R) :
  dpo_gradient_weight gap <= exp (- gap).
Proof.
  unfold dpo_gradient_weight.
  apply sigmoid_le_exp.
Qed.

(* The weight is always strictly positive: DPO's gradient never        *)
(* literally reaches exactly zero for any finite reward gap, it only   *)
(* decays toward it -- consistent with sources/finette-...md's own     *)
(* "approaches" language, now a proved fact rather than an assertion.  *)
Theorem dpo_weight_never_exactly_zero (gap : R) :
  dpo_gradient_weight gap > 0.
Proof.
  unfold dpo_gradient_weight.
  apply sigmoid_pos.
Qed.

End DPOGradientWeight.

(**********************************************************************)
(* GRPO advantage: affine (shift+scale) invariance of the standardized *)
(* advantage A_i = (r_i - mu) / sigma, checked as a companion fact --  *)
(* the group-relative advantage does not change if every reward in the *)
(* group is shifted and positively rescaled by the same amounts, which *)
(* is exactly why GRPO needs no absolute reward calibration (only      *)
(* relative standing within the group matters).                        *)
(**********************************************************************)

Section GRPOAdvantageInvariance.

Variables r mu sigma a b : R.
Hypothesis Hsigma_pos : sigma > 0.
Hypothesis Ha_pos : a > 0.

Definition advantage (r mu sigma : R) : R := (r - mu) / sigma.

(* Shifting every reward in the group by b and the mean by the same b  *)
(* leaves the advantage unchanged. *)
Theorem advantage_shift_invariant :
  advantage (r + b) (mu + b) sigma = advantage r mu sigma.
Proof.
  unfold advantage. f_equal. lra.
Qed.

(* Scaling every reward and the mean by the same positive factor a,    *)
(* and the stdev by the same factor (as a linear rescale forces),      *)
(* also leaves the advantage unchanged. *)
Theorem advantage_scale_invariant :
  advantage (a * r) (a * mu) (a * sigma) = advantage r mu sigma.
Proof.
  unfold advantage.
  replace (a * r - a * mu) with (a * (r - mu)) by ring.
  field. lra.
Qed.

End GRPOAdvantageInvariance.
