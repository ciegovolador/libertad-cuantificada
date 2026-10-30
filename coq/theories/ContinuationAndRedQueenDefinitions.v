(**********************************************************************)
(* ContinuationAndRedQueenDefinitions.v  (2026-10-25)                 *)
(*                                                                    *)
(* Definicion 5 (libertad-de-continuacion, caso ideal) and Definicion *)
(* 9 (Reina Roja rotacional) as Coq definitions, with what they say.  *)
(*                                                                    *)
(* Definicion 5: with L_E p = lambda p the iterates scale the norm    *)
(* by |lambda|^t (d5_scaling); definicion5_trichotomy: |lambda| < 1   *)
(* dissolves, |lambda| = 1 (d5_continues) keeps the norm, |lambda| > 1*)
(* explodes for every nonzero person.                                 *)
(*                                                                    *)
(* Definicion 9 at m = 2, where the paper uses it (Proposicion 9,     *)
(* Corolario 4): d9_red_queen over the two roots of RouthHurwitzLQ.v; *)
(* definicion9_m2: it holds iff disc < 0 and tr J <= 0, a complex     *)
(* pair that is not positive-stable; definicion9_prop9_cycle: the     *)
(* regime exists, Proposicion 9 at c0 - a0 = 2 is in it.  Not here:   *)
(* general m, which needs the spectrum of an m x m matrix.            *)
(*                                                                    *)
(* Nothing admitted, no axioms of its own.                            *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.RouthHurwitzLQ.
Require Import Libertad.SlowRuleGameLQ.
Open Scope R_scope.

(* ---------- Definicion 5: continuation in the ideal case L_E p = lambda p ---------- *)

Definition d5_nsq (p : nat -> R) (d : nat) : R := sum_f_R0 (fun i => p i * p i) d.
Definition d5_iter (lam : R) (p : nat -> R) (t : nat) (i : nat) : R := lam ^ t * p i.

Lemma d5_scaling (lam : R) (p : nat -> R) (d t : nat) :
  d5_nsq (d5_iter lam p t) d = (lam * lam) ^ t * d5_nsq p d.
Proof.
  unfold d5_nsq, d5_iter. induction d as [| d IH]; simpl.
  - rewrite Rpow_mult_distr. ring.
  - rewrite IH, Rpow_mult_distr. ring.
Qed.

(* the person continues iff |lambda| = 1 (the definition) *)
Definition d5_continues (lam : R) : Prop := Rabs lam = 1.
Definition d5_dissolves (lam : R) (p : nat -> R) (d : nat) : Prop :=
  forall eps, 0 < eps -> exists T, forall t, (t >= T)%nat -> d5_nsq (d5_iter lam p t) d < eps.
Definition d5_explodes (lam : R) (p : nat -> R) (d : nat) : Prop :=
  forall B, exists T, forall t, (t >= T)%nat -> B <= d5_nsq (d5_iter lam p t) d.
Definition d5_keeps_norm (lam : R) (p : nat -> R) (d : nat) : Prop :=
  forall t, d5_nsq (d5_iter lam p t) d = d5_nsq p d.

Lemma d5_nsq_nonneg (p : nat -> R) (d : nat) : 0 <= d5_nsq p d.
Proof.
  unfold d5_nsq. induction d as [| d IH]; simpl.
  - pose proof (Rle_0_sqr (p 0%nat)). unfold Rsqr in *. lra.
  - pose proof (Rle_0_sqr (p (S d))). unfold Rsqr in *. lra.
Qed.

Lemma d5_sq_abs (lam : R) : lam * lam = Rabs lam * Rabs lam.
Proof. rewrite <- Rabs_mult, Rabs_pos_eq; [ring | pose proof (Rle_0_sqr lam); unfold Rsqr in *; lra]. Qed.

(* Definicion 5's trichotomy: |lambda| < 1 dissolves, |lambda| = 1 keeps the norm,
   |lambda| > 1 explodes (for any nonzero person) *)
Theorem definicion5_trichotomy (lam : R) (p : nat -> R) (d : nat) :
  (Rabs lam < 1 -> d5_dissolves lam p d) /\
  (d5_continues lam -> d5_keeps_norm lam p d) /\
  (1 < Rabs lam -> 0 < d5_nsq p d -> d5_explodes lam p d).
Proof.
  assert (Hn := d5_nsq_nonneg p d).
  assert (Hl2 : 0 <= lam * lam) by (pose proof (Rle_0_sqr lam); unfold Rsqr in *; lra).
  split; [| split].
  - intros Hl eps He.
    assert (Hab : Rabs (lam * lam) < 1).
    { rewrite Rabs_pos_eq by exact Hl2. rewrite d5_sq_abs.
      pose proof (Rabs_pos lam). assert (Rabs lam * Rabs lam <= Rabs lam * 1) by (apply Rmult_le_compat_l; lra). lra. }
    destruct (pow_lt_1_zero (lam * lam) Hab (eps / (d5_nsq p d + 1))) as [T HT].
    { unfold Rdiv. apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra]. }
    exists T. intros t Ht. rewrite d5_scaling.
    specialize (HT t Ht). rewrite Rabs_pos_eq in HT by (apply pow_le; exact Hl2).
    assert (Hp : 0 <= (lam * lam) ^ t) by (apply pow_le; exact Hl2).
    apply Rle_lt_trans with ((lam * lam) ^ t * (d5_nsq p d + 1)).
    + apply Rmult_le_compat_l; lra.
    + replace eps with (eps / (d5_nsq p d + 1) * (d5_nsq p d + 1)) by (field; lra).
      apply Rmult_lt_compat_r; lra.
  - intros Hc t. rewrite d5_scaling. unfold d5_continues in Hc. rewrite d5_sq_abs, Hc, Rmult_1_r, pow1. ring.
  - intros Hl Hp B.
    assert (Hab : Rabs (lam * lam) > 1).
    { rewrite Rabs_pos_eq by exact Hl2. rewrite d5_sq_abs.
      assert (Rabs lam * 1 < Rabs lam * Rabs lam) by (apply Rmult_lt_compat_l; lra). lra. }
    destruct (Pow_x_infinity (lam * lam) Hab (B / d5_nsq p d)) as [T HT].
    exists T. intros t Ht. rewrite d5_scaling.
    specialize (HT t Ht). rewrite Rabs_pos_eq in HT by (apply pow_le; exact Hl2).
    replace B with (B / d5_nsq p d * d5_nsq p d) by (field; lra).
    apply Rmult_le_compat_r; lra.
