(**********************************************************************)
(* Proposicion 20 (el test de dos niveles, caso vectorial), Apendice B: *)
(* part (d) of the general "Principio (medicion por perturbacion,       *)
(* forma general)", specialized to Gamma(v):=Du(v) -- the vectorized     *)
(* generalization of gamma=u'(v) (Definicion 4, libertad-de-meta,        *)
(* L(v):=1-gamma(v)). When dim(v)=dim(u)=n (Gamma square), Gamma = S+A    *)
(* (symmetric/antisymmetric split), citing Proposicion 5 verbatim --     *)
(* "cita la Proposicion 5, no se re-prueba" is the paper's own text.     *)
(* This file makes that citation literal: BendixsonGeneralDim.v's        *)
(* Section Bendixson is already stated for a FREE S, A (not tied to the  *)
(* rules-layer name "J"), so every fact below is a direct instantiation, *)
(* essentially no new proof content for the eigenvalue-bound half.       *)
(*                                                                       *)
(* New content here (the margin/regime half, not previously mechanized): *)
(* the margin identity w^T(I-Gamma)w = 1 - w^T S w (the antisymmetric     *)
(* part never touches a quadratic form -- qform_antisym_zero, cited),    *)
(* and the three-regime classification via Rayleigh bounds on S alone    *)
(* (quad_ub/quad_lb taken as hypotheses, matching                        *)
(* LyapunovRayleighSandwich.v's convention -- a bound is assumed, not     *)
(* derived from a full spectral decomposition, since this project has    *)
(* deliberately avoided complex spectral theory for real matrices        *)
(* throughout).                                                          *)
(*                                                                       *)
(* Covers only part (d) of the Principio. NOT covered here: (a) is a     *)
(* one-line algebraic remark (infinitely many affine K match one data    *)
(* point) that adds no mechanized value disconnected from the S+A        *)
(* content, skipped rather than forced into a theorem; (b) needs a       *)
(* genuine multivariate (Frechet) differentiability primitive this       *)
(* project has never built; (c) -- the vector TFC / averaged-Jacobian    *)
(* identity that is Proposicion 20's own headline claim -- needs a real  *)
(* Riemann integral of a matrix-valued path, also unbuilt. Both are      *)
(* scoped as their own separate efforts, not attempted here. The         *)
(* paper's own text for Proposicion 20 ends "No formalizado en Coq en    *)
(* este pase" -- this file closes part (d) of that gap, not the whole    *)
(* Proposicion.                                                          *)
(*                                                                       *)
(* Verified numerically against sources/rango-generacion-bisimulacion-   *)
(* entre-reglas-y-gamma.md's own derivation (Bendixson-reuse algebra to  *)
(* 1e-15) before this file was written, per this project's standing      *)
(* discipline.                                                           *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.BendixsonGeneralDim.
Open Scope R_scope.

Section MedicionPorPerturbacionParteD.

Variable n : nat.
Variable S A : nat -> nat -> R.
Hypothesis HS_sym : forall i j, S i j = S j i.
Hypothesis HA_antisym : forall i j, A i j = - A j i.

(* Gamma := Du(v), the vectorized libertad-de-meta coupling -- literally
   BendixsonGeneralDim.v's J, applied here to the effort layer instead of
   the rules layer, matching the paper's own reading of part (d). *)
Definition Gamma : nat -> nat -> R := J S A.

(* ---- the margin identity: w^T(I-Gamma)w = 1 - w^T S w --------------- *)

Definition margin (w : nat -> R) : R := nsq n w - qform n Gamma w.

Lemma qform_Gamma_split (w : nat -> R) :
  qform n Gamma w = qform n S w + qform n A w.
Proof.
  unfold qform, Gamma, J, dotp, mv.
  rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros i _.
  rewrite <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_plus.
  apply sum_f_R0_ext. intros j _. ring.
Qed.

Theorem margin_eq_S (w : nat -> R) : margin w = nsq n w - qform n S w.
Proof.
  unfold margin. rewrite qform_Gamma_split.
  rewrite (qform_antisym_zero n A HA_antisym w). ring.
Qed.

(* ---- three-regime classification via Rayleigh bounds on S, matching  *)
(*      LyapunovRayleighSandwich.v's quad_ub/quad_lb convention: a       *)
(*      bound on S's quadratic form is taken as hypothesis rather than   *)
(*      derived from S's full spectrum. -------------------------------- *)

Definition quad_ub (M : nat -> nat -> R) (b : R) : Prop :=
  forall v : nat -> R, qform n M v <= b * nsq n v.
Definition quad_lb (M : nat -> nat -> R) (c : R) : Prop :=
  forall v : nat -> R, c * nsq n v <= qform n M v.

(* every direction free: margin strictly positive *)
Theorem regimen_libre (b : R) (Hb : quad_ub S b) (Hb1 : b < 1)
    (w : nat -> R) (Hw_pos : 0 < nsq n w) :
  0 < margin w.
Proof. rewrite margin_eq_S. pose proof (Hb w) as H. nra. Qed.

(* every direction captive: margin strictly negative *)
Theorem regimen_cautivo (c : R) (Hc : quad_lb S c) (Hc1 : 1 < c)
    (w : nat -> R) (Hw_pos : 0 < nsq n w) :
  margin w < 0.
Proof. rewrite margin_eq_S. pose proof (Hc w) as H. nra. Qed.

(* ---- eigenvalue real/imaginary-part bounds for Gamma: literal reuse  *)
(*      of Proposicion 5's Bendixson bound, "la misma dicotomia          *)
(*      contraccion/rotacion aplicada al esfuerzo en vez de al juego     *)
(*      de reglas" (paper.md, Apendice B). Not re-proved -- these two    *)
(*      theorems are direct citations of bendixson_real_part /           *)
(*      bendixson_imag_part with Gamma's own S, A. ---------------------- *)

Variables a b : R.
Variables x y : nat -> R.
Hypothesis Hre : forall i, mv n Gamma x i = a * x i - b * y i.
Hypothesis Him : forall i, mv n Gamma y i = b * x i + a * y i.
Hypothesis Hxy_pos : 0 < nsq n x + nsq n y.

Variables lam_min_S lam_max_S : R.
Hypothesis HS_lb : forall v, lam_min_S * nsq n v <= qform n S v.
Hypothesis HS_ub : forall v, qform n S v <= lam_max_S * nsq n v.

Variable opA : R.
Hypothesis HopA_nonneg : 0 <= opA.
Hypothesis HA_opnorm : opnorm2_le n A (opA * opA).

Theorem gamma_bendixson_real_part :
  lam_min_S * (nsq n x + nsq n y) <= a * (nsq n x + nsq n y) <= lam_max_S * (nsq n x + nsq n y).
Proof. eapply bendixson_real_part; eassumption. Qed.

Theorem gamma_bendixson_imag_part : - opA <= b <= opA.
Proof. eapply bendixson_imag_part; eassumption. Qed.

End MedicionPorPerturbacionParteD.
