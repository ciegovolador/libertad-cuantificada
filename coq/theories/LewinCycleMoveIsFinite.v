(* ==================================================================== *)
(* LewinCycleMoveIsFinite.v                                             *)
(*                                                                      *)
(* UNFREEZE, MOVE, REFREEZE on a two-timescale iteration.               *)
(*                                                                      *)
(* Fast state p_k in R^(n+1), rules theta_k in R^(m+1), Euclidean norm. *)
(*   theta_(k+1) = theta_k + eps * g(theta_k, p_k)      (slow step)     *)
(*   p_(k+1)     = f(theta_k, p_k)                      (fast step)     *)
(* pstar(theta) is the fast equilibrium of the rules theta, and         *)
(* d_k := |p_k - pstar(theta_k)| is the distance to the equilibrium of  *)
(* the current rules; s_k := |theta_(k+1) - theta_k| is the rule step.  *)
(*                                                                      *)
(* THE TWO FACTS (Section Recursion, on sequences d, s : nat -> R):     *)
(*  lewin_slow_frozen_at_equilibrium   s_k <= eps L d_k                 *)
(*     the slow field vanishes at the fast equilibrium and is           *)
(*     L-Lipschitz in the fast state;                                   *)
(*  lewin_fast_contraction_tracks      d_(k+1) <= rho d_k + Ls s_k      *)
(*     with rules frozen the fast map contracts at rate rho, and the    *)
(*     equilibrium moves Ls-Lipschitz with the rules.                   *)
(* Section Iteration DERIVES both from seven primitive hypotheses on    *)
(* g, f, pstar (lewin_step_bound, lewin_tracking_bound), by the         *)
(* triangle inequality and the scaling of the norm.                     *)
(*                                                                      *)
(* RESULTS, with q := rho + eps L Ls:                                   *)
(*  lewin_refreeze_geometric / lewin_refreeze_is_geometric              *)
(*     d_k <= q^k d_0                     (refreeze: geometric)         *)
(*  lewin_move_total_finite / lewin_move_is_finite   (q < 1)            *)
(*     sum_(k<=N) s_k <= eps L d_0 / (1 - q)  for every N   (move:      *)
(*     finite total rule displacement)                                  *)
(*  lewin_move_tail_finite / lewin_move_cauchy       (q < 1)            *)
(*     |theta_(N+j+1) - theta_N| <= eps L d_0 / (1 - q) * q^N           *)
(*  lewin_rules_converge                             (q < 1)            *)
(*     every coordinate of theta_k has a limit (Cauchy + R_complete)    *)
(*  lewin_no_push_no_move / lewin_no_push_rules_stay (no q < 1 needed)  *)
(*     d_0 = 0  ==>  theta_k = theta_0 for every k: started at the      *)
(*     fast equilibrium, the rules never move. Movement needs a push.   *)
(*                                                                      *)
(* THE MOVE IS NOT VACUOUS (Section Witness, one dimension):            *)
(*   theta' = theta + (1/2)(p - theta),  p' = theta + (1/4)(p - theta), *)
(*   pstar(theta) = theta; eps = 1/2, L = 1, rho = 1/4, Ls = 1, q = 3/4.*)
(*   All seven hypotheses hold (lewin_witness_move_is_finite), the      *)
(*   first rule step is EXACTLY eps L d_0 (lewin_witness_first_step_    *)
(*   exact), and p_0 <> theta_0 moves the rules (lewin_witness_rules_   *)
(*   move). So the bound s_0 <= eps L d_0 is attained.                  *)
(*                                                                      *)
(* SCOPE. The fast contraction rho < 1 and the Lipschitz constants are  *)
(* hypotheses, uniform in the rules; this file does not decide where    *)
(* they hold. Given them, the conclusions above are unconditional.      *)
(*                                                                      *)
(* 33 Qed, 0 Admitted, 0 Axiom.                                        *)
(* ==================================================================== *)

Require Import Reals Lra Lia Compare_dec.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Open Scope R_scope.

