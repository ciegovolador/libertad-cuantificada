(**********************************************************************)
(* SatiatedGradientMonotone.v                                          *)
(*                                                                      *)
(* Proves, for THIS project's own concrete field (Definicion 1, general *)
(* dimension, general region count), the mathematical content of        *)
(* `monotone_gradient` (BaillonHaddadSatiatedConvergence.v`'s            *)
(* ExpansiveBranch hypothesis, Observacion 11's c>0 branch) -- not as     *)
(* an imported classical fact but derived from the field's own softmax   *)
(* weights, via a route that avoids the heavier matrix-Jacobian/         *)
(* vector_TFC machinery (JacobianSegmentIntegralBound.v's technique)     *)
(* entirely.                                                            *)
(*                                                                       *)
(* THE ROUTE (worked by hand first: sources/observacion11-cocoercividad- *)
(* desde-hessiano-2026-08-27.md):                                        *)
(*   grad phi(p) = Wq^T * Cbar(p) / T, Cbar(p) := the field's weighted    *)
(*   average of C at p (`behaviorvec` with Vcal := Ccal, the self-        *)
(*   covariance case of `FluctuationDissipationGeneralDirection.v`'s own  *)
(*   field). monotone_gradient wants                                     *)
(*   <grad phi(y) - grad phi(x), y-x> >= 0. Set u := y-x, w := fdg_mv Wq u.   *)
(*   By the adjoint identity <Wq^T v, u> = <v, Wq u> = <v,w>, this is     *)
(*     <Cbar(y) - Cbar(x), w> / T >= 0.                                  *)
(*   THE KEY OBSERVATION: `Susc p0 u t`, a quantity                      *)
(*   `FluctuationDissipationGeneralDirection.v` ALREADY defines and       *)
(*   already proves `Susc p0 u t0 = sum_j weightvec(alongu p0 u t0) j *   *)
(*   (Ctilde p0 u j / T)` (`Susc_eq_weighted_avg`) -- with `Ctilde p0 u j  *)
(*   = dotv (fdg_mv Wq u) (Ccal j) = dotv w (Ccal j)` when the test vector w  *)
(*   IS `fdg_mv Wq u` (the same u the line runs along) -- IS, up to this      *)
(*   identification, EXACTLY `<w, Cbar(alongu p0 u t)> / T`, i.e. exactly *)
(*   the scalar function whose t=0-vs-t=1 comparison is the target.       *)
(*   `Susc`'s own derivative (a NEW computation here, differentiating its  *)
(*   `Susc_eq_weighted_avg` closed form via `weight_along_deriv`, which    *)
(*   IS already stated at general t0) collapses, by PURE ALGEBRA          *)
(*   (expand a square -- the same "weighted variance >= 0" idiom this      *)
(*   project already uses everywhere: SatiatedConvexity.v's `wcov_psd`,    *)
(*   PopoviciuVarianceBound.v, etc.), to a weighted-variance-of-Ctilde      *)
(*   term, manifestly >= 0 -- NO Cauchy-Schwarz needed. So `Susc` is        *)
(*   non-decreasing on [0,1] (`derive_increasing_interv_var`, Coq.Reals'   *)
(*   MVT, standard library, NOT re-derived), giving `Susc ... 0 <= Susc    *)
(*   ... 1` directly -- exactly the target inequality after unwinding      *)
(*   `Susc_eq_weighted_avg` at both endpoints.                            *)
(*                                                                        *)
(* HONEST SCOPE: proves the concrete mathematical fact, general dimension *)
(* and region count, for THIS project's own field -- genuinely for the    *)
(* real object, not an abstract stand-in, and not requiring vector_TFC/   *)
(* RiemannInt at all (pure 1D Ranalysis). Does NOT literally instantiate   *)
(* `BaillonHaddadSatiatedConvergence.v`'s abstract `monotone_gradient`     *)
(* Hypothesis (that file's `Vec`/`dotp` convention and this one's          *)
(* `nat -> R`/`dotv` are the same underlying objects, but wiring the two    *)
(* Sections together -- matching dimension parameters, translating         *)
(* `grad` into that file's exact shape -- is a small remaining connection, *)
(* not attempted here). Does NOT close `cocoercive_gradient` (the c<0      *)
(* branch needs the STRONGER cross-term bound from                         *)
(* `coq/theories_native/HessianOperatorMonotone.v`, ported to WASM --       *)
(* separate, harder, still open per the sources doc).                      *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/SatiatedGradientMonotone.v`.                  *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Open Scope R_scope.

Section SatiatedGradientMonotone.

Variable nR : nat.
Variable d : nat.
Variable Ccal : nat -> nat -> R.
Variable Wq : nat -> nat -> R.
Variable T : R.
Hypothesis HT : T > 0.

(* Double-sum index swap -- not exported by FluctuationDissipationGeneralDirection.v
   (which doesn't need it), re-derived locally rather than importing a second file
   for one lemma (same collision-avoidance convention as PsdRepeller.v/
   BaillonHaddadSatiatedConvergence.v elsewhere in this project). Identical to
   BendixsonGeneralDim.v's own `sum_f_R0_swap`. *)
Lemma sum_f_R0_swap (f : nat -> nat -> R) (k m : nat) :
  sum_f_R0 (fun i => sum_f_R0 (fun j => f i j) m) k
  = sum_f_R0 (fun j => sum_f_R0 (fun i => f i j) k) m.
Proof.
  induction k as [|k IH]; simpl.
  - apply fdg_sum_f_R0_ext. intros j _. reflexivity.
  - rewrite IH. rewrite <- fdg_sum_f_R0_plus. apply fdg_sum_f_R0_ext. intros j _. reflexivity.
Qed.

(* --- Susc's own derivative, at any t0, along any direction u --- *)

Lemma Susc_deriv (p0 u : nat -> R) (t0 : R) :
  derivable_pt_lim (fun t => Susc nR d Ccal Wq T p0 u t) t0
    (sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                         * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                         * (Ctilde d Ccal Wq p0 u j / T)) nR).
Proof.
  apply (derivable_pt_lim_pointwise_eq
           (fun t => sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t) j
                                         * (Ctilde d Ccal Wq p0 u j / T)) nR)).
  - intro t. symmetry. exact (Susc_eq_weighted_avg nR d Ccal Wq T p0 u t).
  - apply (sum_f_R0_derivable
             (fun j t => weightvec nR d Ccal Wq T (alongu p0 u t) j * (Ctilde d Ccal Wq p0 u j / T))
             (fun j t => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                          * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                          * (Ctilde d Ccal Wq p0 u j / T))
             t0 nR).
    intros j _.
    assert (H := weight_along_deriv nR d Ccal Wq T HT p0 u j t0).
    assert (Hm : derivable_pt_lim
                   (fun t => weightvec nR d Ccal Wq T (alongu p0 u t) j * (Ctilde d Ccal Wq p0 u j / T)) t0
                   (weightvec nR d Ccal Wq T (alongu p0 u t0) j
                    * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                    * (Ctilde d Ccal Wq p0 u j / T))).
    { apply (derivable_pt_lim_pointwise_eq
               (fun t => (weightvec nR d Ccal Wq T (alongu p0 u t) j) * (Ctilde d Ccal Wq p0 u j / T))).
      - intro t. reflexivity.
      - assert (Hmm := derivable_pt_lim_mult
                          (fun t => weightvec nR d Ccal Wq T (alongu p0 u t) j)
                          (fun _ => Ctilde d Ccal Wq p0 u j / T) t0
                          (weightvec nR d Ccal Wq T (alongu p0 u t0) j
                           * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0))
                          0 H (derivable_pt_lim_const (Ctilde d Ccal Wq p0 u j / T) t0)).
        simpl in Hmm.
        replace (weightvec nR d Ccal Wq T (alongu p0 u t0) j
                 * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                 * (Ctilde d Ccal Wq p0 u j / T) + weightvec nR d Ccal Wq T (alongu p0 u t0) j * 0)
          with (weightvec nR d Ccal Wq T (alongu p0 u t0) j
                * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                * (Ctilde d Ccal Wq p0 u j / T)) in Hmm by ring.
        exact Hmm. }
    exact Hm.
Qed.

(* --- weightvec is always strictly positive: needed for the sum-of- --- *)
(* --- squares argument below (weights, not just any reals). ---      --- *)

Lemma sum_f_R0_nonneg (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f k.
Proof.
  induction k as [|k IH]; intro Hnn; simpl.
  - apply Hnn; lia.
  - apply Rplus_le_le_0_compat; [apply IH; intros; apply Hnn; lia | apply Hnn; lia].
Qed.

Lemma weightvec_pos (p0 : nat -> R) (i : nat) : 0 < weightvec nR d Ccal Wq T p0 i.
Proof.
  unfold weightvec.
  apply Rdiv_lt_0_compat.
  - apply (expwvec_pos d Ccal Wq T p0 i).
  - apply (Zpartvec_pos nR d Ccal Wq T p0).
Qed.

(* --- the derivative is a weighted-variance term: >= 0, pure algebra, --- *)
(* --- same "expand a square" idiom as this project's other weighted   --- *)
(* --- variance non-negativity results (SatiatedConvexity.v's          --- *)
(* --- wcov_psd, PopoviciuVarianceBound.v). ---                        --- *)

Lemma weightvec_sum1 (p0 : nat -> R) :
  sum_f_R0 (fun j => weightvec nR d Ccal Wq T p0 j) nR = 1.
Proof.
  assert (H : sum_f_R0 (fun j => weightvec nR d Ccal Wq T p0 j) nR
            = sum_f_R0 (expwvec d Ccal Wq T p0) nR / Zpartvec nR d Ccal Wq T p0).
  { unfold Rdiv.
    rewrite (fdg_sum_f_R0_ext (fun j => weightvec nR d Ccal Wq T p0 j)
                           (fun j => / Zpartvec nR d Ccal Wq T p0 * expwvec d Ccal Wq T p0 j) nR)
      by (intros j _; unfold weightvec, Rdiv; ring).
    rewrite (fdg_sum_f_R0_scal (expwvec d Ccal Wq T p0) (/ Zpartvec nR d Ccal Wq T p0) nR).
    ring. }
  rewrite H.
  apply Rinv_r. apply Rgt_not_eq. apply (Zpartvec_pos nR d Ccal Wq T p0).
Qed.

Lemma Susc_deriv_nonneg (p0 u : nat -> R) (t0 : R) :
  0 <= sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                           * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                           * (Ctilde d Ccal Wq p0 u j / T)) nR.
Proof.
  assert (Hs : Susc nR d Ccal Wq T p0 u t0
             = sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                   * (Ctilde d Ccal Wq p0 u j / T)) nR).
  { exact (Susc_eq_weighted_avg nR d Ccal Wq T p0 u t0). }
  assert (Hw1 : sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j) nR = 1)
    by (apply weightvec_sum1).
  assert (Hz : sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                   * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)) nR
             = 0).
  { assert (Hexp : sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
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
    rewrite Hws, Hw1. ring. }
  assert (Hsq : sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                    * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                                    * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)) nR
              = sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                    * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                                    * (Ctilde d Ccal Wq p0 u j / T)) nR
                - Susc nR d Ccal Wq T p0 u t0
                  * sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                                        * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)) nR).
  { assert (He : sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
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
    rewrite He, fdg_sum_f_R0_minus, fdg_sum_f_R0_scal. reflexivity. }
  rewrite Hz, Rmult_0_r, Rminus_0_r in Hsq.
  rewrite <- Hsq.
  apply sum_f_R0_nonneg.
  intros j _.
  rewrite Rmult_assoc.
  assert (Hw0 := weightvec_pos (alongu p0 u t0) j).
  assert (Hsqr : 0 <= (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                       * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0))
    by (apply Rle_0_sqr).
  apply Rmult_le_pos; lra.
Qed.

(* --- assemble: Susc is non-decreasing on [0,1], via Coq.Reals' own --- *)
(* --- 1D monotonicity-from-nonneg-derivative theorem (Ranalysis/MVT, --- *)
(* --- standard library, not re-derived). ---                         --- *)

Theorem susc_nondecreasing (p0 u : nat -> R) :
  Susc nR d Ccal Wq T p0 u 0 <= Susc nR d Ccal Wq T p0 u 1.
Proof.
  assert (Hder : derivable (fun t => Susc nR d Ccal Wq T p0 u t)).
  { intro t0. exists (sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu p0 u t0) j
                         * (Ctilde d Ccal Wq p0 u j / T - Susc nR d Ccal Wq T p0 u t0)
                         * (Ctilde d Ccal Wq p0 u j / T)) nR).
    exact (Susc_deriv p0 u t0). }
  apply (derive_increasing_interv_var 0 1 (fun t => Susc nR d Ccal Wq T p0 u t) Hder Rlt_0_1);
    try lra.
  intros t0 _.
  assert (Heq := proj2 (derive_pt_eq (fun t => Susc nR d Ccal Wq T p0 u t) t0 _ (Hder t0))
                   (Susc_deriv p0 u t0)).
  rewrite Heq.
  exact (Susc_deriv_nonneg p0 u t0).
