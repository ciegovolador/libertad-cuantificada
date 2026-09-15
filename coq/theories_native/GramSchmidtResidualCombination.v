(** * Tier B, span preservation (lower half): a vanishing residual means
    dependence

    Tier B of sources/muro-espectral-numeros-complejos-nativo-2026-08-22.md
    Section 7, same session (2026-08-22). [GramSchmidtConstruct.v] left span
    preservation entirely open: does `gram_schmidt vs` span the same
    subspace as `vs`, or could it drop a vector (when a projection residual
    happens to be zero) and span something smaller? This file closes the
    half of that question the induction-based real spectral theorem
    actually needs first: a PRECISE characterization of when a residual can
    vanish at all.

    [project_all_affine]: `project_all v es` is ALWAYS `v` minus some
    explicit `R`-linear combination of `es`'s own elements -- proved by
    induction mirroring [project_all]'s own `foldl` recursion, tracking the
    combination's coefficients explicitly as they accumulate (no abstract
    "span" predicate needed; the witness is constructed, not merely shown
    to exist abstractly).

    [project_all_zero_combination]: the direct corollary -- if a residual
    `project_all v es` is EVER `0`, then `v` itself is some explicit linear
    combination of `es`. Read as a contrapositive: `gs_step`
    ([GramSchmidtConstruct.v]) drops a vector `v` from a list `es` exactly
    when `v` was linearly dependent on `es` already, never otherwise. So
    for `vs` genuinely linearly independent (no element expressible as a
    combination of any prefix of the rest), `gram_schmidt vs` provably
    keeps every one of them -- the "no-drop" half of span preservation.

    **Honest scope**: this file gives the tool ("a vanishing residual
    forces dependence"), not yet the finished corollary ("so
    `gram_schmidt` applied to a linearly independent list has the same
    length as the input, hence its row space has the same rank, hence by a
    rank/containment argument its row space equals the input's span").
    That last step needs a linear-independence Prop stated for a whole
    list (not just "one vector dependent on a fixed list", which this file
    gives) and a dimension-count argument (`mxrank`/`row_base`-style,
    mathcomp's `mxalgebra.v`) tying the seq-based list to an actual
    subspace -- not attempted here.

    Pure real linear algebra, no complex numbers -- no
    `rocq-mathcomp-real-closed` dependency, same profile as
    [OrthogonalComplementInvariant.v]/[GramSchmidtStep.v]/[GramSchmidtList.v]/
    [GramSchmidtConstruct.v]/[RestrictSymmetricSubmatrix.v].

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad GramSchmidtResidualCombination.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first; must be built after `GramSchmidtStep.v` and `GramSchmidtList.v`). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Libertad.GramSchmidtStep.
Require Import Libertad.GramSchmidtList.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section GramSchmidtResidualCombination.

Variable n : nat.

Lemma project_all_affine (v : 'rV[R]_n) (es : seq 'rV[R]_n) :
  exists cs : seq R, size cs = size es /\
    project_all n v es = v - \sum_(i < size es) (nth 0 cs i) *: (nth 0 es i).
Proof.
elim: es v => [| e es' IH] v.
  exists [::]; split=> //.
  by rewrite /project_all /= big_ord0 subr0.
have [cs' [Hsize Heq]] := IH (v - (dotv n v e) *: e).
exists (dotv n v e :: cs'); split; first by rewrite /= Hsize.
rewrite project_all_step Heq.
rewrite big_ord_recl /=.
have -> : \sum_(i < size es') (nth 0 (dotv n v e :: cs') (lift ord0 i)) *:
            (nth 0 (e :: es') (lift ord0 i))
        = \sum_(i < size es') (nth 0 cs' i) *: (nth 0 es' i).
  apply: eq_bigr => i _.
  by rewrite lift0 /=.
by rewrite opprD addrA.
Qed.

Theorem project_all_zero_combination (v : 'rV[R]_n) (es : seq 'rV[R]_n) :
  project_all n v es = 0 ->
  exists cs : seq R, size cs = size es /\
    v = \sum_(i < size es) (nth 0 cs i) *: (nth 0 es i).
Proof.
move=> H0.
have [cs [Hsize Heq]] := project_all_affine v es.
exists cs; split=> //.
have Hz : v - \sum_(i < size es) (nth 0 cs i) *: (nth 0 es i) = 0 by rewrite -Heq.
have Hv : v = v - \sum_(i < size es) (nth 0 cs i) *: (nth 0 es i)
              + \sum_(i < size es) (nth 0 cs i) *: (nth 0 es i).
  by rewrite subrK.
by rewrite Hv Hz add0r.
Qed.

End GramSchmidtResidualCombination.
