(**********************************************************************)
(* SMALL-GAIN PARA EL MAPA ACOPLADO DE DOS JUGADORES                  *)
(*                                                                    *)
(* Ataca, por primera vez en el proyecto, el objeto del CUARTO AVISO   *)
(* de la estabilidad rapida (Apendice K.4): el mapa acoplado F de DOS jugadores. Todo   *)
(* lo mecanizado hasta hoy analiza el subsistema de UN jugador con el  *)
(* entorno congelado; el aviso dice, literalmente, que el cierre del   *)
(* mapa acoplado real sigue abierto y que "el candidato natural es un  *)
(* argumento tipo small-gain sobre las sensibilidades cruzadas         *)
(* ||D_E b^P||, ||D_p b^E||". Este archivo construye ese argumento.    *)
(*                                                                    *)
(* LO QUE SE PRUEBA                                                   *)
(*                                                                    *)
(* 1. small_gain_contraction (el nucleo, abstracto). Si                *)
(*      |P(p,e) - P(p',e')| <= a|p-p'| + b|e-e'|                       *)
(*      |E(p,e) - E(p',e')| <= c|p-p'| + d|e-e'|                       *)
(*    entonces el par contrae en max-norm con factor max(a+b, c+d).    *)
(*    Aqui b y c SON las sensibilidades cruzadas del aviso.            *)
(*                                                                    *)
(* 2. mapP_lipschitz / mapE_lipschitz. Instanciacion sobre el mapa     *)
(*    literal de §2.2 con los teachers congelados:                     *)
(*      p_{t+1} = (1-lam) p_t + lam pbar + eta b^P(p_t, e_t),          *)
(*    simetrico para e con (mu, ebar, b^E). Da                         *)
(*      a = |1-lam| + eta*Lpp,   b = eta*Lpe,                          *)
(*      c = eta*Lep,             d = |1-mu| + eta*Lee.                 *)
(*                                                                    *)
(* 3. CONDICION SMALL-GAIN, en forma legible:                          *)
(*      |1-lam| + eta*(Lpp + Lpe) < 1   y                              *)
(*      |1-mu|  + eta*(Lep + Lee) < 1.                                 *)
(*    Bajo ella: coupled_strict_contraction (contraccion estricta,     *)
(*    factor < 1) y coupled_fixed_point_unique (hay A LO SUMO UN       *)
(*    punto fijo CONJUNTO). Son las piezas 3 y 1 de la estabilidad rapida, sobre el     *)
(*    mapa de dos jugadores, no sobre el subsistema reducido.          *)
(*                                                                    *)
(* 4. mytanh_1_lipschitz: |tanh x - tanh y| <= |x - y|. Sale de        *)
(*    0 < 1 - tanh^2 <= 1 por MVT; la mitad inferior es                *)
(*    mytanh_deriv_pos (UniformDecreaseRate.v). Es lo que vuelve       *)
(*    CALCULABLES las sensibilidades cruzadas en vez de solo           *)
(*    postulables, y es el punto donde la cadena de la capa tanh       *)
(*    (sources/cadena-contraccion-capa-tanh-2026-09-03.md) engancha    *)
(*    con el mapa acoplado.                                           *)
(*                                                                    *)
(* 5. bsep_lipschitz: la familia separable                             *)
(*    b(p,e) = beta1*tanh(p/s) + beta2*tanh(e/s) cumple las hipotesis  *)
(*    con Lpp = |beta1|/s, Lpe = |beta2|/s explicitas. Testigo de que  *)
(*    el juego de hipotesis NO ES VACIO.                               *)
(*                                                                    *)
(* ALCANCE HONESTO -- LEER ANTES DE CITAR                              *)
(*                                                                    *)
(* - NO es la estabilidad rapida cerrada. la estabilidad rapida pide un abierto Theta_0 y las TRES       *)
(*   piezas; aqui hay dos (unicidad y contraccion/radio espectral via  *)
(*   norma inducida) y la tercera -estabilidad asintotica GLOBAL de la *)
(*   EDO- no se deriva aqui. Ademas todo vale bajo la condicion        *)
(*   small-gain, que es una HIPOTESIS sobre los parametros: define un  *)
(*   abierto, pero que ese abierto sea no vacio para la instancia de   *)
(*   atencion real es justamente lo que falta comprobar.               *)
(* - TEACHERS CONGELADOS. El x de la Definicion 7 es (p,p',E,E'),      *)
(*   cuatro componentes; aqui se mueven dos y las copias EMA p',E' se  *)
(*   tratan como constantes. Es estrictamente mas que el estado del    *)
(*   arte del proyecto (un jugador, el otro congelado), y estrictamente*)
(*   menos que F.                                                      *)
(* - ESCALARES. Un grado de libertad por jugador; el caso vectorial    *)
(*   pide la norma inducida, no la reescritura del argumento.          *)
(* - La separabilidad de bsep es eleccion de modelo declarada, no      *)
(*   derivada de la energia libre de atencion.                         *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)
Require Import Libertad.HopfieldResidualInstability.
Require Import Reals Lra.
Require Import Libertad.UniformDecreaseRate.
Open Scope R_scope.

(* Distancia max-norm sobre el par (p,e) *)
Definition dinf (p e p' e' : R) : R := Rmax (Rabs (p - p')) (Rabs (e - e')).

Lemma Rabs_zero_eq (x : R) : Rabs x <= 0 -> x = 0.
Proof.
  intro H. destruct (Req_dec x 0) as [He | Hn]; [assumption|].
  pose proof (Rabs_pos_lt x Hn). lra.
Qed.

Lemma dinf_nonneg (p e p' e' : R) : 0 <= dinf p e p' e'.
Proof.
  unfold dinf. apply Rle_trans with (Rabs (p - p')).
  - apply Rabs_pos.
  - apply Rmax_l.
Qed.

Lemma dinf_l (p e p' e' : R) : Rabs (p - p') <= dinf p e p' e'.
Proof. unfold dinf. apply Rmax_l. Qed.

Lemma dinf_r (p e p' e' : R) : Rabs (e - e') <= dinf p e p' e'.
Proof. unfold dinf. apply Rmax_r. Qed.

Section SmallGain.

Variables PP EE : R -> R -> R.
Variables a b c d : R.

Hypothesis Ha : 0 <= a.  Hypothesis Hb : 0 <= b.
Hypothesis Hc : 0 <= c.  Hypothesis Hd : 0 <= d.

(* Sensibilidades: a,d propias; b,c CRUZADAS (las del aviso de K.4) *)
Hypothesis HP : forall p e p' e',
  Rabs (PP p e - PP p' e') <= a * Rabs (p - p') + b * Rabs (e - e').
Hypothesis HE : forall p e p' e',
  Rabs (EE p e - EE p' e') <= c * Rabs (p - p') + d * Rabs (e - e').

Definition qgain : R := Rmax (a + b) (c + d).

Lemma qgain_nonneg : 0 <= qgain.
Proof. unfold qgain. apply Rle_trans with (a + b); [lra | apply Rmax_l]. Qed.

(* NUCLEO: el mapa acoplado contrae en max-norm con factor qgain *)
Theorem small_gain_contraction (p e p' e' : R) :
  dinf (PP p e) (EE p e) (PP p' e') (EE p' e') <= qgain * dinf p e p' e'.
Proof.
  set (M := dinf p e p' e').
  assert (HM : 0 <= M) by apply dinf_nonneg.
  assert (Hp : Rabs (p - p') <= M) by apply dinf_l.
  assert (He : Rabs (e - e') <= M) by apply dinf_r.
  unfold dinf. apply Rmax_lub.
  - apply Rle_trans with (a * Rabs (p - p') + b * Rabs (e - e')); [apply HP|].
    assert (a * Rabs (p - p') <= a * M) by (apply Rmult_le_compat_l; lra).
    assert (b * Rabs (e - e') <= b * M) by (apply Rmult_le_compat_l; lra).
    assert (Hle : (a + b) * M <= qgain * M).
    { apply Rmult_le_compat_r; [lra | unfold qgain; apply Rmax_l]. }
    lra.
  - apply Rle_trans with (c * Rabs (p - p') + d * Rabs (e - e')); [apply HE|].
    assert (c * Rabs (p - p') <= c * M) by (apply Rmult_le_compat_l; lra).
    assert (d * Rabs (e - e') <= d * M) by (apply Rmult_le_compat_l; lra).
    assert (Hle : (c + d) * M <= qgain * M).
    { apply Rmult_le_compat_r; [lra | unfold qgain; apply Rmax_r]. }
    lra.
Qed.

End SmallGain.

(* tanh es 1-Lipschitz: 0 < 1 - tanh^2 <= 1 *)
Lemma mytanh_deriv_le_1 (x : R) : 1 - mytanh x * mytanh x <= 1.
Proof.
  assert (0 <= mytanh x * mytanh x) by nra. lra.
Qed.

Lemma mytanh_lipschitz_lt (x y : R) (H : y < x) :
  mytanh x - mytanh y <= x - y.
Proof.
  destruct (MVT_cor1 mytanh y x mytanh_derivable_fn H) as [z [Hval Hz]].
  rewrite (mytanh_derive_pt z mytanh_derivable_fn) in Hval.
  assert (Hd : 1 - mytanh z * mytanh z <= 1) by apply mytanh_deriv_le_1.
  assert (Hxy : 0 < x - y) by lra.
  assert ((1 - mytanh z * mytanh z) * (x - y) <= 1 * (x - y))
    by (apply Rmult_le_compat_r; lra).
  lra.
Qed.

Theorem mytanh_1_lipschitz (x y : R) :
  Rabs (mytanh x - mytanh y) <= Rabs (x - y).
Proof.
  destruct (total_order_T x y) as [[Hlt | Heq] | Hgt].
  - rewrite Rabs_left1, Rabs_left1; try lra.
    + assert (mytanh y - mytanh x <= y - x) by (apply mytanh_lipschitz_lt; lra). lra.
    + assert (mytanh x < mytanh y) by (apply mytanh_increasing; lra). lra.
  - subst. rewrite Rminus_diag_eq by reflexivity.
    rewrite Rminus_diag_eq by reflexivity. lra.
  - rewrite Rabs_right, Rabs_right; try lra.
    + apply mytanh_lipschitz_lt; lra.
    + assert (mytanh y < mytanh x) by (apply mytanh_increasing; lra). lra.
Qed.

(* ---- Instancia: el mapa de §2.2 con teachers congelados ---- *)
Section DosJugadores.

Variables lam mu eta : R.          (* lambda', mu', paso rapido *)
Variables pbar ebar : R.           (* teachers congelados *)
Variable bP bE : R -> R -> R.      (* conductas de cada jugador *)
Variables Lpp Lpe Lep Lee : R.     (* Lpe, Lep son las CRUZADAS *)

Hypothesis Heta : 0 <= eta.
Hypothesis HLpp : 0 <= Lpp.  Hypothesis HLpe : 0 <= Lpe.
Hypothesis HLep : 0 <= Lep.  Hypothesis HLee : 0 <= Lee.

Hypothesis HbP : forall p e p' e',
  Rabs (bP p e - bP p' e') <= Lpp * Rabs (p - p') + Lpe * Rabs (e - e').
Hypothesis HbE : forall p e p' e',
  Rabs (bE p e - bE p' e') <= Lep * Rabs (p - p') + Lee * Rabs (e - e').

Definition mapP (p e : R) : R := (1 - lam) * p + lam * pbar + eta * bP p e.
Definition mapE (p e : R) : R := (1 - mu) * e + mu * ebar + eta * bE p e.

Lemma mapP_lipschitz (p e p' e' : R) :
  Rabs (mapP p e - mapP p' e')
  <= (Rabs (1 - lam) + eta * Lpp) * Rabs (p - p') + (eta * Lpe) * Rabs (e - e').
Proof.
  unfold mapP.
  replace ((1 - lam) * p + lam * pbar + eta * bP p e
           - ((1 - lam) * p' + lam * pbar + eta * bP p' e'))
    with ((1 - lam) * (p - p') + eta * (bP p e - bP p' e')) by ring.
  eapply Rle_trans; [apply Rabs_triang|].
  rewrite Rabs_mult, Rabs_mult.
  rewrite (Rabs_right eta) by lra.
  assert (HbPle : Rabs (bP p e - bP p' e')
                  <= Lpp * Rabs (p - p') + Lpe * Rabs (e - e')) by apply HbP.
  assert (eta * Rabs (bP p e - bP p' e')
          <= eta * (Lpp * Rabs (p - p') + Lpe * Rabs (e - e')))
    by (apply Rmult_le_compat_l; lra).
  lra.
Qed.

Lemma mapE_lipschitz (p e p' e' : R) :
  Rabs (mapE p e - mapE p' e')
  <= (eta * Lep) * Rabs (p - p') + (Rabs (1 - mu) + eta * Lee) * Rabs (e - e').
Proof.
  unfold mapE.
  replace ((1 - mu) * e + mu * ebar + eta * bE p e
           - ((1 - mu) * e' + mu * ebar + eta * bE p' e'))
    with ((1 - mu) * (e - e') + eta * (bE p e - bE p' e')) by ring.
  eapply Rle_trans; [apply Rabs_triang|].
  rewrite Rabs_mult, Rabs_mult.
  rewrite (Rabs_right eta) by lra.
  assert (HbEle : Rabs (bE p e - bE p' e')
                  <= Lep * Rabs (p - p') + Lee * Rabs (e - e')) by apply HbE.
  assert (eta * Rabs (bE p e - bE p' e')
          <= eta * (Lep * Rabs (p - p') + Lee * Rabs (e - e')))
    by (apply Rmult_le_compat_l; lra).
  lra.
Qed.

(* Las cuatro constantes del par acoplado *)
Definition aP : R := Rabs (1 - lam) + eta * Lpp.
Definition bP_x : R := eta * Lpe.       (* CRUZADA: ||D_E b^P|| *)
Definition cE_x : R := eta * Lep.       (* CRUZADA: ||D_p b^E|| *)
Definition dE : R := Rabs (1 - mu) + eta * Lee.

Lemma aP_nonneg : 0 <= aP.
Proof.
  unfold aP. assert (0 <= eta * Lpp) by (apply Rmult_le_pos; lra).
  assert (0 <= Rabs (1 - lam)) by apply Rabs_pos. lra.
Qed.
Lemma bP_x_nonneg : 0 <= bP_x.
Proof. unfold bP_x. apply Rmult_le_pos; lra. Qed.
Lemma cE_x_nonneg : 0 <= cE_x.
Proof. unfold cE_x. apply Rmult_le_pos; lra. Qed.
Lemma dE_nonneg : 0 <= dE.
Proof.
  unfold dE. assert (0 <= eta * Lee) by (apply Rmult_le_pos; lra).
  assert (0 <= Rabs (1 - mu)) by apply Rabs_pos. lra.
Qed.

(* ================================================================== *)
(*  TEOREMA SMALL-GAIN PARA EL MAPA ACOPLADO DE DOS JUGADORES         *)
(* ================================================================== *)
Theorem coupled_small_gain_contraction (p e p' e' : R) :
  dinf (mapP p e) (mapE p e) (mapP p' e') (mapE p' e')
  <= Rmax (aP + bP_x) (cE_x + dE) * dinf p e p' e'.
Proof.
  apply (small_gain_contraction mapP mapE aP bP_x cE_x dE
           aP_nonneg bP_x_nonneg cE_x_nonneg dE_nonneg).
  - intros. unfold aP, bP_x. apply mapP_lipschitz; assumption.
  - intros. unfold cE_x, dE. apply mapE_lipschitz; assumption.
Qed.

(* La CONDICION SMALL-GAIN, en la forma legible del aviso de K.4:
   cada jugador amortigua su propia desviacion mas la ganancia que le
   entra del otro.  Las cruzadas Lpe, Lep son exactamente ||D_E b^P||
   y ||D_p b^E||. *)
Hypothesis Hsg_P : Rabs (1 - lam) + eta * (Lpp + Lpe) < 1.
Hypothesis Hsg_E : Rabs (1 - mu) + eta * (Lep + Lee) < 1.

Lemma small_gain_factor_lt_1 : Rmax (aP + bP_x) (cE_x + dE) < 1.
Proof.
  apply Rmax_lub_lt; unfold aP, bP_x, cE_x, dE; nra.
Qed.

(* la estabilidad rapida, pieza 3 sobre este par: contraccion ESTRICTA en max-norm.    *)
Theorem coupled_strict_contraction (p e p' e' : R) :
  dinf (mapP p e) (mapE p e) (mapP p' e') (mapE p' e')
  <= Rmax (aP + bP_x) (cE_x + dE) * dinf p e p' e'
  /\ Rmax (aP + bP_x) (cE_x + dE) < 1.
Proof.
  split; [apply coupled_small_gain_contraction | apply small_gain_factor_lt_1].
Qed.

(* la estabilidad rapida, pieza 1 sobre este par: a lo sumo UN punto fijo conjunto.     *)
Theorem coupled_fixed_point_unique (p e p' e' : R)
  (H1 : mapP p e = p) (H2 : mapE p e = e)
  (H3 : mapP p' e' = p') (H4 : mapE p' e' = e') :
  p = p' /\ e = e'.
Proof.
  pose proof (coupled_small_gain_contraction p e p' e') as Hc.
  rewrite H1, H2, H3, H4 in Hc.
  pose proof small_gain_factor_lt_1 as Hq.
  pose proof (dinf_nonneg p e p' e') as Hpos.
  assert (Hz : dinf p e p' e' = 0).
  { destruct (Rle_lt_or_eq_dec 0 (dinf p e p' e') Hpos) as [Hlt | Heq].
    - assert (Rmax (aP + bP_x) (cE_x + dE) * dinf p e p' e' < 1 * dinf p e p' e')
        by (apply Rmult_lt_compat_r; lra).
      lra.
    - auto. }
  unfold dinf in Hz.
  assert (Rabs (p - p') <= 0) by (rewrite <- Hz; apply Rmax_l).
  assert (Rabs (e - e') <= 0) by (rewrite <- Hz; apply Rmax_r).
  pose proof (Rabs_pos (p - p')). pose proof (Rabs_pos (e - e')).
  split.
  - apply Rminus_diag_uniq. apply Rabs_zero_eq. lra.
  - apply Rminus_diag_uniq. apply Rabs_zero_eq. lra.
Qed.

End DosJugadores.

(* ---- Testigo: la familia tanh satisface las hipotesis Lipschitz ---- *)
(* Acoplamiento separable b(p,e) = beta1*tanh(p/s) + beta2*tanh(e/s).
   ACTUALIZADO 2026-09-04: la separabilidad YA NO es una eleccion de
   modelo. SeparabilityFromCubeKeys.v prueba que esta forma ES la
   conducta de atencion sobre claves-cubo con transporte lineal
   general (b_gen_is_bsep), porque el producto de medida da una media
   por coordenada y todo transporte lineal es entonces una SUMA de
   tanh. Ademas identifica beta2 con el termino FUERA DE LA DIAGONAL
   del transporte: a transporte diagonal la ganancia cruzada es CERO. *)
Definition bsep (beta1 beta2 s : R) (p e : R) : R :=
  beta1 * mytanh (p / s) + beta2 * mytanh (e / s).

Lemma tanh_scaled_lipschitz (s : R) (Hs : 0 < s) (x y : R) :
  Rabs (mytanh (x / s) - mytanh (y / s)) <= Rabs (x - y) * / s.
Proof.
  eapply Rle_trans; [apply mytanh_1_lipschitz|].
  right. replace (x / s - y / s) with ((x - y) * / s) by (unfold Rdiv; ring).
  rewrite Rabs_mult. rewrite (Rabs_right (/ s)); [reflexivity|].
  apply Rle_ge. left. apply Rinv_0_lt_compat. exact Hs.
Qed.

Theorem bsep_lipschitz (beta1 beta2 s : R) (Hs : 0 < s) (p e p' e' : R) :
  Rabs (bsep beta1 beta2 s p e - bsep beta1 beta2 s p' e')
  <= (Rabs beta1 / s) * Rabs (p - p') + (Rabs beta2 / s) * Rabs (e - e').
Proof.
  unfold bsep.
  replace (Rabs beta1 / s * Rabs (p - p'))
    with (Rabs beta1 * (Rabs (p - p') * / s)) by (unfold Rdiv; ring).
  replace (Rabs beta2 / s * Rabs (e - e'))
    with (Rabs beta2 * (Rabs (e - e') * / s)) by (unfold Rdiv; ring).
  replace (beta1 * mytanh (p / s) + beta2 * mytanh (e / s)
           - (beta1 * mytanh (p' / s) + beta2 * mytanh (e' / s)))
    with (beta1 * (mytanh (p / s) - mytanh (p' / s))
          + beta2 * (mytanh (e / s) - mytanh (e' / s))) by ring.
  eapply Rle_trans; [apply Rabs_triang|].
  rewrite Rabs_mult, Rabs_mult.
  assert (H1 : Rabs beta1 * Rabs (mytanh (p / s) - mytanh (p' / s))
               <= Rabs beta1 * (Rabs (p - p') * / s)).
  { apply Rmult_le_compat_l; [apply Rabs_pos | apply tanh_scaled_lipschitz; exact Hs]. }
  assert (H2 : Rabs beta2 * Rabs (mytanh (e / s) - mytanh (e' / s))
               <= Rabs beta2 * (Rabs (e - e') * / s)).
  { apply Rmult_le_compat_l; [apply Rabs_pos | apply tanh_scaled_lipschitz; exact Hs]. }
  lra.
Qed.
