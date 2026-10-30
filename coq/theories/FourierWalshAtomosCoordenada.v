(**********************************************************************)
(* Fourier-Walsh atomos por coordenada: el kernel de claves de cubo    *)
(* de la Proposicion 21(i) (Apendice L.4) como operador de ruido de    *)
(* Bonami-Beckner, capa de atomos.                                     *)
(*                                                                    *)
(* Contexto. Para la familia de claves de cubo C_j = s(j)/sqrt(n)     *)
(* (Proposicion 1/F.6, s(j) in {-1,+1}^n), el producto interno        *)
(* factoriza por coordenada:                                          *)
(*     alpha_j := <C_i*, C_j> = (1/n) sum_l s_l(istar) s_l(j),          *)
(*     exp(alpha_j/T) = prod_l exp(theta * s_l(istar) * s_l(j)),        *)
(*     theta := 1/(nT).                                              *)
(* La identidad central (Proposicion 21(i), derivada en prosa y      *)
(* verificada numericamente, n=2..7,9) es: para cualquier conjunto de *)
(* coordenadas S y su caracter de Walsh chi_S(x) := prod_{l in S}    *)
(* s_l(x),                                                           *)
(*     sum_j w_j(T) * chi_S(j) = tanh(theta)^{|S|} * chi_S(istar),      *)
(* que es la accion diagonal del operador de ruido T_rho (Bonami     *)
(* -Beckner), rho := tanh(1/(nT)), sobre el espectro de Fourier-Walsh *)
(* de la regla.                                                      *)
(*                                                                    *)
(* Este archivo mecaniza los ATOMOS por coordenada, la parte que se   *)
(* ve entera con algebra de una sola coordenada: la suma sobre los dos *)
(* valores b in {+1,-1} del peso exp(theta*a*b) por el caracter b     *)
(* (coordenada en S) o sin el caracter (coordenada fuera de S). Los   *)
(* dos atomos:                                                       *)
(*   - atomo par (l not in S):  sum_b exp(t*a*b)   = exp t + exp(-t) *)
(*   - atomo impar (l in S):    sum_b exp(t*a*b) b = a*(exp t-exp(-t)) *)
(* y el cociente normalizado cierra el lazo:                        *)
(*   [exp(ta)-exp(-ta)] / [exp t + exp(-t)] = a * mytanh(t),        *)
(* de modo que el producto sobre las coordenadas de S da             *)
(* chi_S(istar)*tanh(theta)^{|S|}, por Z = prod_l (2 cosh) -> el rho.  *)
(* La pieza que faltaba —ensamblar la suma sobre el cubo {-1,+1}^n   *)
(* completo via Fubini finito, indexado sobre coordenadas— se CERRO   *)
(* el 2026-09-24 en FourierWalshGeneralN.v (fwcube_fubini), y con     *)
(* ella el general n de la Proposicion 21(i)/(ii). Este archivo es la *)
(* capa de UNA coordenada sobre la que aquel se apoya, no una pieza   *)
(* suelta. La instancia n=2 ya esta en                                *)
(* ProductMeasureCubeKeysN2.v (Z2_factors, mean_coord1_is_tanh) y la  *)
(* instancia Regla 30 T=2 de la identidad completa en                  *)
(* Proposicion21iInstanciaRegla30.v.                                  *)
(*                                                                    *)
(* Alcance honesto. Son identidades algebraicas exactas de la capa    *)
(* rapida; no se prueba aqui que el ensamblaje sobre el cubo completa *)
(* (i), solo su nucleo por-coordenada. mytanh viene de                *)
(* HopfieldResidualInstability.v (la misma definicion que usan        *)
(* Proposicion21RuidoPositividad.v y ProductMeasureCubeKeysN2.v).     *)
(*                                                                    *)
(* Verificacion: 0 Admitted, check.sh (WASM) y coqc nativo codigo 0.  *)
(**********************************************************************)
Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Open Scope R_scope.

(* Atomo par: coordenada fuera de S. a in {+1,-1}; b in {+1,-1};
   sum_b exp(t*a*b) = exp(ta) + exp(-ta) = exp t + exp(-t). *)
Lemma atomo_par (a t : R) (Ha : a = 1 \/ a = -1) :
  exp (t * a) + exp (t * (- a)) = exp t + exp (- t).
Proof.
  destruct Ha as [Ha | Ha].
  - rewrite Ha. replace (t * 1) with (t) by ring.
    replace (t * - (1)) with (- t) by ring. reflexivity.
  - rewrite Ha. replace (t * -1) with (- t) by ring.
    replace (t * - (-1)) with (t) by ring. ring.
Qed.

