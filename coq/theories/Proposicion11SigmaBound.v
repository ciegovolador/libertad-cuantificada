(**********************************************************************)
(* Operator-norm bound on the feedback matrix of a fast equilibrium,   *)
(* and the imaginary-part bound it gives on the slow Jacobian.         *)
(*                                                                      *)
(* Setting. The fast state x lives in R^(d+1), the slow parameters      *)
(* theta in R^(m+1). The fast map F has partial Jacobians Dx (d x d)    *)
(* and Dt (d x m); G (m x d) is the mixed second derivative of the      *)
(* slow objectives. The sensitivity Z = D_theta x* of the fixed point   *)
(* is characterized by the differentiated fixed-point equation           *)
(*      (I - Dx) Z = Dt,                                                *)
(* written entrywise, with no inverse matrix. The feedback matrix is    *)
(* Sigma = G Z = G (I - Dx)^(-1) Dt.                                    *)
(*                                                                      *)
(* sigma_min(I - Dx) is represented by its defining property: a number  *)
(* sg > 0 with  sg^2 |y|^2 <= |(I - Dx) y|^2  for every y. All norms   *)
(* are squared (opnorm2_le M B means |M x|^2 <= B |x|^2), so the        *)
(* bound ||Sigma||_2 <= ||G||_2 ||Dt||_2 / sigma_min reads              *)
(*      opnorm2_le Sigma ((g f / sg)^2).                                *)
(*                                                                      *)
(* Results:                                                             *)
(*  - p11s_mv_comp: the product matrix acts as the composition.        *)
(*  - p11s_resolvent_bound: |Z x|^2 <= (f/sg)^2 |x|^2.                  *)
(*  - p11s_sigma_opnorm: |Sigma x|^2 <= (g f/sg)^2 |x|^2.                *)
(*  - p11s_imag_part: for an eigenpair of J = H + Sigma (H symmetric),  *)
(*    |Im lambda| <= g f / sg, composing with the antisymmetric-half     *)
(*    bound and Bendixson's imaginary-part bound.                       *)
(*  - p11s_sigma_from_form: if <y, Dx y> <= l |y|^2 with l < 1 (for a    *)
(*    symmetric Dx, l is its largest eigenvalue), then 1 - l is a        *)
(*    valid sigma_min of I - Dx. No symmetry is needed for this step.    *)
(*  - p11s_sigma_from_opnorm: if ||Dx||_2 <= r < 1, then 1 - r is a     *)
(*    valid sigma_min of I - Dx (reverse triangle inequality).          *)
(*  - p11s_sigma_sharp: an eigenvector Dx v = l v caps every valid       *)
(*    sigma_min at |1 - l|; with the form bound this makes 1 - l_max    *)
(*    the exact sigma_min for a symmetric Dx with spectrum below 1.     *)
(*  - p11s_imag_part_form / p11s_imag_part_opnorm: the end-to-end       *)
(*    bounds |Im lambda| <= g f/(1 - l) and <= g f/(1 - r).             *)
(*                                                                      *)
(* Not proved here, but proved in the native block: for a real          *)
(* normal Dx, ||Dx||_2 <= rho(Dx) and sigma_min(I - Dx) >= 1 - rho(Dx), *)
(* by the unitary diagonalization (normal_sigma_min_spectral in         *)
(* theories_native/NormalSigmaMinSpectral.v); its conclusion is         *)
(* HKlow with sg = 1 - rho, term by term. Not proved: that a            *)
(* symmetric Dx satisfies the form bound with l = lambda_max; the       *)
(* normal case already covers symmetric Dx. Here the spectral radius    *)
(* enters only through these hypotheses.                                *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Open Scope R_scope.

(* ---- small helpers ---- *)

Lemma p11s_nsq_ext (k : nat) (x y : nat -> R) :
  (forall i, (i <= k)%nat -> x i = y i) -> nsq k x = nsq k y.
Proof.
  intro H. unfold nsq, dotp. apply sum_f_R0_ext. intros i Hi. rewrite (H i Hi). reflexivity.
Qed.

(* matrix product with inner dimension 0..d *)
Definition p11s_mmul (d : nat) (P Q : nat -> nat -> R) (i j : nat) : R :=
  sum_f_R0 (fun l => P i l * Q l j) d.

(* (P Q) x = P (Q x), Q with columns 0..m and P with columns 0..d *)
Lemma p11s_mv_comp (d m : nat) (P Q : nat -> nat -> R) (x : nat -> R) (i : nat) :
  mv m (p11s_mmul d P Q) x i = mv d P (mv m Q x) i.
Proof.
  unfold mv, p11s_mmul.
  transitivity (sum_f_R0 (fun j => sum_f_R0 (fun l => P i l * Q l j * x j) d) m).
  - apply sum_f_R0_ext. intros j _.
    rewrite Rmult_comm, <- sum_f_R0_scal. apply sum_f_R0_ext. intros l _. ring.
  - pose proof (sum_f_R0_swap (fun j l => P i l * Q l j * x j) m d) as Hs.
    cbv beta in Hs. rewrite Hs.
    apply sum_f_R0_ext. intros l _.
    rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros j _. ring.
Qed.

(* (I - D) y, without an identity matrix *)
Definition p11s_imv (d : nat) (D : nat -> nat -> R) (y : nat -> R) (i : nat) : R :=
  y i - mv d D y i.

(* ==================================================================== *)
(* The feedback bound.                                                   *)
(* ==================================================================== *)

Section SigmaBound.

Variables d m : nat.
Variables G Dx Dt Z : nat -> nat -> R.

(* (I - Dx) Z = Dt, entrywise on the actual index ranges *)
Hypothesis HZ : forall l j, (l <= d)%nat -> (j <= m)%nat ->
  Z l j - p11s_mmul d Dx Z l j = Dt l j.

Variables g f sg : R.
Hypothesis Hg : 0 <= g.
Hypothesis Hf : 0 <= f.
Hypothesis Hsg : 0 < sg.
Hypothesis HG : forall y, nsq m (mv d G y) <= g * g * nsq d y.
Hypothesis HDt : forall x, nsq d (mv m Dt x) <= f * f * nsq m x.
Hypothesis HKlow : forall y, sg * sg * nsq d y <= nsq d (p11s_imv d Dx y).

Definition p11s_Sig : nat -> nat -> R := p11s_mmul d G Z.

(* (I - Dx)(Z x) = Dt x on 0..d *)
Lemma p11s_resolvent_eq (x : nat -> R) (l : nat) : (l <= d)%nat ->
  p11s_imv d Dx (mv m Z x) l = mv m Dt x l.
Proof.
  intro Hl. unfold p11s_imv.
  rewrite <- (p11s_mv_comp d m Dx Z x l).
  unfold mv.
  rewrite <- sum_f_R0_minus. apply sum_f_R0_ext. intros j Hj.
  rewrite <- (HZ l j Hl Hj). ring.
Qed.

(* ||(I - Dx)^(-1) Dt|| <= f / sg, squared *)
Theorem p11s_resolvent_bound (x : nat -> R) :
  sg * sg * nsq d (mv m Z x) <= f * f * nsq m x.
Proof.
  apply (Rle_trans _ (nsq d (p11s_imv d Dx (mv m Z x)))); [apply HKlow|].
  rewrite (p11s_nsq_ext d _ (mv m Dt x)) by (intros; apply p11s_resolvent_eq; assumption).
  apply HDt.
Qed.

Theorem p11s_sigma_opnorm :
  opnorm2_le m p11s_Sig ((g * f / sg) * (g * f / sg)).
Proof.
  intro x. unfold p11s_Sig.
  rewrite (p11s_nsq_ext m _ (mv d G (mv m Z x)))
    by (intros; apply p11s_mv_comp).
  pose proof (HG (mv m Z x)) as H1.
  pose proof (p11s_resolvent_bound x) as H2.
  pose proof (nsq_nonneg d (mv m Z x)) as Hw.
  pose proof (nsq_nonneg m x) as Hx.
  assert (Hgg : 0 <= g * g) by nra.
  assert (H3 : sg * sg * nsq m (mv d G (mv m Z x)) <= g * g * (f * f * nsq m x)).
  { apply (Rle_trans _ (sg * sg * (g * g * nsq d (mv m Z x)))).
    - apply Rmult_le_compat_l; [nra | exact H1].
    - replace (sg * sg * (g * g * nsq d (mv m Z x)))
        with (g * g * (sg * sg * nsq d (mv m Z x))) by ring.
      apply Rmult_le_compat_l; [exact Hgg | exact H2]. }
  apply (Rmult_le_reg_l (sg * sg)); [nra|].
  replace (sg * sg * ((g * f / sg) * (g * f / sg) * nsq m x))
    with (g * g * (f * f * nsq m x)) by (field; lra).
  exact H3.
Qed.

Lemma p11s_opSig_nonneg : 0 <= g * f / sg.
Proof.
  unfold Rdiv. apply Rmult_le_pos; [nra|].
  left. apply Rinv_0_lt_compat. exact Hsg.
Qed.

(* the antisymmetric half of Sigma inherits the bound *)
Theorem p11s_A_opnorm :
  opnorm2_le m (prop10_A p11s_Sig) ((g * f / sg) * (g * f / sg)).
Proof.
  exact (opnorm2_le_antisym_half m p11s_Sig _
           (Rmult_le_pos _ _ p11s_opSig_nonneg p11s_opSig_nonneg) p11s_sigma_opnorm).
Qed.

(* J = H + Sigma, H symmetric; an eigenpair lambda = a + b i, v = x + y i
   of J. Then |b| <= ||G|| ||Dt|| / sigma_min(I - Dx). *)
Variable H : nat -> nat -> R.
Hypothesis HH_sym : forall i j, H i j = H j i.

Theorem p11s_imag_part (a b : R) (x y : nat -> R)
  (Hre : forall i, mv m (prop10_J H p11s_Sig) x i = a * x i - b * y i)
  (Him : forall i, mv m (prop10_J H p11s_Sig) y i = b * x i + a * y i)
  (Hxy : 0 < nsq m x + nsq m y) :
  - (g * f / sg) <= b <= g * f / sg.
Proof.
  assert (HJ : forall v i, mv m (prop10_J H p11s_Sig) v i
                = mv m (J (prop10_S H p11s_Sig) (prop10_A p11s_Sig)) v i).
  { intros v i. apply mv_ext_matrix. intro j. unfold J. apply prop10_J_eq. }
  apply (bendixson_imag_part m (prop10_S H p11s_Sig) (prop10_A p11s_Sig)
           (prop10_S_sym H p11s_Sig HH_sym) (prop10_A_antisym p11s_Sig)
           a b x y).
  - intro i. rewrite <- (HJ x i). apply Hre.
  - intro i. rewrite <- (HJ y i). apply Him.
  - exact Hxy.
  - exact p11s_opSig_nonneg.
  - exact p11s_A_opnorm.
Qed.

End SigmaBound.

(* ==================================================================== *)
(* Lower bounds on sigma_min(I - Dx) from bounds on Dx.                  *)
(* ==================================================================== *)

Section SigmaMin.

Variable d : nat.
Variable Dx : nat -> nat -> R.

Lemma p11s_dotp_imv (y : nat -> R) :
  dotp d y (p11s_imv d Dx y) = nsq d y - qform d Dx y.
Proof.
  unfold qform, nsq, dotp, p11s_imv.
  rewrite <- sum_f_R0_minus. apply sum_f_R0_ext. intros i _. ring.
Qed.

(* the quadratic form of Dx bounded above by l < 1 gives sigma_min >= 1 - l *)
Theorem p11s_sigma_from_form (l : R) :
  l < 1 -> (forall y, qform d Dx y <= l * nsq d y) ->
  forall y, (1 - l) * (1 - l) * nsq d y <= nsq d (p11s_imv d Dx y).
Proof.
  intros Hl Hform y.
  pose proof (nsq_nonneg d y) as Hy.
  pose proof (nsq_nonneg d (p11s_imv d Dx y)) as Hw.
  pose proof (cauchy_schwarz d y (p11s_imv d Dx y)) as HCS.
  rewrite p11s_dotp_imv in HCS.
  pose proof (Hform y) as Hf.
  assert (Hlow : (1 - l) * nsq d y <= nsq d y - qform d Dx y) by lra.
  assert (Hlow0 : 0 <= (1 - l) * nsq d y) by (apply Rmult_le_pos; lra).
  assert (Hsq : ((1 - l) * nsq d y) * ((1 - l) * nsq d y)
                <= nsq d y * nsq d (p11s_imv d Dx y)).
  { apply (Rle_trans _ ((nsq d y - qform d Dx y) * (nsq d y - qform d Dx y))); [|exact HCS].
    apply Rmult_le_compat; assumption. }
  destruct (Req_dec (nsq d y) 0) as [H0 | Hpos].
  - rewrite H0. nra.
  - assert (Hp : 0 < nsq d y) by lra.
    apply (Rmult_le_reg_l (nsq d y)); [exact Hp|].
    replace (nsq d y * ((1 - l) * (1 - l) * nsq d y))
      with (((1 - l) * nsq d y) * ((1 - l) * nsq d y)) by ring.
    exact Hsq.
Qed.

(* ||Dx||_2 <= r < 1 gives sigma_min(I - Dx) >= 1 - r *)
Theorem p11s_sigma_from_opnorm (r : R) :
  0 <= r -> r < 1 -> opnorm2_le d Dx (r * r) ->
  forall y, (1 - r) * (1 - r) * nsq d y <= nsq d (p11s_imv d Dx y).
Proof.
  intros Hr0 Hr1 Hop. apply p11s_sigma_from_form; [exact Hr1|].
  intro y. exact (proj2 (qform_bound_from_opnorm d Dx r Hr0 Hop y)).
Qed.

(* sharpness: an eigenvector of Dx with eigenvalue l caps every valid
   sigma_min at |1 - l| *)
Theorem p11s_sigma_sharp (l sg : R) (v : nat -> R) :
  (forall i, (i <= d)%nat -> mv d Dx v i = l * v i) ->
  0 < nsq d v ->
  sg * sg * nsq d v <= nsq d (p11s_imv d Dx v) ->
  sg * sg <= (1 - l) * (1 - l).
Proof.
  intros Hev Hv Hlow.
  assert (Heq : nsq d (p11s_imv d Dx v) = (1 - l) * (1 - l) * nsq d v).
  { unfold nsq, dotp, p11s_imv.
    rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros i Hi.
    rewrite (Hev i Hi). ring. }
  rewrite Heq in Hlow.
  apply (Rmult_le_reg_r (nsq d v)); [exact Hv | lra].
Qed.

End SigmaMin.

(* ==================================================================== *)
(* End to end: the imaginary part of every eigenvalue of J = H + Sigma   *)
(* is bounded by ||G|| ||Dt|| / (1 - l), and by ||G|| ||Dt|| / (1 - r).  *)
(* ==================================================================== *)

Section EndToEnd.

Variables d m : nat.
Variables G Dx Dt Z H : nat -> nat -> R.
Hypothesis HZ : forall l j, (l <= d)%nat -> (j <= m)%nat ->
  Z l j - p11s_mmul d Dx Z l j = Dt l j.
Hypothesis HH_sym : forall i j, H i j = H j i.
Variables g f : R.
Hypothesis Hg : 0 <= g.
Hypothesis Hf : 0 <= f.
Hypothesis HG : forall y, nsq m (mv d G y) <= g * g * nsq d y.
Hypothesis HDt : forall x, nsq d (mv m Dt x) <= f * f * nsq m x.

Variables a b : R.
Variables x y : nat -> R.
Hypothesis Hre : forall i, mv m (prop10_J H (p11s_Sig d G Z)) x i = a * x i - b * y i.
Hypothesis Him : forall i, mv m (prop10_J H (p11s_Sig d G Z)) y i = b * x i + a * y i.
Hypothesis Hxy : 0 < nsq m x + nsq m y.

Theorem p11s_imag_part_form (l : R) :
  l < 1 -> (forall v, qform d Dx v <= l * nsq d v) ->
  - (g * f / (1 - l)) <= b <= g * f / (1 - l).
Proof.
  intros Hl Hform.
  apply (p11s_imag_part d m G Dx Dt Z HZ g f (1 - l) Hg Hf ltac:(lra) HG HDt
           (p11s_sigma_from_form d Dx l Hl Hform) H HH_sym a b x y Hre Him Hxy).
Qed.

Theorem p11s_imag_part_opnorm (r : R) :
  0 <= r -> r < 1 -> opnorm2_le d Dx (r * r) ->
  - (g * f / (1 - r)) <= b <= g * f / (1 - r).
Proof.
  intros Hr0 Hr1 Hop.
  apply (p11s_imag_part d m G Dx Dt Z HZ g f (1 - r) Hg Hf ltac:(lra) HG HDt
           (p11s_sigma_from_opnorm d Dx r Hr0 Hr1 Hop) H HH_sym a b x y Hre Him Hxy).
Qed.

End EndToEnd.
