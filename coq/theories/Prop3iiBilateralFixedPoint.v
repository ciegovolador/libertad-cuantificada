(*
 * Proposicion 3(ii): el punto fijo bilateral y su convergencia segun |a*c|.
 *
 * Source: manuscript/paper.md, Prop 3(ii) (L600-617) and proof G.6 (L2392-2407).
 *
 * System: v_{t+1} = a*u_t + kv,  u_{t+1} = c*v_t + ku  (Continuation.v).
 * M := [[0,a],[c,0]], M^2 = (a*c) I, so a fixed point exists iff
 * I - M is invertible, i.e. a*c <> 1:
 *   fp1 = (a*ku+kv)/(1-a*c), fp2 = (c*kv+ku)/(1-a*c).
 *
 * Closure (2026-09-14): fp_unique (existence+uniqueness, division-free proof),
 * prop3_ii_converges_iff (|ac|<1 => convergence to fp, |ac|>1 => divergence,
 * |ac| = 1 => not all trajectories converge), and the ac = 1 frontier:
 * frontier_fp_implies/frontier_existence_iff (a*ku+kv = 0 is the line of
 * fixed points), no_convergence_on_frontier/not_converge_from_off_line/
 * not_all_converge_on_frontier.  Both toolchains (coqc 9.1.1 and check.sh).
 *)

Require Import Reals Lra Lia.
Require Import Libertad.Continuation.
Open Scope R_scope.

Section Prop3ii.

Variables a c kv ku : R.

Definition fp1 : R := (a * ku + kv) / (1 - a * c).
Definition fp2 : R := (c * kv + ku) / (1 - a * c).

Definition devnorm (t : nat) (v0 u0 : R) : R :=
  Rabs (vt a c kv ku t v0 u0 - fp1) + Rabs (ut a c kv ku t v0 u0 - fp2).

Definition dev_eps (v0 u0 : R) : Prop :=
  forall eps : R, 0 < eps -> exists M : nat, forall t : nat,
    (M <= t)%nat -> devnorm t v0 u0 < eps.

Definition converges_fp (v0 u0 : R) : Prop :=
  exists pv pu : R,
    pv = a * pu + kv /\ pu = c * pv + ku /\
    forall eps : R, 0 < eps -> exists M : nat, forall t : nat,
      (M <= t)%nat ->
      Rabs (vt a c kv ku t v0 u0 - pv) + Rabs (ut a c kv ku t v0 u0 - pu) < eps.

(* ---------- 1. algebra del punto fijo (ac <> 1) ---------- *)

Lemma one_minus_ac_ne_zero (Hac : 1 <> a * c) : 1 - a * c <> 0.
Proof. lra. Qed.

Lemma fp1_cond (Hac : 1 <> a * c) : fp1 * (1 - a * c) = a * ku + kv.
Proof.
  unfold fp1.
  field.
  apply one_minus_ac_ne_zero.
  exact Hac.
Qed.

Lemma fp2_cond (Hac : 1 <> a * c) : fp2 * (1 - a * c) = c * kv + ku.
Proof.
  unfold fp2.
  field.
  apply one_minus_ac_ne_zero.
  exact Hac.
Qed.

Lemma fp1_rec (Hac : 1 <> a * c) : fp1 = a * fp2 + kv.
Proof.
  unfold fp1, fp2.
  field.
  apply one_minus_ac_ne_zero.
  exact Hac.
Qed.

Lemma fp2_rec (Hac : 1 <> a * c) : fp2 = c * fp1 + ku.
Proof.
  unfold fp1, fp2.
  field.
  apply one_minus_ac_ne_zero.
  exact Hac.
Qed.

(* the initial condition (fp1,fp2) is a fixed point at every time t *)
Lemma fp_fixed (Hac : 1 <> a * c) :
  forall t : nat,
    vt a c kv ku t fp1 fp2 = fp1 /\ ut a c kv ku t fp1 fp2 = fp2.
