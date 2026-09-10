(**********************************************************************)
(* DiagonalGaugeSymmetrization.v                                       *)
(*                                                                     *)
(* El bicondicional de simetrizacion de la Proposicion 7(iii-bis),     *)
(* mecanizado -- incluido el caso degenerado que lo hacia falso.        *)
(*                                                                     *)
(* POR QUE EXISTE. La fila de la Proposicion 7 en Sec 6.4 marcaba este  *)
(* inciso como demostrado mecanicamente. Fui a ver: lo que estaba en    *)
(* Coq era `sign_axis_is_gauge_invariant` (el SIGNO de b*c sobrevive a  *)
(* la similaridad diagonal) y la exactitud de la cota de Bendixson en   *)
(* el gauge optimo bajo b,c > 0. NINGUN archivo enunciaba el            *)
(* bicondicional. La marca se bajo a ◐ y se nombro el eslabon; esto lo  *)
(* cierra, que es lo que la regla del proyecto pide antes que dejar la  *)
(* nota de alcance.                                                    *)
(*                                                                     *)
(* Y la version que se mecaniza NO es la que decia el paper. Una        *)
(* revision independiente encontro que la forma      *)
(* «existe un cambio de unidades que simetriza J syss b*c > 0» es       *)
(* FALSA en b = c = 0, donde J ya es                                    *)
(* simetrica y D = I sirve mientras b*c = 0 no es > 0. El enunciado     *)
(* correcto lleva esa disyuncion, y es el que se prueba abajo.          *)
(*                                                                     *)
(* Cuenta: para D = diag(d1,d2) invertible,                            *)
(*                                                                     *)
(*     D J D^-1 = [[a, b*d1/d2], [c*d2/d1, d]]                          *)
(*                                                                     *)
(* que es simetrica syss b*d1/d2 = c*d2/d1, syss b*d1^2 = c*d2^2. Como  *)
(* d1^2 y d2^2 son estrictamente positivos, esa igualdad fuerza que b   *)
(* y c compartan signo o sean ambos nulos; y reciprocamente, con b y c  *)
(* del mismo signo el testigo d1 = sqrt|c|, d2 = sqrt|b| la realiza.    *)
(*                                                                     *)
(* Verificacion:                                                       *)
(* `./coq/check.sh theories/DiagonalGaugeSymmetrization.v`.             *)
(**********************************************************************)

Require Import Reals Lra Lia.
Open Scope R_scope.

(* La entrada (1,2) y la (2,1) de D J D^-1, con D = diag(d1,d2). *)
Definition gauged_off_12 (b d1 d2 : R) : R := b * d1 / d2.
Definition gauged_off_21 (c d1 d2 : R) : R := c * d2 / d1.

(* "El gauge D simetriza J": las dos entradas de fuera coinciden. *)
Definition symmetrizes (b c d1 d2 : R) : Prop :=
  gauged_off_12 b d1 d2 = gauged_off_21 c d1 d2.

(* ================================================================== *)
(* 1. La forma sin division: b*d1^2 = c*d2^2.                          *)
(* ================================================================== *)

Lemma symmetrizes_iff_products (b c d1 d2 : R) (H1 : d1 <> 0) (H2 : d2 <> 0) :
  symmetrizes b c d1 d2 <-> b * (d1 * d1) = c * (d2 * d2).
Proof.
  unfold symmetrizes, gauged_off_12, gauged_off_21. split; intro H.
  - replace (b * (d1 * d1)) with ((b * d1 / d2) * (d1 * d2))
      by (field; try assumption).
    replace (c * (d2 * d2)) with ((c * d2 / d1) * (d1 * d2))
      by (field; try assumption).
    rewrite H. reflexivity.
  - replace (b * d1 / d2) with ((b * (d1 * d1)) / (d1 * d2))
      by (field; try (split; assumption)).
    replace (c * d2 / d1) with ((c * (d2 * d2)) / (d1 * d2))
      by (field; try (split; assumption)).
    rewrite H. reflexivity.
Qed.

(* ================================================================== *)
(* 2. NECESIDAD: si algun gauge simetriza, entonces b*c > 0 o b = c = 0.*)
(*    Es donde el enunciado viejo fallaba.                             *)
(* ================================================================== *)

Theorem symmetrizable_forces_same_sign_or_both_zero
  (b c d1 d2 : R) (H1 : d1 <> 0) (H2 : d2 <> 0)
  (Hsym : b * (d1 * d1) = c * (d2 * d2)) :
  b * c > 0 \/ (b = 0 /\ c = 0).
