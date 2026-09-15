(**********************************************************************)
(* CliffordModelCl20.v                                                *)
(*                                                                    *)
(* A MODEL for the axiomatized Clifford algebra of                    *)
(* CliffordActionGeneralM.v (2026-09-11, closing P0-2 of the           *)
(* publishability review).  That file reasons inside a Section that  *)
(* postulates a type Cl with addition, product, scalar action, a     *)
(* basis e : nat -> Cl and eighteen Hypotheses (ring axioms, e_i^2 =  *)
(* 1, e_i e_j = - e_j e_i).  Every result there is therefore          *)
(* conditional on such an algebra existing.  This file exhibits one:  *)
(* Cl(2,0), the four-dimensional algebra with basis 1, e1, e2, e12    *)
(* and multiplication table                                          *)
(*    e1^2 = e2^2 = 1,  e1 e2 = e12 = - e2 e1,  e12^2 = -1,            *)
(* represented as quadruples (a, b, c, d) = a + b e1 + c e2 + d e12   *)
(* with the product written out coordinatewise.  All eighteen         *)
(* hypotheses are discharged by case analysis and `ring`, and the     *)
(* main theorem lema3_action_general is instantiated at m = 1        *)
(* (indices 0, 1) as lema3_action_Cl20: the Clifford commutator of a  *)
(* bivector against a vector equals the matrix action of its lift --  *)
(* now an unconditional theorem for this algebra.                     *)
(*                                                                    *)
(* Scope: m = 1 (two generators).  The general-m file remains         *)
(* conditional on the existence of Cl(m,0); constructing Cl(m,0) for  *)
(* every m (2^(m+1)-dimensional, sign-indexed product) is not done    *)
(* here.  Coq.Reals + Lra/Lia only.                                   *)
(**********************************************************************)

Require Import Reals Lra Lia Arith.
Require Import Libertad.BivectorLagrange.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.CliffordActionGeneralM.

Open Scope R_scope.

Record Cl20 : Type := mkCl { c0 : R; c1 : R; c2 : R; c12 : R }.

Definition cl_add (x y : Cl20) : Cl20 :=
  mkCl (c0 x + c0 y) (c1 x + c1 y) (c2 x + c2 y) (c12 x + c12 y).

(* (a1 + b1 e1 + c1 e2 + d1 e12)(a2 + b2 e1 + c2 e2 + d2 e12) *)
Definition cl_mul (x y : Cl20) : Cl20 :=
  mkCl (c0 x * c0 y + c1 x * c1 y + c2 x * c2 y - c12 x * c12 y)
       (c0 x * c1 y + c1 x * c0 y - c2 x * c12 y + c12 x * c2 y)
       (c0 x * c2 y + c2 x * c0 y + c1 x * c12 y - c12 x * c1 y)
       (c0 x * c12 y + c12 x * c0 y + c1 x * c2 y - c2 x * c1 y).

Definition cl_scal (a : R) (x : Cl20) : Cl20 :=
  mkCl (a * c0 x) (a * c1 x) (a * c2 x) (a * c12 x).

Definition cl_zero : Cl20 := mkCl 0 0 0 0.
Definition cl_one : Cl20 := mkCl 1 0 0 0.

(* the generators: e 0 = e1, e 1 = e2, anything else is 0 (never used for m = 1) *)
Definition cl_e (i : nat) : Cl20 :=
  match i with
  | 0 => mkCl 0 1 0 0
  | 1 => mkCl 0 0 1 0
  | _ => cl_zero
  end.

(* the tactic that discharges every algebraic axiom *)
Ltac cl_ring :=
  intros; unfold cl_add, cl_mul, cl_scal, cl_zero, cl_one; simpl; f_equal; ring.

