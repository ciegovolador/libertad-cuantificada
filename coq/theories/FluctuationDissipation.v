(*
 * Fluctuation-dissipation / linear response for attention (Definicion 1).
 * Corresponds to sources/fluctuation-dissipation-linear-response.md.
 *
 * Scalar instance, mirroring FieldTheory.v: N is a real scalar, C : nat -> R
 * are the fixed "keys", V : nat -> R the fixed "values", alpha(N) i := N * C i
 * (the scalar contraction of <N, C_i>). Proves the fluctuation-dissipation /
 * linear-response identity (Kubo, 1957):
 *
 *   d(behavior)/dN |_{N0} = (1/T) * ( Sum_i w_i V_i C_i - behavior(N0) * Sum_i w_i C_i )
 *
 * i.e. the sensitivity of the conducta to the necesidad is exactly (1/T)
 * times the covariance, under the attention distribution w, between the
 * values V and the keys C.
 *)

Require Import Reals Lra.
Open Scope R_scope.

Section FluctuationDissipation.

Variable n : nat.
Variable C : nat -> R.
Variable V : nat -> R.
Variable T : R.
Hypothesis HT : T > 0.

Lemma Tne : T <> 0.
Proof. apply Rgt_not_eq. exact HT. Qed.

(* --- generic helper lemmas on sum_f_R0 (mirrors FieldTheory.v/PriceAttention.v) --- *)

Lemma sum_f_R0_scal (f : nat -> R) (c : R) (m : nat) :
  sum_f_R0 (fun i => c * f i) m = c * sum_f_R0 f m.
Proof. induction m as [| m IH]; simpl; [reflexivity | rewrite IH; ring]. Qed.

Lemma sum_f_R0_plus (f g : nat -> R) (m : nat) :
  sum_f_R0 (fun i => f i + g i) m = sum_f_R0 f m + sum_f_R0 g m.
Proof. induction m as [| m IH]; simpl; [reflexivity | rewrite IH; ring]. Qed.

Lemma sum_f_R0_minus (f g : nat -> R) (m : nat) :
  sum_f_R0 (fun i => f i - g i) m = sum_f_R0 f m - sum_f_R0 g m.
Proof. induction m as [| m IH]; simpl; [reflexivity | rewrite IH; ring]. Qed.

Lemma sum_f_R0_ext (f g : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> f i = g i) -> sum_f_R0 f m = sum_f_R0 g m.
Proof.
  induction m as [| m IH]; intro Hfg.
  - simpl. apply Hfg, le_n.
  - simpl. rewrite IH, (Hfg (S m) (le_n _)).
    + reflexivity.
    + intros i Hi. apply Hfg, le_S, Hi.
Qed.

(* --- derivative of a finite sum is the sum of derivatives --- *)

