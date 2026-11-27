(*
 * ConstantStepTrackingSharp.v -- constant-step tracking: the sharp off-equilibrium term, and
 * the theorem in linear coordinates (2026-11-26).
 *
 * ConstantStepTrackingVector.v proves the constant-step tracking theorem in R^n, Euclidean
 * norm, with the slow bound exp(Lgb tf)(Lg (d0 + D) / Lgb + M2 eta_s/(2 Lgb)), where
 * d0 = ||x_0 - x*(theta_0)|| and D = (2 Lxs Gg / c)(eta_s/eta). The term exp(Lgb tf) Lg d0/Lgb
 * does not vanish with the step ratio: it bounds the fast residual delta_j by d0 at every step.
 * This file proves two refinements.
 *
 * (a) The sharp off-equilibrium term. The fast residual obeys
 *     delta_j <= rho^j d0 + D, rho = 1 - c eta/2, so the slow error obeys
 *     e_(j+1) <= (1 + a) e_j + beta rho^j + b,  a = eta_s Lgb, beta = eta_s Lg d0,
 *     b = eta_s Lg D + M2 eta_s^2/2.
 *   Unrolled, the forcing beta rho^j is weighted by (1+a)^(k-1-j) <= (1+a)^k, and its sum is a
 *   geometric tail, sum_j rho^j <= 1/(1 - rho) = 2/(c eta). Without sums, the induction runs on
 *     e_k <= beta/(1-rho) ((1+a)^k - rho^k) + (b/a)((1+a)^k - 1)
 *   (kss_forced_gronwall): the step needs only a beta rho^k >= 0. With (1+a)^k <= exp(Lgb tf),
 *     e_k <= exp(Lgb tf) [ (2 Lg d0/c + 2 Lg Lxs Gg/(c Lgb)) (eta_s/eta) + Gb eta_s/2 ],
 *   which vanishes with eta_s/eta and eta_s; the off-equilibrium start costs
 *   exp(Lgb tf)(2 Lg d0/c)(eta_s/eta). (M2 = Lgb Gb, so M2 eta_s/(2 Lgb) = Gb eta_s/2.)
 *
 * (b) Any norm on the fast error. The fast half of the argument uses the norm of x - x*(theta)
 *   only through the triangle inequality and the four hypotheses that mention it (contraction
 *   of the fast map, the ball the fast iterates stay in, the Lipschitz constant of x*, and the
 *   Lipschitz constant of g in x). So the whole theorem holds for an arbitrary nonnegative
 *   function nu with the triangle inequality on differences (Section NuTracking). For a linear
 *   change of coordinates y = T x, nu(v) = ||T v||, with ||T v|| <= tau ||v|| and an inverse map
 *   with ||T^-1 w|| <= taui ||w||: the contraction is assumed in T-coordinates, the other
 *   hypotheses are Euclidean, and the constants transport as
 *     Lxs -> tau Lxs,  Lg -> taui Lg,  d0 -> tau d0,  the ball r -> the Euclidean ball taui r,
 *   so the slow bound carries the condition number tau taui (tracking_sharp_linear_coordinates).
 *   With T = P^(1/2) for P positive definite, nu is the norm ||x||_P = sqrt(x^T P x).
 *   kss_tapp_frobenius gives an admissible tau for any matrix: its Frobenius norm.
 *
 * - kss_forced_gronwall, kss_forced_gronwall_exp: the scalar recursion with a geometrically
 *   decaying forcing.
 * - kss_tracking_nu: both tracking bounds for an arbitrary fast-error norm nu, with the
 *   slow iterates derived to stay in the r_th-tube K.
 * - tracking_sharp_euclidean: the Euclidean instance, the hypotheses of k14_tracking_vector with
 *   the sharp bound.
 * - tracking_sharp_linear_coordinates: the instance nu = ||T .||, constants transported.
 *
 * Axioms: those of Coq.Reals plus classic, through the stdlib mean value theorem in
 * ksv_euler_truncation. Names carry the prefix kss_.
 *
 * 27 Qed, 0 Admitted.
 *)
Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Require Import Libertad.ConstantStepTrackingLemma.
Require Import Libertad.EulerTruncationFromLipschitz.
Require Import Libertad.ConstantStepTrackingVector.

Open Scope R_scope.

(* ---- (a) scalar: Gronwall with a geometrically decaying forcing ---- *)
Lemma kss_forced_gronwall (a rho beta b : R) (e : nat -> R) (k : nat) :
  0 < a -> 0 <= rho -> rho < 1 -> 0 <= beta -> 0 <= b -> e 0%nat = 0 ->
  (forall j, (j < k)%nat -> e (S j) <= (1 + a) * e j + beta * rho ^ j + b) ->
  e k <= beta / (1 - rho) * ((1 + a) ^ k - rho ^ k) + b / a * ((1 + a) ^ k - 1).
Proof.
  intros Ha Hr0 Hr1 Hbeta Hb He0. induction k as [| k IH]; intros Hrec.
  - simpl. rewrite He0.
    replace (beta / (1 - rho) * (1 - 1) + b / a * (1 - 1)) with 0 by (field; split; lra).
    lra.
  - assert (Hk := IH (fun j Hj => Hrec j ltac:(lia))).
    assert (Hs := Hrec k ltac:(lia)).
    change ((1 + a) ^ S k) with ((1 + a) * (1 + a) ^ k).
    change (rho ^ S k) with (rho * rho ^ k).
    set (X := (1 + a) ^ k) in *. set (Y := rho ^ k) in *.
    assert (HY : 0 <= Y) by (unfold Y; apply pow_le; lra).
    assert (Hm : (1 + a) * e k <= (1 + a) * (beta / (1 - rho) * (X - Y) + b / a * (X - 1)))
      by (apply Rmult_le_compat_l; lra).
    assert (Hpos : 0 <= a * beta * Y / (1 - rho)).
    { unfold Rdiv. apply Rmult_le_pos.
      - apply Rmult_le_pos; [apply Rmult_le_pos |]; lra.
      - apply Rlt_le, Rinv_0_lt_compat; lra. }
    assert (Heq : (1 + a) * (beta / (1 - rho) * (X - Y) + b / a * (X - 1)) + beta * Y + b
                  = beta / (1 - rho) * ((1 + a) * X - rho * Y) + b / a * ((1 + a) * X - 1)
                    - a * beta * Y / (1 - rho)).
    { field. split; lra. }
    lra.
