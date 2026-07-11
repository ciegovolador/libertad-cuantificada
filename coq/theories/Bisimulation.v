(*
 * Corresponds to: Lema 1 (Apendice F.15 of the paper, referenced from
 * Apendice H.1) and Proposicion 5 (Apendice I.1), the AC <-> attention
 * bridge.
 *
 * What is formalized here, honestly:
 *   - Lema 1 (acotado implica eventualmente periodico): a genuine, from
 *     scratch pigeonhole argument. "Finito" is formalized as "there is a
 *     list enumerating every state" (the standard constructive notion of
 *     a finite type), "determinista" as an ordinary function phi : X -> X.
 *
 * What is NOT formalized here, and why:
 *   - Proposicion 5 (el AC clasico es atencion a temperatura cero) and
 *     the bisimulation-metric material at T>0 (Larsen-Skou 1991; Ferns,
 *     Panangaden y Precup, 2004) need a probabilistic-transition-system
 *     and Kantorovich-metric library well beyond Coq.Reals; a prior
 *     version of this file declared such a library inline (Ensembles,
 *     an ad hoc "sup" and "kantorovich" with no definition, an Axiom
 *     standing in for Proposicion 5) which is not a formalization, just
 *     scaffolding. Removed rather than left broken: the honest state of
 *     this direction is "not mechanized", not "mechanized via Axiom".
 *)

Require Import List Arith Lia Classical.
Import ListNotations.

Section Lema1.

Variable X : Type.
Variable eq_dec : forall x y : X, {x = y} + {x <> y}.
Variable phi : X -> X.
Variable enum : list X.
Hypothesis Hfin : forall x : X, In x enum.

Fixpoint orbit (x0 : X) (n : nat) : X :=
  match n with
  | O => x0
  | S n' => phi (orbit x0 n')
  end.

(* A list that is not NoDup has a genuine repeated element, at two
   distinct positions. Proved directly, using classical logic only to
   avoid re-deriving decidability of NoDup (existence, not computation,
   is all Lema 1 needs). *)
Lemma not_NoDup_dup (d : X) (l : list X) :
  ~ NoDup l -> exists i j, i < j < length l /\ nth i l d = nth j l d.
Proof.
  induction l as [| a l IH]; intro Hnd.
  - exfalso. apply Hnd. constructor.
  - destruct (in_dec eq_dec a l) as [Hin | Hnin].
    + apply (In_nth l a d) in Hin as [k [Hk Heq]].
      exists 0, (S k). simpl. split.
      * lia.
      * rewrite Heq. reflexivity.
    + destruct (classic (NoDup l)) as [HndL | HndL].
      * exfalso. apply Hnd. constructor; assumption.
      * destruct (IH HndL) as [i [j [Hij Heq]]].
        exists (S i), (S j). simpl. split.
        -- lia.
        -- exact Heq.
Qed.

(* Lema 1: acotado implica eventualmente periodico. With X finite
   (enumerated by enum) and phi deterministic, every orbit repeats a
   state within length(enum)+1 steps -- and, since phi is a function,
   repetition forces exact periodicity from that point on. *)
Theorem lema1_eventually_periodic (x0 : X) :
  exists i j, i < j /\ orbit x0 i = orbit x0 j.
Proof.
  pose (N := length enum).
  assert (Hnd : ~ NoDup (map (orbit x0) (seq 0 (S N)))).
  { intro HND.
    assert (Hincl : incl (map (orbit x0) (seq 0 (S N))) enum).
    { intros y Hy. apply in_map_iff in Hy as [n [Heq _]]. subst y. apply Hfin. }
    pose proof (NoDup_incl_length HND Hincl) as Hlen.
    rewrite map_length, seq_length in Hlen. unfold N in Hlen. lia. }
  destruct (not_NoDup_dup (orbit x0 0) (map (orbit x0) (seq 0 (S N))) Hnd)
    as [i [j [Hij Heq]]].
  rewrite map_length, seq_length in Hij.
  exists i, j.
  split; [lia |].
  rewrite (map_nth (orbit x0) (seq 0 (S N)) 0 i) in Heq.
  rewrite (map_nth (orbit x0) (seq 0 (S N)) 0 j) in Heq.
  rewrite (seq_nth (len:=S N) 0 (n:=i) 0 ltac:(lia)) in Heq.
  rewrite (seq_nth (len:=S N) 0 (n:=j) 0 ltac:(lia)) in Heq.
  rewrite !Nat.add_0_l in Heq.
  exact Heq.
Qed.

(* Repetition forces periodicity from the repeated index on: once
   orbit i = orbit j (i<j), the orbit repeats the block [i,j) forever. *)
Theorem lema1_periodic_from (x0 : X) (i j : nat) (Hij : i < j)
        (Heq : orbit x0 i = orbit x0 j) :
  forall k, orbit x0 (i + k) = orbit x0 (j + k).
Proof.
  induction k as [| k IH].
  - rewrite !Nat.add_0_r. exact Heq.
  - rewrite !Nat.add_succ_r. simpl. rewrite IH. reflexivity.
Qed.

(* En particular, el destino escape es imposible (Lema 1, segunda
   mitad): la orbita nunca abandona el conjunto finito enum. *)
Theorem lema1_no_escape (x0 : X) (n : nat) : In (orbit x0 n) enum.
Proof. apply Hfin. Qed.

End Lema1.
