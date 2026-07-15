(*
 * LinearAttentionTest - no sections
 *)

Require Import Reals Lra.
Open Scope R_scope.

Variable sqrt_d : R.
Hypothesis sqrt_d_pos : sqrt_d > 0.

Definition phi (x : R) : R := exp (x / sqrt_d).

Axiom phi_deriv : True.

Variable target : R.
Variable theta : R.

Definition free_energy (theta target : R) : R :=
  1 / 2 * (phi theta - target) ^ 2.

Definition grad_free_energy (theta target : R) : R :=
  (phi theta - target) * (1 / sqrt_d) * phi theta.

(* Two-Player LQ Game (Matches Prop 8 exactly) *)

Variables a0 c0 : R.
Hypothesis Hac : Rabs (a0 * c0) < 1.

Definition D : R := 1 - a0 * c0.

Lemma D_pos : D > 0.
Proof.
  unfold D.
  destruct (Rabs_def2 (a0 * c0) 1 Hac) as [Hup Hlow].
  lra.
Qed.

Lemma D_neq0 : D <> 0.
Proof. intro H. have H2 := D_pos. lra. Qed.

Definition J11 : R := (1 - c0) / D.
Definition J12 : R := (a0 - 1) / D.
Definition J21 : R := (1 + c0) / D.
Definition J22 : R := (1 + a0) / D.

Definition trJ : R := J11 + J22.

Theorem trJ_eq : trJ = (2 + a0 - c0) / D.
Proof.
  unfold trJ, J11, J22.
  assert (H : D <> 0) by (apply D_neq0).
  assert (Hval : D = 1 - a0 * c0) by (unfold D; reflexivity).
  rewrite Hval in H |- *.
  field. exact H.
Qed.