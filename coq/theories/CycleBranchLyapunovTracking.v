(*
 * CycleBranchLyapunovTracking.v -- an explicit Lyapunov norm for the planar linear fast layer
 * x' = (M - I) x + theta, M = [[0, a], [b, 0]], and the constant-step tracking theorem in it
 * (2026-11-26).
 *
 * A = M - I = [[-1, a], [b, -1]] has trace -2 and determinant D = 1 - a b, so it is Hurwitz
 * exactly when a b < 1. On the branch b - a = 2, a > 0 the symmetric part of A has the
 * eigenvalue a > 0, and the Euler step x |-> x + eta A x EXPANDS the Euclidean norm of (1, 1)
 * for every eta > 0 (euclidean_step_expands). The step contracts in a quadratic norm instead.
 *
 * Lyapunov equation in closed form. With D = 1 - a b > 0,
 *     q = (a + b)/(4 D),  p = 1/2 + b q,  s = 1/2 + a q,
 *   P = [[p, q], [q, s]] solves A^T P + P A = -I (lyapunov_closed_form: the three entries),
 *   tr P = 1 + (a+b)^2/(4D) >= 1 and det P = (4D + (a+b)^2)/(16 D) > 0, so P is positive definite.
 *   Rayleigh bounds without a spectral theorem, by sums of squares:
 *     Q(v) <= tr P |v|^2         (p (tr P |v|^2 - Q) = (p v1 - q v0)^2 + det P v0^2),
 *     det P |v|^2 <= tr P Q(v)   (tr P Q - det P |v|^2 = |P v|^2).
 *
 * The Euler step in the P-form. For every eta, by A^T P + P A = -I (cbl_step_identity):
 *     Q((I + eta A) v) = Q(v) - eta |v|^2 + eta^2 Q(A v).
 *   With |A v|^2 <= F |v|^2, F = 2 + a^2 + b^2 (Frobenius), and 0 < eta <= 1/(2 tr P F):
 *     Q((I + eta A) v) <= (1 - eta/(2 tr P)) Q(v) <= (1 - c eta)^2 Q(v),  c = 1/(4 tr P)
 *   (cbl_contraction_sq), and c eta <= 1/16.
 *
 * Cholesky in closed form. T = [[t1, t2], [0, t3]], t1 = sqrt p, t2 = q/t1, t3 = sqrt(det P/p):
 *   T^T T = P (cholesky_closed_form), |T v|^2 = Q(v), |T v| <= sqrt(tr P) |v|, and the explicit
 *   inverse satisfies |T^-1 w| <= sqrt(tr P/det P) |w|. The fast equilibrium is
 *   x*(theta) = (I - M)^-1 theta = ((theta_0 + a theta_1)/D, (b theta_0 + theta_1)/D), with
 *   Lipschitz constant sqrt F / D; the error x - x*(theta) is carried by I + eta A, so the Euler
 *   step contracts by 1 - c eta in the T-coordinates, for every x (cbl_euler_contracts_in_P).
 *
 * The slow field g = (a x_1 + theta_0 - x_1, b x_0 + theta_1 + x_0) has, at the fast equilibrium,
 *   gbar(theta) = J theta, J = (1/D) [[1 - b, a - 1], [1 + b, 1 + a]] (cbl_gbar_formula),
 *   |g(x, theta) - gbar(theta)| <= sqrt((a-1)^2 + (b+1)^2) |x - x*(theta)| for every x, and
 *   gbar is Lipschitz with sqrt(||J D||_F^2)/D > 0.
 *
 * - planar_fast_layer_tracking: the constant-step tracking theorem in the coordinates y = T x
 *   (tracking_sharp_linear_coordinates of ConstantStepTrackingSharp.v) for this fast layer and
 *   any slow field, with the change of coordinates, its inverse, the contraction, c, tau = sqrt(tr P),
 *   taui = sqrt(tr P/det P) and the Lipschitz constant of x* all proved.
 * - planar_game_tracking: the same for the slow field above; also its two Lipschitz constants and
 *   both field bounds are proved, the bounds from a bound RK on the slow set K
 *   (Gb = Lgb RK, Gg = Lg taui r + Lgb RK).
 *   Left as hypotheses: the fast iterates stay in the T-ball of radius r up to the horizon tf, K is
 *   bounded and contains the r_th-tube around the trajectory, the trajectory solves the slow
 *   equation, and the bound fits in the tube.
 * - cycle_branch_needs_the_P_norm: for 0 < a, a (a + 2) < 1 (so b = a + 2 is in the domain a b < 1),
 *   the Euclidean step expands (1, 1) while the P-form contracts.
 *
 * Axioms: those of Coq.Reals plus classic, inherited from the stdlib mean value theorem used by
 * the tracking theorem. Names carry the prefix cbl_.
 *
 * 49 Qed, 0 Admitted.
 *)
Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Require Import Libertad.ConstantStepTrackingLemma.
Require Import Libertad.EulerTruncationFromLipschitz.
Require Import Libertad.ConstantStepTrackingVector.
Require Import Libertad.ConstantStepTrackingSharp.

Open Scope R_scope.

(* ---- generic helpers on the plane (indices 0 and 1) ---- *)
Lemma cbl_nsq2 (v : nat -> R) : nsq 1 v = v 0%nat * v 0%nat + v 1%nat * v 1%nat.
Proof. unfold nsq, dotp. simpl. ring. Qed.

Lemma cbl_tapp2 (M : nat -> nat -> R) (v : nat -> R) (i : nat) :
  kss_tapp M 1 v i = M i 0%nat * v 0%nat + M i 1%nat * v 1%nat.
Proof. unfold kss_tapp. simpl. ring. Qed.

Lemma cbl_nrm_le (m : nat) (x y : nat -> R) (L : R) :
  0 <= L -> nsq m x <= L * L * nsq m y -> nrm m x <= L * nrm m y.
Proof.
  intros HL H. unfold nrm.
  apply Rle_trans with (sqrt (L * L * nsq m y)).
  - apply sqrt_le_1_alt. exact H.
  - rewrite sqrt_mult_alt by nra. rewrite sqrt_square by lra. lra.
Qed.

Lemma cbl_sq_nonneg (x : R) : 0 <= x * x.
Proof. destruct (Rle_lt_dec 0 x); nra. Qed.

Section Lyapunov.
Variables a b : R.
Hypothesis HD : a * b < 1.

Definition cbl_D : R := 1 - a * b.
Definition cbl_q : R := (a + b) / (4 * cbl_D).
Definition cbl_p : R := / 2 + b * cbl_q.
Definition cbl_s : R := / 2 + a * cbl_q.
Definition cbl_Q (v0 v1 : R) : R := cbl_p * v0 * v0 + 2 * cbl_q * v0 * v1 + cbl_s * v1 * v1.
Definition cbl_Lam : R := cbl_p + cbl_s.
Definition cbl_det : R := cbl_p * cbl_s - cbl_q * cbl_q.
Definition cbl_F : R := 2 + a * a + b * b.