Proof.
  intro t. induction t.
  - simpl. split; reflexivity.
  - destruct IHt as [IHv IHu].
    split.
    + (* vt (S t) fp1 fp2 = a * ut t fp1 fp2 + kv = fp1 *)
      replace (vt a c kv ku (S t) fp1 fp2) with (a * ut a c kv ku t fp1 fp2 + kv) by (simpl; reflexivity).
      rewrite IHu.
      rewrite (fp1_rec Hac).
      reflexivity.
    + (* ut (S t) fp1 fp2 = c * vt t fp1 fp2 + ku = fp2 *)
      replace (ut a c kv ku (S t) fp1 fp2) with (c * vt a c kv ku t fp1 fp2 + ku) by (simpl; reflexivity).
      rewrite IHv.
      rewrite (fp2_rec Hac).
      reflexivity.
Qed.

(* ---------- 2. estructura de la desviacion ---------- *)

(* u_{t+2} = ac*u_t + (c*kv + ku), mirror of two_step_slope *)
Theorem ut_two_step (t : nat) (v0 u0 : R) :
  ut a c kv ku (S (S t)) v0 u0 = a * c * ut a c kv ku t v0 u0 + (c * kv + ku).
Proof.
  change (c * (a * ut a c kv ku t v0 u0 + kv) + ku = a * c * ut a c kv ku t v0 u0 + (c * kv + ku)).
  ring.
Qed.

Lemma dev_two_step_v (Hac : 1 <> a * c) (t : nat) (v0 u0 : R) :
  vt a c kv ku (S (S t)) v0 u0 - fp1 = a * c * (vt a c kv ku t v0 u0 - fp1).
Proof.
  rewrite two_step_slope.
  rewrite <- (fp1_cond Hac).
  ring.
Qed.

Lemma dev_two_step_u (Hac : 1 <> a * c) (t : nat) (v0 u0 : R) :
  ut a c kv ku (S (S t)) v0 u0 - fp2 = a * c * (ut a c kv ku t v0 u0 - fp2).
Proof.
  rewrite ut_two_step.
  rewrite <- (fp2_cond Hac).
  ring.
Qed.

Lemma devnorm_two_step (Hac : 1 <> a * c) (t : nat) (v0 u0 : R) :
  devnorm (S (S t)) v0 u0 = Rabs (a * c) * devnorm t v0 u0.
Proof.
  intros. unfold devnorm.
  rewrite (dev_two_step_v Hac t v0 u0), (dev_two_step_u Hac t v0 u0).
  rewrite !Rabs_mult.
  ring.
Qed.

Lemma nat_even_odd (t : nat) :
  (exists m : nat, t = (2 * m)%nat) \/ (exists m : nat, t = (2 * m + 1)%nat).
Proof.
  induction t.
  - left. exists 0%nat. lia.
  - destruct IHt as [[m Hm] | [m Hm]].
    + right. exists m. lia.
    + left. exists (S m). lia.
Qed.

Lemma devnorm_even (Hac : 1 <> a * c) (m : nat) (v0 u0 : R) :
  devnorm (2 * m) v0 u0 = Rabs ((a * c) ^ m) * devnorm 0 v0 u0.
Proof.
  intros. induction m.
  - simpl. rewrite Rabs_R1. ring.
  - replace (2 * S m)%nat with (S (S (2 * m)))%nat by lia.
    rewrite (devnorm_two_step Hac (2 * m) v0 u0).
    rewrite IHm.
    ring_simplify.
    rewrite <- Rabs_mult.
    rewrite tech_pow_Rmult.
    ring.
Qed.

Lemma devnorm_odd (Hac : 1 <> a * c) (m : nat) (v0 u0 : R) :
  devnorm (2 * m + 1) v0 u0 = Rabs ((a * c) ^ m) * devnorm 1 v0 u0.