(* ---- small vector helpers ---- *)

Lemma lewin_nrm_ext (k : nat) (x y : nat -> R) :
  (forall i, (i <= k)%nat -> x i = y i) -> nrm k x = nrm k y.
Proof.
intro H. unfold nrm, nsq, dotp. f_equal. apply sum_f_R0_ext.
intros i Hi. rewrite (H i Hi). reflexivity.
Qed.

Lemma lewin_nrm_scal (k : nat) (c : R) (x : nat -> R) :
  0 <= c -> nrm k (fun i => c * x i) = c * nrm k x.
Proof.
intro Hc. unfold nrm.
assert (Hq : nsq k (fun i => c * x i) = (c * c) * nsq k x).
{ unfold nsq, dotp. rewrite <- sum_f_R0_scal. apply sum_f_R0_ext.
  intros i _. ring. }
rewrite Hq. rewrite sqrt_mult.
- rewrite sqrt_square by exact Hc. reflexivity.
- apply Rmult_le_pos; exact Hc.
- apply nsq_nonneg.
Qed.

Lemma lewin_geom_sum (q : R) (k : nat) :
  0 <= q -> q < 1 -> sum_f_R0 (fun j => q ^ j) k <= 1 / (1 - q).
Proof.
intros H0 H1.
rewrite tech3 by lra.
assert (0 <= q ^ S k) by (apply pow_le; exact H0).
unfold Rdiv. apply Rmult_le_compat_r.
- apply Rlt_le, Rinv_0_lt_compat; lra.
- lra.
Qed.

Lemma lewin_sum_scal_r (c : R) (f : nat -> R) (k : nat) :
  sum_f_R0 (fun j => c * f j) k = c * sum_f_R0 f k.
Proof. induction k as [|k IH]; simpl; [ring | rewrite IH; ring]. Qed.

Section LewinCycle.

Variables rho eps L Ls : R.
Hypothesis lewin_rho_nonneg : 0 <= rho.
Hypothesis lewin_eps_nonneg : 0 <= eps.
Hypothesis lewin_L_nonneg : 0 <= L.
Hypothesis lewin_Ls_nonneg : 0 <= Ls.

Definition lewin_q : R := rho + eps * L * Ls.

Hypothesis lewin_small_coupling : lewin_q < 1.

Lemma lewin_q_nonneg : 0 <= lewin_q.
Proof.
unfold lewin_q.
assert (0 <= eps * L) by (apply Rmult_le_pos; assumption).
assert (0 <= eps * L * Ls) by (apply Rmult_le_pos; assumption).
lra.
Qed.

(* ================================================================== *)
(* The recursion: two facts on two nonnegative sequences.               *)
(* ================================================================== *)

Section Recursion.

Variables d s : nat -> R.
Hypothesis lewin_dist_nonneg : forall k, 0 <= d k.
Hypothesis lewin_step_nonneg : forall k, 0 <= s k.
Hypothesis lewin_slow_frozen_at_equilibrium : forall k, s k <= eps * L * d k.
Hypothesis lewin_fast_contraction_tracks : forall k, d (S k) <= rho * d k + Ls * s k.

Lemma lewin_refreeze_step (k : nat) : d (S k) <= lewin_q * d k.
Proof.
assert (H1 := lewin_fast_contraction_tracks k).
assert (H2 := lewin_slow_frozen_at_equilibrium k).
assert (H3 : Ls * s k <= Ls * (eps * L * d k))
  by (apply Rmult_le_compat_l; assumption).
unfold lewin_q. lra.
Qed.

Theorem lewin_refreeze_geometric (k : nat) : d k <= lewin_q ^ k * d 0%nat.
Proof.
induction k as [|k IH].
- simpl. lra.
- apply Rle_trans with (lewin_q * d k).
  + apply lewin_refreeze_step.
  + simpl. rewrite Rmult_assoc.
    apply Rmult_le_compat_l; [apply lewin_q_nonneg | exact IH].
Qed.

