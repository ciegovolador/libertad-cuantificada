(**********************************************************************)
(* SatiatedCocoercivity.v                                              *)
(*                                                                      *)
(* Attacks `cocoercive_gradient` (Observacion 11's `c<0` branch, the     *)
(* one that gives global CONVERGENCE, not just expansivity) via the      *)
(* shortcut worked out in                                                *)
(* `sources/observacion11-cocoercividad-desde-hessiano-2026-08-27.md`     *)
(* section 5: generalize `Susc` (already built, already used to close     *)
(* `monotone_gradient`) to an arbitrary, direction-DECOUPLED test vector   *)
(* `w` (the existing `Susc` always uses `w := Wq*u`, tied to the segment   *)
(* direction `u`) -- avoiding the heavier matrix-Jacobian/`vector_TFC`     *)
(* route entirely.                                                        *)
(*                                                                        *)
(* THE CHAIN:                                                            *)
(*  [1] `weighted_cauchy_schwarz_gen`: division-free weighted Cauchy-      *)
(*      Schwarz for two sequences under nonneg weights (new -- same         *)
(*      discriminant technique as `dotv_cauchy_schwarz`                    *)
(*      (`SatiatedHessianPointwiseBound.v`), with a weight threaded          *)
(*      through).                                                           *)
(*  [2] `Susc_w`/`Susc_w_deriv`: `Susc` generalized to a free test vector    *)
(*      `w` -- SAME derivative construction as `Susc_deriv`                  *)
(*      (`SatiatedGradientMonotone.v`), mechanical substitution (`weight_    *)
(*      along_deriv` doesn't care what multiplies the weights afterward).    *)
(*  [3] `Susc_w_deriv_bound`: `Susc_w'(t)` is a weighted COVARIANCE           *)
(*      `Cov_w(Ctilde, <w,C>)/T` (same "sum w(c-s)e = sum w*c*e - s^2"        *)
(*      identity `Susc_deriv_nonneg`/`Susc_deriv_le` already used), bounded  *)
(*      via [1] by `Susc_deriv_le`'s already-proven Var_w(Ctilde) factor      *)
(*      times a NEW, simpler one (`Var_w(<w,C>) <= RE2*<w,w>`, direct         *)
(*      Cauchy-Schwarz on C_j, no `Wq` involved this time).                   *)
(*  [4] `susc_w_lipschitz`: `|Susc_w(1) - Susc_w(0)| <= M` from `|Susc_w'|    *)
(*      <= M` everywhere -- via `derive_increasing_interv_var` applied        *)
(*      TWICE, to the shifted functions `Susc_w -/+ M*id` (each one-signed    *)
(*      by construction) -- avoids needing a genuinely different signed        *)
(*      MVT variant, reuses exactly the monotonicity lemma                     *)
(*      `susc_nondecreasing` already used.                                     *)
(*  [5] `susc_w_lipschitz_pair_bound`: unwinds `susc_w_lipschitz` back      *)
(*      into the field's own `behaviorvec`/`dotv` terms -- for ANY test     *)
(*      vector `w`, `<w, Cbar(y)-Cbar(x)>/T` is bounded by the same `M`.    *)
(*                                                                        *)
(* HONEST SCOPE, discovered while implementing this file (2026-08-27):    *)
(* the `sources/` plan's own Step 5 sketch -- set `w := grad(y)-grad(x)`    *)
(* and combine with `monotone_gradient_discharged` -- does NOT actually     *)
(* close `cocoercive_gradient`. That combination gives a bound on             *)
(* `<dg, Cbar(y)-Cbar(x)>`, not on `<dg, y-x>` against `dotv dg dg`: the      *)
(* two are related by a further `Wq^T` adjoint step that changes which        *)
(* quantity is being squared, so `susc_w_lipschitz` alone does not yield      *)
(* cocoercivity's shape. The STANDARD route (Baillon-Haddad "g minimized       *)
(* at x" argument) needs the DESCENT LEMMA instead: integrate                  *)
(* `Susc_deriv_le`'s upper Hessian bound (already proved, general direction)   *)
(* along the segment to bound `phi(y)-phi(x)-<grad phi(x),y-x>` itself by      *)
(* `(L/2)*dotv u u` -- a genuinely different (harder) 1D integral argument      *)
(* than the algebraic `Susc_w` shortcut built here, not attempted in this      *)
(* file. `cocoercive_gradient` (Observacion 11's `c<0` branch) remains          *)
(* imported as a classical hypothesis in                                        *)
(* `BaillonHaddadSatiatedConvergence.v`; what THIS file delivers is a real,     *)
(* general, division-free Lipschitz bound on `<w, Cbar(y)-Cbar(x))>` for any     *)
(* `w` -- new content in its own right, reusable for the descent-lemma route.   *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/SatiatedCocoercivity.v`.                     *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.SatiatedGradientMonotone.
Require Import Libertad.SatiatedHessianPointwiseBound.
Open Scope R_scope.

Section SatiatedCocoercivity.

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

(* --- [1] division-free weighted Cauchy-Schwarz --- *)

Lemma sfr0_nonneg' (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f k.
Proof.
  induction k as [|k IH]; intro Hnn; simpl.
  - apply Hnn; lia.
  - apply Rplus_le_le_0_compat; [apply IH; intros; apply Hnn; lia | apply Hnn; lia].
Qed.

Lemma sfr0_nonneg_zero' (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 <= f i) -> sum_f_R0 f k = 0 ->
  forall i, (i <= k)%nat -> f i = 0.
Proof.
  induction k as [|k IH]; intros Hnn Hsum i Hi; simpl in Hsum.
  - assert (i = 0)%nat by lia. subst. exact Hsum.
  - assert (Hk_nn : 0 <= sum_f_R0 f k) by (apply sfr0_nonneg'; intros; apply Hnn; lia).
    assert (HSk_nn : 0 <= f (S k)) by (apply Hnn; lia).
    assert (Hz1 : sum_f_R0 f k = 0) by lra.
    assert (Hz2 : f (S k) = 0) by lra.
    destruct (Nat.eq_dec i (S k)) as [Heq | Hneq].
    + subst. exact Hz2.
    + apply IH; [intros; apply Hnn; lia | exact Hz1 | lia].
Qed.

Lemma weighted_quad_in_t_nonneg (W A B : nat -> R) (t : R) (k : nat)
    (HW : forall i, (i <= k)%nat -> 0 <= W i) :
  0 <= sum_f_R0 (fun i => W i * (A i * A i)) k
       - 2 * t * sum_f_R0 (fun i => W i * (A i * B i)) k
       + t * t * sum_f_R0 (fun i => W i * (B i * B i)) k.
Proof.
  assert (Hcomb : sum_f_R0 (fun i => W i * (A i * A i)) k
                  - 2 * t * sum_f_R0 (fun i => W i * (A i * B i)) k
                  + t * t * sum_f_R0 (fun i => W i * (B i * B i)) k
                = sum_f_R0 (fun i => W i * ((A i - t * B i) * (A i - t * B i))) k).
  { rewrite (fdg_sum_f_R0_ext
               (fun i => W i * (A i * A i))
               (fun i => W i * ((A i - t*B i)*(A i - t*B i))
                         + (2*t*(W i*(A i*B i)) - t*t*(W i*(B i*B i)))) k)
      by (intros i _; ring).
    rewrite (fdg_sum_f_R0_plus
               (fun i => W i * ((A i - t*B i)*(A i - t*B i)))
               (fun i => 2*t*(W i*(A i*B i)) - t*t*(W i*(B i*B i))) k).
    rewrite (fdg_sum_f_R0_ext
               (fun i => 2*t*(W i*(A i*B i)) - t*t*(W i*(B i*B i)))
               (fun i => 2*t*(W i*(A i*B i)) + (- (t*t)) * (W i*(B i*B i))) k)
      by (intros i _; ring).
    rewrite (fdg_sum_f_R0_plus (fun i => 2*t*(W i*(A i*B i))) (fun i => (- (t*t)) * (W i*(B i*B i))) k).
    rewrite (fdg_sum_f_R0_scal (fun i => W i*(A i*B i)) (2*t) k).
    rewrite (fdg_sum_f_R0_scal (fun i => W i*(B i*B i)) (- (t*t)) k).
    ring. }
  rewrite Hcomb.
  apply sfr0_nonneg'. intros i Hi.
  apply Rmult_le_pos; [apply HW; exact Hi | apply Rle_0_sqr].
Qed.

Theorem weighted_cauchy_schwarz_gen (W A B : nat -> R) (k : nat)
    (HW : forall i, (i <= k)%nat -> 0 <= W i) :
  sum_f_R0 (fun i => W i * (A i * B i)) k * sum_f_R0 (fun i => W i * (A i * B i)) k
  <= sum_f_R0 (fun i => W i * (A i * A i)) k * sum_f_R0 (fun i => W i * (B i * B i)) k.
Proof.
  destruct (Req_dec (sum_f_R0 (fun i => W i * (B i * B i)) k) 0) as [HB0 | HB0].
  - assert (HAB0 : sum_f_R0 (fun i => W i * (A i * B i)) k = 0).
    { assert (Hterm : forall i, (i <= k)%nat -> W i * (B i * B i) = 0).
      { apply sfr0_nonneg_zero'; [intros; apply Rmult_le_pos; [apply HW; assumption | apply Rle_0_sqr] | exact HB0]. }
      assert (Hz : forall k' : nat, sum_f_R0 (fun _ : nat => 0) k' = 0).
      { induction k' as [|k' IHk']; simpl; [reflexivity | rewrite IHk'; ring]. }
      rewrite (fdg_sum_f_R0_ext (fun i => W i * (A i * B i)) (fun _ => 0) k).
      - apply Hz.
      - intros i Hi.
        assert (HWB := Hterm i Hi).
        destruct (Req_dec (W i) 0) as [HW0 | HWne0].
        + rewrite HW0. ring.
        + assert (Hbb0 : B i * B i = 0).
          { destruct (Req_dec (B i * B i) 0) as [Hd | Hd]; [exact Hd | ].
            exfalso. apply HWne0.
            apply Rmult_integral in HWB. destruct HWB as [HW0|HBB0]; [exact HW0 | contradiction]. }
          assert (HBi0 : B i = 0).
          { destruct (Rmult_integral (B i) (B i) Hbb0) as [Hd | Hd]; exact Hd. }
          rewrite HBi0. ring. }
    rewrite HAB0, HB0. lra.
  - assert (HBpos : 0 < sum_f_R0 (fun i => W i * (B i * B i)) k).
    { assert (HBnn : 0 <= sum_f_R0 (fun i => W i * (B i * B i)) k)
        by (apply sfr0_nonneg'; intros; apply Rmult_le_pos; [apply HW; assumption | apply Rle_0_sqr]).
      lra. }
    pose proof (weighted_quad_in_t_nonneg W A B
                  (sum_f_R0 (fun i => W i * (A i * B i)) k / sum_f_R0 (fun i => W i * (B i * B i)) k)
                  k HW) as H.
    apply (Rmult_le_compat_r (sum_f_R0 (fun i => W i * (B i * B i)) k)) in H; [ | lra].
    assert (Hne : sum_f_R0 (fun i => W i * (B i * B i)) k <> 0) by lra.
    assert (Hident :
      (sum_f_R0 (fun i => W i * (A i * A i)) k
       - 2 * (sum_f_R0 (fun i => W i * (A i * B i)) k / sum_f_R0 (fun i => W i * (B i * B i)) k)
             * sum_f_R0 (fun i => W i * (A i * B i)) k
       + (sum_f_R0 (fun i => W i * (A i * B i)) k / sum_f_R0 (fun i => W i * (B i * B i)) k)
         * (sum_f_R0 (fun i => W i * (A i * B i)) k / sum_f_R0 (fun i => W i * (B i * B i)) k)
         * sum_f_R0 (fun i => W i * (B i * B i)) k)
      * sum_f_R0 (fun i => W i * (B i * B i)) k
      = sum_f_R0 (fun i => W i * (A i * A i)) k * sum_f_R0 (fun i => W i * (B i * B i)) k
        - sum_f_R0 (fun i => W i * (A i * B i)) k * sum_f_R0 (fun i => W i * (A i * B i)) k).
    { field. exact Hne. }
    rewrite Hident in H.
    lra.
Qed.

(* --- [2] Susc generalized to a direction-decoupled test vector `w` --- *)
(* --- same construction as `Susc_deriv` (SatiatedGradientMonotone.v),   --- *)
(* --- except `Susc_w` is defined directly in weighted-average form, so  --- *)
(* --- no `Susc_eq_weighted_avg`-style rewrite is needed first.          --- *)

Definition Susc_w (p0 u w : nat -> R) (t0 : R) : R :=
  sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j * (dotv d w (Ccal j) / T)) nR.

Lemma Susc_w_deriv (p0 u w : nat -> R) (t0 : R) :
  derivable_pt_lim (fun t => Susc_w p0 u w t) t0
    (sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                         * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                         * (dotv d w (Ccal j) / T)) nR).
Proof.
  unfold Susc_w.
  apply (sum_f_R0_derivable
           (fun j t => weightvec nR d Ccal Wq T (alongu p0 u t) j * (dotv d w (Ccal j) / T))
           (fun j t => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                        * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                        * (dotv d w (Ccal j) / T))
           t0 nR).
  intros j _.
  assert (H := weight_along_deriv nR d Ccal Wq T HT p0 u j t0).
  assert (Hmm := derivable_pt_lim_mult
                    (fun t => weightvec nR d Ccal Wq T (alongu p0 u t) j)
                    (fun _ => dotv d w (Ccal j) / T) t0
                    (weightvec nR d Ccal Wq T (alongu p0 u t0) j
                     * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0))
                    0 H (derivable_pt_lim_const (dotv d w (Ccal j) / T) t0)).
  simpl in Hmm.
  replace (weightvec nR d Ccal Wq T (alongu p0 u t0) j
           * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
           * (dotv d w (Ccal j) / T) + weightvec nR d Ccal Wq T (alongu p0 u t0) j * 0)
    with (weightvec nR d Ccal Wq T (alongu p0 u t0) j
          * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
          * (dotv d w (Ccal j) / T)) in Hmm by ring.
  exact Hmm.
Qed.

(* --- [3] bounding Susc_w's derivative --- *)

(* the weights sum to 1 against a mean-zero centered quantity: same fact
   as the `Hz` step inside `Susc_deriv_nonneg`, needed standalone here. *)
Lemma Susc_meanzero (p0 u : nat -> R) (t0 : R) :
  sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                      * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)) nR = 0.
Proof.
  assert (Hs := Susc_eq_weighted_avg nR d Ccal Wq T p0 u t0).
  assert (Hw1 : sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j) nR = 1)
    by (apply weightvec_sum1).
  assert (Hexp : sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                     * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)) nR
               = sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                    * (Ctilde d Ccal Wq p0 u j / T)) nR
                 - sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                      * Susc nR d Ccal Wq T p0 u t0) nR).
  { rewrite <- fdg_sum_f_R0_minus. apply fdg_sum_f_R0_ext. intros j _. ring. }
  rewrite Hexp, <- Hs.
  assert (Hws : sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                    * Susc nR d Ccal Wq T p0 u t0) nR
              = Susc nR d Ccal Wq T p0 u t0
                * sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j) nR).
  { rewrite (fdg_sum_f_R0_ext
               (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j * Susc nR d Ccal Wq T p0 u t0)
               (fun j => Susc nR d Ccal Wq T p0 u t0 * weightvec nR d Ccal Wq T (alongu p0 u t0) j)
               nR) by (intros j _; ring).
    exact (fdg_sum_f_R0_scal (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j)
                          (Susc nR d Ccal Wq T p0 u t0) nR). }
  rewrite Hws, Hw1. ring.
Qed.

(* Var_w(Ctilde/T) equals the exact quantity `Susc_deriv_le` already bounds
   (mean-zero: subtracting `Susc*Susc_meanzero` costs nothing). *)
Lemma Susc_var_eq (p0 u : nat -> R) (t0 : R) :
  sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                      * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                      * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)) nR
  = sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                      * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                      * (Ctilde d Ccal Wq p0 u j / T)) nR.
Proof.
  assert (Hz := Susc_meanzero p0 u t0).
  assert (He : sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                   * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                                   * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)) nR
             = sum_f_R0 (fun j =>
                 weightvec nR d Ccal Wq T (alongu p0 u t0) j
                 * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                 * (Ctilde d Ccal Wq p0 u j / T)
                 - Susc nR d Ccal Wq T p0 u t0
                   * (weightvec nR d Ccal Wq T (alongu p0 u t0) j
                      * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0))) nR).
  { apply fdg_sum_f_R0_ext. intros j _. ring. }
  rewrite He, fdg_sum_f_R0_minus, fdg_sum_f_R0_scal, Hz. ring.
Qed.

Lemma Susc_var_bound (p0 u : nat -> R) (t0 : R) :
  sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                      * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                      * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)) nR
  <= bq * RE2 * dotv d u u / (T * T).
Proof.
  rewrite Susc_var_eq.
  apply Susc_deriv_le; assumption.
Qed.

Lemma Susc_w_var_bound (p0 u w : nat -> R) (t0 : R) :
  sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                      * ((dotv d w (Ccal j) / T) * (dotv d w (Ccal j) / T))) nR
  <= RE2 * dotv d w w / (T * T).
Proof.
  assert (Hw1 : sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j) nR = 1)
    by (apply weightvec_sum1).
  assert (Hcj2 : forall j, (j <= nR)%nat ->
                   (dotv d w (Ccal j) / T) * (dotv d w (Ccal j) / T) <= RE2 * dotv d w w / (T * T)).
  { intros j _.
    assert (HCS : dotv d w (Ccal j) * dotv d w (Ccal j) <= dotv d w w * dotv d (Ccal j) (Ccal j))
      by (apply dotv_cauchy_schwarz).
    assert (Hj0 : dotv d (Ccal j) (Ccal j) <= RE2) by (apply hRE).
    assert (Hw0 : 0 <= dotv d w w) by (apply dotv_nonneg).
    assert (Hprod : dotv d w (Ccal j) * dotv d w (Ccal j) <= dotv d w w * RE2).
    { apply (Rle_trans _ (dotv d w w * dotv d (Ccal j) (Ccal j)) _ HCS).
      apply Rmult_le_compat_l; [exact Hw0 | exact Hj0]. }
    assert (HTT : 0 < T * T) by (apply Rmult_lt_0_compat; exact HT).
    unfold Rdiv.
    replace (dotv d w (Ccal j) * / T * (dotv d w (Ccal j) * / T))
      with (dotv d w (Ccal j) * dotv d w (Ccal j) * (/ T * / T)) by ring.
    replace (RE2 * dotv d w w * / (T * T))
      with (dotv d w w * RE2 * (/ T * / T))
      by (rewrite Rinv_mult; ring).
    apply Rmult_le_compat_r; [ | exact Hprod].
    assert (Hinv : 0 <= / T) by (apply Rlt_le, Rinv_0_lt_compat; exact HT).
    apply Rmult_le_pos; exact Hinv. }
  apply (Rle_trans _ (sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                          * (RE2 * dotv d w w / (T * T))) nR) _).
  - apply sum_f_R0_le. intros j Hj.
    apply Rmult_le_compat_l; [apply Rlt_le, weightvec_pos | apply Hcj2; exact Hj].
  - rewrite (fdg_sum_f_R0_ext (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                     * (RE2 * dotv d w w / (T * T)))
                           (fun j => (RE2 * dotv d w w / (T * T))
                                     * weightvec nR d Ccal Wq T (alongu p0 u t0) j) nR)
      by (intros j0 _; ring).
    rewrite (fdg_sum_f_R0_scal (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j)
                            (RE2 * dotv d w w / (T * T)) nR).
    rewrite Hw1. lra.
Qed.

(* From a squared bound `x*x <= M*M` with `0 <= M`, get the signed bound
   `-M <= x <= M`: division-free, no square roots needed AT THIS STEP (the
   square root only appears once, in `M` itself, below). *)
Lemma sqr_le_signed (x M : R) : 0 <= M -> x * x <= M * M -> -M <= x <= M.
Proof.
  intros HM Hsq.
  assert (Hfact : (M - x) * (M + x) = M * M - x * x) by ring.
  split.
  - destruct (Rle_or_lt 0 (M + x)) as [Hc | Hc]; [lra | ].
    exfalso.
    assert (Hmx : 0 < M - x) by lra.
    assert (Hpos2 : 0 < (M - x) * (- (M + x))) by (apply Rmult_lt_0_compat; lra).
    assert (Heq3 : (M - x) * (- (M + x)) = - ((M - x) * (M + x))) by ring.
    rewrite Heq3 in Hpos2.
    lra.
  - destruct (Rle_or_lt 0 (M - x)) as [Hc | Hc]; [lra | ].
    exfalso.
    assert (Hmx : 0 < M + x) by lra.
    assert (Hpos2 : 0 < (- (M - x)) * (M + x)) by (apply Rmult_lt_0_compat; lra).
    assert (Heq3 : (- (M - x)) * (M + x) = - ((M - x) * (M + x))) by ring.
    rewrite Heq3 in Hpos2.
    lra.
Qed.

Theorem Susc_w_deriv_signed_bound (p0 u w : nat -> R) (t0 : R) :
  - (sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w) / (T * T))
  <= sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                         * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                         * (dotv d w (Ccal j) / T)) nR
  <= sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w) / (T * T).
Proof.
  pose (A := fun j => Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0).
  pose (B := fun j => dotv d w (Ccal j) / T).
  pose (W := weightvec nR d Ccal Wq T (alongu p0 u t0)).
  assert (Hgoal_eq : sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                                * (dotv d w (Ccal j) / T)) nR
                    = sum_f_R0 (fun j => W j * (A j * B j)) nR).
  { apply fdg_sum_f_R0_ext. intros j _. unfold W, A, B. ring. }
  rewrite Hgoal_eq.
  pose (X := sum_f_R0 (fun j => W j * (A j * B j)) nR).
  pose (VA := sum_f_R0 (fun j => W j * (A j * A j)) nR).
  pose (VB := sum_f_R0 (fun j => W j * (B j * B j)) nR).
  fold X.
  assert (HWnn : forall i, (i <= nR)%nat -> 0 <= W i)
    by (intros i _; unfold W; apply Rlt_le, weightvec_pos).
  assert (Hcs : X * X <= VA * VB) by (apply (weighted_cauchy_schwarz_gen W A B nR HWnn)).
  assert (HVA : VA <= bq * RE2 * dotv d u u / (T * T)).
  { unfold VA, W, A.
    assert (Heq : sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                      * ((Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                                         * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0))) nR
               = sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                      * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                                      * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)) nR).
    { apply fdg_sum_f_R0_ext. intros j _. ring. }
    rewrite Heq. apply Susc_var_bound. }
  assert (HVB : VB <= RE2 * dotv d w w / (T * T)) by (unfold VB, W, B; apply Susc_w_var_bound).
  assert (HVA0 : 0 <= VA).
  { unfold VA. apply sfr0_nonneg'. intros i Hi.
    apply Rmult_le_pos; [apply HWnn; exact Hi | apply Rle_0_sqr]. }
  assert (HVB0 : 0 <= VB).
  { unfold VB. apply sfr0_nonneg'. intros i Hi.
    apply Rmult_le_pos; [apply HWnn; exact Hi | apply Rle_0_sqr]. }
  assert (HXX : X * X <= (bq * RE2 * dotv d u u / (T * T)) * (RE2 * dotv d w w / (T * T))).
  { apply (Rle_trans _ (VA * VB) _ Hcs).
    apply Rmult_le_compat; [exact HVA0 | exact HVB0 | exact HVA | exact HVB]. }
  assert (HKnn : 0 <= bq * RE2 * RE2 * dotv d u u * dotv d w w).
  { assert (Huu : 0 <= dotv d u u) by apply dotv_nonneg.
    assert (Hww : 0 <= dotv d w w) by apply dotv_nonneg.
    apply Rmult_le_pos; [apply Rmult_le_pos; [apply Rmult_le_pos; [apply Rmult_le_pos; [exact bq0 | exact RE2_0] | exact RE2_0] | exact Huu] | exact Hww]. }
  assert (Hsqrt := sqrt_sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w) HKnn).
  assert (HM2 : (sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w) / (T * T))
                * (sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w) / (T * T))
              = (bq * RE2 * dotv d u u / (T * T)) * (RE2 * dotv d w w / (T * T))).
  { replace (sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w) / (T * T)
             * (sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w) / (T * T)))
      with (sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w)
            * sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w) / (T * T) / (T * T))
      by (field; apply Rgt_not_eq; exact HT).
    rewrite Hsqrt. field. apply Rgt_not_eq. exact HT. }
  assert (HX2 : X * X <= (sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w) / (T * T))
                          * (sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w) / (T * T))).
  { rewrite HM2. exact HXX. }
  assert (Hsp : 0 <= sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w) / (T * T)).
  { unfold Rdiv. apply Rmult_le_pos; [apply sqrt_pos | apply Rlt_le, Rinv_0_lt_compat, Rmult_lt_0_compat; exact HT]. }
  exact (sqr_le_signed X (sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w) / (T * T)) Hsp HX2).
Qed.

(* --- [4] the signed Lipschitz bound, via `derive_increasing_interv_var` --- *)
(* --- applied twice, exactly as `susc_nondecreasing` applies it once.    --- *)

Lemma const_mul_deriv (c t0 : R) : derivable_pt_lim (fun t => c * t) t0 c.
Proof.
  assert (H : derivable_pt_lim (fun t => c * t) t0 (0 * t0 + c * 1)).
  { apply derivable_pt_lim_mult.
    - apply derivable_pt_lim_const.
    - apply derivable_pt_lim_id. }
  replace (0 * t0 + c * 1) with c in H by ring.
  exact H.
Qed.

Theorem susc_w_lipschitz (x u w : nat -> R) :
  let M := sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w) / (T * T) in
  - M <= Susc_w x u w 1 - Susc_w x u w 0 <= M.
Proof.
  intro M.
  assert (Hder : derivable (fun t => Susc_w x u w t)).
  { intro t0. exists (sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu x u t0) j
                         * (Ctilde d Ccal Wq x u j / T - Susc nR d Ccal Wq T x u t0)
                         * (dotv d w (Ccal j) / T)) nR).
    exact (Susc_w_deriv x u w t0). }
  assert (Hplus_der : derivable (fun t => M * t - Susc_w x u w t)).
  { intro t0. destruct (Hder t0) as [l Hl].
    exists (M - l).
    apply derivable_pt_lim_minus; [apply const_mul_deriv | exact Hl]. }
  assert (Hplus_nondec : (fun t => M * t - Susc_w x u w t) 0 <= (fun t => M * t - Susc_w x u w t) 1).
  { apply (derive_increasing_interv_var 0 1 (fun t => M * t - Susc_w x u w t) Hplus_der Rlt_0_1);
      try lra.
    intros t0 _.
    destruct (Hder t0) as [l Hl].
    assert (Hd : derivable_pt_lim (fun t => M * t - Susc_w x u w t) t0 (M - l)).
    { apply derivable_pt_lim_minus; [apply const_mul_deriv | exact Hl]. }
    assert (Heq := proj2 (derive_pt_eq (fun t => M * t - Susc_w x u w t) t0 _ (Hplus_der t0)) Hd).
    rewrite Heq.
    assert (Hl_eq := proj2 (derive_pt_eq (fun t => Susc_w x u w t) t0 _ (Hder t0)) (Susc_w_deriv x u w t0)).
    assert (Hexact : l = sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu x u t0) j
                         * (Ctilde d Ccal Wq x u j / T - Susc nR d Ccal Wq T x u t0)
                         * (dotv d w (Ccal j) / T)) nR).
    { assert (Hl1 := proj2 (derive_pt_eq (fun t => Susc_w x u w t) t0 l (Hder t0)) Hl).
      assert (Hl2 := Susc_w_deriv x u w t0).
      apply (uniqueness_limite (fun t => Susc_w x u w t) t0); assumption. }
    rewrite Hexact.
    assert (Hb := Susc_w_deriv_signed_bound x u w t0).
    unfold M. lra. }
  assert (Hminus_der : derivable (fun t => M * t + Susc_w x u w t)).
  { intro t0. destruct (Hder t0) as [l Hl].
    exists (M + l).
    apply derivable_pt_lim_plus; [apply const_mul_deriv | exact Hl]. }
  assert (Hminus_nondec : (fun t => M * t + Susc_w x u w t) 0 <= (fun t => M * t + Susc_w x u w t) 1).
  { apply (derive_increasing_interv_var 0 1 (fun t => M * t + Susc_w x u w t) Hminus_der Rlt_0_1);
      try lra.
    intros t0 _.
    destruct (Hder t0) as [l Hl].
    assert (Hd : derivable_pt_lim (fun t => M * t + Susc_w x u w t) t0 (M + l)).
    { apply derivable_pt_lim_plus; [apply const_mul_deriv | exact Hl]. }
    assert (Heq := proj2 (derive_pt_eq (fun t => M * t + Susc_w x u w t) t0 _ (Hminus_der t0)) Hd).
    rewrite Heq.
    assert (Hexact : l = sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu x u t0) j
                         * (Ctilde d Ccal Wq x u j / T - Susc nR d Ccal Wq T x u t0)
                         * (dotv d w (Ccal j) / T)) nR).
    { assert (Hl1 := proj2 (derive_pt_eq (fun t => Susc_w x u w t) t0 l (Hder t0)) Hl).
      assert (Hl2 := Susc_w_deriv x u w t0).
      apply (uniqueness_limite (fun t => Susc_w x u w t) t0); assumption. }
    rewrite Hexact.
    assert (Hb := Susc_w_deriv_signed_bound x u w t0).
    unfold M. lra. }
  simpl in Hplus_nondec, Hminus_nondec.
  split; lra.
Qed.

(* --- [5] a genuine, self-contained payoff of `susc_w_lipschitz`: for    --- *)
(* --- ANY test vector `w` (not just `w := Wq u`), the field's weighted   --- *)
(* --- average `Cbar` changes by at most `M` when paired against `w`,     --- *)
(* --- moving from `x` to `alongu x u 1`. `w := dg := grad(y)-grad(x)`     --- *)
(* --- is the natural instantiation for a cocoercivity-style argument,     --- *)
(* --- but turning THIS bound into `cocoercive_gradient`'s literal shape   --- *)
(* --- `<dg,u> >= dotv dg dg / L` needs the DESCENT-LEMMA route (integrate *)
(* --- `Susc_deriv_le`'s Hessian bound along the segment to bound          --- *)
(* --- `phi(y)-phi(x)-<grad phi(x),u>` itself, then the standard           --- *)
(* --- "g minimized at x" trick) -- a genuinely different, harder argument *)
(* --- than the `Susc_w` shortcut here, NOT attempted in this file. See    --- *)
(* --- `sources/observacion11-cocoercividad-desde-hessiano-2026-08-27.md`  *)
(* --- for the honest status of that remaining piece.                     --- *)

Corollary susc_w_lipschitz_pair_bound (x u w : nat -> R) :
  dotv d w (fun k => (behaviorvec nR d Ccal Ccal Wq T (alongu x u 1) k
                       - behaviorvec nR d Ccal Ccal Wq T x k) / T)
  <= sqrt (bq * RE2 * RE2 * dotv d u u * dotv d w w) / (T * T).
Proof.
  assert (HB := susc_w_lipschitz x u w).
  cbv zeta in HB.
  assert (E0 := Susc_eq_weighted_avg nR d Ccal Wq T x u 0).
  assert (E1 := Susc_eq_weighted_avg nR d Ccal Wq T x u 1).
  assert (Key : forall t : R,
            sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu x u t) j * (dotv d w (Ccal j) / T)) nR
            = dotv d w (behaviorvec nR d Ccal Ccal Wq T (alongu x u t)) / T).
  { intro t. unfold behaviorvec.
    rewrite (fdg_sum_f_R0_ext
               (fun j => weightvec nR d Ccal Wq T (alongu x u t) j * (dotv d w (Ccal j) / T))
               (fun j => (weightvec nR d Ccal Wq T (alongu x u t) j / T) * dotv d w (Ccal j)) nR)
      by (intros j _; unfold Rdiv; ring).
    unfold dotv.
    rewrite (fdg_sum_f_R0_ext
               (fun j => (weightvec nR d Ccal Wq T (alongu x u t) j / T)
                         * sum_f_R0 (fun k => w k * Ccal j k) d)
               (fun j => sum_f_R0 (fun k => (weightvec nR d Ccal Wq T (alongu x u t) j / T)
                                             * (w k * Ccal j k)) d) nR)
      by (intros j _; rewrite fdg_sum_f_R0_scal; reflexivity).
    rewrite (sum_f_R0_swap
               (fun j k => (weightvec nR d Ccal Wq T (alongu x u t) j / T) * (w k * Ccal j k))
               nR d).
    rewrite (fdg_sum_f_R0_ext
               (fun k => sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu x u t) j / T
                                             * (w k * Ccal j k)) nR)
               (fun k => w k * (sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu x u t) j * Ccal j k) nR)
                         / T) d).
    - rewrite (fdg_sum_f_R0_ext
                 (fun k => w k * sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu x u t) j * Ccal j k) nR / T)
                 (fun k => / T * (w k
                           * sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu x u t) j * Ccal j k) nR))
                 d)
        by (intros k0 _; unfold Rdiv; ring).
      rewrite fdg_sum_f_R0_scal. unfold Rdiv. ring.
    - intros k0 _.
      rewrite (fdg_sum_f_R0_ext
                 (fun j => weightvec nR d Ccal Wq T (alongu x u t) j / T * (w k0 * Ccal j k0))
                 (fun j => (w k0 * / T) * (weightvec nR d Ccal Wq T (alongu x u t) j * Ccal j k0)) nR)
        by (intros j _; unfold Rdiv; ring).
      rewrite fdg_sum_f_R0_scal. unfold Rdiv. ring. }
  assert (P0 : Susc_w x u w 0 = dotv d w (behaviorvec nR d Ccal Ccal Wq T (alongu x u 0)) / T)
    by (unfold Susc_w; apply (Key 0)).
  assert (P1 : Susc_w x u w 1 = dotv d w (behaviorvec nR d Ccal Ccal Wq T (alongu x u 1)) / T)
    by (unfold Susc_w; apply (Key 1)).
  rewrite P0, P1 in HB.
  assert (Hcollapse : dotv d w (behaviorvec nR d Ccal Ccal Wq T (alongu x u 0))
                     = dotv d w (behaviorvec nR d Ccal Ccal Wq T x)).
  { unfold dotv. apply fdg_sum_f_R0_ext. intros k0 _.
    rewrite (behaviorvec_pointwise_eq nR d Ccal Wq T Ccal (alongu x u 0) x (alongu0 x u) k0).
    reflexivity. }
  rewrite Hcollapse in HB.
  assert (Hgoal : dotv d w (fun k => (behaviorvec nR d Ccal Ccal Wq T (alongu x u 1) k
                                       - behaviorvec nR d Ccal Ccal Wq T x k) / T)
                = dotv d w (behaviorvec nR d Ccal Ccal Wq T (alongu x u 1)) / T
                  - dotv d w (behaviorvec nR d Ccal Ccal Wq T x) / T).
  { unfold dotv.
    rewrite (fdg_sum_f_R0_ext
               (fun k => w k * ((behaviorvec nR d Ccal Ccal Wq T (alongu x u 1) k
                                  - behaviorvec nR d Ccal Ccal Wq T x k) / T))
               (fun k => w k * behaviorvec nR d Ccal Ccal Wq T (alongu x u 1) k / T
                         - w k * behaviorvec nR d Ccal Ccal Wq T x k / T) d)
      by (intros k0 _; unfold Rdiv; ring).
    rewrite fdg_sum_f_R0_minus.
    rewrite (fdg_sum_f_R0_ext
               (fun k => w k * behaviorvec nR d Ccal Ccal Wq T (alongu x u 1) k / T)
               (fun k => / T * (w k * behaviorvec nR d Ccal Ccal Wq T (alongu x u 1) k))
               d) by (intros k0 _; unfold Rdiv; ring).
    rewrite (fdg_sum_f_R0_ext
               (fun k => w k * behaviorvec nR d Ccal Ccal Wq T x k / T)
               (fun k => / T * (w k * behaviorvec nR d Ccal Ccal Wq T x k))
               d) by (intros k0 _; unfold Rdiv; ring).
    rewrite !fdg_sum_f_R0_scal. unfold Rdiv. ring. }
  rewrite Hgoal. lra.
Qed.

End SatiatedCocoercivity.
