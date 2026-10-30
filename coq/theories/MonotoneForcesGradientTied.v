(**********************************************************************)
(* MonotoneForcesGradientTied.v                                        *)
(*                                                                      *)
(* 'Full resolution' pass, 2026-08-22, on the well-motivated SUB-problem *)
(* of sources/campo-libre-ataque-plan-2026-08-22.md (the free-field la estabilidad rapida *)
(* attack): within the linear-tied family V_i:=A*C_i (the exact object   *)
(* Observacion 10 / GradientTiedReadUniqueness.v studies), is 'b        *)
(* monotone (everywhere reachable)' a STRICTLY BIGGER class than         *)
(* 'b gradient'? Answer, proved here: NO -- they coincide. Monotonicity  *)
(* required for every realizable rank-1 covariance direction forces      *)
(* A = c*Wq^T for a single scalar c <= 0, the exact tied-satiated line    *)
(* GradientTiedReadUniqueness.v already characterizes for the STRONGER   *)
(* (gradient) hypothesis. This is the Coq form of the 'Ceiling' argument  *)
(* recorded in sources/campo-libre-ataque-plan-2026-08-22.md.            *)
(*                                                                      *)
(* Proof shape: mirrors GradientTiedReadUniqueness.v's own              *)
(* gradient_forces_scalar_transport almost exactly, with one substantive *)
(* substitution -- where that proof uses [outer_sym_parallel] (a         *)
(* SYMMETRIC rank-1 matrix's factors are parallel, from the SYMMETRY      *)
(* hypothesis), this proof uses a new lemma, [outer_nsd_forces_          *)
(* antiparallel] (a rank-1 matrix with everywhere-non-positive quadratic  *)
(* form has ANTI-parallel factors, with the correct SIGN, from the        *)
(* weaker MONOTONICITY hypothesis). That lemma's own proof needs two      *)
(* pieces of real algebra that did not exist anywhere in this project     *)
(* before today: the EQUALITY case of Cauchy-Schwarz (forces parallel,    *)
(* via nsq(x-lambda*y)=0), and 'a quadratic D*t^2+K*t nonpositive for     *)
(* every real t forces K=0 and D<=0' (via evaluating at the vertex         *)
(* t0=-K/(2D), division-free in the final inequality). Neither needs      *)
(* eigenvalues or general spectral theory -- this result does NOT touch   *)
(* the deferred spectral-theory wall (Proposicion 14(iv), Teorema 1's      *)
(* P>-0) at all.                                                          *)
(*                                                                      *)
(* Reused, not re-derived: [all_vectors_eigen_scalar] and [Hchain] from   *)
(* GradientTiedReadUniqueness.v (both proved there with no dependency on  *)
(* that file's own WqTinv hypotheses, so they transport cleanly).         *)
(*                                                                      *)
(* Verification: run                                                    *)
(* `./coq/check.sh theories/MonotoneForcesGradientTied.v`.              *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.RankOnePrimitives.
Require Import Libertad.GradientTiedReadUniqueness.
Open Scope R_scope.

(* ================================================================== *)
(* 0. Freestanding vector algebra (n explicit everywhere, proved       *)
(*    before any Section with other n-dependent Variables opens --     *)
(*    avoids the induction-with-dependent-context bug documented in    *)
(*    PsdRepeller.v's own header).                                     *)
(* ================================================================== *)

Definition dotv (n : nat) (u v : Vec) : R := sum_f_R0 (fun i => u i * v i) n.
Definition nsqv (n : nat) (u : Vec) : R := dotv n u u.

Lemma sum_f_R0_sq_nonneg (v : Vec) (m : nat) : sum_f_R0 (fun i => v i * v i) m >= 0.
Proof.
  induction m as [|m IH]; simpl.
  - pose proof (Rle_0_sqr (v 0%nat)) as Hsq. unfold Rsqr in Hsq. lra.
  - pose proof (Rle_0_sqr (v (S m))) as Hsq. unfold Rsqr in Hsq. lra.
Qed.

Lemma sum_f_R0_sq_zero_forces_zero (v : Vec) (m : nat) :
  sum_f_R0 (fun i => v i * v i) m = 0 -> forall i, (i <= m)%nat -> v i = 0.
Proof.
  induction m as [|m IH]; intros H i Hi.
  - simpl in H. assert (Hi0 : i = 0%nat) by lia. subst.
    pose proof (Rle_0_sqr (v 0%nat)) as Hsq. unfold Rsqr in Hsq. nra.
  - simpl in H.
    assert (Hnn := sum_f_R0_sq_nonneg v m).
    pose proof (Rle_0_sqr (v (S m))) as HsqS. unfold Rsqr in HsqS.
    assert (Hm0 : sum_f_R0 (fun i => v i * v i) m = 0) by lra.
    assert (HSm0 : v (S m) * v (S m) = 0) by lra.
    destruct (Nat.eq_dec i (S m)) as [-> | Hne].
    + destruct (Rmult_integral _ _ HSm0); assumption.
    + apply IH; [exact Hm0 | lia].
Qed.

Lemma dotv_sym (n : nat) (u v : Vec) : dotv n u v = dotv n v u.
Proof. unfold dotv. induction n as [|n IH]; simpl; [ring | rewrite IH; ring]. Qed.

(* General bilinearity, coefficients left fully abstract (independent   *)
(* of n) -- safe to prove by direct induction on n. Instantiating these  *)
(* AFTER the fact (rather than inducting on n while n-dependent [set]    *)
(* values like z0/D/K below are already in context) is what avoids the   *)
(* induction-with-dependent-context bug documented throughout this       *)
(* project (PsdRepeller.v's header, this file's own header). *)
Lemma dotv_affine_l (n : nat) (u v c : Vec) (p q : R) :
  dotv n (fun i => p * u i + q * v i) c = p * dotv n u c + q * dotv n v c.
Proof. unfold dotv. induction n as [|n IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma dotv_affine_r (n : nat) (c u v : Vec) (p q : R) :
  dotv n c (fun i => p * u i + q * v i) = p * dotv n c u + q * dotv n c v.
Proof. unfold dotv. induction n as [|n IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma dotv_add_r (n : nat) (c u v : Vec) (t : R) :
  dotv n c (fun i => u i + t * v i) = dotv n c u + t * dotv n c v.
Proof. unfold dotv. induction n as [|n IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma dotv_scal_sub_r (n : nat) (c u v : Vec) (p q : R) :
  dotv n c (fun i => p * u i - q * v i) = p * dotv n c u - q * dotv n c v.
Proof. unfold dotv. induction n as [|n IH]; simpl; [ring | rewrite IH; ring]. Qed.

(* The one identity every proof below needs: expanding ||x-t*y||^2.     *)
(* Built entirely from the two safe bilinearity lemmas above plus       *)
(* dotv_sym -- no fresh induction on n here at all. *)
Lemma dotv_shift_expand (n : nat) (x y : Vec) (t : R) :
  dotv n (fun i => x i - t * y i) (fun i => x i - t * y i)
  = nsqv n x - 2 * t * dotv n x y + t * t * nsqv n y.
Proof.
  assert (Hpt : forall i, x i - t * y i = 1 * x i + (-t) * y i) by (intro i; ring).
  assert (E0 : dotv n (fun i => x i - t * y i) (fun i => x i - t * y i)
             = dotv n (fun i => 1 * x i + (-t) * y i) (fun i => x i - t * y i)).
  { unfold dotv. apply sum_f_R0_ext. intros i _. rewrite (Hpt i). reflexivity. }
  rewrite E0, (dotv_affine_l n x y (fun i => x i - t * y i) 1 (-t)).
  assert (E1 : dotv n x (fun i => x i - t * y i) = dotv n x (fun i => 1 * x i + (-t) * y i)).
  { unfold dotv. apply sum_f_R0_ext. intros i _. rewrite (Hpt i). reflexivity. }
  assert (E2 : dotv n y (fun i => x i - t * y i) = dotv n y (fun i => 1 * x i + (-t) * y i)).
  { unfold dotv. apply sum_f_R0_ext. intros i _. rewrite (Hpt i). reflexivity. }
  rewrite E1, E2, (dotv_affine_r n x x y 1 (-t)), (dotv_affine_r n y x y 1 (-t)).
  unfold nsqv. rewrite (dotv_sym n y x). ring.
Qed.

Lemma nsqv_nonneg (n : nat) (u : Vec) : nsqv n u >= 0.
Proof. unfold nsqv, dotv. apply sum_f_R0_sq_nonneg. Qed.

Lemma nsqv_zero_forces_zero (n : nat) (v : Vec) :
  nsqv n v = 0 -> forall i, (i <= n)%nat -> v i = 0.
Proof. unfold nsqv, dotv. apply sum_f_R0_sq_zero_forces_zero. Qed.

Lemma dotv_zero_of_vzero (n : nat) (u v : Vec) :
  (forall i, (i <= n)%nat -> v i = 0) -> dotv n u v = 0.
Proof.
  unfold dotv. induction n as [|n IH]; intro Hv0; simpl.
  - rewrite (Hv0 0%nat (le_n 0%nat)). ring.
  - rewrite IH, (Hv0 (S n) (le_n (S n))).
    + ring.
    + intros i Hi. apply Hv0. lia.
Qed.

Lemma quad_in_t_nonneg (n : nat) (u v : Vec) (t : R) :
  0 <= nsqv n u - 2 * t * dotv n u v + t * t * nsqv n v.
Proof.
  unfold nsqv, dotv.
  induction n as [|n IH]; simpl.
  - pose proof (Rle_0_sqr (u 0%nat - t * v 0%nat)) as Hsq. unfold Rsqr in Hsq. nra.
  - pose proof (Rle_0_sqr (u (S n) - t * v (S n))) as Hsq. unfold Rsqr in Hsq. nra.
Qed.

Lemma cauchy_schwarz_v (n : nat) (u v : Vec) :
  dotv n u v * dotv n u v <= nsqv n u * nsqv n v.
Proof.
  destruct (Req_dec (nsqv n v) 0) as [Hz | Hnz].
  - assert (Hv0 : forall i, (i <= n)%nat -> v i = 0) by (apply nsqv_zero_forces_zero, Hz).
    assert (Huv0 : dotv n u v = 0) by (apply dotv_zero_of_vzero, Hv0).
    rewrite Huv0, Hz. lra.
  - assert (Hvpos : nsqv n v > 0) by (pose proof (nsqv_nonneg n v); lra).
    pose proof (quad_in_t_nonneg n u v (dotv n u v / nsqv n v)) as Hq.
    assert (Hmul :
      (nsqv n u - 2 * (dotv n u v / nsqv n v) * dotv n u v
       + (dotv n u v / nsqv n v) * (dotv n u v / nsqv n v) * nsqv n v) * nsqv n v
      = nsqv n u * nsqv n v - dotv n u v * dotv n u v).
    { field. lra. }
    nra.
Qed.

(* Equality case of Cauchy-Schwarz: forces x parallel to y. Needed      *)
(* because monotonicity (unlike symmetry) pins down the SIGN too, and   *)
(* the sign argument below (quadratic_nonpos_forall_forces) only        *)
(* determines direction once Cauchy-Schwarz is known to be tight.       *)
Lemma cauchy_schwarz_equality_forces_parallel (n : nat) (x y : Vec)
    (Hy : vnonzero n y) (Heq : nsqv n y * nsqv n x = dotv n x y * dotv n x y) :
  exists lambda : R, forall i, (i <= n)%nat -> x i = lambda * y i.
Proof.
  assert (Hypos : nsqv n y > 0).
  { destruct Hy as [k [Hk Hyk]].
    assert (Hge := nsqv_nonneg n y).
    destruct (Req_dec (nsqv n y) 0) as [Hz | Hnz]; [| lra].
    exfalso. apply Hyk. apply (nsqv_zero_forces_zero n y Hz k Hk). }
  exists (dotv n x y / nsqv n y).
  set (lam := dotv n x y / nsqv n y).
  assert (Hnsq0 : nsqv n (fun i => x i - lam * y i) = 0).
  { unfold nsqv at 1. rewrite (dotv_shift_expand n x y lam).
    assert (Hfield :
      nsqv n x - 2 * lam * dotv n x y + lam * lam * nsqv n y
      = (nsqv n y * nsqv n x - dotv n x y * dotv n x y) / nsqv n y).
    { unfold lam. field. lra. }
    rewrite Hfield, <- Heq. field. lra. }
  intros i Hi.
  assert (Hz := nsqv_zero_forces_zero n (fun i => x i - lam * y i) Hnsq0 i Hi).
  simpl in Hz. lra.
Qed.

(* 'D*t^2+K*t <= 0 for every real t' forces K=0 and D<=0 -- evaluated at *)
(* the vertex t0=-K/(2D); division only inside the equality Hkey (via   *)
(* field), the closing step is division-free. *)
Lemma quadratic_nonpos_forall_forces (D K : R) (HK : K >= 0)
    (H : forall t : R, D * t * t + K * t <= 0) : K = 0 /\ D <= 0.
Proof.
  assert (HD : D <= 0) by (assert (H1 := H 1); assert (Hm1 := H (-1)); nra).
  split; [| exact HD].
  destruct (Req_dec D 0) as [HD0 | HDne].
  - subst D. assert (H1 := H 1). nra.
  - assert (HDlt : D < 0) by lra.
    pose (t0 := - K / (2 * D)).
    assert (Ht0 := H t0).
    assert (Hkey : K * K = -4 * D * (D * t0 * t0 + K * t0)).
    { unfold t0. field. lra. }
    pose proof (Rle_0_sqr K) as HKsq. unfold Rsqr in HKsq.
    nra.
Qed.

(* Combine: a rank-1 matrix outer(x,y) with an everywhere-nonpositive   *)
(* quadratic form has x anti-parallel to y, sign forced. *)
Theorem outer_nsd_forces_antiparallel (n : nat) (x y : Vec) (Hy : vnonzero n y)
    (Hnsd : forall z : Vec, bil n (outer x y) z z <= 0) :
  exists c : R, c <= 0 /\ forall i, (i <= n)%nat -> x i = c * y i.
Proof.
  assert (Hbil : forall z : Vec, dotv n x z * dotv n y z <= 0).
  { intro z.
    assert (E : bil n (outer x y) z z = dotv n x z * dotv n y z).
    { unfold bil, outer, dotv.
      transitivity (sum_f_R0 (fun i => x i * z i * sum_f_R0 (fun j => y j * z j) n) n).
      - apply sum_f_R0_ext. intros i _.
        transitivity (sum_f_R0 (fun j => (x i * y j) * (z i * z j)) n).
        + apply sum_f_R0_ext. intros j _. ring.
        + transitivity (sum_f_R0 (fun j => (x i * z i) * (y j * z j)) n).
          * apply sum_f_R0_ext. intros j _. ring.
          * apply sum_f_R0_scal_l.
      - apply sum_f_R0_scal_r. }
    rewrite <- E. apply Hnsd. }
  set (D := dotv n x y).
  set (z0 := fun i => nsqv n y * x i - D * y i).
  set (K := nsqv n y * nsqv n x - D * D).
  assert (HKge : K >= 0) by (unfold K, D; pose proof (cauchy_schwarz_v n x y); lra).
  assert (Hypos : nsqv n y > 0).
  { destruct Hy as [k [Hk Hyk]].
    assert (Hge := nsqv_nonneg n y).
    destruct (Req_dec (nsqv n y) 0) as [Hz | Hnz]; [| lra].
    exfalso. apply Hyk. apply (nsqv_zero_forces_zero n y Hz k Hk). }
  assert (Hquad : forall t : R, D * t * t + K * t <= 0).
  { intro t.
    (* the product dot(z,x)*dot(z,y) carries an extra factor of nsqv n y,
       dropped in an earlier draft -- divide it back out below via
       Rmult_le_reg_l, since nra cannot do division on its own. *)
    assert (Hzt : dotv n x (fun i => z0 i + t * y i) * dotv n y (fun i => z0 i + t * y i)
                = nsqv n y * (D * t * t + K * t)).
    { assert (Hxz : dotv n x (fun i => z0 i + t * y i)
                   = dotv n x z0 + t * D)
        by (apply dotv_add_r).
      assert (Hyz : dotv n y (fun i => z0 i + t * y i)
                   = dotv n y z0 + t * nsqv n y)
        by (unfold nsqv; apply dotv_add_r).
      assert (Hxz0 : dotv n x z0 = K).
      { unfold z0. rewrite (dotv_scal_sub_r n x x y (nsqv n y) D).
        unfold K, D, nsqv. ring. }
      assert (Hyz0 : dotv n y z0 = 0).
      { unfold z0. rewrite (dotv_scal_sub_r n y x y (nsqv n y) D).
        unfold D. rewrite (dotv_sym n y x). unfold nsqv. ring. }
      rewrite Hxz, Hyz, Hxz0, Hyz0. ring. }
    assert (Hle : nsqv n y * (D * t * t + K * t) <= 0) by (rewrite <- Hzt; apply Hbil).
    assert (Hle0 : nsqv n y * (D * t * t + K * t) <= nsqv n y * 0)
      by (rewrite Rmult_0_r; exact Hle).
    apply (Rmult_le_reg_l (nsqv n y) (D * t * t + K * t) 0 Hypos Hle0). }
  destruct (quadratic_nonpos_forall_forces D K HKge Hquad) as [HK0 HD0].
  assert (Heq : nsqv n y * nsqv n x = D * D).
  { unfold K in HK0. lra. }
  destruct (cauchy_schwarz_equality_forces_parallel n x y Hy Heq) as [lambda Hlam].
  exists lambda. split.
  - (* sign: D = dotv x y = lambda * nsqv y (from Hlam), and D<=0, nsqv y>0 *)
    assert (HDeq : D = lambda * nsqv n y).
    { unfold D, dotv, nsqv, dotv.
      transitivity (sum_f_R0 (fun i => lambda * (y i * y i)) n).
      - apply sum_f_R0_ext. intros i Hi. rewrite (Hlam i Hi). ring.
      - apply sum_f_R0_scal_l. }
    nra.
  - exact Hlam.
Qed.

Lemma bil_meq (n : nat) (K K' : Mat) (H : Meq n K K') (x y : Vec) :
  bil n K x y = bil n K' x y.
Proof.
  unfold bil. apply sum_f_R0_ext. intros i Hi. apply sum_f_R0_ext. intros j Hj.
  rewrite (H i j Hi Hj). reflexivity.
Qed.

(* ================================================================== *)
(* 1. The main theorem: monotone (everywhere realizable) forces the    *)
(*    exact tied-satiated line, same object GradientTiedReadUniqueness *)
(*    studies for the STRONGER gradient hypothesis.                    *)
(* ================================================================== *)

Section MonotoneForcesGradientTied.

Variable n : nat.
Variable A Wq WqTinv : Mat.
Hypothesis WqTinv_l : Meq n (mmul n (transp Wq) WqTinv) delta.
Hypothesis WqTinv_r : Meq n (mmul n WqTinv (transp Wq)) delta.

(* Monotonicity, tested against every realizable rank-1 covariance      *)
(* u u^T (same test family gradient_forces_scalar_transport uses for    *)
(* symmetry): the quadratic form of A*(u u^T)*Wq is <= 0 everywhere.     *)
Theorem monotone_forces_scalar_transport
    (Hmono : forall (u x : Vec),
               bil n (mmul n (mmul n A (outer u u)) Wq) x x <= 0) :
  exists c : R, c <= 0 /\ Meq n A (mscale c (transp Wq)).
Proof.
  assert (PWq : Meq n (mmul n (mmul n A WqTinv) (transp Wq)) A).
  { apply (Meq_trans n (mmul n (mmul n A WqTinv) (transp Wq))
                        (mmul n A (mmul n WqTinv (transp Wq))) A).
    - apply mmul_assoc.
    - apply (Meq_trans n (mmul n A (mmul n WqTinv (transp Wq)))
                          (mmul n A delta) A).
      + apply mmul_ext_r. exact WqTinv_r.
      + apply mmul_id_r. }
  assert (hmono_outer : forall u : Vec,
            forall x : Vec, bil n (outer (mvec n A u) (mvec n (transp Wq) u)) x x <= 0).
  { intros u x.
    assert (Hc := Hchain n A Wq u).
    assert (E : bil n (mmul n (mmul n A (outer u u)) Wq) x x
              = bil n (outer (mvec n A u) (mvec n (transp Wq) u)) x x).
    { apply bil_meq. exact Hc. }
    rewrite <- E. apply Hmono. }
  assert (key_signed : forall v : Vec, vnonzero n v ->
                  exists c : R, c <= 0 /\ forall i, (i <= n)%nat ->
                    mvec n (mmul n A WqTinv) v i = c * v i).
  { intros v Hv.
    assert (yv : forall i, (i <= n)%nat ->
                   mvec n (transp Wq) (mvec n WqTinv v) i = v i).
    { intros i Hi.
      rewrite (mvec_compose n (transp Wq) WqTinv v i).
      rewrite (mvec_ext n (mmul n (transp Wq) WqTinv) delta WqTinv_l v i Hi).
      apply mvec_id. exact Hi. }
    assert (Hnz' : vnonzero n (mvec n (transp Wq) (mvec n WqTinv v))).
    { destruct Hv as [k [Hk Hvk]]. exists k. split; [exact Hk |].
      rewrite (yv k Hk). exact Hvk. }
    assert (Hnsd1 : forall x : Vec,
              bil n (outer (mvec n A (mvec n WqTinv v))
                           (mvec n (transp Wq) (mvec n WqTinv v))) x x <= 0).
    { intro x. apply hmono_outer. }
    destruct (outer_nsd_forces_antiparallel n
                (mvec n A (mvec n WqTinv v))
                (mvec n (transp Wq) (mvec n WqTinv v))
                Hnz' Hnsd1) as [c [Hc0 Hpar]].
    exists c. split; [exact Hc0 |]. intros i Hi.
    rewrite <- (mvec_compose n A WqTinv v i).
    rewrite (Hpar i Hi). rewrite (yv i Hi). reflexivity. }
  assert (key : forall v : Vec, vnonzero n v ->
                  exists c : R, forall i, (i <= n)%nat ->
                    mvec n (mmul n A WqTinv) v i = c * v i).
  { intros v Hv. destruct (key_signed v Hv) as [c [_ Hc]]. exists c. exact Hc. }
  destruct (all_vectors_eigen_scalar n (mmul n A WqTinv) key) as [c Hc].
  assert (Hc0 : c <= 0).
  { destruct (key_signed (delta 0%nat) (delta_nonzero n 0%nat (le_0_n n)))
      as [c' [Hc'0 Hc'eq]].
    assert (E1 : mvec n (mmul n A WqTinv) (delta 0%nat) 0%nat = c' * delta 0%nat 0%nat)
      by (apply Hc'eq; apply le_0_n).
    assert (E2 : mvec n (mmul n A WqTinv) (delta 0%nat) 0%nat = (mmul n A WqTinv) 0%nat 0%nat)
      by (apply mvec_delta; apply le_0_n).
    assert (E3 : (mmul n A WqTinv) 0%nat 0%nat = c * delta 0%nat 0%nat).
    { pose proof (Hc 0%nat 0%nat (le_0_n n) (le_0_n n)) as H3.
      unfold mscale in H3. exact H3. }
    rewrite delta_diag in E1, E3.
    lra. }
  exists c. split; [exact Hc0 |].
  apply (Meq_trans n A (mmul n (mmul n A WqTinv) (transp Wq)) (mscale c (transp Wq))).
  - apply Meq_sym. exact PWq.
  - apply (Meq_trans n (mmul n (mmul n A WqTinv) (transp Wq))
                        (mmul n (mscale c delta) (transp Wq))
                        (mscale c (transp Wq))).
    + apply mmul_ext_l. exact Hc.
    + apply mmul_scale_delta_l.
Qed.

End MonotoneForcesGradientTied.
