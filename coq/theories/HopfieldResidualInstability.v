(**********************************************************************)
(* Instability of the paper's own residual fast-layer recursion, on    *)
(* its own worked example (Apéndice C, diffusion-denoiser instance).   *)
(*                                                                     *)
(* Corresponds to:                                                     *)
(*   sources/puente-energia-hopfield-inestabilidad-punto-fijo.md.       *)
(*                                                                     *)
(* Context: an adversarial check of that source file found that la estabilidad rapida   *)
(* -- global stability of the fast layer, paper.md line 563 -- is not  *)
(* merely unproven but demonstrably FALSE for the paper's own N=2      *)
(* worked example. There, b(p) = tanh(p/T) (Apéndice C, line 1484:     *)
(* the exact diffusion-model denoiser identity, values V_+ = +1,       *)
(* V_- = -1), and the fast recursion is p_{t+1} = p_t + eta*b(p_t)     *)
(* (Definición 1, paper.md line 145). p* = 0 is a fixed point          *)
(* (b(0)=0, since values are centered), but it repels rather than      *)
(* attracts.                                                           *)
(*                                                                     *)
(* What is proved here (stronger than the source file's local          *)
(* linearization argument F'(0) = 1+eta/T > 1, and calculus-free):     *)
(*   for EVERY p <> 0, not just p near 0, |F(p)| > |p| strictly --     *)
(* the map moves p farther from the fixed point at every step, at      *)
(* every distance, not only in a linearized neighborhood. This follows *)
(* from tanh being odd and strictly sign-matching its argument, so     *)
(* p and eta*tanh(p/T) always point the same way and their magnitudes  *)
(* add instead of cancelling.                                          *)
(*                                                                     *)
(* Verification status: no native coqc available in this session (no   *)
(* opam/coqc/docker found, confirmed absent). Hand-verified term by    *)
(* term against Coq.Reals' exp lemmas. Run                             *)
(* `check.sh theories/HopfieldResidualInstability.v` before relying on *)
(* any Qed here.                                                       *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section TanhFromExp.

(* tanh built explicitly from exp, matching the style already used in  *)
(* sources/diffusion-noising-perturbation.md's worked Coq proof (which *)
(* computes tanh(x/t) via (exp(x/t)-exp(-x/t))/(exp(x/t)+exp(-x/t)),   *)
(* not via a library tanh -- Coq.Reals has no primitive tanh).         *)
Definition mytanh (x : R) : R := (exp x - exp (-x)) / (exp x + exp (-x)).

Lemma tanh_denom_pos (x : R) : exp x + exp (-x) > 0.
Proof.
  pose proof (exp_pos x). pose proof (exp_pos (-x)). lra.
Qed.

Lemma tanh_zero : mytanh 0 = 0.
Proof.
  unfold mytanh. rewrite Ropp_0. lra.
Qed.

(* Sign-matching: tanh(x) > 0 for x > 0. Uses exp strictly increasing, *)
(* so exp x > exp(-x) when x > -x, i.e. when x > 0.                    *)
Lemma tanh_pos (x : R) (Hx : x > 0) : mytanh x > 0.
Proof.
  unfold mytanh.
  pose proof (tanh_denom_pos x) as Hden.
  assert (Hlt : exp (-x) < exp x) by (apply exp_increasing; lra).
  assert (Hinv : / (exp x + exp (-x)) > 0) by (apply Rinv_0_lt_compat; lra).
  unfold Rdiv. nra.
Qed.

Lemma tanh_neg (x : R) (Hx : x < 0) : mytanh x < 0.
Proof.
  unfold mytanh.
  pose proof (tanh_denom_pos x) as Hden.
  assert (Hlt : exp x < exp (-x)) by (apply exp_increasing; lra).
  assert (Hinv : / (exp x + exp (-x)) > 0) by (apply Rinv_0_lt_compat; lra).
  unfold Rdiv. nra.
Qed.

End TanhFromExp.

Section ResidualInstability.

(* The paper's own recursion (line 145): F(p) = p + eta*b(p), with     *)
(* b(p) := mytanh(p/T) instantiated exactly as Apéndice C's worked     *)
(* example (line 1484: N=2, V_+ = +1, V_- = -1, this closed form is    *)
(* exact, not approximate, for that instance).                         *)

Variable eta T : R.
Hypothesis Heta : eta > 0.
Hypothesis HT : T > 0.

Definition Fresidual (p : R) : R := p + eta * mytanh (p / T).

(* The fixed point: F(0) = 0, since tanh(0) = 0 (values are centered,  *)
(* matching the source file's correction that b=0 IS achieved here --  *)
(* the original "b=0 is non-generic" framing was wrong for this exact  *)
(* instance, per the adversarial check). *)
Theorem fixed_point_at_zero : Fresidual 0 = 0.
Proof.
  unfold Fresidual. replace (0 / T) with 0 by (field; lra).
  rewrite tanh_zero. lra.
Qed.

(* The headline result: for every p <> 0, F(p) is strictly farther     *)
(* from the fixed point 0 than p itself -- global repulsion, not just  *)
(* a local linearization instability. This is what makes p*=0 fail     *)
(* la the fast-stability hypothesis's "globally asymptotically stable" requirement outright, for   *)
(* this exact, closed-form, already-solved instance of the paper.      *)
Theorem repels_from_zero (p : R) (Hp : p <> 0) : Rabs (Fresidual p) > Rabs p.
Proof.
  unfold Fresidual.
  destruct (Rtotal_order p 0) as [Hneg | [Heq | Hpos]].
  - (* p < 0: p/T < 0, so tanh(p/T) < 0, so eta*tanh(p/T) < 0;         *)
    (* p and the added term are both negative, magnitudes add.         *)
    assert (HinvT : / T > 0) by (apply Rinv_0_lt_compat; lra).
    assert (HpT : p / T < 0) by (unfold Rdiv; nra).
    assert (Htn : mytanh (p / T) < 0) by (apply tanh_neg; exact HpT).
    assert (Hterm : eta * mytanh (p / T) < 0) by nra.
    rewrite Rabs_left by lra.
    rewrite Rabs_left by lra.
    lra.
  - contradiction.
  - (* p > 0: symmetric case, both terms positive. *)
    assert (HpT : p / T > 0) by (apply Rdiv_lt_0_compat; lra).
    assert (Htn : mytanh (p / T) > 0) by (apply tanh_pos; exact HpT).
    assert (Hterm : eta * mytanh (p / T) > 0) by nra.
    rewrite Rabs_right by lra.
    rewrite Rabs_right by lra.
    lra.
Qed.

(* Corollary stated in the source file's language: p*=0 is a repelling *)
(* fixed point, so la estabilidad rapida ("globally asymptotically stable equilibrium") *)
(* fails for this instance -- not merely unproven, but false. *)
Corollary h1_fails_at_this_instance :
  Fresidual 0 = 0 /\ (forall p, p <> 0 -> Rabs (Fresidual p) > Rabs p).
Proof.
  split.
  - exact fixed_point_at_zero.
  - exact repels_from_zero.
Qed.

End ResidualInstability.
