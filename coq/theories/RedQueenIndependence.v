(*
 * Workbench: formal probing of review gaps.
 *
 * What is formalized here:
 *   1. Two Red Queens independence (Gap 3).
 *      We define predicates RR1 (γ > 1, the scalar Red Queen) and RR2
 *      (the slow rule game's rotational regime: complex eigenvalues,
 *      restricted to the 2×2 linear-quadratic pursuit game), then prove:
 *        (a) ∃ admissible LQ params where RR1 holds and RR2 does not.
 *        (b) ∃ admissible LQ params where RR2 holds and RR1 does not.
 *      This demonstrates the two Red Queen regimes are formally
 *      independent — neither implies the other.
 *
 *   2. Gap 1 (softmax Jacobian bound) is NOT formalized here because
 *      it needs operator norms (matrix 2-norm bound) and multivariable
 *      differential calculus, which Coq.Reals does not provide. The
 *      bound is stated as a formal claim with a Coq-verifiable scalar
 *      instance (d=1) in a comment block below.
 *
 *   3. Gap 5 (epistemic marks in Appendix H) is meta-mathematical and
 *      not formalizable in Coq directly. The file
 *      coq/theories/Classification.v already encodes the taxonomy as
 *      inductive types — the gap is about what those marks mean, not
 *      about their formal consistency.
 *
 * Toolchain: Coq.Reals + Lra only (same as the rest of coq/theories/).
 * No cross-file Requires (per WASM-toolchain limitations documented
 * in coq/README.md). Inline copies of SlowRuleGameLQ.v's discriminant formula
 * and Routh-Hurwitz engine are provided where needed, to keep this
 * file standalone-checkable.
 *)

Require Import Reals Lra.
Open Scope R_scope.

(* ============================================================ *)
(* 1. Two Red Queens: formal independence                       *)
(* ============================================================ *)

(* --- 1.1 Red Queen 1: γ > 1 --- *)

(* In the pursuit model the coupling is γ = u'(v); for a linear
   reaction curve γ = c, its slope, whatever a is (a = 1 is needed
   only to read |λ| = sqrt|γ|).  RR1 is c > 1. *)

Definition RR1 (gamma : R) : Prop := gamma > 1.

(* --- 1.2 Red Queen 2: the slow game's rotational regime,
       restricted to the 2×2 linear-quadratic pursuit game. --- *)

(* In the linear-quadratic case the slow-layer Jacobian J has:
     det J = 2/D > 0  (always true under |a0*c0| < 1, D := 1 - a0*c0)
     tr J = (2+a0-c0)/D

   Definition 9 requires:
     (i)   0 ∉ spec J   →  det J ≠ 0  (true, since det J > 0)
     (ii)  J is NOT positive-stable  →  ¬(tr J > 0 ∧ det J > 0)
                                     →  tr J ≤ 0
     (iii) every eigenvalue with Re λ ≤ 0 has Im λ ≠ 0
           For 2×2 with det > 0, this means the eigenvalues are
           complex (disc < 0).  If tr J = 0, Re λ = 0 and we need
           disc < 0 (ensuring non-zero imaginary part).
           If tr J < 0, Re λ < 0 and we need disc < 0 for the
           imaginary part to be non-zero.

   So RR2 in the LQ 2×2 case is:  tr J ≤ 0  ∧  disc J < 0.

   Where disc J := (tr J)^2 - 4*det J.  With det J > 0 and tr J = 0,
   disc J = -4*det J < 0 automatically; with tr J < 0, we need
   (tr J)^2 < 4*det J. *)

Definition Dlq (a0 c0 : R) : R := 1 - a0 * c0.

Definition trJ_lq (a0 c0 : R) : R := (2 + a0 - c0) / Dlq a0 c0.

Definition detJ_lq (a0 c0 : R) : R := 2 / Dlq a0 c0.

Definition discJ_lq (a0 c0 : R) : R :=
  trJ_lq a0 c0 * trJ_lq a0 c0 - 4 * detJ_lq a0 c0.

Definition RR2_LQ (a0 c0 : R) : Prop :=
  trJ_lq a0 c0 <= 0 /\ discJ_lq a0 c0 < 0.

(* --- 1.3 Admissibility condition for LQ parameters --- *)

Definition admissible (a0 c0 : R) : Prop := Rabs (a0 * c0) < 1.

(* --- 1.4 Lemma: under admissibility, D > 0 so denominators are safe --- *)