Lemma cbl_D_pos : 0 < cbl_D.
Proof. unfold cbl_D. lra. Qed.

Lemma cbl_D_neq : cbl_D <> 0.
Proof. apply Rgt_not_eq. exact cbl_D_pos. Qed.

Theorem lyapunov_closed_form :
  2 * (- cbl_p + b * cbl_q) = -1
  /\ - cbl_q + b * cbl_s + a * cbl_p - cbl_q = 0
  /\ 2 * (a * cbl_q - cbl_s) = -1.
Proof.
  repeat split.
  - unfold cbl_p. field.
  - unfold cbl_p, cbl_s, cbl_q, cbl_D. field. lra.
  - unfold cbl_s. field.
Qed.

Lemma cbl_p_formula : cbl_p = (2 - a * b + b * b) / (4 * cbl_D).
Proof. unfold cbl_p, cbl_q, cbl_D. field. lra. Qed.


Lemma cbl_s_formula : cbl_s = (2 - a * b + a * a) / (4 * cbl_D).
Proof. unfold cbl_s, cbl_q, cbl_D. field. lra. Qed.

Lemma cbl_det_formula : cbl_det = (4 * cbl_D + (a + b) * (a + b)) / (16 * cbl_D).
Proof. unfold cbl_det, cbl_p, cbl_s, cbl_q, cbl_D. field. lra. Qed.

Lemma cbl_Lam_formula : cbl_Lam = 1 + (a + b) * (a + b) / (4 * cbl_D).
Proof. unfold cbl_Lam, cbl_p, cbl_s, cbl_q, cbl_D. field. lra. Qed.

Lemma cbl_p_pos : 0 < cbl_p.
Proof.
  rewrite cbl_p_formula. assert (H := cbl_D_pos). assert (Hb := cbl_sq_nonneg b).
  apply Rdiv_lt_0_compat; lra.
Qed.

Lemma cbl_s_pos : 0 < cbl_s.
Proof.
  rewrite cbl_s_formula. assert (H := cbl_D_pos). assert (Ha := cbl_sq_nonneg a).
  apply Rdiv_lt_0_compat; lra.
Qed.

Lemma cbl_det_pos : 0 < cbl_det.
Proof.
  rewrite cbl_det_formula. assert (H := cbl_D_pos). assert (Hs := cbl_sq_nonneg (a + b)).
  apply Rdiv_lt_0_compat; lra.
Qed.

Lemma cbl_Lam_ge1 : 1 <= cbl_Lam.
Proof.
  rewrite cbl_Lam_formula. assert (H := cbl_D_pos). assert (Hs := cbl_sq_nonneg (a + b)).
  assert (0 <= (a + b) * (a + b) / (4 * cbl_D)) by (apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra]).
  lra.
Qed.

Lemma cbl_F_ge2 : 2 <= cbl_F.
Proof. unfold cbl_F. assert (H1 := cbl_sq_nonneg a). assert (H2 := cbl_sq_nonneg b). lra. Qed.

