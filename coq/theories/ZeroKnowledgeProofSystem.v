(*
 * ZeroKnowledgeProofSystem — formalización de un sistema de prueba ZKP
 * para la verificación de régimen RSI.
 *
 * Define abstractamente un proof system (prover, verifier, completeness,
 * soundness) y lo instancia sobre el circuito evaluate_circuit de
 * RSIRegimeVerificationCircuit.v. Demuestra que:
 *
 *   1. El circuito es complete y sound para zk_claim (replicado aquí).
 *   2. Bajo el axioma de no-identificabilidad, el circuito es ZK:
 *      el output Accept/Reject no revela (a0, c0) más allá del
 *      veredicto del régimen.
 *
 * AVISO (auditoría contraria 2026-09-05) — LEER ANTES DE CITAR ESTE
 * ARCHIVO. `non_identifiability` (línea ~90) es un `Axiom`, no un
 * teorema: es el ÚNICO axioma con contenido de todo el bundle WASM, y
 * `zk_from_nonidentifiability` es su corolario inmediato (análisis de
 * casos más dos aplicaciones del axioma). O sea: el punto 2 de arriba
 * está ASUMIDO, no probado. "0 Admitted" es cierto para este archivo y
 * no mide su confianza. Ningún resultado numerado del paper depende de
 * él (0 menciones en manuscript/paper.md y en la tabla de verificación).
 * Homónimo: `non_identifiability` es aquí un axioma y en Pursuit.v:31 un
 * teorema demostrado -- mismo nombre, estatus opuesto.
 *
 * Toolchain: Coq.Reals + Lra. Standalone para check.sh (jsCoq/WASM).
 * NOTA: usar prod R R en vez de R*R para evitar ambigüedad con Rmult.
 *)

Require Import Reals Lra.
Require Import Libertad.RSIRegimeVerificationCircuit.
Open Scope R_scope.

(* ============================================================ *)
(* 1. ProofSystem: definición abstracta de un sistema de prueba *)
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
