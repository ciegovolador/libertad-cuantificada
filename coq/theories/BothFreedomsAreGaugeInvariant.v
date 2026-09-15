(**********************************************************************)
(* EL TEST DE GAUGE APLICADO AL NUCLEO: LAS DOS LIBERTADES            *)
(*                                                                    *)
(* POR QUE ESTA PREGUNTA. Los archivos de gauge de hoy mostraron que   *)
(* la particion potencial/rotacional y todo el eje de magnitud del     *)
(* arco de contencion dependen de las unidades. Queda la pregunta que  *)
(* de verdad importa y que no se habia hecho: LAS DOS LIBERTADES       *)
(* MISMAS -- que son el nucleo del paper -- resisten el test?          *)
(*                                                                    *)
(* LA RESPUESTA: SI, Y POR UNA RAZON PRECISA QUE VALE LA PENA DECIR.   *)
(*                                                                    *)
(* (1) LIBERTAD-DE-CONTINUACION. Es |lambda|, rho(J), Lambda -- todos  *)
(* invariantes de similaridad, luego de gauge, y ademas ADIMENSIONALES *)
(* (razones de una magnitud consigo misma un paso despues). El umbral  *)
(* |lambda| = 1 no puede moverse cambiando unidades. Nada que probar   *)
(* aca que no este ya en los archivos de holonomia: los autovalores    *)
(* son la clase de conjugacion, y el gauge es una conjugacion.         *)
(*                                                                    *)
(* (2) LIBERTAD-DE-META. Aca si hay algo que decir, porque             *)
(* gamma = u'(v) es una RAZON ENTRE DOS COSAS DISTINTAS: la respuesta  *)
(* del entorno y el esfuerzo propio. Si se miden en unidades           *)
(* independientes -- u en unidades alpha, v en unidades beta -- la     *)
(* derivada se reescala:                                              *)
(*                                                                    *)
(*     gamma  -->  (beta / alpha) * gamma                              *)
(*                                                                    *)
(* y entonces el umbral gamma = 1 seria ARBITRARIO. Peor:              *)
(* `freedom_sign_can_flip_without_commensurability` exhibe un juego    *)
(* con gamma = 1/2 -- LIBRE -- que en otras unidades tiene gamma = 2   *)
(* -- CAUTIVO. Sin conmensurabilidad, "soy libre" no seria un hecho.   *)
(*                                                                    *)
(* LO QUE LO SALVA, Y ES UNA DECISION DE MODELADO QUE YA ESTABA:       *)
(* la Definicion 4 pone la brecha en s' = u - v. Una RESTA solo se     *)
(* puede escribir si los dos terminos estan en las MISMAS unidades.    *)
(* Esa resta -- que parecia notacion -- es lo que fuerza alpha = beta  *)
(* y con ello vuelve gamma invariante y el umbral gamma = 1            *)
(* significativo. `subtraction_forces_commensurability`.               *)
(*                                                                    *)
(*   > El "uno" de las dos libertades no es una convencion de escala.  *)
(*   > Es libre de unidades, y en la libertad-de-meta lo es GRACIAS a  *)
(*   > que el modelo resta u y v en vez de compararlos sueltos.        *)
(*                                                                    *)
(* Y ESO CIERRA EL ARCO ENTERO DE HOY, porque explica la asimetria     *)
(* que se venia encontrando sin nombre:                                *)
(*   - las DOS LIBERTADES son invariantes (esta probado aca);          *)
(*   - el EJE DE SIGNO es invariante (holonomia de 2-ciclo);           *)
(*   - el EJE DE MAGNITUD no lo es -- y la razon es exactamente que    *)
(*     ahi NO hay ninguna resta que fuerce conmensurabilidad entre las *)
(*     coordenadas de los distintos jugadores. La conflacion           *)
(*     desplazamiento/costo de sources/que-cuenta-la-coordenada-del-   *)
(*     entorno-2026-09-04.md es ese hueco, visto de frente.            *)
(*                                                                    *)
(* ALCANCE HONESTO:                                                    *)
(*  - Es el caso escalar de la Definicion 4, que es donde vive         *)
(*    gamma = u'(v). El caso vectorial no forma un gamma escalar (la   *)
(*    Proposicion 5 se queda en el Jacobiano y no elige norma), asi    *)
(*    que no hay nada que testear ahi -- y eso ya esta dicho en el     *)
(*    propio enunciado de la Proposicion 5.                            *)
(*  - Se modela el reescalado de unidades como un factor multiplicativo*)
(*    en cada eje, que es lo que un cambio de unidades es. No se       *)
(*    tratan reparametrizaciones no lineales.                          *)
(*  - (1) no se re-mecaniza: es invariancia de autovalores bajo        *)
(*    conjugacion, ya cubierta por los archivos de holonomia.          *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

(* Cambio de unidades: la respuesta u en unidades alpha, el esfuerzo v en
   unidades beta. La pendiente gamma = du/dv se reescala por beta/alpha. *)
Definition gamma_rescaled (alpha beta gamma : R) : R := (beta / alpha) * gamma.

Section Commensurability.

Variables alpha beta : R.
Hypothesis Ha : alpha <> 0.
Hypothesis Hb : beta <> 0.

(* gamma es invariante bajo TODO juego si y solo si las dos unidades son
   la misma -- que es lo que la resta u - v obliga. *)
Theorem gamma_invariant_iff_commensurable :
  (forall g : R, gamma_rescaled alpha beta g = g) <-> alpha = beta.
Proof.
  unfold gamma_rescaled. split.
  - intro H. specialize (H 1).
    apply (Rmult_eq_reg_r (/ alpha)); [| apply Rinv_neq_0_compat; exact Ha].
    field_simplify; try exact Ha. lra.
  - intro Heq. subst beta. intro g. field. exact Ha.
Qed.

(* La direccion que se usa: conmensurable ==> el umbral en 1 es un hecho. *)
Corollary threshold_one_is_gauge_invariant (g : R) :
  alpha = beta -> (gamma_rescaled alpha beta g < 1 <-> g < 1).
Proof.
  intro Heq. subst beta. unfold gamma_rescaled.
  replace (alpha / alpha) with 1 by (field; exact Ha).
  split; lra.
Qed.

End Commensurability.

(* SIN conmensurabilidad, "soy libre" no seria un hecho: el mismo juego,
   gamma = 1/2 (LIBRE, margen 1 - gamma > 0), leido en unidades donde
   beta/alpha = 4 da gamma = 2 (CAUTIVO, margen negativo). El signo de la
   libertad-de-meta se da vuelta con la vara. *)
Theorem freedom_sign_can_flip_without_commensurability :
  exists alpha beta g : R,
    alpha <> 0 /\ beta <> 0 /\
    g < 1 /\ 1 < gamma_rescaled alpha beta g.
Proof.
  exists 1, 4, (1 / 2). unfold gamma_rescaled.
  repeat split; lra.
Qed.

(* LO QUE LA SALVA. La Definicion 4 pone la brecha en s' = u - v, y una
   resta solo esta definida si los dos terminos comparten unidades: si
   u se mide en alpha y v en beta, la resta reescalada coincide con la
   original para TODO par (u,v) exactamente cuando alpha = beta. *)
Theorem subtraction_forces_commensurability (alpha beta : R)
  (Ha : alpha <> 0) (Hb : beta <> 0) :
  (forall u v : R, alpha * u - beta * v = alpha * (u - v)) <-> alpha = beta.
Proof.
  split.
  - intro H. specialize (H 0 1). lra.
  - intro Heq. subst beta. intros u v. ring.
Qed.
