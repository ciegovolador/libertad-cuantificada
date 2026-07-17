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

End FluctuationDissipation.
