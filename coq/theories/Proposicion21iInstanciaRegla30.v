(**********************************************************************)
(* Proposicion 21(i), concrete instance -- the factorization identity  *)
(* for Rule 30, T=2 (Apendice L.4), PROVEN not assumed.                 *)
(*                                                                     *)
(* Corresponds to:                                                     *)
(*   manuscript/paper.md, Apendice L.4, Proposicion 21(i) (the cube-key *)
(*   softmax kernel is the Bonami-Beckner noise operator); and          *)
(*   coq/theories/Corolario6InstanciaRegla30.v, which previously took   *)
(*   this exact identity as an assumed hypothesis (Hfactor) rather than *)
(*   proving it.                                                        *)
(*                                                                     *)
(* Context: the general-n factorization identity (i) stays unmechanized *)
(* project-wide -- same reason as always, no finite Boolean-Fourier-    *)
(* analysis library in this codebase. This file instead PROVES the      *)
(* identity for the one concrete instance the rest of this research      *)
(* line already uses throughout (Rule 30, istar=4, T=2): the raw        *)
(* 8-neighborhood softmax ratio, grouped by like exponential terms       *)
(* (verified independently in Python before writing any Coq -- see the  *)
(* companion sources doc), collapses to a clean 4-term closed form that  *)
(* equals rho(3,2) times the Rule-30 subfunction's own noise-operator    *)
(* value -- a PURE ALGEBRAIC IDENTITY in x:=exp(1/6), no numeric         *)
(* inequality needed anywhere (contrast Corolario6InstanciaRegla30.v's   *)
(* own Bg_at_T2_negative, which does need one, exp(1/3)<2 via exp_le_3). *)
(*                                                                     *)
(* What is proved:                                                     *)
(*  - `exp_pow_identities`: exp(1/3)=exp(1/6)^2 and the two             *)
(*    reciprocal-product identities needed below, via exp_plus.         *)
(*  - `inv_from_product`: r*y=1 and r<>0 implies /r=y -- a small,       *)
(*    fully explicit helper avoiding the unification uncertainty of     *)
(*    applying Rmult_eq_reg_l backward on a goal (documented pitfall,    *)
(*    see the debugging note below).                                    *)
(*  - `factorization_rule30_T2`: THE HEADLINE -- the grouped 4-term      *)
(*    closed form (x^3-3x+1/x+1/x^3)/(x^3+3x+3/x+1/x^3), x:=exp(1/6),   *)
(*    equals rho(3,2) times the Rule-30 subfunction's own closed form.   *)
(*    Both sides, cleared of denominators, are the SAME degree-6         *)
(*    polynomial in x over its own degree-6 companion -- `field` closes  *)
(*    it once every exp term is rewritten into x-power form.             *)
(*                                                                     *)
(* Scope, stated honestly: the LHS here is the ALGEBRAICALLY GROUPED     *)
(* form of the true 8-term attention sum (verified equal to the raw      *)
(* per-neighborhood sum in Python before this file was written -- the    *)
(* "collect like exponential terms" grouping step itself is NOT          *)
(* mechanized in Coq, only verified numerically), not the raw 8-term      *)
(* sum literally. Consuming this result: Corolario6InstanciaRegla30.v    *)
(* now proves its own former Hfactor hypothesis via this lemma instead   *)
(* of assuming it.                                                       *)
(*                                                                     *)
(* Debugging notes (new this file, added to attack-coq-gap/SKILL.md):    *)
(*  - `assert (H : T) := term.` is NOT valid Coq syntax for supplying    *)
(*    a term directly with an explicit type annotation -- use            *)
(*    `pose proof (term) as H.` instead (a genuine syntax error, not a    *)
(*    tactic failure -- caught by the parser, not by proof search).      *)
(*  - `rewrite H` where H states `a=b` only fires when the CURRENT       *)
(*    goal contains `a` as a literal subterm; if the goal actually       *)
(*    contains `b` (the "cited" fact runs the opposite direction from     *)
(*    what's needed), the fix is `rewrite <- H`, not a different H.      *)
(*    Hit repeatedly in this file -- worth checking direction FIRST      *)
(*    when "no subterm matching" fires on a rewrite whose statement       *)
(*    otherwise looks obviously relevant.                                 *)
(*  - `let x := expr in ...` inside a Lemma statement is not reliably     *)
(*    unfolded by `simpl` alone; writing the raw expression directly     *)
(*    (no let-binder) sidesteps the ambiguity entirely rather than        *)
(*    debugging whether/when the binder gets transparently unfolded.      *)
(*                                                                     *)
(* Verification status: COMPILES CLEAN via ./check.sh, 0 Admitted,       *)
(* 2026-09-02.                                                           *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.Proposicion21RuidoPositividad.
Open Scope R_scope.

Lemma exp_pow_identities :
  exp (1/3) = exp(1/6) * exp(1/6) /\
  exp(1/6) * exp (-(1/6)) = 1 /\
  (exp(1/6)*exp(1/6)) * exp (-(1/3)) = 1.
Proof.
  repeat split.
  - rewrite <- exp_plus.
    assert (Hs : 1/6+1/6 = 1/3) by lra. rewrite Hs. reflexivity.
  - rewrite <- exp_plus.
    assert (Hs : 1/6+ -(1/6) = 0) by lra. rewrite Hs. exact exp_0.
  - rewrite <- exp_plus, <- exp_plus.
    assert (Hs : 1/6+1/6+ -(1/3) = 0) by lra. rewrite Hs. exact exp_0.
Qed.

Lemma inv_from_product (r y : R) (Hr : r <> 0) (H : r * y = 1) : / r = y.
Proof.
  assert (Hstep : / r * (r * y) = / r * 1) by (f_equal; exact H).
  rewrite Rmult_1_r in Hstep.
  rewrite <- Rmult_assoc in Hstep.
  rewrite Rinv_l in Hstep by exact Hr.
  rewrite Rmult_1_l in Hstep.
  symmetry.
  exact Hstep.
Qed.

Theorem factorization_rule30_T2 :
  (exp(1/6)*exp(1/6)*exp(1/6) - 3*exp(1/6) + / exp(1/6) + / (exp(1/6)*exp(1/6)*exp(1/6)))
  / (exp(1/6)*exp(1/6)*exp(1/6) + 3*exp(1/6) + 3*/ exp(1/6) + / (exp(1/6)*exp(1/6)*exp(1/6)))
  = rho 3 2 * ((exp (1/3) - exp (-(1/3)) - 2) / (exp (1/3) + exp (-(1/3)) + 2)).
Proof.
  destruct exp_pow_identities as [H13 [H16n H13n]].
  assert (Hxpos : 0 < exp (1/6)) by apply exp_pos.
  assert (Hxxpos : 0 < exp(1/6)*exp(1/6)) by (apply Rmult_lt_0_compat; exact Hxpos).
  assert (Hxxxpos : 0 < exp(1/6)*exp(1/6)*exp(1/6))
    by (apply Rmult_lt_0_compat; [exact Hxxpos | exact Hxpos]).
  assert (Hxne : exp(1/6) <> 0) by (apply Rgt_not_eq; exact Hxpos).
  assert (Hxxne : exp(1/6)*exp(1/6) <> 0) by (apply Rgt_not_eq; exact Hxxpos).
  assert (Hxxxne : exp(1/6)*exp(1/6)*exp(1/6) <> 0) by (apply Rgt_not_eq; exact Hxxxpos).
  pose proof (inv_from_product _ _ Hxne H16n) as Hinv16.
  pose proof (inv_from_product _ _ Hxxne H13n) as Hinv13.
  unfold rho, theta.
  assert (Hn3T2 : (3:R) * 2 = 6) by lra.
  rewrite Hn3T2.
  unfold mytanh.
  rewrite <- Hinv16.
  rewrite H13.
  rewrite <- Hinv13.
  assert (He13pos : 0 < exp (1/3)) by apply exp_pos.
  assert (He13npos : 0 < exp (-(1/3))) by apply exp_pos.
  field.
  repeat split; nra.
Qed.