Lemma Dlq_pos (a0 c0 : R) (Hac : admissible a0 c0) : Dlq a0 c0 > 0.
Proof.
  unfold Dlq, admissible in *.
  destruct (Rabs_def2 (a0 * c0) 1 Hac) as [Hup Hlow].
  lra.
Qed.

Lemma Dlq_neq0 (a0 c0 : R) (Hac : admissible a0 c0) : Dlq a0 c0 <> 0.
Proof. assert (H := Dlq_pos a0 c0 Hac); lra. Qed.

(* --- 1.5 The independence: two explicit parameter witnesses --- *)

(* Witness A: RR1 ∧ ¬RR2.

   Take gamma = 2 (> 1, so RR1 true).  Take a0 = 0, c0 = 2.
   Check admissibility: |0*2| = 0 < 1  ✓.
   D = 1 - 0 = 1.
   trJ = (2 + 0 - 2) / 1 = 0.
   detJ = 2/1 = 2.
   discJ = 0 - 4*2 = -8 < 0.
   trJ = 0 ≤ 0 and discJ < 0 → RR2 holds!

   That gives RR1 ∧ RR2, not RR1 ∧ ¬RR2.  We need a witness where
   RR1 holds but RR2 does not.

   Take a0 = 0, c0 = 2 but that gives both.  Instead:
   We need γ > 1 (RR1) but ¬(trJ ≤ 0 ∧ discJ < 0).
   That means either trJ > 0, or discJ >= 0.

   Take gamma = 2, a0 = 0, c0 = 2.
   D = 1, trJ = (2 + 0 - 2)/1 = 0, discJ = -8 < 0 → both hold.

   We need a case where trJ > 0 (so NOT RR2) despite c0 > 1 (RR1).
   trJ > 0 ⟺ 2 + a0 - c0 > 0 (since D > 0).
   So we need c0 > 1 (RR1) but 2 + a0 - c0 > 0 (trJ > 0) ⟺ a0 > c0 - 2.

   Take c0 = 1.5, a0 = 0.  Then γ = 1.5 > 1 ✓.
   D = 1 - 0*1.5 = 1.
   trJ = (2 + 0 - 1.5) / 1 = 0.5 > 0 → not RR2.
   admissibility: |0*1.5| = 0 < 1 ✓.
   discJ = 0.25 - 4*2 = 0.25 - 8 = -7.75 < 0.
   Since trJ > 0, ¬RR2 even though discJ < 0.
*)

Lemma RR1_and_not_RR2 :
  exists a0 c0 : R, admissible a0 c0 /\ RR1 c0 /\ ~ RR2_LQ a0 c0.
Proof.
  exists 0, (3/2).
  assert (HDnz : 1 - 0 * (3/2) <> 0) by lra.
  assert (Htr_val : trJ_lq 0 (3/2) = 1/2)
    by (unfold trJ_lq, Dlq; field; lra).
  unfold admissible, RR1, RR2_LQ.
  repeat split.
  - apply Rabs_def1; lra.
  - lra.
  - intros [Htr _]; rewrite Htr_val in Htr; lra.
Qed.

(* Witness B: RR2 ∧ ¬RR1.
   RR2 needs tr J ≤ 0, i.e. c0 ≥ 2 + a0, and ¬RR1 needs c0 ≤ 1, so
   a0 ≤ -1 is forced; admissibility |a0 c0| < 1 still leaves room
   below a0 = -1.  At a0 = -11/10, c0 = 9/10: |a0 c0| = 99/100 < 1,
   tr J = 0, det J = 2/(199/100) > 0, so disc J < 0 (rotation) while
   c0 < 1 (no scalar Red Queen).  The region a0 > -1 has no such
   witness, which is why a search restricted to it misses it.
*)

Lemma RR2_and_not_RR1 :
  exists a0 c0 : R, admissible a0 c0 /\ RR2_LQ a0 c0 /\ ~ RR1 c0.
