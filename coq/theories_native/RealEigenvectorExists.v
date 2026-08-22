(** * A real symmetric matrix has a real eigenvector

    Fourth piece toward Proposicion 14(iv)'s S_J^{-1/2}, same session
    (2026-08-22). [HermitianSquareRootExists.v]'s header flagged the
    remaining gap precisely: Hermitian is not real, and genuine realness
    needs real eigenVECTORS, not just real eigenVALUES (already closed by
    [SymmetricRealEigenvalues.v]). The natural next thought is a
    Rayleigh-quotient compactness argument (maximize x^T S x over the real
    unit sphere) -- but that needs calculus/topology machinery this project
    has never touched. This file avoids all of that with a purely algebraic
    argument instead.

    THE ARGUMENT: take ANY (complex) eigenvector v of Sc for the REAL
    eigenvalue a (existence: [eigenvalue_closed]; realness of a: this
    session's [SymmetricRealEigenvalues.v]). Write v = u + i*w with u, w
    its real and imaginary parts (both genuinely real row vectors, via
    [map_mx (@Re _)]/[map_mx (@Im _)] applied entrywise -- complex.v's own
    per-component Re/Im : C -> R, not the generic C -> C ones from
    numfield.v/Num.Theory). Since Sc is real and a is real, matching real
    and imaginary parts of `Sc *m v = a *: v` gives BOTH `S *m u = a0 *: u`
    AND `S *m w = a0 *: w` as REAL equations (a0 : R the real value `a`
    embeds). Since v <> 0, u and w cannot both be zero -- whichever is
    nonzero is a genuine real eigenvector of S itself. No compactness, no
    derivatives, no Lagrange multipliers: this is exactly the same style of
    argument (real/imaginary-part extraction) [AntisymmetricPurelyImaginary.v]
    and [SymmetricRealEigenvalues.v] already used, just one level up.

    HONEST SCOPE: this gives ONE real eigenvector per real eigenvalue, not
    an orthonormal EIGENBASIS. Building the full real spectral decomposition
    still needs an inductive argument (peel off this eigenvector, restrict
    to its orthogonal complement -- itself S-invariant since S is
    symmetric -- recurse) that is NOT attempted here. But the piece that
    looked like it needed real analysis turned out not to.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq],
    with [rocq-mathcomp-real-closed] installed (same reason as the other
    three files in this directory added 2026-08-22). Does NOT compile under
    [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad RealEigenvectorExists.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra spectral.
From mathcomp.real_closed Require Import complex.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section RealEigenvectorExists.

Variable n : nat.
Local Notation C := R[i].

Variable S : 'M[R]_n.
Hypothesis Ssym : forall i j, S i j = S j i.
Hypothesis Hn : ltn 0 n.

Definition Sc : 'M[C]_n := map_mx (real_complex R) S.

Lemma Sc_sym_c i j : Sc i j = Sc j i.
Proof. by rewrite /Sc !mxE Ssym. Qed.

(* An eigenvalue of Sc exists: mathcomp's own [eigenvalue_closed]. *)
Lemma Sc_eigenvalue_exists : exists a : C, eigenvalue Sc a.
Proof. exact: eigenvalue_closed Hn. Qed.

(* Its realness: the same technique as SymmetricRealEigenvalues.v, inlined
   for a fresh eigenvector/eigenvalue pair here rather than re-imported, to
   keep this file self-contained against the [eigenvalueP] witness form. *)
Lemma sc_eigval_real (a : C) (v : 'rV[C]_n) :
  v *m Sc = a *: v -> v != 0 -> a^* = a.
Proof.
move=> Hv Hv0.
have Hpt : forall i, (v *m Sc) 0 i = a * v 0 i.
  by move=> i; rewrite Hv mxE.
pose dot : C := \sum_i v 0 i * (v 0 i)^*.
have Hdot_ge0 : forall i, 0 <= v 0 i * (v 0 i)^*.
  by move=> i; rewrite mul_conjC_ge0.
have [i0 Hi0] : exists i, v 0 i != 0 by apply/rV0Pn.
have Hdot_gt0 : 0 < dot.
  rewrite /dot (bigD1 i0) //= ltr_wpDr// ?mul_conjC_gt0//.
  by apply: sumr_ge0 => i _; exact: Hdot_ge0.
have Hdot_neq0 : dot != 0 by rewrite lt0r_neq0.
have Hlhs : \sum_i (v *m Sc) 0 i * (v 0 i)^* = a * dot.
  rewrite mulr_sumr; apply: eq_bigr => i _.
  by rewrite Hpt mulrA.
have Hrhs : \sum_i v 0 i * ((v *m Sc) 0 i)^* = a^* * dot.
  rewrite mulr_sumr; apply: eq_bigr => i _.
  by rewrite Hpt rmorphM mulrCA.
have Hswap : \sum_i v 0 i * ((v *m Sc) 0 i)^* = \sum_i (v *m Sc) 0 i * (v 0 i)^*.
  have Hconj : forall i, ((v *m Sc) 0 i)^* = \sum_j (v 0 j)^* * Sc j i.
    move=> i; rewrite mxE raddf_sum /=; apply: eq_bigr => j _.
    rewrite rmorphM; congr (_ * _).
    rewrite /Sc mxE; apply: conj_Creal; apply/complex_realP.
    by exists (S j i).
  under eq_bigr => i _ do rewrite Hconj mulr_sumr.
  rewrite exchange_big /=; apply: eq_bigr => i _.
  rewrite mxE mulr_suml; apply: eq_bigr => k _.
  by rewrite (Sc_sym_c i k) mulrA mulrAC.
rewrite Hlhs Hrhs in Hswap.
have Hkey : (a^* - a) * dot = 0.
  by rewrite mulrBl Hswap subrr.
have Hsub0 : a^* - a == 0.
  move: Hkey => /eqP; rewrite mulf_eq0 (negbTE Hdot_neq0) orbF //.
apply/eqP; move: Hsub0; rewrite subr_eq0 => /eqP //.
Qed.

(* Real and imaginary parts of a row vector, entrywise, landing in 'rV[R]_n
   directly (complex.v's own Re/Im : C -> R, not the C -> C generic ones). *)
Definition rvRe (v : 'rV[C]_n) : 'rV[R]_n := map_mx (@complex.Re R) v.
Definition rvIm (v : 'rV[C]_n) : 'rV[R]_n := map_mx (@complex.Im R) v.

Lemma rv_ReIm_split (v : 'rV[C]_n) i :
  v 0 i = real_complex R (rvRe v 0 i) + 'i * real_complex R (rvIm v 0 i).
Proof.
rewrite /rvRe /rvIm !mxE; case: (v 0 i) => a b /=.
by apply/eqP; rewrite eq_complex; simpc.
Qed.

Lemma complex_decomp (X Y : R) :
  real_complex R X + 'i * real_complex R Y = Complex X Y.
Proof. by apply/eqP; rewrite eq_complex; simpc. Qed.

Theorem real_eigenvector_exists :
  exists u : 'rV[R]_n, u != 0 /\ exists a0 : R, u *m S = a0 *: u.
Proof.
have [a Ha] := Sc_eigenvalue_exists.
have [v Hv Hv0] := elimT eigenvalueP Ha.
have Harl := sc_eigval_real _ _ Hv Hv0.
have [a0 Ha0] : exists a0 : R, a = real_complex R a0.
  by apply/complex_realP; apply/CrealP.
have Hu := rvRe v; have Hw := rvIm v.
pose u := rvRe v; pose w := rvIm v.
have Hsplit : forall i, v 0 i = real_complex R (u 0 i) + 'i * real_complex R (w 0 i)
  := rv_ReIm_split v.
have Hueq : u *m S = a0 *: u /\ w *m S = a0 *: w.
  have HcS : forall i, (v *m Sc) 0 i
      = real_complex R ((u *m S) 0 i) + 'i * real_complex R ((w *m S) 0 i).
    move=> i; rewrite !mxE.
    transitivity (\sum_j (real_complex R (u 0 j * S j i)
                          + 'i * real_complex R (w 0 j * S j i))).
      apply: eq_bigr => j _.
      rewrite (Hsplit j) /Sc !mxE mulrDl -mulrA ['i * _]mulrC mulrA.
      congr (_ + _); first by rewrite rmorphM.
      by rewrite -mulrA -rmorphM mulrC.
    rewrite big_split /= -raddf_sum; congr (_ + _).
    by rewrite -mulr_sumr -raddf_sum.
  have HcAv : forall i, (a *: v) 0 i
      = real_complex R ((a0 *: u) 0 i) + 'i * real_complex R ((a0 *: w) 0 i).
    move=> i.
    have -> : (a *: v) 0 i = real_complex R a0 * v 0 i by rewrite mxE Ha0.
    rewrite (Hsplit i) mulrDr.
    have -> : (a0 *: u) 0 i = a0 * u 0 i by rewrite mxE.
    have -> : (a0 *: w) 0 i = a0 * w 0 i by rewrite mxE.
    congr (_ + _); first by rewrite rmorphM.
    by rewrite mulrCA rmorphM.
  have Hcomb : forall i,
      real_complex R ((u *m S) 0 i) + 'i * real_complex R ((w *m S) 0 i)
    = real_complex R ((a0 *: u) 0 i) + 'i * real_complex R ((a0 *: w) 0 i).
    by move=> i; rewrite -(HcS i) -(HcAv i) Hv.
  have HcombC : forall i,
      Complex ((u *m S) 0 i) ((w *m S) 0 i)
    = Complex ((a0 *: u) 0 i) ((a0 *: w) 0 i).
    by move=> i; rewrite -!complex_decomp; exact: Hcomb.
  split; apply/matrixP => x i; rewrite ord1.
    by case: (HcombC i).
  by case: (HcombC i).
have [u0|w0] := boolP (u == 0).
  exists w; split; last by exists a0; case: Hueq.
  apply/negP => /eqP Hw0; move/negP: Hv0; apply.
  apply/eqP/rowP => i.
  by rewrite Hsplit (eqP u0) Hw0 !mxE !raddf0 mulr0 addr0.
exists u; split; first exact: w0.
by exists a0; case: Hueq.
Qed.

End RealEigenvectorExists.
