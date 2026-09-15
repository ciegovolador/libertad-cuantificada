(**********************************************************************)
(* Self-blocks of a gradient-play Jacobian are always symmetric:        *)
(* D^T Q D is symmetric whenever Q is symmetric, for ANY D.             *)
(*                                                                     *)
(* Corresponds to: sources/disonancia-reglas.md, section 8.2            *)
(* ("ERROR, corregido 2026-07-28"), the algebraic core of the           *)
(* correction. That correction shows A_PP = A_EE = 0 identically for    *)
(* the whole family of gradient-play LQ constructions in section 8.1,   *)
(* overturning an earlier (wrong) claim that A_PP, A_EE could be made   *)
(* nonzero and independent. The prose argument there invokes Clairaut/  *)
(* Schwarz (mixed partials of a smooth scalar commute); THIS file       *)
(* proves the sharper, purely algebraic fact underneath it, with no     *)
(* calculus at all: for J_PP = -D^T Q D (D the 2x2 sensitivity block,   *)
(* Q the 2x2 symmetric weight of F_P), J_PP is symmetric for EVERY D,   *)
(* not just at a fixed point or for a special D -- so A_PP :=           *)
(* (1/2)(J_PP - J_PP^T) is exactly 0, always, regardless of what D is.  *)
(*                                                                     *)
(* What THIS file proves: for 2x2 real matrices D=(d11,d12,d21,d22) and *)
(* Q=(q11,q12,q21,q22) with Q symmetric (q12=q21), the off-diagonal     *)
(* entries of D^T Q D coincide: (D^T Q D)_12 = (D^T Q D)_21. Shown by   *)
(* direct computation: (D^T Q D)_12 - (D^T Q D)_21 = (q12-q21)*det(D),  *)
(* which is the second lemma below (kept separate because it is the    *)
(* general mechanism -- it explains WHY symmetric Q is exactly the      *)
(* right and only hypothesis needed, with no assumption on D at all,    *)
(* not even invertibility).                                             *)
(* NOT attempted: the general n x n case (would need a matrix library   *)
(* this project doesn't carry, same gap already logged for              *)
(* PopoviciuVarianceBound.v and AttentionFixedPointMultiplicityN3.v);    *)
(* the rank(A_PE)<=1 empirical finding of section 8.5, which is a       *)
(* different, harder claim                                              *)
(* not yet reduced to elementary algebra.                                *)
(*                                                                     *)
(* Verification status: no native coqc available in this session; run   *)
(* `check.sh theories/DisonanciaBlockSymmetry.v` before relying on any   *)
(* Qed.                                                                  *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

(* D^T Q D, entry (1,2), for 2x2 D and Q. *)
Definition DtQD12 (d11 d12 d21 d22 q11 q12 q21 q22 : R) : R :=
  d11 * (q11 * d12 + q12 * d22) + d21 * (q21 * d12 + q22 * d22).

(* D^T Q D, entry (2,1). *)
Definition DtQD21 (d11 d12 d21 d22 q11 q12 q21 q22 : R) : R :=
  d12 * (q11 * d11 + q12 * d21) + d22 * (q21 * d11 + q22 * d21).

(* The general mechanism: the (1,2)-(2,1) gap is exactly (q12-q21)*det(D),
   for ANY D -- no invertibility, no fixed point, nothing assumed on D. *)
Lemma DtQD_gap_is_asymmetry_times_det :
  forall d11 d12 d21 d22 q11 q12 q21 q22 : R,
    DtQD12 d11 d12 d21 d22 q11 q12 q21 q22
    - DtQD21 d11 d12 d21 d22 q11 q12 q21 q22
    = (q12 - q21) * (d11 * d22 - d12 * d21).
Proof.
  intros. unfold DtQD12, DtQD21. ring.
Qed.

(* The theorem actually used in the correction: Q symmetric (q12=q21)
   forces D^T Q D symmetric, for every D whatsoever. This is the exact
   fact behind A_PP = 0: J_PP = -D_P^T Q_P D_P with Q_P symmetric, so
   J_PP is symmetric, so A_PP = (1/2)(J_PP - J_PP^T) = 0. *)
Theorem DtQD_symmetric_when_Q_symmetric :
  forall d11 d12 d21 d22 q11 q12 q21 q22 : R,
    q12 = q21 ->
    DtQD12 d11 d12 d21 d22 q11 q12 q21 q22
    = DtQD21 d11 d12 d21 d22 q11 q12 q21 q22.
Proof.
  intros d11 d12 d21 d22 q11 q12 q21 q22 Hsym.
  subst q12. unfold DtQD12, DtQD21. ring.
Qed.

(* Corollary in the disonancia notation: with A_PP := (1/2)(J_PP - J_PP^T)
   and J_PP_12 := -DtQD12, J_PP_21 := -DtQD21 (so J_PP is exactly
   -D^T Q D), the antisymmetric part's only free entry is identically 0
   whenever Q is symmetric. Since a 2x2 antisymmetric matrix is
   determined entirely by its (1,2) entry, this says A_PP = 0 as a
   matrix, not just "one entry happens to vanish". *)
Corollary APP_entry_vanishes :
  forall d11 d12 d21 d22 q11 q12 q21 q22 : R,
    q12 = q21 ->
    (1/2) * (- DtQD12 d11 d12 d21 d22 q11 q12 q21 q22
              - (- DtQD21 d11 d12 d21 d22 q11 q12 q21 q22)) = 0.
Proof.
  intros d11 d12 d21 d22 q11 q12 q21 q22 Hsym.
  subst q12. unfold DtQD12, DtQD21. ring.
Qed.
