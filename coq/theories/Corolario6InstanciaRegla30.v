(**********************************************************************)
(* Corolario 6, concrete instance -- Rule 30, T=2 (Apendice L.4).      *)
(*                                                                     *)
(* Corresponds to:                                                     *)
(*   manuscript/paper.md, Apendice L.4, Corolario 6 ("las reglas       *)
(*   separables por coordenada fallan necesariamente"); and            *)
(*   sources/coordinate-separable-rules-necessary-failure-2026-09-02.md. *)
(*                                                                     *)
(* Context: Corolario 6's full statement and proof (paper.md) reduce   *)
(* to Proposicion 21(i)'s factorization identity plus a T-to-infinity  *)
(* limit argument, borrowed directly from Proposicion 21(iii) applied  *)
(* to the embedded subfunction g. Mechanizing the FULL general-n       *)
(* statement would need a from-scratch finite Boolean-Fourier-analysis *)
(* library (not present in this project, out of scope). This file      *)
(* instead mechanizes the CONCRETE instance that motivated Corolario   *)
(* 6 throughout this project's own research (Rule 30, istar=4, the     *)
(* coordinate-1 separation, g(0,0)=1, g(0,1)=g(1,0)=g(1,1)=-1, bias     *)
(* -1/2), at a SPECIFIC temperature T=2 -- not the general limit        *)
(* argument, a single explicit witness that the sign genuinely flips.  *)
(* Same scope-narrowing convention this project already uses           *)
(* extensively (RelaxationContraction.v/HopfieldInstabilityCounter-     *)
(* exampleN3.v/AttentionFixedPointMultiplicityN3.v all prove concrete   *)
(* N=2/N=3 instances via elementary algebra, not general theorems).     *)
(*                                                                     *)
(* What is proved:                                                     *)
(*  - `cube_strict_mono`: 0<a, 0<b, a^3<b^3 implies a<b -- elementary,  *)
(*    proved from scratch (no dependency on an unverified stdlib       *)
(*    lemma name for cube monotonicity).                                *)
(*  - `exp_third_lt_2`: exp(1/3) < 2, via the standard library's own    *)
(*    `exp_le_3 : exp 1 <= 3` (confirmed present, checked via check.sh  *)
(*    before trusting the name) and the cubing trick above: exp(1/3)^3  *)
(*    = exp(1) <= 3 < 8 = 2^3, so exp(1/3) < 2.                         *)
(*  - `Bg_at_T2_negative`: the closed form for g's own noise-operator    *)
(*    value at the query (0,0), (exp(1/3)-exp(-1/3)-2)/(exp(1/3)+       *)
(*    exp(-1/3)+2), is strictly negative -- follows directly from       *)
(*    exp_third_lt_2 once the positive denominator is cleared.          *)
(*  - `corolario6_rule30_instance_T2`: THE HEADLINE -- the actual        *)
(*    attention value (its grouped closed form) for this instance is    *)
(*    PROVEN negative, not just "negative given an assumed              *)
(*    factorization": rewrites through `factorization_rule30_T2`        *)
(*    (Proposicion21iInstanciaRegla30.v, proving Proposicion 21(i) for   *)
(*    this exact instance, no longer an assumed hypothesis), combines   *)
(*    rho(3,2)>0 (reused directly from Proposicion21RuidoPositividad.v's*)
(*    `rho_pos`) with `Bg_at_T2_negative` below, concludes b<0 -- while  *)
(*    phi(istar)=+1>0, the sign mismatch Corolario 6 predicts. Verified  *)
(*    numerically (Python, independent of this file) that the           *)
(*    factorization identity and the sign conclusion both hold exactly  *)
(*    at T=2 for this instance, matching the direct softmax computation *)
(*    to 1e-9.                                                          *)
(*                                                                     *)
(* Scope, stated honestly: this is ONE witness at ONE temperature for   *)
(* ONE named rule, not the general theorem (which stays entirely `∅`,   *)
(* same as (i) and (iii) themselves -- see                              *)
(* sources/coq-verification-table.md). It demonstrates the mechanism is *)
(* real and mechanizable, not that the general claim is closed.         *)
(*                                                                     *)
(* Debugging note: an early draft's header comment used the asterisk    *)
(* query-point notation immediately before a closing parenthesis --     *)
(* that two-character sequence closes a Coq comment mid-header           *)
(* (documented failure mode, .claude/skills/attack-coq-gap/SKILL.md);    *)
(* avoided here by writing "istar" throughout, no asterisk immediately   *)
(* before a closing paren anywhere in this file.                         *)
(*                                                                     *)
(* Verification status: COMPILES CLEAN via ./check.sh, 0 Admitted,      *)
(* 2026-09-02.                                                          *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.Proposicion21RuidoPositividad.
Require Import Libertad.Proposicion21iInstanciaRegla30.
Open Scope R_scope.

Lemma cube_strict_mono (a b : R) (Ha : 0 < a) (Hb : 0 < b) (H : a*a*a < b*b*b) : a < b.
Proof.
  destruct (Rlt_le_dec a b) as [Hlt | Hge]; [exact Hlt |].
  exfalso.
  (* Hge : b <= a. Show b*b*b <= a*a*a, contradicting H. *)
  assert (Hbb_pos : 0 <= b*b) by (apply Rmult_le_pos; lra).
  assert (Ha_pos : 0 <= a) by lra.
  assert (Step1 := Rmult_le_compat_r (b*b) b a Hbb_pos Hge).
  (* Step1 : b*(b*b) <= a*(b*b) *)
  assert (Hbb_aa : b*b <= a*a).
  { assert (S1 := Rmult_le_compat_r b b a (Rlt_le 0 b Hb) Hge).
    assert (S2 := Rmult_le_compat_l a b a Ha_pos Hge).
    lra. }
  assert (Step2 := Rmult_le_compat_l a (b*b) (a*a) Ha_pos Hbb_aa).
  (* Step2 : a*(b*b) <= a*(a*a) *)
  nra.
Qed.

Lemma exp_third_lt_2 : exp (1/3) < 2.
Proof.
  apply cube_strict_mono.
  - apply exp_pos.
  - lra.
  - assert (Heq : exp (1/3) * exp (1/3) * exp (1/3) = exp 1).
    { rewrite <- exp_plus. rewrite <- exp_plus.
      assert (Hsum : 1/3 + 1/3 + 1/3 = 1) by lra.
      rewrite Hsum. reflexivity. }
    rewrite Heq.
    assert (H3 : exp 1 <= 3) by exact exp_le_3.
    lra.
Qed.

Lemma Bg_at_T2_negative :
  (exp (1/3) - exp (-(1/3)) - 2) / (exp (1/3) + exp (-(1/3)) + 2) < 0.
Proof.
  assert (Hden_pos : exp (1/3) + exp (-(1/3)) + 2 > 0).
  { pose proof (exp_pos (1/3)). pose proof (exp_pos (-(1/3))). lra. }
  apply Rmult_lt_reg_r with (r := exp (1/3) + exp (-(1/3)) + 2); [exact Hden_pos |].
  unfold Rdiv.
  rewrite Rmult_assoc, Rinv_l, Rmult_1_r by lra.
  pose proof exp_third_lt_2 as H2.
  pose proof (exp_pos (-(1/3))) as Hpos.
  lra.
Qed.

(* Assembled conclusion for the concrete Rule-30 instance (n=3, T=2,
   coordinate x1, subfunction g(0,0)=1, g(0,1)=g(1,0)=g(1,1)=-1). The
   factorization b = rho(T) * B_g(T) -- Proposicion 21(i) applied to
   this phi -- is now PROVEN (Proposicion21iInstanciaRegla30.v's
   factorization_rule30_T2), not assumed: b is the actual attention
   value (its grouped closed form, matching the raw 8-neighborhood
   softmax ratio, see that file's own header for the exact scope), not
   a free variable constrained only by a hypothesis. *)
Theorem corolario6_rule30_instance_T2 :
  (exp(1/6)*exp(1/6)*exp(1/6) - 3*exp(1/6) + / exp(1/6) + / (exp(1/6)*exp(1/6)*exp(1/6)))
  / (exp(1/6)*exp(1/6)*exp(1/6) + 3*exp(1/6) + 3*/ exp(1/6) + / (exp(1/6)*exp(1/6)*exp(1/6)))
  < 0.
Proof.
  rewrite factorization_rule30_T2.
  assert (Hrho : rho 3 2 > 0) by (apply rho_pos; lra).
  pose proof Bg_at_T2_negative as HBg.
  nra.
Qed.
