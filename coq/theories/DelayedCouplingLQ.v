(**********************************************************************)
(* DelayedCouplingLQ.v                                                 *)
(*                                                                      *)
(* Attacks direction (c) from sources/coupling-modification-exploration- *)
(* 2026-08-28.md §2(c) -- "delayed coupling," the exploration's own       *)
(* highest-novelty, lowest-pedigree candidate (no existing paper text      *)
(* names or gestures at this direction at all, unlike the free-field       *)
(* la estabilidad rapida problem, which is the paper's own well-known standing open         *)
(* question). The exploration's own speculative question: does observing   *)
(* the other player's state with a k-step delay break the fast layer's      *)
(* stability -- possibly via a Hopf bifurcation -- even at parameters        *)
(* where the undelayed system is comfortably stable?                          *)
(*                                                                        *)
(* THE ANSWER, for k=1 (one extra step of delay beyond the baseline            *)
(* synchronous update), LQ case: NO -- delay slows convergence but does        *)
(* NOT break it, for any admissible (alpha,beta). Proposicion 9's own          *)
(* fast-layer map x_P^{t+1}=alpha*x_E^t+theta_P, x_E^{t+1}=beta*x_P^t+theta_E  *)
(* already reads the other player's PREVIOUS state (k=0, inherent to any        *)
(* synchronous discrete update) -- its homogeneous 2x2 matrix M0 satisfies       *)
(* M0^2 = alpha*beta*Id (a two-line ring computation), matching Proposicion       *)
(* 9(i)'s own rho=sqrt(|alpha*beta|) exactly ((alpha*beta)^(1/2) per              *)
(* 2-step cycle). Delaying by one MORE step -- x_P^{t+1}=alpha*x_E^{t-1}+theta_P, *)
(* x_E^{t+1}=beta*x_P^{t-1}+theta_E -- augments the state to 4 dimensions          *)
(* (a length-2 history buffer per channel); THE KEY FINDING, verified by           *)
(* hand and numerically before writing any Coq: the resulting 4x4 homogeneous       *)
(* matrix M1 satisfies the analogous clean identity M1^4 = alpha*beta*Id --          *)
(* NOT an eigenvalue fact requiring complex numbers, a literal REAL matrix           *)
(* IDENTITY, provable by direct component computation (`ring`, no complex             *)
(* numbers, no eigenvalue theory, no linear-algebra library -- exactly the             *)
(* discipline `SlowRuleGameLQ.v`'s own header names as needed to stay inside            *)
(* this project's Coq.Reals-only WASM toolchain).                                       *)
(*                                                                        *)
(* CONSEQUENCE: since M1^4=alpha*beta*Id (a SCALAR multiple of the identity,             *)
(* not just true on eigenspaces), EVERY state vector satisfies                            *)
(* ||M1^(4n) y|| = |alpha*beta|^n ||y|| -> 0 whenever |alpha*beta|<1 -- the SAME           *)
(* admissibility threshold as the undelayed case, no new hypothesis needed.                *)
(* The rate is slower (|alpha*beta|^(1/4) per step vs |alpha*beta|^(1/2) per step,          *)
(* since the "generation" that scales by exactly alpha*beta now takes 4 steps                *)
(* instead of 2), but delay does NOT induce instability or a Hopf bifurcation                 *)
(* in this structure, for k=1 -- a clean, if narrow, answer to the exploration's                *)
(* own open question.                                                                            *)
(*                                                                        *)
(* HONEST SCOPE: k=1 only (one extra delay step, 4-dimensional augmented state).  *)
(* The pattern generalizes -- by the same "read k+1 steps back" homogeneous-       *)
(* solution ansatz (c_P*lambda^(k+1)=alpha*c_E, c_E*lambda^(k+1)=beta*c_P, so       *)
(* lambda^(2(k+1))=alpha*beta), verified numerically for k=0,1,2,3 but NOT           *)
(* mechanized here for general k (would need an indexed length-(k+1) history          *)
(* buffer type and an induction on k, meaningfully more infrastructure than            *)
(* this file's fixed 4-dimensional record) -- named as the natural next step,          *)
(* not attempted. Does NOT address the general satiated-branch (non-LQ) case;          *)
(* re-deriving cocoercivity for a delay-augmented map is a separate, harder            *)
(* undertaking the exploration doc itself already flagged as such.                      *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/DelayedCouplingLQ.v`.                        *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

(* --- Baseline, k=0: Proposicion 9's own fast layer, homogeneous part --- *)

Record Vec2 : Type := mkVec2 { w1 : R; w2 : R }.

Definition Mstep0 (alpha beta : R) (y : Vec2) : Vec2 :=
  mkVec2 (alpha * w2 y) (beta * w1 y).

Theorem Mstep0_square_eq (alpha beta : R) (y : Vec2) :
  Mstep0 alpha beta (Mstep0 alpha beta y)
  = mkVec2 (alpha * beta * w1 y) (alpha * beta * w2 y).
Proof.
  unfold Mstep0. simpl. f_equal; ring.
Qed.

(* --- Delayed, k=1: one extra step of observation lag per channel --- *)
(* state order: (xP, xE, xP_prev, xE_prev) *)

Record Vec4 : Type := mkVec4 { v1 : R; v2 : R; v3 : R; v4 : R }.

Definition Mstep1 (alpha beta : R) (y : Vec4) : Vec4 :=
  mkVec4 (alpha * v4 y) (beta * v3 y) (v1 y) (v2 y).

(* THE key identity: pure real algebra, no complex numbers, no eigenvalue
   theory -- four applications of Mstep1 collapse to a scalar multiple of
   the identity, exactly as verified numerically before this file was
   written (alpha=0.3, beta=-0.7: M1^4 = -0.21*I_4 = alpha*beta*I_4). *)
Theorem Mstep1_fourth_eq (alpha beta : R) (y : Vec4) :
  Mstep1 alpha beta (Mstep1 alpha beta (Mstep1 alpha beta (Mstep1 alpha beta y)))
  = mkVec4 (alpha * beta * v1 y) (alpha * beta * v2 y)
           (alpha * beta * v3 y) (alpha * beta * v4 y).
Proof.
  unfold Mstep1. simpl. f_equal; ring.
Qed.

(* --- Consequence: iterating n "generations" (4n steps) scales by
   (alpha*beta)^n exactly -- delay does not change the admissibility
   threshold |alpha*beta|<1, only the per-step rate. --- *)

Fixpoint Mstep1_iter_gen (alpha beta : R) (n : nat) (y : Vec4) : Vec4 :=
  match n with
  | O => y
  | S n' => Mstep1 alpha beta (Mstep1 alpha beta (Mstep1 alpha beta
              (Mstep1 alpha beta (Mstep1_iter_gen alpha beta n' y))))
  end.

Theorem Mstep1_iter_gen_eq (alpha beta : R) (n : nat) (y : Vec4) :
  Mstep1_iter_gen alpha beta n y
  = mkVec4 ((alpha * beta) ^ n * v1 y) ((alpha * beta) ^ n * v2 y)
           ((alpha * beta) ^ n * v3 y) ((alpha * beta) ^ n * v4 y).
Proof.
  induction n as [| n IH]; simpl.
  - destruct y as [a b c d]. simpl. f_equal; ring.
  - rewrite IH. rewrite Mstep1_fourth_eq. simpl. f_equal; ring.
Qed.

(* Same admissibility threshold as the undelayed case (Proposicion 9's own
   |alpha*beta|<1): each component of the k=1-delayed homogeneous iterates
   decays to zero after every 4-step generation (Mstep1_iter_gen_eq), no
   new hypothesis needed -- this is exactly the standard real-analysis
   fact that a number inside the unit disk raised to increasing powers
   tends to zero, already in Coq.Reals. Delay slows convergence (the SAME
   |alpha*beta| factor now needs 4 steps instead of 2 to apply once) but
   does not break it -- no Hopf bifurcation, at least not via this route,
   for k=1. *)
Theorem delayed_k1_generation_factor_to_zero (alpha beta : R)
    (Hab : Rabs (alpha * beta) < 1) :
  Un_cv (fun n => (alpha * beta) ^ n) 0.
Proof.
  assert (H := pow_lt_1_zero (alpha * beta) Hab).
  unfold Un_cv, R_dist. intros eps Heps.
  destruct (H eps Heps) as [N HN]. exists N. intros n Hn.
  rewrite Rminus_0_r. exact (HN n Hn).
Qed.
