(**********************************************************************)
(* El weight decay fija el RADIO DE LA CUENCA en el observable:        *)
(* u* = artanh(mu).                                                    *)
(*                                                                    *)
(* De donde sale. RuleSpaceGaugeRedundancy.v dice que el espacio de   *)
(* reglas es redundante: la conducta ve solo el producto u = q*k. La  *)
(* pregunta natural es entonces cual es la dinamica DEL OBSERVABLE, y *)
(* la respuesta es que existe y es autonoma -- pero solo sobre la     *)
(* rebanada balanceada q = k.                                         *)
(*                                                                    *)
(* Por que la rebanada no es una hipotesis. Con weight decay el       *)
(* desbalance q^2 - k^2 decae a tasa EXACTAMENTE 2*mu                 *)
(* (balance_decays_at_rate_two_mu), de modo que la rebanada es        *)
(* exponencialmente atractora: el flujo se fija el gauge SOLO. Sin    *)
(* weight decay el desbalance se conserva en tiempo continuo y se     *)
(* contrae en el paso de Euler (BalanceContractsAlongTheSlowStep.v).  *)
(*                                                                    *)
(* Que dice la ley reducida. Sobre la rebanada,                       *)
(*     u' = 2u (tanh u - mu).                                         *)
(* Con mu = 0 el lado derecho es >= 0 SIEMPRE                         *)
(* (without_weight_decay_the_observable_never_decreases): el juego    *)
(* lento empuja el score hacia arriba para siempre -- la mitad lenta  *)
(* de la acotacion casi segura, vista como un signo en una variable.  *)
(* Con mu > 0 el signo cambia exactamente en tanh(u) = mu, y ese      *)
(* punto es UNICO (the_basin_radius_is_unique), o sea                 *)
(*     u* = artanh(mu).                                               *)
(* Debajo de u* el score vuelve a 0; encima, escapa. El coeficiente   *)
(* de weight decay NO es higiene: fija cuanto puede crecer el score   *)
(* antes de que el entrenamiento deje de volver.                      *)
(*                                                                    *)
(* Lo que NO se afirma aqui. (a) La EXISTENCIA de u* para mu en (0,1) *)
(* esta en WeightDecayFloorThreshold.v (the_basin_radius_exists, forma *)
(* cerrada u* = ln((1+mu)/(1-mu))/2), que importa este archivo; aqui  *)
(* estan el signo a cada lado y la unicidad. (b) Todo es la           *)
(* instancia escalar R=2, c=(+1,-1), T=1; la reduccion a un           *)
(* observable en dimension general no esta hecha. (c) La reduccion es *)
(* del campo lento; no se afirma nada sobre el iterado estocastico.   *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.UniformDecreaseRate.
Require Import Libertad.TanhBoundGlobalContraction.
Require Import Libertad.BalanceContractsAlongTheSlowStep.
Open Scope R_scope.

Definition wd_q (m : R -> R) (mu q k : R) : R := k * m (q * k) - mu * q.
Definition wd_k (m : R -> R) (mu q k : R) : R := q * m (q * k) - mu * k.

(* 1. With weight decay the balance decays at EXACTLY rate 2*mu: the balanced
      slice is exponentially attracting, so the flow gauge-fixes itself. *)
Theorem balance_decays_at_rate_two_mu :
  forall m mu q k,
    2 * q * wd_q m mu q k - 2 * k * wd_k m mu q k
      = - (2 * mu) * rule_balance q k.
Proof. intros. unfold wd_q, wd_k, rule_balance. ring. Qed.

(* 2. ON that slice the observable u = q*k obeys an AUTONOMOUS scalar law. *)
Theorem observable_is_autonomous_on_the_balanced_slice :
  forall m mu q,
    wd_q m mu q q * q + q * wd_k m mu q q
      = 2 * (q * q) * (m (q * q) - mu).
Proof. intros. unfold wd_q, wd_k. ring. Qed.

Lemma mytanh_zero : mytanh 0 = 0.
Proof.
  unfold mytanh. replace (-0) with 0 by ring.
  assert (H := exp_pos 0). field. lra.
Qed.

Lemma mytanh_nonneg_on_nonneg : forall x, 0 <= x -> 0 <= mytanh x.
Proof.
  intros x Hx. destruct (Rle_lt_or_eq_dec 0 x Hx) as [Hlt | Heq].
  - assert (mytanh 0 < mytanh x) by (apply mytanh_increasing; exact Hlt).
    rewrite mytanh_zero in *. lra.
  - rewrite <- Heq, mytanh_zero. lra.
Qed.

(* 3. WITHOUT weight decay the observable never decreases: the slow game pushes
      the score up for ever. This is the slow half of a.s. boundedness failing,
      seen as a one-dimensional sign. *)
Theorem without_weight_decay_the_observable_never_decreases :
  forall q, 0 <= 2 * (q * q) * (mytanh (q * q) - 0).
Proof.
  intro q.
  assert (Hq : 0 <= q * q).
  { assert (H := Rle_0_sqr q). unfold Rsqr in H. lra. }
  assert (Ht : 0 <= mytanh (q * q)) by (apply mytanh_nonneg_on_nonneg; exact Hq).
  assert (0 <= (q * q) * mytanh (q * q)) by (apply Rmult_le_pos; assumption).
  lra.
Qed.

(* 4. With weight decay the sign flips exactly at tanh(u) = mu. *)
Theorem below_the_threshold_the_score_returns :
  forall mu u, 0 < u -> mytanh u < mu -> 2 * u * (mytanh u - mu) < 0.
Proof. intros mu u Hu Hlt. nra. Qed.

Theorem above_the_threshold_the_score_escapes :
  forall mu u, 0 < u -> mu < mytanh u -> 0 < 2 * u * (mytanh u - mu).
Proof. intros mu u Hu Hgt. nra. Qed.

(* 5. And that threshold is UNIQUE: mu fixes one radius, u* = artanh(mu). *)
Theorem the_basin_radius_is_unique :
  forall mu u1 u2, mytanh u1 = mu -> mytanh u2 = mu -> u1 = u2.
Proof.
  intros mu u1 u2 H1 H2.
  destruct (total_order_T u1 u2) as [[Hlt | Heq] | Hgt].
  - assert (mytanh u1 < mytanh u2) by (apply mytanh_increasing; exact Hlt). lra.
  - exact Heq.
  - assert (mytanh u2 < mytanh u1) by (apply mytanh_increasing; exact Hgt). lra.
Qed.
