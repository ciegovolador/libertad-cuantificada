(** * Symmetric coupled maps are never destabilized by observation delay.

    The "nothing crosses earlier" half of Apendice K.13's delay claim, for
    blocks of any dimension (2026-09-11).  DelaySignAxis.v proves it for two
    scalar players with same-sign coupling; analysis/delay_general_softmax.py
    measures it on the satiated softmax game (24 instances, k <= 10) and a
    random scan finds the block-level condition: A and B SYMMETRIC (0/400
    destabilized) against any rotation inside a player (26/400).  This is
    Proposicion 7's axis -- the antisymmetric part must vanish over the whole
    coupled map, not only across the players.  The satiated softmax game is
    an INSTANCE, not an approximation: in the units S = D^(1/2) given by its
    joint partition function its own and cross blocks are exactly symmetric
    (CoupledFreeEnergyIsLyapunov.v, 2026-10-10), so the measured margin
    rho + kappa < 1 is not needed there.

    Setting.  A, B : 'M[R]_n real symmetric.  Delayed system
    x_{t+1} = A x_t + B x_{t-k}; a delayed mode is a complex lambda and a
    nonzero complex row vector v with lambda^(k+1) v = lambda^k v A + v B.
    The k = 0 stability hypothesis is the NUMERICAL RANGE of A + B and of
    A - B inside (-1, 1): for every v <> 0, |v (A +- B) v^*| < |v|^2.  For
    symmetric matrices this is the statement "all eigenvalues in (-1, 1)"
    (the numerical range of a Hermitian matrix is the convex hull of its
    spectrum); for a bipartite B the A - B half follows from the A + B half by
    DelayFlipBlocks.v's conjugation.

    Proof.  Multiply the mode equation by v^* and sum: with d = |v|^2 > 0,
    q_A = v A v^*, q_B = v B v^* -- both REAL because A, B are real symmetric
    (quadratic_form_real, the same swap argument as
    AntisymmetricPurelyImaginary.v with symmetry in place of antisymmetry) --
    we get the scalar equation lambda^(k+1) d = lambda^k q_A + q_B.  The two
    numerical-range bounds give |q_A| + |q_B| < d (abs_sum_lt_of_pm), and the
    scalar triangle argument of DelaySignAxis.v's root_inside_triangle, here
    as delayed_scalar_root_lt1 over the real modulus, forces |lambda| < 1.

    Honest scope: the hypothesis is the numerical range in (-1,1) (stated on
    complex vectors); the equivalence with "spectrum in (-1,1)" for symmetric
    real matrices is the standard Rayleigh fact and is NOT re-proved here.
    Lyapunov/contraction consequences are not drawn. *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
From mathcomp Require Import lra ring.
From mathcomp.real_closed Require Import complex.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.

Set Implicit Arguments.
Unset Strict Implicit.
Unset Printing Implicit Defensive.

Import Order.TTheory GRing.Theory Num.Theory.
Local Open Scope ring_scope.

(* ------------------------------------------------------------------ *)
(* real scalar lemmas                                                  *)
(* ------------------------------------------------------------------ *)
Section RealScalar.
Variable F : realFieldType.

(* |x| + |y| = max(|x+y|, |x-y|); we only need the "<" transfer *)
Lemma abs_sum_lt_of_pm (x y d : F) :
  `|x + y| < d -> `|x - y| < d -> `|x| + `|y| < d.
Proof.
rewrite !ltr_norml => /andP [H1 H2] /andP [H3 H4].
case: (lerP 0 x) => Hx; case: (lerP 0 y) => Hy;
  rewrite ?(ger0_norm Hx) ?(ltr0_norm Hx) ?(ger0_norm Hy) ?(ltr0_norm Hy); lra.
Qed.

(* t^(k+1) d <= t^k p + q with p + q < d forces t < 1 (t, p, q >= 0, d > 0) *)
Lemma delayed_scalar_root_lt1 (t p q d : F) (k : nat) :
  0 <= t -> 0 <= p -> 0 <= q -> 0 < d -> p + q < d ->
  t ^+ k.+1 * d <= t ^+ k * p + q -> t < 1.
Proof.
move=> Ht Hp Hq Hd Hpq Hle.
rewrite ltNge; apply/negP => Ht1.
have Htk : 1 <= t ^+ k by apply: exprn_ege1.
move: Hle; rewrite exprS.
set u := t ^+ k => Hle.
(* u (t d - p) <= q < d - p <= t d - p <= u (t d - p) *)
have Hpos : 0 < t * d - p by nra.
have H2 : t * d - p <= u * (t * d - p).
  by rewrite -{1}(mul1r (t * d - p)) ler_pM2r.
nra.
Qed.

End RealScalar.

(* ------------------------------------------------------------------ *)
(* complex quadratic forms of real symmetric matrices                  *)
(* ------------------------------------------------------------------ *)
Section QuadraticForms.
Variable n : nat.
Local Notation C := R[i].

Definition cmx (M : 'M[R]_n) : 'M[C]_n := map_mx (real_complex R) M.

(* the sesquilinear form v M v^* and the squared norm *)
Definition cqform (M : 'M[R]_n) (v : 'rV[C]_n) : C :=
  \sum_i (v *m cmx M) 0 i * (v 0 i)^*.
Definition sqnorm (v : 'rV[C]_n) : C := \sum_i v 0 i * (v 0 i)^*.

Lemma cmx_real (M : 'M[R]_n) i j : (cmx M i j)^* = cmx M i j.
Proof.
rewrite /cmx mxE; apply: conj_Creal; apply/complex_realP.
by exists (M i j).
Qed.

Lemma cmxD (M N : 'M[R]_n) : cmx (M + N) = cmx M + cmx N.
Proof. by rewrite /cmx map_mxD. Qed.

Lemma cmxB (M N : 'M[R]_n) : cmx (M - N) = cmx M - cmx N.
Proof. by rewrite /cmx map_mxB. Qed.

Lemma cqformD (M N : 'M[R]_n) (v : 'rV[C]_n) :
  cqform (M + N) v = cqform M v + cqform N v.
Proof.
rewrite /cqform cmxD mulmxDr -big_split /=; apply: eq_bigr => i _.
by rewrite mxE mulrDl.
Qed.

Lemma cqformB (M N : 'M[R]_n) (v : 'rV[C]_n) :
  cqform (M - N) v = cqform M v - cqform N v.
Proof.
rewrite /cqform cmxB mulmxBr -sumrB; apply: eq_bigr => i _.
by rewrite !mxE mulrBl.
Qed.

(* the quadratic form of a real symmetric matrix is real *)
Lemma cqform_real (M : 'M[R]_n) (v : 'rV[C]_n) :
  (forall i j, M i j = M j i) -> (cqform M v)^* = cqform M v.
Proof.
move=> Msym.
rewrite /cqform raddf_sum /=.
have Hconj : forall i, ((v *m cmx M) 0 i)^* = \sum_j (v 0 j)^* * cmx M j i.
  move=> i; rewrite mxE raddf_sum /=; apply: eq_bigr => j _.
  by rewrite rmorphM; congr (_ * _); exact: cmx_real.
transitivity (\sum_i \sum_j (v 0 j)^* * cmx M j i * v 0 i).
  apply: eq_bigr => i _.
  by rewrite rmorphM /= conjCK Hconj mulr_suml.
rewrite exchange_big /=; apply: eq_bigr => j _.
rewrite mxE mulr_suml; apply: eq_bigr => i _.
have -> : cmx M j i = cmx M i j by rewrite /cmx !mxE Msym.
by rewrite mulrC [(v 0 j)^* * cmx M i j]mulrC mulrA.
Qed.

Lemma sqnorm_gt0 (v : 'rV[C]_n) : v != 0 -> 0 < sqnorm v.
Proof.
move=> Hv0.
have [i0 Hi0] : exists i, v 0 i != 0 by apply/rV0Pn.
rewrite /sqnorm (bigD1 i0) //= ltr_wpDr// ?mul_conjC_gt0//.
by apply: sumr_ge0 => i _; exact: mul_conjC_ge0.
Qed.

Lemma sqnorm_real (v : 'rV[C]_n) : (sqnorm v)^* = sqnorm v.
Proof.
rewrite /sqnorm raddf_sum /=; apply: eq_bigr => i _.
by rewrite rmorphM /= conjCK mulrC.
Qed.

(* the mode equation contracted with v^* *)
Lemma mode_scalar (M N : 'M[R]_n) (v : 'rV[C]_n) (l : C) (k : nat) :
  l ^+ k.+1 *: v = l ^+ k *: (v *m cmx M) + v *m cmx N ->
  l ^+ k.+1 * sqnorm v = l ^+ k * cqform M v + cqform N v.
Proof.
move=> Heq.
rewrite /sqnorm /cqform !mulr_sumr -big_split /=; apply: eq_bigr => i _.
have Hi := congr1 (fun w : 'rV[C]_n => w 0 i) Heq; rewrite !mxE in Hi.
by rewrite mulrA Hi !mxE mulrDl mulrA.
Qed.
End QuadraticForms.

(* ------------------------------------------------------------------ *)
(* the theorem                                                         *)
(* ------------------------------------------------------------------ *)
Section Main.
Variable n : nat.
Local Notation C := R[i].
Variables A B : 'M[R]_n.
Hypothesis Asym : forall i j, A i j = A j i.
Hypothesis Bsym : forall i j, B i j = B j i.

(* k = 0 stability as numerical range in (-1, 1), for A + B and for A - B *)
Hypothesis range_plus : forall v : 'rV[C]_n, v != 0 ->
  `|cqform (A + B) v| < sqnorm v.
Hypothesis range_minus : forall v : 'rV[C]_n, v != 0 ->
  `|cqform (A - B) v| < sqnorm v.

(* a real complex number is its real part *)
Lemma real_is_Re (z : C) : z^* = z -> z = real_complex R (complex.Re z).
Proof.
move=> Hz; have Hr : z \is Num.real by rewrite CrealE Hz.
by have [k ->] := (complex_realP z) Hr.
Qed.

(* norm of an embedded real *)
Lemma norm_real_complex (x : R) : `|real_complex R x| = real_complex R `|x|.
Proof.
case: (lerP 0 x) => Hx.
- by rewrite !ger0_norm // -[0]/(real_complex R 0) lecR.
- rewrite !ltr0_norm ?rmorphN //.
  by rewrite -[0]/(real_complex R 0) ltcR.
Qed.

(* the norm is an embedded real *)
Lemma norm_is_Re (z : C) : `|z| = real_complex R (complex.Re `|z|).
Proof. by apply: real_is_Re; apply/eqP; rewrite -CrealE normr_real. Qed.

Theorem symmetric_delay_never_destabilizes (k : nat) (l : C) (v : 'rV[C]_n) :
  v != 0 ->
  l ^+ k.+1 *: v = l ^+ k *: (v *m cmx A) + v *m cmx B ->
  `|l| < 1.
Proof.
move=> Hv0 Hmode.
have Hsc := mode_scalar Hmode.
(* the three scalars are real *)
have HqA : cqform A v = real_complex R (complex.Re (cqform A v))
  by apply: real_is_Re; exact: cqform_real.
have HqB : cqform B v = real_complex R (complex.Re (cqform B v))
  by apply: real_is_Re; exact: cqform_real.
have Hd : sqnorm v = real_complex R (complex.Re (sqnorm v))
  by apply: real_is_Re; exact: sqnorm_real.
set a := complex.Re (cqform A v). set b := complex.Re (cqform B v).
set d := complex.Re (sqnorm v).
have Hdpos : 0 < d.
  by have := sqnorm_gt0 Hv0; rewrite Hd -[0]/(real_complex R 0) ltcR.
(* |a| + |b| < d from the two numerical-range bounds *)
have Hab : `|a| + `|b| < d.
  apply: abs_sum_lt_of_pm.
  - have := range_plus Hv0.
    by rewrite cqformD HqA HqB Hd -rmorphD /= norm_real_complex ltcR.
  - have := range_minus Hv0.
    by rewrite cqformB HqA HqB Hd -rmorphB /= norm_real_complex ltcR.
(* modulus of the scalar equation, transferred to R *)
set t := complex.Re `|l|.
have Hlt : `|l| = real_complex R t by rewrite /t -norm_is_Re.
have Ht0 : 0 <= t.
  by have := normr_ge0 l; rewrite Hlt -[0]/(real_complex R 0) lecR.
have Hle : t ^+ k.+1 * d <= t ^+ k * `|a| + `|b|.
  have Hn := congr1 (fun z : C => `|z|) Hsc.
  rewrite /= normrM normrX Hlt Hd HqA HqB in Hn.
  rewrite norm_real_complex (ger0_norm (ltW Hdpos)) -rmorphXn -rmorphM in Hn.
  have Htri : `|(l ^+ k) * real_complex R a + real_complex R b|
              <= `|l| ^+ k * real_complex R `|a| + real_complex R `|b|.
    apply: (le_trans (ler_normD (l ^+ k * real_complex R a) (real_complex R b))).
    by rewrite normrM normrX !norm_real_complex.
  rewrite Hlt -rmorphXn -rmorphM -rmorphD in Htri.
  by move: Htri; rewrite -Hn lecR.
have := delayed_scalar_root_lt1 Ht0 (normr_ge0 a) (normr_ge0 b) Hdpos Hab Hle.
have H1 : (1 : C) = real_complex R 1 by rewrite rmorph1.
by rewrite Hlt H1 ltcR.
Qed.
End Main.
