(**********************************************************************)
(* SusceptibilityRotationBracket.v                                    *)
(*                                                                    *)
(* THE SHARP SUSCEPTIBILITY OF A LINEARIZED GAME, AND WHAT ROTATION    *)
(* TAKES FROM IT.                                                      *)
(*                                                                    *)
(* Let M = S + A with S symmetric, A antisymmetric, and mu > 0 a       *)
(* monotonicity margin of S: mu |x|^2 <= <x, S x> for all x.  A push   *)
(* f moves the equilibrium of the linearized field by x with M x = f.  *)
(*                                                                    *)
(*   srb_lower : mu^2 |x|^2 <= |M x|^2, so the susceptibility           *)
(*     |x|/|f| is at most 1/mu.                                        *)
(*   srb_equality_iff_rotation_vanishes_on_slow_mode : equality holds   *)
(*     for x iff S x = mu x and A x = 0.  The bound is reached exactly  *)
(*     on a slow mode of S that the rotation does not move.            *)
(*   srb_slow_mode_pythagoras : if S v = mu v then                     *)
(*     |M v|^2 = mu^2 |v|^2 + |A v|^2.  So the push M v gives the       *)
(*     susceptibility 1/sqrt(mu^2 + |A v|^2/|v|^2), and the maximal     *)
(*     susceptibility chi satisfies                                    *)
(*        1/sqrt(1 + r^2) <= chi * mu <= 1,   r = |A v|/(mu |v|).        *)
(*   srb_step_multiplier : on such a mode the iteration x - eta M x    *)
(*     multiplies by 1 - eta mu, so chi * (1 - (1 - eta mu)) = eta.     *)
(*                                                                    *)
(* No spectral theorem is used: the kernel step (srb_null_is_kernel)   *)
(* takes y = x - t (S - mu) x with t = a/(b+1), a = |(S-mu)x|^2,        *)
(* b = <(S-mu)x, (S-mu)^2 x>, and finds a negative value of a psd form  *)
(* unless a = 0.  The statements take the slow mode as given; that the *)
(* least eigenvalue of S is a margin and has a real slow mode is       *)
(* theories_native/SymmetricSlowModeExists.v (slow_mode_exists).       *)
(*                                                                    *)
(* Verified numerically first on 24 softmax instances of a satiated    *)
(* two-player game: chi*mu in [0.99965, 1.000000], always above the     *)
(* lower end of the bracket (analysis/delay_general_softmax.py).        *)
(* Coq.Reals + the vectors of BendixsonGeneralDim.v.                   *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Open Scope R_scope.

Section SharpSusceptibility.

Variable n : nat.
Variables S A : nat -> nat -> R.
Hypothesis HS_sym : forall i j, S i j = S j i.
Hypothesis HA_anti : forall i j, A i j = - A j i.
Variable mu : R.
Hypothesis mu_pos : 0 < mu.
(* mu is a monotonicity margin of the symmetric part *)
Hypothesis Hmono : forall x, mu * nsq n x <= qform n S x.

Definition srb_M (i j : nat) : R := S i j + A i j.

(* ---- linear algebra on 0..n ---- *)

Lemma srb_mv_split (x : nat -> R) (i : nat) :
  mv n srb_M x i = mv n S x i + mv n A x i.
Proof.
  unfold mv, srb_M. rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros j _. ring.
Qed.

Lemma srb_mv_lin (M : nat -> nat -> R) (x y : nat -> R) (t : R) (i : nat) :
  mv n M (fun j => x j - t * y j) i = mv n M x i - t * mv n M y i.
Proof.
  unfold mv. rewrite <- sum_f_R0_scal, <- sum_f_R0_minus.
  apply sum_f_R0_ext. intros j _. ring.
Qed.

Lemma srb_dotp_lin_l (x y z : nat -> R) (t : R) :
  dotp n (fun i => x i - t * y i) z = dotp n x z - t * dotp n y z.
Proof.
  unfold dotp. rewrite <- sum_f_R0_scal, <- sum_f_R0_minus.
  apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma srb_dotp_lin_r (x y z : nat -> R) (t : R) :
  dotp n z (fun i => x i - t * y i) = dotp n z x - t * dotp n z y.
Proof.
  rewrite (dotp_sym n z), (dotp_sym n z x), (dotp_sym n z y). apply srb_dotp_lin_l.
Qed.

Lemma srb_dotp_ext (x y z : nat -> R) :
  (forall i, (i <= n)%nat -> y i = z i) -> dotp n x y = dotp n x z.
Proof. intro H. unfold dotp. apply sum_f_R0_ext. intros i Hi. rewrite H; auto. Qed.

Lemma srb_nsq_zero (w : nat -> R) : nsq n w = 0 -> forall i, (i <= n)%nat -> w i = 0.
Proof.
  intros H i Hi.
  assert (Hsq : w i * w i = 0).
  { apply (sum_f_R0_nonneg_zero (fun j => w j * w j) n);
      [intros; apply Rle_0_sqr | exact H | exact Hi]. }
  nra.
Qed.

Lemma srb_qform_anti (x : nat -> R) : dotp n x (mv n A x) = 0.
Proof. exact (qform_antisym_zero n A HA_anti x). Qed.

Lemma srb_qform_M (x : nat -> R) : dotp n x (mv n srb_M x) = qform n S x.
Proof.
  unfold qform.
  rewrite (srb_dotp_ext x (mv n srb_M x) (fun i => mv n S x i + mv n A x i))
    by (intros i _; apply srb_mv_split).
  unfold dotp. rewrite <- (Rplus_0_r (sum_f_R0 (fun i => x i * mv n S x i) n)).
  pose proof (srb_qform_anti x) as H0. unfold dotp in H0. rewrite <- H0.
  rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma srb_S_selfadjoint (x y : nat -> R) : dotp n x (mv n S y) = dotp n y (mv n S x).
Proof.
  rewrite (dotp_mv_transp n S x y). unfold dotp. apply sum_f_R0_ext. intros i _.
  f_equal. apply mv_ext_matrix. intro j. unfold transp. symmetry. apply HS_sym.
Qed.

(* |y - t x|^2 = |y|^2 - 2 t <y,x> + t^2 |x|^2 *)
Lemma srb_nsq_sub (y x : nat -> R) (t : R) :
  nsq n (fun i => y i - t * x i) = nsq n y - 2 * t * dotp n y x + t * t * nsq n x.
Proof.
  unfold nsq. rewrite srb_dotp_lin_l, !srb_dotp_lin_r. rewrite (dotp_sym n x y). ring.
Qed.

(* ---- (a) the bound: mu |x| <= |M x| ---- *)

Theorem srb_lower (x : nat -> R) : mu * mu * nsq n x <= nsq n (mv n srb_M x).
Proof.
  pose proof (cauchy_schwarz n x (mv n srb_M x)) as Hcs.
  rewrite srb_qform_M in Hcs.
  pose proof (Hmono x) as Hm. pose proof (nsq_nonneg n x) as Hx.
  pose proof (nsq_nonneg n (mv n srb_M x)) as HMx.
  assert (Hq : 0 <= mu * nsq n x) by (apply Rmult_le_pos; lra).
  assert (Hsq : (mu * nsq n x) * (mu * nsq n x) <= qform n S x * qform n S x)
    by (apply Rmult_le_compat; lra).
  destruct Hx as [Hx | Hx].
  - assert (H2 : nsq n x * (mu * mu * nsq n x) <= nsq n x * nsq n (mv n srb_M x)) by nra.
    apply Rmult_le_reg_l in H2; lra.
  - rewrite <- Hx. lra.
Qed.

(* ---- (b) equality forces M x = mu x ---- *)

Theorem srb_equality_is_eigen (x : nat -> R) :
  nsq n (mv n srb_M x) <= mu * mu * nsq n x ->
  forall i, (i <= n)%nat -> mv n srb_M x i = mu * x i.
Proof.
  intros Heq.
  assert (Hres : nsq n (fun i => mv n srb_M x i - mu * x i) = 0).
  { pose proof (nsq_nonneg n (fun i => mv n srb_M x i - mu * x i)) as Hnn.
    rewrite srb_nsq_sub in *.
    rewrite (dotp_sym n), srb_qform_M in *.
    pose proof (Hmono x).
    assert (H2 : mu * nsq n x <= qform n S x) by assumption.
    assert (H3 : 2 * mu * (mu * nsq n x) <= 2 * mu * qform n S x)
      by (apply Rmult_le_compat_l; lra).
    lra. }
  intros i Hi. pose proof (srb_nsq_zero _ Hres i Hi). lra.
Qed.

(* ---- (c) a null direction of the psd form S - mu is in its kernel ---- *)

Definition srb_T (x : nat -> R) (i : nat) : R := mv n S x i - mu * x i.

Lemma srb_T_psd (y : nat -> R) : 0 <= dotp n y (srb_T y).
Proof.
  unfold srb_T. rewrite srb_dotp_lin_r. pose proof (Hmono y). unfold qform, nsq in *. lra.
Qed.

Lemma srb_T_lin (x w : nat -> R) (t : R) (i : nat) :
  srb_T (fun j => x j - t * w j) i = srb_T x i - t * srb_T w i.
Proof. unfold srb_T. rewrite srb_mv_lin. ring. Qed.

Lemma srb_T_selfadjoint (x w : nat -> R) : dotp n x (srb_T w) = dotp n w (srb_T x).
Proof.
  unfold srb_T. rewrite !srb_dotp_lin_r. rewrite srb_S_selfadjoint, (dotp_sym n x w). ring.
Qed.

Theorem srb_null_is_kernel (x : nat -> R) :
  dotp n x (srb_T x) = 0 -> forall i, (i <= n)%nat -> srb_T x i = 0.
Proof.
  intros H0.
  set (w := srb_T x).
  set (a := nsq n w).
  set (b := dotp n w (srb_T w)).
  assert (Hb : 0 <= b) by (apply srb_T_psd).
  assert (Ha : 0 <= a) by (apply nsq_nonneg).
  assert (Hexp : forall t, dotp n (fun i => x i - t * w i) (srb_T (fun i => x i - t * w i))
                           = - 2 * t * a + t * t * b).
  { intro t.
    rewrite (srb_dotp_ext _ _ (fun i => srb_T x i - t * srb_T w i))
      by (intros i _; apply srb_T_lin).
    rewrite srb_dotp_lin_l, !srb_dotp_lin_r.
    rewrite (srb_T_selfadjoint x w).
    fold w. fold b.
    replace (dotp n x w) with 0 by (symmetry; exact H0). unfold a, nsq. ring. }
  assert (Hpos : 0 <= - 2 * (a / (b + 1)) * a + (a / (b + 1)) * (a / (b + 1)) * b).
  { rewrite <- Hexp. apply srb_T_psd. }
  assert (Hb1 : 0 < b + 1) by lra.
  assert (Ha0 : a = 0).
  { destruct Ha as [Ha | Ha]; [| symmetry; exact Ha].
    exfalso.
    set (t := a / (b + 1)) in Hpos.
    assert (Ht : t * (b + 1) = a) by (unfold t; field; lra).
    assert (Htp : 0 < t) by (unfold t; apply Rdiv_lt_0_compat; lra).
    (* -2 t a + t^2 b = t (t b - 2 a) = t (a - t - 2a) = -t (a + t) < 0 *)
    assert (Hk : - 2 * t * a + t * t * b = - t * (a + t)) by nra.
    assert (Hneg : - t * (a + t) < 0) by nra.
    lra. }
  intros i Hi. exact (srb_nsq_zero w Ha0 i Hi).
Qed.

(* ---- the characterization: equality <-> S x = mu x and A x = 0 ---- *)

Theorem srb_equality_iff_rotation_vanishes_on_slow_mode (x : nat -> R) :
  nsq n (mv n srb_M x) = mu * mu * nsq n x <->
  (forall i, (i <= n)%nat -> mv n S x i = mu * x i /\ mv n A x i = 0).
Proof.
  split.
  - intro Heq.
    assert (HM := srb_equality_is_eigen x ltac:(lra)).
    assert (HqS : qform n S x = mu * nsq n x).
    { rewrite <- srb_qform_M. unfold nsq.
      rewrite (srb_dotp_ext _ _ (fun i => mu * x i)) by exact HM.
      unfold dotp. rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros i _. ring. }
    assert (HT0 : dotp n x (srb_T x) = 0).
    { unfold srb_T. rewrite srb_dotp_lin_r. unfold qform, nsq in HqS. lra. }
    assert (HT := srb_null_is_kernel x HT0).
    intros i Hi. specialize (HT i Hi). specialize (HM i Hi).
    unfold srb_T in HT. rewrite srb_mv_split in HM. split; lra.
  - intro H.
    unfold nsq.
    rewrite (srb_dotp_ext _ _ (fun i => mu * x i))
      by (intros i Hi; rewrite srb_mv_split; destruct (H i Hi); lra).
    unfold dotp.
    rewrite (sum_f_R0_ext _ (fun i => mu * x i * (mu * x i)) n)
      by (intros i Hi; rewrite srb_mv_split; destruct (H i Hi) as [H1 H2]; rewrite H1, H2; ring).
    rewrite <- !sum_f_R0_scal. apply sum_f_R0_ext. intros i _. ring.
Qed.

(* ---- (d) Pythagoras on a slow mode: |M v|^2 = mu^2 |v|^2 + |A v|^2 ---- *)

Theorem srb_slow_mode_pythagoras (v : nat -> R) :
  (forall i, (i <= n)%nat -> mv n S v i = mu * v i) ->
  nsq n (mv n srb_M v) = mu * mu * nsq n v + nsq n (mv n A v).
Proof.
  intro Hs.
  pose proof (srb_qform_anti v) as H0.
  unfold nsq, dotp in *.
  rewrite (sum_f_R0_ext _ (fun i => mu * mu * (v i * v i) + mv n A v i * mv n A v i
                                     + 2 * mu * (v i * mv n A v i)) n)
    by (intros i Hi; rewrite srb_mv_split, (Hs i Hi); ring).
  rewrite !sum_f_R0_plus, !sum_f_R0_scal. rewrite H0. ring.
Qed.

(* on a slow mode, saturation of the bound is exactly the vanishing of the rotation *)
Corollary srb_slow_mode_saturates_iff (v : nat -> R) :
  (forall i, (i <= n)%nat -> mv n S v i = mu * v i) ->
  (nsq n (mv n srb_M v) = mu * mu * nsq n v <-> nsq n (mv n A v) = 0).
Proof.
  intro Hs. rewrite (srb_slow_mode_pythagoras v Hs). split; intro H; lra.
Qed.

(* the two-sided bracket: every response x to a push M x is within |push|/mu, and the
   push M v on a slow mode v moves the state by exactly |v|, with
   |M v|^2 = (mu^2 + |A v|^2/|v|^2) |v|^2 *)
Theorem srb_susceptibility_bracket (v : nat -> R) :
  (forall i, (i <= n)%nat -> mv n S v i = mu * v i) ->
  (forall x, mu * mu * nsq n x <= nsq n (mv n srb_M x)) /\
  nsq n (mv n srb_M v) = mu * mu * nsq n v + nsq n (mv n A v).
Proof.
  intro Hs. split; [exact srb_lower | exact (srb_slow_mode_pythagoras v Hs)].
Qed.

(* the step: where the rotation vanishes on a slow mode, that mode is an eigenvector of
   the iteration x -> x - eta M x with multiplier 1 - eta mu *)
Theorem srb_step_multiplier (eta : R) (x : nat -> R) :
  (forall i, (i <= n)%nat -> mv n S x i = mu * x i /\ mv n A x i = 0) ->
  forall i, (i <= n)%nat -> x i - eta * mv n srb_M x i = (1 - eta * mu) * x i.
Proof.
  intros H i Hi. rewrite srb_mv_split. destruct (H i Hi) as [H1 H2]. rewrite H1, H2. ring.
Qed.

End SharpSusceptibility.
