(** * Bridging the seq-based orthonormal list to a matrix Gram identity

    Tier C/D bridge, same session (2026-08-22/23). `RestrictSymmetricSubmatrix.v`'s
    `orthonormal_rows_reconstruct` and `restrict_intertwine` need `B *m B^T = 1%:M`
    for a matrix `B` built from an orthonormal LIST (e.g. `GramSchmidtConstruct.v`'s
    `gram_schmidt` output, `GramSchmidtList.v`'s `orthonormal_list`). Nothing in this
    project so far connects the seq-based `orthonormal_list` to that matrix fact --
    this file builds the bridge.

    [mxof vs]: stack a `seq 'rV[R]_n` into an `'M[R]_(size vs, n)` matrix, one row
    per list element, in order.

    [orthonormal_list_dotv]: `orthonormal_list`'s recursive (list-structural)
    definition, restated as an INDEX-based statement: for `i j : 'I_(size vs)`,
    `dotv (vs`_i) (vs`_j) = (i == j)%:R`. Proved by induction on `vs`, splitting
    each new index via `unliftP` into "is it the head (`ord0`)" or "is it
    `lift ord0` of a tail index" -- the standard mathcomp idiom for peeling one
    element off an `'I_n.+1`-indexed argument, matching `orthonormal_list`'s own
    head/tail recursion exactly.

    [mxof_gram]: the payoff -- `orthonormal_list vs -> mxof vs *m (mxof vs)^T =
    1%:M`, by unfolding matrix multiplication's entry formula (which is literally
    `dotv` once expanded) and applying [orthonormal_list_dotv] entrywise.

    **Honest scope**: this closes the ORTHONORMALITY half of the bridge
    `RestrictSymmetricSubmatrix.v`'s `restrict_intertwine` needs
    (`B *m B^T = 1%:M`). It does NOT close the SPAN half -- that `mxof (gram_schmidt
    vs)`'s row space equals a target subspace exactly (needs connecting
    `GramSchmidtSpanPreservation.v`'s `same_span` to `mxalgebra.v`'s row-space/rank,
    plus a rank argument that an independent list spanning a known-dimension space
    has exactly that many elements) -- not attempted here.

    Pure real linear algebra, no complex numbers -- no `rocq-mathcomp-real-closed`
    dependency, same profile as the rest of this Tier A-C thread.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad GramSchmidtOrthonormalMatrix.v`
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

Section GramSchmidtOrthonormalMatrix.

Variable n : nat.

Definition mxof (vs : seq 'rV[R]_n) : 'M[R]_(size vs, n) :=
  \matrix_(i < size vs) (nth 0 vs i).

Lemma orthonormal_list_dotv (vs : seq 'rV[R]_n) :
  orthonormal_list n vs ->
  forall i j : 'I_(size vs), dotv n (nth 0 vs i) (nth 0 vs j) = (i == j)%:R.
Proof.
elim: vs => [| e es' IH].
  by move=> _ i j; case: i.
move=> /= [He1 [Hef Hes']] i j.
case: (unliftP ord0 i) => [i' Di | Di]; case: (unliftP ord0 j) => [j' Dj | Dj].
- rewrite Di Dj /= !add0n (IH Hes' i' j').
  by rewrite (inj_eq (@lift_inj _ ord0)).
- rewrite Di Dj /= add0n dotv_sym.
  apply: Hef; apply: mem_nth; exact: ltn_ord.
- rewrite Di Dj /= add0n.
  apply: Hef; apply: mem_nth; exact: ltn_ord.
- by rewrite Di Dj /= He1.
Qed.

Theorem mxof_gram (vs : seq 'rV[R]_n) :
  orthonormal_list n vs -> mxof vs *m (mxof vs)^T = 1%:M.
Proof.
move=> Hortho.
apply/matrixP => i j.
rewrite !mxE.
have -> : \sum_k (mxof vs) i k * (mxof vs)^T k j
        = dotv n (nth 0 vs i) (nth 0 vs j).
  rewrite /dotv mxE; apply: eq_bigr => k _.
  by rewrite !mxE.
by rewrite (orthonormal_list_dotv vs Hortho i j).
Qed.

End GramSchmidtOrthonormalMatrix.
