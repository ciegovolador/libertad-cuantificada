(*
 * Price-style Attention Identity ("Lema A" and its diachronic companion)
 * Corresponds to sources/price-atencion-cultura-doble.md, Parte A.
 *
 * Both results are pure finite-sum algebra: no probabilistic content, no
 * positivity or normalization hypotheses are actually used in the proofs
 * (the source note observes this explicitly for Lema A: "El Lema A no
 * depende de que w_i sea softmax en particular"). We keep the hypotheses
 * Sum w = 1 / Sum Delta w = 0 as Hypotheses anyway, to mirror the informal
 * statement, even though Coq will not need them to close the proofs.
 *
 * Vectors V_i in R^d are represented pointwise: fixing a component index is
 * enough, since every step below is linear in V, so the identity holds
 * componentwise and hence holds for the vector itself (apply the lemma once
 * per coordinate).
 *
 * Style follows FieldTheory.v: plain Reals, sum_f_R0 over indices 0..n
 * (so there are n+1 terms), local helper lemmas for sum manipulation.
 *)

Require Import Reals Lra.
Open Scope R_scope.

Section PriceAttention.

Variable n : nat.        (* R := n+1 items, indexed 0..n *)

(* --- generic helper lemmas on sum_f_R0 (mirrors FieldTheory.v) --- *)

Lemma sum_f_R0_scal (f : nat -> R) (c : R) (m : nat) :
  sum_f_R0 (fun i => c * f i) m = c * sum_f_R0 f m.
Proof.
  induction m as [| m IH].
  - simpl. reflexivity.
  - simpl. rewrite IH. ring.
Qed.

Lemma sum_f_R0_plus (f g : nat -> R) (m : nat) :
  sum_f_R0 (fun i => f i + g i) m = sum_f_R0 f m + sum_f_R0 g m.
Proof.
  induction m as [| m IH].
  - simpl. reflexivity.
  - simpl. rewrite IH. ring.
Qed.

Lemma sum_f_R0_minus (f g : nat -> R) (m : nat) :
  sum_f_R0 (fun i => f i - g i) m = sum_f_R0 f m - sum_f_R0 g m.
Proof.
  induction m as [| m IH].
  - simpl. reflexivity.
  - simpl. rewrite IH. ring.
Qed.

Lemma sum_f_R0_ext (f g : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> f i = g i) -> sum_f_R0 f m = sum_f_R0 g m.
Proof.
  induction m as [| m IH]; intro Hfg.
  - simpl. apply Hfg, le_n.
  - simpl. rewrite IH, (Hfg (S m) (le_n _)).
    + reflexivity.
    + intros i Hi. apply Hfg, le_S, Hi.
Qed.

(* count of items, as a real; R := n+1 in the source's notation *)
Definition Rcount : R := INR (S n).

Lemma Rcount_pos : Rcount > 0.
Proof. unfold Rcount. apply lt_0_INR. apply Nat.lt_0_succ. Qed.

Lemma Rcount_neq0 : Rcount <> 0.
Proof. apply Rgt_not_eq, Rcount_pos. Qed.

(* ================================================================= *)
(* Part A.1: Lema A (static Price identity for a weighted mean)      *)
(* ================================================================= *)

Section LemaA.

Variable w : nat -> R.
Variable V : nat -> R.
Hypothesis Hw1 : sum_f_R0 w n = 1.  (* not used in the proof, kept for fidelity *)

Definition b : R := sum_f_R0 (fun i => w i * V i) n.
Definition Vbar : R := sum_f_R0 V n / Rcount.
Definition wbar : R := 1 / Rcount.
Definition Cov : R := sum_f_R0 (fun i => w i * V i) n / Rcount - wbar * Vbar.

Theorem lema_A : b = Vbar + Rcount * Cov.
Proof.
  unfold b, Cov, wbar, Vbar.
  field.
  apply Rcount_neq0.
Qed.

End LemaA.

(* ================================================================= *)
(* Part A.2: diachronic / Abel-summation companion identity          *)
(* ================================================================= *)

Section Diachronic.

Variable wt wt1 : nat -> R.   (* weights at time t and t+1 *)
Variable Vt Vt1 : nat -> R.   (* values at time t and t+1 *)
Hypothesis Hwt1 : sum_f_R0 wt n = 1.
Hypothesis Hwt2 : sum_f_R0 wt1 n = 1.

Definition dw (i : nat) : R := wt1 i - wt i.
Definition dV (i : nat) : R := Vt1 i - Vt i.

Definition bt : R := sum_f_R0 (fun i => wt i * Vt i) n.
Definition bt1 : R := sum_f_R0 (fun i => wt1 i * Vt1 i) n.
Definition db : R := bt1 - bt.

(* Cov(dw, Vt), same shape as Cov above but built on dw / Vt *)
Definition Cov_dw : R :=
  sum_f_R0 (fun i => dw i * Vt i) n / Rcount
  - (sum_f_R0 dw n / Rcount) * (sum_f_R0 Vt n / Rcount).

Lemma sum_dw_zero : sum_f_R0 dw n = 0.
Proof.
  unfold dw. rewrite sum_f_R0_minus. rewrite Hwt1, Hwt2. ring.
Qed.

(* Sum_i wt1_i * Vt_i + Sum_i wt1_i * dV_i = Sum_i wt1_i * Vt1_i,
   i.e. wt1 . Vt + wt1 . dV = wt1 . Vt1, since Vt1 = Vt + dV. *)
Lemma split_bt1 :
  bt1 = sum_f_R0 (fun i => wt1 i * Vt i) n + sum_f_R0 (fun i => wt1 i * dV i) n.
Proof.
  unfold bt1.
  rewrite <- sum_f_R0_plus.
  apply sum_f_R0_ext.
  intros i _. unfold dV. ring.
Qed.

Theorem abel_identity :
  db = Rcount * Cov_dw + sum_f_R0 (fun i => wt1 i * dV i) n.
Proof.
  unfold db.
  rewrite split_bt1.
  unfold Cov_dw.
  rewrite sum_dw_zero.
  unfold bt.
  assert (Hstep :
    sum_f_R0 (fun i => wt1 i * Vt i) n - sum_f_R0 (fun i => wt i * Vt i) n
    = sum_f_R0 (fun i => dw i * Vt i) n).
  { rewrite <- sum_f_R0_minus. apply sum_f_R0_ext.
    intros i _. unfold dw. ring. }
  assert (Hgoal :
    sum_f_R0 (fun i => wt1 i * Vt i) n + sum_f_R0 (fun i => wt1 i * dV i) n
      - sum_f_R0 (fun i => wt i * Vt i) n
    = sum_f_R0 (fun i => dw i * Vt i) n + sum_f_R0 (fun i => wt1 i * dV i) n)
    by (rewrite <- Hstep; ring).
  rewrite Hgoal.
  field.
  apply Rcount_neq0.
Qed.

End Diachronic.

End PriceAttention.
