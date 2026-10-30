(**********************************************************************)
(* CERTIFICADO DE LYAPUNOV: LA PIEZA 2 DE la estabilidad rapida                        *)
(*                                                                    *)
(* la estabilidad rapida pide tres cosas sobre el campo rapido h(x) = F(x) - x:        *)
(*   1. equilibrio unico                                              *)
(*   2. globalmente asintoticamente estable para xdot = h(x)          *)
(*   3. rho(D_x F) < 1                                                *)
(* La cadena de esta linea cerro 1 y 3 sobre el mapa acoplado. La     *)
(* pieza 2 NUNCA se habia intentado, y el propio aviso de K.4 anota   *)
(* que mapa y EDO comparten los equilibrios pero NO, en general, la   *)
(* globalidad -- de modo que la contraccion del mapa no la da gratis. *)
(*                                                                    *)
(* EL ARGUMENTO                                                       *)
(*                                                                    *)
(* Con V(x) := ||x - xstar||^2 en la norma de un producto interno en  *)
(* el que F contrae con factor q:                                     *)
(*                                                                    *)
(*   Vdot = 2<x-xstar, F(x)-x>                                        *)
(*        = 2<x-xstar, F(x)-F(xstar)> - 2||x-xstar||^2                *)
(*       <= 2q||x-xstar||^2 - 2||x-xstar||^2                          *)
(*        = -2(1-q) V,                                                *)
(*                                                                    *)
(* donde el paso del medio es Cauchy-Schwarz mas la contraccion       *)
(* (cross_term_bound). Da estabilidad exponencial GLOBAL con tasa     *)
(* EXPLICITA 2(1-q) > 0, no una existencia.                           *)
(*                                                                    *)
(* QUE SE PRUEBA Y QUE SE IMPORTA -- IMPORTA NO CONFUNDIRLO           *)
(*                                                                    *)
(* Lo probado aqui es la DESIGUALDAD DE DECRECIMIENTO de Lyapunov     *)
(* (lyapunov_decrease), su version estricta fuera del equilibrio      *)
(* (lyapunov_strict) y la positividad de la tasa. El paso de ahi a    *)
(* "globalmente asintoticamente estable" es el TEOREMA DE LYAPUNOV    *)
(* estandar, que NO se mecaniza: se importa, igual que este proyecto  *)
(* importa otros hechos estandar como hipotesis explicitas. Lo que    *)
(* faltaba y ahora existe es el CERTIFICADO; el teorema que lo        *)
(* consume es de manual.                                              *)
(*                                                                    *)
(* ALCANCE HONESTO                                                    *)
(*                                                                    *)
(* - Pide contraccion en la norma de un PRODUCTO INTERNO (euclidea),  *)
(*   no en norma del maximo. El small-gain de CoupledSmallGain.v      *)
(*   contrae en max-norm, asi que este certificado NO se le aplica    *)
(*   directamente: se aplica al regimen amortiguado de K.3, cuyo      *)
(*   umbral T > ||Wq||||Wk||||Wv||RE^2 da contraccion en norma de     *)
(*   operador. Ahi es donde este archivo cierra la pieza 2.           *)
(*   Trasladarlo al caso max-norm pide derivadas de Dini sobre una    *)
(*   norma no suave, y es otro trabajo.                               *)
(* - El producto interno es ABSTRACTO y sus propiedades entran como   *)
(*   hipotesis: no negatividad, Cauchy-Schwarz, y la bilinealidad     *)
(*   junto con F(xstar)=xstar en la UNICA forma en que se usan        *)
(*   (Hdecomp). Son hechos estandar, no supuestos ocultos.            *)
(* - No se afirma unicidad del equilibrio: eso es la pieza 1, que     *)
(*   viene de otro lado.                                              *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)
Require Import Reals Lra.
Require Import Libertad.SlowFlowCannotLearnStability.
Open Scope R_scope.

Lemma sq_le_imp (a b : R) : 0 <= b -> a * a <= b * b -> a <= b.
Proof.
  intros Hb H. destruct (Rle_dec a b) as [Hle | Hgt]; [exact Hle | exfalso].
  assert (Hba : b < a) by lra.
  assert (H1 : b * b <= b * a) by nra.
  assert (H2 : b * a < a * a) by nra.
  lra.
