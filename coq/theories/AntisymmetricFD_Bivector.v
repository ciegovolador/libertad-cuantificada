(*
 * Antisymmetric part of the fluctuation-dissipation Jacobian -> bivector
 *
 * Corresponds to sources/fluctuation-dissipation-linear-response.md and
 * Apéndice L (Lema 3 / Corolario 3). Checks the concrete claim from the
 * session handoff: in the free field (V unrelated to C), the antisymmetric
 * part of the FD Jacobian is nonzero, and its bivector reading (via Lema 3)
 * is nontrivial.
 *
 * Scope: d=2 (embedding dimension) only -- Lema 3 isomorphism only formalized
 * for m=2 in BivectorLagrange.v. Regions n general.
 *
 * What this file does:
 * 1. Extends FluctuationDissipation.v to vector case d=2
 * 2. Computes Cov_w(V,C) as a 2x2 matrix
 * 3. Extracts antisymmetric part A = 1/2 (Cov - Cov^T)
 * 4. Maps A to bivector coefficient beta = A_12 via iota^{-1}
 * 5. Proves the general-n structural identity: beta is one quarter of the
 *    wedge-weighted pairwise sum Sum_{i,j} w_i w_j wedge(V_i-V_j, C_i-C_j)
 *    (Part 1.5). This closes the free-field question at the structural
 *    level: the rotation is exactly the cross-term content of the model.
 *    Also proves the sufficiency half of genericity (beta_pos_if_wedges_pos):
 *    if every wedge is >= 0 and the (0,1) pair is positive, beta > 0.
 * 6. Shows a concrete free-field example (two regions) where beta = 1/4 != 0
 *    as the n=1 instance of that identity, so the antisymmetric FD part is
 *    nontrivial in the free field.
 * 7. Part 2b: promotes the n=2 NON-collapsed numeric regime (previously a
 *    comment) to a mechanized check -- the logits, the pairwise-distinct
 *    weights, and the identity beta = W/4 for that concrete field are
 *    proved (nc_alpha_calc_*, nc_weight_distinct_*, nc_concrete_field_pair_sum).
 *
 * Verification: ./coq/check.sh theories/AntisymmetricFD_Bivector.v
 *)

Require Import Reals Lra Lia Arith.
Require Import Libertad.BivectorLagrange.
Open Scope R_scope.

(* --- sum_f_R0_pos: if all terms > 0, sum > 0 --- *)
Lemma sum_f_R0_pos (f : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> f i > 0) -> sum_f_R0 f m > 0.
Proof.
  induction m as [| m IH]; intro Hf.
  - simpl. apply Hf. apply le_n.
  - simpl. assert (Hlast : f (S m) > 0) by (apply Hf; apply le_n).
    assert (Hrest : sum_f_R0 f m > 0)
      by (apply IH; intros i Hi; apply Hf; apply le_S; exact Hi).
    lra.
Qed.

(* --- generic finite-sum lemmas (used by Part 1.5; no ssreflect needed) --- *)
Lemma sum_f_R0_scal (f : nat -> R) (c : R) (m : nat) :
  sum_f_R0 (fun i => c * f i) m = c * sum_f_R0 f m.
Proof. induction m as [| m IH]; simpl; [reflexivity | rewrite IH; ring]. Qed.

Lemma sum_f_R0_plus (f g : nat -> R) (m : nat) :
  sum_f_R0 (fun i => f i + g i) m = sum_f_R0 f m + sum_f_R0 g m.
Proof. induction m as [| m IH]; simpl; [reflexivity | rewrite IH; ring]. Qed.

Lemma sum_f_R0_scal_r (f : nat -> R) (c : R) (m : nat) :
  sum_f_R0 (fun i => f i * c) m = sum_f_R0 f m * c.
Proof.
  induction m as [| m IH]; simpl; [reflexivity | rewrite IH; ring].
Qed.

Lemma sum_f_R0_minus (f g : nat -> R) (m : nat) :
  sum_f_R0 (fun i => f i - g i) m = sum_f_R0 f m - sum_f_R0 g m.
Proof.
  induction m as [| m IH]; simpl; [reflexivity | rewrite IH; ring].
Qed.

(* finitely-extensional sums: pointwise equality on 0..m suffices *)
Lemma sum_f_R0_ext (f g : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> f i = g i) -> sum_f_R0 f m = sum_f_R0 g m.
Proof.
  induction m as [| m IH]; intro H.
  - simpl. apply H. apply le_n.
  - simpl.
    assert (Hlast : f (S m) = g (S m)) by (apply H; apply le_n).
    rewrite Hlast.
    rewrite (IH (fun i Hi => H i (le_S _ _ Hi))).
    reflexivity.
Qed.

Lemma sum_f_R0_div (f : nat -> R) (c : R) (m : nat) :
  c <> 0 -> sum_f_R0 (fun i => f i / c) m = sum_f_R0 f m / c.
Proof.
  intros Hc.
  rewrite sum_f_R0_ext with (g := fun i => f i * / c).
  2: { intros i Hi. unfold Rdiv. reflexivity. }
  rewrite (sum_f_R0_scal_r f (/ c) m).
  unfold Rdiv. reflexivity.
Qed.

(* a double sum of a product of independent factors factors into a product *)
Lemma sum_f_R0_double_product (f g : nat -> R) (m : nat) :
  sum_f_R0 (fun i => sum_f_R0 (fun j => f i * g j) m) m
  = sum_f_R0 f m * sum_f_R0 g m.
Proof.
  set (Sg := sum_f_R0 g m).
  assert (Hinner : forall i, sum_f_R0 (fun j => f i * g j) m = f i * Sg).
  { intros i. unfold Sg.
    rewrite (sum_f_R0_scal g (f i) m). reflexivity. }
  assert (Htot : sum_f_R0 (fun i => sum_f_R0 (fun j => f i * g j) m) m
                 = sum_f_R0 (fun i => f i * Sg) m).
  { apply sum_f_R0_ext. intros i Hi. apply Hinner. }
  rewrite Htot.
  rewrite (sum_f_R0_scal_r f Sg m).
  unfold Sg. reflexivity.
Qed.

(* --- lower-bound lemmas for the positivity corollary --- *)
Lemma sum_f_R0_nonneg (f : nat -> R) (m : nat) :
  (forall i, f i >= 0) -> sum_f_R0 f m >= 0.
Proof.
  intro Hf.
  induction m as [| m IH].
  - simpl. apply Hf.
  - simpl.
    assert (Hlast : f (S m) >= 0) by exact (Hf (S m)).
    lra.
Qed.

Lemma sum_f_R0_ge_first_any (f : nat -> R) (m : nat) :
  f 0%nat >= 0 -> (forall i, f (S i) >= 0) -> sum_f_R0 f m >= f 0%nat.
Proof.
  intros Hf0 Hf.
  induction m as [| m IH].
  - simpl. lra.
  - simpl. assert (Hterm : f (S m) >= 0) by (exact (Hf m)).
    lra.
Qed.

Lemma sum_f_R0_two_first_le (f : nat -> R) (m : nat) :
  f 0%nat >= 0 -> f 1%nat >= 0 -> (forall i, f (S (S i)) >= 0)
  -> sum_f_R0 f (S m) >= f 0%nat + f 1%nat.
Proof.
  intros Hf0 Hf1 Hf.
  induction m as [| m IH]; simpl.
  - lra.
  - simpl in IH. assert (Ht : f (S (S m)) >= 0) by exact (Hf m).
    lra.
Qed.

Lemma sum_f_R0_const0 (m : nat) : sum_f_R0 (fun _ : nat => 0) m = 0.
Proof.
  induction m as [| m IH]; simpl; [reflexivity | rewrite IH; ring].
Qed.

(* Strictly positive sum with a single positive term: if all terms are
   nonneg and the k-th term (within range) is strictly positive, the
   whole sum up to m is strictly positive. *)
Lemma sum_f_R0_with_pos (f : nat -> R) (k m : nat) :
  (k <= m)%nat -> f k > 0 -> (forall i, f i >= 0) -> sum_f_R0 f m > 0.
