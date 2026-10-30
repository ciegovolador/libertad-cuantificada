(**********************************************************************)
(* DegeneracyNeedsNoClosedForm.v                                      *)
(*                                                                    *)
(* P1.3 DEL PLAN: sacar el resultado de la UNICA instancia.           *)
(*                                                                    *)
(* `GoalFreedomIsDegenerate.v` probo que la libertad-de-meta          *)
(* L = 1 - gamma vale 1 en dos regimenes opuestos —campo muerto y     *)
(* campo dominado— usando la forma cerrada del instrumento del        *)
(* Apendice J. Eso dejaba el resultado colgado de UN sistema, que es  *)
(* justo lo que P0.3 del plan marca como riesgo: se edito prosa de    *)
(* §6.1 apoyada en una sola instancia.                                *)
(*                                                                    *)
(* Este archivo muestra que la forma cerrada no hacia falta. La       *)
(* degeneracion sale de DOS propiedades estructurales, y de ninguna   *)
(* formula:                                                           *)
(*                                                                    *)
(*   (1) COLAPSO: por debajo de una frontera vc la pendiente es 0     *)
(*       —el estado adoptado esta aplastado contra el suelo, asi que  *)
(*       el entorno no reacciona al esfuerzo—;                        *)
(*   (2) TECHO: u esta acotada por cap (capacidad de carga).          *)
(*                                                                    *)
(* De (2) sale sola la mitad dificil: si la pendiente se mantuviera   *)
(* por encima de eps sobre un rayo no acotado, u superaria cualquier  *)
(* techo (MVT sobre [a, a+n] con n = (cap - u a)/eps + 1, un solo n   *)
(* explicito, sin induccion ni Arquimedes). Luego la pendiente baja   *)
(* de eps en algun punto, y ahi L > 1 - eps. De (1) sale la otra      *)
(* mitad: L = 1 exactamente por debajo de vc.                         *)
(*                                                                    *)
(* LA DERIVABILIDAD SE PIDE SOLO POR ENCIMA DE vc, y eso no es un     *)
(* detalle: la instancia que motivo todo tiene un KINK exactamente en *)
(* la frontera —el estado adoptado despega de 0 con una esquina—, asi *)
(* que una hipotesis de derivabilidad global habria excluido el caso  *)
(* que se queria generalizar. Por eso MVT_cor2 (derivabilidad local   *)
(* en [a,b]) y no MVT_cor1 (derivable global).                        *)
(*                                                                    *)
(* QUE CLASE CUBRE. Cualquier adopcion acotada que sea plana por      *)
(* debajo de un umbral: la logistica con capacidad de carga del       *)
(* Apendice J, pero tambien una saturante exponencial, o cualquier    *)
(* curva de reaccion con arranque transcritico y techo. La            *)
(* degeneracion es de la FORMA de la curva, no de sus parametros.     *)
(*                                                                    *)
(* ALCANCE, dicho sin suavizar. NO se instancia mecanicamente el      *)
(* instrumento del Apendice J contra estas hipotesis —haria falta     *)
(* construir max(0, 1 - mu/(v lam)) y probar su derivada rama por     *)
(* rama—. Lo que se prueba es que la conclusion no necesita la forma  *)
(* cerrada; que el instrumento pertenece a la clase se ve a ojo de la *)
(* definicion de su punto fijo, no esta mecanizado. Es una            *)
(* generalizacion del TEOREMA, no una verificacion de la pertenencia. *)
(*                                                                    *)
(* Verificacion:                                                      *)
(*   `./coq/check.sh theories/DegeneracyNeedsNoClosedForm.v`.         *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section DegeneracyIsGeneral.

Variable u du : R -> R.
Variable vc cap : R.

(* Derivability is required ONLY above the frontier.  That matters: the
   motivating instance has a KINK exactly at vc (the adopted state leaves 0
   with a corner), so a hypothesis of global differentiability would exclude
   the very case this generalises. *)
Hypothesis Hderiv : forall v, vc < v -> derivable_pt_lim u v (du v).
Hypothesis Hcap : forall v, u v <= cap.
Hypothesis Hcollapse : forall v, v < vc -> du v = 0.

Definition Lfree (v : R) : R := 1 - du v.

(* Saturation alone forces the slope arbitrarily small somewhere past any point
   above the frontier: a slope bounded below by eps on an unbounded ray would
   drive u past any ceiling. *)
Theorem slope_is_small_somewhere_past (a eps : R) (Ha : vc < a) (Heps : 0 < eps) :
  exists v : R, a < v /\ du v < eps.
Proof.
  set (n := (cap - u a) / eps + 1).
  assert (Hua : u a <= cap) by apply Hcap.
  assert (Hn : 0 < n).
  { unfold n. assert (0 <= (cap - u a) / eps).
    { apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra]. }
    lra. }
  assert (Hlt : a < a + n) by lra.
  assert (Hloc : forall c : R, a <= c <= a + n -> derivable_pt_lim u c (du c)).
  { intros c [Hc1 Hc2]. apply Hderiv. lra. }
  destruct (MVT_cor2 u du a (a + n) Hlt Hloc) as [c [Hval [Hc1 Hc2]]].
  destruct (Rlt_le_dec (du c) eps) as [Hsmall | Hbig].
  - exists c. split; [exact Hc1 | exact Hsmall].
  - exfalso.
    assert (Hgrow : eps * n <= du c * (a + n - a)).
    { replace (a + n - a) with n by ring. apply Rmult_le_compat_r; lra. }
    assert (Heq : eps * n = (cap - u a) + eps) by (unfold n; field; lra).
    pose proof (Hcap (a + n)). lra.
Qed.

(* THE DEGENERACY, WITHOUT ANY CLOSED FORM.  Collapse below the frontier and a
   ceiling above it are enough: the goal-freedom measure attains its maximum on
   BOTH sides, so it cannot tell a dead field from a dominated one. *)
Theorem goal_freedom_is_degenerate_in_general (delta : R) (Hd : 0 < delta) :
  exists v1 v2 : R,
    v1 < vc /\ vc < v2 /\
    Lfree v1 = 1 /\
    1 - delta < Lfree v2.
Proof.
  destruct (slope_is_small_somewhere_past (vc + 1) delta ltac:(lra) Hd)
    as [v2 [Hv2 Hslope]].
  exists (vc - 1), v2.
  split; [lra |].
  split; [lra |].
  split.
  - unfold Lfree. rewrite (Hcollapse (vc - 1)); [ring | lra].
  - unfold Lfree. lra.
Qed.

End DegeneracyIsGeneral.
