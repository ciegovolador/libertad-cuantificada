(** * Eigenvalues of a real symmetric matrix are real

    Direct companion to [AntisymmetricPurelyImaginary.v] (same file, same
    session, 2026-08-22) and the next concrete step toward closing
    Proposicion 14(iv) in full: building S_J^{-1/2} needs a genuine real
    spectral decomposition of a symmetric positive-definite matrix, and the
    first thing that decomposition needs is that its eigenvalues -- a
    priori complex, once embedded into C := R[i] to even talk about
    "eigenvalue" via [mathcomp/algebra/spectral.v] -- are actually real.
    That fact was never mechanized in this project either, exactly the same
    gap [AntisymmetricPurelyImaginary.v]'s header describes for the
    antisymmetric case.

    Proof: identical technique, sign flipped. For real symmetric A (A i j =
    A j i, instead of = - A j i), embedded into Ac : 'M[C]_n, an eigenvalue
    a with eigenvector v (v <> 0) satisfies, with dot := sum_i v_i * v_i^*
    (real, positive):

      lhs  := sum_i (v *m Ac)_i * (v_i)^*  = a * dot
      rhs' := sum_i v_i * ((v *m Ac)_i)^*  = a^* * dot

    but now the antisymmetry-driven sign flip in the double-sum swap
    disappears (Ac i j = Ac j i, not - Ac j i), so rhs' = + lhs instead of
    - lhs. Hence a^* * dot = a * dot, and dot > 0 forces a^* = a, i.e.
    Im a = 0 -- a is real.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq],
    with [rocq-mathcomp-real-closed] installed (2026-08-22, same reason as
    [AntisymmetricPurelyImaginary.v] -- see that file's header). Does NOT
    compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad SymmetricRealEigenvalues.v`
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

Section SymmetricRealEigenvalues.

Variable n : nat.
Local Notation C := R[i].

Variable A : 'M[R]_n.
Hypothesis Asym : forall i j, A i j = A j i.

Definition Ac : 'M[C]_n := map_mx (real_complex R) A.

Lemma Ac_sym i j : Ac i j = Ac j i.
Proof. by rewrite /Ac !mxE Asym. Qed.

Lemma Ac_real i j : (Ac i j)^* = Ac i j.
Proof.
rewrite /Ac mxE; apply: conj_Creal; apply/complex_realP.
by exists (A i j).
Qed.

Theorem sym_eigenvalue_real (a : C) (v : 'rV[C]_n) :
  v *m Ac = a *: v -> v != 0 -> a^* = a.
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
(* the symmetry + sum-swap step: Hrhs's LHS = + Hlhs's LHS (no sign flip) *)
have Hswap : \sum_i v 0 i * ((v *m Ac) 0 i)^* = \sum_i (v *m Ac) 0 i * (v 0 i)^*.
  have Hconj : forall i, ((v *m Ac) 0 i)^* = \sum_j (v 0 j)^* * Ac j i.
    move=> i; rewrite mxE raddf_sum /=; apply: eq_bigr => j _.
    rewrite rmorphM; congr (_ * _).
    rewrite /Ac mxE; apply: conj_Creal; apply/complex_realP.
    by exists (A j i).
  under eq_bigr => i _ do rewrite Hconj mulr_sumr.
  rewrite exchange_big /=; apply: eq_bigr => i _.
  rewrite mxE mulr_suml; apply: eq_bigr => k _.
  by rewrite (Ac_sym i k) mulrA mulrAC.
rewrite Hlhs Hrhs in Hswap.
have Hkey : (a^* - a) * dot = 0.
  by rewrite mulrBl Hswap subrr.
have Hsub0 : a^* - a == 0.
  move: Hkey => /eqP; rewrite mulf_eq0 (negbTE Hdot_neq0) orbF //.
apply/eqP; move: Hsub0; rewrite subr_eq0 => /eqP //.
Qed.

End SymmetricRealEigenvalues.
