(**********************************************************************)
(* NO VACUIDAD DE LA REGION SMALL-GAIN: EL CRITERIO DEL CANAL DE VALOR *)
(*                                                                    *)
(* CoupledSmallGain.v dejo una pregunta precisa: la condicion          *)
(* small-gain define un abierto, pero  ¿es NO VACIO para la instancia  *)
(* de atencion?  Este archivo la responde, y la respuesta no es la     *)
(* que parecia.                                                       *)
(*                                                                    *)
(* EL INTENTO OBVIO, Y POR QUE FALLA                                   *)
(*                                                                    *)
(* AttentionNonExpansivePaperThreshold.v ya tiene, sin condiciones,    *)
(*   ||(1/T) Cov_w(V,C) Wq||_op <= (1/T^2) * bv*RE2 * bk*RE2 * bq,     *)
(* que por la identidad de fluctuacion-disipacion D_p b = (1/T)Cov Wq  *)
(* es una cota de Jacobiano de la softmax, y DECAE COMO 1/T^2. Tienta  *)
(* concluir "subiendo T las sensibilidades se van a cero, luego la     *)
(* region small-gain es no vacia". Es FALSO, y lo dice la Observacion  *)
(* 5bis del propio paper: el acoplamiento tiene DOS canales            *)
(* estructuralmente independientes -enrutamiento (w_i, via Wq,Wk,T) y  *)
(* paso de valor (V_i = Wv e_i)- y con pesos uniformes (T -> infinito) *)
(* "el canal de valor se preserva exactamente, solo reescalado por     *)
(* 1/R: el canal de enrutamiento se apaga sin apagar el de valor".     *)
(*                                                                    *)
(* Luego la sensibilidad total es                                     *)
(*     Ltot(T) = K/T^2   (enrutamiento, se apaga)                      *)
(*             + cV      (valor, NO se apaga),                         *)
(* y la temperatura solo puede eliminar el primer sumando.             *)
(*                                                                    *)
(* LO QUE SE PRUEBA                                                    *)
(*                                                                    *)
(* value_channel_iff_smallgain_reachable: la region small-gain es no   *)
(* vacia SI Y SOLO SI                                                  *)
(*     |1 - lam| + eta * cV < 1                                        *)
(* -el criterio del CANAL DE VALOR-. Suficiente a temperatura bastante *)
(* alta (smallgain_at_high_T) y NECESARIO a toda temperatura           *)
(* (sg_limit_is_value_criterion). temperature_cannot_rescue lo dice en *)
(* la direccion negativa: si el criterio de valor falla, no hay T > 0  *)
(* que haga cumplir la condicion small-gain.                           *)
(*                                                                    *)
(* LECTURA. Dos jugadores no se desacoplan subiendo la temperatura.    *)
(* Por difusa que sea la atencion, el paso de valor los mantiene       *)
(* acoplados; para estabilizar el juego hay que debilitar Wv, achicar  *)
(* el paso eta, o repartir sobre mas regiones R. Es la Observacion     *)
(* 5bis -"ninguno de los dos canales puede sustituir al otro"- con     *)
(* consecuencia dinamica, no solo estructural.                        *)
(*                                                                    *)
(* ALCANCE HONESTO                                                     *)
(*                                                                    *)
(* - Ltot es una FORMA SUPUESTA (K/T^2 + cV), justificada por la cota  *)
(*   mecanizada del canal de enrutamiento y por la Observacion 5bis    *)
(*   para el de valor, pero la identidad de fluctuacion-disipacion en  *)
(*   la direccion CRUZADA -D_E b^P, no D_p b^P- no esta mecanizada.    *)
(*   Mientras no lo este, cV es un parametro con lectura, no una       *)
(*   cantidad derivada. Es el siguiente hueco acotado de esta linea.   *)
(* - Hereda todo el alcance de CoupledSmallGain.v: teachers EMA        *)
(*   congelados, caso escalar, y sin la pieza de estabilidad global.   *)
(* - NO se afirma nada sobre lo que pasa cuando el criterio falla: que *)
(*   el CERTIFICADO small-gain no exista no prueba que el mapa no      *)
(*   contraiga. Es ausencia de certificado, no presencia de           *)
(*   inestabilidad.                                                    *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)
Require Import Reals Lra.
Require Import Libertad.CoupledSmallGain.
Open Scope R_scope.

Section HighTemperature.

Variables lam eta cV K : R.
Hypothesis Heta : 0 <= eta.
Hypothesis HcV  : 0 <= cV.
Hypothesis HK   : 0 <= K.

(* Sensibilidad total = canal de ENRUTAMIENTO (decae como K/T^2, es la
   cota de Jacobiano softmax) + canal de VALOR (constante cV, Obs. 5bis) *)
Definition Ltot (T : R) : R := K / (T * T) + cV.

(* La condicion small-gain, en la forma exacta que consume CoupledSmallGain *)
Definition sg_holds (T : R) : Prop := Rabs (1 - lam) + eta * Ltot T < 1.

(* El criterio del CANAL DE VALOR: lo unico que la temperatura no puede tocar *)
Definition value_channel_ok : Prop := Rabs (1 - lam) + eta * cV < 1.

(* --- (1) Si el canal de valor pasa, hay temperatura suficiente --- *)
Theorem smallgain_at_high_T :
  value_channel_ok ->
  exists T0 : R, 0 < T0 /\ forall T : R, T0 < T -> sg_holds T.
Proof.
  intro Hv. unfold value_channel_ok in Hv.
  set (eps := 1 - (Rabs (1 - lam) + eta * cV)).
  assert (Heps : 0 < eps) by (unfold eps; lra).
  exists (1 + eta * K / eps).
  assert (HetaK : 0 <= eta * K) by (apply Rmult_le_pos; lra).
  assert (Hq : 0 <= eta * K / eps).
  { unfold Rdiv. apply Rmult_le_pos; [lra|].
    left. apply Rinv_0_lt_compat. exact Heps. }
  split; [lra|].
  intros T HT.
  assert (HT1 : 1 < T) by lra.
  assert (HTpos : 0 < T) by lra.
  assert (HTT : 0 < T * T) by (apply Rmult_lt_0_compat; lra).
  (* eta*K < eps*T *)
  assert (Hstep1 : eta * K / eps < T) by lra.
  assert (Hstep2 : eps * (eta * K / eps) < eps * T)
    by (apply Rmult_lt_compat_l; lra).
  assert (Hid : eps * (eta * K / eps) = eta * K) by (field; lra).
  rewrite Hid in Hstep2.
  (* eps*T <= eps*(T*T) *)
  assert (Hstep3 : eps * T <= eps * (T * T)).
  { apply Rmult_le_compat_l; [lra | nra]. }
  assert (Hkey : eta * K < eps * (T * T)) by lra.
  (* dividir por T*T *)
  assert (Hinv : 0 < / (T * T)) by (apply Rinv_0_lt_compat; exact HTT).
  assert (Hdiv : (eta * K) * / (T * T) < (eps * (T * T)) * / (T * T))
    by (apply Rmult_lt_compat_r; lra).
  assert (Hid2 : (eps * (T * T)) * / (T * T) = eps) by (field; lra).
  rewrite Hid2 in Hdiv.
  unfold sg_holds, Ltot.
  assert (Hexp : eta * (K / (T * T) + cV) = (eta * K) * / (T * T) + eta * cV)
    by (unfold Rdiv; ring).
  rewrite Hexp. unfold eps in Hdiv. lra.
Qed.

(* --- (2) Si el canal de valor NO pasa, ninguna temperatura lo salva --- *)
(* El canal de enrutamiento solo AGREGA ganancia: es no negativo a toda T.  *)
Theorem temperature_cannot_rescue :
  ~ value_channel_ok -> forall T : R, 0 < T -> ~ sg_holds T.
Proof.
  intros Hbad T HT. unfold value_channel_ok in Hbad.
  unfold sg_holds, Ltot.
  assert (HTT : 0 < T * T) by (apply Rmult_lt_0_compat; lra).
  assert (Hroute : 0 <= K / (T * T)).
  { unfold Rdiv. apply Rmult_le_pos; [lra|].
    left. apply Rinv_0_lt_compat. exact HTT. }
  assert (Hmono : eta * cV <= eta * (K / (T * T) + cV))
    by (apply Rmult_le_compat_l; lra).
  lra.
Qed.

(* --- (3) El limite: la condicion small-gain converge al criterio de valor --- *)
Theorem sg_limit_is_value_criterion (T : R) (HT : 0 < T) :
  sg_holds T -> value_channel_ok.
Proof.
  unfold sg_holds, Ltot, value_channel_ok. intro H.
  assert (HTT : 0 < T * T) by (apply Rmult_lt_0_compat; lra).
  assert (Hroute : 0 <= K / (T * T)).
  { unfold Rdiv. apply Rmult_le_pos; [lra|].
    left. apply Rinv_0_lt_compat. exact HTT. }
  assert (Hmono : eta * cV <= eta * (K / (T * T) + cV))
    by (apply Rmult_le_compat_l; lra).
  lra.
Qed.

(* --- CARACTERIZACION: el criterio del canal de valor es EXACTAMENTE la
   condicion de no vacuidad de la region small-gain. Necesario (3) y,
   a temperatura suficiente, suficiente (1). --- *)
Theorem value_channel_iff_smallgain_reachable :
  value_channel_ok <-> (exists T : R, 0 < T /\ sg_holds T).
Proof.
  split.
  - intro Hv. destruct (smallgain_at_high_T Hv) as [T0 [HT0 Hall]].
    exists (T0 + 1). split; [lra | apply Hall; lra].
  - intros [T [HT Hsg]]. exact (sg_limit_is_value_criterion T HT Hsg).
Qed.

End HighTemperature.
