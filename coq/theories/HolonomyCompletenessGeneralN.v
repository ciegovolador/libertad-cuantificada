(**********************************************************************)
(* LA RECIPROCA, A n GENERAL: LA HOLONOMIA DETERMINA EL GAUGE         *)
(*                                                                    *)
(* QUE FALTABA. HolonomyIsTheGaugeInvariant.v probo la direccion       *)
(* facil -- toda holonomia de lazo es invariante de gauge -- y dejo    *)
(* declarada la reciproca como "clasica pero NO mecanizada, y no se    *)
(* afirma": que las holonomias GENERAN todos los invariantes, o        *)
(* equivalentemente que dos acoplamientos con las mismas holonomias    *)
(* son el mismo acoplamiento en otras unidades. Este archivo la        *)
(* cierra, a n GENERAL y de forma CONSTRUCTIVA.                        *)
(*                                                                    *)
(* LA IDEA: FIJAR EL GAUGE CON UNA ESTRELLA. Se elige un vertice base  *)
(* (el 0) y se usan sus radios para definir las unidades:              *)
(*                                                                    *)
(*     d_i  :=  M 0 i / M' 0 i                                         *)
(*                                                                    *)
(* -- es decir, la unidad de cada jugador queda fijada por como se lo  *)
(* ve DESDE el jugador base. Eso agota la libertad de gauge (es un     *)
(* arbol generador, en su forma mas simple: una estrella). Y entonces  *)
(* las holonomias hacen el resto: cada arista que sobra queda          *)
(* determinada por el lazo que la cierra contra la estrella.           *)
(*                                                                    *)
(* LO QUE ALCANZA, y es poco: SOLO los lazos que pasan por el base.    *)
(*   H2 -- los 2-ciclos M 0 j * M j 0                                  *)
(*   H3 -- los 3-ciclos M i j * M j 0 * M 0 i                          *)
(* Con esos dos, `holonomy_determines_the_gauge` da                    *)
(*     M' i j = (d_i / d_j) * M i j     para TODO i, j,                *)
(* o sea que M' ES M en otras unidades. No hace falta pedir nada       *)
(* sobre lazos largos: quedan implicados.                              *)
(*                                                                    *)
(* Y LA DIAGONAL SALE GRATIS. `diagonal_forced` : poniendo i = j en    *)
(* H3 y usando H2 se obtiene M' i i = M i i sin pedirlo -- el 1-ciclo  *)
(* no es una hipotesis independiente, lo fuerzan los otros dos.        *)
(*                                                                    *)
(* LAS DOS DIRECCIONES. `gauge_implies_equal_star_holonomies` (abajo,  *)
(* fuera de la seccion) da la ida: si M' es M en otras unidades,       *)
(* entonces H2 y H3 valen. `holonomy_determines_the_gauge` da la       *)
(* vuelta. Juntas: dos acoplamientos estan relacionados por un cambio  *)
(* de unidades SI Y SOLO SI comparten las holonomias por el base. La   *)
(* holonomia no es *un* invariante: es *el* invariante.                *)
(*                                                                    *)
(* POR QUE IMPORTA. Cierra la jerarquia abierta por el archivo         *)
(* anterior: 1-ciclo = diagonal, 2-ciclo = eje de signo, 3-ciclo =     *)
(* nuevo a n>=3. Ahora se sabe que esa lista NO SIGUE dando informacion*)
(* nueva -- 2-ciclos y 3-ciclos por el base ya determinan todo, luego  *)
(* los lazos de longitud >= 4 son consecuencia, no contenido nuevo.    *)
(* El contenido libre de unidades de un acoplamiento de n jugadores    *)
(* esta ENTERO en sus triangulos.                                      *)
(*                                                                    *)
(* ALCANCE HONESTO, sin suavizar:                                      *)
(*  - Pide radios NO NULOS por el vertice base (M 0 i, M' 0 i, M i 0). *)
(*    Es la condicion de arbol generador especializada a una estrella: *)
(*    con aristas nulas el grafo se desconecta y cada componente tiene *)
(*    su propio gauge. No se afirma nada del caso desconectado.        *)
(*  - Es la reciproca en forma de RECONSTRUCCION (existe el gauge y se *)
(*    lo exhibe), que es mas fuerte y mas util que "el anillo de       *)
(*    invariantes esta generado por ciclos", pero no es literalmente   *)
(*    ese enunciado del algebra invariante clasica.                    *)
(*  - Sigue siendo reescalado DIAGONAL: unidades por jugador, no       *)
(*    cambios de base generales.                                       *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section Completeness.

(* Dos acoplamientos sobre los mismos n jugadores. *)
Variables M M' : nat -> nat -> R.

(* Los radios de la estrella con centro en el jugador 0, no nulos. *)
Hypothesis spoke_out  : forall i, M  0%nat i <> 0.
Hypothesis spoke_out' : forall i, M' 0%nat i <> 0.
Hypothesis spoke_in   : forall i, M  i 0%nat <> 0.

(* Las holonomias que pasan por el vertice base coinciden. *)
Hypothesis H2 : forall j, M 0%nat j * M j 0%nat = M' 0%nat j * M' j 0%nat.
Hypothesis H3 : forall i j,
  M i j * M j 0%nat * M 0%nat i = M' i j * M' j 0%nat * M' 0%nat i.

(* EL GAUGE RECONSTRUIDO: la unidad de cada jugador, leida desde el base. *)
Definition drec (i : nat) : R := M 0%nat i / M' 0%nat i.

Lemma drec_neq_0 (i : nat) : drec i <> 0.
Proof.
  unfold drec. intro Hc.
  apply (spoke_out i).
  apply (Rmult_eq_reg_r (/ M' 0%nat i)).
  - rewrite Rmult_0_l. exact Hc.
  - apply Rinv_neq_0_compat. apply spoke_out'.
Qed.

(* LA IDENTIDAD CLAVE. Cancelando el radio de vuelta M j 0 entre el
   3-ciclo y el 2-ciclo, queda una relacion sin lazos: *)
Lemma key_identity (i j : nat) :
  M i j * M 0%nat i * M' 0%nat j = M' i j * M 0%nat j * M' 0%nat i.
Proof.
  apply (Rmult_eq_reg_r (M j 0%nat)); [| apply spoke_in].
  replace (M i j * M 0%nat i * M' 0%nat j * M j 0%nat)
     with ((M i j * M j 0%nat * M 0%nat i) * M' 0%nat j) by ring.
  rewrite (H3 i j).
  replace (M' i j * M 0%nat j * M' 0%nat i * M j 0%nat)
     with (M' i j * M' 0%nat i * (M 0%nat j * M j 0%nat)) by ring.
  rewrite (H2 j). ring.
Qed.

(* EL TEOREMA: mismas holonomias por el base ==> es el mismo
   acoplamiento en otras unidades, y las unidades se exhiben. *)
Theorem holonomy_determines_the_gauge (i j : nat) :
  M' i j = (drec i / drec j) * M i j.
Proof.
  pose proof (key_identity i j) as K.
  pose proof (spoke_out' i) as Hi'.
  pose proof (spoke_out' j) as Hj'.
  pose proof (spoke_out j) as Hj.
  unfold drec.
  apply (Rmult_eq_reg_r (M 0%nat j * M' 0%nat i)).
  - field_simplify; try (repeat split; assumption). nra.
  - apply Rmult_integral_contrapositive_currified; assumption.
Qed.

(* LA DIAGONAL NO ES HIPOTESIS: la fuerzan los 2- y 3-ciclos. *)
Corollary diagonal_forced (i : nat) : M' i i = M i i.
Proof.
  rewrite (holonomy_determines_the_gauge i i).
  field. apply drec_neq_0.
Qed.

End Completeness.

(* LA IDA, para que la equivalencia quede completa dentro del archivo:
   si M' es M en otras unidades, las holonomias por el base coinciden.
   (Es el caso de lazo 2 y 3 de `loop_holonomy_is_gauge_invariant`, aqui
   en la forma exacta que la reciproca de arriba consume.) *)
Lemma gauge_implies_equal_star_holonomies
  (N : nat -> nat -> R) (e : nat -> R) (He : forall i, e i <> 0) :
  let Ng := fun i j => (e i / e j) * N i j in
  (forall j, N 0%nat j * N j 0%nat = Ng 0%nat j * Ng j 0%nat)
  /\ (forall i j,
        N i j * N j 0%nat * N 0%nat i = Ng i j * Ng j 0%nat * Ng 0%nat i).
Proof.
  simpl. split.
  - intro j. field. split; [apply He | apply He].
  - intros i j. field. split; [apply He | split; apply He].
Qed.
