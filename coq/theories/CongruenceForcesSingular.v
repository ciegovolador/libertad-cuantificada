(**********************************************************************)
(* If a 2x2 congruence D^T Q D vanishes and Q is symmetric and nonzero, *)
(* then D is singular. Equivalently: D invertible forces Q = 0.         *)
(*                                                                     *)
(* Corresponds to: sources/disonancia-rango-ape-demostrado.md, the      *)
(* core lemma of the analytic proof that rank(A_PE) <= 1 under S_J = 0  *)
(* in the section-8 disonancia construction (following the correction   *)
(* in disonancia-reglas.md section 8.2, and the empirical finding of    *)
(* section 8.5 that this file now explains from first principles).      *)
(*                                                                     *)
(* Why this matters there: J_PP = -D_P^T Q_P D_P is forced to 0 by      *)
(* S_J = 0 (proved symmetric already, DisonanciaBlockSymmetry.v -- this *)
(* file is the next step, forcing it to VANISH, not just be symmetric). *)
(* If Q_P is not the zero matrix, THIS lemma forces D_P singular, i.e.  *)
(* rank(D_P) <= 1 -- the mechanism sources/disonancia-reglas.md section *)
(* 8.5 found numerically (det(D_P) approx 0 at every converged solution)*)
(* but did not prove. Once D_P is singular, J_PE = -D_P^T Q_P D_E has   *)
(* rank <= rank(D_P) <= 1 by the standard rank(XY) <= rank(X) fact (NOT *)
(* mechanized here -- no linear-algebra/rank library in this project,   *)
(* same recurring gap as PopoviciuVarianceBound.v and                   *)
(* AttentionFixedPointMultiplicityN3.v), and A_PE = J_PE exactly once   *)
(* the cross-block antisymmetry part of S_J = 0 is imposed too          *)
(* (algebra, not mechanized here either -- see the sources/ file for    *)
(* the full chain).                                                     *)
(*                                                                     *)
(* Proof method: NOT abstract linear algebra (no inverse-matrix         *)
(* formalism, no rank). Three closed-form polynomial identities         *)
(* (verified numerically first, then proved by `ring`) isolate each     *)
(* entry of Q as (that entry) * det(D)^2 = an explicit combination of   *)
(* the three hypothesis expressions -- so once those are 0 and det(D)   *)
(* is nonzero, each entry of Q is forced to 0 by elementary real        *)
(* arithmetic (`field`), no case split on the sign or size of det(D).   *)
(*                                                                     *)
(* Verification status: no native coqc available in this session; run   *)
(* `check.sh theories/CongruenceForcesSingular.v` before relying on any *)
(* Qed.                                                                  *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

(* The three symmetric entries of D^T Q D, Q assumed already symmetric
   (q21 replaced by q12 throughout, matching DisonanciaBlockSymmetry.v). *)
Definition E1 (d11 d12 d21 d22 q11 q12 q22 : R) : R :=
  d11*d11*q11 + 2*d11*d21*q12 + d21*d21*q22.

Definition E2 (d11 d12 d21 d22 q11 q12 q22 : R) : R :=
  d12*d12*q11 + 2*d12*d22*q12 + d22*d22*q22.

Definition E3 (d11 d12 d21 d22 q11 q12 q22 : R) : R :=
  d11*d12*q11 + (d11*d22 + d12*d21)*q12 + d21*d22*q22.

Definition detD (d11 d12 d21 d22 : R) : R := d11*d22 - d12*d21.

(* Three unconditional polynomial identities -- true for ALL d's and
   q's, no hypothesis needed, each provable by `ring` alone. They say:
   (that entry of Q) * det(D)^2 equals an explicit combination of
   E1, E2, E3 -- so E1=E2=E3=0 forces that entry * det(D)^2 = 0. *)

Lemma isolate_q11 : forall d11 d12 d21 d22 q11 q12 q22 : R,
  q11 * (detD d11 d12 d21 d22)^2
  = d22*d22 * E1 d11 d12 d21 d22 q11 q12 q22
    - 2*d21*d22 * E3 d11 d12 d21 d22 q11 q12 q22
    + d21*d21 * E2 d11 d12 d21 d22 q11 q12 q22.
Proof.
  intros. unfold E1, E2, E3, detD. ring.
Qed.

Lemma isolate_q22 : forall d11 d12 d21 d22 q11 q12 q22 : R,
  q22 * (detD d11 d12 d21 d22)^2
  = d12*d12 * E1 d11 d12 d21 d22 q11 q12 q22
    - 2*d12*d11 * E3 d11 d12 d21 d22 q11 q12 q22
    + d11*d11 * E2 d11 d12 d21 d22 q11 q12 q22.
Proof.
  intros. unfold E1, E2, E3, detD. ring.
Qed.

Lemma isolate_q12 : forall d11 d12 d21 d22 q11 q12 q22 : R,
  q12 * (detD d11 d12 d21 d22)^2
  = (- d12*d22) * E1 d11 d12 d21 d22 q11 q12 q22
    + (d11*d22 + d12*d21) * E3 d11 d12 d21 d22 q11 q12 q22
    + (- d11*d21) * E2 d11 d12 d21 d22 q11 q12 q22.
Proof.
  intros. unfold E1, E2, E3, detD. ring.
Qed.

(* Main theorem: D invertible and D^T Q D = 0 (all three independent
   symmetric entries) force Q = 0 entirely -- no case split on Q's
   definiteness, unlike the null-cone argument this replaces. *)
Theorem congruence_zero_forces_Q_zero :
  forall d11 d12 d21 d22 q11 q12 q22 : R,
    detD d11 d12 d21 d22 <> 0 ->
    E1 d11 d12 d21 d22 q11 q12 q22 = 0 ->
    E2 d11 d12 d21 d22 q11 q12 q22 = 0 ->
    E3 d11 d12 d21 d22 q11 q12 q22 = 0 ->
    q11 = 0 /\ q12 = 0 /\ q22 = 0.
Proof.
  intros d11 d12 d21 d22 q11 q12 q22 Hdet H1 H2 H3.
  assert (Hdet2 : (detD d11 d12 d21 d22)^2 <> 0).
  { apply pow_nonzero. exact Hdet. }
  repeat split.
  - assert (H := isolate_q11 d11 d12 d21 d22 q11 q12 q22).
    rewrite H1, H2, H3 in H.
    replace (d22*d22*0 - 2*d21*d22*0 + d21*d21*0) with 0 in H by ring.
    apply Rmult_integral in H. destruct H as [Hq | Hd2].
    + exact Hq.
    + exfalso. apply Hdet2. exact Hd2.
  - assert (H := isolate_q12 d11 d12 d21 d22 q11 q12 q22).
    rewrite H1, H2, H3 in H.
    replace ((- d12*d22)*0 + (d11*d22+d12*d21)*0 + (- d11*d21)*0) with 0 in H by ring.
    apply Rmult_integral in H. destruct H as [Hq | Hd2].
    + exact Hq.
    + exfalso. apply Hdet2. exact Hd2.
  - assert (H := isolate_q22 d11 d12 d21 d22 q11 q12 q22).
    rewrite H1, H2, H3 in H.
    replace (d12*d12*0 - 2*d12*d11*0 + d11*d11*0) with 0 in H by ring.
    apply Rmult_integral in H. destruct H as [Hq | Hd2].
    + exact Hq.
    + exfalso. apply Hdet2. exact Hd2.
Qed.

(* Contrapositive, the form actually used in the disonancia argument:
   Q nonzero (here witnessed by any one entry being nonzero) forces D
   singular -- exactly "rank(D_P) <= 1" once Q_P <> 0 and J_PP = 0. *)
Corollary Q_nonzero_forces_D_singular :
  forall d11 d12 d21 d22 q11 q12 q22 : R,
    E1 d11 d12 d21 d22 q11 q12 q22 = 0 ->
    E2 d11 d12 d21 d22 q11 q12 q22 = 0 ->
    E3 d11 d12 d21 d22 q11 q12 q22 = 0 ->
    (q11 <> 0 \/ q12 <> 0 \/ q22 <> 0) ->
    detD d11 d12 d21 d22 = 0.
Proof.
  intros d11 d12 d21 d22 q11 q12 q22 H1 H2 H3 Hq.
  destruct (Req_dec (detD d11 d12 d21 d22) 0) as [Heq | Hneq].
  - exact Heq.
  - exfalso.
    destruct (congruence_zero_forces_Q_zero d11 d12 d21 d22 q11 q12 q22 Hneq H1 H2 H3)
      as [Hq11 [Hq12 Hq22]].
    destruct Hq as [H | [H | H]]; apply H; assumption.
Qed.
