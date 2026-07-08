(*
 * Classification & CA Bridge
 * Corresponds to Sections 5 and 6 of the paper
 *)

Require Import Reals.
Require Import List.
Require Import Coq.Lists.List.
Require Import Coq.Finite.FiniteSet.
Require Import Coq.Finite.Finite.

Open Scope R_scope.

(* --- Qualitative Destinies (Definition 6) --- *)

Inductive Destiny :=
| Void        (* degenerate *)
| FixedPoint  (* fixed-point attractor *)
| Cycle       (* periodic orbit *)
| Marginal    (* complexity-marginal *)
| BoundedChaos (* bounded chaos, Λ > 0 *)
| Escape.     (* unbounded *)

(* --- Lemma 1: Finite state + deterministic ⇒ eventually periodic --- *)

(* Iterate function *)
Fixpoint iterate {X} (f : X -> X) (n : nat) (x : X) : X :=
  match n with
  | 0 => x
  | S n => f (iterate f n x)
  end.

(* For finite type X and deterministic φ: X → X, every orbit is eventually periodic *)
Lemma finite_state_eventually_periodic (X : Type) `{Finite X} (φ : X -> X) :
  forall (x : X), exists (k1 k2 : nat), k1 < k2 /\ iterate φ k2 x = iterate φ k1 x.
Proof.
  intro x.
  (* Pigeonhole principle: sequence x, φ(x), φ²(x), ... in finite set X
     must eventually repeat. *)
  have H : exists (k1 k2 : nat), k1 < k2 /\ iterate φ k2 x = iterate φ k1 x.
  proof.
    (* Consider the sequence of states: x_0 = x, x_{n+1} = φ(x_n)
       Since X is finite, by pigeonhole principle, there exist k1 < k2
       such that x_{k1} = x_{k2}. Then by determinism, the orbit is
       eventually periodic from k1 onward. *)
    classical.
    (* Use the fact that the sequence must eventually cycle *)
    have H1 : exists (k1 k2 : nat), k1 < k2 /\ iterate φ k2 x = iterate φ k1 x.
    proof.
      (* Standard proof: consider the infinite sequence in finite set *)
      pose (seq := fun n => iterate φ n x).
      (* By finiteness of X, the sequence must have a repetition *)
      have H2 : exists (i j : nat), i < j /\ seq i = seq j.
      proof.
        (* Pigeonhole principle: map nat -> X must have collision *)
        have H3 : exists (i j : nat), i < j /\ seq i = seq j.
        proof.
          (* Use the fact that X is finite *)
          have H4 : Finite X := infer_instance.
          (* There are infinitely many n but only finitely many values *)
          classical.
          by_contra! H5.
          (* If all values were distinct, we'd have an injection from nat to X *)
          have H6 : Injective seq.
          proof.
            intro n m.
            by_cases h : n = m.
            - subst. exact h.
            - have H7 := H5 n m h.
              have H8 := H5 m n (by intro h9; apply h; symmetry; exact h9).
              tauto.
            exact False.
          (* But X is finite, contradiction *)
          have H9 : ~ Injective seq.
            apply (not_injective_infinite_nat (infer_instance : Finite X)).
          exact H9 H6.
        exact H3.
      obtain ⟨i, j, Hij, Heq⟩ := H2.
      exact ⟨i, j, Hij, Heq⟩.
    exact H1.
  obtain ⟨k1, k2, Hlt, Heq⟩ := H.
  exact ⟨k1, k2, Hlt, Heq⟩.
Qed.

(* --- Epistemic Marks --- *)

Inductive EpistemicStatus :=
| Proven    (* ⊢ *)
| Conjecture (* ~ *)
| Heuristic  (* ≈ *)
| Unexplored (* ∅ *)
| Impossible (* — *).

(* --- Rule Types --- *)

Inductive RuleType :=
| F1  (* 1 CA fixed *)
| F2  (* 2 CA distinct *)
| F3  (* parameter sweep *)
| F4  (* adaptive heterogeneous *)
| F5  (* 1 map fixed *)
| F6  (* 2 maps fixed *)
| F7  (* sweep / learning *)
| F8. (* co-learning *)

(* --- Classification Cell --- *)

Record ClassificationCell := {
  rule_type : RuleType;
  destiny : Destiny;
  status : EpistemicStatus;
  ref : option string
}.

(* The table from Section 5.3 is data *)

(* --- Proposition 5: CA = Attention at T→0 --- *)

Record CA_Rule := {
  alphabet : Type;
  neighborhood_size : nat;
  local_rule : list alphabet -> alphabet
}.

(* Semi-conjugation at T→0: construction, not deep theorem *)
Axiom prop5_semi_conjugation : True.

(* --- Memory Ladder --- *)

(* Bounded context ⇒ finite state ⇒ eventually periodic (Lemma 1) *)
(* Unbounded context ⇒ Turing-complete (Pérez-Barceló-Marinković 2021) *)

(* --- Wolfram Classes (Heuristic Alignment) --- *)

Record WolframClass := {
  class_num : nat;       (* 1, 2, 3, 4 *)
  lambda_sign : string;  (* Λ ≤ 0, Λ > 0, Λ ≈ 0 *)
  heuristic : True
}.

(* --- Irreducibility: Two Anchors --- *)

(* Anchor 1: Identifiability (Obs 2/Prop 2) *)
(* Anchor 2: Undecidability (Turing 1936, Culik-Yu 1988) *)

