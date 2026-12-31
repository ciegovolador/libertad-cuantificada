(**********************************************************************)
(* TanhResidualMapConvergence.v                                       *)
(*                                                                    *)
(* THE MAP, NOT THE FLOW. For two regions with keys +-1 the behaviour *)
(* is b(p) = A + B tanh(p/T). On the branch of negative feedback,     *)
(* B < 0, the flow p' = b(p) is globally stable. This file proves the *)
(* same for the residual step                                         *)
(*                                                                    *)
(*     F(p) = p + eta b(p),   with   eta L < 2,   L := |B| / T,       *)
(*                                                                    *)
(* L being the largest slope of b. The local threshold eta < 2/s,     *)
(* with s the slope at the fixed point, is weaker: away from the      *)
(* fixed point the slope grows up to L >= s, and the step overshoots. *)
(*                                                                    *)
(* THE ARGUMENT, no compactness and no limit theorem.                 *)
(*  - By the mean value theorem on tanh,                              *)
(*        F(p) - pstar = (1 - eta L sigma) (p - pstar),               *)
(*    with sigma = 1 - tanh(xi)^2 in (0, 1]  (trm_contraction_on_ball)*)
(*  - On the ball |p - pstar| <= R the point xi stays within          *)
(*    M_R = (2|pstar| + R)/T of 0, so sigma >= 1 - tanh(M_R)^2 > 0,   *)
(*    and the factor is at most                                       *)
(*        k_R = max(1 - eta L (1 - tanh(M_R)^2), eta L - 1) < 1,      *)
(*    which is >= 0 (trm_k_lt_1, trm_k_nonneg).                       *)
(*  - Distances only shrink, so the orbit never leaves its starting   *)
(*    ball, and |p_n - pstar| <= k_R^n |p_0 - pstar|                  *)
(*    (trm_orbit_geometric). Hence every orbit converges to pstar     *)
(*    (trm_orbit_converges), at a geometric rate set by its start.    *)
(*                                                                    *)
(* SCOPE. One coordinate, two regions, keys +-1, step bound           *)
(* eta L < 2. The existence of pstar is a hypothesis (Hfix); it holds *)
(* iff |A| < |B|. Whether a step between 2/L and 2/s still converges  *)
(* globally is not decided here.                                      *)
(*                                                                    *)
(* 14 Qed, 0 Admitted; coqc and ./coq/check.sh exit 0.              *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.UniformDecreaseRate.
Open Scope R_scope.

Lemma trm_abs_inv (x M : R) : Rabs x <= M -> - M <= x <= M.
Proof. unfold Rabs. destruct (Rcase_abs x); intro; lra. Qed.

Lemma trm_abs_le (x M : R) : - M <= x <= M -> Rabs x <= M.
Proof. unfold Rabs. destruct (Rcase_abs x); intro; lra. Qed.

Lemma trm_tanh_odd (x : R) : mytanh (- x) = - mytanh x.
Proof.
  unfold mytanh. rewrite Ropp_involutive.
  assert (H : exp (- x) + exp x > 0) by (pose proof (exp_pos x); pose proof (exp_pos (- x)); lra).
  field. lra.
Qed.

Lemma trm_tanh_mono (x y : R) : x <= y -> mytanh x <= mytanh y.
Proof.
  intro H. destruct (Rle_lt_or_eq_dec _ _ H) as [Hlt | Heq].
  - left. apply mytanh_increasing. exact Hlt.
  - right. rewrite Heq. reflexivity.
Qed.

(* |x| <= M  =>  tanh(x)^2 <= tanh(M)^2 *)
Lemma trm_tanh_sq_le (x M : R) : Rabs x <= M -> mytanh x * mytanh x <= mytanh M * mytanh M.
Proof.
  intro H. assert (HM : 0 <= M) by (pose proof (Rabs_pos x); lra).
  assert (H0 : mytanh 0 = 0) by apply tanh_zero.
  assert (Hup : mytanh x <= mytanh M) by (apply trm_tanh_mono; apply trm_abs_inv in H; lra).
  assert (Hlo : - mytanh M <= mytanh x).
  { rewrite <- trm_tanh_odd. apply trm_tanh_mono. apply trm_abs_inv in H. lra. }
  assert (HMp : 0 <= mytanh M) by (rewrite <- H0; apply trm_tanh_mono; exact HM).
  nra.
Qed.

(* mean value on tanh, with the slope bounded by the endpoints *)
Lemma trm_tanh_secant (x y M : R) :
  Rabs x <= M -> Rabs y <= M ->
  exists s, mytanh y - mytanh x = s * (y - x) /\
            1 - mytanh M * mytanh M <= s /\ s <= 1.
Proof.
  intros Hx Hy.
  destruct (Rtotal_order x y) as [Hlt | [Heq | Hgt]].
  - destruct (MVT_cor1 mytanh x y mytanh_derivable_fn Hlt) as [c [Hc Hint]].
    rewrite mytanh_derive_pt in Hc.
    exists (1 - mytanh c * mytanh c). split; [exact Hc|].
    assert (Hcm : Rabs c <= M).
    { apply trm_abs_inv in Hx. apply trm_abs_inv in Hy. apply trm_abs_le. lra. }
    pose proof (trm_tanh_sq_le c M Hcm).
    assert (0 <= mytanh c * mytanh c) by nra. lra.
  - exists 1. subst. split; [ring|]. split; [|lra].
    assert (0 <= mytanh M * mytanh M) by nra. lra.
  - destruct (MVT_cor1 mytanh y x mytanh_derivable_fn Hgt) as [c [Hc Hint]].
    rewrite mytanh_derive_pt in Hc.
    exists (1 - mytanh c * mytanh c). split; [lra|].
    assert (Hcm : Rabs c <= M).
    { apply trm_abs_inv in Hx. apply trm_abs_inv in Hy. apply trm_abs_le. lra. }
    pose proof (trm_tanh_sq_le c M Hcm).
    assert (0 <= mytanh c * mytanh c) by nra. lra.
Qed.

Lemma trm_pow_le_1 (k : R) (n : nat) : 0 <= k -> k <= 1 -> k ^ n <= 1.
Proof.
  intros H0 H1. induction n as [| n IH]; simpl; [lra|].
  assert (0 <= k ^ n) by (apply pow_le; exact H0). nra.
Qed.

Section TanhResidualMap.

(* b(p) = A + B tanh(p/T) with B < 0: the behaviour of two regions with keys +-1 on the
   branch of negative feedback; F(p) = p + eta b(p) is its residual step. *)
Variables A B T eta pstar : R.
Hypothesis HT : 0 < T.
Hypothesis HB : B < 0.
Hypothesis Heta : 0 < eta.
Hypothesis Hfix : A + B * mytanh (pstar / T) = 0.

(* L = |B|/T is the largest slope of b; the step bound is eta L < 2. *)
Definition trm_L : R := - B / T.
Hypothesis Hstep : eta * trm_L < 2.

Definition trm_F (p : R) : R := p + eta * (A + B * mytanh (p / T)).

Fixpoint trm_iter (n : nat) (p : R) : R :=
  match n with O => p | S k => trm_F (trm_iter k p) end.

Lemma trm_L_pos : 0 < trm_L.
Proof. unfold trm_L, Rdiv. assert (0 < / T) by (apply Rinv_0_lt_compat; lra). nra. Qed.

(* the contraction factor on the ball of radius R around the fixed point *)
Definition trm_M (R0 : R) : R := (2 * Rabs pstar + R0) / T.
Definition trm_k (R0 : R) : R :=
  Rmax (1 - eta * trm_L * (1 - mytanh (trm_M R0) * mytanh (trm_M R0))) (eta * trm_L - 1).

Lemma trm_k_lt_1 (R0 : R) : trm_k R0 < 1.
Proof.
  unfold trm_k. pose proof (mytanh_deriv_pos (trm_M R0)) as Hd. pose proof trm_L_pos.
  assert (0 < eta * trm_L) by (apply Rmult_lt_0_compat; lra).
  assert (0 < eta * trm_L * (1 - mytanh (trm_M R0) * mytanh (trm_M R0)))
    by (apply Rmult_lt_0_compat; lra).
  apply Rmax_lub_lt; lra.
Qed.

Lemma trm_k_nonneg (R0 : R) : 0 <= trm_k R0.
Proof.
  unfold trm_k. pose proof trm_L_pos.
  assert (Hs : mytanh (trm_M R0) * mytanh (trm_M R0) >= 0) by nra.
  destruct (Rle_dec (eta * trm_L) 1) as [Hle | Hgt].
  - apply Rle_trans with (1 - eta * trm_L * (1 - mytanh (trm_M R0) * mytanh (trm_M R0)));
      [| apply Rmax_l].
    assert (0 <= eta * trm_L) by (apply Rmult_le_pos; lra).
    assert (eta * trm_L * (1 - mytanh (trm_M R0) * mytanh (trm_M R0)) <= eta * trm_L * 1)
      by (apply Rmult_le_compat_l; lra).
    lra.
  - apply Rle_trans with (eta * trm_L - 1); [lra | apply Rmax_r].
Qed.

Lemma trm_step_identity (p : R) :
  trm_F p - pstar = (p - pstar) + eta * B * (mytanh (p / T) - mytanh (pstar / T)).
Proof. unfold trm_F. assert (A = - (B * mytanh (pstar / T))) by lra. rewrite H. ring. Qed.

Theorem trm_contraction_on_ball (R0 p : R) :
  0 <= R0 -> Rabs (p - pstar) <= R0 ->
  Rabs (trm_F p - pstar) <= trm_k R0 * Rabs (p - pstar).
Proof.
  intros HR Hp.
  assert (Hpx : Rabs (p / T) <= trm_M R0).
  { unfold trm_M, Rdiv. rewrite Rabs_mult, (Rabs_right (/ T)) by
      (apply Rle_ge; left; apply Rinv_0_lt_compat; lra).
    apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; lra|].
    pose proof (Rabs_triang (p - pstar) pstar). replace (p - pstar + pstar) with p in H by ring.
    pose proof (Rabs_pos pstar). lra. }
  assert (Hsx : Rabs (pstar / T) <= trm_M R0).
  { unfold trm_M, Rdiv. rewrite Rabs_mult, (Rabs_right (/ T)) by
      (apply Rle_ge; left; apply Rinv_0_lt_compat; lra).
    apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; lra|].
    pose proof (Rabs_pos pstar). lra. }
  destruct (trm_tanh_secant (pstar / T) (p / T) (trm_M R0) Hsx Hpx) as [s [Hs [Hlo Hhi]]].
  rewrite trm_step_identity, Hs.
  assert (Hfac : (p - pstar) + eta * B * (s * (p / T - pstar / T))
                 = (1 - eta * trm_L * s) * (p - pstar)).
  { unfold trm_L. field. lra. }
  rewrite Hfac, Rabs_mult. apply Rmult_le_compat_r; [apply Rabs_pos|].
  pose proof trm_L_pos.
  assert (HeL : 0 < eta * trm_L) by (apply Rmult_lt_0_compat; lra).
  assert (Hup : 1 - eta * trm_L * s <= 1 - eta * trm_L * (1 - mytanh (trm_M R0) * mytanh (trm_M R0))).
  { assert (eta * trm_L * (1 - mytanh (trm_M R0) * mytanh (trm_M R0)) <= eta * trm_L * s)
      by (apply Rmult_le_compat_l; lra). lra. }
  assert (Hdn : eta * trm_L - 1 >= - (1 - eta * trm_L * s)).
  { assert (eta * trm_L * s <= eta * trm_L * 1) by (apply Rmult_le_compat_l; lra). lra. }
  unfold trm_k. apply trm_abs_le. split.
  - pose proof (Rmax_r (1 - eta * trm_L * (1 - mytanh (trm_M R0) * mytanh (trm_M R0)))
                       (eta * trm_L - 1)). lra.
  - pose proof (Rmax_l (1 - eta * trm_L * (1 - mytanh (trm_M R0) * mytanh (trm_M R0)))
                       (eta * trm_L - 1)). lra.
