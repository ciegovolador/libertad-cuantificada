(*
 * ConstantStepTrackingVector.v -- constant-step tracking in R^n (2026-11-06).
 *
 * The tracking theorem at constant steps was mechanized in scalar scope
 * (ConstantStepTrackingLemma.v, EulerTruncationFromLipschitz.v): the chain took the two error
 * recursions, for delta_k = ||x_k - x*(theta_k)|| and e_k = ||theta_k - theta(k eta_s)||, as
 * hypotheses, and the Euler truncation was for a scalar trajectory. The statement is in R^n.
 * This file derives both recursions from the two-timescale iteration in R^n,
 * with the Euclidean norm nrm of BanachContractionDecay.v, and feeds them to the scalar chain
 * unchanged (constant_step_tracking_end_to_end).
 *
 * - ksv_euler_truncation: ||theta(t+h) - theta(t) + h gbar(theta(t))|| <= (1/2) Lgb Gb h^2, for
 *   the ODE dtheta/dt = -gbar(theta) on [0, tf] inside K. Projection onto w = tau: the function
 *   u |-> <w, theta(u)> + u <w, gbar(theta(t))> - A (u-t)^2/2 has a nonpositive derivative
 *   (ksv_traj_lip bounds the speed by Gb the same way), so ||w||^2 <= ||w|| M2 h^2/2, with the
 *   M2 = Lgb Gb. No Taylor expansion and no derivative of gbar.
 * - ksv_delta_rec, ksv_e_rec: the two recursions, by the triangle inequality, from the
 *   contraction of the fast map, the Lipschitz constants and the bounds on K.
 * - ksv_iterates_stay_in_K: the slow iterates stay in K. The argument needs this (it applies
 *   L_x* at theta_k) without stating it. It is derived: the constants are the global Lipschitz
 *   restricted to K, so K may be the closed r_th-tube around the trajectory, and if the tracking
 *   bound is at most r_th the iterates never leave it, by induction (ksv_slow_tracking runs one
 *   step past the last iterate known to be in K).
 * - k14_tracking_vector: both bounds of the tracking theorem: the slow bound
 *   exp(Lgb tf)(Lg (d0 + (2 Lxs Gg / c)(eta_s/eta)) / Lgb + M2 eta_s / (2 Lgb)) and the fast
 *   bound (1 - c eta/2)^k d0 + (2 Lxs Gg / c)(eta_s/eta).
 *
 * Hypotheses: the fast map contracts toward x*(theta) at rate c on the r-ball,
 * uniformly in theta in K, and the fast iterates stay in that ball up to the horizon tf;
 * x*, g (in x) and gbar are Lipschitz on K, g and gbar are bounded there; the ODE solution exists on [0, tf] from theta_0.
 * Added and named: K contains the r_th-tube, and the bound fits in it (Hsmall), which the
 * separation of scales gives.
 *
 * Axioms: those of Coq.Reals plus classic, which the stdlib's mean value theorem uses (MVT_cor2),
 * exactly as in the scalar EulerTruncationFromLipschitz.v. Names carry the prefix ksv_.
 *
 * 28 Qed, 0 Admitted.
 *)
Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Require Import Libertad.ConstantStepTrackingLemma.
Require Import Libertad.EulerTruncationFromLipschitz.

Open Scope R_scope.

(* ---- vector helpers on the Euclidean norm nrm of BanachContractionDecay.v ---- *)
Definition ksv_scal (a : R) (x : nat -> R) : nat -> R := fun i => a * x i.

Lemma ksv_nrm_ext (n : nat) (x y : nat -> R) :
  (forall i, (i <= n)%nat -> x i = y i) -> nrm n x = nrm n y.
Proof.
  intros H. unfold nrm, nsq, dotp. f_equal. apply sum_eq.
  intros i Hi. rewrite (H i Hi). reflexivity.
Qed.

Lemma ksv_nsq_scal (n : nat) (a : R) (x : nat -> R) :
  nsq n (ksv_scal a x) = a * a * nsq n x.
Proof. unfold nsq, dotp, ksv_scal. induction n; simpl; [ring | rewrite IHn; ring]. Qed.

Lemma ksv_nrm_scal (n : nat) (a : R) (x : nat -> R) :
  nrm n (ksv_scal a x) = Rabs a * nrm n x.
Proof.
  unfold nrm. rewrite ksv_nsq_scal.
  rewrite sqrt_mult; [| nra | apply nsq_nonneg].
  change (a * a) with (Rsqr a). rewrite sqrt_Rsqr_abs. reflexivity.
Qed.

Lemma ksv_nrm_neg (n : nat) (x : nat -> R) : nrm n (fun i => - x i) = nrm n x.
Proof.
  rewrite <- (Rmult_1_l (nrm n x)), <- Rabs_R1, <- (Rabs_Ropp 1), <- ksv_nrm_scal.
  apply ksv_nrm_ext. intros i Hi. unfold ksv_scal. ring.
Qed.

