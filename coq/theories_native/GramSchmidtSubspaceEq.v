(** * same_span, translated all the way into an mxalgebra.v subspace equality

    Tier C bridge, same session (2026-08-23). `GramSchmidtSubmxBridge.v` connected a
    single vector's `in_span` membership to `mxalgebra.v`'s `submx`. This file lifts
    that from single vectors to WHOLE LISTS: `same_span vs ws` (every vector spanned by
    `vs` is spanned by `ws` and vice versa) translates into the genuine `mxalgebra.v`
    subspace equality `(mxof vs == mxof ws)%MS` -- the form `restrict_intertwine`'s
    eventual derivation needs to actually reach for.

    [row_mxof]: `row i (mxof vs) = vs`_i` -- extracting a row of the stacked matrix
    gives back the original list element (`rowP`/`mxE`, mechanical).

    [same_span_mxof_submx]: if every vector `in_span vs` is also `in_span ws`, then
    `(mxof vs <= mxof ws)%MS` -- via `row_subP` (submx reduces to a per-row check) and
    `row_sub` (a row is trivially in its OWN matrix's row space, so `vs`_i` is
    trivially `in_span vs`, hence -- by the hypothesis -- `in_span ws`, hence
    `<= mxof ws` by `GramSchmidtSubmxBridge.v`'s `in_span_iff_submx`). No need to
    hand-construct an elementary-basis-vector witness anywhere.

    [same_span_mxof_eqmx]: the payoff -- `same_span vs ws -> (mxof vs == mxof ws)%MS`,
    both `submx_same_span` directions combined into mathcomp's own subspace-equality
    boolean.

    **Honest scope**: this is still an ABSTRACT bridge -- it applies to any `vs`/`ws`
    with `same_span`, not yet to the CONCRETE instance `RestrictSymmetricSubmatrix.v`
    needs (`vs := gram_schmidt` of an explicit basis of `kermx u^\top`, `ws := ` that
    same basis, giving `(mxof (gram_schmidt vs) == mxof vs)%MS` via
    `GramSchmidtSpanPreservation.v`'s `gram_schmidt_same_span`). Producing that
    concrete basis list, and the final step from THIS subspace equality to
    `restrict_intertwine`'s actual hypothesis (`B *m S = restrict B S *m B`), are not
    attempted here.

    Pure real linear algebra, no complex numbers -- no `rocq-mathcomp-real-closed`
    dependency, same profile as the rest of this Tier A-C thread.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad GramSchmidtSubspaceEq.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)` first;
    must be built after `GramSchmidtStep.v`, `GramSchmidtList.v`,
    `GramSchmidtSpanPreservation.v`, `GramSchmidtOrthonormalMatrix.v`,
    `GramSchmidtSubmxBridge.v`). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Libertad.GramSchmidtStep.
Require Import Libertad.GramSchmidtList.
Require Import Libertad.GramSchmidtSpanPreservation.
Require Import Libertad.GramSchmidtOrthonormalMatrix.
Require Import Libertad.GramSchmidtSubmxBridge.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section GramSchmidtSubspaceEq.

Variable n : nat.

Lemma row_mxof (vs : seq 'rV[R]_n) (i : 'I_(size vs)) :
  row i (mxof n vs) = nth 0 vs i.
Proof.
apply/rowP => k.
by rewrite /mxof !mxE.
Qed.

Theorem same_span_mxof_submx (vs ws : seq 'rV[R]_n) :
  (forall x, in_span n vs x -> in_span n ws x) ->
  (mxof n vs <= mxof n ws)%MS.
Proof.
move=> Hfwd.
apply/row_subP => i.
rewrite row_mxof.
apply/(in_span_iff_submx n ws (nth 0 vs i)).
apply: Hfwd.
apply/(in_span_iff_submx n vs (nth 0 vs i)).
rewrite -row_mxof.
exact: row_sub.
Qed.

Theorem same_span_mxof_eqmx (vs ws : seq 'rV[R]_n) :
  same_span n vs ws -> (mxof n vs == mxof n ws)%MS.
Proof.
move=> [Hfwd Hbwd].
apply/andP; split.
- exact: same_span_mxof_submx vs ws Hfwd.
- exact: same_span_mxof_submx ws vs Hbwd.
Qed.

End GramSchmidtSubspaceEq.