Theorem lewin_move_step_geometric (k : nat) :
  s k <= eps * L * d 0%nat * lewin_q ^ k.
Proof.
apply Rle_trans with (eps * L * d k).
- apply lewin_slow_frozen_at_equilibrium.
- assert (0 <= eps * L) by (apply Rmult_le_pos; assumption).
  assert (Hg := lewin_refreeze_geometric k).
  assert (eps * L * d k <= eps * L * (lewin_q ^ k * d 0%nat))
    by (apply Rmult_le_compat_l; assumption).
  lra.
Qed.

Theorem lewin_move_tail_finite (N m : nat) :
  sum_f_R0 (fun j => s (N + j)%nat) m
  <= eps * L * d 0%nat / (1 - lewin_q) * lewin_q ^ N.
Proof.
assert (Hq0 := lewin_q_nonneg).
assert (HB : 0 <= eps * L * d 0%nat).
{ apply Rmult_le_pos; [apply Rmult_le_pos; assumption | apply lewin_dist_nonneg]. }
apply Rle_trans with
  (sum_f_R0 (fun j => (eps * L * d 0%nat * lewin_q ^ N) * lewin_q ^ j) m).
- apply sum_Rle. intros j _.
  apply Rle_trans with (eps * L * d 0%nat * lewin_q ^ (N + j)).
  + apply lewin_move_step_geometric.
  + rewrite pow_add. right. ring.
- rewrite lewin_sum_scal_r.
  assert (HG := lewin_geom_sum lewin_q m Hq0 lewin_small_coupling).
  assert (HBN : 0 <= eps * L * d 0%nat * lewin_q ^ N)
    by (apply Rmult_le_pos; [exact HB | apply pow_le; exact Hq0]).
  apply Rle_trans with (eps * L * d 0%nat * lewin_q ^ N * (1 / (1 - lewin_q))).
  + apply Rmult_le_compat_l; assumption.
  + right. field. lra.
Qed.

Theorem lewin_move_total_finite (N : nat) :
  sum_f_R0 s N <= eps * L * d 0%nat / (1 - lewin_q).
Proof.
assert (H := lewin_move_tail_finite 0 N).
simpl in H. rewrite Rmult_1_r in H.
apply Rle_trans with (sum_f_R0 (fun j => s (0 + j)%nat) N).
- right. apply sum_f_R0_ext. intros i _. reflexivity.
- exact H.
Qed.

Theorem lewin_no_push_no_move :
  d 0%nat = 0 -> forall k, d k = 0 /\ s k = 0.
Proof.
intros H0 k.
assert (Hd : d k = 0).
{ assert (Hg := lewin_refreeze_geometric k). rewrite H0, Rmult_0_r in Hg.
  assert (Hn := lewin_dist_nonneg k). lra. }
split; [exact Hd |].
assert (Hs := lewin_slow_frozen_at_equilibrium k). rewrite Hd, Rmult_0_r in Hs.
assert (Hn := lewin_step_nonneg k). lra.
Qed.

End Recursion.

(* ================================================================== *)
(* The two-timescale iteration in R^(m+1) x R^(n+1).                    *)
(* ================================================================== *)

Section Iteration.

Variables m n : nat.
Variable g : (nat -> R) -> (nat -> R) -> (nat -> R).
Variable f : (nat -> R) -> (nat -> R) -> (nat -> R).
Variable pstar : (nat -> R) -> (nat -> R).
Variables theta p : nat -> nat -> R.

Hypothesis lewin_slow_update :
  forall k i, theta (S k) i = theta k i + eps * g (theta k) (p k) i.
Hypothesis lewin_fast_update :
  forall k i, p (S k) i = f (theta k) (p k) i.
Hypothesis lewin_slow_vanishes_at_equilibrium :
  forall th i, (i <= m)%nat -> g th (pstar th) i = 0.
Hypothesis lewin_slow_lipschitz_in_state :
  forall th x y, nrm m (vsub (g th x) (g th y)) <= L * nrm n (vsub x y).
