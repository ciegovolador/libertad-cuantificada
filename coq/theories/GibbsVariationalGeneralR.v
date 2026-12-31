(**********************************************************************)
(* GibbsVariationalGeneralR.v                                         *)
(*                                                                    *)
(* THE GIBBS VARIATIONAL PRINCIPLE OVER R = n+1 REGIONS. With         *)
(* valences a_i, energies -a_i and temperature T > 0, let             *)
(*     w_i = exp(a_i/T) / Z,     Z = sum_i exp(a_i/T),                *)
(*     F[q] = sum_i q_i (-a_i) + T sum_i q_i ln q_i                   *)
(* (expected energy minus T times the entropy). For every q on the    *)
(* simplex, boundary included (here ln 0 = 0, so 0 ln 0 = 0):         *)
(*  - F[q] = T KL(q || w) - T ln Z            (gv_F_identity)         *)
(*  - F[w] = -T ln Z, the minimum value       (gv_min_value)          *)
(*  - F[q] - F[w] = T KL(q || w)              (gv_decomposition)      *)
(*  - KL(q || w) >= 0                         (gv_KL_nonneg)          *)
(*  - KL(q || w) = 0 only at q = w            (gv_KL_zero_iff)        *)
(*  - so w is the unique minimiser of F       (gv_unique_minimiser)   *)
(*                                                                    *)
(* The two-point file proved KL >= 0 for R = 2 only. The new piece is *)
(* the strict tangent bound ln y < y - 1 for y <> 1, by the mean      *)
(* value theorem on ln (gv_ln_lt_sub1), which gives the uniqueness;   *)
(* a boundary point q_i = 0 leaves a gap w_i > 0, so it is never a    *)
(* minimiser. Finite sums by induction; no measure theory.            *)
(*                                                                    *)
(* 21 Qed, 0 Admitted; coqc and ./coq/check.sh exit 0.              *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.GibbsVariationalKL.
Open Scope R_scope.

(* ---------- finite sums: positivity, and a zero sum of non-negative terms ---------- *)

Lemma gv_sum_pos (f : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> 0 < f i) -> 0 < sum_f_R0 f n.
Proof.
  induction n as [| n IH]; intro H; simpl.
  - apply H. lia.
  - assert (0 < sum_f_R0 f n) by (apply IH; intros i Hi; apply H; lia).
    assert (0 < f (S n)) by (apply H; lia). lra.
Qed.

Lemma gv_sum_nonneg (f : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f n.
Proof.
  induction n as [| n IH]; intro H; simpl.
  - apply H. lia.
  - assert (0 <= sum_f_R0 f n) by (apply IH; intros i Hi; apply H; lia).
    assert (0 <= f (S n)) by (apply H; lia). lra.
Qed.

Lemma gv_sum_zero (f : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> 0 <= f i) -> sum_f_R0 f n = 0 ->
  forall i, (i <= n)%nat -> f i = 0.
Proof.
  induction n as [| n IH]; intros H Hz i Hi; simpl in Hz.
  - assert (i = O) by lia. subst. exact Hz.
  - assert (Hs : 0 <= sum_f_R0 f n) by (apply gv_sum_nonneg; intros j Hj; apply H; lia).
    assert (Hl : 0 <= f (S n)) by (apply H; lia).
    destruct (Nat.eq_dec i (S n)) as [E | E].
    + subst. lra.
    + apply IH; [intros j Hj; apply H; lia | lra | lia].
Qed.

Lemma gv_sum_ext (f g : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> f i = g i) -> sum_f_R0 f n = sum_f_R0 g n.
Proof.
  induction n as [| n IH]; intro H; simpl.
  - apply H. lia.
  - rewrite IH by (intros i Hi; apply H; lia). rewrite (H (S n)) by lia. reflexivity.
Qed.

Lemma gv_sum_add (f g : nat -> R) (n : nat) :
  sum_f_R0 (fun i => f i + g i) n = sum_f_R0 f n + sum_f_R0 g n.
Proof. induction n as [| n IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma gv_sum_scal (c : R) (f : nat -> R) (n : nat) :
  sum_f_R0 (fun i => c * f i) n = c * sum_f_R0 f n.
Proof. induction n as [| n IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma gv_sum_sub (f g : nat -> R) (n : nat) :
  sum_f_R0 (fun i => f i - g i) n = sum_f_R0 f n - sum_f_R0 g n.
Proof. induction n as [| n IH]; simpl; [ring | rewrite IH; ring]. Qed.

(* ---------- the strict tangent inequality ---------- *)

Lemma gv_ln_lt_sub1 (y : R) : 0 < y -> y <> 1 -> ln y < y - 1.
Proof.
  intros Hy Hne.
  destruct (Rtotal_order y 1) as [Hlt | [Heq | Hgt]].
  - destruct (MVT_cor2 ln Rinv y 1 Hlt) as [c [Hc Hint]].
    { intros c Hc. apply derivable_pt_lim_ln. lra. }
    assert (Hinv : 1 < / c).
    { rewrite <- Rinv_1. apply Rinv_lt_contravar; [nra | lra]. }
    rewrite ln_1 in Hc.
    assert (/ c * (1 - y) > 1 * (1 - y)) by (apply Rmult_lt_compat_r; lra). lra.
  - contradiction.
  - destruct (MVT_cor2 ln Rinv 1 y Hgt) as [c [Hc Hint]].
    { intros c Hc. apply derivable_pt_lim_ln. lra. }
    assert (Hinv : / c < 1).
    { rewrite <- Rinv_1. apply Rinv_lt_contravar; [nra | lra]. }
    rewrite ln_1 in Hc.
    assert (/ c * (y - 1) < 1 * (y - 1)) by (apply Rmult_lt_compat_r; lra). lra.
Qed.

Lemma gv_term_lt (x y : R) : 0 < x -> 0 < y -> x <> y -> y * (ln x - ln y) < x - y.
Proof.
  intros Hx Hy Hne.
  assert (Hiy : 0 < / y) by (apply Rinv_0_lt_compat; exact Hy).
  assert (Hxy : 0 < x / y) by (unfold Rdiv; apply Rmult_lt_0_compat; [exact Hx | exact Hiy]).
  assert (E : ln x - ln y = ln (x / y)).
  { unfold Rdiv. rewrite (ln_mult x (/ y) Hx Hiy). rewrite (ln_Rinv y Hy). ring. }
  rewrite E.
  assert (Hn1 : x / y <> 1).
  { intro H1. apply Hne. assert (x = x / y * y) by (field; lra). rewrite H1 in H. lra. }
  pose proof (gv_ln_lt_sub1 (x / y) Hxy Hn1) as L.
  assert (M : y * ln (x / y) < y * (x / y - 1)) by (apply Rmult_lt_compat_l; [exact Hy | exact L]).
  assert (F : y * (x / y - 1) = x - y) by (field; lra).
  lra.
Qed.

(* ---------- the variational problem over R = n+1 regions ---------- *)

(* the termwise gap q (ln q - ln w) - (q - w) is >= 0 on the whole simplex, boundary included
   (ln 0 = 0 here, so the q = 0 term is the usual 0 ln 0 = 0), and > 0 at q = 0 *)
Lemma gv_gap_nonneg (qi wi : R) : 0 <= qi -> 0 < wi -> 0 <= qi * (ln qi - ln wi) - (qi - wi).
Proof.
  intros Hq Hw. destruct (Req_dec qi 0) as [Z | NZ].
  - subst. lra.
  - pose proof (gibbs_term_le wi qi Hw ltac:(lra)). lra.
Qed.

Section GibbsGeneral.

Variable n : nat.
Variable a : nat -> R.          (* valences; the energy of region i is - a i *)
Variable T : R.
Hypothesis HT : 0 < T.

Definition gv_Z : R := sum_f_R0 (fun i => exp (a i / T)) n.
Definition gv_w (i : nat) : R := exp (a i / T) / gv_Z.

(* expected energy minus T times the entropy *)
Definition gv_F (q : nat -> R) : R :=
  sum_f_R0 (fun i => q i * (- a i) + T * (q i * ln (q i))) n.
Definition gv_KL (q : nat -> R) : R :=
  sum_f_R0 (fun i => q i * (ln (q i) - ln (gv_w i))) n.

Lemma gv_Z_pos : 0 < gv_Z.
Proof. unfold gv_Z. apply gv_sum_pos. intros i _. apply exp_pos. Qed.

Lemma gv_w_pos (i : nat) : 0 < gv_w i.
Proof.
  unfold gv_w, Rdiv. apply Rmult_lt_0_compat; [apply exp_pos | apply Rinv_0_lt_compat, gv_Z_pos].
Qed.

Lemma gv_w_sum : sum_f_R0 gv_w n = 1.
Proof.
  pose proof gv_Z_pos as HZ.
  replace (sum_f_R0 gv_w n) with (sum_f_R0 (fun i => / gv_Z * exp (a i / T)) n)
    by (apply gv_sum_ext; intros i _; unfold gv_w, Rdiv; ring).
  rewrite gv_sum_scal. fold gv_Z. field. lra.
Qed.

Lemma gv_ln_w (i : nat) : ln (gv_w i) = a i / T - ln gv_Z.
Proof.
  pose proof gv_Z_pos as HZ. unfold gv_w, Rdiv.
  rewrite ln_mult by (try apply exp_pos; apply Rinv_0_lt_compat; lra).
  rewrite ln_exp, ln_Rinv by lra. ring.
Qed.

(* the identity: F[q] = T KL(q || w) - T ln Z for every q summing to 1 *)
Lemma gv_F_identity (q : nat -> R) :
  sum_f_R0 q n = 1 -> gv_F q = T * gv_KL q - T * ln gv_Z.
Proof.
  intro Hs. unfold gv_KL.
  rewrite <- gv_sum_scal.
  replace (sum_f_R0 (fun i => T * (q i * (ln (q i) - ln (gv_w i)))) n)
    with (sum_f_R0 (fun i => (q i * (- a i) + T * (q i * ln (q i))) + (T * ln gv_Z) * q i) n).
  - rewrite gv_sum_add, gv_sum_scal, Hs. unfold gv_F. ring.
  - apply gv_sum_ext. intros i _. rewrite gv_ln_w. field. lra.
Qed.

Lemma gv_KL_self : gv_KL gv_w = 0.
Proof.
  unfold gv_KL. rewrite (gv_sum_ext _ (fun _ => 0)) by (intros i _; ring).
  clear. induction n as [| k IH]; simpl; [ring | rewrite IH; ring].
Qed.

(* (2) the minimum value is the thermodynamic free energy *)
Theorem gv_min_value : gv_F gv_w = - T * ln gv_Z.
Proof. rewrite (gv_F_identity gv_w gv_w_sum), gv_KL_self. ring. Qed.

(* (3) the decomposition *)
Theorem gv_decomposition (q : nat -> R) :
  sum_f_R0 q n = 1 -> gv_F q - gv_F gv_w = T * gv_KL q.
Proof. intro Hs. rewrite (gv_F_identity q Hs), gv_min_value. ring. Qed.

(* Gibbs' inequality for R regions *)
Theorem gv_KL_nonneg (q : nat -> R) :
  (forall i, (i <= n)%nat -> 0 <= q i) -> sum_f_R0 q n = 1 -> 0 <= gv_KL q.
Proof.
  intros Hq Hs.
  assert (Hd : 0 <= sum_f_R0 (fun i => q i * (ln (q i) - ln (gv_w i)) - (q i - gv_w i)) n).
  { apply gv_sum_nonneg. intros i Hi. apply gv_gap_nonneg; [exact (Hq i Hi) | apply gv_w_pos]. }
  rewrite gv_sum_sub, gv_sum_sub, Hs, gv_w_sum in Hd. unfold gv_KL. lra.
Qed.

(* equality only at the softmax *)
Theorem gv_KL_zero_iff (q : nat -> R) :
  (forall i, (i <= n)%nat -> 0 <= q i) -> sum_f_R0 q n = 1 ->
  gv_KL q = 0 -> forall i, (i <= n)%nat -> q i = gv_w i.
Proof.
  intros Hq Hs H0.
  set (d := fun i => q i * (ln (q i) - ln (gv_w i)) - (q i - gv_w i)).
  assert (Hdn : forall i, (i <= n)%nat -> 0 <= d i).
  { intros i Hi. unfold d. apply gv_gap_nonneg; [exact (Hq i Hi) | apply gv_w_pos]. }
  assert (Hsum : sum_f_R0 d n = 0).
  { unfold d. rewrite gv_sum_sub, gv_sum_sub, Hs, gv_w_sum. unfold gv_KL in H0. lra. }
  intros i Hi. pose proof (gv_sum_zero d n Hdn Hsum i Hi) as Hdi. unfold d in Hdi.
  destruct (Req_dec (q i) (gv_w i)) as [E | E]; [exact E|].
  exfalso. destruct (Req_dec (q i) 0) as [Z | NZ].
  - rewrite Z in Hdi. pose proof (gv_w_pos i). lra.
  - assert (Hpos : 0 < q i) by (pose proof (Hq i Hi); lra).
    pose proof (gv_term_lt (gv_w i) (q i) (gv_w_pos i) Hpos (fun h => E (eq_sym h))). lra.
Qed.

(* (1) the softmax is the unique minimiser of F over the interior of the simplex *)
Theorem gv_unique_minimiser (q : nat -> R) :
  (forall i, (i <= n)%nat -> 0 <= q i) -> sum_f_R0 q n = 1 ->
  gv_F gv_w <= gv_F q /\ (gv_F q = gv_F gv_w -> forall i, (i <= n)%nat -> q i = gv_w i).
Proof.
  intros Hq Hs. pose proof (gv_decomposition q Hs) as D. pose proof (gv_KL_nonneg q Hq Hs) as K.
  split.
  - assert (0 <= T * gv_KL q) by (apply Rmult_le_pos; lra). lra.
  - intro E. apply (gv_KL_zero_iff q Hq Hs).
    assert (T * gv_KL q = 0) by lra.
    destruct (Rmult_integral _ _ H) as [HT0 | HK]; [lra | exact HK].
Qed.

End GibbsGeneral.
