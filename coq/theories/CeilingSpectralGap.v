(**********************************************************************)
(* EL TECHO DEL ACUERDO ES EL HUECO ESPECTRAL                          *)
(*                                                                    *)
(* AgreementCeiling.v factorizo el techo como                          *)
(*        techo = |eb| * (1 - |1-lam|) / eta                           *)
(* y llamo al factor del medio "margen dinamico", diciendo que tiene   *)
(* la forma 1-gamma del nucleo. Esto lo vuelve una IDENTIDAD, no una   *)
(* analogia.                                                           *)
(*                                                                    *)
(* SelfDistillationSpectrum.v probo que el bloque EMA tiene espectro   *)
(* exactamente {1, 1-(lam+beta)}: la direccion de consenso es neutra   *)
(* y la otra contrae por |1-(lam+beta)|. El margen de esa direccion    *)
(* es sgap = 1 - |1-(lam+beta)|.                                       *)
(*                                                                    *)
(* LA PIEZA QUE LO HACE NO TRIVIAL: beta = 0 no es una                 *)
(* especializacion elegida para que cierre. Es exactamente el regimen  *)
(* de TEACHER CONGELADO que el mapa acoplado ya supone                 *)
(* (mapP = (1-lam)p + lam*pbar + eta*b, con pbar constante). O sea que *)
(* el margen que aparece en el techo es el hueco espectral EVALUADO    *)
(* DONDE EL MODELO YA ESTABA.                                          *)
(*                                                                    *)
(* De ahi:                                                             *)
(*  - `ceiling_is_spectral`: techo = |eb| * sgap(lam,0) / eta. El      *)
(*    techo del acuerdo ES el hueco espectral, escalado por el entorno *)
(*    y dividido por la tasa.                                          *)
(*  - `ceiling_pos_iff_selfdistillation_contracts`: hay techo positivo *)
(*    EXACTAMENTE cuando la auto-destilacion contrae en la direccion   *)
(*    no-consenso, o sea 0 < lam < 2 — la misma tricotomia que         *)
(*    ema_contraction_iff, ahora leida como condicion de que dos       *)
(*    jugadores puedan acordar algo no nulo.                           *)
(*  - `unfreezing_buys_speed_not_ceiling`: descongelar al teacher      *)
(*    (beta > 0) mejora ESTRICTAMENTE el margen espectral y NO mueve   *)
(*    el techo, que se construye con el hueco a beta = 0. Compra       *)
(*    velocidad de convergencia al consenso, no capacidad de acuerdo.  *)
(*    (Y WeightedSmallGainEMA.v ya habia probado que descongelar       *)
(*    ademas ROMPE el small-gain en max-norm lisa: el mismo movimiento *)
(*    no da techo y si quita certificado.)                             *)
(*                                                                    *)
(* ALCANCE: escalar; el bloque EMA es el libre (sin conducta ni        *)
(* acoplamiento), asi que la identidad es entre el margen del criterio *)
(* del canal de valor y el hueco del bloque libre — no se afirma       *)
(* ninguna identidad con el lambda de la Definicion 5.                 *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.AgreementCeiling.
Require Import Libertad.SelfDistillationSpectrum.
Open Scope R_scope.

(* El MARGEN ESPECTRAL del bloque de auto-destilacion: el segundo
   autovalor es 1-(lam+beta) (ema_char_poly_factors), asi que el
   margen de la direccion NO consenso es 1 - |1-(lam+beta)|.        *)
Definition sgap (lam beta : R) : R := 1 - Rabs (1 - lam - beta).

(* beta = 0 NO es una especializacion arbitraria: es exactamente el
   regimen de TEACHER CONGELADO que el mapa acoplado ya supone
   (mapP = (1-lam)p + lam*pbar + eta*b, con pbar constante).        *)
Theorem margin_is_spectral_gap (lam : R) : dyn_margin lam = sgap lam 0.
Proof.
  unfold dyn_margin, sgap. replace (1 - lam - 0) with (1 - lam) by ring.
  reflexivity.
Qed.

(* EL TECHO ES EL HUECO ESPECTRAL, escalado por el entorno y
   dividido por la tasa.                                            *)
Theorem ceiling_is_spectral (eb lam eta : R) :
  ceiling eb lam eta = Rabs eb * sgap lam 0 / eta.
Proof.
  unfold ceiling, sgap. replace (1 - lam - 0) with (1 - lam) by ring.
  reflexivity.
Qed.

(* El techo del acuerdo es positivo EXACTAMENTE cuando la
   auto-destilacion contrae en la direccion no-consenso.            *)
Theorem ceiling_pos_iff_selfdistillation_contracts (eb lam eta : R)
  (Heb : eb <> 0) (Heta : 0 < eta) :
  0 < ceiling eb lam eta <-> 0 < lam < 2.
Proof.
  pose proof (ceiling_pos_iff eb lam eta Heb Heta) as Hc.
  pose proof (ema_contraction_iff lam 0) as Hs.
  replace (1 - lam - 0) with (1 - lam) in Hs by ring.
  split; intro H.
  - assert (Ha : Rabs (1 - lam) < 1) by (apply (proj1 Hc); exact H).
    assert (Hb : 0 < lam + 0 < 2) by (apply (proj1 Hs); exact Ha).
    lra.
  - assert (Hb : 0 < lam + 0 < 2) by lra.
    assert (Ha : Rabs (1 - lam) < 1) by (apply (proj2 Hs); exact Hb).
    apply (proj2 Hc); exact Ha.
Qed.

(* DESCONGELAR AL TEACHER COMPRA VELOCIDAD, NO TECHO.
   beta > 0 mejora ESTRICTAMENTE el margen espectral (converge mas
   rapido al consenso) y NO mueve el techo del acuerdo, que se
   construye con el hueco a beta = 0.                               *)
Theorem unfreezing_buys_speed_not_ceiling (eb lam eta beta : R)
  (Hb : 0 < beta) (Hl : 0 < lam) (H : lam + beta < 1) :
  sgap lam 0 < sgap lam beta
  /\ ceiling eb lam eta = Rabs eb * sgap lam 0 / eta.
Proof.
  split; [|apply ceiling_is_spectral].
  unfold sgap.
  assert (A : Rabs (1 - lam - 0) = 1 - lam).
  { replace (1 - lam - 0) with (1 - lam) by ring. apply Rabs_right; lra. }
  assert (B : Rabs (1 - lam - beta) = 1 - lam - beta) by (apply Rabs_right; lra).
  rewrite A, B. lra.
Qed.
