(**********************************************************************)
(* OnsetSlopeForcesOscillation.v                                      *)
(*                                                                    *)
(* P1.3, SEGUNDA PATA: sacar tambien la oscilacion de la unica        *)
(* instancia, y convertirla en un CRITERIO medible.                   *)
(*                                                                    *)
(* `FrontierIsADiscontinuityOfGamma.v` mostro que la prescripcion de  *)
(* §3.2 —sondear gamma; si >= 1 reducir el esfuerzo, si < 1           *)
(* aumentarlo— no tiene punto fijo a traves de la frontera del        *)
(* instrumento del Apendice J, con testigos racionales. Pero usaba la *)
(* forma cerrada, asi que era un hecho sobre ESE sistema.             *)
(*                                                                    *)
(* No hace falta. Bastan dos cosas, y ninguna es una formula:         *)
(*                                                                    *)
(*   (1) COLAPSO: la pendiente de la reaccion es 0 por debajo de vc   *)
(*       —el entorno no reacciona al esfuerzo—;                       *)
(*   (2) ARRANQUE NO DEGENERADO: por encima de vc la pendiente esta   *)
(*       acotada por debajo por c en un entorno derecho.              *)
(*                                                                    *)
(* onset_jump_is_at_least_c: el salto de gamma en la frontera es al   *)
(* menos c, sea u lo que sea. Y si c > 1,                             *)
(* onset_above_one_forces_oscillation: la prescripcion manda          *)
(* AUMENTAR por debajo y REDUCIR por encima, asi que el lazo cruza la *)
(* frontera en los dos sentidos y no se queda.                        *)
(*                                                                    *)
(* LO QUE ESTO CAMBIA. Deja de ser «este instrumento oscila» y pasa a *)
(* ser «oscila cualquier sistema cuya pendiente de arranque supere    *)
(* 1». Eso es un criterio que se MIDE: la pendiente de arranque de la *)
(* curva de reaccion es exactamente lo que el test de dos niveles de  *)
(* la Proposicion 2 estima. El marco puede entonces decir, antes de   *)
(* correr el lazo, si el lazo va a servir.                            *)
(*                                                                    *)
(* NO VACUO, y probado aparte: onset_hypotheses_are_satisfiable       *)
(* exhibe una reaccion plana por debajo y de pendiente 2 por encima,  *)
(* que satisface las dos hipotesis junto con 1 < c.                   *)
(*                                                                    *)
(* ALCANCE, dicho sin adornos. La matematica es elemental —es         *)
(* bookkeeping sobre dos desigualdades—; lo que vale es la            *)
(* GENERALIDAD y que el criterio quede en terminos de una cantidad    *)
(* medible, no la dificultad. Y lo que NO se generaliza asi es la ley *)
(* conjunta gamma*R0^2 = lam'/mu' de `TwoFreedomsJointLaw.v`: esa     *)
(* codifica la forma cerrada u* = 1 - mu'/(v lam') y sigue siendo de  *)
(* una instancia. P1.3 queda con dos patas de tres.                   *)
(*                                                                    *)
(* Verificacion:                                                      *)
(*   `./coq/check.sh theories/OnsetSlopeForcesOscillation.v`.         *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section OnsetSlopeForcesOscillation.

Variable du : R -> R.
Variable vc c : R.

Hypothesis Hcollapse : forall v, v < vc -> du v = 0.
Hypothesis Honset : forall v, vc < v -> v < vc + 1 -> c <= du v.

(* §3.2's loop reads gamma and moves effort: >= 1 reduce, < 1 increase. *)
Definition prescription_increases (v : R) : Prop := du v < 1.
Definition prescription_reduces (v : R) : Prop := 1 <= du v.

(* The jump is at least c, whatever u is. *)
Theorem onset_jump_is_at_least_c (v w : R)
    (Hv : v < vc) (Hw1 : vc < w) (Hw2 : w < vc + 1) :
  du w - du v >= c.
Proof.
  rewrite (Hcollapse v Hv).
  pose proof (Honset w Hw1 Hw2). lra.
Qed.

(* THE CRITERION: a non-degenerate onset above 1 is enough for the loop to have
   no fixed point across the frontier -- no closed form anywhere. *)
Theorem onset_above_one_forces_oscillation (Hc : 1 < c) :
  exists v1 v2 : R,
    v1 < vc /\ vc < v2 /\
    prescription_increases v1 /\
    prescription_reduces v2.
Proof.
  exists (vc - 1), (vc + 1/2).
  split; [lra |].
  split; [lra |].
  split.
  - unfold prescription_increases. rewrite (Hcollapse (vc - 1)); lra.
  - unfold prescription_reduces.
    pose proof (Honset (vc + 1/2) ltac:(lra) ltac:(lra)). lra.
Qed.

End OnsetSlopeForcesOscillation.

(* The hypotheses are satisfiable TOGETHER with 1 < c, so the criterion is not
   vacuously true: a reaction flat below the frontier and with onset slope 2. *)
Definition step_slope (vc v : R) : R := if Rlt_dec v vc then 0 else 2.

Example onset_hypotheses_are_satisfiable (vc : R) :
  (forall v, v < vc -> step_slope vc v = 0) /\
  (forall v, vc < v -> v < vc + 1 -> 2 <= step_slope vc v) /\
  1 < 2.
Proof.
  unfold step_slope. split; [| split].
  - intros v Hv. destruct (Rlt_dec v vc); lra.
  - intros v Hv1 Hv2. destruct (Rlt_dec v vc); lra.
  - lra.
Qed.