Qed.

Section LyapunovContraccion.

Variable X : Type.
Variable ip  : X -> X -> R.      (* producto interno *)
Variable sub : X -> X -> X.      (* resta vectorial *)
Variable F   : X -> X.
Variable xstar : X.
Variable q : R.

Hypothesis Hq0 : 0 <= q.
Hypothesis Hq1 : q < 1.

(* Hechos estandar del producto interno, importados como hipotesis *)
Hypothesis Hnn : forall u, 0 <= ip u u.
Hypothesis HCS : forall u v, (ip u v) * (ip u v) <= (ip u u) * (ip v v).

(* Bilinealidad mas F(xstar)=xstar, en la UNICA forma en que se usan:
   F(x) - x = (F(x) - F(xstar)) - (x - xstar).                      *)
Hypothesis Hdecomp : forall x,
  ip (sub x xstar) (sub (F x) x)
  = ip (sub x xstar) (sub (F x) (F xstar)) - ip (sub x xstar) (sub x xstar).

(* F contrae con factor q, en la norma de ese producto interno *)
Hypothesis Hcontr : forall x,
  ip (sub (F x) (F xstar)) (sub (F x) (F xstar))
  <= (q * q) * ip (sub x xstar) (sub x xstar).

(* V(x) := ||x - xstar||^2 *)
Definition Vlyap (x : X) : R := ip (sub x xstar) (sub x xstar).

Lemma Vlyap_nonneg (x : X) : 0 <= Vlyap x.
Proof. unfold Vlyap. apply Hnn. Qed.

(* Paso clave: el termino cruzado esta acotado por q veces V *)
Lemma cross_term_bound (x : X) :
  ip (sub x xstar) (sub (F x) (F xstar)) <= q * Vlyap x.
Proof.
  unfold Vlyap.
  set (u := sub x xstar). set (w := sub (F x) (F xstar)).
  assert (HB : 0 <= ip u u) by apply Hnn.
  assert (Hcs : (ip u w) * (ip u w) <= (ip u u) * (ip w w)) by apply HCS.
  assert (Hc : ip w w <= (q * q) * ip u u) by apply Hcontr.
  assert (Hww : 0 <= ip w w) by apply Hnn.
  assert (Hstep : (ip u u) * (ip w w) <= (ip u u) * ((q * q) * ip u u))
    by (apply Rmult_le_compat_l; lra).
  assert (Hsq : (ip u w) * (ip u w) <= (q * ip u u) * (q * ip u u)).
  { apply Rle_trans with ((ip u u) * ((q * q) * ip u u)); [lra | right; ring]. }
  assert (Hqb : 0 <= q * ip u u) by (apply Rmult_le_pos; lra).
  assert (ip u w <= q * ip u u) by (apply sq_le_imp; assumption).
  lra.
Qed.

(* ================================================================== *)
(*  CERTIFICADO DE LYAPUNOV: dV/dt <= -2(1-q) V                       *)
(*  Lo que se prueba es la DESIGUALDAD DE DECRECIMIENTO; el paso a    *)
(*  "globalmente asintoticamente estable" es el teorema de Lyapunov   *)
(*  estandar, que se importa.                                         *)
(* ================================================================== *)
Theorem lyapunov_decrease (x : X) :
  2 * ip (sub x xstar) (sub (F x) x) <= - (2 * (1 - q)) * Vlyap x.
Proof.
  rewrite Hdecomp.
  pose proof (cross_term_bound x) as H.
  unfold Vlyap in *. lra.
Qed.

(* Decrecimiento ESTRICTO fuera del equilibrio *)
Theorem lyapunov_strict (x : X) (Hne : 0 < Vlyap x) :
  2 * ip (sub x xstar) (sub (F x) x) < 0.
Proof.
  pose proof (lyapunov_decrease x) as H.
  assert (0 < (2 * (1 - q)) * Vlyap x) by (apply Rmult_lt_0_compat; lra).
  lra.
Qed.

(* La tasa exponencial es explicita y positiva *)
Theorem lyapunov_rate_pos : 0 < 2 * (1 - q).
Proof. lra. Qed.

End LyapunovContraccion.
