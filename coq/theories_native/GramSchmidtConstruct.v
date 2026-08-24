(** * Tier B assembled: the actual Gram-Schmidt construction over a list

    Tier B of sources/muro-espectral-numeros-complejos-nativo-2026-08-22.md
    Section 7, same session (2026-08-22). [GramSchmidtList.v] closed the
    orthogonality-preservation INVARIANT a recursive Gram-Schmidt process
    would need ("projecting off an orthonormal list stays orthogonal to
    every element of it") but did not build the process itself. This file
    builds it.

    [gs_step es v]: the one step the recursion repeats -- project `v` off
    everything already built (`project_all`, from [GramSchmidtList.v]), and
    if the residual is nonzero, normalize it and append
    ([GramSchmidtStep.v]'s `normalize`); if the residual is zero (`v` was
    linearly dependent on `es`), drop it and leave `es` unchanged, so the
    construction is total on ANY input list, not just an independent one.

    [gram_schmidt vs]: `foldl gs_step [::] vs` -- process the whole list
    left to right, each new vector projected against everything already
    orthonormalized so far, exactly the recursive process Tier B's plan
    described.

    [gram_schmidt_orthonormal]: the main theorem -- the output is always
    an orthonormal list ([orthonormal_list], from [GramSchmidtList.v]),
    for ANY input list. Proof: a `foldl`-generalized invariant lemma
    ([gram_schmidt_foldl_orthonormal]) that `orthonormal_list` is preserved
    by one [gs_step] ([gs_step_orthonormal]), which in turn needs a new
    structural lemma ([orthonormal_list_rcons]: appending a unit vector
    orthogonal to everything already in an orthonormal list keeps it
    orthonormal) built from [GramSchmidtList.v]'s [project_all_orthogonal]
    and [GramSchmidtStep.v]'s [normalize_unit]/[normalize_preserves_orthogonal]
    (the latter added in this same session, alongside this file -- it was
    cited in this project's own docs before it existed; now it does).

    **Honest scope**: this gives a genuine orthonormal list, not yet a
    proof that it spans the same subspace as the input (span preservation,
    needed so Tier C's restricted matrix uses a full basis of the orthogonal
    complement, not just SOME orthonormal list). Not attempted here. Tiers C
    (restrict `S` to `n-1` dimensions) and D (the induction on `n` itself)
    remain unstarted.

    Pure real linear algebra, no complex numbers -- no
    `rocq-mathcomp-real-closed` dependency, same profile as
    [OrthogonalComplementInvariant.v]/[GramSchmidtStep.v]/[GramSchmidtList.v].

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad GramSchmidtConstruct.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Libertad.GramSchmidtStep.
Require Import Libertad.GramSchmidtList.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section GramSchmidtConstruct.

Variable n : nat.

Definition gs_step (es : seq 'rV[R]_n) (v : 'rV[R]_n) : seq 'rV[R]_n :=
  let w := project_all n v es in
  if w == 0 then es else rcons es (normalize n w).

Definition gram_schmidt (vs : seq 'rV[R]_n) : seq 'rV[R]_n :=
  foldl gs_step [::] vs.

Lemma orthonormal_list_rcons (es : seq 'rV[R]_n) (x : 'rV[R]_n) :
  orthonormal_list n es -> dotv n x x = 1 ->
  (forall f, f \in es -> dotv n f x = 0) ->
  orthonormal_list n (rcons es x).
Proof.
elim: es => [| e es' IH] Hes Hx1 Hall /=.
  by [].
move: Hes => [He1 [Hef Hos']].
split=> //.
split.
  move=> f; rewrite mem_rcons inE => /orP[/eqP -> | Hf].
    by apply: Hall; rewrite mem_head.
  exact: Hef.
apply: IH => //.
by move=> f Hf; apply: Hall; rewrite in_cons Hf orbT.
Qed.

Lemma gs_step_orthonormal (es : seq 'rV[R]_n) (v : 'rV[R]_n) :
  orthonormal_list n es -> orthonormal_list n (gs_step es v).
Proof.
move=> Hes; rewrite /gs_step.
case: ifP => Hw0; first exact: Hes.
have Hw0' : project_all n v es != 0 by rewrite Hw0.
apply: orthonormal_list_rcons => //.
  exact: normalize_unit.
move=> f Hf.
rewrite dotv_sym.
apply: normalize_preserves_orthogonal.
exact: (project_all_orthogonal n v es Hes f Hf).
Qed.

Lemma gram_schmidt_foldl_orthonormal (vs : seq 'rV[R]_n) (es : seq 'rV[R]_n) :
  orthonormal_list n es -> orthonormal_list n (foldl gs_step es vs).
Proof.
elim: vs es => [| v vs' IH] es Hes //=.
apply: IH.
exact: gs_step_orthonormal.
Qed.

Theorem gram_schmidt_orthonormal (vs : seq 'rV[R]_n) :
  orthonormal_list n (gram_schmidt vs).
Proof. rewrite /gram_schmidt; apply: gram_schmidt_foldl_orthonormal; by []. Qed.

End GramSchmidtConstruct.