Qed.

Lemma kss_forced_gronwall_exp (L eta_s rho beta b tf : R) (e : nat -> R) (k : nat) :
  0 < L -> 0 < eta_s -> 0 <= rho -> rho < 1 -> 0 <= beta -> 0 <= b -> e 0%nat = 0 ->
  INR k * eta_s <= tf ->
  (forall j, (j < k)%nat -> e (S j) <= (1 + eta_s * L) * e j + beta * rho ^ j + b) ->
  e k <= exp (L * tf) * (beta / (1 - rho) + b / (eta_s * L)).
Proof.
  intros HL He Hr0 Hr1 Hbeta Hb He0 Hk Hrec.
  assert (Ha : 0 < eta_s * L) by (apply Rmult_lt_0_compat; lra).
  assert (H := kss_forced_gronwall (eta_s * L) rho beta b e k Ha Hr0 Hr1 Hbeta Hb He0 Hrec).
  assert (Hpow := pow_one_plus_le_exp (eta_s * L) k ltac:(lra)).
  assert (Hexp : exp (INR k * (eta_s * L)) <= exp (L * tf)) by (apply exp_le_mono; nra).
  set (X := (1 + eta_s * L) ^ k) in *.
  assert (HY : 0 <= rho ^ k) by (apply pow_le; lra).
  assert (Hc1 : 0 <= beta / (1 - rho))
    by (unfold Rdiv; apply Rmult_le_pos; [lra | apply Rlt_le, Rinv_0_lt_compat; lra]).
  assert (Hc2 : 0 <= b / (eta_s * L))
    by (unfold Rdiv; apply Rmult_le_pos; [lra | apply Rlt_le, Rinv_0_lt_compat; lra]).
  assert (H1 : 0 <= beta / (1 - rho) * rho ^ k) by (apply Rmult_le_pos; assumption).
  assert (H2 : (beta / (1 - rho) + b / (eta_s * L)) * X
               <= (beta / (1 - rho) + b / (eta_s * L)) * exp (L * tf))
    by (apply Rmult_le_compat_l; lra).
  nra.
Qed.

(* the sharp slow bound, written in the data: it is linear in eta_s/eta and eta_s *)
Definition kss_bound_data (c eta eta_s Lg Lgb Gb tf d0 B : R) : R :=
  exp (Lgb * tf) * ((2 * Lg * d0 / c + 2 * Lg * B / (c * Lgb)) * (eta_s / eta) + Gb * eta_s / 2).

