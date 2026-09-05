(**********************************************************************)
(* DE DONDE SALEN LOS SIGNOS OPUESTOS: LA PERSECUCION                  *)
(*                                                                    *)
(* RotationRequiresOppositeSigns.v dejo la pregunta bien planteada: la *)
(* rotacion pide b*c < 0, y la contencion —que es una asimetria de     *)
(* MAGNITUD— nunca lo da. Faltaba el origen del signo. Es la           *)
(* geometria de persecucion-huida, y sale sin ninguna maquinaria.      *)
(*                                                                    *)
(* Los dos jugadores responden al MISMO hueco (e - p): el perseguidor  *)
(* lo CIERRA, el que huye lo ABRE. Como p entra restando en el hueco,  *)
(* la respuesta cruzada del que huye lleva el signo dado vuelta:       *)
(*                                                                    *)
(*     b = +kP   (perseguidor responde a e)                           *)
(*     c = -kE   (el que huye responde a p, con signo opuesto)        *)
(*                                                                    *)
(* Las dos velocidades son AFINES en (p,e), asi que las entradas del   *)
(* Jacobiano son exactas y se prueban con `ring`, sin derivadas.       *)
(* De ahi b*c = -kP*kE < 0 y, con separacion diagonal chica,           *)
(* `pursuit_flight_rotates`.                                          *)
(*                                                                    *)
(* TERCER ORDEN — LOS DOS EJES JUNTOS, Y SE ESTORBAN.                  *)
(* Un perseguidor CONTENIDO tiene las dos cosas: signos opuestos (por  *)
(* la persecucion) y magnitudes asimetricas (por la contencion, con la *)
(* cruzada del contenido sobre el contenedor descontada por 1/R). El   *)
(* presupuesto de rotacion es entonces 4*Wv^2/R                        *)
(* (`contained_pursuit_budget`), que DECRECE con R                     *)
(* (`containment_suppresses_rotation`).                                *)
(*                                                                    *)
(*   LA CONTENCION NO SOLO NO CAUSA ROTACION: LA APAGA.                *)
(*                                                                    *)
(* Cuanto mas grande el entorno frente a la persona, mas se diluye el  *)
(* acoplamiento cruzado del contenido y mas dificil es sostener la     *)
(* persecucion. Los dos ejes de NUCLEO.md §15 (4quater) son            *)
(* independientes —ninguno implica al otro— y ademas ANTAGONICOS       *)
(* cuando estan los dos.                                              *)
(*                                                                    *)
(* ALCANCE: 2x2; velocidades afines en el hueco; el criterio es sobre  *)
(* el discriminante de un Jacobiano dado; el descuento 1/R se importa  *)
(* de la cadena de contencion.                                         *)
(*                                                                    *)
(* ACTUALIZADO el mismo dia: el ∅ que decia que esta instancia estaba  *)
(* "declarada, no derivada del paper" se ESTRECHA. PursuitMarginBridge *)
(* .v prueba que, instanciando la curva de reaccion de Pursuit.v con   *)
(* pendiente g := kE/kP, el coeficiente del hueco de esta instancia es *)
(* exactamente -kP * margin(g) — el `margin` de Pursuit.v, aplicado, y *)
(* la tricotomia de NUCLEO.md §4 se reproduce exacta. Lo que sigue     *)
(* siendo eleccion de modelo es que la curva de reaccion sea AFIN, no  *)
(* el puente.                                                          *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.RotationRequiresOppositeSigns.
Open Scope R_scope.

(* PERSECUCION-HUIDA. Los dos jugadores responden al MISMO hueco
   (e - p): el perseguidor lo CIERRA, el que huye lo ABRE. Ambas
   respuestas son afines en (p,e), asi que las entradas del Jacobiano
   son exactas, sin maquinaria de derivadas.                         *)
Definition velP (kP p e : R) : R := kP * (e - p).
Definition velE (kE p e : R) : R := kE * (e - p).

(* Respuesta CRUZADA del perseguidor al que huye: coeficiente +kP. *)
Theorem pursuit_cross_response (kP p e e' : R) :
  velP kP p e' - velP kP p e = kP * (e' - e).
Proof. unfold velP. ring. Qed.

(* Respuesta CRUZADA del que huye al perseguidor: coeficiente -kE.
   El signo se da vuelta porque p entra restando en el hueco.        *)
Theorem flight_cross_response (kE p p' e : R) :
  velE kE p' e - velE kE p e = (- kE) * (p' - p).
Proof. unfold velE. ring. Qed.

(* DE AHI EL SIGNO OPUESTO, que es justo lo que la contencion no daba. *)
Theorem pursuit_flight_opposite_signs (kP kE : R) (HP : 0 < kP) (HE : 0 < kE) :
  kP * (- kE) < 0.
Proof. nra. Qed.

(* Y ENTONCES SI PUEDE ROTAR, si la separacion diagonal es chica. *)
Theorem pursuit_flight_rotates (a d kP kE : R)
  (HP : 0 < kP) (HE : 0 < kE)
  (Hdiag : (a - d) * (a - d) < 4 * (kP * kE)) :
  disc a kP (- kE) d < 0.
Proof.
  apply opposite_signs_rotate_if_diagonal_close.
  - apply pursuit_flight_opposite_signs; assumption.
  - nra.
Qed.

(* --- TERCER ORDEN: LOS DOS EJES JUNTOS --- *)
(* Un perseguidor CONTENIDO: signos opuestos (persecucion) Y
   magnitudes asimetricas (contencion, la cruzada del contenido sobre
   el contenedor descontada por 1/R). El presupuesto de rotacion es
   4*|b*c| = 4*Wv^2/R, que DECRECE con R.                            *)
Theorem contained_pursuit_budget (Wv Rr : R) (HR : 0 < Rr) :
  disc 0 Wv (- (Wv / Rr)) 0 = - (4 * (Wv * Wv / Rr)).
Proof. unfold disc. field. lra. Qed.

(* LA CONTENCION SUPRIME LA ROTACION: a mas entorno, menos
   presupuesto. El acoplamiento cruzado del contenido se diluye y la
   persecucion se apaga.                                             *)
Theorem containment_suppresses_rotation (Wv R1 R2 : R)
  (HW : Wv <> 0) (H1 : 0 < R1) (H2 : R1 < R2) :
  Wv * Wv / R2 < Wv * Wv / R1.
Proof.
  assert (HW2 : 0 < Wv * Wv).
  { destruct (Rtotal_order Wv 0) as [Ha|[Ha|Ha]].
    - nra.
    - exfalso; apply HW; exact Ha.
    - nra. }
  assert (H2p : 0 < R2) by lra.
  assert (Hinv : / R2 < / R1) by (apply Rinv_lt_contravar; nra).
  assert (Hi1 : 0 < / R1) by (apply Rinv_0_lt_compat; exact H1).
  unfold Rdiv. nra.
Qed.
