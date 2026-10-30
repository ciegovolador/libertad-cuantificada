(**********************************************************************)
(* EL JUEGO LENTO NO PUEDE APRENDER A SER ESTABLE                     *)
(*                                                                    *)
(* Composicion de dos resultados que ya existian y que nadie habia    *)
(* puesto uno al lado del otro:                                       *)
(*                                                                    *)
(*  (1) Criterio del canal de valor (ValueChannelCriterion.v +        *)
(*      ValueChannelCoherentLocal.v): la region small-gain del mapa   *)
(*      acoplado es no vacia si y solo si                             *)
(*          |1 - lambda'| + eta * |Wv| < 1.                           *)
(*      O sea: la estabilidad del juego rapido depende de Wv.         *)
(*                                                                    *)
(*  (2) Observacion 5 del paper, PROBADA (Apendice G.7): Z no         *)
(*      contiene Wv, luego grad_{Wv} F = 0 y el flujo lento deja Wv   *)
(*      INTACTO. La sorpresa reescribe como el jugador consulta y     *)
(*      gatea (Wq, Wk), no lo que devuelve (Wv).                      *)
(*                                                                    *)
(* Juntas dan algo fuerte: el unico parametro que decide si el juego  *)
(* acoplado se estabiliza es EXACTAMENTE el unico que el aprendizaje  *)
(* no puede tocar.                                                    *)
(*                                                                    *)
(* estabilidad_invariante_bajo_flujo_lento: para todo n, la regla     *)
(* despues de n pasos lentos cumple el criterio si y solo si lo       *)
(* cumplia al empezar. Y los dos corolarios en cada direccion:        *)
(* no_puede_aprender_estabilidad / no_puede_perder_estabilidad.       *)
(*                                                                    *)
(* estable_solo_depende_de_Wv: dos reglas con el mismo paso de valor  *)
(* son indistinguibles para el criterio, por distintos que sean sus   *)
(* Wq y Wk. El flujo lento se mueve dentro de una rebanada Wv=const,  *)
(* y esa rebanada esta entera dentro o entera fuera de la region.     *)
(*                                                                    *)
(* LECTURA. Un jugador puede aprender QUE mirar; no puede aprender    *)
(* CUANTO lo que ve lo mueve. La estabilidad de la relacion queda     *)
(* fijada en la inicializacion, y ninguna cantidad de reescritura de  *)
(* reglas la cambia. Para la estabilidad rapida esto dice donde NO buscar: el Theta_0  *)
(* que la estabilidad rapida postula no se alcanza aprendiendo.                        *)
(*                                                                    *)
(* Cambiar Wv exige otro objetivo -la propia Observacion 5 lo dice:   *)
(* "Mover Wv exige otro objetivo (p. ej. un error de prediccion       *)
(* completo); queda declarado"-. Ahora se sabe que ese cambio de      *)
(* objetivo no es un refinamiento opcional del modelo sino la unica   *)
(* via por la que el aprendizaje podria alterar la estabilidad.       *)
(*                                                                    *)
(* ALCANCE HONESTO                                                    *)
(*                                                                    *)
(* - Theta y slow son ABSTRACTOS, y la Observacion 5 entra como       *)
(*   HIPOTESIS (Wv (slow th) = Wv th). No se re-demuestra aqui: se    *)
(*   demuestra en G.7. Lo que este archivo aporta es la COMPOSICION,  *)
(*   no ninguna de las dos mitades.                                   *)
(* - El criterio usado es el del regimen de pesos uniformes con       *)
(*   perturbacion coherente, donde |Wv| es la constante optima; fuera *)
(*   de ese regimen hay que sumar el termino de enrutamiento K/T^2,   *)
(*   que SI depende de Wq, Wk y T -y por lo tanto SI se mueve con el  *)
(*   flujo lento-. La invariancia probada aqui es exacta para el      *)
(*   criterio de canal de valor, y aproximada para T finita.          *)
(*   Ese matiz importa y no debe omitirse al citar.                   *)
(* - Escalar, teachers congelados: hereda el alcance de la cadena.    *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)
Require Import Reals Lra.
Require Import Libertad.SelfDistillationSpectrum.
Open Scope R_scope.

Section FlujoLentoNoMueveEstabilidad.

(* Theta abstracto: el espacio de reglas (Wq, Wk, Wv) de la Definicion 7 *)
Variable Theta : Type.
Variable Wv : Theta -> R.          (* la componente de paso de valor *)
Variable slow : Theta -> Theta.    (* un paso del juego lento *)

(* HIPOTESIS = Observacion 5, que el paper prueba (Apendice G.7):
   el flujo lento deja Wv intacto, porque Z no contiene Wv y por lo
   tanto grad_{Wv} F = 0. *)
Hypothesis Obs5_Wv_invariante : forall th, Wv (slow th) = Wv th.

Variables lam eta : R.

(* El criterio del canal de valor, como predicado sobre la regla *)
Definition estable (th : Theta) : Prop :=
  Rabs (1 - lam) + eta * Rabs (Wv th) < 1.

Fixpoint slowIter (n : nat) (th : Theta) : Theta :=
  match n with O => th | S k => slow (slowIter k th) end.

Lemma Wv_invariante_iter (n : nat) (th : Theta) :
  Wv (slowIter n th) = Wv th.
Proof.
  induction n as [|k IH]; simpl; [reflexivity |].
  rewrite Obs5_Wv_invariante. exact IH.
Qed.

(* ================================================================== *)
(*  EL JUEGO LENTO NO PUEDE APRENDER A SER ESTABLE                    *)
(*  Ni dejar de serlo. La estabilidad queda fijada en la inicializacion*)
(* ================================================================== *)
Theorem estabilidad_invariante_bajo_flujo_lento (n : nat) (th : Theta) :
  estable (slowIter n th) <-> estable th.
Proof.
  unfold estable. rewrite Wv_invariante_iter. reflexivity.
Qed.

(* Corolario en las dos direcciones, dicho sin cuantificadores ocultos *)
Corollary no_puede_aprender_estabilidad (n : nat) (th : Theta) :
  ~ estable th -> ~ estable (slowIter n th).
Proof.
  intros H Hc. apply H. apply (estabilidad_invariante_bajo_flujo_lento n th). exact Hc.
Qed.

Corollary no_puede_perder_estabilidad (n : nat) (th : Theta) :
  estable th -> estable (slowIter n th).
Proof.
  intro H. apply (estabilidad_invariante_bajo_flujo_lento n th). exact H.
Qed.

(* La estabilidad solo depende de la rebanada Wv = const: dos reglas
   con el mismo paso de valor son indistinguibles para el criterio,
   por distintos que sean sus Wq, Wk. *)
Theorem estable_solo_depende_de_Wv (th1 th2 : Theta) :
  Wv th1 = Wv th2 -> (estable th1 <-> estable th2).
Proof.
  intro H. unfold estable. rewrite H. reflexivity.
Qed.

End FlujoLentoNoMueveEstabilidad.
