(**********************************************************************)
(* Apendice K.3's LITERAL threshold, N general, ported to WASM: not the *)
(* abstract opnorm2_le d Wq bq form AttentionNonExpansiveGeneralDim.v   *)
(* already closed, but the paper's own stated condition                 *)
(* T >= ||Wq|| ||Wk|| ||Wv|| R_E^2 (squared form), with V_j = Wv e_j,    *)
(* C_j = Wk e_j, R_E = max_j ||e_j||.                                   *)
(*                                                                      *)
(* Mirrors coq/theories_native/OperatorNormAttention.v's own            *)
(* [var_le_second_moment]/[Vv]/[Cc]/[Vbar]/[Cbar]/[varv_bound]/         *)
(* [varc_bound]/[attention_nonexpansive_paper] (mathcomm), re-derived   *)
(* (not imported -- incompatible toolchains) against                    *)
(* AttentionNonExpansiveGeneralDim.v's dotp/nsq/mv/covmat/varv/varc/    *)
(* attention_nonexpansive, which already handles the CENTERED-vector    *)
(* covariance bound generically -- this file only needs to supply the   *)
(* missing piece: that the specific centered vectors v_j := V_j-Vbar,   *)
(* c_j := C_j-Cbar arising from Wv/Wk/e_j satisfy the paper's           *)
(* Var_w(V) <= ||Wv||^2 R_E^2 / Var_w(C) <= ||Wk||^2 R_E^2 bounds.       *)
(*                                                                      *)
(* HONEST SCOPE: same as AttentionNonExpansiveGeneralDim.v's own --     *)
(* mechanizes the norm algebra GIVEN D_p b = (1/T) Cov_w(V,C) Wq;       *)
(* does not derive that formula (differentiating softmax), and does     *)
(* not mechanize non-expansivity -> KM convergence itself (that's       *)
(* DampedWiringKMConvergence.v's job, still needing a concrete          *)
(* Jacobian per JacobianSegmentIntegralBound.v's own honest scope).     *)
(*                                                                      *)
(* Verification: `./coq/check.sh theories/AttentionNonExpansivePaperThreshold.v` *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.AttentionNonExpansiveGeneralDim.
Open Scope R_scope.

(* ==================================================================== *)
(* Part 1: the weighted centered-variance <= second-moment bound.       *)
(* Var_w(u) := sum_j w_j ||u_j - mean||^2 <= sum_j w_j ||u_j||^2 =:      *)
(* the (uncentered) second moment, whenever the weights sum to 1.       *)
(* ==================================================================== *)

Section VarianceSecondMoment.

Variable d m : nat.
Variable w : nat -> R.
Variable u : nat -> (nat -> R).
Hypothesis w0 : forall j, (j <= m)%nat -> 0 <= w j.
Hypothesis w1 : sum_f_R0 w m = 1.

Definition vmean (i : nat) : R := sum_f_R0 (fun k => w k * u k i) m.

Definition vsub2 (x y : nat -> R) : nat -> R := fun i => x i - y i.

Lemma dotp_expand_sub (x y : nat -> R) :
  dotp d (vsub2 x y) (vsub2 x y) = dotp d x x - 2 * dotp d x y + dotp d y y.
Proof.
unfold dotp, vsub2.
transitivity (sum_f_R0 (fun i => x i * x i) d
              - 2 * sum_f_R0 (fun i => x i * y i) d
              + sum_f_R0 (fun i => y i * y i) d).
- rewrite <- (sum_f_R0_scal (fun i => x i * y i) 2).
  rewrite <- sum_f_R0_minus, <- sum_f_R0_plus.
  apply sum_f_R0_ext. intros i _. ring.
- reflexivity.
Qed.

Theorem var_le_second_moment :
  sum_f_R0 (fun j => w j * nsq d (vsub2 (u j) vmean)) m
    <= sum_f_R0 (fun j => w j * nsq d (u j)) m.
Proof.
assert (Hdot : sum_f_R0 (fun j => w j * dotp d (u j) vmean) m = nsq d vmean).
{ unfold nsq. unfold dotp.
  transitivity (sum_f_R0 (fun j => sum_f_R0 (fun i => w j * (u j i * vmean i)) d) m).
  - apply sum_f_R0_ext. intros j _. rewrite sum_f_R0_scal. reflexivity.
  - rewrite sum_f_R0_swap.
    transitivity (sum_f_R0 (fun i => vmean i * sum_f_R0 (fun j => w j * u j i) m) d).
    + apply sum_f_R0_ext. intros i _.
      transitivity (sum_f_R0 (fun j => (w j * u j i) * vmean i) m).
      * apply sum_f_R0_ext. intros j _. ring.
      * rewrite <- (sum_f_R0_scal (fun j => w j * u j i) (vmean i)).
        apply sum_f_R0_ext. intros j _. ring.
    + apply sum_f_R0_ext. intros i _. unfold vmean at 2. reflexivity. }
assert (Hmeansum : sum_f_R0 (fun j => w j * nsq d vmean) m = nsq d vmean).
{ transitivity (nsq d vmean * sum_f_R0 w m).
  - rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros j _. ring.
  - rewrite w1. ring. }
assert (Hid : sum_f_R0 (fun j => w j * nsq d (u j)) m
            - sum_f_R0 (fun j => w j * nsq d (vsub2 (u j) vmean)) m
            = 2 * sum_f_R0 (fun j => w j * dotp d (u j) vmean) m
              - sum_f_R0 (fun j => w j * nsq d vmean) m).
{ rewrite <- (sum_f_R0_scal (fun j => w j * dotp d (u j) vmean) 2).
  rewrite <- sum_f_R0_minus, <- sum_f_R0_minus.
  apply sum_f_R0_ext. intros j _.
  unfold nsq. rewrite (dotp_expand_sub (u j) vmean). ring. }
rewrite Hdot, Hmeansum in Hid.
assert (Hnn : 0 <= nsq d vmean) by apply nsq_nonneg.
lra.
Qed.

End VarianceSecondMoment.

(* ==================================================================== *)
(* Part 2: the paper's LITERAL threshold, T >= ||Wq||||Wk||||Wv||R_E^2  *)
(* (squared form), with V_j = Wv e_j, C_j = Wk e_j, R_E = max_j ||e_j||. *)
(* ==================================================================== *)

Section AttentionPaperThreshold.

Variable d m : nat.
Variable w : nat -> R.
Variable e : nat -> (nat -> R).
Hypothesis w0 : forall j, (j <= m)%nat -> 0 <= w j.
Hypothesis w1 : sum_f_R0 w m = 1.

Variable Wq Wk Wv : nat -> nat -> R.
Variable bq bk bv RE2 : R.
Hypothesis hq : opnorm2_le d Wq bq.
Hypothesis hk : opnorm2_le d Wk bk.
Hypothesis hv : opnorm2_le d Wv bv.
Hypothesis bq0 : 0 <= bq.
Hypothesis bk0 : 0 <= bk.
Hypothesis bv0 : 0 <= bv.
Hypothesis hRE : forall j, (j <= m)%nat -> nsq d (e j) <= RE2.

Definition Vv (j : nat) : nat -> R := mv d Wv (e j).
Definition Cc (j : nat) : nat -> R := mv d Wk (e j).
Definition Vbar : nat -> R := vmean m w Vv.
Definition Cbar : nat -> R := vmean m w Cc.
Definition vC (j : nat) : nat -> R := vsub2 (Vv j) Vbar.
Definition cC (j : nat) : nat -> R := vsub2 (Cc j) Cbar.

Lemma varv_bound : varv d m w vC <= bv * RE2.
Proof.
unfold varv.
apply Rle_trans with (sum_f_R0 (fun j => w j * nsq d (Vv j)) m).
- exact (var_le_second_moment d m w Vv w1).
- apply Rle_trans with (sum_f_R0 (fun j => w j * (bv * RE2)) m).
  + apply sum_f_R0_le. intros j Hj.
    apply Rmult_le_compat_l; [apply (w0 j Hj) |].
    apply Rle_trans with (bv * nsq d (e j)).
    * apply (hv (e j)).
    * apply Rmult_le_compat_l; [exact bv0 | apply (hRE j Hj)].
  + right.
    transitivity ((bv * RE2) * sum_f_R0 w m).
    * rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros j _. ring.
    * rewrite w1. ring.
Qed.

Lemma varc_bound : varc d m w cC <= bk * RE2.
Proof.
unfold varc.
apply Rle_trans with (sum_f_R0 (fun j => w j * nsq d (Cc j)) m).
- exact (var_le_second_moment d m w Cc w1).
- apply Rle_trans with (sum_f_R0 (fun j => w j * (bk * RE2)) m).
  + apply sum_f_R0_le. intros j Hj.
    apply Rmult_le_compat_l; [apply (w0 j Hj) |].
    apply Rle_trans with (bk * nsq d (e j)).
    * apply (hk (e j)).
    * apply Rmult_le_compat_l; [exact bk0 | apply (hRE j Hj)].
  + right.
    transitivity ((bk * RE2) * sum_f_R0 w m).
    * rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros j _. ring.
    * rewrite w1. ring.
Qed.

Theorem attention_nonexpansive_paper (T : R) :
  0 < T -> bv * RE2 * (bk * RE2) * bq <= T * T ->
  opnorm2_le d (mscale (/ T) (mmul d (covmat m w vC cC) Wq)) 1.
Proof.
intros T0 hT.
apply (attention_nonexpansive d m w vC cC w0 T Wq bq T0 hq).
apply Rle_trans with (bv * RE2 * (bk * RE2) * bq).
- apply Rmult_le_compat_r; [exact bq0 |].
  apply Rmult_le_compat; [apply (varv_ge0 d m w vC w0) | apply (varc_ge0 d m w cC w0)
                          | exact varv_bound | exact varc_bound].
- exact hT.
Qed.

Lemma varv_varc_bound : varv d m w vC * varc d m w cC * bq <= bv * RE2 * (bk * RE2) * bq.
Proof.
apply Rmult_le_compat_r; [exact bq0 |].
apply Rmult_le_compat; [apply (varv_ge0 d m w vC w0) | apply (varc_ge0 d m w cC w0)
                        | exact varv_bound | exact varc_bound].
Qed.

Lemma opnorm2_le_weaken (M : nat -> nat -> R) (B1 B2 : R) :
  B1 <= B2 -> opnorm2_le d M B1 -> opnorm2_le d M B2.
Proof.
intros HB H x.
apply Rle_trans with (B1 * nsq d x).
- apply H.
- apply Rmult_le_compat_r; [apply nsq_nonneg | exact HB].
Qed.

(* Unconditional exact-ratio version, literal paper threshold. *)
Theorem attention_ratio_bound_paper (T : R) :
  0 < T ->
  opnorm2_le d (mscale (/ T) (mmul d (covmat m w vC cC) Wq))
    ((/ T) * (/ T) * (bv * RE2 * (bk * RE2) * bq)).
Proof.
intros T0.
apply (opnorm2_le_weaken _ ((/ T) * (/ T) * (varv d m w vC * varc d m w cC * bq))).
- apply Rmult_le_compat_l.
  + apply Rmult_le_pos; apply Rlt_le, Rinv_0_lt_compat; exact T0.
  + exact varv_varc_bound.
- exact (attention_ratio_bound d m w vC cC w0 T Wq bq T0 hq).
Qed.

(* If T strictly exceeds the literal paper threshold, the ratio is < 1: a
   genuine contraction, not just non-expansiveness. *)
Theorem attention_ratio_lt_1_paper (T : R) :
  0 < T -> bv * RE2 * (bk * RE2) * bq < T * T ->
  (/ T) * (/ T) * (bv * RE2 * (bk * RE2) * bq) < 1.
Proof.
intros T0 hT.
apply (Rmult_lt_reg_r (T * T)); [nra |].
replace (1 * (T * T)) with (T * T) by ring.
replace (/ T * / T * (bv * RE2 * (bk * RE2) * bq) * (T * T))
  with ((/ T * T) * (/ T * T) * (bv * RE2 * (bk * RE2) * bq)) by ring.
assert (Hne : T <> 0) by lra.
rewrite (Rinv_l T Hne). lra.
Qed.

(* The payoff: T strictly above threshold gives a genuine contraction bound
   (opnorm2_le _ c with c < 1 explicit), not just non-expansiveness. *)
Theorem attention_contractive_paper (T : R) :
  0 < T -> bv * RE2 * (bk * RE2) * bq < T * T ->
  opnorm2_le d (mscale (/ T) (mmul d (covmat m w vC cC) Wq))
    ((/ T) * (/ T) * (bv * RE2 * (bk * RE2) * bq))
  /\ (/ T) * (/ T) * (bv * RE2 * (bk * RE2) * bq) < 1.
Proof.
intros T0 hT.
split.
- exact (attention_ratio_bound_paper T T0).
- exact (attention_ratio_lt_1_paper T T0 hT).
Qed.

End AttentionPaperThreshold.
