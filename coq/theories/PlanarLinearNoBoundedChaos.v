(**********************************************************************)
(* PlanarLinearNoBoundedChaos.v  (2026-10-25)                         *)
(*                                                                    *)
(* Proposicion 13 for the slow field it names: the scalar case of     *)
(* Proposicion 9, where the slow field is exactly linear, gbar = J    *)
(* theta, with det J = 2/Delta > 0.  No Poincare-Bendixson.           *)
(*                                                                    *)
(* proposicion13_linear: for theta' = A theta in R^2 with det A > 0,  *)
(* every omega-limit point of a bounded forward orbit is the fixed    *)
(* point 0, or lies on a non-constant periodic orbit that is the only *)
(* solution through it.  So the omega-limit set is made only of fixed *)
(* points and periodic orbits: bounded chaos (Definicion 6) cannot    *)
(* occur.  The tool is one quadratic form,                            *)
(*   W = det A |theta|^2 + |A theta|^2,  dW/dt = 2 tr A |A theta|^2,  *)
(* an identity by Cayley-Hamilton (p13_W_identity):                   *)
(*   tr A < 0: every solution converges to 0, exponentially          *)
(*   (p13_converges, p13_exponential);                                *)
(*   tr A > 0: only theta = 0 stays bounded (p13_escape);             *)
(*   tr A = 0: A^2 = -det A I, so cos(om t) p + sin(om t)/om A p is   *)
(*   periodic through every p (p13_Px, p13_periodic), and W of the    *)
(*   difference is constant, hence the solution is unique             *)
(*   (p13_unique).                                                    *)
(* proposicion13_prop9: the instance A = -J of Proposicion 9          *)
(* (SlowRuleGameLQ.v); the periodic branch occurs exactly when        *)
(* c0 - a0 = 2, the regime_ciclo of that file.                        *)
(*                                                                    *)
(* Not here: the general C^1 statement, which needs the planar        *)
(* Poincare-Bendixson theorem (Jordan curve and transversal sections),*)
(* not available in Coq.Reals.  Nothing admitted, no axioms of its    *)
(* own.                                                               *)
(**********************************************************************)

Require Import Reals Lra FunctionalExtensionality.
Require Import Libertad.RouthHurwitzLQ.
Require Import Libertad.SlowRuleGameLQ.
Open Scope R_scope.

(* ---------- derivative helpers ---------- *)

Lemma p13_sq_deriv (f : R -> R) (t l : R) :
  derivable_pt_lim f t l -> derivable_pt_lim (fun s => f s * f s) t (2 * f t * l).
Proof.
  intro H. pose proof (derivable_pt_lim_mult f f t l l H H) as Hm.
  replace (2 * f t * l) with (l * f t + f t * l) by ring. exact Hm.
Qed.

Lemma p13_lin_deriv (f g : R -> R) (p q t lf lg : R) :
  derivable_pt_lim f t lf -> derivable_pt_lim g t lg ->
  derivable_pt_lim (fun s => p * f s + q * g s) t (p * lf + q * lg).
Proof.
  intros Hf Hg.
  pose proof (derivable_pt_lim_scal f p t lf Hf) as Hpf.
  pose proof (derivable_pt_lim_scal g q t lg Hg) as Hqg.
  exact (derivable_pt_lim_plus _ _ t _ _ Hpf Hqg).
Qed.

Lemma p13_plus_deriv (f g : R -> R) (t lf lg : R) :
  derivable_pt_lim f t lf -> derivable_pt_lim g t lg ->
  derivable_pt_lim (fun s => f s + g s) t (lf + lg).
Proof. intros Hf Hg. exact (derivable_pt_lim_plus f g t lf lg Hf Hg). Qed.

Lemma p13_scal_deriv (f : R -> R) (p t l : R) :
  derivable_pt_lim f t l -> derivable_pt_lim (fun s => p * f s) t (p * l).
Proof. intro H. exact (derivable_pt_lim_scal f p t l H). Qed.

(* a function with nonnegative derivative on [s, t] does not decrease there *)
Lemma p13_mono (f f' : R -> R) (s t : R) :
  s <= t -> (forall u, s <= u <= t -> derivable_pt_lim f u (f' u)) ->
  (forall u, s <= u <= t -> 0 <= f' u) -> f s <= f t.
Proof.
  intros Hst Hd Hp. destruct (Rle_lt_or_eq_dec _ _ Hst) as [Hlt | ->]; [| lra].
  destruct (MVT_cor2 f f' s t Hlt Hd) as [c [Hc Hcin]].
  assert (0 <= f' c * (t - s)) by (apply Rmult_le_pos; [apply Hp; lra | lra]). lra.
Qed.


Lemma p13_exp_deriv (k t : R) : derivable_pt_lim (fun s => exp (k * s)) t (k * exp (k * t)).
Proof.
  assert (Hlin : derivable_pt_lim (fun s => k * s) t k).
  { assert (H := derivable_pt_lim_scal (fun s => s) k t 1 (derivable_pt_lim_id t)).
    unfold mult_real_fct in H. replace (k * 1) with k in H by ring. exact H. }
  assert (Hc := derivable_pt_lim_comp (fun s => k * s) exp t k (exp (k * t)) Hlin (derivable_pt_lim_exp (k * t))).
  unfold comp in Hc. replace (exp (k * t) * k) with (k * exp (k * t)) in Hc by ring. exact Hc.
Qed.

Lemma p13_cos_deriv (k t : R) : derivable_pt_lim (fun s => cos (k * s)) t (- (k * sin (k * t))).
Proof.
  assert (Hlin : derivable_pt_lim (fun s => k * s) t k).
  { assert (H := derivable_pt_lim_scal (fun s => s) k t 1 (derivable_pt_lim_id t)).
    unfold mult_real_fct in H. replace (k * 1) with k in H by ring. exact H. }
  assert (Hc := derivable_pt_lim_comp (fun s => k * s) cos t k (- sin (k * t)) Hlin (derivable_pt_lim_cos (k * t))).
  unfold comp in Hc. replace (- sin (k * t) * k) with (- (k * sin (k * t))) in Hc by ring. exact Hc.
Qed.

Lemma p13_sin_deriv (k t : R) : derivable_pt_lim (fun s => sin (k * s)) t (k * cos (k * t)).
Proof.
  assert (Hlin : derivable_pt_lim (fun s => k * s) t k).
  { assert (H := derivable_pt_lim_scal (fun s => s) k t 1 (derivable_pt_lim_id t)).
    unfold mult_real_fct in H. replace (k * 1) with k in H by ring. exact H. }
  assert (Hc := derivable_pt_lim_comp (fun s => k * s) sin t k (cos (k * t)) Hlin (derivable_pt_lim_sin (k * t))).
  unfold comp in Hc. replace (cos (k * t) * k) with (k * cos (k * t)) in Hc by ring. exact Hc.
Qed.

Lemma p13_exp_ge (u : R) : 0 <= u -> 1 + u <= exp u.
Proof.
  intro Hu. destruct (Rle_lt_or_eq_dec _ _ Hu) as [Hp | <-].
  - left. apply exp_ineq1; (lra || (apply Rgt_not_eq; lra)).
  - rewrite exp_0. lra.
Qed.

Lemma p13_sq_split (u v : R) : (u + v) * (u + v) <= 2 * (u * u) + 2 * (v * v).
Proof. pose proof (Rle_0_sqr (u - v)) as H. unfold Rsqr in H. lra. Qed.

(* ---------- the planar linear slow equation theta' = A theta ---------- *)

Section Planar.

Variables a b c d : R.

Definition p13_tau : R := a + d.
Definition p13_delta : R := a * d - b * c.
Hypothesis Hdet : 0 < p13_delta.

(* W = delta |theta|^2 + |A theta|^2 *)
Definition p13_W (x y : R) : R :=
  p13_delta * (x * x + y * y) + (a * x + b * y) * (a * x + b * y) + (c * x + d * y) * (c * x + d * y).

Definition p13_Aq (x y : R) : R := (a * x + b * y) * (a * x + b * y) + (c * x + d * y) * (c * x + d * y).

(* Cayley-Hamilton: dW/dt = 2 tau |A theta|^2 along every solution *)
Lemma p13_W_identity (x y : R) :
  2 * p13_delta * (x * (a * x + b * y) + y * (c * x + d * y)) +
  2 * (a * x + b * y) * (a * (a * x + b * y) + b * (c * x + d * y)) +
  2 * (c * x + d * y) * (c * (a * x + b * y) + d * (c * x + d * y))
  = 2 * p13_tau * p13_Aq x y.
Proof. unfold p13_delta, p13_tau, p13_Aq. ring. Qed.

Lemma p13_W_lower (x y : R) : p13_delta * (x * x + y * y) <= p13_W x y.
Proof.
  unfold p13_W. pose proof (Rle_0_sqr (a * x + b * y)) as H1. pose proof (Rle_0_sqr (c * x + d * y)) as H2.
  unfold Rsqr in H1, H2. lra.
Qed.

Lemma p13_W_nonneg (x y : R) : 0 <= p13_W x y.
Proof.
  pose proof (p13_W_lower x y). assert (0 <= x * x + y * y).
  { pose proof (Rle_0_sqr x). pose proof (Rle_0_sqr y). unfold Rsqr in *. lra. }
  assert (0 <= p13_delta * (x * x + y * y)) by (apply Rmult_le_pos; lra). lra.
Qed.

(* |A theta|^2 controls W, because A is invertible: delta theta = adj(A) A theta *)
Definition p13_F : R := a * a + b * b + c * c + d * d.

Lemma p13_adj_bound (x y : R) :
  p13_delta * p13_delta * (x * x + y * y) <= p13_F * p13_Aq x y.
Proof.
  set (u1 := a * x + b * y). set (u2 := c * x + d * y).
  assert (E1 : p13_delta * x = d * u1 - b * u2) by (unfold u1, u2, p13_delta; ring).
  assert (E2 : p13_delta * y = - c * u1 + a * u2) by (unfold u1, u2, p13_delta; ring).
  assert (C1 : (d * d + b * b) * (u1 * u1 + u2 * u2) - (d * u1 - b * u2) * (d * u1 - b * u2)
               = (d * u2 + b * u1) * (d * u2 + b * u1)) by ring.
  assert (C2 : (c * c + a * a) * (u1 * u1 + u2 * u2) - (- c * u1 + a * u2) * (- c * u1 + a * u2)
               = (c * u2 + a * u1) * (c * u2 + a * u1)) by ring.
  pose proof (Rle_0_sqr (d * u2 + b * u1)) as S1. pose proof (Rle_0_sqr (c * u2 + a * u1)) as S2.
  unfold Rsqr in S1, S2.
  replace (p13_delta * p13_delta * (x * x + y * y))
    with ((p13_delta * x) * (p13_delta * x) + (p13_delta * y) * (p13_delta * y)) by ring.
  rewrite E1, E2. unfold p13_F, p13_Aq. fold u1 u2. lra.
Qed.

Lemma p13_F_pos : 0 < p13_F.
Proof.
  unfold p13_F. unfold p13_delta in Hdet.
  destruct (Req_dec a 0) as [Ha | Ha].
  - subst a. assert (b * c < 0) by lra. destruct (Req_dec b 0) as [Hb | Hb].
    + subst b. lra.
    + assert (0 < b * b) by (apply Rsqr_pos_lt in Hb; unfold Rsqr in Hb; exact Hb).
      pose proof (Rle_0_sqr c). pose proof (Rle_0_sqr d). unfold Rsqr in *. lra.
  - assert (0 < a * a) by (apply Rsqr_pos_lt in Ha; unfold Rsqr in Ha; exact Ha).
    pose proof (Rle_0_sqr b). pose proof (Rle_0_sqr c). pose proof (Rle_0_sqr d). unfold Rsqr in *. lra.
Qed.

(* W <= mu |A theta|^2 with mu = F/delta + 1 *)
Definition p13_mu : R := p13_F / p13_delta + 1.

Lemma p13_W_upper (x y : R) : p13_W x y <= p13_mu * p13_Aq x y.
Proof.
  pose proof (p13_adj_bound x y) as H. unfold p13_W, p13_mu.
  fold (p13_Aq x y).
  assert (Hd : p13_delta * (x * x + y * y) <= p13_F / p13_delta * p13_Aq x y).
  { apply (Rmult_le_reg_l p13_delta); [exact Hdet |].
    replace (p13_delta * (p13_F / p13_delta * p13_Aq x y)) with (p13_F * p13_Aq x y) by (field; lra).
    replace (p13_delta * (p13_delta * (x * x + y * y))) with (p13_delta * p13_delta * (x * x + y * y)) by ring.
    exact H. }
  replace (p13_delta * (x * x + y * y) + (a * x + b * y) * (a * x + b * y) + (c * x + d * y) * (c * x + d * y))
    with (p13_delta * (x * x + y * y) + p13_Aq x y) by (unfold p13_Aq; ring).
  lra.
Qed.

Lemma p13_mu_pos : 0 < p13_mu.
Proof.
  unfold p13_mu. assert (0 < p13_F / p13_delta) by (unfold Rdiv; apply Rmult_lt_0_compat;
    [apply p13_F_pos | apply Rinv_0_lt_compat; exact Hdet]). lra.
Qed.

(* a solution: x' = a x + b y, y' = c x + d y, at every time *)
Variables x y : R -> R.
Hypothesis Hx : forall t, derivable_pt_lim x t (a * x t + b * y t).
Hypothesis Hy : forall t, derivable_pt_lim y t (c * x t + d * y t).

Definition p13_Wt (t : R) : R := p13_W (x t) (y t).

Lemma p13_Wt_deriv (t : R) : derivable_pt_lim p13_Wt t (2 * p13_tau * p13_Aq (x t) (y t)).
Proof.
  rewrite <- p13_W_identity.
  pose proof (p13_sq_deriv x t _ (Hx t)) as Dxx. pose proof (p13_sq_deriv y t _ (Hy t)) as Dyy.
  pose proof (p13_lin_deriv x y a b t _ _ (Hx t) (Hy t)) as Du1.
  pose proof (p13_lin_deriv x y c d t _ _ (Hx t) (Hy t)) as Du2.
  pose proof (p13_sq_deriv _ t _ Du1) as Du1s. pose proof (p13_sq_deriv _ t _ Du2) as Du2s.
  cbv beta in Du1s, Du2s.
  pose proof (p13_plus_deriv _ _ t _ _ Dxx Dyy) as Dn. cbv beta in Dn.
  pose proof (p13_scal_deriv _ p13_delta t _ Dn) as Dn'. cbv beta in Dn'.
  pose proof (p13_plus_deriv _ _ t _ _ Dn' Du1s) as D1. cbv beta in D1.
  pose proof (p13_plus_deriv _ _ t _ _ D1 Du2s) as D2. cbv beta in D2.
  unfold p13_Wt, p13_W.
  replace (2 * p13_delta * (x t * (a * x t + b * y t) + y t * (c * x t + d * y t)) +
           2 * (a * x t + b * y t) * (a * (a * x t + b * y t) + b * (c * x t + d * y t)) +
           2 * (c * x t + d * y t) * (c * (a * x t + b * y t) + d * (c * x t + d * y t)))
    with (p13_delta * (2 * x t * (a * x t + b * y t) + 2 * y t * (c * x t + d * y t)) +
          2 * (a * x t + b * y t) * (a * (a * x t + b * y t) + b * (c * x t + d * y t)) +
          2 * (c * x t + d * y t) * (c * (a * x t + b * y t) + d * (c * x t + d * y t))) by ring.
  exact D2.
Qed.

Lemma p13_Aq_upper (u v : R) : p13_Aq u v <= p13_F * (u * u + v * v).
Proof.
  unfold p13_Aq, p13_F.
  assert (C1 : (a * a + b * b) * (u * u + v * v) - (a * u + b * v) * (a * u + b * v) = (a * v - b * u) * (a * v - b * u)) by ring.
  assert (C2 : (c * c + d * d) * (u * u + v * v) - (c * u + d * v) * (c * u + d * v) = (c * v - d * u) * (c * v - d * u)) by ring.
  pose proof (Rle_0_sqr (a * v - b * u)). pose proof (Rle_0_sqr (c * v - d * u)). unfold Rsqr in *. nra.
Qed.

(* tau < 0: the convergence is exponential, delta |theta(t)|^2 <= W(0) e^{-kappa t} *)
Lemma p13_exponential (Htau : p13_tau < 0) :
  exists kappa, 0 < kappa /\ forall t, 0 <= t ->
    p13_delta * (x t * x t + y t * y t) <= p13_Wt 0 * exp (- kappa * t).
Proof.
  set (k := - 2 * p13_tau / p13_mu).
  assert (Hmu := p13_mu_pos).
  assert (Hk : 0 < k) by (unfold k, Rdiv; apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra]).
  exists k. split; [exact Hk |]. intros t Ht.
  set (f := fun s => p13_Wt s * exp (k * s)).
  assert (Hf : f t <= p13_Wt 0).
  { assert (Hmono := p13_mono (fun s => - f s)
              (fun s => - (2 * p13_tau * p13_Aq (x s) (y s) * exp (k * s) + p13_Wt s * (k * exp (k * s)))) 0 t Ht).
    cbv beta in Hmono.
    assert (Hf0 : f 0 = p13_Wt 0) by (unfold f; rewrite Rmult_0_r, exp_0; ring).
    enough (- f 0 <= - f t) by lra.
    apply Hmono.
    - intros u _. apply derivable_pt_lim_opp.
      exact (derivable_pt_lim_mult p13_Wt (fun s => exp (k * s)) u _ _ (p13_Wt_deriv u) (p13_exp_deriv k u)).
    - intros u _.
      assert (HA := p13_W_upper (x u) (y u)). fold (p13_Wt u) in HA.
      assert (He0 := exp_pos (k * u)).
      assert (Hrel : 2 * p13_tau * p13_Aq (x u) (y u) + k * p13_Wt u <= 0).
      { unfold k. assert (Hq : p13_Wt u / p13_mu <= p13_Aq (x u) (y u)).
        { apply (Rmult_le_reg_l p13_mu); [lra |]. replace (p13_mu * (p13_Wt u / p13_mu)) with (p13_Wt u) by (field; lra). lra. }
        replace (- 2 * p13_tau / p13_mu * p13_Wt u) with (- 2 * p13_tau * (p13_Wt u / p13_mu)) by (field; lra).
        assert (- 2 * p13_tau * (p13_Wt u / p13_mu) <= - 2 * p13_tau * p13_Aq (x u) (y u))
          by (apply Rmult_le_compat_l; lra). lra. }
      assert ((2 * p13_tau * p13_Aq (x u) (y u) + k * p13_Wt u) * exp (k * u) <= 0 * exp (k * u))
        by (apply Rmult_le_compat_r; lra).
      lra. }
  unfold f in Hf.
  assert (Hlow := p13_W_lower (x t) (y t)). fold (p13_Wt t) in Hlow.
  assert (E : p13_Wt t = p13_Wt t * exp (k * t) * exp (- k * t)).
  { rewrite Rmult_assoc, <- exp_plus. replace (k * t + - k * t) with 0 by ring. rewrite exp_0. ring. }
  assert (Hpos := exp_pos (- k * t)).
  assert (p13_Wt t * exp (k * t) * exp (- k * t) <= p13_Wt 0 * exp (- k * t)) by (apply Rmult_le_compat_r; lra).
  lra.
Qed.

(* tau < 0: every solution converges to the fixed point 0 *)
Lemma p13_converges (Htau : p13_tau < 0) :
  forall eps, 0 < eps -> exists T, forall t, T <= t -> 0 <= t -> x t * x t + y t * y t < eps.
Proof.
  intros eps He.
  set (k := - 2 * p13_tau / p13_mu).
  assert (Hmu := p13_mu_pos).
  assert (Hk : 0 < k) by (unfold k, Rdiv; apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra]).
  set (f := fun t => p13_Wt t * exp (k * t)).
  assert (Hf : forall t, 0 <= t -> f t <= p13_Wt 0).
  { intros t Ht.
    assert (Hmono := p13_mono (fun s => - f s)
              (fun s => - (2 * p13_tau * p13_Aq (x s) (y s) * exp (k * s) + p13_Wt s * (k * exp (k * s)))) 0 t Ht).
    cbv beta in Hmono.
    assert (Hf0 : f 0 = p13_Wt 0) by (unfold f; rewrite Rmult_0_r, exp_0; ring).
    enough (- f 0 <= - f t) by lra.
    apply Hmono.
    - intros u _. apply derivable_pt_lim_opp.
      exact (derivable_pt_lim_mult p13_Wt (fun s => exp (k * s)) u _ _ (p13_Wt_deriv u) (p13_exp_deriv k u)).
    - intros u _.
      assert (HA := p13_W_upper (x u) (y u)). fold (p13_Wt u) in HA.
      assert (He0 := exp_pos (k * u)).
      assert (Hrel : 2 * p13_tau * p13_Aq (x u) (y u) + k * p13_Wt u <= 0).
      { unfold k. assert (Hq : p13_Wt u / p13_mu <= p13_Aq (x u) (y u)).
        { apply (Rmult_le_reg_l p13_mu); [lra |]. replace (p13_mu * (p13_Wt u / p13_mu)) with (p13_Wt u) by (field; lra). lra. }
        replace (- 2 * p13_tau / p13_mu * p13_Wt u) with (- 2 * p13_tau * (p13_Wt u / p13_mu)) by (field; lra).
        assert (- 2 * p13_tau * (p13_Wt u / p13_mu) <= - 2 * p13_tau * p13_Aq (x u) (y u))
          by (apply Rmult_le_compat_l; lra). lra. }
      assert ((2 * p13_tau * p13_Aq (x u) (y u) + k * p13_Wt u) * exp (k * u) <= 0 * exp (k * u))
        by (apply Rmult_le_compat_r; lra).
      lra. }
  set (W0 := p13_Wt 0). assert (HW0 : 0 <= W0) by apply p13_W_nonneg.
  exists (W0 / (p13_delta * k * eps)). intros t HT Ht.
  assert (Hlow := p13_W_lower (x t) (y t)). fold (p13_Wt t) in Hlow.
  assert (Hft := Hf t Ht). unfold f in Hft.
  assert (Hexp := p13_exp_ge (k * t) ltac:(apply Rmult_le_pos; lra)).
  assert (Hdk : 0 < p13_delta * k) by (apply Rmult_lt_0_compat; [exact Hdet | exact Hk]).
  assert (Hdke : 0 < p13_delta * k * eps) by (apply Rmult_lt_0_compat; [exact Hdk | exact He]).
  assert (HkT : W0 <= p13_delta * k * eps * t).
  { apply (Rmult_le_reg_l (/ (p13_delta * k * eps))); [apply Rinv_0_lt_compat; lra |].
    replace (/ (p13_delta * k * eps) * (p13_delta * k * eps * t)) with t by (field; lra).
    replace (/ (p13_delta * k * eps) * W0) with (W0 / (p13_delta * k * eps)) by (unfold Rdiv; ring). exact HT. }
  assert (Hn : 0 <= x t * x t + y t * y t) by (pose proof (Rle_0_sqr (x t)); pose proof (Rle_0_sqr (y t)); unfold Rsqr in *; lra).
  (* delta |theta|^2 (1 + k t) <= W e^{kt} <= W0 *)
  assert (H1 : p13_delta * (x t * x t + y t * y t) * (1 + k * t) <= W0).
  { assert (Hkt0 : 0 <= k * t) by (apply Rmult_le_pos; lra).
    assert (Hdn : 0 <= p13_delta * (x t * x t + y t * y t)) by (apply Rmult_le_pos; lra).
    apply Rle_trans with (p13_Wt t * exp (k * t)); [| exact Hft].
    apply Rmult_le_compat; [exact Hdn | lra | exact Hlow | exact Hexp]. }
  destruct (Rlt_dec (x t * x t + y t * y t) eps) as [Hlt | Hge]; [exact Hlt | exfalso].
  apply Rnot_lt_le in Hge.
  assert (p13_delta * eps * (1 + k * t) <= p13_delta * (x t * x t + y t * y t) * (1 + k * t)).
  { assert (0 <= k * t) by (apply Rmult_le_pos; lra).
    apply Rmult_le_compat_r; [lra | apply Rmult_le_compat_l; lra]. }
  assert (p13_delta * eps * (1 + k * t) = p13_delta * eps + p13_delta * k * eps * t) by ring.
  assert (0 < p13_delta * eps) by (apply Rmult_lt_0_compat; lra).
  lra.
Qed.

(* tau > 0: a solution that stays bounded forward is the fixed point *)
Lemma p13_escape (Htau : 0 < p13_tau) (B : R) :
  (forall t, 0 <= t -> x t * x t + y t * y t <= B) -> forall s, 0 <= s -> x s = 0 /\ y s = 0.
Proof.
  intros HB s Hs.
  set (k := 2 * p13_tau / p13_mu).
  assert (Hmu := p13_mu_pos).
  assert (Hk : 0 < k) by (unfold k, Rdiv; apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra]).
  set (f := fun t => p13_Wt t * exp (- k * t)).
  assert (Hf : forall t, s <= t -> f s <= f t).
  { intros t Hst.
    apply (p13_mono f (fun u => 2 * p13_tau * p13_Aq (x u) (y u) * exp (- k * u) + p13_Wt u * (- k * exp (- k * u))) s t Hst).
    - intros u _. exact (derivable_pt_lim_mult p13_Wt (fun v => exp (- k * v)) u _ _ (p13_Wt_deriv u) (p13_exp_deriv (- k) u)).
    - intros u _.
      assert (HA := p13_W_upper (x u) (y u)). fold (p13_Wt u) in HA.
      assert (He0 := exp_pos (- k * u)).
      assert (Hrel : 0 <= 2 * p13_tau * p13_Aq (x u) (y u) - k * p13_Wt u).
      { unfold k. assert (Hq : p13_Wt u / p13_mu <= p13_Aq (x u) (y u)).
        { apply (Rmult_le_reg_l p13_mu); [lra |]. replace (p13_mu * (p13_Wt u / p13_mu)) with (p13_Wt u) by (field; lra). lra. }
        replace (2 * p13_tau / p13_mu * p13_Wt u) with (2 * p13_tau * (p13_Wt u / p13_mu)) by (field; lra).
        assert (2 * p13_tau * (p13_Wt u / p13_mu) <= 2 * p13_tau * p13_Aq (x u) (y u))
          by (apply Rmult_le_compat_l; lra). lra. }
      assert (0 <= (2 * p13_tau * p13_Aq (x u) (y u) - k * p13_Wt u) * exp (- k * u))
        by (apply Rmult_le_pos; lra).
      lra. }
  set (Ws := p13_Wt s).
  assert (HWs : 0 <= Ws) by apply p13_W_nonneg.
  set (M := (p13_delta + p13_F) * B).
  assert (HWb : forall t, 0 <= t -> p13_Wt t <= M).
  { intros t Ht. unfold p13_Wt, M. pose proof (p13_Aq_upper (x t) (y t)) as Hq.
    assert (Hn := HB t Ht).
    replace (p13_W (x t) (y t)) with (p13_delta * (x t * x t + y t * y t) + p13_Aq (x t) (y t)) by (unfold p13_W, p13_Aq; ring).
    assert (HF := p13_F_pos).
    assert (p13_F * (x t * x t + y t * y t) <= p13_F * B) by (apply Rmult_le_compat_l; lra).
    assert (p13_delta * (x t * x t + y t * y t) <= p13_delta * B) by (apply Rmult_le_compat_l; lra).
    lra. }
  assert (HWs0 : Ws = 0).
  { destruct (Rle_lt_or_eq_dec _ _ HWs) as [Hpos | Heq]; [exfalso | lra].
    assert (HM0 : 0 <= M) by (apply Rle_trans with Ws; [lra | apply HWb; exact Hs]).
    set (t := s + (M / Ws) / k + 1).
    assert (HiW : 0 < / Ws) by (apply Rinv_0_lt_compat; exact Hpos).
    assert (Hik : 0 < / k) by (apply Rinv_0_lt_compat; exact Hk).
    assert (HMW : 0 <= M / Ws) by (unfold Rdiv; apply Rmult_le_pos; [exact HM0 | left; exact HiW]).
    assert (Hq : 0 <= (M / Ws) / k) by (unfold Rdiv at 1; apply Rmult_le_pos; [exact HMW | left; exact Hik]).
    assert (Hst : s <= t) by (unfold t; lra).
    assert (Hft := Hf t Hst). unfold f in Hft.
    (* Ws e^{k (t - s)} <= W t <= M *)
    assert (E : p13_Wt t = (p13_Wt t * exp (- k * t)) * exp (k * t)).
    { rewrite Rmult_assoc, <- exp_plus. replace (- k * t + k * t) with 0 by ring. rewrite exp_0. ring. }
    assert (Hge : Ws * exp (k * (t - s)) <= p13_Wt t).
    { rewrite E. replace (k * (t - s)) with (- k * s + k * t) by ring. rewrite exp_plus.
      replace (Ws * (exp (- k * s) * exp (k * t))) with ((Ws * exp (- k * s)) * exp (k * t)) by ring.
      apply Rmult_le_compat_r; [left; apply exp_pos | exact Hft]. }
    assert (Hex := p13_exp_ge (k * (t - s)) ltac:(apply Rmult_le_pos; lra)).
    assert (Hkt : k * (t - s) = M / Ws + k) by (unfold t; field; lra).
    assert (Ws * (1 + k * (t - s)) <= Ws * exp (k * (t - s))) by (apply Rmult_le_compat_l; lra).
    assert (Ws * (1 + k * (t - s)) = Ws + M + Ws * k) by (rewrite Hkt; field; lra).
    assert (HWt := HWb t ltac:(lra)).
    assert (0 < Ws * k) by (apply Rmult_lt_0_compat; lra).
    lra. }
  assert (Hlow := p13_W_lower (x s) (y s)). fold (p13_Wt s) in Hlow. fold Ws in Hlow. rewrite HWs0 in Hlow.
  assert (Hn : x s * x s + y s * y s <= 0).
  { apply (Rmult_le_reg_l p13_delta); [exact Hdet | lra]. }
  pose proof (Rle_0_sqr (x s)). pose proof (Rle_0_sqr (y s)). unfold Rsqr in *.
  split; nra.
Qed.

End Planar.

(* ---------- tau = 0: every point lies on a periodic orbit ---------- *)

Section Center.

Variables a b c d : R.
Hypothesis Hdet : 0 < p13_delta a b c d.
Hypothesis Htau0 : p13_tau a d = 0.

Definition p13_om : R := sqrt (p13_delta a b c d).

Lemma p13_om_pos : 0 < p13_om.
Proof. unfold p13_om. apply sqrt_lt_R0. exact Hdet. Qed.

Lemma p13_om_sq : p13_om * p13_om = p13_delta a b c d.
Proof. unfold p13_om. apply sqrt_sqrt. lra. Qed.

(* the solution through (p0, q0): cos(om t) p + sin(om t)/om A p, since A^2 = - delta I *)
Definition p13_Px (p0 q0 t : R) : R := cos (p13_om * t) * p0 + sin (p13_om * t) / p13_om * (a * p0 + b * q0).
Definition p13_Py (p0 q0 t : R) : R := cos (p13_om * t) * q0 + sin (p13_om * t) / p13_om * (c * p0 + d * q0).

Lemma p13_A2 (p0 q0 : R) :
  a * (a * p0 + b * q0) + b * (c * p0 + d * q0) = - (p13_om * p13_om) * p0 /\
  c * (a * p0 + b * q0) + d * (c * p0 + d * q0) = - (p13_om * p13_om) * q0.
Proof.
  rewrite p13_om_sq. unfold p13_tau in Htau0. unfold p13_delta.
  assert (Hd : d = - a) by lra. rewrite Hd. split; ring.
Qed.

Lemma p13_Px_deriv (p0 q0 t : R) :
  derivable_pt_lim (p13_Px p0 q0) t (a * p13_Px p0 q0 t + b * p13_Py p0 q0 t).
Proof.
  assert (Hom := p13_om_pos).
  pose proof (p13_lin_deriv (fun s => cos (p13_om * s)) (fun s => sin (p13_om * s)) p0 ((a * p0 + b * q0) / p13_om) t
                _ _ (p13_cos_deriv p13_om t) (p13_sin_deriv p13_om t)) as D.
  cbv beta in D.
  destruct (p13_A2 p0 q0) as [E1 _].
  replace (a * p13_Px p0 q0 t + b * p13_Py p0 q0 t)
    with (p0 * - (p13_om * sin (p13_om * t)) + (a * p0 + b * q0) / p13_om * (p13_om * cos (p13_om * t))).
  - unfold p13_Px.
    replace (fun s => cos (p13_om * s) * p0 + sin (p13_om * s) / p13_om * (a * p0 + b * q0))
      with (fun s => p0 * cos (p13_om * s) + (a * p0 + b * q0) / p13_om * sin (p13_om * s))
      by (apply functional_extensionality; intro s; field; lra).
    exact D.
  - unfold p13_Px, p13_Py.
    replace (a * (cos (p13_om * t) * p0 + sin (p13_om * t) / p13_om * (a * p0 + b * q0)) +
             b * (cos (p13_om * t) * q0 + sin (p13_om * t) / p13_om * (c * p0 + d * q0)))
      with (cos (p13_om * t) * (a * p0 + b * q0) +
            sin (p13_om * t) / p13_om * (a * (a * p0 + b * q0) + b * (c * p0 + d * q0))) by ring.
    rewrite E1. field. lra.
Qed.

Lemma p13_Py_deriv (p0 q0 t : R) :
  derivable_pt_lim (p13_Py p0 q0) t (c * p13_Px p0 q0 t + d * p13_Py p0 q0 t).
Proof.
  assert (Hom := p13_om_pos).
  pose proof (p13_lin_deriv (fun s => cos (p13_om * s)) (fun s => sin (p13_om * s)) q0 ((c * p0 + d * q0) / p13_om) t
                _ _ (p13_cos_deriv p13_om t) (p13_sin_deriv p13_om t)) as D.
  cbv beta in D.
  destruct (p13_A2 p0 q0) as [_ E2].
  replace (c * p13_Px p0 q0 t + d * p13_Py p0 q0 t)
    with (q0 * - (p13_om * sin (p13_om * t)) + (c * p0 + d * q0) / p13_om * (p13_om * cos (p13_om * t))).
  - unfold p13_Py.
    replace (fun s => cos (p13_om * s) * q0 + sin (p13_om * s) / p13_om * (c * p0 + d * q0))
      with (fun s => q0 * cos (p13_om * s) + (c * p0 + d * q0) / p13_om * sin (p13_om * s))
      by (apply functional_extensionality; intro s; field; lra).
    exact D.
  - unfold p13_Px, p13_Py.
    replace (c * (cos (p13_om * t) * p0 + sin (p13_om * t) / p13_om * (a * p0 + b * q0)) +
             d * (cos (p13_om * t) * q0 + sin (p13_om * t) / p13_om * (c * p0 + d * q0)))
      with (cos (p13_om * t) * (c * p0 + d * q0) +
            sin (p13_om * t) / p13_om * (c * (a * p0 + b * q0) + d * (c * p0 + d * q0))) by ring.
    rewrite E2. field. lra.
Qed.

Definition p13_period : R := 2 * PI / p13_om.

Lemma p13_period_pos : 0 < p13_period.
Proof.
  unfold p13_period, Rdiv. apply Rmult_lt_0_compat; [pose proof PI_RGT_0; lra |].
  apply Rinv_0_lt_compat, p13_om_pos.
Qed.

Lemma p13_shift (t : R) : p13_om * (t + p13_period) = p13_om * t + 2 * PI.
Proof. unfold p13_period. assert (H := p13_om_pos). field. lra. Qed.

Lemma p13_periodic (p0 q0 t : R) :
  p13_Px p0 q0 (t + p13_period) = p13_Px p0 q0 t /\ p13_Py p0 q0 (t + p13_period) = p13_Py p0 q0 t.
Proof.
  unfold p13_Px, p13_Py. rewrite p13_shift, cos_plus, sin_plus, cos_2PI, sin_2PI.
  unfold Rdiv; split; ring.
Qed.

Lemma p13_start (p0 q0 : R) : p13_Px p0 q0 0 = p0 /\ p13_Py p0 q0 0 = q0.
Proof.
  unfold p13_Px, p13_Py. rewrite Rmult_0_r, cos_0, sin_0. split; unfold Rdiv; ring.
Qed.

Lemma p13_half (p0 q0 : R) : p13_Px p0 q0 (PI / p13_om) = - p0 /\ p13_Py p0 q0 (PI / p13_om) = - q0.
Proof.
  assert (H := p13_om_pos).
  unfold p13_Px, p13_Py. replace (p13_om * (PI / p13_om)) with PI by (field; lra).
  rewrite cos_PI, sin_PI. split; unfold Rdiv; ring.
Qed.

(* and it is the only solution through (p0, q0): W of the difference is constant, hence 0 *)
Lemma p13_unique (x y : R -> R) (p0 q0 : R) :
  (forall t, derivable_pt_lim x t (a * x t + b * y t)) ->
  (forall t, derivable_pt_lim y t (c * x t + d * y t)) ->
  x 0 = p0 -> y 0 = q0 ->
  forall t, 0 <= t -> x t = p13_Px p0 q0 t /\ y t = p13_Py p0 q0 t.
Proof.
  intros Hx Hy Hx0 Hy0 t Ht.
  set (ex := fun s => x s - p13_Px p0 q0 s). set (ey := fun s => y s - p13_Py p0 q0 s).
  assert (Hex : forall s, derivable_pt_lim ex s (a * ex s + b * ey s)).
  { intro s. unfold ex, ey.
    replace (a * (x s - p13_Px p0 q0 s) + b * (y s - p13_Py p0 q0 s))
      with ((a * x s + b * y s) - (a * p13_Px p0 q0 s + b * p13_Py p0 q0 s)) by ring.
    exact (derivable_pt_lim_minus x (p13_Px p0 q0) s _ _ (Hx s) (p13_Px_deriv p0 q0 s)). }
  assert (Hey : forall s, derivable_pt_lim ey s (c * ex s + d * ey s)).
  { intro s. unfold ex, ey.
    replace (c * (x s - p13_Px p0 q0 s) + d * (y s - p13_Py p0 q0 s))
      with ((c * x s + d * y s) - (c * p13_Px p0 q0 s + d * p13_Py p0 q0 s)) by ring.
    exact (derivable_pt_lim_minus y (p13_Py p0 q0) s _ _ (Hy s) (p13_Py_deriv p0 q0 s)). }
  assert (HD := p13_Wt_deriv a b c d ex ey Hex Hey).
  rewrite Htau0 in HD.
  assert (Hmono := p13_mono (fun s => - p13_Wt a b c d ex ey s) (fun s => - (2 * 0 * p13_Aq a b c d (ex s) (ey s))) 0 t Ht).
  cbv beta in Hmono.
  assert (Hle : - p13_Wt a b c d ex ey 0 <= - p13_Wt a b c d ex ey t).
  { apply Hmono; [intros u _; apply derivable_pt_lim_opp; apply HD | intros u _; lra]. }
  destruct (p13_start p0 q0) as [S1 S2].
  assert (Hz : p13_Wt a b c d ex ey 0 = 0).
  { unfold p13_Wt, ex, ey. rewrite Hx0, Hy0, S1, S2. unfold p13_W. ring. }
  assert (HW := p13_W_nonneg a b c d Hdet (ex t) (ey t)).
  assert (HL := p13_W_lower a b c d (ex t) (ey t)). unfold p13_Wt in Hz, Hle. rewrite Hz in Hle.
  assert (Hn : ex t * ex t + ey t * ey t <= 0).
  { apply (Rmult_le_reg_l (p13_delta a b c d)); [exact Hdet | lra]. }
  pose proof (Rle_0_sqr (ex t)). pose proof (Rle_0_sqr (ey t)). unfold Rsqr in *.
  assert (ex t = 0) by nra. assert (ey t = 0) by nra. unfold ex, ey in *. split; lra.
Qed.

End Center.

(* ---------- the conclusion of Proposicion 13 for a planar linear slow field ---------- *)

Definition p13_omega_point (x y : R -> R) (p0 q0 : R) : Prop :=
  forall eps, 0 < eps -> forall T, exists t, T <= t /\ (x t - p0) * (x t - p0) + (y t - q0) * (y t - q0) < eps.

Lemma p13_small (z : R) : (forall eps, 0 < eps -> z < eps) -> z <= 0.
Proof. intro H. destruct (Rle_dec z 0) as [Hz | Hz]; [exact Hz | exfalso]. apply Rnot_le_lt in Hz. specialize (H z Hz). lra. Qed.


Lemma p13_center_branch (a b c d p0 q0 : R) :
  0 < p13_delta a b c d -> p13_tau a d = 0 -> (p0 <> 0 \/ q0 <> 0) ->
    p13_tau a d = 0 /\
    (forall t, p13_Px a b c d p0 q0 (t + p13_period a b c d) = p13_Px a b c d p0 q0 t /\
               p13_Py a b c d p0 q0 (t + p13_period a b c d) = p13_Py a b c d p0 q0 t) /\
    p13_Px a b c d p0 q0 0 = p0 /\ p13_Py a b c d p0 q0 0 = q0 /\
    (p13_Px a b c d p0 q0 (PI / p13_om a b c d) <> p0 \/ p13_Py a b c d p0 q0 (PI / p13_om a b c d) <> q0) /\
    (forall u v, (forall t, derivable_pt_lim u t (a * u t + b * v t)) ->
                 (forall t, derivable_pt_lim v t (c * u t + d * v t)) -> u 0 = p0 -> v 0 = q0 ->
                 forall t, 0 <= t -> u t = p13_Px a b c d p0 q0 t /\ v t = p13_Py a b c d p0 q0 t).
Proof.
  intros Hdet H0 Hne.
  destruct (p13_start a b c d p0 q0) as [S1 S2].
  destruct (p13_half a b c d Hdet p0 q0) as [M1 M2].
  split; [exact H0 |].
  split; [intro t; apply p13_periodic; exact Hdet |].
  split; [exact S1 |]. split; [exact S2 |].
  split.
  - rewrite M1, M2. destruct Hne as [Hp | Hq]; [left; lra | right; lra].
  - intros u v Hu Hv Hu0 Hv0. exact (p13_unique a b c d Hdet H0 u v p0 q0 Hu Hv Hu0 Hv0).
Qed.

(* every omega-limit point of a bounded forward orbit is the fixed point, or lies on a
   non-constant periodic orbit that is the only solution through it: no bounded chaos *)
Theorem proposicion13_linear (a b c d : R) (x y : R -> R) (B : R) :
  0 < p13_delta a b c d ->
  (forall t, derivable_pt_lim x t (a * x t + b * y t)) ->
  (forall t, derivable_pt_lim y t (c * x t + d * y t)) ->
  (forall t, 0 <= t -> x t * x t + y t * y t <= B) ->
  forall p0 q0, p13_omega_point x y p0 q0 ->
    (p0 = 0 /\ q0 = 0) \/
    (p13_tau a d = 0 /\
     (forall t, p13_Px a b c d p0 q0 (t + p13_period a b c d) = p13_Px a b c d p0 q0 t /\
                p13_Py a b c d p0 q0 (t + p13_period a b c d) = p13_Py a b c d p0 q0 t) /\
     p13_Px a b c d p0 q0 0 = p0 /\ p13_Py a b c d p0 q0 0 = q0 /\
     (p13_Px a b c d p0 q0 (PI / p13_om a b c d) <> p0 \/ p13_Py a b c d p0 q0 (PI / p13_om a b c d) <> q0) /\
     (forall u v, (forall t, derivable_pt_lim u t (a * u t + b * v t)) ->
                  (forall t, derivable_pt_lim v t (c * u t + d * v t)) -> u 0 = p0 -> v 0 = q0 ->
                  forall t, 0 <= t -> u t = p13_Px a b c d p0 q0 t /\ v t = p13_Py a b c d p0 q0 t)).
Proof.
  intros Hdet Hx Hy HB p0 q0 Hom.
  assert (Hpq : forall z w, 0 <= z * z + w * w) by (intros z w; pose proof (Rle_0_sqr z); pose proof (Rle_0_sqr w); unfold Rsqr in *; lra).
  destruct (Rtotal_order (p13_tau a d) 0) as [Hneg | [H0 | Hposit]].
  - left.
    assert (Hz : p0 * p0 + q0 * q0 <= 0).
    { apply p13_small. intros eps He.
      destruct (p13_converges a b c d Hdet x y Hx Hy Hneg (eps / 4) ltac:(lra)) as [T1 HT1].
      destruct (Hom (eps / 4) ltac:(lra) (Rmax T1 0)) as [t [Ht Hd]].
      assert (Ht1 : T1 <= t) by (apply Rle_trans with (Rmax T1 0); [apply Rmax_l | exact Ht]).
      assert (Ht0 : 0 <= t) by (apply Rle_trans with (Rmax T1 0); [apply Rmax_r | exact Ht]).
      specialize (HT1 t Ht1 Ht0).
      pose proof (p13_sq_split (x t) (p0 - x t)) as S1. pose proof (p13_sq_split (y t) (q0 - y t)) as S2.
      replace (x t + (p0 - x t)) with p0 in S1 by ring. replace (y t + (q0 - y t)) with q0 in S2 by ring.
      replace ((p0 - x t) * (p0 - x t)) with ((x t - p0) * (x t - p0)) in S1 by ring.
      replace ((q0 - y t) * (q0 - y t)) with ((y t - q0) * (y t - q0)) in S2 by ring.
      lra. }
    pose proof (Rle_0_sqr p0). pose proof (Rle_0_sqr q0). unfold Rsqr in *. split; nra.
  - destruct (Req_dec p0 0) as [Hp | Hp].
    + destruct (Req_dec q0 0) as [Hq | Hq]; [left; split; assumption |].
      right. apply p13_center_branch; [exact Hdet | exact H0 | right; exact Hq].
    + right. apply p13_center_branch; [exact Hdet | exact H0 | left; exact Hp].
  - left.
    assert (Hzero := p13_escape a b c d Hdet x y Hx Hy Hposit B HB).
    assert (Hz : p0 * p0 + q0 * q0 <= 0).
    { apply p13_small. intros eps He.
      destruct (Hom eps He 0) as [t [Ht Hd]]. destruct (Hzero t Ht) as [Ex Ey].
      rewrite Ex, Ey in Hd. replace ((0 - p0) * (0 - p0) + (0 - q0) * (0 - q0)) with (p0 * p0 + q0 * q0) in Hd by ring.
      exact Hd. }
    pose proof (Rle_0_sqr p0). pose proof (Rle_0_sqr q0). unfold Rsqr in *. split; nra.
Qed.


(* ---------- the instance: Proposicion 9's slow equation theta' = - J theta ---------- *)

Theorem proposicion13_prop9 (a0 c0 : R) (x y : R -> R) (B : R) :
  Rabs (a0 * c0) < 1 ->
  (forall t, derivable_pt_lim x t (- J11 a0 c0 * x t + - J12 a0 c0 * y t)) ->
  (forall t, derivable_pt_lim y t (- J21 a0 c0 * x t + - J22 a0 c0 * y t)) ->
  (forall t, 0 <= t -> x t * x t + y t * y t <= B) ->
  forall p0 q0, p13_omega_point x y p0 q0 ->
    (p0 = 0 /\ q0 = 0) \/
    (c0 - a0 = 2 /\
     (forall t, p13_Px (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0) p0 q0
                  (t + p13_period (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0)) =
                p13_Px (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0) p0 q0 t /\
                p13_Py (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0) p0 q0
                  (t + p13_period (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0)) =
                p13_Py (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0) p0 q0 t) /\
     (p13_Px (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0) p0 q0
        (PI / p13_om (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0)) <> p0 \/
      p13_Py (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0) p0 q0
        (PI / p13_om (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0)) <> q0)).
Proof.
  intros Hac Hx Hy HB p0 q0 Hom.
  assert (Hdet : 0 < p13_delta (- J11 a0 c0) (- J12 a0 c0) (- J21 a0 c0) (- J22 a0 c0)).
  { unfold p13_delta. pose proof (detJ_pos a0 c0 Hac) as H. unfold detJ in H. lra. }
  destruct (proposicion13_linear _ _ _ _ x y B Hdet Hx Hy HB p0 q0 Hom) as [H0 | [Ht [Hper [_ [_ [Hnc _]]]]]].
  - left. exact H0.
  - right. split; [| split; assumption].
    unfold p13_tau in Ht. pose proof (trJ_eq a0 c0 Hac) as Htr. unfold trJ in Htr.
    assert (HD := Dlq_pos a0 c0 Hac).
    assert (Hz : (2 + a0 - c0) / Dlq a0 c0 = 0) by lra.
    assert (Hn : 2 + a0 - c0 = 0).
    { apply (Rmult_eq_reg_r (/ Dlq a0 c0)); [| apply Rinv_neq_0_compat; lra].
      rewrite Rmult_0_l. exact Hz. }
    lra.
Qed.
