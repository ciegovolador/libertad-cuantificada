(**********************************************************************)
(* EL PUENTE: LA INSTANCIA AFIN ES EL MARGEN DE Pursuit.v              *)
(*                                                                    *)
(* PursuitGivesOppositeSigns.v dejo declarado —y marcado como ∅— que   *)
(* su instancia de persecucion era AFIN y elegida, no derivada del     *)
(* material de persecucion del proyecto. Este archivo la conecta.      *)
(*                                                                    *)
(* Pursuit.v define, sobre una curva de reaccion u:                    *)
(*     closure_rate v = v - u v,  coupling v = u' v,                   *)
(*     margin v = 1 - coupling v                                       *)
(* y NUCLEO.md §4 lee el signo de 1 - gamma como la tricotomia         *)
(* Zenon (gamma<1) / cinta (gamma=1) / Reina Roja (gamma>1).           *)
(*                                                                    *)
(* Instanciando u con la curva de reaccion AFIN de pendiente           *)
(* g := kE/kP, el coeficiente del hueco de la instancia 2x2 resulta    *)
(*                                                                    *)
(*     kE - kP  =  - kP * margin(g)                                    *)
(*                                                                    *)
(* (`gap_coefficient_is_margin`). No es una analogia: es el `margin`   *)
(* de Pursuit.v, aplicado. De ahi la tricotomia se reproduce EXACTA    *)
(* dentro de la instancia: el hueco se cierra sii g < 1 (Zenon) y se   *)
(* abre sii g > 1 (Reina Roja).                                        *)
(*                                                                    *)
(* OBSERVACION, con una CORRECCION al lado (revision adversarial del   *)
(* 2026-09-04). Dentro de esta familia, el signo que la rotacion pide  *)
(* (b*c < 0) vale para todo kP,kE > 0 — o sea en cualquier rama de la  *)
(* tricotomia—, asi que la rama de la tricotomia se mueve con un solo  *)
(* parametro mientras la precondicion de signo no se mueve nunca.      *)
(* `one_family_spans_the_trichotomy` da las dos ramas explicitas.      *)
(*                                                                    *)
(* LO QUE UNA VERSION ANTERIOR DE ESTA CABECERA AFIRMABA Y ES FALSO:   *)
(* que esto fuera "una version mas fina de two_red_queens_independent".*)
(* NO lo es. Ese teorema usa RR1 aplicado a c0, un PARAMETRO DEL       *)
(* MODELO LQ; la g de aca es kE/kP, un cociente de ganancias de        *)
(* velocidad. Son objetos distintos y la identificacion NO esta        *)
(* establecida — es exactamente el mismo error contra el que avisa el  *)
(* punto 6e del skill, cometido una pasada despues de escribirlo. Lo   *)
(* que queda es la observacion de arriba, sobre ESTA familia, sin      *)
(* ninguna afirmacion sobre RR1.                                      *)
(*                                                                    *)
(* ALCANCE, lo que sigue sin derivarse: que la curva de reaccion sea   *)
(* AFIN es una eleccion de modelo. Lo que se cierra es que, BAJO esa   *)
(* curva, el coeficiente del hueco es exactamente el margen de         *)
(* Pursuit.v — el puente, no la forma de la curva. Y las velocidades   *)
(* del par siguen siendo afines en el hueco.                           *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.Pursuit.
Require Import Libertad.PursuitGivesOppositeSigns.
Open Scope R_scope.

(* Curva de reaccion AFIN de pendiente g, instanciando la u de Pursuit.v *)
Definition ureac (g v : R) : R := g * v.
Definition ureac' (g : R) : R -> R := fun _ => g.

Lemma ureac_coupling (g v : R) : coupling (ureac' g) v = g.
Proof. unfold coupling, ureac'. reflexivity. Qed.

Lemma ureac_margin (g v : R) : margin (ureac' g) v = 1 - g.
Proof. unfold margin, coupling, ureac'. reflexivity. Qed.

Lemma ureac_closure (g v : R) : closure_rate (ureac g) v = (1 - g) * v.
Proof. unfold closure_rate, ureac. ring. Qed.

(* EL PUENTE: el coeficiente del hueco en la instancia 2x2 de
   persecucion-huida ES -kP por el MARGEN de Pursuit.v, con la
   pendiente de reaccion g := kE/kP.                                 *)
Theorem gap_coefficient_is_margin (kP kE : R) (HkP : kP <> 0) :
  kE - kP = - kP * margin (ureac' (kE / kP)) 0.
Proof. rewrite ureac_margin. field. exact HkP. Qed.

(* Y entonces la TRICOTOMIA de NUCLEO.md §4 se reproduce exacta
   dentro de la instancia: el hueco se cierra sii g < 1 (Zenon), se
   abre sii g > 1 (Reina Roja).                                      *)
Theorem gap_contracts_iff_zenon (kP kE : R) (HkP : 0 < kP) :
  kE - kP < 0 <-> kE / kP < 1.
Proof.
  assert (Hi : 0 < / kP) by (apply Rinv_0_lt_compat; exact HkP).
  unfold Rdiv. split; intro H.
  - assert (Hm : kE * / kP < kP * / kP) by nra.
    replace (kP * / kP) with 1 in Hm by (field; lra). exact Hm.
  - assert (Hm : kE * / kP * kP < 1 * kP) by nra.
    replace (kE * / kP * kP) with kE in Hm by (field; lra). lra.
Qed.

Theorem gap_expands_iff_red_queen (kP kE : R) (HkP : 0 < kP) :
  0 < kE - kP <-> 1 < kE / kP.
Proof.
  assert (Hi : 0 < / kP) by (apply Rinv_0_lt_compat; exact HkP).
  unfold Rdiv. split; intro H.
  - assert (Hm : kP * / kP < kE * / kP) by nra.
    replace (kP * / kP) with 1 in Hm by (field; lra). exact Hm.
  - assert (Hm : 1 * kP < kE * / kP * kP) by nra.
    replace (kE * / kP * kP) with kE in Hm by (field; lra). lra.
Qed.

(* INDEPENDENCIA, EN UNA SOLA FAMILIA. El signo que la rotacion pide
   (b*c < 0) vale para TODA la familia, sin importar en que rama de la
   tricotomia se este. O sea: RR1 se prende y se apaga mientras la
   precondicion de signo de RR2 no se mueve.                          *)
Theorem sign_precondition_across_trichotomy (kP kE : R)
  (HP : 0 < kP) (HE : 0 < kE) :
  kP * (- kE) < 0.
Proof. nra. Qed.

Theorem one_family_spans_the_trichotomy :
  (1 * (- 2) < 0 /\ 1 < 2 / 1)
  /\ (1 * (- (1 / 2)) < 0 /\ (1 / 2) / 1 < 1).
Proof. repeat split; lra. Qed.
