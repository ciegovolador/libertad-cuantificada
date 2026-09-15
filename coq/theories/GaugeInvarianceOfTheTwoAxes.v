(**********************************************************************)
(* LA DECISION PENDIENTE ERA UNA ELECCION DE GAUGE                    *)
(*                                                                    *)
(* EL PROBLEMA. El arco de contencion (2026-09-04) dejo una decision   *)
(* declarada abierta y marcada "del autor, no derivable": que cuenta   *)
(* la coordenada escalar del entorno. Con s' = u - v el mismo numero   *)
(* v es DESPLAZAMIENTO y COSTO a la vez; se separan cuando un jugador  *)
(* es multi-region. De esa eleccion cuelga el eje de MAGNITUD entero   *)
(* (techos, contained_is_the_min, la fraccion (R-1)/(R+1)) y NO cuelga *)
(* el eje de SIGNO.                                                    *)
(*                                                                    *)
(* ESTE ARCHIVO DICE POR QUE, Y CIERRA LA PREGUNTA.                    *)
(* Elegir "que cuenta una unidad de esfuerzo" para cada jugador es,    *)
(* exactamente, elegir la escala de su coordenada. Sobre el Jacobiano  *)
(* del par eso es una SIMILARIDAD DIAGONAL M -> D M D^{-1}, o sea      *)
(*                                                                    *)
(*     a -> a,   d -> d,   b -> t*b,   c -> c/t     (t := d1/d2 <> 0)  *)
(*                                                                    *)
(* y entonces la pregunta "que cuenta v" NO es una laguna de modelado  *)
(* que se pueda cerrar pensando mas: es una libertad de GAUGE. Lo      *)
(* unico que se puede hacer es (i) fijarla con un criterio externo     *)
(* --que es exactamente la lectura empirica alpha de                   *)
(* sources/que-cuenta-la-coordenada-del-entorno-2026-09-04.md-- o      *)
(* (ii) enunciar solo lo que es invariante. Este archivo separa las    *)
(* dos listas de una vez.                                             *)
(*                                                                    *)
(* INVARIANTE (no necesita la decision -- es fisica del par):          *)
(*   - la diagonal a, d                    `diagonal_is_gauge_invariant`  *)
(*   - el producto cruzado b*c             `cross_product_is_gauge_invariant` *)
(*   - el discriminante (a-d)^2 + 4bc      `discriminant_is_gauge_invariant`  *)
(*   - luego el EJE DE SIGNO (bc < 0) y el criterio de rotacion        *)
(*     entero                              `sign_axis_is_gauge_invariant`    *)
(*   - luego tambien la asimetria diagonal |a - d|                     *)
(*                                                                    *)
(* NO INVARIANTE (es donde vive la decision -- son unidades):          *)
(*   - la comparacion |b| vs |c|, o sea "quien contiene a quien"       *)
(*     `magnitude_asymmetry_is_gauge_dependent` exhibe un testigo      *)
(*     EXPLICITO donde la desigualdad SE DA VUELTA cambiando de gauge; *)
(*   - y `magnitude_symmetry_is_gauge_dependent`: un par con |b|=|c|   *)
(*     (simetrico en magnitud) se vuelve asimetrico en otro gauge.     *)
(*                                                                    *)
(* CONSECUENCIA, dicha sin suavizar: "quien esta mas contenido" NO es  *)
(* un hecho del par mientras no se fije la unidad de esfuerzo de cada  *)
(* jugador. El eje de signo si lo es, sin fijar nada. Eso explica, y   *)
(* al nivel correcto, la observacion de NUCLEO.md §15 (4quater) de que *)
(* los dos ejes son de "tipo matematico distinto" -- orden vs metrico: *)
(* el de orden es el invariante de gauge, el metrico es el que se      *)
(* mueve con la eleccion de unidades.                                  *)
(*                                                                    *)
(* ALCANCE HONESTO:                                                    *)
(*  - Es el 2x2, que es donde el arco vive (dos jugadores, una         *)
(*    coordenada cada uno). El caso general pide la clase de           *)
(*    similaridades diagonales en dimension n, no intentado aca.       *)
(*  - "Gauge" aca significa reescalado DIAGONAL (una unidad por        *)
(*    jugador). No se afirma nada sobre cambios de base generales, que *)
(*    mezclarian los jugadores y no serian un cambio de unidades.      *)
(*  - No decide la pregunta: prueba que no es decidible desde adentro, *)
(*    que es cosa distinta y mas util.                                 *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

(* El cambio de unidades: t := d1/d2, la razon entre la unidad de esfuerzo
   del jugador 1 y la del jugador 2. t <> 0 porque una unidad no es nula. *)
Section Gauge.

Variables a d b c t : R.
Hypothesis Ht : t <> 0.

Definition b_gauged : R := t * b.
Definition c_gauged : R := c / t.

(* ---------------- LO INVARIANTE ---------------- *)

Lemma cross_product_is_gauge_invariant : b_gauged * c_gauged = b * c.
Proof. unfold b_gauged, c_gauged. field. exact Ht. Qed.

(* La diagonal ni se toca: una similaridad diagonal no la mueve. *)
Lemma diagonal_is_gauge_invariant : (a - d) = (a - d).
Proof. reflexivity. Qed.

Lemma discriminant_is_gauge_invariant :
  (a - d) * (a - d) + 4 * (b_gauged * c_gauged)
  = (a - d) * (a - d) + 4 * (b * c).
Proof. rewrite cross_product_is_gauge_invariant. reflexivity. Qed.

(* EL EJE DE SIGNO ES INVARIANTE DE GAUGE. La condicion que la rotacion
   requiere -- entradas fuera de diagonal de signo opuesto -- vale en un
   gauge si y solo si vale en todos. No necesita la decision pendiente. *)
Theorem sign_axis_is_gauge_invariant :
  (b_gauged * c_gauged < 0) <-> (b * c < 0).
Proof. rewrite cross_product_is_gauge_invariant. reflexivity. Qed.

End Gauge.

(* ---------------- LO QUE NO ES INVARIANTE ---------------- *)

(* LA COMPARACION DE MAGNITUDES SE DA VUELTA. Testigo explicito:
   con b = 1, c = 4 se tiene |b| < |c|; en el gauge t = 3 queda
   |t*b| = 3 y |c/t| = 4/3, o sea |b'| > |c'|. La misma pareja, la
   conclusion opuesta sobre quien contiene a quien. *)
Theorem magnitude_asymmetry_is_gauge_dependent :
  exists b c t : R,
    t <> 0 /\ Rabs b < Rabs c /\ Rabs (t * b) > Rabs (c / t).
Proof.
  exists 1, 4, 3.
  split; [lra | split].
  - rewrite (Rabs_pos_eq 1) by lra. rewrite (Rabs_pos_eq 4) by lra. lra.
  - replace (3 * 1) with 3 by ring.
    rewrite (Rabs_pos_eq 3) by lra.
    rewrite (Rabs_pos_eq (4 / 3)) by lra.
    lra.
Qed.

(* Y al reves: un par SIMETRICO en magnitud (|b| = |c|, "nadie contiene a
   nadie") se vuelve asimetrico con solo cambiar de unidades. La simetria
   de magnitud tampoco es un hecho del par. *)
Theorem magnitude_symmetry_is_gauge_dependent :
  exists b c t : R,
    t <> 0 /\ Rabs b = Rabs c /\ Rabs (t * b) <> Rabs (c / t).
Proof.
  exists 1, 1, 2.
  split; [lra | split].
  - reflexivity.
  - replace (2 * 1) with 2 by ring.
    rewrite (Rabs_pos_eq 2) by lra.
    rewrite (Rabs_pos_eq (1 / 2)) by lra.
    lra.
Qed.

(* La sintesis, en un enunciado: hay una cantidad del par que sobrevive a
   cualquier eleccion de unidades (el producto cruzado, y con el todo el
   eje de signo) y otra que no (la comparacion de magnitudes, y con ella
   la contencion). Por eso una se puede enunciar sin decidir nada y la
   otra no. *)
Theorem the_two_axes_split_by_gauge :
  (forall b c t : R, t <> 0 -> (t * b) * (c / t) = b * c)
  /\ (exists b c t : R, t <> 0 /\ Rabs b < Rabs c /\ Rabs (t * b) > Rabs (c / t)).
Proof.
  split.
  - intros b c t Ht. field. exact Ht.
  - apply magnitude_asymmetry_is_gauge_dependent.
Qed.
