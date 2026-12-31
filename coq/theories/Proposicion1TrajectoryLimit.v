(**********************************************************************)
(* Proposicion1TrajectoryLimit.v  (2026-11-26)                        *)
(*                                                                    *)
(* The soft automaton's trajectory converges to the hard one as       *)
(* T -> 0+, uniformly in the cell AND in the number of steps.         *)
(*                                                                    *)
(* Setting.  An automaton: configurations Conf, cells Cell, a finite  *)
(* set of neighbourhoods numbered 0..n (idx, with a decoding dec that *)
(* inverts it), a local rule phi, and the induced global map Fca,     *)
(* read on real boards through an alphabet embedding emb:             *)
(*     emb (Fca x) c = phi (read x c).                                *)
(* The soft automaton replaces every cell by the attention read       *)
(*     b(T) = sum_k softmax(q/T)_k V_k,   V_k = phi (dec k),          *)
(* with one-hot keys, where q = Q y c is the query that the encoder   *)
(* Q builds from the CURRENT real board y at cell c.  After one step  *)
(* the board leaves the alphabet, so the encoder must read real       *)
(* boards.  It is any encoder that                                    *)
(*   (Q_onehot) gives the one-hot code delta_(idx (read x c)) on      *)
(*              alphabet boards, and                                  *)
(*   (Q_cont)   is continuous at alphabet boards, uniformly over      *)
(*              them (sup over cells on both sides).                  *)
(* Neither the board nor the lattice need be finite.                  *)
(*                                                                    *)
(* Main results.                                                      *)
(*   stl_read_gap: a query whose winner leads every rival by h gives  *)
(*     |b(T) - V_s| <= (n+1) D e^(-h/T), any query, not only a key.   *)
(*   stl_trajectory_rate: there is rho > 0 such that, whenever        *)
(*     B(T) := (n+1) 2M e^(-1/(2T)) < rho, every step k and every     *)
(*     cell c satisfy |y_k(c) - emb(x_k)(c)| <= B(T)                  *)
(*     (M = sum |V_k|): the error does not accumulate, because a      *)
(*     board within rho of an alphabet board is re-read with a gap    *)
(*     of 1/2 and the next step lands within B(T) again.              *)
(*   stl_trajectory_limit: for every eps > 0 there is T0 > 0 with     *)
(*     |y_k(c) - emb(x_k)(c)| < eps for all T in (0,T0), all k, c.    *)
(*   stl_finite_horizon_limit: the same, read per step and per cell   *)
(*     (the finite-horizon limit statement).                          *)
(*                                                                    *)
(* Two encoders satisfy the hypotheses, for every binary automaton    *)
(* whose read looks only at cell values:                              *)
(*   stl_round_trajectory_limit: the rounding encoder (query = one-   *)
(*     hot code of the rounded neighbourhood; the board itself keeps  *)
(*     its soft values);                                              *)
(*   stl_ml_trajectory_limit: every elementary rule on Z with the     *)
(*     multilinear encoder q_k = prod_j lit(bit_j k, y(i+j-1)),       *)
(*     lit true t = t, lit false t = 1 - t: nothing is rounded        *)
(*     anywhere.                                                      *)
(*                                                                    *)
(* The continuity hypothesis is load-bearing (stl_bad_encoder_...):   *)
(* the encoder "a cell reads 1 only if it holds exactly 1" extends    *)
(* the one-hot code, and for the identity rule from the board 1 the   *)
(* soft board after two steps is below 1/2 at EVERY T > 0, while the  *)
(* hard board stays 1.                                                *)
(*                                                                    *)
(* Nothing admitted, no axioms of its own.  Self-contained: imports   *)
(* only the standard library.                                         *)
(**********************************************************************)

Require Import Reals Lra Lia ZArith.
Open Scope R_scope.

(* ---------- finite sums ---------- *)

Lemma stl_sum_nonneg (f : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f n.
Proof.
  induction n as [| n IH]; intro Hf; simpl.
  - apply Hf; lia.
  - apply Rplus_le_le_0_compat; [apply IH; intros; apply Hf; lia | apply Hf; lia].
Qed.

Lemma stl_sum_term_le (f : nat -> R) (s n : nat) :
  (forall i, (i <= n)%nat -> 0 <= f i) -> (s <= n)%nat -> f s <= sum_f_R0 f n.
Proof.
  induction n as [| n IH]; intros Hf Hs; simpl.
  - replace s with O by lia. lra.
  - destruct (Nat.eq_dec s (S n)) as [-> | Hne].
    + assert (0 <= sum_f_R0 f n) by (apply stl_sum_nonneg; intros; apply Hf; lia). lra.
    + assert (f s <= sum_f_R0 f n) by (apply IH; [intros; apply Hf; lia | lia]).
      assert (0 <= f (S n)) by (apply Hf; lia). lra.
Qed.

Lemma stl_sum_le_const (f : nat -> R) (a : R) (n : nat) :
  (forall i, (i <= n)%nat -> f i <= a) -> sum_f_R0 f n <= INR (S n) * a.
Proof.
  induction n as [| n IH]; intro Hf; simpl sum_f_R0.
  - replace (INR 1) with 1 by (simpl; ring). assert (f O <= a) by (apply Hf; lia). lra.
  - rewrite S_INR. assert (sum_f_R0 f n <= INR (S n) * a) by (apply IH; intros; apply Hf; lia).
    assert (f (S n) <= a) by (apply Hf; lia). lra.
Qed.

Lemma stl_sum_scal_r (f : nat -> R) (c : R) (n : nat) :
  sum_f_R0 (fun i => f i * c) n = sum_f_R0 f n * c.
Proof. induction n as [| n IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma stl_sum_sub (f g : nat -> R) (n : nat) :
  sum_f_R0 (fun i => f i - g i) n = sum_f_R0 f n - sum_f_R0 g n.
Proof. induction n as [| n IH]; simpl; [ring | rewrite IH; ring]. Qed.

(* ---------- the attention read with an arbitrary query ---------- *)

Definition stl_delta (i k : nat) : R := if Nat.eqb i k then 1 else 0.

Definition stl_Z (q : nat -> R) (T : R) (n : nat) : R :=
  sum_f_R0 (fun i => exp (q i / T)) n.

Definition stl_read (q V : nat -> R) (T : R) (n : nat) : R :=
  sum_f_R0 (fun i => exp (q i / T) * V i) n / stl_Z q T n.

Lemma stl_Z_ge (q : nat -> R) (T : R) (n s : nat) :
  (s <= n)%nat -> exp (q s / T) <= stl_Z q T n.
Proof.
  intro Hs. unfold stl_Z.
  apply (stl_sum_term_le (fun i => exp (q i / T)) s n); [intros; left; apply exp_pos | exact Hs].
Qed.

Lemma stl_exp_le (a b : R) : a <= b -> exp a <= exp b.
Proof.
  intro H. destruct (Rle_lt_or_eq_dec a b H) as [Hl | He].
  - left; apply exp_increasing; exact Hl.
  - rewrite He; lra.
Qed.

(* a winner s that leads every rival by h: the read is within (n+1) D e^(-h/T) of V_s *)
Theorem stl_read_gap (q V : nat -> R) (T h D : R) (n s : nat) :
  0 < T -> (s <= n)%nat ->
  (forall i, (i <= n)%nat -> i <> s -> q i + h <= q s) ->
  (forall i, (i <= n)%nat -> Rabs (V i - V s) <= D) ->
  Rabs (stl_read q V T n - V s) <= INR (S n) * D * exp (- h / T).
Proof.
  intros HT Hs Hgap HD.
  set (E := exp (q s / T)).
  assert (HE : 0 < E) by apply exp_pos.
  assert (HZ : E <= stl_Z q T n) by (apply stl_Z_ge; exact Hs).
  assert (HZp : 0 < stl_Z q T n) by lra.
  assert (Hdiff : stl_read q V T n - V s =
                  sum_f_R0 (fun i => exp (q i / T) * (V i - V s)) n / stl_Z q T n).
  { unfold stl_read.
    assert (Hs1 : sum_f_R0 (fun i => exp (q i / T) * (V i - V s)) n =
                  sum_f_R0 (fun i => exp (q i / T) * V i) n - stl_Z q T n * V s).
    { unfold stl_Z. rewrite <- stl_sum_scal_r, <- stl_sum_sub.
      apply sum_eq. intros; ring. }
    rewrite Hs1. field. lra. }
  rewrite Hdiff.
  assert (Hterm : forall i, (i <= n)%nat ->
            Rabs (exp (q i / T) * (V i - V s)) <= E * exp (- h / T) * D).
  { intros i Hi. rewrite Rabs_mult, (Rabs_right (exp _)) by (left; apply exp_pos).
    destruct (Nat.eq_dec i s) as [-> | Hne].
    - replace (V s - V s) with 0 by ring. rewrite Rabs_R0, Rmult_0_r.
      assert (0 <= D) by (pose proof (HD s Hs) as H0; pose proof (Rabs_pos (V s - V s)); lra).
      assert (0 < E * exp (- h / T)) by (apply Rmult_lt_0_compat; [exact HE | apply exp_pos]).
      apply Rmult_le_pos; lra.
    - assert (Hqi : q i / T <= q s / T + - h / T).
      { assert (q i <= q s - h) by (pose proof (Hgap i Hi Hne); lra).
        unfold Rdiv. assert (0 < / T) by (apply Rinv_0_lt_compat; exact HT).
        assert (q i * / T <= (q s - h) * / T) by (apply Rmult_le_compat_r; lra).
        lra. }
      assert (He1 : exp (q i / T) <= E * exp (- h / T)).
      { unfold E. rewrite <- exp_plus. apply stl_exp_le. exact Hqi. }
      apply Rmult_le_compat; [left; apply exp_pos | apply Rabs_pos | exact He1 | apply HD; exact Hi]. }
  assert (Hsum : Rabs (sum_f_R0 (fun i => exp (q i / T) * (V i - V s)) n)
                 <= INR (S n) * (E * exp (- h / T) * D)).
  { eapply Rle_trans; [apply sum_f_R0_triangle |].
    apply stl_sum_le_const. exact Hterm. }
  unfold Rdiv. rewrite Rabs_mult, (Rabs_right (/ stl_Z q T n))
    by (left; apply Rinv_0_lt_compat; exact HZp).
  assert (HDn : 0 <= D) by (pose proof (HD s Hs); pose proof (Rabs_pos (V s - V s)); lra).
  set (A := INR (S n) * D * exp (- h / T)).
  assert (HA : 0 <= A).
  { unfold A. apply Rmult_le_pos; [apply Rmult_le_pos; [apply pos_INR | exact HDn] | left; apply exp_pos]. }
  assert (Hsum' : Rabs (sum_f_R0 (fun i => exp (q i / T) * (V i - V s)) n) <= E * A)
    by (unfold A; replace (E * (INR (S n) * D * exp (- h / T)))
          with (INR (S n) * (E * exp (- h / T) * D)) by ring; exact Hsum).
  assert (HEA : E * A <= stl_Z q T n * A) by (apply Rmult_le_compat_r; lra).
  assert (Hinv : 0 < / stl_Z q T n) by (apply Rinv_0_lt_compat; exact HZp).
  assert (Hfin : Rabs (sum_f_R0 (fun i => exp (q i / T) * (V i - V s)) n) * / stl_Z q T n
                 <= stl_Z q T n * A * / stl_Z q T n) by (apply Rmult_le_compat_r; lra).
  replace (stl_Z q T n * A * / stl_Z q T n) with A in Hfin by (field; lra).
  exact Hfin.
Qed.

(* e^(-h/T) < T/h, from e^x > 1 + x *)
Lemma stl_exp_neg_lt (h T : R) : 0 < h -> 0 < T -> exp (- h / T) < T / h.
Proof.
  intros Hh HT.
  assert (Hx : 0 < h / T) by (unfold Rdiv; apply Rmult_lt_0_compat; [exact Hh | apply Rinv_0_lt_compat; exact HT]).
  assert (H1 : 1 + h / T < exp (h / T)) by (apply exp_ineq1; (lra || (apply Rgt_not_eq; lra))).
  assert (Hinv : exp (- h / T) = / exp (h / T)).
  { replace (- h / T) with (- (h / T)) by (field; lra). apply exp_Ropp. }
  rewrite Hinv.
  assert (Hpos : 0 < exp (h / T)) by apply exp_pos.
  replace (T / h) with (/ (h / T)) by (field; lra).
  apply Rinv_lt_contravar; [apply Rmult_lt_0_compat; lra | lra].
Qed.

(* ---------- the soft and the hard trajectory ---------- *)

Definition stl_step {Cell : Type} (Q : (Cell -> R) -> Cell -> nat -> R) (V : nat -> R) (n : nat)
  (T : R) (y : Cell -> R) (c : Cell) : R :=
  stl_read (Q y c) V T n.

Fixpoint stl_soft {Cell : Type} (Q : (Cell -> R) -> Cell -> nat -> R) (V : nat -> R) (n : nat)
  (T : R) (y0 : Cell -> R) (k : nat) : Cell -> R :=
  match k with
  | O => y0
  | S k' => stl_step Q V n T (stl_soft Q V n T y0 k')
  end.

Fixpoint stl_hard {Conf : Type} (Fca : Conf -> Conf) (x0 : Conf) (k : nat) : Conf :=
  match k with
  | O => x0
  | S k' => Fca (stl_hard Fca x0 k')
  end.

Section SoftTrajectory.

Variables (Conf Cell Nb : Type) (n : nat).
Variables (read : Conf -> Cell -> Nb) (phi : Nb -> R) (idx : Nb -> nat) (dec : nat -> Nb).
Hypothesis idx_le : forall v, (idx v <= n)%nat.
Hypothesis dec_idx : forall v, dec (idx v) = v.

(* the global map, read on real boards through the alphabet embedding *)
Variables (Fca : Conf -> Conf) (emb : Conf -> Cell -> R).
Hypothesis Fca_emb : forall x c, emb (Fca x) c = phi (read x c).

(* the encoder of real boards *)
Variable Q : (Cell -> R) -> Cell -> nat -> R.
Hypothesis Q_onehot : forall x c k, (k <= n)%nat -> Q (emb x) c k = stl_delta (idx (read x c)) k.
Hypothesis Q_cont : forall eta, 0 < eta -> exists rho, 0 < rho /\
  forall x y, (forall c, Rabs (y c - emb x c) < rho) ->
  forall c k, (k <= n)%nat -> Rabs (Q y c k - Q (emb x) c k) < eta.

Definition stl_V (k : nat) : R := phi (dec k).
Definition stl_M : R := sum_f_R0 (fun k => Rabs (stl_V k)) n.
Definition stl_B (T : R) : R := INR (S n) * (2 * stl_M) * exp (- (1 / 2) / T).

Lemma stl_M_nonneg : 0 <= stl_M.
Proof. unfold stl_M. apply stl_sum_nonneg. intros; apply Rabs_pos. Qed.

Lemma stl_V_le (k : nat) : (k <= n)%nat -> Rabs (stl_V k) <= stl_M.
Proof.
  intro Hk. unfold stl_M.
  apply (stl_sum_term_le (fun k => Rabs (stl_V k)) k n); [intros; apply Rabs_pos | exact Hk].
Qed.

Lemma stl_B_nonneg (T : R) : 0 <= stl_B T.
Proof.
  unfold stl_B. pose proof stl_M_nonneg.
  apply Rmult_le_pos; [apply Rmult_le_pos; [apply pos_INR | lra] | left; apply exp_pos].
Qed.

(* one step: a query within 1/4 of the one-hot code lands within B(T) of the hard successor *)
Lemma stl_step_close (T : R) (x : Conf) (y : Cell -> R) :
  0 < T ->
  (forall c k, (k <= n)%nat -> Rabs (Q y c k - stl_delta (idx (read x c)) k) < 1 / 4) ->
  forall c, Rabs (stl_step Q stl_V n T y c - emb (Fca x) c) <= stl_B T.
Proof.
  intros HT Hq c.
  set (s := idx (read x c)).
  assert (Hs : (s <= n)%nat) by apply idx_le.
  assert (Hhard : emb (Fca x) c = stl_V s)
    by (rewrite Fca_emb; unfold stl_V, s; rewrite dec_idx; reflexivity).
  rewrite Hhard. unfold stl_step, stl_B.
  apply stl_read_gap; [exact HT | exact Hs | |].
  - intros i Hi Hne.
    pose proof (Hq c i Hi) as Hqi. pose proof (Hq c s Hs) as Hqs. fold s in Hqi, Hqs.
    unfold stl_delta in Hqi, Hqs. rewrite Nat.eqb_refl in Hqs.
    destruct (Nat.eqb s i) eqn:Esi.
    + apply Nat.eqb_eq in Esi. congruence.
    + apply Rabs_def2 in Hqi. apply Rabs_def2 in Hqs. lra.
  - intros i Hi.
    pose proof (stl_V_le i Hi). pose proof (stl_V_le s Hs).
    pose proof (Rabs_triang (stl_V i) (- stl_V s)). rewrite Rabs_Ropp in H1.
    replace (stl_V i + - stl_V s) with (stl_V i - stl_V s) in H1 by ring. lra.
Qed.

(* the error does not accumulate: once B(T) is below the continuity radius, every step of the
   soft trajectory is within B(T) of the hard one *)
Theorem stl_trajectory_rate :
  exists rho, 0 < rho /\
    forall T, 0 < T -> stl_B T < rho ->
    forall x0 k c, Rabs (stl_soft Q stl_V n T (emb x0) k c - emb (stl_hard Fca x0 k) c) <= stl_B T.
Proof.
  assert (Hq4 : 0 < 1 / 4) by lra.
  destruct (Q_cont (1 / 4) Hq4) as [rho [Hrho Hcont]].
  exists rho. split; [exact Hrho |].
  intros T HT HB x0 k.
  induction k as [| k IH]; intro c.
  - simpl. replace (emb x0 c - emb x0 c) with 0 by ring. rewrite Rabs_R0. apply stl_B_nonneg.
  - simpl. apply stl_step_close; [exact HT |].
    intros c' i Hi. rewrite <- (Q_onehot (stl_hard Fca x0 k) c' i Hi).
    apply (Hcont (stl_hard Fca x0 k) (stl_soft Q stl_V n T (emb x0) k)); [| exact Hi].
    intro c''. pose proof (IH c''). lra.
Qed.

(* the trajectory limit, uniform in configuration, cell and number of steps *)
Theorem stl_trajectory_limit :
  forall eps, 0 < eps -> exists T0, 0 < T0 /\
    forall T, 0 < T < T0 ->
    forall x0 k c, Rabs (stl_soft Q stl_V n T (emb x0) k c - emb (stl_hard Fca x0 k) c) < eps.
Proof.
  intros eps He.
  destruct stl_trajectory_rate as [rho [Hrho Hrate]].
  set (r := Rmin rho eps).
  assert (Hr : 0 < r) by (unfold r; apply Rmin_glb_lt; lra).
  assert (Hr1 : r <= rho) by apply Rmin_l.
  assert (Hr2 : r <= eps) by apply Rmin_r.
  set (A := INR (S n) * (2 * stl_M)).
  assert (HA : 0 <= A) by (unfold A; pose proof stl_M_nonneg; apply Rmult_le_pos; [apply pos_INR | lra]).
  exists (r / (2 * A + 1)). split.
  { unfold Rdiv. apply Rmult_lt_0_compat; [exact Hr | apply Rinv_0_lt_compat; lra]. }
  intros T [HT HT0] x0 k c.
  assert (Hh : 0 < 1 / 2) by lra.
  pose proof (stl_exp_neg_lt (1 / 2) T Hh HT) as Hexp.
  assert (HBA : stl_B T = A * exp (- (1 / 2) / T)) by (unfold stl_B, A; ring).
  assert (H1 : A * exp (- (1 / 2) / T) <= A * (T / (1 / 2)))
    by (apply Rmult_le_compat_l; [exact HA | left; exact Hexp]).
  assert (H2 : T / (1 / 2) = 2 * T) by (field; lra).
  assert (H3 : (2 * A + 1) * T < (2 * A + 1) * (r / (2 * A + 1)))
    by (apply Rmult_lt_compat_l; lra).
  assert (H4 : (2 * A + 1) * (r / (2 * A + 1)) = r) by (field; lra).
  assert (HB : stl_B T < r) by nra.
  pose proof (Hrate T HT ltac:(lra) x0 k c). lra.
Qed.

(* read per step and per cell: lim_(T -> 0+) y_k^T(c) = emb(x_k)(c) for each k and c *)
Corollary stl_finite_horizon_limit (x0 : Conf) (k : nat) (c : Cell) :
  forall eps, 0 < eps -> exists T0, 0 < T0 /\
    forall T, 0 < T < T0 ->
    Rabs (stl_soft Q stl_V n T (emb x0) k c - emb (stl_hard Fca x0 k) c) < eps.
Proof.
  intros eps He. destruct (stl_trajectory_limit eps He) as [T0 [HT0 H]].
  exists T0. split; [exact HT0 | intros T HT; apply H; exact HT].
Qed.

End SoftTrajectory.

(* ---------- the continuity hypothesis is load-bearing ---------- *)

(* one cell, two neighbourhoods (the cell holds 0 or 1), the identity rule V_0 = 0, V_1 = 1 *)
Definition stl_bad_V (k : nat) : R := match k with O => 0 | _ => 1 end.

(* "a cell reads 1 only if it holds exactly 1": the one-hot code on alphabet boards, but
   discontinuous at the board 1 *)
Definition stl_bad_Q (y : unit -> R) (c : unit) (k : nat) : R :=
  stl_delta (if Req_EM_T (y c) 1 then 1%nat else 0%nat) k.

Definition stl_bad_emb (x : bool) (c : unit) : R := if x then 1 else 0.

Lemma stl_bad_encoder_extends_onehot (x : bool) (c : unit) (k : nat) :
  stl_bad_Q (stl_bad_emb x) c k = stl_delta (if x then 1%nat else 0%nat) k.
Proof.
  unfold stl_bad_Q, stl_bad_emb. destruct x.
  - destruct (Req_EM_T 1 1) as [_ | Hne]; [reflexivity | lra].
  - destruct (Req_EM_T 0 1) as [Heq | _]; [lra | reflexivity].
Qed.

Lemma stl_read2 (q : nat -> R) (T : R) :
  stl_read q stl_bad_V T 1 = exp (q 1%nat / T) / (exp (q 0%nat / T) + exp (q 1%nat / T)).
Proof. unfold stl_read, stl_Z. simpl. unfold stl_bad_V. field. pose proof (exp_pos (q 0%nat / T)); pose proof (exp_pos (q 1%nat / T)); lra. Qed.

(* the hard orbit of the identity rule from 1 stays at 1; the soft one, with this encoder, is
   below 1/2 after two steps at every positive temperature *)
Theorem stl_bad_encoder_breaks_the_limit (T : R) :
  0 < T ->
  stl_bad_emb (stl_hard (fun x : bool => x) true 2) tt = 1 /\
  stl_soft stl_bad_Q stl_bad_V 1 T (stl_bad_emb true) 2 tt < 1 / 2.
Proof.
  intro HT. split; [reflexivity |].
  set (e := exp (1 / T)).
  assert (He : 1 < e).
  { assert (HiT : 0 < 1 / T)
      by (unfold Rdiv; apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; exact HT]).
    assert (1 + 1 / T < exp (1 / T)) by (apply exp_ineq1; (lra || (apply Rgt_not_eq; lra))).
    unfold e; lra. }
  assert (Hz : 0 / T = 0) by (unfold Rdiv; ring).
  (* the first soft board *)
  assert (Hy1 : stl_soft stl_bad_Q stl_bad_V 1 T (stl_bad_emb true) 1 tt = e / (1 + e)).
  { simpl. unfold stl_step. rewrite stl_read2.
    rewrite !stl_bad_encoder_extends_onehot. unfold stl_delta. simpl.
    rewrite Hz, exp_0. reflexivity. }
  assert (Hne : e / (1 + e) <> 1).
  { intro H. assert (e = 1 + e) by (apply (Rmult_eq_reg_r (/ (1 + e))); [| apply Rinv_neq_0_compat; lra];
                                      rewrite Rinv_r by lra; exact H).
    lra. }
  change (stl_soft stl_bad_Q stl_bad_V 1 T (stl_bad_emb true) 2 tt)
    with (stl_step stl_bad_Q stl_bad_V 1 T (stl_soft stl_bad_Q stl_bad_V 1 T (stl_bad_emb true) 1) tt).
  assert (Hq0 : forall k, stl_bad_Q (stl_soft stl_bad_Q stl_bad_V 1 T (stl_bad_emb true) 1) tt k
                         = stl_delta 0 k).
  { intro k. change (stl_bad_Q (stl_soft stl_bad_Q stl_bad_V 1 T (stl_bad_emb true) 1) tt k)
      with (stl_delta (if Req_EM_T (stl_soft stl_bad_Q stl_bad_V 1 T (stl_bad_emb true) 1 tt) 1
                       then 1%nat else 0%nat) k).
    rewrite Hy1.
    destruct (Req_EM_T (e / (1 + e)) 1) as [Heq | _]; [contradiction | reflexivity]. }
  unfold stl_step. rewrite stl_read2, !Hq0.
  unfold stl_delta. simpl. rewrite Hz, exp_0. fold e.
  apply (Rmult_lt_reg_r (e + 1)); [lra |].
  unfold Rdiv. rewrite Rmult_assoc, Rinv_l by lra. lra.
