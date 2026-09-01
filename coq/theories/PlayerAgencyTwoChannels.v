(**********************************************************************)
(* PlayerAgencyTwoChannels.v                                           *)
(*                                                                      *)
(* Attacks item 2 of `sources/player-agency-coupling-modification-       *)
(* 2026-08-28.md`'s own ranking ("estructuralmente limpio, no              *)
(* mecanizado... tractable, no intentado"): the paper's own conducta       *)
(* formula, b = sum_i w_i V_i, couples to a region e_j through TWO         *)
(* structurally INDEPENDENT channels -- (a) selective routing, the         *)
(* weights w_i depending on e_j via alpha_j = (Wq p)^T(Wk e_j); (b)        *)
(* direct value pass-through, V_j = Wv e_j depending on e_j directly.      *)
(* Raising T or shrinking Wk (paper.md, Observacion 5's own territory)     *)
(* pushes w_i toward uniform -- killing channel (a) -- but does NOT       *)
(* touch channel (b); shrinking Wv kills (b) but leaves the routing        *)
(* weights themselves untouched. Not stated in the paper as two            *)
(* separable channels.                                                    *)
(*                                                                        *)
(* SIMPLER THAN THE SOURCE DOC'S OWN SUGGESTED APPROACH: the doc            *)
(* suggested differentiating b w.r.t. e_j explicitly (reusing                *)
(* `FluctuationDissipationGeneralDirection.v`'s Susc machinery). That         *)
(* turns out not to be needed -- the actual claim is a STRUCTURAL             *)
(* independence fact (the weights w_i, whatever their formula, never          *)
(* involve Wv at all -- same "trivial by formula inspection" style as         *)
(* Observacion 5, `Observacion5GradWvZero.v`) plus a LIMIT-as-hypothesis       *)
(* argument (representing "T->infinity" or "Wk->0" as the idealized           *)
(* hypothesis "weights are exactly uniform," a standard, honest technique      *)
(* this project uses elsewhere rather than epsilon-delta real-analysis         *)
(* limits) -- no differentiation needed at all.                                *)
(*                                                                        *)
(* THE TWO THEOREMS:                                                     *)
(*  [conducta_zero_if_Wv_zero]: Wv=0 (as a matrix) forces b=0 identically,*)
(*    for EVERY choice of routing weights w -- channel (b) vanishing        *)
(*    kills the whole conducta regardless of routing.                        *)
(*  [conducta_uniform_eq]: under uniform weights (w_i=r for all i, the        *)
(*    idealized T->infinity/Wk->0 limit), b = r * (sum_i V_i) exactly --      *)
(*    an ordinary algebraic identity (factor a constant out of a sum),        *)
(*    showing the value-pass-through channel's contribution SURVIVES            *)
(*    uniformization intact, merely rescaled by r -- it is not eliminated       *)
(*    the way channel (b) eliminates channel (a)'s target when Wv=0.            *)
(*                                                                        *)
(* HONEST SCOPE: proves the two ends of the claim (Wv=0 kills everything;      *)
(* uniform weights preserve the value-channel's contribution up to scale) --    *)
(* does NOT derive "T->infinity implies weights become uniform" itself          *)
(* (that IS a genuine epsilon-delta limit statement about the softmax            *)
(* formula, not attempted here -- taken as the well-known, standard              *)
(* softmax fact it is, matching how "uniform weights" is used as an              *)
(* idealization elsewhere in this style of argument).                            *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/PlayerAgencyTwoChannels.v`.                  *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.BendixsonGeneralDim.
Open Scope R_scope.

Section PlayerAgencyTwoChannels.

Variable n : nat.              (* dimension d = n+1 *)
Variable nR : nat.             (* region count R = nR+1 *)
Variable Wv : nat -> nat -> R.
Variable e : nat -> nat -> R.  (* e i : the i-th region vector *)
Variable w : nat -> R.         (* routing weights w_i -- structurally
                                   ABSTRACT here: the whole point of channel
                                   independence is that b's formula below
                                   never needs to know how w was computed,
                                   only that it doesn't involve Wv *)

(* channel (b): the value read for region i -- depends on Wv and e i only,
   never on w's own formula (Wq/Wk/T never appear here) *)
Definition V (i : nat) : nat -> R := mv n Wv (e i).

(* the paper's own conducta formula, b = sum_i w_i V_i, general dimension *)
Definition conducta (k : nat) : R := sum_f_R0 (fun i => w i * V i k) nR.

(* channel (b) vanishing kills the whole conducta, for EVERY choice of
   routing weights w -- routing survives structurally (w is untouched by
   this hypothesis) but has nothing left to route. *)
Theorem conducta_zero_if_Wv_zero (HWv : forall i j : nat, Wv i j = 0) :
  forall k : nat, conducta k = 0.
Proof.
  intro k. unfold conducta.
  rewrite <- (sum_f_R0_ext (fun _ => 0) (fun i => w i * V i k) nR).
  - induction nR as [| m IH]; simpl; [reflexivity | rewrite IH; ring].
  - intros i _. unfold V, mv.
    assert (Hz : sum_f_R0 (fun j => Wv k j * e i j) n = 0).
    { rewrite <- (sum_f_R0_ext (fun _ => 0) (fun j => Wv k j * e i j) n).
      - induction n as [| p IHp]; simpl; [reflexivity | rewrite IHp; ring].
      - intros j _. rewrite HWv. ring. }
    rewrite Hz. ring.
Qed.

(* uniform weights (the idealized T->infinity / Wk->0 limit) preserve the
   value channel's contribution exactly, merely rescaled -- an ordinary
   "factor a constant out of a sum" identity, no cancellation assumed. *)
Theorem conducta_uniform_eq (r : R) (Hr : forall i : nat, w i = r) (k : nat) :
  conducta k = r * sum_f_R0 (fun i => V i k) nR.
Proof.
  unfold conducta.
  rewrite (sum_f_R0_ext (fun i => w i * V i k) (fun i => r * V i k) nR).
  - rewrite sum_f_R0_scal. reflexivity.
  - intros i _. rewrite Hr. reflexivity.
Qed.

(* Corollary making the "survives, doesn't vanish" reading explicit: as
   long as the raw (unweighted) sum of values is nonzero at some
   coordinate and r<>0, uniformizing the weights leaves a nonzero
   conducta there -- unlike Wv=0, which kills it identically regardless
   of w. *)
Theorem conducta_uniform_nonzero (r : R) (Hr : forall i : nat, w i = r)
    (Hrnz : r <> 0) (k : nat)
    (HVnz : sum_f_R0 (fun i => V i k) nR <> 0) :
  conducta k <> 0.
Proof.
  rewrite (conducta_uniform_eq r Hr k).
  intro Hzero.
  destruct (Rmult_integral r (sum_f_R0 (fun i => V i k) nR) Hzero) as [Hr0 | Hs0].
  - exact (Hrnz Hr0).
  - exact (HVnz Hs0).
Qed.

End PlayerAgencyTwoChannels.
