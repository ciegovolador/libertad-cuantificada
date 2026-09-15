(**********************************************************************)
(* Proposicion 21(ii) -- affine-rule robustness, positivity half.       *)
(*                                                                     *)
(* Corresponds to:                                                     *)
(*   manuscript/paper.md, Apendice L.4 (Robustez incondicional para     *)
(*   reglas lineales), Proposicion 21(ii); and                          *)
(*   sources/ca-bridge-noise-operator-fourier-analysis-2026-09-01.md.  *)
(*                                                                     *)
(* Context: Proposicion 21(i) (paper.md) shows the cube-key softmax     *)
(* kernel is exactly the Bonami-Beckner noise operator T_rho on         *)
(* Boolean functions, rho := tanh(1/(n*T)), acting diagonally on the    *)
(* rule's Fourier-Walsh spectrum:                                       *)
(*   b(T) = sum_U phihat(U) * rho^|U| * chi_U(istar).                   *)
(* For an affine/linear rule (Apendice F.4: 90, 150 -- Fourier mass      *)
(* concentrated on a single level U0 of size s), this collapses to       *)
(*   b(T) / phi(istar) = rho^s,                                         *)
(* and the paper's headline claim is that this is STRICTLY POSITIVE for  *)
(* every T>0 -- no threshold needed, unlike the general Proposicion      *)
(* 16(iii) bound, which only holds below a threshold. This file          *)
(* mechanizes exactly that positivity conclusion, rho^s > 0 for n>0,     *)
(* T>0, s:nat, GIVEN the factorization                                   *)
(* identity of (i) as an established mathematical fact (paper.md's own   *)
(* proof of (i), Apendice L.4) -- (i) itself is NOT re-derived here      *)
(* (that would need a from-scratch finite Boolean-Fourier-analysis       *)
(* library in Coq, not present in this project and out of scope for      *)
(* this pass; see the scope note at the end of this header).             *)
(*                                                                     *)
(* Key reuse: mytanh and tanh_pos (mytanh x > 0 for x > 0) already exist *)
(* in Libertad.HopfieldResidualInstability -- this is the SAME mytanh    *)
(* RelaxationContraction.v/RelaxationGlobalContraction.v build on for an *)
(* unrelated contraction argument. This file is the first place          *)
(* tanh_pos itself (not just mytanh_derivable) gets reused for a new      *)
(* result. rho := mytanh(1/(n*T)) here, matching the paper's own          *)
(* notation exactly.                                                     *)
(*                                                                     *)
(* What is proved:                                                       *)
(*  - `theta_pos`: 1/(n*T) > 0 for n>0, T>0 (elementary).                 *)
(*  - `rho_pos`: mytanh(1/(n*T)) > 0, via tanh_pos + theta_pos.           *)
(*  - `pow_pos_custom`: 0<x -> 0<x^s for any s:nat, proved from scratch   *)
(*    by induction (not relying on an unverified stdlib lemma name).      *)
(*  - `rho_pow_pos`: THE HEADLINE -- rho^s > 0 for every n>0, T>0, s:nat, *)
(*    i.e. Proposicion 21(ii)'s positivity conclusion in full generality  *)
(*    over T (unconditional, matching the paper's para-todo-T>0 claim,  *)
(*    not a T<T* threshold).                                             *)
(*                                                                     *)
(* Scope, stated honestly: this mechanizes the CONCLUSION of (ii)         *)
(* (rho^s>0 for all T>0) contingent on the paper's own prose proof of     *)
(* the factorization identity (i) that connects rho^s to the actual      *)
(* ratio b(T)/phi(istar) -- matching this project's own established      *)
(* pattern of building mechanized results on top of prose-level facts     *)
(* taken as given when re-deriving them would require infrastructure     *)
(* out of scope for the current pass (e.g. Teorema 1's P>-0 existence,    *)
(* imported as a standard fact from control theory, same status here     *)
(* for the Fourier-analysis identity). (i) itself, and (iii) (the         *)
(* necessary-condition half), remain unmechanized -- sources/            *)
(* coq-verification-table.md tracks this precisely.                      *)
(*                                                                     *)
(* Verification status: COMPILES CLEAN via ./check.sh, 0 Admitted,        *)
(* 2026-09-02.                                                            *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Open Scope R_scope.

Lemma pow_pos_custom (x : R) (Hx : 0 < x) (s : nat) : 0 < x ^ s.
Proof.
  induction s as [| s IH].
  - simpl. lra.
  - simpl. apply Rmult_lt_0_compat; [exact Hx | exact IH].
Qed.

Section Proposicion21ii.

Variable n T : R.
Hypothesis Hn : n > 0.
Hypothesis HT : T > 0.

Definition theta : R := 1 / (n * T).

Lemma theta_pos : theta > 0.
Proof.
  unfold theta, Rdiv.
  apply Rmult_lt_0_compat.
  - lra.
  - apply Rinv_0_lt_compat. apply Rmult_lt_0_compat; [exact Hn | exact HT].
Qed.

Definition rho : R := mytanh theta.

Theorem rho_pos : rho > 0.
Proof.
  unfold rho. apply tanh_pos. apply theta_pos.
Qed.

Theorem rho_pow_pos (s : nat) : 0 < rho ^ s.
Proof.
  apply pow_pos_custom. apply rho_pos.
Qed.

End Proposicion21ii.
