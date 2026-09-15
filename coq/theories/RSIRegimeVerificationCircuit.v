(*
 * RSIRegimeVerificationCircuit — verificación de régimen RSI en circuito aritmético.
 *
 * Formaliza qué significa "probar en cero-conocimiento que un sistema
 * está en régimen StableImprovement". El circuito es:
 *
 *   Entradas secretas: a0, c0  (∈ R, |a0*c0| < 1)
 *   1. t1 = a0 * c0
 *   2. d  = 1 - t1            (denominador de trJ, >0 por admisibilidad)
 *   3. n  = 2 + a0 - c0       (numerador de trJ)
 *   4. Afirmación: n > 0
 *
 * El teorema bridge (trJ_implies_RouthHurwitz en
 * RecursiveSelfImprovement.v:360) asegura que bajo admisibilidad,
 * n > 0 ⇔ trJ > 0 ⇔ StableImprovement.
 *
 * Toolchain: Coq.Reals + Lra (solo para fórmulas lineales).
 * Standalone para check.sh (jsCoq/WASM).
 *
 * NOTA: lra no soporta productos a0*c0 en esta compilación (jsCoq).
 * Todas las desigualdades con productos se prueban manualmente
 * con Rplus_lt_reg_r y propiedades de cuerpo ordenado.
 *)

Require Import Reals Lra.
Open Scope R_scope.

(* ============================================================ *)
(* 1. Tipos replicados de RecursiveSelfImprovement.v            *)
(* ============================================================ *)

Inductive RSIRegime :=
| StableImprovement
| OscillatoryDrift
| DivergentEscape.

Definition Dval (a0 c0 : R) : R := 1 - a0 * c0.
Definition trJval (a0 c0 : R) : R := (2 + a0 - c0) / Dval a0 c0.
Definition detJval (a0 c0 : R) : R := 2 / Dval a0 c0.
Definition admissible (a0 c0 : R) : Prop := Rabs (a0 * c0) < 1.

(* ============================================================ *)
(* 2. Helper: lra-free desigualdades con productos              *)
(* ============================================================ *)

Lemma prod_lt_1 (a0 c0 : R) (H : 0 < 1 - a0 * c0) : a0 * c0 < 1.
Proof.
  apply (Ropp_lt_contravar) in H.
  replace (-0) with 0 in H by ring.
  replace (-(1 - a0 * c0)) with (a0 * c0 - 1) in H by ring.
  apply Rminus_lt in H.
  exact H.
Qed.

Lemma prod_gt_neg1 (a0 c0 : R) (H : 0 < 1 + a0 * c0) : -1 < a0 * c0.
Proof.
  apply (Rplus_lt_compat_r (-1)) in H.
  replace (0 + -1) with (-1) in H by ring.
  replace (1 + a0 * c0 + -1) with (a0 * c0) in H by ring.
  exact H.
Qed.

Lemma Dpos_via_Rabs (a0 c0 : R) (H : Rabs (a0 * c0) < 1) : 0 < 1 - a0 * c0.
Proof.
  destruct (Rabs_def2 (a0 * c0) 1 H) as [Hlow _].
  apply Rgt_minus.
  exact Hlow.
Qed.

Lemma Rdiv_pos_rev (a b : R) (Hdiv : 0 < a / b) (Hb : 0 < b) : 0 < a.
Proof.
  apply (Rmult_lt_compat_r b 0 (a / b)) in Hdiv.
  - rewrite Rmult_0_l in Hdiv.
    replace (a / b * b) with a in Hdiv.
    + exact Hdiv.
    + field. apply Rgt_not_eq; exact Hb.
  - exact Hb.
Qed.

(* ============================================================ *)
(* 3. VerificationPredicate                                     *)
(* ============================================================ *)

Definition zk_claim (a0 c0 : R) : Prop :=
  admissible a0 c0 /\ 2 + a0 - c0 > 0.

Lemma zk_claim_iff_trJ_pos (a0 c0 : R) (Hadm : admissible a0 c0) :
  zk_claim a0 c0 <-> trJval a0 c0 > 0.
Proof.
  unfold zk_claim; split.
  - intros [_ Hnum].
    assert (Hden : 0 < Dval a0 c0) by exact (Dpos_via_Rabs a0 c0 Hadm).
    unfold trJval, Dval.
    apply Rdiv_lt_0_compat; [lra | exact Hden].
  - intro HtrJ.
    assert (Hden : 0 < Dval a0 c0) by exact (Dpos_via_Rabs a0 c0 Hadm).
    assert (Hnum : 0 < 2 + a0 - c0).
    { unfold trJval, Dval in HtrJ.
      apply Rdiv_pos_rev with (b := Dval a0 c0); [exact HtrJ | exact Hden]. }
    split; [exact Hadm | exact Hnum].
Qed.

(* ============================================================ *)
(* 4. CircuitSpec                                               *)
(* ============================================================ *)

Inductive CircuitOutput :=
| Accept : CircuitOutput
| Reject : CircuitOutput.

