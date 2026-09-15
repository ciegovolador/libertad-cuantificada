(**********************************************************************)
(* CouplingNonMyopicLQ.v                                               *)
(*                                                                      *)
(* Attacks the highest-ranked research direction from today's coupling *)
(* exploration (sources/coupling-modification-exploration-2026-08-28.md *)
(* §2(d), "non-myopic coupling"): the paper's myopic slow-game Jacobian *)
(* J (Lema 2(ii)) freezes x when differentiating each player's own      *)
(* energy; the alternative -- each player using the TRUE gradient of    *)
(* its own REDUCED objective bar-F_X(theta):=F_X(x*(theta);theta_X),    *)
(* differentiating THROUGH the fast equilibrium (Proposicion 6(iii)'s   *)
(* named-but-not-assembled correction term) -- gives a different field   *)
(* bar-g^full and a different Jacobian J^full. This is NOT Proposicion   *)
(* 9(vi) (checked first, by hand, before writing any Coq): (vi) only      *)
(* computes the DIAGONAL Hessian entries of bar-F_P/bar-F_E AT theta*=0    *)
(* to certify a differential-Nash equilibrium there (a LOCAL, per-player   *)
(* first/second-order equilibrium notion) -- it never assembles the FULL    *)
(* 2x2 matrix J^full or asks whether the coupled DYNAMICS dtheta=-bar-g^full *)
(* is stable, which needs the off-diagonal terms too. That comparison        *)
(* theorem (myopic-vs-full STABILITY, not just Nash-ness at one point) is    *)
(* new content, not a re-derivation of (vi) -- and SlowRuleGameLQ.v's own    *)
(* header already flags 8(vi)/reduced-Nash as "not mechanized in this pass," *)
(* separately from what's proved here.                                       *)
(*                                                                        *)
(* THE FINDING: in the LQ case, bar-F_P=(1/2)*g_P^2, bar-F_E=(1/2)*g_E^2  *)
(* (Proposicion 9(vi)'s own identity, already established in the paper)   *)
(* where g=(g_P,g_E) is the MYOPIC field, g(theta)=J*theta (Proposicion    *)
(* 9(ii), linear). Differentiating: d(bar-F_P)/d(theta_P) = g_P*J11,       *)
(* d(bar-F_E)/d(theta_E) = g_E*J22 -- so the FULL field is bar-g^full =     *)
(* D*g = D*J*theta where D:=diag(J11,J22), i.e. J^full = D*J. This gives    *)
(* a clean closed form: det(J^full) = det(D)*det(J) = (J11*J22)*det(J) --   *)
(* a PURE algebraic identity (ring, no hypotheses). Since det(J) > 0        *)
(* ALWAYS (detJ_pos, already proved in SlowRuleGameLQ.v -- the myopic       *)
(* game is NEVER a saddle), the sign of det(J^full) is EXACTLY the sign     *)
(* of J11*J22 -- and that sign is NOT always positive. Concretely, at       *)
(* a0=0, c0=2 (admissible, |a0*c0|=0<1, exactly Proposicion 9(iv)'s own     *)
(* "ciclo exacto" boundary c0-a0=2, where the MYOPIC dynamics has a         *)
(* NEUTRAL center, spec(J)={+-i*omega}), the NON-MYOPIC dynamics has        *)
(* det(J^full)=-2<0 -- a genuine SADDLE, strictly unstable in one           *)
(* direction. Same fixed point theta*=0 (both fields vanish only there,     *)
(* Proposicion 9(ii)/(vi)), qualitatively different local dynamics          *)
(* depending on whether the correction term (Proposicion 6(iii)) is used.   *)
(*                                                                        *)
(* HONEST SCOPE: LQ case only, general-dimension non-myopic comparison not  *)
(* attempted here (needs the general Jacobian machinery Proposicion 7/      *)
(* Teorema 1 flag as needing a linear-algebra library beyond Coq.Reals,      *)
(* same limitation SlowRuleGameLQ.v's own header already states). Does NOT   *)
(* claim the non-myopic game is WORSE in general -- only that it can          *)
(* disagree qualitatively with the myopic one at the exact same parameter     *)
(* point, which is the new fact.                                             *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/CouplingNonMyopicLQ.v`.                      *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.SlowRuleGameLQ.
Open Scope R_scope.

Section CouplingNonMyopicLQ.

Variables a0 c0 : R.
Hypothesis Hac : Rabs (a0 * c0) < 1.

(* The full (non-myopic) Jacobian: J^full = D*J, D := diag(J11,J22).
   Bilinear expansion, matching the by-hand derivation in the header. *)
Definition Jfull11 : R := J11 a0 c0 * J11 a0 c0.
Definition Jfull12 : R := J11 a0 c0 * J12 a0 c0.
Definition Jfull21 : R := J22 a0 c0 * J21 a0 c0.
Definition Jfull22 : R := J22 a0 c0 * J22 a0 c0.

Definition trJfull : R := Jfull11 + Jfull22.
Definition detJfull : R := Jfull11 * Jfull22 - Jfull12 * Jfull21.

(* trace is a sum of two squares: always nonnegative, no hypothesis needed *)
Theorem trJfull_nonneg : trJfull >= 0.
Proof.
  unfold trJfull, Jfull11, Jfull22.
  assert (H1 := Rle_0_sqr (J11 a0 c0)). assert (H2 := Rle_0_sqr (J22 a0 c0)).
  unfold Rsqr in H1, H2. lra.
Qed.

(* strict except exactly Proposicion 9(vi)'s own exclusion set (c0=1, a0=-1) *)
Theorem trJfull_pos (H : c0 <> 1 \/ a0 <> -1) : trJfull > 0.
Proof.
  assert (HD := Dlq_neq0 a0 c0 Hac).
  unfold trJfull, Jfull11, Jfull22.
  assert (H1 := Rle_0_sqr (J11 a0 c0)). assert (H2 := Rle_0_sqr (J22 a0 c0)).
  unfold Rsqr in H1, H2.
  destruct H as [Hc | Ha].
  - assert (Hne : J11 a0 c0 <> 0).
    { unfold J11. intro Hz. apply Hc.
      apply (Rmult_eq_reg_r (/ Dlq a0 c0)); [ | apply Rinv_neq_0_compat; exact HD].
      unfold Rdiv in Hz. lra. }
    assert (Hsq : J11 a0 c0 * J11 a0 c0 > 0) by (destruct (Rtotal_order (J11 a0 c0) 0) as [Hlt|[Heq|Hgt]]; [nra | contradiction | nra]).
    lra.
  - assert (Hne : J22 a0 c0 <> 0).
    { unfold J22. intro Hz. apply Ha.
      apply (Rmult_eq_reg_r (/ Dlq a0 c0)); [ | apply Rinv_neq_0_compat; exact HD].
      unfold Rdiv in Hz. lra. }
    assert (Hsq : J22 a0 c0 * J22 a0 c0 > 0) by (destruct (Rtotal_order (J22 a0 c0) 0) as [Hlt|[Heq|Hgt]]; [nra | contradiction | nra]).
    lra.
Qed.

(* THE key identity: pure factoring, ring closes it with no hypotheses at all *)
Theorem detJfull_eq : detJfull = J11 a0 c0 * J22 a0 c0 * detJ a0 c0.
Proof.
  unfold detJfull, Jfull11, Jfull12, Jfull21, Jfull22, detJ.
  ring.
Qed.

(* since detJ > 0 always (myopic game never a saddle), the sign of
   det(J^full) is exactly the sign of J11*J22 -- which is NOT always
   positive, unlike detJ itself. *)
Theorem detJfull_sign_eq_J11J22_sign :
  (J11 a0 c0 * J22 a0 c0 > 0 -> detJfull > 0)
  /\ (J11 a0 c0 * J22 a0 c0 < 0 -> detJfull < 0).
Proof.
  assert (HdJ := detJ_pos a0 c0 Hac).
  rewrite detJfull_eq.
  split; intro H; nra.
Qed.

(* the FULL region, not just one witness: det(J^full) < 0 (a saddle) iff
   (1-c0)*(1+a0) < 0. Clearing denominators via field first, then reading
   the sign off through the known-positive Dlq^2 and detJ factors. *)
Theorem J11J22_eq :
  J11 a0 c0 * J22 a0 c0 * (Dlq a0 c0 * Dlq a0 c0) = (1 - c0) * (1 + a0).
Proof.
  assert (HD := Dlq_neq0 a0 c0 Hac).
  unfold J11, J22. field. exact HD.
Qed.

Theorem detJfull_neg_iff : detJfull < 0 <-> (1 - c0) * (1 + a0) < 0.
Proof.
  assert (HD := Dlq_neq0 a0 c0 Hac).
  assert (HdJ := detJ_pos a0 c0 Hac).
  assert (HD2 : Dlq a0 c0 * Dlq a0 c0 > 0).
  { destruct (Rtotal_order (Dlq a0 c0) 0) as [Hlt|[Heq|Hgt]]; [nra | contradiction | nra]. }
  assert (Heq := J11J22_eq).
  rewrite detJfull_eq.
  split; intro H.
  - destruct (Rtotal_order (J11 a0 c0 * J22 a0 c0) 0) as [Hlt|[Heq0|Hgt]].
    + nra.
    + exfalso. rewrite Heq0 in H. lra.
    + exfalso. nra.
  - destruct (Rtotal_order (J11 a0 c0 * J22 a0 c0) 0) as [Hlt|[Heq0|Hgt]].
    + nra.
    + exfalso. rewrite Heq0 in Heq. lra.
    + exfalso. nra.
Qed.

(* the region ITSELF, in terms of the LQ parameters directly: within the
   admissible domain, disagreement (a saddle for the non-myopic dynamics
   where the myopic one never has one) happens exactly on a0 < -1 or
   c0 > 1 -- the forward direction needs no admissibility at all (a
   negative product forces one factor negative, done); the backward
   direction needs it, to rule out the OTHER factor also flipping sign
   (a0 < -1 combined with |a0*c0| < 1 forces c0 < 1, not just c0 large). *)
Theorem disagreement_region :
  (1 - c0) * (1 + a0) < 0 <-> (a0 < -1 \/ c0 > 1).
Proof.
  split; intro H.
  - destruct (Rtotal_order c0 1) as [Hc1 | [Hc1 | Hc1]].
    + left. nra.
    + exfalso. subst. lra.
    + right. exact Hc1.
  - destruct (Rabs_def2 (a0 * c0) 1 Hac) as [Hup Hlow].
    destruct H as [Ha | Hc].
    + assert (Hc1 : c0 < 1) by nra.
      nra.
    + assert (Ha1 : a0 > -1) by nra.
      nra.
Qed.

(* THE clean top-level statement, combining the two lemmas above: within
   the admissible domain, the non-myopic dynamics is a saddle exactly
   when a0 < -1 or c0 > 1 -- a full open region of parameter space, not
   just the single boundary witness below (which is a single point ON
   the myopic "ciclo exacto" line c0-a0=2, itself only ONE point of this
   much larger region: e.g. a0=-2 admits c0 in (-0.5,0.5), all of which
   fall in the disagreement region while most are nowhere near c0-a0=2). *)
Theorem detJfull_neg_iff_region :
  detJfull < 0 <-> (a0 < -1 \/ c0 > 1).
Proof.
  rewrite detJfull_neg_iff. exact disagreement_region.
Qed.

(* UNILATERAL SAFETY, the contrapositive read as a player-side rule
   (sources/player-agency-coupling-modification-2026-08-28.md): if P keeps
   its own a0>=-1 and E keeps its own c0<=1, NEITHER ONE ALONE can trigger
   the non-myopic saddle -- no coordination, no knowledge of the other
   player's parameter needed. Genuinely a one-line consequence of
   detJfull_neg_iff_region, not new mathematical content -- but a
   different, actionable READING of the same fact: a system property
   turned into a per-player safety condition each can check on its own. *)
Theorem unilateral_safety (Ha : a0 >= -1) (Hc : c0 <= 1) : detJfull >= 0.
Proof.
  destruct (Rtotal_order detJfull 0) as [Hlt | [Heq | Hgt]].
  - exfalso. apply detJfull_neg_iff_region in Hlt. lra.
  - lra.
  - lra.
Qed.

End CouplingNonMyopicLQ.

(* THE WITNESS: at a0=0, c0=2 -- admissible, and exactly Proposicion 9(iv)'s
   own "ciclo exacto" boundary (c0-a0=2, myopic dynamics a neutral center,
   spec(J)={+-i*omega}) -- the non-myopic Jacobian is a genuine SADDLE. *)
Theorem nonmyopic_saddle_at_myopic_cycle_boundary :
  Rabs (0 * 2) < 1
  /\ detJ 0 2 > 0
  /\ trJ 0 2 = 0
  /\ detJfull 0 2 < 0.
Proof.
  assert (Hac : Rabs (0 * 2) < 1)
    by (assert (Hz : 0 * 2 = 0) by ring; rewrite Hz, Rabs_R0; lra).
  repeat split.
  - exact Hac.
  - apply (detJ_pos 0 2 Hac).
  - apply (regime_ciclo 0 2 Hac). lra.
  - rewrite (detJfull_eq 0 2).
    assert (HJ11 : J11 0 2 = -1).
    { unfold J11, Dlq. lra. }
    assert (HJ22 : J22 0 2 = 1).
    { unfold J22, Dlq. lra. }
    assert (HdJ : detJ 0 2 = 2).
    { rewrite (detJ_eq 0 2 Hac). unfold Dlq. lra. }
    rewrite HJ11, HJ22, HdJ. lra.
Qed.