Qed.

(* every orbit converges to the fixed point, geometrically, at the rate of its starting ball *)
Theorem trm_orbit_geometric (p0 : R) (n : nat) :
  Rabs (trm_iter n p0 - pstar) <= trm_k (Rabs (p0 - pstar)) ^ n * Rabs (p0 - pstar).
Proof.
  set (R0 := Rabs (p0 - pstar)).
  assert (HR : 0 <= R0) by apply Rabs_pos.
  pose proof (trm_k_nonneg R0) as Hk0. pose proof (trm_k_lt_1 R0) as Hk1.
  induction n as [| n IH].
  - simpl trm_iter. simpl pow. fold R0. lra.
  - simpl trm_iter. simpl pow.
    assert (Hin : Rabs (trm_iter n p0 - pstar) <= R0).
    { apply Rle_trans with (trm_k R0 ^ n * R0); [exact IH|].
      assert (trm_k R0 ^ n <= 1) by (apply trm_pow_le_1; lra). nra. }
    pose proof (trm_contraction_on_ball R0 (trm_iter n p0) HR Hin) as Hc.
    apply Rle_trans with (trm_k R0 * Rabs (trm_iter n p0 - pstar)); [exact Hc|].
    rewrite Rmult_assoc. apply Rmult_le_compat_l; [exact Hk0 | exact IH].
