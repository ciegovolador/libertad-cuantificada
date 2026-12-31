(**********************************************************************)
(* DelaySignAxis.v                                                    *)
(*                                                                    *)
(* Observation delay and the SIGN of the coupling (2026-09-11).       *)
(*                                                                    *)
(* Apendice K.13 proves, for the one-channel satiated LQ reduction,   *)
(* that observing the other player with a k-step delay never          *)
(* destabilizes (SatiatedDelayedGeneralK.v).  analysis/                *)
(* delay_general_softmax.py measured the transfer to the real         *)
(* satiated softmax game (24 instances, k <= 10): same threshold for  *)
(* every k, nothing crosses earlier.  It also found the dichotomy     *)
(* this file mechanizes: the transfer is a fact about the SIGN AXIS   *)
(* of Proposicion 7/8 (the sign of b*c), not about delay alone.       *)
(*                                                                    *)
(* Two-player linear game with own gains a1, a2 and cross gains       *)
(* b1, b2, the other player observed with delay k:                    *)
(*                                                                    *)
(*   p' = a1 p + b1 e_{-k},   e' = a2 e + b2 p_{-k}                    *)
(*   det(l^(k+1) I - l^k A - B) = (l^(k+1) - a1 l^k)(l^(k+1) - a2 l^k) *)
(*                                 - b1 b2  =: D_k(l)                 *)
(*                                                                    *)
(* 1. flip_mode_is_delay_invariant: D_k(-1) = D_0(-1) for every k.    *)
(*    A is block-diagonal and B block-off-diagonal, so the sign flip  *)
(*    S = diag(I,-I) conjugates A+B into A-B; even k sees A+B, odd k  *)
(*    sees A-B, same spectrum, and the period-2 mode l = -1 does not  *)
(*    see the delay.  Any sign of b1 b2.  This is why the measured    *)
(*    thresholds coincide to 1e-5 across k: the flip crossing is      *)
(*    exactly delay-invariant.  The LQ file's boundary rho = 1 is the *)
(*    instance a1 = a2 = 1-rho, b1 = b2 = rho (lq_flip_at_rho_one).   *)
(*                                                                    *)
(* 2. Same-sign coupling (b1 b2 > 0: both players pull the same way,  *)
(*    the satiated game's -eta*w cross gains) with a1 = a2 = a: the   *)
(*    block equation factors into the two scalar modes                *)
(*      l^(k+1) = a l^k + b   and   l^(k+1) = a l^k - b,   b = sqrt(b1 b2) *)
(*    (block_modes_split), the k = 0 spectrum is {a+b, a-b}, stable   *)
(*    iff |a| + b < 1, and then EVERY delayed mode is strictly inside *)
(*    the unit disk for EVERY k: delay_never_destabilizes_same_sign.  *)
(*    The engine is the strict triangle bound root_inside_triangle:   *)
(*    |a| + |c| < 1 -> every root of l^(k+1) = a l^k + c has |l| < 1. *)
(*                                                                    *)
(* 3. Opposite-sign coupling (b1 b2 < 0: pursuit-flight; the sign is  *)
(*    necessary for rotation, not sufficient, so this is not by       *)
(*    itself the rotational Red Queen of Definicion 9) CAN be         *)
(*    destabilized by                                                 *)
(*    delay, and the counterexample is inside the file so that        *)
(*    pruning the sign condition breaks the build:                    *)
(*    a = 1/2, b1 = 39/50, b2 = -39/50.  k = 0: modes 1/2 +- (39/50)i, *)
(*    |.|^2 = 0.8584 < 1 (stable).  k = 1: l = 9/10 + (6/10)i solves  *)
(*    l^2 = a l + (39/50) i exactly and |l|^2 = 1.17 > 1              *)
(*    (delay_destabilizes_opposite_sign).                             *)
(*                                                                    *)
(* 4. Section 5 removes the a1 = a2 restriction: with same-sign       *)
(*    coupling and ANY own gains, k = 0 Schur-stable (f(1) > 0,       *)
(*    f(-1) > 0, |a1+a2| < 2) implies every delayed mode strictly     *)
(*    inside for every k (delay_never_destabilizes_same_sign_general). *)
(*    Engine: radial monotonicity of |l - a| plus the fact that the   *)
(*    circle product (1-2a1c+a1^2)(1-2a2c+a2^2) is minimized at c=+-1, *)
(*    where it equals the k = 0 Schur data squared.                    *)
(*                                                                    *)
(* 5. Everything above delays the reading of the OTHER player.  A     *)
(*    player that reads ITSELF late can be destabilized even with no  *)
(*    coupling, and the counterexample is inside the file:            *)
(*    x' = x - a x_{-1}.  Undelayed, x' = (1 - a) x contracts for      *)
(*    0 < a < 2.  Delayed, the form Q = x^2 - x y + a y^2 (positive    *)
(*    definite for a > 1/4) is multiplied by exactly a at each step   *)
(*    (own_delay_scales_the_form), so for 1 < a < 2 every nonzero     *)
(*    orbit grows (own_delay_destabilizes).                           *)
(*                                                                    *)
(* Honest scope: (i) 2x2 blocks with scalar players; the d x d case  *)
(* is closed natively (coq/theories_native/): DelayFlipBlocks.v (flip *)
(* half, any partition),                                              *)
(* DelaySymmetricBlocksSafe.v (symmetric blocks never destabilized), *)
(* DelayBendixsonMargin.v (rho + kappa < 1), and the softmax game     *)
(* sits inside that margin (analysis/delay_general_softmax.py);       *)
(* (ii) the same-sign theorem needs b1 = b2 = b, i.e. the unit change *)
(* of Proposicion 7(iii-bis) applied by hand; (iii) Schur             *)
(* conditions as the working definition of stability, as in           *)
(* SatiatedDelayedGeneralK.v; (iv) the nonlinear map is not touched.  *)
(*                                                                    *)
(* Dependency: the complex-pair toolkit of SatiatedDelayedGeneralK.v. *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.SatiatedDelayedGeneralK.

Open Scope R_scope.

(* ============================================================ *)
(* 1. the flip mode l = -1 is delay-invariant                     *)
(* ============================================================ *)

(* D_k evaluated at a real l: (l^(k+1) - a1 l^k)(l^(k+1) - a2 l^k) - b1 b2 *)
Definition delay_char_real (a1 a2 b1 b2 l : R) (k : nat) : R :=
  (l ^ (S k) - a1 * l ^ k) * (l ^ (S k) - a2 * l ^ k) - b1 * b2.

Lemma pow_minus_one_S (k : nat) : (-1) ^ (S k) = - (-1) ^ k.
Proof. simpl. ring. Qed.

Lemma pow_minus_one_sq (k : nat) : (-1) ^ k * (-1) ^ k = 1.
Proof.
  rewrite <- Rpow_mult_distr.
  replace (-1 * -1) with 1 by ring.
  apply pow1.
Qed.

Theorem flip_mode_is_delay_invariant (a1 a2 b1 b2 : R) (k : nat) :
  delay_char_real a1 a2 b1 b2 (-1) k = delay_char_real a1 a2 b1 b2 (-1) 0.
Proof.
  unfold delay_char_real.
  rewrite pow_minus_one_S.
  replace (- (-1) ^ k - a1 * (-1) ^ k) with ((-1) ^ k * (- 1 - a1)) by ring.
  replace (- (-1) ^ k - a2 * (-1) ^ k) with ((-1) ^ k * (- 1 - a2)) by ring.
  replace ((-1) ^ k * (- 1 - a1) * ((-1) ^ k * (- 1 - a2)))
    with (((-1) ^ k * (-1) ^ k) * ((- 1 - a1) * (- 1 - a2))) by ring.
  rewrite pow_minus_one_sq.
  simpl. ring.
Qed.

(* the flip crossing: l = -1 is a root of D_k iff (1+a1)(1+a2) = b1 b2,
   independently of k *)
Corollary flip_crossing_condition (a1 a2 b1 b2 : R) (k : nat) :
  delay_char_real a1 a2 b1 b2 (-1) k = 0 <-> (1 + a1) * (1 + a2) = b1 * b2.
Proof.
  rewrite flip_mode_is_delay_invariant.
  unfold delay_char_real. simpl.
  split; intro H; lra.
Qed.

(* the LQ one-channel instance: a1 = a2 = 1 - rho, b1 = b2 = rho; the
   flip crossing is exactly rho = 1, for every k *)
Corollary lq_flip_at_rho_one (rho : R) (k : nat) :
  delay_char_real (1 - rho) (1 - rho) rho rho (-1) k = 0 <-> rho = 1.
Proof.
  rewrite flip_crossing_condition.
  split; intro H; nra.
Qed.

(* ============================================================ *)
(* 2. strict triangle bound: |a| + |c| < 1 keeps every delayed   *)
(*    scalar mode strictly inside the unit disk, for every k      *)
(* ============================================================ *)

Lemma cabs2_sum_le_sq (x y : Cplx) :
  Cabs2 (Cplus x y) <= Rsqr (amp x + amp y).
Proof.
  rewrite cabs2_add.
  assert (Hx : Cabs2 x = amp x * amp x) by (rewrite amp_mul_self; reflexivity).
  assert (Hy : Cabs2 y = amp y * amp y) by (rewrite amp_mul_self; reflexivity).
  rewrite Hx, Hy.
  assert (Hd : Cdoteq x y <= amp x * amp y) by apply cdoteq_le_amp.
  unfold Rsqr. nra.
Qed.

Lemma amp_sum_le (x y : Cplx) : amp (Cplus x y) <= amp x + amp y.
Proof.
  unfold amp at 1.
  assert (Hnn : 0 <= amp x + amp y) by (apply Rplus_le_le_0_compat; apply amp_pos).
  rewrite <- (sqrt_Rsqr (amp x + amp y) Hnn).
  apply sqrt_le_1_alt.
  apply cabs2_sum_le_sq.
Qed.

Lemma amp_scal_abs (a : R) (z : Cplx) : amp (Cscal a z) = Rabs a * amp z.
Proof.
  unfold amp.
  rewrite cabs2_scal.
  rewrite sqrt_mult_alt; [| apply Rle_0_sqr].
  change (sqrt (a * a)) with (sqrt (Rsqr a)).
  rewrite sqrt_Rsqr_abs.
  reflexivity.
Qed.

Lemma amp_pnt_abs (c : R) : amp (Cpnt c) = Rabs c.
Proof.
  unfold amp.
  rewrite cabs2_pnt.
  change (sqrt (c * c)) with (sqrt (Rsqr c)).
  apply sqrt_Rsqr_abs.
Qed.

(* the modulus t = amp l of a root satisfies t^(k+1) <= |a| t^k + |c| *)
Lemma root_modulus_triangle (l : Cplx) (a c : R) (k : nat) :
  Cpow l (S k) = Cplus (Cscal a (Cpow l k)) (Cpnt c) ->
  amp l ^ (S k) <= Rabs a * amp l ^ k + Rabs c.
Proof.
  intro Heq.
  rewrite <- amp_pow.
  rewrite Heq.
  apply Rle_trans with (amp (Cscal a (Cpow l k)) + amp (Cpnt c)).
  - apply amp_sum_le.
  - rewrite amp_scal_abs, amp_pow, amp_pnt_abs.
    apply Rle_refl.
Qed.

Theorem root_inside_triangle (l : Cplx) (a c : R) (k : nat) :
  Rabs a + Rabs c < 1 ->
  Cpow l (S k) = Cplus (Cscal a (Cpow l k)) (Cpnt c) ->
  Cabs2 l < 1.
Proof.
  intros Hsum Heq.
  set (t := amp l).
  assert (Ht0 : 0 <= t) by apply amp_pos.
  assert (Htri : t ^ (S k) <= Rabs a * t ^ k + Rabs c)
    by (apply root_modulus_triangle; exact Heq).
  assert (Ha0 : 0 <= Rabs a) by apply Rabs_pos.
  assert (Hc0 : 0 <= Rabs c) by apply Rabs_pos.
  (* suppose t >= 1 and derive a contradiction *)
  destruct (Rlt_le_dec t 1) as [Ht1 | Hge].
  - rewrite <- (amp_mul_self l). fold t.
    replace 1 with (1 * 1) by ring.
    apply Rmult_le_0_lt_compat; try lra.
  - exfalso.
    assert (Htk : 1 <= t ^ k) by (apply t_ge_1_pow_ge; exact Hge).
    assert (HtS : t ^ (S k) = t * t ^ k) by reflexivity.
    (* t^k (t - |a|) <= |c| < 1 - |a| <= t - |a| <= t^k (t - |a|) *)
    assert (Hgap : t ^ k * (t - Rabs a) <= Rabs c) by (rewrite HtS in Htri; nra).
    assert (Hpos : 0 < t - Rabs a) by lra.
    assert (Hlow : t - Rabs a <= t ^ k * (t - Rabs a)).
    { rewrite <- (Rmult_1_l (t - Rabs a)) at 1.
      apply Rmult_le_compat_r; [lra | exact Htk]. }
    lra.
Qed.

(* ============================================================ *)
(* 3. same-sign coupling, a1 = a2: block modes split and stay     *)
(*    inside for every delay                                     *)
(* ============================================================ *)

(* the block determinant at a complex l, with a1 = a2 = a, b1 = b2 = b:
   (l^(k+1) - a l^k)^2 - b^2 = (X - b)(X + b) with X := l^(k+1) - a l^k *)
Definition delay_mode (l : Cplx) (a : R) (k : nat) : Cplx :=
  Cplus (Cpow l (S k)) (Cscal (- a) (Cpow l k)).

Lemma cabs2_zero_iff (z : Cplx) : Cabs2 z = 0 <-> z = Cpnt 0.
Proof.
  destruct z as [x y]. unfold Cabs2, Cpnt. cbn.
  split.
  - intro H. f_equal; nra.
  - intro H. injection H as Hx Hy. subst. ring.
Qed.

Lemma cmult_zero_split (x y : Cplx) :
  Cmult x y = Cpnt 0 -> x = Cpnt 0 \/ y = Cpnt 0.
Proof.
  intro H.
  assert (Hc : Cabs2 (Cmult x y) = 0) by (rewrite H; unfold Cabs2, Cpnt; cbn; ring).
  rewrite cabs2_mul in Hc.
  destruct (Rmult_integral _ _ Hc) as [Hx | Hy].
  - left. apply cabs2_zero_iff. exact Hx.
  - right. apply cabs2_zero_iff. exact Hy.
Qed.

(* X^2 = b^2 in the complex plane forces X = b or X = -b *)
Lemma block_modes_split (x : Cplx) (b : R) :
  Cmult x x = Cpnt (b * b) -> x = Cpnt b \/ x = Cpnt (- b).
Proof.
  intro H.
  assert (Hprod : Cmult (Cplus x (Cpnt (- b))) (Cplus x (Cpnt b)) = Cpnt 0).
  { destruct x as [u v].
    unfold Cmult, Cplus, Cpnt in *. cbn in *.
    injection H as H1 H2.
    f_equal; nra. }
  destruct (cmult_zero_split _ _ Hprod) as [Hm | Hp].
  - left. destruct x as [u v]. unfold Cplus, Cpnt in *. cbn in *.
    injection Hm as H1 H2. f_equal; lra.
  - right. destruct x as [u v]. unfold Cplus, Cpnt in *. cbn in *.
    injection Hp as H1 H2. f_equal; lra.
Qed.

(* a delayed mode X = +-b is exactly the scalar equation l^(k+1) = a l^k +- b *)
Lemma delay_mode_eq_scalar (l : Cplx) (a c : R) (k : nat) :
  delay_mode l a k = Cpnt c ->
  Cpow l (S k) = Cplus (Cscal a (Cpow l k)) (Cpnt c).
Proof.
  unfold delay_mode. intro H.
  destruct (Cpow l (S k)) as [u v] eqn:E1.
  destruct (Cpow l k) as [p q] eqn:E2.
  unfold Cplus, Cscal, Cpnt in *. cbn in *.
  injection H as H1 H2.
  f_equal; lra.
Qed.

(* k = 0: the two modes are the real numbers a + b and a - b, and the
   Schur condition on both is |a| + |b| < 1 *)
Lemma k0_same_sign_spectrum (a b : R) :
  (Rabs (a + b) < 1 /\ Rabs (a - b) < 1) <-> Rabs a + Rabs b < 1.
Proof.
  split.
  - intros [H1 H2].
    unfold Rabs in *.
    destruct (Rcase_abs a); destruct (Rcase_abs b);
    destruct (Rcase_abs (a + b)); destruct (Rcase_abs (a - b)); lra.
  - intro H.
    unfold Rabs in *.
    destruct (Rcase_abs a); destruct (Rcase_abs b);
    split; destruct (Rcase_abs (a + b)); destruct (Rcase_abs (a - b)); lra.
Qed.

(* the theorem: same-sign coupling, k = 0 stable  ==>  every delayed mode
   strictly inside the unit disk, for every delay k *)
Theorem delay_never_destabilizes_same_sign (l : Cplx) (a b : R) (k : nat) :
  Rabs (a + b) < 1 -> Rabs (a - b) < 1 ->
  Cmult (delay_mode l a k) (delay_mode l a k) = Cpnt (b * b) ->
  Cabs2 l < 1.
Proof.
  intros H1 H2 Hblock.
  assert (Hsum : Rabs a + Rabs b < 1) by (apply k0_same_sign_spectrum; split; assumption).
  destruct (block_modes_split _ _ Hblock) as [Hp | Hm].
  - apply (root_inside_triangle l a b k).
    + exact Hsum.
    + apply delay_mode_eq_scalar. exact Hp.
  - apply (root_inside_triangle l a (- b) k).
    + rewrite Rabs_Ropp. exact Hsum.
    + apply delay_mode_eq_scalar. exact Hm.
Qed.

(* ============================================================ *)
(* 4. opposite-sign coupling: the counterexample, inside the file *)
(* ============================================================ *)

(* a = 1/2, b1 = 39/50, b2 = -39/50: k = 0 modes are a +- (39/50) i *)
Lemma opposite_sign_k0_stable :
  Cabs2 (1 / 2, 39 / 50) < 1 /\ Cabs2 (1 / 2, - (39 / 50)) < 1.
Proof. unfold Cabs2. cbn. split; lra. Qed.

(* k = 1: l = 9/10 + (6/10) i solves l^2 = a l + (39/50) i, i.e. the mode
   X = l^2 - a l equals (0, 39/50), whose square is (0,39/50)^2 = -(39/50)^2
   = b1 b2 -- a root of the k = 1 block determinant -- with |l|^2 = 117/100 *)
Lemma opposite_sign_k1_root :
  delay_mode (9 / 10, 6 / 10) (1 / 2) 1 = (0, 39 / 50).
Proof.
  unfold delay_mode, Cpow, Cmult, Cplus, Cscal, Cpnt. cbn.
  f_equal; field.
Qed.

Lemma opposite_sign_mode_is_block_root :
  Cmult (delay_mode (9 / 10, 6 / 10) (1 / 2) 1) (delay_mode (9 / 10, 6 / 10) (1 / 2) 1)
  = Cpnt ((39 / 50) * (- (39 / 50))).
Proof.
  rewrite opposite_sign_k1_root.
  unfold Cmult, Cpnt. cbn. f_equal; field.
Qed.

Theorem delay_destabilizes_opposite_sign :
  Cabs2 (9 / 10, 6 / 10) > 1.
Proof. unfold Cabs2. cbn. lra. Qed.

(* and the same rotational pair is delay-invariant at the flip mode, as
   item 1 says for any sign: its flip condition (1+a)^2 = b1 b2 is
   9/4 = -(39/50)^2, never true, so the instability above is NOT a flip
   crossing -- it is the oscillatory (Neimark-Sacker-type) crossing that
   the same-sign theorem excludes *)
Lemma opposite_sign_no_flip (k : nat) :
  delay_char_real (1 / 2) (1 / 2) (39 / 50) (- (39 / 50)) (-1) k <> 0.
Proof.
  rewrite flip_crossing_condition. lra.
Qed.

(* ============================================================ *)
(* 5. same-sign coupling with DIFFERENT own gains: k = 0 stable  *)
(*    still implies stable for every delay                       *)
(* ============================================================ *)

(* The block equation with b1 = b2 = b (units of Proposicion 7(iii-bis))
   and own gains a1 <> a2:  l^k (l - a1) * l^k (l - a2) = b^2.  Write
   t = |l| and l = (x, y), c = x / t.  Three facts close it:
   (R) radial: for t >= 1, |c| <= 1, |a| < 1,
         t^2 - 2 a x + a^2  >=  1 - 2 a c + a^2,
       because the difference is (t-1)(t+1-2ac) >= 0;
   (C) on the circle the product P(c) = (1-2a1c+a1^2)(1-2a2c+a2^2) is a
       quadratic in c whose minimum over [-1,1] sits at an endpoint:
       concave (a1 a2 <= 0) -> above its chord; convex with a1,a2 >= 0 ->
       decreasing on [-1,1]; convex with a1,a2 <= 0 -> increasing;
   (S) the endpoints are the k = 0 Schur data: P(+-1) = ((1 -+ a1)(1 -+ a2))^2
       > (b^2)^2.
   Hence |l - a1|^2 |l - a2|^2 > b^4 >= b^4 / t^(4k) for every |l| >= 1:
   no delayed root on or outside the unit circle, for any k. *)

Definition circle_factor (a c : R) : R := 1 - 2 * a * c + a * a.

Lemma ac_lt_one (a c : R) : -1 < a < 1 -> -1 <= c <= 1 -> a * c < 1.
Proof.
  intros [Ha1 Ha2] [Hc1 Hc2].
  destruct (Rle_lt_dec 0 a) as [Hp | Hn]; nra.
Qed.

Lemma circle_factor_pos (a c : R) : -1 < a < 1 -> -1 <= c <= 1 -> 0 < circle_factor a c.
Proof.
  intros Ha Hc.
  assert (Hac : a * c < 1) by (apply ac_lt_one; assumption).
  destruct Ha as [Ha1 Ha2]. destruct Hc as [Hc1 Hc2].
  unfold circle_factor.
  assert (Hid : 1 - 2 * a * c + a * a = (1 - a * c) * (1 - a * c) + (a * a) * (1 - c * c)) by ring.
  rewrite Hid.
  assert (H1 : 0 < (1 - a * c) * (1 - a * c)) by (apply Rmult_lt_0_compat; lra).
  assert (H2 : 0 <= (a * a) * (1 - c * c)) by (apply Rmult_le_pos; nra).
  lra.
Qed.

(* (R) radial monotonicity, division-free: x = t * c *)
Lemma radial_factor_ge (a t c : R) :
  -1 < a < 1 -> 1 <= t -> -1 <= c <= 1 ->
  circle_factor a c <= t * t - 2 * a * (t * c) + a * a.
Proof.
  intros Ha Ht Hc.
  assert (Hac : a * c < 1) by (apply ac_lt_one; assumption).
  unfold circle_factor.
  assert (H : t * t - 2 * a * (t * c) + a * a - (1 - 2 * a * c + a * a)
              = (t - 1) * (t + 1 - 2 * a * c)) by ring.
  assert (Hb : 0 <= (t - 1) * (t + 1 - 2 * a * c)) by (apply Rmult_le_pos; lra).
  lra.
Qed.

(* (C) the circle product is minimized at an endpoint *)

(* the three polynomial identities behind (C), stated without local
   abbreviations so that field/ring see the raw polynomials *)
Lemma chord_identity (a1 a2 c : R) :
  (1 - 2 * a1 * c + a1 * a1) * (1 - 2 * a2 * c + a2 * a2)
  - ((1 + c) / 2 * ((1 - 2 * a1 * 1 + a1 * a1) * (1 - 2 * a2 * 1 + a2 * a2))
     + (1 - c) / 2 * ((1 - 2 * a1 * (-1) + a1 * a1) * (1 - 2 * a2 * (-1) + a2 * a2)))
  = (- 4 * (a1 * a2)) * (1 - c * c).
Proof. field. Qed.

Lemma drop_to_plus_one_identity (a1 a2 c : R) :
  (1 - 2 * a1 * c + a1 * a1) * (1 - 2 * a2 * c + a2 * a2)
  - (1 - 2 * a1 * 1 + a1 * a1) * (1 - 2 * a2 * 1 + a2 * a2)
  = (1 - c) * (2 * (a1 * ((1 - a2) * (1 - a2)) + a2 * ((1 - a1) * (1 - a1)))
               + 4 * (a1 * a2) * (1 - c)).
Proof. ring. Qed.

Lemma drop_to_minus_one_identity (a1 a2 c : R) :
  (1 - 2 * a1 * c + a1 * a1) * (1 - 2 * a2 * c + a2 * a2)
  - (1 - 2 * a1 * (-1) + a1 * a1) * (1 - 2 * a2 * (-1) + a2 * a2)
  = (1 + c) * (2 * ((- a1) * ((1 + a2) * (1 + a2)) + (- a2) * ((1 + a1) * (1 + a1)))
               + 4 * (a1 * a2) * (1 + c)).
Proof. ring. Qed.

Lemma circle_product_endpoint_min (a1 a2 c : R) :
  -1 < a1 < 1 -> -1 < a2 < 1 -> -1 <= c <= 1 ->
  circle_factor a1 1 * circle_factor a2 1 <= circle_factor a1 c * circle_factor a2 c
  \/ circle_factor a1 (-1) * circle_factor a2 (-1) <= circle_factor a1 c * circle_factor a2 c.
Proof.
  intros [H11 H12] [H21 H22] [Hc1 Hc2]. unfold circle_factor.
  pose proof (chord_identity a1 a2 c) as Hchord_id.
  pose proof (drop_to_plus_one_identity a1 a2 c) as Hplus_id.
  pose proof (drop_to_minus_one_identity a1 a2 c) as Hminus_id.
  set (Pc := (1 - 2 * a1 * c + a1 * a1) * (1 - 2 * a2 * c + a2 * a2)) in *.
  set (P1 := (1 - 2 * a1 * 1 + a1 * a1) * (1 - 2 * a2 * 1 + a2 * a2)) in *.
  set (Pm := (1 - 2 * a1 * (-1) + a1 * a1) * (1 - 2 * a2 * (-1) + a2 * a2)) in *.
  destruct (Rle_lt_dec (a1 * a2) 0) as [Hcc | Hcv].
  - (* concave: P(c) >= chord >= min of the two endpoints *)
    assert (Hs : 0 <= (- 4 * (a1 * a2)) * (1 - c * c)) by (apply Rmult_le_pos; nra).
    assert (Hchord : (1 + c) / 2 * P1 + (1 - c) / 2 * Pm <= Pc) by lra.
    destruct (Rle_lt_dec P1 Pm) as [Hle | Hlt].
    + left.
      assert (Hg : 0 <= (1 - c) / 2 * (Pm - P1)) by (apply Rmult_le_pos; lra).
      nra.
    + right.
      assert (Hg : 0 <= (1 + c) / 2 * (P1 - Pm)) by (apply Rmult_le_pos; lra).
      nra.
  - (* convex: a1, a2 share a sign *)
    destruct (Rle_lt_dec 0 a1) as [Ha1p | Ha1n].
    + (* both positive: P decreasing on [-1,1], min at c = 1 *)
      assert (Ha2p : 0 < a2) by nra.
      left.
      assert (Hs : 0 <= (1 - c) * (2 * (a1 * ((1 - a2) * (1 - a2)) + a2 * ((1 - a1) * (1 - a1)))
                     + 4 * (a1 * a2) * (1 - c))).
      { apply Rmult_le_pos; [lra |].
        apply Rplus_le_le_0_compat.
        - apply Rmult_le_pos; [lra |].
          apply Rplus_le_le_0_compat; apply Rmult_le_pos; [lra | apply Rle_0_sqr | lra | apply Rle_0_sqr].
        - apply Rmult_le_pos; [nra | lra]. }
      lra.
    + (* both negative: P increasing on [-1,1], min at c = -1 *)
      assert (Ha2n : a2 < 0) by nra.
      right.
      assert (Hs : 0 <= (1 + c) * (2 * ((- a1) * ((1 + a2) * (1 + a2)) + (- a2) * ((1 + a1) * (1 + a1)))
                     + 4 * (a1 * a2) * (1 + c))).
      { apply Rmult_le_pos; [lra |].
        apply Rplus_le_le_0_compat.
        - apply Rmult_le_pos; [lra |].
          apply Rplus_le_le_0_compat; apply Rmult_le_pos; [lra | apply Rle_0_sqr | lra | apply Rle_0_sqr].
        - apply Rmult_le_pos; [nra | lra]. }
      lra.
Qed.

(* the k = 0 Schur data of the same-sign block: f(1) > 0, f(-1) > 0,
   |a1 + a2| < 2, with f(l) = (l - a1)(l - a2) - b^2 *)
Definition schur_k0_same_sign (a1 a2 b : R) : Prop :=
  (1 - a1) * (1 - a2) > b * b /\ (1 + a1) * (1 + a2) > b * b /\ -2 < a1 + a2 < 2.

Lemma schur_k0_own_gains_inside (a1 a2 b : R) :
  schur_k0_same_sign a1 a2 b -> -1 < a1 < 1 /\ -1 < a2 < 1.
Proof.
  intros [H1 [H2 [H3 H4]]].
  assert (Hb : 0 <= b * b) by apply Rle_0_sqr.
  assert (Hu1 : a1 < 1).
  { destruct (Rlt_le_dec a1 1) as [H | H]; [exact H | exfalso].
    destruct (Rle_lt_dec 0 (1 - a2)) as [Hp | Hn].
    - nra.
    - lra. }
  assert (Hu2 : a2 < 1).
  { destruct (Rlt_le_dec a2 1) as [H | H]; [exact H | exfalso].
    destruct (Rle_lt_dec 0 (1 - a1)) as [Hp | Hn].
    - nra.
    - lra. }
  assert (Hl1 : -1 < a1).
  { destruct (Rlt_le_dec (-1) a1) as [H | H]; [exact H | exfalso].
    destruct (Rle_lt_dec 0 (1 + a2)) as [Hp | Hn].
    - nra.
    - lra. }
  assert (Hl2 : -1 < a2).
  { destruct (Rlt_le_dec (-1) a2) as [H | H]; [exact H | exfalso].
    destruct (Rle_lt_dec 0 (1 + a1)) as [Hp | Hn].
    - nra.
    - lra. }
  repeat split; assumption.
Qed.

(* (S) the endpoints beat b^4 *)
Lemma endpoint_beats_b4 (a1 a2 b : R) :
  schur_k0_same_sign a1 a2 b ->
  (b * b) * (b * b) < circle_factor a1 1 * circle_factor a2 1
  /\ (b * b) * (b * b) < circle_factor a1 (-1) * circle_factor a2 (-1).
Proof.
  intros [H1 [H2 _]].
  assert (Hb : 0 <= b * b) by apply Rle_0_sqr.
  unfold circle_factor.
  split.
  - replace ((1 - 2 * a1 * 1 + a1 * a1) * (1 - 2 * a2 * 1 + a2 * a2))
      with (((1 - a1) * (1 - a2)) * ((1 - a1) * (1 - a2))) by ring.
    apply Rmult_le_0_lt_compat; lra.
  - replace ((1 - 2 * a1 * (-1) + a1 * a1) * (1 - 2 * a2 * (-1) + a2 * a2))
      with (((1 + a1) * (1 + a2)) * ((1 + a1) * (1 + a2))) by ring.
    apply Rmult_le_0_lt_compat; lra.
Qed.

Lemma abs_bound_from_sq (x t : R) : 0 < t -> x * x <= t * t -> - t <= x <= t.
Proof.
  intros Ht Hx. split.
  - destruct (Rlt_le_dec x (- t)) as [H | H]; [exfalso | exact H].
    assert (Hlt : t * t < (- x) * (- x)) by (apply Rmult_le_0_lt_compat; lra).
    replace ((- x) * (- x)) with (x * x) in Hlt by ring. lra.
  - destruct (Rlt_le_dec t x) as [H | H]; [exfalso | exact H].
    assert (Hlt : t * t < x * x) by (apply Rmult_le_0_lt_compat; lra).
    lra.
Qed.

(* |l - a|^2 in coordinates *)
Lemma cabs2_shift (x y a : R) :
  Cabs2 (Cplus (x, y) (Cpnt (- a))) = (x * x + y * y) - 2 * a * x + a * a.
Proof. unfold Cabs2, Cplus, Cpnt. cbn. ring. Qed.

(* the core inequality: |l| >= 1  ==>  |l-a1|^2 |l-a2|^2 > b^4 *)
Lemma outside_disk_product_beats_b4 (a1 a2 b : R) (l : Cplx) :
  schur_k0_same_sign a1 a2 b -> 1 <= Cabs2 l ->
  (b * b) * (b * b) < Cabs2 (Cplus l (Cpnt (- a1))) * Cabs2 (Cplus l (Cpnt (- a2))).
Proof.
  intros Hs Hl.
  destruct (schur_k0_own_gains_inside a1 a2 b Hs) as [Ha1 Ha2].
  destruct (endpoint_beats_b4 a1 a2 b Hs) as [He1 He2].
  destruct l as [x y].
  rewrite cabs2_shift, cabs2_shift.
  unfold Cabs2 in Hl. cbn in Hl.
  assert (Hxy : 0 <= x * x + y * y) by nra.
  set (t := sqrt (x * x + y * y)).
  assert (Ht2 : t * t = x * x + y * y) by (unfold t; apply sqrt_sqrt; exact Hxy).
  assert (Ht1 : 1 <= t).
  { unfold t. rewrite <- sqrt_1. apply sqrt_le_1_alt. exact Hl. }
  assert (Htpos : 0 < t) by lra.
  assert (Hxt : - t <= x <= t).
  { apply abs_bound_from_sq; [exact Htpos | nra]. }
  set (c := x / t).
  assert (Hxc : x = t * c) by (unfold c; field; apply Rgt_not_eq; exact Htpos).
  assert (Hc : -1 <= c <= 1).
  { destruct Hxt as [Hlo Hhi].
    rewrite Hxc in Hlo. rewrite Hxc in Hhi.
    split; nra. }
  assert (HR1 : circle_factor a1 c <= (x * x + y * y) - 2 * a1 * x + a1 * a1).
  { rewrite <- Ht2. rewrite Hxc. apply radial_factor_ge; assumption. }
  assert (HR2 : circle_factor a2 c <= (x * x + y * y) - 2 * a2 * x + a2 * a2).
  { rewrite <- Ht2. rewrite Hxc. apply radial_factor_ge; assumption. }
  assert (Hp1 : 0 < circle_factor a1 c) by (apply circle_factor_pos; assumption).
  assert (Hp2 : 0 < circle_factor a2 c) by (apply circle_factor_pos; assumption).
  assert (Hprod : circle_factor a1 c * circle_factor a2 c
                  <= ((x * x + y * y) - 2 * a1 * x + a1 * a1) * ((x * x + y * y) - 2 * a2 * x + a2 * a2)).
  { apply Rmult_le_compat; lra. }
  destruct (circle_product_endpoint_min a1 a2 c Ha1 Ha2 Hc) as [Hmin | Hmin]; lra.
Qed.

(* delay_mode l a k = l^k * (l - a) *)
Lemma cmult_distr_plus (u v w : Cplx) :
  Cmult u (Cplus v w) = Cplus (Cmult u v) (Cmult u w).
Proof.
  destruct u as [u1 u2]; destruct v as [v1 v2]; destruct w as [w1 w2].
  unfold Cmult, Cplus. cbn. f_equal; ring.
Qed.

Lemma cmult_comm_pair (u v : Cplx) : Cmult u v = Cmult v u.
Proof.
  destruct u as [u1 u2]; destruct v as [v1 v2].
  unfold Cmult. cbn. f_equal; ring.
Qed.

Lemma cmult_pnt_is_scal (u : Cplx) (a : R) : Cmult u (Cpnt a) = Cscal a u.
Proof.
  destruct u as [u1 u2]. unfold Cmult, Cpnt, Cscal. cbn. f_equal; ring.
Qed.

Lemma delay_mode_factor (l : Cplx) (a : R) (k : nat) :
  delay_mode l a k = Cmult (Cpow l k) (Cplus l (Cpnt (- a))).
Proof.
  unfold delay_mode.
  rewrite cmult_distr_plus.
  rewrite cmult_pnt_is_scal.
  change (Cpow l (S k)) with (Cmult l (Cpow l k)).
  rewrite (cmult_comm_pair l (Cpow l k)).
  reflexivity.
Qed.

Lemma cabs2_pow_ge_1 (l : Cplx) (k : nat) : 1 <= Cabs2 l -> 1 <= Cabs2 (Cpow l k).
Proof.
  intro H.
  induction k.
  - change (Cpow l 0) with (Cpnt 1). rewrite cabs2_pnt. lra.
  - change (Cpow l (S k)) with (Cmult l (Cpow l k)).
    rewrite cabs2_mul.
    replace 1 with (1 * 1) by ring.
    apply Rmult_le_compat; lra.
Qed.

(* THE THEOREM: same-sign coupling, arbitrary own gains a1, a2.
   If the k = 0 block is Schur-stable then no delayed mode reaches the unit
   circle, for any delay k. *)
Theorem delay_never_destabilizes_same_sign_general (l : Cplx) (a1 a2 b : R) (k : nat) :
  schur_k0_same_sign a1 a2 b ->
  Cmult (delay_mode l a1 k) (delay_mode l a2 k) = Cpnt (b * b) ->
  Cabs2 l < 1.
Proof.
  intros Hs Hroot.
  destruct (Rlt_le_dec (Cabs2 l) 1) as [Hin | Hout]; [exact Hin | exfalso].
  assert (Hc : Cabs2 (Cmult (delay_mode l a1 k) (delay_mode l a2 k)) = (b * b) * (b * b)).
  { rewrite Hroot. rewrite cabs2_pnt. reflexivity. }
  rewrite cabs2_mul in Hc.
  rewrite delay_mode_factor, delay_mode_factor in Hc.
  rewrite cabs2_mul, cabs2_mul in Hc.
  assert (Hk : 1 <= Cabs2 (Cpow l k)) by (apply cabs2_pow_ge_1; exact Hout).
  assert (Hbig : (b * b) * (b * b)
                 < Cabs2 (Cplus l (Cpnt (- a1))) * Cabs2 (Cplus l (Cpnt (- a2))))
    by (apply outside_disk_product_beats_b4; assumption).
  set (A := Cabs2 (Cpow l k)) in *.
  set (B1 := Cabs2 (Cplus l (Cpnt (- a1)))) in *.
  set (B2 := Cabs2 (Cplus l (Cpnt (- a2)))) in *.
  assert (Hnn1 : 0 <= B1) by apply cabs2_nonneg.
  assert (Hnn2 : 0 <= B2) by apply cabs2_nonneg.
  assert (HAA : 1 <= A * A).
  { replace 1 with (1 * 1) by ring. apply Rmult_le_compat; lra. }
  assert (Hge : B1 * B2 <= A * B1 * (A * B2)).
  { replace (A * B1 * (A * B2)) with ((A * A) * (B1 * B2)) by ring.
    rewrite <- (Rmult_1_l (B1 * B2)) at 1.
    apply Rmult_le_compat_r; [apply Rmult_le_pos; assumption | exact HAA]. }
  lra.
Qed.

(* the a1 = a2 theorem of section 3 is the instance a1 = a2 = a of this one:
   its Schur data |a + b| < 1, |a - b| < 1 is schur_k0_same_sign a a b *)
Lemma same_sign_equal_gains_is_instance (a b : R) :
  Rabs (a + b) < 1 -> Rabs (a - b) < 1 -> schur_k0_same_sign a a b.
Proof.
  intros H1 H2.
  unfold Rabs in *.
  destruct (Rcase_abs (a + b)); destruct (Rcase_abs (a - b));
  unfold schur_k0_same_sign; repeat split; nra.
Qed.

(* ---- 5. delaying one's own reading can destabilize ---- *)

(* x_{t+1} = x_t - a x_{t-1}, state (x, y) = (x_t, x_{t-1}) *)
Definition own_delay_form (a x y : R) : R := x * x - x * y + a * (y * y).

Lemma own_delay_scales_the_form (a x y : R) :
  own_delay_form a (x - a * y) x = a * own_delay_form a x y.
Proof. unfold own_delay_form. ring. Qed.

Lemma own_delay_form_positive (a x y : R) :
  1/4 < a -> (x <> 0 \/ y <> 0) -> 0 < own_delay_form a x y.
Proof.
  intros Ha Hxy. unfold own_delay_form.
  assert (H : x * x - x * y + a * (y * y)
              = (x - y / 2) * (x - y / 2) + (a - 1/4) * (y * y)) by field.
  rewrite H.
  destruct (Req_dec y 0) as [Hy | Hy].
  - subst y. destruct Hxy as [Hx | Hx]; [| contradiction].
    assert (0 < x * x) by (apply Rsqr_pos_lt; exact Hx). nra.
  - assert (0 < y * y) by (apply Rsqr_pos_lt; exact Hy).
    pose proof (Rle_0_sqr (x - y / 2)) as Hsq. unfold Rsqr in Hsq.
    assert (0 < (a - 1/4) * (y * y)) by (apply Rmult_lt_0_compat; lra). lra.
Qed.

Theorem own_delay_destabilizes (a : R) (xs : nat -> R) :
  1 < a < 2 ->
  (* undelayed, the same gain contracts *)
  (Rabs (1 - a) < 1) /\
  (* delayed, the form grows exactly as a^k along every orbit *)
  ((forall k, xs (S (S k)) = xs (S k) - a * xs k) ->
   forall k, own_delay_form a (xs (S k)) (xs k) = a ^ k * own_delay_form a (xs 1%nat) (xs 0%nat)).
Proof.
  intros [H1 H2]. split.
  - unfold Rabs. destruct (Rcase_abs (1 - a)); lra.
  - intros Hrec k. induction k as [| k IH].
    + simpl. ring.
    + rewrite (Hrec k), own_delay_scales_the_form, IH. simpl. ring.
Qed.
