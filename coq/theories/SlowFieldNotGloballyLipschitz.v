(**********************************************************************)
(* La mitad LENTA de la Lipschitz global de los campos es FALSA para el campo lento de la           *)
(* Definicion 7 -- y el weight decay, que repara la mitad lenta de     *)
(* la acotacion casi segura, NO la repara.                                                 *)
(*                                                                     *)
(* El hueco. El Hecho 5 (aproximacion estocastica a dos escalas) pide  *)
(* la Lipschitz global de los campos: Lipschitz GLOBAL de los campos rapido y lento. La mitad       *)
(* rapida la paga la desigualdad small-gain. La mitad lenta figuraba   *)
(* como el ultimo hueco abierto sobre este mapa, "sin plan de ataque   *)
(* conocido". No estaba abierta: es falsa, y la razon es estructural.  *)
(*                                                                     *)
(* Por que. Las valencias son alpha_i = p^T W_q^T W_k e_i, BILINEALES  *)
(* en las reglas. Luego F = -ln Z es un log-sum-exp benigno de         *)
(* A := W_q^T W_k --Hessiano acotado-- compuesto con un mapa           *)
(* CUADRATICO de theta. El gradiente en theta crece linealmente y su   *)
(* Jacobiano crece cuadraticamente: no hay constante global.           *)
(*                                                                     *)
(* En el caso escalar R=2, d=1, con c = (+1,-1) y T=1, el campo lento  *)
(* es exactamente g(q,k) = k * mytanh(q*k) -- no una analogia:         *)
(* softmax_mixture_is_mytanh lo demuestra. Sobre el rayo               *)
(* theta_n = (u/n, n) el numerador crece como n y el denominador cae   *)
(* como 1/n, de modo que el cociente de Lipschitz crece como n^2.      *)
(* Es el MISMO rayo de escala que refuta la mitad lenta de la acotacion casi segura        *)
(* (FreeEnergyUnboundedBelow.v), visto en la derivada en vez de en el  *)
(* valor -- y por eso el weight decay, que vuelve coerciva la energia, *)
(* no alcanza aca: restarle mu*q al campo le suma un termino           *)
(* globalmente Lipschitz, y una perturbacion Lipschitz no puede        *)
(* reparar lo que no lo es (not_lipschitz_plus_lipschitz).             *)
(*                                                                     *)
(* Lo que SI vale, y es lo que reemplaza a la Lipschitz global de los campos: el campo es    *)
(* Lipschitz en TODA caja, con constante explicita                     *)
(* M + K*Lm*Q + K^2*Lm (bilinear_slow_field_lipschitz_on_box). O sea   *)
(* que la brecha es exactamente global-contra-local, no una falla de   *)
(* regularidad: la version del Hecho 5 que este mapa puede usar es la  *)
(* que pide Lipschitz local mas iterados acotados, y los iterados      *)
(* acotados son justo lo que el weight decay ya compra via la acotacion casi segura.       *)
(*                                                                     *)
(* Lo que NO se afirma. (a) Que esa version local del Hecho 5 este     *)
(* importada y verificada aca -- no lo esta; es una afirmacion sobre   *)
(* que hipotesis hace falta, no una demostracion del teorema de dos    *)
(* escalas bajo ella. (b) Nada sobre R > 2 ni d > 1: el contraejemplo  *)
(* es escalar, que es cuanto hace falta para refutar una condicion     *)
(* universal, y la cota por cajas si es general en m.                  *)
(*                                                                     *)
(* Testigo interno: constant_mixture_is_globally_lipschitz. Con la     *)
(* mezcla constante la MISMA forma bilineal si es globalmente          *)
(* Lipschitz, de modo que la hipotesis de no degeneracion carga peso   *)
(* y podarla rompe la compilacion.                                     *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.TanhBoundGlobalContraction.
Require Import Libertad.UniformDecreaseRate.
Require Import Libertad.CoupledSmallGain.
Open Scope R_scope.

Definition l1_dist (q k q' k' : R) : R := Rabs (q - q') + Rabs (k - k').

Definition globally_lipschitz (g : R -> R -> R) : Prop :=
  exists L : R, forall q k q' k', Rabs (g q k - g q' k') <= L * l1_dist q k q' k'.

Definition bilinear_slow_field (m : R -> R) (q k : R) : R := k * m (q * k).

Lemma lipschitz_constant_nonneg :
  forall g L, (forall q k q' k', Rabs (g q k - g q' k') <= L * l1_dist q k q' k') ->
              0 <= L.
Proof.
  intros g L H. specialize (H 0 0 1 0).
  assert (Hd : l1_dist 0 0 1 0 = 1).
  { unfold l1_dist. rewrite Rminus_0_r, Rabs_R0.
    rewrite Rabs_minus_sym, Rminus_0_r, Rabs_R1. ring. }
  rewrite Hd in H.
  assert (0 <= Rabs (g 0 0 - g 1 0)) by apply Rabs_pos. lra.
Qed.

Lemma witness_arith :
  forall L d gap n, 0 <= L -> 0 < d -> 0 < gap ->
    n = L * d / gap + 1 -> 1 <= n /\ L * (d / n) < n * gap.
Proof.
  intros L d gap n HL Hd Hgap Hn.
  assert (Hq : 0 <= L * d / gap).
  { apply Rmult_le_pos. apply Rmult_le_pos; lra.
    left. apply Rinv_0_lt_compat. exact Hgap. }
  assert (Hn1 : 1 <= n) by lra.
  split; [exact Hn1 |].
  assert (Hn0 : 0 < n) by lra.
  assert (Hng : n * gap = L * d + gap) by (rewrite Hn; field; lra).
  assert (HLd : 0 <= L * d) by (apply Rmult_le_pos; lra).
  assert (Hinv : / n <= 1).
  { rewrite <- Rinv_1. apply Rinv_le_contravar; lra. }
  assert (Hshrink : L * d * / n <= L * d * 1)
    by (apply Rmult_le_compat_l; assumption).
  assert (Hrw : L * (d / n) = L * d * / n) by (unfold Rdiv; ring).
  lra.
Qed.

Theorem bilinear_slow_field_not_globally_lipschitz :
  forall (m : R -> R) (u u' : R), m u <> m u' ->
  ~ globally_lipschitz (bilinear_slow_field m).
Proof.
  intros m u u' Hne [L HL].
  assert (HL0 : 0 <= L) by (eapply lipschitz_constant_nonneg; exact HL).
  assert (Hgap : 0 < Rabs (m u - m u')).
  { apply Rabs_pos_lt. intro H. apply Hne. lra. }
  assert (Hd : 0 < Rabs (u - u')).
  { apply Rabs_pos_lt. intro H. apply Hne.
    assert (u = u') by lra. subst. reflexivity. }
  remember (L * Rabs (u - u') / Rabs (m u - m u') + 1) as n eqn:Hn.
  destruct (witness_arith L (Rabs (u - u')) (Rabs (m u - m u')) n HL0 Hd Hgap Hn)
    as [Hn1 Hkey].
  assert (Hn0 : 0 < n) by lra.
  specialize (HL (u / n) n (u' / n) n).
  assert (Hgu : bilinear_slow_field m (u / n) n = n * m u).
  { unfold bilinear_slow_field. f_equal. f_equal. field. lra. }
  assert (Hgu' : bilinear_slow_field m (u' / n) n = n * m u').
  { unfold bilinear_slow_field. f_equal. f_equal. field. lra. }
  rewrite Hgu, Hgu' in HL.
  assert (Hlhs : Rabs (n * m u - n * m u') = n * Rabs (m u - m u')).
  { replace (n * m u - n * m u') with (n * (m u - m u')) by ring.
    rewrite Rabs_mult, (Rabs_right n) by lra. reflexivity. }
  assert (Hrhs : l1_dist (u / n) n (u' / n) n = Rabs (u - u') / n).
  { unfold l1_dist. replace (n - n) with 0 by ring. rewrite Rabs_R0.
    replace (u / n - u' / n) with ((u - u') / n) by (field; lra).
    unfold Rdiv. rewrite Rabs_mult, (Rabs_right (/ n)). ring.
    left. apply Rinv_0_lt_compat. exact Hn0. }
  rewrite Hlhs, Hrhs in HL. lra.
Qed.

(* ---- the instance is exact, not an analogy ---- *)

Definition softmax_mixture (u : R) : R :=
  (exp u * 1 + exp (- u) * (-1)) / (exp u + exp (- u)).

Lemma softmax_mixture_is_mytanh : forall u, softmax_mixture u = mytanh u.
Proof.
  intro u. unfold softmax_mixture, mytanh. f_equal. ring.
Qed.

Theorem softmax_slow_field_not_globally_lipschitz :
  ~ globally_lipschitz (bilinear_slow_field mytanh).
Proof.
  apply (bilinear_slow_field_not_globally_lipschitz mytanh 1 (-1)).
  intro H. assert (Hlt : mytanh (-1) < mytanh 1) by (apply mytanh_increasing; lra).
  lra.
Qed.

(* ---- weight decay repairs la acotacion casi segura slow; it does NOT repair this ---- *)

Lemma not_lipschitz_plus_lipschitz :
  forall g h, ~ globally_lipschitz g -> globally_lipschitz h ->
              ~ globally_lipschitz (fun q k => g q k + h q k).
Proof.
  intros g h Hg [Lh Hh] [Ls Hs]. apply Hg. exists (Ls + Lh).
  intros q k q' k'.
  specialize (Hs q k q' k'). specialize (Hh q k q' k'). simpl in Hs.
  assert (Hsplit : g q k - g q' k'
    = ((g q k + h q k) - (g q' k' + h q' k')) + - (h q k - h q' k')) by ring.
  rewrite Hsplit.
  eapply Rle_trans. apply Rabs_triang. rewrite Rabs_Ropp.
  assert (Hd : 0 <= l1_dist q k q' k').
  { unfold l1_dist.
    assert (0 <= Rabs (q - q')) by apply Rabs_pos.
    assert (0 <= Rabs (k - k')) by apply Rabs_pos. lra. }
  lra.
Qed.

Lemma weight_decay_pull_is_lipschitz :
  forall mu, globally_lipschitz (fun q _ => - mu * q).
Proof.
  intro mu. exists (Rabs mu). intros q k q' k'. unfold l1_dist.
  replace (- mu * q - - mu * q') with (- mu * (q - q')) by ring.
  rewrite Rabs_mult, Rabs_Ropp.
  assert (0 <= Rabs mu) by apply Rabs_pos.
  assert (0 <= Rabs (k - k')) by apply Rabs_pos.
  assert (0 <= Rabs (q - q')) by apply Rabs_pos.
  nra.
Qed.

Theorem weight_decay_does_not_restore_lipschitz :
  forall mu, ~ globally_lipschitz (fun q k => bilinear_slow_field mytanh q k + - mu * q).
Proof.
  intro mu.
  apply not_lipschitz_plus_lipschitz.
  - exact softmax_slow_field_not_globally_lipschitz.
  - apply weight_decay_pull_is_lipschitz.
Qed.

(* ---- what survives: the field IS Lipschitz on every box ---- *)

Lemma bilinear_slow_field_lipschitz_on_box :
  forall (m : R -> R) (Lm M Q K : R),
    0 <= Lm -> 0 <= M -> 0 <= Q -> 0 <= K ->
    (forall x y, Rabs (m x - m y) <= Lm * Rabs (x - y)) ->
    (forall x, Rabs (m x) <= M) ->
    forall q k q' k',
      Rabs q <= Q -> Rabs k' <= K ->
      Rabs (bilinear_slow_field m q k - bilinear_slow_field m q' k')
        <= (M + K * Lm * Q + K * K * Lm) * l1_dist q k q' k'.
Proof.
  intros m Lm M Q K HLm HM HQ HK Hlip Hbnd q k q' k' Hq Hk'.
  unfold bilinear_slow_field, l1_dist.
  assert (Hsplit : k * m (q * k) - k' * m (q' * k')
    = (k - k') * m (q * k) + k' * (m (q * k) - m (q' * k'))) by ring.
  rewrite Hsplit.
  assert (Ha : 0 <= Rabs (q - q')) by apply Rabs_pos.
  assert (Hb : 0 <= Rabs (k - k')) by apply Rabs_pos.
  assert (T1 : Rabs ((k - k') * m (q * k)) <= Rabs (k - k') * M).
  { rewrite Rabs_mult. apply Rmult_le_compat_l. apply Rabs_pos. apply Hbnd. }
  assert (Hqk : Rabs (q * k - q' * k') <= Q * Rabs (k - k') + K * Rabs (q - q')).
  { assert (Hr : q * k - q' * k' = q * (k - k') + k' * (q - q')) by ring.
    rewrite Hr.
    eapply Rle_trans. apply Rabs_triang. rewrite !Rabs_mult.
    apply Rplus_le_compat; apply Rmult_le_compat_r;
      solve [apply Rabs_pos | assumption]. }
  assert (T2 : Rabs (k' * (m (q * k) - m (q' * k')))
                 <= K * (Lm * (Q * Rabs (k - k') + K * Rabs (q - q')))).
  { rewrite Rabs_mult. apply Rmult_le_compat.
    - apply Rabs_pos.
    - apply Rabs_pos.
    - exact Hk'.
    - eapply Rle_trans. apply Hlip. apply Rmult_le_compat_l; assumption. }
  eapply Rle_trans. apply Rabs_triang.
  assert (P1 : 0 <= M * Rabs (q - q')) by (apply Rmult_le_pos; assumption).
  assert (P2 : 0 <= K * Lm * Q * Rabs (q - q')).
  { apply Rmult_le_pos; [| assumption]. apply Rmult_le_pos;
      [apply Rmult_le_pos |]; assumption. }
  assert (P3 : 0 <= K * K * Lm * Rabs (k - k')).
  { apply Rmult_le_pos; [| assumption]. apply Rmult_le_pos;
      [apply Rmult_le_pos |]; assumption. }
  nra.
Qed.

Theorem softmax_slow_field_is_lipschitz_on_every_box :
  forall Q K, 0 <= Q -> 0 <= K ->
  forall q k q' k',
    Rabs q <= Q -> Rabs k' <= K ->
    Rabs (bilinear_slow_field mytanh q k - bilinear_slow_field mytanh q' k')
      <= (1 + K * 1 * Q + K * K * 1) * l1_dist q k q' k'.
Proof.
  intros Q K HQ HK q k q' k' Hq Hk'.
  apply bilinear_slow_field_lipschitz_on_box; try assumption; try lra.
  - intros x y. rewrite Rmult_1_l. apply mytanh_1_lipschitz.
  - intro x. apply Rabs_le.
    assert (mytanh x < 1) by apply mytanh_lt_1.
    assert (-1 < mytanh x) by apply mytanh_gt_m1. lra.
Qed.

(* The hypothesis m u <> m u' carries weight: with a CONSTANT mixture the very
   same bilinear shape is globally Lipschitz. So what breaks la Lipschitz global de los campos is not the
   bilinearity of the logits by itself -- it is bilinearity together with a
   mixture that actually responds. Pruning the hypothesis breaks this file. *)
Theorem constant_mixture_is_globally_lipschitz :
  forall c, globally_lipschitz (bilinear_slow_field (fun _ => c)).
Proof.
  intro c. exists (Rabs c). intros q k q' k'.
  unfold bilinear_slow_field, l1_dist.
  replace (k * c - k' * c) with (c * (k - k')) by ring.
  rewrite Rabs_mult.
  assert (0 <= Rabs c) by apply Rabs_pos.
  assert (0 <= Rabs (q - q')) by apply Rabs_pos.
  assert (0 <= Rabs (k - k')) by apply Rabs_pos.
  nra.
Qed.

(* ---- the band route, step 1 of 3: sup_u |u * tanh'(u)| <= 1 ----
   The paper (K.4 Alcance) reduces Lipschitz-on-the-band to bounding
   sup_u |u * tanh'(u)| -- a one-variable computation. This closes exactly
   that step, with room to spare (true value ~0.45): 1 - mytanh^2
   = 4/(E+e)^2 with E*e = 1; E+e >= exp|u|; 4|u|/(E+e)^2
   <= 4|u|/exp|u|^2 <= 4|u|/(1+|u|)^2 <= 1 since (|u|-1)^2 >= 0.
   Needs only e^t >= 1+t (exp_ineq1_le, stdlib) plus algebra.
   Its companion below is the exponential tail both quotients of the
   composition need: 1 - mytanh(u) <= 2/(1+u)^2 for u >= 0
   (mytanh_tail, via 1-m = 2e/(E+e)); oddness already exists upstream
   (mytanh_odd in TanhBoundGlobalContraction.v).
   Still open: the horizontal/vertical quotient bounds and their triangular
   composition -- steps 2 and 3 toward Lipschitz-on-the-band; the route is
   derived by hand in sources/banda-lipschitz-composicion-blueprint-2026-09-23.md. *)

Lemma pow2_pos (x : R) : 0 < x -> 0 < x ^ 2.
Proof. intros Hx. nra. Qed.

Lemma mytanh_sq_identity (u : R) :
  1 - mytanh u ^ 2 = 4 / (exp u + exp (-u)) ^ 2.
Proof.
  unfold mytanh.
  assert (HE : 0 < exp u) by apply exp_pos.
  assert (He : 0 < exp (-u)) by apply exp_pos.
  assert (HEe : exp u * exp (-u) = 1).
  { rewrite <- exp_plus. replace (u + -u) with 0 by ring. apply exp_0. }
  assert (HS : 0 < exp u + exp (-u)) by lra.
  assert (Hne : (exp u + exp (-u)) ^ 2 <> 0).
  { assert (Hpos2 : 0 < (exp u + exp (-u)) ^ 2).
    { apply pow2_pos. exact HS. }
    lra. }
  assert (Hnum : (exp u + exp (-u)) ^ 2 - (exp u - exp (-u)) ^ 2
    = 4 * (exp u * exp (-u))) by ring.
  assert (Hsq : (exp u - exp (-u)) ^ 2 = (exp u + exp (-u)) ^ 2 - 4).
  { rewrite HEe in Hnum. lra. }
  assert (HQ : ((exp u - exp (-u)) / (exp u + exp (-u))) ^ 2
    = (exp u - exp (-u)) ^ 2 / (exp u + exp (-u)) ^ 2).
  { unfold Rdiv.
    rewrite Rpow_mult_distr.
    rewrite pow_inv.
    reflexivity. }
  rewrite HQ, Hsq.
  assert (Hqq : ((exp u + exp (-u)) ^ 2 - 4) * / (exp u + exp (-u)) ^ 2
    = 1 - 4 * / (exp u + exp (-u)) ^ 2).
  { rewrite Rmult_minus_distr_r. rewrite Rinv_r by exact Hne. ring. }
  unfold Rdiv. rewrite Hqq. lra.
Qed.

Lemma exp_abs_ge (u : R) : exp u + exp (-u) >= exp (Rabs u).
Proof.
  assert (HE : 0 < exp u) by apply exp_pos.
  assert (He : 0 < exp (-u)) by apply exp_pos.
  destruct (Rcase_abs u) as [Hneg | Hnn].
  - rewrite (Rabs_left _ Hneg). lra.
  - rewrite (Rabs_right _ Hnn). lra.
Qed.

Theorem band_slope_sup : forall u : R,
  Rabs (u * (1 - mytanh u ^ 2)) <= 1.
Proof.
  intro u.
  rewrite mytanh_sq_identity.
  assert (HE : 0 < exp u) by apply exp_pos.
  assert (He : 0 < exp (-u)) by apply exp_pos.
  assert (HS : 0 < exp u + exp (-u)) by lra.
  assert (Habs : 0 <= Rabs u) by apply Rabs_pos.
  assert (HP : 0 < exp (Rabs u)) by apply exp_pos.
  assert (Hge := exp_abs_ge u).
  (* (E+e)^2 >= exp|u|^2 *)
  assert (Hsq : (exp (Rabs u)) ^ 2 <= (exp u + exp (-u)) ^ 2).
  { assert (HP2 : 0 <= exp (Rabs u)) by lra.
    assert (HD2 : 0 <= exp u + exp (-u)) by lra.
    nra. }
  assert (Hsqpos : 0 < (exp (Rabs u)) ^ 2).
  { apply pow2_pos. exact HP. }
  (* |u| * 4/(E+e)^2 <= |u| * 4/exp|u|^2 *)
  assert (Hfrac : Rabs u * (4 / (exp u + exp (-u)) ^ 2)
                 <= Rabs u * (4 / (exp (Rabs u)) ^ 2)).
  { apply Rmult_le_compat_l.
    - exact Habs.
    - unfold Rdiv. apply Rmult_le_compat_l.
      + lra.
      + apply Rinv_le_contravar.
        * exact Hsqpos.
        * exact Hsq. }
  (* 4|u|/exp|u|^2 <= 1 via e^t >= 1+t and (|u|-1)^2 >= 0 *)
  assert (Hex : 1 + Rabs u <= exp (Rabs u)).
  { assert (H := exp_ineq1_le (Rabs u)). lra. }
  assert (Hsq2 : (1 + Rabs u) ^ 2 <= (exp (Rabs u)) ^ 2).
  { assert (HQ2 : 0 <= 1 + Rabs u) by lra.
    assert (HP3 : 0 <= exp (Rabs u)) by lra.
    nra. }
  assert (Halg : Rabs u * (4 / (exp (Rabs u)) ^ 2) <= 1).
  {   assert (Hnn : 0 <= (Rabs u - 1) ^ 2).
    { assert (Heq : (Rabs u - 1) ^ 2 = (Rabs u - 1) * (Rabs u - 1)) by ring.
      rewrite Heq. apply Rle_0_sqr. }
    assert (Hexpand : (Rabs u - 1) ^ 2
      = Rabs u * Rabs u - 2 * Rabs u + 1) by ring.
    assert (H4 : 4 * Rabs u <= (1 + Rabs u) ^ 2).
    { assert (Hex2 : (1 + Rabs u) ^ 2 = 1 + 2 * Rabs u + Rabs u * Rabs u)
        by ring.
      assert (Hdiff : (1 + Rabs u) ^ 2 - 4 * Rabs u = (Rabs u - 1) ^ 2).
      { rewrite Hex2, Hexpand. ring. }
      lra. }
    assert (Hle : Rabs u * 4 <= (1 + Rabs u) ^ 2).
    { rewrite (Rmult_comm (Rabs u) 4). exact H4. }
    unfold Rdiv.
    assert (Hinv : / (exp (Rabs u)) ^ 2 <= / (1 + Rabs u) ^ 2).
    { apply Rinv_le_contravar.
      - assert (0 < (1 + Rabs u) ^ 2).
        { apply pow2_pos. lra. }
        exact H.
      - exact Hsq2. }
    assert (Hmain : Rabs u * (4 * / (exp (Rabs u)) ^ 2)
      <= Rabs u * (4 * / (1 + Rabs u) ^ 2)).
    { apply Rmult_le_compat_l.
      - exact Habs.
      - apply Rmult_le_compat_l.
        + lra.
        + exact Hinv. }
    assert (Hone : Rabs u * (4 * / (1 + Rabs u) ^ 2) <= 1).
    { assert (Hpos : 0 < (1 + Rabs u) ^ 2).
      { apply pow2_pos. lra. }
      assert (Hrw : (1 + Rabs u) ^ 2 * / (1 + Rabs u) ^ 2 = 1).
      { apply Rinv_r. exact (Rgt_not_eq _ _ Hpos). }
      assert (Hnn2 : 0 <= / (1 + Rabs u) ^ 2).
      { left. apply Rinv_0_lt_compat. exact Hpos. }
      assert (Hstep : Rabs u * 4 * / (1 + Rabs u) ^ 2
        <= (1 + Rabs u) ^ 2 * / (1 + Rabs u) ^ 2).
      { apply Rmult_le_compat_r.
        - exact Hnn2.
        - exact Hle. }
      rewrite Hrw in Hstep.
      assert (Hassoc : Rabs u * (4 * / (1 + Rabs u) ^ 2)
        = Rabs u * 4 * / (1 + Rabs u) ^ 2) by ring.
      rewrite Hassoc. exact Hstep. }
    lra. }
  assert (Heq : Rabs (u * (4 / (exp u + exp (-u)) ^ 2))
    = Rabs u * (4 / (exp u + exp (-u)) ^ 2)).
  { rewrite Rabs_mult. f_equal.
    apply Rabs_right. left. apply Rdiv_lt_0_compat.
    - lra.
    - apply pow2_pos. exact HS. }
  rewrite Heq. lra.
Qed.

Lemma mytanh_tail (u : R) (Hu : 0 <= u) :
  1 - mytanh u <= 2 / (1 + u) ^ 2.
Proof.
  assert (HE : 0 < exp u) by apply exp_pos.
  assert (He : 0 < exp (-u)) by apply exp_pos.
  assert (HS : 0 < exp u + exp (-u)) by lra.
  assert (Hne : exp u + exp (-u) <> 0) by lra.
  assert (Hform : 1 - mytanh u = 2 * exp (-u) / (exp u + exp (-u))).
  { unfold mytanh.
    assert (H2 : (exp u + exp (-u)) - (exp u - exp (-u))
      = 2 * exp (-u)) by ring.
    assert (HD : (exp u + exp (-u)) * / (exp u + exp (-u)) = 1).
    { apply Rinv_r. exact Hne. }
    unfold Rdiv.
    rewrite <- HD.
    rewrite <- Rmult_minus_distr_r.
    rewrite H2.
    reflexivity. }
  rewrite Hform.
  assert (Hex : 1 + u <= exp u).
  { assert (H := exp_ineq1_le u). lra. }
  assert (H1E : 1 <= exp u).
  { assert (H := exp_ineq1_le u). lra. }
  assert (HEe : exp (-u) * exp u = 1).
  { rewrite Rmult_comm. rewrite <- exp_plus.
    replace (u + -u) with 0 by ring. apply exp_0. }
  (* core: e*u*(u+2) <= E, via u*(u+2) <= E^2 *)
  assert (Hkey : u * (u + 2) <= (exp u) ^ 2).
  { assert (H1 : u * (u + 2) <= (1 + u) ^ 2).
    { assert (Hd : (1 + u) ^ 2 - u * (u + 2) = 1) by ring. lra. }
    assert (H2 : (1 + u) ^ 2 <= (exp u) ^ 2).
    { assert (HQ : 0 <= 1 + u) by lra.
      assert (HP : 0 <= exp u) by lra.
      nra. }
    lra. }
  assert (Hfin : exp (-u) * (u * (u + 2)) <= exp u).
  { assert (Hstep : exp (-u) * (u * (u + 2))
      <= exp (-u) * (exp u) ^ 2).
    { apply Rmult_le_compat_l.
      - left. exact He.
      - exact Hkey. }
    assert (HeE2 : exp (-u) * (exp u) ^ 2 = exp u).
    { assert (HsqE : (exp u) ^ 2 = exp u * exp u) by ring.
      rewrite HsqE.
      rewrite <- Rmult_assoc.
      rewrite HEe.
      ring. }
    rewrite HeE2 in Hstep. exact Hstep. }
  (* assemble: e*(1+u)^2 <= E+e, then divide *)
  assert (Hpro : exp (-u) * (1 + u) ^ 2 <= exp u + exp (-u)).
  { assert (Hex2 : (1 + u) ^ 2 = 1 + u * (u + 2)) by ring.
    rewrite Hex2.
    rewrite Rmult_plus_distr_l.
    rewrite Rmult_1_r.
    rewrite (Rplus_comm (exp u) (exp (-u))).
    apply Rplus_le_compat.
    - apply Rle_refl.
    - exact Hfin. }
  assert (Hpropos : 0 < exp (-u) * (1 + u) ^ 2).
  { apply Rmult_lt_0_compat.
    - exact He.
    - assert (HP : 0 < 1 + u) by lra.
      assert (0 < (1 + u) * (1 + u)).
      { apply Rmult_lt_0_compat. exact HP. exact HP. }
      nra. }
  assert (Hinv : / (exp u + exp (-u)) <= / (exp (-u) * (1 + u) ^ 2)).
  { apply Rinv_le_contravar.
    - exact Hpropos.
    - exact Hpro. }
  assert (Hmain : 2 * exp (-u) * / (exp u + exp (-u))
    <= 2 * exp (-u) * / (exp (-u) * (1 + u) ^ 2)).
  { apply Rmult_le_compat_l.
    - lra.
    - exact Hinv. }
  assert (Hcancel : 2 * exp (-u) * / (exp (-u) * (1 + u) ^ 2)
    = 2 / (1 + u) ^ 2).
  { assert (He0 : exp (-u) <> 0) by lra.
    assert (Hq0 : (1 + u) ^ 2 <> 0).
    { assert (HP : 0 < 1 + u) by lra.
      assert (0 < (1 + u) ^ 2).
      { assert (0 < (1 + u) * (1 + u)).
        { apply Rmult_lt_0_compat. exact HP. exact HP. }
        nra. }
      lra. }
    unfold Rdiv.
    rewrite Rinv_mult_distr.
    - assert (Hc : (2 * exp (-u)) * / exp (-u) = 2).
      { rewrite Rmult_assoc.
        rewrite Rinv_r by exact He0.
        rewrite Rmult_1_r.
        reflexivity. }
      rewrite <- Rmult_assoc.
      rewrite Hc.
      reflexivity.
    - exact He0.
    - exact Hq0. }
  unfold Rdiv.
  rewrite Hcancel in Hmain.
  exact Hmain.
Qed.

(* ---- tail-sum bounds (same sign) for the band composition ---- *)

Lemma tail_sum_nonneg (u v : R) (Hu : 0 <= u) (Hv : 0 <= v) :
  Rabs (mytanh u - mytanh v) <= 2 / (1 + u) ^ 2 + 2 / (1 + v) ^ 2.
Proof.
  assert (Hu1 : mytanh u < 1) by apply mytanh_lt_1.
  assert (Hv1 : mytanh v < 1) by apply mytanh_lt_1.
  assert (Htu := mytanh_tail u Hu).
  assert (Htv := mytanh_tail v Hv).
  assert (Hge : mytanh v - mytanh u <= (1 - mytanh u) + (1 - mytanh v)) by lra.
  assert (Hle : mytanh u - mytanh v <= (1 - mytanh u) + (1 - mytanh v)) by lra.
  destruct (Rcase_abs (mytanh u - mytanh v)) as [Hn | Hp].
  - rewrite (Rabs_left _ Hn). lra.
  - rewrite (Rabs_right _ Hp). lra.
Qed.

Lemma tail_sum_nonpos (u v : R) (Hu : u <= 0) (Hv : v <= 0) :
  Rabs (mytanh u - mytanh v)
    <= 2 / (1 + Rabs u) ^ 2 + 2 / (1 + Rabs v) ^ 2.
Proof.
  assert (E1 : mytanh u - mytanh v = - (mytanh (-u) - mytanh (-v))).
  { rewrite mytanh_odd. rewrite mytanh_odd. ring. }
  rewrite E1. rewrite Rabs_Ropp.
  assert (Hnu : 0 <= -u) by lra.
  assert (Hnv : 0 <= -v) by lra.
  assert (H := tail_sum_nonneg (-u) (-v) Hnu Hnv).
  assert (D1 : (1 + -u) = (1 + Rabs u)).
  { rewrite <- (Rabs_left1 _ Hu). reflexivity. }
  assert (D2 : (1 + -v) = (1 + Rabs v)).
  { rewrite <- (Rabs_left1 _ Hv). reflexivity. }
  rewrite D1 in H. rewrite D2 in H.
  exact H.
Qed.

(* ---- near-axis boundedness + Case-I joint bound (band composition) ----
   Piece 1: |q^2-k^2| <= B and |qk| <= 1 imply q^2+k^2 <= B+2 (mult-only
   form, no pow/mult friction). Piece 2 (caseI_joint): if both products are
   small, |k|*|t(qk)-t(q'k')| <= (B+2)*dist via 1-Lipschitz only -- no MVT,
   no tails. Blueprint route continues with the large-product branches. *)

Definition band (B q k : R) : Prop := Rabs (q * q - k * k) <= B.

Lemma abs_sq (x : R) : Rabs x * Rabs x = x * x.
Proof.
  destruct (Rcase_abs x) as [Hn | Hp].
  - rewrite (Rabs_left _ Hn). ring.
  - rewrite (Rabs_right _ Hp). ring.
Qed.

Lemma abs_le_of_sq_le (x y : R) (H : x * x <= y * y) :
  Rabs x <= Rabs y.
Proof.
  assert (Hx := abs_sq x).
  assert (Hy := abs_sq y).
  assert (Hxp : 0 <= Rabs x) by apply Rabs_pos.
  assert (Hyp : 0 <= Rabs y) by apply Rabs_pos.
  nra.
Qed.

Lemma near_axis_bounded (B q k : R) (HB : 0 <= B) :
  band B q k -> Rabs (q * k) <= 1 -> q * q + k * k <= B + 2.
Proof.
  intros Hb Hqk.
  assert (Hqk2 : Rabs (q * k) = Rabs q * Rabs k).
  { rewrite Rabs_mult. reflexivity. }
  assert (Hkk : Rabs k * Rabs k = k * k) by apply abs_sq.
  assert (Hqq : Rabs q * Rabs q = q * q) by apply abs_sq.
  destruct (Rle_lt_dec (k * k) (q * q)) as [Hle | Hlt].
  - assert (Habs : Rabs (q * q - k * k) = q * q - k * k).
    { apply Rabs_right. lra. }
    unfold band in Hb. rewrite Habs in Hb.
    assert (Hkq : Rabs k <= Rabs q).
    { apply abs_le_of_sq_le. exact Hle. }
    assert (Hdiff : q * q + k * k - 2 * Rabs (q * k)
      <= q * q - k * k).
    { rewrite Hqk2. rewrite <- Hkk.
      assert (H2 : 2 * (Rabs k * Rabs k) <= 2 * (Rabs q * Rabs k)).
      { apply Rmult_le_compat_l.
        - lra.
        - apply Rmult_le_compat_r.
          + apply Rabs_pos.
          + exact Hkq. }
      lra. }
    lra.
  - assert (Habs : Rabs (q * q - k * k) = - (q * q - k * k)).
    { apply Rabs_left. lra. }
    unfold band in Hb. rewrite Habs in Hb.
    assert (Hqk_le : Rabs q <= Rabs k).
    { apply abs_le_of_sq_le. lra. }
    assert (Hdiff : q * q + k * k - 2 * Rabs (q * k)
      <= - (q * q - k * k)).
    { rewrite Hqk2. rewrite <- Hqq.
      assert (H2 : 2 * (Rabs q * Rabs q) <= 2 * (Rabs q * Rabs k)).
      { apply Rmult_le_compat_l.
        - lra.
        - apply Rmult_le_compat_l.
          + apply Rabs_pos.
          + exact Hqk_le. }
      lra. }
    lra.
Qed.

Lemma amgm2 (a b : R) : 2 * (Rabs a * Rabs b) <= a * a + b * b.
Proof.
  assert (H : 0 <= (Rabs a - Rabs b) * (Rabs a - Rabs b)).
  { apply Rle_0_sqr. }
  assert (Ha : Rabs a * Rabs a = a * a) by apply abs_sq.
  assert (Hb : Rabs b * Rabs b = b * b) by apply abs_sq.
  nra.
Qed.

Theorem caseI_joint (B q k q' k' : R) (HB : 0 <= B) :
  band B q k -> band B q' k' ->
  Rabs (q * k) <= 1 -> Rabs (q' * k') <= 1 ->
  Rabs k * Rabs (mytanh (q * k) - mytanh (q' * k'))
    <= (B + 2) * (Rabs (q - q') + Rabs (k - k')).
Proof.
  intros Hb Hb' Hu Hu'.
  assert (Hn1 : q * q + k * k <= B + 2).
  { apply (near_axis_bounded B q k HB Hb Hu). }
  assert (Hn2 : q' * q' + k' * k' <= B + 2).
  { apply (near_axis_bounded B q' k' HB Hb' Hu'). }
  assert (Hlip : Rabs (mytanh (q * k) - mytanh (q' * k'))
    <= Rabs (q * k - q' * k')).
  { assert (H := mytanh_1_lipschitz (q * k) (q' * k')). exact H. }
  assert (Hsplit : Rabs (q * k - q' * k')
    <= Rabs q * Rabs (k - k') + Rabs k' * Rabs (q - q')).
  { assert (E : q * k - q' * k' = q * (k - k') + k' * (q - q')) by ring.
    rewrite E.
    eapply Rle_trans. apply Rabs_triang.
    rewrite Rabs_mult. rewrite Rabs_mult.
    apply Rle_refl. }
  assert (Hc1 : Rabs k * Rabs q <= (B + 2) / 2).
  { assert (H := amgm2 k q).
    assert (Hk2 : k * k >= 0).
    { assert (0 <= k * k). apply Rle_0_sqr. lra. }
    lra. }
  assert (Hc2 : Rabs k * Rabs k' <= (B + 2) / 2 + (B + 2) / 2).
  { assert (H := amgm2 k k').
    assert (Q1 : 0 <= q * q).
    { apply Rle_0_sqr. }
    assert (Q2 : 0 <= q' * q').
    { apply Rle_0_sqr. }
    lra. }
  assert (Hmain : Rabs k * Rabs (mytanh (q * k) - mytanh (q' * k'))
    <= Rabs k * (Rabs q * Rabs (k - k') + Rabs k' * Rabs (q - q'))).
  { apply Rmult_le_compat_l.
    - apply Rabs_pos.
    - eapply Rle_trans. exact Hlip.
      exact Hsplit. }
  assert (Hdist : Rabs k * (Rabs q * Rabs (k - k') + Rabs k' * Rabs (q - q'))
    <= (B + 2) * (Rabs (q - q') + Rabs (k - k'))).
  { assert (E : Rabs k * (Rabs q * Rabs (k - k') + Rabs k' * Rabs (q - q'))
      = (Rabs k * Rabs q) * Rabs (k - k')
        + (Rabs k * Rabs k') * Rabs (q - q')) by ring.
    rewrite E.
    assert (P1 : 0 <= Rabs (q - q')) by apply Rabs_pos.
    assert (P2 : 0 <= Rabs (k - k')) by apply Rabs_pos.
    assert (T1 : (Rabs k * Rabs q) * Rabs (k - k')
      <= ((B + 2) / 2) * Rabs (k - k')).
    { apply Rmult_le_compat_r.
      - exact P2.
      - exact Hc1. }
    assert (T2 : (Rabs k * Rabs k') * Rabs (q - q')
      <= ((B + 2) / 2 + (B + 2) / 2) * Rabs (q - q')).
    { apply Rmult_le_compat_r.
      - exact P1.
      - exact Hc2. }
    assert (Hnn : 0 <= ((B + 2) / 2) * Rabs (k - k')).
    { apply Rmult_le_pos.
      - lra.
      - exact P2. }
    lra. }
  lra.
Qed.
