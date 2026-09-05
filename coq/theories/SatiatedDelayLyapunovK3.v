(**********************************************************************)
(* SatiatedDelayLyapunovK3.v                                          *)
(*                                                                    *)
(* El canal retardado de la rama saciada (ver SatiatedDelayedGeneralK  *)
(* .v), k = 3:                                                        *)
(*                                                                    *)
(*     d_{t+1} = (1-rho)*d_t - rho*d_{t-3},    0 < rho < 1            *)
(*                                                                    *)
(* Tercer escalon del certificado de Lyapunov en forma cerrada, tras   *)
(* k=1 (SatiatedDelayLyapunovK1.v, 18 Qed) y k=2                       *)
(* (SatiatedDelayLyapunovK2.v, 7 Lemma).                              *)
(*                                                                    *)
(* DE DONDE SALE ESTE V3 — y es lo que cambia respecto de los dos     *)
(* escalones anteriores. No se adivino: se DERIVO. El certificado es   *)
(* la solucion UNICA de la ecuacion de Lyapunov discreta              *)
(*     A^T P A - P = -4*rho*(1-rho) * e0 e0^T,                        *)
(* que se resolvio en aritmetica racional EXACTA y se interpolo en     *)
(* rho, dando la forma cerrada general-k                              *)
(*                                                                    *)
(*   P[0][0]   = 1 + k*rho                                            *)
(*   P[0][j]   = rho*(-1 + (k+2-2j)*rho)          (1 <= j <= k)       *)
(*   P[i][j]   = rho^2*(1 + (k-2*(j-i))*rho)      (1 <= i <= j <= k)  *)
(*                                                                    *)
(* verificada contra la solucion exacta para k = 1..12 y contra la     *)
(* identidad de decremento para k = 1..8. Los V1 y V2 ya existentes    *)
(* son EXACTAMENTE los casos k=1 y k=2 de esa formula — comprobado,    *)
(* no supuesto. Detalle en                                             *)
(* sources/lyapunov-retardo-forma-cerrada-general-k-2026-09-04.md.    *)
(*                                                                    *)
(* Este archivo instancia k=3 y lo verifica en Coq, que es una         *)
(* comprobacion INDEPENDIENTE de la formula dentro del asistente y no  *)
(* solo en el CAS.                                                     *)
(*                                                                    *)
(* LO QUE SIGUE ABIERTO, sin suavizar: la INDUCCION general-k en Coq   *)
(* (§3.b item 1 del handoff) sigue sin hacerse. Lo que cambio es que   *)
(* ahora tiene un objetivo EXACTO y verificado en vez de un patron     *)
(* derivado a mano, y que la reformulacion por sumas de prefijos       *)
(* (ver el doc) da una ruta con una sola suma en vez de la doble.      *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.


(* k=3, instanciado desde la forma cerrada general-k derivada y
   verificada exactamente contra la ecuacion de Lyapunov. *)
Definition SatiatedDelayV3 (rho a b c d : R) : R :=
  (1 + 3 * rho) * (a * a)
  + (rho * rho) * (1 + 3 * rho) * (b * b)
  + (rho * rho) * (1 + 3 * rho) * (c * c)
  + (rho * rho) * (1 + 3 * rho) * (d * d)
  + 2 * (- rho + 3 * (rho * rho)) * a * b
  + 2 * (- rho + rho * rho) * a * c
  + 2 * (- rho - rho * rho) * a * d
  + 2 * (rho * rho) * (1 + rho) * b * c
  + 2 * (rho * rho) * (1 - rho) * b * d
  + 2 * (rho * rho) * (1 + rho) * c * d.

Definition SatiatedDelayMap3 (rho a b c d : R) : R :=
  (1 - rho) * a - rho * d.

Lemma delay_map_lyapunov_decrement3 (rho a b c d : R) :
  0 < rho -> rho < 1 ->
  SatiatedDelayV3 rho (SatiatedDelayMap3 rho a b c d) a b c
  = SatiatedDelayV3 rho a b c d - 4 * rho * (1 - rho) * (a * a).
Proof.
  intros Hrho0 Hrho1.
  unfold SatiatedDelayV3, SatiatedDelayMap3.
  nra.
Qed.

Lemma delay_map_lyapunov_decreasing3 (rho a b c d : R) :
  0 < rho -> rho < 1 ->
  SatiatedDelayV3 rho (SatiatedDelayMap3 rho a b c d) a b c
  <= SatiatedDelayV3 rho a b c d.
Proof.
  intros Hrho0 Hrho1.
  rewrite delay_map_lyapunov_decrement3 by assumption.
  assert (Hq : 0 <= 4 * rho * (1 - rho) * (a * a)).
  { assert (H1 : 0 <= 4 * rho * (1 - rho)) by nra.
    assert (H2 : 0 <= a * a) by nra. nra. }
  lra.
Qed.

Lemma delay_map_lyapunov_conserved3_rho_eq_one (a b c d : R) :
  SatiatedDelayV3 1 (SatiatedDelayMap3 1 a b c d) a b c
  = SatiatedDelayV3 1 a b c d.
Proof. unfold SatiatedDelayV3, SatiatedDelayMap3. ring. Qed.
