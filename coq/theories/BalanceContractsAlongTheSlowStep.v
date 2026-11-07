(**********************************************************************)
(* El paso lento CONTRAE el desbalance, de modo que el contraejemplo  *)
(* a Lipschitz global vive donde el flujo no puede llegar.            *)
(*                                                                    *)
(* ARTE PREVIO: el invariante q^2 - k^2 es el caso escalar de         *)
(* Q Q^T - K K^T, cuya conservacion bajo flujo gradiente en atencion  *)
(* esta demostrada -- y demostrada COMPLETA -- en Marcotte, Gribonval *)
(* y Peyre, arXiv:2506.06194, Corolario 3.9. No es un aporte de este  *)
(* proyecto. Lo que si se usa aqui, y es el motivo de mecanizarlo:    *)
(* la identidad EXACTA del paso de Euler                              *)
(*     balance_{t+1} = balance_t * (1 - eta^2 m^2),                   *)
(* que no solo conserva sino CONTRAE, y el hecho de que el rayo que   *)
(* refuta la Lipschitz global (SlowFieldNotGloballyLipschitz.v) sale  *)
(* de toda banda |balance| <= B. Juntos: el contraejemplo no es       *)
(* alcanzable desde ninguna inicializacion.                           *)
(*                                                                    *)
(* Lo que NO esta probado: que el campo SEA Lipschitz sobre la banda. *)
(* Numericamente la pendiente tiende a 1/T, y se reduce a acotar      *)
(* sup |u * tanh'(u)|; ese paso se cerro en SlowFieldNotGloballyLipschitz.v (band_slope_sup). *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.UniformDecreaseRate.
Require Import Libertad.SlowFieldNotGloballyLipschitz.
Open Scope R_scope.

Definition rule_balance (q k : R) : R := q * q - k * k.

Definition slow_step_q (eta : R) (m : R -> R) (q k : R) : R :=
  q + eta * (k * m (q * k)).
Definition slow_step_k (eta : R) (m : R -> R) (q k : R) : R :=
  k + eta * (q * m (q * k)).

(* The balance is not merely conserved: one Euler step multiplies it by
   (1 - eta^2 m^2).  Exact identity, no approximation. *)
Theorem balance_drift_is_exact :
  forall eta m q k,
    rule_balance (slow_step_q eta m q k) (slow_step_k eta m q k)
    = rule_balance q k * (1 - eta * eta * (m (q * k)) * (m (q * k))).
Proof.
  intros. unfold rule_balance, slow_step_q, slow_step_k. ring.
Qed.

Theorem balance_never_grows :
  forall eta m q k,
    (forall x, Rabs (m x) <= 1) -> eta * eta <= 2 ->
    Rabs (rule_balance (slow_step_q eta m q k) (slow_step_k eta m q k))
      <= Rabs (rule_balance q k).
Proof.
  intros eta m q k Hm Heta.
  rewrite balance_drift_is_exact, Rabs_mult.
  assert (Hsq : m (q * k) * m (q * k) <= 1).
  { assert (H := Hm (q * k)).
    assert (Hb : Rabs (m (q * k)) * Rabs (m (q * k)) <= 1 * 1).
    { apply Rmult_le_compat; try apply Rabs_pos; assumption. }
    rewrite <- Rabs_mult in Hb. 
    assert (m (q * k) * m (q * k) <= Rabs (m (q * k) * m (q * k)))
      by apply Rle_abs. lra. }
  assert (Hnn : 0 <= m (q * k) * m (q * k)).
  { assert (H := Rle_0_sqr (m (q * k))). unfold Rsqr in H. lra. }
  assert (He : 0 <= eta * eta).
  { assert (H := Rle_0_sqr eta). unfold Rsqr in H. lra. }
  assert (Hprod : eta * eta * (m (q * k)) * (m (q * k)) <= 2).
  { assert (Hr : eta * eta * (m (q * k)) * (m (q * k))
                 = eta * eta * (m (q * k) * m (q * k))) by ring.
    rewrite Hr.
    assert (eta * eta * (m (q * k) * m (q * k)) <= eta * eta * 1)
      by (apply Rmult_le_compat_l; assumption). lra. }
  assert (Hprod0 : 0 <= eta * eta * (m (q * k)) * (m (q * k))).
  { assert (Hr : eta * eta * (m (q * k)) * (m (q * k))
                 = eta * eta * (m (q * k) * m (q * k))) by ring.
    rewrite Hr. apply Rmult_le_pos; assumption. }
  assert (Hfac : Rabs (1 - eta * eta * (m (q * k)) * (m (q * k))) <= 1).
  { apply Rabs_le. lra. }
  assert (H0 : 0 <= Rabs (rule_balance q k)) by apply Rabs_pos.
  assert (Rabs (rule_balance q k) * Rabs (1 - eta * eta * m (q * k) * m (q * k))
          <= Rabs (rule_balance q k) * 1)
    by (apply Rmult_le_compat_l; assumption).
  lra.
Qed.

(* The ray that refutes (H2) leaves EVERY band {|balance| <= B}. Since a step
   never grows |balance|, no trajectory started anywhere can reach it. *)
Theorem blowup_ray_exits_every_band :
  forall B u, exists n, 1 <= n /\ B < Rabs (rule_balance (u / n) n).
Proof.
  intros B u.
  remember (u * u + Rabs B + 1) as n eqn:Hval.
  exists n.
  assert (HB : 0 <= Rabs B) by apply Rabs_pos.
  assert (Huu : 0 <= u * u).
  { assert (H := Rle_0_sqr u). unfold Rsqr in H. lra. }
  assert (Hn1 : 1 <= n) by lra.
  assert (Hn0 : 0 < n) by lra.
  split; [exact Hn1 |].
  assert (Hsq : n <= n * n).
  { assert (H1 : 0 <= (n - 1) * n) by (apply Rmult_le_pos; lra).
    assert (H2 : (n - 1) * n = n * n - n) by ring. lra. }
  assert (Hdiv : u / n * (u / n) <= u * u).
  { assert (Hinv0 : 0 < / n) by (apply Rinv_0_lt_compat; exact Hn0).
    assert (Hinv : / n <= 1).
    { rewrite <- Rinv_1. apply Rinv_le_contravar; lra. }
    assert (Hr : u / n * (u / n) = u * u * (/ n * / n)) by (unfold Rdiv; ring).
    rewrite Hr.
    assert (H3 : / n * / n <= 1 * 1) by (apply Rmult_le_compat; lra).
    assert (H4 : u * u * (/ n * / n) <= u * u * 1)
      by (apply Rmult_le_compat_l; lra). lra. }
  assert (Hneg : rule_balance (u / n) n <= - Rabs B - 1).
  { unfold rule_balance. lra. }
  rewrite Rabs_left1 by lra.
  assert (H := Rle_abs B). lra.
Qed.

(* Why the rule space is the wrong coordinate: the behaviour sees only the
   product q*k, so (q,k) -> (c*q, k/c) changes nothing observable.  The
   balance, in contrast, is NOT gauge invariant -- which is exactly why the
   flow's own conservation law pins a representative in each gauge orbit. *)
Theorem gauge_leaves_behaviour_invariant :
  forall (m : R -> R) c q k, c <> 0 -> m ((c * q) * (k / c)) = m (q * k).
Proof.
  intros m c q k Hc. f_equal. field. exact Hc.
Qed.

Theorem balance_is_not_gauge_invariant :
  exists c q k, c <> 0 /\ rule_balance (c * q) (k / c) <> rule_balance q k.
Proof.
  exists 2, 1, 1. split; [lra |].
  unfold rule_balance. lra.
Qed.
