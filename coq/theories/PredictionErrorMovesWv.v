(**********************************************************************)
(* QUE OBJETIVO MUEVE Wv, Y HACIA DONDE                               *)
(*                                                                    *)
(* SlowFlowCannotLearnStability.v dejo la pregunta con nombre: la     *)
(* estabilidad del juego acoplado depende de Wv, y la Observacion 5   *)
(* prueba que la energia libre no lo mueve. La propia Observacion 5   *)
(* nombra el candidato y lo deja declarado: "Mover Wv exige otro      *)
(* objetivo (p. ej. un error de prediccion completo)". Este archivo   *)
(* lo instancia y calcula la direccion.                               *)
(*                                                                    *)
(* LO QUE VUELVE FACIL EL CALCULO                                     *)
(*                                                                    *)
(* La conducta es LINEAL en Wv:                                       *)
(*     b = sum_i w_i V_i = sum_i w_i Wv e_i = Wv * ebar,              *)
(* con ebar := sum_i w_i e_i la region promedio ponderada. Y ebar NO  *)
(* depende de Wv -- eso es exactamente el contenido de la             *)
(* Observacion 5: Z no contiene Wv, luego los pesos w tampoco. De     *)
(* modo que el error de prediccion es EXACTAMENTE cuadratico en Wv,   *)
(* y todo el descenso es lineal-cuadratico resoluble en forma         *)
(* cerrada. No hace falta ninguna teoria de convergencia.             *)
(*                                                                    *)
(* Nota de metodo: el gradiente no se obtiene con maquinaria de       *)
(* derivadas sino con una EXPANSION EXACTA                            *)
(*   L(Wv+h) - L(Wv) = h*grad(Wv) + (1/2) h^2 ebar^2,                 *)
(* que `ring` cierra. Para un cuadratico la expansion finita es mas   *)
(* fuerte que el limite y evita toda la familia de errores de         *)
(* derivable_pt_lim.                                                  *)
(*                                                                    *)
(* LA RESPUESTA                                                       *)
(*                                                                    *)
(* 1. El gradiente NO es cero (gradL_nonzero_iff): se anula si y solo *)
(*    si la conducta ya reproduce el objetivo. Contraste exacto con   *)
(*    la Observacion 5, donde era identicamente cero.                 *)
(*                                                                    *)
(* 2. La direccion: el paso es AFIN (step_affine),                    *)
(*      Wv' = (1 - etas*ebar^2) Wv + etas*y*ebar,                     *)
(*    con punto fijo Wstar = y/ebar -- el unico Wv que reproduce      *)
(*    exactamente el objetivo (Wstar_reproduces_target) -- y con      *)
(*    contraccion EXACTA de razon 1 - etas*ebar^2 hacia el            *)
(*    (step_contracts_exactly), bajo etas*ebar^2 < 2.                 *)
(*                                                                    *)
(* 3. ¿Llega a la region estable? learned_stability_iff: el Wv        *)
(*    aprendido cumple el criterio del canal de valor SI Y SOLO SI    *)
(*      |1 - lambda'| + eta * |y|/|ebar| < 1.                         *)
(*                                                                    *)
(* LECTURA. Aprender a predecir SI mueve la estabilidad, a diferencia *)
(* de aprender a reducir sorpresa. Pero no la garantiza: la lleva al  *)
(* valor que reproduce el objetivo, y ese valor es estable solo si el *)
(* OBJETIVO ES CHICO frente a la escala del entorno que se lee. Un    *)
(* jugador que persigue una meta grande respecto de su senal          *)
(* ambiental aprende un Wv grande y se desestabiliza. En el caso      *)
(* limite y = 0 -predecir "no moverse"- el Wv aprendido es 0 y la     *)
(* estabilidad se alcanza siempre (null_target_always_stable), y      *)
(* ademas cada paso ya encoge |Wv| (null_target_shrinks).             *)
(*                                                                    *)
(* ALCANCE HONESTO                                                    *)
(*                                                                    *)
(* - Escalar, como toda la cadena.                                    *)
(* - El objetivo y y la region promedio ebar se toman FIJOS durante   *)
(*   el descenso en Wv. En el juego real ambos se mueven, porque los  *)
(*   pesos dependen de Wq, Wk, que el flujo lento si reescribe. Lo    *)
(*   probado es el analisis de la direccion de Wv a entorno congelado,*)
(*   no la dinamica conjunta.                                         *)
(* - El error de prediccion completo se DECLARA aqui en su forma      *)
(*   estandar (1/2)(b - y)^2; el paper lo nombra sin escribirlo.      *)
(* - Hereda el alcance del criterio del canal de valor: regimen de    *)
(*   pesos uniformes, teachers congelados.                            *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)
Require Import Libertad.ValueChannelCriterion.
Require Import Reals Lra.
Require Import Libertad.LyapunovGlobalStability.
Open Scope R_scope.

Section ErrorDePrediccion.

Variables eb y etas : R.       (* eb = region promedio ponderada; y = objetivo *)
Hypothesis Hebnz : eb <> 0.
Hypothesis Hetas : 0 < etas.

(* La conducta es LINEAL en Wv: b = Wv * eb, y eb NO depende de Wv
   (es el contenido de la Observacion 5: Z no contiene Wv).        *)
Definition beh (Wv : R) : R := Wv * eb.

(* Error de prediccion completo, el objetivo que la Observacion 5
   declara pendiente. Es EXACTAMENTE cuadratico en Wv.             *)
Definition Lpred (Wv : R) : R := / 2 * (beh Wv - y) * (beh Wv - y).

Definition gradL (Wv : R) : R := (beh Wv - y) * eb.

(* El gradiente, caracterizado por una expansion EXACTA: para un
   cuadratico no hace falta ningun limite.                          *)
Theorem pred_error_exact_expansion (Wv h : R) :
  Lpred (Wv + h) - Lpred Wv = h * gradL Wv + / 2 * (h * h) * (eb * eb).
Proof. unfold Lpred, gradL, beh. field. Qed.

(* A diferencia de la energia libre, este gradiente NO es cero *)
Theorem gradL_nonzero_iff (Wv : R) : gradL Wv <> 0 <-> beh Wv <> y.
Proof.
  unfold gradL. split.
  - intros H Hc. apply H. rewrite Hc. ring.
  - intros H Hc. apply H.
    destruct (Rmult_integral _ _ Hc) as [H1 | H1]; [lra | contradiction].
Qed.

(* Un paso de descenso *)
Definition stepWv (Wv : R) : R := Wv - etas * gradL Wv.

Theorem step_affine (Wv : R) :
  stepWv Wv = (1 - etas * (eb * eb)) * Wv + etas * y * eb.
Proof. unfold stepWv, gradL, beh. ring. Qed.

(* El punto fijo es y/eb: el Wv que reproduce exactamente el objetivo *)
Definition Wstar : R := y / eb.

Theorem Wstar_is_fixed : stepWv Wstar = Wstar.
Proof. unfold stepWv, gradL, beh, Wstar. field. exact Hebnz. Qed.

Theorem Wstar_reproduces_target : beh Wstar = y.
Proof. unfold beh, Wstar. field. exact Hebnz. Qed.

(* Contraccion exacta hacia Wstar, con razon 1 - etas*eb^2 *)
Theorem step_contracts_exactly (Wv : R) :
  stepWv Wv - Wstar = (1 - etas * (eb * eb)) * (Wv - Wstar).
Proof. unfold stepWv, gradL, beh, Wstar. field. exact Hebnz. Qed.

Theorem step_size_condition (H : etas * (eb * eb) < 2) :
  Rabs (1 - etas * (eb * eb)) < 1.
Proof.
  assert (0 < eb * eb).
  { destruct (Rtotal_order eb 0) as [H1 | [H1 | H1]];
    [nra | contradiction | nra]. }
  assert (0 < etas * (eb * eb)) by (apply Rmult_lt_0_compat; lra).
  apply Rabs_def1; lra.
Qed.

(* --- OBJETIVO NULO: el error de prediccion ENCOGE Wv --- *)
Theorem null_target_shrinks (Wv : R) (Hy : y = 0) (Hnz : Wv <> 0)
  (Hstep : etas * (eb * eb) < 2) :
  Rabs (stepWv Wv) < Rabs Wv.
Proof.
  assert (Hs : stepWv Wv = (1 - etas * (eb * eb)) * Wv).
  { rewrite step_affine. rewrite Hy. ring. }
  rewrite Hs, Rabs_mult.
  assert (Hr : Rabs (1 - etas * (eb * eb)) < 1) by (apply step_size_condition; exact Hstep).
  assert (0 < Rabs Wv) by (apply Rabs_pos_lt; exact Hnz).
  nra.
Qed.

End ErrorDePrediccion.

(* ================================================================== *)
(*  APRENDER A PREDECIR, ¿LLEVA A LA REGION ESTABLE?                  *)
(*  El limite del descenso es Wstar = y/eb. Se pregunta si ESE Wv     *)
(*  cumple el criterio del canal de valor.                            *)
(* ================================================================== *)
Section AlcanzaLaEstabilidad.

Variables eb y : R.
Hypothesis Hebnz : eb <> 0.
Variables lam eta : R.

Lemma Rabs_Wstar : Rabs (Wstar eb y) = Rabs y / Rabs eb.
Proof.
  unfold Wstar, Rdiv. rewrite Rabs_mult.
  rewrite (Rabs_Rinv eb Hebnz). reflexivity.
Qed.

(* Criterio explicito: la region estable se alcanza aprendiendo SSI
   el objetivo es chico frente a la escala del entorno.              *)
Theorem learned_stability_iff :
  value_channel_ok lam eta (Rabs (Wstar eb y))
  <-> Rabs (1 - lam) + eta * (Rabs y / Rabs eb) < 1.
Proof.
  unfold value_channel_ok. rewrite Rabs_Wstar. reflexivity.
Qed.

(* Objetivo nulo: el limite es Wv = 0 y el criterio se reduce a
   la condicion sobre lambda' sola. Predecir "no moverse" SIEMPRE
   estabiliza (mientras lambda' este en su rango convexo).           *)
Theorem null_target_always_stable (Hy : y = 0) (Hlam : Rabs (1 - lam) < 1) :
  value_channel_ok lam eta (Rabs (Wstar eb y)).
Proof.
  unfold value_channel_ok. rewrite Rabs_Wstar, Hy, Rabs_R0.
  unfold Rdiv. rewrite Rmult_0_l, Rmult_0_r. lra.
Qed.

End AlcanzaLaEstabilidad.
