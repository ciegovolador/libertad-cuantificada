(**********************************************************************)
(* BanachOnInvariantBall.v                                            *)
(*                                                                    *)
(* Banach's fixed point on a CLOSED BALL with an a-posteriori          *)
(* certificate -- the existence link (iii) that the publishability    *)
(* review's D1 route B asked for, in the form the satiated softmax     *)
(* game actually admits (2026-09-11).                                  *)
(*                                                                    *)
(* BanachContractionDecay.v proves Banach for a GLOBAL c-contraction   *)
(* on R^{n+1}.  The joint softmax map is not one: its Jacobian tends   *)
(* to the identity at infinity (the weighted covariance H -> 0), so    *)
(* strict contraction holds only on a ball around the fixed point.     *)
(* This file reduces the ball case to the global one:                 *)
(*                                                                    *)
(*   ballproj x := xh + min(1, r/|x - xh|) (x - xh), the radial retraction *)
(*   onto the closed ball B(xh, r), is NONEXPANSIVE                     *)
(*   (proj_nonexpansive: |ballproj x - ballproj y|^2 <= |x - y|^2, via the     *)
(*   variational inequality proj_variational and Cauchy-Schwarz), so  *)
(*   b o ballproj is a global c-contraction whenever b is a c-contraction   *)
(*   on the ball; the global theorem gives a fixed point p of b o ballproj; *)
(*   if b maps the ball into itself, p = b(ballproj p) lies in the ball,   *)
(*   ballproj p = p, and p is a fixed point of b, unique in the ball.       *)
(*                                                                    *)
(* The A-POSTERIORI form (banach_certified): ball invariance is not an *)
(* extra hypothesis -- it FOLLOWS from the contraction on the ball and *)
(* the residual at the centre, |b xh - xh| <= (1 - c) r.  That is the  *)
(* certificate a numerical instance can produce: a computed xh, its    *)
(* residual, and a contraction constant on the ball -- which a bound   *)
(* on the Jacobian norm gives by the mean-value step, NOT taken here:   *)
(* the section hypothesis is the contraction itself.                    *)
(*                                                                    *)
(* Coq.Reals + this project's own no-sqrt Cauchy-Schwarz              *)
(* (BendixsonGeneralDim.v) and Picard machinery                        *)
(* (BanachContractionDecay.v).  Vectors are nat -> R on indices 0..n.  *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Open Scope R_scope.

Section Ball.

Variable n : nat.
Variable xh : nat -> R.
Variable r : R.
Hypothesis r_pos : 0 < r.

Definition in_ball (x : nat -> R) : Prop := nsq n (vsub x xh) <= r * r.

Definition scalv (t : R) (v : nat -> R) : nat -> R := fun i => t * v i.

(* the retraction factor: 1 inside, r/|x - xh| outside *)
Definition tfac (x : nat -> R) : R :=
  match Rle_dec (nsq n (vsub x xh)) (r * r) with
  | left _ => 1
  | right _ => r / nrm n (vsub x xh)
  end.

Definition ballproj (x : nat -> R) : nat -> R := vadd xh (scalv (tfac x) (vsub x xh)).

(* ---- algebra of the retraction, all at the level of sums ---------- *)

Lemma nsq_scal (t : R) (v : nat -> R) : nsq n (scalv t v) = t * t * nsq n v.
Proof.
  unfold nsq, dotp, scalv.
  rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma vsub_proj_center (x : nat -> R) :
  nsq n (vsub (ballproj x) xh) = tfac x * tfac x * nsq n (vsub x xh).
Proof.
  rewrite <- nsq_scal. unfold nsq, dotp, ballproj, vadd, vsub, scalv.
  apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma tfac_bounds (x : nat -> R) : 0 < tfac x <= 1.
Proof.
  unfold tfac. destruct (Rle_dec (nsq n (vsub x xh)) (r * r)) as [H | H].
  - lra.
  - assert (Hn : r < nrm n (vsub x xh)).
    { apply Rnot_le_lt in H.
      assert (Hsq := nrm_sqr n (vsub x xh)).
      assert (Hnn := nrm_nonneg n (vsub x xh)).
      destruct (Rle_or_lt (nrm n (vsub x xh)) r) as [Hle | Hlt]; [| exact Hlt].
      exfalso. apply (Rlt_irrefl (r * r)).
      apply Rlt_le_trans with (nsq n (vsub x xh)); [exact H |].
      rewrite <- Hsq. apply Rmult_le_compat; lra. }
    split.
    + apply Rdiv_lt_0_compat; lra.
    + apply Rmult_le_reg_r with (nrm n (vsub x xh)); [lra |].
      unfold Rdiv. rewrite Rmult_assoc, Rinv_l; lra.
Qed.

Lemma tfac_outside (x : nat -> R) :
  ~ nsq n (vsub x xh) <= r * r -> tfac x * nrm n (vsub x xh) = r.
Proof.
  intro H. unfold tfac. destruct (Rle_dec (nsq n (vsub x xh)) (r * r)) as [H' | H']; [contradiction |].
  assert (Hpos : 0 < nrm n (vsub x xh)).
  { assert (Hsq := nrm_sqr n (vsub x xh)). assert (Hnn := nrm_nonneg n (vsub x xh)).
    destruct Hnn as [Hlt | Heq]; [exact Hlt |].
    exfalso. apply H'. rewrite <- Hsq, <- Heq. nra. }
  unfold Rdiv. rewrite Rmult_assoc, Rinv_l; lra.
Qed.

Lemma nrm_le_r_of_ball (z : nat -> R) : nsq n (vsub z xh) <= r * r -> nrm n (vsub z xh) <= r.
Proof.
  intro Hz. assert (Hsq := nrm_sqr n (vsub z xh)). assert (Hnn := nrm_nonneg n (vsub z xh)).
  destruct (Rle_or_lt (nrm n (vsub z xh)) r) as [Hle | Hlt]; [exact Hle |].
  exfalso. apply (Rlt_irrefl (r * r)). apply Rlt_le_trans with (nsq n (vsub z xh)); [| exact Hz].
  rewrite <- Hsq. apply Rmult_le_0_lt_compat; lra.
Qed.

Lemma tfac_inside (x : nat -> R) : nsq n (vsub x xh) <= r * r -> tfac x = 1.
Proof.
  intro H. unfold tfac. destruct (Rle_dec (nsq n (vsub x xh)) (r * r)) as [_ | Hc]; [reflexivity | contradiction].
Qed.

Lemma proj_in_ball (x : nat -> R) : in_ball (ballproj x).
Proof.
  unfold in_ball. rewrite vsub_proj_center.
  destruct (Rle_dec (nsq n (vsub x xh)) (r * r)) as [H | H].
  - rewrite (tfac_inside x H). lra.
  - assert (Ht := tfac_outside x H).
    assert (Hsq := nrm_sqr n (vsub x xh)).
    rewrite <- Hsq.
    replace (tfac x * tfac x * (nrm n (vsub x xh) * nrm n (vsub x xh)))
      with ((tfac x * nrm n (vsub x xh)) * (tfac x * nrm n (vsub x xh))) by ring.
    rewrite Ht. lra.
Qed.

Lemma proj_inside_eq (x y : nat -> R) :
  nsq n (vsub x xh) <= r * r -> nsq n (vsub (ballproj x) y) = nsq n (vsub x y).
Proof.
  intro H. unfold ballproj. rewrite (tfac_inside x H).
  unfold nsq, dotp, vadd, vsub, scalv.
  apply sum_f_R0_ext. intros i _. ring.
Qed.

(* the variational inequality: <x - ballproj x, z - ballproj x> <= 0 for z in the ball *)
Lemma proj_variational (x z : nat -> R) :
  in_ball z -> dotp n (vsub x (ballproj x)) (vsub z (ballproj x)) <= 0.
Proof.
  intro Hz.
  set (t := tfac x).
  assert (Hdot : dotp n (vsub x (ballproj x)) (vsub z (ballproj x))
                 = (1 - t) * (dotp n (vsub x xh) (vsub z xh) - t * nsq n (vsub x xh))).
  { unfold nsq, dotp, ballproj, vadd, vsub, scalv. fold t.
    transitivity (sum_f_R0 (fun i => (1 - t) * ((x i - xh i) * (z i - xh i)
                                               - t * ((x i - xh i) * (x i - xh i)))) n).
    - apply sum_f_R0_ext. intros i _. ring.
    - rewrite sum_f_R0_scal, sum_f_R0_minus, sum_f_R0_scal. reflexivity. }
  rewrite Hdot.
  assert (Htb := tfac_bounds x). fold t in Htb.
  destruct (Rle_dec (nsq n (vsub x xh)) (r * r)) as [H | H].
  - (* inside: t = 1, the factor (1 - t) vanishes *)
    unfold t. rewrite (tfac_inside x H). lra.
  - (* outside: <v, w> <= |v| |w| <= |v| r = t |v|^2, so the bracket is <= 0 *)
    assert (Ht := tfac_outside x H). fold t in Ht.
    assert (Hcs := dotp_le_nrm_mul n (vsub x xh) (vsub z xh)).
    assert (Hw : nrm n (vsub z xh) <= r) by (apply nrm_le_r_of_ball; exact Hz).
    assert (Hsqx := nrm_sqr n (vsub x xh)).
    assert (Hnx := nrm_nonneg n (vsub x xh)).
    assert (Hv : dotp n (vsub x xh) (vsub z xh) <= nrm n (vsub x xh) * r).
    { apply Rle_trans with (nrm n (vsub x xh) * nrm n (vsub z xh)); [exact Hcs |].
      apply Rmult_le_compat_l; lra. }
    assert (Hbr : dotp n (vsub x xh) (vsub z xh) - t * nsq n (vsub x xh) <= 0).
    { rewrite <- Hsqx. rewrite <- Ht in Hv. nra. }
    nra.
Qed.

(* firm nonexpansiveness -> nonexpansiveness *)
Lemma dotp_sum_identity (x y P Q : nat -> R) :
  dotp n (vsub x P) (vsub Q P) + dotp n (vsub y Q) (vsub P Q)
  = dotp n (vsub x y) (vsub Q P) + nsq n (vsub P Q).
Proof.
  unfold nsq, dotp, vsub. rewrite <- !sum_f_R0_plus. apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma dotp_vsub_sym_r (a P Q : nat -> R) : dotp n a (vsub Q P) = - dotp n a (vsub P Q).
Proof.
  unfold dotp, vsub. rewrite <- sum_f_R0_opp. apply sum_f_R0_ext. intros i _. ring.
Qed.

Theorem proj_nonexpansive (x y : nat -> R) :
  nsq n (vsub (ballproj x) (ballproj y)) <= nsq n (vsub x y).
Proof.
  assert (H1 := proj_variational x (ballproj y) (proj_in_ball y)).
  assert (H2 := proj_variational y (ballproj x) (proj_in_ball x)).
  assert (Hid := dotp_sum_identity x y (ballproj x) (ballproj y)).
  (* nsq(P - Q) <= <x - y, P - Q> *)
  assert (Hfirm : nsq n (vsub (ballproj x) (ballproj y)) <= dotp n (vsub x y) (vsub (ballproj x) (ballproj y))).
  { rewrite (dotp_vsub_sym_r (vsub x y) (ballproj x) (ballproj y)) in Hid. lra. }
  assert (Hcs := cauchy_schwarz n (vsub x y) (vsub (ballproj x) (ballproj y))).
  assert (Hnn := nsq_nonneg n (vsub (ballproj x) (ballproj y))).
  assert (Hnn2 := nsq_nonneg n (vsub x y)).
  destruct Hnn as [Hpos | Hzero].
  - (* nsq(P-Q)^2 <= <x-y,P-Q>^2 <= nsq(x-y) nsq(P-Q), divide by nsq(P-Q) > 0 *)
    assert (Hd0 : 0 <= dotp n (vsub x y) (vsub (ballproj x) (ballproj y))) by lra.
    assert (Hsq : nsq n (vsub (ballproj x) (ballproj y)) * nsq n (vsub (ballproj x) (ballproj y))
                  <= nsq n (vsub x y) * nsq n (vsub (ballproj x) (ballproj y))).
    { apply Rle_trans with (dotp n (vsub x y) (vsub (ballproj x) (ballproj y))
                            * dotp n (vsub x y) (vsub (ballproj x) (ballproj y))); [| exact Hcs].
      apply Rmult_le_compat; lra. }
    apply Rmult_le_reg_r with (nsq n (vsub (ballproj x) (ballproj y))); [exact Hpos | exact Hsq].
  - rewrite <- Hzero. exact Hnn2.
Qed.

End Ball.

(* ------------------------------------------------------------------ *)
(* The theorem                                                        *)
(* ------------------------------------------------------------------ *)

Section BallBanach.

Variable n : nat.
Variable b : (nat -> R) -> (nat -> R).
Variable xh : nat -> R.
Variable r c : R.
Hypothesis r_pos : 0 < r.
Hypothesis c0 : 0 <= c.
Hypothesis c1 : c < 1.
(* contraction ON THE BALL only *)
Hypothesis Hcontract_ball : forall x y,
  in_ball n xh r x -> in_ball n xh r y ->
  nsq n (vsub (b x) (b y)) <= c * c * nsq n (vsub x y).

Definition bp (x : nat -> R) : nat -> R := b (ballproj n xh r x).

Lemma bp_contracts : forall x y, nsq n (vsub (bp x) (bp y)) <= c * c * nsq n (vsub x y).
Proof.
  intros x y. unfold bp.
  apply Rle_trans with (c * c * nsq n (vsub (ballproj n xh r x) (ballproj n xh r y))).
  - apply Hcontract_ball; apply proj_in_ball; exact r_pos.
  - apply Rmult_le_compat_l; [nra | apply proj_nonexpansive; exact r_pos].
Qed.

(* with ball invariance as a hypothesis *)
Theorem banach_on_invariant_ball :
  (forall x, in_ball n xh r x -> in_ball n xh r (b x)) ->
  (exists p, in_ball n xh r p /\ nsq n (vsub (b p) p) = 0) /\
  (forall p q, in_ball n xh r p -> in_ball n xh r q ->
     nsq n (vsub (b p) p) = 0 -> nsq n (vsub (b q) q) = 0 -> nsq n (vsub p q) = 0).
Proof.
  intro Hinv.
  destruct (banach_fixed_point_exists_unique n bp c c0 c1 bp_contracts xh) as [Hfix Huniq].
  set (p := pstar n bp c c0 c1 bp_contracts xh) in *.
  (* p = bp p = b (ballproj p) lies in the ball *)
  assert (Hpball : in_ball n xh r p).
  { assert (Hbp : in_ball n xh r (bp p)) by (unfold bp; apply Hinv, proj_in_ball; exact r_pos).
    unfold in_ball in *.
    (* nsq (p - xh) <= (|bp p - p| + |bp p - xh|)^2 with |bp p - p| = 0 *)
    assert (H3 := nrm_triangle3 n p (bp p) xh).
    assert (H0 : nrm n (vsub p (bp p)) = 0).
    { rewrite nrm_vsub_sym. unfold nrm. rewrite Hfix. apply sqrt_0. }
    rewrite H0, Rplus_0_l in H3.
    assert (Hsq1 := nrm_sqr n (vsub p xh)). assert (Hsq2 := nrm_sqr n (vsub (bp p) xh)).
    assert (Hn1 := nrm_nonneg n (vsub p xh)). assert (Hn2 := nrm_nonneg n (vsub (bp p) xh)).
    rewrite <- Hsq1. apply Rle_trans with (nrm n (vsub (bp p) xh) * nrm n (vsub (bp p) xh)).
    - apply Rmult_le_compat; lra.
    - rewrite Hsq2. exact Hbp. }
  (* inside the ball ballproj p = p at the nsq level, so b p = bp p *)
  assert (Hbpp : nsq n (vsub (b p) p) = 0).
  { assert (E : nsq n (vsub (b p) (bp p)) = 0).
    { unfold bp. apply Rle_antisym; [| apply nsq_nonneg].
      apply Rle_trans with (c * c * nsq n (vsub p (ballproj n xh r p))).
      - apply Hcontract_ball; [exact Hpball | apply proj_in_ball; exact r_pos].
      - assert (Hz : nsq n (vsub p (ballproj n xh r p)) = 0).
        { rewrite <- (proj_inside_eq n xh r p (ballproj n xh r p) Hpball).
          (* nsq (ballproj p - ballproj p) = 0 *)
          unfold nsq, dotp, vsub. rewrite <- (sum_f_R0_zero_const n). apply sum_f_R0_ext. intros i _. ring. }
        rewrite Hz. lra. }
    assert (H3 := nrm_triangle3 n (b p) (bp p) p).
    assert (Ha : nrm n (vsub (b p) (bp p)) = 0) by (unfold nrm; rewrite E; apply sqrt_0).
    assert (Hb : nrm n (vsub (bp p) p) = 0) by (unfold nrm; rewrite Hfix; apply sqrt_0).
    rewrite Ha, Hb in H3. assert (Hn := nrm_nonneg n (vsub (b p) p)).
    assert (Hnrm0 : nrm n (vsub (b p) p) = 0) by lra.
    rewrite <- (nrm_sqr n (vsub (b p) p)), Hnrm0. ring. }
  split.
  - exists p. split; [exact Hpball | exact Hbpp].
  - intros p1 q Hp1 Hq Hfp Hfq.
    (* both are fixed points of bp (ballproj = id on the ball), so Huniq applies *)
    assert (Hfp' : nsq n (vsub (bp p1) p1) = 0).
    { unfold bp. rewrite <- Hfp. apply Rle_antisym.
      - assert (H3 := nrm_triangle3 n (b (ballproj n xh r p1)) (b p1) p1).
        assert (Hc : nsq n (vsub (b (ballproj n xh r p1)) (b p1)) = 0).
        { apply Rle_antisym; [| apply nsq_nonneg].
          apply Rle_trans with (c * c * nsq n (vsub (ballproj n xh r p1) p1)).
          - apply Hcontract_ball; [apply proj_in_ball; exact r_pos | exact Hp1].
          - rewrite (proj_inside_eq n xh r p1 p1 Hp1).
            assert (Hz : nsq n (vsub p1 p1) = 0).
            { unfold nsq, dotp, vsub. rewrite <- (sum_f_R0_zero_const n). apply sum_f_R0_ext. intros i _. ring. }
            rewrite Hz. lra. }
        assert (Ha : nrm n (vsub (b (ballproj n xh r p1)) (b p1)) = 0) by (unfold nrm; rewrite Hc; apply sqrt_0).
        assert (Hb : nrm n (vsub (b p1) p1) = 0) by (unfold nrm; rewrite Hfp; apply sqrt_0).
        rewrite Ha, Hb in H3. assert (Hn := nrm_nonneg n (vsub (b (ballproj n xh r p1)) p1)).
        assert (H0 : nrm n (vsub (b (ballproj n xh r p1)) p1) = 0) by lra.
        rewrite <- (nrm_sqr n (vsub (b (ballproj n xh r p1)) p1)), H0. lra.
      - rewrite Hfp. apply nsq_nonneg. }
    assert (Hfq' : nsq n (vsub (bp q) q) = 0).
    { unfold bp. rewrite <- Hfq. apply Rle_antisym.
      - assert (H3 := nrm_triangle3 n (b (ballproj n xh r q)) (b q) q).
        assert (Hc : nsq n (vsub (b (ballproj n xh r q)) (b q)) = 0).
        { apply Rle_antisym; [| apply nsq_nonneg].
          apply Rle_trans with (c * c * nsq n (vsub (ballproj n xh r q) q)).
          - apply Hcontract_ball; [apply proj_in_ball; exact r_pos | exact Hq].
          - rewrite (proj_inside_eq n xh r q q Hq).
            assert (Hz : nsq n (vsub q q) = 0).
            { unfold nsq, dotp, vsub. rewrite <- (sum_f_R0_zero_const n). apply sum_f_R0_ext. intros i _. ring. }
            rewrite Hz. lra. }
        assert (Ha : nrm n (vsub (b (ballproj n xh r q)) (b q)) = 0) by (unfold nrm; rewrite Hc; apply sqrt_0).
        assert (Hb : nrm n (vsub (b q) q) = 0) by (unfold nrm; rewrite Hfq; apply sqrt_0).
        rewrite Ha, Hb in H3. assert (Hn := nrm_nonneg n (vsub (b (ballproj n xh r q)) q)).
        assert (H0 : nrm n (vsub (b (ballproj n xh r q)) q) = 0) by lra.
        rewrite <- (nrm_sqr n (vsub (b (ballproj n xh r q)) q)), H0. lra.
      - rewrite Hfq. apply nsq_nonneg. }
    (* two fixed points of the global contraction bp coincide *)
    exact (banach_fixed_point_unique n bp c c0 c1 bp_contracts p1 q Hfp' Hfq').
Qed.

(* THE A-POSTERIORI CERTIFICATE: the residual at the centre buys the invariance *)
Theorem ball_invariant_from_residual :
  nrm n (vsub (b xh) xh) <= (1 - c) * r ->
  forall x, in_ball n xh r x -> in_ball n xh r (b x).
Proof.
  intros Hres x Hx. unfold in_ball in *.
  assert (H3 := nrm_triangle3 n (b x) (b xh) xh).
  assert (Hlip : nrm n (vsub (b x) (b xh)) <= c * nrm n (vsub x xh)).
  { assert (Hb := Hcontract_ball x xh Hx).
    assert (Hxh : in_ball n xh r xh).
    { unfold in_ball. assert (Hz : nsq n (vsub xh xh) = 0).
      { unfold nsq, dotp, vsub. rewrite <- (sum_f_R0_zero_const n). apply sum_f_R0_ext. intros i _. ring. }
      rewrite Hz. nra. }
    specialize (Hb Hxh).
    unfold nrm at 1. apply Rle_trans with (sqrt (c * c * nsq n (vsub x xh))).
    - apply sqrt_le_1; [apply nsq_nonneg | | exact Hb].
      apply Rmult_le_pos; [nra | apply nsq_nonneg].
    - rewrite sqrt_mult; [| nra | apply nsq_nonneg].
      rewrite (sqrt_square c c0). unfold nrm. apply Rle_refl. }
  assert (Hxr : nrm n (vsub x xh) <= r) by (apply nrm_le_r_of_ball; [exact r_pos | exact Hx]).
  assert (Hnr : nrm n (vsub (b x) xh) <= r).
  { apply Rle_trans with (nrm n (vsub (b x) (b xh)) + nrm n (vsub (b xh) xh)); [exact H3 |].
    apply Rle_trans with (c * r + (1 - c) * r); [| lra].
    apply Rplus_le_compat; [| exact Hres].
    apply Rle_trans with (c * nrm n (vsub x xh)); [exact Hlip |].
    apply Rmult_le_compat_l; lra. }
  assert (Hsq := nrm_sqr n (vsub (b x) xh)). assert (Hnn := nrm_nonneg n (vsub (b x) xh)).
  rewrite <- Hsq. apply Rmult_le_compat; lra.
Qed.

Theorem banach_certified :
  nrm n (vsub (b xh) xh) <= (1 - c) * r ->
  (exists p, in_ball n xh r p /\ nsq n (vsub (b p) p) = 0) /\
  (forall p q, in_ball n xh r p -> in_ball n xh r q ->
     nsq n (vsub (b p) p) = 0 -> nsq n (vsub (b q) q) = 0 -> nsq n (vsub p q) = 0).
Proof.
  intro Hres. apply banach_on_invariant_ball. apply ball_invariant_from_residual. exact Hres.
Qed.

End BallBanach.
