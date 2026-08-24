(** * Independent input, no drops: gram_schmidt preserves the length too

    Tier B/C bridge, same session (2026-08-22/23). `GramSchmidtSpanPreservation.v`
    closed span preservation unconditionally; `GramSchmidtOrthonormalMatrix.v` closed
    the orthogonality half of the bridge `restrict_intertwine` needs. This file closes
    the remaining half WITHOUT touching `mxalgebra.v`'s rank machinery at all: if the
    input list is linearly independent (in the precise, order-respecting sense
    [indep_list] below), `gram_schmidt` drops nothing, so its output has the SAME
    LENGTH as the input -- combined with the input being chosen as an explicit
    `n-1`-element basis of the orthogonal complement (`kermx(u^\top)`, dimension
    already free via rank-nullity, see the plan file's own note on this), this gives
    exactly what `restrict_intertwine`'s hypothesis needs: `gram_schmidt`'s output has
    `n-1` elements AND (already proven) the same span as the input, i.e. is a genuine
    basis of the full complement, not just some independent sublist of it.

    [indep_list vs]: each element is not an `R`-linear combination of the elements
    BEFORE it in the list -- the exact order [gram_schmidt]'s `foldl` checks against
    (matches [project_all]'s left-to-right accumulation, not a symmetric/unordered
    independence notion).

    [gram_schmidt_take_step]: `gram_schmidt` restricted to a `k.+1`-prefix is exactly
    one more [gs_step] applied to `gram_schmidt` of the `k`-prefix -- the key
    compatibility fact between `take` and `foldl` this proof needs
    (`take_nth`/`foldl_rcons`).

    [gram_schmidt_size_preserved]: the main theorem -- under [indep_list], no
    `gs_step` along the way ever hits the DROPPED branch, because doing so would
    (via [GramSchmidtResidualCombination.v]'s `project_all_zero_combination` and
    [GramSchmidtSpanPreservation.v]'s `gram_schmidt_same_span`) exhibit the
    contradicting combination [indep_list] rules out directly. Proved by strong
    induction on the prefix length, not by any `mxalgebra.v` rank argument.

    **Honest scope**: this closes the LENGTH half of "gram_schmidt's output is a
    genuine basis," reusing everything already proven rather than a fresh rank
    argument. What's still needed to fully discharge `restrict_intertwine`'s
    hypothesis: instantiating this with `vs :=` an actual basis of `kermx(u^\top)`
    (not built here -- the dimension count is free, per the plan file, but an EXPLICIT
    basis list still needs to be produced from it) and the final translation from
    "same span + same length + orthonormal" to the matrix identity
    `B *m S = restrict B S *m B` itself. Not attempted here.

    Pure real linear algebra, no complex numbers -- no `rocq-mathcomp-real-closed`
    dependency, same profile as the rest of this Tier A-C thread.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad GramSchmidtNoDrop.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)` first;
    must be built after `GramSchmidtStep.v`, `GramSchmidtList.v`,
    `GramSchmidtConstruct.v`, `GramSchmidtResidualCombination.v`,
    `GramSchmidtSpanPreservation.v`). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Libertad.GramSchmidtStep.
Require Import Libertad.GramSchmidtList.
Require Import Libertad.GramSchmidtConstruct.
Require Import Libertad.GramSchmidtResidualCombination.
Require Import Libertad.GramSchmidtSpanPreservation.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section GramSchmidtNoDrop.

Variable n : nat.

Definition indep_list (vs : seq 'rV[R]_n) : Prop :=
  forall k : nat, ltn k (size vs) -> ~ in_span n (take k vs) (nth 0 vs k).

Lemma gram_schmidt_take_step (vs : seq 'rV[R]_n) (k : nat) :
  ltn k (size vs) ->
  gram_schmidt n (take k.+1 vs) = gs_step n (gram_schmidt n (take k vs)) (nth 0 vs k).
Proof.
move=> Hk.
by rewrite /gram_schmidt (take_nth 0 Hk) foldl_rcons.
Qed.

Theorem gram_schmidt_size_preserved (vs : seq 'rV[R]_n) :
  indep_list vs -> size (gram_schmidt n vs) = size vs.
Proof.
move=> Hindep.
have Hgen : forall k, leq k (size vs) -> size (gram_schmidt n (take k vs)) = k.
  elim=> [| k IH] Hk.
    by rewrite take0.
  rewrite (gram_schmidt_take_step vs k Hk) /gs_step.
  case: ifP => Hw0.
    exfalso.
    move/eqP: Hw0 => Hw0'.
    have [cs [Hcsize Heq]] :=
      project_all_zero_combination n (nth 0 vs k) (gram_schmidt n (take k vs)) Hw0'.
    have Hin_es : in_span n (gram_schmidt n (take k vs)) (nth 0 vs k) by exists cs.
    have [Hfwd Hbwd] := gram_schmidt_same_span n (take k vs).
    exact: (Hindep k Hk (Hfwd _ Hin_es)).
  by rewrite size_rcons (IH (ltnW Hk)).
have := Hgen (size vs) (leqnn (size vs)).
by rewrite take_size.
Qed.

End GramSchmidtNoDrop.
