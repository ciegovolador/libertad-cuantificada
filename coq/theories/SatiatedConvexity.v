(**********************************************************************)
(* SatiatedConvexity.v                                                *)
(*                                                                     *)
(* WASM-portable (no mathcomp) mechanization of the convexity core of  *)
(* Observacion 6ter                                                     *)
(* (sources/umbral-rapido-lento-cierre-regimen-saciado.md Lemmas 1      *)
(* and 3):                                                              *)
(* a weighted covariance built from nonnegative weights is PSD as a    *)
(* quadratic form, and strictly so when the weights are all strictly   *)
(* positive (as softmax weights always are) and the deviations span    *)
(* the space. This is exactly the fact that makes the "saciado"        *)
(* potential phi(p) = ln Z(W_q p) convex (Lemma 1) and strictly convex *)
(* under the affine-span hypothesis (Lemma 3).                         *)
(*                                                                     *)
(* Scope decision: this mechanizes the ALGEBRAIC core (PSD-ness,       *)
(* strict PSD-ness from span) in general dimension nd and region       *)
(* count nR -- no restriction to d=1 or R=2. NOT mechanized here: the  *)
(* smoothness bound L (needs the operator-norm-in-Loewner-order        *)
(* machinery of coq/theories_native/OperatorNormAttention.v, which     *)
(* bounds a DIFFERENT thing -- opnorm2_le_cov bounds cov(V,C) in       *)
(* operator norm, not PSD-ness of cov(C,C) as a quadratic form, so it  *)
(* is a genuinely separate fact, not reused here) and the              *)
(* Baillon-Haddad/Opial convergence argument itself (real-analysis,    *)
(* not attempted in this project's WASM Coq.Reals-only toolchain,      *)
(* matching the precedent already set for Apendice K.3's own general-N *)
(* convergence, "citado y derivado en sources/, no mecanizado").       *)
(*                                                                     *)
(* Verification: run                                                  *)
(* `./coq/check.sh theories/SatiatedConvexity.v`.                      *)
(**********************************************************************)

Require Import Reals Lra Lia Arith.
Require Import Libertad.RankOnePrimitives.
Open Scope R_scope.

(* ================================================================== *)
(* 0. Helpers: dot product, and pairing's linearity in a weighted sum  *)
(*    of matrices (needed to distribute pairing over the region-sum    *)
(*    that builds a weighted covariance).                             *)
(* ================================================================== *)

Definition dot (n : nat) (u v : Vec) : R := sum_f_R0 (fun i => u i * v i) n.

Lemma sum_f_R0_ge0 (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> f i >= 0) -> sum_f_R0 f k >= 0.
Proof.
  induction k as [|k IH]; intro H.
  - simpl. apply H, le_n.
  - simpl.
    assert (Hs : sum_f_R0 f k >= 0) by (apply IH; intros i Hi; apply H, le_S, Hi).
    assert (Hk1 := H (S k) (le_n _)). lra.
Qed.

Lemma pairing_scale (nd : nat) (c : R) (K S : Mat) :
  pairing nd (mscale c K) S = c * pairing nd K S.
Proof.
  unfold pairing, mscale.
  assert (E : sum_f_R0 (fun k => sum_f_R0 (fun l => c * K k l * S k l) nd) nd
            = sum_f_R0 (fun k => c * sum_f_R0 (fun l => K k l * S k l) nd) nd).
  { apply sum_f_R0_ext. intros k _.
    transitivity (sum_f_R0 (fun l => c * (K k l * S k l)) nd).
    - apply sum_f_R0_ext. intros l _. ring.
    - apply sum_f_R0_scal_l. }
  rewrite E. apply sum_f_R0_scal_l.
Qed.

Lemma pairing_sum (nd nR : nat) (F : nat -> Mat) (S : Mat) :
  pairing nd (fun k l => sum_f_R0 (fun i => F i k l) nR) S
  = sum_f_R0 (fun i => pairing nd (F i) S) nR.
Proof.
  unfold pairing.
  assert (E1 : sum_f_R0 (fun k => sum_f_R0 (fun l =>
                  sum_f_R0 (fun i => F i k l) nR * S k l) nd) nd
             = sum_f_R0 (fun k => sum_f_R0 (fun l =>
                  sum_f_R0 (fun i => F i k l * S k l) nR) nd) nd).
  { apply sum_f_R0_ext. intros k _. apply sum_f_R0_ext. intros l _.
    symmetry. apply sum_f_R0_scal_r. }
  rewrite E1.
  assert (E2 : forall k, sum_f_R0 (fun l => sum_f_R0 (fun i => F i k l * S k l) nR) nd
                        = sum_f_R0 (fun i => sum_f_R0 (fun l => F i k l * S k l) nd) nR).
  { intro k. apply sum_f_R0_swap. }
  transitivity (sum_f_R0 (fun k => sum_f_R0 (fun i =>
                  sum_f_R0 (fun l => F i k l * S k l) nd) nR) nd).
  { apply sum_f_R0_ext. intros k _. apply E2. }
  apply sum_f_R0_swap.
Qed.

Lemma pairing_outer_self (nd : nat) (a u : Vec) :
  pairing nd (outer a a) (outer u u) = dot nd a u * dot nd a u.
Proof.
  unfold pairing, outer, dot.
  transitivity (sum_f_R0 (fun k => a k * u k * sum_f_R0 (fun l => a l * u l) nd) nd).
  - apply sum_f_R0_ext. intros k _.
    transitivity (sum_f_R0 (fun l => (a k * u k) * (a l * u l)) nd).
    + apply sum_f_R0_ext. intros l _. ring.
    + apply sum_f_R0_scal_l.
  - apply sum_f_R0_scal_r.
Qed.

(* ================================================================== *)
(* 1. Weighted covariance, PSD and strict-PSD.                         *)
(* ================================================================== *)

(* dev i : the i-th region's deviation from the weighted mean (given   *)
(* directly, matching how the source computes it -- callers instantiate*)
(* dev i := fun k => C i k - Cbar k). *)

Definition wcov (nR nd : nat) (w : Vec) (dev : nat -> Vec) : Mat :=
  fun k l => sum_f_R0 (fun i => w i * (dev i k * dev i l)) nR.

Theorem wcov_psd (nR nd : nat) (w : Vec) (dev : nat -> Vec)
    (Hw : forall i, (i <= nR)%nat -> w i >= 0) (u : Vec) :
  bil nd (wcov nR nd w dev) u u >= 0.
Proof.
  rewrite bil_is_pairing_outer.
  assert (E : pairing nd (wcov nR nd w dev) (outer u u)
            = sum_f_R0 (fun i => w i * (dot nd (dev i) u * dot nd (dev i) u)) nR).
  { unfold wcov.
    transitivity (sum_f_R0 (fun i => pairing nd (mscale (w i) (outer (dev i) (dev i)))
                                                 (outer u u)) nR).
    - apply pairing_sum.
    - apply sum_f_R0_ext. intros i _.
      rewrite pairing_scale, pairing_outer_self. reflexivity. }
  rewrite E.
  apply sum_f_R0_ge0. intros i Hi.
  assert (H1 := Hw i Hi).
  assert (H2 : dot nd (dev i) u * dot nd (dev i) u >= 0) by nra.
  apply Rle_ge, Rmult_le_pos; [apply Rge_le, H1 | apply Rge_le, H2].
Qed.

Lemma not_forall_zero_ex_nonzero (nd nR : nat) (dev : nat -> Vec) (u : Vec) :
  ~ (forall i, (i <= nR)%nat -> dot nd (dev i) u = 0) ->
  exists i, (i <= nR)%nat /\ dot nd (dev i) u <> 0.
Proof.
  induction nR as [|nR IH]; intro Hnot.
  - exists 0%nat. split; [lia |]. intro H. apply Hnot.
    intros i Hi. assert (Hi0 : i = 0%nat) by lia. subst i. exact H.
  - destruct (Req_dec (dot nd (dev (S nR)) u) 0) as [Heq | Hneq].
    + assert (Hnot' : ~ (forall i, (i <= nR)%nat -> dot nd (dev i) u = 0)).
      { intro Hall. apply Hnot. intros i Hi.
        destruct (Nat.eq_dec i (S nR)) as [-> | Hne]; [exact Heq | apply Hall; lia]. }
      destruct (IH Hnot') as [i0 [Hi0 Hne0]]. exists i0. split; [lia | exact Hne0].
    + exists (S nR). split; [lia | exact Hneq].
Qed.

Lemma sum_f_R0_ge_term (f : nat -> R) (k i0 : nat) :
  (forall i, (i <= k)%nat -> f i >= 0) -> (i0 <= k)%nat -> sum_f_R0 f k >= f i0.
Proof.
  revert i0. induction k as [|k IH]; intros i0 Hnonneg Hi0.
  - assert (Hi00 : i0 = 0%nat) by lia. subst i0. simpl. lra.
  - simpl. destruct (Nat.eq_dec i0 (S k)) as [-> | Hne].
    + assert (Hrest : sum_f_R0 f k >= 0) by (apply sum_f_R0_ge0; intros i Hi; apply Hnonneg; lia).
      lra.
    + assert (Hi0' : (i0 <= k)%nat) by lia.
      assert (Hstep := IH i0 (fun i Hi => Hnonneg i (le_S _ _ Hi)) Hi0').
      assert (HSk : f (S k) >= 0) by (apply Hnonneg; lia).
      lra.
Qed.

Theorem wcov_pd_of_span (nR nd : nat) (w : Vec) (dev : nat -> Vec)
    (Hw : forall i, (i <= nR)%nat -> w i > 0)
    (Hspan : forall u : Vec, (forall i, (i <= nR)%nat -> dot nd (dev i) u = 0) ->
               forall k, (k <= nd)%nat -> u k = 0)
    (u : Vec) (Hu : exists k, (k <= nd)%nat /\ u k <> 0) :
  bil nd (wcov nR nd w dev) u u > 0.
Proof.
  rewrite bil_is_pairing_outer.
  assert (E : pairing nd (wcov nR nd w dev) (outer u u)
            = sum_f_R0 (fun i => w i * (dot nd (dev i) u * dot nd (dev i) u)) nR).
  { unfold wcov.
    transitivity (sum_f_R0 (fun i => pairing nd (mscale (w i) (outer (dev i) (dev i)))
                                                 (outer u u)) nR).
    - apply pairing_sum.
    - apply sum_f_R0_ext. intros i _.
      rewrite pairing_scale, pairing_outer_self. reflexivity. }
  rewrite E.
  assert (Hnot : ~ (forall i, (i <= nR)%nat -> dot nd (dev i) u = 0)).
  { intro Hall. destruct Hu as [k [Hk Huk]]. apply Huk. apply (Hspan u Hall k Hk). }
  destruct (not_forall_zero_ex_nonzero nd nR dev u Hnot) as [i0 [Hi0 Hne]].
  assert (Hpos_i0 : w i0 * (dot nd (dev i0) u * dot nd (dev i0) u) > 0).
  { apply Rmult_gt_0_compat; [apply Hw, Hi0 | nra]. }
  assert (Hnonneg : forall i, (i <= nR)%nat ->
            w i * (dot nd (dev i) u * dot nd (dev i) u) >= 0).
  { intros i Hi. apply Rle_ge, Rmult_le_pos; [apply Rge_le, Rgt_ge, Hw, Hi | nra]. }
  assert (Hrest := sum_f_R0_ge_term
                      (fun i => w i * (dot nd (dev i) u * dot nd (dev i) u))
                      nR i0 Hnonneg Hi0).
  lra.
Qed.