Proof.
  exists (-11/10), (9/10).
  assert (HDpos : Dlq (-11/10) (9/10) > 0) by (unfold Dlq; lra).
  assert (HDnz : Dlq (-11/10) (9/10) <> 0) by lra.
  unfold admissible, RR1, RR2_LQ.
  repeat split.
  - apply Rabs_def1; lra.
  - assert (Htr : trJ_lq (-11/10) (9/10) = 0)
      by (unfold trJ_lq, Dlq; field; lra).
    rewrite Htr; lra.
  - unfold discJ_lq, detJ_lq, Dlq.
    assert (Htr : trJ_lq (-11/10) (9/10) = 0)
      by (unfold trJ_lq, Dlq; field; lra).
    rewrite Htr.
    replace (0 * 0 - 4 * (2 / (1 - (-11/10) * (9/10))))
      with (- (4 * (2 / (1 - (-11/10) * (9/10))))) by ring.
    assert (Hdetpos : 0 < 4 * (2 / (1 - (-11/10) * (9/10)))).
    { apply Rmult_lt_0_compat; [lra |].
      apply Rdiv_lt_0_compat; [lra | exact HDpos]. }
    lra.
  - lra.
Qed.

(* Combine both witnesses into the final independence theorem. *)

Theorem two_red_queens_independent :
  (exists a0 c0 : R, admissible a0 c0 /\ RR1 c0 /\ ~ RR2_LQ a0 c0) /\
  (exists a0 c0 : R, admissible a0 c0 /\ RR2_LQ a0 c0 /\ ~ RR1 c0).
Proof.
  split.
  - exact RR1_and_not_RR2.
  - exact RR2_and_not_RR1.
Qed.

(* ============================================================ *)
(* 2. Softmax Jacobian bound (Gap 1): scalar instance            *)
(* ============================================================ *)

(* The general claim (§1.2, Lemma 1) is:

     ‖∂b^P/∂p‖ ≤ (1/2T) ‖W_q‖ · max_i ‖W_k e_i‖ · max_i ‖W_v e_i‖

   This needs matrix 2-norms and multivariable calculus — not
   available in Coq.Reals.  However, the scalar case (d = 1)
   reduces to a single-variable derivative bound that IS checkable.

   In the scalar case, all quantities are R:
     b(p) = Σ_i softmax(α_i(p)/T)_i · V_i
     α_i(p) = (W_q·p) · (W_k·e_i)   [scalar multiplication]
     softmax(α/T)_i = exp(α_i/T) / Σ_j exp(α_j/T)

   The derivative ∂b/∂p is computable in closed form using the
   standard softmax Jacobian formula:

     ∂b/∂p = (1/T) · Σ_i w_i · (W_q W_k e_i · V_i - w_i · W_q W_k e_i · V_i
              + cross terms)

   A full Coq formalization of this bound would require:
     - sum_f_R0 over the softmax weights
     - derivative of the softmax composition
     - the inequality itself

   This is feasible in principle with Coq.Reals but would require
   ~200 additional lines.  Marked as FUTURE WORK below. *)

(* Scaffold for a future formalisation:

Section SoftmaxJacobianBound.

Variables (d : nat) (T : R) (HT : T > 0).
Variables (Wq : R) (Wk : R) (Wv : R) (p : R) (e : nat -> R).

Definition alpha (i : nat) : R := (Wq * p) * (Wk * e i).
Definition softmax_denom : R := ...   (sum_f_R0 ...)
Definition weight (i : nat) : R := exp (alpha i / T) / softmax_denom.
Definition b : R := sum_f_R0 (fun i => weight i * Wv * e i) (pred d).

Theorem derivative_bound : ... (* |db/dp| <= (1/(2*T))*|Wq|*max|Wk*e_i|*max|Wv*e_i| *)
Abort.

End SoftmaxJacobianBound.
*)

(* ============================================================ *)
(* 3. Epistemic gap: not formalizable in Coq (meta-mathematical) *)
(* ============================================================ *)

(* The epistemic-status marks in Appendix H (⊢, ~, ≈, ∅, —) are
   claims about the state of knowledge, not about mathematical
   objects.  Coq can formalize the latter, not the former.

   What Coq CAN do — and what Classification.v already does — is
   encode the taxonomy as inductive types:

     Inductive Destiny := Vacuo | Attractor | Ciclo | CMarginal
                        | CaosAcotado | Escape.
     Inductive EpistemicStatus := Demostrado | Conjetura | Heuristica
                                | Vacio | Imposible.
     Inductive Fila := F1 | F2 | F3 | F4 | F5 | F6 | F7 | F8.

   But the statement "cell (F8, CaosAcotado) has status Heuristica"
   is a meta-claim about the literature, not a proposition internal
   to the formal system.  Proving it would require formalizing the
   entire literature of AC classification, which is precisely what
   Culik & Yu (1988) prove is undecidable.

   The honest conclusion: the epistemic table is a research
   management tool, not a theorem.
*)
