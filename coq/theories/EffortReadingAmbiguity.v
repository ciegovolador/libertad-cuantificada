(**********************************************************************)
(* QUE CUENTA LA COORDENADA DEL ENTORNO: LA AMBIGUEDAD, EXHIBIDA       *)
(*                                                                    *)
(* Siguiendo el hilo que dejo ValueChannelNormDependence.v. La         *)
(* pregunta "cual norma" se afila al mirarla de cerca: el mapa         *)
(* acoplado de CoupledSmallGain.v colapsa un entorno de R REGIONES en  *)
(* UNA coordenada escalar e, y nunca dice QUE cuenta esa coordenada.   *)
(*                                                                    *)
(* `same_event_two_constants` exhibe la ambiguedad en su forma mas     *)
(* cruda: para UN MISMO evento fisico —el entorno se desplaza          *)
(* coherentemente por d— las DOS igualdades valen a la vez,            *)
(*                                                                    *)
(*    |delta b| = |Wv| * |d|          (leyendo e = desplaz. COMUN)     *)
(*    |delta b| = |Wv|/R * |R*d|      (leyendo e = desplaz. TOTAL)     *)
(*                                                                    *)
(* con la MISMA conducta de los dos lados. `the_ambiguity_is_exactly_R'*)
(* mide la brecha: un factor R exacto. Y                              *)
(* `behaviour_is_reading_independent` deja claro que la conducta NO es *)
(* lo ambiguo — delta b = Wv*d y punto. Lo ambiguo es la VARA.        *)
(*                                                                    *)
(* NINGUN TEOREMA VA A RESOLVER ESTO. Lo resuelve una decision sobre   *)
(* que se cobra, y hay argumentos en las dos direcciones, los dos      *)
(* internos al proyecto:                                              *)
(*                                                                    *)
(*  (i) A FAVOR del maximo (por componente): `dinf` de                 *)
(*      CoupledSmallGain.v compara |p-p'| con |e-e'| via Rmax, o sea   *)
(*      exige que las dos coordenadas sean CONMENSURABLES. La persona  *)
(*      es una coordenada que se mueve d; la lectura "cada region se   *)
(*      mueve d" es la comparacion peso a peso. Todo el arco del techo *)
(*      y de la contencion supone esta.                                *)
(*                                                                    *)
(*  (ii) A FAVOR de L1 (total): el nucleo define L = 1 - gamma = dr/dv *)
(*      como "progreso neto POR UNIDAD DE ESFUERZO". Si v es esfuerzo  *)
(*      —lo que el jugador PAGA— entonces mover R regiones cuesta R    *)
(*      veces mover una, el denominador natural es el costo total, y   *)
(*      la asimetria de contencion DESAPARECE.                        *)
(*                                                                    *)
(* LA RAIZ, dicha derecho: el nucleo escalar CONFUNDE desplazamiento   *)
(* con costo, porque con s_punto = u - v el mismo numero v es las dos  *)
(* cosas. Se separan exactamente cuando un jugador es MULTI-REGION —   *)
(* que es justo el caso de la contencion. La ambiguedad no es un       *)
(* descuido de este arco: es una conflacion heredada del planteo       *)
(* escalar, que este arco es el primero en forzar a la superficie.     *)
(*                                                                    *)
(* Este archivo NO elige. Exhibe, mide la brecha, y nombra los dos     *)
(* argumentos para que la eleccion se haga a la vista.                 *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Libertad.ValueChannelCoherentLocal.
Require Import Reals Lra.
Require Import Libertad.ValueChannelNormDependence.
Open Scope R_scope.

(* EL MISMO EVENTO, DOS CONSTANTES.
   Un desplazamiento COHERENTE del entorno por d es UN solo evento
   fisico. Pero el mapa acoplado colapsa al entorno en UNA coordenada
   escalar e, y segun QUE cuente esa coordenada el mismo evento tiene
   "tamano" d o R*d — y por lo tanto la constante de Lipschitz sale
   |Wv| o |Wv|/R. Las dos igualdades son ciertas a la vez.          *)
Theorem same_event_two_constants (Wv : R) (n : nat) (e : nat -> R) (d : R) :
  Rabs (bunif Wv n (fun i => e i + d) - bunif Wv n e) = Rabs Wv * Rabs d
  /\ Rabs (bunif Wv n (fun i => e i + d) - bunif Wv n e)
     = Rabs Wv / Rreg n * Rabs (Rreg n * d).
Proof.
  assert (HR : 0 < Rreg n) by apply Rreg_pos.
  split; [apply value_gain_coherent_abs|].
  rewrite (value_gain_coherent_abs Wv n e d).
  rewrite Rabs_mult, (Rabs_right (Rreg n)) by lra.
  field. lra.
Qed.

(* La ambiguedad es EXACTAMENTE de un factor R, y no la resuelve
   ningun teorema: la resuelve una decision sobre que se cobra.    *)
Theorem the_ambiguity_is_exactly_R (Wv : R) (n : nat) (HW : Wv <> 0) :
  Rabs Wv / (Rabs Wv / Rreg n) = Rreg n.
Proof. apply containment_factor_is_the_norm_ratio; exact HW. Qed.

(* Y no es una duda sobre la conducta: la CONDUCTA no cambia.
   Cambia solo la vara. El desplazamiento de b es el mismo numero
   bajo las dos lecturas.                                          *)
Theorem behaviour_is_reading_independent (Wv : R) (n : nat) (e : nat -> R) (d : R) :
  bunif Wv n (fun i => e i + d) - bunif Wv n e = Wv * d.
Proof. apply value_gain_coherent. Qed.
