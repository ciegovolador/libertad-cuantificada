(**********************************************************************)
(* SatiatedCocoercivityDischarge.v                                     *)
(*                                                                      *)
(* Finishes the wiring the 2026-08-28 full-project audit flagged as     *)
(* remaining (P1): `SatiatedDescentLemma.v` proves `satiated_cocoercive`, *)
(* exactly the shape `BaillonHaddadSatiatedConvergence.v`'s              *)
(* `Hypothesis cocoercive_gradient` needs -- but importing that file      *)
(* directly collides (both independently define `Vec`/`dotp`/`vsub` at    *)
(* top level, the same flat-inlining collision this project hit before,  *)
(* documented in `SatiatedBranchExpansive.v` for the complementary c>0    *)
(* branch). Rather than edit that already-verified file to take `grad`    *)
(* as a parameter, this file mirrors `SatiatedBranchExpansive.v`'s own    *)
(* precedent exactly: re-derive its SHORT final assembly step fresh       *)
(* (`vscal`/`nsq`/`dist2`/`S`/`S_diff_pointwise`/`S_diff_nsq`/             *)
(* `dist2_gradient_step_expand`/`dotp_sym`, ~6 small lemmas, same proofs  *)
(* verbatim) and applies it DIRECTLY to the concrete `grad`/               *)
(* `satiated_cocoercive` this project already has -- no `Hypothesis` left  *)
(* uninstantiated anywhere in this specific chain.                         *)
(*                                                                        *)
(* PAYOFF: `satiated_cocoercive_gives_nonexpansive` -- the satiated-branch  *)
(* step `S(x) := x - (2/Lc)*grad(x)` is nonexpansive between any two        *)
(* points, for the REAL field (Definicion 1's satiated branch), general      *)
(* dimension and region count -- Observacion 11's `c<0` branch conclusion,   *)
(* end to end, with NO imported hypothesis left in this specific chain       *)
(* (Brouwer/Opial convergence itself, via `opial_convergence`, and the       *)
(* existence of a fixed point, via `unique_minimizer_is_fixed_point`, are     *)
(* a different, separate part of Observacion 11 -- the convergence, not      *)
(* this nonexpansivity fact -- and stay imported as always, exactly as in    *)
(* `SatiatedBranchExpansive.v`'s own c>0 analogue).                           *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/SatiatedCocoercivityDischarge.v`.            *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.SatiatedGradientMonotone.
Require Import Libertad.SatiatedHessianPointwiseBound.
Require Import Libertad.SatiatedMonotoneGradientDischarge.
Require Import Libertad.SatiatedDescentLemma.
Open Scope R_scope.

Section SatiatedCocoercivityDischarge.

Variable nR : nat.
Variable d : nat.
Variable Ccal : nat -> nat -> R.
Variable Wq : nat -> nat -> R.
Variable T : R.
Hypothesis HT : T > 0.
Variable bq RE2 : R.
Hypothesis hq : forall v : nat -> R, dotv d (fdg_mv d Wq v) (fdg_mv d Wq v) <= bq * dotv d v v.
Hypothesis hRE : forall j : nat, dotv d (Ccal j) (Ccal j) <= RE2.
Hypothesis bq0 : 0 <= bq.
Hypothesis RE2_0 : 0 <= RE2.
Hypothesis HLc : 0 < Lc T bq RE2.

(* Re-derived verbatim from BaillonHaddadSatiatedConvergence.v's own
   top-level definitions/lemmas -- same proofs, kept local to avoid the
   Vec/dotp/vsub collision noted above (SatiatedBranchExpansive.v's own
   precedent for the complementary c>0 branch). *)

Lemma dotp_sym (n : nat) (u v : Vec) : dotp n u v = dotp n v u.
Proof.
  unfold dotp. induction n as [|n IH]; simpl; [ring | rewrite IH; ring].
Qed.

Definition nsq (n : nat) (u : Vec) : R := dotp n u u.
Definition dist2 (n : nat) (u v : Vec) : R := nsq n (vsub u v).

Lemma dist2_gradient_step_expand (n : nat) (u g : Vec) (c : R) :
  nsq n (vsub u (vscal c g)) = nsq n u - 2 * c * dotp n u g + c * c * nsq n g.
Proof.
  unfold nsq, dotp, vsub, vscal.
  induction n as [|n IH]; simpl; [ring | rewrite IH; ring].
Qed.

Definition S (x : Vec) : Vec :=
  vsub x (vscal (2 / Lc T bq RE2)
                 (grad nR d Ccal Wq T x)).

Lemma S_diff_pointwise (x y : Vec) (i : nat) :
  vsub (S x) (S y) i
  = vsub (vsub x y)
         (vscal (2 / Lc T bq RE2)
                (vsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y))) i.
Proof. unfold S, vsub, vscal. ring. Qed.

Lemma S_diff_nsq (x y : Vec) :
  nsq d (vsub (S x) (S y))
  = nsq d (vsub (vsub x y)
                (vscal (2 / Lc T bq RE2)
                       (vsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y)))).
Proof.
  unfold nsq, dotp. apply fdg_sum_f_R0_ext. intros i _.
  rewrite (S_diff_pointwise x y i). reflexivity.
Qed.

(* The step that has never existed in this project's Coq before today:
   the discharged Baillon-Haddad cocoercivity fact (satiated_cocoercive,
   proved from scratch in SatiatedDescentLemma.v) plus pure algebra gives
   nonexpansiveness of S, mirroring BaillonHaddadSatiatedConvergence.v's
   own cocoercive_gradient_gives_nonexpansive proof verbatim, but with NO
   Hypothesis left uninstantiated -- grad and satiated_cocoercive are both
   concrete facts about this project's own field. *)
Theorem satiated_cocoercive_gives_nonexpansive :
  forall x y, dist2 d (S x) (S y) <= dist2 d x y.
Proof.
  intros x y.
  unfold dist2 at 1. rewrite S_diff_nsq.
  set (Lc0 := Lc T bq RE2).
  rewrite (dist2_gradient_step_expand d (vsub x y) (vsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y)) (2 / Lc0)).
  set (r := 1 / Lc0).
  assert (Hr : 2 / Lc0 = 2 * r) by (unfold r, Rdiv; ring).
  rewrite Hr.
  assert (Hcc := satiated_cocoercive nR d Ccal Wq T HT bq RE2 hq hRE bq0 x y HLc).
  fold Lc0 in Hcc, HLc. fold r in Hcc.
  rewrite (dotp_sym d (vsub x y) (vsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y))).
  assert (Hrpos : r > 0) by (unfold r; apply Rlt_gt, Rdiv_lt_0_compat; lra).
  assert (Hmul :
    4 * r * dotp d (vsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y)) (vsub x y)
    >= 4 * r * (r * dotp d (vsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y))
                           (vsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y)))).
  { apply Rmult_ge_compat_l; [lra | exact Hcc]. }
  unfold dist2, nsq in *. nra.
Qed.

End SatiatedCocoercivityDischarge.
