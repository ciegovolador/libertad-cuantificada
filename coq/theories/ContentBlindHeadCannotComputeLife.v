(**********************************************************************)
(* ContentBlindHeadCannotComputeLife.v                                *)
(*                                                                    *)
(* Why LifeGPT gathers with attention and decides with the MLP        *)
(* (2026-09-11): the root cause of the measured mechanism.            *)
(*                                                                    *)
(* Proposicion 1 realizes a cellular automaton as ONE attention head  *)
(* whose query is the whole neighbourhood configuration, delivered by *)
(* an encoder phi.  A decoder-only transformer has no phi: at the     *)
(* first layer the query of cell j knows its own token and position   *)
(* only, so the configuration must first be ASSEMBLED into the        *)
(* residual stream -- which is what LifeGPT's seventeen near-hard,    *)
(* content-blind gather heads (nine Moore offsets) do                 *)
(* (analysis/lifegpt_probe.py).  This                                 *)
(* file proves the other half: a gather whose weights do not depend   *)
(* on the neighbours' states is an AFFINE function of those states    *)
(* (content_blind_head_is_affine), and Life's rule is not affine in   *)
(* the live-neighbour count (life_birth_not_affine: a dead cell with  *)
(* 2, 3, 4 live neighbours becomes 0, 1, 0), so no content-blind      *)
(* gather -- however many heads are summed, since sums of affine      *)
(* maps are affine (sum_affine) -- can compute Life by itself.  The   *)
(* nonlinearity has to sit after the gather: in the MLPs, where the   *)
(* knockouts find it (all twelve zeroed: 0.675; attention alone       *)
(* cannot decide).                                                    *)
(*                                                                    *)
(* Coq.Reals only.  The head is Sum_i w_i v_i with weights w fixed and *)
(* values v_i the neighbour states; affinity is stated as             *)
(* f(v + s e) = f(v) + s (f(e) - f(0)) for every direction e.         *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

(* a gather head with fixed weights over m+1 values *)
Definition gather (w v : nat -> R) (m : nat) : R :=
  sum_f_R0 (fun i => w i * v i) m.

(* affine in the values: gather (v + s e) = gather v + s (gather e) *)
Theorem content_blind_head_is_affine (w v e : nat -> R) (s : R) (m : nat) :
  gather w (fun i => v i + s * e i) m = gather w v m + s * gather w e m.
Proof.
  unfold gather.
  rewrite (scal_sum (fun i => w i * e i) m s).
  rewrite <- plus_sum.
  apply sum_eq. intros i _. ring.
Qed.

(* a sum of content-blind heads is again a content-blind head *)
Theorem sum_affine (w1 w2 v e : nat -> R) (s : R) (m : nat) :
  gather w1 (fun i => v i + s * e i) m + gather w2 (fun i => v i + s * e i) m
  = (gather w1 v m + gather w2 v m) + s * (gather w1 e m + gather w2 e m).
Proof.
  rewrite !content_blind_head_is_affine. ring.
Qed.

(* Life for a dead cell: born iff exactly 3 live neighbours *)
Definition life_dead (n : R) : R := if Req_EM_T n 3 then 1 else 0.

Lemma life_dead_2 : life_dead 2 = 0.
Proof. unfold life_dead. destruct (Req_EM_T 2 3) as [H | H]; [lra | reflexivity]. Qed.
Lemma life_dead_3 : life_dead 3 = 1.
Proof. unfold life_dead. destruct (Req_EM_T 3 3) as [H | H]; [reflexivity | lra]. Qed.
Lemma life_dead_4 : life_dead 4 = 0.
Proof. unfold life_dead. destruct (Req_EM_T 4 3) as [H | H]; [lra | reflexivity]. Qed.

(* no affine function of the count agrees with Life at 2, 3, 4 *)
Theorem life_birth_not_affine :
  ~ exists a b : R, forall n : R, life_dead n = a + b * n.
Proof.
  intros [a [b H]].
  assert (H2 := H 2). assert (H3 := H 3). assert (H4 := H 4).
  rewrite life_dead_2 in H2. rewrite life_dead_3 in H3. rewrite life_dead_4 in H4.
  lra.
Qed.

(* the composite statement: a content-blind gather of the eight neighbour
   states, restricted to the count, would be affine in the count, so it
   cannot be Life's birth rule; the witness is the triple 2, 3, 4 *)
Theorem content_blind_gather_cannot_be_life (w : nat -> R) (m : nat) (g : R -> R) :
  (forall n : R, g n = gather w (fun _ => n) m) ->
  ~ (forall n : R, g n = life_dead n).
Proof.
  intros Hg Hlife.
  apply life_birth_not_affine.
  exists 0, (gather w (fun _ => 1) m).
  intro n.
  rewrite <- Hlife, Hg.
  (* gather w (fun _ => n) m = n * gather w (fun _ => 1) m *)
  unfold gather.
  rewrite Rplus_0_l. rewrite Rmult_comm.
  rewrite (scal_sum (fun i => w i * 1) m n).
  apply sum_eq. intros i _. ring.
Qed.
