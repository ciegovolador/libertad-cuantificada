(**********************************************************************)
(* Is db/dp=0 at the zero-diagonal attention instance a NEW rank        *)
(* degeneracy of the Fisher information / free-energy Hessian, on top   *)
(* of the generic simplex-rank-deficiency -- or does it reduce to that  *)
(* generic fact plus elementary Euclidean orthogonality?                *)
(*                                                                       *)
(* Corresponds to:                                                      *)
(*   sources/gamma-lambda-zero-diagonal-criterion.md, dated section      *)
(*   "2026-07-27 -- Fisher/Hessian rank check at the zero-diagonal       *)
(*   instance" (appended after this file).                              *)
(*   coq/theories/ZeroDiagonalAttentionInstance.v (the C=(1,-1,0),       *)
(*   V=(1,1,-2), T=1 instance whose db/dp(0)=0 motivates this file).     *)
(*   coq/theories/FluctuationDissipation.v (the general-N Cov_w(V,C)     *)
(*   identity this file's Sigma_w specializes at uniform weights).       *)
(*                                                                       *)
(* Setup: for N=3 regions, the free-energy Hessian / Fisher information  *)
(* matrix of the softmax categorical distribution w.r.t. the natural     *)
(* parameters (logits) is Sigma_w = diag(w) - w w^T.  At the zero-       *)
(* diagonal instance's fixed point p*=0, w collapses to uniform          *)
(* (1/3,1/3,1/3), so entrywise (constant w=1/3):                         *)
(*   (Sigma_w x)_i = w_i*(x_i - sum_j w_j x_j) = (1/3)*(x_i - mean(x)).   *)
(*                                                                        *)
(* Proved here, as explicit scalar triples (matching the style of        *)
(* ZeroDiagonalAttentionInstance.v, no external matrix library):         *)
(*                                                                        *)
(*  1. kernel_iff_constant: Sigma_w x = 0 (all three components) iff      *)
(*     x0=x1=x2.  Ker(Sigma_w) = span(1,1,1) EXACTLY -- the generic       *)
(*     simplex-rank-deficiency (rank N-1=2, not N=3), true for ANY        *)
(*     uniform-weight categorical distribution, not special to this      *)
(*     instance.  Recorded concretely for N=3 here.                      *)
(*                                                                        *)
(*  2. eigen_meanzero: if mean(x)=0 then Sigma_w x = (1/3)*x exactly --   *)
(*     i.e. Sigma_w restricted to the mean-zero hyperplane (complement    *)
(*     of the kernel) is ISOTROPIC (a scalar multiple of the identity)    *)
(*     AT THE UNIFORM POINT specifically.                                 *)
(*                                                                        *)
(*  3. C_not_in_kernel: the instance's C=(1,-1,0) is NOT in the kernel    *)
(*     (C0=1<>C1=-1 rules out x0=x1=x2) -- it is instead an EIGENVECTOR   *)
(*     of the full-rank eigenvalue 1/3 (via eigen_meanzero, since         *)
(*     mean(C)=0).  This is the opposite of an additional degeneracy.     *)
(*                                                                        *)
(*  4. isotropic_bilinear (general mean-zero x,y): x^T Sigma_w y =        *)
(*     (1/3)*(ordinary Euclidean dot product x.y).  Instantiated at       *)
(*     C,V: CV_bilinear_zero, matching the already-known scalar           *)
(*     Cov_w(C,V)=0 (FluctuationDissipation.v) but showing exactly WHY:   *)
(*     it reduces to C.V=0 (elementary arithmetic: 1*1+(-1)*1+0*(-2)=0)   *)
(*     via the isotropy fact (2)+(3), not to any extra kernel structure.  *)
(*                                                                        *)
(* VERDICT: db/dp=0 here is NOT a genuinely new/additional rank-          *)
(* deficiency of the Fisher matrix beyond the generic ker=span(1,1,1)     *)
(* fact -- C is a full-rank eigenvector, not a kernel vector.  It reduces *)
(* entirely to: (generic rank-(N-1) fact) + (isotropy of Sigma_w on the   *)
(* mean-zero hyperplane AT THE UNIFORM POINT) + (elementary orthogonality *)
(* C.V=0 given both are mean-zero).  A clean, fully-explained fact, but   *)
(* a restatement/composition of known structure, not a new degeneracy.    *)
(*                                                                        *)
(* Verification status: run `./check.sh                                   *)
(* theories/ZeroDiagonalFisherDegeneracy.v` (from coq/) before relying     *)
(* on any Qed here.                                                       *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section FisherDegeneracy.

(* --- Sigma_w = diag(w) - w w^T at constant uniform weight w=1/3 over    *)
(* three outcomes, applied entrywise to a triple x=(x0,x1,x2). ---        *)

Definition mean3 (x0 x1 x2 : R) : R := (x0 + x1 + x2) / 3.

Definition SigW0 (x0 x1 x2 : R) : R := (1/3) * (x0 - mean3 x0 x1 x2).
Definition SigW1 (x0 x1 x2 : R) : R := (1/3) * (x1 - mean3 x0 x1 x2).
Definition SigW2 (x0 x1 x2 : R) : R := (1/3) * (x2 - mean3 x0 x1 x2).

(* --- 1. Kernel of Sigma_w = span(1,1,1) exactly: the GENERIC simplex-   *)
(* rank-deficiency (rank N-1, not N), for ANY x, not special to this      *)
(* instance's C or V. --- *)

Lemma kernel_iff_constant (x0 x1 x2 : R) :
  (SigW0 x0 x1 x2 = 0 /\ SigW1 x0 x1 x2 = 0 /\ SigW2 x0 x1 x2 = 0)
  <-> (x0 = x1 /\ x1 = x2).
Proof.
  unfold SigW0, SigW1, SigW2, mean3.
  split.
  - intros [H0 [H1 H2]]. split; lra.
  - intros [H0 H1]. split; [| split]; lra.
Qed.

(* --- 2. Isotropy at the uniform point: on the mean-zero hyperplane,     *)
(* Sigma_w is exactly (1/3) times the identity. --- *)

Lemma eigen_meanzero (x0 x1 x2 : R) :
  mean3 x0 x1 x2 = 0 ->
  SigW0 x0 x1 x2 = (1/3) * x0 /\
  SigW1 x0 x1 x2 = (1/3) * x1 /\
  SigW2 x0 x1 x2 = (1/3) * x2.
Proof.
  unfold SigW0, SigW1, SigW2. intro H.
  split; [| split]; lra.
Qed.

(* --- 3. The bilinear form x^T Sigma_w y, for mean-zero x AND y, is      *)
(* exactly (1/3) times the ordinary Euclidean dot product x.y. --- *)

Lemma isotropic_bilinear (x0 x1 x2 y0 y1 y2 : R) :
  mean3 y0 y1 y2 = 0 ->
  x0 * SigW0 y0 y1 y2 + x1 * SigW1 y0 y1 y2 + x2 * SigW2 y0 y1 y2
  = (1/3) * (x0 * y0 + x1 * y1 + x2 * y2).
Proof.
  intro Hy.
  destruct (eigen_meanzero y0 y1 y2 Hy) as [E0 [E1 E2]].
  rewrite E0, E1, E2. field.
Qed.

End FisherDegeneracy.

(* ====================================================================== *)
(* The concrete zero-diagonal instance: C=(1,-1,0), V=(1,1,-2), T=1,      *)
(* same as ZeroDiagonalAttentionInstance.v (redefined here, self-         *)
(* contained, to avoid the documented cross-file "already exists" bug     *)
(* when inlining Require Libertad.* dependencies via check.sh). --- *)

Section ConcreteInstance.

Definition C0 : R := 1.
Definition C1 : R := -1.
Definition C2 : R := 0.

Definition V0 : R := 1.
Definition V1 : R := 1.
Definition V2 : R := -2.

(* Both C and V are mean-zero (needed: C by the (C,-C,0) family           *)
(* construction; V by the fixed-point condition mean(V)=0). --- *)

Lemma C_meanzero : mean3 C0 C1 C2 = 0.
Proof. unfold mean3, C0, C1, C2. lra. Qed.

Lemma V_meanzero : mean3 V0 V1 V2 = 0.
Proof. unfold mean3, V0, V1, V2. lra. Qed.

(* --- C is NOT in the kernel of Sigma_w (C0=1<>C1=-1 rules out           *)
(* x0=x1=x2) -- instead it is an eigenvector of the full-rank eigenvalue  *)
(* 1/3, the OPPOSITE of an additional degeneracy. --- *)

Theorem C_not_in_kernel :
  ~ (SigW0 C0 C1 C2 = 0 /\ SigW1 C0 C1 C2 = 0 /\ SigW2 C0 C1 C2 = 0).
Proof.
  intro H. apply kernel_iff_constant in H.
  destruct H as [H0 _]. unfold C0, C1 in H0. lra.
Qed.

Theorem Sigma_C_eigenvector :
  SigW0 C0 C1 C2 = (1/3) * C0 /\
  SigW1 C0 C1 C2 = (1/3) * C1 /\
  SigW2 C0 C1 C2 = (1/3) * C2.
Proof. apply eigen_meanzero, C_meanzero. Qed.

Theorem Sigma_V_eigenvector :
  SigW0 V0 V1 V2 = (1/3) * V0 /\
  SigW1 V0 V1 V2 = (1/3) * V1 /\
  SigW2 V0 V1 V2 = (1/3) * V2.
Proof. apply eigen_meanzero, V_meanzero. Qed.

(* --- The ordinary Euclidean dot product C.V is zero (elementary         *)
(* arithmetic: 1*1 + (-1)*1 + 0*(-2) = 0). --- *)

Theorem CV_dot_zero : C0 * V0 + C1 * V1 + C2 * V2 = 0.
Proof. unfold C0, C1, C2, V0, V1, V2. lra. Qed.

(* --- The headline: C^T Sigma_w V = 0, and by isotropic_bilinear this    *)
(* is EXACTLY (1/3)*(C.V), which is 0 purely because C.V=0 -- no          *)
(* reference to any kernel/rank structure beyond ordinary orthogonality.  *)
(* Matches the already-known scalar Cov_w(C,V)=0                          *)
(* (FluctuationDissipation.v instantiated at uniform w), now derived via  *)
(* the explicit N=3 matrix and shown to be nothing more than C.V=0. --- *)

Theorem CV_bilinear_zero :
  C0 * SigW0 V0 V1 V2 + C1 * SigW1 V0 V1 V2 + C2 * SigW2 V0 V1 V2 = 0.
Proof.
  rewrite (isotropic_bilinear C0 C1 C2 V0 V1 V2 V_meanzero).
  rewrite CV_dot_zero. ring.
Qed.

(* --- Packaged corollary: the full characterization in one statement --- *)
Corollary zero_diagonal_fisher_degeneracy :
  (~ (SigW0 C0 C1 C2 = 0 /\ SigW1 C0 C1 C2 = 0 /\ SigW2 C0 C1 C2 = 0)) /\
  (SigW0 C0 C1 C2 = (1/3) * C0 /\ SigW1 C0 C1 C2 = (1/3) * C1 /\
   SigW2 C0 C1 C2 = (1/3) * C2) /\
  (C0 * SigW0 V0 V1 V2 + C1 * SigW1 V0 V1 V2 + C2 * SigW2 V0 V1 V2 = 0).
Proof.
  split; [exact C_not_in_kernel |].
  split; [exact Sigma_C_eigenvector |].
  exact CV_bilinear_zero.
Qed.

End ConcreteInstance.
