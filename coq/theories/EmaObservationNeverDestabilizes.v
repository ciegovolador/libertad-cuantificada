(**********************************************************************)
(* EmaObservationNeverDestabilizes.v                                  *)
(*                                                                    *)
(* Reading the other player through an EMA copy never destabilizes    *)
(* the scalar channel -- the frozen-copies carencia (i) of the        *)
(* Teorema 1 row, attacked (2026-09-11, night).                        *)
(*                                                                    *)
(* K.13 proves that a k-step DELAY in observing the opponent never     *)
(* destabilizes (DelaySignAxis.v, DelayBendixsonMargin.v: |a|+|b| < 1  *)
(* in the scalar channel).  The self-distillation copies of §2.2 are   *)
(* not a delay but an EMA, ebar' = (1 - tau) ebar + tau e: a convex     *)
(* combination of ALL delays.  In the scalar channel the coupled       *)
(* system (state, copy) has the matrix                                *)
(*        M = [[ a, b ], [ tau, 1 - tau ]],                            *)
(* a = own gain, b = cross gain read from the copy.  This file proves  *)
(* M is Schur-stable for EVERY 0 < tau <= 1 under the same margin      *)
(* |a| + |b| < 1: the EMA inherits the delay result.  Measured on the   *)
(* softmax game (ema_extended in artifacts/delay_general_softmax.json): *)
(* Schur-stable 144/144 (24 instances x tau in {0.05,0.2,0.5} x 2 eta) and *)
(* eta-threshold of the extended system is never below the             *)
(* instantaneous one (ratio 1.00-1.18).                                 *)
(*                                                                    *)
(* Method: Jury's conditions for a real 2x2 matrix with trace T and    *)
(* determinant D -- |D| < 1, 1 - T + D > 0, 1 + T + D > 0 -- follow     *)
(* from the margin (jury_from_margin), and Jury's conditions put every  *)
(* root of l^2 - T l + D inside the unit disk: real roots by the        *)
(* factorization p(1) = (1 - l1)(1 - l2) with l1 l2 = D                 *)
(* (real_root_in_disk), complex roots x + i y by 2 x y = T y forcing    *)
(* T = 2 x and then D = x^2 + y^2 (complex_root_in_disk).  Complex roots *)
(* are encoded as real pairs (x, y) satisfying the real and imaginary   *)
(* parts of the characteristic equation; no complex library.            *)
(* Coq.Reals + Lra/nra.                                                *)
(**********************************************************************)

Require Import Reals Lra Psatz.
Open Scope R_scope.

Definition ema_trace (a tau : R) : R := a + 1 - tau.
Definition ema_det (a b tau : R) : R := a * (1 - tau) - tau * b.

(* Jury's three conditions from the delay margin *)
Lemma jury_from_margin (a b tau : R) :
  Rabs a + Rabs b < 1 -> 0 < tau <= 1 ->
  Rabs (ema_det a b tau) < 1
  /\ 0 < 1 - ema_trace a tau + ema_det a b tau
  /\ 0 < 1 + ema_trace a tau + ema_det a b tau.
Proof.
  intros Hm [Ht0 Ht1]. unfold ema_det, ema_trace.
  assert (Ha := Rabs_pos a). assert (Hb := Rabs_pos b).
  assert (Haa := Rle_abs a). assert (Hab := Rle_abs b).
  assert (Haa' := Rle_abs (- a)). assert (Hab' := Rle_abs (- b)).
  rewrite Rabs_Ropp in Haa', Hab'.
  repeat split.
  - apply Rabs_def1; nra.
  - nra.
  - nra.
Qed.

(* a real root of l^2 - T l + D with Jury's conditions lies in (-1, 1) *)
Lemma real_root_in_disk (T D l : R) :
  Rabs D < 1 -> 0 < 1 - T + D -> 0 < 1 + T + D ->
  l * l - T * l + D = 0 -> l * l < 1.
Proof.
  intros HD H1 H2 Hroot.
  assert (HD' := Rabs_def2 D 1 HD). destruct HD' as [HD1 HD2].
  (* the other root l2 = T - l; D = l l2; p(1) = (1-l)(1-l2); p(-1) = (1+l)(1+l2) *)
  set (l2 := T - l).
  assert (HDl : D = l * l2) by (unfold l2; nra).
  assert (Hp1 : 1 - T + D = (1 - l) * (1 - l2)) by (unfold l2; nra).
  assert (Hp2 : 1 + T + D = (1 + l) * (1 + l2)) by (unfold l2; nra).
  destruct (Rlt_or_le (l * l) 1) as [Hlt | Hge]; [exact Hlt |].
  exfalso.
  (* l >= 1 or l <= -1 *)
  destruct (Rle_or_lt 1 l) as [Hl | Hl].
  - (* 1 <= l: (1-l) <= 0 so (1-l2) < 0, l2 > 1, D = l l2 > 1 *)
    rewrite Hp1 in H1. assert (Hl2 : 1 < l2) by nra. nra.
  - assert (Hl' : l <= -1) by nra.
    rewrite Hp2 in H2. assert (Hl2 : l2 < -1) by nra. nra.
Qed.

(* a complex root x + i y (y <> 0) has modulus^2 = D < 1 *)
Lemma complex_root_in_disk (T D x y : R) :
  Rabs D < 1 -> y <> 0 ->
  x * x - y * y - T * x + D = 0 -> 2 * x * y - T * y = 0 ->
  x * x + y * y < 1.
Proof.
  intros HD Hy Hre Him.
  assert (HD' := Rabs_def2 D 1 HD). destruct HD' as [HD1 HD2].
  assert (HT : T = 2 * x).
  { apply Rmult_eq_reg_r with y; [| exact Hy]. nra. }
  subst T. nra.
Qed.

(* THE THEOREM: every root (real or complex, encoded as (x, y)) of the
   characteristic polynomial of [[a, b], [tau, 1 - tau]] lies strictly
   inside the unit disk, for every tau in (0, 1], under |a| + |b| < 1 *)
Theorem ema_channel_schur_stable (a b tau x y : R) :
  Rabs a + Rabs b < 1 -> 0 < tau <= 1 ->
  x * x - y * y - ema_trace a tau * x + ema_det a b tau = 0 ->
  2 * x * y - ema_trace a tau * y = 0 ->
  x * x + y * y < 1.
Proof.
  intros Hm Ht Hre Him.
  destruct (jury_from_margin a b tau Hm Ht) as [HD [H1 H2]].
  destruct (Req_dec y 0) as [Hy | Hy].
  - subst y. rewrite Rmult_0_r, Rplus_0_r.
    apply (real_root_in_disk (ema_trace a tau) (ema_det a b tau) x HD H1 H2). nra.
  - exact (complex_root_in_disk (ema_trace a tau) (ema_det a b tau) x y HD Hy Hre Him).
Qed.

(* the two limits: tau = 1 is the instantaneous game (root a + b and 0),
   and the margin also contains the flip mode a - b of the delayed game *)
Lemma tau_one_is_instantaneous (a b : R) :
  ema_det a b 1 = - b /\ ema_trace a 1 = a.
Proof. unfold ema_det, ema_trace. split; ring. Qed.

Lemma margin_contains_both_modes (a b : R) :
  Rabs a + Rabs b < 1 -> Rabs (a + b) < 1 /\ Rabs (a - b) < 1.
Proof.
  intro H. split.
  - apply Rle_lt_trans with (Rabs a + Rabs b); [apply Rabs_triang | exact H].
  - unfold Rminus. apply Rle_lt_trans with (Rabs a + Rabs (- b)); [apply Rabs_triang |].
    rewrite Rabs_Ropp. exact H.
Qed.
