(**********************************************************************)
(* WeightDecayObservableDynamics.v  (2026-10-25)                      *)
(*                                                                    *)
(* The differential-equation reading of the reduced law, scalar       *)
(* instance R=2, c=(+1,-1), T=1, slow field (wd_q, wd_k) of           *)
(* WeightDecaySetsTheBasinRadius.v.  That file proves the identities; *)
(* this one proves what they say about trajectories.                  *)
(*   balance_decays_exponentially: along every solution the imbalance *)
(*     B = q^2 - k^2 is exactly B(0) e^{-2 mu t} (wo_linear_decay).   *)
(*   balanced_branch_is_invariant, antibalanced_branch_is_invariant:  *)
(*     q = k and q = -k stay so (wo_stays_zero, |tanh| < 1).          *)
(*   observable_general_law: u' = (q^2+k^2) tanh u - 2 mu u off any  *)
(*     slice; observable_on_the_antibalanced_branch: on q = -k,       *)
(*     u' = -2u(tanh u + mu); antibalanced_threshold(_is_the_mirror): *)
(*     its threshold is -artanh(mu), the same basin |u| < artanh(mu). *)
(*   wo_dq_wdq, wo_dk_wdq, wo_dq_wdk, wo_dk_wdk: the four partials;   *)
(*     eigenvalues_at_the_basin_boundary: at q = k = s0 with          *)
(*     tanh(s0^2) = mu the Jacobian is [[a,b],[b,a]], eigenvalue      *)
(*     2u*(1-mu^2) along the slice and -2mu across it (a saddle);     *)
(*     jacobian_at_the_origin: -mu I.                                 *)
(*                                                                    *)
(* Nothing admitted, no axioms of its own.                            *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.RelaxationGlobalContraction.
Require Import Libertad.TanhBoundGlobalContraction.
Require Import Libertad.UniformDecreaseRate.
Require Import Libertad.BalanceContractsAlongTheSlowStep.
Require Import Libertad.WeightDecaySetsTheBasinRadius.
Open Scope R_scope.

(* ---------- one-variable ODE facts ---------- *)

Lemma wo_exp_deriv (k t : R) : derivable_pt_lim (fun s => exp (k * s)) t (k * exp (k * t)).
Proof.
  assert (Hlin : derivable_pt_lim (fun s => k * s) t k).
  { assert (H := derivable_pt_lim_scal (fun s => s) k t 1 (derivable_pt_lim_id t)).
    unfold mult_real_fct in H. replace (k * 1) with k in H by ring. exact H. }
  assert (Hc := derivable_pt_lim_comp (fun s => k * s) exp t k (exp (k * t)) Hlin (derivable_pt_lim_exp (k * t))).
  unfold comp in Hc. replace (exp (k * t) * k) with (k * exp (k * t)) in Hc by ring. exact Hc.
Qed.

(* a function with derivative 0 everywhere is constant *)
Lemma wo_const (f : R -> R) : (forall t, derivable_pt_lim f t 0) -> forall t, f t = f 0.
Proof.
  intros H t. destruct (Rtotal_order 0 t) as [Hp | [<- | Hn]].
  - destruct (MVT_cor2 f (fun _ => 0) 0 t Hp (fun c _ => H c)) as [c [Hc _]]. lra.
  - reflexivity.
  - destruct (MVT_cor2 f (fun _ => 0) t 0 Hn (fun c _ => H c)) as [c [Hc _]]. lra.
Qed.

(* B' = -a B  ==>  B(t) = B(0) e^{-a t}: the identity read as exponential decay *)
Theorem wo_linear_decay (B : R -> R) (a : R) :
  (forall t, derivable_pt_lim B t (- a * B t)) -> forall t, B t = B 0 * exp (- a * t).
Proof.
  intros HB t.
  set (f := fun s => B s * exp (a * s)).
  assert (Hf : forall s, derivable_pt_lim f s 0).
  { intro s. pose proof (derivable_pt_lim_mult B (fun s => exp (a * s)) s _ _ (HB s) (wo_exp_deriv a s)) as H.
    unfold mult_fct in H. replace (- a * B s * exp (a * s) + B s * (a * exp (a * s))) with 0 in H by ring. exact H. }
  pose proof (wo_const f Hf t) as Ht. unfold f in Ht. rewrite Rmult_0_r, exp_0, Rmult_1_r in Ht.
  replace (B t) with (B t * exp (a * t) * exp (- a * t)).
  - rewrite Ht. reflexivity.
  - rewrite Rmult_assoc, <- exp_plus. replace (a * t + - a * t) with 0 by ring. rewrite exp_0. ring.
Qed.

(* s' = h s with |h| <= c and s(0) = 0  ==>  s = 0 forward in time *)
Lemma wo_stays_zero (s h : R -> R) (c : R) :
  0 <= c -> (forall t, derivable_pt_lim s t (h t * s t)) -> (forall t, Rabs (h t) <= c) -> s 0 = 0 ->
  forall t, 0 <= t -> s t = 0.
Proof.
  intros Hc Hs Hh H0 t Ht.
  set (V := fun r => s r * s r * exp (- (2 * c) * r)).
  assert (HV : forall r, derivable_pt_lim V r ((2 * h r * (s r * s r) - 2 * c * (s r * s r)) * exp (- (2 * c) * r))).
  { intro r. pose proof (derivable_pt_lim_mult s s r _ _ (Hs r) (Hs r)) as Hss. unfold mult_fct in Hss.
    pose proof (derivable_pt_lim_mult (fun r => s r * s r) (fun r => exp (- (2 * c) * r)) r _ _ Hss (wo_exp_deriv (- (2 * c)) r)) as H.
    unfold mult_fct in H. unfold V.
    replace ((2 * h r * (s r * s r) - 2 * c * (s r * s r)) * exp (- (2 * c) * r))
      with ((h r * s r * s r + s r * (h r * s r)) * exp (- (2 * c) * r) + s r * s r * (- (2 * c) * exp (- (2 * c) * r))) by ring.
    exact H. }
  destruct (Rle_lt_or_eq_dec 0 t Ht) as [Hp | <-]; [| exact H0].
  destruct (MVT_cor2 V _ 0 t Hp (fun r _ => HV r)) as [r [Hr Hrin]].
  assert (Hneg : (2 * h r * (s r * s r) - 2 * c * (s r * s r)) * exp (- (2 * c) * r) <= 0).
  { assert (Hsq : 0 <= s r * s r) by (pose proof (Rle_0_sqr (s r)); unfold Rsqr in *; lra).
    assert (h r <= c) by (pose proof (Rle_abs (h r)); pose proof (Hh r); lra).
    assert (h r * (s r * s r) <= c * (s r * s r)) by (apply Rmult_le_compat_r; lra).
    assert (0 < exp (- (2 * c) * r)) by apply exp_pos.
    assert ((2 * h r * (s r * s r) - 2 * c * (s r * s r)) <= 0) by lra.
    assert ((2 * h r * (s r * s r) - 2 * c * (s r * s r)) * exp (- (2 * c) * r) <= 0 * exp (- (2 * c) * r))
      by (apply Rmult_le_compat_r; lra).
    lra. }
  assert (HV0 : V 0 = 0) by (unfold V; rewrite H0; ring).
  assert (HVt : V t <= 0) by (assert (0 * (t - 0) = 0) by ring; nra).
  unfold V in HVt. assert (0 < exp (- (2 * c) * t)) by apply exp_pos.
  assert (s t * s t <= 0) by nra.
  pose proof (Rle_0_sqr (s t)). unfold Rsqr in *. nra.
Qed.

(* ---------- the slow ODE of the scalar instance, theta = (q, k) ---------- *)

Lemma wo_sq_deriv (f : R -> R) (t l : R) :
  derivable_pt_lim f t l -> derivable_pt_lim (fun s => f s * f s) t (2 * f t * l).
Proof.
  intro H. pose proof (derivable_pt_lim_mult f f t l l H H) as Hm. unfold mult_fct in Hm.
  replace (2 * f t * l) with (l * f t + f t * l) by ring. exact Hm.
Qed.

Lemma wo_tanh_comp (f : R -> R) (t l : R) :
  derivable_pt_lim f t l -> derivable_pt_lim (fun s => mytanh (f s)) t ((1 - mytanh (f t) * mytanh (f t)) * l).
Proof.
  intro H. pose proof (derivable_pt_lim_comp f mytanh t l _ H (mytanh_derivable (f t))) as C.
  unfold comp in C. exact C.
Qed.

Section SlowODE.

Variable mu : R.
Variables q k : R -> R.
Hypothesis Hq : forall t, derivable_pt_lim q t (wd_q mytanh mu (q t) (k t)).
Hypothesis Hk : forall t, derivable_pt_lim k t (wd_k mytanh mu (q t) (k t)).

(* the gauge-fixing is exponential: B(t) = B(0) e^{-2 mu t}, not only dB/dt = -2 mu B *)
Theorem balance_decays_exponentially (t : R) :
  rule_balance (q t) (k t) = rule_balance (q 0) (k 0) * exp (- (2 * mu) * t).
Proof.
  apply (wo_linear_decay (fun s => rule_balance (q s) (k s)) (2 * mu)). intro s.
  unfold rule_balance.
  pose proof (derivable_pt_lim_minus _ _ s _ _ (wo_sq_deriv q s _ (Hq s)) (wo_sq_deriv k s _ (Hk s))) as H.
  unfold minus_fct in H.
  pose proof (balance_decays_at_rate_two_mu mytanh mu (q s) (k s)) as E. unfold rule_balance in E.
  replace (- (2 * mu) * (q s * q s - k s * k s)) with
          (2 * q s * wd_q mytanh mu (q s) (k s) - 2 * k s * wd_k mytanh mu (q s) (k s)) by (rewrite E; ring).
  exact H.
Qed.

Lemma wo_h_bound (t : R) : Rabs (mytanh (q t * k t) - mu) <= 1 + Rabs mu.
Proof.
  pose proof (mytanh_gt_m1 (q t * k t)) as H1. pose proof (mytanh_lt_1 (q t * k t)) as H2.
  apply Rle_trans with (Rabs (mytanh (q t * k t)) + Rabs mu).
  - unfold Rminus. pose proof (Rabs_triang (mytanh (q t * k t)) (- mu)) as T. rewrite Rabs_Ropp in T. exact T.
  - assert (Rabs (mytanh (q t * k t)) <= 1) by (apply Rabs_le; lra). lra.
Qed.

(* the two branches of zero imbalance are invariant *)
Theorem antibalanced_branch_is_invariant : q 0 + k 0 = 0 -> forall t, 0 <= t -> q t + k t = 0.
Proof.
  intros H0 t Ht.
  apply (wo_stays_zero (fun s => q s + k s) (fun s => mytanh (q s * k s) - mu) (1 + Rabs mu)); auto.
  - pose proof (Rabs_pos mu). lra.
  - intro s. pose proof (derivable_pt_lim_plus q k s _ _ (Hq s) (Hk s)) as H. unfold plus_fct in H.
    replace ((mytanh (q s * k s) - mu) * (q s + k s)) with (wd_q mytanh mu (q s) (k s) + wd_k mytanh mu (q s) (k s))
      by (unfold wd_q, wd_k; ring).
    exact H.
  - intro s. apply wo_h_bound.
Qed.

Theorem balanced_branch_is_invariant : q 0 - k 0 = 0 -> forall t, 0 <= t -> q t - k t = 0.
Proof.
  intros H0 t Ht.
  apply (wo_stays_zero (fun s => q s - k s) (fun s => - (mytanh (q s * k s) + mu)) (1 + Rabs mu)); auto.
  - pose proof (Rabs_pos mu). lra.
  - intro s. pose proof (derivable_pt_lim_minus q k s _ _ (Hq s) (Hk s)) as H. unfold minus_fct in H.
    replace (- (mytanh (q s * k s) + mu) * (q s - k s)) with (wd_q mytanh mu (q s) (k s) - wd_k mytanh mu (q s) (k s))
      by (unfold wd_q, wd_k; ring).
    exact H.
  - intro s. rewrite Rabs_Ropp. pose proof (mytanh_gt_m1 (q s * k s)) as H1. pose proof (mytanh_lt_1 (q s * k s)) as H2.
    apply Rle_trans with (Rabs (mytanh (q s * k s)) + Rabs mu); [apply Rabs_triang |].
    assert (Rabs (mytanh (q s * k s)) <= 1) by (apply Rabs_le; lra). lra.
Qed.

End SlowODE.

(* ---------- the observable on each branch ---------- *)

(* the general law, off any slice: u' = (q^2 + k^2) tanh u - 2 mu u *)
Theorem observable_general_law (mu q k : R) :
  wd_q mytanh mu q k * k + q * wd_k mytanh mu q k = (q * q + k * k) * mytanh (q * k) - 2 * mu * (q * k).
Proof. unfold wd_q, wd_k. ring. Qed.

(* on q = -k, q^2 + k^2 = -2u: u' = -2u (tanh u + mu) *)
Theorem observable_on_the_antibalanced_branch (mu k : R) :
  wd_q mytanh mu (- k) k * k + (- k) * wd_k mytanh mu (- k) k
    = - 2 * (- k * k) * (mytanh (- k * k) + mu).
Proof. rewrite observable_general_law. ring. Qed.

(* its threshold is -artanh(mu), the mirror of the balanced one: same basin |u| < artanh(mu) *)
Theorem antibalanced_threshold (mu u : R) :
  u < 0 -> (0 < - 2 * u * (mytanh u + mu) <-> - mu < mytanh u).
Proof. intro Hu. split; intro H; nra. Qed.

Theorem antibalanced_threshold_is_the_mirror (mu u : R) :
  mytanh u = - mu <-> mytanh (- u) = mu.
Proof. rewrite mytanh_odd. split; intro H; lra. Qed.

(* ---------- the linearization: eigenvalues of the decayed field ---------- *)

Lemma wo_lin (c : R) (t : R) : derivable_pt_lim (fun x => x * c) t c.
Proof.
  pose proof (derivable_pt_lim_mult (fun x => x) (fun _ => c) t 1 0 (derivable_pt_lim_id t) (derivable_pt_lim_const c t)) as H.
  unfold mult_fct in H. replace (1 * c + t * 0) with c in H by ring. exact H.
Qed.

Lemma wo_lin_l (c : R) (t : R) : derivable_pt_lim (fun x => c * x) t c.
Proof.
  pose proof (derivable_pt_lim_scal (fun x => x) c t 1 (derivable_pt_lim_id t)) as H.
  unfold mult_real_fct in H. replace (c * 1) with c in H by ring. exact H.
Qed.

Definition wo_d (x : R) : R := 1 - mytanh x * mytanh x.

(* the four partial derivatives of the slow field (wd_q, wd_k) *)
Lemma wo_dq_wdq (mu q0 k0 : R) :
  derivable_pt_lim (fun x => wd_q mytanh mu x k0) q0 (k0 * (wo_d (q0 * k0) * k0) - mu).
Proof.
  unfold wd_q, wo_d.
  pose proof (wo_tanh_comp (fun x => x * k0) q0 k0 (wo_lin k0 q0)) as T. cbv beta in T.
  pose proof (derivable_pt_lim_scal _ k0 q0 _ T) as T1. unfold mult_real_fct in T1.
  pose proof (derivable_pt_lim_minus _ _ q0 _ _ T1 (wo_lin_l mu q0)) as H. unfold minus_fct in H. exact H.
Qed.

Lemma wo_dk_wdq (mu q0 k0 : R) :
  derivable_pt_lim (fun y => wd_q mytanh mu q0 y) k0 (mytanh (q0 * k0) + k0 * (wo_d (q0 * k0) * q0)).
Proof.
  unfold wd_q, wo_d.
  pose proof (wo_tanh_comp (fun y => q0 * y) k0 q0 (wo_lin_l q0 k0)) as T. cbv beta in T.
  pose proof (derivable_pt_lim_mult (fun y => y) (fun y => mytanh (q0 * y)) k0 1 _ (derivable_pt_lim_id k0) T) as M.
  unfold mult_fct in M.
  pose proof (derivable_pt_lim_minus _ _ k0 _ _ M (derivable_pt_lim_const (mu * q0) k0)) as H. unfold minus_fct in H.
  replace (mytanh (q0 * k0) + k0 * ((1 - mytanh (q0 * k0) * mytanh (q0 * k0)) * q0))
    with (1 * mytanh (q0 * k0) + k0 * ((1 - mytanh (q0 * k0) * mytanh (q0 * k0)) * q0) - 0) by ring.
  exact H.
Qed.

Lemma wo_dq_wdk (mu q0 k0 : R) :
  derivable_pt_lim (fun x => wd_k mytanh mu x k0) q0 (mytanh (q0 * k0) + q0 * (wo_d (q0 * k0) * k0)).
Proof.
  unfold wd_k, wo_d.
  pose proof (wo_tanh_comp (fun x => x * k0) q0 k0 (wo_lin k0 q0)) as T. cbv beta in T.
  pose proof (derivable_pt_lim_mult (fun x => x) (fun x => mytanh (x * k0)) q0 1 _ (derivable_pt_lim_id q0) T) as M.
  unfold mult_fct in M.
  pose proof (derivable_pt_lim_minus _ _ q0 _ _ M (derivable_pt_lim_const (mu * k0) q0)) as H. unfold minus_fct in H.
  replace (mytanh (q0 * k0) + q0 * ((1 - mytanh (q0 * k0) * mytanh (q0 * k0)) * k0))
    with (1 * mytanh (q0 * k0) + q0 * ((1 - mytanh (q0 * k0) * mytanh (q0 * k0)) * k0) - 0) by ring.
  exact H.
Qed.

Lemma wo_dk_wdk (mu q0 k0 : R) :
  derivable_pt_lim (fun y => wd_k mytanh mu q0 y) k0 (q0 * (wo_d (q0 * k0) * q0) - mu).
Proof.
  unfold wd_k, wo_d.
  pose proof (wo_tanh_comp (fun y => q0 * y) k0 q0 (wo_lin_l q0 k0)) as T. cbv beta in T.
  pose proof (derivable_pt_lim_scal _ q0 k0 _ T) as T1. unfold mult_real_fct in T1.
  pose proof (derivable_pt_lim_minus _ _ k0 _ _ T1 (wo_lin_l mu k0)) as H. unfold minus_fct in H. exact H.
Qed.

(* at the basin boundary q = k = s0, s0^2 = u* with tanh u* = mu, the Jacobian is [[a, b], [b, a]]
   with a = u*(1-mu^2) - mu, b = u*(1-mu^2) + mu: along the slice (1,1) the eigenvalue is
   2u*(1-mu^2) > 0, across it (1,-1) it is -2mu: a saddle, the frontier of the basin *)
Theorem eigenvalues_at_the_basin_boundary (mu s0 : R) :
  mytanh (s0 * s0) = mu ->
  let a := s0 * (wo_d (s0 * s0) * s0) - mu in
  let b := mytanh (s0 * s0) + s0 * (wo_d (s0 * s0) * s0) in
  a + b = 2 * (s0 * s0) * (1 - mu * mu) /\ a - b = - 2 * mu.
Proof. intros Ht a b. unfold a, b, wo_d. rewrite Ht. split; ring. Qed.

(* at the origin the Jacobian is -mu I: the null rule is a node with rate mu *)
Theorem jacobian_at_the_origin (mu : R) :
  0 * (wo_d (0 * 0) * 0) - mu = - mu /\ mytanh (0 * 0) + 0 * (wo_d (0 * 0) * 0) = 0.
Proof.
  replace (0 * 0) with 0 by ring. rewrite mytanh_zero. split; ring.
Qed.
