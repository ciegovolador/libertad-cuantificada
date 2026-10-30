(**********************************************************************)
(* SatiatedHessianPointwiseBound.v                                     *)
(*                                                                      *)
(* The WASM analogue of `hessian_smooth`/`hessian_qform_le`             *)
(* (`coq/theories_native/OperatorNormAttention.v`, section               *)
(* `HessianSmoothness`) -- the UPPER Rayleigh bound on the satiated-      *)
(* branch Hessian's quadratic form, general dimension and region count,  *)
(* proved directly against `SatiatedGradientMonotone.v`'s own `Susc`      *)
(* apparatus rather than a fresh matrix-Hessian object: `Susc_deriv`'s    *)
(* RHS turns out to BE the Hessian's quadratic form in direction `u`      *)
(* (up to the `1/T^2` factor) already -- `Susc_deriv_nonneg` proved it     *)
(* is >= 0 via a "weighted variance" identity                             *)
(* (`sum w_j*(c_j-s)*c_j = sum w_j*(c_j-s)^2`, `s := Susc`); this file      *)
(* uses the OTHER standard identity for the same quantity                  *)
(* (`= sum w_j*c_j^2 - s^2 <= sum w_j*c_j^2`) plus a per-region Cauchy-      *)
(* Schwarz bound to get the upper side too.                                *)
(*                                                                        *)
(* NEW machinery: `dotv_cauchy_schwarz` (this project's usual division-    *)
(* free construction -- `nsq_zero_dotp_zero`/`shp_quad_in_t_nonneg`, same       *)
(* technique as `BendixsonGeneralDim.v`'s own `cauchy_schwarz`, re-derived  *)
(* locally for `dotv`/`d` to avoid that file's `nat -> nat -> R` matrix     *)
(* convention colliding with this project's `fdg_mv`/`dotv` one).               *)
(*                                                                        *)
(* HONEST SCOPE: still the pointwise bound only (fixed `w`, i.e. fixed      *)
(* point along the segment at a time) -- this is exactly "Pista B step 1"   *)
(* from `sources/observacion11-cocoercividad-desde-hessiano-2026-08-27.md`, *)
(* now done. What remains for `cocoercive_gradient` (the `c<0` branch) is    *)
(* the SEGMENT-INTEGRAL assembly (vector_TFC-style, giving a bound on the    *)
(* full vector `nabla phi(y) - nabla phi(x)`, not just its `u`-component)     *)
(* plus the cross-term (not just Rayleigh) form of this same bound --         *)
(* `coq/theories_native/HessianOperatorMonotone.v`'s `hess_cross_term_le`,    *)
(* ported -- neither attempted here.                                         *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/SatiatedHessianPointwiseBound.v`.            *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.SatiatedGradientMonotone.
Open Scope R_scope.

Section SatiatedHessianPointwiseBound.

Variable nR : nat.
Variable d : nat.
Variable Ccal : nat -> nat -> R.
Variable Wq : nat -> nat -> R.
Variable T : R.
Hypothesis HT : T > 0.
Variable bq RE2 : R.
Hypothesis hq : forall v : nat -> R, dotv d (fdg_mv d Wq v) (fdg_mv d Wq v) <= bq * dotv d v v.
Hypothesis hRE : forall j : nat, dotv d (Ccal j) (Ccal j) <= RE2.
Hypothesis bq0 : 0 <= bq.
Hypothesis RE2_0 : 0 <= RE2.

(* --- division-free Cauchy-Schwarz for [dotv], same construction as    --- *)
(* --- BendixsonGeneralDim.v's [cauchy_schwarz], re-derived locally.     --- *)

Lemma sfr0_nonneg (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f k.
Proof.
  induction k as [|k IH]; intro Hnn; simpl.
  - apply Hnn; lia.
  - apply Rplus_le_le_0_compat; [apply IH; intros; apply Hnn; lia | apply Hnn; lia].
Qed.

Lemma sfr0_nonneg_zero (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 <= f i) -> sum_f_R0 f k = 0 ->
  forall i, (i <= k)%nat -> f i = 0.
Proof.
  induction k as [|k IH]; intros Hnn Hsum i Hi; simpl in Hsum.
  - assert (i = 0)%nat by lia. subst. exact Hsum.
  - assert (Hk_nn : 0 <= sum_f_R0 f k) by (apply sfr0_nonneg; intros; apply Hnn; lia).
    assert (HSk_nn : 0 <= f (S k)) by (apply Hnn; lia).
    assert (Hz1 : sum_f_R0 f k = 0) by lra.
    assert (Hz2 : f (S k) = 0) by lra.
    destruct (Nat.eq_dec i (S k)) as [Heq | Hneq].
    + subst. exact Hz2.
    + apply IH; [intros; apply Hnn; lia | exact Hz1 | lia].
Qed.

Lemma sfr0_sq_nonneg (u : nat -> R) (k : nat) : 0 <= sum_f_R0 (fun i => u i * u i) k.
Proof.
  induction k as [|k IH]; simpl.
  - apply Rle_0_sqr.
  - apply Rplus_le_le_0_compat; [apply IH | apply Rle_0_sqr].
Qed.

Lemma dotv_nonneg (u : nat -> R) : 0 <= dotv d u u.
Proof. unfold dotv. apply sfr0_sq_nonneg. Qed.

Lemma dotv_zero_forces (u v : nat -> R) : dotv d v v = 0 -> dotv d u v = 0.
Proof.
  intro Hv0. unfold dotv.
  assert (Hvi : forall i, (i <= d)%nat -> v i = 0).
  { intros i Hi.
    assert (Hsq : v i * v i = 0).
    { apply (sfr0_nonneg_zero (fun j => v j * v j) d);
        [intros; apply Rle_0_sqr | exact Hv0 | exact Hi]. }
    nra. }
  assert (Hzero : forall k : nat, sum_f_R0 (fun _ : nat => 0) k = 0).
  { induction k as [|k IH]; simpl; [reflexivity | rewrite IH; ring]. }
  rewrite (fdg_sum_f_R0_ext (fun i => u i * v i) (fun _ => 0) d).
  - apply Hzero.
  - intros i Hi. rewrite (Hvi i Hi). ring.
Qed.

Lemma quad_in_t_nonneg_gen (u v : nat -> R) (t : R) (k : nat) :
  0 <= sum_f_R0 (fun i => u i * u i) k - 2 * t * sum_f_R0 (fun i => u i * v i) k
       + t * t * sum_f_R0 (fun i => v i * v i) k.
Proof.
  induction k as [|k IH]; simpl.
  - replace (u 0%nat * u 0%nat - 2 * t * (u 0%nat * v 0%nat) + t * t * (v 0%nat * v 0%nat))
      with ((u 0%nat - t * v 0%nat) * (u 0%nat - t * v 0%nat)) by ring.
    apply Rle_0_sqr.
  - assert (Hsq : 0 <= (u (S k) - t * v (S k)) * (u (S k) - t * v (S k))) by apply Rle_0_sqr.
    replace (sum_f_R0 (fun i => u i * u i) k + u (S k) * u (S k)
             - 2 * t * (sum_f_R0 (fun i => u i * v i) k + u (S k) * v (S k))
             + t * t * (sum_f_R0 (fun i => v i * v i) k + v (S k) * v (S k)))
      with ((sum_f_R0 (fun i => u i * u i) k - 2 * t * sum_f_R0 (fun i => u i * v i) k
             + t * t * sum_f_R0 (fun i => v i * v i) k)
            + (u (S k) - t * v (S k)) * (u (S k) - t * v (S k))) by ring.
    lra.
Qed.

Lemma shp_quad_in_t_nonneg (u v : nat -> R) (t : R) :
  0 <= dotv d u u - 2 * t * dotv d u v + t * t * dotv d v v.
Proof. unfold dotv. apply quad_in_t_nonneg_gen. Qed.

Theorem dotv_cauchy_schwarz (u v : nat -> R) : dotv d u v * dotv d u v <= dotv d u u * dotv d v v.
Proof.
  destruct (Req_dec (dotv d v v) 0) as [Hv0 | Hv0].
  - rewrite (dotv_zero_forces u v Hv0), Hv0. nra.
  - assert (Hvpos : 0 < dotv d v v) by (pose proof (dotv_nonneg v); lra).
    pose proof (shp_quad_in_t_nonneg u v (dotv d u v / dotv d v v)) as H.
    apply (Rmult_le_compat_r (dotv d v v)) in H; [ | lra].
    field_simplify in H; nra.
Qed.

Lemma sum_f_R0_le (f g : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> f i <= g i) -> sum_f_R0 f k <= sum_f_R0 g k.
Proof.
  induction k as [|k IH]; intro Hle; simpl.
  - apply Hle; lia.
  - apply Rplus_le_compat.
    + apply IH. intros i Hi. apply Hle. lia.
    + apply Hle. lia.
Qed.

(* --- the payoff: the pointwise upper Rayleigh bound, matching          --- *)
(* --- `hessian_smooth`'s conclusion, general direction `u`.             --- *)

Theorem Susc_deriv_le (p0 u : nat -> R) (t0 : R) :
  sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                      * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                      * (Ctilde d Ccal Wq p0 u j / T)) nR
  <= bq * RE2 * dotv d u u / (T * T).
Proof.
  assert (Hs : (Susc nR d Ccal Wq T p0 u t0) = sum_f_R0 (fun j => (weightvec nR d Ccal Wq T (alongu p0 u t0) j) * ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j)) nR).
  { exact (Susc_eq_weighted_avg nR d Ccal Wq T p0 u t0). }
  assert (Hw1 : sum_f_R0 (weightvec nR d Ccal Wq T (alongu p0 u t0)) nR = 1) by (apply weightvec_sum1).
  assert (Hdecomp : sum_f_R0 (fun j => (weightvec nR d Ccal Wq T (alongu p0 u t0) j) * (((fun jj => Ctilde d Ccal Wq p0 u jj / T) j) - (Susc nR d Ccal Wq T p0 u t0)) * ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j)) nR
                   = sum_f_R0 (fun j => (weightvec nR d Ccal Wq T (alongu p0 u t0) j) * (((fun jj => Ctilde d Ccal Wq p0 u jj / T) j) * ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j))) nR - (Susc nR d Ccal Wq T p0 u t0) * (Susc nR d Ccal Wq T p0 u t0)).
  { assert (He : sum_f_R0 (fun j => (weightvec nR d Ccal Wq T (alongu p0 u t0) j) * (((fun jj => Ctilde d Ccal Wq p0 u jj / T) j) - (Susc nR d Ccal Wq T p0 u t0)) * ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j)) nR
               = sum_f_R0 (fun j => (weightvec nR d Ccal Wq T (alongu p0 u t0) j) * (((fun jj => Ctilde d Ccal Wq p0 u jj / T) j) * ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j)) - (Susc nR d Ccal Wq T p0 u t0) * ((weightvec nR d Ccal Wq T (alongu p0 u t0) j) * ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j))) nR).
    { apply fdg_sum_f_R0_ext. intros j _. ring. }
    rewrite He.
    rewrite (fdg_sum_f_R0_minus (fun j => (weightvec nR d Ccal Wq T (alongu p0 u t0) j) * (((fun jj => Ctilde d Ccal Wq p0 u jj / T) j) * ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j))) (fun j => (Susc nR d Ccal Wq T p0 u t0) * ((weightvec nR d Ccal Wq T (alongu p0 u t0) j) * ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j))) nR).
    f_equal.
    rewrite (fdg_sum_f_R0_scal (fun j => (weightvec nR d Ccal Wq T (alongu p0 u t0) j) * ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j)) (Susc nR d Ccal Wq T p0 u t0) nR).
    rewrite <- Hs. reflexivity. }
  rewrite Hdecomp.
  assert (Hs2 : 0 <= (Susc nR d Ccal Wq T p0 u t0) * (Susc nR d Ccal Wq T p0 u t0)) by (apply Rle_0_sqr).
  assert (Hstep1 : sum_f_R0 (fun j => (weightvec nR d Ccal Wq T (alongu p0 u t0) j) * (((fun jj => Ctilde d Ccal Wq p0 u jj / T) j) * ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j))) nR - (Susc nR d Ccal Wq T p0 u t0) * (Susc nR d Ccal Wq T p0 u t0)
                 <= sum_f_R0 (fun j => (weightvec nR d Ccal Wq T (alongu p0 u t0) j) * (((fun jj => Ctilde d Ccal Wq p0 u jj / T) j) * ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j))) nR) by lra.
  apply (Rle_trans _ (sum_f_R0 (fun j => (weightvec nR d Ccal Wq T (alongu p0 u t0) j) * (((fun jj => Ctilde d Ccal Wq p0 u jj / T) j) * ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j))) nR) _ Hstep1).
  assert (Hcj2 : forall j, (j <= nR)%nat -> ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j) * ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j) <= bq * RE2 * dotv d u u / (T * T)).
  { intros j Hj.
    change ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j) with (Ctilde d Ccal Wq p0 u j / T).
    unfold Ctilde.
    assert (HCS := dotv_cauchy_schwarz (fdg_mv d Wq u) (Ccal j)).
    assert (Hmv : dotv d (fdg_mv d Wq u) (fdg_mv d Wq u) <= bq * dotv d u u) by (apply hq).
    assert (Hj0 : dotv d (Ccal j) (Ccal j) <= RE2) by (apply hRE).
    assert (Hu0 : 0 <= dotv d u u) by (apply dotv_nonneg).
    assert (Hmv0 : 0 <= dotv d (fdg_mv d Wq u) (fdg_mv d Wq u)) by (apply dotv_nonneg).
    assert (Hprod : dotv d (fdg_mv d Wq u) (Ccal j) * dotv d (fdg_mv d Wq u) (Ccal j)
                   <= bq * dotv d u u * RE2).
    { apply (Rle_trans _ (dotv d (fdg_mv d Wq u) (fdg_mv d Wq u) * dotv d (Ccal j) (Ccal j)) _ HCS).
      apply (Rle_trans _ (bq * dotv d u u * dotv d (Ccal j) (Ccal j)) _).
      - apply Rmult_le_compat_r; [apply dotv_nonneg | exact Hmv].
      - apply Rmult_le_compat_l; [apply Rmult_le_pos; [exact bq0 | exact Hu0] | exact Hj0]. }
    assert (HTT : 0 < T * T) by nra.
    unfold Rdiv.
    replace (dotv d (fdg_mv d Wq u) (Ccal j) * / T * (dotv d (fdg_mv d Wq u) (Ccal j) * / T))
      with (dotv d (fdg_mv d Wq u) (Ccal j) * dotv d (fdg_mv d Wq u) (Ccal j) * (/ T * / T)) by ring.
    replace (bq * RE2 * dotv d u u * / (T * T))
      with (bq * dotv d u u * RE2 * (/ T * / T))
      by (rewrite Rinv_mult; ring).
    apply Rmult_le_compat_r; [ | exact Hprod].
    assert (Hinv : 0 <= / T) by (apply Rlt_le, Rinv_0_lt_compat; exact HT).
    apply Rmult_le_pos; exact Hinv. }
  assert (Hbound : sum_f_R0 (fun j => (weightvec nR d Ccal Wq T (alongu p0 u t0) j) * (((fun jj => Ctilde d Ccal Wq p0 u jj / T) j) * ((fun jj => Ctilde d Ccal Wq p0 u jj / T) j))) nR
                  <= sum_f_R0 (fun j => (weightvec nR d Ccal Wq T (alongu p0 u t0) j) * (bq * RE2 * dotv d u u / (T * T))) nR).
  { apply sum_f_R0_le. intros j Hj.
    apply Rmult_le_compat_l; [ | apply Hcj2; exact Hj].
    apply Rlt_le, weightvec_pos. }
  apply (Rle_trans _ (sum_f_R0 (fun j => (weightvec nR d Ccal Wq T (alongu p0 u t0) j) * (bq * RE2 * dotv d u u / (T * T))) nR) _ Hbound).
  rewrite (fdg_sum_f_R0_ext (fun j => (weightvec nR d Ccal Wq T (alongu p0 u t0) j) * (bq * RE2 * dotv d u u / (T * T)))
                         (fun j => (bq * RE2 * dotv d u u / (T * T)) * (weightvec nR d Ccal Wq T (alongu p0 u t0) j)) nR)
    by (intros j0 _; ring).
  rewrite (fdg_sum_f_R0_scal (weightvec nR d Ccal Wq T (alongu p0 u t0)) (bq * RE2 * dotv d u u / (T * T)) nR).
  rewrite Hw1. lra.
Qed.

End SatiatedHessianPointwiseBound.