Qed.

(* ---------- encoders that satisfy the hypotheses ---------- *)

(* binary boards: Conf = Cell -> bool, emb x c = 1 or 0 *)
Definition stl_b2r (b : bool) : R := if b then 1 else 0.
Definition stl_rnd (t : R) : bool := if Rle_dec (1 / 2) t then true else false.

Lemma stl_rnd_near (b : bool) (t : R) : Rabs (t - stl_b2r b) < 1 / 2 -> stl_rnd t = b.
Proof.
  intro H. apply Rabs_def2 in H. unfold stl_rnd, stl_b2r in *.
  destruct b; destruct (Rle_dec (1 / 2) t); auto; lra.
Qed.

Section Rounding.

Variables (Cell Nb : Type) (n : nat).
Variables (read : (Cell -> bool) -> Cell -> Nb) (phi : Nb -> R) (idx : Nb -> nat) (dec : nat -> Nb).
Hypothesis idx_le : forall v, (idx v <= n)%nat.
Hypothesis dec_idx : forall v, dec (idx v) = v.
(* the neighbourhood depends on the cell values only *)
Hypothesis read_ext : forall x x', (forall c, x c = x' c) -> forall c, read x c = read x' c.
Variable Fca : (Cell -> bool) -> (Cell -> bool).
Hypothesis Fca_emb : forall x c, stl_b2r (Fca x c) = phi (read x c).