(* the Euler step of x' = A x, A = [[-1, a], [b, -1]], in the P-form *)
Theorem cbl_step_identity (eta v0 v1 : R) :
  cbl_Q (v0 + eta * (- v0 + a * v1)) (v1 + eta * (b * v0 - v1))
  = cbl_Q v0 v1 - eta * (v0 * v0 + v1 * v1) + eta * eta * cbl_Q (- v0 + a * v1) (b * v0 - v1).
Proof.
  destruct lyapunov_closed_form as [Eq1 [E2 E3]].
  assert (H : cbl_Q (v0 + eta * (- v0 + a * v1)) (v1 + eta * (b * v0 - v1))
    = cbl_Q v0 v1 + eta * ((2 * (- cbl_p + b * cbl_q)) * v0 * v0
        + 2 * (- cbl_q + b * cbl_s + a * cbl_p - cbl_q) * v0 * v1
        + (2 * (a * cbl_q - cbl_s)) * v1 * v1)
      + eta * eta * cbl_Q (- v0 + a * v1) (b * v0 - v1)) by (unfold cbl_Q; ring).
  rewrite H, Eq1, E2, E3. ring.
Qed.

(* lambda_max(P) <= tr P *)
Lemma cbl_Q_upper (v0 v1 : R) : cbl_Q v0 v1 <= cbl_Lam * (v0 * v0 + v1 * v1).
Proof.
  assert (Hp := cbl_p_pos). assert (Hd := cbl_det_pos).
  assert (E : cbl_p * (cbl_Lam * (v0 * v0 + v1 * v1) - cbl_Q v0 v1)
              = (cbl_p * v1 - cbl_q * v0) * (cbl_p * v1 - cbl_q * v0) + cbl_det * (v0 * v0))
    by (unfold cbl_Lam, cbl_Q, cbl_det; ring).
  assert (H1 := cbl_sq_nonneg (cbl_p * v1 - cbl_q * v0)).
  assert (H2 := cbl_sq_nonneg v0).
  assert (H3 : 0 <= cbl_det * (v0 * v0)) by (apply Rmult_le_pos; lra).
  assert (H4 : 0 <= cbl_p * (cbl_Lam * (v0 * v0 + v1 * v1) - cbl_Q v0 v1)) by lra.
  destruct (Rle_lt_dec 0 (cbl_Lam * (v0 * v0 + v1 * v1) - cbl_Q v0 v1)) as [Hok | Hneg].
  - lra.
  - assert (cbl_p * (cbl_Lam * (v0 * v0 + v1 * v1) - cbl_Q v0 v1) < 0).
    { assert (cbl_p * (cbl_Lam * (v0 * v0 + v1 * v1) - cbl_Q v0 v1) < cbl_p * 0)
        by (apply Rmult_lt_compat_l; lra). lra. }
    lra.
Qed.

(* lambda_min(P) >= det P / tr P *)
Lemma cbl_Q_lower (v0 v1 : R) : cbl_det * (v0 * v0 + v1 * v1) <= cbl_Lam * cbl_Q v0 v1.
Proof.
  assert (E : cbl_Lam * cbl_Q v0 v1 - cbl_det * (v0 * v0 + v1 * v1)
              = (cbl_p * v0 + cbl_q * v1) * (cbl_p * v0 + cbl_q * v1)
                + (cbl_q * v0 + cbl_s * v1) * (cbl_q * v0 + cbl_s * v1))
    by (unfold cbl_Lam, cbl_Q, cbl_det; ring).
  assert (H1 := cbl_sq_nonneg (cbl_p * v0 + cbl_q * v1)).
  assert (H2 := cbl_sq_nonneg (cbl_q * v0 + cbl_s * v1)).
  lra.
Qed.

Lemma cbl_Q_nonneg (v0 v1 : R) : 0 <= cbl_Q v0 v1.
Proof.
  assert (H := cbl_Q_lower v0 v1). assert (Hd := cbl_det_pos). assert (HL := cbl_Lam_ge1).
  assert (H0 : 0 <= cbl_det * (v0 * v0 + v1 * v1)).
  { apply Rmult_le_pos; [lra |]. assert (H1 := cbl_sq_nonneg v0). assert (H2 := cbl_sq_nonneg v1). lra. }
  destruct (Rle_lt_dec 0 (cbl_Q v0 v1)) as [Hok | Hneg]; [exact Hok |].
  assert (cbl_Lam * cbl_Q v0 v1 < cbl_Lam * 0) by (apply Rmult_lt_compat_l; lra). lra.
Qed.

(* |A v|^2 <= ||A||_F^2 |v|^2 *)
Lemma cbl_A_bound (v0 v1 : R) :
  (- v0 + a * v1) * (- v0 + a * v1) + (b * v0 - v1) * (b * v0 - v1) <= cbl_F * (v0 * v0 + v1 * v1).
Proof.
  assert (E : cbl_F * (v0 * v0 + v1 * v1)
              - ((- v0 + a * v1) * (- v0 + a * v1) + (b * v0 - v1) * (b * v0 - v1))
              = (a * v0 + v1) * (a * v0 + v1) + (v0 + b * v1) * (v0 + b * v1))
    by (unfold cbl_F; ring).
  assert (H1 := cbl_sq_nonneg (a * v0 + v1)). assert (H2 := cbl_sq_nonneg (v0 + b * v1)). lra.
Qed.

Definition cbl_c : R := / (4 * cbl_Lam).
Definition cbl_eta_max : R := / (2 * cbl_Lam * cbl_F).

Lemma cbl_c_pos : 0 < cbl_c.
Proof. unfold cbl_c. apply Rinv_0_lt_compat. assert (H := cbl_Lam_ge1). lra. Qed.

(* the contraction of the Euler step in the P-form, squared *)
Theorem cbl_contraction_sq (eta v0 v1 : R) : 0 < eta -> eta <= cbl_eta_max ->
  cbl_Q (v0 + eta * (- v0 + a * v1)) (v1 + eta * (b * v0 - v1))
  <= (1 - cbl_c * eta) * (1 - cbl_c * eta) * cbl_Q v0 v1.
Proof.
  intros He Hmax.
  assert (HL := cbl_Lam_ge1). assert (HF := cbl_F_ge2).
  assert (HLF : 0 < cbl_Lam * cbl_F) by (apply Rmult_lt_0_compat; lra).
  assert (Hstep : eta * (cbl_Lam * cbl_F) <= / 2).
  { unfold cbl_eta_max in Hmax.
    assert (eta * (cbl_Lam * cbl_F) <= / (2 * cbl_Lam * cbl_F) * (cbl_Lam * cbl_F))
      by (apply Rmult_le_compat_r; lra).
    replace (/ (2 * cbl_Lam * cbl_F) * (cbl_Lam * cbl_F)) with (/ 2) in H by (field; lra).
    exact H. }
  set (N := v0 * v0 + v1 * v1).
  set (NA := (- v0 + a * v1) * (- v0 + a * v1) + (b * v0 - v1) * (b * v0 - v1)).
  set (QA := cbl_Q (- v0 + a * v1) (b * v0 - v1)).
  set (Q := cbl_Q v0 v1).
  assert (HN : 0 <= N) by (unfold N; assert (H1 := cbl_sq_nonneg v0); assert (H2 := cbl_sq_nonneg v1); lra).
  assert (HQA : QA <= cbl_Lam * NA) by (unfold QA, NA; apply cbl_Q_upper).
  assert (HNA : NA <= cbl_F * N) by (unfold NA, N; apply cbl_A_bound).
  assert (HQ : Q <= cbl_Lam * N) by (unfold Q, N; apply cbl_Q_upper).
  assert (HQ0 : 0 <= Q) by (unfold Q; apply cbl_Q_nonneg).
  assert (Hee : 0 < eta * eta) by nra.
  assert (S1 : eta * eta * QA <= eta * eta * (cbl_Lam * (cbl_F * N))).
  { apply Rmult_le_compat_l; [lra |].
    assert (cbl_Lam * NA <= cbl_Lam * (cbl_F * N)) by (apply Rmult_le_compat_l; lra). lra. }
  assert (S2 : eta * eta * (cbl_Lam * (cbl_F * N)) = eta * (eta * (cbl_Lam * cbl_F)) * N) by ring.
  assert (S3 : eta * (eta * (cbl_Lam * cbl_F)) * N <= eta * (/ 2) * N).
  { apply Rmult_le_compat_r; [exact HN |]. apply Rmult_le_compat_l; lra. }
  (* N >= Q / Lam *)
  assert (S4 : eta * (/ 2) * (Q / cbl_Lam) <= eta * (/ 2) * N).
  { apply Rmult_le_compat_l; [lra |].
    apply (Rmult_le_reg_l cbl_Lam); [lra |].
    replace (cbl_Lam * (Q / cbl_Lam)) with Q by (field; lra). exact HQ. }
  assert (S5 : eta * (/ 2) * (Q / cbl_Lam) = 2 * cbl_c * eta * Q) by (unfold cbl_c; field; lra).
  assert (S6 : 0 <= cbl_c * eta * (cbl_c * eta) * Q).
  { apply Rmult_le_pos; [| exact HQ0]. assert (0 < cbl_c * eta) by (apply Rmult_lt_0_compat; [apply cbl_c_pos | lra]). nra. }
  rewrite cbl_step_identity. fold Q QA.
  assert (E : (1 - cbl_c * eta) * (1 - cbl_c * eta) * Q
              = Q - 2 * cbl_c * eta * Q + cbl_c * eta * (cbl_c * eta) * Q) by ring.
  rewrite E. unfold N in *. lra.
Qed.

Lemma cbl_c_eta_small (eta : R) : 0 < eta -> eta <= cbl_eta_max -> cbl_c * eta <= / 16.
Proof.
  intros He Hmax. assert (HL := cbl_Lam_ge1). assert (HF := cbl_F_ge2).
  unfold cbl_c, cbl_eta_max in *.
  assert (Hm : / (2 * cbl_Lam * cbl_F) <= / 4).
  { apply Rinv_le_contravar; [lra |]. assert (cbl_Lam * cbl_F >= 2) by nra. nra. }
  assert (Hc : / (4 * cbl_Lam) <= / 4) by (apply Rinv_le_contravar; lra).
  assert (Hc0 : 0 < / (4 * cbl_Lam)) by (apply Rinv_0_lt_compat; lra).
  assert (/ (4 * cbl_Lam) * eta <= / (4 * cbl_Lam) * / 4) by (apply Rmult_le_compat_l; lra).
  assert (/ (4 * cbl_Lam) * / 4 <= / 4 * / 4) by (apply Rmult_le_compat_r; lra).
  lra.
Qed.

End Lyapunov.

Arguments cbl_D a b : clear implicits.

(* ---- the Cholesky factor T, T^T T = P, and its inverse ---- *)
Section Coordinates.
Variables a b : R.
Hypothesis HD : a * b < 1.

Local Notation P11 := (cbl_p a b).
Local Notation P12 := (cbl_q a b).
Local Notation P22 := (cbl_s a b).

Definition cbl_t1 : R := sqrt (cbl_p a b).
Definition cbl_t2 : R := cbl_q a b / cbl_t1.
Definition cbl_t3 : R := sqrt (cbl_det a b / cbl_p a b).

Definition cbl_T (i j : nat) : R :=
  match i, j with
  | O, O => cbl_t1 | O, S O => cbl_t2 | S O, S O => cbl_t3 | _, _ => 0
  end.
Definition cbl_Ti (i j : nat) : R :=
  match i, j with
  | O, O => / cbl_t1 | O, S O => - cbl_t2 / (cbl_t1 * cbl_t3) | S O, S O => / cbl_t3 | _, _ => 0
  end.

Lemma cbl_t1_pos : 0 < cbl_t1.
Proof. unfold cbl_t1. apply sqrt_lt_R0. apply cbl_p_pos. exact HD. Qed.

Lemma cbl_t3_pos : 0 < cbl_t3.
Proof.
  unfold cbl_t3. apply sqrt_lt_R0. apply Rdiv_lt_0_compat; [apply cbl_det_pos | apply cbl_p_pos]; exact HD.
Qed.

Lemma cbl_t1_sq : cbl_t1 * cbl_t1 = P11.
Proof. unfold cbl_t1. apply sqrt_sqrt. left. apply cbl_p_pos. exact HD. Qed.

Lemma cbl_t3_sq : cbl_t3 * cbl_t3 = cbl_det a b / P11.
Proof.
  unfold cbl_t3. apply sqrt_sqrt. left.
  apply Rdiv_lt_0_compat; [apply cbl_det_pos | apply cbl_p_pos]; exact HD.
Qed.

(* T^T T = P, entry by entry *)
Theorem cholesky_closed_form :
  cbl_T 0 0 * cbl_T 0 0 + cbl_T 1 0 * cbl_T 1 0 = P11
  /\ cbl_T 0 0 * cbl_T 0 1 + cbl_T 1 0 * cbl_T 1 1 = P12
  /\ cbl_T 0 1 * cbl_T 0 1 + cbl_T 1 1 * cbl_T 1 1 = P22.
Proof.
  assert (H1 := cbl_t1_pos). assert (Hp := cbl_p_pos a b HD).
  assert (Eq1 := cbl_t1_sq). assert (E3 := cbl_t3_sq).
  simpl. repeat split.
  - rewrite <- Eq1. ring.
  - unfold cbl_t2. field. lra.
  - assert (E2 : cbl_t2 * cbl_t2 = P12 * P12 / P11).
    { unfold cbl_t2. rewrite <- Eq1. field. lra. }
    replace (cbl_t2 * cbl_t2 + cbl_t3 * cbl_t3) with (cbl_t2 * cbl_t2 + cbl_t3 * cbl_t3) by ring.
    rewrite E2, E3. unfold cbl_det. field. lra.
Qed.

(* ||T v||^2 is the P-form of v *)
Lemma cbl_nsq_T (v : nat -> R) : nsq 1 (kss_tapp cbl_T 1 v) = cbl_Q a b (v 0%nat) (v 1%nat).
Proof.
  destruct cholesky_closed_form as [Ch1 [Ch2 Ch3]]. simpl in Ch1, Ch2, Ch3.
  rewrite cbl_nsq2, !cbl_tapp2. simpl.
  assert (E : (cbl_t1 * v 0%nat + cbl_t2 * v 1%nat) * (cbl_t1 * v 0%nat + cbl_t2 * v 1%nat)
              + (0 * v 0%nat + cbl_t3 * v 1%nat) * (0 * v 0%nat + cbl_t3 * v 1%nat)
              = (cbl_t1 * cbl_t1 + 0 * 0) * v 0%nat * v 0%nat
                + 2 * (cbl_t1 * cbl_t2 + 0 * cbl_t3) * v 0%nat * v 1%nat
                + (cbl_t2 * cbl_t2 + cbl_t3 * cbl_t3) * v 1%nat * v 1%nat) by ring.
  rewrite E, Ch1, Ch2, Ch3. unfold cbl_Q. ring.
Qed.

Lemma cbl_T_Ti (w : nat -> R) (i : nat) : (i <= 1)%nat ->
  kss_tapp cbl_T 1 (kss_tapp cbl_Ti 1 w) i = w i.
Proof.
  intros Hi. assert (H1 := cbl_t1_pos). assert (H3 := cbl_t3_pos).
  rewrite cbl_tapp2, !cbl_tapp2.
  destruct i as [|[|i]]; [| | lia]; simpl; field; lra.
Qed.

Lemma cbl_Ti_T (v : nat -> R) (i : nat) : (i <= 1)%nat ->
  kss_tapp cbl_Ti 1 (kss_tapp cbl_T 1 v) i = v i.
Proof.
  intros Hi. assert (H1 := cbl_t1_pos). assert (H3 := cbl_t3_pos).
  rewrite cbl_tapp2, !cbl_tapp2.
  destruct i as [|[|i]]; [| | lia]; simpl; field; lra.
Qed.

Definition cbl_tau : R := sqrt (cbl_Lam a b).
Definition cbl_taui : R := sqrt (cbl_Lam a b / cbl_det a b).

Lemma cbl_T_bound (v : nat -> R) : nrm 1 (kss_tapp cbl_T 1 v) <= cbl_tau * nrm 1 v.
Proof.
  assert (HL := cbl_Lam_ge1 a b HD).
  apply cbl_nrm_le; [apply sqrt_pos |].
  unfold cbl_tau. rewrite sqrt_sqrt by lra.
  rewrite cbl_nsq_T, cbl_nsq2. apply cbl_Q_upper. exact HD.
Qed.

Lemma cbl_Ti_bound (w : nat -> R) : nrm 1 (kss_tapp cbl_Ti 1 w) <= cbl_taui * nrm 1 w.
Proof.
  assert (HL := cbl_Lam_ge1 a b HD). assert (Hd := cbl_det_pos a b HD).
  apply cbl_nrm_le; [apply sqrt_pos |].
  unfold cbl_taui. rewrite sqrt_sqrt by (left; apply Rdiv_lt_0_compat; lra).
  set (v := kss_tapp cbl_Ti 1 w).
  assert (EQ : cbl_Q a b (v 0%nat) (v 1%nat) = nsq 1 w).
  { rewrite <- cbl_nsq_T. rewrite !cbl_nsq2. unfold v.
    rewrite (cbl_T_Ti w 0) by lia. rewrite (cbl_T_Ti w 1) by lia. reflexivity. }
  assert (Hlow := cbl_Q_lower a b (v 0%nat) (v 1%nat)).
  rewrite EQ in Hlow. rewrite cbl_nsq2.
  apply (Rmult_le_reg_l (cbl_det a b)); [exact Hd |].
  replace (cbl_det a b * (cbl_Lam a b / cbl_det a b * nsq 1 w)) with (cbl_Lam a b * nsq 1 w)
    by (field; lra).
  exact Hlow.
Qed.

(* ---- the fast layer h = (M - I) x + theta, M = [[0, a], [b, 0]], and its Euler step ---- *)
Definition cbl_Fx (eta : R) (x t : nat -> R) : nat -> R :=
  fun i => match i with
           | O => x 0%nat + eta * (- x 0%nat + a * x 1%nat + t 0%nat)
           | S O => x 1%nat + eta * (b * x 0%nat - x 1%nat + t 1%nat)
           | _ => x i
           end.
Definition cbl_xs (t : nat -> R) : nat -> R :=
  fun i => match i with
           | O => (t 0%nat + a * t 1%nat) / cbl_D a b
           | S O => (b * t 0%nat + t 1%nat) / cbl_D a b
           | _ => 0
           end.

Lemma cbl_xs_is_fixed_point (eta : R) (t : nat -> R) (i : nat) :
  cbl_Fx eta (cbl_xs t) t i = cbl_xs t i.
Proof.
  destruct i as [|[|i]]; simpl; try reflexivity; unfold cbl_D; field; lra.
Qed.

(* the error x - x*(theta) is carried by the linear step I + eta A *)
Lemma cbl_error_step (eta : R) (x t : nat -> R) :
  let v := vsub x (cbl_xs t) in
  vsub (cbl_Fx eta x t) (cbl_xs t) 0%nat = v 0%nat + eta * (- v 0%nat + a * v 1%nat)
  /\ vsub (cbl_Fx eta x t) (cbl_xs t) 1%nat = v 1%nat + eta * (b * v 0%nat - v 1%nat).
Proof.
  simpl. unfold vsub. simpl. split; unfold cbl_D; field; lra.
Qed.

Theorem cbl_euler_contracts_in_P (eta : R) (x t : nat -> R) :
  0 < eta -> eta <= cbl_eta_max a b ->
  nrm 1 (kss_tapp cbl_T 1 (vsub (cbl_Fx eta x t) (cbl_xs t)))
  <= (1 - cbl_c a b * eta) * nrm 1 (kss_tapp cbl_T 1 (vsub x (cbl_xs t))).
Proof.
  intros He Hmax.
  assert (Hsmall := cbl_c_eta_small a b HD eta He Hmax).
  apply cbl_nrm_le; [lra |].
  rewrite !cbl_nsq_T.
  destruct (cbl_error_step eta x t) as [E0 Eq1]. simpl in E0, Eq1.
  rewrite E0, Eq1. apply cbl_contraction_sq; assumption.
Qed.

Definition cbl_Lxs : R := sqrt (cbl_F a b) / cbl_D a b.

Lemma cbl_xs_lip (t t' : nat -> R) :
  nrm 1 (vsub (cbl_xs t) (cbl_xs t')) <= cbl_Lxs * nrm 1 (vsub t t').
Proof.
  assert (HD0 := cbl_D_pos a b HD). assert (HF := cbl_F_ge2 a b).
  apply cbl_nrm_le.
  - unfold cbl_Lxs. apply Rmult_le_pos; [apply sqrt_pos | left; apply Rinv_0_lt_compat; lra].
  - rewrite !cbl_nsq2. unfold vsub, cbl_xs. simpl.
    set (u0 := t 0%nat - t' 0%nat). set (u1 := t 1%nat - t' 1%nat).
    assert (E : ((t 0%nat + a * t 1%nat) / cbl_D a b - (t' 0%nat + a * t' 1%nat) / cbl_D a b)
                * ((t 0%nat + a * t 1%nat) / cbl_D a b - (t' 0%nat + a * t' 1%nat) / cbl_D a b)
                + ((b * t 0%nat + t 1%nat) / cbl_D a b - (b * t' 0%nat + t' 1%nat) / cbl_D a b)
                * ((b * t 0%nat + t 1%nat) / cbl_D a b - (b * t' 0%nat + t' 1%nat) / cbl_D a b)
                = ((u0 + a * u1) * (u0 + a * u1) + (b * u0 + u1) * (b * u0 + u1))
                  * / (cbl_D a b * cbl_D a b))
      by (unfold u0, u1; field; lra).
    rewrite E.
    assert (EL : cbl_Lxs * cbl_Lxs * (u0 * u0 + u1 * u1)
                 = cbl_F a b * (u0 * u0 + u1 * u1) * / (cbl_D a b * cbl_D a b)).
    { unfold cbl_Lxs. replace (sqrt (cbl_F a b) / cbl_D a b * (sqrt (cbl_F a b) / cbl_D a b))
        with (sqrt (cbl_F a b) * sqrt (cbl_F a b) * / (cbl_D a b * cbl_D a b)) by (field; lra).
      rewrite sqrt_sqrt by lra. ring. }
    fold u0 u1. rewrite EL.
    apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; nra |].
    assert (K : cbl_F a b * (u0 * u0 + u1 * u1)
                - ((u0 + a * u1) * (u0 + a * u1) + (b * u0 + u1) * (b * u0 + u1))
                = (a * u0 - u1) * (a * u0 - u1) + (u0 - b * u1) * (u0 - b * u1))
      by (unfold cbl_F; ring).
    assert (K1 := cbl_sq_nonneg (a * u0 - u1)). assert (K2 := cbl_sq_nonneg (u0 - b * u1)).
    lra.
Qed.

End Coordinates.

(* ---- the tracking theorem for the planar linear fast layer, in the coordinates y = T x ---- *)
Section LinearFastLayerTracking.
Variables a b : R.
Hypothesis HD : a * b < 1.
Variable g : (nat -> R) -> (nat -> R) -> (nat -> R).
Variable Kset : (nat -> R) -> Prop.
Variable th : R -> (nat -> R).
Variables eta eta_s r Lg Lgb Gg Gb tf r_th : R.
Variables x0 th0 : nat -> R.

Local Notation Fx := (cbl_Fx a b eta).
Local Notation xs := (cbl_xs a b).
Local Notation xk k := (ksv_x Fx g eta_s x0 th0 k).
Local Notation thk k := (ksv_th Fx g eta_s x0 th0 k).
Local Notation gbar := (ksv_gbar g xs).
Local Notation nuT v := (nrm 1 (kss_tapp (cbl_T a b) 1 v)).

Hypothesis Heta : 0 < eta.
Hypothesis Hmax : eta <= cbl_eta_max a b.
Hypothesis Heta_s : 0 < eta_s.
Hypothesis HLg : 0 <= Lg.
Hypothesis HLgb : 0 < Lgb.
Hypothesis Hr_th : 0 <= r_th.
(* the fast error in the T-ball on the horizon [0, tf] only, not at every step *)
Hypothesis Hball : forall k, INR k * eta_s <= tf -> nuT (vsub (xk k) (xs (thk k))) <= r.
Hypothesis Hg_lip : forall x t, Kset t -> nrm 1 (vsub x (xs t)) <= cbl_taui a b * r ->
  nrm 1 (vsub (g x t) (gbar t)) <= Lg * nrm 1 (vsub x (xs t)).
Hypothesis Hg_bound : forall x t, Kset t -> nrm 1 (vsub x (xs t)) <= cbl_taui a b * r ->
  nrm 1 (g x t) <= Gg.
Hypothesis Hgb_lip : forall t t', Kset t -> Kset t' ->
  nrm 1 (vsub (gbar t) (gbar t')) <= Lgb * nrm 1 (vsub t t').
Hypothesis Hgb_bound : forall t, Kset t -> nrm 1 (gbar t) <= Gb.
Hypothesis Htube : forall s t, 0 <= s <= tf -> nrm 1 (vsub t (th s)) <= r_th -> Kset t.
Hypothesis Hode : forall s, 0 <= s <= tf -> forall i, (i <= 1)%nat ->
  derivable_pt_lim (fun u => th u i) s (- gbar (th s) i).
Hypothesis Hstart : forall i, (i <= 1)%nat -> th0 i = th 0 i.
Hypothesis Hsmall : kss_bound_data (cbl_c a b) eta eta_s (Lg * cbl_taui a b) Lgb Gb tf
                      (cbl_tau a b * nrm 1 (vsub x0 (xs th0))) ((cbl_tau a b * cbl_Lxs a b) * Gg)
                    <= r_th.

Theorem planar_fast_layer_tracking (k : nat) : INR k * eta_s <= tf ->
  nrm 1 (vsub (thk k) (th (INR k * eta_s)))
    <= kss_bound_data (cbl_c a b) eta eta_s (Lg * cbl_taui a b) Lgb Gb tf
         (cbl_tau a b * nrm 1 (vsub x0 (xs th0))) ((cbl_tau a b * cbl_Lxs a b) * Gg)
  /\ nrm 1 (vsub (xk k) (xs (thk k)))
    <= cbl_taui a b * ((1 - cbl_c a b * eta / 2) ^ k * (cbl_tau a b * nrm 1 (vsub x0 (xs th0)))
               + (2 * ((cbl_tau a b * cbl_Lxs a b) * Gg) / cbl_c a b) * (eta_s / eta)).
Proof.
  intros Hk.
  assert (HD0 := cbl_D_pos a b HD).
  assert (Htau : 0 <= cbl_tau a b) by apply sqrt_pos.
  assert (Htaui : 0 <= cbl_taui a b) by apply sqrt_pos.
  assert (Hc := cbl_c_pos a b HD).
  assert (Hce : cbl_c a b * eta / 2 < 1) by (assert (H := cbl_c_eta_small a b HD eta Heta Hmax); lra).
  assert (HLxs : 0 <= cbl_Lxs a b).
  { unfold cbl_Lxs. apply Rmult_le_pos; [apply sqrt_pos | left; apply Rinv_0_lt_compat; lra]. }
  assert (Hcontr : forall x t, Kset t -> nuT (vsub x (xs t)) <= r ->
            nuT (vsub (Fx x t) (xs t)) <= (1 - cbl_c a b * eta) * nuT (vsub x (xs t)))
    by (intros x t _ _; apply cbl_euler_contracts_in_P; assumption).
  assert (Hxs : forall t t', Kset t -> Kset t' ->
            nrm 1 (vsub (xs t) (xs t')) <= cbl_Lxs a b * nrm 1 (vsub t t'))
    by (intros t t' _ _; apply cbl_xs_lip; exact HD).
  exact (tracking_sharp_linear_coordinates 1 1 Fx g xs Kset th (cbl_T a b) (cbl_Ti a b)
           (cbl_tau a b) (cbl_taui a b) (cbl_c a b) eta eta_s r (cbl_taui a b * r) (cbl_Lxs a b)
           Lg Lgb Gg Gb tf r_th x0 th0 Htau Htaui (cbl_T_bound a b HD) (cbl_Ti_bound a b HD)
           (cbl_Ti_T a b HD) Hc Heta Heta_s Hce HLxs HLg HLgb Hr_th Hcontr Hball (Rle_refl _)
           Hxs Hg_lip Hg_bound Hgb_lip Hgb_bound Htube Hode Hstart Hsmall k Hk).
Qed.

End LinearFastLayerTracking.

(* ---- the branch b - a = 2, a > 0: in the domain, and the Euclidean step expands there ---- *)
Lemma euclidean_step_expands (a b eta : R) : 2 < a + b -> 0 < eta ->
  2 < (1 + eta * (- 1 + a)) * (1 + eta * (- 1 + a)) + (1 + eta * (b - 1)) * (1 + eta * (b - 1)).
Proof.
  intros Hab He.
  assert (E : (1 + eta * (- 1 + a)) * (1 + eta * (- 1 + a)) + (1 + eta * (b - 1)) * (1 + eta * (b - 1))
              = 2 + 2 * eta * (a + b - 2)
                + eta * eta * ((- 1 + a) * (- 1 + a) + (b - 1) * (b - 1))) by ring.
  assert (H1 : 0 < 2 * eta * (a + b - 2)) by (apply Rmult_lt_0_compat; lra).
  assert (H2 : 0 <= eta * eta * ((- 1 + a) * (- 1 + a) + (b - 1) * (b - 1))).
  { apply Rmult_le_pos; [nra |].
    assert (K1 := cbl_sq_nonneg (- 1 + a)). assert (K2 := cbl_sq_nonneg (b - 1)). lra. }
  lra.
Qed.

Theorem cycle_branch_needs_the_P_norm (a : R) : 0 < a -> a * (a + 2) < 1 ->
  a * (a + 2) < 1
  /\ (forall eta, 0 < eta ->
        2 < (1 + eta * (- 1 + a)) * (1 + eta * (- 1 + a))
            + (1 + eta * ((a + 2) - 1)) * (1 + eta * ((a + 2) - 1)))
  /\ (forall eta v0 v1, 0 < eta -> eta <= cbl_eta_max a (a + 2) ->
        cbl_Q a (a + 2) (v0 + eta * (- v0 + a * v1)) (v1 + eta * ((a + 2) * v0 - v1))
        <= (1 - cbl_c a (a + 2) * eta) * (1 - cbl_c a (a + 2) * eta) * cbl_Q a (a + 2) v0 v1).
Proof.
  intros Ha Hb. split; [exact Hb | split].
  - intros eta He. apply euclidean_step_expands; lra.
  - intros eta v0 v1 He Hm. apply cbl_contraction_sq; assumption.
Qed.


(* ---- the slow field of the planar game: g_P = x_P' - x_E, g_E = x_E' + x_P ---- *)
Lemma cbl_row_cs (p q u0 u1 : R) :
  (p * u0 + q * u1) * (p * u0 + q * u1) <= (p * p + q * q) * (u0 * u0 + u1 * u1).
Proof.
  assert (E : (p * p + q * q) * (u0 * u0 + u1 * u1) - (p * u0 + q * u1) * (p * u0 + q * u1)
              = (q * u0 - p * u1) * (q * u0 - p * u1)) by ring.
  assert (K := cbl_sq_nonneg (q * u0 - p * u1)). lra.
Qed.

Section PlanarSlowField.
Variables a b : R.
Hypothesis HD : a * b < 1.

Definition cbl_g (x t : nat -> R) : nat -> R :=
  fun i => match i with
           | O => a * x 1%nat + t 0%nat - x 1%nat
           | S O => b * x 0%nat + t 1%nat + x 0%nat
           | _ => 0
           end.
Definition cbl_Lg : R := sqrt ((a - 1) * (a - 1) + (b + 1) * (b + 1)).
Definition cbl_Lgb : R :=
  sqrt ((1 - b) * (1 - b) + (a - 1) * (a - 1) + (1 + b) * (1 + b) + (1 + a) * (1 + a)) / cbl_D a b.

(* the slow field at the fast equilibrium is J theta *)
Lemma cbl_gbar_formula (t : nat -> R) :
  ksv_gbar cbl_g (cbl_xs a b) t 0%nat = ((1 - b) * t 0%nat + (a - 1) * t 1%nat) / cbl_D a b
  /\ ksv_gbar cbl_g (cbl_xs a b) t 1%nat = ((1 + b) * t 0%nat + (1 + a) * t 1%nat) / cbl_D a b.
Proof. unfold ksv_gbar, cbl_g, cbl_xs. simpl. split; unfold cbl_D; field; lra. Qed.

Lemma cbl_g_lip (x t : nat -> R) :
  nrm 1 (vsub (cbl_g x t) (ksv_gbar cbl_g (cbl_xs a b) t)) <= cbl_Lg * nrm 1 (vsub x (cbl_xs a b t)).
Proof.
  apply cbl_nrm_le; [apply sqrt_pos |].
  unfold cbl_Lg. rewrite sqrt_sqrt by (assert (K1 := cbl_sq_nonneg (a - 1)); assert (K2 := cbl_sq_nonneg (b + 1)); lra).
  assert (E0 : vsub (cbl_g x t) (ksv_gbar cbl_g (cbl_xs a b) t) 0%nat
               = (a - 1) * vsub x (cbl_xs a b t) 1%nat) by (unfold vsub, ksv_gbar, cbl_g; ring).
  assert (Eq1 : vsub (cbl_g x t) (ksv_gbar cbl_g (cbl_xs a b) t) 1%nat
               = (b + 1) * vsub x (cbl_xs a b t) 0%nat) by (unfold vsub, ksv_gbar, cbl_g; ring).
  rewrite !cbl_nsq2, E0, Eq1.
  set (w0 := vsub x (cbl_xs a b t) 0%nat). set (w1 := vsub x (cbl_xs a b t) 1%nat).
  assert (K0 := cbl_row_cs 0 (a - 1) w0 w1). assert (K1 := cbl_row_cs (b + 1) 0 w0 w1).
  replace (0 * w0 + (a - 1) * w1) with ((a - 1) * w1) in K0 by ring.
  replace ((b + 1) * w0 + 0 * w1) with ((b + 1) * w0) in K1 by ring.
  lra.
Qed.

Lemma cbl_gbar_lip (t t' : nat -> R) :
  nrm 1 (vsub (ksv_gbar cbl_g (cbl_xs a b) t) (ksv_gbar cbl_g (cbl_xs a b) t'))
  <= cbl_Lgb * nrm 1 (vsub t t').
Proof.
  assert (HD0 := cbl_D_pos a b HD).
  set (S := (1 - b) * (1 - b) + (a - 1) * (a - 1) + (1 + b) * (1 + b) + (1 + a) * (1 + a)).
  assert (HS : 0 <= S).
  { unfold S. assert (K1 := cbl_sq_nonneg (1 - b)). assert (K2 := cbl_sq_nonneg (a - 1)).
    assert (K3 := cbl_sq_nonneg (1 + b)). assert (K4 := cbl_sq_nonneg (1 + a)). lra. }
  apply cbl_nrm_le.
  - unfold cbl_Lgb. fold S. apply Rmult_le_pos; [apply sqrt_pos | left; apply Rinv_0_lt_compat; lra].
  - rewrite !cbl_nsq2. unfold vsub.
    destruct (cbl_gbar_formula t) as [A0 A1]. destruct (cbl_gbar_formula t') as [B0 B1].
    rewrite A0, A1, B0, B1.
    set (u0 := t 0%nat - t' 0%nat). set (u1 := t 1%nat - t' 1%nat).
    assert (E : ((1 - b) * t 0%nat + (a - 1) * t 1%nat) / cbl_D a b
                  - ((1 - b) * t' 0%nat + (a - 1) * t' 1%nat) / cbl_D a b
                = ((1 - b) * u0 + (a - 1) * u1) / cbl_D a b) by (unfold u0, u1; field; lra).
    assert (EF : ((1 + b) * t 0%nat + (1 + a) * t 1%nat) / cbl_D a b
                  - ((1 + b) * t' 0%nat + (1 + a) * t' 1%nat) / cbl_D a b
                = ((1 + b) * u0 + (1 + a) * u1) / cbl_D a b) by (unfold u0, u1; field; lra).
    rewrite E, EF.
    assert (EL : cbl_Lgb * cbl_Lgb = S * / (cbl_D a b * cbl_D a b)).
    { unfold cbl_Lgb. fold S.
      replace (sqrt S / cbl_D a b * (sqrt S / cbl_D a b))
        with (sqrt S * sqrt S * / (cbl_D a b * cbl_D a b)) by (field; lra).
      rewrite sqrt_sqrt by exact HS. reflexivity. }
    rewrite EL.
    replace (((1 - b) * u0 + (a - 1) * u1) / cbl_D a b * (((1 - b) * u0 + (a - 1) * u1) / cbl_D a b)
             + ((1 + b) * u0 + (1 + a) * u1) / cbl_D a b * (((1 + b) * u0 + (1 + a) * u1) / cbl_D a b))
      with ((((1 - b) * u0 + (a - 1) * u1) * ((1 - b) * u0 + (a - 1) * u1)
             + ((1 + b) * u0 + (1 + a) * u1) * ((1 + b) * u0 + (1 + a) * u1)) * / (cbl_D a b * cbl_D a b))
      by (field; lra).
    replace (S * / (cbl_D a b * cbl_D a b) * (u0 * u0 + u1 * u1))
      with (S * (u0 * u0 + u1 * u1) * / (cbl_D a b * cbl_D a b)) by ring.
    apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; nra |].
    assert (K0 := cbl_row_cs (1 - b) (a - 1) u0 u1). assert (K1 := cbl_row_cs (1 + b) (1 + a) u0 u1).
    unfold S. lra.
Qed.

Lemma cbl_Lgb_pos : 0 < cbl_Lgb.
Proof.
  assert (HD0 := cbl_D_pos a b HD). unfold cbl_Lgb.
  apply Rdiv_lt_0_compat; [| lra]. apply sqrt_lt_R0.
  assert (K1 := cbl_sq_nonneg (1 - b)). assert (K3 := cbl_sq_nonneg (1 + b)).
  assert (K2 : 0 <= (a - 1) * (a - 1) + (1 + a) * (1 + a) - 2)
    by (replace ((a - 1) * (a - 1) + (1 + a) * (1 + a) - 2) with (2 * (a * a)) by ring;
        assert (K := cbl_sq_nonneg a); lra).
  lra.
Qed.

Lemma cbl_gbar_zero : forall i, ksv_gbar cbl_g (cbl_xs a b) (fun _ => 0) i = 0 \/ (1 < i)%nat.
Proof.
  intros i. destruct i as [|[|i]].
  - left. destruct (cbl_gbar_formula (fun _ => 0)) as [E _]. rewrite E. unfold Rdiv. ring.
  - left. destruct (cbl_gbar_formula (fun _ => 0)) as [_ E]. rewrite E. unfold Rdiv. ring.
  - right. lia.
Qed.

Lemma cbl_gbar_linear_bound (t : nat -> R) :
  nrm 1 (ksv_gbar cbl_g (cbl_xs a b) t) <= cbl_Lgb * nrm 1 t.
Proof.
  assert (H := cbl_gbar_lip t (fun _ => 0)).
  rewrite (ksv_nrm_ext 1 (vsub _ _) (ksv_gbar cbl_g (cbl_xs a b) t)) in H.
  - rewrite (ksv_nrm_ext 1 (vsub t (fun _ => 0)) t) in H; [exact H |].
    intros i Hi. unfold vsub. ring.
  - intros i Hi. unfold vsub. destruct (cbl_gbar_zero i) as [E | E]; [rewrite E; ring | lia].
Qed.

End PlanarSlowField.

(* ---- the planar two-timescale game: every hypothesis but the fast ball, the bounded tube and
   the slow trajectory is proved ---- *)
Section PlanarGameTracking.
Variables a b : R.
Hypothesis HD : a * b < 1.
Variable Kset : (nat -> R) -> Prop.
Variable th : R -> (nat -> R).
Variables eta eta_s r RK tf r_th : R.
Variables x0 th0 : nat -> R.

Local Notation Fx := (cbl_Fx a b eta).
Local Notation xs := (cbl_xs a b).
Local Notation g := (cbl_g a b).
Local Notation xk k := (ksv_x Fx g eta_s x0 th0 k).
Local Notation thk k := (ksv_th Fx g eta_s x0 th0 k).
Local Notation gbar := (ksv_gbar g xs).
Local Notation Gb := (cbl_Lgb a b * RK).
Local Notation Gg := (cbl_Lg a b * (cbl_taui a b * r) + cbl_Lgb a b * RK).

Hypothesis Heta : 0 < eta.
Hypothesis Hmax : eta <= cbl_eta_max a b.
Hypothesis Heta_s : 0 < eta_s.
Hypothesis Hr_th : 0 <= r_th.
(* on the cycle branch the iterates may leave every ball eventually: only the horizon is assumed *)
Hypothesis Hball : forall k, INR k * eta_s <= tf ->
  nrm 1 (kss_tapp (cbl_T a b) 1 (vsub (xk k) (xs (thk k)))) <= r.
Hypothesis HK : forall t, Kset t -> nrm 1 t <= RK.
Hypothesis Htube : forall s t, 0 <= s <= tf -> nrm 1 (vsub t (th s)) <= r_th -> Kset t.
Hypothesis Hode : forall s, 0 <= s <= tf -> forall i, (i <= 1)%nat ->
  derivable_pt_lim (fun u => th u i) s (- gbar (th s) i).
Hypothesis Hstart : forall i, (i <= 1)%nat -> th0 i = th 0 i.
Hypothesis Hsmall : kss_bound_data (cbl_c a b) eta eta_s (cbl_Lg a b * cbl_taui a b) (cbl_Lgb a b) Gb tf
                      (cbl_tau a b * nrm 1 (vsub x0 (xs th0))) ((cbl_tau a b * cbl_Lxs a b) * Gg)
                    <= r_th.

Theorem planar_game_tracking (k : nat) : INR k * eta_s <= tf ->
  nrm 1 (vsub (thk k) (th (INR k * eta_s)))
    <= kss_bound_data (cbl_c a b) eta eta_s (cbl_Lg a b * cbl_taui a b) (cbl_Lgb a b) Gb tf
         (cbl_tau a b * nrm 1 (vsub x0 (xs th0))) ((cbl_tau a b * cbl_Lxs a b) * Gg)
  /\ nrm 1 (vsub (xk k) (xs (thk k)))
    <= cbl_taui a b * ((1 - cbl_c a b * eta / 2) ^ k * (cbl_tau a b * nrm 1 (vsub x0 (xs th0)))
               + (2 * ((cbl_tau a b * cbl_Lxs a b) * Gg) / cbl_c a b) * (eta_s / eta)).
Proof.
  intros Hk.
  assert (HLg : 0 <= cbl_Lg a b) by apply sqrt_pos.
  assert (HLgb := cbl_Lgb_pos a b HD).
  assert (Hglip : forall x t, Kset t -> nrm 1 (vsub x (xs t)) <= cbl_taui a b * r ->
            nrm 1 (vsub (g x t) (gbar t)) <= cbl_Lg a b * nrm 1 (vsub x (xs t)))
    by (intros x t _ _; apply cbl_g_lip).
  assert (Hgblip : forall t t', Kset t -> Kset t' ->
            nrm 1 (vsub (gbar t) (gbar t')) <= cbl_Lgb a b * nrm 1 (vsub t t'))
    by (intros t t' _ _; apply cbl_gbar_lip; exact HD).
  assert (Hgbb : forall t, Kset t -> nrm 1 (gbar t) <= Gb).
  { intros t Ht. eapply Rle_trans; [apply cbl_gbar_linear_bound; exact HD |].
    apply Rmult_le_compat_l; [lra | apply HK; exact Ht]. }
  assert (Hgb : forall x t, Kset t -> nrm 1 (vsub x (xs t)) <= cbl_taui a b * r -> nrm 1 (g x t) <= Gg).
  { intros x t Ht Hx.
    assert (Htri : nrm 1 (g x t) <= nrm 1 (vsub (g x t) (gbar t)) + nrm 1 (gbar t)).
    { rewrite (ksv_nrm_ext 1 (g x t) (vsub (g x t) (fun _ => 0)))
        by (intros i Hi; unfold vsub; ring).
      eapply Rle_trans; [apply (nrm_triangle3 1 (g x t) (gbar t) (fun _ => 0)) |].
      rewrite (ksv_nrm_ext 1 (vsub (gbar t) (fun _ => 0)) (gbar t)) by (intros i Hi; unfold vsub; ring).
      lra. }
    assert (H1 := Hglip x t Ht Hx).
    assert (cbl_Lg a b * nrm 1 (vsub x (xs t)) <= cbl_Lg a b * (cbl_taui a b * r))
      by (apply Rmult_le_compat_l; assumption).
    assert (H2 := Hgbb t Ht). lra. }
  exact (planar_fast_layer_tracking a b HD g Kset th eta eta_s r (cbl_Lg a b) (cbl_Lgb a b) Gg Gb tf
           r_th x0 th0 Heta Hmax Heta_s HLg HLgb Hr_th Hball Hglip Hgb Hgblip Hgbb Htube Hode
           Hstart Hsmall k Hk).
Qed.

End PlanarGameTracking.

