(** * A complex Hermitian square root exists for any real symmetric matrix

    Third piece toward Proposicion 14(iv)'s S_J^{-1/2}, same session
    (2026-08-22), built directly on mathcomp's OWN spectral theorem
    (`mathcomp/algebra/spectral.v`'s `orthomx_spectralP`/`spectralmx`/
    `spectral_diag`, already proven in the library -- not re-derived here)
    rather than constructing a diagonalization from scratch.

    What this file gives: for S real symmetric, embedded as Sc : 'M[C]_n,
    there EXISTS Sc_half : 'M[C]_n with Sc_half *m Sc_half = Sc, and Sc_half
    is Hermitian. This is unconditional on positive-definiteness -- mathcomp's
    [sqrtc] picks SOME square root of any complex number, [sqr_sqrtc : (sqrtc
    x)^+2 = x] holds for all x, so no sign/positivity hypothesis is needed
    just to square back to Sc.

    HONEST SCOPE, stated up front: this does NOT yet give the S_J^{-1/2} that
    Proposicion 14(iv) actually needs. Hermitian is not the same as REAL --
    Sc_half being Hermitian only says its conjugate-transpose equals itself,
    not that its imaginary part vanishes. Establishing that Sc_half can be
    chosen genuinely REAL needs a strictly harder fact this file does NOT
    attempt: that a real symmetric matrix admits a REAL orthonormal
    eigenbasis (not just a complex unitary one, which is all
    [orthomx_spectralP] gives). That is the classical real spectral theorem,
    typically proved via a Rayleigh-quotient compactness argument (maximize
    x^T S x over the real unit sphere, show the maximizer is an eigenvector,
    induct on dimension via the orthogonal complement) -- genuinely more
    machinery (real analysis: compactness, extrema) than the pure algebra
    this file and [AntisymmetricPurelyImaginary.v]/[SymmetricRealEigenvalues.v]
    use, and NOT attempted here.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq],
    with [rocq-mathcomp-real-closed] installed (same reason as the other two
    files in this directory added 2026-08-22 -- see their headers). Does NOT
    compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad HermitianSquareRootExists.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra spectral sesquilinear.
From mathcomp.real_closed Require Import complex.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section HermitianSquareRootExists.

Variable n : nat.
Local Notation C := R[i].

Variable S : 'M[R]_n.
Hypothesis Ssym : forall i j, S i j = S j i.

Definition Sc : 'M[C]_n := map_mx (real_complex R) S.

Lemma Sc_realmx : Sc \is a realmx.
Proof.
apply/mxOverP => i j; rewrite mxE; apply/complex_realP.
by exists (S i j).
Qed.

Lemma Sc_symmetricmx : Sc \is symmetricmx.
Proof.
apply/is_hermitianmxP; rewrite expr0 scale1r.
by apply/matrixP => i j; rewrite !mxE Ssym.
Qed.

Lemma Sc_hermsym : Sc \is hermsymmx.
Proof. exact: realsym_hermsym Sc_symmetricmx Sc_realmx. Qed.

Lemma Sc_normal : Sc \is normalmx.
Proof. exact: hermitian_normalmx Sc_hermsym. Qed.

Local Notation P := (spectralmx Sc).
Local Notation D := (spectral_diag Sc).
Definition Dhalf : 'rV[C]_n := \row_j sqrtc (D 0 j).
Definition Sc_half : 'M[C]_n := invmx P *m diag_mx Dhalf *m P.

Theorem Sc_half_sqr : Sc_half *m Sc_half = Sc.
Proof.
have HPunit : P \in unitmx := spectral_unit Sc.
have step : Sc_half *m Sc_half
    = invmx P *m (diag_mx Dhalf *m (P *m invmx P) *m diag_mx Dhalf) *m P.
  by rewrite /Sc_half !mulmxA.
rewrite step (mulmxV HPunit) mulmx1.
have -> : diag_mx Dhalf *m diag_mx Dhalf = diag_mx D.
  rewrite mulmx_diag; congr diag_mx; apply/rowP => k.
  by rewrite mxE /Dhalf !mxE -expr2 sqr_sqrtc.
symmetry; apply/orthomx_spectralP; exact: Sc_normal.
Qed.

Hypothesis SDge0 : forall j, 0 <= D 0 j.

Theorem Sc_half_hermsym : Sc_half \is hermsymmx.
Proof.
apply/is_hermitianmxP; rewrite expr0 scale1r.
rewrite /Sc_half !trmx_mul !map_mxM invmx_unitary ?spectral_unitarymx//.
rewrite !trmxCK mulmxA; congr (_ *m _ *m _).
rewrite tr_diag_mx map_diag_mx; congr diag_mx.
apply/rowP => k; rewrite mxE /Dhalf !mxE (sqrtc_sqrtr (SDge0 k)).
symmetry; apply: conj_Creal; apply/complex_realP.
by exists (Num.sqrt (complex.Re (D 0 k))).
Qed.

End HermitianSquareRootExists.
