(*
 * Theory-Independent Classification (Periodic Table)
 * Corresponds to: sources/tabla-periodica-extensiva.md, paper Apendice H
 * (post-restructure numbering; formerly "paper §5")
 * 
 * Classification of rule-guided systems by:
 * - Rule structure (discrete/continuous × static/adaptive × homogeneous/heterogeneous)
 * - Qualitative destiny (6 fates)
 * - Epistemic status (⊢, ~, ≈, ∅, —)
 *)

Require Import List.
Require Import Strings.String.
Import ListNotations.
Open Scope string_scope.
(* Replicated from Classification.v for jsCoq standalone *)
Inductive Destiny :=
| Void | FixedPoint | Cycle | Marginal | BoundedChaos | Escape.

Inductive EpistemicStatus :=
| Proven | Conjecture | Heuristic | Unexplored | Impossible.

Inductive RuleType :=
| F1 | F2 | F3 | F4 | F5 | F6 | F7 | F8.

Record ClassificationCell := {
  rule_type : RuleType;
  destiny : Destiny;
  status : EpistemicStatus;
  ref : option string
}.

(* --- 1. Rule Structure (3 binary questions; Apendice H.2) --- *)

Inductive RuleKind := Discrete | Continuous.
Inductive RuleTime := Static | Adaptive.
Inductive RuleHomo := Homogeneous | Heterogeneous.

Record RuleStructure := {
  kind : RuleKind;      (* Discrete (automata) or Continuous (maps) *)
  time : RuleTime;      (* Static (fixed) or Adaptive (changes) *)
  homo : RuleHomo       (* Homogeneous (shared) or Heterogeneous (distinct) *)
}.

(* Which of the 3 binary questions each row (F1-F8) answers: *)
Definition row_structure (r : RuleType) : RuleStructure :=
  match r with
  | F1 => {| kind := Discrete; time := Static; homo := Homogeneous |}
  | F2 => {| kind := Discrete; time := Static; homo := Heterogeneous |}
  | F3 => {| kind := Discrete; time := Adaptive; homo := Homogeneous |}
  | F4 => {| kind := Discrete; time := Adaptive; homo := Heterogeneous |}
  | F5 => {| kind := Continuous; time := Static; homo := Homogeneous |}
  | F6 => {| kind := Continuous; time := Static; homo := Heterogeneous |}
  | F7 => {| kind := Continuous; time := Adaptive; homo := Homogeneous |}
  | F8 => {| kind := Continuous; time := Adaptive; homo := Heterogeneous |}
  end.

(* --- 5. Block A: Discrete Rules (CA) --- *)

(* Lema 1 (Bisimulation.v: lema1_eventually_periodic, lema1_no_escape):
   estado finito + regla deterministica ⇒ eventualmente periodico ⇒ el
   destino Escape es imposible. Por eso todas las celdas Escape del
   Bloque A abajo llevan la marca Impossible -- no una afirmacion nueva,
   la traduccion tabular de ese lema. *)

(* Block A table data *)
Definition blockA_table : list ClassificationCell :=
  [ {| rule_type := F1; destiny := Void; status := Proven; ref := Some "rule 128" |}
  ; {| rule_type := F1; destiny := FixedPoint; status := Proven; ref := Some "still-life" |}
  ; {| rule_type := F1; destiny := Cycle; status := Proven; ref := Some "blinker" |}
  ; {| rule_type := F1; destiny := Marginal; status := Conjecture; ref := Some "rule 110, Life" |}
  ; {| rule_type := F1; destiny := BoundedChaos; status := Heuristic; ref := Some "rule 30" |}
  ; {| rule_type := F1; destiny := Escape; status := Impossible; ref := None |}
  ; {| rule_type := F2; destiny := Void; status := Unexplored; ref := None |}
  ; {| rule_type := F2; destiny := FixedPoint; status := Unexplored; ref := None |}
  ; {| rule_type := F2; destiny := Cycle; status := Heuristic; ref := Some "hybrid 90/150" |}
  ; {| rule_type := F2; destiny := Marginal; status := Unexplored; ref := None |}
  ; {| rule_type := F2; destiny := BoundedChaos; status := Heuristic; ref := Some "rule mixtures" |}
  ; {| rule_type := F2; destiny := Escape; status := Impossible; ref := None |}
  ; {| rule_type := F3; destiny := Void; status := Heuristic; ref := None |}
  ; {| rule_type := F3; destiny := FixedPoint; status := Heuristic; ref := None |}
  ; {| rule_type := F3; destiny := Cycle; status := Heuristic; ref := None |}
  ; {| rule_type := F3; destiny := Marginal; status := Conjecture; ref := Some "Langton" |}
  ; {| rule_type := F3; destiny := BoundedChaos; status := Heuristic; ref := None |}
  ; {| rule_type := F3; destiny := Escape; status := Impossible; ref := None |}
  ; {| rule_type := F4; destiny := Void; status := Unexplored; ref := None |}
  ; {| rule_type := F4; destiny := FixedPoint; status := Unexplored; ref := None |}
  ; {| rule_type := F4; destiny := Cycle; status := Heuristic; ref := Some "evo GA" |}
  ; {| rule_type := F4; destiny := Marginal; status := Heuristic; ref := Some "Sipper" |}
  ; {| rule_type := F4; destiny := BoundedChaos; status := Unexplored; ref := None |}
  ; {| rule_type := F4; destiny := Escape; status := Impossible; ref := None |}
  ].

