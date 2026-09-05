(**********************************************************************)
(* LA ATENCION MULTIPLICA, LA ACCION SUMA                              *)
(*                                                                    *)
(* ContainmentExponentialInDimension.v probo que la contencion crece   *)
(* como 2^n y dejo la lectura de que "la brecha con la libertad        *)
(* intrinseca se abre exponencialmente". Faltaba la pregunta obvia del *)
(* otro lado: la CAPACIDAD DE ACCION de la persona, ¿escala con n?     *)
(*                                                                    *)
(* Escala, pero solo LINEALMENTE, y ahi esta la razon estructural de   *)
(* toda la brecha.                                                    *)
(*                                                                    *)
(* La conducta sobre claves-cubo con transporte general es una SUMA    *)
(* sobre coordenadas, b = sum_j (m_j/s) tanh(a_j) — b_gen_closed_form  *)
(* es el caso n=2 de esta forma. Como |tanh| <= 1                      *)
(* (`mytanh_abs_le_one`, probado aca de la definicion),                *)
(* `action_is_linear_in_coordinates` da                                *)
(*     |b| <= (n+1) * c/s.                                            *)
(*                                                                    *)
(* Y del otro lado el PESO de un vertice es un PRODUCTO sobre          *)
(* coordenadas, de donde la contencion >= 2^(n+1).                     *)
(*                                                                    *)
(* `attention_multiplies_action_adds` pone las dos cotas juntas, para  *)
(* el MISMO n y la MISMA instancia. La misma estructura de producto de *)
(* medida produce los dos efectos, opuestos:                           *)
(*                                                                    *)
(*    peso de vertice = PRODUCTO sobre coordenadas -> contencion 2^n   *)
(*    conducta        = SUMA     sobre coordenadas -> accion  ~ n      *)
(*                                                                    *)
(* En una linea: LA ATENCION MULTIPLICA Y LA ACCION SUMA. El agarre    *)
(* del entorno COMPONE; el alcance de la persona apenas se ACUMULA.    *)
(* Eso no es un accidente de esta familia: sale de que la medida sobre *)
(* los 2^n vertices factoriza mientras que la salida del transporte    *)
(* es lineal en las medias por coordenada.                             *)
(*                                                                    *)
(* RESONANCIA (declarada, NO identificacion): esto tiene la forma del  *)
(* "personbyte" de Hidalgo — capacidad individual acotada frente a una *)
(* red que acumula sin cota. Aca queda cuantificado como lineal vs     *)
(* exponencial, pero NO se afirma correspondencia con ese concepto,    *)
(* que es sobre capacidad de conocimiento y no sobre esto.             *)
(*                                                                    *)
(* ALCANCE: la cota de accion es uniforme (|m_j| <= c para toda        *)
(* coordenada); la de contencion es la del vertice "todo menos" con    *)
(* campos no negativos. Las dos son cotas, no igualdades.              *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.SaturationSetsSensitivity.
Require Import Libertad.ContainmentAsymmetry.
Require Import Libertad.ProductMeasureBridgesWeights.
Require Import Libertad.ContainmentExponentialInDimension.
Open Scope R_scope.

Lemma mytanh_gt_minus_one (x : R) : -1 < mytanh x.
Proof.
  unfold mytanh.
  assert (Hd : exp x + exp (- x) > 0) by apply tanh_denom_pos.
  assert (He : 0 < exp x) by apply exp_pos.
  apply Rmult_lt_reg_r with (r := exp x + exp (- x)); [lra|].
  unfold Rdiv. rewrite Rmult_assoc, Rinv_l by lra. lra.
Qed.

Lemma mytanh_abs_le_one (x : R) : Rabs (mytanh x) <= 1.
Proof.
  apply Rabs_le. split.
  - left. apply mytanh_gt_minus_one.
  - left. apply mytanh_lt_one.
Qed.

(* La CONDUCTA sobre claves-cubo con transporte general es una SUMA
   sobre coordenadas: b = sum_j (m_j/s) tanh(a_j).  (b_gen_closed_form
   es el caso n=2 de esta forma.)                                    *)
Definition bsum (m : nat -> R) (s : R) (a : nat -> R) (n : nat) : R :=
  sum_f_R0 (fun j => m j / s * mytanh (a j)) n.

(* ================================================================== *)
(*  LA ACCION ES LINEAL EN EL NUMERO DE COORDENADAS                   *)
(* ================================================================== *)
Theorem action_is_linear_in_coordinates
  (m : nat -> R) (s c : R) (a : nat -> R) (n : nat)
  (Hs : 0 < s) (Hc : 0 <= c) (Hm : forall j, Rabs (m j) <= c) :
  Rabs (bsum m s a n) <= INR (S n) * (c / s).
Proof.
  assert (Hstep : forall j, Rabs (m j / s * mytanh (a j)) <= c / s).
  { intro j. rewrite Rabs_mult.
    assert (Hq : Rabs (m j / s) = Rabs (m j) / s).
    { unfold Rdiv. rewrite Rabs_mult, (Rabs_Rinv s) by lra.
      rewrite (Rabs_right s) by lra. reflexivity. }
    rewrite Hq.
    assert (Ht : Rabs (mytanh (a j)) <= 1) by apply mytanh_abs_le_one.
    assert (Hpos : 0 <= Rabs (m j) / s).
    { unfold Rdiv. assert (0 <= Rabs (m j)) by apply Rabs_pos.
      assert (0 < / s) by (apply Rinv_0_lt_compat; lra). nra. }
    assert (Hmj : Rabs (m j) / s <= c / s).
    { unfold Rdiv. assert (0 < / s) by (apply Rinv_0_lt_compat; lra).
      pose proof (Hm j). nra. }
    nra. }
  apply sum_abs_le. intros i Hi. apply Hstep.
Qed.

(* ================================================================== *)
(*  EL CONTRASTE: LA ATENCION MULTIPLICA, LA ACCION SUMA              *)
(* ================================================================== *)
(* Misma estructura de producto de medida, dos efectos opuestos:
   - el PESO de un vertice es un PRODUCTO sobre coordenadas, luego la
     contencion crece EXPONENCIALMENTE (2^(n+1));
   - la CONDUCTA es una SUMA sobre coordenadas, luego la capacidad de
     accion crece solo LINEALMENTE ((n+1)*c/s).
   Esa es la razon estructural de la brecha.                         *)
Theorem attention_multiplies_action_adds
  (m : nat -> R) (s c : R) (a : nat -> R) (n : nat)
  (Hs : 0 < s) (Hc : 0 <= c) (Hm : forall j, Rabs (m j) <= c)
  (Ha : forall i, 0 <= a i) :
  Rabs (bsum m s a n) <= INR (S n) * (c / s)
  /\ / (1 / 2) ^ (S n) <= / cprod (fun i => marg_m (a i)) n.
Proof.
  split.
  - apply action_is_linear_in_coordinates; assumption.
  - apply all_minus_vertex_containment_at_least_two_pow; assumption.
Qed.
