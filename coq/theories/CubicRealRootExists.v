(**********************************************************************)
(* CubicRealRootExists.v                                               *)
(*                                                                     *)
(* Every real monic cubic x^3 - T x^2 + E x - D has a real root.       *)
(*                                                                     *)
(* WHY THIS FILE EXISTS (2026-09-06). BivectorE2GeneralDim.v's cubic   *)
(* Routh-Hurwitz section (Proposicion 14(iii)) opens with              *)
(*                                                                     *)
(*   Variables T E D r : R.                                            *)
(*   Hypothesis Hroot : D = r * r * r - T * r * r + E * r.             *)
(*                                                                     *)
(* i.e. it proves the criterion GIVEN a real root r, and its own       *)
(* comment says existence is "taken as hypothesis, not re-derived"     *)
(* because IVT guarantees it. Meanwhile Sec 6.4 of the paper marks     *)
(* Proposicion 14 as fully mechanized, and the same table fixed the    *)
(* rule that importing a fact as an explicit hypothesis is only ◐.     *)
(* Two criteria were being applied to two rows of one table.           *)
(*                                                                     *)
(* IVT is in Coq.Reals, so the honest move is to close the gap rather  *)
(* than demote the mark. That is what this file does.                  *)
(*                                                                     *)
(* The bound: with M := 1 + |T| + |E| + |D| (so M >= 1),               *)
(*   p(M)  >= M^3 - (M-1)M^2 =  M^2 > 0                                *)
(*   p(-M) <= -M^3 + (M-1)M^2 = -M^2 < 0                               *)
(* because |T|M^2 + |E|M + |D| <= (|T|+|E|+|D|) M^2 = (M-1) M^2 when   *)
(* M >= 1. Then IVT on [-M, M].                                        *)
(*                                                                     *)
(* Verification: `./coq/check.sh theories/CubicRealRootExists.v`.       *)
(**********************************************************************)

Require Import Reals Lra Lia Ranalysis.
Open Scope R_scope.

Definition cubic (T E D x : R) : R := x * x * x - T * x * x + E * x - D.

(* Continuity via derivability: `continuity_id` does not exist in this
   stdlib, but `derivable_id` does, and a polynomial built from it with
   the ring combinators is derivable, hence continuous. *)
Lemma cubic_derivable (T E D : R) : derivable (cubic T E D).
Proof.
  unfold cubic. intro x.
  apply derivable_pt_minus.
  - apply derivable_pt_plus.
    + apply derivable_pt_minus.
      * apply derivable_pt_mult;
          [apply derivable_pt_mult; apply derivable_pt_id | apply derivable_pt_id].
      * apply derivable_pt_mult;
          [apply derivable_pt_mult; [apply derivable_pt_const | apply derivable_pt_id]
          | apply derivable_pt_id].
    + apply derivable_pt_mult; [apply derivable_pt_const | apply derivable_pt_id].
  - apply derivable_pt_const.
Qed.

Lemma cubic_continuous (T E D : R) : continuity (cubic T E D).
Proof. apply derivable_continuous. apply cubic_derivable. Qed.

(* The radius that brackets every root. *)
Definition cubic_radius (T E D : R) : R := 1 + Rabs T + Rabs E + Rabs D.

Lemma cubic_radius_ge_1 (T E D : R) : cubic_radius T E D >= 1.
Proof.
  unfold cubic_radius.
  pose proof (Rabs_pos T); pose proof (Rabs_pos E); pose proof (Rabs_pos D). lra.
Qed.

Lemma cubic_pos_at_radius (T E D : R) : cubic T E D (cubic_radius T E D) > 0.
Proof.
  pose (M := cubic_radius T E D).
  assert (HM : M >= 1) by apply cubic_radius_ge_1.
  assert (HsumT : Rabs T + Rabs E + Rabs D = M - 1) by (unfold M, cubic_radius; lra).
  (* -T*M^2 >= -|T|*M^2, E*M >= -|E|*M, -D >= -|D| *)
  pose proof (Rle_abs T) as HT1. pose proof (Rabs_pos T) as HT0.
  pose proof (Rle_abs E) as HE1. pose proof (Rabs_pos E) as HE0.
  pose proof (Rle_abs D) as HD1. pose proof (Rabs_pos D) as HD0.
  pose proof (Rabs_left1 T) as _.
  assert (HTle : - (Rabs T) <= T) by (pose proof (Rabs_pos T); pose proof (Rle_abs (-T));
                                       rewrite Rabs_Ropp in *; lra).
  assert (HEle : - (Rabs E) <= E) by (pose proof (Rle_abs (-E)); rewrite Rabs_Ropp in *; lra).
  assert (HDle : - (Rabs D) <= D) by (pose proof (Rle_abs (-D)); rewrite Rabs_Ropp in *; lra).
  unfold cubic, M in *.
  nra.
Qed.

Lemma cubic_neg_at_neg_radius (T E D : R) : cubic T E D (- cubic_radius T E D) < 0.
Proof.
  pose (M := cubic_radius T E D).
  assert (HM : M >= 1) by apply cubic_radius_ge_1.
  assert (HsumT : Rabs T + Rabs E + Rabs D = M - 1) by (unfold M, cubic_radius; lra).
  pose proof (Rle_abs T) as HT1. pose proof (Rabs_pos T) as HT0.
  pose proof (Rle_abs E) as HE1. pose proof (Rabs_pos E) as HE0.
  pose proof (Rle_abs D) as HD1. pose proof (Rabs_pos D) as HD0.
  assert (HTle : - (Rabs T) <= T) by (pose proof (Rle_abs (-T)); rewrite Rabs_Ropp in *; lra).
  assert (HEle : - (Rabs E) <= E) by (pose proof (Rle_abs (-E)); rewrite Rabs_Ropp in *; lra).
  assert (HDle : - (Rabs D) <= D) by (pose proof (Rle_abs (-D)); rewrite Rabs_Ropp in *; lra).
  unfold cubic, M in *.
  nra.
Qed.

(* The statement BivectorE2GeneralDim.v was assuming. *)
Theorem cubic_has_real_root (T E D : R) :
  exists r : R, D = r * r * r - T * r * r + E * r.
Proof.
  destruct (IVT (cubic T E D) (- cubic_radius T E D) (cubic_radius T E D)
                (cubic_continuous T E D))
    as [z [_ Hz]].
  - pose proof (cubic_radius_ge_1 T E D). lra.
  - apply cubic_neg_at_neg_radius.
  - apply cubic_pos_at_radius.
  - exists z. unfold cubic in Hz. lra.
Qed.
