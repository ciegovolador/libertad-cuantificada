(**********************************************************************)
(* LA SATURACION FIJA LA SENSIBILIDAD — EL COMPROMISO CUESTA LIBERTAD  *)
(*                                                                    *)
(* TippingBreaksPositionalDestiny.v dejo la contencion factorizada     *)
(* como POSICION x SENSIBILIDAD, y anoto como ∅ que la forma separable *)
(* con g NO lineal volvia a ser declarada. Este archivo muestra que en *)
(* claves-cubo la sensibilidad no es una eleccion: es la SATURACION de *)
(* la tanh, y sale derivada.                                          *)
(*                                                                    *)
(* `b_gen_closed_form` (SeparabilityFromCubeKeys.v) ya daba            *)
(*    b_1 = (m1/s) tanh(a1) + (m2/s) tanh(a2),                         *)
(* que ES la forma separable con g = tanh. De ahi:                     *)
(*                                                                    *)
(*  - `mytanh_lt_one`: tanh < 1, directo de la definicion;             *)
(*  - `saturation_bounds_sensitivity`: el incremento de una region     *)
(*    esta acotado por 1 - tanh(a), su DISTANCIA A LA SATURACION. Una  *)
(*    region saturada casi no puede responder.                        *)
(*                                                                    *)
(* LO QUE HABILITA:                                                    *)
(*  - `more_sensitive_is_less_contained`: entre regiones con LA MISMA  *)
(*    atencion, la mas sensible esta MENOS contenida;                  *)
(*  - `equal_attention_still_unequal_containment`: la desigualdad de   *)
(*    contencion SOBREVIVE a la igualdad perfecta de atencion.        *)
(*                                                                    *)
(* Lectura: el COMPROMISO CUESTA LIBERTAD. Una persona saturada en su  *)
(* campo —comprometida, extrema— responde menos y por lo tanto queda   *)
(* MAS contenida, sin importar cuanta atencion reciba. Y al reves: la  *)
(* que esta cerca de cero —indecisa, no saturada— es la mas sensible y *)
(* la menos contenida. Esto es INDEPENDIENTE del reparto de atencion,  *)
(* asi que igualar la atencion NO iguala la contencion.                *)
(*                                                                    *)
(* TRAMPA QUE HAY QUE DECIR EN VOZ ALTA (tercera vez en esta sesion    *)
(* que aparece la misma forma). Los "pesos" de aca NO son los mismos   *)
(* objetos que los de PositionalFreedomZeroSum.v:                      *)
(*   - alli w_i son pesos de ATENCION (softmax, suman 1) — y esa       *)
(*     normalizacion es la que da el argumento de suma cero;           *)
(*   - aca m_i/s son coeficientes de TRANSPORTE, sin normalizacion     *)
(*     alguna.                                                        *)
(* Por lo tanto NO se compone "suma cero posicional" con "saturacion   *)
(* tanh" sin mas: cada uno vale en SU descomposicion. La composicion   *)
(* de los dos NO esta establecida y no se afirma.                     *)
(*                                                                    *)
(* ALCANCE: la cota de saturacion es una cota superior, no una         *)
(* igualdad; los resultados de contencion de este archivo son sobre    *)
(* sensibilidades dadas, no derivadas de campos concretos.             *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Libertad.HopfieldResidualInstability.
Require Import Reals Lra.
Require Import Libertad.TippingBreaksPositionalDestiny.
Require Import Libertad.SeparabilityFromCubeKeys.
Open Scope R_scope.

(* tanh < 1, directo de la definicion: el numerador es menor que el
   denominador porque exp(-x) > 0.                                   *)
Lemma mytanh_lt_one (x : R) : mytanh x < 1.
Proof.
  unfold mytanh.
  assert (Hd : exp x + exp (- x) > 0) by apply tanh_denom_pos.
  assert (He : 0 < exp (- x)) by apply exp_pos.
  apply Rmult_lt_reg_r with (r := exp x + exp (- x)); [lra|].
  unfold Rdiv. rewrite Rmult_assoc, Rinv_l by lra. lra.
Qed.

(* LA SENSIBILIDAD ESTA ACOTADA POR LA DISTANCIA A LA SATURACION.
   Una region saturada (tanh cerca de 1) casi no puede responder.   *)
Theorem saturation_bounds_sensitivity (a d : R) :
  mytanh (a + d) - mytanh a < 1 - mytanh a.
Proof.
  assert (H : mytanh (a + d) < 1) by apply mytanh_lt_one. lra.
Qed.

(* --- LO QUE ESTO HABILITA ---
   Entre regiones con LA MISMA atencion, la mas SENSIBLE esta MENOS
   contenida. La desigualdad de contencion sobrevive a la igualdad
   perfecta de atencion.                                            *)
Theorem more_sensitive_is_less_contained (w d0 d1 : R)
  (Hw : 0 < w) (H0 : 0 < d0) (H01 : d0 < d1) :
  (w * d0 + w * d1) / (w * d1) < (w * d0 + w * d1) / (w * d0).
Proof.
  assert (Hwd0 : 0 < w * d0) by nra.
  assert (Hwd1 : 0 < w * d1) by nra.
  assert (Hlt : w * d0 < w * d1) by nra.
  assert (HN : 0 < w * d0 + w * d1) by lra.
  assert (Hinv : / (w * d1) < / (w * d0)).
  { apply Rinv_lt_contravar; [nra | exact Hlt]. }
  unfold Rdiv. nra.
Qed.

(* Corolario de lectura: si la sensibilidad decae con la saturacion
   (teorema de arriba), entonces a igual atencion la region mas
   SATURADA queda MAS contenida. El compromiso cuesta libertad.     *)
Theorem equal_attention_still_unequal_containment (w d0 d1 : R)
  (Hw : 0 < w) (H0 : 0 < d0) (H01 : d0 < d1) :
  (w * d0 + w * d1) / (w * d1) <> (w * d0 + w * d1) / (w * d0).
Proof.
  assert (H := more_sensitive_is_less_contained w d0 d1 Hw H0 H01). lra.
Qed.
