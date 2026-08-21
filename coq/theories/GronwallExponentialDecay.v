(*
 * Teorema 1, general dimension n: the Gronwall step (item (c) of
 * coq/theories_native/SlowGameStability.v's own honest scope note --
 * "el paso de Gronwall que convierte la desigualdad diferencial en la
 * cota exponencial", explicitly NOT mechanized there).
 *
 * This closes that step as a general, standalone, WASM-compatible
 * (Coq.Reals only, no mathcomp/mathcomp-analysis) real-analysis lemma:
 * if a scalar function V satisfies the differential inequality
 * V'(t) <= -kappa * V(t) for all t >= 0 (kappa > 0), then V decays
 * exponentially, V(t) <= V(0) * exp(-kappa*t).
 *
 * This is exactly the abstract shape the paper's own Teorema 1(i) proof
 * needs downstream of the Lyapunov sandwich (already mechanized in
 * SlowGameStability.v's lyap_certificate_rate, native mathcomp): once
 * V(t) := theta(t)^T P theta(t) is known to satisfy
 * V'(t) <= -(c/b) * V(t) along the linearized flow, this lemma gives the
 * exponential bound theta 1(i) asserts, with kappa := lyap_rate b c.
 *
 * What is NOT closed here, honestly (matching the same scope-tracking
 * style as SlowGameStability.v and this project's other Teorema-1-
 * adjacent files):
 *   (a) existence of P solving the Lyapunov equation -- SlowGameStability.v
 *       already takes this as a hypothesis, unchanged here;
 *   (b) that V(t) := theta(t)^T P theta(t) actually satisfies
 *       V'(t) = -theta(t)^T Q theta(t) along a curve solving the
 *       linearized ODE delta-theta' = -J delta-theta -- this needs
 *       mathcomp-analysis's derivative machinery for 'cV[R]_m-valued
 *       curves, genuinely not used anywhere in this project yet, and NOT
 *       attempted in this file; this lemma takes V's derivative as a
 *       given real-valued function V', exactly the interface the
 *       downstream fact would need to supply;
 *   (d) the Lyapunov linearization reduction (nonlinear ODE stability
 *       near theta* from its linearization's stability) -- a separate,
 *       classical but unmechanized step.
 * Combined with SlowGameStability.v, this closes (c) but leaves (b) and
 * (d) as the genuine remaining gap for Teorema 1(i) in general dimension.
 *)

Require Import Reals Lra.
Open Scope R_scope.

Section GronwallExponentialDecay.

Variable V : R -> R.
Variable Vprime : R -> R.
Variable kappa : R.

Hypothesis Hk : 0 < kappa.
Hypothesis Hderiv : forall t, 0 <= t -> derivable_pt_lim V t (Vprime t).
Hypothesis Hineq : forall t, 0 <= t -> Vprime t <= - kappa * V t.

(* W(t) := V(t) * exp(kappa*t); the exponential-tilt trick that turns
   the differential inequality into a monotonicity fact. *)
Definition W (t : R) : R := V t * exp (kappa * t).
Definition Wprime (t : R) : R := Vprime t * exp (kappa * t) + V t * (kappa * exp (kappa * t)).

Lemma exp_kt_deriv (t : R) : derivable_pt_lim (fun s => exp (kappa * s)) t (kappa * exp (kappa * t)).
Proof.
  assert (Hlin : derivable_pt_lim (fun s => kappa * s) t kappa).
  { assert (H := derivable_pt_lim_scal (fun s => s) kappa t 1 (derivable_pt_lim_id t)).
    unfold mult_real_fct in H.
    replace (kappa * 1) with kappa in H by ring.
    exact H. }
  assert (Hcomp := derivable_pt_lim_comp (fun s => kappa * s) exp t kappa (exp (kappa * t))
                      Hlin (derivable_pt_lim_exp (kappa * t))).
  unfold comp in Hcomp.
  replace (exp (kappa * t) * kappa) with (kappa * exp (kappa * t)) in Hcomp by ring.
  exact Hcomp.
Qed.

Lemma W_deriv (t : R) (Ht : 0 <= t) : derivable_pt_lim W t (Wprime t).
Proof.
  unfold W, Wprime.
  exact (derivable_pt_lim_mult V (fun s => exp (kappa * s)) t (Vprime t)
           (kappa * exp (kappa * t)) (Hderiv t Ht) (exp_kt_deriv t)).
Qed.

Lemma Wprime_nonpos (t : R) (Ht : 0 <= t) : Wprime t <= 0.
Proof.
  unfold Wprime.
  assert (Hexp : 0 < exp (kappa * t)) by apply exp_pos.
  assert (H : Vprime t + kappa * V t <= 0) by (assert (H0 := Hineq t Ht); lra).
  nra.
Qed.

Theorem gronwall_exp_decay (t : R) (Ht : 0 <= t) : V t <= V 0 * exp (- kappa * t).
Proof.
  destruct (Rle_lt_or_eq_dec 0 t Ht) as [Htpos | Hteq].
  - assert (HMVT := MVT_cor3 W Wprime 0 t Htpos
                      (fun x Hx0 Hxt => W_deriv x Hx0)).
    destruct HMVT as [c [Hc0 [Hct Heq]]].
    assert (Hwp : Wprime c <= 0) by (apply Wprime_nonpos; exact Hc0).
    assert (Hstep : W t <= W 0).
    { rewrite Heq.
      assert (Hnn : Wprime c * (t - 0) <= 0) by nra.
      lra. }
    unfold W in Hstep. cbv beta in Hstep.
    replace (kappa * 0) with 0 in Hstep by ring.
    rewrite exp_0 in Hstep.
    assert (Hexp_t : 0 < exp (kappa * t)) by apply exp_pos.
    apply (Rmult_le_reg_r (exp (kappa * t)) (V t) (V 0 * exp (- kappa * t))); [exact Hexp_t |].
    replace (V 0 * exp (- kappa * t) * exp (kappa * t))
      with (V 0 * (exp (- kappa * t) * exp (kappa * t))) by ring.
    rewrite <- exp_plus.
    replace (- kappa * t + kappa * t) with 0 by ring.
    rewrite exp_0.
    lra.
  - rewrite <- Hteq. replace (- kappa * 0) with 0 by ring. rewrite exp_0. lra.
Qed.

End GronwallExponentialDecay.
