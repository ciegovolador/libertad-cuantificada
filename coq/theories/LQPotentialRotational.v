(**********************************************************************)
(* Instantiation of the potential/rotational split to the REAL LQ      *)
(* Jacobian entries (Proposición 8, paper.md L785, L803-805).          *)
(* Closes the Candidate B backbone (delta-rule H.12): at the exact      *)
(* Reina-Roja cycle the slow game is provably NOT a gradient (A != 0), *)
(* so "self-improvement = attention one floor up" breaks there.        *)
(*                                                                     *)
(* Prop 8 Jacobian:  J = (1/D) [[1-c0, a0-1],[1+c0, 1+a0]],            *)
(*   S_J symmetric, A = ((2+c0-a0)/(2D)) [[0,-1],[1,0]], so the        *)
(*   antisymmetric coefficient is  Aoff = (a0-c0-2)/(2D)  (= (J12-J21)/2). *)
(*   tr J = (2+a0-c0)/D;  admissible regime has D > 0.                  *)
(*                                                                     *)
(* Verification status: COMPILES CLEAN via jsCoq                       *)
(* (`check.sh theories/LQPotentialRotational.v`), 0 Admitted, 2026-07-23. *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.PotentialRotationalSplit.
Open Scope R_scope.

Section LQInstantiation.

Variables a0 c0 D : R.
Hypothesis HD : D > 0.

(* Prop 8 Jacobian entries (each carries the 1/D factor). *)
Definition J11 := (1 - c0) / D.
Definition J12 := (a0 - 1) / D.
Definition J21 := (1 + c0) / D.
Definition J22 := (1 + a0) / D.

(* Antisymmetric coefficient, trace, determinant; closed form (paper    *)
(* L803-805, det J = 2/D from Prop 8).                                   *)
Definition Aoff := (a0 - c0 - 2) / (2 * D).
Definition trJ  := (2 + a0 - c0) / D.
Definition detJ := 2 / D.

(* Aoff is exactly the antisymmetric part (J12 - J21)/2. *)
Lemma Aoff_eq : Aoff = (J12 - J21) / 2.
Proof. unfold Aoff, J12, J21. field. lra. Qed.

(* The discriminant of the LQ entries is tr^2 - 4 det (sanity: disc2 is  *)
(* the right object).  Here just recorded via the general disc2.         *)

(* Potential (A = 0), closed form: off-diagonals coincide iff a0-c0 = 2. *)
Lemma LQ_potential_iff : Aoff = 0 <-> a0 - c0 = 2.
Proof.
  unfold Aoff. split; intro H.
  - apply (Rmult_eq_compat_r (2 * D)) in H. rewrite Rmult_0_l in H.
    unfold Rdiv in H. rewrite Rmult_assoc, Rinv_l, Rmult_1_r in H by lra. lra.
  - assert (Hz : a0 - c0 - 2 = 0) by lra.
    rewrite Hz. unfold Rdiv. apply Rmult_0_l.
Qed.

(* THE CLOSURE: the exact Reina-Roja cycle (tr J = 0) forces A != 0.    *)
(* So the pure-rotational rule-game has no scalar potential -- the       *)
(* recursive "attention one floor up" reading (Candidate B) breaks here. *)
Theorem LQ_cycle_not_potential : trJ = 0 -> Aoff <> 0.
Proof.
  unfold trJ, Aoff. intro Htr.
  assert (Hac : a0 - c0 = -2).
  { apply (Rmult_eq_compat_r D) in Htr. rewrite Rmult_0_l in Htr.
    unfold Rdiv in Htr. rewrite Rmult_assoc, Rinv_l, Rmult_1_r in Htr by lra. lra. }
  assert (Hz : a0 - c0 - 2 = -4) by lra.
  rewrite Hz. apply Rlt_not_eq. unfold Rdiv.
  assert (Hinv : 0 < / (2 * D)) by (apply Rinv_0_lt_compat; lra).
  nra.
Qed.

(* Tie to the general theorem: complex eigenvalues (disc2 < 0) of the    *)
(* real LQ entries imply A != 0, via rotational_implies_asymmetric.      *)
Theorem LQ_rotational_not_potential :
  disc2 J11 J12 J21 J22 < 0 -> Aoff <> 0.
Proof.
  intro Hdisc.
  pose proof (rotational_implies_asymmetric J11 J12 J21 J22 Hdisc) as Hne.
  rewrite Aoff_eq. intro Hz.
  apply Hne.
  (* (J12 - J21)/2 = 0  ->  J12 = J21 *)
  apply (Rmult_eq_compat_r 2) in Hz. rewrite Rmult_0_l in Hz.
  unfold Rdiv in Hz. rewrite Rmult_assoc, Rinv_l, Rmult_1_r in Hz by lra.
  lra.
Qed.

(* NEW (2nd order): the rotation coefficient is RIGIDLY PINNED by the    *)
(* spectrum -- A is not a free parameter, it is fixed by tr and det.     *)
Lemma Aoff_tr_det : Aoff = trJ / 2 - detJ.
Proof. unfold Aoff, trJ, detJ. field. lra. Qed.

(* At the exact cycle the rotation magnitude EQUALS the determinant      *)
(* (which is ω², the squared cycle frequency, Prop 8(iv): ω=√(2/D)).     *)
Lemma cycle_Aoff_eq_neg_det : trJ = 0 -> Aoff = - detJ.
Proof. intro Htr. rewrite Aoff_tr_det, Htr. lra. Qed.

(* CONNECTIVE (ties the potential/rotational split to the Routh-Hurwitz  *)
(* stability trilemma): the potential regime (A=0) is always positive-   *)
(* stable -- tr J > 0 and det J > 0 -- hence a convergent node, never a  *)
(* cycle or escape.  "A gradient game always converges."  This joins the *)
(* free-energy Lyapunov thread to the Prop 8 regimes.                    *)
Lemma potential_implies_positive_stable :
  a0 - c0 = 2 -> trJ > 0 /\ detJ > 0.
Proof.
  intro H. unfold trJ, detJ.
  assert (Hinv : 0 < / D) by (apply Rinv_0_lt_compat; lra).
  assert (H4 : 2 + a0 - c0 = 4) by lra.
  split.
  - rewrite H4. unfold Rdiv. nra.
  - unfold Rdiv. nra.
Qed.

End LQInstantiation.