Definition circuit_numerator (a0 c0 : R) : R := 2 + a0 - c0.
Definition circuit_denominator (a0 c0 : R) : R := 1 - a0 * c0.

Definition evaluate_circuit (a0 c0 : R) : CircuitOutput :=
  if Rlt_dec 0 (circuit_numerator a0 c0) then
    if Rlt_dec 0 (circuit_denominator a0 c0) then
      if Rlt_dec 0 (1 + a0 * c0) then Accept else Reject
    else Reject
  else Reject.

(* ============================================================ *)
(* 5. Soundness y Completeness del circuito                    *)
(* ============================================================ *)

Lemma circuit_soundness (a0 c0 : R) :
  evaluate_circuit a0 c0 = Accept -> zk_claim a0 c0.
Proof.
  unfold evaluate_circuit, zk_claim.
  destruct (Rlt_dec 0 (circuit_numerator a0 c0)) as [Hnum | Hnnum].
  2: intro H; inversion H.
  destruct (Rlt_dec 0 (circuit_denominator a0 c0)) as [Hden | Hnden].
  2: intro H; inversion H.
  destruct (Rlt_dec 0 (1 + a0 * c0)) as [Hlb | Hnlb].
  2: intro H; inversion H.
  split.
  - apply Rabs_def1.
    + exact (prod_lt_1 a0 c0 Hden).
    + exact (prod_gt_neg1 a0 c0 Hlb).
  - exact Hnum.
Qed.

Lemma circuit_completeness (a0 c0 : R) :
  zk_claim a0 c0 -> evaluate_circuit a0 c0 = Accept.
Proof.
  intros [Hadm Hnum].
  unfold evaluate_circuit.
  destruct (Rlt_dec 0 (circuit_numerator a0 c0)).
  2: exfalso; apply n; exact Hnum.
  destruct (Rlt_dec 0 (circuit_denominator a0 c0)).
  2: exfalso; apply n; exact (Dpos_via_Rabs a0 c0 Hadm).
  destruct (Rlt_dec 0 (1 + a0 * c0)).
  + reflexivity.
  + exfalso; apply n.
    destruct (Rabs_def2 (a0 * c0) 1 Hadm) as [_ Hup].
    apply (Rplus_lt_compat_l 1) in Hup.
    lra.
Qed.

Theorem circuit_accepts_iff_zk_claim (a0 c0 : R) :
  evaluate_circuit a0 c0 = Accept <-> zk_claim a0 c0.
Proof.
  split.
  - intro Hacc.
    unfold zk_claim.
    apply (circuit_soundness a0 c0) in Hacc.
    exact Hacc.
  - exact (circuit_completeness a0 c0).
Qed.

(* ============================================================ *)
(* 6. OrbanCorrespondence                                        *)
(* ============================================================ *)

Section OrbanCorrespondence.

Definition trJ_admissible (a0 c0 : R) : Prop :=
  trJval a0 c0 > 0 /\ admissible a0 c0.

Definition OrbanLayer := nat.
Definition measurement_layer (a0 c0 : R) : Prop :=
  zk_claim a0 c0 <-> evaluate_circuit a0 c0 = Accept.

Lemma correspondence_theorem (a0 c0 : R) :
  admissible a0 c0 -> (trJval a0 c0 > 0 <-> evaluate_circuit a0 c0 = Accept).
Proof.
  intro Hadm.
  split.
  - intro HtrJ.
    apply circuit_completeness.
    exact (proj2 (zk_claim_iff_trJ_pos a0 c0 Hadm) HtrJ).
  - intro Hcirc.
    apply (proj1 (zk_claim_iff_trJ_pos a0 c0 Hadm)).
    exact (circuit_soundness a0 c0 Hcirc).
Qed.

End OrbanCorrespondence.

(* ============================================================ *)
(* 7. Puente con Routh-Hurwitz (StableImprovement)              *)
(* ============================================================ *)

Lemma detJ_pos_bridge (a0 c0 : R) (Hadm : admissible a0 c0) :
  detJval a0 c0 > 0.
Proof.
  unfold detJval, Dval.
  destruct (Rabs_def2 (a0 * c0) 1 Hadm) as [Hlow _].
  assert (Hpos : 0 < 1 - a0 * c0) by
    (apply Rgt_minus; exact Hlow).
  assert (H2pos : 0 < 2) by lra.
  exact (Rdiv_lt_0_compat 2 (1 - a0 * c0) H2pos Hpos).
Qed.

Theorem circuit_implies_stable_improvement (a0 c0 : R) (Hadm : admissible a0 c0) :
  evaluate_circuit a0 c0 = Accept -> trJval a0 c0 > 0 /\ detJval a0 c0 > 0.
Proof.
  intro Hcirc.
  split.
  - exact (proj2 (correspondence_theorem a0 c0 Hadm) Hcirc).
  - exact (detJ_pos_bridge a0 c0 Hadm).
Qed.