Qed.

(* ---------- Definicion 9 at m = 2: the rotational Red Queen regime ---------- *)

(* J nondegenerate (0 not in spec J, i.e. det <> 0), not positive-stable, and every
   eigenvalue with Re <= 0 has Im <> 0 *)
Definition d9_red_queen (tr det : R) : Prop :=
  det <> 0 /\ ~ (Cre (root1 tr det) > 0 /\ Cre (root2 tr det) > 0) /\
  (Cre (root1 tr det) <= 0 -> snd (root1 tr det) <> 0) /\
  (Cre (root2 tr det) <= 0 -> snd (root2 tr det) <> 0).

(* at m = 2 it is exactly a complex pair on the closed left half of the real axis *)
Theorem definicion9_m2 (tr det : R) : d9_red_queen tr det <-> (disc tr det < 0 /\ tr <= 0).
Proof.
  unfold d9_red_queen, root1, root2, Cre. split.
  - intros [Hdet [Hns [H1 H2]]].
    destruct (Rle_dec 0 (disc tr det)) as [Hd | Hd]; simpl in *.
    + exfalso. apply Hns. split.
      * destruct (Rlt_le_dec 0 ((tr + sqrt (disc tr det)) / 2)) as [Hp | Hq]; [lra | exfalso; apply H1; [exact Hq | reflexivity]].
      * destruct (Rlt_le_dec 0 ((tr - sqrt (disc tr det)) / 2)) as [Hp | Hq]; [lra | exfalso; apply H2; [exact Hq | reflexivity]].
    + split; [lra |]. destruct (Rle_dec 0 tr) as [Ht | Ht]; [| lra].
      destruct (Req_dec tr 0) as [-> | Hne]; [lra |].
      exfalso. apply Hns. split; lra.
  - intros [Hd Ht]. destruct (Rle_dec 0 (disc tr det)) as [E | _]; [lra |]. simpl.
    assert (Hs : 0 < sqrt (- disc tr det)) by (apply sqrt_lt_R0; lra).
    unfold disc in Hd. split; [| split; [| split]].
    + assert (0 <= tr * tr) by (pose proof (Rle_0_sqr tr); unfold Rsqr in *; lra). lra.
    + intros [Hp _]. lra.
    + intros _. lra.
    + intros _. lra.
Qed.

(* Proposicion 9 exhibits the regime: at c0 - a0 = 2 its J is a Red Queen point *)
Theorem definicion9_prop9_cycle (a0 c0 : R) :
  Rabs (a0 * c0) < 1 -> c0 - a0 = 2 -> d9_red_queen (trJ a0 c0) (detJ a0 c0).
Proof.
  intros Hac Hc. apply definicion9_m2.
  rewrite (regime_ciclo a0 c0 Hac Hc). pose proof (detJ_pos a0 c0 Hac) as Hd.
  unfold disc. split; lra.
Qed.
