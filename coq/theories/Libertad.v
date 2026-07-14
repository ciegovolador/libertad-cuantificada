(*
 * Main module - "La libertad como acoplamiento"
 * Imports all formalized theories.
 *)

Require Import Libertad.FieldTheory.
Require Import Libertad.Pursuit.
Require Import Libertad.Continuation.
Require Import Libertad.Stage4.
Require Import Libertad.Classification.
Require Import Libertad.PeriodicTable.
Require Import Libertad.Bisimulation.
Require Import Libertad.SVDJacobianLyapunov.
Require Import Libertad.ThreeReadingTable.
Require Import Libertad.BivectorLagrange.
Require Import Libertad.RedQueenIndependence.

(* Sanity check that every theory above loads without error. *)
Lemma sanity_check : True.
Proof. exact I. Qed.
