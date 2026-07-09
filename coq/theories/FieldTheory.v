(*
 * Field Theory (Lewin) & Attention Identity
 * Corresponds to Section 2 of the paper (Definiciones 1-2, Observacion 1).
 *
 * Scalar instance: the environment has n+1 regions, each with a scalar
 * value V i and a valence alpha i (the vector case W_q, W_k, W_v is the
 * paper's setting; here N, C_i, V_i have already been contracted to the
 * scalars alpha_i = <N,C_i> and V_i, which is all Observacion 1 uses).
 *)

Require Import Reals Lra.
Open Scope R_scope.

Section FieldTheory.

Variable n : nat.       (* regions are indexed 0..n *)
Variable alpha : nat -> R.
Variable V : nat -> R.
Variable T : R.
Hypothesis HT : T > 0.

(* --- Building blocks (Definicion 1) --- *)

Definition expw (i : nat) : R := exp (alpha i / T).

Definition Zpart : R := sum_f_R0 expw n.

Lemma expw_pos : forall i, expw i > 0.
Proof. intro i. unfold expw. apply exp_pos. Qed.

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

Lemma Zpart_pos : Zpart > 0.
Proof. apply sum_f_R0_pos. intros i _. apply expw_pos. Qed.

Definition weight (i : nat) : R := expw i / Zpart.

(* S = V . N, unnormalized aggregate (Definicion 2) *)
Definition Snum : R := sum_f_R0 (fun i => expw i * V i) n.

(* conducta b = sum w_i V_i (Definicion 1) *)
Definition behavior : R := sum_f_R0 (fun i => weight i * V i) n.

(* --- Observacion 1: (V.N)/C = S/Z = b --- *)

Lemma sum_f_R0_scal (f : nat -> R) (c : R) (m : nat) :
  sum_f_R0 (fun i => c * f i) m = c * sum_f_R0 f m.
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

Theorem slogan_identity : behavior = Snum / Zpart.
Proof.
  unfold behavior, Snum, Rdiv.
  rewrite (sum_f_R0_ext (fun i => weight i * V i)
                         (fun i => / Zpart * (expw i * V i)) n).
  - rewrite (sum_f_R0_scal (fun i => expw i * V i) (/ Zpart) n).
    ring.
  - intros i _. unfold weight, Rdiv. ring.
Qed.

End FieldTheory.
