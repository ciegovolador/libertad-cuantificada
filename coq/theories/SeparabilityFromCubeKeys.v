(**********************************************************************)
(* LA SEPARABILIDAD NO ES UNA ELECCION DE MODELO                       *)
(*                                                                    *)
(* CoupledSmallGain.v introduce `bsep` —el acoplamiento separable      *)
(* b(p,e) = beta1*tanh(p/s) + beta2*tanh(e/s)— y declara explicitamente*)
(* que "la separabilidad es una ELECCION DE MODELO declarada, no       *)
(* derivada de la instancia de atencion". Todo el arco del techo y de  *)
(* la contencion se apoya en esa forma, asi que era el supuesto blando *)
(* que quedaba. Este archivo lo cierra.                                *)
(*                                                                    *)
(* ProductMeasureCubeKeysN2.v ya habia probado que sobre claves-cubo   *)
(* la softmax FACTORIZA (Z2_factors) y que la media de la coordenada 1 *)
(* es exactamente tanh de su propio campo (mean_coord1_is_tanh). Falta *)
(* la coordenada 2 —simetrica, `mean_coord2_is_tanh`— y entonces, para *)
(* un transporte LINEAL GENERAL (fila (m1,m2) de M, no diagonal):      *)
(*                                                                    *)
(*        b_1 = (1/s)(m1*E[s_1] + m2*E[s_2])                           *)
(*            = (m1/s)*tanh(a1) + (m2/s)*tanh(a2)                      *)
(*            = bsep (m1/s) (m2/s) 1 a1 a2                             *)
(*                                                                    *)
(* `b_gen_is_bsep`: la forma separable ES la conducta de atencion      *)
(* sobre claves-cubo. Sale de que el producto de medida da una media   *)
(* por coordenada, y cualquier transporte lineal es entonces una SUMA  *)
(* de tanh. No es una aproximacion ni una eleccion.                    *)
(*                                                                    *)
(* Y DE PASO IDENTIFICA EL ACOPLAMIENTO. El coeficiente cruzado de     *)
(* `bsep` resulta ser m2/s, o sea el termino FUERA DE LA DIAGONAL del  *)
(* transporte:                                                        *)
(*  - `cross_gain_is_the_offdiagonal`: la ganancia cruzada esta        *)
(*    acotada por |m2|/s;                                             *)
(*  - `diagonal_transport_has_zero_cross_gain` /                       *)
(*    `diagonal_cross_constant_is_zero`: con m2 = 0 la constante       *)
(*    cruzada es CERO, no chica — la conducta de la coordenada 1 no    *)
(*    depende en absoluto de la 2.                                     *)
(*                                                                    *)
(* CONSECUENCIA QUE HAY QUE DECIR EN VOZ ALTA: la familia de           *)
(* claves-cubo con transporte DIAGONAL —que es donde viven las         *)
(* clausuras de piezas de la estabilidad rapida: TanhBoundGlobalContraction,            *)
(* FixedPointUniquenessOrbit, UniformDecreaseRate,                     *)
(* TransportSignDichotomy— es exactamente el caso donde el problema    *)
(* acoplado DEGENERA en dos problemas de un jugador. Esos archivos ya  *)
(* se declaraban de un jugador, asi que no hay sobreafirmacion previa  *)
(* que corregir; lo nuevo es saber POR QUE: el acoplamiento del juego  *)
(* de dos jugadores ES el termino fuera de la diagonal de M, y a       *)
(* transporte diagonal simplemente no hay juego.                       *)
(*                                                                    *)
(* ALCANCE: n = 2 coordenadas (la instancia mecanizada de claves-cubo);*)
(* transporte lineal; la cota cruzada usa que tanh es 1-Lipschitz y no *)
(* se prueba que se alcance (se alcanzaria en el limite a campo cero). *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Libertad.HopfieldResidualInstability.
Require Import Reals Lra.
Require Import Libertad.ProductMeasureCubeKeysN2.
Require Import Libertad.CoupledSmallGain.
Open Scope R_scope.

(* La media de la coordenada 2, simetrica a mean_coord1_is_tanh. *)
Theorem mean_coord2_is_tanh (a1 a2 : R) :
  (exp (a1 + a2) + exp (- a1 + a2)) / Z2 a1 a2
  - (exp (a1 - a2) + exp (- a1 - a2)) / Z2 a1 a2
  = mytanh a2.
Proof.
  unfold mytanh.
  rewrite Z2_factors, exp_plus.
  replace (a1 - a2) with (a1 + (-a2)) by ring. rewrite exp_plus.
  replace (- a1 + a2) with ((-a1) + a2) by ring. rewrite exp_plus.
  replace (- a1 - a2) with ((-a1) + (-a2)) by ring. rewrite exp_plus.
  pose proof (cosh_factor_pos a1) as H1.
  pose proof (cosh_factor_pos a2) as H2.
  field. split; lra.
Qed.

(* Conducta con transporte GENERAL (fila (m1,m2) de M), no diagonal:
   b_1 = (1/s) * (m1 * E[s_1] + m2 * E[s_2]).                        *)
Definition b_gen (m1 m2 s : R) (a1 a2 : R) : R :=
  m1 / s * ((exp (a1 + a2) + exp (a1 - a2)) / Z2 a1 a2
            - (exp (- a1 + a2) + exp (- a1 - a2)) / Z2 a1 a2)
  + m2 / s * ((exp (a1 + a2) + exp (- a1 + a2)) / Z2 a1 a2
              - (exp (a1 - a2) + exp (- a1 - a2)) / Z2 a1 a2).

Theorem b_gen_closed_form (m1 m2 s a1 a2 : R) :
  b_gen m1 m2 s a1 a2 = m1 / s * mytanh a1 + m2 / s * mytanh a2.
Proof.
  unfold b_gen. rewrite mean_coord1_is_tanh, mean_coord2_is_tanh. reflexivity.
Qed.

(* LA SEPARABILIDAD NO ES UNA ELECCION DE MODELO: es la forma exacta
   de la conducta de atencion sobre claves-cubo con transporte lineal
   general. `bsep` deja de ser postulado.                            *)
Theorem b_gen_is_bsep (m1 m2 s a1 a2 : R) :
  b_gen m1 m2 s a1 a2 = bsep (m1 / s) (m2 / s) 1 a1 a2.
Proof.
  rewrite b_gen_closed_form. unfold bsep.
  replace (a1 / 1) with a1 by field.
  replace (a2 / 1) with a2 by field.
  reflexivity.
Qed.

(* Y EL ACOPLAMIENTO ES EXACTAMENTE EL TERMINO FUERA DE LA DIAGONAL. *)
Theorem diagonal_transport_has_zero_cross_gain (m1 s a1 a2 a2' : R) :
  b_gen m1 0 s a1 a2 = b_gen m1 0 s a1 a2'.
Proof.
  rewrite !b_gen_closed_form. unfold Rdiv.
  rewrite Rmult_0_l, Rmult_0_l. ring.
Qed.

Theorem cross_gain_is_the_offdiagonal (m1 m2 s a1 a2 a2' : R) :
  Rabs (b_gen m1 m2 s a1 a2 - b_gen m1 m2 s a1 a2')
  <= Rabs (m2 / s) * Rabs (a2 - a2').
Proof.
  rewrite !b_gen_closed_form.
  replace (m1 / s * mytanh a1 + m2 / s * mytanh a2
           - (m1 / s * mytanh a1 + m2 / s * mytanh a2'))
    with (m2 / s * (mytanh a2 - mytanh a2')) by ring.
  rewrite Rabs_mult.
  apply Rmult_le_compat_l; [apply Rabs_pos | apply mytanh_1_lipschitz].
Qed.

(* Corolario con la lectura: con transporte diagonal la constante
   cruzada es CERO, no chica. El par se parte en dos problemas de un
   jugador, y la condicion small-gain acoplada se reduce a la de un
   solo jugador. El acoplamiento del juego de dos jugadores ES el
   termino fuera de la diagonal del transporte.                      *)
Corollary diagonal_cross_constant_is_zero (m1 s a1 a2 a2' : R) :
  Rabs (b_gen m1 0 s a1 a2 - b_gen m1 0 s a1 a2') = 0.
Proof.
  rewrite (diagonal_transport_has_zero_cross_gain m1 s a1 a2 a2').
  replace (b_gen m1 0 s a1 a2' - b_gen m1 0 s a1 a2') with 0 by ring.
  apply Rabs_R0.
Qed.
