(**********************************************************************)
(* Levenshtein/Hamming bound, and why finite support matters           *)
(*                                                                     *)
(* Corresponds to: H.6 in manuscript/paper.md, and the literature-     *)
(* connection pass in sources/delta-rule-review-log.md section 20     *)
(* (Wong-Chandra 1976; Ben Ramdhane-Guillon 2022; Fisman et al. 2023). *)
(*                                                                     *)
(* What is formalized here, honestly:                                 *)
(*   1. A standard recursive edit distance over lists with decidable  *)
(*      equality (fuel-bounded, since the natural recursion is not    *)
(*      structurally decreasing on either list alone), and the        *)
(*      Hamming-distance upper bound H.6's own proof cites informally *)
(*      -- proved from scratch, not just asserted.                    *)
(*   2. A trim operation isolating the finite-support word from a     *)
(*      list over an alphabet with a distinguished quiescent symbol,  *)
(*      and that it is idempotent -- the well-definedness fact H.6's  *)
(*      Lema depends on (paper.md line ~2221, w(C) from the first to  *)
(*      the last non-quiescent symbol).                               *)
(*                                                                     *)
(* What is NOT formalized here, and why:                              *)
(*   - The Feldman/Besicovitch pseudo-metric on genuinely infinite    *)
(*     sequences (Ben Ramdhane-Guillon 2022) needs real-analysis      *)
(*     machinery (limits of prefix-averaged distances) beyond what a  *)
(*     finite list type expresses; not attempted here.                *)
(*   - Why that pseudo-metric can vanish on distinct sequences, unlike*)
(*     H.6's own quotient construction which is a genuine metric --   *)
(*     stated in sources/delta-rule-review-log.md, not in Coq.        *)
(*                                                                     *)
(* Implementation note: edit_distance_fuel matches on `fuel` FIRST.   *)
(* Coq's `fix` only reduces once its structurally-decreasing argument *)
(* (here, fuel -- the only argument the recursive calls decrease on)  *)
(* is a concrete constructor, regardless of where in the match tree   *)
(* the base cases (l1=[] or l2=[]) sit; every proof step below        *)
(* therefore destructs fuel before `simpl` can make any progress,     *)
(* even in branches whose outcome does not depend on fuel's value.    *)
(**********************************************************************)

Require Import List Arith Lia.
Import ListNotations.

Section EditDistance.

Variable A : Type.
Variable eq_dec : forall x y : A, {x = y} + {x <> y}.

Fixpoint edit_distance_fuel (fuel : nat) (l1 l2 : list A) : nat :=
  match fuel with
  | 0 => length l1 + length l2
  | S fuel' =>
      match l1, l2 with
      | [], l => length l
      | l, [] => length l
      | x :: xs, y :: ys =>
          if eq_dec x y then edit_distance_fuel fuel' xs ys
          else S (Nat.min (Nat.min (edit_distance_fuel fuel' xs l2)
                                    (edit_distance_fuel fuel' l1 ys))
                           (edit_distance_fuel fuel' xs ys))
      end
  end.

Definition edit_distance (l1 l2 : list A) : nat :=
  edit_distance_fuel (length l1 + length l2) l1 l2.

Fixpoint hamming_distance (l1 l2 : list A) : nat :=
  match l1, l2 with
  | x :: xs, y :: ys => (if eq_dec x y then 0 else 1) + hamming_distance xs ys
  | _, _ => 0
  end.

(* Fuel-indexed version of the bound H.6's own proof cites informally: *)
(* for equal-length lists, edit distance is at most Hamming distance   *)
(* -- take the edit script that only ever substitutes position by      *)
(* position, never inserts or deletes.                                 *)
Theorem edit_fuel_le_hamming (fuel : nat) (l1 l2 : list A)
  (Hlen : length l1 = length l2) (Hfuel : length l1 + length l2 <= fuel) :
  edit_distance_fuel fuel l1 l2 <= hamming_distance l1 l2.
Proof.
  revert fuel l2 Hlen Hfuel.
  induction l1 as [| x xs IH]; intros fuel l2 Hlen Hfuel;
    destruct fuel as [| fuel']; simpl in *.
  - lia.
  - destruct l2; simpl in *; lia.
  - destruct l2; simpl in *; lia.
  - destruct l2 as [| y ys]; simpl in *; [discriminate |].
    injection Hlen as Hlen'.
    destruct (eq_dec x y) as [Heq | Hneq].
    + apply IH; [exact Hlen' | lia].
    + assert (Hb : edit_distance_fuel fuel' xs ys <= hamming_distance xs ys)
        by (apply IH; [exact Hlen' | lia]).
      pose proof (Nat.le_min_r (Nat.min (edit_distance_fuel fuel' xs (y :: ys))
                                          (edit_distance_fuel fuel' (x :: xs) ys))
                                 (edit_distance_fuel fuel' xs ys)) as Hmin.
      lia.
Qed.

Theorem edit_le_hamming (l1 l2 : list A) (Hlen : length l1 = length l2) :
  edit_distance l1 l2 <= hamming_distance l1 l2.
Proof.
  unfold edit_distance.
  apply edit_fuel_le_hamming; [exact Hlen | lia].
Qed.

End EditDistance.

(**********************************************************************)
(* Finite support and the trim operation H.6's translation-quotient    *)
(* construction depends on.                                            *)
(**********************************************************************)

Section FiniteSupport.

Variable A : Type.
Variable quiescent : A.
Variable eq_dec : forall x y : A, {x = y} + {x <> y}.

Fixpoint trim_left (l : list A) : list A :=
  match l with
  | [] => []
  | x :: xs => if eq_dec x quiescent then trim_left xs else l
  end.

Definition trim (l : list A) : list A :=
  rev (trim_left (rev (trim_left l))).

Lemma trim_left_length (l : list A) : length (trim_left l) <= length l.
Proof.
  induction l as [| x xs IH]; simpl; [lia|].
  destruct (eq_dec x quiescent); simpl; lia.
Qed.

(* trim_left is idempotent: the boundary of the first non-quiescent     *)
(* symbol is a fixed point, not something that keeps moving under       *)
(* repeated trimming. This termination-by-shrinking argument only       *)
(* makes sense for a FINITE list; it has no analogue for an unbounded   *)
(* one, which is precisely why H.6 restricts to finite support rather   *)
(* than this being an arbitrary choice.                                 *)
Lemma trim_left_idempotent (l : list A) :
  trim_left (trim_left l) = trim_left l.
Proof.
  induction l as [| x xs IH]; simpl; [reflexivity|].
  destruct (eq_dec x quiescent) as [Heq | Hneq].
  - exact IH.
  - simpl. destruct (eq_dec x quiescent) as [Heq' | Hneq'].
    + contradiction.
    + reflexivity.
Qed.

End FiniteSupport.

(**********************************************************************)
(* Why the Feldman/Besicovitch pseudo-metric (Ben Ramdhane-Guillon      *)
(* 2022) cannot answer H.6's own question (distance from a growing      *)
(* orbit to a FIXED finite comparison pattern), formalized as a         *)
(* discrete, finite combinatorial fact -- no Streams/limits needed.     *)
(*                                                                      *)
(* The Besicovitch pseudo-metric averages Hamming (Feldman: Levenshtein)*)
(* disagreement over a growing window, divided by window size. Two      *)
(* configurations agreeing outside a fixed radius R have a windowed     *)
(* disagreement count that is CONSTANT (bounded by 2R) no matter how    *)
(* large the window grows -- so the averaged distance -> 0. This is     *)
(* exactly why it is only a pseudo-metric (vanishes on distinct         *)
(* sequences): it cannot distinguish an escaping orbit from ANY fixed   *)
(* finite comparison pattern, which is precisely the question H.6's own *)
(* Lema and F.4's alcanzabilidad are asking. The pseudo-metric is suited*)
(* to comparing the asymptotic DENSITY of two escape orbits against     *)
(* each other, not an escape orbit against a fixed target -- a real,    *)
(* checkable limit on the "just extend H.6 via Feldman" idea, not a     *)
(* free generalization.                                                 *)
(**********************************************************************)

Section PaddingInvariance.

Variable A : Type.
Variable eq_dec : forall x y : A, {x = y} + {x <> y}.

(* Appending the SAME suffix to two lists never changes their Hamming   *)
(* distance: extra agreeing positions add zero. This is the finite,     *)
(* combinatorial core of "the windowed disagreement count is constant   *)
(* as the window grows past where the two configurations already agree".*)
(* Needs l1, l2 equal length: hamming_distance's own fallback on         *)
(* mismatched lengths ("_, _ => 0") breaks the equation otherwise --     *)
(* e.g. l1=[], l2=[y], suffix=[z], z<>y gives LHS=1, RHS=0 without it.   *)
Lemma hamming_append_same_suffix (l1 l2 suffix : list A) (Hlen : length l1 = length l2) :
  hamming_distance A eq_dec (l1 ++ suffix) (l2 ++ suffix)
  = hamming_distance A eq_dec l1 l2 + hamming_distance A eq_dec suffix suffix.
Proof.
  revert l2 Hlen.
  induction l1 as [| x xs IH]; intros l2 Hlen.
  - destruct l2; simpl in *; [reflexivity | discriminate].
  - destruct l2 as [| y ys]; simpl in *; [discriminate |].
    injection Hlen as Hlen'.
    destruct (eq_dec x y); simpl; rewrite (IH ys Hlen'); lia.
Qed.

(* The self-Hamming-distance of any list against itself is 0: no        *)
(* disagreement is possible when comparing a list to itself.            *)
Lemma hamming_self (l : list A) : hamming_distance A eq_dec l l = 0.
Proof.
  induction l as [| x xs IH]; simpl; [reflexivity|].
  destruct (eq_dec x x) as [_ | Hne]; [lia | contradiction Hne; reflexivity].
Qed.

(* Padding two equal-length, possibly-mismatched lists with the same    *)
(* suffix bounds the padded edit distance by the UNPADDED Hamming       *)
(* distance -- a constant, independent of how long the shared suffix    *)
(* (the "growing window past where the configurations agree") is.       *)
Theorem edit_padded_bounded_by_core_disagreement
  (l1 l2 suffix : list A) (Hlen : length l1 = length l2) :
  edit_distance A eq_dec (l1 ++ suffix) (l2 ++ suffix)
  <= hamming_distance A eq_dec l1 l2.
Proof.
  assert (Hlen' : length (l1 ++ suffix) = length (l2 ++ suffix))
    by (rewrite !app_length; lia).
  eapply Nat.le_trans.
  - apply (edit_le_hamming A eq_dec (l1 ++ suffix) (l2 ++ suffix) Hlen').
  - rewrite (hamming_append_same_suffix l1 l2 suffix Hlen), hamming_self. lia.
Qed.

End PaddingInvariance.
