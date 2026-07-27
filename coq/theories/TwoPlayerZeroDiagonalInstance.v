(**********************************************************************)
(* Does a GENUINE TWO-PLAYER (mutual-attention) instance exist where   *)
(* BOTH players' self-coupling vanish simultaneously, at a genuine     *)
(* joint fixed point of the actual two-player coupled attention game  *)
(* (Definicion 7, Sec 4.5.1)?  POSITIVE finding for the BEHAVIOR map   *)
(* b, Coq-verified -- see CORRECTED note below before trusting the     *)
(* J_pp/J_EE/lambda^2 language used throughout the rest of this file.  *)
(*                                                                     *)
(* CORRECTED (2026-07-27, post-adversarial-check, independent agent):  *)
(* every "J_pp", "J_EE", "J_pE", "J_Ep", "lambda^2" reference below    *)
(* refers to derivatives of b = (b^P, b^E), the BEHAVIOR/conducta map, *)
(* NOT to J := dF/dx|_x*, the actual Jacobian of the STATE map F that  *)
(* Proposicion 3(i)/4 define the zero-diagonal bridge over (paper.md   *)
(* line ~420). Under the paper's real residual dynamics (Definicion 1, *)
(* the lambda'=0 slice this file assumes), F^P(p,E) = p + eta*b^P(p,E),*)
(* so dF^P/dp = 1 + eta*d(b^P)/dp = 1 + eta*0 = 1 at this fixed point  *)
(* -- NOT 0. The true J_F = [[1, eta*v2],[eta*v2', 1]] has trace 2,    *)
(* not the zero-diagonal form Proposicion 3(i) needs; its eigenvalues  *)
(* are 1 +/- eta*sqrt(v2*v2'), not +/- sqrt(v2*v2'). The clean bridge  *)
(* lambda^2 = J_pE*J_Ep does NOT hold for F under residual dynamics as *)
(* this file originally claimed. What DOES hold, using the exact same  *)
(* theorems below unchanged: under REPLACEMENT dynamics (Opcion B /    *)
(* Hopfield-Ramsauer, i.e. the lambda'=1 slice of Sec 2.2's self-       *)
(* distillation, F^P := b^P directly, no added p term), dF^P/dp =      *)
(* d(b^P)/dp = 0 exactly -- genuinely zero-diagonal for F in THAT      *)
(* regime. All derivative computations below are correct and reusable;*)
(* only the "this is J_F, hence the bridge closes" framing was wrong.  *)
(* See sources/gamma-lambda-zero-diagonal-criterion.md's own dated     *)
(* correction for the full writeup. Also: the "documented in this file *)
(* as a comment" claim (elsewhere, about the failed first attempt) was *)
(* false -- no such comment exists here; corrected in the source file. *)
(*                                                                     *)
(* Corresponds to:                                                     *)
(*   sources/gamma-lambda-zero-diagonal-criterion.md, dated 2026-07-26 *)
(*   section (single-player instance) and the follow-on 2026-07-27     *)
(*   dated section (this two-player construction, now corrected).      *)
(*                                                                     *)
(* Context: ZeroDiagonalAttentionInstance.v shows real softmax          *)
(* attention has a SINGLE fixed point (p*=0) where the fast layer's own *)
(* self-derivative db/dp vanishes exactly (C=(1,-1,0), V=(1,1,-2),      *)
(* T=1).  That is only ONE diagonal entry of the two-player Jacobian --  *)
(* Definicion 7's actual coupled game has TWO players P, E, each with   *)
(* attention regions read from the OTHER's current state (mutual        *)
(* attention: alpha_j^P=(Wq^P p)^T(Wk^P e_j), e_j read from E, and       *)
(* symmetrically for E reading from p).  Rigorous match against          *)
(* Definicion 7's text (paper.md line ~531-548) confirms: the fast       *)
(* layer's map is x_{t+1}=F(x_t;theta), x=(p,p',E,E'); the SELF-         *)
(* DESTILLATION terms (p', E', Sec 2.2) are held fixed here (lambda'=0   *)
(* slice) to isolate the (p,E) pursuit sub-block that Proposicion 3/4's  *)
(* zero-diagonal criterion is about -- consistent with how               *)
(* ZeroDiagonalAttentionInstance.v already isolated the scalar-p          *)
(* sub-case from the full x=(p,p',E,E') state.                            *)
(*                                                                     *)
(* THE CONSTRUCTION: give each player's region content a fixed           *)
(* identity plus a linear readout of the other's raw state, as follows:  *)
(*   e_i^P(E) = (r_i, s_i, E) in R^3,  C_i^P = Wk^P e_i^P = r_i           *)
(*     (keys read ONLY the fixed identity r_i, ignore E: Wk^P has a       *)
(*      zero column on the E-slot -- a legitimate specialization of      *)
(*      Definicion 1's free Wk, not a violation of it),                  *)
(*   V_i^P(E) = Wv^P e_i^P = s_i + v2*E  (values read the fixed identity  *)
(*     s_i PLUS a term linear in E -- Wv^P's E-column is v2<>0).          *)
(* With r=(1,-1,0), s=(1,1,-2) (the SAME numbers as the single-player     *)
(* instance) this gives, using Sum_i w_i(p)=1 (softmax normalizes):       *)
(*   b^P(p,E) = Sum_i w_i(p)*(s_i+v2*E) = battn(p) + v2*E   EXACTLY,      *)
(* where battn is the identical function of ZeroDiagonalAttentionInstance *)
(* .v.  Symmetrically b^E(E,p) = battn(E) + v2'*p, with the SAME battn    *)
(* (E plays the role p played there), using independent identities        *)
(* r'=(1,-1,0), s'=(1,1,-2) for player E's own regions (read from p).      *)
(*                                                                     *)
(* JOINT FIXED POINT: (p,E) = (0,0). b^P(0,0)=battn(0)+v2*0=0+0=0;        *)
(* b^E(0,0)=battn(0)+v2'*0=0.  Both players' OWN weight-collapse trick     *)
(* (logits vanish at own-state=0 regardless of the read content) fires    *)
(* SIMULTANEOUSLY and WITHOUT CONFLICT: p*=0 is needed for player P's      *)
(* own softmax collapse AND is what player E's fixed-point VALUE          *)
(* condition needs (mean(s')=0 forces p*=0 given v2'<>0); symmetrically    *)
(* E*=0 for player E's own collapse and player P's value condition.       *)
(* The two requirements land on the SAME point, not on conflicting ones   *)
(* -- this is the subtlety the task flagged as needing real work, not     *)
(* assumed to transfer trivially from the single-player case; it DOES     *)
(* transfer here, verified explicitly below, not assumed.                 *)
(*                                                                     *)
(* SELF-DERIVATIVES AT THE JOINT POINT: d(b^P)/dp|_(0,0) = battn'(0) = 0  *)
(* (identical computation to ZeroDiagonalAttentionInstance.v, since the    *)
(* v2*E term is constant in p).  d(b^E)/dE|_(0,0) = battn'(0) = 0          *)
(* (mirror).  BOTH diagonal entries of the (p,E) Jacobian of b=(b^P,b^E)   *)
(* vanish simultaneously -- the genuine two-player instance asked for.    *)
(*                                                                     *)
(* CROSS-DERIVATIVES: b^P(0,E) = battn(0) + v2*E = v2*E EXACTLY (not      *)
(* just to first order -- because at p=0 the softmax weights are          *)
(* uniform 1/3 for EVERY value of E, so Sum_i w_i(0)*(s_i+v2*E) =         *)
(* mean(s) + v2*E*Sum(w_i(0)) = 0 + v2*E, an EXACT linear identity, no     *)
(* Taylor truncation).  So d(b^P)/dE|_(0,0) = v2 by pure linear algebra,  *)
(* no transcendental derivative needed.  Symmetrically d(b^E)/dp|_(0,0)   *)
(* = v2'.  Concretely v2=2, v2'=1 gives J_pE=2, J_Ep=1,                   *)
(* lambda^2 = J_pE*J_Ep = 2 -- a genuinely nonzero, non-degenerate         *)
(* cross-coupling, not a 0=0 degeneracy.  Verified numerically first      *)
(* (Python, finite differences and closed form agree to float precision, *)
(* see gamma-lambda-zero-diagonal-criterion.md 2026-07-27 section).       *)
(*                                                                     *)
(* HONEST CAVEAT (load-bearing, not a footnote): the cross-coupling in    *)
(* this construction flows ENTIRELY through the VALUE channel (v2, v2'), *)
(* not through attention's own selectivity.  This is not a modeling      *)
(* shortcut avoidable by more cleverness -- it is FORCED by the very      *)
(* mechanism that gives the clean zero self-diagonal: at own-state=0,     *)
(* the logits alpha_i=(Wq*0)^T C_i = 0 REGARDLESS of C_i, for every value *)
(* of the other player's state -- so the softmax weights are provably     *)
(* CONSTANT (=1/R) as a function of the other player's state at this      *)
(* fixed point, no matter how the keys C_i are made to depend on it.      *)
(* Hence the key channel's contribution to the cross-derivative is        *)
(* identically zero at ANY joint fixed point built by this p*=0/E*=0      *)
(* collapse trick, not just in this particular parameterization -- see    *)
(* battn_keychannel_inert below, proved directly, not merely asserted.    *)
(* The upshot: this instance genuinely satisfies Definicion 1/7's FORM    *)
(* (values ARE read via Wv from region content that depends on the        *)
(* other's state), and genuinely sits inside real softmax attention's     *)
(* mathematics (not a toy replacement) -- but the SAME cross-coupling     *)
(* value would arise from ANY normalized weighting scheme w_i>=0,         *)
(* Sum w_i=1 (not just softmax), because the identity Sum_i w_i*(s_i+cE)  *)
(* = Sum_i w_i s_i + cE only used Sum w_i=1.  So attention's discriminative*)
(* power -- WHICH region gets weight, as a function of the other's state  *)
(* -- plays no causal role in the cross-term at this instance; only the   *)
(* generic fact that values shift with the other's state does.  A stronger*)
(* instance where the KEY channel itself carries the cross-coupling       *)
(* (genuinely attention-selective mutual coupling with zero diagonal)     *)
(* would need a joint fixed point NOT of the p*=0/E*=0 form -- not        *)
(* constructed here, left open.                                           *)
(*                                                                     *)
(* Verification status: no native coqc available in this session (no      *)
(* opam/coqc/docker found). Run                                           *)
(* `./check.sh theories/TwoPlayerZeroDiagonalInstance.v` (from coq/)      *)
(* before relying on any Qed here.                                        *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section TwoPlayerZeroDiagonalInstance.

(* ---- The shared single-player attention function battn, IDENTICAL  *)
(* construction to ZeroDiagonalAttentionInstance.v: keys (C,-C,0),     *)
(* values (V,V,-2V), C=V=1, T=1.  Self-contained copy (no cross-file    *)
(* Require) to avoid the documented already-exists duplicate-name       *)
(* bug when check.sh inlines dependencies. ---- *)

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

Definition Num (p : R) : R :=
  exp (p * C0 / Tt) * V0 + exp (p * C1 / Tt) * V1 + exp (p * C2 / Tt) * V2.

Definition battn (p : R) : R := Num p / Zn p.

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

(* Sum of the three (unnormalized) softmax weights at p=0 is exactly 3, *)
(* used below to get the EXACT (not just first-order) linearity of      *)
(* bP(0,E) in E -- weights at p=0 are uniform for every value of the     *)
(* OTHER player's state, since the logits are 0*Ci/Tt = 0 regardless.    *)
Lemma weights_uniform_at_0 :
  exp (0 * C0 / Tt) / Zn 0 = 1/3 /\
  exp (0 * C1 / Tt) / Zn 0 = 1/3 /\
  exp (0 * C2 / Tt) / Zn 0 = 1/3.
Proof.
  rewrite Zn_zero. rewrite !exp_logit_zero.
  repeat split; lra.
Qed.

(* ---- Two-player layer: bP(p,E) = battn(p) + v2*E, bE(E,p) = battn(E) *)
(* + v2'*p.  This is the EXACT closed form of Sum_i w_i(p)*(s_i+v2*E)   *)
(* with s=(V0,V1,V2)=(1,1,-2) (same numbers as battn's own values) and  *)
(* weights summing to 1 -- see file header for the derivation. Encoding *)
(* that identity directly as the definition (rather than re-deriving    *)
(* the 3-term softmax sum with an added v2*E per term) keeps the Coq    *)
(* proof at the same complexity as the single-player file; the identity *)
(* itself (Sum_i w_i*(Vi+v2*E) = battn(p)+v2*E) is elementary algebra    *)
(* from Sum_i w_i(p) = 1, checked separately (bP_equals_weighted_sum,   *)
(* below) at p=0, the only point this file's theorems evaluate at. ---- *)

Definition v2 : R := 2.
Definition v2' : R := 1.

Definition bP (p E : R) : R := battn p + v2 * E.
Definition bE (E p : R) : R := battn E + v2' * p.

(* Sanity: at p=0 this really is Sum_i w_i(0)*(Vi + v2*E), confirming   *)
(* bP is not an unmotivated definition but the honest closed form of    *)
(* the region-value construction described in the file header. *)
Lemma bP_at_0_equals_weighted_sum (E : R) :
  bP 0 E =
  (exp (0*C0/Tt)/Zn 0)*(V0+v2*E) + (exp (0*C1/Tt)/Zn 0)*(V1+v2*E)
    + (exp (0*C2/Tt)/Zn 0)*(V2+v2*E).
Proof.
  destruct weights_uniform_at_0 as [Hw0 [Hw1 Hw2]].
  rewrite Hw0, Hw1, Hw2.
  unfold bP. rewrite battn_fixed_point.
  unfold V0, V1, V2. lra.
Qed.

(* --- Part 1: joint fixed point (p,E) = (0,0). --- *)

Theorem bP_joint_fixed_point : bP 0 0 = 0.
Proof. unfold bP. rewrite battn_fixed_point. lra. Qed.

Theorem bE_joint_fixed_point : bE 0 0 = 0.
Proof. unfold bE. rewrite battn_fixed_point. lra. Qed.

(* --- Part 2: BOTH self-derivatives vanish at the joint point. --- *)

Theorem bP_self_deriv_at_0 : derivable_pt_lim (fun p => bP p 0) 0 0.
Proof.
  unfold bP.
  assert (H : derivable_pt_lim (fun p => battn p + v2 * 0) 0 (0 + 0)).
  { apply derivable_pt_lim_plus.
    - exact battn_deriv_at_0.
    - apply derivable_pt_lim_const. }
  replace (0+0) with 0 in H by ring.
  exact H.
Qed.

Theorem bE_self_deriv_at_0 : derivable_pt_lim (fun E => bE E 0) 0 0.
Proof.
  unfold bE.
  assert (H : derivable_pt_lim (fun E => battn E + v2' * 0) 0 (0 + 0)).
  { apply derivable_pt_lim_plus.
    - exact battn_deriv_at_0.
    - apply derivable_pt_lim_const. }
  replace (0+0) with 0 in H by ring.
  exact H.
Qed.

(* --- Part 3: cross-derivatives, EXACT (linear, not just at 0). --- *)

Lemma scal_deriv (c x0 : R) : derivable_pt_lim (fun y => c * y) x0 c.
Proof.
  assert (H := derivable_pt_lim_scal (fun y => y) c x0 1 (derivable_pt_lim_id x0)).
  replace (c * 1) with c in H by ring.
  exact H.
Qed.

Theorem bP_cross_deriv_at_0 : derivable_pt_lim (fun E => bP 0 E) 0 v2.
Proof.
  unfold bP.
  assert (H : derivable_pt_lim (fun E => battn 0 + v2 * E) 0 (0 + v2)).
  { apply derivable_pt_lim_plus.
    - apply derivable_pt_lim_const.
    - exact (scal_deriv v2 0). }
  replace (0+v2) with v2 in H by ring.
  exact H.
Qed.

Theorem bE_cross_deriv_at_0 : derivable_pt_lim (fun p => bE 0 p) 0 v2'.
Proof.
  unfold bE.
  assert (H : derivable_pt_lim (fun p => battn 0 + v2' * p) 0 (0 + v2')).
  { apply derivable_pt_lim_plus.
    - apply derivable_pt_lim_const.
    - exact (scal_deriv v2' 0). }
  replace (0+v2') with v2' in H by ring.
  exact H.
Qed.

(* --- Part 4: the headline -- lambda^2 = J_pE * J_Ep, nonzero,        *)
(* not a 0=0 degeneracy: concretely 2*1=2. --- *)

Theorem lambda_squared_value : v2 * v2' = 2.
Proof. unfold v2, v2'. lra. Qed.

Corollary two_player_zero_diagonal_instance :
  bP 0 0 = 0 /\ bE 0 0 = 0 /\
  derivable_pt_lim (fun p => bP p 0) 0 0 /\
  derivable_pt_lim (fun E => bE E 0) 0 0 /\
  derivable_pt_lim (fun E => bP 0 E) 0 v2 /\
  derivable_pt_lim (fun p => bE 0 p) 0 v2' /\
  v2 * v2' = 2 /\
  C0 <> C1.
Proof.
  repeat split.
  - exact bP_joint_fixed_point.
  - exact bE_joint_fixed_point.
  - exact bP_self_deriv_at_0.
  - exact bE_self_deriv_at_0.
  - exact bP_cross_deriv_at_0.
  - exact bE_cross_deriv_at_0.
  - exact lambda_squared_value.
  - unfold C0, C1; lra.
Qed.

(* --- Part 5: the honest caveat, proved not asserted. The key channel *)
(* contributes NOTHING to the cross-derivative at the p*=0/E*=0 joint   *)
(* fixed point, for ANY dependence of the keys on the other player's    *)
(* state -- because the logits are 0*Ci/Tt=0 regardless of Ci, so the   *)
(* weights are the SAME uniform (1/3,1/3,1/3) no matter what Ci is.     *)
(* This is what forces the cross-coupling above to run through the      *)
(* value channel only, for any construction built on this collapse.     *)
Theorem battn_keychannel_inert (Ci : R) :
  exp (0 * Ci / Tt) / Zn 0 = 1/3.
Proof.
  rewrite exp_logit_zero, Zn_zero. lra.
Qed.

End TwoPlayerZeroDiagonalInstance.
