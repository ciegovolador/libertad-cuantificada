(*
 * Classification & CA Bridge
 * Corresponds to Apendice H and Apendice I of the paper (post-restructure
 * numbering; formerly "Sections 5 and 6").
 *
 * This file is taxonomy, not theorems: Definicion 6 (destinos), the
 * epistemic-status marks of Apendice H.3, and the row types F1-F8 are
 * data, not claims to prove. The one real theorem this section leans on
 * -- Lema 1, finite + deterministic implies eventually periodic, hence
 * Escape is impossible for discrete/bounded rules -- is proved from
 * scratch in Bisimulation.v (lema1_eventually_periodic, lema1_no_escape);
 * it is not re-proved here, only referenced.
 *
 * Proposicion 5 (el AC clasico es atencion a temperatura cero) is not
 * mechanized in this file: see coq/README.md for what would be needed
 * (a real number limit T -> 0+, beyond what a bare taxonomy file uses).
 *)

Require Import List.
Require Import Strings.String.
Import ListNotations.
Open Scope string_scope.

(* --- Definicion 6: destinos cualitativos --- *)

Inductive Destiny :=
| Void         (* vacio *)
| FixedPoint   (* atractor-fijo *)
| Cycle        (* ciclo *)
| Marginal     (* complejidad-marginal *)
| BoundedChaos (* caos-acotado, Lambda > 0 *)
| Escape.      (* escape *)

(* --- Marcas epistemicas (Apendice H.3) --- *)

Inductive EpistemicStatus :=
| Proven      (* con-vdash, demostrado con referencia *)
| Conjecture  (* tilde *)
| Heuristic   (* approx *)
| Unexplored  (* empty-set *)
| Impossible. (* em-dash, imposible por construccion *)

(* --- El eje de reglas: F1-F8 (Apendice H.2) --- *)

Inductive RuleType :=
| F1  (* 1 AC fijo *)
| F2  (* 2 AC distintos *)
| F3  (* barrido de parametro *)
| F4  (* adaptativa-heterogenea *)
| F5  (* 1 mapa fijo *)
| F6  (* 2 mapas fijos *)
| F7  (* barrido / aprendizaje *)
| F8. (* co-aprendizaje *)

Record ClassificationCell := {
  rule_type : RuleType;
  destiny : Destiny;
  status : EpistemicStatus;
  ref : option string
}.

(* --- Lema 1 y la imposibilidad de Escape en el Bloque A ---
   Ver Bisimulation.v: lema1_eventually_periodic prueba que, con estado
   finito (enum) y regla deterministica (phi), toda orbita repite un
   estado; lema1_no_escape prueba que la orbita nunca deja el conjunto
   finito. Juntas dan, para cualquier instancia concreta del Bloque A
   (alfabeto y tablero finitos), que la columna Escape es imposible --
   la marca "impossible" en blockA_table (PeriodicTable.v) para esa
   columna es la traduccion tabular de ese hecho, no una afirmacion
   nueva. *)

(* --- CA_Rule: la forma minima de una regla de automata celular --- *)

Record CA_Rule := {
  alphabet : Type;
  neighborhood_size : nat;
  local_rule : list alphabet -> alphabet
}.

(* --- Wolfram Classes: alineacion heuristica (Apendice I.3) --- *)

Inductive LambdaSign := LambdaNonPos | LambdaPos | LambdaNearZero.

Record WolframClass := {
  class_num : nat;         (* 1, 2, 3, o 4 *)
  lambda_sign : LambdaSign
}.
