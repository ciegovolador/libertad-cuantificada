(**********************************************************************)
(* SatiatedDescentLemma.v                                              *)
(*                                                                      *)
(* Attacks `cocoercive_gradient` (Observacion 11's `c<0` branch) via     *)
(* the ACTUAL Baillon-Haddad route, after `SatiatedCocoercivity.v`        *)
(* found that its own `Susc_w` shortcut does not close it: the standard   *)
(* proof needs the DESCENT LEMMA (a two-sided bound on the Bregman         *)
(* divergence of the field's own log-partition function `phi`) plus the   *)
(* classical "g minimized at x" trick, both built here from scratch,      *)
(* general dimension and region count, reusing every piece already        *)
(* proved this session (`Susc`, `Susc_deriv`, `Susc_deriv_nonneg`,         *)
(* `Susc_deriv_le`) -- no NEW machinery beyond ordinary 1D calculus         *)
(* (`Coq.Reals.Ranalysis`/`MVT`, no `RiemannInt` needed).                   *)
(*                                                                        *)
(* THE KEY FACT, new here: `Susc p0 u t0` -- already built, already used    *)
(* to close `monotone_gradient` -- is not just SOME scalar function; it     *)
(* IS the derivative of `t -> phi(alongu p0 u t)`, where                    *)
(* `phi(p) := ln(Zpartvec p)` is this field's own free-energy/log-sum-exp    *)
(* potential (`grad phi = Wq^T*Cbar/T`, matching                            *)
(* `SatiatedMonotoneGradientDischarge.v`'s `grad` exactly). That turns       *)
(* `Susc_deriv_nonneg` (already proved: `Susc' >= 0` always) into `phi`      *)
(* convex along every line, and `Susc_deriv_le` (already proved: `Susc' <=   *)
(* bq*RE2*<u,u>/T^2`) into `phi` SMOOTH along every line -- exactly the two  *)
(* one-line facts the descent lemma needs, integrated via a "linear-shift"   *)
(* trick (apply `derive_increasing_interv_var` to `phi(alongu p0 u t) -      *)
(* Susc(p0,u,0)*t -+ (L/2)*t^2`) rather than an actual Riemann integral.     *)
(*                                                                        *)
(* THE CHAIN:                                                            *)
(*  [1] `phi`/`phi_along_deriv`: `phi(p):=ln(Zpartvec p)`; its directional    *)
(*      derivative along `alongu p0 u` at any `t0` IS `Susc p0 u t0` (chain    *)
(*      rule through `Zpart_along_deriv`, already proved, plus `ln`'s own      *)
(*      derivative, standard library).                                        *)
(*  [2] `susc_pointwise_upper`/`susc_pointwise_lower`: `Susc(t)` sandwiched    *)
(*      between `Susc(0)` and `Susc(0)+L*t` for EVERY `t` in `[0,1]`, not      *)
(*      just the endpoint -- each via `derive_increasing_interv_var` applied  *)
(*      to `[0,t]` (Susc itself, or `L*s-Susc(s)`), reusing `Susc_deriv_le`/   *)
(*      `Susc_deriv_nonneg` pointwise.                                        *)
(*  [3] `descent_upper`/`descent_lower`: the Bregman divergence of `phi`       *)
(*      itself, `phi(alongu p0 u 1)-phi(p0)-Susc(p0,u,0)`, sandwiched          *)
(*      between `0` and `L/2*<u,u>` -- via [2] applied pointwise as the        *)
(*      derivative-sign hypothesis of ANOTHER `derive_increasing_interv_var`   *)
(*      call, this time on the LINEAR-SHIFTED `phi` itself (the classical      *)
(*      "integrate the derivative bound" step, done without `RiemannInt`).     *)
(*  [4] `bregman_sharp`: the classical "g minimized at x" trick -- combining    *)
(*      [3]'s lower bound at `(x,w)` with [3]'s upper bound at `(y,w)`, for      *)
(*      the auxiliary point `w := y - (1/L)*(grad y - grad x)` (a genuine        *)
(*      gradient step, built via `SatiatedMonotoneGradientDischarge.v`'s          *)
(*      `Vec`/`svsub`/`vscal`-style convention), sharpens `descent_lower`'s         *)
(*      plain `>=0` to `Dphi(x,y) >= <dg,dg>/(2L)`.                                *)
(*  [5] `satiated_cocoercive`: add [4]'s bound at `(x,y)` to its mirror at         *)
(*      `(y,x)` -- the standard symmetrization -- to get `cocoercive_gradient`'s    *)
(*      EXACT statement shape, general dimension and region count, for the         *)
(*      field's own `grad`. Genuinely closes the c<0 branch's mathematical           *)
(*      content (wiring it into `BaillonHaddadSatiatedConvergence.v`'s abstract       *)
(*      `Hypothesis` itself -- matching two `Section`s' conventions -- is the          *)
(*      same small remaining connection flagged, not closed, in                        *)
(*      `SatiatedMonotoneGradientDischarge.v` for the `c>0` branch).                    *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/SatiatedDescentLemma.v`.                     *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.SatiatedGradientMonotone.
Require Import Libertad.SatiatedHessianPointwiseBound.
Require Import Libertad.SatiatedMonotoneGradientDischarge.
Open Scope R_scope.

Section SatiatedDescentLemma.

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

(* the field's own smoothness constant, `L` in the standard write-up *)
Definition Lc : R := bq * RE2 / (T * T).

Lemma Lc_nonneg : 0 <= Lc.
Proof.
  unfold Lc, Rdiv.
  apply Rmult_le_pos.
  - apply Rmult_le_pos; [exact bq0 | exact RE2_0].
  - apply Rlt_le, Rinv_0_lt_compat, Rmult_lt_0_compat; exact HT.
Qed.

(* --- [1] `phi` and its directional derivative --- *)

Definition phi (p : nat -> R) : R := ln (Zpartvec nR d Ccal Wq T p).

Lemma phi_along_deriv (p0 u : nat -> R) (t0 : R) :
  derivable_pt_lim (fun t => phi (alongu p0 u t)) t0 (Susc nR d Ccal Wq T p0 u t0).
Proof.
  unfold phi.
  assert (Hz := Zpart_along_deriv nR d Ccal Wq T HT p0 u t0).
  assert (Hzpos := Zpartvec_pos nR d Ccal Wq T (alongu p0 u t0)).
  assert (Hcomp := derivable_pt_lim_comp
                      (fun t => Zpartvec nR d Ccal Wq T (alongu p0 u t)) ln t0
                      (sum_f_R0 (fun i => Ctilde d Ccal Wq p0 u i / T
                                           * expwvec d Ccal Wq T (alongu p0 u t0) i) nR)
                      (/ Zpartvec nR d Ccal Wq T (alongu p0 u t0))
                      Hz (derivable_pt_lim_ln (Zpartvec nR d Ccal Wq T (alongu p0 u t0)) Hzpos)).
  assert (Heq : / Zpartvec nR d Ccal Wq T (alongu p0 u t0)
                * sum_f_R0 (fun i => Ctilde d Ccal Wq p0 u i / T
                                      * expwvec d Ccal Wq T (alongu p0 u t0) i) nR
              = Susc nR d Ccal Wq T p0 u t0).
  { assert (He := Susc_eq_weighted_avg nR d Ccal Wq T p0 u t0).
    rewrite He.
    rewrite (fdg_sum_f_R0_ext
               (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j * (Ctilde d Ccal Wq p0 u j / T))
               (fun j => / Zpartvec nR d Ccal Wq T (alongu p0 u t0)
                          * (Ctilde d Ccal Wq p0 u j / T * expwvec d Ccal Wq T (alongu p0 u t0) j)) nR).
    - rewrite fdg_sum_f_R0_scal. reflexivity.
    - intros j _. unfold weightvec, Rdiv. ring. }
  rewrite Heq in Hcomp.
  exact Hcomp.
Qed.

(* --- [2] pointwise (not just endpoint) sandwich on `Susc` --- *)

Lemma const_mul_deriv2 (c t0 : R) : derivable_pt_lim (fun t => c * t) t0 c.
Proof.
  assert (H : derivable_pt_lim (fun t => c * t) t0 (0 * t0 + c * 1)).
  { apply derivable_pt_lim_mult.
    - apply derivable_pt_lim_const.
    - apply derivable_pt_lim_id. }
  replace (0 * t0 + c * 1) with c in H by ring.
  exact H.
Qed.

Lemma susc_pointwise_lower (p0 u : nat -> R) (t : R) (Ht0 : 0 <= t) (Ht1 : t <= 1) :
  Susc nR d Ccal Wq T p0 u 0 <= Susc nR d Ccal Wq T p0 u t.
Proof.
  destruct (Req_dec t 0) as [Heq0 | Hneq0].
  - rewrite Heq0. lra.
  - assert (Htpos : 0 < t) by lra.
    assert (Hder : derivable (fun s => Susc nR d Ccal Wq T p0 u s)).
    { intro s0. exists (sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u s0) j
                           * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u s0)
                           * (Ctilde d Ccal Wq p0 u j / T)) nR).
      exact (Susc_deriv nR d Ccal Wq T HT p0 u s0). }
    apply (derive_increasing_interv_var 0 t (fun s => Susc nR d Ccal Wq T p0 u s) Hder Htpos);
      try lra.
    intros s0 _.
    assert (Heq := proj2 (derive_pt_eq (fun s => Susc nR d Ccal Wq T p0 u s) s0 _ (Hder s0))
                     (Susc_deriv nR d Ccal Wq T HT p0 u s0)).
    rewrite Heq.
    exact (Susc_deriv_nonneg nR d Ccal Wq T p0 u s0).
Qed.

Lemma susc_pointwise_upper (p0 u : nat -> R) (t : R) (Ht0 : 0 <= t) (Ht1 : t <= 1) :
  Susc nR d Ccal Wq T p0 u t <= Susc nR d Ccal Wq T p0 u 0 + Lc * dotv d u u * t.
Proof.
  destruct (Req_dec t 0) as [Heq0 | Hneq0].
  - rewrite Heq0. lra.
  - assert (Htpos : 0 < t) by lra.
    assert (Hder : derivable (fun s => Lc * dotv d u u * s - Susc nR d Ccal Wq T p0 u s)).
    { intro s0.
      exists (Lc * dotv d u u
              - sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u s0) j
                           * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u s0)
                           * (Ctilde d Ccal Wq p0 u j / T)) nR).
      apply derivable_pt_lim_minus.
      - apply const_mul_deriv2.
      - exact (Susc_deriv nR d Ccal Wq T HT p0 u s0). }
    assert (Hmain : (Lc * dotv d u u * 0 - Susc nR d Ccal Wq T p0 u 0)
                   <= (Lc * dotv d u u * t - Susc nR d Ccal Wq T p0 u t)).
    { apply (derive_increasing_interv_var 0 t
               (fun s => Lc * dotv d u u * s - Susc nR d Ccal Wq T p0 u s) Hder Htpos);
        try lra.
      intros s0 _.
      assert (Hd : derivable_pt_lim (fun s => Lc * dotv d u u * s - Susc nR d Ccal Wq T p0 u s) s0
                     (Lc * dotv d u u
                      - sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u s0) j
                                   * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u s0)
                                   * (Ctilde d Ccal Wq p0 u j / T)) nR)).
      { apply derivable_pt_lim_minus.
        - apply const_mul_deriv2.
        - exact (Susc_deriv nR d Ccal Wq T HT p0 u s0). }
      assert (Heq := proj2 (derive_pt_eq
                              (fun s => Lc * dotv d u u * s - Susc nR d Ccal Wq T p0 u s) s0 _ (Hder s0))
                       Hd).
      rewrite Heq.
      assert (Hle : sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u s0) j
                               * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u s0)
                               * (Ctilde d Ccal Wq p0 u j / T)) nR
                    <= bq * RE2 * dotv d u u / (T * T)).
      { apply Susc_deriv_le; assumption. }
      unfold Lc. lra. }
    lra.
Qed.

(* --- [3] the descent lemma: `phi`'s own Bregman divergence, sandwiched --- *)

Lemma quad_mul_deriv (c t0 : R) : derivable_pt_lim (fun t => c * (t * t)) t0 (c * (2 * t0)).
Proof.
  assert (Htt : derivable_pt_lim (fun t => t * t) t0 (1 * t0 + t0 * 1)).
  { apply derivable_pt_lim_mult; apply derivable_pt_lim_id. }
  assert (H : derivable_pt_lim (fun t => c * (t * t)) t0 (0 * (t0 * t0) + c * (1 * t0 + t0 * 1))).
  { apply (derivable_pt_lim_mult (fun _ => c) (fun t => t * t) t0 0 (1 * t0 + t0 * 1)).
    - apply derivable_pt_lim_const.
    - exact Htt. }
  replace (0 * (t0 * t0) + c * (1 * t0 + t0 * 1)) with (c * (2 * t0)) in H by ring.
  exact H.
Qed.

Theorem descent_lower (p0 u : nat -> R) :
  0 <= phi (alongu p0 u 1) - phi p0 - Susc nR d Ccal Wq T p0 u 0.
Proof.
  assert (Hder : derivable (fun t => phi (alongu p0 u t) - Susc nR d Ccal Wq T p0 u 0 * t)).
  { intro t0. exists (Susc nR d Ccal Wq T p0 u t0 - Susc nR d Ccal Wq T p0 u 0).
    apply derivable_pt_lim_minus.
    - exact (phi_along_deriv p0 u t0).
    - apply const_mul_deriv2. }
  assert (Hmain : (phi (alongu p0 u 0) - Susc nR d Ccal Wq T p0 u 0 * 0)
                 <= (phi (alongu p0 u 1) - Susc nR d Ccal Wq T p0 u 0 * 1)).
  { apply (derive_increasing_interv_var 0 1
             (fun t => phi (alongu p0 u t) - Susc nR d Ccal Wq T p0 u 0 * t) Hder Rlt_0_1);
      try lra.
    intros t0 Ht0.
    assert (Hd : derivable_pt_lim (fun t => phi (alongu p0 u t) - Susc nR d Ccal Wq T p0 u 0 * t) t0
                   (Susc nR d Ccal Wq T p0 u t0 - Susc nR d Ccal Wq T p0 u 0)).
    { apply derivable_pt_lim_minus.
      - exact (phi_along_deriv p0 u t0).
      - apply const_mul_deriv2. }
    assert (Heq := proj2 (derive_pt_eq
                            (fun t => phi (alongu p0 u t) - Susc nR d Ccal Wq T p0 u 0 * t) t0 _
                            (Hder t0)) Hd).
    rewrite Heq.
    assert (Hlow := susc_pointwise_lower p0 u t0).
    destruct Ht0 as [Ht0a Ht0b].
    assert (Hres := Hlow (Rlt_le _ _ Ht0a) (Rlt_le _ _ Ht0b)).
    lra. }
  assert (Ha0 : phi (alongu p0 u 0) = phi p0).
  { unfold phi. rewrite (Zpartvec_along0 nR d Ccal Wq T p0 u). reflexivity. }
  rewrite Ha0 in Hmain.
  lra.
Qed.

Theorem descent_upper (p0 u : nat -> R) :
  phi (alongu p0 u 1) - phi p0 - Susc nR d Ccal Wq T p0 u 0 <= Lc * dotv d u u / 2.
Proof.
  assert (Hder : derivable (fun t => - phi (alongu p0 u t) + Susc nR d Ccal Wq T p0 u 0 * t
                                      + Lc * dotv d u u / 2 * (t * t))).
  { intro t0. exists (- Susc nR d Ccal Wq T p0 u t0 + Susc nR d Ccal Wq T p0 u 0
                       + Lc * dotv d u u / 2 * (2 * t0)).
    apply derivable_pt_lim_plus.
    - apply derivable_pt_lim_plus.
      + apply derivable_pt_lim_opp. exact (phi_along_deriv p0 u t0).
      + apply const_mul_deriv2.
    - apply quad_mul_deriv. }
  assert (Hmain : (- phi (alongu p0 u 0) + Susc nR d Ccal Wq T p0 u 0 * 0
                    + Lc * dotv d u u / 2 * (0 * 0))
                 <= (- phi (alongu p0 u 1) + Susc nR d Ccal Wq T p0 u 0 * 1
                     + Lc * dotv d u u / 2 * (1 * 1))).
  { apply (derive_increasing_interv_var 0 1
             (fun t => - phi (alongu p0 u t) + Susc nR d Ccal Wq T p0 u 0 * t
                        + Lc * dotv d u u / 2 * (t * t)) Hder Rlt_0_1);
      try lra.
    intros t0 Ht0.
    assert (Hd : derivable_pt_lim
                   (fun t => - phi (alongu p0 u t) + Susc nR d Ccal Wq T p0 u 0 * t
                             + Lc * dotv d u u / 2 * (t * t)) t0
                   (- Susc nR d Ccal Wq T p0 u t0 + Susc nR d Ccal Wq T p0 u 0
                    + Lc * dotv d u u / 2 * (2 * t0))).
    { apply derivable_pt_lim_plus.
      - apply derivable_pt_lim_plus.
        + apply derivable_pt_lim_opp. exact (phi_along_deriv p0 u t0).
        + apply const_mul_deriv2.
      - apply quad_mul_deriv. }
    assert (Heq := proj2 (derive_pt_eq
                            (fun t => - phi (alongu p0 u t) + Susc nR d Ccal Wq T p0 u 0 * t
                                      + Lc * dotv d u u / 2 * (t * t)) t0 _ (Hder t0)) Hd).
    rewrite Heq.
    assert (Hup := susc_pointwise_upper p0 u t0).
    destruct Ht0 as [Ht0a Ht0b].
    assert (Hres := Hup (Rlt_le _ _ Ht0a) (Rlt_le _ _ Ht0b)).
    lra. }
  assert (Ha0 : phi (alongu p0 u 0) = phi p0).
  { unfold phi. rewrite (Zpartvec_along0 nR d Ccal Wq T p0 u). reflexivity. }
  rewrite Ha0 in Hmain.
  lra.
Qed.

(* --- [4]/[5]: the classical "g minimized at x" trick, in `grad`/`sdotp`     --- *)
(* --- terms, matching `cocoercive_gradient`'s exact statement shape.        --- *)

Definition vscal (c : R) (v : Vec) : Vec := fun i => c * v i.

Lemma dotp_minus_l (u v w : Vec) : sdotp d (svsub u v) w = sdotp d u w - sdotp d v w.
Proof. unfold sdotp, svsub. rewrite <- fdg_sum_f_R0_minus. apply fdg_sum_f_R0_ext. intros i _. ring. Qed.

Lemma dotp_scal_l (c : R) (v w : Vec) : sdotp d (vscal c v) w = c * sdotp d v w.
Proof.
  unfold sdotp, vscal.
  rewrite (fdg_sum_f_R0_ext (fun i => c * v i * w i) (fun i => c * (v i * w i)) d)
    by (intros i _; ring).
  apply fdg_sum_f_R0_scal.
Qed.

Lemma susc0_eq_gradpair (p0 u : nat -> R) :
  Susc nR d Ccal Wq T p0 u 0 = sdotp d (grad nR d Ccal Wq T p0) u.
Proof.
  assert (H1 := Susc_along0 nR d Ccal Wq T p0 u).
  rewrite H1.
  assert (H2 : sum_f_R0 (fun j => weightvec nR d Ccal Wq T p0 j * Ctilde d Ccal Wq p0 u j) nR
             = dotv d (fdg_mv d Wq u) (behaviorvec nR d Ccal Ccal Wq T p0)).
  { unfold Ctilde, behaviorvec, dotv.
    rewrite (fdg_sum_f_R0_ext
               (fun j => weightvec nR d Ccal Wq T p0 j
                         * sum_f_R0 (fun k => (fdg_mv d Wq u) k * Ccal j k) d)
               (fun j => sum_f_R0 (fun k => weightvec nR d Ccal Wq T p0 j
                                             * ((fdg_mv d Wq u) k * Ccal j k)) d) nR)
      by (intros j _; rewrite fdg_sum_f_R0_scal; reflexivity).
    rewrite (sgm_sum_swap
               (fun j k => weightvec nR d Ccal Wq T p0 j * ((fdg_mv d Wq u) k * Ccal j k)) nR d).
    apply fdg_sum_f_R0_ext. intros k0 _.
    rewrite (fdg_sum_f_R0_ext
               (fun j => weightvec nR d Ccal Wq T p0 j * ((fdg_mv d Wq u) k0 * Ccal j k0))
               (fun j => (fdg_mv d Wq u) k0 * (weightvec nR d Ccal Wq T p0 j * Ccal j k0)) nR)
      by (intros j _; ring).
    rewrite fdg_sum_f_R0_scal. reflexivity. }
  rewrite H2.
  assert (Hadj := dotv_adjoint d Wq (WqT Wq) (fun k l => eq_refl (Wq l k)) u
                    (behaviorvec nR d Ccal Ccal Wq T p0)).
  rewrite Hadj.
  unfold sdotp, grad, dotv, Rdiv.
  replace (sum_f_R0 (fun i => u i * fdg_mv d (WqT Wq) (behaviorvec nR d Ccal Ccal Wq T p0) i) d * / T)
    with (/ T * sum_f_R0 (fun i => u i * fdg_mv d (WqT Wq) (behaviorvec nR d Ccal Ccal Wq T p0) i) d)
    by ring.
  rewrite <- (fdg_sum_f_R0_scal
                (fun i => u i * fdg_mv d (WqT Wq) (behaviorvec nR d Ccal Ccal Wq T p0) i) (/ T) d).
  apply fdg_sum_f_R0_ext. intros i _. ring.
Qed.

(* Bregman divergence of `phi` from `a` to `b`, matching the descent lemma's LHS. *)
Definition Dphi (a b : nat -> R) : R := phi (alongu a (svsub b a) 1) - phi a - Susc nR d Ccal Wq T a (svsub b a) 0.

Lemma Dphi_eq (a b : Vec) : Dphi a b = phi b - phi a - sdotp d (grad nR d Ccal Wq T a) (svsub b a).
Proof.
  unfold Dphi.
  rewrite (susc0_eq_gradpair a (svsub b a)).
  assert (Hend : phi (alongu a (svsub b a) 1) = phi b).
  { unfold phi. rewrite (Zpartvec_pointwise_eq nR d Ccal Wq T
                            (alongu a (svsub b a) 1) b (alongu_endpoint a b)).
    reflexivity. }
  rewrite Hend. reflexivity.
Qed.

Theorem descent_lower_pair (a b : Vec) :
  0 <= phi b - phi a - sdotp d (grad nR d Ccal Wq T a) (svsub b a).
Proof. rewrite <- Dphi_eq. unfold Dphi. exact (descent_lower a (svsub b a)). Qed.

Theorem descent_upper_pair (a b : Vec) :
  phi b - phi a - sdotp d (grad nR d Ccal Wq T a) (svsub b a) <= Lc * dotv d (svsub b a) (svsub b a) / 2.
Proof. rewrite <- Dphi_eq. unfold Dphi. exact (descent_upper a (svsub b a)). Qed.

Lemma dotv_eq_dotp (u v : nat -> R) : dotv d u v = sdotp d u v.
Proof. reflexivity. Qed.

(* --- `sdotp` bilinearity against a `svsub (v1) (vscal c v2)`-shaped second   --- *)
(* --- argument -- every fact `bregman_sharp` needs is one instance of this. --- *)

Lemma sdl_sum_opp (f : nat -> R) (m : nat) : sum_f_R0 (fun i => - f i) m = - sum_f_R0 f m.
Proof. induction m as [|m IH]; simpl; [reflexivity | rewrite IH; ring]. Qed.

Lemma dotp_lincomb (u v1 v2 : Vec) (c : R) :
  sdotp d u (fun i => v1 i - c * v2 i) = sdotp d u v1 - c * sdotp d u v2.
Proof.
  unfold sdotp.
  transitivity (sum_f_R0 (fun i => u i * v1 i - c * (u i * v2 i)) d).
  - apply fdg_sum_f_R0_ext. intros i _. ring.
  - rewrite fdg_sum_f_R0_minus. rewrite (fdg_sum_f_R0_scal (fun i => u i * v2 i) c d). reflexivity.
Qed.

Lemma dotp_lincomb_sq (v dg : Vec) (c : R) :
  sdotp d (fun i => c * dg i) (fun i => c * dg i) = c * c * sdotp d dg dg.
Proof.
  unfold sdotp.
  transitivity (sum_f_R0 (fun i => (c * c) * (dg i * dg i)) d).
  - apply fdg_sum_f_R0_ext. intros i _. ring.
  - rewrite (fdg_sum_f_R0_scal (fun i => dg i * dg i) (c * c) d). reflexivity.
Qed.

Lemma dotp_diff_eq_sq (ga gb dg : Vec) (Hdg : forall i, dg i = gb i - ga i) :
  sdotp d gb dg - sdotp d ga dg = sdotp d dg dg.
Proof.
  unfold sdotp.
  rewrite <- fdg_sum_f_R0_minus.
  transitivity (sum_f_R0 (fun i => dg i * dg i) d).
  - apply fdg_sum_f_R0_ext. intros i _. rewrite (Hdg i). ring.
  - reflexivity.
Qed.

(* the classical "g minimized at x" trick: sharpens `descent_lower_pair`'s   *)
(* plain `>= 0` to the quantitative cocoercivity-strength bound.             *)
Theorem bregman_sharp (a b : Vec) (HLc : 0 < Lc) :
  let dg := svsub (grad nR d Ccal Wq T b) (grad nR d Ccal Wq T a) in
  sdotp d dg dg / (2 * Lc) <= phi b - phi a - sdotp d (grad nR d Ccal Wq T a) (svsub b a).
Proof.
  intro dg.
  pose (w := fun i => b i - / Lc * dg i).
  assert (HA := descent_lower_pair a w).
  assert (HB := descent_upper_pair b w).
  assert (HwaEq : sdotp d (grad nR d Ccal Wq T a) (svsub w a)
                = sdotp d (grad nR d Ccal Wq T a) (svsub b a)
                  - / Lc * sdotp d (grad nR d Ccal Wq T a) dg).
  { unfold sdotp, svsub, w.
    transitivity (sum_f_R0 (fun i => grad nR d Ccal Wq T a i * (b i - a i)
                                      - / Lc * (grad nR d Ccal Wq T a i * dg i)) d).
    - apply fdg_sum_f_R0_ext. intros i _. ring.
    - rewrite fdg_sum_f_R0_minus.
      rewrite (fdg_sum_f_R0_scal (fun i => grad nR d Ccal Wq T a i * dg i) (/ Lc) d).
      reflexivity. }
  assert (HwbEq : sdotp d (grad nR d Ccal Wq T b) (svsub w b)
                = - / Lc * sdotp d (grad nR d Ccal Wq T b) dg).
  { unfold sdotp, svsub, w.
    transitivity (sum_f_R0 (fun i => (- / Lc) * (grad nR d Ccal Wq T b i * dg i)) d).
    - apply fdg_sum_f_R0_ext. intros i _. ring.
    - rewrite (fdg_sum_f_R0_scal (fun i => grad nR d Ccal Wq T b i * dg i) (- / Lc) d).
      reflexivity. }
  assert (HwbSq : dotv d (svsub w b) (svsub w b) = / Lc * / Lc * sdotp d dg dg).
  { unfold dotv, svsub, w.
    transitivity (sum_f_R0 (fun i => (/ Lc * / Lc) * (dg i * dg i)) d).
    - apply fdg_sum_f_R0_ext. intros i _. ring.
    - rewrite (fdg_sum_f_R0_scal (fun i => dg i * dg i) (/ Lc * / Lc) d). unfold sdotp. reflexivity. }
  assert (Hdiff : sdotp d (grad nR d Ccal Wq T b) dg - sdotp d (grad nR d Ccal Wq T a) dg
                = sdotp d dg dg).
  { apply dotp_diff_eq_sq. intro i. unfold dg, svsub. reflexivity. }
  rewrite HwaEq in HA.
  rewrite HwbEq, HwbSq in HB.
  assert (HLc2 : Lc <> 0) by lra.
  assert (Hexpand : Lc * (/ Lc * / Lc * sdotp d dg dg) / 2 = / (2 * Lc) * sdotp d dg dg).
  { field. exact HLc2. }
  rewrite Hexpand in HB.
  assert (Hgoal_eq : sdotp d dg dg / (2 * Lc) = / (2 * Lc) * sdotp d dg dg) by (unfold Rdiv; ring).
  rewrite Hgoal_eq.
  assert (HfinalRel : / Lc * sdotp d (grad nR d Ccal Wq T b) dg - / Lc * sdotp d (grad nR d Ccal Wq T a) dg
                     = / (2 * Lc) * sdotp d dg dg + / (2 * Lc) * sdotp d dg dg).
  { rewrite <- Hdiff. field. exact HLc2. }
  lra.
Qed.

(* --- [5] payoff: `cocoercive_gradient`'s EXACT statement shape, for THIS  --- *)
(* --- project's own field, general dimension and region count.            --- *)

Theorem satiated_cocoercive (x y : Vec) (HLc : 0 < Lc) :
  sdotp d (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y)) (svsub x y)
  >= (1 / Lc) * sdotp d (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y))
                       (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y)).
Proof.
  assert (H1 := bregman_sharp y x HLc).
  assert (H2 := bregman_sharp x y HLc).
  simpl in H1, H2.
  assert (Hneg : sdotp d (grad nR d Ccal Wq T x) (svsub y x)
               = - sdotp d (grad nR d Ccal Wq T x) (svsub x y)).
  { unfold sdotp, svsub.
    transitivity (sum_f_R0 (fun i => - (grad nR d Ccal Wq T x i * (x i - y i))) d).
    - apply fdg_sum_f_R0_ext. intros i _. ring.
    - apply sdl_sum_opp. }
  assert (Hsame : sdotp d (svsub (grad nR d Ccal Wq T y) (grad nR d Ccal Wq T x))
                        (svsub (grad nR d Ccal Wq T y) (grad nR d Ccal Wq T x))
                = sdotp d (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y))
                        (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y))).
  { unfold sdotp, svsub. apply fdg_sum_f_R0_ext. intros i _. ring. }
  assert (Hcombine : sdotp d (grad nR d Ccal Wq T x) (svsub x y)
                      - sdotp d (grad nR d Ccal Wq T y) (svsub x y)
                    = sdotp d (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y)) (svsub x y)).
  { unfold sdotp, svsub. rewrite <- fdg_sum_f_R0_minus. apply fdg_sum_f_R0_ext. intros i _. ring. }
  assert (HLc0 : Lc <> 0) by lra.
  assert (Hhalf : / (2 * Lc) + / (2 * Lc) = / Lc) by (field; exact HLc0).
  rewrite Hneg in H2.
  rewrite Hsame in H2.
  assert (Hbridge : (1 / Lc) * sdotp d (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y))
                                (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y))
                   = sdotp d (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y))
                            (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y)) / (2 * Lc)
                     + sdotp d (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y))
                              (svsub (grad nR d Ccal Wq T x) (grad nR d Ccal Wq T y)) / (2 * Lc)).
  { field. exact HLc0. }
  rewrite Hbridge.
  rewrite <- Hcombine.
  lra.
Qed.

End SatiatedDescentLemma.
