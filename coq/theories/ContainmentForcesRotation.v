(**********************************************************************)
(* LA CONTENCION FUERZA ANTISIMETRIA                                   *)
(*                                                                    *)
(* SeparabilityFromCubeKeys.v identifico el acoplamiento con el        *)
(* termino FUERA DE LA DIAGONAL del transporte. ContainmentAsymmetry.v *)
(* derivo que las dos ganancias cruzadas tienen magnitudes DISTINTAS:  *)
(* |Wv| la del contenedor sobre el contenido, |Wv|/R la del contenido  *)
(* sobre el contenedor. Poniendo las dos cosas juntas sale algo que no *)
(* estaba pedido y que toca la otra linea grande del proyecto.         *)
(*                                                                    *)
(* Si las magnitudes son distintas, los dos coeficientes no pueden ser *)
(* iguales, luego la parte ANTISIMETRICA del bloque fuera de diagonal  *)
(* es NO NULA. Y eso vale sin suponer ningun signo — es lo unico que   *)
(* hace falta (`distinct_magnitudes_force_antisymmetry`).              *)
(*                                                                    *)
(*   R > 1  ==>  antisimetria distinta de cero                         *)
(*   R = 1  ==>  puede anularse (acoplamiento puramente simetrico)     *)
(*                                                                    *)
(* En el vocabulario J = S + A de BendixsonGeneralDim.v, A es la parte *)
(* antisimetrica. LECTURA (no probada aqui): el proyecto identifica esa*)
(* parte con el contenido ROTACIONAL, el regimen Reina Roja de         *)
(* RedQueenIndependence.v (RR2). Bajo esa identificacion —que se       *)
(* IMPORTA y no se re-verifica en este archivo— lo probado dice que    *)
(* una persona DENTRO de un entorno no puede tener un acoplamiento     *)
(* puramente de gradiente: la contencion fuerza componente rotacional. *)
(*                                                                    *)
(* Y la fraccion tiene forma cerrada. Bajo la hipotesis DECLARADA de   *)
(* que las dos cruzadas comparten signo (m21 = m12/R):                 *)
(*                                                                    *)
(*        antisimetrica / simetrica  =  (R - 1) / (R + 1)              *)
(*                                                                    *)
(* que vale CERO sin contencion (R=1), CRECE con R, y se queda         *)
(* SIEMPRE por debajo de 1: cuanto mas grande el entorno frente a la   *)
(* persona, mas peso antisimetrico, con la paridad como limite         *)
(* inalcanzado.                                                        *)
(*                                                                    *)
(* ALCANCE, sin suavizar: lo mecanizado es el hecho MATRICIAL sobre la *)
(* descomposicion simetrica/antisimetrica. La identificacion           *)
(* "antisimetrica = rotacion = Reina Roja" es vocabulario del proyecto *)
(* que este archivo NO re-verifica. Las magnitudes vienen del canal de *)
(* valor a pesos uniformes. La formula de la fraccion supone signo     *)
(* comun; sin esa hipotesis solo sobrevive —y sobrevive intacto— que   *)
(* la antisimetria es no nula.                                         *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.ContainmentAsymmetry.
Open Scope R_scope.

(* Descomposicion del bloque fuera de diagonal en parte simetrica y
   antisimetrica, el vocabulario J = S + A de BendixsonGeneralDim.v. *)
Definition sym_off (m12 m21 : R) : R := (m12 + m21) / 2.
Definition antisym_off (m12 m21 : R) : R := (m12 - m21) / 2.

(* --- ROBUSTO: no supone NINGUN signo, solo magnitudes --- *)
Theorem distinct_magnitudes_force_antisymmetry (m12 m21 : R) :
  Rabs m12 <> Rabs m21 -> antisym_off m12 m21 <> 0.
Proof.
  intros Hne Hz. unfold antisym_off in Hz.
  assert (Heq : m12 = m21) by lra.
  subst. apply Hne. reflexivity.
Qed.

(* La contencion DA magnitudes distintas: |Wv| contra |Wv|/R. *)
Theorem containment_gives_distinct_magnitudes (Wv Rr : R)
  (HW : Wv <> 0) (HR : 1 < Rr) :
  Rabs Wv <> Rabs Wv / Rr.
Proof.
  assert (HA : 0 < Rabs Wv) by (apply Rabs_pos_lt; exact HW).
  assert (HRp : 0 < Rr) by lra.
  assert (Hinv : / Rr < 1) by (rewrite <- Rinv_1; apply Rinv_lt_contravar; nra).
  assert (Hiv : 0 < / Rr) by (apply Rinv_0_lt_compat; exact HRp).
  assert (Hlt : Rabs Wv / Rr < Rabs Wv) by (unfold Rdiv; nra).
  lra.
Qed.

(* LA CONTENCION FUERZA ANTISIMETRIA NO NULA. *)
Corollary containment_forces_antisymmetry (Wv Rr m12 m21 : R)
  (HW : Wv <> 0) (HR : 1 < Rr)
  (H12 : Rabs m12 = Rabs Wv) (H21 : Rabs m21 = Rabs Wv / Rr) :
  antisym_off m12 m21 <> 0.
Proof.
  apply distinct_magnitudes_force_antisymmetry.
  rewrite H12, H21. apply containment_gives_distinct_magnitudes; assumption.
Qed.

(* SIN contencion (las dos ganancias iguales) la antisimetria PUEDE
   anularse: el acoplamiento puede ser puramente simetrico.          *)
Theorem no_containment_allows_zero_antisymmetry (w : R) :
  antisym_off w w = 0.
Proof. unfold antisym_off. lra. Qed.

(* Bajo la hipotesis DECLARADA de que las dos cruzadas tienen el mismo
   signo (m21 = m12/R), la fraccion antisimetrica/simetrica vale
   exactamente (R-1)/(R+1).  Escrito cruzado para no arrastrar
   condiciones de no-nulidad de denominadores.                       *)
Theorem rotational_fraction_same_sign (Wv Rr : R) (HR : 0 < Rr) :
  antisym_off Wv (Wv / Rr) * (Rr + 1) = sym_off Wv (Wv / Rr) * (Rr - 1).
Proof. unfold antisym_off, sym_off. field. lra. Qed.

(* Esa fraccion CRECE con R y se queda SIEMPRE por debajo de 1:
   cuanto mas grande el entorno frente a la persona, mas peso
   antisimetrico, con la paridad como limite inalcanzado.            *)
Theorem rotational_fraction_increasing (R1 R2 : R) (H1 : 0 < R1) (H2 : R1 < R2) :
  (R1 - 1) * (R2 + 1) < (R2 - 1) * (R1 + 1).
Proof. nra. Qed.

Theorem rotational_fraction_below_one (Rr : R) (HR : 0 < Rr) :
  (Rr - 1) * 1 < 1 * (Rr + 1).
Proof. lra. Qed.

(* R = 1 (sin contencion) da fraccion CERO: acoplamiento puramente
   simetrico, sin contenido antisimetrico.                           *)
Theorem no_containment_zero_fraction : (1 - 1) * 1 = 0 * (1 + 1).
Proof. ring. Qed.
