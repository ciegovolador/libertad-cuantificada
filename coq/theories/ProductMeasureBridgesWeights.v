(**********************************************************************)
(* EL PUENTE ENTRE LAS DOS FAMILIAS DE PESOS: EL PRODUCTO DE MEDIDA    *)
(*                                                                    *)
(* El inventario de pesos                                              *)
(* (sources/inventario-de-pesos-2026-09-04.md) dejo anotado que la     *)
(* familia de ATENCION (w_i, normalizada, suma 1 -- la que da los      *)
(* argumentos de suma cero) y la de TRANSPORTE/COORDENADAS (m_i/s, sin *)
(* normalizar) NO se componen, y que la composicion no estaba          *)
(* establecida. Este archivo la establece, para claves-cubo.           *)
(*                                                                    *)
(* LA CLAVE ES QUE LAS DOS FAMILIAS INDEXAN COSAS DISTINTAS Y EL CUBO  *)
(* LAS RELACIONA: las REGIONES son los 2^n VERTICES del cubo, y las    *)
(* COORDENADAS son n. El producto de medida es el puente.              *)
(*                                                                    *)
(*  - `cube_weights_sum_to_one`: los 4 pesos de vertice (n=2) suman 1, *)
(*    o sea que SI son la familia de atencion, normalizada — luego los *)
(*    argumentos de suma cero les aplican;                             *)
(*  - `marginal_sums_to_one`: y las marginales por coordenada tambien; *)
(*  - `wv_mm_factors`: cada peso de vertice ES un PRODUCTO de          *)
(*    marginales (el caso (+,+) ya estaba en ProductMeasureCubeKeysN2  *)
(*    como weight_pp_factors; aca el (-,-)).                           *)
(*                                                                    *)
(* LO QUE HABILITA, y es nuevo:                                        *)
(* `containment_compounds_over_coordinates` — como el peso factoriza,  *)
(* el factor de contencion de un vertice es el PRODUCTO de los         *)
(* factores por coordenada. Con n coordenadas hay 2^n vertices y la    *)
(* contencion de un vertice tipico es un producto de n inversos de     *)
(* marginales: crece EXPONENCIALMENTE en el numero de coordenadas.     *)
(* La contencion COMPONE MULTIPLICATIVAMENTE.                          *)
(*                                                                    *)
(* Y UNA IDENTIDAD QUE ATA LOS DOS EJES EN ESTA FAMILIA:               *)
(* `marg_m_is_saturation_gap` — marg_m(a) = (1 - tanh a)/2 EXACTO. La  *)
(* marginal ES la distancia a la saturacion, dividida por dos. Luego   *)
(* `position_is_saturation`: el factor posicional de una coordenada es *)
(* 2/(1 - tanh a).                                                     *)
(*                                                                    *)
(* CUIDADO CON LA FUERZA DE ESO (mismo aviso que en el cuerpo):        *)
(* saturation_bounds_sensitivity es una DESIGUALDAD, asi que lo que    *)
(* coincide con el peso posicional es la COTA de la sensibilidad, no   *)
(* la sensibilidad. Sobre claves-cubo la posicion FIJA EL TECHO de la  *)
(* sensibilidad: los dos ejes quedan ATADOS, no identificados. La      *)
(* independencia general de NUCLEO.md §15 (4decies) sigue en pie —     *)
(* lo que esta familia agrega es que aqui no son independientes.       *)
(*                                                                    *)
(* ALCANCE: n = 2 (la instancia de claves-cubo mecanizada); la lectura *)
(* "exponencial en n" es la extrapolacion obvia del producto y NO esta *)
(* probada para n general.                                             *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Libertad.HopfieldResidualInstability.
Require Import Reals Lra.
Require Import Libertad.ProductMeasureCubeKeysN2.
Require Import Libertad.SaturationSetsSensitivity.
Open Scope R_scope.

(* Los pesos de los 4 vertices del cubo, y las marginales por coordenada. *)
Definition wv_pp (a1 a2 : R) : R := exp (a1 + a2) / Z2 a1 a2.
Definition wv_pm (a1 a2 : R) : R := exp (a1 - a2) / Z2 a1 a2.
Definition wv_mp (a1 a2 : R) : R := exp (- a1 + a2) / Z2 a1 a2.
Definition wv_mm (a1 a2 : R) : R := exp (- a1 - a2) / Z2 a1 a2.

Definition marg_p (a : R) : R := exp a / (exp a + exp (- a)).
Definition marg_m (a : R) : R := exp (- a) / (exp a + exp (- a)).

(* --- (1) LA FAMILIA DE VERTICES ESTA NORMALIZADA: suman 1 --- *)
Theorem cube_weights_sum_to_one (a1 a2 : R) :
  wv_pp a1 a2 + wv_pm a1 a2 + wv_mp a1 a2 + wv_mm a1 a2 = 1.
Proof.
  unfold wv_pp, wv_pm, wv_mp, wv_mm.
  assert (H : Z2 a1 a2 > 0) by apply Z2_pos.
  unfold Z2 in *. field. lra.
Qed.

(* --- (2) LAS MARGINALES POR COORDENADA TAMBIEN --- *)
Theorem marginal_sums_to_one (a : R) : marg_p a + marg_m a = 1.
Proof.
  unfold marg_p, marg_m.
  assert (H : exp a + exp (- a) > 0) by apply cosh_factor_pos.
  field. lra.
Qed.

(* --- (3) EL PUENTE: cada peso de vertice ES un PRODUCTO de marginales --- *)
Theorem wv_mm_factors (a1 a2 : R) :
  wv_mm a1 a2 = marg_m a1 * marg_m a2.
Proof.
  unfold wv_mm, marg_m. rewrite Z2_factors.
  replace (- a1 - a2) with ((- a1) + (- a2)) by ring. rewrite exp_plus.
  pose proof (cosh_factor_pos a1) as H1.
  pose proof (cosh_factor_pos a2) as H2.
  field. split; lra.
Qed.

(* --- (4) LO QUE HABILITA: LA CONTENCION COMPONE MULTIPLICATIVAMENTE --- *)
(* El factor de contencion de un vertice es 1/w_vertice, y como el peso
   factoriza, el factor es el PRODUCTO de los factores por coordenada.
   Con n coordenadas hay 2^n vertices y la contencion de un vertice
   tipico es un producto de n inversos de marginales: crece
   EXPONENCIALMENTE en el numero de coordenadas.                     *)
Theorem containment_compounds_over_coordinates (a1 a2 : R) :
  / (wv_mm a1 a2) = (/ marg_m a1) * (/ marg_m a2).
Proof.
  rewrite wv_mm_factors.
  assert (H1 : exp a1 + exp (- a1) > 0) by apply cosh_factor_pos.
  assert (H2 : exp a2 + exp (- a2) > 0) by apply cosh_factor_pos.
  assert (E1 : 0 < exp (- a1)) by apply exp_pos.
  assert (E2 : 0 < exp (- a2)) by apply exp_pos.
  assert (M1 : 0 < marg_m a1) by (unfold marg_m; apply Rdiv_lt_0_compat; lra).
  assert (M2 : 0 < marg_m a2) by (unfold marg_m; apply Rdiv_lt_0_compat; lra).
  field. split; lra.
Qed.

(* --- (5) Y LOS DOS EJES RESULTAN SER EL MISMO OBJETO, EN ESTA FAMILIA --- *)
(* La marginal negativa ES la distancia a la saturacion, dividida por 2. *)
Theorem marg_m_is_saturation_gap (a : R) :
  marg_m a = (1 - mytanh a) / 2.
Proof.
  unfold marg_m, mytanh.
  assert (H : exp a + exp (- a) > 0) by apply cosh_factor_pos.
  field. lra.
Qed.

Theorem marg_p_is_saturation_gap (a : R) :
  marg_p a = (1 + mytanh a) / 2.
Proof.
  unfold marg_p, mytanh.
  assert (H : exp a + exp (- a) > 0) by apply cosh_factor_pos.
  field. lra.
Qed.

(* Luego el factor de contencion POSICIONAL de una coordenada es
   exactamente el inverso de su distancia a la saturacion (por 2).
   CUIDADO CON LA FUERZA DE ESTO: saturation_bounds_sensitivity es una
   DESIGUALDAD (el incremento es MENOR que 1 - tanh a), asi que lo que
   coincide con el peso posicional es la COTA de la sensibilidad, no la
   sensibilidad. La lectura correcta es: sobre claves-cubo la posicion
   FIJA EL TECHO de la sensibilidad -- los dos ejes quedan atados, no
   identificados. La independencia general de (4decies) sigue en pie;
   lo que esta familia agrega es que aca no son independientes.      *)
Theorem position_is_saturation (a : R) :
  / marg_m a = 2 / (1 - mytanh a).
Proof.
  rewrite marg_m_is_saturation_gap.
  assert (H : mytanh a < 1) by apply mytanh_lt_one.
  field. lra.
Qed.
