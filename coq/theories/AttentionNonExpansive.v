(**********************************************************************)
(* Non-expansiveness bound on softmax attention's Jacobian, N=2 case.  *)
(*                                                                     *)
(* Corresponds to: sources/network-science-combinatorial-bridge.md,   *)
(* section "Resuelto: la no-expansividad de b, derivada desde cero".   *)
(*                                                                     *)
(* Context: that source file derives, for general N regions, the      *)
(* bound ||db/dp||_op <= (1/T)*||Wq||*||Wk||*||Wv||*R_E^2, via the     *)
(* paper's own db/dN = (1/T)*Cov_w(V,C) identity (Apéndice C) plus     *)
(* Cauchy-Schwarz and Popoviciu's inequality. That bound was checked   *)
(* against an independent derivation already in gaps-demostrados.md   *)
(* (Lema 1) and survived a dedicated adversarial review (only a       *)
(* citation fix and a finite-dim weak=strong remark were needed).      *)
(*                                                                     *)
(* This file formalizes the concrete N=2 instance of that same bound  *)
(* -- same style as coq/theories/HopfieldResidualInstability.v (keys   *)
(* fixed at +1/-1, matching the paper's own worked diffusion-denoiser  *)
(* example, Apéndice C line 1484), but here with GENERAL values V+,V-  *)
(* (not fixed at +1/-1) so the Jacobian magnitude bound is visible in  *)
(* terms of the value spread |V+-V-|, the quantity the general bound   *)
(* calls M_V (up to the M_C, ||Wq|| factors that collapse to 1 in this *)
(* N=2, unit-key, unit-query normalization).                          *)
(*                                                                     *)
(* What is formalized: b(p) := (V++V-)/2 + (V+-V-)/2 * tanh(p/T), the  *)
(* N=2 attention output (standard reparametrization of the 2-region    *)
(* softmax average, same algebra as HopfieldResidualInstability.v's    *)
(* Fresidual). ITS DERIVATIVE, db/dp = (V+-V-)/(2T) * (1-tanh(p/T)^2), *)
(* is standard calculus (chain rule on tanh'(x)=1-tanh(x)^2) taken as  *)
(* GIVEN, not mechanized here -- consistent with how                  *)
(* SigmoidSaturationBound.v bounds a closed-form expression without    *)
(* re-deriving it via Coq's automatic-differentiation machinery. What  *)
(* IS proved from scratch: the resulting algebraic bound              *)
(* |db/dp| <= |V+-V-|/(2T) for ALL p, T -- i.e. non-expansiveness      *)
(* (Lipschitz-1) whenever |V+-V-| <= 2T, matching the general bound's  *)
(* "T large enough" sufficient condition, T >= |V+-V-|/2 here.         *)
(*                                                                     *)
(* Verification status: COMPILES CLEAN via jsCoq                       *)
(* (`check.sh theories/AttentionNonExpansive.v`), 0 Admitted, 2026-07-23. *)
(* The prior "hand-verified term by term" note was optimistic: two     *)
(* tactics did not survive an actual run and were corrected --          *)
(* (1) mytanh_bounded used `rewrite Ropp_mult_distr_l` where the goal   *)
(* has shape `- r1 * r2`, needing the reverse direction `<-`;           *)
(* (2) dbattn_bounded called `Rdiv_le_0_compat`, absent from this       *)
(* stdlib version, replaced by an nra proof from `0 < /(2*T)`.          *)
(* Both fixes are cosmetic (tactic-level), the stated results are       *)
(* unchanged and now machine-checked.                                  *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Open Scope R_scope.

Section NonExpansiveN2.

(* |tanh(x)| < 1 for all x -- reusing the exp-based mytanh already      *)
(* defined and proved sign-matching in HopfieldResidualInstability.v.   *)
Lemma mytanh_bounded (x : R) : -1 < mytanh x < 1.
Proof.
  unfold mytanh.
  pose proof (exp_pos x) as Hex.
  pose proof (exp_pos (-x)) as Hemx.
  assert (Hd : exp x + exp (-x) > 0) by lra.
  assert (Hinv : / (exp x + exp (-x)) > 0) by (apply Rinv_0_lt_compat; lra).
  assert (Hrr : (exp x + exp (-x)) * / (exp x + exp (-x)) = 1).
  { apply Rinv_r. intro Hz. lra. }
  unfold Rdiv.
  split.
  - assert (Hstep : (- (exp x + exp (-x))) * / (exp x + exp (-x))
                   < (exp x - exp (-x)) * / (exp x + exp (-x))).
    { apply Rmult_lt_compat_r; [exact Hinv | lra]. }
    assert (Hval : (- (exp x + exp (-x))) * / (exp x + exp (-x)) = -1).
    { rewrite <- Ropp_mult_distr_l. rewrite Hrr. reflexivity. }
    lra.
  - assert (Hstep : (exp x - exp (-x)) * / (exp x + exp (-x))
                   < (exp x + exp (-x)) * / (exp x + exp (-x))).
    { apply Rmult_lt_compat_r; [exact Hinv | lra]. }
    rewrite Hrr in Hstep.
    lra.
Qed.

Corollary mytanh_sq_lt_1 (x : R) : mytanh x * mytanh x < 1.
Proof.
  pose proof (mytanh_bounded x) as [Hlo Hhi].
  nra.
Qed.

Corollary mytanh_sq_nonneg (x : R) : mytanh x * mytanh x >= 0.
Proof. nra. Qed.

(* The N=2 attention output, general values V+, V- (not fixed at ±1),   *)
(* keys fixed at ±1 (same normalization as the paper's worked example). *)
Variable Vplus Vminus T : R.
Hypothesis HT : T > 0.

Definition battn (p : R) : R :=
  (Vplus + Vminus) / 2 + (Vplus - Vminus) / 2 * mytanh (p / T).

(* The Jacobian, as the standard-calculus closed form (chain rule on   *)
(* tanh'(x) = 1 - tanh(x)^2, taken as given -- see header comment).     *)
Definition dbattn (p : R) : R :=
  (Vplus - Vminus) / (2 * T) * (1 - mytanh (p / T) * mytanh (p / T)).

(* The headline bound: the Jacobian magnitude never exceeds the value  *)
(* at p=0 (where sensitivity is maximal, tanh(0)=0), for ANY p.         *)
Theorem dbattn_bounded (p : R) :
  Rabs (dbattn p) <= Rabs (Vplus - Vminus) / (2 * T).
Proof.
  unfold dbattn.
  assert (Hfactor : 0 <= 1 - mytanh (p / T) * mytanh (p / T) <= 1).
  { split.
    - pose proof (mytanh_sq_lt_1 (p / T)). lra.
    - pose proof (mytanh_sq_nonneg (p / T)). lra. }
  rewrite Rabs_mult.
  assert (Heq : Rabs (1 - mytanh (p / T) * mytanh (p / T))
              = 1 - mytanh (p / T) * mytanh (p / T)).
  { apply Rabs_right. lra. }
  rewrite Heq.
  assert (Hnn : Rabs ((Vplus - Vminus) / (2 * T)) = Rabs (Vplus - Vminus) / (2 * T)).
  { unfold Rdiv. rewrite Rabs_mult.
    assert (Hinvpos : 0 < / (2 * T)) by (apply Rinv_0_lt_compat; lra).
    assert (Habsinv : Rabs (/ (2 * T)) = / (2 * T)) by (apply Rabs_right; lra).
    rewrite Habsinv. reflexivity. }
  rewrite Hnn.
  assert (Habs_nn : 0 <= Rabs (Vplus - Vminus)) by (apply Rabs_pos).
  assert (Hpos : 0 <= Rabs (Vplus - Vminus) / (2 * T)).
  { assert (Hinvp : 0 < / (2 * T)) by (apply Rinv_0_lt_compat; lra).
    unfold Rdiv. nra. }
  nra.
Qed.

(* Corollary in the language of the source file: b is globally          *)
(* non-expansive (Lipschitz-1) whenever T >= |V+ - V-| / 2 -- the       *)
(* concrete N=2 instance of "T large enough" from the general bound.    *)
Corollary nonexpansive_when_T_large (HcondT : 2 * T >= Rabs (Vplus - Vminus)) :
  forall p, Rabs (dbattn p) <= 1.
Proof.
  intro p.
  pose proof (dbattn_bounded p) as Hb.
  assert (Hle : Rabs (Vplus - Vminus) <= 2 * T) by lra.
  assert (Hinvpos : 0 < / (2 * T)) by (apply Rinv_0_lt_compat; lra).
  assert (Hinvpos' : 0 <= / (2 * T)) by lra.
  assert (Hmul : Rabs (Vplus - Vminus) * / (2 * T) <= (2 * T) * / (2 * T)).
  { apply Rmult_le_compat_r; [exact Hinvpos' | exact Hle]. }
  assert (Hrr : (2 * T) * / (2 * T) = 1).
  { apply Rinv_r. intro Hz. lra. }
  unfold Rdiv in Hb.
  lra.
Qed.

End NonExpansiveN2.
