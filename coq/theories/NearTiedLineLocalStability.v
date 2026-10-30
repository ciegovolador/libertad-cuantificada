(**********************************************************************)
(* NearTiedLineLocalStability.v                                        *)
(*                                                                      *)
(* Tier 1 of sources/campo-libre-ataque-plan-2026-08-22.md: the piece   *)
(* that actually extends what's proven about la estabilidad rapida, not just confirms a  *)
(* boundary. Closes a real, previously-flagged gap: Observacion 9       *)
(* (`FluctuationDissipation.v`, `local_stability_from_negative_          *)
(* covariance`) gives an explicit step-size threshold for LOCAL          *)
(* stability at a fixed point, but only for `d=1` (scalar) --            *)
(* `sources/coq-verification-table.md`'s own row for it says so:         *)
(* 'Caso escalar (d=1) unicamente, como el enunciado del paper mismo'.   *)
(* This file gives the GENERAL-DIMENSION analogue, for the natural       *)
(* regime this project can actually reach without the deferred spectral  *)
(* wall: near the tied line `V=c*Wq^T*C` (`c<0`), not for arbitrary free  *)
(* `V`.                                                                  *)
(*                                                                      *)
(* Why this needs a genuinely different technique than 'just compute the *)
(* eigenvalues of I+eta*D_pb': D_pb's SYMMETRIC PART being negative      *)
(* semi-definite (the natural quadratic-form fact available here, no     *)
(* eigenvalues needed) does NOT by itself bound the spectral radius of a *)
(* general non-symmetric matrix -- that is exactly the general-spectral- *)
(* theory wall this project has repeatedly and correctly deferred        *)
(* (Proposicion 14(iv), Teorema 1's P>-0). What DOES work, avoiding that  *)
(* wall entirely: an explicit NORM/QUADRATIC-FORM Lyapunov argument,      *)
(* the exact same style Observacion 6/9 themselves already use (an       *)
(* explicit eta-threshold, never a bare eigenvalue claim) -- generalized  *)
(* here from scalar Cov_w(V,C) to a general-dimension coercive-plus-      *)
(* bounded-perturbation matrix, reusing PsdRepeller.v's own              *)
(* [nsq_step_expand]/[bil_matadd] machinery (built for the REPELLING     *)
(* case) sign-flipped for the CONTRACTING case, with an explicit         *)
(* Lipschitz/operator-norm bound taking the place of the 'no eigenvalues *)
(* needed' trick.                                                        *)
(*                                                                      *)
(* Scope, stated plainly: the coercivity margin [Hcoercive], perturbation *)
(* bound [Hpert], and Lipschitz bound [HL] are all taken as explicit      *)
(* hypotheses at a GIVEN point (matching Observacion 9's own 'local       *)
(* stability of a GIVEN fixed point' scope, and PsdRepeller.v's           *)
(* [open_ball_repeller] convention of taking M1/M2 abstractly) -- this    *)
(* file does NOT derive them from the actual softmax field's calculus     *)
(* (that is FluctuationDissipationGeneralDim.v's job) nor assemble the    *)
(* real multi-region Sigma_C/E(Delta) average (the exact assembly step    *)
(* PsdRepeller.v's own header already flags as deliberately unfinished    *)
(* after finding a real normalization bug there -- not repeated here).    *)
(*                                                                      *)
(* Verification: run                                                    *)
(* `./coq/check.sh theories/NearTiedLineLocalStability.v`.              *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.RankOnePrimitives.
Require Import Libertad.PsdRepeller.
Open Scope R_scope.

(* The general-dimension, quantitative local-stability threshold near    *)
(* the tied line: M1 is the tied-satiated contribution (negative-        *)
(* definite with margin r0, from convexity -- SatiatedConvexity.v's      *)
(* wcov_pd_of_span sign-flipped), M2 is the perturbation Delta's          *)
(* contribution (bounded above by DC), and L bounds the operator norm     *)
(* of the combined Jacobian. As long as the perturbation stays inside     *)
(* the coercivity margin (DC<r0) and eta is below the explicit threshold  *)
(* 2(r0-DC)/L^2 -- the exact shape of Observacion 6/9's own threshold,    *)
(* generalized -- the discrete step strictly contracts every nonzero x.   *)
Theorem near_tied_line_local_stability (n : nat) (M1 M2 : Mat) (r0 DC L eta : R)
    (Hr0 : r0 > 0)
    (Hcoercive : forall x : Vec, bil n M1 x x <= - r0 * nsq n x)
    (Hpert : forall x : Vec, bil n M2 x x <= DC * nsq n x)
    (HL : forall x : Vec, nsq n (mvec n (fun i j => M1 i j + M2 i j) x) <= L * L * nsq n x)
    (Hmargin : DC < r0)
    (Heta_pos : eta > 0)
    (Heta_small : eta * (L * L) < 2 * (r0 - DC))
    (x : Vec) (Hx : vnonzero n x) :
  nsq n (step n (fun i j => M1 i j + M2 i j) eta x) < nsq n x.
Proof.
  rewrite nsq_step_expand, dot_eq_bil, bil_matadd.
  assert (Hxpos : 0 < nsq n x) by (apply vnonzero_nsq_pos, Hx).
  assert (Hbil : bil n M1 x x + bil n M2 x x <= - (r0 - DC) * nsq n x).
  { assert (H1 := Hcoercive x). assert (H2 := Hpert x). lra. }
  assert (HLx := HL x).
  assert (Hstep1 : 2 * eta * (bil n M1 x x + bil n M2 x x)
                  <= 2 * eta * (- (r0 - DC) * nsq n x)) by nra.
  assert (Hstep2 : eta * eta * nsq n (mvec n (fun i j => M1 i j + M2 i j) x)
                  <= eta * eta * (L * L * nsq n x)) by nra.
  assert (Hprod : eta * (eta * (L * L)) < eta * (2 * (r0 - DC))) by nra.
  nra.
Qed.

(* Corollary, matching Observacion 6/9's own phrasing style directly:    *)
(* under the same hypotheses, the norm itself is non-increasing across   *)
(* every step, for the whole admissible eta-range -- the general-        *)
(* dimension analogue of '0<eta<threshold gives local stability', stated *)
(* as a strict norm decrease rather than a spectral-radius bound. *)
Corollary near_tied_line_strict_contraction (n : nat) (M1 M2 : Mat) (r0 DC L eta : R)
    (Hr0 : r0 > 0)
    (Hcoercive : forall x : Vec, bil n M1 x x <= - r0 * nsq n x)
    (Hpert : forall x : Vec, bil n M2 x x <= DC * nsq n x)
    (HL : forall x : Vec, nsq n (mvec n (fun i j => M1 i j + M2 i j) x) <= L * L * nsq n x)
    (Hmargin : DC < r0)
    (Heta_pos : eta > 0)
    (Heta_small : eta * (L * L) < 2 * (r0 - DC)) :
  forall x : Vec, vnonzero n x ->
    nsq n (step n (fun i j => M1 i j + M2 i j) eta x) < nsq n x.
Proof.
  intros x Hx.
  exact (near_tied_line_local_stability n M1 M2 r0 DC L eta Hr0 Hcoercive Hpert HL
           Hmargin Heta_pos Heta_small x Hx).
Qed.
