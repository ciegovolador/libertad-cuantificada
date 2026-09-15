(** * Bridging in_span/same_span (seq-based) to mxalgebra's submx (matrix-based)

    Tier C bridge, same session (2026-08-22/23). `GramSchmidtSpanPreservation.v`'s
    `in_span`/`same_span` and `GramSchmidtOrthonormalMatrix.v`'s `mxof` stayed
    entirely within the seq/bigop world to avoid `mxalgebra.v`'s dependent-type-heavy
    subspace machinery. This file connects them: `in_span vs x` (an explicit
    combination witness) is equivalent to `mxalgebra.v`'s `(x <= mxof vs)%MS` (row
    space containment), via `submxP`'s own characterization
    (`(A<=B)%MS <-> exists D, A = D *m B`) -- the missing link needed to eventually
    state "gram_schmidt's output has the same ROW SPACE as a reference subspace"
    (e.g. `kermx u^\top`) in `mxalgebra.v`'s own terms, which
    `RestrictSymmetricSubmatrix.v`'s `restrict_intertwine` hypothesis is phrased in.

    [mul_row_mxof]: `D *m mxof vs = \sum_i D 0 i *: (vs`_i)` -- a row-matrix product
    against the stacked list is literally the linear combination `in_span` already
    uses, just packaged as a matrix instead of a `seq R`. The purely mechanical fact
    that makes the rest of this file trivial.

    [in_span_iff_submx]: the main theorem -- `in_span vs x <-> (x <= mxof vs)%MS`,
    converting between a `seq R` coefficient witness and a `'M[R]_(1, size vs)`
    coefficient witness in both directions.

    **Honest scope**: this is the CONNECTIVE lemma only. Turning
    `GramSchmidtSpanPreservation.v`'s `same_span`/`GramSchmidtNoDrop.v`'s
    `gram_schmidt_size_preserved` into an actual `mxalgebra.v` subspace EQUALITY
    (`(mxof (gram_schmidt vs) == mxof vs)%MS` or similar) for a concrete `vs` (e.g. a
    basis of `kermx u^\top`), and then into `RestrictSymmetricSubmatrix.v`'s
    `restrict_intertwine` hypothesis itself, is NOT attempted here.

    Pure real linear algebra, no complex numbers -- no `rocq-mathcomp-real-closed`
    dependency, same profile as the rest of this Tier A-C thread.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad GramSchmidtSubmxBridge.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)` first;
    must be built after `GramSchmidtStep.v`, `GramSchmidtList.v`,
    `GramSchmidtSpanPreservation.v`, `GramSchmidtOrthonormalMatrix.v`). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Libertad.GramSchmidtStep.
Require Import Libertad.GramSchmidtList.
Require Import Libertad.GramSchmidtSpanPreservation.
Require Import Libertad.GramSchmidtOrthonormalMatrix.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section GramSchmidtSubmxBridge.

Variable n : nat.

Lemma mul_row_mxof (vs : seq 'rV[R]_n) (D : 'M[R]_(1, size vs)) :
  D *m mxof n vs = \sum_(i < size vs) D 0 i *: (nth 0 vs i).
Proof.
apply/rowP => k.
rewrite mxE summxE.
apply: eq_bigr => i _.
by rewrite /mxof !mxE.
Qed.

Theorem in_span_iff_submx (vs : seq 'rV[R]_n) (x : 'rV[R]_n) :
  in_span n vs x <-> (x <= mxof n vs)%MS.
Proof.
split.
- move=> [cs [Hsize Heq]].
  apply/submxP.
  exists (\row_(i < size vs) (nth 0 cs i)).
  rewrite mul_row_mxof Heq.
  apply: eq_bigr => i _.
  by rewrite mxE.
- move/submxP => [D HD].
  exists [seq D 0 i | i <- enum 'I_(size vs)].
  split; first by rewrite size_map size_enum_ord.
  rewrite HD mul_row_mxof.
  apply: eq_bigr => i _.
  congr (_ *: _).
  rewrite (nth_map i); first by rewrite size_enum_ord ltn_ord.
  by rewrite nth_ord_enum.
Qed.

End GramSchmidtSubmxBridge.
