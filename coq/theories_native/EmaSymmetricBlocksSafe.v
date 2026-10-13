(** * Reading the other player through an EMA copy never destabilizes
      symmetric blocks, in any dimension (2026-09-12).

    EmaObservationNeverDestabilizes.v proves the scalar channel:
    [[a, b], [tau, 1 - tau]] is Schur-stable for every tau in (0, 1] under
    |a| + |b| < 1.  This file lifts it to blocks of any dimension by the same
    Rayleigh reduction DelaySymmetricBlocksSafe.v uses for delay: A, B real
    symmetric, mode (v, u) (row vectors), l v = v A + u B and
    l u = tau v + (1 - tau) u.  If l = 1 - tau then |l| < 1 outright.
    Otherwise u = tau/(l - (1 - tau)) v, v <> 0, and contracting with v^*:
       (l - (1 - tau)) l d = (l - (1 - tau)) q_A + tau q_B,
    d = |v|^2 > 0 and q_A, q_B real -- the scalar EMA equation with a = q_A/d,
    b = q_B/d, |a| + |b| < 1 by the numerical-range hypotheses.  A complex root
    of a real quadratic l^2 - T l + D = 0 with Jury's conditions lies in the
    unit disk: if l is not real its conjugate is the other root, so
    |l|^2 = l l^* = D < 1; if l is real, the factorization
    1 -+ T + D = (1 -+ l)(1 -+ l2) with l l2 = D forces |l| < 1.

    Honest scope: numerical range of A +- B in (-1, 1) as the k = 0 hypothesis
    (as in the delay file); the 4-component softmax game is measured to be
    Schur-stable 144/144 (artifacts/delay_general_softmax.json, ema_extended)
    and its blocks look only nearly symmetric (kappa ~ 1 %).  CORRECTED
    (2026-10-10): that kappa is a choice of units.  At every equilibrium the
    satiated game's Jacobian is D H with H symmetric and D the positive
    block-scalar ratios Z/Z_P, Z/Z_E of the joint partition function, and the
    block-diagonal rescaling S = D^(1/2) makes the own and cross blocks
    EXACTLY symmetric while keeping them own and cross
    (CoupledFreeEnergyIsLyapunov.v: cfe_rescaled_symmetric,
    cfe_rescaled_block_entry; measured 9.6e-3 -> 2.7e-11 on the 24
    instances, analysis/coupled_free_energy_check.py).  So this theorem
    applies to the instance itself, in those units; the 144/144 is its
    corollary, not its only evidence. *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
From mathcomp.real_closed Require Import complex.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.
Require Import Libertad.DelaySymmetricBlocksSafe.
(* mathcomp's ring/lra AFTER Reals: Reals re-binds the `ring` tactic to the stdlib one *)
From mathcomp Require Import lra ring.

Set Implicit Arguments.
Unset Strict Implicit.
Unset Printing Implicit Defensive.

Import Order.TTheory GRing.Theory Num.Theory.
Local Open Scope ring_scope.

(* ------------------------------------------------------------------ *)
(* real scalar: Jury's conditions from the margin, and the real root  *)
(* ------------------------------------------------------------------ *)
Section RealScalar.
Variable F : realFieldType.

Lemma jury_of_margin (a b tau : F) :
  `|a| + `|b| < 1 -> 0 < tau -> tau <= 1 ->
  `|a * (1 - tau) - tau * b| < 1
  /\ 0 < 1 - (a + 1 - tau) + (a * (1 - tau) - tau * b)
  /\ 0 < 1 + (a + 1 - tau) + (a * (1 - tau) - tau * b).
Proof.
move=> Hm Ht0 Ht1.
have Ha := ler_norm a; have Hb := ler_norm b.
have Ha' := ler_norm (- a); have Hb' := ler_norm (- b).
rewrite normrN in Ha'; rewrite normrN in Hb'.
have Han := normr_ge0 a; have Hbn := normr_ge0 b.
split; [| split; nra].
rewrite ltr_norml; apply/andP; split; nra.
Qed.

(* a real root of x^2 - T x + D with Jury's conditions lies in (-1, 1) *)
Lemma real_root_lt1 (T D x : F) :
  `|D| < 1 -> 0 < 1 - T + D -> 0 < 1 + T + D -> x * x - T * x + D = 0 -> `|x| < 1.
Proof.
move=> HD H1 H2 Hroot.
move: HD; rewrite ltr_norml => /andP [HD1 HD2].
rewrite ltr_norml; apply/andP; split.
- (* x > -1: else with x2 = T - x, (1 + x)(1 + x2) > 0 forces x2 < -1 and D = x x2 > 1 *)
  rewrite ltNge; apply/negP => Hx.
  have Hx2 : T - x < -1 by nra.
  nra.
- rewrite ltNge; apply/negP => Hx.
  have Hx2 : 1 < T - x by nra.
  nra.
Qed.
End RealScalar.

(* ------------------------------------------------------------------ *)
(* the theorem                                                         *)
(* ------------------------------------------------------------------ *)
Section Main.
Variable n : nat.
Local Notation C := R[i].
Variables A B : 'M[R]_n.
Hypothesis Asym : forall i j, A i j = A j i.
Hypothesis Bsym : forall i j, B i j = B j i.
Variable tau : R.
Hypothesis tau_pos : 0 < tau.
Hypothesis tau_le1 : tau <= 1.

Hypothesis range_plus : forall v : 'rV[C]_n, v != 0 ->
  `|cqform (A + B) v| < sqnorm v.
Hypothesis range_minus : forall v : 'rV[C]_n, v != 0 ->
  `|cqform (A - B) v| < sqnorm v.

Local Notation tauC := (real_complex R tau).

(* contracting a two-term scaled identity with v^* *)
Lemma mode_scalar2 (v : 'rV[C]_n) (al be ga : C) :
  al *: v = be *: (v *m cmx A) + ga *: (v *m cmx B) ->
  al * sqnorm v = be * cqform A v + ga * cqform B v.
Proof.
move=> Heq.
rewrite /sqnorm /cqform !mulr_sumr -big_split /=; apply: eq_bigr => i _.
have Hi := congr1 (fun w : 'rV[C]_n => w 0 i) Heq; rewrite !mxE in Hi.
by rewrite mulrA Hi !mxE mulrDl !mulrA.
Qed.

(* a complex root of a real quadratic with Jury's conditions is in the disk *)
Lemma quadratic_root_in_disk (T D : R) (l : C) :
  `|D| < 1 -> 0 < 1 - T + D -> 0 < 1 + T + D ->
  l * l - real_complex R T * l + real_complex R D = 0 -> `|l| < 1.
Proof.
move=> HD H1 H2 Hroot.
case: (eqVneq (l^*) l) => Hconj.
- (* l real *)
  have Hl := real_is_Re Hconj.
  set x := complex.Re l in Hl.
  have Hx : x * x - T * x + D = 0.
    apply/eqP; rewrite -(inj_eq (@complexI R)) !(rmorphD, rmorphN, rmorphM) rmorph0 /=.
    by apply/eqP; rewrite -Hl.
  have Hlt := real_root_lt1 HD H1 H2 Hx.
  by rewrite Hl norm_real_complex -[1]/(real_complex R 1) ltcR.
- (* l not real: its conjugate is the other root, l l^* = D *)
  have Hroot' : l^* * l^* - real_complex R T * l^* + real_complex R D = 0.
    have := congr1 (fun z : C => z^*) Hroot.
    rewrite !(rmorphD, rmorphN, rmorphM) /= raddf0 => H.
    have HT : (real_complex R T)^* = real_complex R T by rewrite conj_Creal // complex_real.
    have HD' : (real_complex R D)^* = real_complex R D by rewrite conj_Creal // complex_real.
    by rewrite -HT -HD'.
  have Hsum : l + l^* = real_complex R T.
    have Hdiff : (l - l^*) * (l + l^* - real_complex R T) = 0.
      have E : (l - l^*) * (l + l^* - real_complex R T)
               = (l * l - real_complex R T * l + real_complex R D)
                 - (l^* * l^* - real_complex R T * l^* + real_complex R D) by ring.
      by rewrite E Hroot Hroot' subr0.
    move/eqP: Hdiff; rewrite mulf_eq0 => /orP [Hz | Hz].
    + by move: Hz; rewrite subr_eq0 => /eqP Hz; move: Hconj; rewrite -Hz eqxx.
    + by move: Hz; rewrite subr_eq0 => /eqP.
  have Hprod : l * l^* = real_complex R D.
    have Hc : l^* = real_complex R T - l by rewrite -Hsum addrAC subrr add0r.
    have E : l * (real_complex R T - l)
             = real_complex R D - (l * l - real_complex R T * l + real_complex R D) by ring.
    by rewrite Hc E Hroot subr0.
  have Hn2 : `|l| ^+ 2 = real_complex R D by rewrite normCK Hprod.
  set t := complex.Re `|l|.
  have Hlt : `|l| = real_complex R t by rewrite /t -norm_is_Re.
  have Ht0 : 0 <= t.
    by have := normr_ge0 l; rewrite Hlt -[0]/(real_complex R 0) lecR.
  have Ht2 : t * t = D.
    have := Hn2; rewrite Hlt -rmorphXn /= expr2 => /eqP.
    by rewrite (inj_eq (@complexI R)) => /eqP.
  move: HD; rewrite ltr_norml => /andP [_ HD2].
  rewrite Hlt -[1]/(real_complex R 1) ltcR; nra.
Qed.

Theorem ema_symmetric_never_destabilizes (l : C) (v u : 'rV[C]_n) :
  (v != 0) || (u != 0) ->
  l *: v = v *m cmx A + u *m cmx B ->
  l *: u = tauC *: v + (1 - tauC) *: u ->
  `|l| < 1.
Proof.
move=> Hvu Hmode1 Hmode2.
have H1 : (1 : C) = real_complex R 1 by rewrite rmorph1.
(* l = 1 - tau: modulus 1 - tau < 1 outright *)
have Hcase1 : l = 1 - tauC -> `|l| < 1.
  move=> ->; rewrite H1 -rmorphB /= norm_real_complex ltcR ger0_norm.
    by rewrite subr_ge0.
  by rewrite ltrBlDr ltrDl.
case: (eqVneq l (1 - tauC)) => [/Hcase1 // | Hl].
(* u = tau / (l - (1 - tau)) v and v <> 0 *)
have Hden : l - (1 - tauC) != 0 by rewrite subr_eq0.
have Hu : u = (tauC / (l - (1 - tauC))) *: v.
  have H : (l - (1 - tauC)) *: u = tauC *: v.
    by rewrite scalerBl Hmode2 addrK.
  have := congr1 (fun w : 'rV[C]_n => (l - (1 - tauC))^-1 *: w) H.
  by rewrite !scalerA mulVf // scale1r mulrC => ->.
have Hv0 : v != 0.
  apply/negP => /eqP Hv; move: Hvu; rewrite Hv eqxx /= Hu Hv scaler0 eqxx //.
(* the two-term identity, multiplied through by the denominator *)
set c := l - (1 - tauC).
have Hid : (c * l) *: v = c *: (v *m cmx A) + tauC *: (v *m cmx B).
  have Hm1 : l *: v = v *m cmx A + (tauC / c) *: (v *m cmx B).
    by rewrite Hmode1 Hu -scalemxAl.
  have := congr1 (fun w => c *: w) Hm1.
  by rewrite /= scalerDr !scalerA [c * (tauC / c)]mulrC -mulrA mulVf // mulr1 => ->.
have Hsc := mode_scalar2 Hid.
(* real parts *)
have HqA : cqform A v = real_complex R (complex.Re (cqform A v))
  by apply: real_is_Re; exact: cqform_real.
have HqB : cqform B v = real_complex R (complex.Re (cqform B v))
  by apply: real_is_Re; exact: cqform_real.
have Hd : sqnorm v = real_complex R (complex.Re (sqnorm v))
  by apply: real_is_Re; exact: sqnorm_real.
set qa := complex.Re (cqform A v). set qb := complex.Re (cqform B v).
set d := complex.Re (sqnorm v).
have Hdpos : 0 < d.
  by have := sqnorm_gt0 Hv0; rewrite Hd -[0]/(real_complex R 0) ltcR.
have Hab : `|qa| + `|qb| < d.
  apply: abs_sum_lt_of_pm.
  - have := range_plus Hv0.
    by rewrite cqformD HqA HqB Hd -rmorphD /= norm_real_complex ltcR.
  - have := range_minus Hv0.
    by rewrite cqformB HqA HqB Hd -rmorphB /= norm_real_complex ltcR.
(* normalized scalars a = qa/d, b = qb/d with |a| + |b| < 1 *)
set a := qa / d. set b := qb / d.
have Hab1 : `|a| + `|b| < 1.
  rewrite /a /b !normrM !normfV (ger0_norm (ltW Hdpos)) -mulrDl.
  by rewrite ltr_pdivrMr // mul1r.
have [HJ1 [HJ2 HJ3]] := jury_of_margin Hab1 tau_pos tau_le1.
(* the quadratic: divide the scalar identity by d *)
have Hd0 : real_complex R d != 0.
  by rewrite -[0]/(real_complex R 0) (inj_eq (@complexI R)); apply/eqP; lra.
have HqA' : cqform A v = real_complex R a * real_complex R d.
  by rewrite HqA /a -rmorphM /= mulfVK //; apply/eqP; lra.
have HqB' : cqform B v = real_complex R b * real_complex R d.
  by rewrite HqB /b -rmorphM /= mulfVK //; apply/eqP; lra.
have Hquad : l * l - (real_complex R a + 1 - tauC) * l
             + (real_complex R a * (1 - tauC) - tauC * real_complex R b) = 0.
  move: Hsc; rewrite Hd HqA' HqB' /c => Hsc.
  apply: (mulIf Hd0); rewrite mul0r.
  have E : (l * l - (real_complex R a + 1 - tauC) * l
            + (real_complex R a * (1 - tauC) - tauC * real_complex R b)) * real_complex R d
           = (l - (1 - tauC)) * l * real_complex R d
             - ((l - (1 - tauC)) * (real_complex R a * real_complex R d)
                + tauC * (real_complex R b * real_complex R d)) by ring.
  by rewrite E Hsc subrr.
have HT : real_complex R (a + 1 - tau) = real_complex R a + 1 - tauC.
  by rewrite !(rmorphD, rmorphN, rmorph1).
have HDq : real_complex R (a * (1 - tau) - tau * b)
           = real_complex R a * (1 - tauC) - tauC * real_complex R b.
  by rewrite !(rmorphD, rmorphN, rmorphM, rmorph1).
apply: (quadratic_root_in_disk HJ1 HJ2 HJ3).
by rewrite HT HDq.
Qed.
End Main.
