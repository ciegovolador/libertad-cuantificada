(**********************************************************************)
(* Observacion12KantorovichSandwich.v                                 *)
(*                                                                    *)
(* The Kantorovich distance to the hard shadow, bounded by the norm   *)
(* of the aggregate error bivector delta_s /\ w.                      *)
(*                                                                    *)
(* Setting.  m = n + 1 regions with keys C_k, query C_s, softmax      *)
(* weights w_k = smw (p16a s) T n k, and a cost rho with rho(s,s) = 0 *)
(* and rmin <= rho(k,s) <= rmax off target.  The distance is          *)
(* K = sum_k w_k rho(k,s) (p17_d), and eps := 1 - w_s is the          *)
(* off-target mass.  The aggregate bivector is delta_s /\ w, with     *)
(* squared norm wsq (delta s) w n = ||w||^2 - w_s^2.                  *)
(*                                                                    *)
(* Two inequalities for ANY probability vector w (no keys needed):    *)
(*   off_target_norm_le_mass:  ||delta_s /\ w||^2 <= eps^2,           *)
(*     each off-target weight is at most eps, so the sum of their     *)
(*     squares is at most eps times their sum;                        *)
(*   mass_le_sqrt_count_norm:  eps^2 <= n ||delta_s /\ w||^2,         *)
(*     Cauchy-Schwarz (the Lagrange identity) between the indicator   *)
(*     of the n off-target indices and the off-target part of w.      *)
(* With rmin <= K / eps <= rmax (proposicion17_sandwich) they give    *)
(*   kantorovich_bivector_sandwich (any keys, rmin, rmax >= 0):       *)
(*     rmin ||delta_s /\ w|| <= K <= rmax sqrt(n) ||delta_s /\ w||.   *)
(* For one-hot keys C_k = delta_k the second inequality is an         *)
(* equality (wedge_exact: n ||.||^2 = eps^2), so                       *)
(*   kantorovich_onehot_sandwich:                                     *)
(*     rmin sqrt(n) ||.|| <= K <= rmax sqrt(n) ||.||,                 *)
(* sharper below than the general bound by the factor sqrt(n).        *)
(*                                                                    *)
(* Coq.Reals + Lra + Lia; nothing admitted, no axioms of its own.     *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.BivectorLagrange.
Require Import Libertad.AggregateWedgeNormObservacion12.
Require Import Libertad.Proposicion16GramSelfDominance.
Open Scope R_scope.

(* ---------- the two norm inequalities for a probability vector ---------- *)

Section ProbabilityVector.

Variables (s n : nat) (w : nat -> R).
Hypothesis Hs : (s <= n)%nat.
Hypothesis Hw : forall k, (k <= n)%nat -> 0 <= w k.
Hypothesis Hsum : sum_f_R0 w n = 1.

(* the off-target part of w *)
Definition ks_off (k : nat) : R := w k * (1 - delta s k).

Lemma ks_delta_idem (k : nat) : (1 - delta s k) * (1 - delta s k) = 1 - delta s k.
Proof. unfold delta. destruct (Nat.eq_dec k s); ring. Qed.

Lemma ks_off_nonneg (k : nat) : (k <= n)%nat -> 0 <= ks_off k.
Proof.
  intro Hk. unfold ks_off. pose proof (Hw k Hk). pose proof (p16_delta_01 s k).
  apply Rmult_le_pos; lra.
Qed.

Lemma ks_off_sum : sum_f_R0 ks_off n = 1 - w s.
Proof. unfold ks_off. rewrite (p16_sum_off w s n Hs), Hsum. reflexivity. Qed.

Lemma ks_off_sq_sum : ip ks_off ks_off n = wsq (delta s) w n.
Proof.
  rewrite (observacion12_aggregate_wedge_norm s n w Hs).
  unfold ip, ks_off.
  rewrite (sum_eq (fun k => w k * (1 - delta s k) * (w k * (1 - delta s k)))
                  (fun k => (w k * w k) * (1 - delta s k)) n)
    by (intros k _; transitivity (w k * w k * ((1 - delta s k) * (1 - delta s k)));
        [ring | rewrite ks_delta_idem; ring]).
  rewrite (p16_sum_off (fun k => w k * w k) s n Hs). reflexivity.
Qed.

Lemma ks_off_le_mass (k : nat) : (k <= n)%nat -> ks_off k <= 1 - w s.
Proof.
  intro Hk. rewrite <- ks_off_sum.
  apply obs12_term_le_sum; [exact ks_off_nonneg | exact Hk].
Qed.

Lemma ks_mass_nonneg : 0 <= 1 - w s.
Proof. rewrite <- ks_off_sum. apply sum_nonneg. exact ks_off_nonneg. Qed.

Theorem off_target_norm_le_mass : wsq (delta s) w n <= (1 - w s) * (1 - w s).
Proof.
  rewrite <- ks_off_sq_sum. unfold ip.
  apply Rle_trans with (sum_f_R0 (fun k => ks_off k * (1 - w s)) n).
  - apply sum_Rle. intros k Hk.
    pose proof (ks_off_nonneg k Hk). pose proof (ks_off_le_mass k Hk).
    apply Rmult_le_compat_l; assumption.
  - rewrite sm_sum_scal_r, ks_off_sum. lra.
Qed.

(* the indicator of the off-target indices *)
Definition ks_ind (k : nat) : R := 1 - delta s k.

Lemma ks_ind_count : ip ks_ind ks_ind n = INR n.
Proof.
  unfold ip, ks_ind.
  rewrite (sum_eq (fun k => (1 - delta s k) * (1 - delta s k))
                  (fun k => 1 * (1 - delta s k)) n)
    by (intros k _; rewrite ks_delta_idem; ring).
  rewrite (p16_sum_off (fun _ => 1) s n Hs), sum_cte, S_INR. ring.
Qed.

Lemma ks_ind_off : ip ks_ind ks_off n = 1 - w s.
Proof.
  rewrite <- ks_off_sum. unfold ip, ks_ind, ks_off. apply sum_eq.
  intros k _. transitivity (w k * ((1 - delta s k) * (1 - delta s k))); [ring |].
  rewrite ks_delta_idem. ring.
Qed.

Lemma ks_wsq_nonneg (a b : nat -> R) (m : nat) : 0 <= wsq a b m.
Proof.
  unfold wsq. apply sum_nonneg. intros j _. apply sum_nonneg. intros i _.
  apply Rle_0_sqr.
Qed.

Theorem mass_le_sqrt_count_norm : (1 - w s) * (1 - w s) <= INR n * wsq (delta s) w n.
Proof.
  pose proof (lagrange_identity ks_ind ks_off n) as Hl.
  rewrite ks_ind_count, ks_ind_off, ks_off_sq_sum in Hl.
  pose proof (ks_wsq_nonneg ks_ind ks_off n). lra.
Qed.

End ProbabilityVector.

(* ---------- from squares to norms ---------- *)

Lemma ks_sqrt_of_sq (x : R) : 0 <= x -> sqrt (x * x) = x.
Proof. intro Hx. apply sqrt_square. exact Hx. Qed.

(* ||delta_s /\ w|| <= eps <= sqrt(n) ||delta_s /\ w|| *)
Theorem bivector_norm_brackets_mass (s n : nat) (w : nat -> R) :
  (s <= n)%nat -> (forall k, (k <= n)%nat -> 0 <= w k) -> sum_f_R0 w n = 1 ->
  sqrt (wsq (delta s) w n) <= 1 - w s <= sqrt (INR n) * sqrt (wsq (delta s) w n).
Proof.
  intros Hs Hw Hsum.
  pose proof (ks_mass_nonneg s n w Hs Hw Hsum) as He.
  pose proof (ks_wsq_nonneg (delta s) w n) as Hq.
  split.
  - rewrite <- (ks_sqrt_of_sq (1 - w s) He). apply sqrt_le_1_alt.
    apply off_target_norm_le_mass; assumption.
  - rewrite <- sqrt_mult by (apply pos_INR || exact Hq).
    rewrite <- (ks_sqrt_of_sq (1 - w s) He). apply sqrt_le_1_alt.
    apply mass_le_sqrt_count_norm; assumption.
Qed.

(* ---------- the composition with the Kantorovich sandwich ---------- *)

Theorem kantorovich_bivector_sandwich (n d : nat) (C : nat -> nat -> R)
    (rmin rmax : R) (s : nat) (rho : nat -> nat -> R) (T : R) :
  (s <= n)%nat -> rho s s = 0 ->
  (forall k, (k <= n)%nat -> k <> s -> rmin <= rho k s <= rmax) ->
  0 <= rmin -> 0 <= rmax ->
  rmin * sqrt (wsq (delta s) (smw (p16a d C s) T n) n)
    <= p17_d n d C s rho T
    <= rmax * sqrt (INR n) * sqrt (wsq (delta s) (smw (p16a d C s) T n) n).
Proof.
  intros Hs H0 Hr Hmin Hmax.
  set (w := smw (p16a d C s) T n).
  assert (Hw : forall k, (k <= n)%nat -> 0 <= w k)
    by (intros k _; unfold w; left; apply smw_pos).
  assert (Hsum : sum_f_R0 w n = 1) by (unfold w; apply smw_sum).
  destruct (bivector_norm_brackets_mass s n w Hs Hw Hsum) as [Hlo Hhi].
  destruct (proposicion17_sandwich n d C rmin rmax s rho T Hs H0 Hr) as [Kl Kh].
  fold w in Kl, Kh.
  split.
  - apply Rle_trans with (rmin * (1 - w s)); [| exact Kl].
    apply Rmult_le_compat_l; assumption.
  - apply Rle_trans with (rmax * (1 - w s)); [exact Kh |].
    rewrite Rmult_assoc. apply Rmult_le_compat_l; assumption.
Qed.

(* ---------- one-hot keys: the upper inequality is an equality ---------- *)

Theorem onehot_mass_is_sqrt_count_norm (s n : nat) (T : R) :
  (s <= n)%nat ->
  1 - smw (p16a n delta s) T n s
    = sqrt (INR n) * sqrt (wsq (delta s) (smw (p16a n delta s) T n) n).
Proof.
  intros Hs.
  set (w := smw (p16a n delta s) T n).
  assert (Hw : forall k, (k <= n)%nat -> 0 <= w k)
    by (intros k _; unfold w; left; apply smw_pos).
  assert (Hsum : sum_f_R0 w n = 1) by (unfold w; apply smw_sum).
  pose proof (ks_mass_nonneg s n w Hs Hw Hsum) as He.
  pose proof (wedge_exact s n T Hs) as Hex.
  (* the one-hot valences are the valences of the general setting with keys delta *)
  change (smw (o12val s n) T n) with w in Hex.
  unfold o12eps in Hex. change (smw (o12val s n) T n s) with (w s) in Hex.
  rewrite <- sqrt_mult by (apply pos_INR || apply ks_wsq_nonneg).
  rewrite Hex. symmetry. apply sqrt_square. exact He.
Qed.

Theorem kantorovich_onehot_sandwich (rmin rmax : R) (s n : nat) (rho : nat -> nat -> R) (T : R) :
  (s <= n)%nat -> rho s s = 0 ->
  (forall k, (k <= n)%nat -> k <> s -> rmin <= rho k s <= rmax) ->
  rmin * (sqrt (INR n) * sqrt (wsq (delta s) (smw (p16a n delta s) T n) n))
    <= p17_d n n delta s rho T
    <= rmax * (sqrt (INR n) * sqrt (wsq (delta s) (smw (p16a n delta s) T n) n)).
Proof.
  intros Hs H0 Hr.
  rewrite <- (onehot_mass_is_sqrt_count_norm s n T Hs).
  exact (proposicion17_sandwich n n delta rmin rmax s rho T Hs H0 Hr).
Qed.
