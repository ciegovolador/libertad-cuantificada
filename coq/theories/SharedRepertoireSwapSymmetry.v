(**********************************************************************)
(* SharedRepertoireSwapSymmetry.v                                     *)
(*                                                                    *)
(* la estabilidad rapida asks for a UNIQUE fast equilibrium.  For the satiated          *)
(* two-player softmax game with a shared repertoire, uniqueness is    *)
(* forced to FAIL as soon as the symmetric equilibrium is a saddle    *)
(* (SharedRepertoireSymmetryBreaking.v): the game is equivariant       *)
(* under swapping the players, so every asymmetric fixed point comes  *)
(* with its mirror.  2026-09-11, night.                                *)
(*                                                                    *)
(* Unlike the sibling files, the game map is written out EXPLICITLY   *)
(* here -- softmax-weighted mean of the regions, weights exp <p, c_k>  *)
(* over the own bank (R regions, indices 0..R) plus the partner's     *)
(* state as one more region -- so the symmetry is a fact about the    *)
(* actual map, not a hypothesis.                                       *)
(*                                                                    *)
(*  game_is_swap_equivariant : G (e, p) = swap (G (p, e))  pointwise    *)
(*  mirror_of_fixed_point    : (p, e) fixed  ->  (e, p) fixed           *)
(*  asymmetric_fixed_point_breaks_uniqueness : an asymmetric fixed     *)
(*      point (some coordinate of p and e differ) gives two distinct    *)
(*      fixed points -- la estabilidad rapida-global false                               *)
(*  diagonal_is_invariant    : G (p, p) has equal components: the       *)
(*      symmetric subspace is invariant, which is why iterating from   *)
(*      a symmetric start never leaves it (the saddle is invisible     *)
(*      to that iteration -- the 2026-09-11 measurement found it by    *)
(*      an asymmetric perturbation).                                    *)
(* Measured: with identical banks 42/48 saddles, 41 break symmetry;   *)
(* and even with DIFFERENT banks 7/24 instances have two stable fixed  *)
(* points from random starts (multistability in                       *)
(* artifacts/delay_general_softmax.json).  Every closure of the day    *)
(* (MonotoneGameClosesH1OnBall.v etc.) is on a ball and unaffected:    *)
(* la estabilidad rapida is LOCAL here by necessity, and the local version is a theorem. *)
(* Coq.Reals, finite sums, exp; no derivatives.                        *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.BendixsonGeneralDim.
Open Scope R_scope.

Section Game.

Variable d : nat.                        (* state coordinates 0..d *)
Variable R_ : nat.                       (* bank regions 0..R_ *)
Variable C : nat -> nat -> R.            (* the shared bank: C k = region k *)

(* softmax numerator/denominator of the mean of regions {C k} U {partner} at query q *)
Definition zden (q partner : nat -> R) : R :=
  sum_f_R0 (fun k => exp (dotp d q (C k))) R_ + exp (dotp d q partner).
Definition znum (q partner : nat -> R) (i : nat) : R :=
  sum_f_R0 (fun k => exp (dotp d q (C k)) * C k i) R_ + exp (dotp d q partner) * partner i.
(* the gradient of log-sum-exp = softmax-weighted mean of regions *)
Definition softmean (q partner : nat -> R) (i : nat) : R := znum q partner i / zden q partner.

(* the pseudo-gradient of the game: each player, the other as an extra region *)
Definition GP (p e : nat -> R) : nat -> R := softmean p e.
Definition GE (p e : nat -> R) : nat -> R := softmean e p.

(* fixed point of the step x - eta G(x), eta > 0: G = 0 coordinatewise *)
Definition is_game_fixed (p e : nat -> R) : Prop :=
  (forall i, (i <= d)%nat -> GP p e i = 0) /\ (forall i, (i <= d)%nat -> GE p e i = 0).

(* THE SYMMETRY: swapping the players swaps the components of G *)
Theorem game_is_swap_equivariant (p e : nat -> R) (i : nat) :
  GP e p i = GE p e i /\ GE e p i = GP p e i.
Proof. unfold GP, GE. split; reflexivity. Qed.

Theorem mirror_of_fixed_point (p e : nat -> R) :
  is_game_fixed p e -> is_game_fixed e p.
Proof.
  intros [HP HE]. split; intros i Hi.
  - rewrite (proj1 (game_is_swap_equivariant p e i)). exact (HE i Hi).
  - rewrite (proj2 (game_is_swap_equivariant p e i)). exact (HP i Hi).
Qed.

(* two fixed points that differ: (p, e) and (e, p) whenever p <> e somewhere *)
Theorem asymmetric_fixed_point_breaks_uniqueness (p e : nat -> R) (j : nat) :
  is_game_fixed p e -> (j <= d)%nat -> p j <> e j ->
  exists p' e', is_game_fixed p' e' /\ p' j <> p j.
Proof.
  intros Hfix Hj Hne. exists e, p. split.
  - apply mirror_of_fixed_point. exact Hfix.
  - intro Heq. apply Hne. symmetry. exact Heq.
Qed.

(* the diagonal p = e is invariant: both players get the same update *)
Theorem diagonal_is_invariant (p : nat -> R) (i : nat) : GP p p i = GE p p i.
Proof. unfold GP, GE. reflexivity. Qed.

(* and the weights are a genuine softmax: the denominator is positive, so the
   mean is well defined everywhere *)
Lemma zden_pos (q partner : nat -> R) : 0 < zden q partner.
Proof.
  unfold zden.
  assert (Hs : 0 <= sum_f_R0 (fun k => exp (dotp d q (C k))) R_).
  { apply sum_f_R0_nonneg. intros k _. left. apply exp_pos. }
  assert (He := exp_pos (dotp d q partner)). lra.
Qed.

End Game.