Proof.
  intros Hk Hkpos Hnonneg.
  induction m as [| m IH].
  - simpl. assert (Hk0 : k = 0%nat) by lia. subst k. exact Hkpos.
  - simpl.
    destruct (Nat.eq_dec (S m) k) as [E | NE].
    + subst k.
      assert (Hrest : sum_f_R0 f m >= 0)
        by (apply sum_f_R0_nonneg; intros i; exact (Hnonneg i)).
      lra.
    + assert (Hk' : (k <= m)%nat) by lia.
      assert (Hfirst : sum_f_R0 f m > 0)
        by (apply IH; exact Hk').
      assert (Hlast : f (S m) >= 0) by (exact (Hnonneg (S m))).
      lra.
Qed.

(* Square nonneg/pos facts (Reals hides Rabs; these avoid it). *)
Lemma sqr_ge0 (x : R) : 0 <= x * x.
Proof.
  destruct (Rle_lt_dec 0 x) as [H | H].
  - apply Rmult_le_pos; lra.
  - replace (x * x) with ((- x) * (- x)) by ring.
    apply Rmult_le_pos; lra.
Qed.

Lemma sqr_pos (x : R) : x <> 0 -> 0 < x * x.
Proof.
  intro Hx.
  destruct (Rle_lt_dec 0 x) as [H | H].
  - assert (Hgt : 0 < x) by lra.
    apply Rmult_lt_0_compat; exact Hgt.
  - replace (x * x) with ((- x) * (- x)) by ring.
    apply Rmult_lt_0_compat; lra.
Qed.

(* ===================================================================== *)
(* Part 1. Vector case d=2: definitions mirroring FluctuationDissipation.v *)
(* ===================================================================== *)

Section VectorFluctuationDissipation.

(* Dimension d = 2 *)
Let d : nat := 1%nat.  (* indices 0..1 for d=2 *)

Variable n : nat.  (* number of regions *)

(* V_i, C_i : vectors in R^2, represented as functions nat -> R for i=0,1 *)
Variable V0 : nat -> R.
Variable V1 : nat -> R.
Variable C0 : nat -> R.
Variable C1 : nat -> R.

Variable T : R.
Hypothesis HT : T > 0.
Lemma Tne : T <> 0. Proof. apply Rgt_not_eq. exact HT. Qed.

(* Need vector N = (N0, N1) *)
Variable N0 : R.
Variable N1 : R.

(* --- alpha_i = <N, C_i> = N0*C0_i + N1*C1_i --- *)
Definition alpha (i : nat) : R := N0 * C0 i + N1 * C1 i.

Definition expw (i : nat) : R := exp (alpha i / T).
Lemma expw_pos : forall i, expw i > 0.
Proof. intros i. unfold expw. apply exp_pos. Qed.

Definition Zpart : R := sum_f_R0 expw n.
Lemma Zpart_pos : Zpart > 0.
Proof. apply sum_f_R0_pos. intros i _. apply expw_pos. Qed.

Definition weight (i : nat) : R := expw i / Zpart.
Lemma weight_pos : forall i, weight i > 0.
Proof. intros i. unfold weight, Rdiv. apply Rmult_lt_0_compat.
  - apply expw_pos.
  - apply Rinv_0_lt_compat. exact Zpart_pos.
Qed.

(* --- behavior vector b = sum_i w_i V_i --- *)
Definition behavior0 : R := sum_f_R0 (fun i => weight i * V0 i) n.
Definition behavior1 : R := sum_f_R0 (fun i => weight i * V1 i) n.

(* --- Cov_w(V,C) as a 2x2 matrix --- *)
(* Cov = sum_i w_i V_i C_i^T - b <C>^T *)
(* Component (0,0): sum_i w_i V0_i C0_i - b0 * sum_i w_i C0_i *)
(* Component (0,1): sum_i w_i V0_i C1_i - b0 * sum_i w_i C1_i *)
(* Component (1,0): sum_i w_i V1_i C0_i - b1 * sum_i w_i C0_i *)
(* Component (1,1): sum_i w_i V1_i C1_i - b1 * sum_i w_i C1_i *)

Definition Cov00 : R :=
  sum_f_R0 (fun i => weight i * V0 i * C0 i) n
  - behavior0 * sum_f_R0 (fun j => weight j * C0 j) n.

Definition Cov01 : R :=
  sum_f_R0 (fun i => weight i * V0 i * C1 i) n
  - behavior0 * sum_f_R0 (fun j => weight j * C1 j) n.

Definition Cov10 : R :=
  sum_f_R0 (fun i => weight i * V1 i * C0 i) n
  - behavior1 * sum_f_R0 (fun j => weight j * C0 j) n.

Definition Cov11 : R :=
  sum_f_R0 (fun i => weight i * V1 i * C1 i) n
  - behavior1 * sum_f_R0 (fun j => weight j * C1 j) n.

(* --- Antisymmetric part A = 1/2 (Cov - Cov^T) --- *)
(* A_12 = 1/2 (Cov01 - Cov10) *)
Definition A12 : R := (Cov01 - Cov10) / 2.

(* --- Map to bivector via iota^{-1} --- *)
(* For m=2, iota(beta) = [[0, beta], [-beta, 0]] *)
(* So beta = A_12 = -A_21 *)
Definition beta : R := A12.

(* The bivector is beta * e1e2. Nonzero iff beta != 0. *)

(* ===================================================================== *)
(* Part 1.5. The pairwise (i,j) decomposition, general n                  *)
(*                                                                       *)
(* 2D cross product of difference vectors:                               *)
(*   wedge (V_i - V_j, C_i - C_j) = (V0_i-V0_j)(C1_i-C1_j)               *)
(*                                 - (V1_i-V1_j)(C0_i-C0_j)              *)
(* Classical identity being mechanized: the antisymmetric part of the    *)
(* FD covariance is the wedge-weighted pairwise sum                        *)
(*   A_12 = (1/4) Sum_{i,j} w_i w_j  wedge(V_i-V_j, C_i-C_j).            *)
(* By symmetry of the pair kernel (wedge(i,j) = wedge(j,i), zero on the  *)
(* diagonal) this is the same as (1/2) Sum_{i<j} ...; the double-sum     *)
(* form is what is proved here.                                          *)
(* ===================================================================== *)

Definition wedge (a0 a1 b0 b1 : R) : R := a0 * b1 - a1 * b0.

(* Weights are normalized: Sum_i w_i = 1. *)
Lemma weight_sum_one : sum_f_R0 weight n = 1.
Proof.
  unfold weight.
  assert (Hext : sum_f_R0 (fun i => expw i / Zpart) n
                 = sum_f_R0 (fun i => / Zpart * expw i) n).
  { apply sum_f_R0_ext. intros i Hi. unfold Rdiv. ring. }
  rewrite Hext.
  rewrite sum_f_R0_scal.
  unfold Zpart.
  apply Rinv_l.
  apply Rgt_not_eq.
  exact Zpart_pos.
Qed.

(* Pairwise covariance identity, general n:                              *)
(*   Sum_{i,j} w_i w_j (X_i-X_j)(Y_i-Y_j)                                *)
(*     = 2 (Sum_i w_i X_i Y_i  -  (Sum_i w_i X_i)(Sum_i w_i Y_i)).      *)
Lemma cov_pair_ident (X Y : nat -> R) :
  sum_f_R0 (fun i => sum_f_R0
    (fun j => weight i * weight j * (X i - X j) * (Y i - Y j)) n) n
  = 2 * (sum_f_R0 (fun i => weight i * X i * Y i) n
         - sum_f_R0 (fun i => weight i * X i) n
           * sum_f_R0 (fun i => weight i * Y i) n).
Proof.
  (* expand (X_i-X_j)(Y_i-Y_j) into four algebraically separated pieces *)
  assert (Hexps :
    sum_f_R0 (fun i => sum_f_R0
      (fun j => weight i * weight j * (X i - X j) * (Y i - Y j)) n) n
    = sum_f_R0 (fun i => sum_f_R0 (fun j =>
          (weight i * X i * Y i) * weight j
        - (weight i * X i) * (weight j * Y j)
        - (weight i * Y i) * (weight j * X j)
        + weight i * (weight j * X j * Y j)) n) n).
  { apply sum_f_R0_ext. intros i Hi.
    apply sum_f_R0_ext. intros j Hj.
    ring. }
  (* split each inner sum into the four pieces *)
  assert (Hsplit : forall i,
    sum_f_R0 (fun j =>
        (weight i * X i * Y i) * weight j
      - (weight i * X i) * (weight j * Y j)
      - (weight i * Y i) * (weight j * X j)
      + weight i * (weight j * X j * Y j)) n
    = sum_f_R0 (fun j => (weight i * X i * Y i) * weight j) n
      - sum_f_R0 (fun j => (weight i * X i) * (weight j * Y j)) n
      - sum_f_R0 (fun j => (weight i * Y i) * (weight j * X j)) n
      + sum_f_R0 (fun j => weight i * (weight j * X j * Y j)) n).
  { intros i.
    rewrite (sum_f_R0_plus
      (fun j => (weight i * X i * Y i) * weight j
              - (weight i * X i) * (weight j * Y j)
              - (weight i * Y i) * (weight j * X j))
      (fun j => weight i * (weight j * X j * Y j)) n).
    rewrite (sum_f_R0_minus
      (fun j => (weight i * X i * Y i) * weight j
              - (weight i * X i) * (weight j * Y j))
      (fun j => (weight i * Y i) * (weight j * X j)) n).
    rewrite (sum_f_R0_minus
      (fun j => (weight i * X i * Y i) * weight j)
      (fun j => (weight i * X i) * (weight j * Y j)) n).
    reflexivity. }
  (* ... and the outer sum over i the same way *)
  assert (Hout :
    sum_f_R0 (fun i => sum_f_R0 (fun j =>
        (weight i * X i * Y i) * weight j
      - (weight i * X i) * (weight j * Y j)
      - (weight i * Y i) * (weight j * X j)
      + weight i * (weight j * X j * Y j)) n) n
    = sum_f_R0 (fun i => sum_f_R0 (fun j => (weight i * X i * Y i) * weight j) n) n
      - sum_f_R0 (fun i => sum_f_R0 (fun j => (weight i * X i) * (weight j * Y j)) n) n
      - sum_f_R0 (fun i => sum_f_R0 (fun j => (weight i * Y i) * (weight j * X j)) n) n
      + sum_f_R0 (fun i => sum_f_R0 (fun j => weight i * (weight j * X j * Y j)) n) n).
  { rewrite sum_f_R0_ext with (g := fun i =>
        sum_f_R0 (fun j => (weight i * X i * Y i) * weight j) n
      - sum_f_R0 (fun j => (weight i * X i) * (weight j * Y j)) n
      - sum_f_R0 (fun j => (weight i * Y i) * (weight j * X j)) n
      + sum_f_R0 (fun j => weight i * (weight j * X j * Y j)) n).
    2: { intros i Hi. apply Hsplit. }
    rewrite (sum_f_R0_plus
      (fun i => sum_f_R0 (fun j => (weight i * X i * Y i) * weight j) n
              - sum_f_R0 (fun j => (weight i * X i) * (weight j * Y j)) n
              - sum_f_R0 (fun j => (weight i * Y i) * (weight j * X j)) n)
      (fun i => sum_f_R0 (fun j => weight i * (weight j * X j * Y j)) n) n).
    rewrite (sum_f_R0_minus
      (fun i => sum_f_R0 (fun j => (weight i * X i * Y i) * weight j) n
              - sum_f_R0 (fun j => (weight i * X i) * (weight j * Y j)) n)
      (fun i => sum_f_R0 (fun j => (weight i * Y i) * (weight j * X j)) n) n).
    rewrite (sum_f_R0_minus
      (fun i => sum_f_R0 (fun j => (weight i * X i * Y i) * weight j) n)
      (fun i => sum_f_R0 (fun j => (weight i * X i) * (weight j * Y j)) n) n).
    reflexivity. }
  (* each of the four double sums factors into a product of one-index sums *)
  assert (HF1 : sum_f_R0 (fun i => sum_f_R0
                    (fun j => (weight i * X i * Y i) * weight j) n) n
                = sum_f_R0 (fun i => weight i * X i * Y i) n).
  { rewrite sum_f_R0_double_product. rewrite weight_sum_one. ring. }
  assert (HF2 : sum_f_R0 (fun i => sum_f_R0
                    (fun j => (weight i * X i) * (weight j * Y j)) n) n
                = sum_f_R0 (fun i => weight i * X i) n
                  * sum_f_R0 (fun i => weight i * Y i) n).
  { rewrite sum_f_R0_double_product. reflexivity. }
  assert (HF3 : sum_f_R0 (fun i => sum_f_R0
                    (fun j => (weight i * Y i) * (weight j * X j)) n) n
                = sum_f_R0 (fun i => weight i * Y i) n
                  * sum_f_R0 (fun i => weight i * X i) n).
  { rewrite sum_f_R0_double_product. reflexivity. }
  assert (HF4 : sum_f_R0 (fun i => sum_f_R0
                    (fun j => weight i * (weight j * X j * Y j)) n) n
                = sum_f_R0 (fun i => weight i * X i * Y i) n).
  { rewrite sum_f_R0_double_product. rewrite weight_sum_one. ring. }
  rewrite Hexps. rewrite Hout.
  rewrite HF1. rewrite HF2. rewrite HF3. rewrite HF4.
  ring.
Qed.

(* Wedge-weighted pairwise sum equals 2*(Cov01 - Cov10): the antisymmetric
   part survives only through cross terms between V and C differences. *)
Lemma cov_cross_ident :
  sum_f_R0 (fun i => sum_f_R0 (fun j =>
    weight i * weight j *
      wedge (V0 i - V0 j) (V1 i - V1 j) (C0 i - C0 j) (C1 i - C1 j)) n) n
  = 2 * (Cov01 - Cov10).
Proof.
  assert (Hinner : forall i,
    sum_f_R0 (fun j =>
        weight i * weight j *
          wedge (V0 i - V0 j) (V1 i - V1 j) (C0 i - C0 j) (C1 i - C1 j)) n
    = sum_f_R0 (fun j => weight i * weight j * (V0 i - V0 j) * (C1 i - C1 j)) n
      - sum_f_R0 (fun j => weight i * weight j * (V1 i - V1 j) * (C0 i - C0 j)) n).
  { intros i.
    rewrite sum_f_R0_ext with (g := fun j =>
        weight i * weight j * (V0 i - V0 j) * (C1 i - C1 j)
      - weight i * weight j * (V1 i - V1 j) * (C0 i - C0 j)).
    2: { intros j Hj. unfold wedge. ring. }
    rewrite (sum_f_R0_minus
      (fun j => weight i * weight j * (V0 i - V0 j) * (C1 i - C1 j))
      (fun j => weight i * weight j * (V1 i - V1 j) * (C0 i - C0 j)) n).
    reflexivity. }
  rewrite sum_f_R0_ext with (g := fun i =>
      sum_f_R0 (fun j => weight i * weight j * (V0 i - V0 j) * (C1 i - C1 j)) n
    - sum_f_R0 (fun j => weight i * weight j * (V1 i - V1 j) * (C0 i - C0 j)) n).
  2: { intros i Hi. apply Hinner. }
  rewrite (sum_f_R0_minus
    (fun i => sum_f_R0 (fun j => weight i * weight j * (V0 i - V0 j) * (C1 i - C1 j)) n)
    (fun i => sum_f_R0 (fun j => weight i * weight j * (V1 i - V1 j) * (C0 i - C0 j)) n) n).
  rewrite (cov_pair_ident V0 C1).
  rewrite (cov_pair_ident V1 C0).
  unfold Cov01, Cov10, behavior0, behavior1.
  ring.
Qed.

(* General-n structural theorem: the rotation beta is exactly one quarter
   of the wedge-weighted double sum. Part 2's n=1 example (beta = 1/4) is
   the single-pair instance of this identity.                              *)
Theorem beta_pair_sum :
  beta = / 4 * sum_f_R0 (fun i => sum_f_R0 (fun j =>
    weight i * weight j *
      wedge (V0 i - V0 j) (V1 i - V1 j) (C0 i - C0 j) (C1 i - C1 j)) n) n.
Proof.
  unfold beta, A12.
  rewrite cov_cross_ident.
  field.
Qed.

(* Bivector reading: the FD rotation is a nontrivial bivector iff the
   wedge-weighted pairwise sum is nonzero. *)
Theorem beta_bivector_pair_sum :
  iota beta <> mzero
  <-> sum_f_R0 (fun i => sum_f_R0 (fun j =>
         weight i * weight j *
           wedge (V0 i - V0 j) (V1 i - V1 j) (C0 i - C0 j) (C1 i - C1 j)) n) n
       <> 0.
Proof.
  rewrite (iota_zero_iff beta).
  rewrite beta_pair_sum.
  assert (H4 : / 4 <> 0) by (apply Rgt_not_eq; lra).
  split; intro H.
  - intro Hz. apply H. rewrite Hz. ring.
  - intro Hmw. apply H.
    destruct (Rmult_integral _ _ Hmw) as [H4' | Hw].
    + exfalso. exact (H4 H4').
    + exact Hw.
Qed.

(* Rotation exists iff pairwise sum does: A12 = 0 exactly when the
   wedge-weighted double sum vanishes (A12 = (1/4) W and 1/4 != 0). *)
Theorem A12_zero_iff_wedge_sum_zero :
  A12 = 0
  <-> sum_f_R0 (fun i => sum_f_R0 (fun j =>
         weight i * weight j *
           wedge (V0 i - V0 j) (V1 i - V1 j) (C0 i - C0 j) (C1 i - C1 j)) n) n = 0.
Proof.
  assert (Hbw : A12 = / 4 * sum_f_R0 (fun i => sum_f_R0 (fun j =>
                  weight i * weight j *
                    wedge (V0 i - V0 j) (V1 i - V1 j) (C0 i - C0 j) (C1 i - C1 j)) n) n).
  { exact beta_pair_sum. }
  assert (H4 : / 4 <> 0) by (apply Rgt_not_eq; lra).
  rewrite Hbw.
  split; intro H.
  - destruct (Rmult_integral _ _ H) as [H4' | Hw].
    + exfalso. exact (H4 H4').
    + exact Hw.
  - rewrite H. ring.
Qed.

(* Sufficiency half of the genericity claim: if EVERY pairwise wedge is
   nonnegative and the (0,1) pair is strictly positive, then the rotation
   is strictly positive -- an open, full-dimension (Zariski-open) region
   of field data where beta > 0 is guaranteed. This is the constructive
   half; the measure-zero side (the codimension >= 1 set where the
   wedge-weighted sum vanishes) is not mechanized here. The hypothesis
   ranges over all pairs (the wedges of out-of-range indices are
   irrelevant to the sum; the condition is stated unconditionally for
   simplicity, which is a strengthening, not a weakening). *)
Theorem beta_pos_if_wedges_pos (Hn1 : (1 <= n)%nat) :
  (forall i j, 0 <= wedge (V0 i - V0 j) (V1 i - V1 j) (C0 i - C0 j) (C1 i - C1 j)) ->
  0 < wedge (V0 0 - V0 1) (V1 0 - V1 1) (C0 0 - C0 1) (C1 0 - C1 1) ->
  0 < beta.
Proof.
  intros Hwge Hw01.
  rewrite beta_pair_sum.
  apply Rmult_lt_0_compat.
  - apply Rinv_0_lt_compat. lra.
  -     set (f := fun i j => weight i * weight j *
        wedge (V0 i - V0 j) (V1 i - V1 j) (C0 i - C0 j) (C1 i - C1 j)).
    change (0 < sum_f_R0 (fun i => sum_f_R0 (fun j => f i j) n) n).
    assert (Hfge0 : forall i j, 0 <= f i j).
    { intros i j. unfold f.
      apply Rmult_le_pos.
      - apply Rmult_le_pos; apply Rlt_le; apply weight_pos.
      - exact (Hwge i j). }
    assert (Hing : forall i, sum_f_R0 (fun j => f i j) n >= 0).
    { intro i. apply sum_f_R0_nonneg.
      intro j. apply Rle_ge. exact (Hfge0 i j). }
    assert (Hf01 : 0 < f 0%nat 1%nat).
    { unfold f. apply Rmult_lt_0_compat.
      - apply Rmult_lt_0_compat; apply weight_pos.
      - exact Hw01. }
    assert (Hin0 : sum_f_R0 (fun j => f 0%nat j) n > 0).
    { apply (sum_f_R0_with_pos (fun j => f 0%nat j) 1%nat n Hn1 Hf01).
      intro j. apply Rle_ge. exact (Hfge0 0%nat j). }
    apply (sum_f_R0_with_pos (fun i => sum_f_R0 (fun j => f i j) n) 0%nat n).
    + apply le_0_n.
    + exact Hin0.
    + intro i. exact (Hing i).
Qed.

(* Numeric cross-check of the identity on an n=2 (3-region) example with
   NON-collapsed weights (unlike Part 2's family). The structural claims
   below are now MECHANIZED in Part 2b (Section ConcreteNonCollapsedField):
   the self-consistent logits (alpha = [-3,3,4]), the pairwise-distinct
   (non-collapsed) weights, and the identity beta = W/4 for this field.
   What remains numeric here is only the DECIMAL expansion of exp values
   (Cov01 = -2.944..., W = -9.023...), which is not provable without full
   analytic bounds on exp and is not claimed as a Coq theorem. The field:
     V = [[1,2],[3,-1],[-2,1]],  C = [[-1,2],[0,-3],[4,0]],
     N = (1,-1), T = 1.
   Covariance entries: Cov01 = -2.94412111, Cov10 = +1.56782979, so
   A12 = (Cov01-Cov10)/2 = -2.25597545 (rotation, nonzero in this "free"
   field). The wedge double sum gives W = -9.02390181 = 4*A12 exactly, and
   W/4 = A12, confirming beta_pair_sum numerically on a regime with truly
   unequal weights. Checked with the identity itself (A12 = W/4); the direct
   Cov01/Cov10 computation matches to 1e-12. *)

(* ===================================================================== *)
(* Part 5a. The rotational component is affine in the cross-field C        *)
(*                                                                        *)
(* Since Cov01 and Cov10 are bilinear in (V,C) with a single center        *)
(* subtraction, beta = A12 has an explicit affine-in-C form:              *)
(*                                                                        *)
(*   beta = (1/2)( Sum_i w_i C1_i (V0_i - b0)                             *)
(*               - Sum_i w_i C0_i (V1_i - b1) ).                         [aff] *)
(*                                                                        *)
(* This holds identically for the softmax weights of this section (no      *)
(* hypothesis beyond the definitions). Two consequences pin the degenerate *)
(* set:                                                                    *)
(*   - C = V pointwise => beta = 0 (V=C makes Cov symmetric): the zero    *)
(*     set of the functional is nonempty.                                  *)
(*   - V constant in both coordinates => beta = 0 for every C: the zero    *)
(*     set does not separate V-degenerate fields (structural, not a tune). *)
(* ===================================================================== *)

Lemma beta_affine_in_C :
  beta = / 2 * (sum_f_R0 (fun i => weight i * C1 i * (V0 i - behavior0)) n
              - sum_f_R0 (fun i => weight i * C0 i * (V1 i - behavior1)) n).
Proof.
  assert (H01 :
    sum_f_R0 (fun i => weight i * C1 i * (V0 i - behavior0)) n
    = sum_f_R0 (fun i => weight i * V0 i * C1 i) n
      - behavior0 * sum_f_R0 (fun j => weight j * C1 j) n).
  { rewrite (sum_f_R0_ext _ (fun i => weight i * V0 i * C1 i
                                        - behavior0 * (weight i * C1 i)) n).
    2: { intros i Hi. ring. }
    rewrite (sum_f_R0_minus (fun i => weight i * V0 i * C1 i)
                            (fun i => behavior0 * (weight i * C1 i)) n).
    rewrite (sum_f_R0_scal (fun i => weight i * C1 i) behavior0 n).
    reflexivity. }
  assert (H10 :
    sum_f_R0 (fun i => weight i * C0 i * (V1 i - behavior1)) n
    = sum_f_R0 (fun i => weight i * V1 i * C0 i) n
      - behavior1 * sum_f_R0 (fun j => weight j * C0 j) n).
  { rewrite (sum_f_R0_ext _ (fun i => weight i * V1 i * C0 i
                                        - behavior1 * (weight i * C0 i)) n).
    2: { intros i Hi. ring. }
    rewrite (sum_f_R0_minus (fun i => weight i * V1 i * C0 i)
                            (fun i => behavior1 * (weight i * C0 i)) n).
    rewrite (sum_f_R0_scal (fun i => weight i * C0 i) behavior1 n).
    reflexivity. }
  assert (Hdiff :
    Cov01 - Cov10
    = sum_f_R0 (fun i => weight i * C1 i * (V0 i - behavior0)) n
      - sum_f_R0 (fun i => weight i * C0 i * (V1 i - behavior1)) n).
  { unfold Cov01, Cov10. rewrite H01, H10. ring. }
  unfold beta, A12. rewrite Hdiff. field; lra.
Qed.

(* Degenerate field family: C = V (pointwise). Then Cov is symmetric, so
   the rotation (and its bivector reading) vanishes: the constraining zero
   set is nonempty. *)
Lemma beta_zero_if_C_eq_V :
  (forall i, C0 i = V0 i) -> (forall i, C1 i = V1 i) -> beta = 0.
Proof.
  intros HC0 HC1.
  assert (Hsw :
    sum_f_R0 (fun i => weight i * V0 i * V1 i) n
    = sum_f_R0 (fun i => weight i * V1 i * V0 i) n).
  { apply sum_f_R0_ext. intros i Hi. ring. }
  assert (Hc1a : sum_f_R0 (fun i => weight i * V0 i * C1 i) n
          = sum_f_R0 (fun i => weight i * V0 i * V1 i) n)
    by (apply sum_f_R0_ext; intros i Hi; rewrite HC1; ring).
  assert (Hc1b : sum_f_R0 (fun i => weight i * C1 i) n
          = sum_f_R0 (fun i => weight i * V1 i) n)
    by (apply sum_f_R0_ext; intros i Hi; rewrite HC1; ring).
  assert (Hc0a : sum_f_R0 (fun i => weight i * V1 i * C0 i) n
          = sum_f_R0 (fun i => weight i * V1 i * V0 i) n)
    by (apply sum_f_R0_ext; intros i Hi; rewrite HC0; ring).
  assert (Hc0b : sum_f_R0 (fun i => weight i * C0 i) n
          = sum_f_R0 (fun i => weight i * V0 i) n)
    by (apply sum_f_R0_ext; intros i Hi; rewrite HC0; ring).
  assert (Hcov : Cov01 = Cov10).
  { unfold Cov01, Cov10, behavior0, behavior1.
    rewrite Hc1a, Hc1b, Hc0a, Hc0b, Hsw. ring. }
  unfold beta, A12. rewrite Hcov. field; lra.
Qed.

(* Degenerate field family: V constant in both coordinates. Then for every
   C the rotation vanishes (behavior equals the constant, so each wedge
   term has (V - b) = 0): the affine functional is zero on this
   V-hyperplane of fields, whatever the weights. *)
Lemma beta_zero_if_V_const :
  (forall i, V0 i = V0 0%nat) -> (forall i, V1 i = V1 0%nat) -> beta = 0.
Proof.
  intros HV0 HV1.
  assert (Hb0 : behavior0 = V0 0%nat).
  { unfold behavior0.
    transitivity (sum_f_R0 (fun i => weight i * V0 0%nat) n).
    - apply sum_f_R0_ext. intros i Hi. rewrite HV0. reflexivity.
    - rewrite (sum_f_R0_scal_r weight (V0 0%nat) n). rewrite weight_sum_one. ring. }
  assert (Hb1 : behavior1 = V1 0%nat).
  { unfold behavior1.
    transitivity (sum_f_R0 (fun i => weight i * V1 0%nat) n).
    - apply sum_f_R0_ext. intros i Hi. rewrite HV1. reflexivity.
    - rewrite (sum_f_R0_scal_r weight (V1 0%nat) n). rewrite weight_sum_one. ring. }
  rewrite beta_affine_in_C.
  assert (Hs0 :
    sum_f_R0 (fun i => weight i * C1 i * (V0 i - behavior0)) n = 0).
  { rewrite (sum_f_R0_ext _ (fun _ : nat => 0) n).
    2: { intros i Hi. rewrite HV0, Hb0. ring. }
    exact (sum_f_R0_const0 n). }
  assert (Hs1 :
    sum_f_R0 (fun i => weight i * C0 i * (V1 i - behavior1)) n = 0).
  { rewrite (sum_f_R0_ext _ (fun _ : nat => 0) n).
    2: { intros i Hi. rewrite HV1, Hb1. ring. }
    exact (sum_f_R0_const0 n). }
  rewrite Hs0, Hs1. ring.
Qed.

End VectorFluctuationDissipation.

(* ===================================================================== *)
(* Part 2. Free-field family: beta = 1/4 != 0 (Coq-verified)              *)
(* ===================================================================== *)

Section ConcreteFreeFieldExample.

(* Two regions (n = 1 means indices 0..1). *)
Let n : nat := 1%nat.

(* Free-field QUERY parameter: N = (s, 0). The value/keys V,C are fixed
   below and are deliberately unrelated to each other and to N: nothing
   about V is a function of C, and nothing depends on s. The theorem holds
   for EVERY real s -- a whole family of free fields, not one point. *)
Variable N0_val : R.

Let T_val : R := 1.
Let N1_val : R := 0.
Let V0_val (i : nat) : R :=
  match i with 0 => 1 | 1 => 0 | _ => 0 end.
Let V1_val (i : nat) : R :=
  match i with 0 => 0 | 1 => 1 | _ => 0 end.
Let C0_val (i : nat) : R :=
  match i with 0 => 1 | 1 => 1 | _ => 0 end.
Let C1_val (i : nat) : R :=
  match i with 0 => 1 | 1 => -1 | _ => 0 end.

Let alpha_val (i : nat) : R := N0_val * C0_val i + N1_val * C1_val i.
Let expw_val (i : nat) : R := exp (alpha_val i / T_val).
Let Zpart_val : R := sum_f_R0 expw_val n.
Let weight_val (i : nat) : R := expw_val i / Zpart_val.

Let behavior0_val : R := sum_f_R0 (fun i => weight_val i * V0_val i) n.
Let behavior1_val : R := sum_f_R0 (fun i => weight_val i * V1_val i) n.

Let Cov00_val : R :=
  sum_f_R0 (fun i => weight_val i * V0_val i * C0_val i) n
  - behavior0_val * sum_f_R0 (fun j => weight_val j * C0_val j) n.

Let Cov01_val : R :=
  sum_f_R0 (fun i => weight_val i * V0_val i * C1_val i) n
  - behavior0_val * sum_f_R0 (fun j => weight_val j * C1_val j) n.

Let Cov10_val : R :=
  sum_f_R0 (fun i => weight_val i * V1_val i * C0_val i) n
  - behavior1_val * sum_f_R0 (fun j => weight_val j * C0_val j) n.

Let Cov11_val : R :=
  sum_f_R0 (fun i => weight_val i * V1_val i * C1_val i) n
  - behavior1_val * sum_f_R0 (fun j => weight_val j * C1_val j) n.

Let A12_val : R := (Cov01_val - Cov10_val) / 2.
Let beta_val : R := A12_val.

Lemma alpha_0 : alpha_val 0%nat = N0_val.
Proof. unfold alpha_val, N1_val, C0_val, C1_val. simpl. ring. Qed.

Lemma alpha_1 : alpha_val 1%nat = N0_val.
Proof. unfold alpha_val, N1_val, C0_val, C1_val. simpl. ring. Qed.

Lemma arg_0 : alpha_val 0%nat / T_val = N0_val.
Proof. unfold T_val. rewrite alpha_0. field. Qed.

Lemma arg_1 : alpha_val 1%nat / T_val = N0_val.
Proof. unfold T_val. rewrite alpha_1. field. Qed.

Lemma expw_0 : expw_val 0%nat = exp N0_val.
Proof. unfold expw_val. rewrite arg_0. reflexivity. Qed.

Lemma expw_1 : expw_val 1%nat = exp N0_val.
Proof. unfold expw_val. rewrite arg_1. reflexivity. Qed.

Lemma Zpart_eq : Zpart_val = 2 * exp N0_val.
Proof.
  unfold Zpart_val, n. simpl.
  rewrite expw_0, expw_1. ring.
Qed.

Lemma exp_any_pos : 0 < exp N0_val. Proof. apply exp_pos. Qed.
Lemma exp_any_ne : exp N0_val <> 0.
Proof. apply Rgt_not_eq. exact exp_any_pos. Qed.

Lemma Zpart_val_pos : Zpart_val > 0.
Proof. rewrite Zpart_eq. apply Rmult_lt_0_compat; [apply Rlt_0_2 | exact exp_any_pos]. Qed.

Lemma weight_0 : weight_val 0%nat = / 2.
Proof.
  unfold weight_val.
  rewrite expw_0, Zpart_eq.
  field. exact exp_any_ne.
Qed.

Lemma weight_1 : weight_val 1%nat = / 2.
Proof.
  unfold weight_val.
  rewrite expw_1, Zpart_eq.
  field. exact exp_any_ne.
Qed.

(* NOTE: because alpha_0 = alpha_1 = s, BOTH weights collapse to 1/2 for
   every real s -- no dependence on s survives. This is the whole point:
   the collapse is a structural feature of the family, not a tuned point. *)

Lemma behavior0_calc : behavior0_val = / 2.
Proof.
  unfold behavior0_val, n. simpl.
  rewrite weight_0, weight_1.
  simpl. ring.
Qed.

Lemma behavior1_calc : behavior1_val = / 2.
Proof.
  unfold behavior1_val, n. simpl.
  rewrite weight_0, weight_1.
  simpl. ring.
Qed.

Lemma Cov01_calc : Cov01_val = / 2.
Proof.
  unfold Cov01_val, n. simpl.
  rewrite weight_0, weight_1.
  simpl.
  rewrite behavior0_calc.
  field.
Qed.

Lemma Cov10_calc : Cov10_val = 0.
Proof.
  unfold Cov10_val, n. simpl.
  rewrite weight_0, weight_1.
  simpl.
  rewrite behavior1_calc.
  field.
Qed.

(* Complete the matrix for the S+A split: symmetric part of Cov is a
   saddle (diag 0, -1/2), so A alone carries the rotation. Second-order
   check: only the antisymmetric part is nonzero off-diagonal. *)
Lemma Cov00_calc : Cov00_val = 0.
Proof.
  unfold Cov00_val, n. simpl.
  rewrite weight_0, weight_1.
  simpl.
  rewrite behavior0_calc.
  field.
Qed.

Lemma Cov11_calc : Cov11_val = - / 2.
Proof.
  unfold Cov11_val, n. simpl.
  rewrite weight_0, weight_1.
  simpl.
  rewrite behavior1_calc.
  field.
Qed.

Lemma A12_calc : A12_val = / 4.
Proof.
  unfold A12_val.
  rewrite Cov01_calc, Cov10_calc.
  field.
Qed.

Theorem beta_nonzero : beta_val <> 0.
Proof.
  unfold beta_val.
  rewrite A12_calc.
  apply Rgt_not_eq. lra.
Qed.

(* Mechanized Lema 3 link: iota beta is the bivector matrix [[0,b],[-b,0]],
   and iota (beta_val) is nonzero iff beta_val is (iota_zero_iff). So the
   bivector reading of the free-field FD rotation is nontrivial IN Coq,
   not only in a comment. *)
Theorem beta_bivector_nonzero : iota (beta_val) <> mzero.
Proof.
  intro H.
  apply (beta_nonzero).
  apply (proj1 (iota_zero_iff (beta_val))).
  exact H.
Qed.

End ConcreteFreeFieldExample.

(* ===================================================================== *)
(* Part 2b. Concrete NON-collapsed field: the numeric cross-check comment  *)
(* (above Part 5a) promoted to a mechanized check                         *)
(*                                                                        *)
(* The 3-region field of the comment (V = [[1,2],[3,-1],[-2,1]],          *)
(* C = [[-1,2],[0,-3],[4,0]], N = (1,-1), T = 1) is set up concretely     *)
(* and the structural claims the comment rests on are proved, not         *)
(* asserted:                                                              *)
(*   (i) the self-consistent logits are alpha = [-3, 3, 4]                 *)
(*       (lemmas alpha_calc_0/1/2)                                         *)
(*   (ii) the softmax weights are pairwise DISTINCT -- the regime is       *)
(*        genuinely non-collapsed, unlike Part 2's 1/2 family             *)
(*        (lemmas weight_distinct_01/02/12, via strict monotonicity of     *)
(*        exp)                                                             *)
(*   (iii) the structural identity beta = W/4 holds for THIS field         *)
(*         (concrete_field_pair_sum = beta_pair_sum instantiated).        *)
(* What stays in the comment (decimal expansions of exp values,           *)
(* e.g. Cov01 = -2.944..., W = -9.023...) cannot be proved without full    *)
(* analytic bounds on exp and is not claimed; the comment now says so     *)
(* explicitly.                                                             *)
(* ===================================================================== *)

Section ConcreteNonCollapsedField.

Let n : nat := 2%nat.
Let T_val : R := 1.
Let N0_val : R := 1.
Let N1_val : R := -1.
Let V0_val (i : nat) : R :=
  match i with 0 => 1 | 1 => 3 | 2 => -2 | _ => 0 end.
Let V1_val (i : nat) : R :=
  match i with 0 => 2 | 1 => -1 | 2 => 1 | _ => 0 end.
Let C0_val (i : nat) : R :=
  match i with 0 => -1 | 1 => 0 | 2 => 4 | _ => 0 end.
Let C1_val (i : nat) : R :=
  match i with 0 => 2 | 1 => -3 | 2 => 0 | _ => 0 end.

Let alpha_val (i : nat) : R := N0_val * C0_val i + N1_val * C1_val i.
Let expw_val (i : nat) : R := exp (alpha_val i / T_val).
Let Zpart_val : R := sum_f_R0 expw_val n.
Let weight_val (i : nat) : R := expw_val i / Zpart_val.

(* (i) The self-consistent logits: alpha_i = N0*C0_i + N1*C1_i. *)
Lemma nc_alpha_calc_0 : alpha_val 0%nat = -3.
Proof. unfold alpha_val, N0_val, N1_val, C0_val, C1_val. ring. Qed.
Lemma nc_alpha_calc_1 : alpha_val 1%nat = 3.
Proof. unfold alpha_val, N0_val, N1_val, C0_val, C1_val. ring. Qed.
Lemma nc_alpha_calc_2 : alpha_val 2%nat = 4.
Proof. unfold alpha_val, N0_val, N1_val, C0_val, C1_val. ring. Qed.

Lemma nc_Zpart_val_pos : Zpart_val > 0.
Proof. apply sum_f_R0_pos. intros i _. unfold expw_val. apply exp_pos. Qed.
Lemma nc_Zpart_val_ne : Zpart_val <> 0.
Proof. apply Rgt_not_eq. exact nc_Zpart_val_pos. Qed.

(* A logit difference with sign forces a weight difference, through the
   strictly monotone exp and the shared normalization Z. *)
Lemma nc_weight_val_lt_diff (a b : R) :
  a < b -> exp a / Zpart_val <> exp b / Zpart_val.
Proof.
  intro Hab.
  intro Heq.
  unfold Rdiv in Heq.
  apply (Rlt_not_eq (exp a) (exp b)).
  - apply exp_increasing. exact Hab.
  - exact (Rmult_eq_reg_r (/ Zpart_val) (exp a) (exp b) Heq
              (Rinv_neq_0_compat Zpart_val nc_Zpart_val_ne)).
Qed.

(* (ii) Non-collapse: the three weights are pairwise distinct. *)
Lemma nc_expw_calc_0 : expw_val 0%nat = exp (-3).
Proof.
  unfold expw_val, T_val.
  f_equal.
  rewrite nc_alpha_calc_0. field.
Qed.
Lemma nc_expw_calc_1 : expw_val 1%nat = exp 3.
Proof.
  unfold expw_val, T_val.
  f_equal.
  rewrite nc_alpha_calc_1. field.
Qed.
Lemma nc_expw_calc_2 : expw_val 2%nat = exp 4.
Proof.
  unfold expw_val, T_val.
  f_equal.
  rewrite nc_alpha_calc_2. field.
Qed.

Lemma nc_weight_distinct_01 : weight_val 0%nat <> weight_val 1%nat.
Proof.
  unfold weight_val.
  rewrite nc_expw_calc_0, nc_expw_calc_1.
  apply (nc_weight_val_lt_diff (-3) 3).
  lra.
Qed.
Lemma nc_weight_distinct_02 : weight_val 0%nat <> weight_val 2%nat.
Proof.
  unfold weight_val.
  rewrite nc_expw_calc_0, nc_expw_calc_2.
  apply (nc_weight_val_lt_diff (-3) 4).
  lra.
Qed.
Lemma nc_weight_distinct_12 : weight_val 1%nat <> weight_val 2%nat.
Proof.
  unfold weight_val.
  rewrite nc_expw_calc_1, nc_expw_calc_2.
  apply (nc_weight_val_lt_diff 3 4).
  lra.
Qed.

(* (iii) The structural identity, instantiated: beta = W/4 for THIS field. *)
Theorem nc_concrete_field_pair_sum :
  beta n V0_val V1_val C0_val C1_val T_val N0_val N1_val = / 4 *
    sum_f_R0 (fun i => sum_f_R0 (fun j =>
      weight n C0_val C1_val T_val N0_val N1_val i *
      weight n C0_val C1_val T_val N0_val N1_val j *
      wedge (V0_val i - V0_val j) (V1_val i - V1_val j)
            (C0_val i - C0_val j) (C1_val i - C1_val j)) n) n.
Proof.
  exact (beta_pair_sum n V0_val V1_val C0_val C1_val T_val N0_val N1_val).
Qed.

End ConcreteNonCollapsedField.

(* ===================================================================== *)
(* Part 3. Connection to BivectorLagrange.v Lema 3 *)
(* ===================================================================== *)

(* How the antisymmetric FD Jacobian maps to a bivector via the Lema 3
   isomorphism. For d=2:
   - The antisymmetric matrix A = [[0, beta], [-beta, 0]]
   - The bivector is B = beta * e1e2
   - Lema 3's iota: iota(beta) = [[0, beta], [-beta, 0]] = A
   - iota^{-1}(A) = beta

   So the bivector coefficient is exactly beta = A12 = (Cov01 - Cov10)/2.

   Part 2 proves, inside Coq, that the free-field FD Jacobian's rotation is
   a nontrivial bivector: by iota_zero_iff, beta_val <> 0 <-> iota beta_val
   <> mzero, and the theorem beta_bivector_nonzero closes it. The example
   is a whole FAMILY of free fields (any query N = (s,0), s real), not
   one point -- so this is "generically nonzero along an entire family",
   the strongest form the handoff's question admits without needing the
   full-algebraic-geometry statement.
*)

(* ===================================================================== *)
(* Part 4. The general statement, honestly scoped *)
(* ===================================================================== *)

(* Not "for all free fields, beta != 0" -- measure-zero cases exist
   (e.g. V = C makes Cov symmetric). Part 1.5 pins the general claim to its
   exact content: for ANY number of regions n and ANY V, C, T, N (no
   hypotheses on the field data), beta is the wedge-weighted pairwise sum

     beta = (1/4) Sum_{i,j} w_i w_j wedge(V_i-V_j, C_i-C_j).        [*]

   So "beta != 0 for almost all free fields" reduces to: the wedge sum [*]
   does not vanish. This is the Zariski-open (genericity) statement; the
   degenerate cases where [*] vanishes are exactly the coboundary /
   accidental-cancellation cases, a measure-zero constraining condition on
   (V,C,N). Part 2 proves a whole one-parameter family (any query N = (s,0))
   inside the nonvanishing regime via the n=1 instance of [*]. The fully
   general genericity statement (that [*] != 0 for a given open set of
   field data) is NOT mechanized here and is not claimed. What IS mechanized
   below (Part 5) is the structural core of genericity at FROZEN weights:
   the affine-in-C functional, its proper (nonempty, nondegenerate)
   hyperplane content, and the explicit degenerate families above. The
   remaining analytic step is the weight recomputation under C-variation,
   which is out of scope here.
*)

(* ===================================================================== *)
(* Part 5b. Frozen-weight genericity: the affine functional              *)
(* ===================================================================== *)

(* Part 5a showed that WITH the softmax weights the rotation is the affine *)
(* functional [aff]. The honesty issue: in this embedding alpha_i =        *)
(* N0*C0_i + N1*C1_i, so the softmax weights THEMSELVES depend on C; a      *)
(* statement "beta != 0 almost everywhere" needs the weight recomputation  *)
(* (analytic, out of scope). What survives WITHOUT it is the structural    *)
(* core: fix ANY strictly-positive weight vector wt with Sum wt = 1. Then  *)
(*                                                                         *)
(*   fg_beta(C0,C1) = (1/2)( Sum_i wt_i C1_i (V0_i - b0)                   *)
(*                          - Sum_i wt_i C0_i (V1_i - b1) )               *)
(*                                                                         *)
(* is an affine functional of (C0,C1) whose constraining zero set is a     *)
(* PROPER hyperplane: it is nonempty (the origin, and Part 5a's C = V),    *)
(* it has a nondegenerate direction normal (variance escape below), and    *)
(* it is zero on an entire V-degenerate hyperplane of fields              *)
(* (fg_beta_Vconst). That properness is the content of the rotation's     *)
(* degeneracy being measure-zero is separated from the analytic weight    *)
(* step.                                                                   *)
(* ===================================================================== *)

Section FrozenWeightGenericity.

Variable n : nat.
Variable V0 V1 : nat -> R.
Variable wt : nat -> R.
Hypothesis Hwt_sum : sum_f_R0 wt n = 1.
Hypothesis Hwt_pos : forall i, wt i > 0.

Definition fg_behavior0 : R := sum_f_R0 (fun i => wt i * V0 i) n.
Definition fg_behavior1 : R := sum_f_R0 (fun i => wt i * V1 i) n.

Definition fg_beta (C0 C1 : nat -> R) : R :=
  / 2 * (sum_f_R0 (fun i => wt i * C1 i * (V0 i - fg_behavior0)) n
       - sum_f_R0 (fun i => wt i * C0 i * (V1 i - fg_behavior1)) n).

(* Linearity helper for a single column: wt*(F + t G)*A splits. *)
Lemma sum_lin_col (F G A : nat -> R) (t : R) (m : nat) :
  sum_f_R0 (fun i => wt i * (F i + t * G i) * A i) m
  = sum_f_R0 (fun i => wt i * F i * A i) m
    + t * sum_f_R0 (fun i => wt i * G i * A i) m.
Proof.
  rewrite (sum_f_R0_ext _ (fun i => wt i * F i * A i
                                    + t * (wt i * G i * A i)) m).
  2: { intros i Hi. ring. }
  rewrite (sum_f_R0_plus (fun i => wt i * F i * A i)
                         (fun i => t * (wt i * G i * A i)) m).
  rewrite (sum_f_R0_scal (fun i => wt i * G i * A i) t m).
  reflexivity.
Qed.

(* fg_beta is affine in the cross-field. *)
Lemma fg_beta_affine (C0 C1 D0 D1 : nat -> R) (t : R) :
  fg_beta (fun i => C0 i + t * D0 i) (fun i => C1 i + t * D1 i)
  = fg_beta C0 C1 + t * fg_beta D0 D1.
Proof.
  unfold fg_beta. simpl.
  rewrite (sum_lin_col C1 D1 (fun i => V0 i - fg_behavior0) t n).
  rewrite (sum_lin_col C0 D0 (fun i => V1 i - fg_behavior1) t n).
  ring.
Qed.

(* The zero vector of fields is a point of the constraining fiber. *)
Lemma fg_beta_zero_origin : fg_beta (fun _ : nat => 0) (fun _ : nat => 0) = 0.
Proof.
  unfold fg_beta. simpl.
  assert (H1 : sum_f_R0 (fun i => wt i * 0 * (V0 i - fg_behavior0)) n = 0).
  { rewrite (sum_f_R0_ext _ (fun _ : nat => 0) n).
    2: { intros i Hi. ring. }
    exact (sum_f_R0_const0 n). }
  assert (H2 : sum_f_R0 (fun i => wt i * 0 * (V1 i - fg_behavior1)) n = 0).
  { rewrite (sum_f_R0_ext _ (fun _ : nat => 0) n).
    2: { intros i Hi. ring. }
    exact (sum_f_R0_const0 n). }
  rewrite H1, H2. ring.
Qed.

(* The centered variance form of the first sum (used by the escape). *)
Lemma fg_sum_var_centered :
  sum_f_R0 (fun i => wt i * V0 i * (V0 i - fg_behavior0)) n
  = sum_f_R0 (fun i => wt i * (V0 i - fg_behavior0) * (V0 i - fg_behavior0)) n.
Proof.
  set (B0 := fg_behavior0).
  transitivity (sum_f_R0 (fun i => wt i * V0 i * V0 i) n - B0 * B0).
  - rewrite (sum_f_R0_ext _ (fun i => wt i * V0 i * V0 i
                                      - B0 * (wt i * V0 i)) n).
    2: { intros i Hi. ring. }
    rewrite (sum_f_R0_minus (fun i => wt i * V0 i * V0 i)
                            (fun i => B0 * (wt i * V0 i)) n).
    rewrite (sum_f_R0_scal (fun i => wt i * V0 i) B0 n).
    unfold B0, fg_behavior0. reflexivity.
  - assert (Hexp : sum_f_R0 (fun i => wt i * (V0 i - B0) * (V0 i - B0)) n
                   = sum_f_R0 (fun i => (wt i * V0 i * V0 i
                                          - (2 * B0) * (wt i * V0 i))
                                         + (B0 * B0) * wt i) n).
    { apply sum_f_R0_ext. intros i Hi. ring. }
    rewrite Hexp.
    rewrite (sum_f_R0_plus (fun i => wt i * V0 i * V0 i
                                     - (2 * B0) * (wt i * V0 i))
                           (fun i => (B0 * B0) * wt i) n).
    rewrite (sum_f_R0_minus (fun i => wt i * V0 i * V0 i)
                            (fun i => (2 * B0) * (wt i * V0 i)) n).
    rewrite (sum_f_R0_scal (fun i => wt i * V0 i) (2 * B0) n).
    rewrite (sum_f_R0_scal wt (B0 * B0) n).
    unfold B0, fg_behavior0. rewrite Hwt_sum. ring.
Qed.

(* V constant in both coordinates => fg_beta is identically zero: the
   constraining zero set contains a whole V-hyperplane of fields. *)
Lemma fg_beta_Vconst :
  (forall i, V0 i = V0 0%nat) -> (forall i, V1 i = V1 0%nat)
  -> forall C0 C1 : nat -> R, fg_beta C0 C1 = 0.
Proof.
  intros HV0 HV1 C0 C1.
  assert (Hb0 : fg_behavior0 = V0 0%nat).
  { unfold fg_behavior0.
    transitivity (sum_f_R0 (fun i => wt i * V0 0%nat) n).
    - apply sum_f_R0_ext. intros i Hi. rewrite HV0. reflexivity.
    - rewrite (sum_f_R0_scal_r wt (V0 0%nat) n). rewrite Hwt_sum. ring. }
  assert (Hb1 : fg_behavior1 = V1 0%nat).
  { unfold fg_behavior1.
    transitivity (sum_f_R0 (fun i => wt i * V1 0%nat) n).
    - apply sum_f_R0_ext. intros i Hi. rewrite HV1. reflexivity.
    - rewrite (sum_f_R0_scal_r wt (V1 0%nat) n). rewrite Hwt_sum. ring. }
  unfold fg_beta.
  assert (H0 : sum_f_R0 (fun i => wt i * C1 i * (V0 i - fg_behavior0)) n = 0).
  { rewrite (sum_f_R0_ext _ (fun _ : nat => 0) n).
    2: { intros i Hi. rewrite HV0, Hb0. ring. }
    exact (sum_f_R0_const0 n). }
  assert (H1 : sum_f_R0 (fun i => wt i * C0 i * (V1 i - fg_behavior1)) n = 0).
  { rewrite (sum_f_R0_ext _ (fun _ : nat => 0) n).
    2: { intros i Hi. rewrite HV1, Hb1. ring. }
    exact (sum_f_R0_const0 n). }
  rewrite H0, H1. ring.
Qed.

(* Escape: if the field V is not V0-degenerate (some region deviates from
   region 0, hence from the behavior), then the affine functional has a
   NONZERO value -- the direction C1 = V0 (C0 = 0) moves it off the fiber
   by the strictly positive centered variance. Combined with fg_beta_zero_origin
   this makes the zero set a proper hyperplane (nonempty, but not all of the
   field space), and fg_beta_affine makes every t*V0 (t <> 0) an off-fiber
   point, i.e. local density of the nondegenerate set around the fiber. *)
Lemma fg_escape_exists :
  (exists i, (i <= n)%nat /\ V0 i <> V0 0%nat)
  -> exists C0 C1 : nat -> R, fg_beta C0 C1 <> 0.
Proof.
  intro Hk.
  destruct Hk as [i0 [Hi0 HVne]].
  exists (fun _ : nat => 0). exists V0.
  unfold fg_beta.
  rewrite fg_sum_var_centered.
  assert (Hzero : sum_f_R0 (fun i => wt i * 0 * (V1 i - fg_behavior1)) n = 0).
  { rewrite (sum_f_R0_ext _ (fun _ : nat => 0) n).
    2: { intros i Hi. ring. }
    exact (sum_f_R0_const0 n). }
  rewrite Hzero.
  assert (Hpos : sum_f_R0 (fun i => wt i * (V0 i - fg_behavior0)
                                      * (V0 i - fg_behavior0)) n > 0).
  { destruct (Req_dec (fg_behavior0) (V0 0%nat)) as [HB0 | HnB0].
    - apply (sum_f_R0_with_pos
               (fun i => wt i * (V0 i - fg_behavior0) * (V0 i - fg_behavior0))
               i0 n Hi0).
      + rewrite Rmult_assoc.
        apply Rmult_lt_0_compat.
        * exact (Hwt_pos i0).
        * apply sqr_pos.
          intro H.
          apply HVne.
          assert (Hv : V0 i0 = fg_behavior0) by lra.
          rewrite Hv. exact HB0.
      + intro i. apply Rle_ge. rewrite Rmult_assoc. apply Rmult_le_pos.
        * apply Rlt_le. exact (Hwt_pos i).
        * apply sqr_ge0.
    - apply (sum_f_R0_with_pos
               (fun i => wt i * (V0 i - fg_behavior0) * (V0 i - fg_behavior0))
               0 n (le_0_n n)).
      + rewrite Rmult_assoc. apply Rmult_lt_0_compat.
        * exact (Hwt_pos 0).
        * apply sqr_pos.
          intro H.
          apply HnB0.
          assert (Hv : V0 0%nat = fg_behavior0) by lra.
          symmetry. exact Hv.
      + intro i. apply Rle_ge. rewrite Rmult_assoc. apply Rmult_le_pos.
        * apply Rlt_le. exact (Hwt_pos i).
        * apply sqr_ge0. }
  apply Rgt_not_eq.
  apply Rmult_lt_0_compat.
  - apply Rinv_0_lt_compat. exact Rlt_0_2.
  - lra.
Qed.

End FrozenWeightGenericity.
