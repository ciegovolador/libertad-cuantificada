(** * Eigenvalues of a real antisymmetric matrix are purely imaginary

    Building block for Proposicion 14(iv) (todo m, autovalores de una matriz
    antisimetrica en la metrica de S_J): the paper's own claim is that the
    determinant identity det J = det S_J * prod_k(1+mu_k^2) uses eigenvalues
    +-i*mu_k of a real antisymmetric matrix -- i.e. that such eigenvalues are
    ALWAYS purely imaginary. That fact itself was never mechanized anywhere
    in this project; this file closes exactly that piece, newly enabled by
    installing rocq-mathcomp-real-closed (opam switch [libertad-coq]) for
    its [complex.v]: R[i] over Coq.Reals.R is a genuine numClosedFieldType
    (R is already an rcfType per [Rstruct.v]), which is what
    [mathcomp/algebra/spectral.v]'s eigenvalue theory needs and which this
    WASM-only project could never provide (no complex numbers at all,
    confirmed against [PsdRepeller.v]'s own header).

    Proof idea (elementary, no spectral decomposition needed -- just one
    eigenvector and a sum swap): for a real antisymmetric A embedded into
    C := R[i], any eigenvalue a with eigenvector v (row vector, v *m Ac =
    a *: v, v <> 0) satisfies, writing dot := sum_i v_i * (v_i)^*  (real,
    positive since v <> 0):

      lhs  := sum_i (v *m Ac)_i * (v_i)^*  = a * dot
      rhs' := sum_i v_i * ((v *m Ac)_i)^*  = a^* * dot

    but expanding both as double sums over the matrix entries and swapping
    the two summation indices in rhs' turns it into exactly -lhs, using
    ONLY A's antisymmetry (A i j = - A j i) and that A's entries are real
    (so they equal their own conjugate once embedded). Hence a^* * dot =
    - a * dot, and dot > 0 forces a^* = -a, i.e. Re a = 0.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq],
    with [rocq-mathcomp-real-closed] installed (2026-08-22, specifically for
    this file). Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle) --
    same status as every other file in this directory.

    Verification: `coqc -R . Libertad AntisymmetricPurelyImaginary.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
From mathcomp.real_closed Require Import complex.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section AntisymmetricPurelyImaginary.

Variable n : nat.
Local Notation C := R[i].

Variable A : 'M[R]_n.
Hypothesis Aantisym : forall i j, A i j = - A j i.

Definition Ac : 'M[C]_n := map_mx (real_complex R) A.

Lemma Ac_antisym i j : Ac i j = - Ac j i.
Proof. by rewrite /Ac !mxE Aantisym rmorphN. Qed.

Lemma Ac_real i j : (Ac i j)^* = Ac i j.
Proof.
rewrite /Ac mxE; apply: conj_Creal; apply/complex_realP.
by exists (A i j).
Qed.

Theorem antisym_eigenvalue_purely_imaginary (a : C) (v : 'rV[C]_n) :
  v *m Ac = a *: v -> v != 0 -> a + a^* = 0.
Proof.
move=> Hv Hv0.
have Hpt : forall i, (v *m Ac) 0 i = a * v 0 i.
  by move=> i; rewrite Hv mxE.
pose dot : C := \sum_i v 0 i * (v 0 i)^*.
have Hdot_ge0 : forall i, 0 <= v 0 i * (v 0 i)^*.
  by move=> i; rewrite mul_conjC_ge0.
have [i0 Hi0] : exists i, v 0 i != 0 by apply/rV0Pn.
have Hdot_gt0 : 0 < dot.
  rewrite /dot (bigD1 i0) //= ltr_wpDr// ?mul_conjC_gt0//.
  by apply: sumr_ge0 => i _; exact: Hdot_ge0.
have Hdot_neq0 : dot != 0 by rewrite lt0r_neq0.
(* lhs = sum_i (v *m Ac)_i * (v_i)^* = a * dot *)
have Hlhs : \sum_i (v *m Ac) 0 i * (v 0 i)^* = a * dot.
  rewrite mulr_sumr; apply: eq_bigr => i _.
  by rewrite Hpt mulrA.
(* rhs' = sum_i v_i * ((v *m Ac)_i)^* = a^* * dot *)
have Hrhs : \sum_i v 0 i * ((v *m Ac) 0 i)^* = a^* * dot.
  rewrite mulr_sumr; apply: eq_bigr => i _.
  by rewrite Hpt rmorphM mulrCA.
(* the antisymmetry + sum-swap step: Hrhs's LHS = - Hlhs's LHS *)
have Hswap : \sum_i v 0 i * ((v *m Ac) 0 i)^* = - \sum_i (v *m Ac) 0 i * (v 0 i)^*.
  have Hconj : forall i, ((v *m Ac) 0 i)^* = \sum_j (v 0 j)^* * Ac j i.
    move=> i; rewrite mxE raddf_sum /=; apply: eq_bigr => j _.
    rewrite rmorphM; congr (_ * _).
    rewrite /Ac mxE; apply: conj_Creal; apply/complex_realP.
    by exists (A j i).
  under eq_bigr => i _ do rewrite Hconj mulr_sumr.
  rewrite exchange_big /=.
  rewrite -sumrN; apply: eq_bigr => i _.
  rewrite mxE mulr_suml -sumrN; apply: eq_bigr => k _.
  rewrite (Ac_antisym i k) !mulrN mulrA; congr (- _); exact: mulrAC.
rewrite Hlhs Hrhs in Hswap.
have Hkey : (a^* + a) * dot = 0.
  by rewrite mulrDl Hswap addNr.
have Hsum0 : a^* + a = 0.
  apply/eqP; move: Hkey => /eqP; rewrite mulf_eq0 (negbTE Hdot_neq0) orbF //.
by rewrite addrC.
Qed.

End AntisymmetricPurelyImaginary.
