(**********************************************************************)
(* EmpowermentDeterministicChannel.v  (2026-10-25)                    *)
(*                                                                    *)
(* Observacion 13: empowerment and H(w), under the statement's own    *)
(* reading of w as a sampling policy (action k drawn from w, output   *)
(* the virtue V_k).  The letter law is q_a = sum_k w_k [V_k = a], the *)
(* image of the attention weights under the rule.                     *)
(*   observacion13_I_is_H_of_letters: the mutual information of       *)
(*   (action, output), from the joint law, equals H(q).               *)
(*   observacion13_I_le_H: I <= H(w), since q at V_k is at least w_k. *)
(*   observacion13_I_eq_H_distinct: distinct virtues give I = H(w).   *)
(*   observacion13_ceiling: H(q) <= ln N, N the number of distinct    *)
(*   virtues (Gibbs, from ln x <= x - 1).                             *)
(*   observacion13_ceiling_attained: the strictly positive weighting  *)
(*   w_k = 1/(N c(V_k)), c the multiplicity, attains ln N.            *)
(*   observacion13_ceiling_bounds: 0 <= ln N <= ln |A|; one distinct  *)
(*   virtue (an absorbing step) has ceiling 0.                        *)
(*                                                                    *)
(* Nothing admitted, no axioms of its own.                            *)
(**********************************************************************)

Require Import Reals Lra Lia List.
Import ListNotations.
Require Import Libertad.BivectorLagrange.
Require Import Libertad.AggregateWedgeNormObservacion12.
Require Import Libertad.Proposicion16GramSelfDominance.
Require Import Libertad.AutomatonBridgeSampledChain.
Open Scope R_scope.

(* 1 + u <= e^u for every real u *)
Lemma o13_exp_ge (u : R) : 1 + u <= exp u.
Proof.
  destruct (Rle_lt_dec 0 u) as [Hp | Hn].
  - destruct (Rle_lt_or_eq_dec _ _ Hp) as [Hp' | <-].
    + left. apply exp_ineq1; (lra || (apply Rgt_not_eq; lra)).
    + rewrite exp_0. lra.
  - (* f(s) = e^s - 1 - s decreases on [u, 0] *)
    destruct (MVT_cor2 (fun s => exp s - 1 - s) (fun s => exp s - 1) u 0 Hn) as [c [Hc Hcin]].
    + intros c _.
      pose proof (derivable_pt_lim_minus _ _ c _ _ (derivable_pt_lim_minus exp (fun _ => 1) c _ _
                    (derivable_pt_lim_exp c) (derivable_pt_lim_const 1 c)) (derivable_pt_lim_id c)) as H.
      unfold minus_fct in H. replace (exp c - 0 - 1) with (exp c - 1) in H by ring. exact H.
    + rewrite exp_0 in Hc.
      assert (exp c < 1) by (rewrite <- exp_0; apply exp_increasing; lra).
      assert (0 < 0 - u) by lra.
      assert ((exp c - 1) * (0 - u) < 0) by nra.
      lra.
Qed.

Lemma o13_ln_le (x : R) : 0 < x -> ln x <= x - 1.
Proof. intro Hx. pose proof (o13_exp_ge (ln x)) as H. rewrite exp_ln in H by exact Hx. lra. Qed.


Lemma o13_count_le (f : nat -> bool) (M : nat) : sum_f_R0 (fun a => if f a then 1 else 0) M <= INR (S M).
Proof.
  induction M as [| M IH].
  - simpl. destruct (f 0%nat); lra.
  - rewrite tech5, (S_INR (S M)). destruct (f (S M)); lra.
Qed.

(* -x ln x, with 0 ln 0 = 0 *)
Definition o13_h (x : R) : R := if Rlt_dec 0 x then - x * ln x else 0.

Section Observacion13.

(* actions 0..n drawn from the attention weights w (the sampling reading of Definicion 1),
   letters 0..L, the deterministic channel action k -> letter V k *)
Variables (n L : nat) (V : nat -> nat).
Hypothesis V_le : forall k, (k <= n)%nat -> (V k <= L)%nat.

(* the letter law: the image of w under the rule *)
Definition o13_q (w : nat -> R) (a : nat) : R := sum_f_R0 (fun k => w k * delta (V k) a) n.

Definition o13_H (p : nat -> R) (N : nat) : R := sum_f_R0 (fun i => o13_h (p i)) N.

(* mutual information of the joint law J(k, a) = w_k [V_k = a] *)
Definition o13_J (w : nat -> R) (k a : nat) : R := w k * delta (V k) a.
Definition o13_I (w : nat -> R) : R :=
  sum_f_R0 (fun k => sum_f_R0 (fun a =>
    if Rlt_dec 0 (o13_J w k a) then o13_J w k a * ln (o13_J w k a / (w k * o13_q w a)) else 0) L) n.

Lemma o13_regroup (w : nat -> R) (f : nat -> R) :
  sum_f_R0 (fun k => w k * f (V k)) n = sum_f_R0 (fun a => o13_q w a * f a) L.
Proof.
  transitivity (sum_f_R0 (fun k => sum_f_R0 (fun a => delta (V k) a * (w k * f a)) L) n).
  - apply sum_eq. intros k Hk. symmetry. apply (p16_sum_delta (fun a => w k * f a) (V k) L (V_le k Hk)).
  - pose proof (cab_sum_swap (fun k a => delta (V k) a * (w k * f a)) n L) as Hs. cbv beta in Hs.
    rewrite Hs. apply sum_eq. intros a _. unfold o13_q.
    rewrite (sum_eq _ (fun k => f a * (w k * delta (V k) a))) by (intros; ring).
    rewrite cab_sum_scal. ring.
Qed.


(* the image of the rule: which letters some action writes *)
Definition o13_img (a : nat) : bool := existsb (fun k => Nat.eqb (V k) a) (seq 0 (S n)).

Lemma o13_img_spec (a : nat) : o13_img a = true <-> exists k, (k <= n)%nat /\ V k = a.
Proof.
  unfold o13_img. rewrite existsb_exists. split.
  - intros [k [Hin Heq]]. apply in_seq in Hin. apply Nat.eqb_eq in Heq. exists k. split; [lia | exact Heq].
  - intros [k [Hk Heq]]. exists k. split; [apply in_seq; lia | apply Nat.eqb_eq; exact Heq].
Qed.

Lemma o13_img_false_q (w : nat -> R) (a : nat) : o13_img a = false -> o13_q w a = 0.
Proof.
  intro Hf. unfold o13_q. rewrite (sum_eq _ (fun _ => 0)); [apply cab_sum_zero |].
  intros k Hk. unfold delta. destruct (Nat.eq_dec a (V k)) as [E | E]; [| ring].
  exfalso. assert (o13_img a = true) by (apply o13_img_spec; exists k; split; [exact Hk | symmetry; exact E]).
  congruence.
Qed.

(* N = the number of distinct virtues *)
Definition o13_N : R := sum_f_R0 (fun a => if o13_img a then 1 else 0) L.

Lemma o13_N_ge_1 : 1 <= o13_N.
Proof.
  unfold o13_N.
  assert (H0 : o13_img (V 0) = true) by (apply o13_img_spec; exists 0%nat; split; [lia | reflexivity]).
  pose proof (obs12_term_le_sum (fun a => if o13_img a then 1 else 0) (V 0) L) as H. cbv beta in H.
  rewrite H0 in H. apply H; [intros; destruct (o13_img i); lra | apply V_le; lia].
Qed.

Lemma o13_N_le : o13_N <= INR (S L).
Proof. unfold o13_N. apply o13_count_le. Qed.

Section Weights.
Variable w : nat -> R.
Hypothesis w_pos : forall k, (k <= n)%nat -> 0 < w k.
Hypothesis w_sum : sum_f_R0 w n = 1.

Lemma o13_q_nonneg (a : nat) : 0 <= o13_q w a.
Proof. apply cab_sum_nonneg. intros k Hk. apply Rmult_le_pos; [left; apply w_pos, Hk | apply p16_delta_01]. Qed.

Lemma o13_q_sum : sum_f_R0 (o13_q w) L = 1.
Proof.
  pose proof (o13_regroup w (fun _ => 1)) as H. cbv beta in H.
  rewrite (sum_eq (fun a => o13_q w a * 1) (o13_q w)) in H by (intros; ring).
  rewrite <- H. rewrite (sum_eq _ w) by (intros; ring). exact w_sum.
Qed.

Lemma o13_q_at (k : nat) : (k <= n)%nat -> w k <= o13_q w (V k).
Proof.
  intro Hk. unfold o13_q.
  pose proof (obs12_term_le_sum (fun j => w j * delta (V j) (V k)) k n) as H. cbv beta in H.
  rewrite delta_diag, Rmult_1_r in H. apply H; [| exact Hk].
  intros i Hi. apply Rmult_le_pos; [left; apply w_pos, Hi | apply p16_delta_01].
Qed.

Lemma o13_I_form : o13_I w = sum_f_R0 (fun k => w k * (- ln (o13_q w (V k)))) n.
Proof.
  unfold o13_I. apply sum_eq. intros k Hk.
  assert (Hq : 0 < o13_q w (V k)) by (apply Rlt_le_trans with (w k); [apply w_pos, Hk | apply o13_q_at, Hk]).
    assert (Hw := w_pos k Hk).
    rewrite (sum_eq _ (fun a => delta (V k) a * (w k * (- ln (o13_q w a))))).
    + apply (p16_sum_delta (fun a => w k * (- ln (o13_q w a))) (V k) L (V_le k Hk)).
    + intros a _. unfold o13_J, delta. destruct (Nat.eq_dec a (V k)) as [-> | Hne].
      * rewrite Rmult_1_r. destruct (Rlt_dec 0 (w k)) as [_ | E]; [| lra].
        replace (w k / (w k * o13_q w (V k))) with (/ o13_q w (V k)) by (field; lra).
        rewrite ln_Rinv by exact Hq. ring.
      * rewrite Rmult_0_r. destruct (Rlt_dec 0 0); [lra | ring].
Qed.

(* the exercised optionality of one step is the entropy of the letter law *)
Theorem observacion13_I_is_H_of_letters : o13_I w = o13_H (o13_q w) L.
Proof.
  rewrite o13_I_form.
  - rewrite (o13_regroup w (fun a => - ln (o13_q w a))). unfold o13_H. apply sum_eq. intros a _.
    unfold o13_h. destruct (Rlt_dec 0 (o13_q w a)) as [_ | Hn]; [ring |].
    assert (o13_q w a = 0) by (pose proof (o13_q_nonneg a); lra). rewrite H. ring.
Qed.

Lemma o13_H_w : o13_H w n = sum_f_R0 (fun k => w k * (- ln (w k))) n.
Proof.
  unfold o13_H. apply sum_eq. intros k Hk. unfold o13_h.
  destruct (Rlt_dec 0 (w k)) as [_ | E]; [ring | pose proof (w_pos k Hk); lra].
Qed.

(* repeated virtues can only lose information: I <= H(w) *)
Theorem observacion13_I_le_H : o13_I w <= o13_H w n.
Proof.
  rewrite o13_I_form, o13_H_w.
  apply sum_Rle. intros k Hk. apply Rmult_le_compat_l; [left; apply w_pos, Hk |].
  assert (Hw := w_pos k Hk). assert (Hq := o13_q_at k Hk).
  assert (ln (w k) <= ln (o13_q w (V k))).
  { destruct (Rle_lt_or_eq_dec _ _ Hq) as [Hlt | ->]; [left; apply ln_increasing; lra | lra]. }
  lra.
Qed.

(* distinct virtues: the channel is invertible and I = H(w) exactly *)
Theorem observacion13_I_eq_H_distinct :
  (forall j k, (j <= n)%nat -> (k <= n)%nat -> V j = V k -> j = k) -> o13_I w = o13_H w n.
Proof.
  intro Hinj. rewrite o13_I_form, o13_H_w.
  apply sum_eq. intros k Hk. f_equal. f_equal. f_equal. unfold o13_q.
  rewrite (sum_eq _ (fun j => delta k j * w j)).
  - apply (p16_sum_delta w k n Hk).
  - intros j Hj. unfold delta. destruct (Nat.eq_dec (V k) (V j)) as [E | E], (Nat.eq_dec j k) as [E' | E'].
    + ring.
    + exfalso. apply E'. apply Hinj; auto.
    + subst. contradiction.
    + ring.
Qed.


Lemma o13_img_true_q (a : nat) : o13_img a = true -> 0 < o13_q w a.
Proof.
  intro Ht. apply o13_img_spec in Ht. destruct Ht as [k [Hk Ha]]. subst a.
  apply Rlt_le_trans with (w k); [apply w_pos, Hk | apply o13_q_at, Hk].
Qed.

(* the ceiling of one step: H(letters) <= ln N, N the number of distinct virtues *)
Theorem observacion13_ceiling : o13_H (o13_q w) L <= ln o13_N.
Proof.
  assert (HN := o13_N_ge_1).
  assert (Hterm : forall a, (a <= L)%nat ->
            o13_h (o13_q w a) - ln o13_N * o13_q w a <= (if o13_img a then 1 else 0) * / o13_N - o13_q w a).
  { intros a _. destruct (o13_img a) eqn:Ei.
    - assert (Hq := o13_img_true_q a Ei). unfold o13_h. destruct (Rlt_dec 0 (o13_q w a)) as [_ | E]; [| lra].
      assert (HNq : 0 < o13_N * o13_q w a) by (apply Rmult_lt_0_compat; lra).
      pose proof (o13_ln_le (/ (o13_N * o13_q w a)) ltac:(apply Rinv_0_lt_compat; exact HNq)) as Hl.
      rewrite ln_Rinv, ln_mult in Hl by lra.
      assert (Hm : o13_q w a * (- (ln o13_N + ln (o13_q w a))) <= o13_q w a * (/ (o13_N * o13_q w a) - 1))
        by (apply Rmult_le_compat_l; lra).
      replace (o13_q w a * (/ (o13_N * o13_q w a) - 1)) with (1 * / o13_N - o13_q w a) in Hm by (field; lra).
      lra.
    - rewrite (o13_img_false_q w a Ei). unfold o13_h. destruct (Rlt_dec 0 0); [lra |]. lra. }
  pose proof (sum_Rle _ _ L Hterm) as Hs.
  rewrite minus_sum, minus_sum in Hs.
  unfold o13_H.
  rewrite cab_sum_scal, o13_q_sum in Hs.
  rewrite (sum_eq (fun a => (if o13_img a then 1 else 0) * / o13_N) (fun a => / o13_N * (if o13_img a then 1 else 0))) in Hs
    by (intros; ring).
  rewrite cab_sum_scal in Hs. fold o13_N in Hs.
  rewrite Rinv_l in Hs by lra. lra.
Qed.

End Weights.

(* the ceiling is attained by a strictly positive weighting: w_k = 1/(N c(V_k)), c the multiplicity *)
Definition o13_c (a : nat) : R := sum_f_R0 (fun j => delta (V j) a) n.
Definition o13_wstar (k : nat) : R := / (o13_N * o13_c (V k)).

Lemma o13_c_ge_1 (k : nat) : (k <= n)%nat -> 1 <= o13_c (V k).
Proof.
  intro Hk. unfold o13_c.
  pose proof (obs12_term_le_sum (fun j => delta (V j) (V k)) k n) as H. cbv beta in H.
  rewrite delta_diag in H. apply H; [intros; apply p16_delta_01 | exact Hk].
Qed.

Lemma o13_wstar_pos (k : nat) : (k <= n)%nat -> 0 < o13_wstar k.
Proof.
  intro Hk. unfold o13_wstar. pose proof o13_N_ge_1. pose proof (o13_c_ge_1 k Hk).
  apply Rinv_0_lt_compat, Rmult_lt_0_compat; lra.
Qed.

Lemma o13_qstar (a : nat) : o13_q o13_wstar a = if o13_img a then / o13_N else 0.
Proof.
  destruct (o13_img a) eqn:Ei; [| apply o13_img_false_q, Ei].
  apply o13_img_spec in Ei. destruct Ei as [k0 [Hk0 Ha]].
  assert (Hc : 1 <= o13_c a) by (rewrite <- Ha; apply o13_c_ge_1, Hk0).
  pose proof o13_N_ge_1.
  unfold o13_q, o13_wstar.
  rewrite (sum_eq _ (fun j => / (o13_N * o13_c a) * delta (V j) a)).
  - rewrite cab_sum_scal. fold (o13_c a). field. lra.
  - intros j _. unfold delta. destruct (Nat.eq_dec a (V j)) as [-> | E]; ring.
Qed.

Lemma o13_wstar_sum : sum_f_R0 o13_wstar n = 1.
Proof.
  pose proof (o13_regroup o13_wstar (fun _ => 1)) as H. cbv beta in H.
  rewrite (sum_eq (fun k => o13_wstar k * 1) o13_wstar) in H by (intros; ring).
  rewrite H. rewrite (sum_eq _ (fun a => / o13_N * (if o13_img a then 1 else 0))).
  - rewrite cab_sum_scal. fold o13_N. pose proof o13_N_ge_1. field. lra.
  - intros a _. rewrite o13_qstar. destruct (o13_img a); ring.
Qed.

Theorem observacion13_ceiling_attained : o13_H (o13_q o13_wstar) L = ln o13_N.
Proof.
  pose proof o13_N_ge_1 as HN. unfold o13_H.
  rewrite (sum_eq _ (fun a => (/ o13_N * ln o13_N) * (if o13_img a then 1 else 0))).
  - rewrite cab_sum_scal. fold o13_N. field. lra.
  - intros a _. rewrite o13_qstar. unfold o13_h. destruct (o13_img a).
    + destruct (Rlt_dec 0 (/ o13_N)) as [_ | E]; [| exfalso; apply E; apply Rinv_0_lt_compat; lra].
      rewrite ln_Rinv by lra. ring.
    + destruct (Rlt_dec 0 0); [lra | ring].
Qed.

(* one distinct virtue (an absorbing step): the ceiling is 0; the ceiling never exceeds ln |A| *)
Corollary observacion13_ceiling_bounds : 0 <= ln o13_N <= ln (INR (S L)).
Proof.
  pose proof o13_N_ge_1. pose proof o13_N_le. split.
  - rewrite <- ln_1. destruct (Rle_lt_or_eq_dec _ _ H) as [Hl | <-]; [left; apply ln_increasing; lra | lra].
  - destruct (Rle_lt_or_eq_dec _ _ H0) as [Hl | ->]; [left; apply ln_increasing; lra | lra].
Qed.

End Observacion13.
