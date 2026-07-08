(*
 * Tests for Classification.v
 * The epistemic status marks and their meanings
 *)

Require Import Classification.
Require Import Reals.

Open Scope R_scope.

(* Test 1: Epistemic status marks are distinct *)
Lemma test_epistemic_distinct :
  Proven <> Conjecture /\ Conjecture <> Heuristic /\
  Heuristic <> Unexplored /\ Unexplored <> Impossible.
Proof.
  repeat (constructor; intro H; discriminate H).
Qed.

(* Test 2: Rule types are distinct *)
Lemma test_rule_types_distinct :
  Discrete <> Continuous /\ Static <> Adaptive /\ Homogeneous <> Heterogeneous.
Proof.
  repeat (constructor; intro H; discriminate H).
Qed.

(* Test 3: Destinies are distinct *)
Lemma test_destinies_distinct :
  Void <> FixedPoint /\ FixedPoint <> Cycle /\ Cycle <> MarginalComplexity /\
  MarginalComplexity <> BoundedChaos /\ BoundedChaos <> Escape.
Proof.
  repeat (constructor; intro H; discriminate H).
Qed.

(* Test 4: Row types are distinct *)
Lemma test_rows_distinct :
  F1 <> F2 /\ F2 <> F3 /\ F3 <> F4 /\ F4 <> F5 /\
  F5 <> F6 /\ F6 <> F7 /\ F7 <> F8.
Proof.
  repeat (constructor; intro H; discriminate H).
Qed.

ENDOFCLASSIFICATIONTESTS