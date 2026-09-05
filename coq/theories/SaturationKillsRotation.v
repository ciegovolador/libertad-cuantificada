(**********************************************************************)
(* LA SATURACION MATA LA ROTACION                                      *)
(*                                                                    *)
(* Trabajo deliberadamente sobre el eje de SIGNO, que es el            *)
(* ruler-independent: MonotonePursuitSigns.v probo que el criterio de  *)
(* signo sale de MONOTONIA sola, sin norma ninguna. Todo lo que se     *)
(* agregue aca NO cuelga de la decision pendiente sobre que es el      *)
(* esfuerzo (NUCLEO.md §15 (4septies)).                                *)
(*                                                                    *)
(* El hueco abierto del eje de signo era el paso SECANTE -> JACOBIANO: *)
(* la monotonia estricta da b >= 0 >= c, no necesariamente estricto, y *)
(* la rotacion pide b*c < 0 ESTRICTO. Donde se degenera es justamente  *)
(* donde la respuesta se aplana — o sea en la SATURACION.              *)
(*                                                                    *)
(*  - `bounded_cross_gains_block_rotation`: si las dos cruzadas estan  *)
(*    acotadas en modulo por gP y gE, el discriminante no baja de      *)
(*    (a-d)^2 - 4*gP*gE; cuando eso es >= 0, NO hay rotacion.          *)
(*  - `saturated_players_cannot_rotate`: instanciado con las brechas   *)
(*    de saturacion 1 - tanh(a), que es justo la cota que da           *)
(*    saturation_bounds_sensitivity.                                   *)
(*  - `saturation_gap_pos`: las brechas son siempre positivas, asi que *)
(*    la condicion no es vacua — hay un umbral real.                   *)
(*                                                                    *)
(* LECTURA: DOS JUGADORES SATURADOS NO PUEDEN PERSEGUIRSE. La rotacion *)
(* pide capacidad de RESPUESTA de los dos lados; un par comprometido   *)
(* esta TRABADO, no ciclando.                                          *)
(*                                                                    *)
(* Y CIERRA UN CIRCULO con SaturationSetsSensitivity.v, que ya habia   *)
(* dado que la saturacion deja a uno MAS CONTENIDO. Juntas:            *)
(*                                                                    *)
(*     compromiso  ->  mas contenido  Y  sin rotacion                  *)
(*                                                                    *)
(* o sea que el jugador saturado queda quieto y agarrado a la vez.     *)
(*                                                                    *)
(* POR QUE ESTA COMPOSICION SI ES LEGITIMA (y las de pesos no lo eran):*)
(* los dos resultados son sobre la MISMA no linealidad tanh, no sobre  *)
(* dos familias de pesos distintas. No hay nada que puentear: es el    *)
(* mismo objeto en los dos lados. Ver                                  *)
(* sources/inventario-de-pesos-2026-09-04.md para el contraste.        *)
(*                                                                    *)
(* ALCANCE: es una condicion SUFICIENTE para que no haya rotacion, no  *)
(* una caracterizacion; el umbral depende de la separacion diagonal    *)
(* (a-d)^2, que aca entra como dato.                                   *)
(*                                                                    *)
(* ESTRECHADO EL MISMO DIA por SymmetricPairsAlwaysRotate.v, y el      *)
(* estrechamiento importa: la hipotesis 4*gP*gE <= (a-d)^2 es          *)
(* INSATISFACIBLE cuando a = d, o sea entre jugadores SIMETRICOS       *)
(* (misma lambda, mismo canal propio) — ahi los signos opuestos rotan  *)
(* SIEMPRE, por mucha saturacion que haya. Asi que "la saturacion mata *)
(* la rotacion" NO es un freno universal: vale solo con ASIMETRIA      *)
(* diagonal suficiente. No citar sin esa condicion.                    *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Libertad.HopfieldResidualInstability.
Require Import Reals Lra.
Require Import Libertad.RotationRequiresOppositeSigns.
Require Import Libertad.SaturationSetsSensitivity.
Open Scope R_scope.

(* Si las dos ganancias cruzadas estan acotadas en modulo, el
   discriminante no puede bajar de (a-d)^2 - 4*gP*gE. Cuando esa
   diferencia es >= 0, NO HAY ROTACION.                              *)
Theorem bounded_cross_gains_block_rotation (a d b c gP gE : R)
  (HbP : Rabs b <= gP) (HcE : Rabs c <= gE)
  (Hgap : 4 * (gP * gE) <= (a - d) * (a - d)) :
  0 <= disc a b c d.
Proof.
  assert (HgP : 0 <= gP) by (apply Rle_trans with (Rabs b); [apply Rabs_pos | exact HbP]).
  assert (HgE : 0 <= gE) by (apply Rle_trans with (Rabs c); [apply Rabs_pos | exact HcE]).
  assert (Hprod : Rabs (b * c) <= gP * gE).
  { rewrite Rabs_mult.
    assert (H1 : Rabs b * Rabs c <= gP * Rabs c)
      by (apply Rmult_le_compat_r; [apply Rabs_pos | exact HbP]).
    assert (H2 : gP * Rabs c <= gP * gE) by nra.
    lra. }
  assert (Hlow : - (gP * gE) <= b * c).
  { assert (H := Rabs_def2 (b * c) (gP * gE)).
    destruct (Rle_lt_or_eq_dec (Rabs (b * c)) (gP * gE) Hprod) as [Hlt | Heq].
    - destruct (H Hlt). lra.
    - pose proof (Rle_abs (b * c)) as HA.
      pose proof (Rabs_pos (b * c)) as HP.
      assert (Hm : - Rabs (b * c) <= b * c).
      { unfold Rabs in *. destruct (Rcase_abs (b * c)); lra. }
      lra. }
  unfold disc. lra.
Qed.

(* --- LA SATURACION MATA LA ROTACION ---
   La sensibilidad de cada jugador esta acotada por su distancia a la
   saturacion (saturation_bounds_sensitivity). Luego dos jugadores
   suficientemente SATURADOS no pueden sostener una persecucion: el
   discriminante no llega a ser negativo.                            *)
Theorem saturated_players_cannot_rotate (aP aE a d b c : R)
  (HbP : Rabs b <= 1 - mytanh aP) (HcE : Rabs c <= 1 - mytanh aE)
  (Hgap : 4 * ((1 - mytanh aP) * (1 - mytanh aE)) <= (a - d) * (a - d)) :
  0 <= disc a b c d.
Proof.
  apply (bounded_cross_gains_block_rotation a d b c
           (1 - mytanh aP) (1 - mytanh aE)); assumption.
Qed.

(* Y las brechas son positivas siempre, asi que la condicion no es
   vacua: hay un umbral real de saturacion.                          *)
Theorem saturation_gap_pos (x : R) : 0 < 1 - mytanh x.
Proof. assert (H := mytanh_lt_one x). lra. Qed.
