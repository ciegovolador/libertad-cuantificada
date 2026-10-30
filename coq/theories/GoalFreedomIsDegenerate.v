(**********************************************************************)
(* GoalFreedomIsDegenerate.v                                          *)
(*                                                                    *)
(* POR QUE DOS EJES Y NO UNO, con testigo en vez de por argumento.    *)
(*                                                                    *)
(* §6.1 sostiene que las dos libertades son ejes independientes, y lo *)
(* argumenta por NO ESPECIFICACION (Observacion 14: nada en §2-§3 ata *)
(* la curva de reaccion a las matrices de lectura, luego cualquier    *)
(* par de valores es realizable). De ahi concluye que «un agente      *)
(* puede ser maximamente libre en un eje y estar muerto en el otro»,  *)
(* atribuido al Corolario 1 —el caso lineal, rama gamma < 0—.         *)
(*                                                                    *)
(* Este archivo dice algo ESTRICTAMENTE MAS FUERTE, y sobre la        *)
(* instancia softmax en vez del caso lineal: no es que existan pares  *)
(* con un eje alto y otro bajo, es que la libertad-de-meta sola es    *)
(* DEGENERADA — toma el MISMO valor maximo en dos regimenes           *)
(* OPUESTOS, y solo el segundo eje los distingue.                     *)
(*                                                                    *)
(* LOS DOS REGIMENES. En el instrumento del Apendice J:               *)
(*                                                                    *)
(*   (a) POR DEBAJO de la frontera (R0 < 1) la cultura adoptada       *)
(*       colapsa a u* = 0, la pendiente de la reaccion es exactamente *)
(*       0, y por lo tanto L = 1 - gamma = 1: libertad-de-meta        *)
(*       MAXIMA, porque el entorno no reacciona a nada. Esta muerto.  *)
(*                                                                    *)
(*   (b) A ESFUERZO GRANDE (R0 >> 1) gamma = mu'/(lam' v^2) -> 0, asi *)
(*       que L -> 1 tambien: libertad-de-meta maxima, pero ahora      *)
(*       porque el esfuerzo DOMINA al entorno. Esta vivo y establecido*)
(*                                                                    *)
(* Mismo numero, situaciones opuestas. goal_freedom_alone_cannot_     *)
(* separate lo hace constructivo: dado cualquier delta > 0 exhibe dos *)
(* esfuerzos cuyas libertades-de-meta distan menos de delta y cuyos   *)
(* R0 caen en lados opuestos de 1 (1/2 y > 1). Los testigos son       *)
(* explicitos —v1 = mu'/(2 lam'), v2 = 1 + mu'/lam' + mu'/(lam' delta)*)
(* — asi que no hay eleccion no constructiva en ningun paso.          *)
(*                                                                    *)
(* QUE COMPRA ESTO. La justificacion de «dos ejes» deja de ser        *)
(* «nada los ata en el marco» —que es una afirmacion sobre la         *)
(* GENERALIDAD del marco— y pasa a ser «uno solo no alcanza ni        *)
(* siquiera en la unica instancia donde los dos se miden», que es una *)
(* afirmacion sobre los SISTEMAS. El eje de continuacion no es un     *)
(* segundo numero opcional: es lo unico que separa un campo libre de  *)
(* uno muerto.                                                        *)
(*                                                                    *)
(* ALCANCE. Una instancia, su forma cerrada, y la identificacion de   *)
(* u* con la curva de reaccion de §3 es modelado declarado (misma     *)
(* advertencia que TwoFreedomsJointLaw.v). No se afirma degeneracion  *)
(* de L en general, sino que hay un sistema donde ocurre — que es lo  *)
(* que hace falta para que «uno solo no alcanza» sea un hecho y no    *)
(* una precaucion.                                                    *)
(*                                                                    *)
(* Verificacion: `./coq/check.sh theories/GoalFreedomIsDegenerate.v`. *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.TwoFreedomsJointLaw.
Open Scope R_scope.

Section GoalFreedomIsDegenerate.

Variable lam mu : R.
Hypothesis Hlam : 0 < lam.
Hypothesis Hmu : 0 < mu.

(* L = 1 - gamma, the paper's freedom-of-goal. *)
Definition L_below : R := 1 - gamma_below.
Definition L_above (v : R) : R := 1 - gamma_above lam mu v.

Lemma L_below_is_maximal : L_below = 1.
Proof. unfold L_below, gamma_below. ring. Qed.

Theorem goal_freedom_alone_cannot_separate (delta : R) (Hd : 0 < delta) :
  exists v1 v2 : R,
    0 < v1 /\ v1 < mu / lam /\
    0 < v2 /\ mu / lam < v2 /\
    L_below = 1 /\
    1 - delta < L_above v2 /\
    R0_inst lam mu v1 < 1 /\ 1 < R0_inst lam mu v2.
Proof.
  exists (mu / (2 * lam)), (1 + mu / lam + mu / (lam * delta)).
  assert (Hml : 0 < mu / lam)
    by (unfold Rdiv; apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra]).
  assert (Hmld : 0 < mu / (lam * delta)).
  { unfold Rdiv. apply Rmult_lt_0_compat; [lra |].
    apply Rinv_0_lt_compat. apply Rmult_lt_0_compat; lra. }
  set (v2 := 1 + mu / lam + mu / (lam * delta)).
  assert (Hv2_1 : 1 < v2) by (unfold v2; lra).
  assert (Hv2_0 : 0 < v2) by lra.
  assert (Hv2_f : mu / lam < v2) by (unfold v2; lra).
  assert (Hv2_d : mu / (lam * delta) < v2) by (unfold v2; lra).
  assert (Hsq : mu / (lam * delta) < v2 * v2) by nra.
  repeat split.
  - unfold Rdiv. apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra].
  - apply Rmult_lt_reg_r with (r := lam); [lra |].
    replace (mu / (2 * lam) * lam) with (mu / 2) by (field; lra).
    replace (mu / lam * lam) with mu by (field; lra). lra.
  - exact Hv2_0.
  - exact Hv2_f.
  - apply L_below_is_maximal.
  - unfold L_above, gamma_above.
    assert (Hpos : 0 < lam * v2 * v2) by (repeat apply Rmult_lt_0_compat; lra).
    assert (Hlt : mu / (lam * v2 * v2) < delta).
    { apply Rmult_lt_reg_r with (r := lam * v2 * v2); [exact Hpos |].
      replace (mu / (lam * v2 * v2) * (lam * v2 * v2)) with mu by (field; lra).
      apply Rmult_lt_reg_r with (r := / (lam * delta));
        [apply Rinv_0_lt_compat; apply Rmult_lt_0_compat; lra |].
      replace (delta * (lam * v2 * v2) * / (lam * delta)) with (v2 * v2)
        by (field; split; lra).
      replace (mu * / (lam * delta)) with (mu / (lam * delta))
        by (unfold Rdiv; ring).
      exact Hsq. }
    lra.
  - unfold R0_inst.
    apply Rmult_lt_reg_r with (r := mu); [lra |].
    replace (mu / (2 * lam) * lam / mu * mu) with (mu / 2) by (field; lra). lra.
  - unfold R0_inst.
    apply Rmult_lt_reg_r with (r := mu); [lra |].
    replace (v2 * lam / mu * mu) with (v2 * lam) by (field; lra).
    apply Rmult_lt_reg_r with (r := / lam); [apply Rinv_0_lt_compat; lra |].
    replace (v2 * lam * / lam) with v2 by (field; lra).
    replace (1 * mu * / lam) with (mu / lam) by (unfold Rdiv; ring).
    exact Hv2_f.
Qed.

End GoalFreedomIsDegenerate.
