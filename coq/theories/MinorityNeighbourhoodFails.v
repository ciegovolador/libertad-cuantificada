(* ==================================================================== *)
(* MinorityNeighbourhoodFails.v                                          *)
(*                                                                      *)
(* Proposicion 21(iii) and Corolario 6, general n, in their EXISTENTIAL  *)
(* form: there is a neighbourhood where the rounding fails.              *)
(*                                                                      *)
(* FourierWalshGeneralN.v proves the quantitative half of (iii): once    *)
(*   rho * sum |non-constant coefficients| < |c0|,                       *)
(* the soft behaviour has the sign of c0 at EVERY neighbourhood          *)
(* (`prop21iii_mean_dominates_general_n`). What the existential form      *)
(* adds is the step over neighbourhoods: a rule that takes both values   *)
(* -1 and +1 takes the sign opposite to c0 somewhere, and there the      *)
(* rounding fails. That step is not the statement «a mean cannot oppose  *)
(* all its values» (MeanCannotOpposeEveryValue.v, which ranges over cube  *)
(* points at a fixed neighbourhood); it is the plainer fact that two     *)
(* different values in {-1,+1} include both signs.                       *)
(*                                                                      *)
(*   prop21iii_minority_neighbourhood_fails  (iii), existential          *)
(*                                                                      *)
(* Corolario 6 then follows in general n from one identity in the same   *)
(* encoding. For phi = s_k * g (separable in coordinate k, any k), the   *)
(* presented expansion of phi is that of g with bit k set; writing a_k   *)
(* for a with x inserted at position k,                                 *)
(*                                                                      *)
(*   cor6_behaviour_ratio  b_phi(a_k) = tanh(t) * x * b_g(a)             *)
(*   cor6_rule_ratio       phi(a_k)   = x * g(a)                         *)
(*                                                                      *)
(* so b_phi * phi = tanh(t) * b_g * g at a_k -- the paper's               *)
(* b(T)/phi(istar) = rho * g_rho / g, written without division -- and     *)
(*                                                                      *)
(*   cor6_separable_rule_fails_general_n                                 *)
(*                                                                      *)
(* transports the failure of g (by (iii)) to phi.                        *)
(*                                                                      *)
(* 0 Admitted, 0 Axiom, 0 Hypothesis.                                    *)
(* Verification: `./coq/check.sh theories/MinorityNeighbourhoodFails.v`. *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Coq.Lists.List.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.FourierWalshAtomosCoordenada.
Require Import Libertad.FourierWalshGeneralN.
Import ListNotations.
Open Scope R_scope.

(* The rule itself, in the same presented expansion as `fwbexp_list`:
   c0 plus a list of (coefficient, subset) terms. *)
Definition mn_phi (a : list R) (c0 : R) (terms : list (R * list bool)) : R :=
  c0 + fwRsum (map (fun p => fst p * fwchi a (snd p)) terms).

(* Rounding to {-1,+1} fails at a exactly when the soft behaviour and the
   rule's value have opposite signs. *)
Definition mn_rounding_fails (bval phival : R) : Prop := bval * phival < 0.

(* ---- Proposicion 21(iii), existential, general n ---- *)
Theorem prop21iii_minority_neighbourhood_fails
  (t c0 : R) (terms : list (R * list bool)) (a1 a2 : list R) :
  0 < t -> Forall fwpm1 a1 -> Forall fwpm1 a2 ->
  Forall (fun p => (1 <= fwcountU (snd p))%nat) terms ->
  fwpm1 (mn_phi a1 c0 terms) -> fwpm1 (mn_phi a2 c0 terms) ->
  mn_phi a1 c0 terms <> mn_phi a2 c0 terms ->
  c0 <> 0 ->
  mytanh t * fwRsum (map (fun p => Rabs (fst p)) terms) < Rabs c0 ->
  exists a, (a = a1 \/ a = a2) /\
    mn_rounding_fails (fwbexp_list t a c0 terms) (mn_phi a c0 terms).
Proof.
  intros Ht Ha1 Ha2 Hterms H1 H2 Hne Hc0 Hdom.
  pose proof (prop21iii_mean_dominates_general_n t a1 c0 terms Ht Ha1 Hterms Hdom) as [P1 N1].
  pose proof (prop21iii_mean_dominates_general_n t a2 c0 terms Ht Ha2 Hterms Hdom) as [P2 N2].
  unfold mn_rounding_fails, fwpm1 in *.
  destruct (Rlt_or_le 0 c0) as [Hpos | Hle].
  - specialize (P1 Hpos). specialize (P2 Hpos).
    destruct H1 as [E1 | E1].
    + destruct H2 as [E2 | E2]; [exfalso; apply Hne; lra |].
      exists a2. split; [right; reflexivity |]. rewrite E2. lra.
    + exists a1. split; [left; reflexivity |]. rewrite E1. lra.
  - assert (Hneg : c0 < 0) by (destruct (Rle_lt_or_eq_dec c0 0 Hle); [assumption | contradiction]).
    specialize (N1 Hneg). specialize (N2 Hneg).
    destruct H1 as [E1 | E1].
    + exists a1. split; [left; reflexivity |]. rewrite E1. lra.
    + destruct H2 as [E2 | E2]; [| exfalso; apply Hne; lra].
      exists a2. split; [right; reflexivity |]. rewrite E2. lra.
Qed.

(* ---- Corolario 6, general n ---- *)

(* Insert x at position k (at the end if the list is shorter). *)
Fixpoint mn_ins {A : Type} (k : nat) (x : A) (l : list A) : list A :=
  match k, l with
  | O, _ => x :: l
  | S k', y :: l' => y :: mn_ins k' x l'
  | S _, [] => [x]
  end.

Lemma mn_ins_length {A : Type} (k : nat) (x : A) (l : list A) :
  length (mn_ins k x l) = S (length l).
Proof.
  revert l. induction k as [| k IH]; intro l; destruct l as [| y l]; simpl; try reflexivity.
  rewrite IH. reflexivity.
Qed.

Lemma mn_ins_Forall {A : Type} (P : A -> Prop) (k : nat) (x : A) (l : list A) :
  Forall P l -> P x -> Forall P (mn_ins k x l).
Proof.
  revert l. induction k as [| k IH]; intros l Hl Hx; destruct l as [| y l]; simpl.
  - constructor; [exact Hx | constructor].
  - constructor; assumption.
  - constructor; [exact Hx | constructor].
  - inversion Hl; subst. constructor; [assumption | apply IH; assumption].
Qed.

(* The character of the inserted coordinate splits off. *)
Lemma mn_fwchi_ins (k : nat) (x : R) (a : list R) (u : list bool) :
  length a = length u -> fwchi (mn_ins k x a) (mn_ins k true u) = x * fwchi a u.
Proof.
  revert a u. induction k as [| k IH]; intros a u Hlen.
  - simpl. reflexivity.
  - destruct a as [| y a]; destruct u as [| b u]; simpl in Hlen; try discriminate.
    + simpl. ring.
    + simpl. rewrite (IH a u) by lia. ring.
Qed.

Lemma mn_fwcountU_ins (k : nat) (u : list bool) :
  fwcountU (mn_ins k true u) = S (fwcountU u).
Proof.
  revert u. induction k as [| k IH]; intro u; destruct u as [| b u]; simpl; try reflexivity.
  rewrite IH. destruct b; reflexivity.
Qed.

Lemma mn_fwchi_allfalse (a : list R) (n : nat) : fwchi a (fwallfalse n) = 1.
Proof.
  revert a. induction n as [| n IH]; intro a; destruct a as [| x a]; simpl; try reflexivity.
  rewrite IH. ring.
Qed.

Lemma mn_fwcountU_allfalse (n : nat) : fwcountU (fwallfalse n) = 0%nat.
Proof. induction n as [| n IH]; simpl; [reflexivity | exact IH]. Qed.

Lemma mn_fwRsum_scal (c : R) (l : list R) : fwRsum (map (fun y => c * y) l) = c * fwRsum l.
Proof. induction l as [| y l IH]; simpl; [ring | rewrite IH; ring]. Qed.

(* phi = s_k * g: every term of g gets bit k, and g's constant term becomes
   the character of coordinate k alone. *)
Definition cor6_terms (k n : nat) (c0g : R) (termsg : list (R * list bool))
  : list (R * list bool) :=
  (c0g, mn_ins k true (fwallfalse n)) :: map (fun p => (fst p, mn_ins k true (snd p))) termsg.

Theorem cor6_rule_ratio (k : nat) (x : R) (a : list R) (c0g : R) (termsg : list (R * list bool)) :
  Forall (fun p => length (snd p) = length a) termsg ->
  mn_phi (mn_ins k x a) 0 (cor6_terms k (length a) c0g termsg) = x * mn_phi a c0g termsg.
Proof.
  intro Hlen. unfold mn_phi, cor6_terms. simpl.
  rewrite (mn_fwchi_ins k x a (fwallfalse (length a))) by (rewrite fwallfalse_len; reflexivity).
  rewrite mn_fwchi_allfalse, map_map. simpl.
  assert (Hm : map (fun p : R * list bool => fst p * fwchi (mn_ins k x a) (mn_ins k true (snd p))) termsg
             = map (fun y => x * y) (map (fun p => fst p * fwchi a (snd p)) termsg)).
  { rewrite map_map. apply map_ext_in. intros p Hp.
    rewrite Forall_forall in Hlen. rewrite (mn_fwchi_ins k x a (snd p)) by (symmetry; apply Hlen; exact Hp).
    ring. }
  rewrite Hm, mn_fwRsum_scal. ring.
Qed.

Theorem cor6_behaviour_ratio (k : nat) (t x : R) (a : list R) (c0g : R) (termsg : list (R * list bool)) :
  Forall (fun p => length (snd p) = length a) termsg ->
  fwbexp_list t (mn_ins k x a) 0 (cor6_terms k (length a) c0g termsg)
  = mytanh t * x * fwbexp_list t a c0g termsg.
Proof.
  intro Hlen. unfold fwbexp_list, cor6_terms. simpl.
  rewrite (mn_fwchi_ins k x a (fwallfalse (length a))) by (rewrite fwallfalse_len; reflexivity).
  rewrite mn_fwchi_allfalse, mn_fwcountU_ins, mn_fwcountU_allfalse, map_map. simpl.
  assert (Hm : map (fun p : R * list bool =>
                      fst p * mytanh t ^ fwcountU (mn_ins k true (snd p))
                      * fwchi (mn_ins k x a) (mn_ins k true (snd p))) termsg
             = map (fun y => mytanh t * x * y)
                   (map (fun p => fst p * mytanh t ^ fwcountU (snd p) * fwchi a (snd p)) termsg)).
  { rewrite map_map. apply map_ext_in. intros p Hp.
    rewrite Forall_forall in Hlen.
    rewrite mn_fwcountU_ins, (mn_fwchi_ins k x a (snd p)) by (symmetry; apply Hlen; exact Hp).
    simpl. ring. }
  rewrite Hm, mn_fwRsum_scal. ring.
Qed.

(* The ratio identity, without division: b_phi * phi = tanh(t) * b_g * g. *)
Lemma cor6_product_identity (k : nat) (t x : R) (a : list R) (c0g : R) (termsg : list (R * list bool)) :
  fwpm1 x -> Forall (fun p => length (snd p) = length a) termsg ->
  fwbexp_list t (mn_ins k x a) 0 (cor6_terms k (length a) c0g termsg)
  * mn_phi (mn_ins k x a) 0 (cor6_terms k (length a) c0g termsg)
  = mytanh t * (fwbexp_list t a c0g termsg * mn_phi a c0g termsg).
Proof.
  intros Hx Hlen. rewrite (cor6_behaviour_ratio k t x a c0g termsg Hlen),
                          (cor6_rule_ratio k x a c0g termsg Hlen).
  assert (Hxx : x * x = 1) by (destruct Hx as [E | E]; rewrite E; ring).
  replace (mytanh t * x * fwbexp_list t a c0g termsg * (x * mn_phi a c0g termsg))
    with (mytanh t * (x * x) * (fwbexp_list t a c0g termsg * mn_phi a c0g termsg)) by ring.
  rewrite Hxx. ring.
Qed.

(* Corolario 6, general n and any separating coordinate k: if g is neither
   balanced nor constant (c0g <> 0 and two cube points with different +-1
   values), then at any temperature past (iii)'s explicit threshold for g,
   phi = s_k * g fails the rounding at some neighbourhood. *)
Theorem cor6_separable_rule_fails_general_n
  (k : nat) (t c0g : R) (termsg : list (R * list bool)) (a1 a2 : list R) :
  0 < t -> Forall fwpm1 a1 -> Forall fwpm1 a2 -> length a1 = length a2 ->
  Forall (fun p => length (snd p) = length a1) termsg ->
  Forall (fun p => (1 <= fwcountU (snd p))%nat) termsg ->
  fwpm1 (mn_phi a1 c0g termsg) -> fwpm1 (mn_phi a2 c0g termsg) ->
  mn_phi a1 c0g termsg <> mn_phi a2 c0g termsg ->
  c0g <> 0 ->
  mytanh t * fwRsum (map (fun p => Rabs (fst p)) termsg) < Rabs c0g ->
  exists a, Forall fwpm1 a /\ length a = S (length a1) /\
    mn_rounding_fails (fwbexp_list t a 0 (cor6_terms k (length a1) c0g termsg))
                      (mn_phi a 0 (cor6_terms k (length a1) c0g termsg)).
Proof.
  intros Ht Ha1 Ha2 Hlen Htl Hterms H1 H2 Hne Hc0 Hdom.
  destruct (prop21iii_minority_neighbourhood_fails t c0g termsg a1 a2
              Ht Ha1 Ha2 Hterms H1 H2 Hne Hc0 Hdom) as [a [Ha Hfail]].
  assert (Hpm : Forall fwpm1 a) by (destruct Ha as [-> | ->]; assumption).
  assert (Hla : length a = length a1) by (destruct Ha as [-> | ->]; [reflexivity | symmetry; exact Hlen]).
  exists (mn_ins k 1 a). split; [| split].
  - apply mn_ins_Forall; [exact Hpm | left; reflexivity].
  - rewrite mn_ins_length, Hla. reflexivity.
  - unfold mn_rounding_fails in *.
    rewrite <- Hla in *.
    rewrite (cor6_product_identity k t 1 a c0g termsg (or_introl eq_refl) Htl).
    assert (Hth : 0 < mytanh t) by (apply tanh_pos; exact Ht).
    nra.
Qed.
