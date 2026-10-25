(**********************************************************************)
(* AutomatonBridgeSampledChain.v  (2026-10-25)                        *)
(*                                                                    *)
(* The cellular automaton as a Coq object, read from Definicion 2.    *)
(*                                                                    *)
(* Proposicion 1 (proposicion1_bridge): for ANY automaton, meaning    *)
(* configurations, cells, a local rule phi on neighbourhoods, and     *)
(* the paper's numbering "cada vecindario i" of the finitely many     *)
(* neighbourhoods (idx, with a decoding dec that inverts it), the     *)
(* map that updates every cell by b(T) with query N = delta_i and     *)
(* one-hot keys converges to F_CA as T -> 0+, UNIFORMLY over all      *)
(* configurations and cells: an explicit T0 from Proposicion 16(ii)   *)
(* with gap g = 1 and e^(-1/T) < T.  The lattice may be infinite.     *)
(* Instances with every hypothesis discharged:                        *)
(*   proposicion1_elementary: each of Wolfram's 256 rules on Z;       *)
(*   proposicion1_conway: the Game of Life (B3/S23) on Z x Z, with    *)
(*   the 512 neighbourhoods numbered in binary (cab_l_dec_idx).       *)
(*                                                                    *)
(* Proposicion 18 (proposicion18_sampled_chain): a board of Ncell     *)
(* cells, letters 0..L, arbitrary keys with Gram gap g.  Each cell    *)
(* reads its neighbourhood s, draws k from softmax(<C_s,C_k>/T) and   *)
(* writes the letter V_k, independently of the other cells.  The law  *)
(* of Y_k is built exactly, as a finite sum over boards (cab_law),    *)
(* and D_T(c0) = sum_k c^k E[rho_tab(X_k,Y_k)] converges with the     *)
(* bound c/(1-c)^2 Ncell^2 eps(T), eps(T) = (m-1) e^(-g/T).           *)
(* No measure on trajectories is needed: X_k is deterministic, so     *)
(* E[rho_tab] depends only on the law of Y_k, and                     *)
(*   P(Y_(k+1) <> X_(k+1)) <= P(Y_k <> X_k) + Ncell eps               *)
(* because the chance of landing exactly on the hard successor is a   *)
(* product over cells of factors >= 1 - eps (cab_kprod_target).       *)
(* cab_eps_linear: eps(T) <= (m-1) T / g, so the bound goes to 0.     *)
(*                                                                    *)
(* Nothing admitted, no axioms of its own.                            *)
(**********************************************************************)

Require Import Reals Lra Lia List ZArith.
Import ListNotations.
Require Import Libertad.BivectorLagrange.
Require Import Libertad.AggregateWedgeNormObservacion12.
Require Import Libertad.Proposicion16GramSelfDominance.
Open Scope R_scope.

(* ---------- finite sums ---------- *)

Lemma cab_sum_nonneg (f : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f n.
Proof.
  induction n as [| n IH]; intro Hf; simpl.
  - apply Hf; lia.
  - apply Rplus_le_le_0_compat; [apply IH; intros; apply Hf; lia | apply Hf; lia].
Qed.

Lemma cab_sum_scal (c : R) (f : nat -> R) (n : nat) :
  sum_f_R0 (fun i => c * f i) n = c * sum_f_R0 f n.
Proof. induction n as [| n IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma cab_sum_add (f g : nat -> R) (n : nat) :
  sum_f_R0 (fun i => f i + g i) n = sum_f_R0 f n + sum_f_R0 g n.
Proof. induction n as [| n IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma cab_sum_zero (n : nat) : sum_f_R0 (fun _ => 0) n = 0.
Proof. induction n as [| n IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma cab_sum_swap (f : nat -> nat -> R) (n m : nat) :
  sum_f_R0 (fun i => sum_f_R0 (fun j => f i j) m) n =
  sum_f_R0 (fun j => sum_f_R0 (fun i => f i j) n) m.
Proof.
  induction n as [| n IH].
  - simpl. apply sum_eq. intros; reflexivity.
  - rewrite tech5, IH, <- cab_sum_add. apply sum_eq. intros j _. rewrite tech5. reflexivity.
Qed.

(* ---------- boards: N cells, letters 0..L ---------- *)

Section Boards.

Variable L : nat.

(* sum over every board of N cells *)
Fixpoint cab_bsum (N : nat) (f : list nat -> R) : R :=
  match N with
  | O => f nil
  | S N' => sum_f_R0 (fun a => cab_bsum N' (fun r => f (a :: r))) L
  end.

Fixpoint cab_wf (N : nat) (b : list nat) : Prop :=
  match N, b with
  | O, nil => True
  | S N', a :: r => (a <= L)%nat /\ cab_wf N' r
  | _, _ => False
  end.

Lemma cab_bsum_ext (N : nat) (f g : list nat -> R) :
  (forall b, cab_wf N b -> f b = g b) -> cab_bsum N f = cab_bsum N g.
Proof.
  revert f g; induction N as [| N IH]; intros f g H; simpl.
  - apply H. simpl. exact I.
  - apply sum_eq. intros a Ha. apply IH. intros r Hr. apply H. simpl. split; assumption.
Qed.

Lemma cab_bsum_nonneg (N : nat) (f : list nat -> R) :
  (forall b, cab_wf N b -> 0 <= f b) -> 0 <= cab_bsum N f.
Proof.
  revert f; induction N as [| N IH]; intros f H; simpl.
  - apply H. simpl. exact I.
  - apply cab_sum_nonneg. intros a Ha. apply IH. intros r Hr. apply H. simpl. split; assumption.
Qed.

Lemma cab_bsum_le (N : nat) (f g : list nat -> R) :
  (forall b, cab_wf N b -> f b <= g b) -> cab_bsum N f <= cab_bsum N g.
Proof.
  revert f g; induction N as [| N IH]; intros f g H; simpl.
  - apply H. simpl. exact I.
  - apply sum_Rle. intros a Ha. apply IH. intros r Hr. apply H. simpl. split; assumption.
Qed.

Lemma cab_bsum_scal (N : nat) (c : R) (f : list nat -> R) :
  cab_bsum N (fun b => c * f b) = c * cab_bsum N f.
Proof.
  revert f; induction N as [| N IH]; intro f; simpl; [reflexivity |].
  rewrite (sum_eq _ (fun a => c * cab_bsum N (fun r => f (a :: r)))) by (intros; apply IH).
  apply cab_sum_scal.
Qed.

Lemma cab_bsum_add (N : nat) (f g : list nat -> R) :
  cab_bsum N (fun b => f b + g b) = cab_bsum N f + cab_bsum N g.
Proof.
  revert f g; induction N as [| N IH]; intros f g; simpl; [reflexivity |].
  rewrite (sum_eq _ (fun a => cab_bsum N (fun r => f (a :: r)) + cab_bsum N (fun r => g (a :: r))))
    by (intros; apply IH).
  apply cab_sum_add.
Qed.

Lemma cab_bsum_zero (N : nat) : cab_bsum N (fun _ => 0) = 0.
Proof.
  induction N as [| N IH]; simpl; [reflexivity |].
  rewrite (sum_eq _ (fun _ => 0)) by (intros; exact IH). apply cab_sum_zero.
Qed.

Lemma cab_bsum_term_le (N : nat) (f : list nat -> R) (b : list nat) :
  (forall b, cab_wf N b -> 0 <= f b) -> cab_wf N b -> f b <= cab_bsum N f.
Proof.
  revert f b; induction N as [| N IH]; intros f b Hf Hb;
    destruct b as [| a r]; simpl in Hb |- *; try contradiction.
  - lra.
  - destruct Hb as [Ha Hr].
    apply Rle_trans with (cab_bsum N (fun r0 => f (a :: r0))).
    + apply (IH (fun r0 => f (a :: r0)) r); [intros r0 Hr0; apply Hf; simpl; split; assumption | exact Hr].
    + apply (obs12_term_le_sum (fun a0 => cab_bsum N (fun r0 => f (a0 :: r0))) a L); [| exact Ha].
      intros i Hi. apply cab_bsum_nonneg. intros r0 Hr0. apply Hf. simpl. split; assumption.
Qed.

Lemma cab_bsum_sum_swap (N : nat) (f : list nat -> nat -> R) (m : nat) :
  cab_bsum N (fun b => sum_f_R0 (fun a => f b a) m) = sum_f_R0 (fun a => cab_bsum N (fun b => f b a)) m.
Proof.
  revert f; induction N as [| N IH]; intro f; simpl; [reflexivity |].
  rewrite (sum_eq _ (fun a0 => sum_f_R0 (fun a => cab_bsum N (fun r => f (a0 :: r) a)) m))
    by (intros a0 _; apply (IH (fun r a => f (a0 :: r) a))).
  exact (cab_sum_swap (fun i j => cab_bsum N (fun r => f (i :: r) j)) L m).
Qed.

Lemma cab_bsum_swap (N M : nat) (f : list nat -> list nat -> R) :
  cab_bsum N (fun x => cab_bsum M (fun y => f x y)) = cab_bsum M (fun y => cab_bsum N (fun x => f x y)).
Proof.
  revert f; induction N as [| N IH]; intro f; simpl; [reflexivity |].
  rewrite (sum_eq _ (fun a => cab_bsum M (fun y => cab_bsum N (fun r => f (a :: r) y))))
    by (intros a _; apply (IH (fun r y => f (a :: r) y))).
  symmetry. exact (cab_bsum_sum_swap M (fun y a => cab_bsum N (fun r => f (a :: r) y)) L).
Qed.

(* the sum of a function restricted to one board is its value there *)
Lemma cab_bsum_point (N : nat) (f : list nat -> R) (x : list nat) :
  cab_wf N x -> cab_bsum N (fun b => if list_eq_dec Nat.eq_dec b x then f b else 0) = f x.
Proof.
  revert f x; induction N as [| N IH]; intros f x Hx; destruct x as [| a xs]; simpl in Hx |- *;
    try contradiction.
  - destruct (list_eq_dec Nat.eq_dec nil nil) as [_ | E]; [reflexivity | contradiction].
  - destruct Hx as [Ha Hxs].
    rewrite (sum_eq _ (fun a0 => delta a a0 * f (a :: xs))).
    + apply (p16_sum_delta (fun _ => f (a :: xs)) a L Ha).
    + intros a0 Ha0. unfold delta. destruct (Nat.eq_dec a0 a) as [-> | Hne].
      * rewrite Rmult_1_l.
        rewrite (cab_bsum_ext N _ (fun r => if list_eq_dec Nat.eq_dec r xs then f (a :: r) else 0)).
        -- apply (IH (fun r => f (a :: r)) xs Hxs).
        -- intros r _.
           destruct (list_eq_dec Nat.eq_dec (a :: r) (a :: xs)) as [E1 | E1];
           destruct (list_eq_dec Nat.eq_dec r xs) as [E2 | E2].
           ++ reflexivity.
           ++ injection E1 as E1'. contradiction.
           ++ subst. contradiction.
           ++ reflexivity.
      * rewrite Rmult_0_l.
        rewrite (cab_bsum_ext N _ (fun _ => 0)); [apply cab_bsum_zero |].
        intros r _. destruct (list_eq_dec Nat.eq_dec (a0 :: r) (a :: xs)) as [E | E];
          [injection E as E1 E2; contradiction | reflexivity].
Qed.

(* Hamming distance between boards *)
Fixpoint cab_ham (b c : list nat) : nat :=
  match b, c with
  | x :: r, y :: s => ((if Nat.eq_dec x y then 0 else 1) + cab_ham r s)%nat
  | _, _ => O
  end.

Lemma cab_ham_refl (b : list nat) : cab_ham b b = O.
Proof.
  induction b as [| a r IH]; simpl; [reflexivity |].
  destruct (Nat.eq_dec a a) as [_ | E]; [exact IH | contradiction].
Qed.

Lemma cab_ham_le (N : nat) (b c : list nat) : cab_wf N c -> (cab_ham b c <= N)%nat.
Proof.
  revert b c; induction N as [| N IH]; intros b c Hc; destruct c as [| y s]; simpl in Hc;
    try contradiction; destruct b as [| x r]; simpl; try lia.
  destruct Hc as [_ Hs]. specialize (IH r s Hs). destruct (Nat.eq_dec x y); lia.
Qed.

(* the kernel of the soft step: cells sample independently, so the probability of
   a successor board is the product of the per-cell probabilities q l a *)
Fixpoint cab_kprod (q : nat -> nat -> R) (l : nat) (b : list nat) : R :=
  match b with
  | nil => 1
  | a :: r => q l a * cab_kprod q (S l) r
  end.

Lemma cab_kprod_nonneg (q : nat -> nat -> R) (b : list nat) :
  (forall l a, 0 <= q l a) -> forall l, 0 <= cab_kprod q l b.
Proof.
  intros Hq. induction b as [| a r IH]; intro l; simpl; [lra |].
  apply Rmult_le_pos; [apply Hq | apply IH].
Qed.

Lemma cab_kprod_sum (q : nat -> nat -> R) (N : nat) :
  (forall l, sum_f_R0 (q l) L = 1) -> forall l, cab_bsum N (cab_kprod q l) = 1.
Proof.
  intro Hq. induction N as [| N IH]; intro l; simpl; [reflexivity |].
  rewrite (sum_eq _ (q l)); [apply Hq |].
  intros a _. pose proof (cab_bsum_scal N (q l a) (cab_kprod q (S l))) as Hs.
  rewrite Hs, IH. ring.
Qed.

Lemma cab_q_le_1 (q : nat -> nat -> R) (l a : nat) :
  (forall l a, 0 <= q l a) -> (forall l, sum_f_R0 (q l) L = 1) -> (a <= L)%nat -> q l a <= 1.
Proof.
  intros H0 H1 Ha. rewrite <- (H1 l). apply (obs12_term_le_sum (q l) a L); [intros; apply H0 | exact Ha].
Qed.

(* the probability of landing exactly on the hard successor *)
Lemma cab_kprod_target (q : nat -> nat -> R) (tgt : nat -> nat) (eps : R) :
  (forall l a, 0 <= q l a) -> (forall l, sum_f_R0 (q l) L = 1) ->
  (forall l, (tgt l <= L)%nat) -> (forall l, 1 - eps <= q l (tgt l)) -> 0 <= eps ->
  forall N l, 0 <= cab_kprod q l (map tgt (seq l N)) <= 1 /\
              1 - INR N * eps <= cab_kprod q l (map tgt (seq l N)).
Proof.
  intros H0 H1 Ht Hhit He. induction N as [| N IH]; intro l.
  - simpl. split; lra.
  - change (map tgt (seq l (S N))) with (tgt l :: map tgt (seq (S l) N)).
    cbn [cab_kprod].
    destruct (IH (S l)) as [[Y0 Y1] Ylb].
    set (Y := cab_kprod q (S l) (map tgt (seq (S l) N))) in *.
    assert (Hx0 : 0 <= q l (tgt l)) by apply H0.
    assert (Hx1 : q l (tgt l) <= 1) by (apply cab_q_le_1; auto).
    assert (Hhl := Hhit l).
    assert (HxY : (1 - eps) * Y <= q l (tgt l) * Y) by (apply Rmult_le_compat_r; assumption).
    assert (HeY : eps * Y <= eps * 1) by (apply Rmult_le_compat_l; assumption).
    assert (HP0 : 0 <= q l (tgt l) * Y) by (apply Rmult_le_pos; assumption).
    assert (HP1 : q l (tgt l) * Y <= 1 * 1) by (apply Rmult_le_compat; assumption).
    rewrite S_INR. repeat split; nra.
Qed.

Lemma cab_wf_map (tgt : nat -> nat) :
  (forall l, (tgt l <= L)%nat) -> forall N l, cab_wf N (map tgt (seq l N)).
Proof. intro Ht. induction N as [| N IH]; intro l; simpl; [exact I | split; [apply Ht | apply IH]]. Qed.

(* ---------- the law of the sampled chain, as a finite sum over boards ---------- *)

Section Chain.

Variables (N : nat) (K : list nat -> list nat -> R) (F : list nat -> list nat) (x0 : list nat) (eta : R).
Hypothesis K_nonneg : forall b b', 0 <= K b b'.
Hypothesis K_sum : forall b, cab_wf N b -> cab_bsum N (K b) = 1.
Hypothesis F_wf : forall b, cab_wf N b -> cab_wf N (F b).
Hypothesis x0_wf : cab_wf N x0.
Hypothesis K_hit : forall b, cab_wf N b -> 1 - eta <= K b (F b).
Hypothesis eta_nonneg : 0 <= eta.

(* law k b = P(Y_k = b): Y_0 = x0, and the law at k+1 is the law at k pushed through K *)
Fixpoint cab_law (k : nat) : list nat -> R :=
  match k with
  | O => fun b => if list_eq_dec Nat.eq_dec b x0 then 1 else 0
  | S k' => fun b' => cab_bsum N (fun b => cab_law k' b * K b b')
  end.

(* the hard orbit X_k = F^k x0 *)
Fixpoint cab_hard (k : nat) : list nat :=
  match k with
  | O => x0
  | S k' => F (cab_hard k')
  end.

Lemma cab_hard_wf (k : nat) : cab_wf N (cab_hard k).
Proof. induction k as [| k IH]; simpl; [exact x0_wf | apply F_wf; exact IH]. Qed.

Lemma cab_law_nonneg (k : nat) (b : list nat) : 0 <= cab_law k b.
Proof.
  revert b; induction k as [| k IH]; intro b; simpl.
  - destruct (list_eq_dec Nat.eq_dec b x0); lra.
  - apply cab_bsum_nonneg. intros b0 _. apply Rmult_le_pos; [apply IH | apply K_nonneg].
Qed.

Lemma cab_law_sum (k : nat) : cab_bsum N (cab_law k) = 1.
Proof.
  induction k as [| k IH].
  - pose proof (cab_bsum_point N (fun _ => 1) x0 x0_wf) as H. exact H.
  - change (cab_bsum N (fun b' => cab_bsum N (fun b => cab_law k b * K b b')) = 1).
    rewrite (cab_bsum_swap N N (fun b' b => cab_law k b * K b b')).
    rewrite (cab_bsum_ext N _ (cab_law k)); [exact IH |].
    intros b Hb. rewrite (cab_bsum_scal N (cab_law k b) (K b)), (K_sum b Hb). ring.
Qed.

Lemma cab_law_le_1 (k : nat) (b : list nat) : cab_wf N b -> cab_law k b <= 1.
Proof.
  intro Hb. rewrite <- (cab_law_sum k). apply cab_bsum_term_le; [intros; apply cab_law_nonneg | exact Hb].
Qed.

(* P_k := P(Y_k <> X_k) *)
Definition cab_miss (k : nat) : R := 1 - cab_law k (cab_hard k).

Lemma cab_miss_0 : cab_miss O = 0.
Proof.
  unfold cab_miss. simpl. destruct (list_eq_dec Nat.eq_dec x0 x0) as [_ | E]; [ring | contradiction].
Qed.

Lemma cab_miss_step (k : nat) : cab_miss (S k) <= cab_miss k + eta.
Proof.
  unfold cab_miss.
  assert (Hw := cab_hard_wf k).
  assert (Hge : cab_law k (cab_hard k) * K (cab_hard k) (F (cab_hard k)) <= cab_law (S k) (cab_hard (S k))).
  { simpl. apply (cab_bsum_term_le N (fun b => cab_law k b * K b (F (cab_hard k))) (cab_hard k)); [| exact Hw].
    intros b _. apply Rmult_le_pos; [apply cab_law_nonneg | apply K_nonneg]. }
  assert (Hl0 := cab_law_nonneg k (cab_hard k)).
  assert (Hl1 := cab_law_le_1 k (cab_hard k) Hw).
  assert (Hh := K_hit (cab_hard k) Hw).
  assert (H1 : cab_law k (cab_hard k) * (1 - eta) <= cab_law k (cab_hard k) * K (cab_hard k) (F (cab_hard k)))
    by (apply Rmult_le_compat_l; assumption).
  assert (H2 : cab_law k (cab_hard k) * eta <= 1 * eta) by (apply Rmult_le_compat_r; assumption).
  lra.
Qed.

(* E_k := E[rho_tab(X_k, Y_k)] *)
Definition cab_dist (k : nat) : R := cab_bsum N (fun b => cab_law k b * INR (cab_ham (cab_hard k) b)).

Lemma cab_dist_bound (k : nat) : 0 <= cab_dist k <= INR N * cab_miss k.
Proof.
  unfold cab_dist, cab_miss. split.
  - apply cab_bsum_nonneg. intros b _. apply Rmult_le_pos; [apply cab_law_nonneg | apply pos_INR].
  - set (X := cab_hard k).
    apply Rle_trans with
      (cab_bsum N (fun b => INR N * cab_law k b +
                            (- INR N) * (if list_eq_dec Nat.eq_dec b X then cab_law k b else 0))).
    + apply cab_bsum_le. intros b Hb.
      destruct (list_eq_dec Nat.eq_dec b X) as [-> | Hne].
      * rewrite cab_ham_refl. simpl. lra.
      * assert (Hle : INR (cab_ham X b) <= INR N) by (apply le_INR; apply cab_ham_le; exact Hb).
        assert (Hm := cab_law_nonneg k b).
        assert (cab_law k b * INR (cab_ham X b) <= cab_law k b * INR N) by (apply Rmult_le_compat_l; assumption).
        lra.
    + rewrite (cab_bsum_add N (fun b => INR N * cab_law k b)
                 (fun b => - INR N * (if list_eq_dec Nat.eq_dec b X then cab_law k b else 0))).
      rewrite (cab_bsum_scal N (INR N) (cab_law k)).
      rewrite (cab_bsum_scal N (- INR N) (fun b => if list_eq_dec Nat.eq_dec b X then cab_law k b else 0)).
      rewrite cab_law_sum, (cab_bsum_point N (cab_law k) X (cab_hard_wf k)). lra.
Qed.

End Chain.

End Boards.

(* ---------- Proposicion 18: the sampled chain of Definicion 2 ---------- *)

Section SampledChain.

Variables (n d : nat) (C : nat -> nat -> R) (g T : R) (L Ncell : nat).
Variables (Vtab : nat -> nat) (nbr : list nat -> nat -> nat).
Hypothesis Hgap : gap_at n d C g.
Hypothesis HT : 0 < T.
Hypothesis Vtab_le : forall k, (k <= n)%nat -> (Vtab k <= L)%nat.
Hypothesis nbr_le : forall b l, (nbr b l <= n)%nat.

(* cell l of board b reads neighbourhood s = nbr b l, queries N = C_s, draws k from
   softmax(<C_s, C_k>/T) and writes the letter V_k: its next-letter law is the image of
   the weights under the rule *)
Definition cab_q (b : list nat) (l a : nat) : R :=
  sum_f_R0 (fun k => smw (p16a d C (nbr b l)) T n k * delta (Vtab k) a) n.

Definition cab_tgt (b : list nat) (l : nat) : nat := Vtab (nbr b l).
Definition cab_Fca (b : list nat) : list nat := map (cab_tgt b) (seq 0 Ncell).
Definition cab_Ksm (b b' : list nat) : R := cab_kprod (cab_q b) 0 b'.
Definition cab_eps : R := INR n * exp (- g / T).

Lemma cab_q_nonneg (b : list nat) (l a : nat) : 0 <= cab_q b l a.
Proof.
  apply cab_sum_nonneg. intros k _. apply Rmult_le_pos; [left; apply smw_pos | apply p16_delta_01].
Qed.

Lemma cab_q_sum (b : list nat) (l : nat) : sum_f_R0 (cab_q b l) L = 1.
Proof.
  set (w := smw (p16a d C (nbr b l)) T n).
  transitivity (sum_f_R0 (fun a => sum_f_R0 (fun k => w k * delta (Vtab k) a) n) L); [reflexivity |].
  pose proof (cab_sum_swap (fun a k => w k * delta (Vtab k) a) L n) as Hs. cbv beta in Hs.
  rewrite Hs.
  rewrite (sum_eq _ w); [apply smw_sum |].
  intros k Hk. rewrite (cab_sum_scal (w k) (delta (Vtab k)) L).
  rewrite (sum_eq (delta (Vtab k)) (fun a => delta (Vtab k) a * 1)) by (intros; ring).
  rewrite (p16_sum_delta (fun _ => 1) (Vtab k) L (Vtab_le k Hk)). ring.
Qed.

Lemma cab_tgt_le (b : list nat) (l : nat) : (cab_tgt b l <= L)%nat.
Proof. unfold cab_tgt. apply Vtab_le, nbr_le. Qed.

Lemma cab_eps_nonneg : 0 <= cab_eps.
Proof. unfold cab_eps. apply Rmult_le_pos; [apply pos_INR | left; apply exp_pos]. Qed.

(* the off-target mass of Proposicion 16 bounds each cell's miss *)
Lemma cab_q_hit (b : list nat) (l : nat) : 1 - cab_eps <= cab_q b l (cab_tgt b l).
Proof.
  unfold cab_q, cab_tgt, cab_eps. set (s := nbr b l).
  assert (Hs : (s <= n)%nat) by apply nbr_le.
  pose proof (proposicion16_offtarget_mass n d C g s T Hgap Hs HT) as Hoff.
  pose proof (obs12_term_le_sum (fun k => smw (p16a d C s) T n k * delta (Vtab k) (Vtab s)) s n) as Ht.
  cbv beta in Ht. rewrite delta_diag, Rmult_1_r in Ht.
  assert (Hle : smw (p16a d C s) T n s <=
                sum_f_R0 (fun k => smw (p16a d C s) T n k * delta (Vtab k) (Vtab s)) n).
  { apply Ht; [| exact Hs]. intros i _. apply Rmult_le_pos; [left; apply smw_pos | apply p16_delta_01]. }
  lra.
Qed.

Lemma cab_Ksm_nonneg (b b' : list nat) : 0 <= cab_Ksm b b'.
Proof. unfold cab_Ksm. apply cab_kprod_nonneg. intros; apply cab_q_nonneg. Qed.

Lemma cab_Ksm_sum (b : list nat) : cab_bsum L Ncell (cab_Ksm b) = 1.
Proof. unfold cab_Ksm. apply cab_kprod_sum. intro l. apply cab_q_sum. Qed.

Lemma cab_Fca_wf (b : list nat) : cab_wf L Ncell (cab_Fca b).
Proof. unfold cab_Fca. apply cab_wf_map. intro l. apply cab_tgt_le. Qed.

Lemma cab_Ksm_hit (b : list nat) : 1 - INR Ncell * cab_eps <= cab_Ksm b (cab_Fca b).
Proof.
  unfold cab_Ksm, cab_Fca.
  destruct (cab_kprod_target L (cab_q b) (cab_tgt b) cab_eps (cab_q_nonneg b) (cab_q_sum b)
              (cab_tgt_le b) (cab_q_hit b) cab_eps_nonneg Ncell 0) as [_ H]. exact H.
Qed.

(* Proposicion 18: D_T(c0) converges, with the paper's bound, for the sampled chain itself *)
Theorem proposicion18_sampled_chain (x0 : list nat) (c : R) :
  cab_wf L Ncell x0 -> 0 <= c < 1 ->
  exists l, Un_cv (p18_partial c (cab_dist L Ncell cab_Ksm cab_Fca x0)) l /\
    l <= c / ((1 - c) * (1 - c)) * (INR Ncell * INR Ncell) * cab_eps.
Proof.
  intros Hx0 Hc.
  assert (Hstep : forall k, cab_miss L Ncell cab_Ksm cab_Fca x0 (S k) <=
                            cab_miss L Ncell cab_Ksm cab_Fca x0 k + INR Ncell * cab_eps).
  { intro k. apply (cab_miss_step L Ncell cab_Ksm cab_Fca x0 (INR Ncell * cab_eps)).
    - exact cab_Ksm_nonneg.
    - intros b _. apply cab_Ksm_sum.
    - intros b _. apply cab_Fca_wf.
    - exact Hx0.
    - intros b _. apply cab_Ksm_hit.
    - apply Rmult_le_pos; [apply pos_INR | apply cab_eps_nonneg]. }
  assert (HE : forall k, 0 <= cab_dist L Ncell cab_Ksm cab_Fca x0 k <=
                         INR Ncell * cab_miss L Ncell cab_Ksm cab_Fca x0 k).
  { intro k. apply cab_dist_bound.
    - exact cab_Ksm_nonneg.
    - intros b _. apply cab_Ksm_sum.
    - intros b _. apply cab_Fca_wf.
    - exact Hx0. }
  apply (proposicion18_converges (INR Ncell) cab_eps c (cab_miss L Ncell cab_Ksm cab_Fca x0)
           (cab_dist L Ncell cab_Ksm cab_Fca x0)).
  - apply pos_INR.
  - apply cab_eps_nonneg.
  - exact Hc.
  - apply cab_miss_0.
  - exact Hstep.
  - exact HE.
Qed.

(* and the bound goes to 0 linearly in T: eps(T) < n T / g *)
Lemma cab_eps_linear (Hg : 0 < g) : cab_eps <= INR n * (T / g).
Proof.
  unfold cab_eps. apply Rmult_le_compat_l; [apply pos_INR |].
  left. apply p16_exp_neg_lt; assumption.
Qed.

End SampledChain.

(* ---------- Proposicion 1: the automaton is attention at zero temperature ---------- *)

Section Bridge.

(* any automaton: configurations, cells, a finite set of neighbourhoods numbered 0..n
   (the paper's "cada vecindario i"), and the local rule phi *)
Variables (Conf Cell Nb : Type) (n : nat).
Variables (read : Conf -> Cell -> Nb) (phi : Nb -> R) (idx : Nb -> nat) (dec : nat -> Nb).
Hypothesis idx_le : forall v, (idx v <= n)%nat.
Hypothesis dec_idx : forall v, dec (idx v) = v.

Definition cab_Fglobal (x : Conf) (c : Cell) : R := phi (read x c).
Definition cab_rule (k : nat) : R := phi (dec k).

(* G_att(T) o enc: each cell queries N = delta_(its neighbourhood) against one-hot keys *)
Definition cab_Gatt (T : R) (x : Conf) (c : Cell) : R := p16b n n delta (idx (read x c)) cab_rule T.

(* F_CA = lim G_att(T) o enc, uniformly over every configuration and every cell *)
Theorem proposicion1_bridge :
  forall eps, 0 < eps -> exists T0, 0 < T0 /\
    forall T, 0 < T < T0 -> forall x c, Rabs (cab_Gatt T x c - cab_Fglobal x c) < eps.
Proof.
  intros eps He.
  set (M := sum_f_R0 (fun k => Rabs (cab_rule k)) n).
  assert (HM0 : 0 <= M) by (apply cab_sum_nonneg; intros; apply Rabs_pos).
  assert (HM : forall k, (k <= n)%nat -> Rabs (cab_rule k) <= M).
  { intros k Hk. apply (obs12_term_le_sum (fun k => Rabs (cab_rule k)) k n); [intros; apply Rabs_pos | exact Hk]. }
  assert (Hgap : gap_at n n delta 1).
  { intros i j Hi Hj Hij. rewrite (ip_delta_diff i j n Hij), (ip_delta_self i n Hi). lra. }
  set (A := 2 * M * INR n).
  assert (HA : 0 <= A) by (unfold A; apply Rmult_le_pos; [lra | apply pos_INR]).
  exists (eps / (A + 1)). split.
  { unfold Rdiv. apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra]. }
  intros T [HT HT0] x c.
  replace (cab_Fglobal x c) with (cab_rule (idx (read x c)))
    by (unfold cab_rule, cab_Fglobal; rewrite dec_idx; reflexivity).
  unfold cab_Gatt.
  pose proof (proposicion16_ii n n delta 1 M (idx (read x c)) cab_rule T Hgap (idx_le _) HT HM) as Hii.
  assert (H1 : 0 < 1) by lra.
  pose proof (p16_exp_neg_lt 1 T H1 HT) as Hexp.
  assert (Hii' : Rabs (p16b n n delta (idx (read x c)) cab_rule T - cab_rule (idx (read x c)))
                 <= A * exp (- 1 / T)) by (unfold A; exact Hii).
  assert (HAe : A * exp (- 1 / T) <= A * (T / 1)) by (apply Rmult_le_compat_l; [exact HA | left; exact Hexp]).
  assert (HT1 : T / 1 = T) by field.
  assert (HAT : A * T <= (A + 1) * T) by (apply Rmult_le_compat_r; lra).
  assert (HTe : (A + 1) * T < (A + 1) * (eps / (A + 1))) by (apply Rmult_lt_compat_l; lra).
  assert (Hq : (A + 1) * (eps / (A + 1)) = eps) by (field; lra).
  lra.
Qed.

End Bridge.

(* ---------- instances: every elementary rule, and Conway's Game of Life ---------- *)

Definition cab_b2n (b : bool) : nat := if b then 1%nat else 0%nat.

Definition cab_e_read (x : Z -> bool) (i : Z) : bool * bool * bool := (x (Z.pred i), x i, x (Z.succ i)).
Definition cab_e_idx (v : bool * bool * bool) : nat :=
  let '(a, b, c) := v in (4 * cab_b2n a + 2 * cab_b2n b + cab_b2n c)%nat.
Definition cab_e_dec (k : nat) : bool * bool * bool := (Nat.testbit k 2, Nat.testbit k 1, Nat.testbit k 0).
(* Wolfram's numbering: rule r writes bit (4a + 2b + c) of r *)
Definition cab_e_phi (r : nat) (v : bool * bool * bool) : R := if Nat.testbit r (cab_e_idx v) then 1 else 0.

Lemma cab_e_idx_le (v : bool * bool * bool) : (cab_e_idx v <= 7)%nat.
Proof. destruct v as [[a b] c]; destruct a, b, c; simpl; lia. Qed.

Lemma cab_e_dec_idx (v : bool * bool * bool) : cab_e_dec (cab_e_idx v) = v.
Proof. destruct v as [[a b] c]; destruct a, b, c; reflexivity. Qed.

Theorem proposicion1_elementary (r : nat) :
  forall eps, 0 < eps -> exists T0, 0 < T0 /\ forall T, 0 < T < T0 -> forall (x : Z -> bool) (i : Z),
    Rabs (cab_Gatt (Z -> bool) Z (bool * bool * bool) 7 cab_e_read (cab_e_phi r) cab_e_idx cab_e_dec T x i
          - cab_e_phi r (cab_e_read x i)) < eps.
Proof. apply (proposicion1_bridge _ _ _ 7 cab_e_read (cab_e_phi r) cab_e_idx cab_e_dec cab_e_idx_le cab_e_dec_idx). Qed.

Definition cab_nb9 : Type := ((bool * bool * bool) * (bool * bool * bool) * (bool * bool * bool))%type.

Definition cab_l_read (x : Z * Z -> bool) (c : Z * Z) : cab_nb9 :=
  let (i, j) := c in
  ((x (Z.pred i, Z.pred j), x (Z.pred i, j), x (Z.pred i, Z.succ j)),
   (x (i, Z.pred j), x (i, j), x (i, Z.succ j)),
   (x (Z.succ i, Z.pred j), x (Z.succ i, j), x (Z.succ i, Z.succ j))).

Definition cab_l_idx (v : cab_nb9) : nat :=
  let '((b0, b1, b2), (b3, b4, b5), (b6, b7, b8)) := v in
  (cab_b2n b0 + 2 * (cab_b2n b1 + 2 * (cab_b2n b2 + 2 * (cab_b2n b3 + 2 * (cab_b2n b4 +
   2 * (cab_b2n b5 + 2 * (cab_b2n b6 + 2 * (cab_b2n b7 + 2 * cab_b2n b8))))))))%nat.

Definition cab_l_dec (k : nat) : cab_nb9 :=
  ((Nat.testbit k 0, Nat.testbit k 1, Nat.testbit k 2),
   (Nat.testbit k 3, Nat.testbit k 4, Nat.testbit k 5),
   (Nat.testbit k 6, Nat.testbit k 7, Nat.testbit k 8)).

(* B3/S23: a live cell survives with 2 or 3 live neighbours, a dead one is born with 3 *)
Definition cab_life (v : cab_nb9) : bool :=
  let '((b0, b1, b2), (b3, b4, b5), (b6, b7, b8)) := v in
  let cnt := (cab_b2n b0 + cab_b2n b1 + cab_b2n b2 + cab_b2n b3 + cab_b2n b5 +
              cab_b2n b6 + cab_b2n b7 + cab_b2n b8)%nat in
  if b4 then orb (Nat.eqb cnt 2) (Nat.eqb cnt 3) else Nat.eqb cnt 3.

Definition cab_l_phi (v : cab_nb9) : R := if cab_life v then 1 else 0.

Lemma cab_b2n_le (b : bool) : (cab_b2n b <= 1)%nat.
Proof. destruct b; simpl; lia. Qed.

Lemma cab_l_idx_le (v : cab_nb9) : (cab_l_idx v <= 511)%nat.
Proof.
  destruct v as [[p q] r]. destruct p as [[b0 b1] b2]. destruct q as [[b3 b4] b5].
  destruct r as [[b6 b7] b8]. unfold cab_l_idx.
  pose proof (cab_b2n_le b0). pose proof (cab_b2n_le b1). pose proof (cab_b2n_le b2).
  pose proof (cab_b2n_le b3). pose proof (cab_b2n_le b4). pose proof (cab_b2n_le b5).
  pose proof (cab_b2n_le b6). pose proof (cab_b2n_le b7). pose proof (cab_b2n_le b8).
  lia.
Qed.

(* the numbering of the 512 neighbourhoods is a numbering: decoding inverts it *)
Lemma cab_l_dec_idx (v : cab_nb9) : cab_l_dec (cab_l_idx v) = v.
Proof.
  destruct v as [[p q] r]. destruct p as [[b0 b1] b2]. destruct q as [[b3 b4] b5].
  destruct r as [[b6 b7] b8].
  destruct b0, b1, b2, b3, b4, b5, b6, b7, b8; reflexivity.
Qed.

(* Proposicion 1 for Conway's Game of Life on the infinite plane Z x Z *)
Theorem proposicion1_conway :
  forall eps, 0 < eps -> exists T0, 0 < T0 /\ forall T, 0 < T < T0 -> forall (x : Z * Z -> bool) (c : Z * Z),
    Rabs (cab_Gatt (Z * Z -> bool) (Z * Z) cab_nb9 511 cab_l_read cab_l_phi cab_l_idx cab_l_dec T x c
          - cab_l_phi (cab_l_read x c)) < eps.
Proof. apply (proposicion1_bridge _ _ _ 511 cab_l_read cab_l_phi cab_l_idx cab_l_dec cab_l_idx_le cab_l_dec_idx). Qed.
