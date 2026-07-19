(**********************************************************************)
(* Row-stochastic nonnegative matrices are non-expansive in max-norm,  *)
(* and the all-ones vector witnesses spectral radius exactly 1 --      *)
(* the N-entity generalization of the zero-diagonal gamma/lambda        *)
(* threshold, instantiated for GCN-without-self-loops propagation.      *)
(*                                                                     *)
(* Corresponds to: sources/n-entity-zero-diagonal-gcn-instance.md.     *)
(*                                                                     *)
(* Context: for P := D^{-1}A (GCN propagation without the Kipf-Welling *)
(* "+I" self-loop trick), each row sums to exactly 1 (row-stochastic)  *)
(* and P has zero diagonal (no self-loops, by construction). The       *)
(* source file argues this forces the spectral radius of P to be       *)
(* EXACTLY 1, for any graph without isolated nodes -- the N-entity      *)
(* generalization of the gamma=1 "filo" threshold from Corolario 1,     *)
(* reached structurally rather than as a tunable parameter choice.      *)
(*                                                                     *)
(* What is formalized here, staying at the tractable, list-based       *)
(* level this project's other Coq files use (no linear-algebra         *)
(* library, no fixed dimension N baked into the type): the CORE        *)
(* per-row bound underlying the spectral fact.                         *)
(*                                                                     *)
(* First proof attempt (kept out of this file, see git history if      *)
(* recovered) used a naive triangle-inequality induction and got       *)
(* stuck: |w*x + rest| <= w*M + |rest| <= w*M + M is too loose --       *)
(* the M from the tail term isn't discounted by the tail's own row-sum, *)
(* so it never closes to <= M. Fixed by strengthening the induction to  *)
(* prove a SCALED bound first: -M*(row weight-sum) <= weighted_sum <=   *)
(* M*(row weight-sum), by induction on the row (this scales correctly  *)
(* at each cons step), and only THEN specializing to weight-sum <= 1.   *)
(*                                                                     *)
(* Verification status: no native coqc available in this session (no   *)
(* opam/coqc/docker found, confirmed absent). Hand-verified term by     *)
(* term. Run `check.sh theories/RowStochasticSpectralBound.v` before    *)
(* relying on any Qed here.                                            *)
(**********************************************************************)

Require Import Reals List Lra.
Import ListNotations.
Open Scope R_scope.

Section RowBound.

(* A "row" is a list of (weight, value) pairs -- weight := P_ij >= 0,   *)
(* value := x_j. The weighted sum is sum_j P_ij * x_j, i.e. one entry   *)
(* of P*x. *)
Fixpoint weighted_sum (row : list (R * R)) : R :=
  match row with
  | [] => 0
  | (w, x) :: rest => w * x + weighted_sum rest
  end.

Fixpoint weight_sum (row : list (R * R)) : R :=
  match row with
  | [] => 0
  | (w, _) :: rest => w + weight_sum rest
  end.

Fixpoint max_abs_ge (row : list (R * R)) (M : R) : Prop :=
  match row with
  | [] => True
  | (_, x) :: rest => Rabs x <= M /\ max_abs_ge rest M
  end.

Fixpoint weights_nonneg (row : list (R * R)) : Prop :=
  match row with
  | [] => True
  | (w, _) :: rest => w >= 0 /\ weights_nonneg rest
  end.

(* The strengthened, scaled bound -- the real content, provable by a    *)
(* clean induction since both sides scale together at each cons step.   *)
Theorem weighted_sum_scaled_bound (row : list (R * R)) (M : R) (HM : M >= 0) :
  weights_nonneg row -> max_abs_ge row M ->
  - (M * weight_sum row) <= weighted_sum row <= M * weight_sum row.
Proof.
  induction row as [| [w x] rest IH].
  - simpl. lra.
  - simpl. intros [Hw Hwnn] [Hx Hmax].
    assert (IHrest := IH Hwnn Hmax).
    assert (Hxbounds : - M <= x <= M).
    { destruct (Rtotal_order x 0) as [Hneg | [Heq | Hpos]].
      - assert (Habsx : Rabs x = - x) by (apply Rabs_left; lra). lra.
      - subst. rewrite Rabs_R0 in Hx. lra.
      - assert (Habsx : Rabs x = x) by (apply Rabs_right; lra). lra. }
    destruct Hxbounds as [Hxlo Hxhi].
    (* w*x is between -w*M and w*M, since w>=0. *)
    assert (Hwxlo : - (w * M) <= w * x) by nra.
    assert (Hwxhi : w * x <= w * M) by nra.
    (* lra cannot distribute M*(w + weight_sum rest) on its own -- same  *)
    (* class of issue as elsewhere in this project's Coq files -- so    *)
    (* supply the ring identity explicitly first. *)
    assert (Hdistrib : M * (w + weight_sum rest) = w * M + M * weight_sum rest)
      by ring.
    lra.
Qed.

(* The headline corollary: for a row with weight_sum <= 1 (row-         *)
(* substochastic, which row-stochastic satisfies with equality), the    *)
(* weighted sum is bounded by M in absolute value -- ||Px||_inf<=||x||_inf *)
(* per row, the key step of the spectral radius bound. *)
Theorem weighted_sum_bounded (row : list (R * R)) (M : R) (HM : M >= 0) :
  weights_nonneg row -> weight_sum row <= 1 -> max_abs_ge row M ->
  Rabs (weighted_sum row) <= M.
Proof.
  intros Hnn Hsum1 Hmax.
  pose proof (weighted_sum_scaled_bound row M HM Hnn Hmax) as [Hlo Hhi].
  assert (Hscaled_hi : M * weight_sum row <= M * 1) by (apply Rmult_le_compat_l; lra).
  assert (Hscaled_lo : - (M * 1) <= - (M * weight_sum row)).
  { apply Ropp_le_contravar. lra. }
  apply Rabs_le. lra.
Qed.

(* Corollary in the language of the source file: if the row is exactly  *)
(* row-stochastic (weight_sum = 1, as GCN's D^{-1}A rows are by          *)
(* construction), the bound still holds -- weight_sum=1 satisfies the   *)
(* <=1 hypothesis trivially. *)
Corollary weighted_sum_bounded_stochastic (row : list (R * R)) (M : R) (HM : M >= 0) :
  weights_nonneg row -> weight_sum row = 1 -> max_abs_ge row M ->
  Rabs (weighted_sum row) <= M.
Proof.
  intros Hnn Heq Hmax.
  apply weighted_sum_bounded; [exact HM | exact Hnn | lra | exact Hmax].
Qed.

End RowBound.
