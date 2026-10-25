(**********************************************************************)
(* Proposicion9FromTheFastFixedPoint.v  (2026-10-25)                  *)
(*                                                                    *)
(* Proposicion 9 (persecucion-evasion de reglas) derived from its own *)
(* data: the fast layer x_P' = a0 x_E + theta_P, x_E' = c0 x_P +      *)
(* theta_E and the objectives F_P = (x_P' - x_E)^2/2,                 *)
(* F_E = (x_E' + x_P)^2/2.  SlowRuleGameLQ.v takes the entries of J   *)
(* as a definition; here they come out of the fixed point.            *)
(*   (i)  p9_fixed_point(_unique); proposicion9_i_fast_map: M^2 =     *)
(*        a0 c0 I, so the map converges to x star from every start;   *)
(*        proposicion9_i_fast_ode: spec(M - I) in the left half-plane.*)
(*   (ii) proposicion9_ii_derived: each myopic gradient (state frozen,*)
(*        p9_gradP, p9_gradE) at the fixed point is J theta.          *)
(*   (iii) proposicion9_iii_hessians: both frozen Hessians are 1.     *)
(*   (iv) the regimes as statements about TRAJECTORIES of             *)
(*        theta' = - J theta (via PlanarLinearNoBoundedChaos.v):      *)
(*        convergent (exponentially), escape (no nontrivial one stays *)
(*        bounded), exact cycle (every trajectory periodic, omega     *)
(*        = sqrt(2/Delta)).                                           *)
(*   (vi) proposicion9_vi_reduced: Fbar_X = gbar_X^2/2; theta star = 0*)
(*        is the global minimum and, by the scalar second-order lemma *)
(*        of MyopicNashFirstOrder.v, a strict local Nash point of the *)
(*        reduced game unless c0 = 1 (resp. a0 = -1).                 *)
(*                                                                    *)
(* Observacion 15: observacion15_a (scalar wedge 0),                *)
(* observacion15_b_wedge (b^P wedge b^E from the objectives),        *)
(* observacion15_counterexample (a0 = 1: wedge 0, B_A <> 0).         *)
(*                                                                    *)
(* Nothing admitted, no axioms of its own.                            *)
(**********************************************************************)

Require Import Reals Lra Lia FunctionalExtensionality.
Require Import Libertad.RouthHurwitzLQ.
Require Import Libertad.SlowRuleGameLQ.
Require Import Libertad.PlanarLinearNoBoundedChaos.
Require Import Libertad.MyopicNashFirstOrder.
Open Scope R_scope.

Section Proposicion9Derived.

(* alpha_fast = a0, beta_fast = c0, as in SlowRuleGameLQ.v *)
Variables a0 c0 : R.
Hypothesis Hac : Rabs (a0 * c0) < 1.

Lemma p9_D_pos : 0 < Dlq a0 c0.
Proof. pose proof (Dlq_pos a0 c0 Hac). unfold Dlq in *. lra. Qed.

(* the fast layer x_P' = a0 x_E + theta_P, x_E' = c0 x_P + theta_E and its fixed point *)
Definition p9_xP (tP tE : R) : R := (tP + a0 * tE) / Dlq a0 c0.
Definition p9_xE (tP tE : R) : R := (c0 * tP + tE) / Dlq a0 c0.

Lemma p9_fixed_point (tP tE : R) :
  p9_xP tP tE = a0 * p9_xE tP tE + tP /\ p9_xE tP tE = c0 * p9_xP tP tE + tE.
Proof. pose proof p9_D_pos. unfold p9_xP, p9_xE, Dlq in *. split; field; lra. Qed.

Lemma p9_fixed_point_unique (tP tE xP xE : R) :
  xP = a0 * xE + tP -> xE = c0 * xP + tE -> xP = p9_xP tP tE /\ xE = p9_xE tP tE.
Proof.
  intros HP HE. pose proof p9_D_pos as HD. subst xE.
  assert (Hx : xP * Dlq a0 c0 = tP + a0 * tE).
  { unfold Dlq. replace (xP * (1 - a0 * c0)) with (xP - a0 * c0 * xP) by ring.
    rewrite HP at 1. ring. }
  assert (HxP : xP = p9_xP tP tE).
  { unfold p9_xP. apply (Rmult_eq_reg_r (Dlq a0 c0)); [| lra].
    unfold Rdiv. rewrite Rmult_assoc, Rinv_l by lra. lra. }
  split; [exact HxP |].
  rewrite HxP. unfold p9_xP, p9_xE. unfold Dlq in *. field. lra.
Qed.

(* (i) fast stability of the map: M^2 = a0 c0 I, so two steps contract the error by a0 c0 *)
Fixpoint p9_iter (tP tE x0P x0E : R) (t : nat) : R * R :=
  match t with
  | O => (x0P, x0E)
  | S t' => let (xP, xE) := p9_iter tP tE x0P x0E t' in (a0 * xE + tP, c0 * xP + tE)
  end.

Lemma p9_two_steps (tP tE x0P x0E : R) (k : nat) :
  fst (p9_iter tP tE x0P x0E (2 * k)) - p9_xP tP tE = (a0 * c0) ^ k * (x0P - p9_xP tP tE) /\
  snd (p9_iter tP tE x0P x0E (2 * k)) - p9_xE tP tE = (a0 * c0) ^ k * (x0E - p9_xE tP tE).
Proof.
  destruct (p9_fixed_point tP tE) as [FP FE].
  induction k as [| k [IHP IHE]].
  - simpl. split; ring.
  - replace (2 * S k)%nat with (S (S (2 * k))) by lia.
    remember (2 * k)%nat as m eqn:Hm.
    simpl. destruct (p9_iter tP tE x0P x0E m) as [xP xE] eqn:E. simpl in IHP, IHE |- *.
    split.
    + replace (a0 * (c0 * xP + tE) + tP - p9_xP tP tE) with (a0 * c0 * (xP - p9_xP tP tE)) by (rewrite FP at 2; rewrite FE; ring).
      rewrite IHP. ring.
    + replace (c0 * (a0 * xE + tP) + tE - p9_xE tP tE) with (a0 * c0 * (xE - p9_xE tP tE)) by (rewrite FE at 2; rewrite FP; ring).
      rewrite IHE. ring.
Qed.

Theorem proposicion9_i_fast_map (tP tE x0P x0E : R) :
  forall eps, 0 < eps -> exists T, forall t, (t >= T)%nat ->
    Rabs (fst (p9_iter tP tE x0P x0E t) - p9_xP tP tE) < eps /\
    Rabs (snd (p9_iter tP tE x0P x0E t) - p9_xE tP tE) < eps.
Proof.
  intros eps He.
  set (B := Rabs (x0P - p9_xP tP tE) + Rabs (x0E - p9_xE tP tE) +
            Rabs (fst (p9_iter tP tE x0P x0E 1) - p9_xP tP tE) + Rabs (snd (p9_iter tP tE x0P x0E 1) - p9_xE tP tE) + 1).
  assert (HB : 1 <= B) by (unfold B; pose proof (Rabs_pos (x0P - p9_xP tP tE)); pose proof (Rabs_pos (x0E - p9_xE tP tE));
    pose proof (Rabs_pos (fst (p9_iter tP tE x0P x0E 1) - p9_xP tP tE)); pose proof (Rabs_pos (snd (p9_iter tP tE x0P x0E 1) - p9_xE tP tE)); lra).
  destruct (pow_lt_1_zero (a0 * c0) Hac (eps / B)) as [N HN].
  { unfold Rdiv. apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra]. }
  exists (2 * N + 1)%nat. intros t Ht.
  destruct (Nat.Even_or_Odd t) as [[k Hk] | [k Hk]].
  - subst t. destruct (p9_two_steps tP tE x0P x0E k) as [EP EE].
    assert (Hk : (k >= N)%nat) by lia. specialize (HN k Hk).
    assert (Hr := Rabs_pos ((a0 * c0) ^ k)).
    rewrite EP, EE, !Rabs_mult. split.
    + apply Rle_lt_trans with (Rabs ((a0 * c0) ^ k) * B).
      * apply Rmult_le_compat_l; [exact Hr | unfold B; pose proof (Rabs_pos (x0E - p9_xE tP tE));
          pose proof (Rabs_pos (fst (p9_iter tP tE x0P x0E 1) - p9_xP tP tE)); pose proof (Rabs_pos (snd (p9_iter tP tE x0P x0E 1) - p9_xE tP tE)); lra].
      * replace eps with (eps / B * B) by (field; lra). apply Rmult_lt_compat_r; lra.
    + apply Rle_lt_trans with (Rabs ((a0 * c0) ^ k) * B).
      * apply Rmult_le_compat_l; [exact Hr | unfold B; pose proof (Rabs_pos (x0P - p9_xP tP tE));
          pose proof (Rabs_pos (fst (p9_iter tP tE x0P x0E 1) - p9_xP tP tE)); pose proof (Rabs_pos (snd (p9_iter tP tE x0P x0E 1) - p9_xE tP tE)); lra].
      * replace eps with (eps / B * B) by (field; lra). apply Rmult_lt_compat_r; lra.
  - subst t.
    (* odd times: start the two-step recursion from the state at time 1 *)
    assert (Hshift : forall j, p9_iter tP tE x0P x0E (S j) =
              p9_iter tP tE (fst (p9_iter tP tE x0P x0E 1)) (snd (p9_iter tP tE x0P x0E 1)) j).
    { induction j as [| j IH]; [simpl; reflexivity |].
      simpl. simpl in IH. rewrite IH. reflexivity. }
    replace (2 * k + 1)%nat with (S (2 * k)) by lia. rewrite Hshift.
    destruct (p9_two_steps tP tE (fst (p9_iter tP tE x0P x0E 1)) (snd (p9_iter tP tE x0P x0E 1)) k) as [EP EE].
    assert (Hk : (k >= N)%nat) by lia. specialize (HN k Hk).
    assert (Hr := Rabs_pos ((a0 * c0) ^ k)).
    rewrite EP, EE, !Rabs_mult. split.
    + apply Rle_lt_trans with (Rabs ((a0 * c0) ^ k) * B).
      * apply Rmult_le_compat_l; [exact Hr | unfold B; pose proof (Rabs_pos (x0P - p9_xP tP tE)); pose proof (Rabs_pos (x0E - p9_xE tP tE));
          pose proof (Rabs_pos (snd (p9_iter tP tE x0P x0E 1) - p9_xE tP tE)); lra].
      * replace eps with (eps / B * B) by (field; lra). apply Rmult_lt_compat_r; lra.
    + apply Rle_lt_trans with (Rabs ((a0 * c0) ^ k) * B).
      * apply Rmult_le_compat_l; [exact Hr | unfold B; pose proof (Rabs_pos (x0P - p9_xP tP tE)); pose proof (Rabs_pos (x0E - p9_xE tP tE));
          pose proof (Rabs_pos (fst (p9_iter tP tE x0P x0E 1) - p9_xP tP tE)); lra].
      * replace eps with (eps / B * B) by (field; lra). apply Rmult_lt_compat_r; lra.
Qed.

(* (i), the fast ODE: the roots of the characteristic polynomial of I - M (trace 2,
   determinant 1 - a0 c0) have positive real part, so spec(M - I) is in the left half-plane *)
Theorem proposicion9_i_fast_ode : Cre (root1 2 (Dlq a0 c0)) > 0 /\ Cre (root2 2 (Dlq a0 c0)) > 0.
Proof. apply (root_real_part_pos 2 (Dlq a0 c0)). pose proof p9_D_pos. split; lra. Qed.

(* (ii) the slow field is DERIVED from the objectives: each player's myopic gradient with the
   state frozen, evaluated at the fast fixed point, is linear in theta with matrix J *)
Definition p9_FP (xP xE tP : R) : R := (a0 * xE + tP - xE) * (a0 * xE + tP - xE) / 2.
Definition p9_FE (xP xE tE : R) : R := (c0 * xP + tE + xP) * (c0 * xP + tE + xP) / 2.

Lemma p9_half_sq_deriv (k s : R) : derivable_pt_lim (fun u => (k + u) * (k + u) / 2) s (k + s).
Proof.
  assert (Hl : derivable_pt_lim (fun u => k + u) s 1).
  { pose proof (derivable_pt_lim_plus (fun _ => k) (fun u => u) s 0 1 (derivable_pt_lim_const k s) (derivable_pt_lim_id s)) as H.
    unfold plus_fct in H. replace (0 + 1) with 1 in H by ring. exact H. }
  pose proof (derivable_pt_lim_mult _ _ s 1 1 Hl Hl) as Hm. unfold mult_fct in Hm.
  pose proof (derivable_pt_lim_scal _ (/ 2) s _ Hm) as Hs. unfold mult_real_fct in Hs.
  replace (fun u => (k + u) * (k + u) / 2) with (fun u => / 2 * ((k + u) * (k + u)))
    by (apply functional_extensionality; intro u; unfold Rdiv; ring).
  replace (k + s) with (/ 2 * (1 * (k + s) + (k + s) * 1)) by field. exact Hs.
Qed.

Lemma p9_gradP (xP xE tP : R) : derivable_pt_lim (fun s => p9_FP xP xE s) tP (a0 * xE + tP - xE).
Proof.
  unfold p9_FP. replace (fun s => (a0 * xE + s - xE) * (a0 * xE + s - xE) / 2)
    with (fun s => ((a0 * xE - xE) + s) * ((a0 * xE - xE) + s) / 2) by (apply functional_extensionality; intro s; unfold Rdiv; ring).
  replace (a0 * xE + tP - xE) with ((a0 * xE - xE) + tP) by ring. apply p9_half_sq_deriv.
Qed.

Lemma p9_gradE (xP xE tE : R) : derivable_pt_lim (fun s => p9_FE xP xE s) tE (c0 * xP + tE + xP).
Proof.
  unfold p9_FE. replace (fun s => (c0 * xP + s + xP) * (c0 * xP + s + xP) / 2)
    with (fun s => ((c0 * xP + xP) + s) * ((c0 * xP + xP) + s) / 2) by (apply functional_extensionality; intro s; unfold Rdiv; ring).
  replace (c0 * xP + tE + xP) with ((c0 * xP + xP) + tE) by ring. apply p9_half_sq_deriv.
Qed.

Theorem proposicion9_ii_derived (tP tE : R) :
  a0 * p9_xE tP tE + tP - p9_xE tP tE = J11 a0 c0 * tP + J12 a0 c0 * tE /\
  c0 * p9_xP tP tE + tE + p9_xP tP tE = J21 a0 c0 * tP + J22 a0 c0 * tE.
Proof.
  pose proof p9_D_pos. destruct (p9_fixed_point tP tE) as [FP FE].
  unfold J11, J12, J21, J22. split.
  - rewrite <- FP. unfold p9_xP, p9_xE, Dlq in *. field. lra.
  - rewrite <- FE. unfold p9_xP, p9_xE, Dlq in *. field. lra.
Qed.

(* (iii) the frozen own-objective Hessians are identically 1 *)
Theorem proposicion9_iii_hessians (xP xE tP tE : R) :
  derivable_pt_lim (fun s => a0 * xE + s - xE) tP 1 /\ derivable_pt_lim (fun s => c0 * xP + s + xP) tE 1.
Proof.
  split.
  - pose proof (derivable_pt_lim_plus (fun _ => a0 * xE - xE) (fun s => s) tP 0 1 (derivable_pt_lim_const _ tP) (derivable_pt_lim_id tP)) as H.
    unfold plus_fct in H. replace (0 + 1) with 1 in H by ring.
    replace (fun s => a0 * xE + s - xE) with (fun s => a0 * xE - xE + s) by (apply functional_extensionality; intro; ring). exact H.
  - pose proof (derivable_pt_lim_plus (fun _ => c0 * xP + xP) (fun s => s) tE 0 1 (derivable_pt_lim_const _ tE) (derivable_pt_lim_id tE)) as H.
    unfold plus_fct in H. replace (0 + 1) with 1 in H by ring.
    replace (fun s => c0 * xP + s + xP) with (fun s => c0 * xP + xP + s) by (apply functional_extensionality; intro; ring). exact H.
Qed.

(* (iv) the three regimes as statements about TRAJECTORIES of theta' = - J theta *)
Section Trajectories.
Variables x y : R -> R.
Hypothesis Hx : forall t, derivable_pt_lim x t (- J11 a0 c0 * x t + - J12 a0 c0 * y t).
Hypothesis Hy : forall t, derivable_pt_lim y t (- J21 a0 c0 * x t + - J22 a0 c0 * y t).

Lemma p9_delta : p13_delta (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0) = detJ a0 c0.
Proof. unfold p13_delta, detJ. ring. Qed.

Lemma p9_tau : p13_tau (- J11 a0 c0) (- J22 a0 c0) = - trJ a0 c0.
Proof. unfold p13_tau, trJ. ring. Qed.

Lemma p9_det_pos : 0 < p13_delta (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0).
Proof. rewrite p9_delta. pose proof (detJ_pos a0 c0 Hac). lra. Qed.

Lemma p9_trJ_sign : trJ a0 c0 = (2 + a0 - c0) / Dlq a0 c0.
Proof. exact (trJ_eq a0 c0 Hac). Qed.

Theorem proposicion9_iv_convergent : c0 - a0 < 2 ->
  forall eps, 0 < eps -> exists T, forall t, T <= t -> 0 <= t -> x t * x t + y t * y t < eps.
Proof.
  intro Hr. apply (p13_converges _ _ _ _ p9_det_pos x y Hx Hy).
  rewrite p9_tau, p9_trJ_sign. pose proof p9_D_pos.
  assert (0 < (2 + a0 - c0) / Dlq a0 c0) by (unfold Rdiv; apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra]). lra.
Qed.

(* and the convergence is exponential: det J |theta(t)|^2 <= W(0) e^{-kappa t} *)
Theorem proposicion9_iv_convergent_exponential : c0 - a0 < 2 ->
  exists kappa, 0 < kappa /\ forall t, 0 <= t ->
    detJ a0 c0 * (x t * x t + y t * y t) <=
    p13_Wt (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0) x y 0 * exp (- kappa * t).
Proof.
  intro Hr. rewrite <- p9_delta.
  apply (p13_exponential _ _ _ _ p9_det_pos x y Hx Hy).
  rewrite p9_tau, p9_trJ_sign. pose proof p9_D_pos.
  assert (0 < (2 + a0 - c0) / Dlq a0 c0) by (unfold Rdiv; apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra]). lra.
Qed.

Theorem proposicion9_iv_escape : 2 < c0 - a0 -> (x 0 <> 0 \/ y 0 <> 0) ->
  ~ (exists B, forall t, 0 <= t -> x t * x t + y t * y t <= B).
Proof.
  intros Hr Hne [B HB].
  assert (Htau : 0 < p13_tau (- J11 a0 c0) (- J22 a0 c0)).
  { rewrite p9_tau, p9_trJ_sign. pose proof p9_D_pos.
    assert (HiD : 0 < / Dlq a0 c0) by (apply Rinv_0_lt_compat; lra).
    assert ((2 + a0 - c0) / Dlq a0 c0 < 0) by (unfold Rdiv; nra). lra. }
  destruct (p13_escape _ _ _ _ p9_det_pos x y Hx Hy Htau B HB 0 (Rle_refl 0)) as [E1 E2].
  destruct Hne; contradiction.
Qed.

(* the exact cycle: every nontrivial trajectory is periodic, with omega^2 = det J = 2/Delta *)
Theorem proposicion9_iv_cycle : c0 - a0 = 2 ->
  p13_om (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0) = sqrt (2 / Dlq a0 c0) /\
  forall t, 0 <= t ->
    x (t + p13_period (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0)) = x t /\
    y (t + p13_period (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0)) = y t.
Proof.
  intro Hr.
  assert (Htau : p13_tau (- J11 a0 c0) (- J22 a0 c0) = 0) by (rewrite p9_tau, (regime_ciclo a0 c0 Hac Hr); ring).
  split.
  - unfold p13_om. rewrite p9_delta, (detJ_eq a0 c0 Hac). reflexivity.
  - intros t Ht.
    assert (HP := p13_period_pos _ _ _ _ p9_det_pos).
    destruct (p13_unique _ _ _ _ p9_det_pos Htau x y (x 0) (y 0) Hx Hy eq_refl eq_refl t Ht) as [U1 U2].
    destruct (p13_unique _ _ _ _ p9_det_pos Htau x y (x 0) (y 0) Hx Hy eq_refl eq_refl
                (t + p13_period (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0)) ltac:(lra)) as [V1 V2].
    destruct (p13_periodic _ _ _ _ p9_det_pos (x 0) (y 0) t) as [W1 W2].
    rewrite V1, V2, W1, W2, U1, U2. split; reflexivity.
Qed.

End Trajectories.

(* (vi) the reduced objectives are half the squared slow field, so theta* = 0 is their global
   minimum, and a strict local one in each player's own rule unless c0 = 1 (resp. a0 = -1) *)
Theorem proposicion9_vi_reduced (tP tE : R) :
  p9_FP (p9_xP tP tE) (p9_xE tP tE) tP = (J11 a0 c0 * tP + J12 a0 c0 * tE) * (J11 a0 c0 * tP + J12 a0 c0 * tE) / 2 /\
  p9_FE (p9_xP tP tE) (p9_xE tP tE) tE = (J21 a0 c0 * tP + J22 a0 c0 * tE) * (J21 a0 c0 * tP + J22 a0 c0 * tE) / 2.
Proof.
  destruct (proposicion9_ii_derived tP tE) as [E1 E2]. unfold p9_FP, p9_FE. rewrite E1, E2. split; reflexivity.
Qed.

Corollary proposicion9_vi_global_min (tP tE : R) :
  p9_FP (p9_xP 0 0) (p9_xE 0 0) 0 <= p9_FP (p9_xP tP tE) (p9_xE tP tE) tP /\
  p9_FE (p9_xP 0 0) (p9_xE 0 0) 0 <= p9_FE (p9_xP tP tE) (p9_xE tP tE) tE.
Proof.
  destruct (proposicion9_vi_reduced tP tE) as [E1 E2]. destruct (proposicion9_vi_reduced 0 0) as [Z1 Z2].
  rewrite E1, E2, Z1, Z2.
  pose proof (Rle_0_sqr (J11 a0 c0 * tP + J12 a0 c0 * tE)). pose proof (Rle_0_sqr (J21 a0 c0 * tP + J22 a0 c0 * tE)).
  unfold Rsqr in *. split; lra.
Qed.

Lemma p9_quad_derivs (k : R) (s : R) :
  derivable_pt_lim (fun u => (k * u) * (k * u) / 2) s (k * (k * s)) /\
  derivable_pt_lim (fun u => k * (k * u)) s (k * k).
Proof.
  split.
  - pose proof (p9_half_sq_deriv 0 s) as H.
    pose proof (derivable_pt_lim_comp (fun u => k * u) (fun u => (0 + u) * (0 + u) / 2) s k (0 + k * s)) as C.
    assert (Hl : derivable_pt_lim (fun u => k * u) s k).
    { pose proof (derivable_pt_lim_scal (fun u => u) k s 1 (derivable_pt_lim_id s)) as Hs.
      unfold mult_real_fct in Hs. replace (k * 1) with k in Hs by ring. exact Hs. }
    specialize (C Hl (p9_half_sq_deriv 0 (k * s))). unfold comp in C.
    replace (fun u => (k * u) * (k * u) / 2) with (fun u => (0 + k * u) * (0 + k * u) / 2)
      by (apply functional_extensionality; intro u; unfold Rdiv; ring).
    replace (k * (k * s)) with ((0 + k * s) * k) by ring. exact C.
  - pose proof (derivable_pt_lim_scal (fun u => k * u) k s k
                  (ltac:(pose proof (derivable_pt_lim_scal (fun u => u) k s 1 (derivable_pt_lim_id s)) as Hs;
                         unfold mult_real_fct in Hs; replace (k * 1) with k in Hs by ring; exact Hs))) as H.
    unfold mult_real_fct in H. exact H.
Qed.

Theorem proposicion9_vi_strict_nash :
  c0 <> 1 -> exists rho, 0 < rho /\ forall s, 0 < Rabs s < rho ->
    p9_FP (p9_xP 0 0) (p9_xE 0 0) 0 < p9_FP (p9_xP s 0) (p9_xE s 0) s.
Proof.
  intro Hc.
  assert (HJ : J11 a0 c0 <> 0).
  { unfold J11. pose proof p9_D_pos as HD0. intro HJ0. apply Hc.
    assert (1 - c0 = 0).
    { apply (Rmult_eq_reg_r (/ Dlq a0 c0)); [| apply Rinv_neq_0_compat; lra]. rewrite Rmult_0_l. exact HJ0. }
    lra. }
  set (k := J11 a0 c0).
  destruct (proposicion6_ii_second_order (fun u => (k * u) * (k * u) / 2) (fun u => k * (k * u)) (fun _ => k * k) 1)
    as [rho [Hrho Hm]].
  - lra.
  - intros u _. apply p9_quad_derivs.
  - intros u _. apply p9_quad_derivs.
  - ring.
  - assert (0 < k * k) by (apply Rsqr_pos_lt in HJ; unfold Rsqr in HJ; exact HJ). lra.
  - apply continuity_pt_const. intros u v; reflexivity.
  - exists rho. split; [exact Hrho |]. intros s Hs.
    destruct (proposicion9_vi_reduced s 0) as [E1 _]. destruct (proposicion9_vi_reduced 0 0) as [Z1 _].
    rewrite E1, Z1. fold k. specialize (Hm s Hs). cbv beta in Hm.
    replace ((k * s + J12 a0 c0 * 0) * (k * s + J12 a0 c0 * 0) / 2) with ((k * s) * (k * s) / 2) by (unfold Rdiv; ring).
    replace ((k * 0 + J12 a0 c0 * 0) * (k * 0 + J12 a0 c0 * 0) / 2) with ((k * 0) * (k * 0) / 2) by (unfold Rdiv; ring).
    exact Hm.
Qed.

Theorem proposicion9_vi_strict_nash_E :
  a0 <> -1 -> exists rho, 0 < rho /\ forall s, 0 < Rabs s < rho ->
    p9_FE (p9_xP 0 0) (p9_xE 0 0) 0 < p9_FE (p9_xP 0 s) (p9_xE 0 s) s.
Proof.
  intro Ha.
  assert (HJ : J22 a0 c0 <> 0).
  { unfold J22. pose proof p9_D_pos as HD0. intro HJ0. apply Ha.
    assert (1 + a0 = 0).
    { apply (Rmult_eq_reg_r (/ Dlq a0 c0)); [| apply Rinv_neq_0_compat; lra]. rewrite Rmult_0_l. exact HJ0. }
    lra. }
  set (k := J22 a0 c0).
  destruct (proposicion6_ii_second_order (fun u => (k * u) * (k * u) / 2) (fun u => k * (k * u)) (fun _ => k * k) 1)
    as [rho [Hrho Hm]].
  - lra.
  - intros u _. apply p9_quad_derivs.
  - intros u _. apply p9_quad_derivs.
  - ring.
  - assert (0 < k * k) by (apply Rsqr_pos_lt in HJ; unfold Rsqr in HJ; exact HJ). lra.
  - apply continuity_pt_const. intros u v; reflexivity.
  - exists rho. split; [exact Hrho |]. intros s Hs.
    destruct (proposicion9_vi_reduced 0 s) as [_ E2]. destruct (proposicion9_vi_reduced 0 0) as [_ Z2].
    rewrite E2, Z2. fold k. specialize (Hm s Hs). cbv beta in Hm.
    replace ((J21 a0 c0 * 0 + k * s) * (J21 a0 c0 * 0 + k * s) / 2) with ((k * s) * (k * s) / 2) by (unfold Rdiv; ring).
    replace ((J21 a0 c0 * 0 + k * 0) * (J21 a0 c0 * 0 + k * 0) / 2) with ((k * 0) * (k * 0) / 2) by (unfold Rdiv; ring).
    exact Hm.
Qed.

(* ---------- Observacion 15: the two canonical readings fail here ---------- *)

(* (a) scalar behaviours: the wedge of two reals is zero, whatever the rule *)
Theorem observacion15_a (bP bE : R) : bP * bE - bE * bP = 0.
Proof. ring. Qed.

(* (b) b^X := - grad_x F_X at the fast equilibrium.  grad_x F_P = (0, (a0 - 1) gbar_P),
   grad_x F_E = ((1 + c0) gbar_E, 0); both partials come from p9_half_sq_deriv *)
Lemma observacion15_gradients (xP xE tP tE : R) :
  derivable_pt_lim (fun s => p9_FP xP s tP) xE ((a0 - 1) * (a0 * xE + tP - xE)) /\
  derivable_pt_lim (fun s => p9_FE s xE tE) xP ((c0 + 1) * (c0 * xP + tE + xP)).
Proof.
  split.
  - unfold p9_FP.
    pose proof (derivable_pt_lim_comp (fun s => (a0 - 1) * s) (fun u => (tP + u) * (tP + u) / 2) xE (a0 - 1) (tP + (a0 - 1) * xE)) as C.
    assert (Hl : derivable_pt_lim (fun s => (a0 - 1) * s) xE (a0 - 1)).
    { pose proof (derivable_pt_lim_scal (fun s => s) (a0 - 1) xE 1 (derivable_pt_lim_id xE)) as H.
      unfold mult_real_fct in H. replace ((a0 - 1) * 1) with (a0 - 1) in H by ring. exact H. }
    specialize (C Hl (p9_half_sq_deriv tP ((a0 - 1) * xE))). unfold comp in C.
    replace (fun s => (a0 * s + tP - s) * (a0 * s + tP - s) / 2) with (fun s => (tP + (a0 - 1) * s) * (tP + (a0 - 1) * s) / 2)
      by (apply functional_extensionality; intro s; unfold Rdiv; ring).
    replace ((a0 - 1) * (a0 * xE + tP - xE)) with ((tP + (a0 - 1) * xE) * (a0 - 1)) by ring. exact C.
  - unfold p9_FE.
    pose proof (derivable_pt_lim_comp (fun s => (c0 + 1) * s) (fun u => (tE + u) * (tE + u) / 2) xP (c0 + 1) (tE + (c0 + 1) * xP)) as C.
    assert (Hl : derivable_pt_lim (fun s => (c0 + 1) * s) xP (c0 + 1)).
    { pose proof (derivable_pt_lim_scal (fun s => s) (c0 + 1) xP 1 (derivable_pt_lim_id xP)) as H.
      unfold mult_real_fct in H. replace ((c0 + 1) * 1) with (c0 + 1) in H by ring. exact H. }
    specialize (C Hl (p9_half_sq_deriv tE ((c0 + 1) * xP))). unfold comp in C.
    replace (fun s => (c0 * s + tE + s) * (c0 * s + tE + s) / 2) with (fun s => (tE + (c0 + 1) * s) * (tE + (c0 + 1) * s) / 2)
      by (apply functional_extensionality; intro s; unfold Rdiv; ring).
    replace ((c0 + 1) * (c0 * xP + tE + xP)) with ((tE + (c0 + 1) * xP) * (c0 + 1)) by ring. exact C.
Qed.

(* F_P does not depend on x_P nor F_E on x_E, so b^P = (0, -(a0-1) gbar_P), b^E = (-(1+c0) gbar_E, 0)
   at the fast equilibrium, and their wedge is -(a0-1)(1+c0) gbar_P gbar_E *)
Theorem observacion15_b_wedge (tP tE : R) :
  (0 * 0 - (- ((a0 - 1) * (a0 * p9_xE tP tE + tP - p9_xE tP tE))) * (- ((c0 + 1) * (c0 * p9_xP tP tE + tE + p9_xP tP tE))))
  = - (a0 - 1) * (1 + c0) * (J11 a0 c0 * tP + J12 a0 c0 * tE) * (J21 a0 c0 * tP + J22 a0 c0 * tE).
Proof. destruct (proposicion9_ii_derived tP tE) as [E1 E2]. rewrite E1, E2. ring. Qed.

(* the explicit counterexample: at a0 = 1 the wedge vanishes identically while B_A does not *)
Theorem observacion15_counterexample :
  a0 = 1 -> (forall tP tE, - (a0 - 1) * (1 + c0) * (J11 a0 c0 * tP + J12 a0 c0 * tE) * (J21 a0 c0 * tP + J22 a0 c0 * tE) = 0) /\
  (-1 < c0 -> A21 a0 c0 <> 0).
Proof.
  intro Ha. split.
  - intros tP tE. rewrite Ha. ring.
  - intro Hc. unfold A21. pose proof p9_D_pos as HD. intro H.
    assert (Hn : 2 + c0 - a0 = 0).
    { apply (Rmult_eq_reg_r (/ (2 * Dlq a0 c0))); [| apply Rinv_neq_0_compat; lra].
      rewrite Rmult_0_l. unfold Rdiv in H. rewrite <- H. ring. }
    lra.
Qed.

End Proposicion9Derived.