Definition stl_emb2 (x : Cell -> bool) (c : Cell) : R := stl_b2r (x c).

(* query: the one-hot code of the rounded neighbourhood; the board keeps its soft values *)
Definition stl_round_Q (y : Cell -> R) (c : Cell) (k : nat) : R :=
  stl_delta (idx (read (fun c' => stl_rnd (y c')) c)) k.

Theorem stl_round_trajectory_limit :
  forall eps, 0 < eps -> exists T0, 0 < T0 /\
    forall T, 0 < T < T0 -> forall x0 k c,
    Rabs (stl_soft stl_round_Q (fun k => phi (dec k)) n T (stl_emb2 x0) k c
          - stl_b2r (stl_hard Fca x0 k c)) < eps.
Proof.
  intros eps He.
  apply (stl_trajectory_limit (Cell -> bool) Cell Nb n read phi idx dec idx_le dec_idx
           Fca stl_emb2 Fca_emb stl_round_Q); [| | exact He].
  - intros x c k _. unfold stl_round_Q. f_equal. f_equal. apply read_ext.
    intro c'. unfold stl_emb2. destruct (x c'); unfold stl_rnd, stl_b2r;
      destruct (Rle_dec (1 / 2) _); auto; lra.
  - intros eta Heta. exists (1 / 2). split; [lra |].
    intros x y Hy c k _. unfold stl_round_Q.
    assert (Hr : read (fun c' => stl_rnd (y c')) c = read (fun c' => stl_rnd (stl_emb2 x c')) c).
    { apply read_ext. intro c'.
      rewrite (stl_rnd_near (x c') (y c')) by exact (Hy c').
      unfold stl_emb2. rewrite (stl_rnd_near (x c') (stl_b2r (x c'))); [reflexivity |].
      replace (stl_b2r (x c') - stl_b2r (x c')) with 0 by ring. rewrite Rabs_R0. lra. }
    rewrite Hr. replace (_ - _) with 0 by ring. rewrite Rabs_R0. exact Heta.
