(*
 * Teorema 1(ii), general dimension n: instability of the linearized
 * slow-game ODE when the Lyapunov quadratic form can be made to GROW --
 * the mirror image of Teorema1LocalStabilityAssembled.v's stability
 * result, flagged in sources/coq-verification-table.md as "no intentado
 * -- necesitaria un argumento de subespacio expansivo".
 *
 * That subspace-expansion route turns out not to be needed: this
 * project's own V_deriv (LyapunovQuadraticDerivative.v) already proves
 * V'(t) = -theta(t)^T Q theta(t) for ANY symmetric P and its Lyapunov
 * partner Q := J^T P + P J -- no positive-definiteness hypothesis on P
 * anywhere in that file's Section (checked directly: HPsym only asserts
 * symmetry, HLyap only relates P,Q,J algebraically). The stability proof
 * (Teorema1LocalStabilityAssembled.v) specializes this to P,Q POSITIVE;
 * this file specializes it to P upper-Rayleigh-bounded and Q bounded
 * ABOVE by a NEGATIVE multiple of the identity (Q "at most -c*I" in the
 * quadratic-form sense) -- literally the same `quad_ub` predicate
 * from LyapunovRayleighSandwich.v, just with a negative bound value, no
 * new definition needed. Under those hypotheses V grows at least
 * exponentially (V(t) >= V(0)*exp(kappa*t), kappa:=c/b > 0) whenever
 * V(0) > 0 -- an unbounded trajectory, hence instability, without ever
 * constructing an invariant/expansive subspace: an INDEFINITE quadratic
 * Lyapunov function does the same job (this is the standard Chetaev-style
 * route to the linearization instability theorem, Khalil 2002 ch. 4 --
 * the same text paper.md already cites for Teorema 1(ii)).
 *
 * Both pieces below (gronwall_exp_growth, lyap_rayleigh_sandwich_growth)
 * are literal sign-mirrors of GronwallExponentialDecay.v's
 * gronwall_exp_decay and LyapunovRayleighSandwich.v's
 * lyap_rayleigh_sandwich -- same proof technique (exponential tilt +
 * MVT_cor3; Rayleigh cross-bound), reused where possible
 * (exp_kt_deriv is imported verbatim, it never depended on kappa's sign).
 *)

Require Import Reals Lra.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.GronwallExponentialDecay.
Require Import Libertad.LyapunovRayleighSandwich.
Require Import Libertad.LyapunovQuadraticDerivative.
Open Scope R_scope.

Section GronwallExponentialGrowth.

Variable V : R -> R.
Variable Vprime : R -> R.
Variable kappa : R.

Hypothesis Hderiv : forall t, 0 <= t -> derivable_pt_lim V t (Vprime t).
Hypothesis Hineq : forall t, 0 <= t -> kappa * V t <= Vprime t.

(* Wg(t) := V(t) * exp(-kappa*t); the mirror exponential tilt -- makes Wg
   NON-DECREASING instead of non-increasing. *)
Definition Wg (t : R) : R := V t * exp (- kappa * t).
Definition Wgprime (t : R) : R :=
  Vprime t * exp (- kappa * t) + V t * (- kappa * exp (- kappa * t)).

Lemma Wg_deriv (t : R) (Ht : 0 <= t) : derivable_pt_lim Wg t (Wgprime t).
Proof.
  unfold Wg, Wgprime.
  exact (derivable_pt_lim_mult V (fun s => exp (- kappa * s)) t (Vprime t)
           (- kappa * exp (- kappa * t)) (Hderiv t Ht) (exp_kt_deriv (- kappa) t)).
Qed.

Lemma Wgprime_nonneg (t : R) (Ht : 0 <= t) : 0 <= Wgprime t.
Proof.
  unfold Wgprime.
  assert (Hexp : 0 < exp (- kappa * t)) by apply exp_pos.
  assert (H : kappa * V t <= Vprime t) by (apply Hineq; exact Ht).
  nra.
Qed.

Theorem gronwall_exp_growth (t : R) (Ht : 0 <= t) : V 0 * exp (kappa * t) <= V t.
Proof.
  destruct (Rle_lt_or_eq_dec 0 t Ht) as [Htpos | Hteq].
  - assert (HMVT := MVT_cor3 Wg Wgprime 0 t Htpos
                      (fun x Hx0 Hxt => Wg_deriv x Hx0)).
    destruct HMVT as [c [Hc0 [Hct Heq]]].
    assert (Hwp : 0 <= Wgprime c) by (apply Wgprime_nonneg; exact Hc0).
    assert (Hnn : 0 <= Wgprime c * (t - 0)) by nra.
    assert (Hstep : Wg 0 <= Wg t) by lra.
    unfold Wg in Hstep. cbv beta in Hstep.
    replace (- kappa * 0) with 0 in Hstep by ring.
    rewrite exp_0 in Hstep.
    assert (Hexp_kt : 0 < exp (kappa * t)) by apply exp_pos.
    assert (Hmul : V 0 * exp (kappa * t) <= (V t * exp (- kappa * t)) * exp (kappa * t)).
    { apply Rmult_le_compat_r; [left; exact Hexp_kt | lra]. }
    replace (V t * exp (- kappa * t) * exp (kappa * t))
      with (V t * (exp (- kappa * t) * exp (kappa * t))) in Hmul by ring.
    rewrite <- exp_plus in Hmul.
    replace (- kappa * t + kappa * t) with 0 in Hmul by ring.
    rewrite exp_0 in Hmul.
    lra.
  - rewrite <- Hteq. replace (kappa * 0) with 0 by ring. rewrite exp_0. lra.
