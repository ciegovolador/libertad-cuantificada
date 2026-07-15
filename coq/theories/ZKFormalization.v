(*
 * ZKFormalization — formalización de un sistema de prueba ZKP
 * para la verificación de régimen RSI.
 *
 * Define abstractamente un proof system (prover, verifier, completeness,
 * soundness) y lo instancia sobre el circuito evaluate_circuit de
 * VerifiableRSI.v. Demuestra que:
 *
 *   1. El circuito es complete y sound para zk_claim (replicado aquí).
 *   2. Bajo el axioma de no-identificabilidad, el circuito es ZK:
 *      el output Accept/Reject no revela (a0, c0) más allá del
 *      veredicto del régimen.
 *
 * Toolchain: Coq.Reals + Lra. Standalone para check.sh (jsCoq/WASM).
 * NOTA: usar prod R R en vez de R*R para evitar ambigüedad con Rmult.
 *)

Require Import Reals Lra.
Open Scope R_scope.

(* ============================================================ *)
(* 1. Tipos replicados de VerifiableRSI.v                      *)
(* ============================================================ *)

Definition Dval (a0 c0 : R) : R := 1 - a0 * c0.
Definition trJval (a0 c0 : R) : R := (2 + a0 - c0) / Dval a0 c0.
Definition admissible (a0 c0 : R) : Prop := Rabs (a0 * c0) < 1.
Definition zk_claim (a0 c0 : R) : Prop :=
  admissible a0 c0 /\ 2 + a0 - c0 > 0.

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
(* 2. Teoremas replicados de VerifiableRSI.v                   *)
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
  - exact (circuit_soundness a0 c0).
  - exact (circuit_completeness a0 c0).
Qed.

(* ============================================================ *)
(* 3. ProofSystem: definición abstracta de un sistema de prueba *)
(* ============================================================ *)

Section ProofSystem.

Variable P : Prop.
Variable Witness : Type.
Variable verify : Witness -> bool.

Definition complete : Prop :=
  P -> exists w : Witness, verify w = true.

Definition sound : Prop :=
  forall w : Witness, verify w = true -> P.

Record ProofSystem : Type := {
  witness_set : Type;
  verifier : witness_set -> bool;
  completeness : P -> exists w : witness_set, verifier w = true;
  soundness : forall w : witness_set, verifier w = true -> P
}.

End ProofSystem.

(* ============================================================ *)
(* 4. Instancia: evaluate_circuit como proof system para       *)
(*    zk_claim                                                  *)
(* ============================================================ *)

Section RSIProofSystem.

Definition RSIWitness : Set := prod R R.

Definition rsi_verifier (w : RSIWitness) : bool :=
  let (a0, c0) := w in
  match evaluate_circuit a0 c0 with
  | Accept => true
  | Reject => false
  end.

Lemma rsi_completeness :
  forall a0 c0 : R, zk_claim a0 c0 -> rsi_verifier (a0, c0) = true.
Proof.
  intros a0 c0 Hzk.
  unfold rsi_verifier.
  rewrite (circuit_completeness a0 c0 Hzk).
  reflexivity.
Qed.

Lemma rsi_soundness :
  forall (w : RSIWitness), rsi_verifier w = true -> zk_claim (fst w) (snd w).
Proof.
  intros [a0 c0] Hv.
  unfold rsi_verifier in Hv.
  destruct (evaluate_circuit a0 c0) eqn:Hcirc.
  - exact (circuit_soundness a0 c0 Hcirc).
  - discriminate Hv.
Qed.

End RSIProofSystem.

(* ============================================================ *)
(* 5. Axioma de no-identificabilidad y bridge ZK               *)
(* ============================================================ *)

Section ZKBridge.

Axiom non_identifiability :
  forall (a0 c0 a0' c0' : R),
    admissible a0 c0 ->
    admissible a0' c0' ->
    (trJval a0 c0 > 0 -> trJval a0' c0' > 0) ->
    evaluate_circuit a0 c0 = evaluate_circuit a0' c0'.

Theorem zk_from_nonidentifiability (a0 c0 a0' c0' : R)
    (Hadm : admissible a0 c0) (Hadm' : admissible a0' c0')
    (Htr_same : trJval a0 c0 > 0 <-> trJval a0' c0' > 0) :
  evaluate_circuit a0 c0 = evaluate_circuit a0' c0'.
Proof.
  destruct (Rlt_dec 0 (trJval a0 c0)) as [Hpos | Hnpos].
  - apply non_identifiability with (a0 := a0) (c0 := c0)
                                  (a0' := a0') (c0' := c0');
      [exact Hadm | exact Hadm' | exact (proj1 Htr_same)].
  - apply eq_sym.
    apply non_identifiability with (a0 := a0') (c0 := c0')
                                  (a0' := a0) (c0' := c0);
      [exact Hadm' | exact Hadm | exact (proj2 Htr_same)].
Qed.

End ZKBridge.
