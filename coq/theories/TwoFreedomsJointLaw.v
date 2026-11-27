(**********************************************************************)
(* TwoFreedomsJointLaw.v                                              *)
(*                                                                    *)
(* EL HUECO QUE ATACA. §5 item 10 del paper dice, sobre la region     *)
(* factible de (1-gamma, |lambda|):                                   *)
(*                                                                    *)
(*   «las dos libertades son ejes genuinamente independientes ... y   *)
(*    NO HAY HOY NINGUNA RESTRICCION CONJUNTA DEMOSTRADA de la que    *)
(*    derivar una frontera general; la concavidad del caso lineal es  *)
(*    evidencia a favor de que el patron generalice, no una prueba    *)
(*    de que lo haga.»                                                *)
(*                                                                    *)
(* Esa fila no tenia contenido mecanizado de ningun tipo. Ahora hay   *)
(* una restriccion conjunta, en la PRIMERA instancia donde las dos    *)
(* libertades se miden sobre el mismo sistema.                        *)
(*                                                                    *)
(* DE DONDE SALE. El instrumento del Apendice J realiza, como efecto  *)
(* lateral de realizar R0, una curva de reaccion                      *)
(*                                                                    *)
(*     u*(v) = 1 - mu'/(v lambda')  con v = ||b_P|| el esfuerzo de P, *)
(*                                                                    *)
(* cuya pendiente es gamma(v) = mu'/(lambda' v^2) — la libertad-de-   *)
(* meta— mientras su ganancia de continuacion es R0(v) = v lambda'/mu'*)
(* —cuya frontera |lambda| = 1 esta en R0 = 1 (§4.6)—. Las dos viven  *)
(* sobre el MISMO v, y por eso quedan atadas:                         *)
(*                                                                    *)
(*   joint_law:  gamma(v) * R0(v)^2 = lambda'/mu',  para v > mu'/lam'.*)
(*                                                                    *)
(* LA HIPOTESIS DE FRONTERA NO ES DECORACION, y la primera version de *)
(* este archivo (2026-09-18) la omitia: enunciaba la ley «para todo   *)
(* v > 0», que es falso. La curva de reaccion u*(v) = 1 - mu'/(v lam')*)
(* existe SOLO donde la cultura esta establecida; por debajo de la    *)
(* frontera colapsa a u* = 0 identicamente, la pendiente es 0 y el    *)
(* producto da 0, no lambda'/mu'. Los dos regimenes se nombran por    *)
(* separado (gamma_above / gamma_below) y el fallo esta probado       *)
(* adentro (joint_law_fails_below_the_frontier), asi que podar la     *)
(* hipotesis rompe la compilacion. frontier_is_R0_one ata la          *)
(* condicion v > mu'/lam' a la frontera R0 = 1 del propio paper, y    *)
(* measured_effort_is_above_the_frontier deja constancia de que la    *)
(* medicion (v = 0.5506, frontera en 1/6) cae del lado bueno.         *)
(*                                                                    *)
(* Constante en v. Medido ademas: gamma por el estimador de dos       *)
(* niveles de la Proposicion 2 da 0.549134 contra 0.549659 en forma   *)
(* cerrada, y gamma_hat * R0^2 = 5.994 contra 6 (error 9.5e-4),       *)
(* `artifacts/gamma_two_level.json`.                                  *)
(*                                                                    *)
(* LO QUE LA LEY DICE DE LAS DOS LIBERTADES depende de leerlas con la *)
(* misma vara. R0 no es un multiplicador: es la ganancia en el estado  *)
(* DEGENERADO sin cultura, y crecer R0 es alejarse de la disolucion. La *)
(* vara del paper para continuar es el margen 1 - rho en la identidad  *)
(* (Proposicion 4). En la identidad u* = 1 - 1/R0 de la logistica, la  *)
(* pendiente del campo es -mu'(R0 - 1)                                 *)
(* (logistic_slope_at_the_identity), asi que con paso eta el margen es *)
(*                                                                    *)
(*   margin(v) = eta mu' (R0(v) - 1)                                  *)
(*             = eta mu' (sqrt(lam'/(mu' gamma(v))) - 1)              *)
(*                                                                    *)
(* (margin_in_terms_of_gamma), decreciente en gamma como el margen     *)
(* 1 - sqrt(gamma) del caso lineal (linear_margin_decreasing): en las  *)
(* dos instancias, mas libertad-de-meta 1 - gamma va con mas margen de *)
(* continuacion (effort_buys_goal_freedom_and_margin). Comparar        *)
(* |lambda| con R0 directamente daria una «ligadura inversa» que solo  *)
(* dice que uno mide cercania al filo desde la identidad y el otro     *)
(* distancia a la disolucion desde el vacio.                          *)
(*                                                                    *)
(*   linear_pattern_holds_at_most_once: la igualdad R0^2 = gamma -- la *)
(*     del Corolario 1 con R0 en lugar de |lambda| -- vale a lo sumo   *)
(*     en un esfuerzo. Es algebra sobre las dos formulas, no una       *)
(*     afirmacion sobre las libertades, porque R0 y |lambda| no son la *)
(*     misma cantidad.                                                 *)
(*                                                                    *)
(* ALCANCE. Es la forma cerrada del punto fijo del instrumento, no la *)
(* dinamica entrenada (el enlace empirico es el 9.5e-4 de arriba); es *)
(* UNA instancia, y la identificacion de u* con la curva de reaccion  *)
(* u(.) de §3 es una eleccion de modelado declarada, no derivada.     *)
(* No se afirma nada sobre la region factible en general.             *)
(*                                                                    *)
(* Verificacion: `./coq/check.sh theories/TwoFreedomsJointLaw.v`.     *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section TwoFreedomsJointLaw.

Variable lam mu : R.
Hypothesis Hlam : 0 < lam.
Hypothesis Hmu : 0 < mu.

(* The instrument's continuation gain; its frontier |lambda| = 1 is R0 = 1. *)
Definition R0_inst (v : R) : R := v * lam / mu.

(* The reaction curve is u*(v) = 1 - mu/(v lam) ONLY where the culture is
   established; below the frontier it collapses to u* = 0 identically.  So the
   reaction SLOPE has two regimes, and they must be named separately -- writing
   one formula for both is the over-claim this file exists to avoid. *)
Definition gamma_above (v : R) : R := mu / (lam * v * v).
Definition gamma_below : R := 0.

Lemma frontier_is_R0_one (v : R) (Hv : 0 < v) :
  mu / lam < v <-> 1 < R0_inst v.
Proof.
  unfold R0_inst, Rdiv. split; intro H.
  - apply Rmult_lt_reg_r with (r := mu); [lra |].
    replace (v * lam * / mu * mu) with (v * lam) by (field; lra).
    apply Rmult_lt_reg_r with (r := / lam); [apply Rinv_0_lt_compat; lra |].
    replace (v * lam * / lam) with v by (field; lra).
    replace (1 * mu * / lam) with (mu * / lam) by ring.
    exact H.
  - apply Rmult_lt_reg_r with (r := lam); [lra |].
    replace (mu * / lam * lam) with mu by (field; lra).
    apply Rmult_lt_reg_r with (r := / mu); [apply Rinv_0_lt_compat; lra |].
    replace (mu * / mu) with 1 by (field; lra).
    replace (v * lam * / mu) with (v * lam / mu) by (unfold Rdiv; ring).
    exact H.
Qed.

(* THE JOINT LAW -- and it holds ABOVE THE FRONTIER, which is where the
   reaction curve exists at all. *)
Theorem joint_law (v : R) (Hv : 0 < v) (Hfront : mu / lam < v) :
  gamma_above v * (R0_inst v * R0_inst v) = lam / mu.
Proof.
  unfold gamma_above, R0_inst. field. split; lra.
Qed.

(* AND IT FAILS BELOW IT, which is why the hypothesis is not decoration:
   there the culture has collapsed, the reaction slope is exactly 0, and the
   product is 0 instead of lam/mu.  Pruning `Hfront` breaks this file. *)
Theorem joint_law_fails_below_the_frontier (v : R) (Hv : 0 < v) :
  gamma_below * (R0_inst v * R0_inst v) = 0 /\ 0 < lam / mu.
Proof.
  unfold gamma_below. split.
  - ring.
  - unfold Rdiv. apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra].
Qed.

Lemma gamma_pos (v : R) (Hv : 0 < v) : 0 < gamma_above v.
Proof.
  unfold gamma_above, Rdiv.
  apply Rmult_lt_0_compat; [lra |].
  apply Rinv_0_lt_compat. repeat apply Rmult_lt_0_compat; lra.
Qed.

Theorem gamma_strictly_decreasing (v w : R) (Hv : 0 < v) (Hw : v < w) :
  gamma_above w < gamma_above v.
Proof.
  assert (Hw0 : 0 < w) by lra.
  assert (Hd : 0 < (w - v) * (w + v)) by (apply Rmult_lt_0_compat; lra).
  assert (Hsq : v * v < w * w) by nra.
  assert (Hvv : 0 < lam * v * v) by (repeat apply Rmult_lt_0_compat; lra).
  assert (Hww : 0 < lam * w * w) by (repeat apply Rmult_lt_0_compat; lra).
  assert (Hlt : lam * v * v < lam * w * w) by nra.
  unfold gamma_above, Rdiv.
  apply Rmult_lt_compat_l; [lra |].
  apply Rinv_lt_contravar; [apply Rmult_lt_0_compat; assumption | exact Hlt].
Qed.

Theorem R0_strictly_increasing (v w : R) (Hv : 0 < v) (Hw : v < w) :
  R0_inst v < R0_inst w.
Proof.
  assert (Hinv : 0 < / mu) by (apply Rinv_0_lt_compat; lra).
  unfold R0_inst, Rdiv.
  apply Rmult_lt_compat_r; [exact Hinv |].
  apply Rmult_lt_compat_r; lra.
Qed.

(* Algebra of the two formulas: if R0^2 = gamma held, gamma would be pinned. *)
Theorem linear_pattern_pins_gamma (v : R) (Hv : 0 < v) (Hfront : mu / lam < v) :
  R0_inst v * R0_inst v = gamma_above v ->
  gamma_above v * gamma_above v = lam / mu.
Proof.
  intro H. pose proof (joint_law v Hv Hfront) as J. rewrite H in J. exact J.
Qed.

(* ... and R0^2 = gamma holds at most at ONE effort.  Algebra about the two
   formulas, not a claim about the freedoms: R0 is a gain at the degenerate
   state, |lambda| in Corolario 1 a multiplier. *)
Theorem linear_pattern_holds_at_most_once (v w : R)
    (Hv : 0 < v) (Hw : 0 < w)
    (Hfv : mu / lam < v) (Hfw : mu / lam < w) :
  R0_inst v * R0_inst v = gamma_above v ->
  R0_inst w * R0_inst w = gamma_above w ->
  v = w.
Proof.
  intros Hv' Hw'.
  pose proof (linear_pattern_pins_gamma v Hv Hfv Hv') as Jv.
  pose proof (linear_pattern_pins_gamma w Hw Hfw Hw') as Jw.
  pose proof (gamma_pos v Hv) as Pv.
  pose proof (gamma_pos w Hw) as Pw.
  assert (Heq : gamma_above v = gamma_above w) by nra.
  destruct (Rtotal_order v w) as [Hlt | [Heqvw | Hgt]].
  - pose proof (gamma_strictly_decreasing v w Hv Hlt). lra.
  - exact Heqvw.
  - pose proof (gamma_strictly_decreasing w v Hw Hgt). lra.
Qed.

(* Effort lowers gamma and raises R0. *)
Theorem effort_lowers_gamma_and_raises_R0 (v w : R)
    (Hv : 0 < v) (Hw : v < w) (Hfront : mu / lam < v) :
  gamma_above w < gamma_above v /\ R0_inst v < R0_inst w.
Proof.
  split.
  - apply gamma_strictly_decreasing; assumption.
  - apply R0_strictly_increasing; assumption.
Qed.

(* THE READING.  The instrument's adoption field is u (v lam (1 - u) - mu);
   its slope at the identity u* = 1 - 1/R0 is -mu (R0 - 1). *)
Definition logistic_slope (v u : R) : R := v * lam * (1 - u) - mu - v * lam * u.

Lemma logistic_slope_at_the_identity (v : R) (Hv : 0 < v) :
  logistic_slope v (1 - 1 / R0_inst v) = - (mu * (R0_inst v - 1)).
Proof. unfold logistic_slope, R0_inst. field. split; lra. Qed.

(* With step eta the identity's multiplier is 1 - eta mu (R0 - 1), so its
   continuation margin (Proposicion 4) is eta mu (R0 - 1). *)
Definition margin_inst (eta v : R) : R := eta * mu * (R0_inst v - 1).

Theorem margin_in_terms_of_gamma (eta v : R) (Hv : 0 < v) :
  margin_inst eta v = eta * mu * (sqrt (lam / (mu * gamma_above v)) - 1).
Proof.
  unfold margin_inst.
  assert (HR : 0 < R0_inst v).
  { unfold R0_inst, Rdiv. apply Rmult_lt_0_compat;
      [apply Rmult_lt_0_compat; lra | apply Rinv_0_lt_compat; lra]. }
  assert (Hsq : lam / (mu * gamma_above v) = R0_inst v * R0_inst v).
  { unfold gamma_above, R0_inst. field. split; lra. }
  rewrite Hsq, sqrt_square by lra. reflexivity.
Qed.

(* In this instance, as in the linear case, more goal-freedom (lower gamma)
   comes with MORE continuation margin. *)
Theorem effort_buys_goal_freedom_and_margin (eta v w : R)
    (Heta : 0 < eta) (Hv : 0 < v) (Hw : v < w) :
  gamma_above w < gamma_above v /\ margin_inst eta v < margin_inst eta w.
Proof.
  split.
  - apply gamma_strictly_decreasing; assumption.
  - unfold margin_inst.
    pose proof (R0_strictly_increasing v w Hv Hw) as H.
    assert (Hem : 0 < eta * mu) by (apply Rmult_lt_0_compat; lra).
    apply Rmult_lt_compat_l; lra.
Qed.

(* margin_inst is the RATE eta mu (R0 - 1). Proposicion 4's margin is
   1 - |multiplier| = 1 - |1 - margin_inst|, and the two agree only while the
   step is small, eta mu (R0 - 1) <= 1 (edition-1 read, 2026-11-19: the paper
   said «el margen es eta mu (R0 - 1)» with no step condition). Past 1 the
   multiplier is negative and the margin is 2 - rate; past 2 the established
   culture is unstable. Both cases are lemmas so the condition cannot be pruned. *)
Theorem rate_is_the_margin_for_a_small_step (eta v : R)
    (Hpos : 0 <= margin_inst eta v) (Hsmall : margin_inst eta v <= 1) :
  1 - Rabs (1 - margin_inst eta v) = margin_inst eta v.
Proof. rewrite Rabs_right by lra. lra. Qed.

Theorem large_step_margin_is_two_minus_rate (eta v : R)
    (Hlarge : 1 <= margin_inst eta v) :
  1 - Rabs (1 - margin_inst eta v) = 2 - margin_inst eta v.
Proof. rewrite Rabs_left1 by lra. lra. Qed.

Theorem too_large_step_destabilizes_the_culture (eta v : R)
    (Htoo : 2 < margin_inst eta v) :
  1 < Rabs (1 - margin_inst eta v).
Proof. rewrite Rabs_left1 by lra. lra. Qed.

(* Observacion 24 as the paper now states it: above the frontier and with a
   small step, more effort lowers gamma and raises Proposicion 4's margin. *)
Theorem effort_buys_goal_freedom_and_prop4_margin (eta v w : R)
    (Heta : 0 < eta) (Hv : 0 < v) (Hw : v < w) (Hfront : mu / lam < v)
    (Hsmall : margin_inst eta w <= 1) :
  gamma_above w < gamma_above v /\
  1 - Rabs (1 - margin_inst eta v) < 1 - Rabs (1 - margin_inst eta w).
Proof.
  destruct (effort_buys_goal_freedom_and_margin eta v w Heta Hv Hw) as [Hg Hm].
  split; [exact Hg|].
  assert (HR : 1 < R0_inst v) by (apply (proj1 (frontier_is_R0_one v Hv)); exact Hfront).
  assert (Hpos : 0 <= margin_inst eta v).
  { unfold margin_inst. apply Rmult_le_pos; [apply Rmult_le_pos|]; lra. }
  rewrite (rate_is_the_margin_for_a_small_step eta v Hpos) by lra.
  rewrite (rate_is_the_margin_for_a_small_step eta w) by lra.
  exact Hm.
Qed.

End TwoFreedomsJointLaw.

(* The linear case's margin 1 - sqrt(gamma) is decreasing in gamma too. *)
Lemma linear_margin_decreasing (g1 g2 : R) (H0 : 0 <= g1) (H : g1 < g2) :
  1 - sqrt g2 < 1 - sqrt g1.
Proof.
  assert (sqrt g1 < sqrt g2) by (apply sqrt_lt_1_alt; lra).
  lra.
Qed.

(* The configuration actually measured (lambda' = 3, mu' = 1/2), whose frontier
   sits at v = 1/6 and whose measured effort was v = 0.5506 -- comfortably above
   it, so the measurement lives in the regime where the law holds.  Kept concrete
   INSIDE the file so pruning the general statement breaks a numeric check. *)
Example joint_constant_at_the_measured_configuration (v : R)
    (Hv : 0 < v) (Hfront : (1/2) / 3 < v) :
  gamma_above 3 (1/2) v * (R0_inst 3 (1/2) v * R0_inst 3 (1/2) v) = 6.
Proof.
  rewrite (joint_law 3 (1/2) ltac:(lra) ltac:(lra) v Hv Hfront). field.
Qed.

Example measured_effort_is_above_the_frontier : (1/2) / 3 < 5506 / 10000.
Proof. lra. Qed.