Qed.

End GronwallExponentialGrowth.

Section LyapunovRayleighSandwichGrowth.

Variable n : nat.

(* the mirror sandwich: P upper-Rayleigh-bounded (same quad_ub as the
   stability side), Q bounded ABOVE by a NEGATIVE multiple of the
   identity -- quad_ub Q (-c), same predicate, negative value, no new
   definition. Gives V'=-qform Q x growing at least (c/b)*qform P x. *)
Theorem lyap_rayleigh_sandwich_growth (P Q : nat -> nat -> R) (b c : R)
    (Hb : 0 < b) (Hc : 0 <= c) (HPub : quad_ub n P b) (HQub : quad_ub n Q (- c))
    (x : nat -> R) :
  (c / b) * qform n P x <= - qform n Q x.
Proof.
  assert (Hb0 : b <> 0) by lra.
  assert (Hcb : 0 <= c / b) by (apply Rmult_le_pos; [exact Hc | left; apply Rinv_0_lt_compat; exact Hb]).
  assert (Hstep1 : (c / b) * qform n P x <= (c / b) * (b * nsq n x)).
  { apply Rmult_le_compat_l; [exact Hcb | apply HPub]. }
  assert (Hstep2 : (c / b) * (b * nsq n x) = c * nsq n x) by (field; exact Hb0).
  rewrite Hstep2 in Hstep1.
  assert (HQx := HQub x).
  lra.
Qed.

End LyapunovRayleighSandwichGrowth.

Section Teorema1Instability.

Variable n : nat.
Variable theta thetaprime : nat -> R -> R.
Variable J P Q : nat -> nat -> R.
Variable b c : R.

Hypothesis HPsym : forall i j, (i <= n)%nat -> (j <= n)%nat -> P i j = P j i.
Hypothesis Hderiv : forall i, (i <= n)%nat ->
  forall t, derivable_pt_lim (theta i) t (thetaprime i t).
Hypothesis HODE : forall i, (i <= n)%nat ->
  forall t, thetaprime i t = - sum_f_R0 (fun j => J i j * theta j t) n.
Hypothesis HLyap : forall i j, (i <= n)%nat -> (j <= n)%nat ->
  sum_f_R0 (fun k => J k i * P k j) n + sum_f_R0 (fun k => P i k * J k j) n = Q i j.

Hypothesis Hb : 0 < b.
Hypothesis Hc : 0 <= c.
Hypothesis HPub : quad_ub n P b.
Hypothesis HQub : quad_ub n Q (- c).

Lemma V_is_qform (t : R) : V n theta P t = qform n P (fun i => theta i t).
Proof.
  unfold V, qform, dotp, mv.
  apply sum_f_R0_ext. intros i Hi.
  rewrite <- (sum_f_R0_scal (fun j => P i j * theta j t) (theta i t) n).
  apply sum_f_R0_ext. intros j Hj. ring.
Qed.

(* headline: an indefinite/negative-bounded quadratic Lyapunov function
   grows at least exponentially -- V(0) > 0 gives an unbounded
   trajectory, i.e. instability, with no invariant-subspace construction. *)
Theorem theorema1ii_instability_growth (t : R) (Ht : 0 <= t) :
  V n theta P 0 * exp ((c / b) * t) <= V n theta P t.
Proof.
  apply (gronwall_exp_growth (V n theta P)
           (fun s => - sum_f_R0 (fun i => sum_f_R0 (fun j => theta i s * Q i j * theta j s) n) n)
           (c / b)).
  - intros s _. exact (V_deriv n theta thetaprime J P Q HPsym Hderiv HODE HLyap s).
  - intros s _.
    rewrite (V_is_qform s).
    assert (Hqq : sum_f_R0 (fun i => sum_f_R0 (fun j => theta i s * Q i j * theta j s) n) n
                = qform n Q (fun i => theta i s)).
    { unfold qform, dotp, mv.
      apply sum_f_R0_ext. intros i Hi.
      rewrite <- (sum_f_R0_scal (fun j => Q i j * theta j s) (theta i s) n).
      apply sum_f_R0_ext. intros j Hj. ring. }
    rewrite Hqq.
    exact (lyap_rayleigh_sandwich_growth n P Q b c Hb Hc HPub HQub (fun i => theta i s)).
  - exact Ht.
Qed.

End Teorema1Instability.
