(** * The atomic Gram-Schmidt step over R, and normalization

    Tier A of sources/muro-espectral-numeros-complejos-nativo-2026-08-22.md
    Section 7: the real spectral decomposition [RealEigenvectorExists.v]/
    [OrthogonalComplementInvariant.v] are building toward needs an explicit
    real orthonormal basis of a subspace, not just its dimension. mathcomp's
    own Gram-Schmidt ([mathcomp/algebra/spectral.v]'s [schmidt]) is written
    for `'M[C]_(m,n)` over a numClosedFieldType (uses [conjC]/[dotmx], the
    Hermitian inner product) -- not directly usable for the pure real inner
    product needed here.

    Rather than adapt the whole recursive process in one file, this closes
    the ATOMIC step that recursion repeats, standalone and reusable:

    - [gram_schmidt_project]: given a unit vector `e` (`dotv e e = 1`) and
      any vector `v`, the residual `w := v - (dotv v e) *: e` (Gram-Schmidt
      projection in one line) is orthogonal to `e`. No square root anywhere
      -- that only enters normalization, a separate, easy step.
    - [normalize_unit]: given `w <> 0`, `e' := (1 / sqrt (dotv w w)) *: w`
      is a genuine unit vector (`dotv e' e' = 1`). `dotv w w > 0` for
      `w <> 0` is the same positive-definiteness fact
      [RealEigenvectorExists.v]/[OrthogonalComplementInvariant.v] already
      lean on, re-derived here for the real (not complex) inner product.
    - [normalize_preserves_orthogonal]: normalizing a vector orthogonal to
      `e` keeps it orthogonal to `e` -- so the two steps compose cleanly
      into the one full Gram-Schmidt step Tier B's recursion will repeat.
      (Added 2026-08-22 alongside the Tier B construction file, which is its
      first real user -- a one-line consequence of [dotv_scale_l], since
      [normalize w] is just a scalar multiple of `w`.)

    Pure real linear algebra, no complex numbers anywhere -- like
    [OrthogonalComplementInvariant.v], not [RealEigenvectorExists.v], so no
    `rocq-mathcomp-real-closed`-related notation traps expected.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad GramSchmidtStep.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section GramSchmidtStep.

Variable n : nat.

Definition dotv (x y : 'rV[R]_n) : R := (x *m y^T) 0 0.

Lemma dotv_sym (x y : 'rV[R]_n) : dotv x y = dotv y x.
Proof.
rewrite /dotv !mxE; apply: eq_bigr => i _.
by rewrite !mxE mulrC.
Qed.

Lemma dotv_linear_l (a b : R) (x y z : 'rV[R]_n) :
  dotv (a *: x + b *: y) z = a * dotv x z + b * dotv y z.
Proof. by rewrite /dotv mulmxDl -!scalemxAl !mxE. Qed.

Lemma dotv_ge0 (x : 'rV[R]_n) : 0 <= dotv x x.
Proof.
rewrite /dotv mxE; apply: sumr_ge0 => i _.
by rewrite mxE -expr2 sqr_ge0.
Qed.

Lemma dotv_eq0 (x : 'rV[R]_n) : dotv x x = 0 -> x = 0.
Proof.
rewrite /dotv mxE => Hsum.
have Hge0 : forall k : 'I_n, true -> 0 <= x 0 k * x^T k 0.
  by move=> k _; rewrite mxE -expr2 sqr_ge0.
have Hterm := psumr_eq0P Hge0 Hsum.
apply/rowP => i; rewrite mxE.
move: (Hterm i isT); rewrite mxE -expr2 => /eqP.
by rewrite sqrf_eq0 => /eqP.
Qed.

Lemma gram_schmidt_project (e v : 'rV[R]_n) :
  dotv e e = 1 -> dotv (v - (dotv v e) *: e) e = 0.
Proof.
move=> He1.
have -> : v - (dotv v e) *: e = 1 *: v + (- dotv v e) *: e.
  by rewrite scale1r scaleNr; congr (_ + _).
rewrite dotv_linear_l He1 mulr1.
by rewrite mul1r addrN.
Qed.

Definition normalize (w : 'rV[R]_n) : 'rV[R]_n := (Num.sqrt (dotv w w))^-1 *: w.

Lemma dotv_scale_l (c : R) (x y : 'rV[R]_n) : dotv (c *: x) y = c * dotv x y.
Proof. by rewrite /dotv -scalemxAl mxE. Qed.

Lemma normalize_unit (w : 'rV[R]_n) : w != 0 -> dotv (normalize w) (normalize w) = 1.
Proof.
move=> Hw0.
have Hww_pos : 0 < dotv w w.
  rewrite lt0r; apply/andP; split; last exact: dotv_ge0.
  by apply: contra_neqN Hw0 => /eqP; exact: dotv_eq0.
have Hsne : Num.sqrt (dotv w w) != 0.
  by apply: lt0r_neq0; rewrite sqrtr_gt0.
pose c : R := (Num.sqrt (dotv w w))^-1.
have -> : normalize w = c *: w by [].
have step1 : dotv (c *: w) (c *: w) = c * dotv (c *: w) w.
  by rewrite {1}dotv_scale_l dotv_sym.
have step2 : dotv (c *: w) w = c * dotv w w.
  by rewrite dotv_scale_l.
rewrite step1 step2 mulrA /c -invfM -expr2 sqr_sqrtr.
  exact: (dotv_ge0 w).
have Hwwne : dotv w w != 0 by exact: lt0r_neq0.
by rewrite mulVf.
Qed.

Lemma normalize_preserves_orthogonal (w e : 'rV[R]_n) :
  dotv w e = 0 -> dotv (normalize w) e = 0.
Proof. by rewrite /normalize dotv_scale_l => ->; rewrite mulr0. Qed.

End GramSchmidtStep.
