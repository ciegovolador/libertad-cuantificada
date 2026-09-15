(**********************************************************************)
(* EL UMBRAL DE ASIMETRIA ES DOS VECES LA MEDIA GEOMETRICA             *)
(*                                                                    *)
(* SymmetricPairsAlwaysRotate.v dejo bien planteada la pregunta:       *)
(* a =/= d es NECESARIO para que la saturacion frene, pero ¿CUANTA     *)
(* asimetria hace falta? Aca esta el umbral exacto, y sigue siendo     *)
(* trabajo sobre el eje ruler-independent.                             *)
(*                                                                    *)
(*     |a - d|  >=  2 * sqrt(gP * gE)                                  *)
(*                                                                    *)
(* `geometric_mean_threshold_blocks`: la asimetria diagonal necesaria  *)
(* es DOS VECES LA MEDIA GEOMETRICA de las dos brechas de saturacion.  *)
(*                                                                    *)
(* Y LO QUE ESO HABILITA, que es lo interesante: la media geometrica   *)
(* esta DOMINADA POR EL FACTOR MAS CHICO. Luego                        *)
(*                                                                    *)
(*  - `blocking_is_monotone_in_gaps`: bajar cualquiera de las dos      *)
(*    brechas solo facilita el freno;                                 *)
(*  - `one_rigid_player_blocks_always`: y en el limite, UN SOLO        *)
(*    jugador perfectamente rigido (brecha 0) hace que el bloqueo      *)
(*    valga con CUALQUIER separacion diagonal, incluso NULA.           *)
(*                                                                    *)
(* O sea: PARA FRENAR UNA PERSECUCION NO HACE FALTA TOCAR A LOS DOS.   *)
(* Alcanza con volver rigido a UNO, y la asimetria requerida cae como  *)
(* la raiz de su brecha. Es el primer criterio de INTERVENCION         *)
(* cuantitativo del arco: todo lo demas era estructural.               *)
(*                                                                    *)
(* PARALELO QUE CONVIENE NOTAR SIN COMPONERLO: en el eje de MAGNITUD,  *)
(* joint_ceiling_is_min daba que el techo de la pareja lo pone su      *)
(* miembro MAS FRAGIL. Aca, en el eje de SIGNO, la pareja se congela   *)
(* por su miembro MAS RIGIDO. Los dos son "manda un solo miembro",     *)
(* pero son EJES DISTINTOS y no se componen — se anota el paralelo     *)
(* como observacion, no como resultado.                                *)
(*                                                                    *)
(* ALCANCE: `geometric_mean_threshold_blocks` es la direccion util     *)
(* (umbral => bloqueo); la reciproca no se prueba aca. Y el bloqueo    *)
(* sigue siendo condicion SUFICIENTE para que no haya rotacion, no una *)
(* caracterizacion de la dinamica.                                     *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.SymmetricPairsAlwaysRotate.
Open Scope R_scope.

(* EL UMBRAL EXACTO: la asimetria diagonal que hace falta para frenar
   es DOS VECES LA MEDIA GEOMETRICA de las dos brechas.              *)
Theorem geometric_mean_threshold_blocks (gP gE a d : R)
  (HP : 0 <= gP) (HE : 0 <= gE)
  (Hthr : 2 * sqrt (gP * gE) <= Rabs (a - d)) :
  4 * (gP * gE) <= (a - d) * (a - d).
Proof.
  assert (Hz : 0 <= gP * gE) by (apply Rmult_le_pos; assumption).
  assert (Hs : 0 <= sqrt (gP * gE)) by apply sqrt_pos.
  assert (Hlhs : 0 <= 2 * sqrt (gP * gE)) by lra.
  assert (Habs : 0 <= Rabs (a - d)) by apply Rabs_pos.
  assert (Hsq : Rsqr (2 * sqrt (gP * gE)) <= Rsqr (Rabs (a - d)))
    by (apply Rsqr_incr_1; assumption).
  unfold Rsqr in Hsq.
  rewrite <- Rabs_mult in Hsq.
  assert (Hid : 2 * sqrt (gP * gE) * (2 * sqrt (gP * gE)) = 4 * (gP * gE)).
  { assert (Hss : sqrt (gP * gE) * sqrt (gP * gE) = gP * gE)
      by (apply sqrt_sqrt; exact Hz).
    nra. }
  rewrite Hid in Hsq.
  assert (Hab : Rabs ((a - d) * (a - d)) = (a - d) * (a - d)).
  { apply Rabs_right. apply Rle_ge. apply Rle_0_sqr. }
  rewrite Hab in Hsq. exact Hsq.
Qed.

(* MAS SATURACION SOLO FACILITA EL FRENO: si las brechas bajan, la
   condicion de bloqueo sigue valiendo.                              *)
Theorem blocking_is_monotone_in_gaps (gP gE gP' gE' a d : R)
  (HP' : 0 <= gP') (HE' : 0 <= gE')
  (HmP : gP' <= gP) (HmE : gE' <= gE)
  (Hblock : 4 * (gP * gE) <= (a - d) * (a - d)) :
  4 * (gP' * gE') <= (a - d) * (a - d).
Proof.
  assert (H1 : gP' * gE' <= gP * gE) by nra.
  lra.
Qed.

(* EL LIMITE: un jugador PERFECTAMENTE RIGIDO (brecha 0) hace que el
   bloqueo valga con CUALQUIER separacion diagonal, incluso nula.
   Basta que UNO de los dos se ponga rigido.                         *)
Theorem one_rigid_player_blocks_always (gE a d : R) (HE : 0 <= gE) :
  4 * (0 * gE) <= (a - d) * (a - d).
Proof.
  assert (Hz : 4 * (0 * gE) = 0) by ring.
  rewrite Hz. apply Rle_0_sqr.
Qed.
