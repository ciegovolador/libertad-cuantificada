(** * The antisymmetric determinant identity: det(1+A) = prod_k(1+mu_k^2)

    Closes the LAST remaining gap this whole Tier A-D thread was built
    toward (2026-08-24, continuation): for ANY real antisymmetric matrix A
    (not just the auxiliary conjugated operator `S^{-1/2}*A'*S^{-1/2}` from
    earlier files -- a genuine, standalone antisymmetric matrix), there is
    an explicit list of real numbers mu_1,...,mu_r such that
    `det(1%:M + A) = prod_k(1 + mu_k^2)`. Combined with
    `PositiveDefiniteInverseSqrt.v`'s `det_S_congruent`
    (`det(S+A) = det S * det(1 + Sinvhalf*A*Sinvhalf)`), this gives
    Proposicion 14(iv)'s full determinant identity
    `det J = det S_J * prod_k(1+mu_k^2)` for `J := S_J + A`, in one line:
    `det_S_congruent A` followed by `antisym_det_one_plus` applied to
    `Sinvhalf*A*Sinvhalf` (which `GeneralizedEigenvalueMetric.v`'s
    `Ap_antisym` already shows is antisymmetric).

    THE HARD PART, stated plainly: `AntisymmetricPurelyImaginary.v` (closed
    2026-08-22) shows each INDIVIDUAL eigenvalue of an antisymmetric matrix
    is purely imaginary. That is not enough for the determinant identity --
    it needs the FULL characteristic polynomial's root multiset (with
    multiplicity) to be closed under negation, so the roots pair up as
    +-i*mu_k (mu_k > 0) with at most one unpaired 0, giving
    `det(1+A) = prod(1+i*mu_k)(1-i*mu_k)... = prod(1+mu_k^2)`. This file
    supplies exactly that missing multiset-pairing argument, built from
    scratch (not available ready-made anywhere in mathcomp).

    [map_horner_char_poly_mx]/[horner_char_poly]: a small generic bridge
    lemma this project didn't have before -- evaluating `char_poly M` at a
    scalar `c` equals `det(c%:M - M)`. Proof: `char_poly_mx M`'s entries are
    literally `'X *+ (i==j) - (M i j)%:P`; evaluating each entry at `c` via
    the ring-homomorphism `horner_eval c` and using that `det` commutes with
    any ring hom (`det_map_mx`) gives exactly `c%:M - M`.

    [prod_const_C]: `prod_(z<-s) x = x^(size s)` -- a two-line induction,
    needed to factor `(-1)^n` out of `prod_(z<-r)(-1-z)`.

    [cancel2_perm]: if `perm_eq (x::y::s) (y::x::t)` then `perm_eq s t` --
    cancelling a swapped pair of elements from both sides of a `perm_eq`.
    Built from `perm_catCA` (a 2-element swap is a valid permutation) plus
    `perm_cons` (which, contrary to a first guess from its name, cancels ONE
    matching head element at a time, not a swap).

    [neg_self0]: `z = -z -> z = 0` -- elementary characteristic-zero algebra
    (`z=-z` gives `2z=0`, and `2 != 0` in a field of characteristic 0).

    [purely_imag_witness]/[one_sub_sqr_imag]: extracting a real witness
    `mu` from `z + z^* = 0` (same real/imaginary-part-extraction style as
    `RealEigenvectorExists.v`/`GeneralizedEigenvalueMetric.v`), and the
    algebraic identity `1 - (i*mu)^2 = (1+mu^2)%:C` this witness needs.

    [prod_one_plus_pairs]: THE central new combinatorial theorem. For any
    list `r` of complex numbers, each purely imaginary (`z + z^* = 0`) and
    closed under negation as a MULTISET (`perm_eq r [seq -z | z <- r]`),
    there is a real list `ms` with `prod_(z<-r)(1+z) = (prod_(m<-ms)(1+m^2))%:C`.
    Proof: strong induction on `size r` (via `ltn_ind`). Empty list trivial.
    Nonempty `z0::r1`: since `r`'s multiset is negation-closed, `z0` itself
    is in the negated multiset, giving two cases. (a) `z0 = -z0` (so `z0=0`
    by [neg_self0]): drop `z0`, recurse on `r1` (still negation-closed,
    via `perm_cons` cancelling the now-equal head `0=-0` on both sides),
    multiply by `1+0=1`. (b) `z0 \in [seq -z|z<-r1]`, i.e. `w := -z0 \in r1`:
    remove `w` from `r1` via `rem`/`perm_to_rem`, giving `r2` with
    `size r2 = size r1 - 1`; a chain of `perm_eq` manipulations (matching
    `z0::w::r2` against `w::z0::[seq-z|z<-r2]`, both derived from the
    original hypothesis applied to `z0::r1`) plus [cancel2_perm] gives `r2`
    is ALSO negation-closed, letting the induction recurse on `r2` (two
    shorter, `size r1 - 1 = size r0 - 2`). Multiply the recursive product by
    `(1+z0)(1+w) = (1+z0)(1-z0) = 1-z0^2 = 1+mu^2` (via
    [one_sub_sqr_imag], `mu` from [purely_imag_witness]) and prepend `mu` to
    `ms`.

    [Ac2]/[char_poly_self_conj2]: the complexification `Ac2 := map_mx
    real_complex A`, and the fact its own characteristic polynomial is
    self-conjugate (`map_poly conjc (char_poly Ac2) = char_poly Ac2`) --
    because it's literally the image, under the real embedding, of the REAL
    polynomial `char_poly A` (`map_char_poly`), and `conjc` fixes every
    real-embedded coefficient (`conjc_real`).

    [char_poly_normal_form]: `char_poly Ac2` factors as an explicit product
    of linear factors over its own root list `r`, via mathcomp's own
    `closed_field_poly_normal` (existence of a full root list, with
    multiplicity, over an algebraically closed field) plus monicity
    (`char_poly_monic`) to discard the leading-coefficient scalar.

    [root_purely_imaginary]: every element of that root list, being (by
    `eigenvalue_root_char`) an eigenvalue of `Ac2`, is purely imaginary --
    directly reusing `AntisymmetricPurelyImaginary.v`'s already-closed
    theorem, applied to an eigenvector witness from `eigenvalueP`. This is
    the one place this file leans on the earlier session's individual-
    eigenvalue result rather than re-deriving it.

    [root_list_conj_invariant]: the root list `r`, conjugated entrywise,
    equals `r` itself AS A MULTISET (`perm_eq [seq z^* | z<-r] r`) --
    mathcomp's own `prod_XsubC_eq` (equal products of monic linear factors
    force their root lists to be permutations of each other) applied to
    `char_poly_self_conj2`, after converting the polynomial identity from
    "map_poly of a product" to "product over a mapped list" via `big_map`/
    `map_prod_XsubC`.

    [antisym_det_one_plus]: the main theorem, assembling everything. Combine
    [root_purely_imaginary] with [root_list_conj_invariant] (converting
    conjugation-invariance to negation-invariance since every root is
    purely imaginary, `z^* = -z`) to get [prod_one_plus_pairs]'s exact two
    hypotheses on `r`; extract `ms`. Then relate `prod_(z<-r)(1+z)` to
    `det(1%:M+Ac2)` by evaluating the factored `char_poly Ac2` at `X=-1`
    two ways -- as `prod_(z<-r)(-1-z) = (-1)^n * prod_(z<-r)(1+z)`
    ([prod_const_C] plus factoring `-1` out of each linear term), and as
    `det((-1)%:M-Ac2) = (-1)^n * det(1%:M+Ac2)` ([horner_char_poly] plus
    `detZ`) -- cancel the common nonzero `(-1)^n` factor
    (`mulfI`/characteristic-zero), then transport the resulting complex
    equation `det(1%:M+Ac2) = (prod ms)%:C` back down to a REAL equation
    `det(1%:M+A) = prod ms` via `det_map_mx` (det commutes with the
    embedding) and injectivity of `real_complex` itself (its own
    definitional unfolding, a one-line `case` on the underlying pair).

    Pure algebra plus mathcomp's own polynomial/complex-field machinery --
    needs `rocq-mathcomp-real-closed` (same as `AntisymmetricPurelyImaginary.v`).

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq],
    with [rocq-mathcomp-real-closed] installed. Does NOT compile under
    [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad AntisymmetricDeterminantIdentity.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first; must be built after `AntisymmetricPurelyImaginary.v`). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra poly polydiv mxpoly.
