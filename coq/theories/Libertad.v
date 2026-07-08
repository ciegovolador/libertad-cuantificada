(*
 * Main module - "La libertad como acoplamiento"
 * Imports all formalized theories
 *)

Require Import FieldTheory.
Require Import Pursuit.
Require Import Continuation.
Require Import Stage4.
Require Import Classification.
Require Import PeriodicTable.
Require Import Bisimulation.
Require Import SVDJacobianLyapunov.
Require Import ThreeReadingTable.

(* Example: Quick sanity check that everything compiles *)
Lemma sanity_check : True := I.
Proof. exact I. Qed.