Proof.
  assert (Hd1 : d1 * d1 > 0) by (unfold Rsqr in *; nra).
  assert (Hd2 : d2 * d2 > 0) by (unfold Rsqr in *; nra).
  destruct (Rtotal_order b 0) as [Hb | [Hb | Hb]].
  - (* b < 0 -> c * d2^2 < 0 -> c < 0 -> b*c > 0 *)
    left. assert (Hc : c < 0) by nra. nra.
  - (* b = 0 -> c * d2^2 = 0 -> c = 0 *)
    right. split; [exact Hb |].
    rewrite Hb in Hsym. nra.
  - (* b > 0 -> c > 0 *)
    left. assert (Hc : c > 0) by nra. nra.
Qed.

(* ================================================================== *)
(* 3. SUFICIENCIA, las dos ramas.                                      *)
(* ================================================================== *)

(* El caso degenerado que el enunciado viejo excluia: D = I sirve. *)
Theorem both_zero_is_symmetrizable (b c : R) (Hb : b = 0) (Hc : c = 0) :
  symmetrizes b c 1 1.
Proof.
  unfold symmetrizes, gauged_off_12, gauged_off_21.
  rewrite Hb, Hc. try field.
Qed.

(* Con el mismo signo, el testigo explicito d1 = sqrt|c|, d2 = sqrt|b|. *)
Theorem same_sign_is_symmetrizable (b c : R) (Hbc : b * c > 0) :
  exists d1 d2 : R, d1 <> 0 /\ d2 <> 0 /\ b * (d1 * d1) = c * (d2 * d2).
Proof.
  assert (Hb : b <> 0) by (intro H; rewrite H in Hbc; lra).
  assert (Hc : c <> 0) by (intro H; rewrite H in Hbc; lra).
  exists (sqrt (Rabs c)), (sqrt (Rabs b)).
  assert (Hac : 0 < Rabs c) by (apply Rabs_pos_lt; exact Hc).
  assert (Hab : 0 < Rabs b) by (apply Rabs_pos_lt; exact Hb).
  assert (Hsc : sqrt (Rabs c) <> 0)
    by (apply Rgt_not_eq; apply sqrt_lt_R0; exact Hac).
  assert (Hsb : sqrt (Rabs b) <> 0)
    by (apply Rgt_not_eq; apply sqrt_lt_R0; exact Hab).
  repeat split; try assumption.
  rewrite (sqrt_sqrt (Rabs c)) by lra.
  rewrite (sqrt_sqrt (Rabs b)) by lra.
  (* queda b * |c| = c * |b|, cierto porque b y c comparten signo *)
  destruct (Rtotal_order b 0) as [Hbneg | [Hbz | Hbpos]].
  - assert (Hcneg : c < 0) by nra.
    rewrite (Rabs_left b Hbneg), (Rabs_left c Hcneg). ring.
  - exfalso. apply Hb. exact Hbz.
  - assert (Hcpos : c > 0) by nra.
    rewrite (Rabs_right b) by lra. rewrite (Rabs_right c) by lra. ring.
Qed.

(* ================================================================== *)
(* 4. El bicondicional, en la forma correcta.                          *)
(* ================================================================== *)

Theorem symmetrizable_iff (b c : R) :
  (exists d1 d2 : R, d1 <> 0 /\ d2 <> 0 /\ b * (d1 * d1) = c * (d2 * d2))
  <-> (b * c > 0 \/ (b = 0 /\ c = 0)).
Proof.
  split.
  - intros [d1 [d2 [H1 [H2 Hs]]]].
    apply (symmetrizable_forces_same_sign_or_both_zero b c d1 d2 H1 H2 Hs).
  - intros [Hbc | [Hb Hc]].
    + apply same_sign_is_symmetrizable; exact Hbc.
    + exists 1, 1. repeat split; try lra; try nra.
Qed.

(* Y el testigo de que la disyuncion no es decorativa: con b = c = 0 la
   matriz es simetrizable y sin embargo b*c = 0, de modo que el
   enunciado «syss b*c > 0» es estrictamente falso. *)
Theorem old_biconditional_is_false :
  exists b c : R,
    (exists d1 d2 : R, d1 <> 0 /\ d2 <> 0 /\ b * (d1 * d1) = c * (d2 * d2))
    /\ ~ (b * c > 0).
Proof.
  exists 0, 0. split.
  - exists 1, 1. repeat split; try lra; try nra.
  - lra.
Qed.
