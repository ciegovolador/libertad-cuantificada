(*
 * Three-Reading Table: Exact Correspondences
 * Corresponds to: sources/cuadro-comparativo-teorias.md; paper Apendice C.
 *
 * This file is vocabulary, not a theorem: Apendice C's claim is that
 * b = (V.N)/C admits three equivalent readings (field/attention already
 * proved identical in FieldTheory.v's slogan_identity; predictive coding
 * and statistical physics are the same computation under a relabeling of
 * terms, not a separate computation to verify). What is recorded here is
 * the term-by-term dictionary itself, as data, matching the paper's
 * table -- there is nothing further to prove beyond FieldTheory.v's
 * identity, which the paper itself says explicitly ("el cuerpo del texto
 * usa solo el vocabulario de campo").
 *)

Require Import Reals List Strings.String.
Import ListNotations.
Open Scope R_scope.
Open Scope string_scope.

(* --- Las cuatro lecturas, como registros de vocabulario --- *)

Inductive Reading := FieldTheoryReading | AttentionReading
                    | PredictiveCodingReading | StatPhysicsReading.

Record TermEntry := {
  field_term : string;       (* nombre en el campo de Lewin *)
  attention_term : string;   (* nombre en atencion (Vaswani 2017) *)
  predictive_term : string;  (* nombre en codificacion predictiva (Friston 2010) *)
  statphys_term : string     (* nombre en fisica estadistica (Jaynes 1957) *)
}.

(* La correspondencia termino a termino de la tabla del Apendice C *)
Definition three_reading_dictionary : list TermEntry :=
  [ {| field_term := "necesidad N";
       attention_term := "query Q = W_q p";
       predictive_term := "prior / prediccion";
       statphys_term := "campo aplicado" |}
  ; {| field_term := "condiciones C";
       attention_term := "keys K = W_k e_i";
       predictive_term := "hipotesis / datos sensoriales";
       statphys_term := "microestados i" |}
  ; {| field_term := "valores V";
       attention_term := "values W_v e_i";
       predictive_term := "consecuencia de cada hipotesis";
       statphys_term := "observable O_i" |}
  ; {| field_term := "valencia alpha = <N,C_i>";
       attention_term := "Q K_i^T";
       predictive_term := "(log)verosimilitud";
       statphys_term := "energia -E_i" |}
  ; {| field_term := "temperatura T";
       attention_term := "escala 1/sqrt(d)";
       predictive_term := "precision";
       statphys_term := "temperatura T" |}
  ; {| field_term := "pesos w_i";
       attention_term := "softmax";
       predictive_term := "posterior p(i|.)";
       statphys_term := "distribucion de Boltzmann" |}
  ; {| field_term := "conducta b = S/Z";
       attention_term := "softmax(QK^T/T) V";
       predictive_term := "media posterior (percepto)";
       statphys_term := "promedio termico <O>" |}
  ].

(* --- Simbolos de energia: tres letras que no se mezclan (Apendice C) --- *)

Inductive EnergySymbol :=
| FreeEnergy      (* F-script = -ln Z, energia libre (Jaynes; Friston) *)
| Fuel            (* F = combustible, costo de aprendizaje (Feldbaum) *)
| PotentialEnergy (* Phi = potencial compartido *).

(* --- Entropia, no complejidad (Apendice C) --- *)

Inductive EntropyRegime := MaxEntropyNoise | MinEntropyFrozen | IntermediateComplexity.

Record EntropyNote := {
  regime : EntropyRegime;
  wolfram_class : nat  (* 1 (frozen), 3 (noise), o 4 (intermedio) *)
}.

(* --- Las dos rutas de la inferencia activa = los dos terminos de S/C --- *)

Inductive InferenceRoute := Perception | Action.

Record ActiveInferenceRoute := {
  route : InferenceRoute;
  revises : string;   (* "la subjetividad" (percepcion) o "las condiciones" (accion) *)
  in_SC : string;      (* "numerador S=V.N" o "denominador C" *)
  freedom_axis : string (* "continuacion (|lambda|)" o "de-meta (1-gamma)" *)
}.

Definition active_inference_routes : list ActiveInferenceRoute :=
  [ {| route := Perception; revises := "la subjetividad";
       in_SC := "numerador S=V.N"; freedom_axis := "continuacion (|lambda|)" |}
  ; {| route := Action; revises := "las condiciones";
       in_SC := "denominador C"; freedom_axis := "de-meta (1-gamma)" |}
  ].