(* Atomo impar: coordenada en S. sum_b exp(t*a*b) * b = exp(ta)-exp(-ta)
   (b=+1 contribuye exp(ta)*1, b=-1 contribuye exp(-ta)*(-1)). *)
Lemma atomo_impar (a t : R) (Ha : a = 1 \/ a = -1) :
  exp (t * a) - exp (t * (- a)) = a * (exp t - exp (- t)).
Proof.
  destruct Ha as [Ha | Ha].
  - rewrite Ha. replace (t * 1) with (t) by ring.
    replace (t * - (1)) with (- t) by ring. ring.
  - rewrite Ha. replace (t * -1) with (- t) by ring.
    replace (t * - (-1)) with (t) by ring. ring.
Qed.

(* Coche normalizado: la esperanza del caracter en una coordenada de S
   es a * tanh(t). Version por coordenada de
   sum_j w_j chi_S(j) = tanh^|S| chi_S(istar): cada coordenada de S
   contribuye a_l * mytanh(t). *)
Lemma cociente_atomo_impar (a t : R) (Ha : a = 1 \/ a = -1) :
  (exp (t * a) - exp (t * (- a))) / (exp t + exp (- t)) = a * mytanh t.
Proof.
  unfold mytanh.
  assert (Hnz : exp t + exp (- t) <> 0) by
    (apply Rgt_not_eq; pose proof (exp_pos t); pose proof (exp_pos (-t)); lra).
  destruct Ha as [Ha | Ha].
  - rewrite Ha. replace (t * 1) with (t) by ring.
    replace (t * - (1)) with (- t) by ring.
    rewrite Rmult_1_l. field; lra.
  - rewrite Ha. replace (t * -1) with (- t) by ring.
    replace (t * - (-1)) with (t) by ring.
    field; lra.
Qed.

(* Coche del atomo par: coordenada fuera de S, sin factor de caracter. *)
Lemma cociente_atomo_par (a t : R) (Ha : a = 1 \/ a = -1) :
  (exp (t * a) + exp (t * (- a))) / (exp t + exp (- t)) = 1.
Proof.
  assert (Hnz : exp t + exp (- t) <> 0) by
    (apply Rgt_not_eq; pose proof (exp_pos t); pose proof (exp_pos (-t)); lra).
  destruct Ha as [Ha | Ha].
  - rewrite Ha. replace (t * 1) with (t) by ring.
    replace (t * - (1)) with (- t) by ring. field; lra.
  - rewrite Ha. replace (t * -1) with (- t) by ring.
    replace (t * - (-1)) with (t) by ring. field; lra.
Qed.

(* Acotar mytanh t en (0,1) para t>0: lo que consume la lectura del
   operador de ruido como canal binario simetrico de Shannon
   (Nota, Apendice L.4): P := (1-rho)/2 in (0,1). *)
Lemma mytanh_upper_1 (t : R) (Ht : 0 < t) : mytanh t < 1.
Proof.
  unfold mytanh.
  assert (Hden : 0 < exp t + exp (-t)) by
    (pose proof (exp_pos t); pose proof (exp_pos (-t)); lra).
  assert (Hnt : exp t - exp (-t) < exp t + exp (-t)) by
    (pose proof (exp_pos t); pose proof (exp_pos (-t)); lra).
  pose proof (Rinv_0_lt_compat _ Hden) as Hinv.
  pose proof (Rmult_lt_compat_r (/ (exp t + exp (-t))) _ _ Hinv Hnt) as H2.
  unfold Rdiv.
  rewrite (Rinv_r (exp t + exp (-t))) in H2 by (apply Rgt_not_eq; exact Hden).
  exact H2.
Qed.

Lemma mytanh_between_0_1 (t : R) (Ht : 0 < t) :
  0 < mytanh t < 1.
Proof.
  split.
  - apply tanh_pos; exact Ht.
  - apply mytanh_upper_1; exact Ht.
Qed.

(* rho(t) = tanh(1/(nT)): el parametro. Sanity check in (0,1). *)
Lemma rho_pos_general (n T : R) (Hn : 0 < n) (HT : 0 < T) :
  0 < mytanh (1 / (n * T)).
Proof.
  apply tanh_pos.
  unfold Rdiv.
  rewrite Rmult_1_l.
  apply Rinv_0_lt_compat.
  apply Rmult_lt_0_compat; assumption.
Qed.

(* rho(t) > 0 para t > 0: la monotonia positiva que conduciria al
   caso (iii) T -> oo (el limite necesita pasar primero por la suma
   finita sobre el cubo, que cerro fwcube_fubini en
   FourierWalshGeneralN.v el 2026-09-24 -- no este lema). *)
Lemma rho_small_param_vanish (t : R) (Ht : 0 < t) :
  0 < mytanh t.
Proof. apply tanh_pos; exact Ht. Qed.
