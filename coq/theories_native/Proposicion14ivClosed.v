From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra spectral.
From mathcomp.real_closed Require Import complex.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.
Require Import Libertad.GramSchmidtStep.
Require Import Libertad.RealSpectralInduction.
Require Import Libertad.PositiveDefiniteInverseSqrt.
Require Import Libertad.GeneralizedEigenvalueMetric.
Require Import Libertad.AntisymmetricDeterminantIdentity.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Theorem proposicion14iv_closed n (S : 'M[R]_n.+1) (HS : S^T = S)
  (HPD : forall x : 'rV[R]_n.+1, x != 0 -> 0 < dotv n.+1 (x *m S) x)
  (A : 'M[R]_n.+1) (HA : forall i j, A i j = - A j i) :
  exists ms : seq R,
  \det (S + A) = \det S * \prod_(m <- ms) (1 + m ^+ 2).
Proof.
have [B [Dg [HBBT HBSBT]]] := real_spectral_theorem n.+1 S HS.
have H : exists ms : seq R, \det (S + A) = \det S * \prod_(m <- ms) (1 + m ^+ 2).
  by apply: proposicion14iv_determinant_identity; eauto using ltn0Sn.
exact: H.
Qed.
