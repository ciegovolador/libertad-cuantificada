(** * Gram-Schmidt over a whole list: projecting against several orthonormal
    vectors at once stays orthogonal to all of them

    Tier B of sources/muro-espectral-numeros-complejos-nativo-2026-08-22.md
    Section 7, same session (2026-08-22), building directly on Tier A
    ([GramSchmidtStep.v]'s [gram_schmidt_project]/[normalize_unit]).

    Tier A closes the ATOMIC step: projecting a vector off a single unit
    vector `e` leaves a residual orthogonal to `e`. The full recursive
    Gram-Schmidt process needs the residual to stay orthogonal to an entire
    already-built ORTHONORMAL LIST, not just one vector -- that generalization
    is what this file closes.

    [orthonormal_list es]: the list `es` is pairwise orthonormal (each
    element unit norm, no two distinct elements share a nonzero inner
    product), defined recursively head-by-head.

    [project_all v es]: fold [gram_schmidt_project]'s subtraction step
    across the whole list `es`, in order -- the "project `v` off everything
    already built" step the recursive process needs before normalizing a
    new vector.

    [project_all_orthogonal]: the main theorem -- if `es` is orthonormal,
    `project_all v es` is orthogonal to EVERY element of `es`, not just the
    last one folded over. Proof: induction on `es`, using
    [gram_schmidt_project] at the head and a new one-line lemma
    ([dotv_sub_preserves_orth]: subtracting a multiple of a vector that is
    ALREADY orthogonal to `e` keeps orthogonality to `e`) to show
    orthogonality already established to earlier elements survives every
    later subtraction in the fold.

    Combined with [GramSchmidtStep.v]'s [normalize_unit], this gives the
    full recursive step Tier B needs: process a list of vectors one at a
    time, each new one projected off everything already built then
    normalized, and the whole running list stays orthonormal. That full
    recursive CONSTRUCTION (a [Fixpoint] producing the orthonormalized list
    itself, plus span preservation) is NOT assembled here -- this file
    closes the orthogonality-preservation lemma the construction needs, the
    same "prove the reusable piece standalone" discipline this whole
    six-piece thread has used throughout.

    Pure real linear algebra, no complex numbers -- no
    `rocq-mathcomp-real-closed` dependency, same profile as
    [OrthogonalComplementInvariant.v]/[GramSchmidtStep.v].

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad GramSchmidtList.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Libertad.GramSchmidtStep.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section GramSchmidtList.

Variable n : nat.

Fixpoint orthonormal_list (es : seq 'rV[R]_n) : Prop :=
  match es with
  | [::] => True
  | e :: es' => dotv n e e = 1 /\ (forall f, f \in es' -> dotv n e f = 0)
                /\ orthonormal_list es'
  end.

Definition project_all (v : 'rV[R]_n) (es : seq 'rV[R]_n) : 'rV[R]_n :=
  foldl (fun acc e => acc - (dotv n acc e) *: e) v es.

Lemma dotv_sub_preserves_orth (w f e : 'rV[R]_n) (c : R) :
  dotv n w e = 0 -> dotv n f e = 0 -> dotv n (w - c *: f) e = 0.
Proof.
move=> Hw Hf.
have -> : w - c *: f = 1 *: w + (- c) *: f.
  by rewrite scale1r scaleNr; congr (_ + _).
by rewrite dotv_linear_l Hw Hf !mulr0 addr0.
Qed.

Lemma project_all_step (v : 'rV[R]_n) (e0 : 'rV[R]_n) (es : seq 'rV[R]_n) :
  project_all v (e0 :: es) = project_all (v - (dotv n v e0) *: e0) es.
Proof. by []. Qed.

Lemma project_all_preserves_orth (e0 w : 'rV[R]_n) (es : seq 'rV[R]_n) :
  dotv n w e0 = 0 -> (forall f, f \in es -> dotv n f e0 = 0) ->
  dotv n (project_all w es) e0 = 0.
Proof.
elim: es w => [| e1 es' IH] w Hw Hes //=.
apply: IH.
  apply: dotv_sub_preserves_orth => //.
  by apply: Hes; rewrite mem_head.
by move=> f Hf; apply: Hes; rewrite in_cons Hf orbT.
Qed.

Theorem project_all_orthogonal (v : 'rV[R]_n) (es : seq 'rV[R]_n) :
  orthonormal_list es ->
  forall e, e \in es -> dotv n (project_all v es) e = 0.
Proof.
elim: es v => [| e0 es' IH] v //= [He00 [He0es' Hes']] e.
rewrite inE => /orP[/eqP -> | Hin].
- apply: project_all_preserves_orth.
    by rewrite gram_schmidt_project.
  by move=> f Hf; rewrite dotv_sym; apply: He0es'.
- exact: IH.
Qed.

End GramSchmidtList.