Proof.
  intros. induction m.
  - simpl. rewrite Rabs_R1. ring.
  - replace (2 * S m + 1)%nat with (S (S (2 * m + 1)))%nat by lia.
    rewrite (devnorm_two_step Hac (2 * m + 1) v0 u0).
    rewrite IHm.
    ring_simplify.
    rewrite <- Rabs_mult.
    rewrite tech_pow_Rmult.
    ring.
Qed.

Lemma devnorm_nn (t : nat) (v0 u0 : R) : 0 <= devnorm t v0 u0.
Proof.
  unfold devnorm.
  assert (Ha : 0 <= Rabs (vt a c kv ku t v0 u0 - fp1)) by apply Rabs_pos.
  assert (Hb : 0 <= Rabs (ut a c kv ku t v0 u0 - fp2)) by apply Rabs_pos.
  lra.
Qed.

(* ---------- 3. convergencia: |ac| < 1 ---------- *)

Lemma conv_when_lt_1 (Hac : 1 <> a * c) (Hq : Rabs (a * c) < 1) :
  forall v0 u0, dev_eps v0 u0.
Proof.
  intros v0 u0 eps Heps.
  pose (C := Rmax (devnorm 0 v0 u0) (devnorm 1 v0 u0)).
  assert (HC0 : 0 <= C).
  { unfold C. apply Rle_trans with (devnorm 0 v0 u0). apply devnorm_nn. apply Rmax_l. }
  assert (HCp : 0 < C + 1) by lra.
  assert (Heps' : 0 < eps / (C + 1)) by (apply Rdiv_lt_0_compat; [exact Heps | exact HCp]).
  destruct (pow_lt_1_zero (a * c) Hq (eps / (C + 1)) Heps') as [N HN].
  exists (2 * N)%nat.
  intros t Ht.
  destruct (nat_even_odd t) as [[m Hm] | [m Hm]].
  - subst t.
    rewrite (devnorm_even Hac m v0 u0).
    assert (HmN : (m >= N)%nat) by lia.
    assert (Hd1 : devnorm 0 v0 u0 <= C + 1).
      { unfold C. apply Rle_trans with (Rmax (devnorm 0 v0 u0) (devnorm 1 v0 u0)); [apply Rmax_l | lra]. }
    assert (Hstep1 : Rabs ((a * c) ^ m) * devnorm 0 v0 u0 <= Rabs ((a * c) ^ m) * (C + 1)).
    { apply Rmult_le_compat_l; [apply Rabs_pos | exact Hd1]. }
    assert (Hstep2 : Rabs ((a * c) ^ m) * (C + 1) < eps / (C + 1) * (C + 1)).
    { apply Rmult_lt_compat_r; [exact HCp | exact (HN m HmN)]. }
    assert (Heq : eps / (C + 1) * (C + 1) = eps) by (field; lra).
    rewrite Heq in Hstep2.
    apply Rle_lt_trans with (Rabs ((a * c) ^ m) * (C + 1)).
    exact Hstep1.
    exact Hstep2.
  - subst t.
    rewrite (devnorm_odd Hac m v0 u0).
    assert (HmN : (m >= N)%nat) by lia.
    assert (Hd1 : devnorm 1 v0 u0 <= C + 1).
      { unfold C. apply Rle_trans with (Rmax (devnorm 0 v0 u0) (devnorm 1 v0 u0)); [apply Rmax_r | lra]. }
    assert (Hstep1 : Rabs ((a * c) ^ m) * devnorm 1 v0 u0 <= Rabs ((a * c) ^ m) * (C + 1)).
    { apply Rmult_le_compat_l; [apply Rabs_pos | exact Hd1]. }
    assert (Hstep2 : Rabs ((a * c) ^ m) * (C + 1) < eps / (C + 1) * (C + 1)).
    { apply Rmult_lt_compat_r; [exact HCp | exact (HN m HmN)]. }
    assert (Heq : eps / (C + 1) * (C + 1) = eps) by (field; lra).
    rewrite Heq in Hstep2.
    apply Rle_lt_trans with (Rabs ((a * c) ^ m) * (C + 1)).
    exact Hstep1.
    exact Hstep2.
Qed.

(* ---------- 4. divergencia: |ac| > 1 ---------- *)

Lemma diverges_when_gt_1 (Hac : 1 <> a * c) (Hq : 1 < Rabs (a * c)) :
  forall v0 u0, 0 < devnorm 0 v0 u0 ->
    forall K : R, forall M : nat,
      exists t : nat, (M <= t)%nat /\ K < devnorm t v0 u0.
Proof.
  intros v0 u0 Hd0 K M.
  pose (b := (K + 1) / devnorm 0 v0 u0).
  assert (Hd0nz : devnorm 0 v0 u0 <> 0) by lra.
  destruct (Pow_x_infinity (a * c) Hq b) as [N HN].
  exists (2 * (N + M))%nat.
  split.
  - lia.
  - rewrite (devnorm_even Hac (N + M) v0 u0).
    assert (HmN : (N + M >= N)%nat) by lia.
    assert (Hbig : b * devnorm 0 v0 u0 <= Rabs ((a * c) ^ (N + M)) * devnorm 0 v0 u0).
    { apply Rmult_le_compat_r; [lra | apply Rge_le; exact (HN ((N + M)%nat) HmN)]. }
    assert (Hbeq : b * devnorm 0 v0 u0 = K + 1) by (unfold b; field; lra).
    assert (H01 : 0 < 1) by exact Rlt_0_1.
    lra.
Qed.

(* ---------- 5. |ac| = 1: acotado pero sin convergencia ---------- *)

Lemma one_pow (n : nat) : 1 ^ n = 1.
Proof.
  induction n.
  - simpl. reflexivity.
  - simpl. rewrite IHn. ring.
Qed.

Lemma devnorm_even_exact (Hac : 1 <> a * c) (Hq : Rabs (a * c) = 1)
  (v0 u0 : R) (m : nat) :
  devnorm (2 * m) v0 u0 = devnorm 0 v0 u0.
Proof.
  rewrite (devnorm_even Hac m v0 u0).
  rewrite <- (RPow_abs (a * c) m).
  rewrite Hq.
  rewrite one_pow.
  ring.
Qed.

Lemma not_conv_abs_eq_1 (Hac : 1 <> a * c) (Hq : Rabs (a * c) = 1)
  (v0 u0 : R) :
  0 < devnorm 0 v0 u0 -> ~ dev_eps v0 u0.
Proof.
  intros Hd0 HC.
  specialize (HC (devnorm 0 v0 u0) Hd0) as [M HM].
  assert (Ht : (M <= 2 * M)%nat) by lia.
  pose proof (HM (2 * M)%nat Ht) as Hlt.
  rewrite (devnorm_even_exact Hac Hq v0 u0 M) in Hlt.
  lra.
Qed.

(* ---------- 6. contraejemplos y maxthm ---------- *)

Lemma devnorm0_one : devnorm 0 (1 + fp1) fp2 = 1.
Proof.
  unfold devnorm.
  change (vt a c kv ku 0 (1 + fp1) fp2) with (1 + fp1).
  change (ut a c kv ku 0 (1 + fp1) fp2) with fp2.
  assert (H1 : 1 + fp1 - fp1 = 1) by ring.
  assert (H2 : fp2 - fp2 = 0) by ring.
  rewrite H1, H2.
  rewrite Rabs_R1, Rabs_R0.
  ring.
Qed.

Lemma abs_gt_1_counter (Hac : 1 <> a * c) (Hgt : 1 < Rabs (a * c)) :
  ~ dev_eps (1 + fp1) fp2.
Proof.
  intro HC.
  assert (Hd0 : 0 < devnorm 0 (1 + fp1) fp2) by (rewrite devnorm0_one; lra).
  specialize (HC 1 Rlt_0_1) as [M HM].
  assert (Hdiv := diverges_when_gt_1 Hac Hgt (1 + fp1) fp2 Hd0 1 M).
  destruct Hdiv as [t [Ht Hbig]].
  pose proof (HM t Ht) as Hlt.
  lra.
Qed.

Lemma abs_eq_1_counter (Hac : 1 <> a * c) (Heq : Rabs (a * c) = 1) :
  ~ dev_eps (1 + fp1) fp2.
Proof.
  intro HC.
  assert (Hd0 : 0 < devnorm 0 (1 + fp1) fp2) by (rewrite devnorm0_one; lra).
  exact (not_conv_abs_eq_1 Hac Heq (1 + fp1) fp2 Hd0 HC).
Qed.

(* uniqueness of the fixed point when ac <> 1 *)
Lemma fp_unique (Hac : 1 <> a * c) (v0 u0 : R) (Hf1 : v0 = a * u0 + kv)
  (Hf2 : u0 = c * v0 + ku) : v0 = fp1 /\ u0 = fp2.
Proof.
  assert (Hac0 : 1 - a * c <> 0) by (apply one_minus_ac_ne_zero; exact Hac).
  split.
  - (* v0 = fp1 *)
    assert (Hcomp : v0 = a * (c * v0 + ku) + kv).
    { rewrite Hf1 at 1. rewrite Hf2 at 1. reflexivity. }
    assert (H : v0 = a * c * v0 + (a * ku + kv)).
    { rewrite Hcomp at 1. ring. }
    assert (Hlin : v0 - a * c * v0 = a * ku + kv).
    {
      rewrite Hcomp at 1.
      ring.
    }
    assert (Hm : v0 * (1 - a * c) = a * ku + kv).
    {
      replace (v0 * (1 - a * c)) with (v0 - a * c * v0) by ring.
      exact Hlin.
    }
    assert (Hdec : (v0 * (1 - a * c)) / (1 - a * c) = v0) by (field; exact Hac0).
    unfold fp1.
    transitivity ((v0 * (1 - a * c)) / (1 - a * c)).
    + symmetry. exact Hdec.
    + exact (f_equal (fun z => z / (1 - a * c)) Hm).
  - (* u0 = fp2 *)
    assert (Hcomp : u0 = c * (a * u0 + kv) + ku).
    { rewrite Hf2 at 1. rewrite Hf1 at 1. reflexivity. }
    assert (Hlin : u0 - c * a * u0 = c * kv + ku).
    {
      rewrite Hcomp at 1.
      ring.
    }
    assert (Hm : u0 * (1 - a * c) = c * kv + ku).
    {
      replace (u0 * (1 - a * c)) with (u0 - c * a * u0) by ring.
      exact Hlin.
    }
    assert (Hdec : (u0 * (1 - a * c)) / (1 - a * c) = u0) by (field; exact Hac0).
    unfold fp2.
    transitivity ((u0 * (1 - a * c)) / (1 - a * c)).
    + symmetry. exact Hdec.
    + exact (f_equal (fun z => z / (1 - a * c)) Hm).
Qed.

Lemma converges_fp_from_dev_eps (Hac : 1 <> a * c) :
  forall v0 u0, dev_eps v0 u0 -> converges_fp v0 u0.
Proof.
  intros v0 u0 Hdev.
  exists fp1, fp2.
  split.
  - apply fp1_rec. exact Hac.
  - split.
    + apply fp2_rec. exact Hac.
    + exact Hdev.
Qed.

Lemma dev_eps_from_converges_fp (Hac : 1 <> a * c) :
  forall v0 u0, converges_fp v0 u0 -> dev_eps v0 u0.
Proof.
  intros v0 u0 [pv [pu [Hf1 [Hf2 Hcv]]]].
  destruct (fp_unique Hac pv pu Hf1 Hf2) as [Hpv Hpu].
  intros eps Heps.
  destruct (Hcv eps Heps) as [M HM].
  exists M.
  intros t Ht.
  unfold devnorm.
  rewrite <- Hpv, <- Hpu.
  exact (HM t Ht).
Qed.

(* Prop 3(ii): convergencia iff |ac| < 1 (el punto fijo es unico si ac <> 1) *)
Theorem prop3_ii_converges_iff (Hac : 1 <> a * c) :
  (forall v0 u0 : R, converges_fp v0 u0) <-> Rabs (a * c) < 1.
Proof.
  split.
  - intro Hall.
    destruct (Rle_lt_dec 1 (Rabs (a * c))) as [Hge | Hlt].
    + destruct (Rle_lt_dec (Rabs (a * c)) 1) as [Hle | Hgt].
      * assert (Heq : Rabs (a * c) = 1) by lra.
        exfalso.
        exact (abs_eq_1_counter Hac Heq
                 (dev_eps_from_converges_fp Hac (1 + fp1) fp2 (Hall (1 + fp1) fp2))).
      * exfalso.
        exact (abs_gt_1_counter Hac Hgt
                 (dev_eps_from_converges_fp Hac (1 + fp1) fp2 (Hall (1 + fp1) fp2))).
    + exact Hlt.
  - intro Hq.
    intros v0 u0.
    apply converges_fp_from_dev_eps; [exact Hac | apply (conv_when_lt_1 Hac Hq)].
Qed.

(* ---------- 7. frente ac = 1: sin punto fijo aislado ---------- *)

Lemma deviation_two_step (pv pu : R) (Hf1 : pv = a * pu + kv)
  (Hf2 : pu = c * pv + ku) (t : nat) (v0 u0 : R) :
  vt a c kv ku (S (S t)) v0 u0 - pv = a * c * (vt a c kv ku t v0 u0 - pv) /\
  ut a c kv ku (S (S t)) v0 u0 - pu = a * c * (ut a c kv ku t v0 u0 - pu).
Proof.
  split.
- rewrite two_step_slope.
     replace (a * ku + kv) with (pv - a * c * pv).
     + ring.
     + assert (Has : pv = a * c * pv + (a * ku + kv)).
       { rewrite Hf2 in Hf1.
         assert (Hr : a * (c * pv + ku) + kv = a * c * pv + (a * ku + kv)) by ring.
         exact (eq_trans Hf1 Hr). }
       nra.
   - rewrite ut_two_step.
     replace (c * kv + ku) with (pu - a * c * pu).
     + ring.
     + assert (Hau : pu = a * c * pu + (c * kv + ku)).
       { rewrite Hf1 in Hf2.
         assert (Hr : c * (a * pu + kv) + ku = a * c * pu + (c * kv + ku)) by ring.
         exact (eq_trans Hf2 Hr). }
       nra.
Qed.

Lemma dev_twostep_ac1 (Hac1 : a * c = 1) (pv pu : R) (Hf1 : pv = a * pu + kv)
  (Hf2 : pu = c * pv + ku) (t : nat) (v0 u0 : R) :
  Rabs (vt a c kv ku (S (S t)) v0 u0 - pv) + Rabs (ut a c kv ku (S (S t)) v0 u0 - pu)
  = Rabs (vt a c kv ku t v0 u0 - pv) + Rabs (ut a c kv ku t v0 u0 - pu).
Proof.
  destruct (deviation_two_step pv pu Hf1 Hf2 t v0 u0) as [Hv Hu].
  rewrite Hv, Hu.
  rewrite Hac1.
  rewrite !Rabs_mult.
  rewrite !Rabs_R1.
  ring.
Qed.

Lemma dev_even_ac1 (Hac1 : a * c = 1) (pv pu : R) (Hf1 : pv = a * pu + kv)
  (Hf2 : pu = c * pv + ku) (m : nat) (v0 u0 : R) :
  Rabs (vt a c kv ku (2 * m) v0 u0 - pv) + Rabs (ut a c kv ku (2 * m) v0 u0 - pu)
  = Rabs (v0 - pv) + Rabs (u0 - pu).
Proof.
  induction m.
  - simpl. reflexivity.
  - replace (2 * S m)%nat with (S (S (2 * m)))%nat by lia.
    rewrite (dev_twostep_ac1 Hac1 pv pu Hf1 Hf2 (2 * m) v0 u0).
    exact IHm.
Qed.

Lemma frontier_fp_implies (Hac1 : a * c = 1) (pv pu : R)
  (Hf1 : pv = a * pu + kv) (Hf2 : pu = c * pv + ku) : a * ku + kv = 0.
Proof.
  assert (Has : pv = a * c * pv + (a * ku + kv)).
  { rewrite Hf2 in Hf1.
    assert (Hr : a * (c * pv + ku) + kv = a * c * pv + (a * ku + kv)) by ring.
    exact (eq_trans Hf1 Hr). }
  rewrite Hac1 in Has.
  pose proof (f_equal (fun z => z - pv) Has) as H'.
  ring_simplify in H'.
  symmetry. exact H'.
Qed.

(* line of fixed points exists iff a*ku + kv = 0 (ac = 1) *)
Lemma frontier_existence_iff (Hac1 : a * c = 1) :
  (exists pv pu : R, pv = a * pu + kv /\ pu = c * pv + ku) <-> a * ku + kv = 0.
Proof.
  split.
  - intros [pv [pu [Hf1 Hf2]]].
    exact (frontier_fp_implies Hac1 pv pu Hf1 Hf2).
  - intro Hz.
    exists 0, ku.
    split.
    + rewrite <- Hz. ring.
    + simpl. ring.
Qed.

(* with ac = 1 and no line of fixed points, nothing converges *)
Lemma no_convergence_on_frontier (Hac1 : a * c = 1) (Hbad : a * ku + kv <> 0) :
  forall v0 u0, ~ converges_fp v0 u0.
Proof.
  intros v0 u0 [pv [pu [Hf1 [Hf2 _]]]].
  exact (Hbad (frontier_fp_implies Hac1 pv pu Hf1 Hf2)).
Qed.

(* with ac = 1, an initial condition off the line never converges *)
Lemma not_converge_from_off_line (Hac1 : a * c = 1) (v0 u0 : R)
  (Hoff : v0 <> a * u0 + kv) : ~ converges_fp v0 u0.
Proof.
  intros [pv [pu [Hf1 [Hf2 Hcv]]]].
  pose (d := Rabs (v0 - pv) + Rabs (u0 - pu)).
  assert (Hnn : 0 <= d) by (unfold d; apply Rplus_le_le_0_compat; apply Rabs_pos; apply Rabs_pos).
  assert (Hd0 : 0 < d).
  {
    destruct (Rlt_le_dec 0 d) as [Hgt | Hle].
    - exact Hgt.
    - exfalso.
      assert (HZ : d = 0) by (apply Rle_antisym; [exact Hle | exact Hnn]).
      unfold d in HZ.
      assert (Hv0 : v0 = pv).
      {
        destruct (Req_dec v0 pv) as [Hh | Hn].
        - exact Hh.
        - exfalso.
          assert (HA : 0 <= Rabs (u0 - pu)) by apply Rabs_pos.
          assert (H1 : Rabs (v0 - pv) = 0).
          {
            apply Rle_antisym.
            - lra.
            - apply Rabs_pos.
          }
          assert (Hnz : v0 - pv <> 0). { intro H. apply Hn. lra. }
          exact (Rabs_no_R0 (v0 - pv) Hnz H1).
      }
      assert (Hu0 : u0 = pu).
      {
        destruct (Req_dec u0 pu) as [Hh | Hn].
        - exact Hh.
        - exfalso.
          assert (HA : 0 <= Rabs (v0 - pv)) by apply Rabs_pos.
          assert (H1 : Rabs (u0 - pu) = 0).
          {
            apply Rle_antisym.
            - lra.
            - apply Rabs_pos.
          }
          assert (Hnz : u0 - pu <> 0). { intro H. apply Hn. lra. }
          exact (Rabs_no_R0 (u0 - pu) Hnz H1).
      }
      apply Hoff.
      rewrite Hv0, Hu0.
      exact Hf1.
  }
  assert (Hhalf : 0 < d / 2).
  { apply Rdiv_lt_0_compat. exact Hd0. assert (H01 : 0 < 2) by (assert (H1 : 0 < 1) by exact Rlt_0_1; lra). exact H01. }
  destruct (Hcv (d / 2) Hhalf) as [M HM].
  assert (Ht : (M <= 2 * M)%nat) by lia.
  pose proof (HM (2 * M)%nat Ht) as Hlt.
  rewrite (dev_even_ac1 Hac1 pv pu Hf1 Hf2 M v0 u0) in Hlt.
  unfold d in Hlt.
  assert (HX0 : 0 <= Rabs (v0 - pv)) by apply Rabs_pos.
  assert (HX1 : 0 <= Rabs (u0 - pu)) by apply Rabs_pos.
  lra.
Qed.

(* ac = 1: not every trajectory converges (regardless of the line) *)
Lemma not_all_converge_on_frontier (Hac1 : a * c = 1) :
  ~ (forall v0 u0 : R, converges_fp v0 u0).
Proof.
  intro Hall.
  destruct (Req_dec (a * ku + kv) 0) as [Hzero | Hnon].
  - (* line exists; start off it *)
    assert (Hoff : kv + 1 <> a * 0 + kv).
    { intro H. assert (Hr : a * 0 + kv = kv) by ring. rewrite Hr in H.
      assert (H01 : 0 < 1) by exact Rlt_0_1. lra. }
    exact (not_converge_from_off_line Hac1 (kv + 1) 0 Hoff (Hall (kv + 1) 0)).
  - exact (no_convergence_on_frontier Hac1 Hnon 0 0 (Hall 0 0)).
Qed.

End Prop3ii.

(* ---------- 8. Corolario 1: la tabla de destinos, como instancia a = 1 ---------- *)
(* El paper marcaba el Corolario 1 como parcial sin nombrar el eslabon abierto: su
   tabla de destinos "es la Proposicion 3(ii) con a = 1", pero ningun archivo hacia
   esa instancia. Se hace aca, y con ella la fila sube a completa.
   - converge desde todo arranque  <->  |gamma| < 1   (gamma <> 1, la frontera aparte);
   - gamma = 0: M^2 = 0, la desviacion se anula en dos pasos exactamente. *)

Section Corolario1Destinos.

Variables gamma kv ku : R.

Theorem cor1_converges_iff (Hg : gamma <> 1) :
  (forall v0 u0 : R, converges_fp 1 gamma kv ku v0 u0) <-> Rabs gamma < 1.
Proof.
  assert (Hac : 1 <> 1 * gamma) by lra.
  pose proof (prop3_ii_converges_iff 1 gamma kv ku Hac) as H.
  replace (1 * gamma) with gamma in H by ring.
  exact H.
Qed.

Theorem cor1_gamma_zero_two_steps (Hg : gamma = 0) (t : nat) (v0 u0 : R) :
  devnorm 1 gamma kv ku (S (S t)) v0 u0 = 0.
Proof.
  assert (Hac : 1 <> 1 * gamma) by lra.
  rewrite (devnorm_two_step 1 gamma kv ku Hac t v0 u0).
  rewrite Hg. replace (1 * 0) with 0 by ring. rewrite Rabs_R0. ring.
Qed.

End Corolario1Destinos.

(* jug: trace – scratch auxiliar *)
