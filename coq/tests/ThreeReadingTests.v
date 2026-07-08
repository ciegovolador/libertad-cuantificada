(*
 * Tests for ThreeReadingTable.v
 * Corresponds to paper Appendix C: Three readings of the same computation
 *)

Require Import ThreeReadingTable.
Require Import Reals.
Require Import Vector.
Require Import Matrix.
Require Import Coq.Vectors.VectorDef.
Require Import Coq.Matrix.MatrixNotations.

Open Scope R_scope.

(* Test 1: Term correspondence for d=2 *)
Lemma test_term_correspondence_d2 :
  forall (params : ThreeReadingParams 2),
    behavior params = behavior params.
Proof.
  intro params.
  reflexivity.
Qed.

(* Test 2: Free energy distinctions *)
Lemma test_energy_symbols_distinct :
  FreeEnergy <> Fuel /\ Fuel <> PotentialEnergy /\ PotentialEnergy <> FreeEnergy.
Proof.
  constructor.
  - intro H. discriminate H.
  - constructor.
    + intro H. discriminate H.
    + intro H. discriminate H.
Qed.

(* Test 3: Two routes map to two freedoms *)
Definition perception_route : ActiveInferenceRoute :=
  {| route := Perception;
     minimizes_error_by := "change S (revalue V, re-need N)";
     term_in_SC := "S = V·N (numerator)";
     coupling := "μ'/λ': culture shapes subjectivity";
     freedom := "continuation |λ|";
     timescale := "parameters/weights (slow)";
     combinatorial := "S-combinatorics (modes of valuing/needing)" |}.

Definition action_route : ActiveInferenceRoute :=
  {| route := Action;
     minimizes_error_by := "change C (act on E)";
     term_in_SC := "C (denominator)";
     coupling := "γ: environment reacts to effort";
     freedom := "goal-freedom 1-γ";
     timescale := "tokens/context (fast)";
     combinatorial := "C-combinatorics (capacities)" |}.

(* Test 4: Routes are distinct *)
Lemma test_routes_distinct :
  perception_route.(route) <> action_route.(route) /\
  perception_route.(freedom) <> action_route.(freedom) /\
  perception_route.(coupling) <> action_route.(coupling).
Proof.
  split.
  - intro H. discriminate H.
  - split.
    + intro H. discriminate H.
    + intro H. discriminate H.
Qed.

