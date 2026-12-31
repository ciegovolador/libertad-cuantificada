(**********************************************************************)
(* RoundedOrbitExact.v  (2026-10-30)                                  *)
(*                                                                    *)
(* Proposicion 16(iii) speaks of one step: below T* the read b(T) of  *)
(* each neighbourhood is strictly closer to the rule's value than to  *)
(* any other letter.  The trajectory claim is stronger: the ROUNDED orbit coincides *)
(* with the automaton's orbit at every step.  This file proves it.    *)
(*                                                                    *)
(* Letters 0..L carry real values val a, pairwise at least dA apart  *)
(* and bounded by Vmax.  A rounding r picks, for each cell of each    *)
(* board, a letter whose value is nearest to b(T) of the cell's       *)
(* neighbourhood (any tie-breaking).  If the rule is not constant and *)
(* T < g / ln(4 Vmax (m-1) / dA):                                     *)
(*   rounded_cell_is_the_rule: every rounded cell is the rule's letter*)
(*   rounded_step_is_the_automaton: one rounded board step = F_CA;    *)
(*   rounded_orbit_is_exact: the k-th rounded board is F_CA^k x0, for *)
(*   every k, by induction.                                           *)
(* The board, neighbourhood map and rule are those of                 *)
(* AutomatonBridgeSampledChain.v (cab_Fca).                           *)
(*                                                                    *)
(* Nothing admitted, no axioms of its own.                            *)
(**********************************************************************)

Require Import Reals Lra Lia List.
Import ListNotations.
Require Import Libertad.BivectorLagrange.
Require Import Libertad.AggregateWedgeNormObservacion12.
Require Import Libertad.Proposicion16GramSelfDominance.
Require Import Libertad.AutomatonBridgeSampledChain.

Open Scope R_scope.

Section RoundedOrbit.

Variables (n d : nat) (C : nat -> nat -> R) (g T Vmax dA : R) (L Ncell : nat).
Variables (Vtab : nat -> nat) (nbr : list nat -> nat -> nat) (val : nat -> R).
Hypothesis Hgap : gap_at n d C g.
Hypothesis Hg : 0 < g.
Hypothesis HT : 0 < T.
Hypothesis Vtab_le : forall k, (k <= n)%nat -> (Vtab k <= L)%nat.
Hypothesis nbr_le : forall b l, (nbr b l <= n)%nat.
Hypothesis val_bound : forall a, (a <= L)%nat -> Rabs (val a) <= Vmax.
Hypothesis HdA : 0 < dA.
Hypothesis val_sep : forall a a', (a <= L)%nat -> (a' <= L)%nat -> a <> a' -> dA <= Rabs (val a - val a').
(* the rule is not constant: two neighbourhoods with different letters *)
Hypothesis Hnonconst : exists k1 k2, (k1 <= n)%nat /\ (k2 <= n)%nat /\ Vtab k1 <> Vtab k2.
Hypothesis HTstar : T < g / ln (4 * Vmax * INR n / dA).

(* the read of a neighbourhood s, with values V_k = val (Vtab k) *)
Definition ro_V (k : nat) : R := val (Vtab k).
Definition ro_b (s : nat) : R := p16b n d C s ro_V T.

(* a rounding: for each board and cell, a letter whose value is nearest to the read *)
Variable r : list nat -> nat -> nat.
Hypothesis r_le : forall b l, (r b l <= L)%nat.
Hypothesis r_nearest : forall b l a, (a <= L)%nat ->
  Rabs (ro_b (nbr b l) - val (r b l)) <= Rabs (ro_b (nbr b l) - val a).

Lemma ro_val_inj (a a' : nat) : (a <= L)%nat -> (a' <= L)%nat -> val a = val a' -> a = a'.
Proof.
  intros Ha Ha' E. destruct (Nat.eq_dec a a') as [| Hne]; [assumption |].
  pose proof (val_sep a a' Ha Ha' Hne) as H. rewrite E, Rminus_diag_eq, Rabs_R0 in H by reflexivity. lra.
Qed.

Theorem rounded_cell_is_the_rule (b : list nat) (l : nat) : r b l = Vtab (nbr b l).
Proof.
  set (s := nbr b l).
  assert (Hs : (s <= n)%nat) by apply nbr_le.
  destruct (Nat.eq_dec (r b l) (Vtab s)) as [| Hne]; [assumption | exfalso].
  assert (Hdiff : exists k, (k <= n)%nat /\ ro_V k <> ro_V s).
  { destruct Hnonconst as [k1 [k2 [Hk1 [Hk2 H12]]]].
    destruct (Nat.eq_dec (Vtab k1) (Vtab s)) as [E1 | E1].
    - exists k2. split; [exact Hk2 |]. unfold ro_V. intro E.
      apply H12. rewrite E1. apply ro_val_inj; auto.
    - exists k1. split; [exact Hk1 |]. unfold ro_V. intro E.
      apply E1. apply ro_val_inj; auto. }
  destruct (proposicion16_iii n d C g Vmax dA (fun x => exists a, (a <= L)%nat /\ x = val a)
              s ro_V T Hgap Hg Hs HT) as [_ Hclose].
  - intros k Hk. apply val_bound, Vtab_le, Hk.
  - intros k Hk. exists (Vtab k). split; [apply Vtab_le, Hk | reflexivity].
  - exact HdA.
  - intros x x' [a [Ha ->]] [a' [Ha' ->]] Hxx. apply val_sep; [exact Ha | exact Ha' |].
    intro E; apply Hxx; rewrite E; reflexivity.
  - exact Hdiff.
  - exact HTstar.
  - assert (Hv : val (r b l) <> ro_V s).
    { unfold ro_V. intro E. apply Hne. apply ro_val_inj; [apply r_le | apply Vtab_le, Hs | exact E]. }
    pose proof (Hclose (val (r b l)) (ex_intro _ (r b l) (conj (r_le b l) eq_refl)) Hv) as Hlt.
    pose proof (r_nearest b l (Vtab s) (Vtab_le s Hs)) as Hle.
    unfold ro_b, ro_V in *. fold s in Hle. lra.
Qed.

Definition ro_step (b : list nat) : list nat := map (r b) (seq 0 Ncell).

Theorem rounded_step_is_the_automaton (b : list nat) :
  ro_step b = cab_Fca Ncell Vtab nbr b.
Proof.
  unfold ro_step, cab_Fca, cab_tgt. apply map_ext. intro l. apply rounded_cell_is_the_rule.
Qed.

Fixpoint ro_orbit (x0 : list nat) (k : nat) : list nat :=
  match k with
  | O => x0
  | S k' => ro_step (ro_orbit x0 k')
  end.

Fixpoint ca_orbit (x0 : list nat) (k : nat) : list nat :=
  match k with
  | O => x0
  | S k' => cab_Fca Ncell Vtab nbr (ca_orbit x0 k')
  end.

Theorem rounded_orbit_is_exact (x0 : list nat) : forall k, ro_orbit x0 k = ca_orbit x0 k.
Proof.
  induction k as [| k IH]; simpl; [reflexivity |].
  rewrite IH. apply rounded_step_is_the_automaton.
Qed.

End RoundedOrbit.

(* the separation hypothesis for two-state cells (dead = -1, alive = +1): dA = 2 *)
Lemma ro_witness_sep : forall a a' : nat, (a <= 1)%nat -> (a' <= 1)%nat -> a <> a' ->
  2 <= Rabs ((if Nat.eq_dec a 0 then -1 else 1) - (if Nat.eq_dec a' 0 then -1 else 1)).
Proof.
  intros a a' Ha Ha' Hne.
  destruct (Nat.eq_dec a 0), (Nat.eq_dec a' 0); try lia;
    [rewrite Rabs_left by lra | rewrite Rabs_right by lra]; lra.
Qed.
