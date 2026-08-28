(** * The attention Hessian's Rayleigh bound upgraded to the cross-term bound,
    via the general spectral lemma

    Specializes `OperatorMonotoneFromSpectral.v`'s generic `qform_sq_le_qform`
    to the concrete satiated-branch Hessian `Hess` (`OperatorNormAttention.v`,
    section `HessianSmoothness`, `Hess T := (T^-1)^2 *: (Wq^T *m CCov *m Wq)`).
    `hessian_smooth`/`hessian_qform_le` only give the Rayleigh bound `0 <= dotp
    x (Hess x) <= L * nsq x`; this file gives the STRONGER pointwise cross-term
    bound `nsq (Hess x) <= L * dotp x (Hess x)` that Baillon-Haddad cocoercivity
    needs (see `sources/observacion11-cocoercividad-desde-hessiano-2026-08-27.md`).

    [CCov_sym]/[Hess_sym]: `CCov` and `Hess T` are symmetric matrices -- `CCov`
    termwise (each summand `v_j *m (v_j)^T` is self-transpose since the two
    covariance families coincide, `v=c`), `Hess T` by conjugation preserving
    symmetry (`(Wq^T *m CCov *m Wq)^T = Wq^T *m CCov^T *m Wq`, `CCov^T=CCov`).

    [Hess_psd]: pointwise positive-semidefiniteness, directly from
    `hess_qform`'s sum-of-squares form (`dotp x (Hess x) = (T^-1)^2 * sum_j w_j
    * (...)^2`, manifestly >= 0) -- no new algebra, just reading off the sign.

    [hess_cross_term_le]: the payoff. `qform_sq_le_qform` applied to
    `Hess_sym` plus the Rayleigh bound assembled from `Hess_psd` (lower) and
    `hessian_smooth` (upper, already proven) gives the cross-term bound
    directly. 0 `Admitted`.

    HONEST SCOPE: still native mathcomp only (not ported to WASM `Coq.Reals`),
    and still just the pointwise bound at a single point `p` (encoded here as
    the ambient `Wq`/`w`/`e` -- the weights `w` implicitly depend on `p` via
    softmax, held fixed as section parameters, same convention as
    `hessian_smooth` itself). Assembling this into the full cocoercivity
    conclusion between two points needs the segment-integral step
    (`JacobianSegmentIntegralBound.v`'s technique, ported to WASM) -- next
    session's work, per the sources doc's Pista B.

    REQUIRES the native Coq + mathcomp toolchain (opam switch [libertad-coq]).
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad HessianOperatorMonotone.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first; must be built after `OperatorNormAttention.v` and
    `OperatorMonotoneFromSpectral.v` and their own dependency chains). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Libertad.OperatorNormAttention.
Require Import Libertad.OperatorMonotoneFromSpectral.

Set Implicit Arguments.
Unset Strict Implicit.
Unset Printing Implicit Defensive.

Import Order.TTheory GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section HessianOperatorMonotone.

Variable d : nat.
Variable J : finType.
Variables (w : J -> R) (e : J -> 'cV[R]_d).
Hypothesis w0 : forall j, 0 <= w j.
Hypothesis w1 : \sum_j w j = 1.
Variables (Wq Wk : 'M[R]_d).
Variables (bq bk RE2 : R).
Hypothesis hq : opnorm2_le Wq bq.
Hypothesis hk : opnorm2_le Wk bk.
Hypothesis bq0 : 0 <= bq.
Hypothesis bk0 : 0 <= bk.
Hypothesis hRE : forall j, nsq (e j) <= RE2.
Variable T : R.
Hypothesis hT : 0 < T.

Lemma CCov_sym : (CCov w e Wk)^T = CCov w e Wk.
Proof.
rewrite /CCov /cov linear_sum /=.
apply: eq_bigr => j _.
by rewrite linearZ /= trmx_mul trmxK.
Qed.

Theorem Hess_sym : (Hess w e Wq Wk T)^T = Hess w e Wq Wk T.
Proof.
rewrite /Hess linearZ /= !trmx_mul CCov_sym trmxK mulmxA.
by [].
Qed.

Theorem Hess_psd (x : 'cV[R]_d) : 0 <= dotp x (Hess w e Wq Wk T *m x).
Proof.
rewrite hess_qform.
apply: mulr_ge0; first exact: sqr_ge0.
apply: sumr_ge0 => j _.
by apply: mulr_ge0 => //; exact: sqr_ge0.
Qed.

Theorem hess_cross_term_le (L : R) (hL : L = bq * bk * RE2 / T ^+ 2) :
  forall x : 'cV[R]_d,
    nsq (Hess w e Wq Wk T *m x) <= L * dotp x (Hess w e Wq Wk T *m x).
Proof.
apply: (qform_sq_le_qform Hess_sym).
move=> y; apply/andP; split.
- exact: (Hess_psd y).
- exact: (hessian_smooth w0 w1 hq hk bq0 bk0 hRE hT hL y).
Qed.

End HessianOperatorMonotone.
