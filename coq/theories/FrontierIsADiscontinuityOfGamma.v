(**********************************************************************)
(* FrontierIsADiscontinuityOfGamma.v                                  *)
(*                                                                    *)
(* LOS DOS EJES NO SOLO ESTAN ACOPLADOS: LA FRONTERA DE UNO ES UNA    *)
(* SINGULARIDAD DEL OTRO. Y eso rompe la prescripcion algoritmica del *)
(* propio paper.                                                      *)
(*                                                                    *)
(* EL HECHO. En el instrumento del Apendice J la curva de reaccion    *)
(* u*(v) = max(0, 1 - mu'/(v lam')) es CONTINUA en la frontera —vale  *)
(* 0 de los dos lados— pero su PENDIENTE no lo es: por debajo la      *)
(* cultura colapso y gamma = 0; por encima gamma = mu'/(lam' v^2), y  *)
(* evaluada en la frontera misma v = mu'/lam' da                      *)
(*                                                                    *)
(*     gamma(frontera) = lam'/mu'  >  0.                              *)
(*                                                                    *)
(* Salto de tamano lam'/mu' (= 6 en la configuracion medida) en el    *)
(* punto exacto donde el eje de CONTINUACION tiene su frontera        *)
(* R0 = 1. §3.1 ya advierte que gamma no esta definida en las         *)
(* discontinuidades de u; lo que no dice, y es lo que este archivo    *)
(* prueba, es que la transcritica del otro eje FABRICA una.           *)
(*                                                                    *)
(* LA CONSECUENCIA OPERATIVA, que es la carga util. §3.2 da una       *)
(* «prescripcion algoritmica (maximizar L)»: sondear gamma con el     *)
(* test de dos niveles y entonces, si gamma >= 1, REDUCIR el esfuerzo;*)
(* si gamma < 1, AUMENTARLO. Alrededor de la frontera ese lazo no     *)
(* tiene punto fijo:                                                  *)
(*                                                                    *)
(*   - por debajo (v = 1/8 con lam'=3, mu'=1/2): gamma = 0 < 1, la    *)
(*     prescripcion dice AUMENTAR — y aumentar cruza la frontera;     *)
(*   - apenas por encima (v = 1/4): gamma = 8/3 > 1, la prescripcion  *)
(*     dice REDUCIR — y reducir vuelve a cruzarla hacia abajo.        *)
(*                                                                    *)
(* El agente oscila. No es un problema numerico: es que la cantidad   *)
(* que el lazo realimenta salta de 0 a lam'/mu' justo donde el lazo   *)
(* opera. Los dos testigos son racionales y estan en el archivo.      *)
(*                                                                    *)
(* La banda donde eso pasa es (mu'/lam', sqrt(mu'/lam')), no vacia    *)
(* cuando mu' < lam'; oscillation_band_nonempty da el testigo         *)
(* explicito v = 2 mu'/lam' bajo la condicion mas fuerte 4 mu' < lam',*)
(* que evita raices y cubre la configuracion medida (mu'/lam' = 1/6). *)
(*                                                                    *)
(* ALCANCE. Una instancia, su forma cerrada, misma advertencia de     *)
(* modelado sobre u* que TwoFreedomsJointLaw.v. No se afirma que la   *)
(* prescripcion falle en general — se exhibe un sistema donde falla,  *)
(* que es lo que hace falta para que deje de presentarse sin aviso.   *)
(* La prescripcion misma ya se declara «heuristica operativa, no      *)
(* algoritmo con garantias»; esto dice DONDE se rompe y por que.      *)
(*                                                                    *)
(* Verificacion:                                                      *)
(*   `./coq/check.sh theories/FrontierIsADiscontinuityOfGamma.v`.     *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.TwoFreedomsJointLaw.
Open Scope R_scope.

Section FrontierIsADiscontinuityOfGamma.

Variable lam mu : R.
Hypothesis Hlam : 0 < lam.
Hypothesis Hmu : 0 < mu.

(* The continuation frontier R0 = 1 sits at v = mu/lam. *)
Definition v_frontier : R := mu / lam.

Lemma v_frontier_pos : 0 < v_frontier.
Proof.
  unfold v_frontier, Rdiv.
  apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra].
