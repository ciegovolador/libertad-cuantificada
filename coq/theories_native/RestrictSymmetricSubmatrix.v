(** * Tier C: restricting a symmetric matrix to a subspace via an orthonormal basis

    Tier C of sources/muro-espectral-numeros-complejos-nativo-2026-08-22.md
    Section 7, same session (2026-08-22). Given `B : 'M[R]_(m,n)` (rows an
    orthonormal list, e.g. the output of [GramSchmidtConstruct.v]'s
    [gram_schmidt]) and `S : 'M[R]_n` symmetric, `restrict B S := B *m S
    *m B^T : 'M[R]_(m,m)` is the candidate restriction of `S` to the
    subspace `B`'s rows span, expressed in that basis.

    [restrict_sym]: `restrict B S` is genuinely symmetric whenever `S` is
    -- unconditional, pure transpose algebra
    (`trmx_mul`/`trmxK`), no orthonormality or invariance hypothesis
    needed.

    [restrict_intertwine]: IF the subspace `B` spans is `S`-invariant in
    the precise sense `B *m S = restrict B S *m B` (every row of `B *m S`
    is the SAME linear combination of `B`'s rows that `restrict B S`
    computes, not merely some combination), THEN `restrict B S` acts as
    `S` really does on that subspace: for any coefficient row `y`,
    `(y *m B) *m S = (y *m restrict B S) *m B`. This is the fact Tier D
    needs to transport an eigenbasis of `restrict B S` back to real
    eigenvectors of `S`.

    **Honest scope, stated plainly**: `restrict_intertwine`'s hypothesis
    (`B *m S = restrict B S *m B`) is NOT derived here from more primitive
    facts, and is genuinely not free. Unwinding it needs both (a)
    `B *m B^T = 1%:M` (orthonormal rows -- what makes `restrict B S *m B`
    the UNIQUE coefficient expression, via `v *m B^T *m B = v` for `v` in
    `B`'s row space) and (b) that every row of `B *m S` actually LIES in
    `B`'s row space in the first place. For `B` built from
    [GramSchmidtConstruct.v] seeded on vectors orthogonal to an eigenvector
    `u` (so [OrthogonalComplementInvariant.v] gives (b) for `u`'s full
    orthogonal complement), (b) as stated for `B`'s row space specifically
    -- not just the complement it sits inside -- needs `B`'s row space to
    equal the FULL complement, i.e. Tier B's still-open span-preservation
    gap (see `GramSchmidtConstruct.v`'s header). Left as an explicit
    hypothesis here rather than faked, so this file's dependency on that
    gap is visible at the type level, not just in prose.

    Pure real linear algebra, no complex numbers -- no
    `rocq-mathcomp-real-closed` dependency, same profile as
    [OrthogonalComplementInvariant.v]/[GramSchmidtStep.v]/[GramSchmidtList.v]/
    [GramSchmidtConstruct.v].

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad RestrictSymmetricSubmatrix.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section RestrictSymmetricSubmatrix.

Variables m n : nat.
Variable B : 'M[R]_(m, n).
Variable S : 'M[R]_n.

Definition restrict : 'M[R]_(m, m) := B *m S *m B^T.

Lemma restrict_sym : S^T = S -> restrict^T = restrict.
Proof. move=> HS; by rewrite /restrict trmx_mul trmx_mul trmxK HS mulmxA. Qed.

Lemma restrict_intertwine :
  B *m S = restrict *m B ->
  forall y : 'rV[R]_m, (y *m B) *m S = (y *m restrict) *m B.
Proof. move=> Hinv y; by rewrite -mulmxA Hinv mulmxA. Qed.

(** The uniqueness fact [restrict_intertwine]'s hypothesis actually needs
    in practice: for `B` with orthonormal rows, any vector already in
    `B`'s row space is recovered exactly by projecting with `B^T *m B`. *)
Lemma orthonormal_rows_reconstruct (v : 'rV[R]_m) :
  B *m B^T = 1%:M -> v *m (B *m B^T) *m B = v *m B.
Proof. move=> Hortho; by rewrite Hortho mulmx1. Qed.

End RestrictSymmetricSubmatrix.
