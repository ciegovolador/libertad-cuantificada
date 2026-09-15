(**********************************************************************)
(* Apendice K.3, N general, ported to plain Coq.Reals / WASM-compatible *)
(* form: the operator-norm non-expansivity bound for softmax attention's *)
(* Jacobian, for arbitrary dimension d and arbitrary region count.       *)
(*                                                                       *)
(* Why this file exists: coq/theories_native/OperatorNormAttention.v    *)
(* mechanizes this exact chain (opnorm2_le_cov, attention_nonexpansive, *)
(* attention_nonexpansive_paper) but in NATIVE MATHCOMP ('M[R]_d         *)
(* matrices) -- it does not compile under check.sh and cannot be         *)
(* Require Import'd from a WASM-track file.                              *)
(* coq/theories/KrasnoselskiiMannConvergence.v mechanizes the OTHER half *)
(* of Apendice K.3 -- Brouwer existence + Opial convergence for a        *)
(* nonexpansive map on a well-posed convex set -- fully generically in   *)
(* dimension, but in plain Coq.Reals (Vec := nat -> R). Without this     *)
(* file, the two pieces sit in incompatible frameworks and cannot be     *)
(* composed into one assembled proof, even though each individually      *)
(* verifies -- the exact "bridge" gap flagged in TODOS.md's own note on  *)
(* this. This file closes it: the SAME opnorm2_le_cov / attention_       *)
(* nonexpansive_paper chain, re-derived (not imported -- the toolchains  *)
(* are incompatible) in BendixsonGeneralDim.v's dotp/nsq/mv/qform/       *)
(* opnorm2_le vocabulary, so it can be composed with                    *)
(* KrasnoselskiiMannConvergence.v in the SAME framework. Same porting    *)
(* pattern LyapunovRayleighSandwich.v already used once for Teorema 1's  *)
(* Rayleigh-sandwich certificate -- precedent exists, not a new          *)
(* technique.                                                             *)
(*                                                                       *)
(* [weighted_cauchy_schwarz_uncentered]: the ONE piece not already       *)
(* available on the WASM side -- PopoviciuVarianceBound.v's own          *)
(* [weighted_cauchy_schwarz] is the CENTERED version (built on           *)
(* deviations from a weighted mean, wmeanZ), but OperatorNormAttention.v *)
(* needs the plain UNCENTERED weighted Cauchy-Schwarz -- (sum w_i a_i    *)
(* b_i)^2 <= (sum w_i a_i^2)(sum w_i b_i^2) -- applied to ALREADY-        *)
(* centered vectors v_j := V_j - Vbar, c_j := C_j - Cbar (per the        *)
(* mathcomm file's own docstring), so no further mean-subtraction is      *)
(* wanted inside THIS lemma. Proved here from scratch, same technique as *)
(* [BendixsonGeneralDim.v]'s own (unweighted) [cauchy_schwarz]: a         *)
(* one-parameter nonnegative-quadratic-in-t argument.                    *)
(*                                                                        *)
(* [covmat], [varv], [varc], [cov_mul], [opnorm2_le_cov],                *)
(* [attention_nonexpansive]: literal re-derivations of                   *)
(* OperatorNormAttention.v's mathcomm proofs, entry-by-entry via          *)
(* BendixsonGeneralDim.v's [mv]/[dotp]/[nsq]/[opnorm2_le] instead of      *)
(* matrix multiplication -- [covmat] is the weighted-covariance matrix    *)
(* as a function [nat -> nat -> R] (entry (i,k) = sum_j w_j v_j(i)        *)
(* c_j(k)) rather than a [\sum_j w_j *: (v_j *m (c_j)^T)] matrix sum;      *)
(* the proofs otherwise mirror the mathcomm originals step for step.      *)
(*                                                                        *)
(* HONEST SCOPE, unchanged from OperatorNormAttention.v's own: what is    *)
(* mechanized here is the NORM ALGEBRA (given D_p b = (1/T) Cov_w(V,C)    *)
(* Wq, the operator-norm bound and non-expansivity threshold follow).     *)
(* The DERIVATION of that formula (differentiating softmax in general     *)
(* dimension) is NOT mechanized here -- same gap the mathcomm file        *)
(* already declared, matching this project's Coq.Reals-only convention    *)
(* (no mathcomp-analysis, no general multivariate calculus library).      *)
(* Also unchanged: the step from "Jacobian operator-norm <= 1 on K" to    *)
(* "b itself is nonexpansive on K" (a mean-value-theorem argument) is     *)
(* NOT proved here -- left as an explicit hypothesis at the instantiation *)
(* site, same status as Brouwer/Opial themselves in                       *)
(* KrasnoselskiiMannConvergence.v.                                        *)
(*                                                                        *)
(* Verification: `./coq/check.sh theories/AttentionNonExpansiveGeneralDim.v` *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Open Scope R_scope.

Lemma sum_f_R0_le (f g : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> f i <= g i) -> sum_f_R0 f k <= sum_f_R0 g k.
Proof.
induction k as [|k IH]; intro Hle; simpl.
- apply Hle; lia.
- apply Rplus_le_compat.
  + apply IH. intros i Hi. apply Hle. lia.
  + apply Hle. lia.
Qed.

Section WeightedCauchySchwarzUncentered.

Variable I : nat.
Variable w a b : nat -> R.
Hypothesis w0 : forall i, (i <= I)%nat -> 0 <= w i.

Definition wA : R := sum_f_R0 (fun i => w i * (a i * a i)) I.
Definition wB : R := sum_f_R0 (fun i => w i * (a i * b i)) I.
Definition wC : R := sum_f_R0 (fun i => w i * (b i * b i)) I.

Lemma wA_nonneg : 0 <= wA.
Proof.
unfold wA. apply sum_f_R0_nonneg.
intros i Hi. pose proof (w0 i Hi). nra.
Qed.

Lemma wC_nonneg : 0 <= wC.
Proof.
unfold wC. apply sum_f_R0_nonneg.
intros i Hi. pose proof (w0 i Hi). nra.
Qed.

Lemma wquad_nonneg_uncentered (t : R) : 0 <= wA - 2 * t * wB + t * t * wC.
Proof.
unfold wA, wB, wC.
assert (Hid : sum_f_R0 (fun i => w i * (a i * a i)) I
              - 2 * t * sum_f_R0 (fun i => w i * (a i * b i)) I
              + t * t * sum_f_R0 (fun i => w i * (b i * b i)) I
            = sum_f_R0 (fun i => w i * (a i - t * b i) * (a i - t * b i)) I).
{ rewrite <- (sum_f_R0_scal (fun i => w i * (a i * b i)) (2 * t)).
  rewrite <- (sum_f_R0_scal (fun i => w i * (b i * b i)) (t * t)).
  rewrite <- sum_f_R0_minus, <- sum_f_R0_plus.
  apply sum_f_R0_ext. intros i _. nra. }
rewrite Hid. apply sum_f_R0_nonneg.
intros i Hi. pose proof (w0 i Hi).
pose proof (Rle_0_sqr (a i - t * b i)) as Hsq. unfold Rsqr in Hsq. nra.
Qed.

Theorem weighted_cauchy_schwarz_uncentered : wB * wB <= wA * wC.
Proof.
destruct (Req_dec wC 0) as [HC0 | HCne].
- assert (HB0 : wB = 0).
  { unfold wB.
    assert (Hterm0 : forall i, (i <= I)%nat -> w i * (b i * b i) = 0).
    { apply (sum_f_R0_nonneg_zero (fun i => w i * (b i * b i)) I).
      - intros i Hi. pose proof (w0 i Hi). nra.
      - exact HC0. }
    rewrite (sum_f_R0_ext (fun i => w i * (a i * b i)) (fun _ => 0) I).
    - apply sum_f_R0_zero_const.
    - intros i Hi.
      destruct (Req_dec (w i) 0) as [Hw0 | Hwne].
      + rewrite Hw0. ring.
      + assert (Hb2 : b i * b i = 0).
        { pose proof (Hterm0 i Hi) as H. nra. }
        assert (Hb0 : b i = 0) by nra.
        rewrite Hb0. ring. }
  rewrite HB0, HC0. nra.
- assert (HCpos : 0 < wC) by (pose proof wC_nonneg; lra).
  pose proof (wquad_nonneg_uncentered (wB / wC)) as Hq.
  apply (Rmult_le_compat_r wC) in Hq; [ | lra].
  field_simplify in Hq; nra.
Qed.

End WeightedCauchySchwarzUncentered.

(* Matrix composition/scaling and their opnorm2_le lemmas -- not in
   BendixsonGeneralDim.v (which only needed opnorm2_le for a single fixed
   matrix), needed here to compose covmat with Wq and scale by 1/T, mirroring
   OperatorNormAttention.v's [opnorm2_le_mul]/[opnorm2_le_scale]. Matrices
   are plain [nat -> nat -> R] functions, so mmul/mscale are just more such
   functions -- no new type. *)
Section OperatorNormAlgebra.

Variable d : nat.

Definition mmul (M N : nat -> nat -> R) (i k : nat) : R :=
  sum_f_R0 (fun l => M i l * N l k) d.

Definition mscale (s : R) (M : nat -> nat -> R) (i k : nat) : R := s * M i k.

Lemma mv_mmul (M N : nat -> nat -> R) (x : nat -> R) (i : nat) :
  mv d (mmul M N) x i = mv d M (mv d N x) i.
Proof.
unfold mv, mmul.
transitivity (sum_f_R0 (fun l => sum_f_R0 (fun k => M i k * N k l * x l) d) d).
- apply sum_f_R0_ext. intros l _.
  rewrite Rmult_comm.
  rewrite <- (sum_f_R0_scal (fun k => M i k * N k l) (x l)).
  apply sum_f_R0_ext. intros k _. ring.
- rewrite sum_f_R0_swap.
  apply sum_f_R0_ext. intros k _.
  transitivity (sum_f_R0 (fun l => (M i k) * (N k l * x l)) d).
  + apply sum_f_R0_ext. intros l _. ring.
  + rewrite sum_f_R0_scal. reflexivity.
Qed.

Lemma mv_mscale (s : R) (M : nat -> nat -> R) (x : nat -> R) (i : nat) :
  mv d (mscale s M) x i = s * mv d M x i.
Proof.
unfold mv, mscale.
transitivity (sum_f_R0 (fun k => s * (M i k * x k)) d).
- apply sum_f_R0_ext. intros k _. ring.
- apply sum_f_R0_scal.
Qed.

Lemma opnorm2_le_mul (M N : nat -> nat -> R) (a b : R) :
  0 <= a -> opnorm2_le d M a -> opnorm2_le d N b -> opnorm2_le d (mmul M N) (a * b).
Proof.
intros Ha HM HN x.
assert (Heq : nsq d (mv d (mmul M N) x) = nsq d (mv d M (mv d N x))).
{ unfold nsq, dotp. apply sum_f_R0_ext. intros i _. rewrite mv_mmul. reflexivity. }
rewrite Heq.
apply Rle_trans with (a * nsq d (mv d N x)).
- apply HM.
- replace (a * b * nsq d x) with (a * (b * nsq d x)) by ring.
  apply Rmult_le_compat_l; [exact Ha | apply HN].
Qed.

Lemma opnorm2_le_scale (M : nat -> nat -> R) (B s : R) :
  opnorm2_le d M B -> opnorm2_le d (mscale s M) (s * s * B).
Proof.
intros HM x.
assert (Heq : nsq d (mv d (mscale s M) x) = s * s * nsq d (mv d M x)).
{ unfold nsq, dotp.
  transitivity (sum_f_R0 (fun i => (s * mv d M x i) * (s * mv d M x i)) d).
  - apply sum_f_R0_ext. intros i _. rewrite mv_mscale. reflexivity.
  - transitivity (sum_f_R0 (fun i => (s * s) * (mv d M x i * mv d M x i)) d).
    + apply sum_f_R0_ext. intros i _. ring.
    + apply sum_f_R0_scal. }
rewrite Heq.
replace (s * s * B * nsq d x) with (s * s * (B * nsq d x)) by ring.
apply Rmult_le_compat_l; [nra | apply HM].
Qed.

End OperatorNormAlgebra.

Section CovarianceOperatorNormGeneralDim.

(* Ambient vector dimension index range 0..d, and weighted-term index
   range 0..m (matching a finite index set {0,...,m} of "regions" of
   the paper's attention sum). *)
Variable d m : nat.
Variable w : nat -> R.
Variable v c : nat -> (nat -> R).
Hypothesis w0 : forall j, (j <= m)%nat -> 0 <= w j.

(* The weighted-covariance matrix Cov_w(V,C), entry (i,k) -- [v]/[c] are
   ALREADY the centered vectors (V_j - Vbar, C_j - Cbar), matching
   OperatorNormAttention.v's own docstring convention. *)
Definition covmat (i k : nat) : R := sum_f_R0 (fun j => w j * v j i * c j k) m.

Definition varv : R := sum_f_R0 (fun j => w j * nsq d (v j)) m.
Definition varc : R := sum_f_R0 (fun j => w j * nsq d (c j)) m.

Lemma varv_ge0 : 0 <= varv.
Proof.
unfold varv. apply sum_f_R0_nonneg.
intros j Hj. pose proof (w0 j Hj). pose proof (nsq_nonneg d (v j)). nra.
Qed.

Lemma varc_ge0 : 0 <= varc.
Proof.
unfold varc. apply sum_f_R0_nonneg.
intros j Hj. pose proof (w0 j Hj). pose proof (nsq_nonneg d (c j)). nra.
Qed.

(* [Cov_w(V,C) x]_i = sum_j w_j <c_j,x> v_j(i) -- the general-dimension
   analog of OperatorNormAttention.v's [cov_mul]. *)
Lemma cov_mul (x : nat -> R) (i : nat) :
  mv d covmat x i = sum_f_R0 (fun j => w j * dotp d (c j) x * v j i) m.
Proof.
unfold mv.
transitivity (sum_f_R0 (fun k => sum_f_R0 (fun j => w j * v j i * c j k * x k) m) d).
- apply sum_f_R0_ext. intros k _. unfold covmat.
  rewrite Rmult_comm.
  rewrite <- (sum_f_R0_scal (fun j => w j * v j i * c j k) (x k)).
  apply sum_f_R0_ext. intros j _. ring.
- rewrite sum_f_R0_swap.
  apply sum_f_R0_ext. intros j _.
  unfold dotp.
  transitivity (sum_f_R0 (fun k => (w j * v j i) * (c j k * x k)) d).
  + apply sum_f_R0_ext. intros k _. ring.
  + rewrite (sum_f_R0_scal (fun k => c j k * x k) (w j * v j i)). ring.
Qed.

(* The central result: ||Cov_w(V,C)||_op^2 <= Var_w(V) Var_w(C) -- the
   general-dimension matrix version of the Popoviciu/Cauchy-Schwarz
   bound, mirroring OperatorNormAttention.v's [opnorm2_le_cov] proof
   step for step (weighted Cauchy-Schwarz, twice, plus a degenerate-case
   split on nsq y = 0). *)
Theorem opnorm2_le_cov : opnorm2_le d covmat (varv * varc).
Proof.
intro x.
set (y := mv d covmat x).
assert (hy : nsq d y = sum_f_R0 (fun j => w j * (dotp d (c j) x * dotp d (v j) y)) m).
{ unfold nsq at 1. unfold dotp at 1.
  transitivity (sum_f_R0 (fun i => (sum_f_R0 (fun j => w j * dotp d (c j) x * v j i) m) * y i) d).
  - apply sum_f_R0_ext. intros i _. unfold y at 1. rewrite cov_mul. reflexivity.
  - rewrite (sum_f_R0_ext
      (fun i => (sum_f_R0 (fun j => w j * dotp d (c j) x * v j i) m) * y i)
      (fun i => sum_f_R0 (fun j => w j * dotp d (c j) x * v j i * y i) m) d).
    + rewrite sum_f_R0_swap.
      apply sum_f_R0_ext. intros j _.
      transitivity (sum_f_R0 (fun i => (w j * dotp d (c j) x) * (v j i * y i)) d).
      * apply sum_f_R0_ext. intros i _. ring.
      * rewrite sum_f_R0_scal.
        replace (sum_f_R0 (fun i => v j i * y i) d) with (dotp d (v j) y)
          by (unfold dotp; reflexivity).
        ring.
    + intros i _.
      rewrite Rmult_comm.
      rewrite <- (sum_f_R0_scal (fun j => w j * dotp d (c j) x * v j i) (y i)).
      apply sum_f_R0_ext. intros j _. ring. }
assert (wA_nonneg : 0 <= sum_f_R0 (fun j => w j * (dotp d (c j) x * dotp d (c j) x)) m).
{ apply sum_f_R0_nonneg. intros j Hj. pose proof (w0 j Hj) as Hw.
  pose proof (Rle_0_sqr (dotp d (c j) x)) as Hsq. unfold Rsqr in Hsq. nra. }
assert (wC_nonneg2 : 0 <= sum_f_R0 (fun j => w j * (dotp d (v j) y * dotp d (v j) y)) m).
{ apply sum_f_R0_nonneg. intros j Hj. pose proof (w0 j Hj) as Hw.
  pose proof (Rle_0_sqr (dotp d (v j) y)) as Hsq. unfold Rsqr in Hsq. nra. }
assert (Hvarc_eq : sum_f_R0 (fun j => w j * (nsq d (c j) * nsq d x)) m = varc * nsq d x).
{ transitivity (sum_f_R0 (fun j => nsq d x * (w j * nsq d (c j))) m).
  - apply sum_f_R0_ext. intros j _. ring.
  - rewrite sum_f_R0_scal. unfold varc. ring. }
assert (b1 : sum_f_R0 (fun j => w j * (dotp d (c j) x * dotp d (c j) x)) m <= varc * nsq d x).
{ rewrite <- Hvarc_eq.
  apply sum_f_R0_le. intros j Hj.
  apply Rmult_le_compat_l; [apply (w0 j Hj) | apply cauchy_schwarz]. }
assert (Hvarv_eq : sum_f_R0 (fun j => w j * (nsq d (v j) * nsq d y)) m = varv * nsq d y).
{ transitivity (sum_f_R0 (fun j => nsq d y * (w j * nsq d (v j))) m).
  - apply sum_f_R0_ext. intros j _. ring.
  - rewrite sum_f_R0_scal. unfold varv. ring. }
assert (b2 : sum_f_R0 (fun j => w j * (dotp d (v j) y * dotp d (v j) y)) m <= varv * nsq d y).
{ rewrite <- Hvarv_eq.
  apply sum_f_R0_le. intros j Hj.
  apply Rmult_le_compat_l; [apply (w0 j Hj) | apply cauchy_schwarz]. }
assert (step1 : nsq d y * nsq d y <=
        sum_f_R0 (fun j => w j * (dotp d (c j) x * dotp d (c j) x)) m
        * sum_f_R0 (fun j => w j * (dotp d (v j) y * dotp d (v j) y)) m).
{ rewrite hy.
  pose proof (weighted_cauchy_schwarz_uncentered m w (fun j => dotp d (c j) x)
                (fun j => dotp d (v j) y) w0) as hcs.
  unfold wA, wB, wC in hcs. exact hcs. }
assert (step2 : sum_f_R0 (fun j => w j * (dotp d (c j) x * dotp d (c j) x)) m
        * sum_f_R0 (fun j => w j * (dotp d (v j) y * dotp d (v j) y)) m
        <= varc * nsq d x * (varv * nsq d y)).
{ apply Rmult_le_compat; [exact wA_nonneg | exact wC_nonneg2 | exact b1 | exact b2]. }
assert (key : nsq d y * nsq d y <= varc * nsq d x * (varv * nsq d y))
  by (eapply Rle_trans; [exact step1 | exact step2]).
assert (K0 : 0 <= varv * varc * nsq d x).
{ apply Rmult_le_pos; [apply Rmult_le_pos; [apply varv_ge0 | apply varc_ge0] | apply nsq_nonneg]. }
change (nsq d y <= varv * varc * nsq d x).
destruct (Rle_or_lt (nsq d y) 0) as [hle | hgt].
- assert (Hy0 : nsq d y = 0) by (pose proof (nsq_nonneg d y); lra).
  rewrite Hy0. exact K0.
- replace (varc * nsq d x * (varv * nsq d y)) with ((varv * varc * nsq d x) * nsq d y) in key by ring.
  apply (Rmult_le_reg_r (nsq d y)); [exact hgt | exact key].
Qed.

(* The abstract-threshold form of Apendice K.3: given a bound bq on Wq's own
   operator norm and T large enough that Var_w(V) Var_w(C) bq <= T^2, the
   scaled Jacobian (1/T) Cov_w(V,C) Wq is nonexpansive (opnorm2_le _ 1).
   Mirrors OperatorNormAttention.v's [attention_nonexpansive] step for step. *)
Theorem attention_nonexpansive (T : R) (Wq : nat -> nat -> R) (bq : R) :
  0 < T -> opnorm2_le d Wq bq ->
  varv * varc * bq <= T * T ->
  opnorm2_le d (mscale (/ T) (mmul d covmat Wq)) 1.
Proof.
intros T0 Hq HT x.
assert (h1 : opnorm2_le d (mmul d covmat Wq) (varv * varc * bq)).
{ apply opnorm2_le_mul.
  - apply Rmult_le_pos; [apply varv_ge0 | apply varc_ge0].
  - exact opnorm2_le_cov.
  - exact Hq. }
assert (h2 : opnorm2_le d (mscale (/ T) (mmul d covmat Wq))
               ((/ T) * (/ T) * (varv * varc * bq))).
{ apply opnorm2_le_scale. exact h1. }
assert (Hne : T <> 0) by lra.
pose proof (Rinv_l T Hne) as HTT.
assert (Hfrac : (/ T) * (/ T) * (varv * varc * bq) <= 1).
{ apply (Rmult_le_reg_r (T * T)); [nra |].
  replace (1 * (T * T)) with (T * T) by ring.
  replace (/ T * / T * (varv * varc * bq) * (T * T))
    with ((/ T * T) * (/ T * T) * (varv * varc * bq)) by ring.
  rewrite HTT. lra. }
apply Rle_trans with ((/ T) * (/ T) * (varv * varc * bq) * nsq d x).
- apply h2.
- apply Rmult_le_compat_r; [apply nsq_nonneg | exact Hfrac].
Qed.

(* Unconditional exact-ratio version of attention_nonexpansive above -- the
   SAME h1/h2 steps, without the final clamp to 1. Always true for T>0;
   whether the ratio is <1 (contraction), =1, or >1 depends on T vs the
   threshold, decided separately below. *)
Theorem attention_ratio_bound (T : R) (Wq : nat -> nat -> R) (bq : R) :
  0 < T -> opnorm2_le d Wq bq ->
  opnorm2_le d (mscale (/ T) (mmul d covmat Wq)) ((/ T) * (/ T) * (varv * varc * bq)).
Proof.
intros T0 Hq.
assert (h1 : opnorm2_le d (mmul d covmat Wq) (varv * varc * bq)).
{ apply opnorm2_le_mul.
  - apply Rmult_le_pos; [apply varv_ge0 | apply varc_ge0].
  - exact opnorm2_le_cov.
  - exact Hq. }
apply opnorm2_le_scale. exact h1.
Qed.

(* If T strictly exceeds the threshold, that same ratio is strictly < 1:
   attention_ratio_bound then gives a genuine contraction, not just
   nonexpansiveness. *)
Theorem attention_ratio_lt_1 (T : R) (bq : R) :
  0 < T -> varv * varc * bq < T * T ->
  (/ T) * (/ T) * (varv * varc * bq) < 1.
Proof.
intros T0 HT.
apply (Rmult_lt_reg_r (T * T)); [nra |].
replace (1 * (T * T)) with (T * T) by ring.
replace (/ T * / T * (varv * varc * bq) * (T * T))
  with ((/ T * T) * (/ T * T) * (varv * varc * bq)) by ring.
assert (Hne : T <> 0) by lra.
rewrite (Rinv_l T Hne). lra.
Qed.

End CovarianceOperatorNormGeneralDim.
