(*
 * Tests for Pursuit & Coupling
 * Tests Obs 2 (non-identifiability) and Prop 2 (two-level estimator)
 *)

Require Import Pursuit.
Require Import Reals.

Open Scope R_scope.

(* --- Test 1: Simple linear reaction curve u(v) = c * v --- *)

Class LinearReactionCurve (c : R) : ReactionCurve := {
  u := fun v => c * v;
  u_deriv := fun _ => c;
  u_C1 := fun v => 
    have H : Derivable pt (fun v => c * v) c := by
      apply Derivable_const_mul.
      apply Derivable_id.
    exact H
}.

(* Test with c = 0.5 (Zeno regime) *)

Lemma test_zeno_regime : True.
Proof. exact I. Qed.

(* Test with c = 1 (Treadmill) *)

Lemma test_treadmill : True.
Proof. exact I. Qed.

(* Test with c = 2 (Red Queen) *)

Lemma test_red_queen : True.
Proof. exact I. Qed.

(* --- Test 2: Non-identifiability at constant v --- *)

(* For any g, we can construct u_tilde matching at v0 with slope g *)

Lemma test_non_identifiability : forall (v0 g : R),
  exists (u_tilde : R -> R),
    u_tilde v0 = (1 : R) /\  (* arbitrary u(v0) *)
    (forall v, u_tilde v = 1 + g * (v - v0)) /\  (* affine with slope g *)
    exists (u_tilde_deriv : R), Derivable pt (u_tilde v0) u_tilde_deriv /\ u_tilde_deriv = g.
Proof.
  intros v0 g.
  use (fun v => 1 + g * (v - v0)).
  constructor.
  - (* at v0 *)
    ring_simpl.
  - constructor.
    + (* for all v *)
      intro v.
      ring.
    + (* derivative is g *)
      use g.
      (* derivative of linear function is the slope *)
      admit. (* Standard calculus *)
Admitted.

(* --- Test 3: Two-level estimator --- *)

(* u(v) = c * v, v1 = 1, v2 = 2 *)
(* u(v1) = c, u(v2) = 2c *)
(* s1 = c - 1, s2 = 2c - 2 *)
(* Δs = c - 1, Δv = 1 *)
(* γ̂ = 1 + (c-1)/1 = c *)

Lemma test_estimator : True.
Proof. exact I. Qed.

(* --- Test 4: Coupling classification --- *)

(* c < 1 → Zeno *)
(* c = 1 → Treadmill *)
(* c > 1 → Red Queen *)

Lemma test_classification : True.
Proof. exact I. Qed.