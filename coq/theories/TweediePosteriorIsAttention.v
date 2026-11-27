(**********************************************************************)
(* TweediePosteriorIsAttention.v                                      *)
(*                                                                    *)
(* THE POSTERIOR MEAN OF A DIFFUSION DENOISER IS ATTENTION.           *)
(* N points mu_i with a uniform prior, Gaussian noise of variance t.  *)
(* Bayes gives posterior weights proportional to exp(-|x-mu_i|^2/2t). *)
(* Expanding |x-mu_i|^2 = |x|^2 - 2<x,mu_i> + |mu_i|^2 (Hpol, true in *)
(* every inner-product space, so in any dimension), the factor        *)
(* exp(-|x|^2/2t) is common and cancels:                              *)
(*  - the posterior is the softmax of <x,mu_i> - |mu_i|^2/2 at T = t  *)
(*    (tw_posterior_is_softmax);                                      *)
(*  - the posterior mean of any value read from the points is the     *)
(*    attention output (tw_posterior_mean_is_attention);              *)
(*  - with points of equal norm the bias cancels (tw_equal_norms);    *)
(*  - at the two points +-1 the mean is tanh(x/t) (tw_two_points_tanh). *)
(* No measure theory: the prior is discrete, and Bayes' rule for a    *)
(* discrete prior is the weight formula itself.                       *)
(*                                                                    *)
(* 5 Qed, 0 Admitted; coqc and ./coq/check.sh exit 0.                 *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.GibbsVariationalGeneralR.
Open Scope R_scope.

Section TweedieAttention.

(* N = n+1 points mu_i in an inner-product space of any dimension, a query x, noise variance t.
   Only inner products enter: d i = <x, mu_i>, m i = |mu_i|^2, nx = |x|^2, and the squared
   distance sq i = |x - mu_i|^2, which in every inner-product space expands as Hpol. *)
Variable n : nat.
Variable t nx : R.
Variables sq d m : nat -> R.
Hypothesis Ht : 0 < t.
Hypothesis Hpol : forall i, sq i = nx - 2 * d i + m i.

(* Bayes with a uniform prior on the points: posterior weight = likelihood / total *)
Definition tw_lik (i : nat) : R := exp (- sq i / (2 * t)).
Definition tw_post (i : nat) : R := tw_lik i / sum_f_R0 tw_lik n.

(* softmax of the valences <x, mu_i> - |mu_i|^2 / 2 at temperature t *)
Definition tw_val (i : nat) : R := d i - m i / 2.
Definition tw_att (i : nat) : R :=
  exp (tw_val i / t) / sum_f_R0 (fun j => exp (tw_val j / t)) n.

Lemma tw_lik_factor (i : nat) : tw_lik i = exp (- nx / (2 * t)) * exp (tw_val i / t).
Proof.
  unfold tw_lik, tw_val. rewrite <- exp_plus. f_equal. rewrite Hpol. field. lra.
Qed.

Theorem tw_posterior_is_softmax (i : nat) : tw_post i = tw_att i.
Proof.
  unfold tw_post, tw_att.
  assert (Hs : sum_f_R0 tw_lik n
               = exp (- nx / (2 * t)) * sum_f_R0 (fun j => exp (tw_val j / t)) n).
  { rewrite <- gv_sum_scal. apply gv_sum_ext. intros j _. apply tw_lik_factor. }
  assert (Hpos : 0 < sum_f_R0 (fun j => exp (tw_val j / t)) n)
    by (apply gv_sum_pos; intros j _; apply exp_pos).
  pose proof (exp_pos (- nx / (2 * t))) as He.
  rewrite Hs, tw_lik_factor. field. lra.
Qed.

(* the posterior mean of any value read from the points is the attention output *)
Theorem tw_posterior_mean_is_attention (v : nat -> R) :
  sum_f_R0 (fun i => tw_post i * v i) n = sum_f_R0 (fun i => tw_att i * v i) n.
Proof. apply gv_sum_ext. intros i _. rewrite tw_posterior_is_softmax. reflexivity. Qed.

(* with points of equal norm the bias cancels: plain dot-product attention *)
Theorem tw_equal_norms (m0 : R) (Hm : forall i, m i = m0) (i : nat) :
  tw_att i = exp (d i / t) / sum_f_R0 (fun j => exp (d j / t)) n.
Proof.
  unfold tw_att, tw_val.
  assert (F : forall j, exp ((d j - m j / 2) / t) = exp (- m0 / (2 * t)) * exp (d j / t)).
  { intro j. rewrite <- exp_plus. f_equal. rewrite Hm. field. lra. }
  rewrite F. rewrite (gv_sum_ext _ (fun j => exp (- m0 / (2 * t)) * exp (d j / t))) by (intros j _; apply F).
  rewrite gv_sum_scal.
  assert (Hpos : 0 < sum_f_R0 (fun j => exp (d j / t)) n)
    by (apply gv_sum_pos; intros j _; apply exp_pos).
  pose proof (exp_pos (- m0 / (2 * t))). field. lra.
Qed.

End TweedieAttention.

(* the two points +-1: the posterior mean is tanh(x/t) *)
Theorem tw_two_points_tanh (x t : R) (Ht : 0 < t) :
  let sq := fun i : nat => match i with O => (x - 1) * (x - 1) | _ => (x + 1) * (x + 1) end in
  let v := fun i : nat => match i with O => 1 | _ => -1 end in
  sum_f_R0 (fun i => tw_post 1 t sq i * v i) 1 = mytanh (x / t).
Proof.
  intros sq v.
  rewrite (tw_posterior_mean_is_attention 1 t (x * x)
             sq (fun i => match i with O => x | _ => - x end) (fun _ => 1) Ht).
  2: { intro i. destruct i; unfold sq; ring. }
  rewrite (gv_sum_ext _ (fun i => exp ((match i with O => x | _ => - x end) / t)
                                  / sum_f_R0 (fun j => exp ((match j with O => x | _ => - x end) / t)) 1
                                  * v i)).
  2: { intros i _. rewrite (tw_equal_norms 1 t (fun i => match i with O => x | _ => - x end)
                             (fun _ => 1) Ht 1 (fun _ => eq_refl)). reflexivity. }
  simpl. unfold v, mytanh.
  replace (- x / t) with (- (x / t)) by (field; lra).
  pose proof (exp_pos (x / t)). pose proof (exp_pos (- (x / t))).
  field. lra.
Qed.