Qed.

(* --- pointwise-equal vectors give the same field quantities: a       --- *)
(* --- cascade of congruence lemmas, same "pointwise, not functional   --- *)
(* --- extensionality" idiom as `derivable_pt_lim_pointwise_eq` above,  --- *)
(* --- needed to collapse `alongu x u 0` back down to the plain `x`.    --- *)

Lemma mv_pointwise_eq (M : nat -> nat -> R) (p q : nat -> R) :
  (forall m, p m = q m) -> forall k, fdg_mv d M p k = fdg_mv d M q k.
Proof.
  intros Hpq k. unfold fdg_mv. apply fdg_sum_f_R0_ext. intros l _. rewrite Hpq. reflexivity.
Qed.

Lemma alphavec_pointwise_eq (p q : nat -> R) :
  (forall m, p m = q m) -> forall i, alphavec d Ccal Wq p i = alphavec d Ccal Wq q i.
Proof.
  intros Hpq i. unfold alphavec, dotv. apply fdg_sum_f_R0_ext. intros l _.
  rewrite (mv_pointwise_eq Wq p q Hpq l). reflexivity.
Qed.

Lemma expwvec_pointwise_eq (p q : nat -> R) :
  (forall m, p m = q m) -> forall i, expwvec d Ccal Wq T p i = expwvec d Ccal Wq T q i.
Proof.
  intros Hpq i. unfold expwvec. rewrite (alphavec_pointwise_eq p q Hpq i). reflexivity.
Qed.

Lemma Zpartvec_pointwise_eq (p q : nat -> R) :
  (forall m, p m = q m) -> Zpartvec nR d Ccal Wq T p = Zpartvec nR d Ccal Wq T q.
Proof.
  intro Hpq. unfold Zpartvec. apply fdg_sum_f_R0_ext. intros i _.
  exact (expwvec_pointwise_eq p q Hpq i).
Qed.

Lemma weightvec_pointwise_eq (p q : nat -> R) :
  (forall m, p m = q m) -> forall i, weightvec nR d Ccal Wq T p i = weightvec nR d Ccal Wq T q i.
Proof.
  intros Hpq i. unfold weightvec.
  rewrite (expwvec_pointwise_eq p q Hpq i), (Zpartvec_pointwise_eq p q Hpq).
  reflexivity.
Qed.

Lemma behaviorvec_pointwise_eq (Vcal : nat -> nat -> R) (p q : nat -> R) :
  (forall m, p m = q m) -> forall k, behaviorvec nR d Ccal Vcal Wq T p k = behaviorvec nR d Ccal Vcal Wq T q k.
Proof.
  intros Hpq k. unfold behaviorvec. apply fdg_sum_f_R0_ext. intros i _.
  rewrite (weightvec_pointwise_eq p q Hpq i). reflexivity.
Qed.

Lemma alongu0 (p0 u : nat -> R) (m : nat) : alongu p0 u 0 m = p0 m.
Proof. unfold alongu. ring. Qed.

(* --- the payoff: <grad phi(y) - grad phi(x), y-x> >= 0, `grad phi`     --- *)
(* --- exactly `fdg_mv Wq (behaviorvec ... at p) / T` (Lemma 1 / Lemma 4 of  --- *)
(* --- sources/umbral-rapido-lento-cierre-regimen-saciado.md), `y := x+u`.--- *)

Theorem satiated_gradient_monotone (x u : nat -> R) :
  dotv d (fdg_mv d Wq u)
    (fun k => (behaviorvec nR d Ccal Ccal Wq T (alongu x u 1) k
               - behaviorvec nR d Ccal Ccal Wq T x k) / T)
  >= 0.
Proof.
  assert (H01 := susc_nondecreasing x u).
  assert (E0 := Susc_eq_weighted_avg nR d Ccal Wq T x u 0).
  assert (E1 := Susc_eq_weighted_avg nR d Ccal Wq T x u 1).
  assert (Key : forall (t : R),
            sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu x u t) j * (Ctilde d Ccal Wq x u j / T)) nR
            = dotv d (fdg_mv d Wq u) (behaviorvec nR d Ccal Ccal Wq T (alongu x u t)) / T).
  { intro t. unfold Ctilde, behaviorvec. unfold dotv.
    rewrite (fdg_sum_f_R0_ext
               (fun j => weightvec nR d Ccal Wq T (alongu x u t) j
                         * (sum_f_R0 (fun k => (fdg_mv d Wq u) k * Ccal j k) d / T))
               (fun j => (weightvec nR d Ccal Wq T (alongu x u t) j / T)
                         * sum_f_R0 (fun k => (fdg_mv d Wq u) k * Ccal j k) d) nR)
      by (intros j _; unfold Rdiv; ring).
    rewrite (fdg_sum_f_R0_ext
               (fun j => (weightvec nR d Ccal Wq T (alongu x u t) j / T)
                         * sum_f_R0 (fun k => (fdg_mv d Wq u) k * Ccal j k) d)
               (fun j => sum_f_R0 (fun k => (weightvec nR d Ccal Wq T (alongu x u t) j / T)
                                             * ((fdg_mv d Wq u) k * Ccal j k)) d) nR)
      by (intros j _; rewrite fdg_sum_f_R0_scal; reflexivity).
    rewrite (sum_f_R0_swap
               (fun j k => (weightvec nR d Ccal Wq T (alongu x u t) j / T) * ((fdg_mv d Wq u) k * Ccal j k))
               nR d).
    rewrite (fdg_sum_f_R0_ext
               (fun k => sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu x u t) j / T
                                             * ((fdg_mv d Wq u) k * Ccal j k)) nR)
               (fun k => (fdg_mv d Wq u) k
                         * (sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu x u t) j * Ccal j k) nR)
                         / T) d).
    - rewrite (fdg_sum_f_R0_ext
                 (fun k => (fdg_mv d Wq u) k
                           * sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu x u t) j * Ccal j k) nR
                           / T)
                 (fun k => / T * ((fdg_mv d Wq u) k
                           * sum_f_R0 (fun j => weightvec nR d Ccal Wq T (alongu x u t) j * Ccal j k) nR))
                 d)
        by (intros k0 _; unfold Rdiv; ring).
      rewrite fdg_sum_f_R0_scal. unfold Rdiv. ring.
    - intros k0 _.
      rewrite (fdg_sum_f_R0_ext
                 (fun j => weightvec nR d Ccal Wq T (alongu x u t) j / T * ((fdg_mv d Wq u) k0 * Ccal j k0))
                 (fun j => ((fdg_mv d Wq u) k0 * / T)
                           * (weightvec nR d Ccal Wq T (alongu x u t) j * Ccal j k0)) nR)
        by (intros j _; unfold Rdiv; ring).
      rewrite fdg_sum_f_R0_scal.
      unfold Rdiv. ring.
  }
  assert (K0 := Key 0). assert (K1 := Key 1).
  assert (P0 : Susc nR d Ccal Wq T x u 0
             = dotv d (fdg_mv d Wq u) (behaviorvec nR d Ccal Ccal Wq T (alongu x u 0)) / T)
    by (rewrite E0; exact K0).
  assert (P1 : Susc nR d Ccal Wq T x u 1
             = dotv d (fdg_mv d Wq u) (behaviorvec nR d Ccal Ccal Wq T (alongu x u 1)) / T)
    by (rewrite E1; exact K1).
  rewrite P0, P1 in H01.
  assert (Hcollapse : dotv d (fdg_mv d Wq u) (behaviorvec nR d Ccal Ccal Wq T (alongu x u 0))
                     = dotv d (fdg_mv d Wq u) (behaviorvec nR d Ccal Ccal Wq T x)).
  { unfold dotv. apply fdg_sum_f_R0_ext. intros k0 _.
    rewrite (behaviorvec_pointwise_eq Ccal (alongu x u 0) x (alongu0 x u) k0).
    reflexivity. }
  rewrite Hcollapse in H01.
  assert (Hgoal : dotv d (fdg_mv d Wq u)
                   (fun k => (behaviorvec nR d Ccal Ccal Wq T (alongu x u 1) k
                              - behaviorvec nR d Ccal Ccal Wq T x k) / T)
                = dotv d (fdg_mv d Wq u) (behaviorvec nR d Ccal Ccal Wq T (alongu x u 1)) / T
                  - dotv d (fdg_mv d Wq u) (behaviorvec nR d Ccal Ccal Wq T x) / T).
  { unfold dotv.
    rewrite (fdg_sum_f_R0_ext
               (fun k => (fdg_mv d Wq u) k
                         * ((behaviorvec nR d Ccal Ccal Wq T (alongu x u 1) k
                             - behaviorvec nR d Ccal Ccal Wq T x k) / T))
               (fun k => (fdg_mv d Wq u) k * behaviorvec nR d Ccal Ccal Wq T (alongu x u 1) k / T
                         - (fdg_mv d Wq u) k * behaviorvec nR d Ccal Ccal Wq T x k / T) d)
      by (intros k0 _; unfold Rdiv; ring).
    rewrite fdg_sum_f_R0_minus.
    rewrite (fdg_sum_f_R0_ext
               (fun k => (fdg_mv d Wq u) k * behaviorvec nR d Ccal Ccal Wq T (alongu x u 1) k / T)
               (fun k => / T * ((fdg_mv d Wq u) k * behaviorvec nR d Ccal Ccal Wq T (alongu x u 1) k))
               d) by (intros k0 _; unfold Rdiv; ring).
    rewrite (fdg_sum_f_R0_ext
               (fun k => (fdg_mv d Wq u) k * behaviorvec nR d Ccal Ccal Wq T x k / T)
               (fun k => / T * ((fdg_mv d Wq u) k * behaviorvec nR d Ccal Ccal Wq T x k))
               d) by (intros k0 _; unfold Rdiv; ring).
    rewrite !fdg_sum_f_R0_scal. unfold Rdiv. ring.
  }
  rewrite Hgoal. lra.
Qed.

End SatiatedGradientMonotone.
