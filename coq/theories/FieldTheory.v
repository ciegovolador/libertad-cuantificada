(*
 * Field Theory (Lewin) & Attention Identity
 * Corresponds to Section 2 of the paper
 *)

Require Import Reals.
Require Import Vector.
Require Import Matrix.
Require Import Coq.Vectors.VectorDef.
Require Import Coq.Matrix.MatrixNotations.

Open Scope R_scope.
Open Scope Matrix_scope.

(* --- Field Definition --- *)

Record Field (d : nat) : Type := {
  person : R^d;
  environment : list (R^d);
  W_q : Matrix.t R d d;
  W_k : Matrix.t R d d;
  W_v : Matrix.t R d d;
  temperature : R
}.

(* --- Attention Computation --- *)

Definition need {d} (F : Field d) : R^d := F.(W_q) *m F.(person).

Definition conditions {d} (F : Field d) (i : nat) : R^d :=
  F.(W_k) *m (nth i F.(environment) 0).

Definition values {d} (F : Field d) (i : nat) : R^d :=
  F.(W_v) *m (nth i F.(environment) 0).

Definition valence {d} (F : Field d) (i : nat) : R :=
  (need F) ⬝ (conditions F i).

Definition weights {d} (F : Field d) (i : nat) : R :=
  let Z := \sum_(j, j < length F.(environment)) exp (valence F j / F.(temperature)) in
  exp (valence F i / F.(temperature)) / Z.

Definition behavior {d} (F : Field d) : R^d :=
  \sum_(i, i < length F.(environment)) (weights F i) • (values F i).

Definition locomotion {d} (F : Field d) (η : R) : R^d :=
  F.(person) + η • (behavior F).

(* --- Slogan Identity: (V·N)/C = S/Z = behavior --- *)

Definition subjectivity_unnorm {d} (F : Field d) : R^d :=
  \sum_(i, i < length F.(environment)) (exp (valence F i / F.(temperature))) • (values F i).

Definition partition {d} (F : Field d) : R :=
  \sum_(i, i < length F.(environment)) exp (valence F i / F.(temperature)).

(* Observation 1: The identity holds by definition *)
Lemma slogan_identity {d} (F : Field d) :
  behavior F = subjectivity_unnorm F / partition F.
Proof.
  unfold behavior, subjectivity_unnorm, partition, weights.
  apply Vector.ext_eq.
  intro k.
  field_simpl [Vector.plus, Vector.smult].
  <;> ring_nf.
  <;> simp_all [Vector.plus, Vector.smult].
  <;> field_simpl.
  <;> ring_nf.
Qed.