Hypothesis lewin_equilibrium_is_fixed :
  forall th i, (i <= n)%nat -> f th (pstar th) i = pstar th i.
Hypothesis lewin_fast_contracts :
  forall th x y, nrm n (vsub (f th x) (f th y)) <= rho * nrm n (vsub x y).
Hypothesis lewin_equilibrium_lipschitz_in_rules :
  forall th th', nrm n (vsub (pstar th) (pstar th')) <= Ls * nrm m (vsub th th').

Definition lewin_d (k : nat) : R := nrm n (vsub (p k) (pstar (theta k))).
Definition lewin_s (k : nat) : R := nrm m (vsub (theta (S k)) (theta k)).

Lemma lewin_d_nonneg (k : nat) : 0 <= lewin_d k.
Proof. apply nrm_nonneg. Qed.

Lemma lewin_s_nonneg (k : nat) : 0 <= lewin_s k.
Proof. apply nrm_nonneg. Qed.

Lemma lewin_step_bound (k : nat) : lewin_s k <= eps * L * lewin_d k.
Proof.
unfold lewin_s, lewin_d.
assert (He : nrm m (vsub (theta (S k)) (theta k))
             = nrm m (fun i => eps * g (theta k) (p k) i)).
{ apply lewin_nrm_ext. intros i _. unfold vsub. rewrite lewin_slow_update. ring. }
rewrite He, lewin_nrm_scal by exact lewin_eps_nonneg.
assert (Hz : nrm m (g (theta k) (p k))
             = nrm m (vsub (g (theta k) (p k)) (g (theta k) (pstar (theta k))))).
{ apply lewin_nrm_ext. intros i Hi. unfold vsub.
  rewrite (lewin_slow_vanishes_at_equilibrium (theta k) i Hi). ring. }
rewrite Hz.
assert (Hl := lewin_slow_lipschitz_in_state (theta k) (p k) (pstar (theta k))).
assert (eps * nrm m (vsub (g (theta k) (p k)) (g (theta k) (pstar (theta k))))
        <= eps * (L * nrm n (vsub (p k) (pstar (theta k)))))
  by (apply Rmult_le_compat_l; assumption).
lra.
Qed.

Lemma lewin_tracking_bound (k : nat) :
  lewin_d (S k) <= rho * lewin_d k + Ls * lewin_s k.
Proof.
unfold lewin_d, lewin_s.
assert (Ht := nrm_triangle3 n (p (S k)) (pstar (theta k)) (pstar (theta (S k)))).
assert (Hf : nrm n (vsub (p (S k)) (pstar (theta k)))
             = nrm n (vsub (f (theta k) (p k)) (f (theta k) (pstar (theta k))))).
{ apply lewin_nrm_ext. intros i Hi. unfold vsub.
  rewrite lewin_fast_update, (lewin_equilibrium_is_fixed (theta k) i Hi). reflexivity. }
assert (Hc := lewin_fast_contracts (theta k) (p k) (pstar (theta k))).
assert (He := lewin_equilibrium_lipschitz_in_rules (theta (S k)) (theta k)).
rewrite (nrm_vsub_sym n (pstar (theta k)) (pstar (theta (S k)))) in Ht.
lra.
Qed.

Theorem lewin_move_is_finite (N : nat) :
  sum_f_R0 lewin_s N <= eps * L * lewin_d 0%nat / (1 - lewin_q).
Proof.
apply lewin_move_total_finite; first [exact lewin_small_coupling | exact lewin_d_nonneg | exact lewin_s_nonneg | exact lewin_step_bound | exact lewin_tracking_bound].
Qed.

Theorem lewin_refreeze_is_geometric (k : nat) :
  lewin_d k <= lewin_q ^ k * lewin_d 0%nat.
Proof.
apply lewin_refreeze_geometric with (s := lewin_s); first [exact lewin_small_coupling | exact lewin_d_nonneg | exact lewin_s_nonneg | exact lewin_step_bound | exact lewin_tracking_bound].
Qed.

Lemma lewin_displacement_le_steps (N j : nat) :
  nrm m (vsub (theta (S (N + j))) (theta N)) <= sum_f_R0 (fun i => lewin_s (N + i)%nat) j.
Proof.
induction j as [|j IH].
- cbn [sum_f_R0]. rewrite !Nat.add_0_r. right. reflexivity.
- assert (Ht := nrm_triangle3 m (theta (S (N + S j))) (theta (N + S j)) (theta N)).
  replace (S (N + j)) with (N + S j)%nat in IH by lia.
  change (sum_f_R0 (fun i => lewin_s (N + i)%nat) (S j))
    with (sum_f_R0 (fun i => lewin_s (N + i)%nat) j + lewin_s (N + S j)%nat).
  change (nrm m (vsub (theta (S (N + S j))) (theta (N + S j)))) with (lewin_s (N + S j)%nat) in Ht.
  lra.
Qed.

Theorem lewin_move_cauchy (N j : nat) :
  nrm m (vsub (theta (S (N + j))) (theta N))
  <= eps * L * lewin_d 0%nat / (1 - lewin_q) * lewin_q ^ N.
Proof.
apply Rle_trans with (sum_f_R0 (fun i => lewin_s (N + i)%nat) j).
- apply lewin_displacement_le_steps.
- apply lewin_move_tail_finite; first [exact lewin_small_coupling | exact lewin_d_nonneg | exact lewin_s_nonneg | exact lewin_step_bound | exact lewin_tracking_bound].
Qed.

Theorem lewin_rules_converge (i : nat) :
  (i <= m)%nat -> exists l, Un_cv (fun k => theta k i) l.
Proof.
intro Hi.
cut (Cauchy_crit (fun k => theta k i)).
{ intro Hc. destruct (R_complete _ Hc) as [l Hl]. exists l. exact Hl. }
set (B := eps * L * lewin_d 0%nat / (1 - lewin_q)).
assert (Hq0 := lewin_q_nonneg).
assert (HB : 0 <= B).
{ unfold B. unfold Rdiv. apply Rmult_le_pos.
  - apply Rmult_le_pos; [apply Rmult_le_pos; assumption | apply lewin_d_nonneg].
  - apply Rlt_le, Rinv_0_lt_compat. lra. }
assert (Hgap : forall a b, (a < b)%nat ->
          Rabs (theta b i - theta a i) <= B * lewin_q ^ a).
{ intros a b Hab.
  assert (Hb : b = S (a + (b - a - 1))) by lia.
  apply Rle_trans with (nrm m (vsub (theta b) (theta a))).
  - apply abs_coord_le_nrm. exact Hi.
  - rewrite Hb. apply lewin_move_cauchy. }
intros e He.
assert (HBe : 0 < e / (B + 1)) by (apply Rdiv_lt_0_compat; lra).
assert (Hqa : Rabs lewin_q < 1) by (rewrite Rabs_right; lra).
destruct (pow_lt_1_zero lewin_q Hqa (e / (B + 1)) HBe) as [N HN].
exists N. intros a b Ha Hb'. unfold R_dist.
assert (Hsmall : forall c, (c >= N)%nat -> B * lewin_q ^ c < e).
{ intros c Hc.
  assert (H1 := HN c Hc).
  assert (Hpc : 0 <= lewin_q ^ c) by (apply pow_le; exact Hq0).
  rewrite Rabs_right in H1 by lra.
  assert (H2 : (B + 1) * lewin_q ^ c < (B + 1) * (e / (B + 1)))
    by (apply Rmult_lt_compat_l; lra).
  assert (H3 : (B + 1) * (e / (B + 1)) = e) by (field; lra).
  assert (H4 : B * lewin_q ^ c <= (B + 1) * lewin_q ^ c) by nra.
  lra. }
destruct (lt_eq_lt_dec a b) as [[Hlt | Heq] | Hgt].
- rewrite Rabs_minus_sym.
  apply Rle_lt_trans with (B * lewin_q ^ a); [apply Hgap; exact Hlt | apply Hsmall; exact Ha].
- subst. unfold Rminus. rewrite Rplus_opp_r, Rabs_R0. lra.
- apply Rle_lt_trans with (B * lewin_q ^ b); [apply Hgap; exact Hgt | apply Hsmall; exact Hb'].
Qed.

Theorem lewin_no_push_rules_stay :
  lewin_d 0%nat = 0 -> forall k i, (i <= m)%nat -> theta k i = theta 0%nat i.
Proof.
intros H0 k i Hi.
assert (Hstay : forall k, lewin_s k = 0).
{ intro k0. apply (lewin_no_push_no_move lewin_d lewin_s); try exact H0; first [exact lewin_small_coupling | exact lewin_d_nonneg | exact lewin_s_nonneg | exact lewin_step_bound | exact lewin_tracking_bound]. }
induction k as [|k IH].
- reflexivity.
- rewrite <- IH.
  assert (Ha := abs_coord_le_nrm m (theta (S k)) (theta k) i Hi).
  fold (lewin_s k) in Ha. rewrite Hstay in Ha.
  assert (Hz := Rabs_pos (theta (S k) i - theta k i)).
  destruct (Req_dec (theta (S k) i - theta k i) 0) as [Hz0 | Hnz].
  + lra.
  + assert (Hp := Rabs_pos_lt _ Hnz). lra.
Qed.

End Iteration.

End LewinCycle.

(* ================================================================== *)
(* Witness in one dimension: the move is not vacuous.                   *)
(* ================================================================== *)

Fixpoint lewin_wstate (t0 p0 : R) (k : nat) : R * R :=
  match k with
  | O => (t0, p0)
  | S k' =>
      let tp := lewin_wstate t0 p0 k' in
      (fst tp + (1 / 2) * (snd tp - fst tp), fst tp + (1 / 4) * (snd tp - fst tp))
  end.

Definition lewin_wtheta (t0 p0 : R) (k : nat) : nat -> R := fun _ => fst (lewin_wstate t0 p0 k).
Definition lewin_wp (t0 p0 : R) (k : nat) : nat -> R := fun _ => snd (lewin_wstate t0 p0 k).
Definition lewin_wg (th x : nat -> R) : nat -> R := fun _ => x 0%nat - th 0%nat.
Definition lewin_wf (th x : nat -> R) : nat -> R :=
  fun _ => th 0%nat + (1 / 4) * (x 0%nat - th 0%nat).
Definition lewin_wpstar (th : nat -> R) : nat -> R := th.

Lemma lewin_wnrm (x y : nat -> R) : nrm 0 (vsub x y) = Rabs (x 0%nat - y 0%nat).
Proof.
unfold nrm, nsq, dotp, vsub. simpl.
rewrite <- sqrt_Rsqr_abs. unfold Rsqr. reflexivity.
Qed.

Lemma lewin_w_coupling : lewin_q (1 / 4) (1 / 2) 1 1 < 1.
Proof. unfold lewin_q. lra. Qed.

Section Witness.

Variables t0 p0 : R.

Lemma lewin_w_slow_update : forall k i,
  lewin_wtheta t0 p0 (S k) i
  = lewin_wtheta t0 p0 k i + (1 / 2) * lewin_wg (lewin_wtheta t0 p0 k) (lewin_wp t0 p0 k) i.
Proof. intros k i. unfold lewin_wtheta, lewin_wp, lewin_wg. simpl. reflexivity. Qed.

Lemma lewin_w_fast_update : forall k i,
  lewin_wp t0 p0 (S k) i = lewin_wf (lewin_wtheta t0 p0 k) (lewin_wp t0 p0 k) i.
Proof. intros k i. unfold lewin_wtheta, lewin_wp, lewin_wf. simpl. reflexivity. Qed.

Lemma lewin_w_vanishes : forall th i, (i <= 0)%nat -> lewin_wg th (lewin_wpstar th) i = 0.
Proof. intros th i _. unfold lewin_wg, lewin_wpstar. ring. Qed.

Lemma lewin_w_lipschitz : forall th x y,
  nrm 0 (vsub (lewin_wg th x) (lewin_wg th y)) <= 1 * nrm 0 (vsub x y).
Proof.
intros th x y. rewrite !lewin_wnrm. unfold lewin_wg.
replace (x 0%nat - th 0%nat - (y 0%nat - th 0%nat)) with (x 0%nat - y 0%nat) by ring. lra.
Qed.

Lemma lewin_w_fixed : forall th i, (i <= 0)%nat -> lewin_wf th (lewin_wpstar th) i = lewin_wpstar th i.
Proof.
intros th i Hi. assert (i = 0%nat) by lia. subst.
unfold lewin_wf, lewin_wpstar. ring.
Qed.

Lemma lewin_w_contracts : forall th x y,
  nrm 0 (vsub (lewin_wf th x) (lewin_wf th y)) <= (1 / 4) * nrm 0 (vsub x y).
Proof.
intros th x y. rewrite !lewin_wnrm. unfold lewin_wf.
replace (th 0%nat + 1 / 4 * (x 0%nat - th 0%nat) - (th 0%nat + 1 / 4 * (y 0%nat - th 0%nat)))
  with ((1 / 4) * (x 0%nat - y 0%nat)) by ring.
rewrite Rabs_mult, (Rabs_right (1 / 4)) by lra. lra.
Qed.

Lemma lewin_w_equilibrium_lipschitz : forall th th',
  nrm 0 (vsub (lewin_wpstar th) (lewin_wpstar th')) <= 1 * nrm 0 (vsub th th').
Proof. intros th th'. unfold lewin_wpstar. lra. Qed.

(* The first rule step is exactly eps * L * d_0 (here eps = 1/2, L = 1). *)
Theorem lewin_witness_first_step_exact :
  lewin_s 0 (lewin_wtheta t0 p0) 0
  = (1 / 2) * 1 * lewin_d 0 lewin_wpstar (lewin_wtheta t0 p0) (lewin_wp t0 p0) 0.
Proof.
unfold lewin_s, lewin_d. rewrite !lewin_wnrm.
unfold lewin_wtheta, lewin_wp, lewin_wpstar. simpl.
replace (t0 + 1 / 2 * (p0 - t0) - t0) with ((1 / 2) * (p0 - t0)) by ring.
rewrite Rabs_mult, (Rabs_right (1 / 2)) by lra. ring.
Qed.

Theorem lewin_witness_rules_move :
  p0 <> t0 -> lewin_wtheta t0 p0 1 0%nat <> lewin_wtheta t0 p0 0 0%nat.
Proof.
intros Hne Heq. unfold lewin_wtheta in Heq. simpl in Heq.
apply Hne. lra.
Qed.

(* All seven hypotheses hold in the witness, so the general bound applies:
   total rule displacement <= (1/2) |p0 - t0| / (1 - 3/4) = 2 |p0 - t0|. *)
Theorem lewin_witness_move_is_finite (N : nat) :
  sum_f_R0 (lewin_s 0 (lewin_wtheta t0 p0)) N
  <= (1 / 2) * 1 * lewin_d 0 lewin_wpstar (lewin_wtheta t0 p0) (lewin_wp t0 p0) 0
     / (1 - lewin_q (1 / 4) (1 / 2) 1 1).
Proof.
apply (lewin_move_is_finite (1 / 4) (1 / 2) 1 1) with (g := lewin_wg) (f := lewin_wf) (p := lewin_wp t0 p0); try lra.
- exact lewin_w_coupling.
- exact lewin_w_slow_update.
- exact lewin_w_fast_update.
- exact lewin_w_vanishes.
- exact lewin_w_lipschitz.
- exact lewin_w_fixed.
- exact lewin_w_contracts.
- exact lewin_w_equilibrium_lipschitz.
Qed.

End Witness.
