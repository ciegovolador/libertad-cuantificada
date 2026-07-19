(**********************************************************************)
(* The zero-diagonal 2x2 eigenvalue fact underlying the gamma/lambda   *)
(* bridge (Proposición 3(i), and its structural generalization).       *)
(*                                                                     *)
(* Corresponds to: sources/gamma-lambda-zero-diagonal-criterion.md.    *)
(*                                                                     *)
(* Context: paper.md's Proposición 3(i) states that for                *)
(* M=[[0,a],[c,0]], the eigenvalues satisfy lambda^2=ac -- real        *)
(* (+-sqrt(ac)) if ac>=0, purely imaginary (+-i*sqrt(-ac)) if ac<0,    *)
(* with |lambda|=sqrt(|ac|) in both cases. The source file argues this  *)
(* algebra is generic to ANY 2x2 real matrix with zero diagonal (not   *)
(* tied to the affine persecution system specifically) -- this file    *)
(* formalizes exactly that generic fact, staying within Coq.Reals (no  *)
(* complex-number library used, matching this project's convention     *)
(* elsewhere): real/imaginary parts are tracked by hand as pairs of     *)
(* reals, and "modulus" is computed directly as sqrt(re^2+im^2).       *)
(*                                                                     *)
(* What is proved: the characteristic polynomial identity              *)
(* (tr=0, det=-ac, so char poly is lambda^2 - ac = 0), and the modulus  *)
(* fact |lambda|=sqrt(|ac|) case-split on sign(ac), NOT a general       *)
(* eigenvalue-existence theorem (existence of real vs. complex roots    *)
(* is immediate from the quadratic formula and not separately          *)
(* mechanized here -- only the modulus consequence is formalized,      *)
(* which is the fact the source file actually uses).                   *)
(*                                                                     *)
(* Verification status: no native coqc available in this session (no   *)
(* opam/coqc/docker found, confirmed absent). Hand-verified term by     *)
(* term. Run `check.sh theories/ZeroDiagonalGammaLambda.v` before       *)
(* relying on any Qed here.                                            *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section ZeroDiagonal2x2.

(* The 2x2 zero-diagonal matrix M=[[0,a],[c,0]]: characteristic        *)
(* polynomial trace/determinant. *)
Variable a c : R.

Definition trM : R := 0 + 0.
Definition detM : R := 0 * 0 - a * c.

Lemma trM_eq_0 : trM = 0.
Proof. unfold trM. ring. Qed.

Lemma detM_eq_neg_ac : detM = - (a * c).
Proof. unfold detM. ring. Qed.

(* Characteristic polynomial of M is lambda^2 - trM*lambda + detM,      *)
(* i.e. lambda^2 - a*c (using trM=0, detM=-ac) -- so lambda^2=ac        *)
(* exactly, matching Proposición 3(i) verbatim. *)
Theorem char_poly_gives_lambda_sq_eq_ac (lambda : R) :
  lambda * lambda - trM * lambda + detM = lambda * lambda - a * c.
Proof.
  rewrite trM_eq_0, detM_eq_neg_ac. ring.
Qed.

(* Case ac >= 0: real eigenvalues +-sqrt(ac), modulus sqrt(ac) = sqrt(|ac|). *)
Theorem modulus_real_case (Hac : a * c >= 0) :
  Rabs (sqrt (a * c)) = sqrt (Rabs (a * c)).
Proof.
  rewrite (Rabs_right (a * c)) by lra.
  rewrite (Rabs_right (sqrt (a * c))).
  - reflexivity.
  - apply Rle_ge, sqrt_pos.
Qed.

(* Case ac < 0: eigenvalues are purely imaginary, +-i*sqrt(-ac).        *)
(* Modulus of a purely imaginary number x*i is |x| = sqrt(x^2); here    *)
(* x := sqrt(-ac), so modulus = sqrt(-ac) = sqrt(|ac|) since ac<0.      *)
Theorem modulus_imaginary_case (Hac : a * c < 0) :
  sqrt (-(a * c)) = sqrt (Rabs (a * c)).
Proof.
  assert (Heq : Rabs (a * c) = - (a * c)) by (apply Rabs_left; lra).
  rewrite Heq. reflexivity.
Qed.

(* The headline fact, unified across both cases: the modulus of the    *)
(* eigenvalues of M is sqrt(|ac|), regardless of the sign of ac -- the  *)
(* generic algebraic content the source file generalizes beyond the    *)
(* affine persecution example to any zero-diagonal 2x2 Jacobian. *)
Theorem modulus_is_sqrt_abs_ac :
  (a * c >= 0 -> Rabs (sqrt (a * c)) = sqrt (Rabs (a * c))) /\
  (a * c < 0 -> sqrt (- (a * c)) = sqrt (Rabs (a * c))).
Proof.
  split.
  - exact modulus_real_case.
  - exact modulus_imaginary_case.
Qed.

End ZeroDiagonal2x2.

Section GammaIdentification.

(* The gamma-specific corollary: if additionally Jvu=1 (a=1, "persona   *)
(* traslada uno a uno"), then |lambda|=sqrt(|c|)=sqrt(|gamma|) with     *)
(* gamma:=c by Definición 3's own definition -- not a new identity,     *)
(* just the a=1 instance of the general fact above, matching           *)
(* Proposición 3(iv) exactly. *)
Variable gamma : R.

Theorem gamma_case_modulus :
  (gamma >= 0 -> Rabs (sqrt gamma) = sqrt (Rabs gamma)) /\
  (gamma < 0 -> sqrt (- gamma) = sqrt (Rabs gamma)).
Proof.
  pose proof (modulus_is_sqrt_abs_ac 1 gamma) as H.
  replace (1 * gamma) with gamma in H by ring.
  exact H.
Qed.

End GammaIdentification.
