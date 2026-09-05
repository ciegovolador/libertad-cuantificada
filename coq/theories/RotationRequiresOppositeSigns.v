(**********************************************************************)
(* LA ROTACION PIDE SIGNOS OPUESTOS — Y ESO CORRIGE UNA LECTURA        *)
(*                                                                    *)
(* ContainmentForcesRotation.v probo que la contencion fuerza parte    *)
(* ANTISIMETRICA no nula, y dejo anotada —marcada como IMPORTADA y NO  *)
(* verificada— la lectura de que eso daria el regimen rotacional       *)
(* (Reina Roja). Este archivo cierra esa identificacion. El resultado  *)
(* es que la lectura era DEMASIADO FUERTE, y conviene decirlo derecho. *)
(*                                                                    *)
(* En 2x2 la identificacion no es vocabulario: es el DISCRIMINANTE.    *)
(* Con J = [[a,b],[c,d]] hay autovalores complejos (espiral, rotacion) *)
(* exactamente cuando disc = (a-d)^2 + 4bc < 0. Y como                 *)
(* s^2 - alpha^2 = b*c (con s la parte simetrica fuera de diagonal y   *)
(* alpha la antisimetrica), `rotational_iff` da el criterio exacto:    *)
(*                                                                    *)
(*     rotacion  <->  alpha^2 > s^2 + ((a-d)/2)^2                      *)
(*                                                                    *)
(* O sea: la antisimetria tiene que SUPERAR a la simetrica mas la      *)
(* separacion diagonal. Que sea NO NULA no alcanza ni de lejos.        *)
(*                                                                    *)
(* LA CORRECCION. Si las dos ganancias cruzadas tienen el MISMO signo, *)
(* entonces b*c > 0 y el discriminante es POSITIVO: autovalores        *)
(* REALES, sin rotacion, por grande que sea la antisimetria            *)
(* (`same_sign_cross_no_rotation`). Y el reparto de la contencion      *)
(* —Wv y Wv/R— es justamente de mismo signo, con producto Wv^2/R > 0,  *)
(* asi que `containment_same_sign_never_rotates`: la contencion NUNCA  *)
(* produce rotacion por si sola, PARA NINGUN R.                        *)
(*                                                                    *)
(* Lo que si hace falta es `rotation_requires_opposite_signs`: b*c < 0,*)
(* o sea las dos cruzadas con signos OPUESTOS — uno atraido y el otro  *)
(* repelido. Esa es la estructura de PERSECUCION, y la contencion sola *)
(* no la provee: hay que ponerla aparte.                               *)
(*                                                                    *)
(* BALANCE HONESTO de lo que sobrevive de ContainmentForcesRotation.v: *)
(* sobrevive INTACTO el hecho matricial (contencion ==> alpha =/= 0) y *)
(* la formula de la fraccion. Se RETIRA la lectura "la contencion      *)
(* fuerza el regimen Reina Roja": es falsa a signo comun. La condicion *)
(* Reina Roja es una condicion de SIGNO sobre las cruzadas, no de      *)
(* tamano sobre la antisimetria.                                       *)
(*                                                                    *)
(* PUENTE AL VOCABULARIO DEL PROYECTO. RedQueenIndependence.v escribe *)
(* el discriminante como tr^2 - 4*det. Es LA MISMA cantidad:          *)
(* (a-d)^2 + 4bc = (a+d)^2 - 4(ad-bc), identidad de anillo            *)
(* (`disc_tr_det_agree`). Luego `trace_det_rotation_iff`: el criterio *)
(* de antisimetria ES la condicion de discriminante que el proyecto   *)
(* ya usaba, y `trace_det_rotation_implies_opposite_signs`: TODO      *)
(* regimen rotacional tiene las dos entradas fuera de diagonal de     *)
(* signo opuesto.                                                     *)
(*                                                                    *)
(* CUIDADO QUE CASI SE ESCAPA: el testigo RR2 de RedQueenIndependence *)
(* .v es a0 = -11/10, c0 = 9/10 — de signos opuestos, lo cual INVITA  *)
(* a leerlo como confirmacion. NO lo es: a0 y c0 ahi son PARAMETROS   *)
(* del modelo LQ, no las entradas fuera de diagonal del Jacobiano.    *)
(* Son objetos distintos y la relacion entre ellos no esta            *)
(* establecida. Se comprobo ademas que RR2_LQ admite a0*c0 > 0 (p.ej. *)
(* a0 = 1/10, c0 = 21/10 cumple traza <= 0, discriminante < 0 y       *)
(* admisibilidad), asi que la lectura habria sido FALSA. El puente    *)
(* honesto es el del discriminante, no el de los parametros.          *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.ContainmentForcesRotation.
Open Scope R_scope.

Definition disc (a b c d : R) : R := (a - d) * (a - d) + 4 * (b * c).

Lemma diag_sq_nonneg (a d : R) : 0 <= (a - d) * (a - d).
Proof. destruct (Rle_lt_dec 0 (a - d)) as [Hp|Hn]; nra. Qed.

Theorem disc_via_sym_antisym (a b c d : R) :
  disc a b c d
  = (a - d) * (a - d)
    + 4 * (sym_off b c * sym_off b c - antisym_off b c * antisym_off b c).
Proof. unfold disc, sym_off, antisym_off. field. Qed.

Theorem rotational_iff (a b c d : R) :
  disc a b c d < 0
  <-> antisym_off b c * antisym_off b c
      > sym_off b c * sym_off b c + (a - d) / 2 * ((a - d) / 2).
Proof.
  pose proof (disc_via_sym_antisym a b c d) as Hid.
  unfold disc in *. unfold sym_off, antisym_off in *.
  split; intro H; lra.
Qed.

Theorem same_sign_cross_no_rotation (a b c d : R) (H : 0 < b * c) :
  0 < disc a b c d.
Proof.
  unfold disc. pose proof (diag_sq_nonneg a d). lra.
Qed.

Theorem rotation_requires_opposite_signs (a b c d : R) (H : disc a b c d < 0) :
  b * c < 0.
Proof.
  unfold disc in H. pose proof (diag_sq_nonneg a d). lra.
Qed.

Theorem containment_same_sign_never_rotates (a d Wv Rr : R)
  (HW : Wv <> 0) (HR : 0 < Rr) :
  0 < disc a Wv (Wv / Rr) d.
Proof.
  apply same_sign_cross_no_rotation.
  assert (HW2 : 0 < Wv * Wv).
  { destruct (Rtotal_order Wv 0) as [H1|[H1|H1]].
    - nra.
    - exfalso; apply HW; exact H1.
    - nra. }
  assert (Hiv : 0 < / Rr) by (apply Rinv_0_lt_compat; exact HR).
  assert (Hprod : 0 < Wv * Wv * / Rr) by nra.
  unfold Rdiv. lra.
Qed.

Theorem opposite_signs_rotate_if_diagonal_close (a d b c : R)
  (Hbc : b * c < 0) (Hdiag : (a - d) * (a - d) < - (4 * (b * c))) :
  disc a b c d < 0.
Proof. unfold disc. lra. Qed.

(* El proyecto escribe el discriminante como tr^2 - 4*det
   (RedQueenIndependence.v, discJ_lq). Es LA MISMA cantidad:
   (a-d)^2 + 4bc = (a+d)^2 - 4(ad - bc).  Identidad de anillo.      *)
Theorem disc_tr_det_agree (a b c d : R) :
  disc a b c d = (a + d) * (a + d) - 4 * (a * d - b * c).
Proof. unfold disc. ring. Qed.

(* Luego el criterio de antisimetria ES la condicion de discriminante
   que el proyecto ya usaba para el regimen rotacional.              *)
Theorem trace_det_rotation_iff (a b c d : R) :
  (a + d) * (a + d) - 4 * (a * d - b * c) < 0
  <-> antisym_off b c * antisym_off b c
      > sym_off b c * sym_off b c + (a - d) / 2 * ((a - d) / 2).
Proof.
  rewrite <- disc_tr_det_agree. apply rotational_iff.
Qed.

(* Y EN GENERAL: todo regimen rotacional (tr^2 < 4 det) tiene las dos
   entradas fuera de diagonal de SIGNO OPUESTO.                      *)
Theorem trace_det_rotation_implies_opposite_signs (a b c d : R)
  (H : (a + d) * (a + d) < 4 * (a * d - b * c)) :
  b * c < 0.
Proof.
  apply (rotation_requires_opposite_signs a b c d).
  rewrite disc_tr_det_agree. lra.
Qed.

(* --- PUENTE A LA TEORIA DE JUEGOS (Monderer-Shapley 1996) ---
   Un juego suave tiene FUNCION POTENCIAL exactamente cuando las
   derivadas cruzadas coinciden. En dinamica de gradiente eso es
   b = c, o sea ANTISIMETRIA NULA. Luego la parte antisimetrica ES
   la obstruccion a que el juego sea un juego potencial — y la
   rotacion, que pide b*c < 0, pide ademas que las cruzadas tengan
   SIGNO OPUESTO, o sea estar lo mas lejos posible del potencial.  *)
Theorem potential_iff_no_antisymmetry (b c : R) :
  antisym_off b c = 0 <-> b = c.
Proof. unfold antisym_off. split; intro H; lra. Qed.

Theorem rotation_excludes_potential (a b c d : R) (H : disc a b c d < 0) :
  antisym_off b c <> 0.
Proof.
  intro Hz.
  assert (Hbc : b = c) by (apply (proj1 (potential_iff_no_antisymmetry b c)); exact Hz).
  assert (Hneg : b * c < 0) by (apply (rotation_requires_opposite_signs a b c d); exact H).
  subst c. nra.
Qed.
