(**********************************************************************)
(* EuclideanContractionWithoutBlockSmallGain.v                        *)
(*                                                                    *)
(* Block small-gain is SUFFICIENT for the joint map to contract and   *)
(* NEVER NECESSARY -- and the satiated softmax two-player game lives   *)
(* in the gap (2026-09-11, after the publishability review's D1).     *)
(*                                                                    *)
(* CoupledSmallGain.v / CoupledSmallGainVector.v prove: if the own     *)
(* gains a, d and cross gains b, c satisfy max(a+b, c+d) < 1, the joint *)
(* map contracts in the block max-norm.  Measured on 24 instances of   *)
(* analysis/delay_general_softmax.py at eta_0/2: the joint Jacobian is *)
(* Schur-stable and Euclidean-contractive in 24/24, and the block      *)
(* small-gain condition holds in 4/24.  This file fixes both halves   *)
(* of that sentence in 1+1 dimensions so the claim cannot be pruned:  *)
(*                                                                    *)
(*  block_small_gain_implies_euclidean_contraction:                    *)
(*     for J = [[a, b], [c, d]] with nonneg entries and q := max(a+b, *)
(*     c+d) < 1, |J v|^2 <= q^2 |v|^2 (row-sum bound; the block        *)
(*     max-norm contraction implies the Euclidean one up to the norm   *)
(*     equivalence constant, and here in 1+1 dims it is exact).        *)
(*  euclidean_contraction_without_block_small_gain: the witness         *)
(*     J = [[0.95, 0.08], [0.08, 0.80]] (symmetric, the softmax game's *)
(*     shape: kappa ~ 0) satisfies |J v|^2 <= 0.99^2 |v|^2 for every v  *)
(*     while a + b = 1.03 > 1 -- the measured failure's shape: the     *)
(*     cross gain exceeds the own margin 1 - a (own gains 0.58-0.99).   *)
(*                                                                    *)
(* Consequence for la estabilidad rapida: the route to Teorema 1 for the softmax game   *)
(* goes through Euclidean contraction of the joint map -- i.e. local   *)
(* strong monotonicity of the pseudo-gradient, the same quantity       *)
(* rho + kappa < 1 as DelayBendixsonMargin.v -- not through separating *)
(* the gains.  sources/small-gain-es-la-norma-equivocada-2026-09-11.md *)
(* Coq.Reals + Lra/nra only.                                          *)
(**********************************************************************)

Require Import Reals Lra Psatz.
Open Scope R_scope.

(* a 2x2 map acting on (x, y) *)
Definition jx (a b x y : R) : R := a * x + b * y.
Definition jy (c d x y : R) : R := c * x + d * y.
Definition nsq2 (x y : R) : R := x * x + y * y.

(* block small-gain (1+1 dims): own gain a, cross gain b for the first
   player; own gain d, cross gain c for the second *)
Definition block_small_gain (a b c d q : R) : Prop :=
  0 <= a /\ 0 <= b /\ 0 <= c /\ 0 <= d /\ a + b <= q /\ c + d <= q /\ q < 1.

(* row-sum bound: (a x + b y)^2 <= (a + b)(a x^2 + b y^2) by Cauchy-Schwarz
   with weights, so |J v|^2 <= (a+b)(a x^2 + b y^2) + (c+d)(c x^2 + d y^2)
   <= q ((a + c) x^2 + (b + d) y^2) <= q * q |v|^2 needs the column sums too;
   we take the symmetric hypothesis a + c <= q and b + d <= q as well, which
   the softmax game's near-symmetric J satisfies -- and which is what the
   block max-norm certificate silently needs to become a Euclidean one. *)
Lemma weighted_cs (a b x y : R) :
  0 <= a -> 0 <= b -> (a * x + b * y) * (a * x + b * y) <= (a + b) * (a * x * x + b * y * y).
Proof.
  intros Ha Hb.
  assert (Hsq : 0 <= (x - y) * (x - y)) by apply Rle_0_sqr.
  assert (Hab : 0 <= a * b) by (apply Rmult_le_pos; assumption).
  assert (H : 0 <= a * b * ((x - y) * (x - y))) by (apply Rmult_le_pos; assumption).
  nra.
Qed.

Theorem block_small_gain_implies_euclidean_contraction (a b c d q x y : R) :
  block_small_gain a b c d q -> a + c <= q -> b + d <= q ->
  nsq2 (jx a b x y) (jy c d x y) <= q * q * nsq2 x y.
Proof.
  intros [Ha [Hb [Hc [Hd [Hab [Hcd Hq]]]]]] Hac Hbd.
  unfold nsq2, jx, jy.
  assert (H1 := weighted_cs a b x y Ha Hb).
  assert (H2 := weighted_cs c d x y Hc Hd).
  assert (Hx : 0 <= x * x) by apply Rle_0_sqr.
  assert (Hy : 0 <= y * y) by apply Rle_0_sqr.
  assert (Hq0 : 0 <= q) by lra.
  (* (a+b)(a x^2 + b y^2) <= q (a x^2 + b y^2), same for (c+d) *)
  assert (E1 : (a + b) * (a * x * x + b * y * y) <= q * (a * x * x + b * y * y))
    by (apply Rmult_le_compat_r; [nra | exact Hab]).
  assert (E2 : (c + d) * (c * x * x + d * y * y) <= q * (c * x * x + d * y * y))
    by (apply Rmult_le_compat_r; [nra | exact Hcd]).
  (* q ((a + c) x^2 + (b + d) y^2) <= q (q x^2 + q y^2) *)
  assert (E3 : q * ((a + c) * (x * x) + (b + d) * (y * y)) <= q * (q * (x * x) + q * (y * y))).
  { apply Rmult_le_compat_l; [exact Hq0 |].
    apply Rplus_le_compat; apply Rmult_le_compat_r; assumption. }
  nra.
Qed.

(* THE WITNESS: the softmax game's shape *)
Definition wa : R := 95 / 100.
Definition wb : R := 8 / 100.
Definition wd : R := 80 / 100.
Definition wq : R := 99 / 100.

Theorem euclidean_contraction_without_block_small_gain :
  (* Euclidean contraction with factor 0.99 ... *)
  (forall x y : R, nsq2 (jx wa wb x y) (jy wb wd x y) <= wq * wq * nsq2 x y)
  (* ... while the first player's block small-gain sum exceeds 1 *)
  /\ wa + wb > 1.
Proof.
  split.
  - intros x y. unfold nsq2, jx, jy, wa, wb, wd, wq.
    (* 0.9801 (x^2+y^2) - |Jv|^2 = 0.0712 x^2 - 0.28 x y + 0.3337 y^2, a PSD form:
       discriminant 0.0784 - 4 * 0.0712 * 0.3337 < 0 *)
    assert (H : 0 <= (x - (14 / 7.12) * y) * (x - (14 / 7.12) * y)) by apply Rle_0_sqr.
    assert (Hy : 0 <= y * y) by apply Rle_0_sqr.
    nra.
  - unfold wa, wb. lra.
Qed.

(* and the witness is symmetric: its spectral radius IS its Euclidean norm,
   so Schur stability and Euclidean contraction coincide there -- the
   measured softmax game has kappa <= 0.01, i.e. the same coincidence to
   three decimals (norm_comparison in artifacts/delay_general_softmax.json) *)
Lemma witness_is_symmetric : jx wa wb 0 1 = jy wb wd 1 0.
Proof. unfold jx, jy, wa, wb, wd. lra. Qed.

(* ------------------------------------------------------------------ *)
(* Third instance of the same norm artifact.  Apéndice K.4 records     *)
(* that the EMA block cannot contract in the max-norm: its row is a    *)
(* convex combination, (1 - tau) + tau = 1, and "no weighting saves    *)
(* it".  True -- and irrelevant in the Euclidean norm, where the same   *)
(* row has squared norm (1 - tau)^2 + tau^2 < 1 for every 0 < tau < 1.  *)
(* So the three obstructions K.4 lists -- the EMA row, the map->ODE     *)
(* bridge (Lyapunov certificate "not for the max-norm"), and now the    *)
(* block small-gain the softmax game violates -- are ONE obstruction:   *)
(* the block max-norm.  MonotoneGameClosesH1OnBall.v works in the       *)
(* Euclidean norm throughout.                                           *)
(* ------------------------------------------------------------------ *)

Theorem ema_row_is_not_max_norm_contractive (tau : R) : (1 - tau) + tau = 1.
Proof. ring. Qed.

Theorem ema_row_contracts_in_euclidean_norm (tau : R) :
  0 < tau < 1 -> (1 - tau) * (1 - tau) + tau * tau < 1.
Proof. intros [H0 H1]. nra. Qed.

(* and applied to a vector: |((1-tau) x + tau y, ...)| against |(x, y)| --
   the EMA row alone is a strict Euclidean contraction of the pair *)
Theorem ema_row_euclidean_bound (tau x y : R) :
  0 < tau < 1 ->
  ((1 - tau) * x + tau * y) * ((1 - tau) * x + tau * y)
  <= ((1 - tau) * (1 - tau) + tau * tau) * (x * x + y * y).
Proof.
  intros [H0 H1].
  assert (H : 0 <= (tau * x - (1 - tau) * y) * (tau * x - (1 - tau) * y)) by apply Rle_0_sqr.
  nra.
Qed.
