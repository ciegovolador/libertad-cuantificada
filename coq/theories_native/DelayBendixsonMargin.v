(** * A Bendixson margin for observation delay.

    Proposicion 7 splits a game Jacobian into a symmetric part S_J (real
    spectrum, flip crossings) and an antisymmetric part A (rotation, Hopf),
    and bounds Re lambda by S_J and |Im lambda| by |A|_2 (Bendixson 1902).
    DelaySymmetricBlocksSafe.v shows that with NO antisymmetric part an
    observation delay never destabilizes.  This file gives the margin
    (2026-09-11): write the own block A = S_A + K_A and the cross block
    B = S_B + K_B with S symmetric and K antisymmetric; if the symmetric parts
    have numerical radius rho (|v (S_A +- S_B) v^*| <= rho |v|^2) and the
    antisymmetric parts have numerical radii kappa_A, kappa_B, then

        rho + kappa_A + kappa_B < 1   ==>   no delayed mode reaches the unit
                                             circle, for every delay k.

    Proof: the quadratic form of a symmetric real matrix is real
    (cqform_real) and that of an antisymmetric one is purely imaginary
    (cqform_imag, the same index swap with a sign); q_A = s_A + t_A and
    q_B = s_B + t_B, so |q_A| + |q_B| <= (|s_A| + |s_B|) + (|t_A| + |t_B|)
    <= (rho + kappa_A + kappa_B) |v|^2 < |v|^2, and the scalar equation
    lambda^(k+1) d = lambda^k q_A + q_B (mode_scalar) plus the real triangle
    lemma delayed_scalar_root_lt1 force |lambda| < 1.

    The rotational counterexample of DelaySignAxis.v sits outside the margin
    (rho = 1/2, kappa = 39/50: rho + kappa = 1.28 > 1), as it must.
    Honest scope: numerical radii as hypotheses (for symmetric/antisymmetric
    real matrices they equal the spectral radius / the operator norm, not
    re-proved); sufficient, not necessary; linear. *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
From mathcomp Require Import lra.
From mathcomp.real_closed Require Import complex.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.
Require Import Libertad.DelaySymmetricBlocksSafe.

Set Implicit Arguments.
Unset Strict Implicit.
Unset Printing Implicit Defensive.

Import Order.TTheory GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section RealScalar2.
Variable F : realFieldType.
Lemma abs_sum_le_of_pm (x y r : F) :
  `|x + y| <= r -> `|x - y| <= r -> `|x| + `|y| <= r.
Proof.
rewrite !ler_norml => /andP [H1 H2] /andP [H3 H4].
case: (lerP 0 x) => Hx; case: (lerP 0 y) => Hy;
  rewrite ?(ger0_norm Hx) ?(ltr0_norm Hx) ?(ger0_norm Hy) ?(ltr0_norm Hy); lra.
Qed.
End RealScalar2.

Section Imag.
Variable n : nat.
Local Notation C := R[i].

(* the quadratic form of a real antisymmetric matrix is purely imaginary *)
Lemma cqform_imag (K : 'M[R]_n) (v : 'rV[C]_n) :
  (forall i j, K i j = - K j i) -> (cqform K v)^* = - cqform K v.
Proof.
move=> Kanti.
rewrite /cqform raddf_sum /= -sumrN.
have Hconj : forall i, ((v *m cmx K) 0 i)^* = \sum_j (v 0 j)^* * cmx K j i.
  move=> i; rewrite mxE raddf_sum /=; apply: eq_bigr => j _.
  by rewrite rmorphM; congr (_ * _); exact: cmx_real.
transitivity (\sum_i \sum_j (v 0 j)^* * cmx K j i * v 0 i).
  apply: eq_bigr => i _.
  by rewrite rmorphM /= conjCK Hconj mulr_suml.
rewrite exchange_big /=; apply: eq_bigr => j _.
rewrite mxE mulr_suml -sumrN; apply: eq_bigr => i _.
have -> : cmx K j i = - cmx K i j by rewrite /cmx !mxE Kanti rmorphN.
by rewrite mulrN mulNr mulrC [(v 0 j)^* * cmx K i j]mulrC mulrA.
Qed.
End Imag.

Section Margin.
Variable n : nat.
Local Notation C := R[i].
Variables SA SB KA KB : 'M[R]_n.
Hypothesis SAsym : forall i j, SA i j = SA j i.
Hypothesis SBsym : forall i j, SB i j = SB j i.
Hypothesis KAanti : forall i j, KA i j = - KA j i.
Hypothesis KBanti : forall i j, KB i j = - KB j i.
Variables rho kA kB : R.
Hypothesis margin : rho + kA + kB < 1.
(* numerical radii of the symmetric parts (as A +- B) and of the antisymmetric parts *)
Hypothesis rangeS_plus : forall v : 'rV[C]_n,
  `|cqform (SA + SB) v| <= real_complex R rho * sqnorm v.
Hypothesis rangeS_minus : forall v : 'rV[C]_n,
  `|cqform (SA - SB) v| <= real_complex R rho * sqnorm v.
Hypothesis rangeKA : forall v : 'rV[C]_n,
  `|cqform KA v| <= real_complex R kA * sqnorm v.
Hypothesis rangeKB : forall v : 'rV[C]_n,
  `|cqform KB v| <= real_complex R kB * sqnorm v.

Theorem delay_bendixson_margin (k : nat) (l : C) (v : 'rV[C]_n) :
  v != 0 ->
  l ^+ k.+1 *: v = l ^+ k *: (v *m cmx (SA + KA)) + v *m cmx (SB + KB) ->
  `|l| < 1.
Proof.
move=> Hv0 Hmode.
have Hsc := mode_scalar Hmode.
rewrite !cqformD in Hsc.
(* real embeddings of the symmetric forms and of the norm *)
have HsA : cqform SA v = real_complex R (complex.Re (cqform SA v))
  by apply: real_is_Re; exact: cqform_real.
have HsB : cqform SB v = real_complex R (complex.Re (cqform SB v))
  by apply: real_is_Re; exact: cqform_real.
have Hd : sqnorm v = real_complex R (complex.Re (sqnorm v))
  by apply: real_is_Re; exact: sqnorm_real.
set sA := complex.Re (cqform SA v). set sB := complex.Re (cqform SB v).
set d := complex.Re (sqnorm v).
have Hdpos : 0 < d.
  by have := sqnorm_gt0 Hv0; rewrite Hd -[0]/(real_complex R 0) ltcR.
have Hd0 : 0 <= d by exact: ltW.
(* |s_A| + |s_B| <= rho d, in R *)
have HsAB : `|sA| + `|sB| <= rho * d.
  apply: abs_sum_le_of_pm.
  - have := rangeS_plus v.
    by rewrite cqformD HsA HsB Hd -rmorphD /= norm_real_complex -rmorphM lecR.
  - have := rangeS_minus v.
    by rewrite cqformB HsA HsB Hd -rmorphB /= norm_real_complex -rmorphM lecR.
(* the antisymmetric forms, as reals: their norms *)
have HtA : `|cqform KA v| = real_complex R (complex.Re `|cqform KA v|) by exact: norm_is_Re.
have HtB : `|cqform KB v| = real_complex R (complex.Re `|cqform KB v|) by exact: norm_is_Re.
set tA := complex.Re `|cqform KA v|. set tB := complex.Re `|cqform KB v|.
have HtA0 : 0 <= tA by have := normr_ge0 (cqform KA v); rewrite HtA -[0]/(real_complex R 0) lecR.
have HtB0 : 0 <= tB by have := normr_ge0 (cqform KB v); rewrite HtB -[0]/(real_complex R 0) lecR.
have HtAk : tA <= kA * d.
  by have := rangeKA v; rewrite HtA Hd -rmorphM lecR.
have HtBk : tB <= kB * d.
  by have := rangeKB v; rewrite HtB Hd -rmorphM lecR.
(* the full forms and their norms *)
set qA := cqform SA v + cqform KA v. set qB := cqform SB v + cqform KB v.
have HqA : `|qA| = real_complex R (complex.Re `|qA|) by exact: norm_is_Re.
have HqB : `|qB| = real_complex R (complex.Re `|qB|) by exact: norm_is_Re.
set pA := complex.Re `|qA|. set pB := complex.Re `|qB|.
have HpA0 : 0 <= pA by have := normr_ge0 qA; rewrite HqA -[0]/(real_complex R 0) lecR.
have HpB0 : 0 <= pB by have := normr_ge0 qB; rewrite HqB -[0]/(real_complex R 0) lecR.
have HpA : pA <= `|sA| + tA.
  have := ler_normD (cqform SA v) (cqform KA v).
  by rewrite -/qA HqA HsA norm_real_complex HtA -rmorphD lecR.
have HpB : pB <= `|sB| + tB.
  have := ler_normD (cqform SB v) (cqform KB v).
  by rewrite -/qB HqB HsB norm_real_complex HtB -rmorphD lecR.
have Hpq : pA + pB < d.
  have : pA + pB <= (rho + kA + kB) * d by nra.
  move=> H; apply: (le_lt_trans H).
  by rewrite -{2}(mul1r d) ltr_pM2r.
(* the modulus of the scalar equation *)
set t := complex.Re `|l|.
have Hlt : `|l| = real_complex R t by rewrite /t -norm_is_Re.
have Ht0 : 0 <= t.
  by have := normr_ge0 l; rewrite Hlt -[0]/(real_complex R 0) lecR.
have Hle : t ^+ k.+1 * d <= t ^+ k * pA + pB.
  have Hn := congr1 (fun z : C => `|z|) Hsc.
  rewrite /= normrM normrX Hlt Hd -/qA -/qB in Hn.
  rewrite norm_real_complex (ger0_norm Hd0) -rmorphXn -rmorphM in Hn.
  have Htri : `|l ^+ k * qA + qB| <= `|l| ^+ k * `|qA| + `|qB|.
    apply: (le_trans (ler_normD (l ^+ k * qA) qB)).
    by rewrite normrM normrX.
  rewrite Hlt HqA HqB -rmorphXn -rmorphM -rmorphD in Htri.
  by move: Htri; rewrite -Hn lecR.
have := delayed_scalar_root_lt1 Ht0 HpA0 HpB0 Hdpos Hpq Hle.
have H1 : (1 : C) = real_complex R 1 by rewrite rmorph1.
by rewrite Hlt H1 ltcR.
Qed.
End Margin.
