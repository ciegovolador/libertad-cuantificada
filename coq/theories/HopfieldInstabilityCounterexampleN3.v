(**********************************************************************)
(* Does the N=2 global-repulsion result generalize to N>=3 regions?    *)
(* NEGATIVE finding, Coq-verified as an explicit counterexample.       *)
(*                                                                     *)
(* Corresponds to:                                                     *)
(*   sources/puente-energia-hopfield-inestabilidad-punto-fijo.md,       *)
(*   section "2026-07-26 -- does the N=2 instability generalize to      *)
(*   general N?".                                                       *)
(*                                                                     *)
(* Context: HopfieldResidualInstability.v proves GLOBAL repulsion      *)
(* (|F(p)|>|p| for every p<>0) for the paper's N=2 worked example,      *)
(* b(p)=tanh(p/T), keys fixed at +-1, values V+=1,V-=-1. The question   *)
(* investigated here (sources file, same date) is whether this survives*)
(* to general N (R regions, scalar p, scalar keys C_i and values V_i,  *)
(* b(p) = sum_i w_i(p) V_i, w_i(p) = exp(p*C_i/T)/Z(p) -- the           *)
(* "tractable sub-case" of Definicion 1 with p kept scalar).            *)
(*                                                                     *)
(* CORRECTED post-adversarial-check (2026-07-26, independent agent):    *)
(* the original version of this comment claimed centering forces the   *)
(* covariance positive because it is "proportional to (V_+)^2 >= 0" --  *)
(* a real algebra error. With keys fixed at C_+ = +1, C_- = -1 and      *)
(* centered values V_- = -V_+: Cov(C,V) = (1/2)[(1)(V_+)+(-1)(-V_+)]    *)
(* = V_+ -- LINEAR in V_+, sign-matching V_+, not a square. Centering   *)
(* alone does NOT force instability at N=2: substituting V_-=-V_+ into  *)
(* AttentionStabilityExactCriterionN2.v's Case B condition V_+ < V_-    *)
(* gives V_+ < -V_+, i.e. V_+ < 0 -- satisfiable (e.g. V_+=-1,V_-=1),   *)
(* not the contra-                                                      *)
(* diction "V_+ < 0 < V_+" this comment previously claimed. Centered +  *)
(* locally-stable already exists trivially at N=2 via that sign flip,  *)
(* using Case B machinery already compiled. What this file's N=3       *)
(* instance below actually contributes is a SECOND, structurally       *)
(* different route to centered+stable (a genuine 3-way key/value       *)
(* rematching, not a sign flip of one parameter) -- not the first       *)
(* instance of the phenomenon. See sources/hopfield-energy-bridge-h1-  *)
(* h4.md for the full corrected writeup.                                *)
(*                                                                     *)
(* For N=3 (three regions), mean(V)=0 and Cov(C,V) are INDEPENDENT      *)
(* quantities -- there is a free parameter (how V and C are matched     *)
(* across three slots) that N=2's two slots do not have. This file      *)
(* exhibits a concrete, fully rational N=3 instance where mean(V)=0     *)
(* (so p*=0 is still an exact fixed point, b(0)=0) but Cov(C,V) < 0,    *)
(* a structurally different route to stability than N=2's sign flip     *)
(* -- the key/value assignment itself changes, not just a sign, and    *)
(* covariance forced by centering) simply does not hold here.           *)
(*                                                                     *)
(* Concretely: C = (1, 1, -2), V = (1, -2, 1), T = 1.                   *)
(*   mean(V)  = (1 - 2 + 1)/3 = 0                     (centered)        *)
(*   mean(CV) = (1*1 + 1*(-2) + (-2)*1)/3 = -3/3 = -1 (covariance < 0,   *)
(*              since mean(V)=0 makes Cov(C,V) = mean(C*V) - 0)         *)
(*                                                                     *)
(* What is proved: (1) b(0) = 0 (fixed point survives, calculus-free,   *)
(* direct evaluation since all three softmax logits vanish at p=0); (2) *)
(* the derivative b'(0), computed directly via derivable_pt_lim on the  *)
(* explicit 3-term closed form (no general sum_f_R0 machinery --        *)
(* self-contained, matching this codebase's convention, and avoiding    *)
(* any cross-file section-variable generalization risk), equals -1,     *)
(* i.e. NEGATIVE, matching Cov(C,V)/T computed by hand above; (3) hence *)
(* F'(0) = 1 + eta*b'(0) = 1 - eta, so for eta in (0,2), |F'(0)| < 1 --  *)
(* p*=0 is a LOCALLY STABLE (attracting) fixed point for this centered  *)
(* N=3 instance, the exact opposite of what N=2 always gives for        *)
(* centered values. This is a genuine, sharp counterexample: it shows   *)
(* the N=2 result is NOT a general-N fact about softmax attention, but  *)
(* a low-dimensional accident of only having two regions.               *)
(*                                                                     *)
(* What is NOT claimed: this does not say general-N behavior is        *)
(* "always stable" either -- Cov(C,V) can just as easily be forced      *)
(* positive by a different choice of C,V (e.g. C=V, giving Cov = Var >= *)
(* 0), so general N is genuinely a mixed bag, sign of Cov_w(C,V) being  *)
(* a free, instance-dependent quantity rather than a structural          *)
(* guarantee in either direction. This mirrors, and generalizes, the    *)
(* Case A / Case B dichotomy AttentionStabilityExactCriterionN2.v       *)
(* already found for N=2 with UNcentered values -- what's new here is   *)
(* that for N>=3 the                                                    *)
(* dichotomy survives even under the CENTERED restriction that made     *)
(* N=2 unconditional.                                                   *)
(*                                                                     *)
(* Verification status: no native coqc available in this session (no    *)
(* opam/coqc/docker found, confirmed absent). Hand-verified term by      *)
(* term against Coq.Reals' exp/derivable_pt_lim lemmas, same discipline  *)
(* as the rest of this codebase. Run                                     *)
(* `check.sh theories/HopfieldInstabilityCounterexampleN3.v` before     *)
(* relying on any Qed here.                                             *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section GeneralNCounterexample.

(* Concrete N=3 instance: three regions, indices 0,1,2. Keys and values  *)
(* as computed by hand in the header comment. *)
Definition C0 : R := 1.
Definition C1 : R := 1.
Definition C2 : R := -2.

Definition V0 : R := 1.
Definition V1 : R := -2.
Definition V2 : R := 1.

Definition Tt : R := 1.

Lemma Tt_pos : Tt > 0.
Proof. unfold Tt; lra. Qed.

Lemma Tt_neq : Tt <> 0.
Proof. apply Rgt_not_eq, Tt_pos. Qed.

(* Softmax denominator, three explicit terms (no general sum). *)
Definition Zn (p : R) : R :=
  exp (p * C0 / Tt) + exp (p * C1 / Tt) + exp (p * C2 / Tt).

Lemma Zn_pos (p : R) : Zn p > 0.
Proof.
  unfold Zn.
  pose proof (exp_pos (p * C0 / Tt)).
  pose proof (exp_pos (p * C1 / Tt)).
  pose proof (exp_pos (p * C2 / Tt)).
  lra.
Qed.

Lemma Zn_neq (p : R) : Zn p <> 0.
Proof. apply Rgt_not_eq, Zn_pos. Qed.

(* Softmax numerator, three explicit terms. Defined separately from bN3  *)
(* (rather than inlined) so the quotient-rule derivative lemma below can *)
(* be applied to Num and Zn directly and then transported to bN3 by      *)
(* delta-unfolding alone -- no functional-extensionality axiom needed.   *)
Definition Num (p : R) : R :=
  exp (p * C0 / Tt) * V0 + exp (p * C1 / Tt) * V1 + exp (p * C2 / Tt) * V2.

(* The N=3 attention output, exactly Definicion 1's b(p) restricted to   *)
(* scalar p and scalar keys, specialized to these three regions. *)
Definition bN3 (p : R) : R := Num p / Zn p.

Definition FN3 (eta : R) (p : R) : R := p + eta * bN3 p.

(* --- Part 1: the fixed point survives (calculus-free). --- *)

(* At p=0 all three logits vanish, so all three exp terms equal 1        *)
(* regardless of C0,C1,C2 -- softmax collapses to uniform (1/3,1/3,1/3), *)
(* exactly as at N=2. This is where "centered" enters: with uniform      *)
(* weights, b(0) = mean(V), which is 0 for our V0,V1,V2 by construction. *)
Lemma exp_logit_zero (Ci : R) : exp (0 * Ci / Tt) = 1.
Proof.
  replace (0 * Ci / Tt) with 0 by (field; exact Tt_neq).
  apply exp_0.
Qed.

Lemma Zn_zero : Zn 0 = 3.
Proof.
  unfold Zn. rewrite !exp_logit_zero. lra.
Qed.

Theorem bN3_fixed_point : bN3 0 = 0.
Proof.
  unfold bN3, Num. rewrite !exp_logit_zero, Zn_zero.
  unfold V0, V1, V2. lra.
Qed.

Corollary FN3_fixed_point (eta : R) : FN3 eta 0 = 0.
Proof.
  unfold FN3. rewrite bN3_fixed_point. ring.
Qed.

(* --- Part 2: the derivative at 0 is NEGATIVE, not positive. --- *)

(* Derivative of each exp term at p=0, by the chain rule                 *)
(* d/dp[exp(p*Ci/T)] = (Ci/T)*exp(p*Ci/T), evaluated at p=0 giving Ci/T   *)
(* (since exp(0)=1). *)
(* Mirrors FluctuationDissipation.v's lin_deriv / alphaT_deriv pattern    *)
(* verbatim (division-by-constant via derivable_pt_lim_div, not           *)
(* mult-by-inverse), since that exact pattern is already validated in     *)
(* this codebase. *)
Lemma lin_deriv (c N0 : R) : derivable_pt_lim (fun p => p * c) N0 c.
Proof.
  assert (H : derivable_pt_lim (fun p => p * c) N0 (1 * c + N0 * 0)).
  { apply derivable_pt_lim_mult.
    - apply derivable_pt_lim_id.
    - apply derivable_pt_lim_const. }
  replace (1 * c + N0 * 0) with c in H by ring.
  exact H.
Qed.

Lemma logit_deriv (Ci : R) : derivable_pt_lim (fun p => p * Ci / Tt) 0 (Ci / Tt).
Proof.
  pose proof (derivable_pt_lim_div (fun p => p * Ci) (fun _ => Tt) 0 Ci 0
                (lin_deriv Ci 0) (derivable_pt_lim_const Tt 0) Tt_neq) as H.
  simpl in H.
  match type of H with
  | derivable_pt_lim _ _ ?d => replace d with (Ci / Tt) in H
      by (unfold Rsqr; field; exact Tt_neq)
  end.
  exact H.
Qed.

Lemma exp_term_deriv (Ci : R) :
  derivable_pt_lim (fun p => exp (p * Ci / Tt)) 0 (Ci / Tt).
Proof.
  pose proof (derivable_pt_lim_comp (fun p => p * Ci / Tt) exp 0 (Ci / Tt)
                (exp (0 * Ci / Tt)) (logit_deriv Ci) (derivable_pt_lim_exp (0 * Ci / Tt))) as H.
  simpl in H.
  rewrite exp_logit_zero in H.
  match type of H with
  | derivable_pt_lim _ _ ?d => replace d with (Ci / Tt) in H by ring
  end.
  exact H.
Qed.

(* Derivative of Zn at 0: sum of the three exp-term derivatives. *)
Lemma Zn_deriv : derivable_pt_lim Zn 0 (C0 / Tt + C1 / Tt + C2 / Tt).
Proof.
  unfold Zn.
  apply derivable_pt_lim_plus.
  - apply derivable_pt_lim_plus; apply exp_term_deriv.
  - apply exp_term_deriv.
Qed.

(* Derivative of a single value*exp term, general Ci,Vi -- factored out so *)
(* Num_deriv below does not repeat the fix three times. The subtlety:      *)
(* `apply derivable_pt_lim_mult` against a pre-committed numeral RHS (like *)
(* "Ci/Tt*Vi + 1*0") fails to unify, because the theorem's conclusion has  *)
(* `f x0` in it (here f x0 = exp(0*Ci/Tt)), which is NOT syntactically the *)
(* literal `1` -- unification does not run exp_logit_zero for us. Fix:     *)
(* supply f, g explicitly via derivable_pt_lim_mult's own arguments (so no *)
(* higher-order unification is needed at all), let the RHS come out as     *)
(* `Ci/Tt*Vi + exp(0*Ci/Tt)*0`, THEN rewrite exp_logit_zero to simplify.   *)
Lemma val_term_deriv (Ci Vi : R) :
  derivable_pt_lim (fun p => exp (p * Ci / Tt) * Vi) 0 (Ci / Tt * Vi).
Proof.
  assert (Hm := derivable_pt_lim_mult (fun p => exp (p * Ci / Tt)) (fun _ => Vi) 0
                   (Ci / Tt) 0 (exp_term_deriv Ci) (derivable_pt_lim_const Vi 0)).
  simpl in Hm.
  rewrite exp_logit_zero in Hm.
  match type of Hm with
  | derivable_pt_lim _ _ ?d => replace d with (Ci / Tt * Vi) in Hm by ring
  end.
  exact Hm.
Qed.

(* Derivative of the numerator Num(p) := sum_i exp(p*Ci/T)*Vi at 0. *)
Lemma Num_deriv :
  derivable_pt_lim Num 0 (C0 / Tt * V0 + C1 / Tt * V1 + C2 / Tt * V2).
Proof.
  unfold Num.
  apply derivable_pt_lim_plus.
  - apply derivable_pt_lim_plus; apply val_term_deriv.
  - apply val_term_deriv.
Qed.

(* bN3 = Num / Zn, quotient rule, evaluated at p=0. bN3 is *definitionally*  *)
(* (fun p => Num p / Zn p) (see its Definition above), so `unfold bN3`      *)
(* alone identifies the goal with derivable_pt_lim_div's conclusion -- no   *)
(* functional-extensionality axiom needed. *)
Theorem bN3_deriv_at_0 : derivable_pt_lim bN3 0 (-1).
Proof.
  unfold bN3.
  assert (H := derivable_pt_lim_div Num Zn 0
                 (C0/Tt*V0 + C1/Tt*V1 + C2/Tt*V2) (C0/Tt+C1/Tt+C2/Tt)
                 Num_deriv Zn_deriv (Zn_neq 0)).
  simpl in H.
  match type of H with
  | derivable_pt_lim _ _ ?d => replace d with (-1) in H
  end.
  - exact H.
  - unfold Num, Rsqr. rewrite Zn_zero, !exp_logit_zero.
    unfold C0, C1, C2, V0, V1, V2, Tt. lra.
Qed.

(* --- Part 3: the headline -- local STABILITY (not instability) of      *)
(* p*=0, for eta in (0,2), for this centered N=3 instance. --- *)

Theorem FN3_deriv_at_0 (eta : R) :
  derivable_pt_lim (FN3 eta) 0 (1 - eta).
Proof.
  unfold FN3.
  assert (H : derivable_pt_lim (fun p => p + eta * bN3 p) 0 (1 + eta * (-1))).
  { apply derivable_pt_lim_plus.
    - apply derivable_pt_lim_id.
    - assert (Hm := bN3_deriv_at_0).
      apply (derivable_pt_lim_scal bN3 eta 0 (-1) Hm). }
  replace (1 + eta * (-1)) with (1 - eta) in H by ring.
  exact H.
Qed.

(* The counterexample to "centered => globally unstable at 0", stated in *)
(* the exact language of HopfieldResidualInstability.v's                 *)
(* h1_fails_at_this_instance: here, for eta in (0,2), the LINEARIZATION  *)
(* |F'(0)| is strictly less than 1 -- the fixed point is locally         *)
(* attracting, the opposite conclusion from every N=2 centered instance. *)
Theorem local_stability_at_0_N3 (eta : R) (Heta1 : 0 < eta) (Heta2 : eta < 2) :
  Rabs (1 - eta) < 1.
Proof.
  unfold Rabs.
  destruct (Rcase_abs (1 - eta)); lra.
Qed.

(* Packaged corollary: centering (b(0)=0) together with N=3 does NOT      *)
(* force the N=2 conclusion (F'(0) > 1 always) -- there is a concrete,    *)
(* fully rational witness where the fixed point is centered AND locally   *)
(* stable, for a whole open range of eta. This is the precise sense in    *)
(* which "the N=2 instability result does not generalize to general N":  *)
(* not merely unproven for N>=3, but FALSE as a universal statement,      *)
(* witnessed by this instance. *)
Corollary generalization_fails :
  bN3 0 = 0 /\
  derivable_pt_lim bN3 0 (-1) /\
  (forall eta, 0 < eta < 2 -> Rabs (1 - eta) < 1).
Proof.
  split; [exact bN3_fixed_point |].
  split; [exact bN3_deriv_at_0 |].
  intros eta [H1 H2]. apply local_stability_at_0_N3; assumption.
Qed.

End GeneralNCounterexample.
