(* ==================================================================== *)
(* MomentOrderDecidesTheSlowField.v                                     *)
(*                                                                      *)
(* POR QUE el juego lento esta congelado, y que lo rompe. Esto refina    *)
(* SlowRuleGameFrozenAtFastEquilibrium.v de un hecho a una razon.        *)
(*                                                                      *)
(* LA DICOTOMIA. Un parametro lento entra en el logit a traves de algun  *)
(* mapa de la region. Lo que decide si su campo sobrevive al equilibrio  *)
(* rapido es el ORDEN DEL MOMENTO que ese mapa selecciona:               *)
(*                                                                      *)
(*   primer orden  -> MUERE. Si d(alpha_i)/d(theta_j) es una funcion     *)
(*     LINEAL de e_i, entonces sum_i w_i d(alpha_i)/d(theta_j) es esa    *)
(*     misma funcion aplicada al centroide <e>_w -- y el equilibrio      *)
(*     rapido es exactamente <e>_w = 0.                                  *)
(*     (first_moment_coupling_dies_at_equilibrium: general en d, en el   *)
(*      numero de regiones, y en el mapa lineal L.)                      *)
(*                                                                      *)
(*   segundo orden -> SOBREVIVE. El segundo momento                      *)
(*     sum_i w_i e_i e_i^T no es funcion lineal del centroide, y en el   *)
(*     MISMO punto de equilibrio vale 1, no 0.                           *)
(*     (second_moment_survives_the_same_equilibrium, sobre el testigo    *)
(*      de dos regiones en +1/-1 de FastEquilibriumNeedsOriginInHull.v.) *)
(*                                                                      *)
(* POR QUE IMPORTA. La parametrizacion estandar de la atencion acopla    *)
(* SOLO al primer momento:                                              *)
(*     d(alpha_i)/d(W_q) = (W_k e_i) p^T      lineal en e_i              *)
(*     d(alpha_i)/d(W_k) = (W_q p) e_i^T      lineal en e_i              *)
(*     d(alpha_i)/d(W_v) = 0                  (Observacion 5)            *)
(* de modo que el congelamiento no es un accidente de -ln Z: es una      *)
(* consecuencia de que los tres parametros son de primer orden. Y dice   *)
(* cual es la reparacion minima: un parametro que acople a un momento    *)
(* mas alto -- por ejemplo <e_i, Theta e_i> -- tiene campo lento         *)
(* Cov_w(e)/T en el equilibrio, generico no nulo.                        *)
(*                                                                      *)
(* ALCANCE, sin inflar. Lo probado es: (a) primer orden muere, en        *)
(* general; (b) segundo orden no muere, por testigo. La CLASIFICACION    *)
(* completa —exactamente que parametrizaciones de una familia            *)
(* exponencial tienen gradiente reducido identicamente nulo en los       *)
(* puntos criticos de la propia familia— queda ABIERTA, y es la pregunta *)
(* que este archivo deja planteada: no es sobre atencion, es sobre       *)
(* familias exponenciales.                                              *)
(*                                                                      *)
(* Verificado numericamente antes de mecanizar, y la PRIMERA conjetura   *)
(* era FALSA: se probo con alpha no lineal en e pero dejando la          *)
(* dependencia en W_q lineal, y siguio congelado -- el mecanismo es      *)
(* sobre la DERIVADA respecto del parametro, no sobre alpha.             *)
(*                                                                      *)
(* 8 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                            *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.RankOnePrimitives.
Require Import Libertad.SlowRuleGameFrozenAtFastEquilibrium.
Require Import Libertad.FastEquilibriumNeedsOriginInHull.
Open Scope R_scope.

(* A slow parameter enters the logit through some map of the region.  What decides
   whether its field survives the fast equilibrium is the ORDER of the moment that
   map picks out.  First order dies (the fast layer zeroes the first moment);
   second order need not. *)

(* ---- first order: any LINEAR functional of the regions, weighted, is that
        functional of the centroid -- hence dies wherever the centroid dies ---- *)

Definition satweighted (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R)
                       (p : nat -> R) (L : nat -> nat -> R) : nat -> R :=
  fun k => sum_f_R0 (fun i => freeweight nR d Wq Wk Evec T p i * satmv d L (Evec i) k) nR.

Theorem first_moment_coupling_dies_at_equilibrium
  (nR d : nat) (Wq Wk Evec L : nat -> nat -> R) (T : R) (p : nat -> R) :
  (forall l, (l <= d)%nat -> freeebar nR d Wq Wk Evec T p l = 0) ->
  forall k, (k <= d)%nat -> satweighted nR d Wq Wk Evec T p L k = 0.
Proof.
  intros Hz k Hk.
  unfold satweighted.
  (* the same exchange-of-sums that gives b = Wv <e>_w, for an arbitrary linear L *)
  transitivity (satmv d L (freeebar nR d Wq Wk Evec T p) k).
  - unfold satmv, freeebar.
    transitivity (sum_f_R0 (fun i => sum_f_R0
       (fun l => freeweight nR d Wq Wk Evec T p i * (L k l * Evec i l)) d) nR).
    + apply sum_f_R0_ext. intros i _. rewrite sum_f_R0_scal_l. reflexivity.
    + rewrite (sum_f_R0_swap
        (fun i l => freeweight nR d Wq Wk Evec T p i * (L k l * Evec i l)) nR d).
      apply sum_f_R0_ext. intros l _.
      rewrite <- sum_f_R0_scal_l. apply sum_f_R0_ext. intros i _. ring.
  - unfold satmv. apply sum_f_R0_zero. intros l Hl. rewrite Hz by assumption. ring.
Qed.

(* ---- second order: the same equilibrium, and the field does NOT die ---- *)

Definition satsecond (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R)
                     (p : nat -> R) : nat -> nat -> R :=
  fun k l => sum_f_R0 (fun i => freeweight nR d Wq Wk Evec T p i * Evec i k * Evec i l) nR.

(* the witness of FastEquilibriumNeedsOriginInHull.v: two regions at +1 and -1,
   query at the origin.  There the FIRST moment vanishes -- the point is a fast
   equilibrium -- and the SECOND moment is 1. *)
Theorem second_moment_survives_the_same_equilibrium :
  satsecond 1 0 Iw Iw Ew 1 pw 0%nat 0%nat = 1.
Proof.
  unfold satsecond.
  change (sum_f_R0
     (fun i => freeweight 1 0 Iw Iw Ew 1 pw i * Ew i 0%nat * Ew i 0%nat) 1)
    with (freeweight 1 0 Iw Iw Ew 1 pw 0%nat * Ew 0%nat 0%nat * Ew 0%nat 0%nat
        + freeweight 1 0 Iw Iw Ew 1 pw 1%nat * Ew 1%nat 0%nat * Ew 1%nat 0%nat).
  rewrite !w_weight_is_half. unfold Ew. cbv beta iota. field.
Qed.

(* and the first moment there IS zero, so the two coexist at one point *)
Theorem first_moment_vanishes_at_the_same_point :
  freeebar 1 0 Iw Iw Ew 1 pw 0%nat = 0.
Proof.
  unfold freeebar.
  change (sum_f_R0 (fun i => freeweight 1 0 Iw Iw Ew 1 pw i * Ew i 0%nat) 1)
    with (freeweight 1 0 Iw Iw Ew 1 pw 0%nat * Ew 0%nat 0%nat
        + freeweight 1 0 Iw Iw Ew 1 pw 1%nat * Ew 1%nat 0%nat).
  rewrite !w_weight_is_half. unfold Ew. cbv beta iota. field.
Qed.

(* THE DICHOTOMY, assembled: at one and the same fast equilibrium, every
   first-order coupling dies and the second-order coupling does not. *)
Theorem moment_order_decides_the_slow_field :
  (forall L : nat -> nat -> R, forall k, (k <= 0)%nat ->
     satweighted 1 0 Iw Iw Ew 1 pw L k = 0)
  /\ satsecond 1 0 Iw Iw Ew 1 pw 0%nat 0%nat <> 0.
Proof.
  split.
  - intros L k Hk.
    apply (first_moment_coupling_dies_at_equilibrium 1 0 Iw Iw Ew L 1 pw);
      [| exact Hk].
    intros l Hl. assert (Hl0 : l = 0%nat) by lia. subst l.
    exact first_moment_vanishes_at_the_same_point.
  - rewrite second_moment_survives_the_same_equilibrium. lra.
Qed.

(* ==================================================================== *)
(* EL REPARTO DE LAS DOS ESCALAS, POR ORDEN DE MOMENTO.                 *)
(*                                                                      *)
(* El equilibrio rapido anula el PRIMER momento, y con el el campo lento *)
(* (arriba). Pero lo que decide la ESTABILIDAD rapida es el Jacobiano de *)
(* la conducta, que por fluctuacion-disipacion (Apendice C) es           *)
(* (1/T) Cov_w(V,C) Wq -- un objeto de SEGUNDO momento. Y en un punto    *)
(* donde el primer momento se anula, covarianza y segundo momento        *)
(* COINCIDEN, porque el termino mu mu^T desaparece.                      *)
(*                                                                      *)
(* Consecuencia: en el equilibrio rapido el segundo momento sigue vivo   *)
(* y sigue decidiendo la estabilidad, mientras el primero esta muerto y  *)
(* se lleva el juego lento con el. Las dos escalas leen momentos         *)
(* DISTINTOS de la misma distribucion, y el objeto que mantiene viva a   *)
(* la capa rapida es exactamente el que la capa lenta no puede ver.      *)
(* ==================================================================== *)

Definition satcov (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R)
                  (p : nat -> R) : nat -> nat -> R :=
  fun k l => satsecond nR d Wq Wk Evec T p k l
             - freeebar nR d Wq Wk Evec T p k * freeebar nR d Wq Wk Evec T p l.

(* where the first moment dies, covariance = second moment *)
Theorem covariance_is_the_second_moment_at_equilibrium
  (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R) (p : nat -> R) :
  (forall l, (l <= d)%nat -> freeebar nR d Wq Wk Evec T p l = 0) ->
  forall k l, (k <= d)%nat -> (l <= d)%nat ->
    satcov nR d Wq Wk Evec T p k l = satsecond nR d Wq Wk Evec T p k l.
Proof.
  intros Hz k l Hk Hl. unfold satcov.
  rewrite (Hz k Hk), (Hz l Hl). ring.
Qed.

(* THE SPLIT, on the witness: first moment 0, covariance 1.  The slow layer is
   dead there and the object that decides fast stability is not. *)
Theorem the_two_scales_read_different_moments :
  freeebar 1 0 Iw Iw Ew 1 pw 0%nat = 0
  /\ satcov 1 0 Iw Iw Ew 1 pw 0%nat 0%nat = 1.
Proof.
  split; [exact first_moment_vanishes_at_the_same_point |].
  rewrite covariance_is_the_second_moment_at_equilibrium; try lia.
  - exact second_moment_survives_the_same_equilibrium.
  - intros l Hl. assert (Hl0 : l = 0%nat) by lia. subst l.
    exact first_moment_vanishes_at_the_same_point.
Qed.

(* ==================================================================== *)
(* LA CLASIFICACION, y por que es algebra lineal.                       *)
(*                                                                      *)
(* Pregunta: para que g vale  E_w[e] = 0  =>  E_w[g] = 0 ?              *)
(*                                                                      *)
(* Respuesta (argumento de anulador, una pagina): exactamente los g que  *)
(* son combinacion lineal HOMOGENEA de las coordenadas de e. En efecto,  *)
(* el conjunto {w : sum w = 1, sum w e = 0} es afin con espacio director *)
(* V = {v : sum v = 0, sum v e = 0}; pedir <g,w> = 0 en todo el conjunto *)
(* obliga g en V^perp = span{1, e^(1), ..., e^(d)}, y evaluar en un      *)
(* punto del conjunto mata el coeficiente de 1.                          *)
(*                                                                      *)
(* Las dos mitades, mecanizadas: la suficiencia ya esta arriba           *)
(* (first_moment_coupling_dies_at_equilibrium, para cualquier mapa       *)
(* lineal). Lo que falta para "HOMOGENEA" es que la constante NO muera   *)
(* nunca -- y eso es una linea, porque los pesos suman 1.                *)
(* ==================================================================== *)

Definition satweighted_const (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R)
                             (p : nat -> R) (c : R) : R :=
  sum_f_R0 (fun i => freeweight nR d Wq Wk Evec T p i * c) nR.

(* a constant coupling is untouched by the equilibrium: it equals c, always *)
Theorem constant_coupling_never_dies
  (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R) (p : nat -> R) (c : R) :
  satweighted_const nR d Wq Wk Evec T p c = c.
Proof.
  unfold satweighted_const.
  rewrite (sum_f_R0_scal_r (freeweight nR d Wq Wk Evec T p) c nR).
  rewrite freeweight_sums_to_one. ring.
Qed.

(* hence the homogeneity half of the classification: a coupling with a nonzero
   constant component survives EVERY fast equilibrium, so "linear in e" is not
   enough -- it must be homogeneous. *)
Corollary nonzero_constant_survives_every_equilibrium
  (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R) (p : nat -> R) (c : R) :
  c <> 0 -> satweighted_const nR d Wq Wk Evec T p c <> 0.
Proof.
  intro Hc. rewrite constant_coupling_never_dies. exact Hc.
Qed.
