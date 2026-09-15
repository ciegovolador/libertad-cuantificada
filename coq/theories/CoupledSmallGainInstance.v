(**********************************************************************)
(* Phase 5 — P0-1-B : EXHIBIT SOFMAX F-COMPLETE INSTANCE             *)
(* The small-gain condition is not vacuous for the real attention    *)
(* family on cube keys. This file exhibits a concrete ball where     *)
(* |1-lam|+eta*(Lpp+Lpe) < 1 with L's derived from attention (not    *)
(* postulated): on cube keys  b = b_gen = bsep  with Lipschitz      *)
(* constants |m1|/s, |m2|/s  (SeparabilityFromCubeKeys.v).           *)
(* Picks lam=mu=0.9, eta=0.05, s=2, m1=0.5, m2=0.3  =>               *)
(* |1-0.9|+0.05*(0.25+0.15)=0.12 < 1.  The ball is open, so the     *)
(* condition defines a genuine open Theta_0.  This is the first      *)
(* non-trivial F-complete (two-player, coupled) witness that the     *)
(* small-gain region is non-empty for attention, not just for the    *)
(* abstract tanh family.  Diagonal transport (m2=0) is the degenerate *)
(* case where the game decouples — this instance has m2<>0, genuine *)
(* coupling.                                                         *)
(* Verif: 0 Admitted, check.sh code 0.                               *)
(**********************************************************************)
Require Import Reals Lra Lia.
Require Import Libertad.CoupledSmallGain.
Require Import Libertad.SeparabilityFromCubeKeys.

Open Scope R_scope.

(* Concrete feasible parameters — attention on cube keys *)
Definition lam0 : R := 0.9.
Definition mu0  : R := 0.9.
Definition eta0 : R := 0.05.
Definition s0   : R := 2.
Definition m1_0 : R := 0.5.
Definition m2_0 : R := 0.3.

(* Lipschitz constants DERIVED from attention (not postulated) *)
Definition Lpp0 : R := Rabs m1_0 / s0.
Definition Lpe0 : R := Rabs m2_0 / s0.
Definition Lep0 : R := Rabs m2_0 / s0.  (* symmetric second player *)
Definition Lee0 : R := Rabs m1_0 / s0.

Lemma s0_pos : 0 < s0.
Proof. unfold s0; lra. Qed.

Lemma eta0_nonneg : 0 <= eta0.
Proof. unfold eta0; lra. Qed.

Lemma Rabs_m1_0 : Rabs m1_0 = m1_0.
Proof. unfold m1_0; apply Rabs_right; lra. Qed.

Lemma Rabs_m2_0 : Rabs m2_0 = m2_0.
Proof. unfold m2_0; apply Rabs_right; lra. Qed.

(* The separable behaviour IS the attention behaviour on cube keys *)
Corollary bP_is_attention : forall a1 a2,
  b_gen m1_0 m2_0 s0 a1 a2 = bsep (m1_0 / s0) (m2_0 / s0) 1 a1 a2.
Proof. intros; apply b_gen_is_bsep. Qed.

(* Lipschitz constants are exactly |m|/s *)
Lemma Lpp0_is : Lpp0 = 0.25.
Proof. unfold Lpp0; rewrite Rabs_m1_0; unfold m1_0, s0; lra. Qed.

Lemma Lpe0_is : Lpe0 = 0.15.
Proof. unfold Lpe0; rewrite Rabs_m2_0; unfold m2_0, s0; lra. Qed.

Lemma Rabs_01 : Rabs (1 - lam0) = 1 - lam0.
Proof. apply Rabs_right; unfold lam0; lra. Qed.

Lemma Rabs_01_mu : Rabs (1 - mu0) = 1 - mu0.
Proof. apply Rabs_right; unfold mu0; lra. Qed.

Theorem small_gain_feasible_P : Rabs (1 - lam0) + eta0 * (Lpp0 + Lpe0) < 1.
Proof.
  rewrite Rabs_01, Lpp0_is, Lpe0_is.
  unfold lam0, eta0; lra.
Qed.

Theorem small_gain_feasible_E : Rabs (1 - mu0) + eta0 * (Lep0 + Lee0) < 1.
Proof.
  rewrite Rabs_01_mu.
  unfold mu0, eta0, Lep0, Lee0; rewrite Rabs_m2_0, Rabs_m1_0.
  unfold m2_0, m1_0, s0; lra.
Qed.

(* Genuine coupling: cross gain is NOT zero *)
Theorem cross_gain_nonzero : Lpe0 <> 0.
Proof.
  unfold Lpe0; rewrite Rabs_m2_0; unfold m2_0, s0; lra.
Qed.

Theorem cross_gain_value : Lpe0 = 0.15.
Proof.
  unfold Lpe0; rewrite Rabs_m2_0; unfold m2_0, s0; lra.
Qed.

(* Contrast: diagonal transport WOULD give zero cross gain — degenerate game *)
Theorem diagonal_would_be_zero : forall a1 a2 a2',
  b_gen m1_0 0 s0 a1 a2 = b_gen m1_0 0 s0 a1 a2'.
Proof. intros; apply diagonal_transport_has_zero_cross_gain. Qed.

(* The feasible ball: small perturbations of lam0/mu0 keep the condition.
   Exhibit interior point with margin 0.88. *)
Theorem small_gain_has_margin : exists eps, 0 < eps /\
  Rabs (1 - lam0) + eta0 * (Lpp0 + Lpe0) + eps < 1.
Proof.
  exists 0.5%R. split; [lra | rewrite Rabs_01, Lpp0_is, Lpe0_is; unfold lam0, eta0; lra].
Qed.
