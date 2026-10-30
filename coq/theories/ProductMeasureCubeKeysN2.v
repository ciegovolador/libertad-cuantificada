(**********************************************************************)
(* Medida producto sobre claves de cubo, instancia n=2.                *)
(*                                                                    *)
(* Contexto. Sobre la familia de claves del puente AC<->atencion       *)
(* (Proposicion 1 / F.6): C_j = s(j)/sqrt(n) con s(j) en {-1,+1}^n.    *)
(* El hallazgo (sources/medida-producto-claves-cubo-2026-09-03.md) es  *)
(* que el softmax sobre esas claves es EXACTAMENTE una medida          *)
(* producto: las coordenadas son independientes, con                   *)
(* E[s_l] = tanh(N_l/(T sqrt n)). Aca se mecaniza la instancia n=2,    *)
(* que es donde la factorizacion se ve entera con algebra finita.      *)
(*                                                                    *)
(* Lo que se prueba, con a_l := N_l/(T sqrt 2):                        *)
(*  - Z2_factors: la particion factoriza,                              *)
(*      Z = (e^a1 + e^-a1)(e^a2 + e^-a2).                              *)
(*    Es el corazon: toda la independencia sale de aca.                *)
(*  - weight_pp_factors: el peso de un vertice es el producto de sus   *)
(*    pesos marginales -- la definicion de independencia.              *)
(*  - mean_coord1_is_tanh: E[s_1] = mytanh a1, exactamente.            *)
(*  - behaviour_coord1_closed_form: con transporte diagonal            *)
(*    M = diag(m1,m2), la conducta es b_1 = (m1/sqrt 2) tanh(a1).      *)
(*    Es decir: la capa de atencion ES una capa tanh, no se le parece. *)
(*  - behaviour_coord1_decoupled: b_1 no depende de a2. El sistema se  *)
(*    parte en coordenadas independientes.                             *)
(*                                                                    *)
(* Por que importa. La Observacion 7 del paper ya tiene esta forma     *)
(* cerrada para R=2 (b = media + (DV/2) tanh(p/T)) y es el resultado   *)
(* NEGATIVO: ahi la estabilidad rapida falla para la recursion aditiva                  *)
(* (HopfieldResidualInstability.v). El desacople de arriba dice que el *)
(* sistema de cubo con M diagonal son n copias independientes de ese   *)
(* mismo sistema -- de modo que la maquinaria de R=2 aplica directo.   *)
(*                                                                    *)
(* Alcance honesto. Es n=2, no n general: la factorizacion general     *)
(* necesita un producto indexado sobre coordenadas, que este bundle    *)
(* Coq.Reals no tiene comodo (misma clase de laguna que bloquea el     *)
(* general n de la Proposicion 21). El transporte es diagonal; para M  *)
(* llena el desacople no vale. No se prueba nada sobre la dinamica ni  *)
(* sobre la estabilidad rapida: son identidades algebraicas exactas de la capa rapida.  *)
(*                                                                    *)
(* Reuso: mytanh viene de HopfieldResidualInstability.v -- la misma    *)
(* definicion que ya usa Proposicion21RuidoPositividad.v, a proposito. *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)
Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Open Scope R_scope.

(* Z, la partición sobre los 4 vértices de {-1,+1}^2, con a_l := N_l/(T*sqrt 2) *)
Definition Z2 (a1 a2 : R) : R :=
  exp (a1 + a2) + exp (a1 - a2) + exp (- a1 + a2) + exp (- a1 - a2).

(* el corazón: Z factoriza por coordenada *)
Lemma Z2_factors (a1 a2 : R) :
  Z2 a1 a2 = (exp a1 + exp (-a1)) * (exp a2 + exp (-a2)).
Proof.
  unfold Z2.
  rewrite exp_plus.
  replace (a1 - a2) with (a1 + (-a2)) by ring. rewrite exp_plus.
  replace (- a1 + a2) with ((-a1) + a2) by ring. rewrite exp_plus.
  replace (- a1 - a2) with ((-a1) + (-a2)) by ring. rewrite exp_plus.
  ring.
Qed.

Lemma cosh_factor_pos (a : R) : 0 < exp a + exp (-a).
Proof. pose proof (exp_pos a); pose proof (exp_pos (-a)); lra. Qed.

Lemma Z2_pos (a1 a2 : R) : 0 < Z2 a1 a2.
Proof.
  rewrite Z2_factors.
  apply Rmult_lt_0_compat; apply cosh_factor_pos.
Qed.

(* el peso del vértice (+,+) es el producto de los pesos marginales *)
Theorem weight_pp_factors (a1 a2 : R) :
  exp (a1 + a2) / Z2 a1 a2
  = (exp a1 / (exp a1 + exp (-a1))) * (exp a2 / (exp a2 + exp (-a2))).
Proof.
  rewrite Z2_factors, exp_plus.
  pose proof (cosh_factor_pos a1) as H1.
  pose proof (cosh_factor_pos a2) as H2.
  field. split; lra.
Qed.

(* la media de la coordenada 1 es exactamente mytanh a1 *)
Theorem mean_coord1_is_tanh (a1 a2 : R) :
  (exp (a1 + a2) + exp (a1 - a2)) / Z2 a1 a2
  - (exp (- a1 + a2) + exp (- a1 - a2)) / Z2 a1 a2
  = mytanh a1.
Proof.
  unfold mytanh.
  rewrite Z2_factors.
  rewrite exp_plus.
  replace (a1 - a2) with (a1 + (-a2)) by ring. rewrite exp_plus.
  replace (- a1 + a2) with ((-a1) + a2) by ring. rewrite exp_plus.
  replace (- a1 - a2) with ((-a1) + (-a2)) by ring. rewrite exp_plus.
  pose proof (cosh_factor_pos a1) as H1.
  pose proof (cosh_factor_pos a2) as H2.
  field. split; lra.
Qed.

(* conducta con transporte diagonal M = diag(m1,m2): b_1 = (m1/sqrt 2) * tanh a1.
   Las virtudes son V_j^(1) = m1 * s_1(j)/sqrt 2, luego b_1 = (m1/sqrt 2) E[s_1]. *)
Definition b1 (m1 s : R) (a1 a2 : R) : R :=
  m1 / s * ((exp (a1 + a2) + exp (a1 - a2)) / Z2 a1 a2
            - (exp (- a1 + a2) + exp (- a1 - a2)) / Z2 a1 a2).

Theorem behaviour_coord1_closed_form (m1 s a1 a2 : R) :
  b1 m1 s a1 a2 = m1 / s * mytanh a1.
Proof. unfold b1. rewrite mean_coord1_is_tanh. reflexivity. Qed.

(* y NO depende de a2: la coordenada 1 está desacoplada de la 2 *)
Corollary behaviour_coord1_decoupled (m1 s a1 a2 a2' : R) :
  b1 m1 s a1 a2 = b1 m1 s a1 a2'.
Proof. rewrite !behaviour_coord1_closed_form. reflexivity. Qed.
