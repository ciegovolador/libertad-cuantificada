(**********************************************************************)
(* SoftmaxAttentionNonExpansive.v  (2026-10-25)                       *)
(*                                                                    *)
(* Apendice K.3 without the Jacobian hypothesis.  Definicion 1-2:     *)
(* regions e_j, keys C_j = Wk e_j, values V_j = Wv e_j, query Wq p,   *)
(* softmax weights, behaviour b(p) = sum_j w_j V_j.  Three pieces     *)
(* that already existed are composed here:                            *)
(*   fluctuation_dissipation_general_direction: the derivative of b   *)
(*     along any direction, from the softmax itself;                  *)
(*   attention_nonexpansive_paper: the paper's literal threshold      *)
(*     T >= ||Wq|| ||Wk|| ||Wv|| R_E^2 bounds (1/T) Cov_w(V,C) Wq;    *)
(*   nonexpansive_from_jacobian_bound / contractive_from_jacobian_    *)
(*     bound: a Jacobian bound along every segment bounds the map.    *)
(* What this file proves to connect them:                             *)
(*   k3_jacobian_identity: the fluctuation-dissipation derivative IS  *)
(*     Gamma(p) u with Gamma = (1/T) Cov_w(V,C) Wq (uses sum w = 1);  *)
(*   k3_chain: the chain rule along the segment (shift to t0);        *)
(*   k3_cont: continuity of Gamma's entries along the segment (the    *)
(*     weights are differentiable along every line).                  *)
(* Results:                                                           *)
(*   k3_softmax_nonexpansive: |b(v2) - b(v1)| <= |v2 - v1|;           *)
(*   k3_softmax_contractive, k3_contraction_factor_lt_1: with         *)
(*     K = bv RE2 bk RE2 bq, |b(v2) - b(v1)|^2 <= (K/T^2)|v2 - v1|^2, *)
(*     and K/T^2 < 1 below the strict threshold;                      *)
(*   k3_strict_regime_fixed_point: there b has a unique fixed point   *)
(*     (Banach, BanachContractionDecay.v).                            *)
(*                                                                    *)
(* Nothing admitted, no axioms of its own.                            *)
(**********************************************************************)

Require Import Reals Lra Lia FunctionalExtensionality.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.PerturbationMeasurementSegmentTFC.
Require Import Libertad.JacobianSegmentIntegralBound.
Require Import Libertad.AttentionNonExpansiveGeneralDim.
Require Import Libertad.AttentionNonExpansivePaperThreshold.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.BanachContractionDecay.
Open Scope R_scope.

Section SoftmaxNonExpansive.

(* Definicion 1-2: regions e_0..e_m in R^(d+1), keys C_j = Wk e_j, values V_j = Wv e_j,
   query N = Wq p, weights softmax(<Wq p, C_j>/T), behaviour b(p) = sum_j w_j V_j *)
Variables d m : nat.
Variable e : nat -> nat -> R.
Variables Wq Wk Wv : nat -> nat -> R.
Variable T : R.
Hypothesis HT : T > 0.

Definition k3_C (j : nat) : nat -> R := mv d Wk (e j).
Definition k3_V (j : nat) : nat -> R := mv d Wv (e j).
Definition k3_w (p : nat -> R) (j : nat) : R := weightvec m d k3_C Wq T p j.
Definition k3_b (k : nat) (p : nat -> R) : R := behaviorvec m d k3_C k3_V Wq T p k.

(* the Jacobian of b, in the form the threshold theorem bounds *)
Definition k3_Gamma (p : nat -> R) : nat -> nat -> R :=
  mscale (/ T) (mmul d (covmat m (k3_w p) (vC d m (k3_w p) e Wv) (cC d m (k3_w p) e Wk)) Wq).

Lemma k3_w_pos (p : nat -> R) (j : nat) : 0 < k3_w p j.
Proof.
  unfold k3_w, weightvec. pose proof (expwvec_pos d k3_C Wq T p j). pose proof (Zpartvec_pos m d k3_C Wq T p).
  unfold Rdiv. apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra].
Qed.