Lemma ksv_dotp_abs (n : nat) (x y : nat -> R) : Rabs (dotp n x y) <= nrm n x * nrm n y.
Proof.
  pose proof (cauchy_schwarz n x y) as H.
  rewrite <- (nrm_sqr n x), <- (nrm_sqr n y) in H.
  pose proof (nrm_nonneg n x). pose proof (nrm_nonneg n y).
  assert (HP : 0 <= nrm n x * nrm n y) by nra.
  assert (H' : dotp n x y * dotp n x y <= (nrm n x * nrm n y) * (nrm n x * nrm n y)) by nra.
  unfold Rabs. destruct (Rcase_abs (dotp n x y)); nra.
Qed.

(* a vector whose squared norm is at most its norm times C has norm at most C *)
Lemma ksv_proj (n : nat) (w : nat -> R) (C : R) :
  0 <= C -> nsq n w <= nrm n w * C -> nrm n w <= C.
Proof.
  intros HC H. rewrite <- nrm_sqr in H. pose proof (nrm_nonneg n w).
  destruct (Rle_dec (nrm n w) C) as [Hle | Hgt]; [exact Hle | exfalso; nra].
Qed.

Lemma ksv_dotp_lin (n : nat) (w x y g : nat -> R) (h : R) :
  dotp n w x - dotp n w y + h * dotp n w g = dotp n w (fun i => x i - y i + h * g i).
Proof. unfold dotp. induction n; simpl; [ring | rewrite <- IHn; ring]. Qed.

Lemma ksv_dotp_sub (n : nat) (w x y : nat -> R) :
  dotp n w x - dotp n w y = dotp n w (vsub x y).
Proof. unfold dotp, vsub. induction n; simpl; [ring | rewrite <- IHn; ring]. Qed.

Lemma ksv_dotp_add (n : nat) (w x y : nat -> R) :
  dotp n w x + dotp n w y = dotp n w (fun i => x i + y i).
Proof. unfold dotp. induction n; simpl; [ring | rewrite <- IHn; ring]. Qed.

(* the derivative of u |-> sum_i v_i Th(u)_i, coordinate by coordinate *)
Lemma ksv_sum_deriv (v : nat -> R) (Th : R -> nat -> R) (D : nat -> R) (s : R) (m : nat) :
  (forall i, (i <= m)%nat -> derivable_pt_lim (fun u => Th u i) s (D i)) ->
  derivable_pt_lim (fun u => sum_f_R0 (fun i => v i * Th u i) m) s
                   (sum_f_R0 (fun i => v i * D i) m).
Proof.
  induction m; intros H.
  - exact (deriv_scal _ (v 0%nat) s _ (H 0%nat (le_n 0))).
  - assert (H1 := IHm (fun i Hi => H i (le_S _ _ Hi))).
    assert (H2 := deriv_scal _ (v (S m)) s _ (H (S m) (le_n _))).
    exact (derivable_pt_lim_plus _ _ _ _ _ H1 H2).
Qed.

(* ---- the vector Euler truncation, localized to [0, tf] and to K ---- *)
Section EulerVec.
Variable n : nat.
Variable gb : (nat -> R) -> (nat -> R).
Variable th : R -> (nat -> R).
Variable Kset : (nat -> R) -> Prop.
Variables Lgb Gb tf : R.
Hypothesis HLgb : 0 <= Lgb.
Hypothesis Hgb_lip : forall x y, Kset x -> Kset y ->
  nrm n (vsub (gb x) (gb y)) <= Lgb * nrm n (vsub x y).
Hypothesis Hgb_bound : forall x, Kset x -> nrm n (gb x) <= Gb.
Hypothesis Htraj_K : forall s, 0 <= s <= tf -> Kset (th s).
Hypothesis Hode : forall s, 0 <= s <= tf -> forall i, (i <= n)%nat ->
  derivable_pt_lim (fun u => th u i) s (- gb (th s) i).

Lemma ksv_dotp_traj_deriv (w : nat -> R) (s : R) : 0 <= s <= tf ->
  derivable_pt_lim (fun u => dotp n w (th u)) s (dotp n w (fun i => - gb (th s) i)).
Proof.
  intros Hs. unfold dotp. apply (ksv_sum_deriv w th (fun i => - gb (th s) i)).
  intros i Hi. apply Hode; assumption.
Qed.

Lemma ksv_Gb_nonneg : 0 <= tf -> 0 <= Gb.
Proof.
  intros Htf. apply Rle_trans with (nrm n (gb (th 0))).
  - apply nrm_nonneg.
  - apply Hgb_bound, Htraj_K; lra.
Qed.

(* the trajectory moves at speed at most Gb *)
Lemma ksv_traj_lip (a b : R) : 0 <= a -> a <= b -> b <= tf ->
  nrm n (vsub (th b) (th a)) <= Gb * (b - a).
Proof.
  intros Ha Hab Hb.
  assert (HGb : 0 <= Gb) by (apply ksv_Gb_nonneg; lra).
  destruct (Rle_lt_or_eq_dec a b Hab) as [Hlt | Heq].
  2: { subst b. rewrite nrm_vsub_self. replace (Gb * (a - a)) with 0 by ring. lra. }
  set (v := vsub (th b) (th a)).
  destruct (MVT_cor2 (fun u => dotp n v (th u)) (fun u => dotp n v (fun i => - gb (th u) i))
              a b Hlt) as [c [Hval Hc]].
  { intros c Hc. apply ksv_dotp_traj_deriv. lra. }
  rewrite ksv_dotp_sub in Hval. fold v in Hval.
  assert (Hcs := ksv_dotp_abs n v (fun i => - gb (th c) i)).
  rewrite ksv_nrm_neg in Hcs.
  assert (Hg := Hgb_bound (th c) (Htraj_K c ltac:(lra))).
  pose proof (nrm_nonneg n v).
  apply ksv_proj; [nra |].
  change (nsq n v) with (dotp n v v). rewrite Hval.
  assert (Hab' : 0 <= b - a) by lra.
  apply Rle_trans with (Rabs (dotp n v (fun i => - gb (th c) i)) * (b - a)).
  - apply Rmult_le_compat_r; [exact Hab' | apply Rle_abs].
  - apply Rle_trans with (nrm n v * nrm n (gb (th c)) * (b - a)).
    + apply Rmult_le_compat_r; assumption.
    + assert (nrm n v * nrm n (gb (th c)) <= nrm n v * Gb) by (apply Rmult_le_compat_l; assumption).
      nra.
Qed.

(* K.14, the Euler half of Step (ii), in R^n: ||tau|| <= (1/2) Lgb Gb h^2 *)
Theorem ksv_euler_truncation (t h : R) : 0 <= t -> 0 <= h -> t + h <= tf ->
  nrm n (fun i => th (t + h) i - th t i + h * gb (th t) i) <= / 2 * (Lgb * Gb) * (h * h).
Proof.
  intros Ht Hh Hth.
  assert (HGb : 0 <= Gb) by (apply ksv_Gb_nonneg; lra).
  set (w := fun i => th (t + h) i - th t i + h * gb (th t) i).
  destruct (Rle_lt_or_eq_dec 0 h Hh) as [Hpos | Hz].
  2: { subst h. rewrite (ksv_nrm_ext n w (vsub (th t) (th t))).
       - rewrite nrm_vsub_self. replace (/ 2 * (Lgb * Gb) * (0 * 0)) with 0 by ring. lra.
       - intros i Hi. unfold w, vsub. replace (t + 0) with t by ring. ring. }
  set (Kc := dotp n w (gb (th t))).
  set (A := nrm n w * (Lgb * Gb)).
  assert (HA : 0 <= A) by (unfold A; pose proof (nrm_nonneg n w); apply Rmult_le_pos; nra).
  destruct (MVT_cor2
      (fun u => (dotp n w (th u) + u * Kc) - A / 2 * ((u - t) * (u - t)))
      (fun u => (dotp n w (fun i => - gb (th u) i) + Kc) - A / 2 * (2 * (u - t)))
      t (t + h) ltac:(lra)) as [c [Hval Hc]].
  { intros c Hc.
    assert (H1 := ksv_dotp_traj_deriv w c ltac:(lra)).
    exact (derivable_pt_lim_minus _ _ _ _ _
             (derivable_pt_lim_plus _ _ _ _ _ H1 (affine_deriv Kc c))
             (deriv_scal _ (A / 2) c _ (quad_deriv t c))). }
  (* the derivative of the comparison function is nonpositive at c *)
  assert (Hlin : dotp n w (fun i => - gb (th c) i) + Kc
                 = dotp n w (vsub (gb (th t)) (gb (th c)))).
  { unfold Kc. rewrite ksv_dotp_add. unfold dotp, vsub. apply sum_eq. intros; ring. }
  assert (Hgap : nrm n (vsub (gb (th t)) (gb (th c))) <= Lgb * (Gb * (c - t))).
  { apply Rle_trans with (Lgb * nrm n (vsub (th t) (th c))).
    - apply Hgb_lip; apply Htraj_K; lra.
    - apply Rmult_le_compat_l; [exact HLgb |].
      rewrite nrm_vsub_sym. apply ksv_traj_lip; lra. }
  assert (Hd : dotp n w (vsub (gb (th t)) (gb (th c))) <= A * (c - t)).
  { apply Rle_trans with (nrm n w * nrm n (vsub (gb (th t)) (gb (th c)))).
    - apply Rle_trans with (Rabs (dotp n w (vsub (gb (th t)) (gb (th c))))).
      + apply Rle_abs.
      + apply ksv_dotp_abs.
    - unfold A. pose proof (nrm_nonneg n w).
      assert (nrm n w * nrm n (vsub (gb (th t)) (gb (th c)))
              <= nrm n w * (Lgb * (Gb * (c - t)))) by (apply Rmult_le_compat_l; assumption).
      nra. }
  assert (Hneg : (dotp n w (fun i => - gb (th c) i) + Kc) - A / 2 * (2 * (c - t)) <= 0).
  { rewrite Hlin. lra. }
  (* so the comparison function does not increase, and its increment is ||w||^2 - A h^2/2 *)
  assert (Hinc : (dotp n w (th (t + h)) + (t + h) * Kc - A / 2 * ((t + h - t) * (t + h - t)))
                 - (dotp n w (th t) + t * Kc - A / 2 * ((t - t) * (t - t)))
                 = (dotp n w (th (t + h)) - dotp n w (th t) + h * Kc) - A / 2 * (h * h)) by ring.
  assert (Hww : dotp n w (th (t + h)) - dotp n w (th t) + h * Kc = nsq n w).
  { unfold Kc. rewrite ksv_dotp_lin. reflexivity. }
  assert (Hle : nsq n w - A / 2 * (h * h) <= 0).
  { rewrite <- Hww, <- Hinc, Hval.
    assert (0 < t + h - t) by lra. nra. }
  apply ksv_proj; [apply Rmult_le_pos; [apply Rmult_le_pos; [lra | nra] | nra] |].
  unfold A in Hle. nra.
Qed.
End EulerVec.

Lemma ksv_nrm4 (n : nat) (z a b c d : nat -> R) :
  (forall i, (i <= n)%nat -> z i = a i - b i - c i - d i) ->
  nrm n z <= nrm n a + nrm n b + nrm n c + nrm n d.
Proof.
  intros H.
  rewrite (ksv_nrm_ext n z
             (vadd a (vadd (fun i => - b i) (vadd (fun i => - c i) (fun i => - d i))))).
  - eapply Rle_trans; [apply nrm_triangle |].
    eapply Rle_trans; [apply Rplus_le_compat_l, nrm_triangle |].
    eapply Rle_trans; [apply Rplus_le_compat_l, Rplus_le_compat_l, nrm_triangle |].
    rewrite !ksv_nrm_neg. lra.
  - intros i Hi. rewrite (H i Hi). unfold vadd. ring.
Qed.

(* ---- in R^n: the recursions come from the two-timescale iteration ---- *)
Section Tracking.
Variables nx n : nat.
Variable Fx : (nat -> R) -> (nat -> R) -> (nat -> R).   (* the fast Euler map x |-> x + eta h(x, theta) *)
Variable g : (nat -> R) -> (nat -> R) -> (nat -> R).    (* the slow field *)
Variable xs : (nat -> R) -> (nat -> R).                  (* the fast equilibrium x*(theta) *)
Variable Kset : (nat -> R) -> Prop.
Variable th : R -> (nat -> R).                           (* the slow ODE trajectory *)
Variables c eta eta_s r Lxs Lg Lgb Gg Gb tf : R.
Variables x0 th0 : nat -> R.

Definition ksv_gbar (t : nat -> R) : nat -> R := g (xs t) t.

Fixpoint ksv_iter (k : nat) : (nat -> R) * (nat -> R) :=
  match k with
  | O => (x0, th0)
  | S k' => let (x, t) := ksv_iter k' in (Fx x t, fun i => t i - eta_s * g x t i)
  end.
Definition ksv_x (k : nat) := fst (ksv_iter k).
Definition ksv_th (k : nat) := snd (ksv_iter k).

Lemma ksv_x_S (k : nat) : ksv_x (S k) = Fx (ksv_x k) (ksv_th k).
Proof. unfold ksv_x, ksv_th. simpl. destruct (ksv_iter k); reflexivity. Qed.

Lemma ksv_th_S (k : nat) :
  ksv_th (S k) = fun i => ksv_th k i - eta_s * g (ksv_x k) (ksv_th k) i.
Proof. unfold ksv_x, ksv_th. simpl. destruct (ksv_iter k); reflexivity. Qed.

Hypothesis Hc : 0 < c.
Hypothesis Heta : 0 < eta.
Hypothesis Heta_s : 0 < eta_s.
Hypothesis Hce : c * eta / 2 < 1.
Hypothesis HLxs : 0 <= Lxs.
Hypothesis HLg : 0 <= Lg.
Hypothesis HLgb : 0 < Lgb.
(* la estabilidad rapida uniforme en K: the fast map contracts toward x*(theta) on the r-ball,
   and the fast iterates stay in that ball *)
Hypothesis Hcontr : forall x t, Kset t -> nrm nx (vsub x (xs t)) <= r ->
  nrm nx (vsub (Fx x t) (xs t)) <= (1 - c * eta) * nrm nx (vsub x (xs t)).
(* the slow iterates up to N are in K, where the Lipschitz constants hold. This is not a
   hypothesis of the final theorem: ksv_iterates_stay_in_K derives it, by induction on N. *)
Variable N : nat.
(* the fast error is in the r-ball up to the horizon N only, not at every step *)
Hypothesis Hball : forall k, (k <= N)%nat -> nrm nx (vsub (ksv_x k) (xs (ksv_th k))) <= r.
Hypothesis Hiter_K : forall k, (k <= N)%nat -> Kset (ksv_th k).
(* la Lipschitz uniforme en K *)
Hypothesis Hxs_lip : forall t t', Kset t -> Kset t' ->
  nrm nx (vsub (xs t) (xs t')) <= Lxs * nrm n (vsub t t').
Hypothesis Hg_lip : forall x t, Kset t -> nrm nx (vsub x (xs t)) <= r ->
  nrm n (vsub (g x t) (ksv_gbar t)) <= Lg * nrm nx (vsub x (xs t)).
Hypothesis Hg_bound : forall x t, Kset t -> nrm nx (vsub x (xs t)) <= r -> nrm n (g x t) <= Gg.
Hypothesis Hgb_lip : forall t t', Kset t -> Kset t' ->
  nrm n (vsub (ksv_gbar t) (ksv_gbar t')) <= Lgb * nrm n (vsub t t').
Hypothesis Hgb_bound : forall t, Kset t -> nrm n (ksv_gbar t) <= Gb.
(* the slow ODE dtheta/dt = - gbar(theta) on [0, tf], inside K, started at theta_0 *)
Hypothesis Htraj_K : forall s, 0 <= s <= tf -> Kset (th s).
Hypothesis Hode : forall s, 0 <= s <= tf -> forall i, (i <= n)%nat ->
  derivable_pt_lim (fun u => th u i) s (- ksv_gbar (th s) i).
Hypothesis Hstart : forall i, (i <= n)%nat -> th0 i = th 0 i.

Definition ksv_delta (k : nat) : R := nrm nx (vsub (ksv_x k) (xs (ksv_th k))).
Definition ksv_d0 : R := ksv_delta 0.
Definition ksv_B : R := Lxs * Gg.

Lemma ksv_slow_step_norm (k : nat) : (k <= N)%nat ->
  nrm n (vsub (ksv_th k) (ksv_th (S k))) <= eta_s * Gg.
Proof.
  intros HkN. rewrite ksv_th_S.
  rewrite (ksv_nrm_ext n _ (ksv_scal eta_s (g (ksv_x k) (ksv_th k)))).
  - rewrite ksv_nrm_scal, Rabs_pos_eq by lra.
    apply Rmult_le_compat_l; [lra |]. apply Hg_bound; [apply Hiter_K; exact HkN | apply Hball; exact HkN].
  - intros i Hi. unfold vsub, ksv_scal. ring.
Qed.

Lemma ksv_Gg_nonneg : 0 <= Gg.
Proof.
  apply Rle_trans with (nrm n (g (ksv_x 0) (ksv_th 0))).
  - apply nrm_nonneg.
  - apply Hg_bound; [apply Hiter_K; lia | apply Hball; lia].
Qed.

(* Step (i)'s recursion, derived: delta_(k+1) <= (1 - c eta/2) delta_k + eta_s B *)
Theorem ksv_delta_rec (k : nat) : (S k <= N)%nat ->
  0 <= ksv_delta (S k) <= (1 - c * eta / 2) * ksv_delta k + eta_s * ksv_B.
Proof.
  intros HkN. split; [apply nrm_nonneg |].
  unfold ksv_delta. rewrite ksv_x_S.
  eapply Rle_trans; [apply (nrm_triangle3 nx _ (xs (ksv_th k))) |].
  assert (H1 := Hcontr (ksv_x k) (ksv_th k) (Hiter_K k ltac:(lia)) (Hball k ltac:(lia))).
  assert (H2 := Hxs_lip (ksv_th k) (ksv_th (S k)) (Hiter_K k ltac:(lia)) (Hiter_K (S k) HkN)).
  assert (H3 := ksv_slow_step_norm k ltac:(lia)).
  pose proof (nrm_nonneg nx (vsub (ksv_x k) (xs (ksv_th k)))).
  assert (Lxs * nrm n (vsub (ksv_th k) (ksv_th (S k))) <= Lxs * (eta_s * Gg))
    by (apply Rmult_le_compat_l; assumption).
  assert (0 < c * eta) by (apply Rmult_lt_0_compat; lra).
  unfold ksv_B. nra.
Qed.

(* delta cut at N, so that its recursion holds at every step *)
Definition ksv_dhat (j : nat) : R := if Nat.leb j N then ksv_delta j else 0.

Lemma ksv_dhat_rec (j : nat) :
  0 <= ksv_dhat (S j) <= (1 - c * eta / 2) * ksv_dhat j + eta_s * ksv_B.
Proof.
  assert (HB : 0 <= ksv_B) by (unfold ksv_B; apply Rmult_le_pos; [lra | apply ksv_Gg_nonneg]).
  assert (Hj : 0 <= ksv_dhat j)
    by (unfold ksv_dhat; destruct (Nat.leb j N); [apply nrm_nonneg | lra]).
  assert (0 <= (1 - c * eta / 2) * ksv_dhat j) by (apply Rmult_le_pos; lra).
  assert (0 <= eta_s * ksv_B) by (apply Rmult_le_pos; lra).
  unfold ksv_dhat in Hj |- *. destruct (Nat.leb_spec (S j) N) as [HSj | HSj].
  - replace (Nat.leb j N) with true by (symmetry; apply Nat.leb_le; lia).
    cbv iota. apply ksv_delta_rec. exact HSj.
  - unfold ksv_dhat in *. split; lra.
Qed.

Lemma ksv_fast_bound (k : nat) : (k <= N)%nat ->
  ksv_delta k <= (1 - c * eta / 2) ^ k * ksv_d0 + (2 * ksv_B / c) * (eta_s / eta).
Proof.
  intros HkN.
  assert (HB : 0 <= ksv_B) by (unfold ksv_B; apply Rmult_le_pos; [lra | apply ksv_Gg_nonneg]).
  assert (Hd0 : 0 <= ksv_d0) by apply nrm_nonneg.
  assert (H := fast_residual_tracking c eta eta_s ksv_B ksv_d0 ksv_dhat
                 Hc Heta ltac:(lra) Hce HB eq_refl Hd0 ksv_dhat_rec k).
  unfold ksv_dhat in H. replace (Nat.leb k N) with true in H
    by (symmetry; apply Nat.leb_le; exact HkN).
  exact H.
Qed.

Lemma ksv_delta_bound (k : nat) : (k <= N)%nat ->
  ksv_delta k <= ksv_d0 + (2 * ksv_B / c) * (eta_s / eta).
Proof.
  intros HkN.
  assert (HB : 0 <= ksv_B) by (unfold ksv_B; apply Rmult_le_pos; [lra | apply ksv_Gg_nonneg]).
  assert (Hd0 : 0 <= ksv_d0) by apply nrm_nonneg.
  assert (Hfast := fast_residual_tracking c eta eta_s ksv_B ksv_d0 ksv_dhat
                     Hc Heta ltac:(lra) Hce HB eq_refl Hd0 ksv_dhat_rec).
  assert (H := rho_uniform_bound c eta eta_s ksv_B ksv_d0 1 ksv_dhat
                 Hc Heta ltac:(lra) Hce HB Hd0 ltac:(lra) Hfast k).
  unfold ksv_dhat in H. replace (Nat.leb k N) with true in H
    by (symmetry; apply Nat.leb_le; exact HkN).
  lra.
Qed.

Definition ksv_e (j : nat) : R := nrm n (vsub (ksv_th j) (th (INR j * eta_s))).

(* Step (ii)'s recursion, derived, for every step inside the horizon *)
Theorem ksv_e_rec (j : nat) : (j <= N)%nat -> (INR j + 1) * eta_s <= tf ->
  ksv_e (S j) <= (1 + eta_s * Lgb) * ksv_e j
                 + (eta_s * (Lg * (ksv_d0 + 2 * ksv_B / c * (eta_s / eta)))
                    + (Lgb * Gb) * eta_s * eta_s / 2).
Proof.
  intros HjN Hj.
  assert (Htj : 0 <= INR j * eta_s) by (apply Rmult_le_pos; [apply pos_INR | lra]).
  assert (Hj' : INR j * eta_s + eta_s <= tf) by nra.
  set (tj := INR j * eta_s) in *.
  assert (HS : INR (S j) * eta_s = tj + eta_s) by (unfold tj; rewrite S_INR; ring).
  unfold ksv_e. rewrite HS. fold tj.
  set (gk := g (ksv_x j) (ksv_th j)).
  eapply Rle_trans.
  { apply (ksv_nrm4 n _ (vsub (ksv_th j) (th tj))
             (ksv_scal eta_s (vsub gk (ksv_gbar (ksv_th j))))
             (ksv_scal eta_s (vsub (ksv_gbar (ksv_th j)) (ksv_gbar (th tj))))
             (fun i => th (tj + eta_s) i - th tj i + eta_s * ksv_gbar (th tj) i)).
    intros i Hi. rewrite ksv_th_S. unfold vsub, ksv_scal. fold gk. ring. }
  rewrite !ksv_nrm_scal, !Rabs_pos_eq by lra.
  assert (H1 : nrm n (vsub gk (ksv_gbar (ksv_th j))) <= Lg * ksv_delta j)
    by (apply Hg_lip; [apply Hiter_K; exact HjN | apply Hball; exact HjN]).
  assert (H2 := ksv_delta_bound j HjN).
  assert (H3 : nrm n (vsub (ksv_gbar (ksv_th j)) (ksv_gbar (th tj)))
               <= Lgb * nrm n (vsub (ksv_th j) (th tj)))
    by (apply Hgb_lip; [apply Hiter_K; exact HjN | apply Htraj_K; lra]).
  assert (H4 := ksv_euler_truncation n ksv_gbar th Kset Lgb Gb tf ltac:(lra) Hgb_lip Hgb_bound
                  Htraj_K Hode tj eta_s Htj ltac:(lra) Hj').
  assert (Lg * ksv_delta j <= Lg * (ksv_d0 + 2 * ksv_B / c * (eta_s / eta)))
    by (apply Rmult_le_compat_l; assumption).
  assert (eta_s * nrm n (vsub gk (ksv_gbar (ksv_th j)))
          <= eta_s * (Lg * (ksv_d0 + 2 * ksv_B / c * (eta_s / eta))))
    by (apply Rmult_le_compat_l; lra).
  assert (eta_s * nrm n (vsub (ksv_gbar (ksv_th j)) (ksv_gbar (th tj)))
          <= eta_s * (Lgb * nrm n (vsub (ksv_th j) (th tj))))
    by (apply Rmult_le_compat_l; lra).
  assert (Heq : / 2 * (Lgb * Gb) * (eta_s * eta_s) = (Lgb * Gb) * eta_s * eta_s / 2) by field.
  rewrite Heq in H4. nra.
Qed.

Definition ksv_bound : R :=
  exp (Lgb * tf) * ((Lg * (ksv_d0 + 2 * ksv_B / c * (eta_s / eta))) / Lgb
                    + (Lgb * Gb) * eta_s / (2 * Lgb)).

(* the slow iterate tracks the ODE, one step past the last iterate known to be in K *)
Theorem ksv_slow_tracking (k : nat) : (k <= S N)%nat -> INR k * eta_s <= tf ->
  ksv_e k <= ksv_bound.
Proof.
  intros HkN Hk. unfold ksv_bound.
  assert (HB : 0 <= ksv_B) by (unfold ksv_B; apply Rmult_le_pos; [lra | apply ksv_Gg_nonneg]).
  assert (Hd0 : 0 <= ksv_d0) by apply nrm_nonneg.
  assert (Htf : 0 <= tf) by (pose proof (pos_INR k); nra).
  assert (HGb : 0 <= Gb) by (apply (ksv_Gb_nonneg n ksv_gbar th Kset Gb tf Hgb_bound Htraj_K); lra).
  set (ehat := fun j => if Nat.leb j k then ksv_e j else 0).
  assert (Hcut : ehat k = ksv_e k) by (unfold ehat; rewrite Nat.leb_refl; reflexivity).
  rewrite <- Hcut.
  apply (constant_step_tracking_end_to_end c eta eta_s ksv_B ksv_d0 Lg Lgb (Lgb * Gb) tf
           ksv_dhat ehat k Hc Heta Heta_s Hce HB Hd0 HLg HLgb
           ltac:(apply Rmult_le_pos; lra) Htf eq_refl ksv_dhat_rec).
  - unfold ehat. simpl. unfold ksv_e. simpl INR. rewrite Rmult_0_l.
    rewrite (ksv_nrm_ext n _ (vsub (th 0) (th 0))).
    + apply nrm_vsub_self.
    + intros i Hi. unfold vsub, ksv_th. simpl. rewrite (Hstart i Hi). reflexivity.
  - intros j.
    assert (Hrhs : 0 <= eta_s * (Lg * (ksv_d0 + 2 * ksv_B / c * (eta_s / eta)))
                        + (Lgb * Gb) * eta_s * eta_s / 2).
    { assert (0 <= 2 * ksv_B / c * (eta_s / eta)).
      { apply Rmult_le_pos; unfold Rdiv;
          [apply Rmult_le_pos; [lra | apply Rlt_le, Rinv_0_lt_compat; lra]
          | apply Rmult_le_pos; [lra | apply Rlt_le, Rinv_0_lt_compat; lra]]. }
      assert (0 <= Lg * (ksv_d0 + 2 * ksv_B / c * (eta_s / eta))) by (apply Rmult_le_pos; lra).
      assert (0 <= Lgb * Gb) by (apply Rmult_le_pos; lra).
      assert (0 <= (Lgb * Gb) * eta_s * eta_s / 2).
      { unfold Rdiv. repeat apply Rmult_le_pos; lra. }
      assert (0 <= eta_s * (Lg * (ksv_d0 + 2 * ksv_B / c * (eta_s / eta))))
        by (apply Rmult_le_pos; lra).
      lra. }
    assert (Hej : 0 <= ehat j) by (unfold ehat; destruct (Nat.leb j k); [apply nrm_nonneg | lra]).
    assert (Hpos1 : 0 <= (1 + eta_s * Lgb) * ehat j)
      by (apply Rmult_le_pos; [nra | exact Hej]).
    unfold ehat in Hpos1 |- *. destruct (Nat.leb_spec (S j) k) as [HSj | HSj].
    + assert (Hjk : (j <= k)%nat) by lia.
      replace (Nat.leb j k) with true by (symmetry; apply Nat.leb_le; exact Hjk).
      cbv iota.
      split; [apply nrm_nonneg |].
      apply ksv_e_rec; [lia |].
      apply Rle_trans with (INR k * eta_s); [| exact Hk].
      apply Rmult_le_compat_r; [lra |].
      rewrite <- S_INR. apply le_INR. exact HSj.
    + split; lra.
  - exact Hk.
Qed.
End Tracking.

(* ---- the slow iterates stay in K: derived, not assumed ---- *)
(* The constants are the global Lipschitz restricted to K, so K can be taken as the
   closed tube of radius r_th around the trajectory. If the tracking bound is at most r_th, the
   iterates never leave it, by induction: theta_0 = theta(0), and the bound for theta_(k+1)
   uses only the iterates up to k (ksv_slow_tracking runs one step past N). *)
Section TubeK.
Variables nx n : nat.
Variable Fx : (nat -> R) -> (nat -> R) -> (nat -> R).
Variable g : (nat -> R) -> (nat -> R) -> (nat -> R).
Variable xs : (nat -> R) -> (nat -> R).
Variable Kset : (nat -> R) -> Prop.
Variable th : R -> (nat -> R).
Variables c eta eta_s r Lxs Lg Lgb Gg Gb tf r_th : R.
Variables x0 th0 : nat -> R.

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
(* the fast error is in the r-ball on the horizon [0, tf] only *)
Hypothesis Hball : forall k, INR k * eta_s <= tf ->
  nrm nx (vsub (ksv_x Fx g eta_s x0 th0 k) (xs (ksv_th Fx g eta_s x0 th0 k))) <= r.
Hypothesis Hxs_lip : forall t t', Kset t -> Kset t' ->
  nrm nx (vsub (xs t) (xs t')) <= Lxs * nrm n (vsub t t').
Hypothesis Hg_lip : forall x t, Kset t -> nrm nx (vsub x (xs t)) <= r ->
  nrm n (vsub (g x t) (ksv_gbar g xs t)) <= Lg * nrm nx (vsub x (xs t)).
Hypothesis Hg_bound : forall x t, Kset t -> nrm nx (vsub x (xs t)) <= r -> nrm n (g x t) <= Gg.
Hypothesis Hgb_lip : forall t t', Kset t -> Kset t' ->
  nrm n (vsub (ksv_gbar g xs t) (ksv_gbar g xs t')) <= Lgb * nrm n (vsub t t').
Hypothesis Hgb_bound : forall t, Kset t -> nrm n (ksv_gbar g xs t) <= Gb.
(* K contains the closed r_th-tube around the trajectory on [0, tf] *)
Hypothesis Htube : forall s t, 0 <= s <= tf -> nrm n (vsub t (th s)) <= r_th -> Kset t.
Hypothesis Hode : forall s, 0 <= s <= tf -> forall i, (i <= n)%nat ->
  derivable_pt_lim (fun u => th u i) s (- ksv_gbar g xs (th s) i).
Hypothesis Hstart : forall i, (i <= n)%nat -> th0 i = th 0 i.
(* the separation of scales makes the tracking bound fit in the tube *)
Hypothesis Hsmall : ksv_bound nx Fx g xs c eta eta_s Lxs Lg Lgb Gg Gb tf x0 th0 <= r_th.

Lemma ksv_traj_in_K : forall s, 0 <= s <= tf -> Kset (th s).
Proof.
  intros s Hs. apply (Htube s); [exact Hs |]. rewrite nrm_vsub_self. exact Hr_th.
Qed.

Theorem ksv_iterates_stay_in_K (k : nat) : INR k * eta_s <= tf ->
  forall j, (j <= k)%nat -> Kset (ksv_th Fx g eta_s x0 th0 j).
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
    assert (Hin := IH Hk').
    assert (He : ksv_e n Fx g th eta_s x0 th0 (S k)
                 <= ksv_bound nx Fx g xs c eta eta_s Lxs Lg Lgb Gg Gb tf x0 th0).
    { apply (ksv_slow_tracking nx n Fx g xs Kset th c eta eta_s r Lxs Lg Lgb Gg Gb tf x0 th0)
        with (N := k); try assumption; try exact ksv_traj_in_K; try lia.
      intros i Hi. apply Hball. apply Rle_trans with (INR (S k) * eta_s); [| exact Hk].
      apply Rmult_le_compat_r; [lra | apply le_INR; lia]. }
    apply (Htube (INR (S k) * eta_s)).
    + split; [apply Rmult_le_pos; [apply pos_INR | lra] | exact Hk].
    + unfold ksv_e in He. lra.
Qed.

(* K.14 in R^n, with no hypothesis on where the slow iterates go *)
Theorem k14_tracking_vector (k : nat) : INR k * eta_s <= tf ->
  nrm n (vsub (ksv_th Fx g eta_s x0 th0 k) (th (INR k * eta_s)))
    <= ksv_bound nx Fx g xs c eta eta_s Lxs Lg Lgb Gg Gb tf x0 th0
  /\ nrm nx (vsub (ksv_x Fx g eta_s x0 th0 k) (xs (ksv_th Fx g eta_s x0 th0 k)))
    <= (1 - c * eta / 2) ^ k * ksv_d0 nx Fx g xs eta_s x0 th0
       + (2 * ksv_B Lxs Gg / c) * (eta_s / eta).
Proof.
  intros Hk.
  assert (Hin := ksv_iterates_stay_in_K k Hk).
  assert (Hball_k : forall j, (j <= k)%nat ->
    nrm nx (vsub (ksv_x Fx g eta_s x0 th0 j) (xs (ksv_th Fx g eta_s x0 th0 j))) <= r).
  { intros j Hj. apply Hball. apply Rle_trans with (INR k * eta_s); [| exact Hk].
    apply Rmult_le_compat_r; [lra | apply le_INR; exact Hj]. }
  split.
  - apply (ksv_slow_tracking nx n Fx g xs Kset th c eta eta_s r Lxs Lg Lgb Gg Gb tf x0 th0)
      with (N := k); try assumption; try exact ksv_traj_in_K; try lia; exact Hball_k.
  - apply (ksv_fast_bound nx n Fx g xs Kset c eta eta_s r Lxs Gg x0 th0) with (N := k);
      try assumption; try lia; exact Hball_k.
Qed.
End TubeK.
