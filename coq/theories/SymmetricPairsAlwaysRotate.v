(**********************************************************************)
(* LOS PARES SIMETRICOS SIEMPRE ROTAN — la saturacion NO frena sola    *)
(*                                                                    *)
(* Chequeo de vacuidad sobre el resultado de la ronda anterior.       *)
(* SaturationKillsRotation.v pide 4*gP*gE <= (a-d)^2, o sea que la     *)
(* SEPARACION DIAGONAL sea suficientemente grande. Faltaba preguntar   *)
(* cuando esa hipotesis se puede cumplir.                              *)
(*                                                                    *)
(* Con jugadores SIMETRICOS —misma lambda y mismo canal propio— se     *)
(* tiene a = d, la separacion diagonal es CERO, y la hipotesis de      *)
(* bloqueo pide que un producto de dos POSITIVOS sea <= 0:             *)
(* INSATISFACIBLE (`symmetric_diagonal_makes_blocking_unreachable`).   *)
(*                                                                    *)
(* Y el complemento positivo, que es el resultado de verdad:           *)
(* `symmetric_opposite_signs_always_rotate` — con separacion diagonal  *)
(* nula, signos opuestos SIEMPRE rotan, por mucha que sea la           *)
(* saturacion. La persecucion sobrevive a cualquier compromiso si los  *)
(* dos jugadores son iguales.                                         *)
(*                                                                    *)
(* `blocking_needs_diagonal_gap` lo dice al reves y es la forma util:  *)
(* para que la saturacion frene, hace falta a =/= d. LA ASIMETRIA      *)
(* ENTRE LOS JUGADORES ES NECESARIA.                                   *)
(*                                                                    *)
(* CORRECCION DE ALCANCE de SaturationKillsRotation.v: aquel resultado *)
(* es cierto pero NO es un freno universal. "La saturacion mata la     *)
(* rotacion" vale SOLO con asimetria diagonal suficiente; entre        *)
(* iguales no mata nada. La frase correcta lleva esa condicion.       *)
(*                                                                    *)
(* LECTURA: dos rivales PARECIDOS siguen persiguiendose por mucho que  *)
(* se comprometan; solo un par DESPAREJO puede congelarse. El          *)
(* compromiso traba a los distintos, no a los iguales.                 *)
(*                                                                    *)
(* ALCANCE: "simetrico" aqui es exactamente a = d en el Jacobiano —    *)
(* que sale de misma lambda y mismo canal propio, pero eso se afirma   *)
(* en prosa y no se deriva aca (seria cruzar a las definiciones del    *)
(* mapa acoplado). Lo mecanizado es el hecho sobre el discriminante.   *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.RotationRequiresOppositeSigns.
Require Import Libertad.SaturationKillsRotation.
Open Scope R_scope.

(* SaturationKillsRotation.v pide 4*gP*gE <= (a-d)^2, o sea que la
   SEPARACION DIAGONAL sea grande. ¿Que pasa si los dos jugadores son
   SIMETRICOS -- misma lambda y mismo canal propio? Entonces a = d y
   la separacion diagonal es CERO.                                   *)

(* Con a = d la hipotesis de bloqueo es INSATISFACIBLE: pide que un
   producto de dos positivos sea <= 0.                               *)
Theorem symmetric_diagonal_makes_blocking_unreachable (a gP gE : R)
  (HP : 0 < gP) (HE : 0 < gE) :
  ~ (4 * (gP * gE) <= (a - a) * (a - a)).
Proof.
  intro H.
  assert (Hz : (a - a) * (a - a) = 0) by ring.
  rewrite Hz in H. nra.
Qed.

(* Y el complemento POSITIVO: con separacion diagonal nula, signos
   opuestos SIEMPRE rotan -- por mucha que sea la saturacion.        *)
Theorem symmetric_opposite_signs_always_rotate (a b c : R) (Hbc : b * c < 0) :
  disc a b c a < 0.
Proof. unfold disc. nra. Qed.

(* La saturacion, entonces, NO es un freno universal: solo frena
   cuando hay ASIMETRIA diagonal suficiente. Cota explicita de cuanta
   hace falta.                                                       *)
Theorem blocking_needs_diagonal_gap (a d gP gE : R)
  (HP : 0 < gP) (HE : 0 < gE)
  (Hblock : 4 * (gP * gE) <= (a - d) * (a - d)) :
  a <> d.
Proof.
  intro Heq. subst d.
  apply (symmetric_diagonal_makes_blocking_unreachable a gP gE HP HE).
  exact Hblock.
Qed.
