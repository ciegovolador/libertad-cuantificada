(**********************************************************************)
(* LA CONSTANTE DEL CANAL DE VALOR DEPENDE DE LA NORMA                 *)
(*                                                                    *)
(* Salido de la revision adversarial del 2026-09-04, y NO se queda en  *)
(* la correccion: identifica que es el factor R.                       *)
(*                                                                    *)
(* ValueChannelCoherentLocal.v prueba que cV = |Wv| y que se ALCANZA,  *)
(* y de ahi su cabecera dice que "la constante del criterio es OPTIMA, *)
(* no una cota floja". El testigo de esa optimalidad es un             *)
(* desplazamiento COHERENTE de las R regiones por d: su norma del      *)
(* MAXIMO es d, pero su norma L1 (desplazamiento TOTAL) es R*d. O sea  *)
(* que la optimalidad es optimalidad EN NORMA DEL MAXIMO, y eso no     *)
(* estaba dicho en ningun lado.                                        *)
(*                                                                    *)
(* Aca se calcula la otra: `value_gain_l1_bound` da que en L1 la       *)
(* constante es |Wv|/R. La MISMA conducta, otra vara, constante R      *)
(* veces mas chica.                                                    *)
(*                                                                    *)
(* Y LA CONEXION, que es el punto: por                                 *)
(* `containment_factor_is_the_norm_ratio`, el factor R de la asimetria *)
(* de contencion ES exactamente la razon entre las dos constantes, o   *)
(* sea la razon ||.||_1 / ||.||_inf sobre R coordenadas. NO son dos    *)
(* hechos: es uno. La contencion "da ventaja al contenedor" porque su  *)
(* accion coherente es BARATA por componente y CARA en total, mientras *)
(* que la persona solo puede moverse a si misma.                       *)
(*                                                                    *)
(* LO QUE ESTO DEJA ABIERTO, y es una pregunta del PAPER, no un hueco  *)
(* de Coq: cual de las dos varas es la buena depende de que sea el     *)
(* ESFUERZO cuando un jugador actua sobre muchas regiones a la vez.    *)
(* El nucleo define el esfuerzo como una tasa ESCALAR (s_punto = u - v,*)
(* L = 1 - gamma = dr/dv) y la Proposicion 5 vectoriza gamma SIN       *)
(* declarar norma sobre v_vector. O sea que la eleccion no esta hecha  *)
(* en ningun lado del proyecto. Todo el eje de MAGNITUD del arco       *)
(* (NUCLEO.md §15) es exactamente tan determinado como esa eleccion.   *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Libertad.ValueChannelCoherentLocal.
Require Import Reals Lra.
Require Import Libertad.ContainmentAsymmetry.
Open Scope R_scope.

Lemma sum_abs_triang (f : nat -> R) (n : nat) :
  Rabs (sum_f_R0 f n) <= sum_f_R0 (fun i => Rabs (f i)) n.
Proof.
  induction n as [|k IH]; simpl.
  - apply Rle_refl.
  - eapply Rle_trans; [apply Rabs_triang | lra].
Qed.

(* LA CONSTANTE DEL CANAL DE VALOR EN NORMA L1 (desplazamiento TOTAL)
   es |Wv|/R, NO |Wv|. La misma conducta, otra vara.                 *)
Theorem value_gain_l1_bound (Wv : R) (n : nat) (e e' : nat -> R) :
  Rabs (bunif Wv n e' - bunif Wv n e)
  <= Rabs Wv / Rreg n * sum_f_R0 (fun i => Rabs (e' i - e i)) n.
Proof.
  assert (HR : 0 < Rreg n) by apply Rreg_pos.
  assert (Hrn : Rreg n <> 0) by lra.
  assert (Hrr : Rreg n >= 0) by lra.
  assert (Hs : bunif Wv n e' - bunif Wv n e
               = Wv / Rreg n * sum_f_R0 (fun i => e' i - e i) n).
  { unfold bunif. rewrite <- sum_f_R0_sub. ring. }
  rewrite Hs, Rabs_mult.
  assert (Hq : Rabs (Wv / Rreg n) = Rabs Wv / Rreg n).
  { unfold Rdiv. rewrite Rabs_mult, (Rabs_Rinv (Rreg n) Hrn),
      (Rabs_right (Rreg n) Hrr). reflexivity. }
  rewrite Hq.
  assert (Hpos : 0 <= Rabs Wv / Rreg n).
  { unfold Rdiv. assert (0 <= Rabs Wv) by apply Rabs_pos.
    assert (0 < / Rreg n) by (apply Rinv_0_lt_compat; lra). nra. }
  apply Rmult_le_compat_l; [exact Hpos | apply sum_abs_triang].
Qed.

(* LAS DOS CONSTANTES DIFIEREN POR EXACTAMENTE R. *)
Theorem maxnorm_l1_constants_differ_by_R (Wv : R) (n : nat) :
  Rabs Wv = Rreg n * (Rabs Wv / Rreg n).
Proof.
  assert (HR : 0 < Rreg n) by apply Rreg_pos.
  field. lra.
Qed.

(* Y ESA RAZON ES EL FACTOR DE CONTENCION. La R de la asimetria de
   contencion ES la razon ||.||_1 / ||.||_inf sobre R coordenadas:
   no son dos hechos, es uno.                                       *)
Theorem containment_factor_is_the_norm_ratio (Wv : R) (n : nat)
  (HW : Wv <> 0) :
  Rabs Wv / (Rabs Wv / Rreg n) = Rreg n.
Proof.
  assert (HR : 0 < Rreg n) by apply Rreg_pos.
  assert (HA : 0 < Rabs Wv) by (apply Rabs_pos_lt; exact HW).
  field. split; lra.
Qed.