Lemma cl_add_assoc : forall x y z, cl_add x (cl_add y z) = cl_add (cl_add x y) z.
Proof. cl_ring. Qed.
Lemma cl_add_comm : forall x y, cl_add x y = cl_add y x.
Proof. cl_ring. Qed.
Lemma cl_add_0_l : forall x, cl_add cl_zero x = x.
Proof. intros [a b c d]; cl_ring. Qed.
Lemma cl_add_opp_r : forall x, cl_add x (cl_scal (-1) x) = cl_zero.
Proof. cl_ring. Qed.
Lemma cl_mul_assoc : forall x y z, cl_mul x (cl_mul y z) = cl_mul (cl_mul x y) z.
Proof. cl_ring. Qed.
Lemma cl_mul_distr_l : forall x y z, cl_mul x (cl_add y z) = cl_add (cl_mul x y) (cl_mul x z).
Proof. cl_ring. Qed.
Lemma cl_mul_distr_r : forall x y z, cl_mul (cl_add x y) z = cl_add (cl_mul x z) (cl_mul y z).
Proof. cl_ring. Qed.
Lemma cl_mul_one_l : forall x, cl_mul cl_one x = x.
Proof. intros [a b c d]; cl_ring. Qed.
Lemma cl_mul_one_r : forall x, cl_mul x cl_one = x.
Proof. intros [a b c d]; cl_ring. Qed.
Lemma cl_scal_distr_add : forall a x y, cl_scal a (cl_add x y) = cl_add (cl_scal a x) (cl_scal a y).
Proof. cl_ring. Qed.
Lemma cl_scal_distr_scal : forall a b x, cl_scal (a + b) x = cl_add (cl_scal a x) (cl_scal b x).
Proof. cl_ring. Qed.
Lemma cl_scal_assoc : forall a b x, cl_scal a (cl_scal b x) = cl_scal (a * b) x.
Proof. cl_ring. Qed.
Lemma cl_scal_1 : forall x, cl_scal 1 x = x.
Proof. intros [a b c d]; cl_ring. Qed.
Lemma cl_scal_mul_l : forall a x y, cl_scal a (cl_mul x y) = cl_mul (cl_scal a x) y.
Proof. cl_ring. Qed.
Lemma cl_scal_mul_r : forall a x y, cl_scal a (cl_mul x y) = cl_mul x (cl_scal a y).
Proof. cl_ring. Qed.
Lemma cl_scal_zero : forall x, cl_scal 0 x = cl_zero.
Proof. cl_ring. Qed.
Lemma cl_add_zero_r : forall x, cl_add x cl_zero = x.
Proof. intros [a b c d]; cl_ring. Qed.

(* the two generator axioms, for indices 0 and 1 *)
Lemma cl_e_sq : forall i, (i <= 1)%nat -> cl_mul (cl_e i) (cl_e i) = cl_one.
Proof.
  intros i Hi.
  destruct i as [| [| i']]; [| | lia]; unfold cl_e, cl_mul, cl_one; simpl; f_equal; ring.
Qed.

Lemma cl_e_anticomm : forall i j, (i <= 1)%nat -> (j <= 1)%nat -> i <> j ->
  cl_mul (cl_e i) (cl_e j) = cl_scal (-1) (cl_mul (cl_e j) (cl_e i)).
Proof.
  intros i j Hi Hj Hij.
  destruct i as [| [| i']]; [| | lia]; destruct j as [| [| j']]; try lia;
    unfold cl_e, cl_mul, cl_scal; simpl; f_equal; ring.
Qed.

(* the algebra's own sanity check: e12^2 = -1 *)
Lemma cl_e12_sq : cl_mul (mkCl 0 0 0 1) (mkCl 0 0 0 1) = mkCl (-1) 0 0 0.
Proof. unfold cl_mul; simpl; f_equal; ring. Qed.

(* THE INSTANTIATION: Lema 3's action identity, unconditional in Cl(2,0) *)
Theorem lema3_action_Cl20 (B : TriCoef) (v : nat -> R) :
  comm Cl20 cl_add cl_mul cl_scal
       (bivec_gen Cl20 cl_add cl_mul cl_scal cl_e B 1%nat)
       (vec 1%nat Cl20 cl_add cl_scal cl_e v)
  = vec 1%nat Cl20 cl_add cl_scal cl_e (mv 1%nat (lift B) v).
Proof.
  exact (lema3_action_general 1%nat Cl20 cl_add cl_mul cl_scal cl_zero cl_one cl_e
           cl_add_assoc cl_add_comm cl_add_0_l cl_add_opp_r cl_mul_assoc
           cl_mul_distr_l cl_mul_distr_r cl_mul_one_l cl_mul_one_r
           cl_scal_distr_add cl_scal_distr_scal cl_scal_assoc cl_scal_1
           cl_scal_mul_l cl_scal_mul_r cl_scal_zero cl_add_zero_r
           cl_e_sq cl_e_anticomm B v).
Qed.
