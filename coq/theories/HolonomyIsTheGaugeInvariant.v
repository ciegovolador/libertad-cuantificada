(**********************************************************************)
(* LA CAUSA RAIZ: EL ACOPLAMIENTO ES UNA CONEXION, Y LO FISICO ES LA  *)
(* HOLONOMIA                                                          *)
(*                                                                    *)
(* DE DONDE VIENE. GaugeInvarianceOfTheTwoAxes.v probo, en 2x2, que   *)
(* elegir "que cuenta una unidad de esfuerzo" por jugador es elegir    *)
(* un gauge (similaridad diagonal), que el producto cruzado b*c es     *)
(* invariante y que la comparacion |b| vs |c| no lo es. Eso contesta   *)
(* la decision pendiente pero deja la pregunta de fondo abierta:       *)
(* POR QUE b*c, y que pasa con mas de dos jugadores.                   *)
(*                                                                    *)
(* LA RESPUESTA. La matriz de acoplamiento M es una CONEXION sobre el  *)
(* grafo de interaccion: m_ij es el transporte del jugador j al i. Un  *)
(* cambio de unidades por jugador es una transformacion de gauge en    *)
(* los VERTICES,                                                       *)
(*                                                                    *)
(*     m_ij  -->  (d_i / d_j) * m_ij ,                                 *)
(*                                                                    *)
(* y el contenido fisico de una conexion es su HOLONOMIA: el producto  *)
(* a lo largo de un lazo CERRADO, donde los d_i telescopan y se        *)
(* cancelan de a pares. Eso es todo el teorema.                        *)
(*                                                                    *)
(* `pathprod_gauge` es la forma exacta: el producto a lo largo de un   *)
(* camino cualquiera no es invariante, sino que se lleva el factor de  *)
(* borde d(inicio)/d(final) -- y NADA MAS. Cerrar el lazo hace ese     *)
(* factor igual a 1. De ahi sale todo:                                 *)
(*                                                                    *)
(*   `loop_holonomy_is_gauge_invariant` -- TODO lazo cerrado es        *)
(*      invariante, dimension y longitud de lazo arbitrarias;          *)
(*   `self_loop_invariant`   (1-ciclo)  = la DIAGONAL a, d;            *)
(*   `two_cycle_invariant`   (2-ciclo)  = m_ij*m_ji, o sea el EJE DE   *)
(*      SIGNO, y con el b*c del archivo anterior -- que resulta ser    *)
(*      simplemente el UNICO 2-ciclo que existe cuando n=2;            *)
(*   `three_cycle_invariant` (3-ciclo)  = m_ij*m_jk*m_ki -- NUEVO,     *)
(*      existe solo a n>=3, y NO se reduce a ningun producto de        *)
(*      2-ciclos.                                                      *)
(*                                                                    *)
(* LO QUE ESTO PREDICE, Y ES EL PUNTO. El eje de signo del proyecto    *)
(* (bc < 0: la rotacion exige signos opuestos) no es un hecho          *)
(* primitivo: es la HOLONOMIA DE 2-CICLO, o sea el primer piso de una  *)
(* jerarquia. A tres o mas jugadores aparecen invariantes de gauge     *)
(* GENUINAMENTE NUEVOS -- las holonomias de triangulo -- que no tienen *)
(* analogo de dos jugadores y que ninguna composicion de resultados de *)
(* dos jugadores puede producir. Su SIGNO es un invariante de          *)
(* frustracion, en el sentido exacto en que lo es en un vidrio de      *)
(* espin: un triangulo con holonomia negativa no admite ninguna        *)
(* asignacion de unidades que lo vuelva "todos de acuerdo".            *)
(*                                                                    *)
(* Eso da un asidero CONCRETO, calculable y libre de unidades sobre el *)
(* problema abierto que el propio paper declara en §5 item 1(c): la    *)
(* dinamica lenta a m>=3, donde el caos de aprendizaje vuelve a ser    *)
(* candidato genuino y donde el proyecto no tiene hoy ningun           *)
(* invariante propio.                                                  *)
(*                                                                    *)
(* Y explica por que los dos ejes de NUCLEO.md §15 (4quater) son de    *)
(* "tipo matematico distinto", que hasta ahora era una observacion:    *)
(* el eje de ORDEN es la holonomia (invariante de gauge, un producto   *)
(* cerrado), y el eje METRICO es la parte que se lleva el factor de    *)
(* borde -- exactamente la parte que `pathprod_gauge` aisla.           *)
(*                                                                    *)
(* ALCANCE HONESTO, sin suavizar:                                      *)
(*  - Se prueba que TODA holonomia de lazo es invariante (direccion    *)
(*    facil). La RECIPROCA -- que las holonomias GENERAN todos los     *)
(*    invariantes de la accion diagonal -- es clasica pero NO esta     *)
(*    mecanizada aca, y no se afirma.                                  *)
(*  - "Gauge" = reescalado diagonal, una unidad por jugador. No son    *)
(*    cambios de base generales, que mezclarian jugadores y no serian  *)
(*    un cambio de unidades.                                           *)
(*  - La lectura de frustracion es una lectura del signo del           *)
(*    3-ciclo, no un teorema sobre la dinamica lenta a m>=3. Lo que    *)
(*    se prueba es la invariancia; que eso decida algo dinamico es la  *)
(*    conjetura que abre, no un resultado.                             *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra List.
Import ListNotations.
Open Scope R_scope.

(* Plomeria sobre `last`: el valor por defecto es irrelevante en una
   lista no vacia, y por eso el paso inductivo puede correr el arranque. *)
Lemma last_default_irrelevant (l : list nat) (a b c : nat) :
  last (a :: l) b = last (a :: l) c.
Proof.
  revert a. induction l as [| x l' IH]; intro a; simpl; [reflexivity | apply IH].
Qed.

Lemma last_cons_shift (rest : list nat) (i j : nat) :
  last (j :: rest) i = last rest j.
Proof.
  destruct rest as [| x l'].
  - reflexivity.
  - simpl. apply last_default_irrelevant.
Qed.

Section Holonomy.

(* El acoplamiento como conexion sobre el grafo de interaccion. *)
Variable M : nat -> nat -> R.

(* El gauge: una unidad de esfuerzo por jugador, todas no nulas. *)
Variable dscale : nat -> R.
Hypothesis dpos : forall i, dscale i <> 0.

(* La accion de gauge sobre la conexion. *)
Definition Mgauge (i j : nat) : R := (dscale i / dscale j) * M i j.

(* Producto a lo largo de un camino: arranca en i y recorre l. *)
Fixpoint pathprod (F : nat -> nat -> R) (i : nat) (l : list nat) : R :=
  match l with
  | [] => 1
  | j :: rest => F i j * pathprod F j rest
  end.

(* LA PIEZA ESTRUCTURAL. El producto a lo largo de un camino CUALQUIERA
   no es invariante: se lleva EXACTAMENTE el factor de borde
   d(inicio)/d(final), y nada mas. Todo el interior telescopa. *)
Lemma pathprod_gauge (l : list nat) (i : nat) :
  pathprod Mgauge i l = (dscale i / dscale (last l i)) * pathprod M i l.
Proof.
  revert i. induction l as [| j rest IH]; intro i.
  - simpl. field. apply dpos.
  - simpl (pathprod Mgauge i (j :: rest)).
    simpl (pathprod M i (j :: rest)).
    rewrite IH. unfold Mgauge.
    rewrite last_cons_shift.
    field. split; [apply dpos | apply dpos].
Qed.

(* EL TEOREMA. Cerrar el lazo mata el factor de borde: toda holonomia
   de lazo cerrado es invariante de gauge. Dimension arbitraria,
   longitud de lazo arbitraria. *)
Theorem loop_holonomy_is_gauge_invariant (i : nat) (l : list nat) :
  pathprod Mgauge i (l ++ [i]) = pathprod M i (l ++ [i]).
Proof.
  rewrite pathprod_gauge.
  replace (last (l ++ [i]) i) with i by (rewrite last_last; reflexivity).
  field. apply dpos.
Qed.

(* --- Los tres primeros pisos de la jerarquia, explicitos --- *)

(* 1-ciclo: la DIAGONAL. Es lo que el archivo anterior vio como "a, d
   no se mueven". *)
Corollary self_loop_invariant (i : nat) : Mgauge i i = M i i.
Proof. unfold Mgauge. field. apply dpos. Qed.

(* 2-ciclo: EL EJE DE SIGNO. b*c del caso 2x2 es este, y solo este,
   porque a n=2 no hay otro lazo. *)
Corollary two_cycle_invariant (i j : nat) :
  Mgauge i j * Mgauge j i = M i j * M j i.
Proof. unfold Mgauge. field. split; apply dpos. Qed.

(* 3-ciclo: NUEVO A n>=3. No es producto de 2-ciclos. *)
Corollary three_cycle_invariant (i j k : nat) :
  Mgauge i j * Mgauge j k * Mgauge k i = M i j * M j k * M k i.
Proof. unfold Mgauge. field. split; [apply dpos | split; apply dpos]. Qed.

(* La frustracion es un invariante: si el triangulo tiene holonomia
   negativa, NINGUNA eleccion de unidades lo vuelve positivo. *)
Corollary triangle_frustration_is_gauge_invariant (i j k : nat) :
  (M i j * M j k * M k i < 0) <->
  (Mgauge i j * Mgauge j k * Mgauge k i < 0).
Proof. rewrite three_cycle_invariant. reflexivity. Qed.

End Holonomy.

(* --- Y lo que NO es holonomia, no es invariante --- *)

(* Una arista suelta se mueve a voluntad: testigo explicito. *)
Theorem single_edge_is_gauge_dependent :
  exists (m di dj : R), di <> 0 /\ dj <> 0 /\ m <> 0 /\
    (di / dj) * m <> m.
Proof.
  exists 1, 2, 1. repeat split; lra.
Qed.

(* Y la razon entre dos aristas opuestas -- "quien tira mas fuerte" --
   se reescala por el cuadrado del gauge, que es exactamente por que la
   comparacion de magnitudes del archivo anterior se daba vuelta. *)
Theorem opposite_edge_ratio_scales_quadratically
  (b c di dj : R) (Hi : di <> 0) (Hj : dj <> 0) (Hc : c <> 0) :
  ((di / dj) * b) / ((dj / di) * c) = (di / dj) * (di / dj) * (b / c).
Proof. field. repeat split; assumption. Qed.