Lemma k3_w_sum (p : nat -> R) : sum_f_R0 (k3_w p) m = 1.
Proof.
  pose proof (Zpartvec_pos m d k3_C Wq T p) as HZ.
  unfold k3_w, weightvec.
  rewrite (sum_f_R0_ext _ (fun j => / Zpartvec m d k3_C Wq T p * expwvec d k3_C Wq T p j))
    by (intros; unfold Rdiv; ring).
  rewrite sum_f_R0_scal.
  change (sum_f_R0 (expwvec d k3_C Wq T p) m) with (Zpartvec m d k3_C Wq T p).
  apply Rinv_l. lra.
Qed.

Lemma k3_scal_r (f : nat -> R) (c : R) (n : nat) : sum_f_R0 (fun i => f i * c) n = sum_f_R0 f n * c.
Proof. rewrite (sum_f_R0_ext _ (fun i => c * f i)) by (intros; ring). rewrite sum_f_R0_scal. ring. Qed.

(* the algebra: the directional derivative of fluctuation-dissipation is Gamma applied to u *)
Lemma k3_jacobian_identity (p u : nat -> R) (k : nat) :
  sum_f_R0 (fun l => u l * k3_Gamma p k l) d =
  (sum_f_R0 (fun i => k3_w p i * k3_V i k * Ctilde d k3_C Wq p u i) m
   - k3_b k p * sum_f_R0 (fun j => k3_w p j * Ctilde d k3_C Wq p u j) m) / T.
Proof.
  set (w := k3_w p).
  set (q := fdg_mv d Wq u).
  set (Vb := sum_f_R0 (fun j => w j * k3_V j k) m).
  set (ct := fun j => Ctilde d k3_C Wq p u j).
  set (cb := sum_f_R0 (fun j => w j * ct j) m).
  assert (Hw1 : sum_f_R0 w m = 1) by apply k3_w_sum.
  set (cov := fun a => covmat m w (vC d m w e Wv) (cC d m w e Wk) k a).
  (* 1: sum_l u_l Gamma_kl = /T sum_a cov_a q_a *)
  assert (S1 : sum_f_R0 (fun l => u l * k3_Gamma p k l) d = / T * sum_f_R0 (fun a => cov a * q a) d).
  { unfold k3_Gamma, mscale, mmul. fold w.
    transitivity (/ T * sum_f_R0 (fun l => sum_f_R0 (fun a => cov a * Wq a l * u l) d) d).
    - rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros l _.
      rewrite (k3_scal_r (fun a => cov a * Wq a l) (u l) d). unfold cov. ring.
    - f_equal.
      pose proof (sum_f_R0_swap (fun l a => cov a * Wq a l * u l) d d) as Hs. cbv beta in Hs. rewrite Hs.
      apply sum_f_R0_ext. intros a _. unfold q, fdg_mv.
      rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros l _. ring. }
  (* 2: cov_a = sum_j w_j vC_jk cC_ja, swap with a *)
  assert (S2 : sum_f_R0 (fun a => cov a * q a) d =
               sum_f_R0 (fun j => w j * (k3_V j k - Vb) * sum_f_R0 (fun a => (k3_C j a - sum_f_R0 (fun i => w i * k3_C i a) m) * q a) d) m).
  { transitivity (sum_f_R0 (fun a => sum_f_R0 (fun j => w j * (k3_V j k - Vb) * ((k3_C j a - sum_f_R0 (fun i => w i * k3_C i a) m) * q a)) m) d).
    - apply sum_f_R0_ext. intros a _. unfold cov, covmat.
      rewrite <- (k3_scal_r _ (q a) m). apply sum_f_R0_ext. intros j _.
      unfold vC, cC, vsub2, Vbar, Cbar, vmean, Vv, Cc. unfold Vb, k3_V, k3_C. ring.
    - pose proof (sum_f_R0_swap (fun a j => w j * (k3_V j k - Vb) * ((k3_C j a - sum_f_R0 (fun i => w i * k3_C i a) m) * q a)) d m) as Hs.
      cbv beta in Hs. rewrite Hs. apply sum_f_R0_ext. intros j _. rewrite <- sum_f_R0_scal. reflexivity. }
  (* 3: the inner sum is ct_j - cb *)
  assert (S3 : forall j, sum_f_R0 (fun a => (k3_C j a - sum_f_R0 (fun i => w i * k3_C i a) m) * q a) d = ct j - cb).
  { intro j.
    rewrite (sum_f_R0_ext _ (fun a => q a * k3_C j a - sum_f_R0 (fun i => w i * k3_C i a) m * q a)) by (intros; ring).
    rewrite sum_f_R0_minus. f_equal.
    transitivity (sum_f_R0 (fun a => sum_f_R0 (fun i => w i * (q a * k3_C i a)) m) d).
    - apply sum_f_R0_ext. intros a _. rewrite <- k3_scal_r. apply sum_f_R0_ext. intros i _. ring.
    - pose proof (sum_f_R0_swap (fun a i => w i * (q a * k3_C i a)) d m) as Hs. cbv beta in Hs. rewrite Hs.
      unfold cb. apply sum_f_R0_ext. intros i _. rewrite sum_f_R0_scal. reflexivity. }
  rewrite S1, S2.
  rewrite (sum_f_R0_ext _ (fun j => w j * k3_V j k * ct j - cb * (w j * k3_V j k) - Vb * (w j * ct j) + Vb * cb * w j))
    by (intros j _; rewrite S3; ring).
  rewrite sum_f_R0_plus, sum_f_R0_minus, sum_f_R0_minus, !sum_f_R0_scal, Hw1.
  fold Vb cb. unfold Rdiv. unfold k3_b, behaviorvec. fold w.
  change (sum_f_R0 (fun i => weightvec m d k3_C Wq T p i * k3_V i k) m) with Vb.
  ring.