From mathcomp.real_closed Require Import complex.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.
Require Import Libertad.AntisymmetricPurelyImaginary.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.
Local Notation C := R[i].

Lemma map_horner_char_poly_mx (m : nat) (M : 'M[C]_m) (c : C) :
  map_mx (horner_eval c) (char_poly_mx M) = c%:M - M.
Proof.
apply/matrixP => i j.
by rewrite !mxE horner_evalE !hornerE hornerMn hornerX.
Qed.

Lemma horner_char_poly (m : nat) (M : 'M[C]_m) (c : C) :
  (char_poly M).[c] = \det (c%:M - M).
Proof.
rewrite /char_poly -(map_horner_char_poly_mx m M c).
rewrite (@det_map_mx _ _ (horner_eval c) m (char_poly_mx M)).
by [].
Qed.

Lemma prod_const_C (x : C) (s : seq C) : \prod_(z <- s) x = x ^+ (size s).
Proof.
elim: s => [|a s IH] /=; first by rewrite big_nil expr0.
by rewrite big_cons IH exprS.
Qed.

Lemma cancel2_perm (x y : C) (s t : seq C) :
  perm_eq (x::y::s) (y::x::t) -> perm_eq s t.
Proof.
move=> H.
have H2 : perm_eq (x::y::s) (x::y::t).
  apply: (perm_trans H).
  by rewrite (perm_catCA [:: y] [:: x] t).
move: H2.
by rewrite !perm_cons.
Qed.

Lemma neg_self0 (z0 : C) : z0 = - z0 -> z0 = 0.
Proof.
move=> H.
have H2 : z0 + z0 = 0 by rewrite {1}H addNr.
have H3 : z0 *+ 2 = 0 by rewrite mulr2n.
move: H3.
rewrite -mulr_natr.
move/eqP.
rewrite mulf_eq0 => /orP [/eqP -> // | ].
by rewrite pnatr_eq0.
Qed.

Lemma purely_imag_witness (z : C) : z + z^* = 0 -> exists mu : R, z = 'i * real_complex R mu.
Proof.
case: z => [x y] Hpi.
exists y.
have Hx0 : x = 0.
  move: Hpi => /eqP; rewrite eq_complex /= => /andP [Hre _].
  move: Hre; rewrite -mulr2n mulrn_eq0 /=.
  by move/eqP.
rewrite Hx0; apply/eqP; rewrite eq_complex /=.
apply/andP; split; apply/eqP.
  by rewrite mul0r mul1r subr0.
by rewrite mul0r add0r mul1r.
Qed.

Lemma one_sub_sqr_imag (mu : R) :
  1 - ('i * real_complex R mu) ^+ 2 = real_complex R (1 + mu ^+ 2).
Proof.
rewrite exprMn sqr_i mulN1r opprK.
apply/eqP; rewrite eq_complex /=.
apply/andP; split; apply/eqP.
  by rewrite mulr0 subr0 -expr2.
by rewrite mulr0 mul0r add0r addr0.
Qed.

Lemma prod_one_plus_pairs (r : seq C) :
  (forall z, z \in r -> z + z^* = 0) ->
  perm_eq r [seq - z | z <- r] ->
  exists ms : seq R, \prod_(z <- r) (1 + z) = real_complex R (\prod_(m <- ms) (1 + m^+2)).
Proof.
have main : forall k (r0 : seq C), size r0 = k ->
    (forall z, z \in r0 -> z + z^* = 0) ->
    perm_eq r0 [seq - z | z <- r0] ->
    exists ms : seq R,
      \prod_(z <- r0) (1 + z) = real_complex R (\prod_(m <- ms) (1 + m^+2)).
  elim/ltn_ind => k IHk r0 Hsize Himag Hperm.
  case: r0 Hsize Himag Hperm => [| z0 r1] Hsize Himag Hperm.
    exists [::]; by rewrite !big_nil.
  have Hz0mem : z0 \in [seq - z | z <- z0 :: r1].
    by rewrite -(perm_mem Hperm) mem_head.
  move: Hz0mem.
  rewrite /= in_cons => /orP [Hz0self | Hz0r1].
  - have Hz0_0 : z0 = 0 := neg_self0 z0 (eqP Hz0self).
    have Hperm1 : perm_eq r1 [seq - z | z <- r1].
      move: Hperm.
      rewrite /= Hz0_0 oppr0 => Hperm'.
      by rewrite (perm_cons 0 r1 [seq - z | z <- r1]) in Hperm'.
    have Himag1 : forall z, z \in r1 -> z + z^* = 0.
      move=> z Hz; apply: Himag; by rewrite in_cons Hz orbT.
    have Hk1 : ltn (size r1) k.
      by rewrite -Hsize /= ltnS.
    have [ms1 Hms1] := IHk (size r1) Hk1 r1 erefl Himag1 Hperm1.
    exists ms1.
    rewrite big_cons Hz0_0 addr0 mul1r Hms1.
    by [].
  - move/mapP: Hz0r1 => [w Hw Hweq].
    have Hwz0 : w = - z0 by rewrite Hweq opprK.
    have Hr1perm : perm_eq r1 (w :: rem w r1) := perm_to_rem Hw.
    pose r2 := rem w r1.
    have HLHS : perm_eq (z0::r1) (z0::w::r2).
      by rewrite perm_cons.
    have HRHS : perm_eq [seq - z | z <- z0::r1] (w :: z0 :: [seq - z | z <- r2]).
      rewrite /=.
      have -> : - z0 = w by rewrite Hwz0.
      rewrite perm_cons.
      apply: (perm_trans (perm_map _ Hr1perm)).
      rewrite /=.
      have -> : - w = z0 by rewrite Hwz0 opprK.
      by [].
    have HLHS' : perm_eq (z0::w::r2) (z0::r1).
      by move: HLHS; rewrite perm_sym.
    have Hcombined : perm_eq (z0::w::r2) (w::z0::[seq - z | z <- r2]).
      exact: (perm_trans (perm_trans HLHS' Hperm) HRHS).
    have Hperm2 : perm_eq r2 [seq - z | z <- r2] := cancel2_perm z0 w r2 [seq - z | z <- r2] Hcombined.
    have Hr1mem : forall z, z \in r2 -> z \in r1.
      move=> z Hz; apply: (mem_rem Hz).
    have Himag2 : forall z, z \in r2 -> z + z^* = 0.
      move=> z Hz; apply: Himag; rewrite in_cons; apply/orP; right.
      exact: Hr1mem z Hz.
    have Hsizer2 : size r2 = (size r1).-1 := size_rem Hw.
    have Hk2 : ltn (size r2) k.
      rewrite Hsizer2 -Hsize /=.
      exact: leq_ltn_trans (leq_pred (size r1)) (ltnSn (size r1)).
    have [ms2 Hms2] := IHk (size r2) Hk2 r2 erefl Himag2 Hperm2.
    have Hz0imag := Himag z0 (mem_head z0 r1).
    have [mu Hmu] := purely_imag_witness z0 Hz0imag.
    exists (mu :: ms2).
    rewrite big_cons.
    have Hr1prodeq : \prod_(z<-r1) (1+z) = (1+w) * \prod_(z<-r2) (1+z).
      by rewrite (perm_big _ Hr1perm) big_cons.
    rewrite Hr1prodeq Hms2.
    have Hw_eq : 1 + w = 1 - z0 by rewrite Hwz0.
    rewrite Hw_eq.
    have Heq2 : (1+z0)*(1-z0) = 1 - z0^+2.
      by rewrite mulrBr mulr1 mulrDl mul1r expr2 opprD addrA addrK.
    rewrite mulrA Heq2 Hmu one_sub_sqr_imag -rmorphM.
    congr (real_complex R _).
    by rewrite big_cons.
move=> Himag Hperm.
exact: (main (size r) r erefl Himag Hperm).
Qed.

Section AntisymDet.

Variable n : nat.
Variable A : 'M[R]_n.
Hypothesis Aantisym : forall i j, A i j = - A j i.

Definition Ac2 : 'M[C]_n := map_mx (real_complex R) A.

Lemma char_poly_self_conj2 :
  map_poly conjc (char_poly Ac2) = char_poly Ac2.
Proof.
have Hfg : conjc \o real_complex R =1 real_complex R.
  by move=> x /=; exact: conjc_real.
rewrite /Ac2 -map_char_poly -map_poly_comp.
by rewrite (eq_map_poly Hfg).
Qed.

Lemma char_poly_normal_form :
  { r : seq C | char_poly Ac2 = \prod_(z <- r) ('X - z%:P) }.
Proof.
have [r Hr] := closed_field_poly_normal (char_poly Ac2).
exists r.
by rewrite Hr (monicP (char_poly_monic Ac2)) scale1r.
Qed.

Lemma root_purely_imaginary (z : C) : root (char_poly Ac2) z -> z + z^* = 0.
Proof.
move=> Hroot.
have Heig : eigenvalue Ac2 z.
  by rewrite eigenvalue_root_char.
have [v Hv Hv0] := elimT eigenvalueP Heig.
exact: antisym_eigenvalue_purely_imaginary n A Aantisym z v Hv Hv0.
Qed.

Lemma root_list_conj_invariant (r : seq C) :
  char_poly Ac2 = \prod_(z <- r) ('X - z%:P) ->
  perm_eq [seq z^* | z <- r] r.
Proof.
move=> Hr.
apply: prod_XsubC_eq.
rewrite big_map -(map_prod_XsubC conjc r xpredT (@id C)) -Hr.
have := char_poly_self_conj2.
by rewrite Hr map_prod_XsubC.
Qed.

Theorem antisym_det_one_plus :
  exists ms : seq R, \det (1%:M + A) = \prod_(m <- ms) (1 + m ^+ 2).
Proof.
have [r Hr] := char_poly_normal_form.
have Himag : forall z, z \in r -> z + z^* = 0.
  move=> z Hz.
  apply: root_purely_imaginary.
  by rewrite Hr root_prod_XsubC.
have Hconjperm : perm_eq [seq z^* | z <- r] r := root_list_conj_invariant r Hr.
have Hnegperm : perm_eq r [seq - z | z <- r].
  have Heq2 : [seq z^* | z <- r] = [seq - z | z <- r].
    apply/eq_in_map => z Hz.
    have Hz0 := Himag z Hz.
    apply/eqP; rewrite eq_sym -subr_eq0.
    by rewrite -opprD Hz0 oppr0.
  move: Hconjperm; rewrite Heq2 => H.
  by move: H; rewrite perm_sym.
have [ms Hms] := prod_one_plus_pairs r Himag Hnegperm.
exists ms.
have Hsizer : size r = n.
  have Hlen := size_prod_XsubC r (fun z => z).
  rewrite -Hr size_char_poly in Hlen.
  by case: Hlen.
have Hhorner : (char_poly Ac2).[-1] = \det ((-1)%:M - Ac2) := horner_char_poly n Ac2 (-1).
have Hhorner2 : (char_poly Ac2).[-1] = \prod_(z <- r) (-1 - z).
  by rewrite Hr horner_prod; apply: eq_bigr => z _; rewrite !hornerE.
have HdetC : \det ((-1)%:M - Ac2) = (-1)^+n * \det (1%:M + Ac2).
  have -> : (-1)%:M - Ac2 = (-1) *: (1%:M + Ac2).
    apply/matrixP => i j.
    by rewrite !mxE !mulNrn !mulN1r opprD.
  by rewrite detZ.
have Hprodneg : \prod_(z <- r) (-1 - z) = (-1)^+n * \prod_(z <- r) (1 + z).
  rewrite -Hsizer -(prod_const_C (-1) r) -big_split /=.
  apply: eq_bigr => z _.
  by rewrite mulN1r opprD.
have Hkey : (-1)^+n * \det (1%:M + Ac2) = (-1)^+n * (\prod_(m <- ms) (1 + m ^+ 2))%:C%C.
  rewrite -HdetC -Hhorner Hhorner2 Hprodneg.
  by rewrite Hms.
have Hneg1 : (-1:C) != 0.
  by rewrite oppr_eq0 oner_neq0.
have Hn1 : (-1:C)^+n != 0 := expf_neq0 n Hneg1.
have HdetAc2 : \det (1%:M + Ac2) = (\prod_(m <- ms) (1 + m ^+ 2))%:C%C.
  by apply: (mulfI Hn1); exact: Hkey.
have HAc2eq : 1%:M + Ac2 = map_mx (real_complex R) (1%:M + A).
  rewrite /Ac2 (map_mxD (real_complex R) 1%:M A).
  congr (_ + _).
  by rewrite (map_mx1 (real_complex R)).
have Hfinal : real_complex R (\det (1%:M + A)) = real_complex R (\prod_(m <- ms) (1 + m ^+ 2)).
  rewrite -HdetAc2 HAc2eq.
  by rewrite (det_map_mx (real_complex R) (1%:M + A)).
move: Hfinal; rewrite /real_complex_def.
by case.
Qed.

End AntisymDet.
