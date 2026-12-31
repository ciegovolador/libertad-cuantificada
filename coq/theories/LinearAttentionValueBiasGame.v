(**********************************************************************)
(* LinearAttentionValueBiasGame.v                                     *)
(*                                                                    *)
(* LINEAR ATTENTION WITH THE RULE AS A VALUE OFFSET IS THE CLOSED-FORM *)
(* PURSUIT-EVASION GAME. Each player attends, with fixed queries and keys, *)
(* over regions read from the other player's state: scores s_i fixed, *)
(* values V_i = v_i x + c_i theta, the learned rule theta an offset.  *)
(*  - the behaviour is affine, b = alpha x + kappa theta, alpha = sum s_i v_i *)
(*    and kappa = sum s_i c_i (la_behaviour_is_affine, la_fast_layer); *)
(*  - its fast fixed point is the closed form of the affine layer at the *)
(*    rescaled rules kappa theta (la_fixed_point);                    *)
(*  - with the quadratic pursuit/evasion objectives, the own gradients in *)
(*    the offsets (la_own_gradients) give the slow field K J K theta, *)
(*    K = diag(kappa_P, kappa_E), J the closed-form matrix            *)
(*    (la_slow_field_is_KJK); with kappa = 1 it is theta' = -J theta  *)
(*    (la_unit_rules_give_the_closed_form).                           *)
(* A rule that multiplies the state is outside: the curvature in theta *)
(* then depends on the state (la_multiplicative_rule_has_...).        *)
(* No functional extensionality: derivatives are moved pointwise      *)
(* (la_dpl_ext).                                                      *)
(*                                                                    *)
(* 12 Qed, 0 Admitted; coqc and ./coq/check.sh exit 0.                *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.RouthHurwitzLQ.
Require Import Libertad.SlowRuleGameLQ.
Require Import Libertad.GibbsVariationalGeneralR.
Require Import Libertad.Proposicion9FromTheFastFixedPoint.
Open Scope R_scope.

(* derivatives are pointwise: equal functions have equal derivatives, no extensionality axiom *)
Lemma la_dpl_ext (f g : R -> R) (x l : R) :
  (forall y, f y = g y) -> derivable_pt_lim f x l -> derivable_pt_lim g x l.
Proof.
  intros E H eps He. destruct (H eps He) as [d Hd]. exists d. intros h Hh Hhd.
  rewrite <- !E. apply Hd; assumption.
Qed.

(* d/ds (A + k s)^2 / 2 = k (A + k s) *)
Lemma la_dsq (A k s : R) : derivable_pt_lim (fun u => (A + k * u) * (A + k * u) / 2) s (k * (A + k * s)).
Proof.
  pose proof (derivable_pt_lim_comp (fun u => k * u) (fun w => (A + w) * (A + w) / 2) s k
                (A + k * s)) as C.
  assert (H1 : derivable_pt_lim (fun u => k * u) s k).
  { apply (la_dpl_ext (fun u => k * id u)); [intro; unfold id; reflexivity|].
    pose proof (derivable_pt_lim_scal id k s 1 (derivable_pt_lim_id s)) as Hs.
    unfold mult_real_fct in Hs. replace (k * 1) with k in Hs by ring. exact Hs. }
  assert (H2 : derivable_pt_lim (fun w => (A + w) * (A + w) / 2) (k * s) (A + k * s)).
  { apply (p9_half_sq_deriv A (k * s)). }
  specialize (C H1 H2). unfold comp in C.
  replace (k * (A + k * s)) with ((A + k * s) * k) by ring. exact C.
Qed.

Section LinearAttentionValueBias.

(* Linear attention with fixed queries and keys over n+1 regions read from the OTHER player's
   state: scores s_i = <q, k_i> are fixed; values V_i = v_i x + c_i theta read that state with a
   fixed slope v_i and carry the learned rule theta as an offset with fixed weight c_i. *)
Variable n : nat.
Variables sP vP cP sE vE cE : nat -> R.

Definition la_b (s v c : nat -> R) (x th : R) : R := sum_f_R0 (fun i => s i * (v i * x + c i * th)) n.
Definition la_slope (s v : nat -> R) : R := sum_f_R0 (fun i => s i * v i) n.

(* the behaviour is affine: slope alpha = sum s_i v_i on the state, kappa = sum s_i c_i on the rule *)
Theorem la_behaviour_is_affine (s v c : nat -> R) (x th : R) :
  la_b s v c x th = la_slope s v * x + la_slope s c * th.
Proof.
  unfold la_b, la_slope.
  rewrite (gv_sum_ext _ (fun i => x * (s i * v i) + th * (s i * c i))) by (intros i _; ring).
  rewrite gv_sum_add, !gv_sum_scal. ring.
Qed.

Let a0 := la_slope sP vP.
Let c0 := la_slope sE vE.
Let kP := la_slope sP cP.
Let kE := la_slope sE cE.
Hypothesis Hac : Rabs (a0 * c0) < 1.

(* P chases E, E evades P: the quadratic own objectives on the next own state *)
Definition la_FP (xP xE tP : R) : R := (la_b sP vP cP xE tP - xE) * (la_b sP vP cP xE tP - xE) / 2.
Definition la_FE (xP xE tE : R) : R := (la_b sE vE cE xP tE + xP) * (la_b sE vE cE xP tE + xP) / 2.

(* the fast layer of the game is the affine pursuit-evasion layer in the rescaled rules kappa theta *)
Theorem la_fast_layer (xP xE tP tE : R) :
  la_b sP vP cP xE tP = a0 * xE + kP * tP /\ la_b sE vE cE xP tE = c0 * xP + kE * tE.
Proof. split; apply la_behaviour_is_affine. Qed.

(* its fixed point is the closed form of the affine layer, evaluated at the rescaled rules *)
Theorem la_fixed_point (tP tE : R) :
  la_b sP vP cP (p9_xE a0 c0 (kP * tP) (kE * tE)) tP = p9_xP a0 c0 (kP * tP) (kE * tE) /\
  la_b sE vE cE (p9_xP a0 c0 (kP * tP) (kE * tE)) tE = p9_xE a0 c0 (kP * tP) (kE * tE).
Proof.
  destruct (p9_fixed_point a0 c0 Hac (kP * tP) (kE * tE)) as [FP FE].
  rewrite !la_behaviour_is_affine. fold a0 c0 kP kE. split; [rewrite FP | rewrite FE]; ring.
Qed.

(* the own gradients, taken in the learned offsets *)
Theorem la_own_gradients (xP xE tP tE : R) :
  derivable_pt_lim (fun s => la_FP xP xE s) tP (kP * (a0 * xE + kP * tP - xE)) /\
  derivable_pt_lim (fun s => la_FE xP xE s) tE (kE * (c0 * xP + kE * tE + xP)).
Proof.
  split.
  - apply (la_dpl_ext (fun u => (a0 * xE - xE + kP * u) * (a0 * xE - xE + kP * u) / 2)).
    + intro u. unfold la_FP. rewrite la_behaviour_is_affine. fold a0 kP. f_equal; ring.
    + replace (kP * (a0 * xE + kP * tP - xE)) with (kP * (a0 * xE - xE + kP * tP)) by ring.
      apply la_dsq.
  - apply (la_dpl_ext (fun u => (c0 * xP + xP + kE * u) * (c0 * xP + xP + kE * u) / 2)).
    + intro u. unfold la_FE. rewrite la_behaviour_is_affine. fold c0 kE. f_equal; ring.
    + replace (kE * (c0 * xP + kE * tE + xP)) with (kE * (c0 * xP + xP + kE * tE)) by ring.
      apply la_dsq.
Qed.

(* THE REDUCTION: at the fast fixed point the slow field in the learned offsets is K J K theta,
   K = diag(kP, kE) and J the closed-form matrix of the pursuit-evasion game *)
Theorem la_slow_field_is_KJK (tP tE : R) :
  let xP := p9_xP a0 c0 (kP * tP) (kE * tE) in
  let xE := p9_xE a0 c0 (kP * tP) (kE * tE) in
  kP * (a0 * xE + kP * tP - xE) = kP * (J11 a0 c0 * (kP * tP) + J12 a0 c0 * (kE * tE)) /\
  kE * (c0 * xP + kE * tE + xP) = kE * (J21 a0 c0 * (kP * tP) + J22 a0 c0 * (kE * tE)).
Proof.
  intros xP xE. pose proof (p9_D_pos a0 c0 Hac) as HD.
  destruct (p9_fixed_point a0 c0 Hac (kP * tP) (kE * tE)) as [FP FE].
  unfold J11, J12, J21, J22. split.
  - apply Rmult_eq_compat_l. unfold xE. rewrite <- FP. unfold xP, p9_xP, p9_xE, Dlq in *. field. lra.
  - apply Rmult_eq_compat_l. unfold xP. rewrite <- FE. unfold xE, p9_xP, p9_xE, Dlq in *. field. lra.
Qed.

(* with the rule in its own units (kappa = 1) it IS the closed-form game: theta' = - J theta *)
Corollary la_unit_rules_give_the_closed_form (HP : kP = 1) (HE : kE = 1) (tP tE : R) :
  let xP := p9_xP a0 c0 tP tE in
  let xE := p9_xE a0 c0 tP tE in
  kP * (a0 * xE + kP * tP - xE) = J11 a0 c0 * tP + J12 a0 c0 * tE /\
  kE * (c0 * xP + kE * tE + xP) = J21 a0 c0 * tP + J22 a0 c0 * tE.
Proof.
  intros xP xE. pose proof (la_slow_field_is_KJK tP tE) as H. simpl in H.
  rewrite HP, HE in *. rewrite !Rmult_1_l in *. exact H.
Qed.

(* with kappa <> 1 the field is K J K, similar to J K^2: its determinant keeps the sign of det J,
   and the regime is decided by the sign of its trace *)
Theorem la_KJK_det :
  (kP * J11 a0 c0 * kP) * (kE * J22 a0 c0 * kE) - (kP * J12 a0 c0 * kE) * (kE * J21 a0 c0 * kP)
  = kP * kP * (kE * kE) * detJ a0 c0.
Proof. unfold detJ. ring. Qed.

Theorem la_KJK_det_pos (HkP : kP <> 0) (HkE : kE <> 0) :
  0 < (kP * J11 a0 c0 * kP) * (kE * J22 a0 c0 * kE) - (kP * J12 a0 c0 * kE) * (kE * J21 a0 c0 * kP).
Proof.
  rewrite la_KJK_det. pose proof (detJ_pos a0 c0 Hac) as Hd.
  assert (0 < kP * kP) by (destruct (Rlt_dec 0 kP); [nra | assert (kP < 0) by lra; nra]).
  assert (0 < kE * kE) by (destruct (Rlt_dec 0 kE); [nra | assert (kE < 0) by lra; nra]).
  assert (0 < kP * kP * (kE * kE)) by (apply Rmult_lt_0_compat; assumption).
  apply Rmult_lt_0_compat; [assumption | lra].
Qed.

Theorem la_KJK_trace :
  kP * J11 a0 c0 * kP + kE * J22 a0 c0 * kE = kP * kP * J11 a0 c0 + kE * kE * J22 a0 c0.
Proof. ring. Qed.

End LinearAttentionValueBias.

(* A rule that MULTIPLIES the state is outside the reduction: with b = theta x the slow field
   is not linear in theta.  Witness: one player, b = th * x, objective (b - 1)^2 / 2 at x = 1 has
   own gradient th - 1 at x = 1 but 2 (2 th - 1) at x = 2: the slope in theta depends on the state,
   so no constant J exists once the state moves with theta. *)
Lemma la_multiplicative_rule_has_state_dependent_curvature :
  (forall th : R, derivable_pt_lim (fun u => (u * 1 - 1) * (u * 1 - 1) / 2) th (1 * (- 1 + 1 * th))) /\
  (forall th : R, derivable_pt_lim (fun u => (u * 2 - 1) * (u * 2 - 1) / 2) th (2 * (- 1 + 2 * th))).
Proof.
  split; intro th.
  - apply (la_dpl_ext (fun u => (- 1 + 1 * u) * (- 1 + 1 * u) / 2)); [intro; f_equal; ring | apply la_dsq].
  - apply (la_dpl_ext (fun u => (- 1 + 2 * u) * (- 1 + 2 * u) / 2)); [intro; f_equal; ring | apply la_dsq].
Qed.