Qed.

End Rounding.

(* ---------- every elementary rule on Z, multilinear encoder: nothing is rounded ---------- *)


Definition stl_b2n (b : bool) : nat := if b then 1%nat else 0%nat.
Definition stl_e_read (x : Z -> bool) (i : Z) : bool * bool * bool := (x (Z.pred i), x i, x (Z.succ i)).
Definition stl_e_idx (v : bool * bool * bool) : nat :=
  match v with (a, b, c) => (4 * stl_b2n a + 2 * stl_b2n b + stl_b2n c)%nat end.
Definition stl_e_dec (k : nat) : bool * bool * bool := (Nat.testbit k 2, Nat.testbit k 1, Nat.testbit k 0).
Definition stl_e_phi (r : nat) (v : bool * bool * bool) : R := if Nat.testbit r (stl_e_idx v) then 1 else 0.
Definition stl_e_F (r : nat) (x : Z -> bool) (i : Z) : bool := Nat.testbit r (stl_e_idx (stl_e_read x i)).
Definition stl_e_emb (x : Z -> bool) (i : Z) : R := stl_b2r (x i).

(* the multilinear code: lit true t = t, lit false t = 1 - t, one factor per neighbour *)
Definition stl_lit (b : bool) (t : R) : R := if b then t else 1 - t.
Definition stl_ml_Q (y : Z -> R) (i : Z) (k : nat) : R :=
  stl_lit (Nat.testbit k 2) (y (Z.pred i)) * stl_lit (Nat.testbit k 1) (y i)
  * stl_lit (Nat.testbit k 0) (y (Z.succ i)).