(* --- 6. Block B: Continuous Rules (Maps/Attention) --- *)

(* Escape is possible in continuous state space *)

Definition blockB_table : list ClassificationCell :=
  [ {| rule_type := F5; destiny := Void; status := Proven; ref := Some "fixed point" |}
  ; {| rule_type := F5; destiny := FixedPoint; status := Proven; ref := Some "logistic r=3.2" |}
  ; {| rule_type := F5; destiny := Cycle; status := Proven; ref := Some "Feigenbaum" |}
  ; {| rule_type := F5; destiny := Marginal; status := Heuristic; ref := Some "accumulation point" |}
  ; {| rule_type := F5; destiny := BoundedChaos; status := Proven; ref := Some "Jakobson 1981" |}
  ; {| rule_type := F5; destiny := Escape; status := Proven; ref := Some "logistic r>4" |}
  ; {| rule_type := F6; destiny := Void; status := Conjecture; ref := None |}
  ; {| rule_type := F6; destiny := FixedPoint; status := Proven; ref := Some "Prop 3" |}
  ; {| rule_type := F6; destiny := Cycle; status := Conjecture; ref := None |}
  ; {| rule_type := F6; destiny := Marginal; status := Unexplored; ref := None |}
  ; {| rule_type := F6; destiny := BoundedChaos; status := Conjecture; ref := None |}
  ; {| rule_type := F6; destiny := Escape; status := Proven; ref := Some "Prop 3" |}
  ; {| rule_type := F7; destiny := Void; status := Conjecture; ref := None |}
  ; {| rule_type := F7; destiny := FixedPoint; status := Proven; ref := Some "convex conv" |}
  ; {| rule_type := F7; destiny := Cycle; status := Proven; ref := Some "Feigenbaum" |}
  ; {| rule_type := F7; destiny := Marginal; status := Heuristic; ref := Some "accumulation" |}
  ; {| rule_type := F7; destiny := BoundedChaos; status := Proven; ref := Some "Jakobson" |}
  ; {| rule_type := F7; destiny := Escape; status := Proven; ref := Some "divergence" |}
  ; {| rule_type := F8; destiny := Void; status := Unexplored; ref := None |}
  ; {| rule_type := F8; destiny := FixedPoint; status := Proven; ref := Some "Prop 8" |}
  ; {| rule_type := F8; destiny := Cycle; status := Proven; ref := Some "Prop 8 exact" |}
  ; {| rule_type := F8; destiny := Marginal; status := Unexplored; ref := None |}
  ; {| rule_type := F8; destiny := BoundedChaos; status := Conjecture; ref := Some "Sato-Crutchfield" |}
  ; {| rule_type := F8; destiny := Escape; status := Proven; ref := Some "Prop 8" |}
  ].

(* --- 7. Epistemic Marks Summary --- *)

(* ⊢ = proven with reference
   ~ = conjecture (e.g., marginal ↔ computation)
   ≈ = heuristic/empirical (e.g., Wolfram phases)
   ∅ = unexplored (e.g., spatial interface of 2 rules)
   — = impossible by construction (e.g., escape in finite CA) *)