Qed.

(* the chain rule along the segment: shift to t0 and use fluctuation-dissipation at seg t0 *)
Lemma k3_chain (v1 v2 : nat -> R) (k : nat) (t0 : R) :
  derivable_pt_lim (g k3_b v1 v2 k) t0 (Dg d k3_Gamma v1 v2 k t0).
Proof.
  set (p0 := seg v1 v2 t0). set (u := fun i => v2 i - v1 i).
  pose proof (fluctuation_dissipation_general_direction m d k3_C k3_V Wq T HT p0 u k) as FD.
  set (DFD := (sum_f_R0 (fun i => weightvec m d k3_C Wq T p0 i * k3_V i k * Ctilde d k3_C Wq p0 u i) m -
               behaviorvec m d k3_C k3_V Wq T p0 k * sum_f_R0 (fun j => weightvec m d k3_C Wq T p0 j * Ctilde d k3_C Wq p0 u j) m) / T) in FD.
  assert (Hshift : (fun t => k3_b k (seg v1 v2 t)) =
                   (fun t => behaviorvec m d k3_C k3_V Wq T (alongu p0 u (t - t0)) k)).
  { apply functional_extensionality. intro t. unfold k3_b. f_equal.
    apply functional_extensionality. intro i. unfold seg, alongu, p0, u, seg. ring. }
  assert (Hl : derivable_pt_lim (fun t => t - t0) t0 1).
  { pose proof (derivable_pt_lim_minus (fun t => t) (fun _ => t0) t0 1 0 (derivable_pt_lim_id t0) (derivable_pt_lim_const t0 t0)) as H.
    unfold minus_fct in H. replace (1 - 0) with 1 in H by ring. exact H. }
  assert (FD0 : derivable_pt_lim (fun s => behaviorvec m d k3_C k3_V Wq T (alongu p0 u s) k) (t0 - t0) DFD).
  { replace (t0 - t0) with 0 by ring. exact FD. }
  pose proof (derivable_pt_lim_comp (fun t => t - t0) (fun s => behaviorvec m d k3_C k3_V Wq T (alongu p0 u s) k) t0 1 DFD Hl FD0) as C.
  unfold comp in C.
  assert (HD : Dg d k3_Gamma v1 v2 k t0 = DFD * 1).
  { unfold Dg. fold p0. change (fun l => (v2 l - v1 l) * k3_Gamma p0 k l) with (fun l => u l * k3_Gamma p0 k l).
    rewrite k3_jacobian_identity. unfold DFD, k3_w, k3_b. ring. }
  change (g k3_b v1 v2 k) with (fun t => k3_b k (seg v1 v2 t)).
  rewrite Hshift, HD. exact C.