Qed.

(* hence every orbit converges to the fixed point *)
Theorem trm_orbit_converges (p0 eps : R) :
  0 < eps -> exists N : nat, forall n : nat, (N <= n)%nat -> Rabs (trm_iter n p0 - pstar) < eps.
Proof.
  intro He. set (R0 := Rabs (p0 - pstar)).
  assert (HR0 : 0 <= R0) by apply Rabs_pos.
  destruct (Req_dec R0 0) as [Hz | Hnz].
  - exists O. intros n _. pose proof (trm_orbit_geometric p0 n) as G. fold R0 in G.
    rewrite Hz, Rmult_0_r in G. lra.
  - assert (HRp : 0 < R0) by lra.
    assert (Hk : Rabs (trm_k R0) < 1).
    { rewrite Rabs_right; [apply trm_k_lt_1 | apply Rle_ge, trm_k_nonneg]. }
    assert (Hq : 0 < eps / R0).
    { unfold Rdiv. apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra]. }
    destruct (pow_lt_1_zero (trm_k R0) Hk (eps / R0) Hq) as [N HN].
    exists N. intros n Hn. pose proof (trm_orbit_geometric p0 n) as G. fold R0 in G.
    specialize (HN n Hn).
    rewrite Rabs_right in HN by (apply Rle_ge, pow_le, trm_k_nonneg).
    assert (Hlt : trm_k R0 ^ n * R0 < eps / R0 * R0) by (apply Rmult_lt_compat_r; lra).
    replace (eps / R0 * R0) with eps in Hlt by (field; lra). lra.
Qed.

End TanhResidualMap.
