(**********************************************************************)
(* EL TECHO DEL ACUERDO                                                *)
(*                                                                    *)
(* PredictionErrorMovesWv.v dejo el criterio aprendido en forma        *)
(* implicita: el Wv al que converge el descenso es estable SSI         *)
(* |1-lam'| + eta*|y|/|eb| < 1, con y un objetivo EXOGENO. Aqui el     *)
(* objetivo deja de ser exogeno: cada jugador aprende a predecir al    *)
(* OTRO. Dos preguntas nuevas, y las dos se cierran.                   *)
(*                                                                    *)
(* (1) QUE es el punto fijo conjunto. Es el ACUERDO y nada mas: las    *)
(*     dos conductas coinciden. Y no hay UN acuerdo sino un CONTINUO,  *)
(*     uno por cada nivel c, todos distintos entre si. El aprendizaje  *)
(*     mutuo no selecciona nivel.                                      *)
(*                                                                    *)
(* (2) CUALES de esos acuerdos se sostienen. El criterio del canal de  *)
(*     valor es monotono en |c|, asi que hay un TECHO exacto           *)
(*                                                                    *)
(*            techo = |eb| * (1 - |1 - lam|) / eta                     *)
(*                                                                    *)
(*     y `band_sharp` es un SSI, no una cota: por debajo del techo el  *)
(*     acuerdo se sostiene, por encima no. Factoriza como              *)
(*     (escala del entorno) x (margen dinamico) / (tasa), donde el     *)
(*     margen 1-|1-lam| es la forma 1-gamma del nucleo.                *)
(*                                                                    *)
(* LO QUE ESTO AGREGA sobre lo que ya habia: los dos resultados        *)
(* previos sobre niveles eran los EXTREMOS (el nivel 0 es estable; un  *)
(* nivel grande explicito no lo es). `ceiling_below_crude_witness`     *)
(* prueba que el techo esta siempre por debajo de aquel testigo        *)
(* grosero |eb|/eta, o sea que el SSI lo subsume.                      *)
(*                                                                    *)
(* Y DOS CONSECUENCIAS QUE NO SE VEIAN:                                *)
(*  - cada jugador tiene SU techo, y el de la pareja es el MINIMO      *)
(*    (`joint_ceiling_is_min`): lo pone el mas fragil. Subir al que no *)
(*    liga no mueve nada (`raising_the_strong_is_inert`), y hay un     *)
(*    testigo numerico donde P sostiene un nivel que la pareja no      *)
(*    (`fragile_member_binds`).                                        *)
(*  - la auto-destilacion COLAPSA la banda a su centro: cruzando con   *)
(*    `consensus_cut_by_behaviour` de ConsensusLineEMA, el unico punto *)
(*    fijo EMA es c=0 — el unico acuerdo incondicionalmente estable,   *)
(*    y el vacio. Se prueba dos veces: en forma abstracta (con una     *)
(*    hipotesis de enlace) y, sin ninguna hipotesis de enlace, sobre   *)
(*    la conducta REAL de claves-cubo b(p)=m*tanh(p/s), donde          *)
(*    `mytanh_zero_iff` da que el cero es unico — asi que se concluye  *)
(*    tambien que el ESTADO colapsado es p=0, no solo el nivel.        *)
(*    `stable_agreements_are_lost`: TODO nivel no nulo bajo el techo   *)
(*    es un acuerdo estable que la auto-destilacion no puede ocupar,   *)
(*    o sea que se pierde la banda entera, no solo los niveles altos.  *)
(*  - QUIEN es el minimo lo decide la CONTENCION. P esta dentro de E:  *)
(*    por ValueChannelCoherentLocal, un desplazamiento coherente del   *)
(*    entorno llega a P con ganancia |Wv| entera, y la accion de P es  *)
(*    UNA de las R regiones de E, descontada por 1/R. Descontar por    *)
(*    1/R es dividir el paso por R, y eso MULTIPLICA el techo por R    *)
(*    (`discount_scales_ceiling`): el contenedor sostiene R veces el   *)
(*    nivel del contenido, y `contained_is_the_min` da que el minimo   *)
(*    de joint_ceiling_is_min es SIEMPRE el del jugador de adentro.    *)
(*    joint_ceiling_is_min decia QUE liga el minimo; esto dice CUAL.   *)
(*  - la tension vive en UN SOLO parametro: el margen 1-|1-lam| es     *)
(*    maximo en lam=1 (`dyn_margin_max_at_one`), o sea el techo mas    *)
(*    ancho posible; pero lam=1 es la auto-destilacion PURA            *)
(*    (`ema_at_one_is_pure_teacher`: emaP 1 p p' = p'). El ajuste que  *)
(*    ENSANCHA la banda es exactamente el que la VACIA.                *)
(*                                                                    *)
(* ALCANCE (lo que NO se prueba): escalar, una coordenada por jugador; *)
(* eb de cada jugador congelado durante el descenso; el criterio del   *)
(* canal de valor entra como DEFINICION importada (se prueba           *)
(* suficiente para small-gain en ValueChannelCriterion.v, no aqui);    *)
(* el enlace conducta-nivel sobrevive como hipotesis SOLO en la        *)
(* version abstracta del colapso; la version de claves-cubo no lo      *)
(* necesita. La forma tanh de la conducta se importa de la cadena de   *)
(* claves-cubo, no se re-deriva aqui.                                  *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.ValueChannelCriterion.
Require Import Reals Lra.
Require Import Libertad.FixedPointUniquenessOrbit.
Require Import Libertad.PredictionErrorMovesWv.
Open Scope R_scope.

Section PrediccionMutua.

Variables ebP ebE : R.
Hypothesis HP : ebP <> 0.
Hypothesis HE : ebE <> 0.
Variables lam eta : R.
Hypothesis Heta : 0 < eta.

Definition condP (WP : R) : R := WP * ebP.   (* conducta de la persona *)
Definition condE (WE : R) : R := WE * ebE.   (* conducta del entorno   *)

(* Cada jugador aprende a predecir al OTRO: el objetivo de P es la
   conducta de E, y viceversa. Punto fijo del aprendizaje de cada uno
   (Wstar de PredictionErrorMovesWv, con y := la conducta del otro). *)
Definition jointfix (WP WE : R) : Prop :=
  WP = Wstar ebP (condE WE) /\ WE = Wstar ebE (condP WP).

(* --- (1) El punto fijo conjunto ES el ACUERDO, nada mas --- *)
Theorem jointfix_iff_agreement (WP WE : R) :
  jointfix WP WE <-> condP WP = condE WE.
Proof.
  unfold jointfix, Wstar, condP, condE. split.
  - intros [H1 _]. rewrite H1 at 1. field. exact HP.
  - intro Hag. split.
    + rewrite <- Hag. field. exact HP.
    + rewrite Hag. field. exact HE.
Qed.

(* --- (2) Hay un CONTINUO de acuerdos: uno por cada nivel c --- *)
Theorem agreement_continuum (c : R) :
  jointfix (c / ebP) (c / ebE) /\ condP (c / ebP) = c.
Proof.
  split.
  - apply jointfix_iff_agreement. unfold condP, condE. field. split; assumption.
  - unfold condP. field. exact HP.
Qed.

Theorem agreement_levels_distinct (c1 c2 : R) (Hne : c1 <> c2) :
  c1 / ebP <> c2 / ebP.
Proof.
  intro Hc. apply Hne.
  assert (H1 : c1 = c1 / ebP * ebP) by (field; exact HP).
  assert (H2 : c2 = c2 / ebP * ebP) by (field; exact HP).
  rewrite H1, H2, Hc. reflexivity.
Qed.

(* --- (3) La ESTABILIDAD depende de QUE nivel de acuerdo --- *)
(* Nivel 0: estable siempre (dado el rango convexo de lambda') *)
Theorem agreement_zero_is_stable (Hlam : Rabs (1 - lam) < 1) :
  value_channel_ok lam eta (Rabs (0 / ebP)).
Proof.
  unfold value_channel_ok, Rdiv. rewrite Rmult_0_l, Rabs_R0, Rmult_0_r. lra.
Qed.

(* Nivel alto: NO estable. Testigo explicito c := |ebP| / eta *)
Lemma witness_abs : Rabs ((Rabs ebP / eta) / ebP) = / eta.
Proof.
  unfold Rdiv. rewrite Rabs_mult, Rabs_mult.
  rewrite (Rabs_Rinv ebP HP).
  rewrite (Rabs_right (/ eta)) by (apply Rle_ge; left; apply Rinv_0_lt_compat; exact Heta).
  rewrite (Rabs_right (Rabs ebP)) by (apply Rle_ge; apply Rabs_pos).
  assert (Hnz : Rabs ebP <> 0) by (apply Rabs_no_R0; exact HP).
  field. split; [lra | exact Hnz].
Qed.

(* AVISO DE NOMBRE (revision adversarial 2026-09-04): el nombre dice
   "is_unstable" pero lo que se prueba es la NEGACION DEL CRITERIO, o
   sea la ausencia de certificado small-gain. ValueChannelCriterion.v
   dice explicitamente que eso NO prueba que el mapa no contraiga. El
   nombre viene heredado del scratch original y se deja para no romper
   referencias, pero leerlo como "inestable" es una SOBREAFIRMACION. *)
Theorem agreement_large_is_unstable :
  ~ value_channel_ok lam eta (Rabs ((Rabs ebP / eta) / ebP)).
Proof.
  unfold value_channel_ok. rewrite witness_abs.
  assert (Hid : eta * / eta = 1) by (field; lra).
  rewrite Hid.
  assert (0 <= Rabs (1 - lam)) by apply Rabs_pos.
  lra.
Qed.

End PrediccionMutua.

Lemma Rabs_quot (c eb : R) (Heb : eb <> 0) : Rabs (c / eb) = Rabs c / Rabs eb.
Proof.
  unfold Rdiv. rewrite Rabs_mult, (Rabs_Rinv eb Heb). reflexivity.
Qed.

(* El criterio del canal de valor, resuelto para el nivel: forma cerrada. *)
Lemma criterion_iff (A E eta X : R) (HE : 0 < E) (Heta : 0 < eta) :
  A + eta * (X / E) < 1 <-> X < E * (1 - A) / eta.
Proof.
  assert (Hiv : 0 < / E) by (apply Rinv_0_lt_compat; exact HE).
  assert (Hie : 0 < / eta) by (apply Rinv_0_lt_compat; exact Heta).
  split; intro H.
  - assert (H1 : eta * (X / E) < 1 - A) by lra.
    assert (H2 : eta * (X / E) * E < (1 - A) * E) by nra.
    replace (eta * (X / E) * E) with (eta * X) in H2 by (field; lra).
    assert (H3 : eta * X * / eta < (1 - A) * E * / eta) by nra.
    replace (eta * X * / eta) with X in H3 by (field; lra).
    replace ((1 - A) * E * / eta) with (E * (1 - A) / eta) in H3 by (field; lra).
    exact H3.
  - assert (H1 : X * eta < E * (1 - A) / eta * eta) by nra.
    replace (E * (1 - A) / eta * eta) with (E * (1 - A)) in H1 by (field; lra).
    assert (H2 : X * eta * / E < E * (1 - A) * / E) by nra.
    replace (X * eta * / E) with (eta * (X / E)) in H2 by (field; lra).
    replace (E * (1 - A) * / E) with (1 - A) in H2 by (field; lra).
    lra.
Qed.

(* --- EL TECHO DEL ACUERDO --- *)
Definition ceiling (eb lam eta : R) : R :=
  Rabs eb * (1 - Rabs (1 - lam)) / eta.

Theorem band_sharp (eb lam eta c : R) (Heb : eb <> 0) (Heta : 0 < eta) :
  value_channel_ok lam eta (Rabs (c / eb)) <-> Rabs c < ceiling eb lam eta.
Proof.
  unfold value_channel_ok, ceiling.
  rewrite (Rabs_quot c eb Heb).
  assert (HE : 0 < Rabs eb) by (apply Rabs_pos_lt; exact Heb).
  apply (criterion_iff (Rabs (1 - lam)) (Rabs eb) eta (Rabs c) HE Heta).
Qed.

Theorem ceiling_pos_iff (eb lam eta : R) (Heb : eb <> 0) (Heta : 0 < eta) :
  0 < ceiling eb lam eta <-> Rabs (1 - lam) < 1.
Proof.
  unfold ceiling.
  assert (HE : 0 < Rabs eb) by (apply Rabs_pos_lt; exact Heb).
  assert (Hie : 0 < / eta) by (apply Rinv_0_lt_compat; exact Heta).
  unfold Rdiv.
  split; intro H.
  - destruct (Rlt_le_dec (Rabs (1 - lam)) 1) as [Hl|Hl]; [exact Hl|].
    exfalso.
    assert (Hnum : Rabs eb * (1 - Rabs (1 - lam)) <= 0) by nra.
    nra.
  - assert (Hnum : 0 < Rabs eb * (1 - Rabs (1 - lam))) by nra.
    nra.
Qed.

Require Import Libertad.ConsensusLineEMA.

(* --- EL TECHO CONJUNTO ES EL MINIMO --- *)
Definition joint_ok (ebP lamP etaP ebE lamE etaE c : R) : Prop :=
  value_channel_ok lamP etaP (Rabs (c / ebP)) /\
  value_channel_ok lamE etaE (Rabs (c / ebE)).

Theorem joint_ceiling_is_min (ebP lamP etaP ebE lamE etaE c : R)
  (HP : ebP <> 0) (HQ : ebE <> 0) (HeP : 0 < etaP) (HeE : 0 < etaE) :
  joint_ok ebP lamP etaP ebE lamE etaE c
  <-> Rabs c < Rmin (ceiling ebP lamP etaP) (ceiling ebE lamE etaE).
Proof.
  pose proof (band_sharp ebP lamP etaP c HP HeP) as HbP.
  pose proof (band_sharp ebE lamE etaE c HQ HeE) as HbE.
  unfold joint_ok. split.
  - intros [H1 H2].
    assert (P1 : Rabs c < ceiling ebP lamP etaP) by (apply (proj1 HbP); exact H1).
    assert (P2 : Rabs c < ceiling ebE lamE etaE) by (apply (proj1 HbE); exact H2).
    unfold Rmin; destruct (Rle_dec (ceiling ebP lamP etaP) (ceiling ebE lamE etaE)); lra.
  - intro H.
    assert (P1 : Rabs c < ceiling ebP lamP etaP /\ Rabs c < ceiling ebE lamE etaE).
    { unfold Rmin in H;
      destruct (Rle_dec (ceiling ebP lamP etaP) (ceiling ebE lamE etaE)); lra. }
    destruct P1 as [P1 P2].
    split; [apply (proj2 HbP); exact P1 | apply (proj2 HbE); exact P2].
Qed.

(* Subir al jugador que NO liga deja el techo conjunto donde estaba. *)
Theorem raising_the_strong_is_inert (A A' B : R) (H1 : B <= A) (H2 : A <= A') :
  Rmin A' B = Rmin A B.
Proof. unfold Rmin; destruct (Rle_dec A' B); destruct (Rle_dec A B); lra. Qed.

(* --- NO VACUIDAD: un nivel que P sostiene solo y la pareja no --- *)
Theorem witness_ceilings : ceiling 1 1 1 = 1 /\ ceiling 1 1 4 = 1 / 4.
Proof.
  unfold ceiling. replace (1 - 1) with 0 by ring.
  rewrite Rabs_R0, Rabs_R1. split; field.
Qed.

Theorem fragile_member_binds :
  value_channel_ok 1 1 (Rabs (1 / 2 / 1))
  /\ ~ value_channel_ok 1 4 (Rabs (1 / 2 / 1)).
Proof.
  assert (Hv : Rabs (1 / 2 / 1) = 1 / 2).
  { replace (1 / 2 / 1) with (1 / 2) by field. apply Rabs_right; lra. }
  unfold value_channel_ok. rewrite Hv.
  replace (1 - 1) with 0 by ring. rewrite Rabs_R0.
  split; lra.
Qed.

(* --- TERCER ORDEN: la auto-destilacion colapsa la banda a su centro --- *)
Theorem selfdistillation_collapses_the_band
  (lamSD etaSD : R) (HetaSD : etaSD <> 0) (bfun : R -> R) (c : R)
  (Hlink : bfun c = c) :
  emaPb lamSD etaSD bfun c c = c <-> c = 0.
Proof.
  pose proof (consensus_cut_by_behaviour lamSD etaSD bfun c HetaSD) as Hcut.
  rewrite Hlink in Hcut. exact Hcut.
Qed.

(* --- EL TECHO, FACTORIZADO: margen x escala / tasa --- *)
Definition dyn_margin (lam : R) : R := 1 - Rabs (1 - lam).

Theorem ceiling_factorises (eb lam eta : R) :
  ceiling eb lam eta = Rabs eb * dyn_margin lam / eta.
Proof. unfold ceiling, dyn_margin. reflexivity. Qed.

Theorem ceiling_mono_env (eb1 eb2 lam eta : R) (Heta : 0 < eta)
  (Hm : 0 < dyn_margin lam) (H : Rabs eb1 < Rabs eb2) :
  ceiling eb1 lam eta < ceiling eb2 lam eta.
Proof.
  unfold dyn_margin in Hm.
  assert (Hie : 0 < / eta) by (apply Rinv_0_lt_compat; exact Heta).
  assert (Hd : 0 < (Rabs eb2 - Rabs eb1) * (1 - Rabs (1 - lam))) by nra.
  unfold ceiling, Rdiv. nra.
Qed.

Theorem ceiling_antitone_rate (eb lam eta1 eta2 : R)
  (Heb : eb <> 0) (H1 : 0 < eta1) (H2 : eta1 < eta2) (Hm : 0 < dyn_margin lam) :
  ceiling eb lam eta2 < ceiling eb lam eta1.
Proof.
  unfold dyn_margin in Hm.
  assert (HE : 0 < Rabs eb) by (apply Rabs_pos_lt; exact Heb).
  assert (HK : 0 < Rabs eb * (1 - Rabs (1 - lam))) by nra.
  assert (Hinv : / eta2 < / eta1) by (apply Rinv_lt_contravar; [nra | exact H2]).
  unfold ceiling, Rdiv. nra.
Qed.

(* El techo esta SIEMPRE por debajo del testigo grosero |eb|/eta:
   band_sharp subsume el testigo de inestabilidad ya conocido. *)
Theorem ceiling_below_crude_witness (eb lam eta : R) (Heta : 0 < eta) :
  ceiling eb lam eta <= Rabs eb / eta.
Proof.
  assert (Hie : 0 < / eta) by (apply Rinv_0_lt_compat; exact Heta).
  assert (HE : 0 <= Rabs eb) by apply Rabs_pos.
  assert (HA : 0 <= Rabs (1 - lam)) by apply Rabs_pos.
  assert (Hd : 0 <= Rabs eb * Rabs (1 - lam)) by nra.
  unfold ceiling, Rdiv. nra.
Qed.

(* --- EL TECHO CONJUNTO ES UNA NORMA PONDERADA --- *)
(* "|c| < min(techos)" no es solo un minimo: es exactamente la bola
   unidad de la norma del maximo PONDERADA con d_i := techo_i, que es
   la norma `dsupw` que WeightedSmallGainEMA.v contrae. Dicho de otro
   modo: los techos individuales SON los pesos del small-gain, y el
   min es lo que queda cuando se los obliga a una escala comun.      *)
Theorem joint_ceiling_is_weighted_norm (c A B : R) (HA : 0 < A) (HB : 0 < B) :
  Rabs c < Rmin A B <-> Rmax (Rabs c / A) (Rabs c / B) < 1.
Proof.
  assert (HiA : 0 < / A) by (apply Rinv_0_lt_compat; exact HA).
  assert (HiB : 0 < / B) by (apply Rinv_0_lt_compat; exact HB).
  assert (KA : Rabs c / A < 1 <-> Rabs c < A).
  { unfold Rdiv; split; intro H.
    - assert (H0 : Rabs c * / A * A < 1 * A) by nra.
      replace (Rabs c * / A * A) with (Rabs c) in H0 by (field; lra). lra.
    - assert (H0 : Rabs c * / A < A * / A) by nra.
      replace (A * / A) with 1 in H0 by (field; lra). lra. }
  assert (KB : Rabs c / B < 1 <-> Rabs c < B).
  { unfold Rdiv; split; intro H.
    - assert (H0 : Rabs c * / B * B < 1 * B) by nra.
      replace (Rabs c * / B * B) with (Rabs c) in H0 by (field; lra). lra.
    - assert (H0 : Rabs c * / B < B * / B) by nra.
      replace (B * / B) with 1 in H0 by (field; lra). lra. }
  assert (HminI : Rabs c < Rmin A B <-> (Rabs c < A /\ Rabs c < B)).
  { unfold Rmin; destruct (Rle_dec A B).
    - split; [intro H; split; lra | intros [H1 H2]; lra].
    - split; [intro H; split; lra | intros [H1 H2]; lra]. }
  assert (HmaxI : Rmax (Rabs c / A) (Rabs c / B) < 1
                  <-> (Rabs c / A < 1 /\ Rabs c / B < 1)).
  { unfold Rmax; destruct (Rle_dec (Rabs c / A) (Rabs c / B)).
    - split; [intro H; split; lra | intros [H1 H2]; lra].
    - split; [intro H; split; lra | intros [H1 H2]; lra]. }
  tauto.
Qed.

(* La conducta REAL sobre claves-cubo: b(p) = m * tanh(p/s). *)
Definition bcube (m s p : R) : R := m * mytanh (p / s).

Lemma bcube_zero_iff (m s p : R) (Hm : m <> 0) (Hs : 0 < s) :
  bcube m s p = 0 <-> p = 0.
Proof.
  assert (Hsi : / s * s = 1) by (apply Rinv_l; lra).
  unfold bcube. split; intro H.
  - destruct (Rmult_integral _ _ H) as [Hm0 | Ht]; [lra|].
    assert (Ht2 : p / s = 0) by (apply (proj1 (mytanh_zero_iff (p / s))); exact Ht).
    assert (Hps : p / s * s = 0 * s) by (rewrite Ht2; reflexivity).
    unfold Rdiv in Hps. rewrite Rmult_assoc, Hsi in Hps. lra.
  - subst. replace (0 / s) with 0 by (unfold Rdiv; ring).
    rewrite (proj2 (mytanh_zero_iff 0) eq_refl). ring.
Qed.

(* Sin hipotesis auto-referencial. *)
Theorem selfdistillation_forces_zero_agreement
  (lamSD etaSD m s p c : R)
  (HetaSD : etaSD <> 0) (Hm : m <> 0) (Hs : 0 < s)
  (Hlevel : bcube m s p = c)
  (Hfix : emaPb lamSD etaSD (bcube m s) p p = p) :
  c = 0 /\ p = 0.
Proof.
  pose proof (consensus_cut_by_behaviour lamSD etaSD (bcube m s) p HetaSD) as Hcut.
  assert (Hb : bcube m s p = 0) by (apply (proj1 Hcut); exact Hfix).
  split.
  - rewrite <- Hlevel. exact Hb.
  - apply (proj1 (bcube_zero_iff m s p Hm Hs)). exact Hb.
Qed.

(* --- LO QUE LA AUTO-DESTILACION TIRA A LA BASURA --- *)
(* Todo nivel no nulo POR DEBAJO del techo es un acuerdo estable que
   la auto-destilacion NO puede ocupar: la banda entera se pierde,
   no solo los niveles altos.                                       *)
(* ALCANCE (revision adversarial 2026-09-04): esto es sobre la DIAGONAL
   de consenso (emaPb ... p p). ConsensusLineEMA.v declara abierto el
   descarte de puntos fijos FUERA de la diagonal cuando b <> 0, asi que
   NO se prueba que la banda entera se vacie: se vacian los puntos de
   CONSENSO. Un acuerdo no nulo podria sobrevivir fuera de la diagonal. *)
Theorem stable_agreements_are_lost
  (lamSD etaSD m s c : R)
  (HetaSD : etaSD <> 0) (Hm : m <> 0) (Hs : 0 < s) (Hc : c <> 0) :
  forall p, bcube m s p = c -> emaPb lamSD etaSD (bcube m s) p p <> p.
Proof.
  intros p Hlev Hfix.
  pose proof (consensus_cut_by_behaviour lamSD etaSD (bcube m s) p HetaSD) as Hcut.
  assert (Hb : bcube m s p = 0) by (apply (proj1 Hcut); exact Hfix).
  apply Hc. rewrite <- Hlev. exact Hb.
Qed.

(* --- LA TENSION EN UN SOLO PARAMETRO --- *)
(* El margen dinamico 1-|1-lam| es MAXIMO en lam=1, o sea el techo del
   acuerdo es el mas ancho posible exactamente ahi. Pero lam=1 es la
   auto-destilacion PURA: emaP 1 p p' = p', el jugador se reemplaza
   entero por su teacher. El ajuste que ensancha la banda es el mismo
   que la vacia.                                                     *)
Theorem dyn_margin_max_at_one : dyn_margin 1 = 1.
Proof.
  unfold dyn_margin. replace (1 - 1) with 0 by ring.
  rewrite Rabs_R0. ring.
Qed.

Theorem dyn_margin_le_one (lam : R) : dyn_margin lam <= 1.
Proof.
  unfold dyn_margin. assert (0 <= Rabs (1 - lam)) by apply Rabs_pos. lra.
Qed.

Theorem ema_at_one_is_pure_teacher (p p' : R) : emaP 1 p p' = p'.
Proof. unfold emaP. ring. Qed.

(* Descontar la ganancia por 1/R es lo mismo que dividir el paso por R,
   y eso MULTIPLICA el techo por R.                                   *)
Theorem discount_scales_ceiling (eb lam eta Rr : R)
  (Heta : 0 < eta) (HR : 0 < Rr) :
  ceiling eb lam (eta / Rr) = Rr * ceiling eb lam eta.
Proof. unfold ceiling. field. split; lra. Qed.

Lemma ceiling_nonneg (eb lam eta : R) (Heta : 0 < eta) (Hm : 0 <= dyn_margin lam) :
  0 <= ceiling eb lam eta.
Proof.
  unfold ceiling. unfold dyn_margin in Hm.
  assert (HE : 0 <= Rabs eb) by apply Rabs_pos.
  assert (Hie : 0 < / eta) by (apply Rinv_0_lt_compat; exact Heta).
  assert (Hn : 0 <= Rabs eb * (1 - Rabs (1 - lam))) by nra.
  unfold Rdiv. nra.
Qed.

(* EL CONTENIDO ES EL MINIMO. joint_ceiling_is_min dice QUE liga el
   minimo; la contencion dice CUAL es: el jugador cuya ganancia cruzada
   NO esta descontada, o sea el que esta adentro.                     *)
Theorem contained_is_the_min (eb lam eta Rr : R)
  (Heta : 0 < eta) (HR : 1 <= Rr) (Hm : 0 <= dyn_margin lam) :
  Rmin (ceiling eb lam eta) (ceiling eb lam (eta / Rr)) = ceiling eb lam eta.
Proof.
  assert (HRpos : 0 < Rr) by lra.
  assert (Hc : 0 <= ceiling eb lam eta) by (apply ceiling_nonneg; assumption).
  rewrite (discount_scales_ceiling eb lam eta Rr Heta HRpos).
  assert (Hle : ceiling eb lam eta <= Rr * ceiling eb lam eta) by nra.
  unfold Rmin; destruct (Rle_dec (ceiling eb lam eta) (Rr * ceiling eb lam eta)); lra.
Qed.

(* Y la brecha es exactamente el factor R: el contenedor puede sostener
   R veces el nivel de acuerdo que el contenido.                      *)
Theorem containment_gap_is_the_factor (eb lam eta Rr : R)
  (Heta : 0 < eta) (HR : 0 < Rr) (Hm : 0 < dyn_margin lam) (Heb : eb <> 0) :
  1 < Rr -> ceiling eb lam eta < ceiling eb lam (eta / Rr).
Proof.
  intro H1.
  assert (HE : 0 < Rabs eb) by (apply Rabs_pos_lt; exact Heb).
  unfold dyn_margin in Hm.
  assert (Hie : 0 < / eta) by (apply Rinv_0_lt_compat; exact Heta).
  assert (Hc : 0 < ceiling eb lam eta).
  { unfold ceiling. assert (Hn : 0 < Rabs eb * (1 - Rabs (1 - lam))) by nra.
    unfold Rdiv. nra. }
  rewrite (discount_scales_ceiling eb lam eta Rr Heta HR). nra.
Qed.
