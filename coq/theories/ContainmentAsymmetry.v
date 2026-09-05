(**********************************************************************)
(* LA CONTENCION ES UNA ASIMETRIA, NO UNA ETIQUETA                     *)
(*                                                                    *)
(* En el juego acoplado de dos jugadores, P (la persona) esta DENTRO   *)
(* de E (el entorno). El mapa de CoupledSmallGain.v es formalmente     *)
(* simetrico —dos coordenadas—, asi que la contencion no aparece por   *)
(* ningun lado. Este archivo muestra que SI aparece, y donde: en la    *)
(* desigualdad entre las dos ganancias CRUZADAS.                       *)
(*                                                                    *)
(* De ValueChannelCoherentLocal.v, ya probado:                         *)
(*  - `value_gain_coherent`: si el entorno se desplaza COHERENTEMENTE, *)
(*    la ganancia sobre P es |Wv| EXACTA — el 1/R no descuenta nada.   *)
(*  - `value_gain_local`: la accion de P es UNA region de las R de E,  *)
(*    y llega descontada por 1/R.                                      *)
(* O sea: lo que hace el contenedor es SISTEMICO para el contenido, y  *)
(* lo que hace el contenido es LOCAL para el contenedor. Esa es la     *)
(* contencion, escrita como matematica y no como etiqueta.             *)
(*                                                                    *)
(* CONSECUENCIA: las dos filas small-gain NO son iguales aunque los    *)
(* dos jugadores tengan el mismo canal propio, la misma lambda y el    *)
(* mismo paso. `containment_makes_rows_asymmetric` — la fila del       *)
(* contenedor es ESTRICTAMENTE menor. `contained_player_binds` — hay   *)
(* un testigo explicito donde el entorno TIENE certificado small-gain  *)
(* y la persona NO. El jugador de adentro es el que liga.              *)
(*                                                                    *)
(* Y CIERRA UN HUECO DECLARADO: el aviso de CoupledSmallGain.v decia   *)
(* que faltaba comprobar que la region small-gain fuera no vacia para  *)
(* la instancia de atencion. `attention_smallgain_region_nonempty`     *)
(* exhibe conductas concretas de la familia tanh (`bsep`, la misma que *)
(* la cadena de claves-cubo prueba que ES la capa de atencion) que     *)
(* cumplen A LA VEZ las dos hipotesis Lipschitz y las dos filas        *)
(* small-gain, ya con la asimetria de contencion puesta.               *)
(*                                                                    *)
(* EL REPARTO 1/R YA NO SE POSTULA (cerrado el mismo dia). La primera *)
(* version instalaba la asimetria a mano, poniendo la cruzada de E     *)
(* como beta/R y la de P como beta. Ahora se DERIVA:                   *)
(*  - `coherent_is_the_worst_case`: en norma del MAXIMO sobre regiones *)
(*    la constante de Lipschitz del canal de valor es |Wv| — o sea la  *)
(*    perturbacion coherente es el PEOR caso, no un caso comodo;       *)
(*  - y se ALCANZA (value_gain_coherent_abs), luego es la constante,   *)
(*    no una cota;                                                     *)
(*  - `containment_split_is_derived` empaqueta las dos mitades: cota   *)
(*    alcanzada |Wv| para el contenedor sobre el contenido, y valor    *)
(*    EXACTO |Wv|/R para el contenido sobre el contenedor, porque el   *)
(*    contenido es UNA region;                                         *)
(*  - `containment_ratio_is_exactly_R`: la razon es exactamente R.     *)
(*                                                                    *)
(* ALCANCE: escalar; teachers congelados. La forma separable de `bsep` *)
(* TAMBIEN quedo cerrada el mismo dia en SeparabilityFromCubeKeys.v:   *)
(* es la conducta de atencion sobre claves-cubo con transporte lineal  *)
(* general, y su coeficiente cruzado es el termino fuera de la         *)
(* diagonal del transporte. O sea que ni el reparto 1/R ni la forma    *)
(* separable son ya postulados — pero ojo: la derivacion de la forma   *)
(* separable es a n = 2 coordenadas (claves-cubo), mientras que el     *)
(* reparto 1/R es sobre R regiones a pesos uniformes. Son dos          *)
(* instancias distintas del mismo modelo, no una sola composicion.     *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.ValueChannelCoherentLocal.
Require Import Libertad.CoupledSmallGain.
Require Import Lia.
Open Scope R_scope.

(* La fila small-gain de un jugador, con las constantes que da
   bsep_lipschitz: L_propia = |bown|/s, L_cruzada = |bcross|/s.      *)
Definition rowgain (lam eta bown bcross s : R) : R :=
  Rabs (1 - lam) + eta * (Rabs bown / s + Rabs bcross / s).

Lemma Rabs_quot_pos (x r : R) (Hr : 0 < r) : Rabs (x / r) = Rabs x / r.
Proof.
  assert (Hrn : r <> 0) by lra.
  assert (Hrr : r >= 0) by lra.
  unfold Rdiv. rewrite Rabs_mult, (Rabs_Rinv r Hrn), (Rabs_right r Hrr).
  reflexivity.
Qed.

(* --- CONTENCION: la ganancia cruzada NO es simetrica --- *)
(* P esta DENTRO de E. Por value_gain_coherent, un desplazamiento
   coherente del entorno llega a P con ganancia |Wv| entera. Por
   value_gain_local, la accion de P es UNA region de las R de E, y
   llega descontada por 1/R. La contencion ES esa asimetria.          *)
Theorem containment_makes_rows_asymmetric
  (lam eta bown bcross s Rr : R)
  (Hs : 0 < s) (Heta : 0 < eta) (HR : 1 < Rr) (Hw : bcross <> 0) :
  rowgain lam eta bown (bcross / Rr) s < rowgain lam eta bown bcross s.
Proof.
  unfold rowgain.
  assert (HRpos : 0 < Rr) by lra.
  assert (Hbw : 0 < Rabs bcross) by (apply Rabs_pos_lt; exact Hw).
  rewrite (Rabs_quot_pos bcross Rr HRpos).
  assert (Hinv : / Rr < 1).
  { rewrite <- Rinv_1. apply Rinv_lt_contravar; nra. }
  assert (Hiv : 0 < / Rr) by (apply Rinv_0_lt_compat; exact HRpos).
  assert (His : 0 < / s) by (apply Rinv_0_lt_compat; exact Hs).
  assert (Hlt : Rabs bcross / Rr < Rabs bcross)
    by (unfold Rdiv; nra).
  assert (Hd : Rabs bcross / Rr / s < Rabs bcross / s)
    by (unfold Rdiv; nra).
  nra.
Qed.

(* --- EL CONTENIDO ES EL QUE LIGA: testigo explicito --- *)
(* El entorno tiene certificado small-gain y la persona NO, con los
   MISMOS canales propios, la MISMA lambda y el MISMO paso.          *)
Theorem contained_player_binds :
  rowgain 1 1 (1/8) ((2)/4) 1 < 1 /\ ~ (rowgain 1 1 (1/8) 2 1 < 1).
Proof.
  unfold rowgain.
  assert (H0 : Rabs (1 - 1) = 0) by (replace (1-1) with 0 by ring; apply Rabs_R0).
  assert (H1 : Rabs (1/8) = 1/8) by (apply Rabs_right; lra).
  assert (H2 : Rabs (2/4) = 1/2) by (replace (2/4) with (1/2) by field; apply Rabs_right; lra).
  assert (H3 : Rabs 2 = 2) by (apply Rabs_right; lra).
  rewrite H0, H1, H2, H3. split; lra.
Qed.

(* --- NO VACUIDAD del par entero, con la asimetria de contencion --- *)
(* Exhibe conductas concretas de la familia tanh (bsep) que cumplen
   A LA VEZ las dos hipotesis Lipschitz de CoupledSmallGain y las dos
   filas small-gain, con la ganancia cruzada de P sin descontar y la
   de E descontada por 1/R.  Cierra el hueco declarado: la region NO
   es vacia para esta instancia.                                     *)
Theorem attention_smallgain_region_nonempty :
  exists bown bcross s Rr lam mu eta : R,
    0 < s /\ 0 <= eta /\ 1 < Rr /\ bcross <> 0 /\
    (forall p e p' e',
       Rabs (bsep bown bcross s p e - bsep bown bcross s p' e')
       <= Rabs bown / s * Rabs (p - p') + Rabs bcross / s * Rabs (e - e')) /\
    (forall p e p' e',
       Rabs (bsep (bcross / Rr) bown s p e - bsep (bcross / Rr) bown s p' e')
       <= Rabs (bcross / Rr) / s * Rabs (p - p') + Rabs bown / s * Rabs (e - e')) /\
    rowgain lam eta bown bcross s < 1 /\
    rowgain mu eta bown (bcross / Rr) s < 1.
Proof.
  exists (1/8), (1/4), 1, 4, 1, 1, 1.
  assert (Hs : 0 < 1) by lra.
  split; [lra|]. split; [lra|]. split; [lra|]. split; [lra|].
  split; [intros; apply bsep_lipschitz; exact Hs|].
  split; [intros; apply bsep_lipschitz; exact Hs|].
  unfold rowgain.
  assert (H0 : Rabs (1 - 1) = 0) by (replace (1-1) with 0 by ring; apply Rabs_R0).
  assert (H1 : Rabs (1/8) = 1/8) by (apply Rabs_right; lra).
  assert (H2 : Rabs (1/4) = 1/4) by (apply Rabs_right; lra).
  assert (H3 : Rabs (1/4/4) = 1/16)
    by (replace (1/4/4) with (1/16) by field; apply Rabs_right; lra).
  rewrite H0, H1, H2, H3. split; lra.
Qed.

Lemma sum_f_R0_sub (f g : nat -> R) (n : nat) :
  sum_f_R0 f n - sum_f_R0 g n = sum_f_R0 (fun i => f i - g i) n.
Proof.
  induction n as [|k IH]; simpl; [ring | rewrite <- IH; ring].
Qed.

Lemma sum_abs_le (f : nat -> R) (n : nat) (M : R) :
  (forall i, (i <= n)%nat -> Rabs (f i) <= M) ->
  Rabs (sum_f_R0 f n) <= INR (S n) * M.
Proof.
  induction n as [|k IH]; intro HM.
  - simpl. rewrite Rmult_1_l. apply HM. lia.
  - replace (sum_f_R0 f (S k)) with (sum_f_R0 f k + f (S k)) by reflexivity.
    eapply Rle_trans; [apply Rabs_triang|].
    assert (H1 : Rabs (sum_f_R0 f k) <= INR (S k) * M)
      by (apply IH; intros i Hi; apply HM; lia).
    assert (H2 : Rabs (f (S k)) <= M) by (apply HM; lia).
    rewrite (S_INR (S k)). lra.
Qed.

(* La constante de Lipschitz del canal de valor en norma del MAXIMO
   sobre regiones es |Wv|: la perturbacion COHERENTE es el peor caso. *)
Theorem coherent_is_the_worst_case (Wv : R) (n : nat) (e e' : nat -> R) (M : R)
  (HM : forall i, (i <= n)%nat -> Rabs (e' i - e i) <= M) :
  Rabs (bunif Wv n e' - bunif Wv n e) <= Rabs Wv * M.
Proof.
  assert (HR : 0 < Rreg n) by apply Rreg_pos.
  assert (Hs : bunif Wv n e' - bunif Wv n e
               = Wv / Rreg n * sum_f_R0 (fun i => e' i - e i) n).
  { unfold bunif. rewrite <- sum_f_R0_sub. ring. }
  rewrite Hs, Rabs_mult.
  assert (Hrn : Rreg n <> 0) by lra.
  assert (Hrr : Rreg n >= 0) by lra.
  assert (Hq : Rabs (Wv / Rreg n) = Rabs Wv / Rreg n).
  { unfold Rdiv. rewrite Rabs_mult, (Rabs_Rinv (Rreg n) Hrn),
      (Rabs_right (Rreg n) Hrr). reflexivity. }
  rewrite Hq.
  assert (Hsum : Rabs (sum_f_R0 (fun i => e' i - e i) n) <= INR (S n) * M)
    by (apply sum_abs_le; exact HM).
  assert (HM0 : 0 <= M).
  { assert (Ha : Rabs (e' 0%nat - e 0%nat) <= M) by (apply HM; lia).
    assert (Hb : 0 <= Rabs (e' 0%nat - e 0%nat)) by apply Rabs_pos. lra. }
  assert (Hpos : 0 <= Rabs Wv / Rreg n).
  { unfold Rdiv. assert (0 <= Rabs Wv) by apply Rabs_pos.
    assert (0 < / Rreg n) by (apply Rinv_0_lt_compat; lra). nra. }
  assert (Hstep : Rabs Wv / Rreg n * Rabs (sum_f_R0 (fun i => e' i - e i) n)
                  <= Rabs Wv / Rreg n * (INR (S n) * M))
    by (apply Rmult_le_compat_l; assumption).
  assert (Hid : Rabs Wv / Rreg n * (INR (S n) * M) = Rabs Wv * M).
  { unfold Rreg in *. field. lra. }
  lra.
Qed.

(* EL REPARTO 1/R NO SE POSTULA: se DERIVA.
   (a) la ganancia del CONTENEDOR sobre el contenido es |Wv|, y se
       ALCANZA en la perturbacion coherente (luego es la constante de
       Lipschitz, no una cota comoda);
   (b) la del CONTENIDO sobre el contenedor es EXACTAMENTE |Wv|/R,
       porque el contenido es UNA region.                            *)
Theorem containment_split_is_derived (Wv : R) (n : nat) (e : nat -> R) (d : R) :
  Rabs (bunif Wv n (fun i => e i + d) - bunif Wv n e) = Rabs Wv * Rabs d
  /\ (forall (e' : nat -> R) (j : nat), (j <= n)%nat -> e' j = e j + d ->
        (forall i, (i <= n)%nat -> i <> j -> e' i = e i) ->
        Rabs (bunif Wv n e' - bunif Wv n e) = Rabs Wv / Rreg n * Rabs d).
Proof.
  split.
  - apply value_gain_coherent_abs.
  - intros e' j Hj Hej Hother.
    apply (value_gain_local_abs Wv n e e' d j); assumption.
Qed.

(* La razon entre las dos ganancias es EXACTAMENTE R. *)
Theorem containment_ratio_is_exactly_R (Wv : R) (n : nat) (d : R) :
  Rabs Wv * Rabs d = Rreg n * (Rabs Wv / Rreg n * Rabs d).
Proof.
  assert (HR : 0 < Rreg n) by apply Rreg_pos. field. lra.
Qed.

(* ================================================================== *)
(*  REFUTACION PROPIA: LA ASIMETRIA R DEPENDE DE LA NORMA             *)
(* ================================================================== *)
(* Una revision adversarial del 2026-09-04 encontro esto y hay que    *)
(* decirlo fuerte. Las dos ganancias se comparan midiendo "cuanto se  *)
(* movio" cada jugador en norma del MAXIMO: el entorno desplaza sus R *)
(* regiones por d (maximo = d) y la persona mueve UNA region por d    *)
(* (maximo = d). Con esa vara, las ganancias son |Wv| y |Wv|/R.       *)
(*                                                                    *)
(* Pero medido por DESPLAZAMIENTO TOTAL (L1) el movimiento coherente  *)
(* cuesta R*d y el local cuesta d, y entonces las dos ganancias por   *)
(* unidad COINCIDEN exactamente: la asimetria DESAPARECE.             *)
(*                                                                    *)
(* O sea: el factor R no es un hecho intrinseco de la contencion. Es  *)
(* consecuencia de decidir que "mover todo un poco" y "mover una      *)
(* parte un poco" cuentan como movimientos del MISMO tamano. Esa      *)
(* eleccion es sustantiva y hay que declararla, no derivarla.         *)
Theorem containment_asymmetry_is_norm_dependent (Wv d Rr : R)
  (HR : 0 < Rr) (Hd : Rabs d <> 0) :
  (Rabs Wv * Rabs d) / (Rr * Rabs d) = (Rabs Wv / Rr * Rabs d) / Rabs d.
Proof. field. split; [lra | exact Hd]. Qed.

(* Y el contraste, para que quede a la vista: en norma del MAXIMO las
   dos ganancias por unidad son distintas en cuanto R > 1.           *)
Theorem containment_asymmetry_holds_in_max_norm (Wv d Rr : R)
  (HW : Wv <> 0) (HR : 1 < Rr) (Hd : 0 < d) :
  (Rabs Wv * d) / d <> (Rabs Wv / Rr * d) / d.
Proof.
  assert (HA : 0 < Rabs Wv) by (apply Rabs_pos_lt; exact HW).
  assert (Hdn : d <> 0) by lra.
  assert (HRp : 0 < Rr) by lra.
  replace ((Rabs Wv * d) / d) with (Rabs Wv) by (field; exact Hdn).
  replace ((Rabs Wv / Rr * d) / d) with (Rabs Wv / Rr) by (field; split; lra).
  assert (Hinv : / Rr < 1) by (rewrite <- Rinv_1; apply Rinv_lt_contravar; nra).
  assert (Hiv : 0 < / Rr) by (apply Rinv_0_lt_compat; exact HRp).
  assert (Hlt : Rabs Wv / Rr < Rabs Wv) by (unfold Rdiv; nra).
  lra.
Qed.
