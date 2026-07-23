(**********************************************************************)
(* Potential vs. rotational: the two regimes are mutually exclusive.   *)
(*                                                                     *)
(* Backbone of the 3rd-order lead in sources/kl-filter-sc.md §7:       *)
(* the fast KL filter ALWAYS has a scalar potential (free energy F,    *)
(* GibbsVariationalKL.KL2_nonneg), so the "self-improvement is         *)
(* attention one floor up" recursion (Apéndice H.12 / delta-rule       *)
(* Candidate B) survives exactly when the SLOW rule-game is also a     *)
(* gradient, i.e. its Jacobian J = S_J + A has A = 0 (symmetric,       *)
(* Proposición 7(iii) + Poincaré lemma).  This file proves the exact   *)
(* obstruction: the pure-rotational Reina-Roja regime (Definición 9,   *)
(* complex eigenvalues, disc < 0) is INCOMPATIBLE with a symmetric     *)
(* Jacobian -- so no scalar potential can exist there.                 *)
(*                                                                     *)
(* Characteristic discriminant of a 2x2 real matrix [[a,b],[c,d]]:     *)
(*   disc = tr^2 - 4 det = (a+d)^2 - 4(ad - bc) = (a-d)^2 + 4 b c.     *)
(* Symmetric part is J; antisymmetric part A = 0  iff  b = c.          *)
(* Complex (non-real) eigenvalues  iff  disc < 0.                      *)
(*                                                                     *)
(* Verification status: COMPILES CLEAN via jsCoq                       *)
(* (`check.sh theories/PotentialRotationalSplit.v`), 0 Admitted,       *)
(* 2026-07-23.                                                         *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section PotentialRotational.

(* A square is nonnegative (nra needs this spelled out via Rle_0_sqr).   *)
Lemma sq_nonneg : forall x : R, 0 <= x * x.
Proof. intro x. pose proof (Rle_0_sqr x) as H. unfold Rsqr in H. exact H. Qed.

(* Characteristic discriminant of [[a,b],[c,d]], in the (a-d)^2+4bc form. *)
Definition disc2 (a b c d : R) : R := (a - d) * (a - d) + 4 * b * c.

(* A = 0: the antisymmetric part of the Jacobian vanishes.  For a 2x2   *)
(* this is exactly b = c -- the game is a gradient field, S_J is the    *)
(* Hessian of a scalar potential (Prop 7(iii)).                         *)
Definition potential (b c : R) : Prop := b = c.

(* Rotational Reina-Roja: eigenvalues are complex (disc < 0), so the    *)
(* flow spirals/rotates -- Definición 9 adds tr <= 0; disc < 0 alone is *)
(* the rotation itself (the imaginary part that no gradient can have).  *)
Definition rotational (a b c d : R) : Prop := disc2 a b c d < 0.

(* Core lemma: a symmetric real 2x2 matrix has real eigenvalues         *)
(* (disc >= 0).  "A potential game never rotates."                      *)
Lemma potential_disc_nonneg :
  forall a b d, disc2 a b b d >= 0.
Proof.
  intros a b d. unfold disc2.
  pose proof (sq_nonneg (a - d)). pose proof (sq_nonneg b). lra.
Qed.

(* Core lemma: rotation forces asymmetry.  If the eigenvalues are       *)
(* complex, the off-diagonal entries cannot be equal -- A <> 0.         *)
Lemma rotational_implies_asymmetric :
  forall a b c d, rotational a b c d -> b <> c.
Proof.
  intros a b c d H Heq. unfold rotational, disc2 in H.
  subst c. pose proof (sq_nonneg (a - d)). pose proof (sq_nonneg b). lra.
Qed.

(* The headline: the two regimes are mutually exclusive.                *)

Theorem potential_excludes_rotation :
  forall a b c d, potential b c -> ~ rotational a b c d.
Proof.
  intros a b c d Hpot Hrot. unfold potential in Hpot. subst c.
  unfold rotational, disc2 in Hrot.
  pose proof (sq_nonneg (a - d)). pose proof (sq_nonneg b). lra.
Qed.

Theorem rotation_excludes_potential :
  forall a b c d, rotational a b c d -> ~ potential b c.
Proof.
  intros a b c d Hrot Hpot. unfold potential in Hpot.
  apply (rotational_implies_asymmetric a b c d Hrot). exact Hpot.
Qed.

(* ================================================================== *)
(* Dynamic counterpart: "dynamic KL" as a Lyapunov function.          *)
(*                                                                    *)
(* Along the linearized flow x' = M x, the quadratic Lyapunov         *)
(* V = 1/2 |x|^2 obeys  dV/dt = x . (M x) = quadform(M)(x).           *)
(* The free-energy / KL descent picture is dynamic: it dissipates     *)
(* exactly in the potential regime and is CONSERVED (flat) in the     *)
(* rotational Reina-Roja regime -- so the rule-game cycles instead of *)
(* converging.  These two lemmas are the time-extended split.         *)
(* ================================================================== *)

(* x . (M x) for M = [[m11,m12],[m21,m22]] applied to (x,y). *)
Definition quadform (m11 m12 m21 m22 x y : R) : R :=
  m11 * x * x + (m12 + m21) * x * y + m22 * y * y.

(* Rotational field A = [[0,k],[-k,0]] (antisymmetric): dV/dt = 0.    *)
(* The Lyapunov / dynamic-KL quantity is exactly conserved -- pure    *)
(* rotation, no dissipation, no convergence.                          *)
Lemma antisym_conserves : forall k x y, quadform 0 k (- k) 0 x y = 0.
Proof. intros k x y. unfold quadform. ring. Qed.

(* Symmetric positive-definite field S = [[a,b],[b,d]] (Sylvester:    *)
(* a>0, ad-b^2>0): x^T S x >= 0, so the gradient flow x' = -S x has   *)
(* dV/dt = -x^T S x <= 0 -- the potential regime strictly dissipates. *)
Lemma sympd_nonneg : forall a b d x y,
  a > 0 -> a * d - b * b > 0 -> 0 <= quadform a b b d x y.
Proof.
  intros a b d x y Ha Hdet.
  apply (Rmult_le_reg_l a); [exact Ha |].
  rewrite Rmult_0_r. unfold quadform.
  pose proof (sq_nonneg (a * x + b * y)) as H1.
  pose proof (sq_nonneg y) as H2.
  assert (Hkey : a * (a * x * x + (b + b) * x * y + d * y * y)
               = (a * x + b * y) * (a * x + b * y) + (a * d - b * b) * (y * y))
    by ring.
  nra.
Qed.

End PotentialRotational.