Lemma stl_e_idx_le (v : bool * bool * bool) : (stl_e_idx v <= 7)%nat.
Proof. destruct v as [[a b] c]; destruct a, b, c; simpl; lia. Qed.

Lemma stl_e_dec_idx (v : bool * bool * bool) : stl_e_dec (stl_e_idx v) = v.
Proof. destruct v as [[a b] c]; destruct a, b, c; reflexivity. Qed.

Lemma stl_ml_onehot (x : Z -> bool) (i : Z) (k : nat) :
  (k <= 7)%nat -> stl_ml_Q (stl_e_emb x) i k = stl_delta (stl_e_idx (stl_e_read x i)) k.
Proof.
  intro Hk. unfold stl_ml_Q, stl_e_emb, stl_e_read.
  destruct (x (Z.pred i)), (x i), (x (Z.succ i));
  (assert (k = 0 \/ k = 1 \/ k = 2 \/ k = 3 \/ k = 4 \/ k = 5 \/ k = 6 \/ k = 7)%nat as Hc by lia;
   destruct Hc as [-> | [-> | [-> | [-> | [-> | [-> | [-> | ->]]]]]]];
   unfold stl_lit, stl_b2r, stl_delta; simpl; ring).
Qed.

Lemma stl_lit_diff (b : bool) (t t' : R) : Rabs (stl_lit b t - stl_lit b t') = Rabs (t - t').
Proof.
  destruct b; unfold stl_lit; [reflexivity |].
  replace (1 - t - (1 - t')) with (- (t - t')) by ring. apply Rabs_Ropp.
Qed.

Lemma stl_lit_bit (b c : bool) : Rabs (stl_lit b (stl_b2r c)) <= 1.
Proof.
  destruct b, c; unfold stl_lit, stl_b2r;
  [rewrite Rabs_R1 | rewrite Rabs_R0 | replace (1 - 1) with 0 by ring; rewrite Rabs_R0
   | replace (1 - 0) with 1 by ring; rewrite Rabs_R1]; lra.
Qed.

Lemma stl_abs3 (x y z X Y Z : R) :
  Rabs x <= X -> Rabs y <= Y -> Rabs z <= Z -> Rabs (x * y * z) <= X * Y * Z.
Proof.
  intros Hx Hy Hz. rewrite !Rabs_mult.
  pose proof (Rabs_pos x); pose proof (Rabs_pos y); pose proof (Rabs_pos z).
  apply Rmult_le_compat; [apply Rmult_le_pos; assumption | assumption | |  assumption].
  apply Rmult_le_compat; assumption.
Qed.

(* a product of three factors, each within rho <= 1 of a factor bounded by 1, moves by <= 7 rho *)
Lemma stl_prod3_close (a b c a' b' c' rho : R) :
  rho <= 1 -> Rabs (a - a') < rho -> Rabs (b - b') < rho -> Rabs (c - c') < rho ->
  Rabs a' <= 1 -> Rabs b' <= 1 -> Rabs c' <= 1 ->
  Rabs (a * b * c - a' * b' * c') <= 7 * rho.
Proof.
  intros Hr Ha Hb Hc Ha' Hb' Hc'.
  assert (Hb2 : Rabs b <= 2).
  { replace b with (b' + (b - b')) by ring. pose proof (Rabs_triang b' (b - b')). lra. }
  assert (Hc2 : Rabs c <= 2).
  { replace c with (c' + (c - c')) by ring. pose proof (Rabs_triang c' (c - c')). lra. }
  replace (a * b * c - a' * b' * c') with ((a - a') * b * c + (a' * (b - b') * c + a' * b' * (c - c')))
    by ring.
  pose proof (stl_abs3 (a - a') b c rho 2 2 ltac:(lra) Hb2 Hc2).
  pose proof (stl_abs3 a' (b - b') c 1 rho 2 Ha' ltac:(lra) Hc2).
  pose proof (stl_abs3 a' b' (c - c') 1 1 rho Ha' Hb' ltac:(lra)).
  pose proof (Rabs_triang ((a - a') * b * c) (a' * (b - b') * c + a' * b' * (c - c'))).
  pose proof (Rabs_triang (a' * (b - b') * c) (a' * b' * (c - c'))).
  lra.
Qed.

Lemma stl_ml_cont (eta : R) : 0 < eta -> exists rho, 0 < rho /\
  forall x y, (forall c, Rabs (y c - stl_e_emb x c) < rho) ->
  forall c k, (k <= 7)%nat -> Rabs (stl_ml_Q y c k - stl_ml_Q (stl_e_emb x) c k) < eta.
Proof.
  intros He. exists (Rmin 1 (eta / 8)). split.
  { apply Rmin_glb_lt; lra. }
  intros x y Hy c k _.
  set (rho := Rmin 1 (eta / 8)).
  assert (Hr1 : rho <= 1) by apply Rmin_l.
  assert (Hr2 : rho <= eta / 8) by apply Rmin_r.
  assert (Hrp : 0 < rho) by (apply Rmin_glb_lt; lra).
  unfold stl_ml_Q, stl_e_emb.
  assert (H7 : 7 * rho < eta) by lra.
  eapply Rle_lt_trans; [| exact H7].
  apply stl_prod3_close; [exact Hr1 | | | | apply stl_lit_bit | apply stl_lit_bit | apply stl_lit_bit];
    rewrite stl_lit_diff; apply Hy.
Qed.

(* every elementary rule r, real boards throughout, with the multilinear query *)
Theorem stl_ml_trajectory_limit (r : nat) :
  forall eps, 0 < eps -> exists T0, 0 < T0 /\
    forall T, 0 < T < T0 -> forall x0 k i,
    Rabs (stl_soft stl_ml_Q (fun k => stl_e_phi r (stl_e_dec k)) 7 T (stl_e_emb x0) k i
          - stl_b2r (stl_hard (stl_e_F r) x0 k i)) < eps.
Proof.
  intros eps He.
  apply (stl_trajectory_limit (Z -> bool) Z (bool * bool * bool) 7 stl_e_read (stl_e_phi r)
           stl_e_idx stl_e_dec stl_e_idx_le stl_e_dec_idx (stl_e_F r) stl_e_emb); [| | | exact He].
  - intros x i. unfold stl_e_emb, stl_e_F, stl_e_phi, stl_b2r. reflexivity.
  - exact stl_ml_onehot.
  - exact stl_ml_cont.
Qed.
