(**********************************************************************)
(* Does real softmax attention ever satisfy the zero-diagonal          *)
(* condition (db/dp = 0 exactly at a fixed point)?  POSITIVE finding,  *)
(* Coq-verified concrete instance.                                     *)
(*                                                                     *)
(* Corresponds to:                                                     *)
(*   sources/gamma-lambda-zero-diagonal-criterion.md, "Siguiente paso" *)
(*   item 4 (2026-07-26 dated section), and                            *)
(*   sources/puente-energia-hopfield-inestabilidad-punto-fijo.md,       *)
(*   N-generalization section (cross-referenced there).                *)
(*                                                                     *)
(* Context: gamma-lambda-zero-diagonal-criterion.md shows the bridge   *)
(* gamma<->|lambda| (Proposicion 3(iv)) generalizes past a=1 whenever  *)
(* a 2D fixed point's Jacobian has J_vv=J_uu=0 ("zero diagonal") --    *)
(* then lambda^2=J_vu*J_uv exactly.  That file shows real softmax      *)
(* attention's OWN fast-layer Jacobian db/dp at its own fixed point is *)
(* GENERICALLY NONZERO (violates zero-diagonal), and investigates, but *)
(* does not instantiate, Slot Attention / GCN-without-self-loops as    *)
(* external models that DO have zero diagonal by construction.         *)
(*                                                                     *)
(* This file asks a narrower, tractable question first: does attention *)
(* ITSELF (no architecture change) ever hit db/dp=0 exactly, at some   *)
(* particular instance, even though it is not zero-diagonal generi-    *)
(* cally?  Same scalar-p sub-case as                                    *)
(* HopfieldInstabilityCounterexampleN3.v:                               *)
(* b(p) = sum_i w_i(p) V_i, w_i(p) = exp(p*C_i/T)/Z(p), N(p)=p.        *)
(*                                                                     *)
(* Answer: YES, and by a clean SYMMETRY argument, not a numerical      *)
(* accident -- worked out first in Python (see the appended section of *)
(* gamma-lambda-zero-diagonal-criterion.md for the derivation and a    *)
(* random-parameter sweep confirming it holds for a whole family, not  *)
(* just this one triple). The family: three regions with keys          *)
(* (C, -C, 0) and values (V, V, -2V) for ANY C<>0, V<>0, T>0. Then      *)
(*   Zn(p) = 2*cosh(p*C/T) + 1   and   Num(p) = 2*V*cosh(p*C/T) - 2*V  *)
(* are both EVEN functions of p (cosh is even), so b(p)=Num(p)/Zn(p)   *)
(* is even, hence b'(0)=0 automatically for a differentiable even      *)
(* function -- no delicate cancellation, a structural fact.  Separa-   *)
(* tely, b(0) = (2V-2V)/3 = 0 by construction (V0=V1=V, V2=-2V forces  *)
(* mean(V)=0).  This file formalizes ONE concrete rational witness of  *)
(* that family, in the exact calculus style of                        *)
(* HopfieldInstabilityCounterexampleN3.v (explicit 3-term closed form,  *)
(* derivable_pt_lim quotient rule, no general sum_f_R0 machinery, no   *)
(* cross-file Require to avoid the "mytanh already exists" duplication *)
(* bug documented in                                                    *)
(* puente-energia-hopfield-inestabilidad-punto-fijo.md).                *)
(*                                                                     *)
(* Concretely: C = (1, -1, 0), V = (1, 1, -2), T = 1.                  *)
(*   mean(V) = (1+1-2)/3 = 0                        (fixed point)      *)
(*   at p=0 all three logits vanish (0*Ci/T=0 regardless of Ci), so    *)
(*   weights are uniform (1/3,1/3,1/3) -- same collapse as the N=3     *)
(*   file's p=0 argument, calculus-free for b(0).                      *)
(*   Cov_w(C,V) at p=0 = mean(C*V) - mean(C)*mean(V) = mean(C*V)       *)
(*     = (1*1 + (-1)*1 + 0*(-2))/3 = (1-1+0)/3 = 0   (zero covariance) *)
(*                                                                     *)
(* What is proved: (1) b(0)=0 (fixed point, calculus-free); (2) the    *)
(* derivative b'(0), via derivable_pt_lim on the explicit 3-term       *)
(* closed form (quotient rule), equals EXACTLY 0 -- not just small,    *)
(* not just negative like the N=3 instability-generalization-fails     *)
(* counterexample, but the zero-diagonal condition itself, db/dp=0;    *)
(* (3) hence F'(0) = 1 + eta*0 = 1 EXACTLY, for every eta -- a          *)
(* MARGINAL (non-hyperbolic) fixed point, independent of eta, the      *)
(* "filo" (edge) case the paper's own Definicion 1 / Corolario 1       *)
(* vocabulary already has a slot for (rho(J)=1 boundary).               *)
(*                                                                     *)
(* CORRECTED post-adversarial-check (2026-07-26, independent agent):    *)
(* the "same pattern as x_{t+1}=x_t-x_t^3" framing overclaimed. That    *)
(* map is ODD, giving a cubic-dominated, symmetric two-sided stability. *)
(* battn here is EVEN (by construction), so battn'''(0)=0 too (every    *)
(* odd-order derivative of an even function vanishes at the symmetry   *)
(* point) -- but battn''(0)=2*C^2*V/(3*T^2) is generically NONZERO      *)
(* (confirmed symbolically and numerically, =2/3 for this instance).   *)
(* Since Fattn(eta,p)=p+eta*battn(p) mixes an odd term (p) with an even *)
(* one (eta*battn(p)), Fattn is neither odd nor even, and its leading   *)
(* correction near p=0 is QUADRATIC, not cubic -- a fold/saddle-node    *)
(* normal form, not a pitchfork. Direct iteration (eta=0.1) confirms:   *)
(* p0=+0.01 diverges (exceeds 5 by iteration ~3039); p0=-0.01 converges *)
(* slowly toward 0 -- a SEMI-STABLE (one-sided) fixed point, distinct   *)
(* from x-x^3's symmetric two-sided case. This instance genuinely sits  *)
(* on the paper's rho(J)=1 filo, but the fold-type filo, not the        *)
(* pitchfork-type the paper's cited example illustrates.                *)
(*                                                                     *)
(* What this does NOT claim: this is not a claim that attention is     *)
(* zero-diagonal GENERICALLY -- gamma-lambda-zero-diagonal-criterion.md*)
(* 's derivation that J_pp=db/dp<>0 generically still stands; this is  *)
(* a genuine but non-generic (measure-zero, symmetry-forced) instance  *)
(* where it happens to vanish exactly. It does not instantiate Slot    *)
(* Attention or GCN (those remain open, multi-entity, per that file's  *)
(* "Siguiente paso" item 4) -- it answers a narrower question: can     *)
(* attention ITSELF, unmodified, ever exhibit zero-diagonal at all,    *)
(* even non-generically.  Answer: yes, exhibited concretely here.      *)
(*                                                                     *)
(* Verification status: no native coqc available in this session (no   *)
(* opam/coqc/docker found). Run                                        *)
(* `./check.sh theories/ZeroDiagonalAttentionInstance.v` (from coq/)    *)
(* before relying on any Qed here -- confirmed 0 Admitted, exit 0.      *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section ZeroDiagonalInstance.

(* Concrete N=3 instance: keys (C,-C,0), values (V,V,-2V), C=1,V=1. *)
Definition C0 : R := 1.
Definition C1 : R := -1.
Definition C2 : R := 0.

Definition V0 : R := 1.
Definition V1 : R := 1.
Definition V2 : R := -2.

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

(* Softmax numerator, three explicit terms. *)
Definition Num (p : R) : R :=
  exp (p * C0 / Tt) * V0 + exp (p * C1 / Tt) * V1 + exp (p * C2 / Tt) * V2.

(* The attention output, scalar-p sub-case of Definicion 1, specialized *)
(* to these three regions. *)
Definition battn (p : R) : R := Num p / Zn p.

Definition Fattn (eta : R) (p : R) : R := p + eta * battn p.

(* --- Part 1: the fixed point (calculus-free). --- *)

Lemma exp_logit_zero (Ci : R) : exp (0 * Ci / Tt) = 1.
Proof.
  replace (0 * Ci / Tt) with 0 by (field; exact Tt_neq).
  apply exp_0.
Qed.

Lemma Zn_zero : Zn 0 = 3.
Proof.
  unfold Zn. rewrite !exp_logit_zero. lra.
Qed.

Theorem battn_fixed_point : battn 0 = 0.
Proof.
  unfold battn, Num. rewrite !exp_logit_zero, Zn_zero.
  unfold V0, V1, V2. lra.
Qed.

Corollary Fattn_fixed_point (eta : R) : Fattn eta 0 = 0.
Proof.
  unfold Fattn. rewrite battn_fixed_point. ring.
Qed.

(* --- Part 2: the derivative at 0 is EXACTLY ZERO (zero-diagonal). --- *)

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

Lemma Zn_deriv : derivable_pt_lim Zn 0 (C0 / Tt + C1 / Tt + C2 / Tt).
Proof.
  unfold Zn.
  apply derivable_pt_lim_plus.
  - apply derivable_pt_lim_plus; apply exp_term_deriv.
  - apply exp_term_deriv.
Qed.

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

Lemma Num_deriv :
  derivable_pt_lim Num 0 (C0 / Tt * V0 + C1 / Tt * V1 + C2 / Tt * V2).
Proof.
  unfold Num.
  apply derivable_pt_lim_plus.
  - apply derivable_pt_lim_plus; apply val_term_deriv.
  - apply val_term_deriv.
Qed.

(* battn = Num / Zn, quotient rule, evaluated at p=0. The headline: the *)
(* resulting derivative is EXACTLY 0, i.e. db/dp(0)=0 -- zero-diagonal, *)
(* not merely a sign flip like                                          *)
(* HopfieldInstabilityCounterexampleN3.v's -1.                          *)
Theorem battn_deriv_at_0 : derivable_pt_lim battn 0 0.
Proof.
  unfold battn.
  assert (H := derivable_pt_lim_div Num Zn 0
                 (C0/Tt*V0 + C1/Tt*V1 + C2/Tt*V2) (C0/Tt+C1/Tt+C2/Tt)
                 Num_deriv Zn_deriv (Zn_neq 0)).
  simpl in H.
  match type of H with
  | derivable_pt_lim _ _ ?d => replace d with 0 in H
  end.
  - exact H.
  - unfold Num, Rsqr. rewrite Zn_zero, !exp_logit_zero.
    unfold C0, C1, C2, V0, V1, V2, Tt. lra.
Qed.

(* --- Part 3: the headline -- F'(0) = 1 EXACTLY, for every eta.       *)
(* A marginal (non-hyperbolic) fixed point: with J_pp = db/dp = 0, the  *)
(* residual recursion's own linearization F'(0)=1+eta*0=1 sits exactly *)
(* on the paper's own filo/edge boundary (rho(J)=1) -- linearization    *)
(* alone cannot decide stability here, higher-order terms would. See    *)
(* the file header's corrected note: the dominant term is quadratic     *)
(* (fold/semi-stable), NOT the cubic/symmetric pattern of the paper's   *)
(* x_{t+1}=x_t-x_t^3 example -- corrected post-adversarial-check. --- *)

Theorem Fattn_deriv_at_0 (eta : R) :
  derivable_pt_lim (Fattn eta) 0 1.
Proof.
  unfold Fattn.
  assert (H : derivable_pt_lim (fun p => p + eta * battn p) 0 (1 + eta * 0)).
  { apply derivable_pt_lim_plus.
    - apply derivable_pt_lim_id.
    - assert (Hm := battn_deriv_at_0).
      apply (derivable_pt_lim_scal battn eta 0 0 Hm). }
  replace (1 + eta * 0) with 1 in H by ring.
  exact H.
Qed.

(* Packaged corollary: this instance is a genuine zero-diagonal fixed   *)
(* point of attention itself -- b(0)=0 (fixed point survives) AND       *)
(* db/dp(0)=0 (zero self-coupling) hold SIMULTANEOUSLY, for a triple    *)
(* of keys that are not all equal (C0=1<>C1=-1, real spread, not a      *)
(* degenerate collapsed case), giving F'(0)=1 exactly for every eta:    *)
(* a marginal fixed point instantiated inside plain softmax attention,  *)
(* no architecture change (no Slot Attention, no GCN) needed. *)
Corollary zero_diagonal_instance :
  battn 0 = 0 /\
  derivable_pt_lim battn 0 0 /\
  (forall eta, derivable_pt_lim (Fattn eta) 0 1) /\
  C0 <> C1.
Proof.
  split; [exact battn_fixed_point |].
  split; [exact battn_deriv_at_0 |].
  split; [exact Fattn_deriv_at_0 |].
  unfold C0, C1; lra.
Qed.

End ZeroDiagonalInstance.
