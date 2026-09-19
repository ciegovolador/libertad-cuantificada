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
(* Y LA CARGA UTIL ES EL CONTRASTE, no la identidad. El Corolario 1   *)
(* da, para el juego bilateral afin, |lambda|^2 = |gamma|: las dos    *)
(* libertades ligadas de forma DIRECTA. Aca la ligadura es INVERSA,   *)
(* R0^2 = (lambda'/mu')/gamma, y las dos afirmaciones no pueden valer *)
(* juntas mas que en un punto:                                        *)
(*                                                                    *)
(*   linear_pattern_holds_at_most_once: si el patron lineal valiera   *)
(*     en dos esfuerzos distintos de este instrumento, los dos serian *)
(*     el mismo esfuerzo. Se cruzan en un punto, no sobre una curva.  *)
(*                                                                    *)
(*   effort_buys_both_freedoms: y el signo se invierte. Aca empujar   *)
(*     mas BAJA gamma (sube la libertad-de-meta 1-gamma) y SUBE R0 a  *)
(*     la vez; en el caso lineal gamma y |lambda| se mueven juntas.   *)
(*     Mismos dos ejes, dependencia de signo opuesto.                 *)
(*                                                                    *)
(* O sea: la concavidad del caso lineal NO generaliza a la instancia  *)
(* softmax, y §5 item 10 puede dejar de decir que no hay restriccion  *)
(* conjunta demostrada — hay una, con su contraejemplo al lado.       *)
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

(* THE PAYLOAD, PART 1. *)
Theorem linear_pattern_pins_gamma (v : R) (Hv : 0 < v) (Hfront : mu / lam < v) :
  R0_inst v * R0_inst v = gamma_above v ->
  gamma_above v * gamma_above v = lam / mu.
Proof.
  intro H. pose proof (joint_law v Hv Hfront) as J. rewrite H in J. exact J.
Qed.

(* THE PAYLOAD, PART 2: Corolario 1's |lambda|^2 = |gamma| can meet this
   instrument at most at ONE effort -- a point, not a curve. *)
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

(* THE PAYLOAD, PART 3: opposite sign to the linear case. *)
Theorem effort_buys_both_freedoms (v w : R)
    (Hv : 0 < v) (Hw : v < w) (Hfront : mu / lam < v) :
  gamma_above w < gamma_above v /\ R0_inst v < R0_inst w.
Proof.
  split.
  - apply gamma_strictly_decreasing; assumption.
  - apply R0_strictly_increasing; assumption.
Qed.

End TwoFreedomsJointLaw.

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
