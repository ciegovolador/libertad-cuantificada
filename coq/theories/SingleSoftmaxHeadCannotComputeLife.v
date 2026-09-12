(**********************************************************************)
(* SingleSoftmaxHeadCannotComputeLife.v                               *)
(*                                                                    *)
(* One softmax head over the neighbourhood -- keys and values a       *)
(* function of each neighbour's STATE -- computes a MONOTONE function *)
(* of the live count; Life's birth rule is not monotone.  So the      *)
(* content-dependent alternative to the gather-then-MLP mechanism     *)
(* (ContentBlindHeadCannotComputeLife.v) is impossible too: no single *)
(* head can be Life, blind or not, unless its query already carries   *)
(* the configuration (Proposicion 1's encoder phi).  2026-09-11.      *)
(*                                                                    *)
(* With n live neighbours out of 8, a live key scoring e^{a} against  *)
(* a dead key e^{b} (alpha := e^a, beta := e^b > 0) and values v1, v0, *)
(* the head outputs                                                   *)
(*     g(n) = (n alpha v1 + (8 - n) beta v0) / (n alpha + (8 - n) beta) *)
(* a Mobius function of n whose difference g(m) - g(n) has the sign   *)
(* of (m - n)(v1 - v0) (mobius_difference), hence monotone.  Life's   *)
(* dead-cell rule is 0, 1, 0 at n = 2, 3, 4 (life_dead of the sibling *)
(* file), which no monotone function matches                         *)
(* (single_softmax_head_cannot_be_life).  Adding the cell's own state *)
(* as a ninth region with a fixed key/value changes the constants but *)
(* not the Mobius form; adding a residual term adds a constant.       *)
(* Coq.Reals + Lra, division-free statement via cross-multiplication. *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.ContentBlindHeadCannotComputeLife.
Open Scope R_scope.

Definition head_num (alpha beta v1 v0 n : R) : R := n * alpha * v1 + (8 - n) * beta * v0.
Definition head_den (alpha beta n : R) : R := n * alpha + (8 - n) * beta.
Definition head_out (alpha beta v1 v0 n : R) : R :=
  head_num alpha beta v1 v0 n / head_den alpha beta n.

Lemma head_den_pos (alpha beta n : R) :
  0 < alpha -> 0 < beta -> 0 <= n <= 8 -> 0 < head_den alpha beta n.
Proof. intros Ha Hb [Hn0 Hn8]. unfold head_den. nra. Qed.

(* the cross-multiplied difference: num(m) den(n) - num(n) den(m) = 8 alpha beta (m - n)(v1 - v0) *)
Lemma mobius_difference (alpha beta v1 v0 n m : R) :
  head_num alpha beta v1 v0 m * head_den alpha beta n
  - head_num alpha beta v1 v0 n * head_den alpha beta m
  = 8 * alpha * beta * (m - n) * (v1 - v0).
Proof. unfold head_num, head_den. ring. Qed.

(* monotone: the sign of g(m) - g(n) is the sign of (m - n)(v1 - v0) *)
Lemma head_out_monotone (alpha beta v1 v0 n m : R) :
  0 < alpha -> 0 < beta -> 0 <= n <= 8 -> 0 <= m <= 8 -> n <= m ->
  (v1 - v0) * (head_out alpha beta v1 v0 m - head_out alpha beta v1 v0 n) >= 0.
Proof.
  intros Ha Hb Hn Hm Hnm.
  assert (Hdn := head_den_pos alpha beta n Ha Hb Hn).
  assert (Hdm := head_den_pos alpha beta m Ha Hb Hm).
  unfold head_out.
  assert (Hdiff : head_out alpha beta v1 v0 m - head_out alpha beta v1 v0 n
                  = (8 * alpha * beta * (m - n) * (v1 - v0))
                    / (head_den alpha beta n * head_den alpha beta m)).
  { unfold head_out. rewrite <- mobius_difference. field. split; lra. }
  unfold head_out in Hdiff. rewrite Hdiff.
  assert (Hpos : 0 < head_den alpha beta n * head_den alpha beta m) by (apply Rmult_lt_0_compat; assumption).
  apply Rle_ge.
  replace ((v1 - v0) * (8 * alpha * beta * (m - n) * (v1 - v0) / (head_den alpha beta n * head_den alpha beta m)))
    with ((8 * alpha * beta * (m - n) * ((v1 - v0) * (v1 - v0))) / (head_den alpha beta n * head_den alpha beta m))
    by (field; lra).
  unfold Rdiv. apply Rmult_le_pos.
  - apply Rmult_le_pos; [apply Rmult_le_pos; [apply Rmult_le_pos; [apply Rmult_le_pos; lra | lra] | lra] | apply Rle_0_sqr].
  - apply Rlt_le. apply Rinv_0_lt_compat. exact Hpos.
Qed.

(* THE THEOREM: no single softmax head over the neighbourhood is Life *)
Theorem single_softmax_head_cannot_be_life (alpha beta v1 v0 : R) :
  0 < alpha -> 0 < beta ->
  ~ (forall n : R, 0 <= n <= 8 -> head_out alpha beta v1 v0 n = life_dead n).
Proof.
  intros Ha Hb H.
  assert (H2 : head_out alpha beta v1 v0 2 = 0) by (rewrite H; [apply life_dead_2 | lra]).
  assert (H3 : head_out alpha beta v1 v0 3 = 1) by (rewrite H; [apply life_dead_3 | lra]).
  assert (H4 : head_out alpha beta v1 v0 4 = 0) by (rewrite H; [apply life_dead_4 | lra]).
  assert (M23 : (v1 - v0) * (head_out alpha beta v1 v0 3 - head_out alpha beta v1 v0 2) >= 0)
    by (apply head_out_monotone; lra).
  assert (M34 : (v1 - v0) * (head_out alpha beta v1 v0 4 - head_out alpha beta v1 v0 3) >= 0)
    by (apply head_out_monotone; lra).
  rewrite H2, H3 in M23. rewrite H3, H4 in M34.
  (* (v1 - v0) * 1 >= 0 and (v1 - v0) * (-1) >= 0 force v1 = v0; then g is constant, contradicting 0 <> 1 *)
  assert (Hv : v1 - v0 = 0) by lra.
  (* with v1 = v0 the head output is v0 at every n *)
  assert (Hconst : head_out alpha beta v1 v0 2 = head_out alpha beta v1 v0 3).
  { unfold head_out, head_num, head_den.
    assert (Hd2 : 0 < 2 * alpha + (8 - 2) * beta) by lra.
    assert (Hd3 : 0 < 3 * alpha + (8 - 3) * beta) by lra.
    replace v1 with v0 by lra.
    field. split; lra. }
  lra.
Qed.
