(*
 * Teorema 1, general dimension n: the Rayleigh-sandwich rate certificate
 * (item covered by coq/theories_native/SlowGameStability.v's
 * lyap_rayleigh_sandwich), ported to plain Coq.Reals / WASM-compatible
 * form.
 *
 * Why this file exists: SlowGameStability.v mechanizes this exact fact
 * (pure algebra, no eigenvalues) but in NATIVE MATHCOMP ('M[R]_m
 * matrices) -- it does not compile under check.sh and cannot be
 * Require Import'd from a WASM-track file. GronwallExponentialDecay.v
 * (the Gronwall step) and LyapunovQuadraticDerivative.v (the quadratic
 * form's derivative along the ODE) are both plain Coq.Reals, reusing
 * BendixsonGeneralDim.v's qform/nsq. Without this file, those three
 * pieces of Teorema 1(i) sit in two INCOMPATIBLE frameworks and cannot
 * actually be composed into one assembled Coq proof, even though each
 * individually verifies -- a real assembly gap the "did we lose
 * information / missing connections" audit surfaced. This file closes
 * it: the same lyap_rayleigh_sandwich fact, same proof idea, expressed
 * with BendixsonGeneralDim.v's qform/nsq (nat -> nat -> R matrices) so
 * it lives in the SAME framework as GronwallExponentialDecay.v and
 * LyapunovQuadraticDerivative.v and can be chained with both.
 *)

Require Import Reals Lra.
Require Import Libertad.BendixsonGeneralDim.
Open Scope R_scope.

Section LyapunovRayleighSandwichGeneralDim.

Variable n : nat.

Definition quad_ub (M : nat -> nat -> R) (b : R) : Prop :=
  forall x : nat -> R, qform n M x <= b * nsq n x.
Definition quad_lb (M : nat -> nat -> R) (c : R) : Prop :=
  forall x : nat -> R, c * nsq n x <= qform n M x.

Definition lyap_rate (b c : R) : R := c / b.

Lemma lyap_rate_pos (b c : R) (Hb : 0 < b) (Hc : 0 < c) : 0 < lyap_rate b c.
Proof. unfold lyap_rate. apply Rdiv_lt_0_compat; assumption. Qed.

Theorem lyap_rayleigh_sandwich (P Q : nat -> nat -> R) (b c : R)
    (Hb : 0 < b) (Hc : 0 <= c) (HPub : quad_ub P b) (HQlb : quad_lb Q c) (x : nat -> R) :
  lyap_rate b c * qform n P x <= qform n Q x.
Proof.
  unfold lyap_rate.
  assert (Hb0 : b <> 0) by lra.
  assert (Hcb : 0 <= c / b) by (apply Rmult_le_pos; [exact Hc | left; apply Rinv_0_lt_compat; exact Hb]).
  assert (Hstep1 : (c / b) * qform n P x <= (c / b) * (b * nsq n x)).
  { apply Rmult_le_compat_l; [exact Hcb | apply HPub]. }
  assert (Hstep2 : (c / b) * (b * nsq n x) = c * nsq n x) by (field; exact Hb0).
  rewrite Hstep2 in Hstep1.
  apply (Rle_trans _ _ _ Hstep1 (HQlb x)).
Qed.

(* the packaged certificate, matching SlowGameStability.v's lyap_certificate
   / lyap_certificate_rate: a Lyapunov equation entrywise (J^T P + P J = Q,
   matching LyapunovQuadraticDerivative.v's HLyap hypothesis exactly) plus
   explicit quadratic bounds gives a positive, certified rate -- and now,
   in the SAME framework as the Gronwall step and the quadratic-form
   derivative, so all three chain into one assembled statement. *)

Record lyap_certificate (J P Q : nat -> nat -> R) (b c : R) : Prop := LyapCertificate {
  lyap_eq : forall i j, (i <= n)%nat -> (j <= n)%nat ->
    sum_f_R0 (fun k => J k i * P k j) n + sum_f_R0 (fun k => P i k * J k j) n = Q i j;
  lyap_ub_P : quad_ub P b;
  lyap_lb_Q : quad_lb Q c;
  lyap_b_pos : 0 < b;
  lyap_c_pos : 0 < c;
}.

Theorem lyap_certificate_rate (J P Q : nat -> nat -> R) (b c : R)
    (Hcert : lyap_certificate J P Q b c) :
  0 < lyap_rate b c /\ forall x : nat -> R, lyap_rate b c * qform n P x <= qform n Q x.
Proof.
  destruct Hcert as [_ Hub Hlb Hb Hc].
  split.
  - exact (lyap_rate_pos b c Hb Hc).
  - intros x. exact (lyap_rayleigh_sandwich P Q b c Hb (Rlt_le _ _ Hc) Hub Hlb x).
Qed.

End LyapunovRayleighSandwichGeneralDim.
