(**********************************************************************)
(* N=3 attention: multiplicity of fixed points, and their stability    *)
(* classified WITHOUT needing the (transcendental) root location.      *)
(*                                                                     *)
(* Corresponds to: sources/umbral-rapido-lento-criterio-exacto-n2.md,   *)
(* section "N>=3: la alternancia ya no es conjetura" (2026-07-28).      *)
(*                                                                     *)
(* Context: HopfieldInstabilityCounterexampleN3.v already showed N=3    *)
(* CAN be locally stable (centered instance, single fixed point at      *)
(* p=0). This file is a DIFFERENT N=3 instance -- not centered, not     *)
(* single -- that exhibits genuine MULTIPLICITY: C=(-1,0,1),            *)
(* V=(-1,10,-1), T=1. Python verification (this session) found exactly  *)
(* two roots at p = +-arccosh(5) ~= +-2.2924, one stable, one           *)
(* unstable, alternating exactly as the general "consecutive simple     *)
(* zeros alternate" argument in the sources/ writeup predicts.          *)
(*                                                                     *)
(* What THIS file proves, and what it deliberately does NOT attempt:    *)
(*   PROVED: a general-p0 lemma -- at ANY root p0 of bN3 (i.e. any p0    *)
(*   with Num p0 = 0), the derivative bN3'(p0) equals Num'(p0)/Zn(p0)    *)
(*   exactly (the quotient-rule cross term vanishes because Num p0 = 0). *)
(*   Combined with Num'(p) = exp(-p) - exp(p), whose sign is exactly     *)
(*   -sign(p) (proved via exp_increasing, elementary), this classifies   *)
(*   the stability of ANY root purely from the SIGN of its location --  *)
(*   positive root => stable, negative root => unstable -- without ever *)
(*   computing arccosh(5) or needing its exact value.                    *)
(*   NOT ATTEMPTED: existence of the roots via Coq's IVT/continuity_pt.  *)
(*   No file in this codebase currently uses IVT_interv or continuity_pt *)
(*   machinery, so its availability/behavior in this project's jsCoq     *)
(*   package subset is unverified; attempting it here would risk an      *)
(*   open-ended debugging session against unknown library support,       *)
(*   rather than a bounded one. Existence instead rests on the already-  *)
(*   completed numerical check (Python, this session, roots confirmed to *)
(*   ~1e-17 precision) -- clearly labeled as numerical, not Coq, per     *)
(*   this project's own convention for exactly this kind of boundary     *)
(*   (see e.g. the "N general citado, no re-probado aqui" pattern used   *)
(*   throughout sources/kl-filter-sc.md and elsewhere).                  *)
(*                                                                     *)
(* Verification status: no native coqc available in this session; run   *)
(* `check.sh theories/AttentionFixedPointMultiplicityN3.v` before       *)
(* relying on any Qed.                                                  *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section N3Multiplicity.

Definition C0 : R := -1.
Definition C1 : R := 0.
Definition C2 : R := 1.

Definition V0 : R := -1.
Definition V1 : R := 10.
Definition V2 : R := -1.

Definition Tt : R := 1.

Lemma Tt_pos : Tt > 0.
Proof. unfold Tt; lra. Qed.

Lemma Tt_neq : Tt <> 0.
Proof. apply Rgt_not_eq, Tt_pos. Qed.

(* Softmax denominator, three explicit terms (matches                   *)
(* HopfieldInstabilityCounterexampleN3.v's self-contained style: no      *)
(* general sum_f_R0 machinery, no cross-file section-variable risk). *)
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

Definition bN3 (p : R) : R := Num p / Zn p.

(* --- Part 1: b(0) > 0, computed directly (no derivatives needed). --- *)

Lemma exp_logit_zero (Ci : R) : exp (0 * Ci / Tt) = 1.
Proof.
  replace (0 * Ci / Tt) with 0 by (field; exact Tt_neq).
  apply exp_0.
Qed.

Theorem bN3_at_0_positive : bN3 0 > 0.
Proof.
  unfold bN3, Num, Zn. rewrite !exp_logit_zero.
  unfold V0, V1, V2. lra.
Qed.

(* --- Part 2: derivative identities, general point p0 (not just 0). --- *)

(* Derivative of exp(p*Ci/T) at a GENERAL p0 (generalizes                *)
(* HopfieldInstabilityCounterexampleN3.v's exp_term_deriv, which was    *)
(* only at 0).                                                          *)
Lemma lin_deriv (c p0 : R) : derivable_pt_lim (fun p => p * c) p0 c.
Proof.
  assert (H : derivable_pt_lim (fun p => p * c) p0 (1 * c + p0 * 0)).
  { apply derivable_pt_lim_mult.
    - apply derivable_pt_lim_id.
    - apply derivable_pt_lim_const. }
  replace (1 * c + p0 * 0) with c in H by ring.
  exact H.
Qed.

Lemma logit_deriv (Ci p0 : R) :
  derivable_pt_lim (fun p => p * Ci / Tt) p0 (Ci / Tt).
Proof.
  pose proof (derivable_pt_lim_div (fun p => p * Ci) (fun _ => Tt) p0 Ci 0
                (lin_deriv Ci p0) (derivable_pt_lim_const Tt p0) Tt_neq) as H.
  simpl in H.
  match type of H with
  | derivable_pt_lim _ _ ?d => replace d with (Ci / Tt) in H
      by (unfold Rsqr; field; exact Tt_neq)
  end.
  exact H.
Qed.

Lemma exp_term_deriv (Ci p0 : R) :
  derivable_pt_lim (fun p => exp (p * Ci / Tt)) p0
    (Ci / Tt * exp (p0 * Ci / Tt)).
Proof.
  pose proof (derivable_pt_lim_comp (fun p => p * Ci / Tt) exp p0 (Ci / Tt)
                (exp (p0 * Ci / Tt)) (logit_deriv Ci p0)
                (derivable_pt_lim_exp (p0 * Ci / Tt))) as H.
  simpl in H.
  match type of H with
  | derivable_pt_lim _ _ ?d => replace d with (Ci / Tt * exp (p0 * Ci / Tt)) in H by ring
  end.
  exact H.
Qed.

Lemma val_term_deriv (Ci Vi p0 : R) :
  derivable_pt_lim (fun p => exp (p * Ci / Tt) * Vi) p0
    (Ci / Tt * exp (p0 * Ci / Tt) * Vi).
Proof.
  assert (Hm := derivable_pt_lim_mult (fun p => exp (p * Ci / Tt)) (fun _ => Vi) p0
                   (Ci / Tt * exp (p0 * Ci / Tt)) 0 (exp_term_deriv Ci p0)
                   (derivable_pt_lim_const Vi p0)).
  simpl in Hm.
  match type of Hm with
  | derivable_pt_lim _ _ ?d => replace d with (Ci / Tt * exp (p0 * Ci / Tt) * Vi) in Hm by ring
  end.
  exact Hm.
Qed.

Lemma Num_deriv (p0 : R) :
  derivable_pt_lim Num p0
    (C0/Tt * exp (p0*C0/Tt) * V0 + C1/Tt * exp (p0*C1/Tt) * V1
     + C2/Tt * exp (p0*C2/Tt) * V2).
Proof.
  unfold Num.
  apply derivable_pt_lim_plus.
  - apply derivable_pt_lim_plus; apply val_term_deriv.
  - apply val_term_deriv.
Qed.

Lemma Zn_deriv (p0 : R) :
  derivable_pt_lim Zn p0
    (C0/Tt * exp (p0*C0/Tt) + C1/Tt * exp (p0*C1/Tt) + C2/Tt * exp (p0*C2/Tt)).
Proof.
  unfold Zn.
  apply derivable_pt_lim_plus.
  - apply derivable_pt_lim_plus; apply exp_term_deriv.
  - apply exp_term_deriv.
Qed.

(* --- Part 3: THE KEY LEMMA -- at any root of Num, bN3' = Num'/Zn.      *)
(* The quotient-rule cross term Num*Zn' vanishes because Num p0 = 0.     *)
(* This is the general fact (true for ANY Num, Zn of this shape, not     *)
(* just this instance) that lets the stability classification below      *)
(* avoid ever needing the exact (transcendental) root location. --- *)

Theorem bN3_deriv_at_root (p0 : R) (Hroot : Num p0 = 0) :
  derivable_pt_lim bN3 p0 ((C0/Tt * exp (p0*C0/Tt) * V0 + C1/Tt * exp (p0*C1/Tt) * V1
                             + C2/Tt * exp (p0*C2/Tt) * V2) / Zn p0).
Proof.
  unfold bN3.
  assert (H := derivable_pt_lim_div Num Zn p0
                 (C0/Tt * exp (p0*C0/Tt) * V0 + C1/Tt * exp (p0*C1/Tt) * V1
                  + C2/Tt * exp (p0*C2/Tt) * V2)
                 (C0/Tt * exp (p0*C0/Tt) + C1/Tt * exp (p0*C1/Tt) + C2/Tt * exp (p0*C2/Tt))
                 (Num_deriv p0) (Zn_deriv p0) (Zn_neq p0)).
  simpl in H.
  match type of H with
  | derivable_pt_lim _ _ ?d =>
      replace d with
        ((C0/Tt * exp (p0*C0/Tt) * V0 + C1/Tt * exp (p0*C1/Tt) * V1
          + C2/Tt * exp (p0*C2/Tt) * V2) / Zn p0) in H
  end.
  - exact H.
  - unfold Rsqr. rewrite Hroot. field. split; [exact Tt_neq | exact (Zn_neq p0)].
Qed.

(* --- Part 4: Num'(p) simplifies (C0,C1,C2 = -1,0,1) to exp(-p)-exp(p), *)
(* whose sign is exactly -sign(p): this is what actually classifies      *)
(* stability, purely from the sign of the root's location. --- *)

Lemma Num_deriv_value (p0 : R) :
  C0/Tt * exp (p0*C0/Tt) * V0 + C1/Tt * exp (p0*C1/Tt) * V1
    + C2/Tt * exp (p0*C2/Tt) * V2
  = exp (- p0) - exp p0.
Proof.
  unfold C0, C1, C2, V0, V1, V2, Tt.
  replace (p0 * -1 / 1) with (- p0) by field.
  replace (p0 * 0 / 1) with 0 by field.
  replace (p0 * 1 / 1) with p0 by field.
  lra.
Qed.

Theorem Num_deriv_neg_for_positive_root (p0 : R) (Hpos : p0 > 0) :
  exp (- p0) - exp p0 < 0.
Proof.
  assert (H : exp (- p0) < exp p0).
  { apply exp_increasing. lra. }
  lra.
Qed.

Theorem Num_deriv_pos_for_negative_root (p0 : R) (Hneg : p0 < 0) :
  exp (- p0) - exp p0 > 0.
Proof.
  assert (H : exp p0 < exp (- p0)).
  { apply exp_increasing. lra. }
  lra.
Qed.

(* --- Part 5: THE HEADLINE -- stability classified purely by the sign   *)
(* of a root's location, no exact value needed. --- *)

Theorem positive_root_is_stable (p0 : R) (Hroot : Num p0 = 0) (Hpos : p0 > 0) :
  derivable_pt_lim bN3 p0 ((exp (- p0) - exp p0) / Zn p0)
  /\ (exp (- p0) - exp p0) / Zn p0 < 0.
Proof.
  split.
  - assert (H := bN3_deriv_at_root p0 Hroot).
    rewrite Num_deriv_value in H. exact H.
  - assert (Hn : exp (- p0) - exp p0 < 0) by (apply Num_deriv_neg_for_positive_root; exact Hpos).
    assert (Hinv : / Zn p0 > 0) by (apply Rinv_0_lt_compat; exact (Zn_pos p0)).
    unfold Rdiv. nra.
Qed.

Theorem negative_root_is_unstable (p0 : R) (Hroot : Num p0 = 0) (Hneg : p0 < 0) :
  derivable_pt_lim bN3 p0 ((exp (- p0) - exp p0) / Zn p0)
  /\ (exp (- p0) - exp p0) / Zn p0 > 0.
Proof.
  split.
  - assert (H := bN3_deriv_at_root p0 Hroot).
    rewrite Num_deriv_value in H. exact H.
  - assert (Hp : exp (- p0) - exp p0 > 0) by (apply Num_deriv_pos_for_negative_root; exact Hneg).
    assert (Hinv : / Zn p0 > 0) by (apply Rinv_0_lt_compat; exact (Zn_pos p0)).
    unfold Rdiv. nra.
Qed.

End N3Multiplicity.
