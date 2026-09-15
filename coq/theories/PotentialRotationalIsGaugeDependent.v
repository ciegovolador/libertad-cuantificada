(**********************************************************************)
(* LA PARTICION POTENCIAL/ROTACIONAL NO ES LIBRE DE UNIDADES          *)
(* -- Y SE SABE EXACTAMENTE CUANDO SI LO ES                            *)
(*                                                                    *)
(* DE DONDE SALE. HolonomyIsTheGaugeInvariant.v +                     *)
(* HolonomyCompletenessGeneralN.v dan un TEST, no solo un resultado:   *)
(* toda afirmacion sobre el acoplamiento que NO sea un producto de     *)
(* ciclos depende de las unidades. Aplicarlo a la estructura mas       *)
(* portante del proyecto -- la particion J = S_J + A de la             *)
(* Proposicion 7, de la que cuelgan la Definicion 9 (Reina Roja        *)
(* rotacional), la Proposicion 12 y el Corolario 4 -- da esto.         *)
(*                                                                    *)
(* EL HECHO. La parte antisimetrica NO es invariante de gauge: bajo    *)
(* un cambio de unidades por jugador (b -> t*b, c -> c/t) la           *)
(* condicion de simetria b = c se mueve. Y se mueve de una forma       *)
(* completamente caracterizada:                                        *)
(*                                                                    *)
(*   `antisymmetry_removable_iff_same_sign` :                          *)
(*      existe un gauge que vuelve SIMETRICA la matriz                 *)
(*             <-->  b*c > 0                                           *)
(*                                                                    *)
(* O sea: si las dos ganancias cruzadas tienen el MISMO signo, la      *)
(* "rotacion" se puede hacer desaparecer eligiendo unidades. No es un  *)
(* hecho del juego: es un hecho de la vara.                            *)
(*                                                                    *)
(* Y AL REVES, QUE ES LO QUE SALVA AL PROYECTO:                        *)
(*   `pursuit_rotation_is_irremovable` : si b*c < 0 -- el EJE DE SIGNO *)
(* del proyecto, la geometria de persecucion-huida -- NINGUN gauge la  *)
(* quita. Ahi la rotacion es fisica.                                   *)
(*                                                                    *)
(* LA LECTURA, y es una conexion que nadie habia enunciado: el eje de  *)
(* signo no es solo "lo que la rotacion requiere" (que ya se sabia).   *)
(* Es EXACTAMENTE LA CONDICION BAJO LA CUAL LA DISTINCION              *)
(* POTENCIAL/ROTACIONAL ES UN HECHO Y NO UNA CONVENCION. La            *)
(* Proposicion 7 y el eje de signo dejan de ser dos cosas: el segundo  *)
(* es el dominio de validez de la primera.                             *)
(*                                                                    *)
(* QUE NO SE ROMPE, y conviene decirlo antes que lo que si:            *)
(* la Definicion 9 define la Reina Roja rotacional por los AUTOVALORES *)
(* (espectro no positivo-estable con parte imaginaria no nula). Los    *)
(* autovalores son invariantes de SIMILARIDAD, luego de gauge: la      *)
(* Definicion 9 esta a salvo tal como esta escrita, y el criterio por  *)
(* discriminante (a-d)^2+4bc de RotationRequiresOppositeSigns.v        *)
(* tambien -- sus dos terminos son invariantes (diagonal y 2-ciclo).   *)
(* Lo que NO es libre de unidades es diagnosticar rotacion por         *)
(* "A distinto de cero".                                              *)
(*                                                                    *)
(* CONSECUENCIA DE 3ER ORDEN, anotada y NO compuesta: el §5 item 9 del *)
(* paper propone conectar con el Symplectic Gradient Adjustment de     *)
(* Balduzzi et al. (2018), que opera justamente sobre la particion     *)
(* S+A. Si la particion depende de la parametrizacion, el              *)
(* comportamiento de SGA tambien -- en el regimen b*c>0 un cambio de   *)
(* unidades le saca el objeto sobre el que actua. Es una salvedad      *)
(* real sobre una conexion que el propio paper propone, y aca se       *)
(* anota como salvedad, no se desarrolla.                              *)
(*                                                                    *)
(* ALCANCE HONESTO:                                                    *)
(*  - Es 2x2 (dos jugadores, una coordenada cada uno), que es donde    *)
(*    viven la Proposicion 12 y el Corolario 4.                        *)
(*  - "Gauge" = reescalado diagonal, una unidad por jugador.           *)
(*  - No se afirma nada sobre que hace la dinamica: se afirma que la   *)
(*    ETIQUETA "potencial/rotacional" no es invariante salvo en el     *)
(*    regimen de signo opuesto.                                        *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

(* El cambio de unidades sobre las dos ganancias cruzadas. *)
Definition b_gauge (t b : R) : R := t * b.
Definition c_gauge (t c : R) : R := c / t.

(* Una matriz 2x2 es simetrica cuando sus dos cruzadas coinciden. *)
Definition symmetric_after (t b c : R) : Prop := b_gauge t b = c_gauge t c.

(* EL TEOREMA. La antisimetria se puede eliminar cambiando unidades
   SI Y SOLO SI las dos ganancias cruzadas tienen el mismo signo. *)
Theorem antisymmetry_removable_iff_same_sign (b c : R) (Hb : b <> 0) :
  (exists t : R, t <> 0 /\ symmetric_after t b c) <-> 0 < b * c.
Proof.
  unfold symmetric_after, b_gauge, c_gauge. split.
  - intros [t [Ht Heq]].
    (* t*b = c/t  ==>  t*t*b = c  ==>  b*c = (t*b)^2 > 0 *)
    assert (Hc : t * t * b = c).
    { replace (t * t * b) with ((t * b) * t) by ring.
      rewrite Heq. field. exact Ht. }
    assert (Htt : 0 < t * t) by nra.
    assert (Hbb : 0 < b * b) by nra.
    rewrite <- Hc.
    replace (b * (t * t * b)) with ((t * t) * (b * b)) by ring.
    apply Rmult_lt_0_compat; assumption.
  - intro Hpos.
    assert (Hb2 : 0 < b * b) by nra.
    assert (Hcb : 0 < c / b).
    { replace (c / b) with ((b * c) / (b * b)) by (field; exact Hb).
      apply Rdiv_lt_0_compat; assumption. }
    assert (Hs : 0 < sqrt (c / b)) by (apply sqrt_lt_R0; exact Hcb).
    assert (Hsq : sqrt (c / b) * sqrt (c / b) = c / b)
      by (apply sqrt_sqrt; lra).
    exists (sqrt (c / b)). split; [lra |].
    apply (Rmult_eq_reg_r (sqrt (c / b))); [| lra].
    replace (sqrt (c / b) * b * sqrt (c / b))
      with ((sqrt (c / b) * sqrt (c / b)) * b) by ring.
    rewrite Hsq. field. split; [lra | exact Hb].
Qed.

(* LO QUE SALVA AL EJE DE SIGNO: en el regimen de persecucion-huida
   (ganancias cruzadas de signo opuesto) NINGUN cambio de unidades
   vuelve simetrico el acoplamiento. Ahi la rotacion es fisica. *)
Corollary pursuit_rotation_is_irremovable (b c : R) (Hb : b <> 0) :
  b * c < 0 -> ~ (exists t : R, t <> 0 /\ symmetric_after t b c).
Proof.
  intros Hneg Hex.
  apply antisymmetry_removable_iff_same_sign in Hex; [| exact Hb]. lra.
Qed.

(* Y el testigo concreto de que el problema es real: con b = 1, c = 4
   la matriz es ANTISIMETRICA en las unidades de origen (1 <> 4) y
   SIMETRICA en el gauge t = 2. El mismo juego, las dos etiquetas. *)
Example antisymmetry_is_a_label_not_a_fact :
  1 <> 4 /\ symmetric_after 2 1 4.
Proof. unfold symmetric_after, b_gauge, c_gauge. split; lra. Qed.