Lemma kss_bound_data_mono_d0 (c eta eta_s Lg Lgb Gb tf d0 d0' B : R) :
  0 < c -> 0 < eta -> 0 <= eta_s -> 0 <= Lg -> d0 <= d0' ->
  kss_bound_data c eta eta_s Lg Lgb Gb tf d0 B <= kss_bound_data c eta eta_s Lg Lgb Gb tf d0' B.
Proof.
  intros Hc He Hs HLg Hd. unfold kss_bound_data.
  apply Rmult_le_compat_l; [left; apply exp_pos |].
  assert (Hq : 0 <= eta_s / eta)
    by (unfold Rdiv; apply Rmult_le_pos; [lra | apply Rlt_le, Rinv_0_lt_compat; lra]).
  assert (H1 : 2 * Lg * d0 / c <= 2 * Lg * d0' / c).
  { unfold Rdiv. apply Rmult_le_compat_r; [apply Rlt_le, Rinv_0_lt_compat; lra |].
    apply Rmult_le_compat_l; lra. }
  assert (H2 : (2 * Lg * d0 / c) * (eta_s / eta) <= (2 * Lg * d0' / c) * (eta_s / eta))
    by (apply Rmult_le_compat_r; assumption).
  nra.
Qed.

(* ---- (b) the tracking theorem for an arbitrary norm nu on the fast error ---- *)
Section NuTracking.
Variables nx n : nat.
Variable Fx : (nat -> R) -> (nat -> R) -> (nat -> R).   (* the fast Euler map *)
Variable g : (nat -> R) -> (nat -> R) -> (nat -> R).    (* the slow field *)
Variable xs : (nat -> R) -> (nat -> R).                  (* the fast equilibrium x*(theta) *)
Variable Kset : (nat -> R) -> Prop.
Variable th : R -> (nat -> R).                           (* the slow ODE trajectory *)
Variable nu : (nat -> R) -> R.                           (* the norm on the fast error *)
Variables c eta eta_s r Lxs Lg Lgb Gg Gb tf r_th : R.
Variables x0 th0 : nat -> R.

Local Notation xk k := (ksv_x Fx g eta_s x0 th0 k).
Local Notation thk k := (ksv_th Fx g eta_s x0 th0 k).
Local Notation gbar := (ksv_gbar g xs).

Hypothesis Hc : 0 < c.
Hypothesis Heta : 0 < eta.
Hypothesis Heta_s : 0 < eta_s.
Hypothesis Hce : c * eta / 2 < 1.
Hypothesis HLxs : 0 <= Lxs.
Hypothesis HLg : 0 <= Lg.
Hypothesis HLgb : 0 < Lgb.
Hypothesis Hnu_nonneg : forall v, 0 <= nu v.
Hypothesis Hnu_tri : forall a b d, nu (vsub a d) <= nu (vsub a b) + nu (vsub b d).
(* the fast map contracts toward x*(theta) on the nu-ball of radius r, uniformly on K,
   and the fast iterates stay in that ball on the horizon [0, tf] (not at every step) *)
Hypothesis Hcontr : forall x t, Kset t -> nu (vsub x (xs t)) <= r ->
  nu (vsub (Fx x t) (xs t)) <= (1 - c * eta) * nu (vsub x (xs t)).
Hypothesis Hball : forall k, INR k * eta_s <= tf -> nu (vsub (xk k) (xs (thk k))) <= r.
(* Lipschitz constants and bounds on K, the fast error measured by nu *)
Hypothesis Hxs_lip : forall t t', Kset t -> Kset t' ->
  nu (vsub (xs t) (xs t')) <= Lxs * nrm n (vsub t t').
Hypothesis Hg_lip : forall x t, Kset t -> nu (vsub x (xs t)) <= r ->
  nrm n (vsub (g x t) (gbar t)) <= Lg * nu (vsub x (xs t)).
Hypothesis Hg_bound : forall x t, Kset t -> nu (vsub x (xs t)) <= r -> nrm n (g x t) <= Gg.
Hypothesis Hgb_lip : forall t t', Kset t -> Kset t' ->
  nrm n (vsub (gbar t) (gbar t')) <= Lgb * nrm n (vsub t t').
Hypothesis Hgb_bound : forall t, Kset t -> nrm n (gbar t) <= Gb.
(* the slow ODE dtheta/dt = - gbar(theta) on [0, tf], started at theta_0 *)
Hypothesis Hode : forall s, 0 <= s <= tf -> forall i, (i <= n)%nat ->
  derivable_pt_lim (fun u => th u i) s (- gbar (th s) i).
Hypothesis Hstart : forall i, (i <= n)%nat -> th0 i = th 0 i.

Definition kss_delta (k : nat) : R := nu (vsub (xk k) (xs (thk k))).
Definition kss_d0 : R := kss_delta 0.
Definition kss_B : R := Lxs * Gg.
Definition kss_e (j : nat) : R := nrm n (vsub (thk j) (th (INR j * eta_s))).
Definition kss_bound : R := kss_bound_data c eta eta_s Lg Lgb Gb tf kss_d0 kss_B.

Lemma kss_d0_nonneg : 0 <= kss_d0.
Proof. apply Hnu_nonneg. Qed.

Section UpToN.
(* the slow iterates up to N are in K, and so is the trajectory; both are derived below *)
Variable N : nat.
Hypothesis Hiter_K : forall k, (k <= N)%nat -> Kset (thk k).
Hypothesis Htraj_K : forall s, 0 <= s <= tf -> Kset (th s).
(* the fast error in the ball up to N: derived below from Hball, on the horizon *)
Hypothesis Hball_N : forall k, (k <= N)%nat -> nu (vsub (xk k) (xs (thk k))) <= r.

Lemma kss_slow_step_norm (k : nat) : (k <= N)%nat ->
  nrm n (vsub (thk k) (thk (S k))) <= eta_s * Gg.
Proof.
  intros HkN. rewrite ksv_th_S.
  rewrite (ksv_nrm_ext n _ (ksv_scal eta_s (g (xk k) (thk k)))).
  - rewrite ksv_nrm_scal, Rabs_pos_eq by lra.
    apply Rmult_le_compat_l; [lra |]. apply Hg_bound; [apply Hiter_K; exact HkN | apply Hball_N; exact HkN].
  - intros i Hi. unfold vsub, ksv_scal. ring.
Qed.

Lemma kss_Gg_nonneg : 0 <= Gg.
Proof.
  apply Rle_trans with (nrm n (g (xk 0) (thk 0))).
  - apply nrm_nonneg.
  - apply Hg_bound; [apply Hiter_K; lia | apply Hball_N; lia].
Qed.

Lemma kss_B_nonneg : 0 <= kss_B.
Proof. unfold kss_B. apply Rmult_le_pos; [lra | apply kss_Gg_nonneg]. Qed.

(* the fast residual: delta_(k+1) <= (1 - c eta/2) delta_k + eta_s B *)
Lemma kss_delta_rec (k : nat) : (S k <= N)%nat ->
  0 <= kss_delta (S k) <= (1 - c * eta / 2) * kss_delta k + eta_s * kss_B.
Proof.
  intros HkN. split; [apply Hnu_nonneg |].
  unfold kss_delta. rewrite ksv_x_S.
  eapply Rle_trans; [apply (Hnu_tri _ (xs (thk k))) |].
  assert (H1 := Hcontr (xk k) (thk k) (Hiter_K k ltac:(lia)) (Hball_N k ltac:(lia))).
  assert (H2 := Hxs_lip (thk k) (thk (S k)) (Hiter_K k ltac:(lia)) (Hiter_K (S k) HkN)).
  assert (H3 := kss_slow_step_norm k ltac:(lia)).
  pose proof (Hnu_nonneg (vsub (xk k) (xs (thk k)))).
  assert (Lxs * nrm n (vsub (thk k) (thk (S k))) <= Lxs * (eta_s * Gg))
    by (apply Rmult_le_compat_l; assumption).
  assert (0 < c * eta) by (apply Rmult_lt_0_compat; lra).
  unfold kss_B. nra.
Qed.

Definition kss_dhat (j : nat) : R := if Nat.leb j N then kss_delta j else 0.

Lemma kss_dhat_rec (j : nat) :
  0 <= kss_dhat (S j) <= (1 - c * eta / 2) * kss_dhat j + eta_s * kss_B.
Proof.
  assert (HB := kss_B_nonneg).
  assert (Hj : 0 <= kss_dhat j)
    by (unfold kss_dhat; destruct (Nat.leb j N); [apply Hnu_nonneg | lra]).
  assert (0 <= (1 - c * eta / 2) * kss_dhat j) by (apply Rmult_le_pos; lra).
  assert (0 <= eta_s * kss_B) by (apply Rmult_le_pos; lra).
  unfold kss_dhat in Hj |- *. destruct (Nat.leb_spec (S j) N) as [HSj | HSj].
  - replace (Nat.leb j N) with true by (symmetry; apply Nat.leb_le; lia).
    cbv iota. apply kss_delta_rec. exact HSj.
  - unfold kss_dhat in *. split; lra.
Qed.

Lemma kss_fast_bound (k : nat) : (k <= N)%nat ->
  kss_delta k <= (1 - c * eta / 2) ^ k * kss_d0 + (2 * kss_B / c) * (eta_s / eta).
Proof.
  intros HkN.
  assert (H := fast_residual_tracking c eta eta_s kss_B kss_d0 kss_dhat
                 Hc Heta ltac:(lra) Hce kss_B_nonneg eq_refl kss_d0_nonneg kss_dhat_rec k).
  unfold kss_dhat in H. replace (Nat.leb k N) with true in H
    by (symmetry; apply Nat.leb_le; exact HkN).
  exact H.
Qed.

(* the slow error, with the fast residual kept as its geometric bound *)
Lemma kss_e_rec (j : nat) : (j <= N)%nat -> (INR j + 1) * eta_s <= tf ->
  kss_e (S j) <= (1 + eta_s * Lgb) * kss_e j
                 + (eta_s * Lg * kss_d0) * (1 - c * eta / 2) ^ j
                 + (eta_s * (Lg * (2 * kss_B / c * (eta_s / eta))) + (Lgb * Gb) * eta_s * eta_s / 2).
Proof.
  intros HjN Hj.
  assert (Htj : 0 <= INR j * eta_s) by (apply Rmult_le_pos; [apply pos_INR | lra]).
  assert (Hj' : INR j * eta_s + eta_s <= tf) by nra.
  set (tj := INR j * eta_s) in *.
  assert (HS : INR (S j) * eta_s = tj + eta_s) by (unfold tj; rewrite S_INR; ring).
  unfold kss_e. rewrite HS. fold tj.
  set (gk := g (xk j) (thk j)).
  eapply Rle_trans.
  { apply (ksv_nrm4 n _ (vsub (thk j) (th tj))
             (ksv_scal eta_s (vsub gk (gbar (thk j))))
             (ksv_scal eta_s (vsub (gbar (thk j)) (gbar (th tj))))
             (fun i => th (tj + eta_s) i - th tj i + eta_s * gbar (th tj) i)).
    intros i Hi. rewrite ksv_th_S. unfold vsub, ksv_scal. fold gk. ring. }
  rewrite !ksv_nrm_scal, !Rabs_pos_eq by lra.
  assert (H1 : nrm n (vsub gk (gbar (thk j))) <= Lg * kss_delta j)
    by (apply Hg_lip; [apply Hiter_K; exact HjN | apply Hball_N; exact HjN]).
  assert (H2 := kss_fast_bound j HjN).
  assert (H3 : nrm n (vsub (gbar (thk j)) (gbar (th tj))) <= Lgb * nrm n (vsub (thk j) (th tj)))
    by (apply Hgb_lip; [apply Hiter_K; exact HjN | apply Htraj_K; lra]).
  assert (H4 := ksv_euler_truncation n gbar th Kset Lgb Gb tf ltac:(lra) Hgb_lip Hgb_bound
                  Htraj_K Hode tj eta_s Htj ltac:(lra) Hj').
  assert (Lg * kss_delta j
          <= Lg * ((1 - c * eta / 2) ^ j * kss_d0 + 2 * kss_B / c * (eta_s / eta)))
    by (apply Rmult_le_compat_l; assumption).
  assert (eta_s * nrm n (vsub gk (gbar (thk j)))
          <= eta_s * (Lg * ((1 - c * eta / 2) ^ j * kss_d0 + 2 * kss_B / c * (eta_s / eta))))
    by (apply Rmult_le_compat_l; lra).
  assert (eta_s * nrm n (vsub (gbar (thk j)) (gbar (th tj)))
          <= eta_s * (Lgb * nrm n (vsub (thk j) (th tj))))
    by (apply Rmult_le_compat_l; lra).
  assert (Heq : / 2 * (Lgb * Gb) * (eta_s * eta_s) = (Lgb * Gb) * eta_s * eta_s / 2) by field.
  rewrite Heq in H4. nra.
Qed.

(* the slow iterate tracks the ODE with the sharp bound, one step past the last iterate in K *)
Theorem kss_slow_tracking (k : nat) : (k <= S N)%nat -> INR k * eta_s <= tf ->
  kss_e k <= kss_bound.
Proof.
  intros HkN Hk.
  assert (HB := kss_B_nonneg). assert (Hd0 := kss_d0_nonneg).
  assert (HGb : 0 <= Gb)
    by (apply (ksv_Gb_nonneg n gbar th Kset Gb tf Hgb_bound Htraj_K);
        pose proof (pos_INR k); nra).
  assert (Hce0 : 0 < c * eta) by (apply Rmult_lt_0_compat; lra).
  assert (HD : 0 <= 2 * kss_B / c * (eta_s / eta)).
  { unfold Rdiv. apply Rmult_le_pos; [apply Rmult_le_pos; [lra | apply Rlt_le, Rinv_0_lt_compat; lra]
                                     | apply Rmult_le_pos; [lra | apply Rlt_le, Rinv_0_lt_compat; lra]]. }
  assert (Hbeta : 0 <= eta_s * Lg * kss_d0) by (apply Rmult_le_pos; [apply Rmult_le_pos |]; lra).
  assert (Hb : 0 <= eta_s * (Lg * (2 * kss_B / c * (eta_s / eta))) + (Lgb * Gb) * eta_s * eta_s / 2).
  { assert (0 <= Lg * (2 * kss_B / c * (eta_s / eta))) by (apply Rmult_le_pos; lra).
    assert (0 <= eta_s * (Lg * (2 * kss_B / c * (eta_s / eta)))) by (apply Rmult_le_pos; lra).
    assert (0 <= Lgb * Gb) by (apply Rmult_le_pos; lra).
    assert (0 <= (Lgb * Gb) * eta_s * eta_s / 2)
      by (unfold Rdiv; repeat apply Rmult_le_pos; lra).
    lra. }
  assert (He0 : kss_e 0 = 0).
  { unfold kss_e. simpl INR. rewrite Rmult_0_l.
    rewrite (ksv_nrm_ext n _ (vsub (th 0) (th 0))).
    + apply nrm_vsub_self.
    + intros i Hi. unfold vsub, ksv_th. simpl. rewrite (Hstart i Hi). reflexivity. }
  assert (H := kss_forced_gronwall_exp Lgb eta_s (1 - c * eta / 2) (eta_s * Lg * kss_d0)
                 (eta_s * (Lg * (2 * kss_B / c * (eta_s / eta))) + (Lgb * Gb) * eta_s * eta_s / 2)
                 tf kss_e k HLgb Heta_s ltac:(lra) ltac:(lra) Hbeta Hb He0 Hk).
  assert (Hrec : forall j, (j < k)%nat ->
            kss_e (S j) <= (1 + eta_s * Lgb) * kss_e j + eta_s * Lg * kss_d0 * (1 - c * eta / 2) ^ j
                           + (eta_s * (Lg * (2 * kss_B / c * (eta_s / eta)))
                              + (Lgb * Gb) * eta_s * eta_s / 2)).
  { intros j Hjk. apply kss_e_rec; [lia |].
    apply Rle_trans with (INR k * eta_s); [| exact Hk].
    apply Rmult_le_compat_r; [lra |].
    rewrite <- S_INR. apply le_INR. lia. }
  specialize (H Hrec).
  unfold kss_bound, kss_bound_data.
  replace ((2 * Lg * kss_d0 / c + 2 * Lg * kss_B / (c * Lgb)) * (eta_s / eta) + Gb * eta_s / 2)
    with (eta_s * Lg * kss_d0 / (1 - (1 - c * eta / 2))
          + (eta_s * (Lg * (2 * kss_B / c * (eta_s / eta))) + Lgb * Gb * eta_s * eta_s / 2)
            / (eta_s * Lgb)).
  - exact H.
  - field. repeat split; lra.
Qed.
End UpToN.

(* the slow iterates stay in the r_th-tube K, and the two tracking bounds hold *)
Hypothesis Hr_th : 0 <= r_th.
Hypothesis Htube : forall s t, 0 <= s <= tf -> nrm n (vsub t (th s)) <= r_th -> Kset t.
Hypothesis Hsmall : kss_bound <= r_th.

Lemma kss_traj_in_K : forall s, 0 <= s <= tf -> Kset (th s).
Proof.
  intros s Hs. apply (Htube s); [exact Hs |]. rewrite nrm_vsub_self. exact Hr_th.
Qed.

Theorem kss_iterates_stay_in_K (k : nat) : INR k * eta_s <= tf ->
  forall j, (j <= k)%nat -> Kset (thk j).
Proof.
  induction k as [| k IH]; intros Hk j Hj.
  - assert (j = 0%nat) by lia. subst j.
    apply (Htube 0); [simpl in Hk; lra |].
    rewrite (ksv_nrm_ext n _ (vsub (th 0) (th 0))).
    + rewrite nrm_vsub_self. exact Hr_th.
    + intros i Hi. unfold vsub, ksv_th. simpl. rewrite (Hstart i Hi). reflexivity.
  - assert (Hk' : INR k * eta_s <= tf).
    { apply Rle_trans with (INR (S k) * eta_s); [| exact Hk].
      apply Rmult_le_compat_r; [lra | apply le_INR; lia]. }
    destruct (Nat.eq_dec j (S k)) as [Hjk | Hne]; [| apply IH; [exact Hk' | lia]].
    subst j.
    assert (Hb : forall i, (i <= k)%nat -> nu (vsub (xk i) (xs (thk i))) <= r).
    { intros i Hi. apply Hball. apply Rle_trans with (INR (S k) * eta_s); [| exact Hk].
      apply Rmult_le_compat_r; [lra | apply le_INR; lia]. }
    assert (He : kss_e (S k) <= kss_bound).
    { apply (kss_slow_tracking k (IH Hk') kss_traj_in_K Hb (S k)); [lia | exact Hk]. }
    apply (Htube (INR (S k) * eta_s)).
    + split; [apply Rmult_le_pos; [apply pos_INR | lra] | exact Hk].
    + unfold kss_e in He. lra.
Qed.

Theorem kss_tracking_nu (k : nat) : INR k * eta_s <= tf ->
  nrm n (vsub (thk k) (th (INR k * eta_s))) <= kss_bound
  /\ nu (vsub (xk k) (xs (thk k)))
     <= (1 - c * eta / 2) ^ k * kss_d0 + (2 * kss_B / c) * (eta_s / eta).
Proof.
  intros Hk.
  assert (Hin := kss_iterates_stay_in_K k Hk).
  assert (Hb : forall i, (i <= k)%nat -> nu (vsub (xk i) (xs (thk i))) <= r).
  { intros i Hi. apply Hball. apply Rle_trans with (INR k * eta_s); [| exact Hk].
    apply Rmult_le_compat_r; [lra | apply le_INR; exact Hi]. }
  split.
  - exact (kss_slow_tracking k Hin kss_traj_in_K Hb k ltac:(lia) Hk).
  - exact (kss_fast_bound k Hin Hb k ltac:(lia)).
Qed.
End NuTracking.

(* ---- (a) in the Euclidean norm: the hypotheses of the vector theorem, the sharp bound ---- *)
Section Euclidean.
Variables nx n : nat.
Variable Fx : (nat -> R) -> (nat -> R) -> (nat -> R).
Variable g : (nat -> R) -> (nat -> R) -> (nat -> R).
Variable xs : (nat -> R) -> (nat -> R).
Variable Kset : (nat -> R) -> Prop.
Variable th : R -> (nat -> R).
Variables c eta eta_s r Lxs Lg Lgb Gg Gb tf r_th : R.
Variables x0 th0 : nat -> R.

Local Notation xk k := (ksv_x Fx g eta_s x0 th0 k).
Local Notation thk k := (ksv_th Fx g eta_s x0 th0 k).
Local Notation gbar := (ksv_gbar g xs).

Hypothesis Hc : 0 < c.
Hypothesis Heta : 0 < eta.
Hypothesis Heta_s : 0 < eta_s.
Hypothesis Hce : c * eta / 2 < 1.
Hypothesis HLxs : 0 <= Lxs.
Hypothesis HLg : 0 <= Lg.
Hypothesis HLgb : 0 < Lgb.
Hypothesis Hr_th : 0 <= r_th.
Hypothesis Hcontr : forall x t, Kset t -> nrm nx (vsub x (xs t)) <= r ->
  nrm nx (vsub (Fx x t) (xs t)) <= (1 - c * eta) * nrm nx (vsub x (xs t)).
Hypothesis Hball : forall k, INR k * eta_s <= tf -> nrm nx (vsub (xk k) (xs (thk k))) <= r.
Hypothesis Hxs_lip : forall t t', Kset t -> Kset t' ->
  nrm nx (vsub (xs t) (xs t')) <= Lxs * nrm n (vsub t t').
Hypothesis Hg_lip : forall x t, Kset t -> nrm nx (vsub x (xs t)) <= r ->
  nrm n (vsub (g x t) (gbar t)) <= Lg * nrm nx (vsub x (xs t)).
Hypothesis Hg_bound : forall x t, Kset t -> nrm nx (vsub x (xs t)) <= r -> nrm n (g x t) <= Gg.
Hypothesis Hgb_lip : forall t t', Kset t -> Kset t' ->
  nrm n (vsub (gbar t) (gbar t')) <= Lgb * nrm n (vsub t t').
Hypothesis Hgb_bound : forall t, Kset t -> nrm n (gbar t) <= Gb.
Hypothesis Htube : forall s t, 0 <= s <= tf -> nrm n (vsub t (th s)) <= r_th -> Kset t.
Hypothesis Hode : forall s, 0 <= s <= tf -> forall i, (i <= n)%nat ->
  derivable_pt_lim (fun u => th u i) s (- gbar (th s) i).
Hypothesis Hstart : forall i, (i <= n)%nat -> th0 i = th 0 i.
Hypothesis Hsmall : kss_bound_data c eta eta_s Lg Lgb Gb tf
                      (nrm nx (vsub x0 (xs th0))) (Lxs * Gg) <= r_th.

Theorem tracking_sharp_euclidean (k : nat) : INR k * eta_s <= tf ->
  nrm n (vsub (thk k) (th (INR k * eta_s)))
    <= kss_bound_data c eta eta_s Lg Lgb Gb tf (nrm nx (vsub x0 (xs th0))) (Lxs * Gg)
  /\ nrm nx (vsub (xk k) (xs (thk k)))
    <= (1 - c * eta / 2) ^ k * nrm nx (vsub x0 (xs th0)) + (2 * (Lxs * Gg) / c) * (eta_s / eta).
Proof.
  intros Hk.
  exact (kss_tracking_nu n Fx g xs Kset th (nrm nx) c eta eta_s r Lxs Lg Lgb Gg Gb tf r_th
           x0 th0 Hc Heta Heta_s Hce HLxs HLg HLgb (nrm_nonneg nx) (nrm_triangle3 nx)
           Hcontr Hball Hxs_lip Hg_lip Hg_bound Hgb_lip Hgb_bound Hode Hstart
           Hr_th Htube Hsmall k Hk).
Qed.
End Euclidean.

(* ---- (b) a linear change of coordinates y = T x on the fast state ---- *)
Definition kss_tapp (M : nat -> nat -> R) (m : nat) (v : nat -> R) : nat -> R :=
  fun i => sum_f_R0 (fun j => M i j * v j) m.

Lemma kss_tapp_sub (M : nat -> nat -> R) (m : nat) (a b : nat -> R) (i : nat) :
  kss_tapp M m (vsub a b) i = kss_tapp M m a i - kss_tapp M m b i.
Proof.
  unfold kss_tapp, vsub. induction m; simpl; [ring | rewrite IHm; ring].
Qed.

Lemma kss_tapp_ext (M : nat -> nat -> R) (m : nat) (a b : nat -> R) :
  (forall j, (j <= m)%nat -> a j = b j) -> forall i, kss_tapp M m a i = kss_tapp M m b i.
Proof.
  intros H i. unfold kss_tapp. apply sum_eq. intros j Hj. rewrite (H j Hj). reflexivity.
Qed.

(* the Frobenius norm bounds the operator norm: an admissible tau for any matrix *)
Lemma kss_tapp_frobenius (M : nat -> nat -> R) (m : nat) (v : nat -> R) :
  nrm m (kss_tapp M m v)
    <= sqrt (sum_f_R0 (fun i => sum_f_R0 (fun j => M i j * M i j) m) m) * nrm m v.
Proof.
  assert (Hrow : forall i, kss_tapp M m v i * kss_tapp M m v i
                           <= sum_f_R0 (fun j => M i j * M i j) m * nsq m v).
  { intros i. exact (cauchy_schwarz m (M i) v). }
  assert (Hsq : nsq m (kss_tapp M m v)
                <= sum_f_R0 (fun i => sum_f_R0 (fun j => M i j * M i j) m) m * nsq m v).
  { unfold nsq at 1. unfold dotp.
    rewrite (Rmult_comm _ (nsq m v)), scal_sum.
    apply sum_Rle. intros i Hi. apply Hrow. }
  unfold nrm. rewrite <- sqrt_mult.
  - apply sqrt_le_1_alt. exact Hsq.
  - apply cond_pos_sum. intros i. apply cond_pos_sum. intros j. nra.
  - apply nsq_nonneg.
Qed.

Section LinearCoordinates.
Variables nx n : nat.
Variable Fx : (nat -> R) -> (nat -> R) -> (nat -> R).
Variable g : (nat -> R) -> (nat -> R) -> (nat -> R).
Variable xs : (nat -> R) -> (nat -> R).
Variable Kset : (nat -> R) -> Prop.
Variable th : R -> (nat -> R).
Variables T Ti : nat -> nat -> R.               (* the change of coordinates and its inverse *)
Variables tau taui : R.
Variables c eta eta_s r re Lxs Lg Lgb Gg Gb tf r_th : R.
Variables x0 th0 : nat -> R.

Local Notation xk k := (ksv_x Fx g eta_s x0 th0 k).
Local Notation thk k := (ksv_th Fx g eta_s x0 th0 k).
Local Notation gbar := (ksv_gbar g xs).
Local Notation nuT v := (nrm nx (kss_tapp T nx v)).

Hypothesis Htau : 0 <= tau.
Hypothesis Htaui : 0 <= taui.
Hypothesis HT : forall v, nrm nx (kss_tapp T nx v) <= tau * nrm nx v.
Hypothesis HTi : forall w, nrm nx (kss_tapp Ti nx w) <= taui * nrm nx w.
Hypothesis Hinv : forall v i, (i <= nx)%nat -> kss_tapp Ti nx (kss_tapp T nx v) i = v i.

Hypothesis Hc : 0 < c.
Hypothesis Heta : 0 < eta.
Hypothesis Heta_s : 0 < eta_s.
Hypothesis Hce : c * eta / 2 < 1.
Hypothesis HLxs : 0 <= Lxs.
Hypothesis HLg : 0 <= Lg.
Hypothesis HLgb : 0 < Lgb.
Hypothesis Hr_th : 0 <= r_th.
(* the contraction, and the ball of the fast iterates on the horizon, in T-coordinates *)
Hypothesis Hcontr : forall x t, Kset t -> nuT (vsub x (xs t)) <= r ->
  nuT (vsub (Fx x t) (xs t)) <= (1 - c * eta) * nuT (vsub x (xs t)).
Hypothesis Hball : forall k, INR k * eta_s <= tf -> nuT (vsub (xk k) (xs (thk k))) <= r.
(* the rest in the Euclidean norm, on a Euclidean ball that contains the T-ball *)
Hypothesis Hre : taui * r <= re.
Hypothesis Hxs_lip : forall t t', Kset t -> Kset t' ->
  nrm nx (vsub (xs t) (xs t')) <= Lxs * nrm n (vsub t t').
Hypothesis Hg_lip : forall x t, Kset t -> nrm nx (vsub x (xs t)) <= re ->
  nrm n (vsub (g x t) (gbar t)) <= Lg * nrm nx (vsub x (xs t)).
Hypothesis Hg_bound : forall x t, Kset t -> nrm nx (vsub x (xs t)) <= re -> nrm n (g x t) <= Gg.
Hypothesis Hgb_lip : forall t t', Kset t -> Kset t' ->
  nrm n (vsub (gbar t) (gbar t')) <= Lgb * nrm n (vsub t t').
Hypothesis Hgb_bound : forall t, Kset t -> nrm n (gbar t) <= Gb.
Hypothesis Htube : forall s t, 0 <= s <= tf -> nrm n (vsub t (th s)) <= r_th -> Kset t.
Hypothesis Hode : forall s, 0 <= s <= tf -> forall i, (i <= n)%nat ->
  derivable_pt_lim (fun u => th u i) s (- gbar (th s) i).
Hypothesis Hstart : forall i, (i <= n)%nat -> th0 i = th 0 i.
(* the bound, with the Euclidean data and the transported constants, fits in the tube *)
Hypothesis Hsmall : kss_bound_data c eta eta_s (Lg * taui) Lgb Gb tf
                      (tau * nrm nx (vsub x0 (xs th0))) ((tau * Lxs) * Gg) <= r_th.

Lemma kss_nuT_nonneg (v : nat -> R) : 0 <= nuT v.
Proof. apply nrm_nonneg. Qed.

Lemma kss_nuT_tri (a b d : nat -> R) :
  nuT (vsub a d) <= nuT (vsub a b) + nuT (vsub b d).
Proof.
  assert (E : forall u w, nuT (vsub u w) = nrm nx (vsub (kss_tapp T nx u) (kss_tapp T nx w))).
  { intros u w. apply ksv_nrm_ext. intros i Hi. rewrite kss_tapp_sub. reflexivity. }
  rewrite !E. apply nrm_triangle3.
Qed.

(* the T-norm and the Euclidean norm are equivalent, with constants tau and taui *)
Lemma kss_nuT_lower (v : nat -> R) : nrm nx v <= taui * nuT v.
Proof.
  rewrite (ksv_nrm_ext nx v (kss_tapp Ti nx (kss_tapp T nx v))).
  - apply HTi.
  - intros i Hi. symmetry. apply Hinv. exact Hi.
Qed.

Lemma kss_xs_lip_T (t t' : nat -> R) : Kset t -> Kset t' ->
  nuT (vsub (xs t) (xs t')) <= (tau * Lxs) * nrm n (vsub t t').
Proof.
  intros Ht Ht'. eapply Rle_trans; [apply HT |].
  assert (H := Hxs_lip t t' Ht Ht').
  assert (tau * nrm nx (vsub (xs t) (xs t')) <= tau * (Lxs * nrm n (vsub t t')))
    by (apply Rmult_le_compat_l; assumption).
  lra.
Qed.

Lemma kss_in_euclid_ball (x t : nat -> R) : nuT (vsub x (xs t)) <= r ->
  nrm nx (vsub x (xs t)) <= re.
Proof.
  intros H. eapply Rle_trans; [apply kss_nuT_lower |].
  assert (taui * nuT (vsub x (xs t)) <= taui * r) by (apply Rmult_le_compat_l; assumption).
  lra.
Qed.

Lemma kss_g_lip_T (x t : nat -> R) : Kset t -> nuT (vsub x (xs t)) <= r ->
  nrm n (vsub (g x t) (gbar t)) <= (Lg * taui) * nuT (vsub x (xs t)).
Proof.
  intros Ht Hx. eapply Rle_trans; [apply Hg_lip; [exact Ht | apply kss_in_euclid_ball; exact Hx] |].
  assert (H := kss_nuT_lower (vsub x (xs t))).
  assert (Lg * nrm nx (vsub x (xs t)) <= Lg * (taui * nuT (vsub x (xs t))))
    by (apply Rmult_le_compat_l; assumption).
  lra.
Qed.

Lemma kss_g_bound_T (x t : nat -> R) : Kset t -> nuT (vsub x (xs t)) <= r -> nrm n (g x t) <= Gg.
Proof. intros Ht Hx. apply Hg_bound; [exact Ht | apply kss_in_euclid_ball; exact Hx]. Qed.

Theorem tracking_sharp_linear_coordinates (k : nat) : INR k * eta_s <= tf ->
  nrm n (vsub (thk k) (th (INR k * eta_s)))
    <= kss_bound_data c eta eta_s (Lg * taui) Lgb Gb tf
         (tau * nrm nx (vsub x0 (xs th0))) ((tau * Lxs) * Gg)
  /\ nrm nx (vsub (xk k) (xs (thk k)))
    <= taui * ((1 - c * eta / 2) ^ k * (tau * nrm nx (vsub x0 (xs th0)))
               + (2 * ((tau * Lxs) * Gg) / c) * (eta_s / eta)).
Proof.
  intros Hk.
  assert (HLgT : 0 <= Lg * taui) by (apply Rmult_le_pos; assumption).
  assert (HLxsT : 0 <= tau * Lxs) by (apply Rmult_le_pos; assumption).
  assert (Hd0 : nuT (vsub x0 (xs th0)) <= tau * nrm nx (vsub x0 (xs th0))) by apply HT.
  assert (Hmono : kss_bound_data c eta eta_s (Lg * taui) Lgb Gb tf
                    (nuT (vsub x0 (xs th0))) ((tau * Lxs) * Gg)
                  <= kss_bound_data c eta eta_s (Lg * taui) Lgb Gb tf
                    (tau * nrm nx (vsub x0 (xs th0))) ((tau * Lxs) * Gg))
    by (apply kss_bound_data_mono_d0; lra).
  assert (Hsmall' : kss_bound_data c eta eta_s (Lg * taui) Lgb Gb tf
                      (nuT (vsub x0 (xs th0))) ((tau * Lxs) * Gg) <= r_th) by lra.
  destruct (kss_tracking_nu n Fx g xs Kset th (fun v => nuT v) c eta eta_s r (tau * Lxs)
              (Lg * taui) Lgb Gg Gb tf r_th x0 th0 Hc Heta Heta_s Hce HLxsT HLgT HLgb
              kss_nuT_nonneg kss_nuT_tri Hcontr Hball kss_xs_lip_T kss_g_lip_T kss_g_bound_T
              Hgb_lip Hgb_bound Hode Hstart Hr_th Htube Hsmall' k Hk) as [Hslow Hfast].
  split.
  - eapply Rle_trans; [exact Hslow | exact Hmono].
  - eapply Rle_trans; [apply kss_nuT_lower |].
    apply Rmult_le_compat_l; [exact Htaui |].
    eapply Rle_trans; [exact Hfast |].
    assert (Ed0 : kss_d0 Fx g xs (fun v => nuT v) eta_s x0 th0 = nuT (vsub x0 (xs th0)))
      by reflexivity.
    assert (EB : kss_B (tau * Lxs) Gg = (tau * Lxs) * Gg) by reflexivity.
    rewrite Ed0, EB.
    assert (Hp : 0 <= (1 - c * eta / 2) ^ k) by (apply pow_le; assert (0 < c * eta) by
             (apply Rmult_lt_0_compat; lra); lra).
    assert ((1 - c * eta / 2) ^ k * nuT (vsub x0 (xs th0))
            <= (1 - c * eta / 2) ^ k * (tau * nrm nx (vsub x0 (xs th0))))
      by (apply Rmult_le_compat_l; assumption).
    lra.
Qed.
End LinearCoordinates.