Qed.

(* The reaction slope AT the frontier, approached from the established side. *)
Theorem gamma_at_the_frontier : gamma_above lam mu v_frontier = lam / mu.
Proof. unfold gamma_above, v_frontier. field. split; lra. Qed.

(* THE JUMP: zero on one side, lam/mu on the other, and lam/mu > 0.  The
   continuation frontier is a DISCONTINUITY of the goal-freedom measure. *)
Theorem gamma_jumps_at_the_frontier :
  gamma_below = 0 /\ gamma_above lam mu v_frontier = lam / mu /\ 0 < lam / mu.
Proof.
  split; [reflexivity |].
  split; [exact gamma_at_the_frontier |].
  unfold Rdiv. apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra].
Qed.

(* §3.2's prescription reads gamma and moves effort: gamma >= 1 -> reduce,
   gamma < 1 -> increase.  Just above the frontier gamma can exceed 1. *)
Theorem gamma_exceeds_one_just_above_the_frontier (v : R)
    (Hv : v_frontier < v) (Hband : v * v < mu / lam) :
  1 < gamma_above lam mu v.
Proof.
  assert (Hv0 : 0 < v) by (pose proof v_frontier_pos; lra).
  assert (Hpos : 0 < lam * v * v) by (repeat apply Rmult_lt_0_compat; lra).
  unfold gamma_above.
  apply Rmult_lt_reg_r with (r := lam * v * v); [exact Hpos |].
  replace (mu / (lam * v * v) * (lam * v * v)) with mu by (field; lra).
  apply Rmult_lt_reg_r with (r := / lam); [apply Rinv_0_lt_compat; lra |].
  replace (1 * (lam * v * v) * / lam) with (v * v) by (field; lra).
  replace (mu * / lam) with (mu / lam) by (unfold Rdiv; ring).
  exact Hband.
Qed.

(* And the band is non-empty whenever the norm is small against the identity:
   v = 2*v_frontier sits in it exactly when lam > 4*mu. *)
Theorem oscillation_band_nonempty (H4 : 4 * mu < lam) :
  v_frontier < 2 * v_frontier /\ 1 < gamma_above lam mu (2 * v_frontier).
Proof.
  pose proof v_frontier_pos as Hf.
  split; [lra |].
  assert (Hval : gamma_above lam mu (2 * v_frontier) = lam / (4 * mu)).
  { unfold gamma_above, v_frontier. field. split; lra. }
  rewrite Hval.
  apply Rmult_lt_reg_r with (r := 4 * mu); [lra |].
  replace (lam / (4 * mu) * (4 * mu)) with lam by (field; lra).
  lra.
Qed.

End FrontierIsADiscontinuityOfGamma.

(* THE OPERATIONAL CONSEQUENCE, at the configuration actually measured
   (lambda' = 3, mu' = 1/2; frontier at 1/6).  §3.2's loop -- "probe gamma;
   if gamma >= 1 reduce effort, if gamma < 1 increase it" -- has no fixed
   point across the frontier: it is told to PUSH from below and to PULL from
   just above, so it bounces.  Both witnesses are rational. *)
Example prescription_says_increase_below_the_frontier :
  1 / 8 < v_frontier 3 (1/2) /\ gamma_below < 1.
Proof. unfold v_frontier, gamma_below. lra. Qed.

Example prescription_says_reduce_just_above_the_frontier :
  v_frontier 3 (1/2) < 1 / 4 /\ 1 < gamma_above 3 (1/2) (1 / 4).
Proof.
  unfold v_frontier, gamma_above. split; [lra |].
  replace (1 / 2 / (3 * (1 / 4) * (1 / 4))) with (8 / 3) by (field; lra). lra.
Qed.
