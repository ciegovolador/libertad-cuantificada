(** * The orthogonal complement of a real eigenvector is S-invariant

    Fifth piece toward Proposicion 14(iv)'s S_J^{-1/2}, same session
    (2026-08-22). [RealEigenvectorExists.v] gives ONE real eigenvector of a
    real symmetric matrix -- not a full eigenbasis. The standard way to
    build the full real spectral decomposition from that is induction on
    dimension: peel off the eigenvector, restrict to its orthogonal
    complement, recurse. This file proves the ONE fact that makes that
    induction legal: the orthogonal complement of an eigenvector is itself
    S-invariant (S maps it into itself), so the restriction of S to that
    complement is a well-defined symmetric operator one dimension down.

    THE ARGUMENT, pure algebra, no induction machinery yet (that is left
    for a future file -- this is the structural lemma the induction needs,
    proved standalone and honestly not yet assembled into the induction
    itself): let u be an eigenvector of the real symmetric S (u *m S = a0
    *: u), and x any real row vector ORTHOGONAL to u (dotv x u = 0, the
    standard real inner product `x *m u^T`). Then x *m S is ALSO orthogonal
    to u:

      dotv (x *m S) u = x *m (S *m u^T) = x *m (S^T *m u^T)   [S symmetric]
                       = x *m (a0 *: u^T)                     [transpose the
                                                                 eigen-equation]
                       = a0 * dotv x u = a0 * 0 = 0.

    The one subtlety: the eigen-equation is stated as u *m S = a0 *: u (row
    convention, matching every other file in this directory); transposing
    it needs (u *m S)^T = S^T *m u^T = S *m u^T (S symmetric), which this
    file derives from scratch rather than importing a transpose-of-product
    lemma with a different orientation convention.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Unlike the other four files added this session, this one does NOT need
    [rocq-mathcomp-real-closed] -- it is pure real linear algebra, no
    complex numbers anywhere. Does NOT compile under [coq/check.sh]
    (jsCoq/WASM bundle) only because it lives in this directory alongside
    files that do need the native toolchain; it would compile fine there in
    principle if moved, not attempted since it is a genuine building block
    for the native-only [S_J^{-1/2}] project, not a standalone paper result.

    Verification: `coqc -R . Libertad OrthogonalComplementInvariant.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section OrthogonalComplementInvariant.

Variable n : nat.

Variable S : 'M[R]_n.
Hypothesis Ssym : forall i j, S i j = S j i.

Variable u : 'rV[R]_n.
Variable a0 : R.
Hypothesis Hu_eigen : u *m S = a0 *: u.

Definition dotv (x y : 'rV[R]_n) : R := (x *m y^T) 0 0.

Lemma S_sym_mx : S^T = S.
Proof. by apply/matrixP => i j; rewrite mxE Ssym. Qed.

Lemma S_transpose_eigen : S *m u^T = a0 *: u^T.
Proof.
have Hut : (u *m S)^T = S^T *m u^T by rewrite trmx_mul.
rewrite S_sym_mx in Hut.
by rewrite -Hut Hu_eigen linearZ.
Qed.

Theorem orthogonal_complement_invariant (x : 'rV[R]_n) :
  dotv x u = 0 -> dotv (x *m S) u = 0.
Proof.
rewrite /dotv => Hx0.
rewrite -mulmxA S_transpose_eigen.
have -> : x *m (a0 *: u^T) = a0 *: (x *m u^T) by rewrite scalemxAr.
by rewrite mxE Hx0 mulr0.
Qed.

End OrthogonalComplementInvariant.