Qed.

(* continuity of the Jacobian's entries along the segment *)
Lemma k3_csum (f : nat -> R -> R) (n : nat) (t : R) :
  (forall j, (j <= n)%nat -> continuity_pt (f j) t) -> continuity_pt (fun s => sum_f_R0 (fun j => f j s) n) t.
Proof.
  induction n as [| n IH]; intro H; simpl.
  - apply H. lia.
  - apply (continuity_pt_plus (fun s => sum_f_R0 (fun j => f j s) n) (f (S n))); [apply IH; intros; apply H; lia | apply H; lia].
Qed.

Lemma k3_cmult (f h : R -> R) (t : R) : continuity_pt f t -> continuity_pt h t -> continuity_pt (fun s => f s * h s) t.
Proof. intros Hf Hh. exact (continuity_pt_mult f h t Hf Hh). Qed.

Lemma k3_cminus (f h : R -> R) (t : R) : continuity_pt f t -> continuity_pt h t -> continuity_pt (fun s => f s - h s) t.
Proof. intros Hf Hh. exact (continuity_pt_minus f h t Hf Hh). Qed.

Lemma k3_cconst (c t : R) : continuity_pt (fun _ => c) t.
Proof. apply continuity_pt_const. intros x y. reflexivity. Qed.

Lemma k3_cw (v1 v2 : nat -> R) (j : nat) (t : R) : continuity_pt (fun s => k3_w (seg v1 v2 s) j) t.
Proof.
  set (u := fun i => v2 i - v1 i).
  pose proof (weight_along_deriv m d k3_C Wq T HT v1 u j t) as Hd.
  replace (fun s => k3_w (seg v1 v2 s) j) with (fun s => weightvec m d k3_C Wq T (alongu v1 u s) j).
  - apply derivable_continuous_pt. exists (weightvec m d k3_C Wq T (alongu v1 u t) j *
        (Ctilde d k3_C Wq v1 u j / T - Susc m d k3_C Wq T v1 u t)). exact Hd.
  - apply functional_extensionality. intro s. unfold k3_w.
    f_equal; apply functional_extensionality; intro i; unfold seg, alongu, u; ring.
Qed.

Lemma k3_cont (v1 v2 : nat -> R) (k l : nat) (t : R) :
  continuity_pt (fun s => k3_Gamma (seg v1 v2 s) k l) t.
Proof.
  set (W := fun j s => k3_w (seg v1 v2 s) j).
  assert (HW : forall j, continuity_pt (W j) t) by (intro j; apply k3_cw).
  assert (HVb : continuity_pt (fun s => sum_f_R0 (fun i => W i s * k3_V i k) m) t).
  { apply (k3_csum (fun i s => W i s * k3_V i k)). intros i _. apply k3_cmult; [apply HW | apply k3_cconst]. }
  assert (HCb : forall a, continuity_pt (fun s => sum_f_R0 (fun i => W i s * k3_C i a) m) t).
  { intro a. apply (k3_csum (fun i s => W i s * k3_C i a)). intros i _. apply k3_cmult; [apply HW | apply k3_cconst]. }
  assert (Hcov : forall a, continuity_pt (fun s => sum_f_R0 (fun j =>
            W j s * (k3_V j k - sum_f_R0 (fun i => W i s * k3_V i k) m) * (k3_C j a - sum_f_R0 (fun i => W i s * k3_C i a) m)) m) t).
  { intro a. apply (k3_csum (fun j s => W j s * (k3_V j k - sum_f_R0 (fun i => W i s * k3_V i k) m) * (k3_C j a - sum_f_R0 (fun i => W i s * k3_C i a) m))).
    intros j _. apply k3_cmult; [apply k3_cmult; [apply HW |] |].
    - apply (k3_cminus (fun _ => k3_V j k) (fun s => sum_f_R0 (fun i => W i s * k3_V i k) m)); [apply k3_cconst | exact HVb].
    - apply (k3_cminus (fun _ => k3_C j a) (fun s => sum_f_R0 (fun i => W i s * k3_C i a) m)); [apply k3_cconst | apply HCb]. }
  replace (fun s => k3_Gamma (seg v1 v2 s) k l) with
    (fun s => / T * sum_f_R0 (fun a => sum_f_R0 (fun j =>
       W j s * (k3_V j k - sum_f_R0 (fun i => W i s * k3_V i k) m) * (k3_C j a - sum_f_R0 (fun i => W i s * k3_C i a) m)) m * Wq a l) d).
  - apply (k3_cmult (fun _ => / T)); [apply k3_cconst |].
    apply (k3_csum (fun a s => sum_f_R0 (fun j =>
       W j s * (k3_V j k - sum_f_R0 (fun i => W i s * k3_V i k) m) * (k3_C j a - sum_f_R0 (fun i => W i s * k3_C i a) m)) m * Wq a l)).
    intros a _. apply (k3_cmult _ (fun _ => Wq a l)); [apply Hcov | apply k3_cconst].
  - apply functional_extensionality. intro s.
    unfold k3_Gamma, mscale, mmul, covmat, vC, cC, vsub2, Vbar, Cbar, vmean, Vv, Cc, W, k3_V, k3_C. reflexivity.
Qed.

(* the result: under the paper's threshold, the softmax behaviour field is non-expansive *)
Variables bq bk bv RE2 : R.
Hypothesis hq : opnorm2_le d Wq bq.
Hypothesis hk : opnorm2_le d Wk bk.
Hypothesis hv : opnorm2_le d Wv bv.
Hypothesis bq0 : 0 <= bq.
Hypothesis bk0 : 0 <= bk.
Hypothesis bv0 : 0 <= bv.
Hypothesis hRE : forall j, (j <= m)%nat -> nsq d (e j) <= RE2.
Hypothesis Hthreshold : bv * RE2 * (bk * RE2) * bq <= T * T.

Lemma k3_bound (p : nat -> R) : opnorm2_le d (k3_Gamma p) 1.
Proof.
  unfold k3_Gamma.
  assert (w0 : forall j, (j <= m)%nat -> 0 <= k3_w p j) by (intros j _; left; apply k3_w_pos).
  assert (HT0 : 0 < T) by lra.
  exact (attention_nonexpansive_paper d m (k3_w p) e w0 (k3_w_sum p) Wq Wk Wv bq bk bv RE2
           hq hk hv bq0 bk0 bv0 hRE T HT0 Hthreshold).
Qed.

Theorem k3_softmax_nonexpansive (v1 v2 : nat -> R) :
  nsq d (jsb_vsub (fun k => k3_b k v2) (fun k => k3_b k v1)) <= nsq d (jsb_vsub v2 v1).
Proof.
  apply (nonexpansive_from_jacobian_bound d k3_b k3_Gamma v1 v2).
  - intros k t _. apply k3_chain.
  - intros k l t _. apply k3_cont.
  - intros t _. apply k3_bound.
Qed.

(* the sharper bound: ||Gamma||^2 <= K / T^2 with K = bv RE2 bk RE2 bq, so below the strict
   threshold K < T^2 the field is a contraction *)
Lemma k3_bound_sharp (p : nat -> R) :
  opnorm2_le d (k3_Gamma p) (/ T * / T * (bv * RE2 * (bk * RE2) * bq)).
Proof.
  unfold k3_Gamma.
  assert (w0 : forall j, (j <= m)%nat -> 0 <= k3_w p j) by (intros j _; left; apply k3_w_pos).
  set (w := k3_w p).
  pose proof (opnorm2_le_mul d (covmat m w (vC d m w e Wv) (cC d m w e Wk)) Wq
                (varv d m w (vC d m w e Wv) * varc d m w (cC d m w e Wk)) bq
                (Rmult_le_pos _ _ (varv_ge0 d m w _ w0) (varc_ge0 d m w _ w0))
                (opnorm2_le_cov d m w _ _ w0) hq) as h1.
  pose proof (opnorm2_le_scale d _ _ (/ T) h1) as h2.
  apply (opnorm2_le_weaken d _ (/ T * / T * (varv d m w (vC d m w e Wv) * varc d m w (cC d m w e Wk) * bq))); [| exact h2].
  pose proof (varv_varc_bound d m w e w0 (k3_w_sum p) Wk Wv bq bk bv RE2 hk hv bq0 bk0 bv0 hRE) as hv2.
  assert (HiT : 0 < / T * / T) by (assert (0 < / T) by (apply Rinv_0_lt_compat; lra); nra).
  apply Rmult_le_compat_l; lra.
Qed.

Theorem k3_softmax_contractive (v1 v2 : nat -> R) :
  nsq d (jsb_vsub (fun k => k3_b k v2) (fun k => k3_b k v1)) <=
  (/ T * / T * (bv * RE2 * (bk * RE2) * bq)) * nsq d (jsb_vsub v2 v1).
Proof.
  apply (contractive_from_jacobian_bound d k3_b k3_Gamma v1 v2).
  - assert (0 < / T) by (apply Rinv_0_lt_compat; lra).
    assert (0 <= bv * RE2 * (bk * RE2) * bq).
    { pose proof (hRE 0%nat (Nat.le_0_l m)) as H0. pose proof (nsq_nonneg d (e 0%nat)) as Hn.
      assert (0 <= RE2) by lra.
      repeat apply Rmult_le_pos; lra. }
    assert (0 <= / T * / T) by nra. apply Rmult_le_pos; lra.
  - intros k t _. apply k3_chain.
  - intros k l t _. apply k3_cont.
  - intros t _. apply k3_bound_sharp.
Qed.

(* below the strict threshold the contraction factor is < 1 *)
Corollary k3_contraction_factor_lt_1 :
  bv * RE2 * (bk * RE2) * bq < T * T -> / T * / T * (bv * RE2 * (bk * RE2) * bq) < 1.
Proof.
  intro H. assert (HT2 : 0 < T * T) by nra.
  replace (/ T * / T * (bv * RE2 * (bk * RE2) * bq)) with ((bv * RE2 * (bk * RE2) * bq) / (T * T)) by (field; lra).
  apply (Rmult_lt_reg_r (T * T)); [exact HT2 |]. unfold Rdiv. rewrite Rmult_assoc, Rinv_l by lra. lra.
Qed.

(* the strict regime, end to end: below K < T^2 the softmax field has a unique fixed point
   (Banach, BanachContractionDecay.v, fed with k3_softmax_contractive) *)
Theorem k3_strict_regime_fixed_point :
  bv * RE2 * (bk * RE2) * bq < T * T ->
  exists p, nsq d (vsub (fun k => k3_b k p) p) = 0 /\
    forall q, nsq d (vsub (fun k => k3_b k q) q) = 0 -> nsq d (vsub q p) = 0.
Proof.
  intro Hs.
  set (K' := / T * / T * (bv * RE2 * (bk * RE2) * bq)).
  assert (HK1 : K' < 1) by (apply k3_contraction_factor_lt_1; exact Hs).
  assert (HK0 : 0 <= K').
  { unfold K'. assert (0 < / T) by (apply Rinv_0_lt_compat; lra).
    pose proof (hRE 0%nat (Nat.le_0_l m)) as H0. pose proof (nsq_nonneg d (e 0%nat)) as Hn.
    assert (0 <= RE2) by lra. assert (0 <= bv * RE2 * (bk * RE2) * bq) by (repeat apply Rmult_le_pos; lra).
    assert (0 <= / T * / T) by nra. apply Rmult_le_pos; lra. }
  set (c := sqrt K').
  assert (Hcc : c * c = K') by (apply sqrt_sqrt; exact HK0).
  assert (c0 : 0 <= c) by apply sqrt_pos.
  assert (c1 : c < 1) by nra.
  set (bb := fun p (k : nat) => k3_b k p).
  assert (Hcontract : forall x y, nsq d (vsub (bb x) (bb y)) <= c * c * nsq d (vsub x y)).
  { intros x y. rewrite Hcc. exact (k3_softmax_contractive y x). }
  exists (pstar d bb c c0 c1 Hcontract (fun _ => 0)).
  exact (banach_fixed_point_exists_unique d bb c c0 c1 Hcontract (fun _ => 0)).
Qed.

End SoftmaxNonExpansive.
