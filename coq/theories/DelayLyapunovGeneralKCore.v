(**********************************************************************)
(* NUCLEO DE LA INDUCCION GENERAL-k DEL CERTIFICADO DE LYAPUNOV        *)
(*                                                                    *)
(* Objetivo §3.b item 1 del handoff: "forma cerrada general-k del      *)
(* certificado -- induccion sobre la dimension en Coq... no se         *)
(* intenta". Este archivo hace la MATEMATICA de esa induccion. Lo que  *)
(* queda es contabilidad de sumas, y se dice cual exactamente.         *)
(*                                                                    *)
(* LA FORMA CERRADA (derivada resolviendo A^T P A - P = -4rho(1-rho)   *)
(* e0 e0^T en aritmetica racional exacta, verificada para k=1..12; ver *)
(* sources/lyapunov-retardo-forma-cerrada-general-k-2026-09-04.md):    *)
(*                                                                    *)
(*   P[0][0] = 1 + k*rho                                              *)
(*   P[0][j] = rho*(-1 + (k+2-2j)*rho)                                *)
(*   P[i][j] = rho^2*(1 + (k-2|j-i|)*rho)                             *)
(*                                                                    *)
(* PIEZA 1 -- LA ESTRUCTURA. `Pmat_toeplitz`: sobre los indices de     *)
(* retardo el certificado es TOEPLITZ (depende solo de j-i), luego es  *)
(* invariante al shift. Eso es lo que hace que el desplazamiento del   *)
(* estado telescope: la sub-matriz de retardos se reproduce a si misma *)
(* corrida un lugar.                                                   *)
(*                                                                    *)
(* PIEZA 2 -- LAS CINCO CANCELACIONES. Expandiendo V(step x) - V(x) y  *)
(* agrupando por monomio, TODO se cancela salvo el termino en x_0^2, y *)
(* cada cancelacion es una identidad polinomial exacta en rho y k:     *)
(*                                                                    *)
(*   x_0*x_m  (1<=m<=k-1)  `cross_x0_xm_cancels`      -> 0            *)
(*   x_i*x_k  (1<=i<=k-1)  `cross_xi_xk_cancels`      -> 0            *)
(*   x_k^2                 `xk_squared_cancels`       -> 0            *)
(*   x_0*x_k               `cross_x0_xk_cancels`      -> 0            *)
(*   x_0^2                 `x0_squared_gives_decrement` -> -4rho(1-rho)*)
(*                                                                    *)
(* Las cinco cierran con `ring`, y son GENERALES EN k (kk es un real   *)
(* cualquiera, los indices ya pasados a real). O sea: la razon por la  *)
(* que el decremento vale para todo k esta probada.                    *)
(*                                                                    *)
(* LO QUE FALTA, dicho exacto y sin suavizar: ensamblar esto en el     *)
(* enunciado                                                           *)
(*     V_k(step x) = V_k(x) - 4*rho*(1-rho)*(x 0)^2                    *)
(* con V_k := suma doble de Pmat. Eso pide plomeria de `sum_f_R0`      *)
(* -- separar el indice 0, separar el indice k, y reindexar la suma    *)
(* desplazada -- y NO esta hecho. Es mecanica, no matematica: las      *)
(* identidades que la hacen verdadera son las cinco de arriba, ya      *)
(* probadas. No afirmar que la induccion general-k esta cerrada.       *)
(*                                                                    *)
(* Los escalones concretos k=1,2,3 si estan mecanizados completos, en  *)
(* SatiatedDelayLyapunovK1/K2/K3.v.                                    *)
(*                                                                    *)
(* ACTUALIZACION 2026-09-05 -- YA ESTA CERRADA.                        *)
(* DelayLyapunovGeneralKClosed.v hace el ensamblaje que este parrafo   *)
(* daba por no hecho: `delay_lyapunov_decrement_general_k` vale para   *)
(* todo k >= 1. Las cinco identidades de abajo son, literalmente, lo   *)
(* que lo cierra. El parrafo "LO QUE FALTA" de arriba ya no rige; se   *)
(* deja como estaba porque describe correctamente el estado en que     *)
(* este archivo se escribio.                                           *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra Lia.
Open Scope R_scope.

(* Estado x : nat -> R, con x 0 = valor actual y x i = retardo de i pasos.
   kk = INR k. Coeficientes del certificado, forma cerrada derivada. *)
Definition Pmat (rho kk : R) (i j : nat) : R :=
  match i, j with
  | O, O => 1 + kk * rho
  | O, S _ => rho * (-1 + (kk + 2 - 2 * INR j) * rho)
  | S _, O => rho * (-1 + (kk + 2 - 2 * INR i) * rho)
  | S _, S _ => rho * rho * (1 + (kk - 2 * Rabs (INR j - INR i)) * rho)
  end.

Lemma Pmat_sym (rho kk : R) (i j : nat) : Pmat rho kk i j = Pmat rho kk j i.
Proof.
  destruct i as [|i']; destruct j as [|j']; simpl; try reflexivity.
  rewrite Rabs_minus_sym. reflexivity.
Qed.

(* LA PIEZA ESTRUCTURAL: sobre los indices de retardo el certificado es
   TOEPLITZ -- depende solo de j-i -- y por eso es invariante al shift. *)
Lemma INR_shift_diff (i j : nat) :
  INR (S (S j)) - INR (S (S i)) = INR (S j) - INR (S i).
Proof. rewrite (S_INR (S j)), (S_INR (S i)). ring. Qed.

Lemma Pmat_toeplitz (rho kk : R) (i j : nat) :
  Pmat rho kk (S (S i)) (S (S j)) = Pmat rho kk (S i) (S j).
Proof.
  cbn [Pmat]. rewrite INR_shift_diff. reflexivity.
Qed.

(* El paso del canal retardado: empuja el valor nuevo y descarta el mas viejo. *)
Definition step (rho : R) (k : nat) (x : nat -> R) : nat -> R :=
  fun i => match i with
           | O => (1 - rho) * x O - rho * x k
           | S j => x j
           end.

Lemma step_O (rho : R) (k : nat) (x : nat -> R) :
  step rho k x O = (1 - rho) * x O - rho * x k.
Proof. reflexivity. Qed.

Lemma step_S (rho : R) (k : nat) (x : nat -> R) (j : nat) :
  step rho k x (S j) = x j.
Proof. reflexivity. Qed.

(* ================================================================== *)
(*  EL NUCLEO ALGEBRAICO DEL DECREMENTO GENERAL-k                     *)
(* ================================================================== *)
(* Los coeficientes, como funciones de reales (kk = INR k, indices ya
   pasados a real). El decremento entero se reduce a CINCO identidades
   puntuales entre ellos.                                            *)
Definition p00 (rho kk : R) : R := 1 + kk * rho.
Definition p0j (rho kk j : R) : R := rho * (-1 + (kk + 2 - 2 * j) * rho).
Definition pij (rho kk m : R) : R := rho * rho * (1 + (kk - 2 * m) * rho).

(* (1) Los terminos x_0*x_m (1 <= m <= k-1) se CANCELAN. *)
Lemma cross_x0_xm_cancels (rho kk m : R) :
  pij rho kk m + (1 - rho) * p0j rho kk (m + 1) - p0j rho kk m = 0.
Proof. unfold pij, p0j. ring. Qed.

(* (2) Los terminos x_i*x_k (1 <= i <= k-1) se CANCELAN. *)
Lemma cross_xi_xk_cancels (rho kk i : R) :
  pij rho kk (kk - i) + rho * p0j rho kk (i + 1) = 0.
Proof. unfold pij, p0j. ring. Qed.

(* (3) Los terminos x_k^2 se CANCELAN. *)
Lemma xk_squared_cancels (rho kk : R) :
  p00 rho kk * (rho * rho) - pij rho kk 0 = 0.
Proof. unfold p00, pij. ring. Qed.

(* (4) Los terminos x_0*x_k se CANCELAN. *)
Lemma cross_x0_xk_cancels (rho kk : R) :
  - (2 * rho * (1 - rho)) * p00 rho kk
  - 2 * rho * p0j rho kk 1
  - 2 * p0j rho kk kk = 0.
Proof. unfold p00, p0j. ring. Qed.

(* (5) Y el termino x_0^2 deja EXACTAMENTE el decremento -4*rho*(1-rho). *)
Lemma x0_squared_gives_decrement (rho kk : R) :
  p00 rho kk * ((1 - rho) * (1 - rho))
  + pij rho kk 0
  + 2 * (1 - rho) * p0j rho kk 1
  - p00 rho kk
  = - (4 * rho * (1 - rho)).
Proof. unfold p00, p0j, pij. ring. Qed.
