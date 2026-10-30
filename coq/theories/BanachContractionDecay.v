(**********************************************************************)
(* A general-dimension Banach fixed-point theorem, built for K.3's    *)
(* "T strict => la estabilidad rapida closes completely, general R" strengthening      *)
(* (attention_contractive_paper, elsewhere) -- CLOSED IN FULL.        *)
(*                                                                    *)
(* Foundations (Section Norm): nrm := sqrt(nsq), Euclidean norm,      *)
(* general dimension; dotp_le_nrm_mul / nrm_triangle (Cauchy-Schwarz  *)
(* and the triangle inequality, on this project's own no-sqrt         *)
(* cauchy_schwarz from BendixsonGeneralDim.v); nrm_triangle3 (the      *)
(* three-point form used throughout below); nrm_vsub_sym / nrm_vsub_  *)
(* self; abs_coord_le_nrm (a single coordinate is dominated by the     *)
(* full-vector norm -- the bridge from vector to componentwise         *)
(* reasoning used in Step 2).                                          *)
(*                                                                    *)
(* Picard machinery (Section Picard), given a c-contraction b          *)
(* (0<=c<1, nsq(b x - b y)<=c*c*nsq(x-y)) and x0, xseq k := b^k x0:     *)
(*   Step 0 (pre-existing): xseq_step_nsq / nrm_xseq_step -- adjacent   *)
(*     iterates shrink geometrically, rate c per step.                 *)
(*   Step 1: nrm_xseq_dist_S / nrm_xseq_dist_bound / nrm_xseq_dist_any  *)
(*     -- the Cauchy bound between ANY two iterates (not just           *)
(*     adjacent ones), via nrm_triangle3 telescoping + the geometric    *)
(*     partial-sum identity tech3, uniform in the gap.                  *)
(*   Step 2: cauchy_coord + Coq.Reals' own R_complete give a limit       *)
(*     pstar per coordinate (coord_limit/pstar), from Step 1's bound.    *)
(*   Step 3: nsq_xseq_cv_zero / nrm_xseq_cv_zero -- the n+1 coordinate    *)
(*     limits assemble into convergence of the full vector (CV_plus/    *)
(*     CV_mult over the finite sum of squared coordinates).              *)
(*   Step 4: b_nrm_lipschitz (nrm form of the contraction hypothesis)    *)
(*     plus a squeeze argument (nonneg_le_seq_to_zero) give              *)
(*     xseq_limit_is_fixed_point: nsq n (vsub (b pstar) pstar) = 0.       *)
(*   Step 5: banach_fixed_point_unique -- any two fixed points           *)
(*     coincide (nsq = 0), direct from c<1.                              *)
(* Assembled: banach_fixed_point_exists_unique packages existence        *)
(* (pstar) and uniqueness into the single statement Banach's theorem      *)
(* makes -- for general dimension n, matching K.3's abstract c<1          *)
(* hypothesis (not yet specialized to the paper's literal attention       *)
(* threshold constants, which live in AttentionNonExpansivePaperThreshold *)
(* .v / AttentionNonExpansiveGeneralDim.v).                                *)
(*                                                                    *)
(* Derivation, hand-verified plan, and what this closes for la estabilidad rapida:     *)
(* sources/damped-regime-banach-strict-threshold-2026-08-31.md.       *)
(*                                                                    *)
(* Verification: `./coq/check.sh theories/BanachContractionDecay.v`   *)
(**********************************************************************)

Require Import Reals Lra Lia Compare_dec.
Require Import Libertad.BendixsonGeneralDim.
Open Scope R_scope.

Section Norm.

Variable n : nat.

Definition nrm (x : nat -> R) : R := sqrt (nsq n x).

Lemma nrm_nonneg (x : nat -> R) : 0 <= nrm x.
Proof. unfold nrm. apply sqrt_pos. Qed.

Lemma nrm_sqr (x : nat -> R) : nrm x * nrm x = nsq n x.
Proof.
unfold nrm.
apply sqrt_sqrt.
apply nsq_nonneg.
Qed.

Lemma dotp_le_nrm_mul (x y : nat -> R) : dotp n x y <= nrm x * nrm y.
Proof.
assert (Hsq := cauchy_schwarz n x y).
assert (Heq : nrm x * nrm y * (nrm x * nrm y) = nsq n x * nsq n y).
{ transitivity ((nrm x * nrm x) * (nrm y * nrm y)) ; [ring | ].
  rewrite nrm_sqr, nrm_sqr. reflexivity. }
assert (Hprod_nonneg : 0 <= nrm x * nrm y).
{ apply Rmult_le_pos; apply nrm_nonneg. }
assert (Hsq2 : Rsqr (dotp n x y) <= Rsqr (nrm x * nrm y)).
{ unfold Rsqr. rewrite Heq. exact Hsq. }
apply Rsqr_le_abs_0 in Hsq2.
apply Rle_trans with (Rabs (dotp n x y)); [apply Rle_abs |].
rewrite (Rabs_right (nrm x * nrm y) (Rle_ge _ _ Hprod_nonneg)) in Hsq2.
exact Hsq2.
Qed.

Definition vadd (x y : nat -> R) : nat -> R := fun i => x i + y i.

Lemma nsq_vadd (x y : nat -> R) : nsq n (vadd x y) = nsq n x + 2 * dotp n x y + nsq n y.
Proof.
unfold nsq, dotp, vadd.
transitivity (sum_f_R0 (fun i => x i * x i + 2 * (x i * y i) + y i * y i) n).
- apply sum_f_R0_ext. intros i _. ring.
- rewrite <- (sum_f_R0_scal (fun i => x i * y i) 2).
  rewrite <- sum_f_R0_plus, <- sum_f_R0_plus.
  apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma nrm_triangle (x y : nat -> R) : nrm (vadd x y) <= nrm x + nrm y.
Proof.
assert (Hsum_nonneg : 0 <= nrm x + nrm y) by (apply Rplus_le_le_0_compat; apply nrm_nonneg).
unfold nrm at 1.
apply (Rle_trans _ (sqrt (Rsqr (nrm x + nrm y)))).
- apply sqrt_le_1.
  + apply nsq_nonneg.
  + apply Rle_0_sqr.
  + rewrite nsq_vadd. unfold Rsqr.
    assert (Hd := dotp_le_nrm_mul x y).
    assert (Hxx := nrm_sqr x).
    assert (Hyy := nrm_sqr y).
    nra.
- rewrite sqrt_Rsqr; [apply Rle_refl | exact Hsum_nonneg].
Qed.

Definition vsub (x y : nat -> R) : nat -> R := fun i => x i - y i.

Lemma nsq_vsub_split (x y z : nat -> R) :
  nsq n (vsub x z) = nsq n (vadd (vsub x y) (vsub y z)).
Proof.
unfold nsq, dotp, vsub, vadd.
apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma nrm_triangle3 (x y z : nat -> R) :
  nrm (vsub x z) <= nrm (vsub x y) + nrm (vsub y z).
Proof.
assert (Heq : nrm (vsub x z) = nrm (vadd (vsub x y) (vsub y z))).
{ unfold nrm. rewrite (nsq_vsub_split x y z). reflexivity. }
rewrite Heq. apply nrm_triangle.
Qed.

Lemma sum_f_R0_term_le (f : nat -> R) (k : nat) :
  (forall j, (j <= k)%nat -> 0 <= f j) ->
  forall i, (i <= k)%nat -> f i <= sum_f_R0 f k.
Proof.
induction k as [|k IH]; intros Hnn i Hi; simpl.
- assert (Hi0 : i = 0%nat) by lia. subst. apply Rle_refl.
- destruct (Nat.eq_dec i (S k)) as [->|Hne].
  + assert (Hk_nn : 0 <= sum_f_R0 f k) by (apply sum_f_R0_nonneg; intros; apply Hnn; lia).
    lra.
  + assert (Hi' : (i <= k)%nat) by lia.
    assert (HSk_nn : 0 <= f (S k)) by (apply Hnn; lia).
    assert (Hle := IH (fun j Hj => Hnn j (le_S _ _ Hj)) i Hi').
    lra.
Qed.

Lemma abs_coord_le_nrm (x y : nat -> R) (i : nat) (Hi : (i <= n)%nat) :
  Rabs (x i - y i) <= nrm (vsub x y).
Proof.
assert (Hnn : forall j, (j <= n)%nat -> 0 <= (fun i0 => vsub x y i0 * vsub x y i0) j).
{ intros j _. cbv beta. nra. }
assert (Hterm := sum_f_R0_term_le (fun i0 => vsub x y i0 * vsub x y i0) n Hnn i Hi).
cbv beta in Hterm.
assert (Hsqr : Rsqr (vsub x y i) <= Rsqr (nrm (vsub x y))).
{ unfold Rsqr. rewrite (nrm_sqr (vsub x y)). unfold nsq, dotp. exact Hterm. }
apply Rsqr_le_abs_0 in Hsqr.
rewrite (Rabs_right (nrm (vsub x y)) (Rle_ge _ _ (nrm_nonneg (vsub x y)))) in Hsqr.
unfold vsub in Hsqr. exact Hsqr.
Qed.

Lemma nrm_vsub_sym (x y : nat -> R) : nrm (vsub x y) = nrm (vsub y x).
Proof.
unfold nrm. f_equal. unfold nsq, dotp, vsub. apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma nrm_vsub_self (x : nat -> R) : nrm (vsub x x) = 0.
Proof.
unfold nrm.
assert (Hz : nsq n (vsub x x) = 0).
{ unfold nsq, dotp, vsub. transitivity (sum_f_R0 (fun _ : nat => 0) n).
  - apply sum_f_R0_ext. intros i _. ring.
  - apply sum_f_R0_zero_const. }
rewrite Hz. apply sqrt_0.
Qed.

End Norm.

Section Picard.

Variable n : nat.
Variable b : (nat -> R) -> (nat -> R).
Variable c : R.
Hypothesis c0 : 0 <= c.
Hypothesis c1 : c < 1.
Hypothesis Hcontract :
  forall x y, nsq n (vsub (b x) (b y)) <= c * c * nsq n (vsub x y).

Variable x0 : nat -> R.

Fixpoint xseq (k : nat) : nat -> R :=
  match k with
  | O => x0
  | S k' => b (xseq k')
  end.

Lemma xseq_step_nsq (k : nat) :
  nsq n (vsub (xseq (S k)) (xseq k)) <= (c * c) ^ k * nsq n (vsub (xseq 1) (xseq 0)).
Proof.
induction k as [|k IH].
- apply Req_le. simpl. ring.
- assert (Hstep : nsq n (vsub (xseq (S (S k))) (xseq (S k)))
                 <= c * c * nsq n (vsub (xseq (S k)) (xseq k))).
  { exact (Hcontract (xseq (S k)) (xseq k)). }
  assert (Hcc : 0 <= c * c) by (apply Rmult_le_pos; exact c0).
  assert (Hchain : c * c * nsq n (vsub (xseq (S k)) (xseq k))
                  <= c * c * ((c * c) ^ k * nsq n (vsub (xseq 1) (xseq 0)))).
  { apply Rmult_le_compat_l; [exact Hcc | exact IH]. }
  assert (Heq : c * c * ((c * c) ^ k * nsq n (vsub (xseq 1) (xseq 0)))
              = (c * c) ^ (S k) * nsq n (vsub (xseq 1) (xseq 0))).
  { simpl. ring. }
  rewrite Heq in Hchain.
  eapply Rle_trans; [exact Hstep | exact Hchain].
Qed.

Lemma nrm_xseq_step (k : nat) :
  nrm n (vsub (xseq (S k)) (xseq k)) <= c ^ k * nrm n (vsub (xseq 1) (xseq 0)).
Proof.
unfold nrm at 1.
assert (Hb := xseq_step_nsq k).
apply (Rle_trans _ (sqrt ((c * c) ^ k * nsq n (vsub (xseq 1) (xseq 0))))).
- apply sqrt_le_1; [apply nsq_nonneg | | exact Hb].
  apply Rmult_le_pos; [apply pow_le; apply Rmult_le_pos; exact c0 | apply nsq_nonneg].
- assert (Heq : (c * c) ^ k * nsq n (vsub (xseq 1) (xseq 0))
              = (c ^ k * c ^ k) * nsq n (vsub (xseq 1) (xseq 0))).
  { rewrite (Rpow_mult_distr c c k). reflexivity. }
  rewrite Heq.
  rewrite sqrt_mult; [| apply Rmult_le_pos; apply pow_le; exact c0 | apply nsq_nonneg].
  assert (Hck : sqrt (c ^ k * c ^ k) = c ^ k).
  { apply sqrt_square. apply pow_le. exact c0. }
  rewrite Hck.
  unfold nrm. apply Rle_refl.
Qed.

(* ------------------------------------------------------------------ *)
(* Step 1 (plan sec.6): Cauchy bound between non-consecutive Picard    *)
(* terms, uniform in the gap j -- via nrm_triangle3 telescoping plus   *)
(* the geometric partial-sum identity tech3.                          *)
(* ------------------------------------------------------------------ *)

Lemma pow_le_1 (k : nat) : c ^ k <= 1.
Proof.
induction k as [|k IH]; simpl.
- lra.
- assert (Hck_nn : 0 <= c ^ k) by (apply pow_le; exact c0).
  assert (H := Rmult_le_compat c 1 (c ^ k) 1 c0 Hck_nn (Rlt_le _ _ c1) IH).
  rewrite Rmult_1_l in H. exact H.
Qed.

Lemma pow_decr (k m : nat) (Hkm : (k <= m)%nat) : c ^ m <= c ^ k.
Proof.
replace m with (k + (m - k))%nat by lia.
rewrite pow_add.
assert (Hle1 := pow_le_1 (m - k)).
assert (Hck_nn : 0 <= c ^ k) by (apply pow_le; exact c0).
apply Rle_trans with (c ^ k * 1).
- apply Rmult_le_compat_l; [exact Hck_nn | exact Hle1].
- rewrite Rmult_1_r. apply Rle_refl.
Qed.

Lemma nrm_xseq_dist_S (j : nat) : forall k,
  nrm n (vsub (xseq (k + S j)) (xseq k))
  <= c ^ k * sum_f_R0 (fun i => c ^ i) j * nrm n (vsub (xseq 1) (xseq 0)).
Proof.
induction j as [|j IH]; intros k.
- replace (k + 1)%nat with (S k) by lia.
  assert (Hstep := nrm_xseq_step k).
  assert (Hsum0 : sum_f_R0 (fun i => c ^ i) 0 = 1) by (simpl; ring).
  rewrite Hsum0, Rmult_1_r.
  exact Hstep.
- replace (k + S (S j))%nat with (S (k + S j))%nat by lia.
  assert (H3 := nrm_triangle3 n (xseq (S (k + S j))) (xseq (k + S j)) (xseq k)).
  assert (Hstep := nrm_xseq_step (k + S j)).
  assert (HIH := IH k).
  assert (Hsum : sum_f_R0 (fun i => c ^ i) (S j) = sum_f_R0 (fun i => c ^ i) j + c ^ (S j))
    by (simpl; ring).
  assert (Hpow : c ^ (k + S j) = c ^ k * c ^ (S j)) by (apply pow_add).
  assert (Hcomb : c ^ (k + S j) * nrm n (vsub (xseq 1) (xseq 0))
                + c ^ k * sum_f_R0 (fun i => c ^ i) j * nrm n (vsub (xseq 1) (xseq 0))
                = c ^ k * sum_f_R0 (fun i => c ^ i) (S j) * nrm n (vsub (xseq 1) (xseq 0))).
  { rewrite Hpow, Hsum. ring. }
  eapply Rle_trans; [exact H3 |].
  rewrite <- Hcomb.
  apply Rplus_le_compat; [exact Hstep | exact HIH].
Qed.

Lemma sum_f_R0_geom_bound (j : nat) : sum_f_R0 (fun i => c ^ i) j <= 1 / (1 - c).
Proof.
rewrite (tech3 c j (Rlt_not_eq c 1 c1)).
assert (Hc1pos : 0 < 1 - c) by lra.
assert (Hpow_nn : 0 <= c ^ (S j)) by (apply pow_le; exact c0).
unfold Rdiv.
apply Rmult_le_compat_r.
- left. apply Rinv_0_lt_compat. exact Hc1pos.
- lra.
Qed.

Lemma nrm_xseq_dist_bound (k j : nat) :
  nrm n (vsub (xseq (k + j)) (xseq k)) <= c ^ k / (1 - c) * nrm n (vsub (xseq 1) (xseq 0)).
Proof.
destruct j as [|j'].
- replace (k + 0)%nat with k by lia.
  rewrite (nrm_vsub_self n (xseq k)).
  assert (Hck_nn : 0 <= c ^ k) by (apply pow_le; exact c0).
  assert (HD0_nn : 0 <= nrm n (vsub (xseq 1) (xseq 0))) by apply nrm_nonneg.
  assert (Hc1pos : 0 < 1 - c) by lra.
  assert (Hinv_nn : 0 <= / (1 - c)) by (left; apply Rinv_0_lt_compat; exact Hc1pos).
  unfold Rdiv.
  apply Rmult_le_pos; [apply Rmult_le_pos; [exact Hck_nn | exact Hinv_nn] | exact HD0_nn].
- assert (H := nrm_xseq_dist_S j' k).
  assert (Hg := sum_f_R0_geom_bound j').
  assert (Hck_nn : 0 <= c ^ k) by (apply pow_le; exact c0).
  assert (HD0_nn : 0 <= nrm n (vsub (xseq 1) (xseq 0))) by apply nrm_nonneg.
  assert (Hstep2 : c ^ k * sum_f_R0 (fun i => c ^ i) j' * nrm n (vsub (xseq 1) (xseq 0))
                  <= c ^ k * (1 / (1 - c)) * nrm n (vsub (xseq 1) (xseq 0))).
  { apply Rmult_le_compat_r; [exact HD0_nn |].
    apply Rmult_le_compat_l; [exact Hck_nn | exact Hg]. }
  assert (Heq : c ^ k * (1 / (1 - c)) = c ^ k / (1 - c)) by (unfold Rdiv; ring).
  rewrite Heq in Hstep2.
  eapply Rle_trans; [exact H | exact Hstep2].
Qed.

Lemma nrm_xseq_dist_any (p q : nat) :
  nrm n (vsub (xseq p) (xseq q)) <= c ^ (Nat.min p q) / (1 - c) * nrm n (vsub (xseq 1) (xseq 0)).
Proof.
destruct (le_lt_dec p q) as [Hpq|Hpq].
- rewrite (Nat.min_l p q Hpq).
  assert (Hj : q = (p + (q - p))%nat) by lia.
  rewrite Hj.
  rewrite (nrm_vsub_sym n (xseq p) (xseq (p + (q - p)))).
  exact (nrm_xseq_dist_bound p (q - p)).
- assert (Hpq' : (q <= p)%nat) by lia.
  rewrite (Nat.min_r p q Hpq').
  assert (Hj : p = (q + (p - q))%nat) by lia.
  rewrite Hj.
  exact (nrm_xseq_dist_bound q (p - q)).
Qed.

(* ------------------------------------------------------------------ *)
(* Step 2: componentwise Cauchy criterion + Coq.Reals' own            *)
(* completeness of R (R_complete) gives a limit per coordinate.       *)
(* ------------------------------------------------------------------ *)

Lemma cauchy_coord (i : nat) (Hi : (i <= n)%nat) : Cauchy_crit (fun k => xseq k i).
Proof.
unfold Cauchy_crit. intros eps Heps.
assert (Hc1pos : 0 < 1 - c) by lra.
assert (HD0nn : 0 <= nrm n (vsub (xseq 1) (xseq 0))) by apply nrm_nonneg.
assert (HKnn : 0 <= nrm n (vsub (xseq 1) (xseq 0)) / (1 - c)).
{ unfold Rdiv. apply Rmult_le_pos; [exact HD0nn | left; apply Rinv_0_lt_compat; exact Hc1pos]. }
set (K := nrm n (vsub (xseq 1) (xseq 0)) / (1 - c)) in *.
assert (HKp1_pos : 0 < K + 1) by lra.
assert (Hy : 0 < eps / (K + 1)) by (apply Rdiv_lt_0_compat; [exact Heps | exact HKp1_pos]).
assert (Habsc : Rabs c < 1) by (rewrite Rabs_right; [exact c1 | apply Rle_ge; exact c0]).
destruct (pow_lt_1_zero c Habsc (eps / (K + 1)) Hy) as [N HN].
exists N. intros p q Hp Hq.
assert (HminN : (N <= Nat.min p q)%nat) by lia.
assert (Hcmin := HN (Nat.min p q) HminN).
assert (Hcmin_nn : 0 <= c ^ (Nat.min p q)) by (apply pow_le; exact c0).
rewrite (Rabs_right (c ^ Nat.min p q) (Rle_ge _ _ Hcmin_nn)) in Hcmin.
assert (Hbound := nrm_xseq_dist_any p q).
assert (Habs_le := abs_coord_le_nrm n (xseq p) (xseq q) i Hi).
assert (Hle1 : c ^ Nat.min p q * K <= eps / (K + 1) * K).
{ apply Rmult_le_compat_r; [exact HKnn | lra]. }
assert (Hlt2 : eps / (K + 1) * K < eps).
{ apply (Rmult_lt_reg_r (K + 1)); [lra |].
  assert (Heq3 : eps / (K + 1) * K * (K + 1) = eps * K) by (field; lra).
  assert (Heq4 : eps * (K + 1) = eps * K + eps) by ring.
  rewrite Heq3, Heq4. lra. }
assert (Heq2 : c ^ Nat.min p q / (1 - c) * nrm n (vsub (xseq 1) (xseq 0))
             = c ^ Nat.min p q * K) by (unfold K; field; lra).
rewrite Heq2 in Hbound.
unfold Rdist. lra.
Qed.

Definition coord_limit (i : nat) (Hi : (i <= n)%nat) : R :=
  proj1_sig (R_complete (fun k => xseq k i) (cauchy_coord i Hi)).

Definition pstar (i : nat) : R :=
  match le_lt_dec i n with
  | left Hi => coord_limit i Hi
  | right _ => 0
  end.

Lemma pstar_spec (i : nat) (Hi : (i <= n)%nat) :
  Un_cv (fun k => xseq k i) (pstar i).
Proof.
unfold pstar.
destruct (le_lt_dec i n) as [Hi'|Hi'].
- unfold coord_limit.
  exact (proj2_sig (R_complete (fun k => xseq k i) (cauchy_coord i Hi'))).
- lia.
Qed.

(* ------------------------------------------------------------------ *)
(* Step 3: assemble the n+1 coordinate limits into convergence of the *)
(* squared norm nsq n (vsub (xseq k) pstar) -> 0.                     *)
(* ------------------------------------------------------------------ *)

Lemma Un_cv_const (l : R) : Un_cv (fun _ : nat => l) l.
Proof.
unfold Un_cv. intros eps Heps. exists 0%nat. intros k _.
unfold Rdist. replace (l - l) with 0 by ring. rewrite Rabs_R0. exact Heps.
Qed.

Lemma sum_f_R0_cv_zero (f : nat -> nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> Un_cv (fun k => f k i) 0) ->
  Un_cv (fun k => sum_f_R0 (f k) m) 0.
Proof.
induction m as [|m IHm]; intros Hf.
- simpl. exact (Hf 0%nat (le_n 0)).
- assert (Hprev : Un_cv (fun k => sum_f_R0 (f k) m) 0)
    by (apply IHm; intros i Hi; apply Hf; lia).
  assert (Hlast : Un_cv (fun k => f k (S m)) 0) by (apply Hf; lia).
  assert (Hsum := CV_plus _ _ _ _ Hprev Hlast).
  rewrite Rplus_0_l in Hsum.
  exact Hsum.
Qed.

Lemma nsq_xseq_cv_zero : Un_cv (fun k => nsq n (vsub (xseq k) pstar)) 0.
Proof.
unfold nsq, dotp.
assert (H : Un_cv (fun k => sum_f_R0 (fun i => vsub (xseq k) pstar i * vsub (xseq k) pstar i) n) 0).
{ apply sum_f_R0_cv_zero. intros i Hi.
  assert (Hcv := pstar_spec i Hi).
  assert (Hminus := CV_minus _ _ _ _ Hcv (Un_cv_const (pstar i))).
  rewrite Rminus_diag_eq in Hminus; [| reflexivity ].
  assert (Hsq := CV_mult _ _ _ _ Hminus Hminus).
  rewrite Rmult_0_l in Hsq.
  unfold vsub.
  exact Hsq. }
exact H.
Qed.

Lemma nrm_xseq_cv_zero : Un_cv (fun k => nrm n (vsub (xseq k) pstar)) 0.
Proof.
unfold nrm.
assert (Hnn : forall k, 0 <= nsq n (vsub (xseq k) pstar)) by (intros k; apply nsq_nonneg).
assert (Hcv := nsq_xseq_cv_zero).
unfold Un_cv in *. intros eps Heps.
assert (Heps2 : 0 < eps * eps) by nra.
destruct (Hcv (eps * eps) Heps2) as [N HN].
exists N. intros k Hk.
assert (HNk := HN k Hk).
unfold Rdist in *. rewrite Rminus_0_r in *.
rewrite (Rabs_right (sqrt (nsq n (vsub (xseq k) pstar)))); [| apply Rle_ge, sqrt_pos].
rewrite (Rabs_right (nsq n (vsub (xseq k) pstar))) in HNk; [| apply Rle_ge, Hnn].
assert (Hepsnn : 0 <= eps) by (left; exact Heps).
assert (Hlt := sqrt_lt_1 (nsq n (vsub (xseq k) pstar)) (eps * eps) (Hnn k)
                         (Rmult_le_pos eps eps Hepsnn Hepsnn) HNk).
rewrite (sqrt_square eps Hepsnn) in Hlt.
exact Hlt.
Qed.

(* ------------------------------------------------------------------ *)
(* Step 4: b is c-Lipschitz w.r.t. nrm (from Hcontract), so the       *)
(* squeeze nrm(vsub (b pstar) pstar) <= c*nrm(vsub (xseq k) pstar)    *)
(*   + nrm(vsub (xseq (S k)) pstar) -> 0 forces b pstar = pstar (nsq).*)
(* ------------------------------------------------------------------ *)

Lemma b_nrm_lipschitz (x y : nat -> R) :
  nrm n (vsub (b x) (b y)) <= c * nrm n (vsub x y).
Proof.
assert (Hb := Hcontract x y).
unfold nrm at 1.
apply (Rle_trans _ (sqrt (c * c * nsq n (vsub x y)))).
- apply sqrt_le_1; [apply nsq_nonneg | | exact Hb].
  apply Rmult_le_pos; [apply Rmult_le_pos; exact c0 | apply nsq_nonneg].
- rewrite sqrt_mult; [| apply Rmult_le_pos; exact c0 | apply nsq_nonneg].
  assert (Hcc : sqrt (c * c) = c) by (apply sqrt_square; exact c0).
  rewrite Hcc. apply Rle_refl.
Qed.

Lemma nonneg_le_seq_to_zero (E : R) (f : nat -> R) (HEnn : 0 <= E)
  (HE : forall k, E <= f k) (Hf : Un_cv f 0) : E = 0.
Proof.
apply Rle_antisym; [| exact HEnn].
destruct (Rle_or_lt E 0) as [Hle|Hgt]; [exact Hle |].
exfalso.
destruct (Hf E Hgt) as [N HN].
assert (HNN := HN N (le_n N)).
assert (HEN := HE N).
unfold Rdist in HNN. rewrite Rminus_0_r in HNN.
assert (Hle2 := Rle_abs (f N)).
lra.
Qed.

Theorem xseq_limit_is_fixed_point : nsq n (vsub (b pstar) pstar) = 0.
Proof.
assert (HEnn : 0 <= nrm n (vsub (b pstar) pstar)) by apply nrm_nonneg.
assert (HE : forall k, nrm n (vsub (b pstar) pstar)
                       <= c * nrm n (vsub (xseq k) pstar) + nrm n (vsub (xseq (S k)) pstar)).
{ intros k.
  assert (H3 := nrm_triangle3 n (b pstar) (xseq (S k)) pstar).
  assert (Hxseqk : xseq (S k) = b (xseq k)) by (simpl; reflexivity).
  assert (Hlip : nrm n (vsub (b pstar) (xseq (S k))) <= c * nrm n (vsub (xseq k) pstar)).
  { rewrite Hxseqk.
    assert (Hl := b_nrm_lipschitz pstar (xseq k)).
    rewrite (nrm_vsub_sym n pstar (xseq k)) in Hl.
    exact Hl. }
  eapply Rle_trans; [exact H3 |].
  apply Rplus_le_compat_r. exact Hlip. }
assert (Hf : Un_cv (fun k => c * nrm n (vsub (xseq k) pstar) + nrm n (vsub (xseq (S k)) pstar)) 0).
{ assert (H1 : Un_cv (fun k => c * nrm n (vsub (xseq k) pstar)) 0).
  { assert (Hm := CV_mult (fun _ : nat => c) (fun k => nrm n (vsub (xseq k) pstar))
                          c 0 (Un_cv_const c) nrm_xseq_cv_zero).
    rewrite Rmult_0_r in Hm. exact Hm. }
  assert (H2 : Un_cv (fun k => nrm n (vsub (xseq (S k)) pstar)) 0).
  { unfold Un_cv in *. intros eps Heps.
    destruct (nrm_xseq_cv_zero eps Heps) as [N HN].
    exists N. intros k Hk. apply HN. lia. }
  assert (Hsum := CV_plus _ _ _ _ H1 H2).
  rewrite Rplus_0_l in Hsum. exact Hsum. }
assert (HEeq : nrm n (vsub (b pstar) pstar) = 0) by (apply (nonneg_le_seq_to_zero _ _ HEnn HE Hf)).
rewrite <- (nrm_sqr n (vsub (b pstar) pstar)).
rewrite HEeq. ring.
Qed.

(* ------------------------------------------------------------------ *)
(* Step 5: uniqueness of the fixed point, direct from c < 1.          *)
(* ------------------------------------------------------------------ *)

Theorem banach_fixed_point_unique (p q : nat -> R)
  (Hp : nsq n (vsub (b p) p) = 0) (Hq : nsq n (vsub (b q) q) = 0) :
  nsq n (vsub p q) = 0.
Proof.
assert (Hpnrm0 : nrm n (vsub (b p) p) = 0) by (unfold nrm; rewrite Hp; apply sqrt_0).
assert (Hpnrm : nrm n (vsub p (b p)) = 0)
  by (rewrite (nrm_vsub_sym n p (b p)); exact Hpnrm0).
assert (Hqnrm : nrm n (vsub (b q) q) = 0) by (unfold nrm; rewrite Hq; apply sqrt_0).
assert (H3 := nrm_triangle3 n p (b p) q).
assert (H3' : nrm n (vsub (b p) q) <= nrm n (vsub (b p) (b q)) + nrm n (vsub (b q) q))
  by (apply nrm_triangle3).
assert (Hlip := b_nrm_lipschitz p q).
assert (Hpq_nn : 0 <= nrm n (vsub p q)) by apply nrm_nonneg.
assert (Hchain : nrm n (vsub p q) <= c * nrm n (vsub p q)) by lra.
assert (Hzero : nrm n (vsub p q) = 0).
{ destruct (Rle_or_lt (nrm n (vsub p q)) 0) as [Hle|Hgt]; [lra |].
  exfalso.
  assert (Hmul : c * nrm n (vsub p q) < 1 * nrm n (vsub p q))
    by (apply Rmult_lt_compat_r; [exact Hgt | exact c1]).
  rewrite Rmult_1_l in Hmul.
  lra. }
rewrite <- (nrm_sqr n (vsub p q)). rewrite Hzero. ring.
Qed.

(* ------------------------------------------------------------------ *)
(* Assembled: the Picard limit pstar is THE unique fixed point of b   *)
(* on the nsq-seminorm, closing Banach's theorem (existence via       *)
(* completeness + the Picard construction, uniqueness from c<1) for   *)
(* general dimension n -- the piece BanachContractionDecay.v's own    *)
(* header names as not attempted.                                     *)
(* ------------------------------------------------------------------ *)

Theorem banach_fixed_point_exists_unique :
  nsq n (vsub (b pstar) pstar) = 0 /\
  forall q, nsq n (vsub (b q) q) = 0 -> nsq n (vsub q pstar) = 0.
Proof.
split.
- exact xseq_limit_is_fixed_point.
- intros q Hq. apply banach_fixed_point_unique; [exact Hq | exact xseq_limit_is_fixed_point].
Qed.

End Picard.
