(** * Definicion 9 (Reina Roja rotacional), en dimension general

    La fila del Apendice O la daba codificada solo a m = 2 (por la traza y el determinante,
    ContinuationAndRedQueenDefinitions.v, WASM): «a m general pide el espectro de una matriz
    m x m». En el bloque nativo el espectro esta: los autovalores complejos de J real, como en
    la Proposicion 4.

    - [red_queen_rotational]: J no degenerado (0 no es autovalor), no positivo-estable (algun
      autovalor con parte real <= 0) y todo autovalor con parte real <= 0 tiene parte
      imaginaria distinta de 0: la estabilidad falla por rotacion, no por silla.
    - [eig_identities]: para un autovector v = x + i y de J real,
      Re(lambda) (|x|^2 + |y|^2) = x J x^T + y J y^T y
      Im(lambda) (|x|^2 + |y|^2) = y J x^T - x J y^T (las identidades de Bendixson).
    - (b) del texto, en toda dimension: [definicion9_needs_rotation] (el regimen exige
      J^T distinta de J, es decir A distinta de 0: con J simetrica el espectro es real,
      [symmetric_real_spectrum]) y [definicion9_needs_noncooperative] (S_J no es definida
      positiva: si lo fuera, J seria positivo-estable, [cooperative_positive_stable]).
    - (a) del texto: [definicion9_regime_exists], la rotacion pura [[0, 1], [-1, 0]] esta en el
      regimen (autovalores +i y -i).

    Axiomas: los de Coq.Reals y Rstruct, como la Proposicion 4. *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum archimedean poly matrix mxalgebra mxpoly mxred spectral.
From mathcomp.real_closed Require Import complex.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.
From mathcomp Require Import lra ring.
Require Import Libertad.Proposicion4SpectralRadiusCriterion.

Import GRing.Theory Num.Theory Order.Theory.
Local Open Scope ring_scope.

Local Notation C := R[i].
Local Notation re := (@complex.Re R).
Local Notation im := (@complex.Im R).
Local Notation toC := (real_complex R).

Section D9.
Variable n : nat.
Local Notation N := n.+1.

Lemma dotrDl (u w x : 'rV[R]_N) : dotr n (u + w) x = dotr n u x + dotr n w x.
Proof. by rewrite /dotr -big_split /=; apply: eq_bigr => j _; rewrite !mxE mulrDl. Qed.

Lemma dotrZl (k : R) (u x : 'rV[R]_N) : dotr n (k *: u) x = k * dotr n u x.
Proof. by rewrite /dotr mulr_sumr; apply: eq_bigr => j _; rewrite !mxE mulrA. Qed.

Lemma dotrNl (u x : 'rV[R]_N) : dotr n (- u) x = - dotr n u x.
Proof. by rewrite -scaleN1r dotrZl mulN1r. Qed.

Lemma n2_dotr (x : 'rV[R]_N) : n2 n x = dotr n x x.
Proof. by rewrite /n2 /dotr; apply: eq_bigr => j _; rewrite expr2. Qed.

(* (y J) . x = y . (x J^T) *)
Lemma dotr_mulT (J : 'M[R]_N) (x y : 'rV[R]_N) : dotr n (y *m J) x = dotr n y (x *m J^T).
Proof.
rewrite /dotr.
under eq_bigr => j _ do rewrite mxE mulr_suml.
rewrite exchange_big /=; apply: eq_bigr => i _.
rewrite mxE mulr_sumr; apply: eq_bigr => j _; rewrite !mxE; ring.
Qed.

(* Para un autovector complejo v = x + i y de J real: las dos identidades de Bendixson. *)
Lemma eig_identities (J : 'M[R]_N) (a : C) (v : 'rV[C]_N) :
  v *m map_mx toC J = a *: v ->
  re a * (n2 n (rpw n v) + n2 n (ipw n v)) =
    dotr n (rpw n v *m J) (rpw n v) + dotr n (ipw n v *m J) (ipw n v) /\
  im a * (n2 n (rpw n v) + n2 n (ipw n v)) =
    dotr n (ipw n v *m J) (rpw n v) - dotr n (rpw n v *m J) (ipw n v).
Proof.
move=> Hv.
have Ex : rpw n v *m J = re a *: rpw n v - im a *: ipw n v by rewrite -rpw_mul Hv rpw_scale.
have Ey : ipw n v *m J = re a *: ipw n v + im a *: rpw n v by rewrite -ipw_mul Hv ipw_scale.
rewrite Ex Ey !dotrDl !dotrNl !dotrZl -!n2_dotr (dotr_sym n (ipw n v) (rpw n v)).
by split; ring.
Qed.

Lemma pw_nonzero (v : 'rV[C]_N) : v != 0 -> 0 < n2 n (rpw n v) + n2 n (ipw n v).
Proof.
move=> Hv; have h1 := n2_ge0 n (rpw n v); have h2 := n2_ge0 n (ipw n v).
rewrite lt_def; apply/andP; split; last exact: addr_ge0.
apply/eqP => H0.
have Hx : n2 n (rpw n v) = 0 by lra.
have Hy : n2 n (ipw n v) = 0 by lra.
move: Hv; rewrite (_ : v = 0) ?eqxx //.
apply/rowP => j; have /rowP/(_ j) := n2_eq0 n _ Hx; have /rowP/(_ j) := n2_eq0 n _ Hy.
rewrite !mxE; case: (v 0 j) => r s /= -> ->; by [].
Qed.

(* DEFINICION 9, en dimension general: J no degenerado, no positivo-estable (algun autovalor
   con parte real <= 0), y todo autovalor con parte real <= 0 tiene parte imaginaria no nula. *)
Definition red_queen_rotational (J : 'M[R]_N) : Prop :=
  [/\ ~ eigenvalue (map_mx toC J) 0,
      exists2 a, eigenvalue (map_mx toC J) a & re a <= 0
    & forall a, eigenvalue (map_mx toC J) a -> re a <= 0 -> im a != 0].

(* J simetrica => espectro real. *)
Lemma symmetric_real_spectrum (J : 'M[R]_N) a :
  J^T = J -> eigenvalue (map_mx toC J) a -> im a = 0.
Proof.
move=> HT /eigenvalueP [v Hv Hv0].
have [_ Him] := @eig_identities J a v Hv.
rewrite (dotr_mulT J (rpw n v) (ipw n v)) HT (dotr_sym n (ipw n v)) subrr in Him.
have Hp := @pw_nonzero v Hv0.
by move/eqP: Him; rewrite mulf_eq0 (gt_eqF Hp) orbF => /eqP.
Qed.

(* S_J = (J + J^T)/2 definida positiva => positivo-estable. *)
Lemma cooperative_positive_stable (J : 'M[R]_N) a :
  (forall u : 'rV[R]_N, u != 0 -> 0 < dotr n (u *m (J + J^T)) u) ->
  eigenvalue (map_mx toC J) a -> 0 < re a.
Proof.
move=> Hpd /eigenvalueP [v Hv Hv0].
have [Hre _] := @eig_identities J a v Hv.
have Q : forall u : 'rV[R]_N, dotr n (u *m (J + J^T)) u = 2 * dotr n (u *m J) u.
  by move=> u; rewrite mulmxDr dotrDl (dotr_mulT J^T u u) trmxK (dotr_sym n u); ring.
have Qge : forall u : 'rV[R]_N, 0 <= dotr n (u *m J) u.
  move=> u; have [->|u0] := eqVneq u 0; first by rewrite mul0mx /dotr big1 // => j _; rewrite mxE mul0r.
  by have := Hpd u u0; rewrite Q; lra.
have Hp := @pw_nonzero v Hv0.
have Hpos : 0 < dotr n (rpw n v *m J) (rpw n v) + dotr n (ipw n v *m J) (ipw n v).
  have [x0|x0] := eqVneq (rpw n v) 0.
    have y0 : ipw n v != 0.
      apply/eqP => ey; move: Hp; rewrite x0 ey.
      have -> : n2 n 0 = 0 :> R by rewrite /n2 big1 // => j _; rewrite mxE expr2 mul0r.
      by rewrite addr0 ltxx.
    have := Hpd _ y0; rewrite Q; have := Qge (rpw n v); lra.
  have := Hpd _ x0; rewrite Q; have := Qge (ipw n v); lra.
rewrite -Hre in Hpos.
by rewrite (pmulr_lgt0 _ Hp) in Hpos.
Qed.

(* (b) de la Definicion 9: el regimen exige parte antisimetrica no nula (A distinta de 0)... *)
Theorem definicion9_needs_rotation (J : 'M[R]_N) : red_queen_rotational J -> J^T != J.
Proof.
move=> [_ [a Ha Hre] H3]; apply/negP => /eqP HT.
by have := H3 a Ha Hre; rewrite (@symmetric_real_spectrum J a HT Ha) eqxx.
Qed.

(* ... y que la parte cooperativa S_J no domine. *)
Theorem definicion9_needs_noncooperative (J : 'M[R]_N) :
  red_queen_rotational J -> ~ (forall u : 'rV[R]_N, u != 0 -> 0 < dotr n (u *m (J + J^T)) u).
Proof.
move=> [_ [a Ha Hre] _] Hpd.
by have := @cooperative_positive_stable J a Hpd Ha; rewrite ltNge Hre.
Qed.
End D9.

(* (a) de la Definicion 9: el regimen existe. La rotacion pura J0 = [[0, 1], [-1, 0]] esta en el,
   con autovalores +i y -i: parte real 0, imaginaria distinta de 0. *)
Local Notation o1 := (@Ordinal 2 1 isT).

Definition J0 : 'M[R]_2 :=
  \matrix_(i, j) (if ((i : nat) == 0%N) && ((j : nat) == 1%N) then 1
                  else if ((i : nat) == 1%N) && ((j : nat) == 0%N) then -1 else 0).

Lemma J0_action (v : 'rV[C]_2) :
  v *m map_mx toC J0 = \row_j (if (j : nat) == 0%N then - v 0 o1 else v 0 0).
Proof.
apply/rowP => j; rewrite !mxE !big_ord_recl big_ord0 !mxE /=.
have L1 : lift ord0 (ord0 : 'I_1) = o1 by apply: val_inj.
have L0 : (ord0 : 'I_2) = 0 by apply: val_inj.
case: j => [[|[|k]] Hk] //=; rewrite ?rmorph0 ?rmorph1 ?rmorphN1 /= L1.
- by rewrite mulr0 add0r addr0 mulrN1.
- by rewrite mulr1 mulr0 !addr0 L0.
Qed.

Theorem definicion9_regime_exists : red_queen_rotational 1 J0.
Proof.
split.
- move=> /eigenvalueP [v Hv Hv0]; move: Hv; rewrite J0_action scale0r => /rowP Hv.
  have h0 := Hv 0; have h1 := Hv o1; rewrite !mxE /= in h0 h1.
  move: Hv0; rewrite (_ : v = 0) ?eqxx //.
  apply/rowP => j; rewrite mxE; case: j => [[|[|k]] Hk] //=.
    have E : Ordinal Hk = 0 by apply: val_inj.
    by rewrite E h1.
  have E : Ordinal Hk = o1 by apply: val_inj.
  by rewrite E; apply/eqP; rewrite -oppr_eq0 h0.
- exists 'i; last by rewrite /=.
  apply/eigenvalueP; exists (\row_j (if (j : nat) == 0%N then 1 else - 'i)).
    rewrite J0_action; apply/rowP => j; rewrite !mxE; case: j => [[|[|k]] Hk] //=.
      by rewrite opprK mulr1.
    by rewrite mulrN -expr2 sqr_i opprK.
  by apply/eqP => /rowP /(_ 0); rewrite !mxE /= => /eqP; rewrite oner_eq0.
- move=> a /eigenvalueP [v Hv Hv0] _.
  move: Hv; rewrite J0_action => /rowP Hv.
  have h0 := Hv 0; have h1 := Hv o1; rewrite !mxE /= in h0 h1.
  apply/negP => /eqP Him.
  have Ea : a * a = -1.
    have Hv00 : v 0 0 != 0.
      apply/negP => /eqP E0; move: Hv0; rewrite (_ : v = 0) ?eqxx //.
      apply/rowP => j; rewrite mxE; case: j => [[|[|k]] Hk] //=.
        have E : Ordinal Hk = 0 by apply: val_inj.
        by rewrite E.
      have E : Ordinal Hk = o1 by apply: val_inj.
      by rewrite E; apply/eqP; rewrite -oppr_eq0 h0 E0 mulr0.
    have : (a * a + 1) * v 0 0 = 0.
      by rewrite mulrDl mul1r -mulrA -h0 mulrN -h1 addNr.
    move/eqP; rewrite mulf_eq0 (negbTE Hv00) orbF addr_eq0 => /eqP ->; by [].
  have := congr1 re Ea; rewrite reM Him mulr0 subr0 /= => Er.
  by have := sqr_ge0 (re a); rewrite expr2 Er; lra.
Qed.

(* El reciproco de (b) es falso: A distinta de 0 no basta. Un autovector REAL con autovalor real
   a <= 0 excluye el regimen (real_nonpositive_eigen_excludes), y J = rotacion (+) diag(-2, 3) en
   m = 4 tiene A distinta de 0 y el autovalor real -2 (converse_fails_m4). *)
Lemma real_nonpositive_eigen_excludes (n : nat) (J : 'M[R]_n.+1) (x : 'rV[R]_n.+1) (a : R) :
  x != 0 -> x *m J = a *: x -> a <= 0 -> ~ red_queen_rotational n J.
Proof.
move=> Hx Hxa Ha [_ _ H3].
have Hv : map_mx toC x *m map_mx toC J = toC a *: map_mx toC x.
  by rewrite -map_mxM Hxa map_mxZ.
have Hv0 : map_mx toC x != 0.
  apply/negP => /eqP /matrixP H0; move/negP: Hx; apply; apply/eqP/matrixP => i j.
  by have := H0 i j; rewrite !mxE => /(congr1 (@complex.Re R)).
have Heig : eigenvalue (map_mx toC J) (toC a) by apply/eigenvalueP; exists (map_mx toC x).
have Hre : re (toC a) <= 0 by [].
by have := H3 _ Heig Hre; rewrite /= eqxx.
Qed.

Section Converse4.
Variable w : R.
Hypothesis w0 : w != 0.
Local Notation i0 := (@Ordinal 4 0 isT).
Local Notation i1 := (@Ordinal 4 1 isT).
Local Notation i2 := (@Ordinal 4 2 isT).

(* J = [[-1, -w], [w, -1]] (+) diag(-2, 3): espectro {-1 +- i w, -2, 3} *)
Definition J4 : 'M[R]_4 :=
  \matrix_(i, j) (if i == j then
                    (if (i : nat) == 2%N then -2 else if (i : nat) == 3%N then 3 else -1)
                  else if ((i : nat) == 0%N) && ((j : nat) == 1%N) then - w
                  else if ((i : nat) == 1%N) && ((j : nat) == 0%N) then w else 0).

Lemma J4_not_symmetric : J4^T != J4.
Proof.
apply/negP => /eqP /matrixP /(_ i0 i1); rewrite !mxE /= => /eqP.
rewrite -subr_eq0 opprK -mulr2n mulrn_eq0 /= (negbTE w0); by [].
Qed.

Lemma J4_real_eigen : (delta_mx 0 i2 : 'rV[R]_4) *m J4 = (-2) *: delta_mx 0 i2.
Proof.
rewrite -rowE; apply/rowP => k; rewrite !mxE.
by case: k => [[|[|[|[|k]]]] Hk] //=; rewrite ?mulr0 ?mulr1.
Qed.

Theorem converse_fails_m4 : J4^T != J4 /\ ~ red_queen_rotational 3 J4.
Proof.
split; first exact: J4_not_symmetric.
apply: (@real_nonpositive_eigen_excludes 3 J4 (delta_mx 0 i2) (-2)).
- by apply/negP => /eqP /rowP /(_ i2); rewrite !mxE eqxx /= => /eqP; rewrite oner_eq0.
- exact: J4_real_eigen.
- by rewrite oppr_le0 (@ler0n R 2).
Qed.
End Converse4.
