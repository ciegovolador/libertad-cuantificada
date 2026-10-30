(**********************************************************************)
(* SatiatedBranchExpansive.v                                           *)
(*                                                                      *)
(* Finishes the wiring `TODOS.md` (2026-08-27, 5th pass) flagged as      *)
(* remaining: `SatiatedMonotoneGradientDischarge.v` proves               *)
(* `monotone_gradient_discharged`, exactly the shape                     *)
(* `BaillonHaddadSatiatedConvergence.v`'s `Hypothesis monotone_gradient` *)
(* needs -- but importing that file directly collides (both              *)
(* independently define `Vec`/`sdotp`/`svsub`/`fdg_sum_f_R0_ext` at top level,  *)
(* the same flat-inlining collision this project has hit before, e.g.    *)
(* `PsdRepeller.v`'s own documented reason for re-deriving Cauchy-        *)
(* Schwarz locally instead of importing). Rather than edit that already- *)
(* verified file to take `grad` as a parameter, this file re-derives its *)
(* SHORT final assembly step fresh (`vadd`/`vscal`/`nsq`/`dist2`/`F`/     *)
(* `F_diff_nsq`/`dist2_gradient_step_expand_add`/`dotp_sym`/`nsq_nonneg`, *)
(* ~9 small lemmas, same proofs verbatim) and applies it DIRECTLY to the  *)
(* concrete `grad`/`monotone_gradient_discharged` this project already    *)
(* has -- no `Hypothesis` left uninstantiated anywhere in the chain.      *)
(*                                                                        *)
(* PAYOFF: `satiated_step_expansive` -- the satiated-branch step           *)
(* `F(eta,x) := x + eta*grad(x)` is expansive between any two points,      *)
(* for ANY `eta >= 0`, for the REAL field (Definicion 1's satiated         *)
(* branch), general dimension and region count -- Observacion 11's         *)
(* `c>0` branch conclusion, end to end, with NO imported hypothesis        *)
(* left in this specific chain (Brouwer/Opial are a different, separate    *)
(* part of Observacion 11 -- the convergence itself, not this               *)
(* expansivity fact -- and stay imported as always).                        *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/SatiatedBranchExpansive.v`.                  *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.SatiatedGradientMonotone.
Require Import Libertad.SatiatedMonotoneGradientDischarge.
Open Scope R_scope.

Section SatiatedBranchExpansive.

Variable nR : nat.
Variable d : nat.
Variable Ccal : nat -> nat -> R.
Variable Wq : nat -> nat -> R.
Variable T : R.
Hypothesis HT : T > 0.

(* Re-derived verbatim from BaillonHaddadSatiatedConvergence.v's own
   top-level definitions/lemmas -- same proofs, kept local to avoid the
   Vec/sdotp/svsub/fdg_sum_f_R0_ext collision noted above. *)

Lemma dotp_sym (n : nat) (u v : Vec) : sdotp n u v = sdotp n v u.
Proof.
  unfold sdotp. induction n as [|n IH]; simpl; [ring | rewrite IH; ring].
Qed.

Lemma nsq_nonneg (n : nat) (u : Vec) : sdotp n u u >= 0.
Proof.
  unfold sdotp.
  induction n as [|n IH]; simpl.
  - pose proof (Rle_0_sqr (u 0%nat)) as H. unfold Rsqr in H. lra.
  - pose proof (Rle_0_sqr (u (S n))) as H. unfold Rsqr in H. lra.
Qed.

Definition vadd (u v : Vec) : Vec := fun i => u i + v i.
Definition vscal (c : R) (u : Vec) : Vec := fun i => c * u i.
Definition nsq (n : nat) (u : Vec) : R := sdotp n u u.
Definition dist2 (n : nat) (u v : Vec) : R := nsq n (svsub u v).

Lemma dist2_gradient_step_expand_add (n : nat) (u g : Vec) (c : R) :
  nsq n (vadd u (vscal c g)) = nsq n u + 2 * c * sdotp n u g + c * c * nsq n g.
Proof.
  unfold nsq, sdotp, vadd, vscal.
  induction n as [|n IH]; simpl; [ring | rewrite IH; ring].
Qed.

Definition F (eta_eff : R) (x : Vec) : Vec :=
  vadd x (vscal eta_eff (grad nR d Ccal Wq T x)).

Lemma F_diff_nsq (eta_eff : R) (x y : Vec) :
  nsq d (svsub (F eta_eff x) (F eta_eff y))
  = nsq d (vadd (svsub x y) (vscal eta_eff (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y)))).
Proof.
  unfold nsq, sdotp, F. apply fdg_sum_f_R0_ext. intros i _.
  unfold svsub, vadd, vscal. ring.
Qed.

Theorem satiated_step_expansive :
  forall eta_eff (x y : Vec), eta_eff >= 0 ->
    dist2 d (F eta_eff x) (F eta_eff y) >= dist2 d x y.
Proof.
  intros eta_eff x y Heta.
  unfold dist2. rewrite F_diff_nsq, dist2_gradient_step_expand_add.
  assert (Hm := monotone_gradient_discharged nR d Ccal Wq T HT x y).
  assert (Hg := nsq_nonneg d (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y))).
  assert (Hcross : eta_eff * sdotp d (svsub x y) (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y)) >= 0).
  { rewrite (dotp_sym d (svsub x y) (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y))).
    apply Rle_ge, Rmult_le_pos; [lra | apply Rge_le, Hm]. }
  assert (Hquad : eta_eff * eta_eff
                   * nsq d (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y)) >= 0).
  { unfold nsq. apply Rle_ge, Rmult_le_pos; [apply Rle_0_sqr | apply Rge_le, Hg]. }
  unfold nsq in Hg, Hquad |- *.
  lra.
Qed.

End SatiatedBranchExpansive.
