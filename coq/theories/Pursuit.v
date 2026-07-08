(*
 * Pursuit & Coupling
 * Corresponds to Section 3 of the paper
 *)

Require Import Reals.
Require Import Coq.Reals.Ranalysis.
Require Import Coq.Reals.Rfunctions.
Require Import Coq.Reals.Rtrigo.
Require Import Coq.Reals.Rpow_def.
Require Import Coq.Reals.Rlog.
Require Import Coq.Reals.R_sqrt.
Require Import Coq.Reals.Rabs.

Open Scope R_scope.

(* --- Pursuit State --- *)

Record PursuitState := {
  gap : R;           (* s(t): distance to target *)
  effort_self : R;   (* v: own effort *)
  effort_target : R  (* u: target's effort *)
}.

(* Gap dynamics: ṡ = u - v *)
Definition gap_dynamics (ps : PursuitState) : R :=
  ps.(effort_target) - ps.(effort_self).

(* --- Reaction Curve --- *)

Class ReactionCurve := {
  u : R -> R;
  u_deriv : R -> R;
  u_C1 : forall v, Derivable pt (u v) (u_deriv v)
}.

(* Closure rate: r(v) = v - u(v) *)
Definition closure_rate (rc : ReactionCurve) (v : R) : R :=
  v - u rc v.

(* Coupling: γ(v) = u'(v) *)
Definition coupling (rc : ReactionCurve) (v : R) : R :=
  u_deriv rc v.

(* Margin: 1 - γ(v) = r'(v) *)
Definition margin (rc : ReactionCurve) (v : R) : R :=
  1 - coupling rc v.

(* Freedom (Def 4): ℒ(v) = 1 - γ(v) *)
Definition freedom_goal (rc : ReactionCurve) (v : R) : R :=
  margin rc v.

(* --- Trichotomy (Def 3, 4) --- *)

Inductive Regime := Zeno | Treadmill | RedQueen.

Definition classify_regime (rc : ReactionCurve) (v : R) : Regime :=
  if Rlt_le_dec (coupling rc v) 1 then
    Zeno
  else if Rlt_le_dec 1 (coupling rc v) then
    RedQueen
  else
    Treadmill.

(* --- Observation 2: Non-identifiability at constant v --- *)

Lemma non_identifiability_const_v (rc : ReactionCurve) (v0 g : R) :
  exists (u_tilde : R -> R),
    u_tilde v0 = u rc v0 /\
    (forall v, u_tilde v = u rc v0 + g * (v - v0)) /\
    (exists u_tilde_deriv, Derivable pt (u_tilde v0) u_tilde_deriv /\ u_tilde_deriv = g).
Proof.
  use (fun v => u rc v0 + g * (v - v0)).
  constructor.
  - (* At v0 *)
    ring_simpl.
    <;> field_simpl.
  - constructor.
    + (* For all v *)
      intro v.
      ring.
    + (* Derivative at v0 is g *)
      use g.
      (* Derivative of linear function v ↦ u(v0) + g(v - v0) is g *)
      apply Derivable_const.
      <;> apply Derivable_id.
      <;> apply Derivable_mul; [apply Derivable_const | apply Derivable_id].
      <;> apply Derivable_const.
Qed.

(* --- Proposition 2: Two-level Estimator --- *)

Definition gamma_hat (s1 s2 v1 v2 : R) : R :=
  1 + (s2 - s1) / (v2 - v1).

(* Theorem: E[γ̂] = γ(ξ) for some ξ ∈ (v1, v2) by MVT *)
Lemma two_level_estimator (rc : ReactionCurve) (v1 v2 : R) (Hv : v1 < v2) :
  exists (xi : R), v1 < xi /\ xi < v2 /\
  (coupling rc xi = (u rc v2 - u rc v1) / (v2 - v1)).
Proof.
  (* Apply Mean Value Theorem to u on [v1, v2] *)
  have H : exists xi : R, v1 < xi /\ xi < v2 /\ derivable_pt (u rc) xi /\ deriv (u rc) xi = (u rc v2 - u rc v1) / (v2 - v1).
  proof.
    (* MVT requires continuity on [v1,v2] and differentiability on (v1,v2) *)
    have H1 : ContinuousOn (fun x : R => u rc x) (Set.Icc v1 v2).
      (* u is C¹, hence continuous *)
      have H2 : forall v, Derivable pt (u rc v) (u_deriv rc v) := rc.(u_C1).
      (* Derivable implies continuous *)
      have H3 : Continuous (fun x : R => u rc x).
        intro x.
        have H4 := H2 x.
        exact H4.1.
      exact ContinuousOn_of_continuous H3.
    have H2 : forall x : R, x \in Set.Ioo v1 v2 -> Derivable pt (u rc x) (u_deriv rc x).
      intro x Hx.
      exact (rc.(u_C1) x).
    (* Apply MVT from standard library *)
    have H3 : exists xi : R, xi \in Set.Ioo v1 v2 /\ derivable_pt (u rc) xi /\ deriv (u rc) xi = (u rc v2 - u rc v1) / (v2 - v1).
      apply MVT1; try assumption; try lra.
      (* Need to show u is continuous on [v1,v2] and differentiable on (v1,v2) *)
      exact H1.
      intro x Hx.
      have H4 := H2 x Hx.
      exact H4.
    obtain ⟨xi, Hxi, Hderiv, Hderiv_val⟩ := H3.
    refine ⟨xi, _, Hderiv, Hderiv_val⟩.
    (* xi ∈ (v1,v2) implies v1 < xi < v2 *)
    exact (Set.mem_Ioo _ _ Hxi).
  obtain ⟨xi, Hxi1, Hxi2, Hderiv, Hderiv_val⟩ := H.
  refine ⟨xi, Hxi1, Hxi2, _⟩.
  (* coupling rc xi = u_deriv rc xi = deriv (u rc) xi *)
  have H_coupling : coupling rc xi = u_deriv rc xi.
    Proof. reflexivity. Qed.
  rw [H_coupling].
  (* u_deriv rc xi = deriv (u rc) xi since u is C¹ *)
  have H_deriv : u_deriv rc xi = deriv (u rc) xi.
  proof.
    have H2 := rc.(u_C1) xi.
    (* Derivable pt gives us the derivative *)
    have H3 : derivable_pt (u rc) xi := H2.1.
    have H4 : deriv (u rc) xi = u_deriv rc xi := by
      rw [deriv_eq] in H2; exact H2.2.
    rw [H4].
  rw [H_deriv].
  exact Hderiv_val.
Qed.