Lemma sum_f_R0_derivable (f f' : nat -> R -> R) (x0 : R) (m : nat) :
  (forall i, (i <= m)%nat -> derivable_pt_lim (f i) x0 (f' i x0)) ->
  derivable_pt_lim (fun x => sum_f_R0 (fun i => f i x) m) x0
                    (sum_f_R0 (fun i => f' i x0) m).
Proof.
  induction m as [| m IH]; intro Hd.
  - simpl. apply Hd, le_n.
  - simpl. apply derivable_pt_lim_plus.
    + apply IH. intros i Hi. apply Hd, le_S, Hi.
    + apply Hd, le_n.
Qed.

(* --- Definicion 1's objects, N now a variable --- *)

Definition alpha (N : R) (i : nat) : R := N * C i.
Definition expw (N : R) (i : nat) : R := exp (alpha N i / T).

Lemma expw_pos : forall N i, expw N i > 0.
Proof. intros N i. unfold expw. apply exp_pos. Qed.

Definition Zpart (N : R) : R := sum_f_R0 (expw N) n.

Lemma sum_f_R0_pos (f : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> f i > 0) -> sum_f_R0 f m > 0.
Proof.
  induction m as [| m IH]; intro Hf.
  - simpl. apply Hf, le_n.
  - simpl. assert (f (S m) > 0) by (apply Hf, le_n).
    assert (sum_f_R0 f m > 0) by (apply IH; intros i Hi; apply Hf, le_S, Hi).
    lra.
Qed.

Lemma Zpart_pos : forall N, Zpart N > 0.
Proof. intro N. apply sum_f_R0_pos. intros i _. apply expw_pos. Qed.

Definition weight (N : R) (i : nat) : R := expw N i / Zpart N.
Definition behavior (N : R) : R := sum_f_R0 (fun i => weight N i * V i) n.

(* --- linear/chain-rule derivatives --- *)

Lemma lin_deriv (c N0 : R) : derivable_pt_lim (fun N => N * c) N0 c.
Proof.
  assert (H : derivable_pt_lim (fun N => N * c) N0 (1 * c + N0 * 0)).
  { apply derivable_pt_lim_mult.
    - apply derivable_pt_lim_id.
    - apply derivable_pt_lim_const. }
  replace (1 * c + N0 * 0) with c in H by ring.
  exact H.
Qed.

Lemma alphaT_deriv (N0 : R) (i : nat) :
  derivable_pt_lim (fun N => alpha N i / T) N0 (C i / T).
Proof.
  unfold alpha.
  pose proof (derivable_pt_lim_div (fun N => N * C i) (fun _ => T) N0 (C i) 0
                (lin_deriv (C i) N0) (derivable_pt_lim_const T N0) Tne) as H.
  simpl in H.
  match type of H with
  | derivable_pt_lim _ _ ?d => replace d with (C i / T) in H
      by (unfold Rsqr; field; exact Tne)
  end.
  exact H.
Qed.

Lemma expw_deriv (N0 : R) (i : nat) :
  derivable_pt_lim (fun N => expw N i) N0 (C i / T * expw N0 i).
Proof.
  pose proof (derivable_pt_lim_comp (fun N => alpha N i / T) exp N0
                (C i / T) (exp (alpha N0 i / T))
                (alphaT_deriv N0 i) (derivable_pt_lim_exp (alpha N0 i / T))) as H.
  simpl in H.
  unfold expw.
  match type of H with
  | derivable_pt_lim _ _ ?d => replace d with (C i / T * exp (alpha N0 i / T)) in H by ring
  end.
  exact H.
Qed.

Lemma Zpart_deriv (N0 : R) :
  derivable_pt_lim Zpart N0 (sum_f_R0 (fun i => C i / T * expw N0 i) n).
Proof.
  unfold Zpart.
  apply (sum_f_R0_derivable (fun i x => expw x i) (fun i x => C i / T * expw x i) N0 n).
  intros i _. apply expw_deriv.
Qed.

(* --- weight's derivative, in raw (quotient-rule) form --- *)

Definition Susc (N0 : R) : R := sum_f_R0 (fun j => C j / T * expw N0 j) n / Zpart N0.

Lemma weight_deriv_algebra (N0 : R) (i : nat) :
  (C i / T * expw N0 i * Zpart N0
   - expw N0 i * sum_f_R0 (fun j => C j / T * expw N0 j) n) / (Zpart N0 * Zpart N0)
  = weight N0 i * (C i / T - Susc N0).
Proof.
  assert (HZ : Zpart N0 <> 0) by (apply Rgt_not_eq, Zpart_pos).
  unfold weight, Susc.
  field.
  split; [exact HZ | exact Tne].
Qed.

Lemma weight_deriv (N0 : R) (i : nat) :
  derivable_pt_lim (fun N => weight N i) N0 (weight N0 i * (C i / T - Susc N0)).
Proof.
  pose proof (derivable_pt_lim_div (fun N => expw N i) Zpart N0
                (C i / T * expw N0 i) (sum_f_R0 (fun j => C j / T * expw N0 j) n)
                (expw_deriv N0 i) (Zpart_deriv N0) (Rgt_not_eq _ _ (Zpart_pos N0)))
    as H.
  simpl in H.
  rewrite <- (weight_deriv_algebra N0 i).
  replace ((C i / T * expw N0 i * Zpart N0
            - sum_f_R0 (fun j => C j / T * expw N0 j) n * expw N0 i) / (Zpart N0)²)
    with ((C i / T * expw N0 i * Zpart N0
           - expw N0 i * sum_f_R0 (fun j => C j / T * expw N0 j) n)
          / (Zpart N0 * Zpart N0)) in H.
  - exact H.
  - unfold Rsqr. field. split; [exact Tne | apply Rgt_not_eq, Zpart_pos].
Qed.

(* --- Susc is exactly the w-average of C/T --- *)

Lemma Susc_eq_weighted_avg (N0 : R) :
  Susc N0 = sum_f_R0 (fun j => weight N0 j * (C j / T)) n.
Proof.
  unfold Susc.
  rewrite (sum_f_R0_ext (fun j => weight N0 j * (C j / T))
                         (fun j => / Zpart N0 * (C j / T * expw N0 j)) n).
  - rewrite sum_f_R0_scal. unfold Rdiv. ring.
  - intros j _. unfold weight, Rdiv. ring.
Qed.

(* --- behavior's derivative --- *)

Theorem fluctuation_dissipation (N0 : R) :
  derivable_pt_lim behavior N0
    ((sum_f_R0 (fun i => weight N0 i * V i * C i) n
      - behavior N0 * sum_f_R0 (fun j => weight N0 j * C j) n) / T).
Proof.
  unfold behavior at 1.
  assert (Hraw : derivable_pt_lim (fun N => sum_f_R0 (fun i => weight N i * V i) n) N0
                   (sum_f_R0 (fun i => weight N0 i * (C i / T - Susc N0) * V i) n)).
  { apply (sum_f_R0_derivable (fun i N => weight N i * V i)
             (fun i N => weight N i * (C i / T - Susc N) * V i) N0 n).
    intros i _.
    assert (H := weight_deriv N0 i).
    assert (Hm : derivable_pt_lim (fun N => weight N i * V i) N0
                   (weight N0 i * (C i / T - Susc N0) * V i + weight N0 i * 0)).
    { apply derivable_pt_lim_mult.
      - exact H.
      - apply derivable_pt_lim_const. }
    replace (weight N0 i * (C i / T - Susc N0) * V i + weight N0 i * 0)
      with (weight N0 i * (C i / T - Susc N0) * V i) in Hm by ring.
    exact Hm. }
  assert (Hpt : sum_f_R0 (fun i => weight N0 i * (C i / T - Susc N0) * V i) n
                = sum_f_R0 (fun i => weight N0 i * V i * C i / T) n
                  - sum_f_R0 (fun i => Susc N0 * (weight N0 i * V i)) n).
  { rewrite <- sum_f_R0_minus.
    apply sum_f_R0_ext.
    intros i _. unfold Rdiv. ring. }
  assert (H1 : sum_f_R0 (fun i => weight N0 i * V i * C i / T) n
               = sum_f_R0 (fun i => weight N0 i * V i * C i) n / T).
  { rewrite (sum_f_R0_ext (fun i => weight N0 i * V i * C i / T)
                           (fun i => / T * (weight N0 i * V i * C i)) n).
    - rewrite sum_f_R0_scal. unfold Rdiv. ring.
    - intros i _. unfold Rdiv. ring. }
  assert (H2 : sum_f_R0 (fun i => Susc N0 * (weight N0 i * V i)) n
               = Susc N0 * behavior N0).
  { unfold behavior. rewrite sum_f_R0_scal. reflexivity. }
  assert (H3 : Susc N0 = sum_f_R0 (fun j => weight N0 j * C j) n / T).
  { rewrite Susc_eq_weighted_avg.
    rewrite (sum_f_R0_ext (fun j => weight N0 j * (C j / T))
                           (fun j => / T * (weight N0 j * C j)) n).
    - rewrite sum_f_R0_scal. unfold Rdiv. ring.
    - intros j _. unfold Rdiv. ring. }
  assert (Heq :
    sum_f_R0 (fun i => weight N0 i * (C i / T - Susc N0) * V i) n
    = (sum_f_R0 (fun i => weight N0 i * V i * C i) n
       - behavior N0 * sum_f_R0 (fun j => weight N0 j * C j) n) / T).
  { rewrite Hpt, H1, H2, H3. unfold Rdiv. ring. }
  rewrite Heq in Hraw.
  exact Hraw.
Qed.

(* Corollary added 2026-07-30: general-N generalization of Observacion 9's *)
(* exact N=2 local-stability criterion (V_+ < V_-), built directly on      *)
(* fluctuation_dissipation above -- no new analysis, just the standard     *)
(* discrete-map stability bound |F'| < 1 at the fixed point, F(p)=p+eta*b(p). *)
(* At a fixed point (behavior N0 = 0), b'(N0) = CovVC N0 / T; a NEGATIVE   *)
(* covariance at the fixed point is exactly what local stability needs,   *)
(* for eta small enough (quantified explicitly below, not just asserted). *)
(* Scope, stated honestly: this is LOCAL stability of a GIVEN fixed point,*)
(* not existence, uniqueness, or global stability (the full fast-stability demand) --   *)
(* the same scope Observacion 9 itself uses for N=2 ("existencia y        *)
(* estabilidad local ... se resuelve por completo").                      *)
Definition CovVC (N0 : R) : R :=
  sum_f_R0 (fun i => weight N0 i * V i * C i) n
  - behavior N0 * sum_f_R0 (fun j => weight N0 j * C j) n.

Theorem local_stability_from_negative_covariance (N0 eta : R)
    (Hfix : behavior N0 = 0) (HCov : CovVC N0 < 0)
    (Heta_pos : eta > 0) (Heta_small : eta * CovVC N0 > -2 * T) :
  Rabs (1 + eta * (CovVC N0 / T)) < 1.
Proof.
  assert (Hx : exists x : R, x * T = eta * CovVC N0).
  { exists (eta * CovVC N0 / T). field. exact Tne. }
  destruct Hx as [x Hx].
  assert (Heq : eta * (CovVC N0 / T) = x).
  { assert (Hx' : x = eta * CovVC N0 / T) by (rewrite <- Hx; field; exact Tne).
    rewrite Hx'. field. exact Tne. }
  rewrite Heq.
  assert (Hxlow : x > -2).
  { assert (H2T : -2 * T < x * T) by (rewrite Hx; exact Heta_small).
    assert (Hcase : x <= -2 \/ x > -2) by lra.
    destruct Hcase as [Hle | Hgt]; [| exact Hgt].
    exfalso. nra. }
  assert (Hxhigh : x < 0).
  { assert (Hneg : x * T < 0) by (rewrite Hx; nra).
    assert (Hcase : x >= 0 \/ x < 0) by lra.
    destruct Hcase as [Hge | Hlt]; [| exact Hlt].
    exfalso. nra. }
  unfold Rabs. destruct (Rcase_abs (1 + x)) as [Hneg | Hnonneg]; lra.
Qed.

(* Corollary added 2026-07-30: value-side companion to the covariance above --  *)
(* the weighted variance of V has a pairwise/Gini form, and under a tied read   *)
(* (Wv = Wk, so V = C, i.e. CovVC N0 = VarV N0 pointwise) it gives the          *)
(* fluctuation-dissipation sensitivity a second reading as half the mean        *)
(* squared pairwise distance among the value tokens (the Addendum-a-H.6 edge    *)
(* metric c(a,b) = |V_a - V_b|). Pure finite-sum algebra, no derivatives.       *)

Lemma weight_sum_one (N0 : R) : sum_f_R0 (weight N0) n = 1.
Proof.
  assert (HZ : Zpart N0 <> 0) by (apply Rgt_not_eq, Zpart_pos).
  unfold weight.
  rewrite (sum_f_R0_ext (fun i => expw N0 i / Zpart N0)
                         (fun i => / Zpart N0 * expw N0 i) n).
  - rewrite sum_f_R0_scal.
    fold (Zpart N0).
    rewrite Rinv_l; [reflexivity | exact HZ].
  - intros i _. unfold Rdiv. ring.
Qed.

Definition VarV (N0 : R) : R :=
  sum_f_R0 (fun i => weight N0 i * (V i - behavior N0) * (V i - behavior N0)) n.

Definition MeanSqPairwise (N0 : R) : R :=
  sum_f_R0 (fun i =>
    sum_f_R0 (fun j => weight N0 i * weight N0 j * (V i - V j) * (V i - V j)) n) n.

Lemma inner_sum_expand (N0 : R) (i : nat) :
  sum_f_R0 (fun j => weight N0 i * weight N0 j * (V i - V j) * (V i - V j)) n
  = weight N0 i *
    ( (V i * V i) * sum_f_R0 (weight N0) n
      - (2 * V i) * sum_f_R0 (fun j => weight N0 j * V j) n
      + sum_f_R0 (fun j => weight N0 j * (V j * V j)) n ).
Proof.
  rewrite (sum_f_R0_ext
    (fun j => weight N0 i * weight N0 j * (V i - V j) * (V i - V j))
    (fun j => weight N0 i * (weight N0 j * (V i - V j) * (V i - V j))) n).
  - rewrite (sum_f_R0_scal (fun j => weight N0 j * (V i - V j) * (V i - V j)) (weight N0 i) n).
    f_equal.
    rewrite (sum_f_R0_ext
      (fun j => weight N0 j * (V i - V j) * (V i - V j))
      (fun j => (V i * V i) * weight N0 j
                - (2 * V i) * (weight N0 j * V j)
                + weight N0 j * (V j * V j)) n).
    + rewrite sum_f_R0_plus, sum_f_R0_minus.
      rewrite (sum_f_R0_scal (weight N0) (V i * V i) n).
      rewrite (sum_f_R0_scal (fun j => weight N0 j * V j) (2 * V i) n).
      reflexivity.
    + intros j _. ring.
  - intros j _. ring.
Qed.

Theorem var_eq_half_mean_pairwise (N0 : R) :
  VarV N0 = MeanSqPairwise N0 / 2.
Proof.
  unfold MeanSqPairwise.
  rewrite (sum_f_R0_ext
    (fun i => sum_f_R0 (fun j => weight N0 i * weight N0 j * (V i - V j) * (V i - V j)) n)
    (fun i => weight N0 i *
       ( (V i * V i) * sum_f_R0 (weight N0) n
         - (2 * V i) * sum_f_R0 (fun j => weight N0 j * V j) n
         + sum_f_R0 (fun j => weight N0 j * (V j * V j)) n )) n).
  - rewrite weight_sum_one.
    rewrite (sum_f_R0_ext
      (fun i => weight N0 i *
         ( (V i * V i) * 1
           - (2 * V i) * sum_f_R0 (fun j => weight N0 j * V j) n
           + sum_f_R0 (fun j => weight N0 j * (V j * V j)) n ))
      (fun i => weight N0 i * (V i * V i)
                - (2 * sum_f_R0 (fun j => weight N0 j * V j) n) * (weight N0 i * V i)
                + sum_f_R0 (fun j => weight N0 j * (V j * V j)) n * weight N0 i) n).
    + rewrite sum_f_R0_plus, sum_f_R0_minus.
      rewrite (sum_f_R0_scal (fun i => weight N0 i * V i)
                 (2 * sum_f_R0 (fun j => weight N0 j * V j) n) n).
      rewrite (sum_f_R0_scal (weight N0)
                 (sum_f_R0 (fun j => weight N0 j * (V j * V j)) n) n).
      rewrite weight_sum_one.
      unfold VarV, behavior.
      rewrite (sum_f_R0_ext
        (fun i => weight N0 i * (V i - sum_f_R0 (fun j => weight N0 j * V j) n)
                  * (V i - sum_f_R0 (fun j => weight N0 j * V j) n))
        (fun i => weight N0 i * (V i * V i)
                  - (2 * sum_f_R0 (fun j => weight N0 j * V j) n) * (weight N0 i * V i)
                  + (sum_f_R0 (fun j => weight N0 j * V j) n
                     * sum_f_R0 (fun j => weight N0 j * V j) n) * weight N0 i) n).
      * rewrite sum_f_R0_plus, sum_f_R0_minus.
        rewrite (sum_f_R0_scal (fun i => weight N0 i * V i)
                   (2 * sum_f_R0 (fun j => weight N0 j * V j) n) n).
        rewrite (sum_f_R0_scal (weight N0)
                   (sum_f_R0 (fun j => weight N0 j * V j) n
                    * sum_f_R0 (fun j => weight N0 j * V j) n) n).
        rewrite weight_sum_one.
        field.
      * intros i _. ring.
    + intros i _. ring.
  - intros i _. apply inner_sum_expand.
Qed.

Corollary tied_read_fdr_is_edge_dispersion (N0 : R)
    (Htied : forall i, C i = V i) :
  CovVC N0 = VarV N0.
Proof.
  unfold CovVC, VarV, behavior.
  assert (Hnum : sum_f_R0 (fun i => weight N0 i * V i * C i) n
                 = sum_f_R0 (fun i => weight N0 i * (V i * V i)) n).
  { apply sum_f_R0_ext. intros i _. rewrite Htied. ring. }
  assert (Hden : sum_f_R0 (fun j => weight N0 j * C j) n
                 = sum_f_R0 (fun j => weight N0 j * V j) n).
  { apply sum_f_R0_ext. intros j _. rewrite Htied. ring. }
  rewrite Hnum, Hden.
  rewrite (sum_f_R0_ext
    (fun i => weight N0 i * (V i - sum_f_R0 (fun j => weight N0 j * V j) n)
              * (V i - sum_f_R0 (fun j => weight N0 j * V j) n))
    (fun i => weight N0 i * (V i * V i)
              - (2 * sum_f_R0 (fun j => weight N0 j * V j) n) * (weight N0 i * V i)
              + (sum_f_R0 (fun j => weight N0 j * V j) n
                 * sum_f_R0 (fun j => weight N0 j * V j) n) * weight N0 i) n).
  - rewrite sum_f_R0_plus, sum_f_R0_minus.
    rewrite (sum_f_R0_scal (fun i => weight N0 i * V i)
               (2 * sum_f_R0 (fun j => weight N0 j * V j) n) n).
    rewrite (sum_f_R0_scal (weight N0)
               (sum_f_R0 (fun j => weight N0 j * V j) n
                * sum_f_R0 (fun j => weight N0 j * V j) n) n).
    rewrite weight_sum_one.
    ring.
  - intros i _. ring.
Qed.

(* ===================================================================== *)
(* Anti-tied read (added 2026-08-01).                                    *)
(*                                                                        *)
(* Mirror of tied_read_fdr_is_edge_dispersion above.  The tied read       *)
(* Wv = Wk (so V = C) gives Cov_w(V,C) = Var_w(V) >= 0 -- the WRONG sign  *)
(* for Observacion 6, hence never a genuine attractor.  The ANTI-tied     *)
(* read Wv = -mu * Wq^T Wk (mu > 0) gives, in this scalar instance,       *)
(* V_i = -(mu * Wq) * C_i, i.e. C_i = -kappa * V_i with                   *)
(* kappa := 1/(mu*Wq) > 0.  Then Cov_w(V,C) = -kappa * Var_w(V) <= 0:     *)
(* exactly the sign Observacion 6 / local_stability_from_negative_        *)
(* covariance demands.  Everything below is finite-sum algebra plus the   *)
(* already-proved stability theorem; no new analysis.                     *)
(*                                                                        *)
(* Scope, stated honestly: this gives the SIGN of the linear response and *)
(* LOCAL stability of a GIVEN fixed point.  It does NOT prove existence   *)
(* or uniqueness of the fixed point, and does NOT prove global asymptotic *)
(* stability -- the remaining two thirds of la estabilidad rapida.                         *)

Lemma weight_pos (N0 : R) (i : nat) : weight N0 i > 0.
Proof.
  unfold weight, Rdiv. apply Rmult_lt_0_compat.
  - apply expw_pos.
  - apply Rinv_0_lt_compat. apply Zpart_pos.
Qed.

Lemma sum_f_R0_nonneg (f : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> f i >= 0) -> sum_f_R0 f m >= 0.
Proof.
  induction m as [| m IH]; intro Hf.
  - simpl. apply Hf, le_n.
  - simpl. assert (f (S m) >= 0) by (apply Hf, le_n).
    assert (sum_f_R0 f m >= 0) by (apply IH; intros i Hi; apply Hf, le_S, Hi).
    lra.
Qed.

Lemma VarV_nonneg (N0 : R) : VarV N0 >= 0.
Proof.
  unfold VarV. apply sum_f_R0_nonneg. intros i _.
  assert (Hw : weight N0 i > 0) by apply weight_pos.
  replace (weight N0 i * (V i - behavior N0) * (V i - behavior N0))
    with (weight N0 i * ((V i - behavior N0) * (V i - behavior N0))) by ring.
  apply Rle_ge. apply Rmult_le_pos.
  - lra.
  - pose proof (Rle_0_sqr (V i - behavior N0)) as Hsq.
    unfold Rsqr in Hsq. exact Hsq.
Qed.

(* Cov_w(V,C) = -kappa * Var_w(V) under the anti-tied read C = -kappa*V. *)
Theorem anti_tied_read_fdr_is_negative_dispersion (N0 kappa : R)
    (Hanti : forall i, C i = - kappa * V i) :
  CovVC N0 = - kappa * VarV N0.
Proof.
  unfold CovVC, VarV, behavior.
  assert (Hnum : sum_f_R0 (fun i => weight N0 i * V i * C i) n
                 = - kappa * sum_f_R0 (fun i => weight N0 i * (V i * V i)) n).
  { rewrite <- (sum_f_R0_scal (fun i => weight N0 i * (V i * V i)) (- kappa) n).
    apply sum_f_R0_ext. intros i _. rewrite Hanti. ring. }
  assert (Hden : sum_f_R0 (fun j => weight N0 j * C j) n
                 = - kappa * sum_f_R0 (fun j => weight N0 j * V j) n).
  { rewrite <- (sum_f_R0_scal (fun j => weight N0 j * V j) (- kappa) n).
    apply sum_f_R0_ext. intros j _. rewrite Hanti. ring. }
  rewrite Hnum, Hden.
  rewrite (sum_f_R0_ext
    (fun i => weight N0 i * (V i - sum_f_R0 (fun j => weight N0 j * V j) n)
              * (V i - sum_f_R0 (fun j => weight N0 j * V j) n))
    (fun i => weight N0 i * (V i * V i)
              - (2 * sum_f_R0 (fun j => weight N0 j * V j) n) * (weight N0 i * V i)
              + (sum_f_R0 (fun j => weight N0 j * V j) n
                 * sum_f_R0 (fun j => weight N0 j * V j) n) * weight N0 i) n).
  - rewrite sum_f_R0_plus, sum_f_R0_minus.
    rewrite (sum_f_R0_scal (fun i => weight N0 i * V i)
               (2 * sum_f_R0 (fun j => weight N0 j * V j) n) n).
    rewrite (sum_f_R0_scal (weight N0)
               (sum_f_R0 (fun j => weight N0 j * V j) n
                * sum_f_R0 (fun j => weight N0 j * V j) n) n).
    rewrite weight_sum_one.
    ring.
  - intros i _. ring.
Qed.

(* Unit-scale case kappa = 1 (C_i = -V_i): the exact mirror of            *)
(* tied_read_fdr_is_edge_dispersion, with the sign flipped.               *)
Corollary anti_tied_read_unit (N0 : R) (Hanti : forall i, C i = - V i) :
  CovVC N0 = - VarV N0.
Proof.
  rewrite (anti_tied_read_fdr_is_negative_dispersion N0 1).
  - ring.
  - intros i. rewrite Hanti. ring.
Qed.

(* The sign claim: anti-tied read forces a non-positive linear response. *)
Corollary anti_tied_read_covariance_nonpos (N0 kappa : R)
    (Hkappa : kappa >= 0) (Hanti : forall i, C i = - kappa * V i) :
  CovVC N0 <= 0.
Proof.
  rewrite (anti_tied_read_fdr_is_negative_dispersion N0 kappa Hanti).
  assert (H := VarV_nonneg N0).
  assert (Hp : 0 <= kappa * VarV N0) by (apply Rmult_le_pos; lra).
  lra.
Qed.

(* Corollary chained with local_stability_from_negative_covariance:       *)
(* under the anti-tied read, ANY fixed point of the fast layer is         *)
(* locally stable, for general R (= n+1 regions), provided the values     *)
(* are not all equal (Var_w(V) > 0) and eta is below the explicit         *)
(* threshold 2T/(kappa * Var_w(V)).                                       *)
Corollary anti_tied_read_local_stability (N0 eta kappa : R)
    (Hkappa : kappa > 0)
    (Hanti : forall i, C i = - kappa * V i)
    (Hfix : behavior N0 = 0)
    (Hdisp : VarV N0 > 0)
    (Heta_pos : eta > 0)
    (Heta_small : eta * (kappa * VarV N0) < 2 * T) :
  Rabs (1 + eta * (CovVC N0 / T)) < 1.
Proof.
  assert (Hcov : CovVC N0 = - kappa * VarV N0)
    by (apply anti_tied_read_fdr_is_negative_dispersion; exact Hanti).
  assert (Hp : 0 < kappa * VarV N0) by (apply Rmult_lt_0_compat; lra).
  apply (local_stability_from_negative_covariance N0 eta).
  - exact Hfix.
  - rewrite Hcov. lra.
  - exact Heta_pos.
  - rewrite Hcov. lra.
Qed.

End FluctuationDissipation.
