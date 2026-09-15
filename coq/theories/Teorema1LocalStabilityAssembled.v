(*
 * Teorema 1(i), general dimension n: the FULL assembly. This is the
 * point of closing the mathcomp/Coq.Reals framework mismatch in
 * LyapunovRayleighSandwich.v -- with the Rayleigh-sandwich rate,
 * the quadratic-form derivative (LyapunovQuadraticDerivative.v), and
 * the Gronwall step (GronwallExponentialDecay.v) all in the SAME
 * plain-Coq.Reals framework, they compose into one theorem: given a
 * Lyapunov certificate and a curve solving the linearized slow-game ODE,
 * the P-quadratic-form "size" of the curve decays exponentially.
 *
 * This IS Teorema 1(i) in general dimension, modulo exactly the two
 * items every file in this chain has honestly flagged as out of scope:
 * (a) existence of P solving the Lyapunov equation for a general
 * positive-stable J (imported, same status as Hecho 5/Borkar -- bundled
 * here as part of lyap_certificate, not re-derived); (d) the Lyapunov
 * linearization reduction (stability of the nonlinear slow-game ODE near
 * theta* from its linearization's stability) -- a separate, classical,
 * unmechanized step. Nothing here narrows those two; this file only
 * removes the assembly gap between the three pieces that WERE closed.
 *
 * Citation for (a), added 2026-08-22 after checking why it resists
 * mechanization here (not just asserting the gap): this project's WASM
 * Coq.Reals build has neither Coquelicot (no improper integrals, so the
 * standard closed-form solution P := int_0^infty e^{J^T t} Q e^{J t} dt
 * cannot be constructed) nor complex eigenvalues (PsdRepeller.v's own
 * header notes this too), so "J positive-stable" cannot even be STATED
 * in this build in its usual spectral form, let alone used to derive P.
 * Both routes hit the same general-spectral-theory wall this project has
 * repeatedly and correctly deferred elsewhere (Proposicion 14(iv)) --
 * this is not a new finding, it confirms why. `lyap_certificate` itself
 * is the honest workaround already in use: it states P's existence in
 * pure real-algebra terms (the Lyapunov equation entrywise, plus explicit
 * quadratic bounds b/c), never needing to name J's eigenvalues at all.
 * The classical fact THIS import stands in for -- for any J with all
 * eigenvalues of positive real part and any Q symmetric positive
 * definite, a symmetric positive-definite P solving J^T P + P J = Q
 * exists and is unique -- is Lyapunov's theorem, Horn, R. A. and Johnson,
 * C. R. (1991). *Topics in Matrix Analysis*, Cambridge University Press,
 * doi:10.1017/CBO9780511840371, section 2.2 (specifically Theorem 2.2.1
 * and its converse, Theorem 2.2.3). The existence of the quadratic bounds
 * b, c themselves (`quad_ub`, `quad_lb`) is an elementary finite-dimension
 * fact (the quadratic form of a fixed symmetric matrix attains a max/min
 * on the unit sphere) that does not need this citation on its own.
 *)

Require Import Reals Lra.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.GronwallExponentialDecay.
Require Import Libertad.LyapunovRayleighSandwich.
Require Import Libertad.LyapunovQuadraticDerivative.
Open Scope R_scope.

Section Teorema1Assembled.

Variable n : nat.
Variable theta thetaprime : nat -> R -> R.
Variable J P Q : nat -> nat -> R.
Variable b c : R.

Hypothesis HPsym : forall i j, (i <= n)%nat -> (j <= n)%nat -> P i j = P j i.
Hypothesis Hderiv : forall i, (i <= n)%nat ->
  forall t, derivable_pt_lim (theta i) t (thetaprime i t).
Hypothesis HODE : forall i, (i <= n)%nat ->
  forall t, thetaprime i t = - sum_f_R0 (fun j => J i j * theta j t) n.
Hypothesis Hcert : lyap_certificate n J P Q b c.

(* V, exactly as defined in LyapunovQuadraticDerivative.v, equals the
   qform-based "P-size" of the curve -- the connecting fact needed to
   apply the Rayleigh sandwich (stated in qform/nsq vocabulary) to V. *)
Lemma V_is_qform (t : R) :
  V n theta P t = qform n P (fun i => theta i t).
Proof.
  unfold V, qform, dotp, mv.
  apply sum_f_R0_ext. intros i Hi.
  rewrite <- (sum_f_R0_scal (fun j => P i j * theta j t) (theta i t) n).
  apply sum_f_R0_ext. intros j Hj. ring.
Qed.

Theorem theorema1_exponential_decay (t : R) (Ht : 0 <= t) :
  V n theta P t <= V n theta P 0 * exp (- lyap_rate b c * t).
Proof.
  destruct Hcert as [HLyap HubP HlbQ Hb Hc].
  apply (gronwall_exp_decay (V n theta P)
           (fun s => - sum_f_R0 (fun i => sum_f_R0 (fun j => theta i s * Q i j * theta j s) n) n)
           (lyap_rate b c)).
  - intros s Hs. exact (V_deriv n theta thetaprime J P Q HPsym Hderiv HODE HLyap s).
  - intros s Hs.
    rewrite (V_is_qform s).
    assert (Hqq : sum_f_R0 (fun i => sum_f_R0 (fun j => theta i s * Q i j * theta j s) n) n
                = qform n Q (fun i => theta i s)).
    { unfold qform, dotp, mv.
      apply sum_f_R0_ext. intros i Hi.
      rewrite <- (sum_f_R0_scal (fun j => Q i j * theta j s) (theta i s) n).
      apply sum_f_R0_ext. intros j Hj. ring. }
    rewrite Hqq.
    assert (Hsandwich := lyap_rayleigh_sandwich n P Q b c Hb (Rlt_le _ _ Hc) HubP HlbQ
                            (fun i => theta i s)).
    lra.
  - exact Ht.
Qed.

End Teorema1Assembled.
