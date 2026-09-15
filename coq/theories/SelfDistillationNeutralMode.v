(**********************************************************************)
(* SelfDistillationNeutralMode.v                                       *)
(*                                                                     *)
(* El bloque de auto-destilacion tiene un MODO NEUTRO, y la derivada    *)
(* de la conducta es exactamente lo que lo rompe.                      *)
(*                                                                     *)
(* POR QUE EXISTE. La Proposicion 4 tomaba J := dF/dp, el bloque de la  *)
(* persona con el entorno congelado. Corregida, J es el Jacobiano del   *)
(* mapa COMPLETO sobre x = (p, p', E, E'). Eso pone al bloque de        *)
(* auto-destilacion (p, p') dentro del objeto cuyo radio espectral      *)
(* decide la libertad-de-continuacion, y hace visible un hecho que      *)
(* antes no tenia donde vivir.                                         *)
(*                                                                     *)
(* Con g := eta * (db/dp) la derivada de la conducta escalada por el    *)
(* paso, y beta la tasa del teacher (media movil exponencial de §2.2):  *)
(*                                                                     *)
(*     p_{t+1}  = (1 - l) p + l p' + eta b(p,E)   -> fila (1 - l + g, l)*)
(*     p'_{t+1} = beta p + (1 - beta) p'          -> fila (beta, 1-beta)*)
(*                                                                     *)
(* El resultado central es una identidad, no una estimacion:            *)
(*                                                                     *)
(*     det(M - I) = - g * beta.                                        *)
(*                                                                     *)
(* Tres lecturas, todas mecanizadas abajo:                             *)
(*                                                                     *)
(* 1. CON LA CONDUCTA PLANA (g = 0) el bloque es estocastico por filas  *)
(*    y (1,1) es autovector de autovalor 1: mover a la persona y a su   *)
(*    teacher JUNTOS no cuesta nada. Es un modo neutro de la            *)
(*    arquitectura, no del campo -- y fuerza rho(J) >= 1.               *)
(*                                                                     *)
(* 2. LA NEUTRALIDAD SE ROMPE SOLO POR LA CONDUCTA. 1 es autovalor si   *)
(*    y solo si g * beta = 0. Con beta > 0 (el teacher se actualiza de  *)
(*    veras), 1 es autovalor exactamente cuando db/dp = 0.             *)
(*                                                                     *)
(* 3. EL SIGNO QUE ROMPE ES EL DE LA OBSERVACION 9. Alli, la condicion  *)
(*    exacta de estabilidad local es Cov_w(V,C) < 0, o sea db/dp < 0.   *)
(*    Aqui, g < 0 da det(M - I) > 0 y g > 0 lo da negativo: el mismo    *)
(*    signo que la Observacion 9 usa para estabilidad es el que empuja  *)
(*    el modo neutro hacia adentro del circulo unidad. Dos criterios    *)
(*    que el paper trataba por separado son el mismo visto dos veces.   *)
(*                                                                     *)
(* Alcance honesto: esto es el bloque 2x2 (p,p'), no el Jacobiano 4x4   *)
(* completo. Que un autovalor del bloque sea autovalor del mapa entero  *)
(* pide que el bloque sea invariante, lo cual vale cuando la conducta   *)
(* no acopla con (E,E') en primer orden. La identidad de abajo es       *)
(* exacta e incondicional; su lectura como rho(J) >= 1 hereda esa       *)
(* hipotesis de bloque, y se declara aqui en vez de darse por sentada.  *)
(*                                                                     *)
(* Verificacion: `./coq/check.sh theories/SelfDistillationNeutralMode.v`*)
(**********************************************************************)

Require Import Reals Lra Lia.
Open Scope R_scope.

(* El bloque, con l = lambda' (rigidez de identidad), beta la tasa del
   teacher, y g = eta * db/dp. *)
Definition sd_a (l g : R) : R := 1 - l + g.
Definition sd_b (l : R) : R := l.
Definition sd_c (beta : R) : R := beta.
Definition sd_d (beta : R) : R := 1 - beta.

Definition sd_det (l beta g : R) : R :=
  sd_a l g * sd_d beta - sd_b l * sd_c beta.
Definition sd_trace (l beta g : R) : R := sd_a l g + sd_d beta.

(* ================================================================== *)
(* 1. La identidad central.                                            *)
(* ================================================================== *)

(* det(M - I), calculado directamente sobre las entradas desplazadas. *)
Definition sd_det_minus_id (l beta g : R) : R :=
  (sd_a l g - 1) * (sd_d beta - 1) - sd_b l * sd_c beta.

Theorem selfdist_det_minus_id (l beta g : R) :
  sd_det_minus_id l beta g = - g * beta.
Proof. unfold sd_det_minus_id, sd_a, sd_b, sd_c, sd_d. ring. Qed.

(* 1 es autovalor del bloque syss det(M - I) = 0, syss g*beta = 0. *)
Theorem unit_eigenvalue_iff_flat_or_frozen (l beta g : R) :
  sd_det_minus_id l beta g = 0 <-> g * beta = 0.
Proof.
  rewrite selfdist_det_minus_id. split; intro H; lra.
Qed.

(* Con el teacher actualizandose de veras, la unica salida es que la
   derivada de la conducta se anule. *)
Corollary unit_eigenvalue_iff_behavior_flat (l beta g : R) (Hb : beta <> 0) :
  sd_det_minus_id l beta g = 0 <-> g = 0.
Proof.
  rewrite unit_eigenvalue_iff_flat_or_frozen. split.
  - intro H. destruct (Rmult_integral g beta H) as [Hg | Hbeta].
    + exact Hg.
    + exfalso. apply Hb. exact Hbeta.
  - intro Hg. rewrite Hg. ring.
Qed.

(* ================================================================== *)
(* 2. El modo neutro, explicito.                                       *)
(*                                                                     *)
(*    Con g = 0 las dos filas suman 1, de modo que el vector (1,1) --   *)
(*    "la persona y su teacher se mueven juntos" -- queda fijo.         *)
(* ================================================================== *)

Theorem rows_sum_to_one_iff_flat (l beta g : R) :
  (sd_a l g + sd_b l = 1 /\ sd_c beta + sd_d beta = 1) <-> g = 0.
Proof.
  unfold sd_a, sd_b, sd_c, sd_d. split.
  - intros [H1 _]. lra.
  - intro Hg. split; lra.
Qed.

(* (1,1) es punto fijo del bloque cuando la conducta es plana: el
   contenido de "modo neutro" sin hablar de autovalores. *)
Theorem common_drift_is_fixed (l beta : R) :
  sd_a l 0 * 1 + sd_b l * 1 = 1 /\ sd_c beta * 1 + sd_d beta * 1 = 1.
Proof. unfold sd_a, sd_b, sd_c, sd_d. split; ring. Qed.

(* ================================================================== *)
(* 3. El signo de la Observacion 9 es el que rompe la neutralidad.     *)
(*                                                                     *)
(*    Obs 9: la estabilidad local exacta pide Cov_w(V,C) < 0, o sea    *)
(*    db/dp < 0, o sea g < 0 para eta > 0. Aqui: ese mismo signo da    *)
(*    det(M - I) > 0 y el opuesto lo da negativo.                      *)
(* ================================================================== *)

Theorem stabilizing_sign_breaks_neutrality (l beta g : R)
  (Hbeta : beta > 0) (Hg : g < 0) :
  sd_det_minus_id l beta g > 0.
Proof.
  rewrite selfdist_det_minus_id.
  apply Rmult_gt_0_compat; lra.
Qed.

Theorem destabilizing_sign_breaks_neutrality (l beta g : R)
  (Hbeta : beta > 0) (Hg : g > 0) :
  sd_det_minus_id l beta g < 0.
Proof.
  rewrite selfdist_det_minus_id.
  assert (H : g * beta > 0) by (apply Rmult_gt_0_compat; lra).
  lra.
Qed.

(* La sintesis: con el teacher vivo, el signo de la derivada de la
   conducta decide de que lado del 1 cae el modo, y g = 0 es el unico
   caso en que se queda exactamente en 1. *)
Theorem neutrality_trichotomy (l beta g : R) (Hbeta : beta > 0) :
  (g < 0 -> sd_det_minus_id l beta g > 0)
  /\ (g = 0 -> sd_det_minus_id l beta g = 0)
  /\ (g > 0 -> sd_det_minus_id l beta g < 0).
Proof.
  repeat split.
  - intro. apply stabilizing_sign_breaks_neutrality; assumption.
  - intro Hg. rewrite selfdist_det_minus_id, Hg. ring.
  - intro. apply destabilizing_sign_breaks_neutrality; assumption.
Qed.

(* ================================================================== *)
(* 4. Consistencia con la Observacion 5ter.                            *)
(*                                                                     *)
(*    Con la conducta apagada, Obs 5ter da espectro {1, 1-(l+beta)}.   *)
(*    Se comprueba contra traza y determinante, sin autovalores.       *)
(* ================================================================== *)

Theorem matches_obs5ter_spectrum (l beta : R) :
  sd_trace l beta 0 = 1 + (1 - (l + beta))
  /\ sd_det l beta 0 = 1 * (1 - (l + beta)).
Proof. unfold sd_trace, sd_det, sd_a, sd_b, sd_c, sd_d. split; ring. Qed.
