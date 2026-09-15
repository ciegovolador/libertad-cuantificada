(**********************************************************************)
(* SharedRepertoireSymmetryBreaking.v                                 *)
(*                                                                    *)
(* Two players with the SAME repertoire need not converge to the same *)
(* identity (2026-09-11, night).  Found while checking a corollary:    *)
(* identical banks give a potential game at the symmetric fixed point *)
(* p = e (kappa = 0 to 1e-13) -- and that fixed point is a SADDLE in   *)
(* 42 of 48 instances; a 1e-6 perturbation drives the game to an       *)
(* asymmetric fixed point with |p - e| ~ 0.5-4.6 (artifact key           *)
(* symmetry_breaking.final_asymmetry).                                  *)
(*                                                                    *)
(* Structure (hand derivative, verified by finite differences):        *)
(*  * at any fixed point of the satiated game the weighted mean of     *)
(*    the regions vanishes, so the cross block is w (I + e p^T) with w  *)
(*    the attention weight on the partner;                              *)
(*  * the antisymmetric part of the joint Jacobian is therefore         *)
(*    (w_e^P - w_p^E)/2 times the block [[0, I+ep^T], [-(I+ep^T)^T, 0]] *)
(*    -- the game is a potential game at its fixed point iff the two    *)
(*    partition functions coincide (antisymmetric_part_at_fixed_point,  *)
(*    cross_block_norm_bound: kappa <= |dw|/2 (1 + |e||p|));            *)
(*  * with identical banks and p = e = x the Jacobian is                *)
(*    [[H, wB], [wB, H]], B = I + x x^T, and the antisymmetric mode      *)
(*    (v, -v) is invariant with action T = H - wB                        *)
(*    (antisymmetric_mode_is_invariant, on pairs of d-vectors);          *)
(*  * B >= I, so  w > lambda_min(H)  makes q_T(v) < 0 for the flattest   *)
(*    direction v of H (transverse_negative_if_attention_exceeds_        *)
(*    flattest_variance), and the linearized step expands along (v,-v)  *)
(*    (expanding_direction).                                             *)
(* Reading: when the attention each player pays the other exceeds the   *)
(* flattest variance of its own repertoire, the shared identity is       *)
(* unstable and the pair differentiates -- along the direction its own   *)
(* repertoire discriminates least.                                       *)
(* Not in Coq: the softmax derivative formula.  That an expanding        *)
(* direction grows exponentially under the (self-adjoint) linearization   *)
(* is closed in SymmetricExpansionIsInstability.v (log-convexity).        *)
(* sources/repertorio-compartido-rompe-la-simetria-2026-09-11.md.         *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Open Scope R_scope.

Section Transverse.

Variable d : nat.                       (* vectors are nat -> R on 0..d *)
Variable H : nat -> nat -> R.           (* own weighted covariance, symmetric *)
Hypothesis H_sym : forall i j, H i j = H j i.
Variable x : nat -> R.                  (* the shared identity p = e = x *)
Variable w : R.                         (* attention weight on the partner *)
Hypothesis w_pos : 0 < w.

(* B v = v + <x, v> x  and  T v = H v - w B v *)
Definition mvB (v : nat -> R) : nat -> R := fun i => v i + dotp d x v * x i.
Definition mvT (v : nat -> R) : nat -> R := fun i => mv d H v i - w * mvB v i.

Lemma qform_B (v : nat -> R) : dotp d v (mvB v) = nsq d v + dotp d x v * dotp d x v.
Proof.
  unfold mvB, nsq, dotp.
  transitivity (sum_f_R0 (fun i => v i * v i + (sum_f_R0 (fun k => x k * v k) d) * (x i * v i)) d).
  - apply sum_f_R0_ext. intros i _. ring.
  - rewrite sum_f_R0_plus, sum_f_R0_scal. ring.
Qed.

Lemma transverse_form (v : nat -> R) :
  dotp d v (mvT v) = qform d H v - w * (nsq d v + dotp d x v * dotp d x v).
Proof.
  unfold qform. rewrite <- qform_B. unfold mvT, dotp.
  transitivity (sum_f_R0 (fun i => v i * mv d H v i - w * (v i * mvB v i)) d).
  - apply sum_f_R0_ext. intros i _. ring.
  - rewrite sum_f_R0_minus, sum_f_R0_scal. reflexivity.
Qed.

(* B >= I: the transverse form is at most q_H(v) - w |v|^2 *)
Theorem transverse_negative_if_attention_exceeds_flattest_variance (v : nat -> R) :
  qform d H v < w * nsq d v -> dotp d v (mvT v) < 0.
Proof.
  intro Hv. rewrite transverse_form.
  assert (Hsq : 0 <= dotp d x v * dotp d x v) by apply Rle_0_sqr.
  nra.
Qed.

(* the linearized step x -> x - eta T x expands along a direction with q_T < 0 *)
Theorem expanding_direction (v : nat -> R) (eta : R) :
  0 < eta -> dotp d v (mvT v) < 0 ->
  nsq d v < nsq d (fun i => v i - eta * mvT v i).
Proof.
  intros He Hq.
  assert (E : nsq d (fun i => v i - eta * mvT v i)
              = nsq d v - 2 * eta * dotp d v (mvT v) + eta * eta * nsq d (mvT v)).
  { unfold nsq, dotp.
    transitivity (sum_f_R0 (fun i => v i * v i - 2 * eta * (v i * mvT v i)
                                     + eta * eta * (mvT v i * mvT v i)) d).
    - apply sum_f_R0_ext. intros i _. ring.
    - rewrite sum_f_R0_plus, sum_f_R0_minus, sum_f_R0_scal, sum_f_R0_scal. reflexivity. }
  rewrite E. assert (Hn := nsq_nonneg d (mvT v)). nra.
Qed.

(* the block matrix [[H, wB], [wB, H]] on a PAIR (u, v) of d-vectors *)
Definition block_top (u v : nat -> R) : nat -> R := fun i => mv d H u i + w * mvB v i.
Definition block_bot (u v : nat -> R) : nat -> R := fun i => w * mvB u i + mv d H v i.

Lemma mvH_neg (v : nat -> R) (i : nat) : mv d H (fun k => - v k) i = - mv d H v i.
Proof. unfold mv. rewrite <- sum_f_R0_opp. apply sum_f_R0_ext. intros k _. ring. Qed.

Lemma mvB_neg (v : nat -> R) (i : nat) : mvB (fun k => - v k) i = - mvB v i.
Proof.
  unfold mvB. assert (E : dotp d x (fun k => - v k) = - dotp d x v).
  { unfold dotp. rewrite <- sum_f_R0_opp. apply sum_f_R0_ext. intros k _. ring. }
  rewrite E. ring.
Qed.

(* (v, -v) is invariant: the block acts as (T v, -T v) *)
Theorem antisymmetric_mode_is_invariant (v : nat -> R) (i : nat) :
  block_top v (fun k => - v k) i = mvT v i
  /\ block_bot v (fun k => - v k) i = - mvT v i.
Proof.
  unfold block_top, block_bot, mvT. rewrite mvB_neg, mvH_neg. split; ring.
Qed.

(* and the symmetric mode (v, v) sees H + wB: consensus is governed by the sum *)
Theorem symmetric_mode_is_invariant (v : nat -> R) (i : nat) :
  block_top v v i = mv d H v i + w * mvB v i
  /\ block_bot v v i = mv d H v i + w * mvB v i.
Proof. unfold block_top, block_bot. split; ring. Qed.

End Transverse.

(* ------------------------------------------------------------------ *)
(* The antisymmetric part at a fixed point, and its size               *)
(* ------------------------------------------------------------------ *)

Section CrossBlock.

Variable d : nat.
Variable p e : nat -> R.
Variable w1 w2 : R.                      (* w_e^P and w_p^E *)

(* the cross blocks at a fixed point (weighted mean of regions = 0):
   X_pe v = w1 (v + <p, v> e),   X_ep^T v = w2 (v + <p, v> e) *)
Definition cross_pe (v : nat -> R) : nat -> R := fun i => w1 * (v i + dotp d p v * e i).
Definition cross_ep_T (v : nat -> R) : nat -> R := fun i => w2 * (v i + dotp d p v * e i).

(* the antisymmetric part of the joint Jacobian is (w1 - w2)/2 times (I + e p^T) *)
Theorem antisymmetric_part_at_fixed_point (v : nat -> R) (i : nat) :
  (cross_pe v i - cross_ep_T v i) / 2 = (w1 - w2) / 2 * (v i + dotp d p v * e i).
Proof. unfold cross_pe, cross_ep_T. field. Qed.

(* mutual attention weights share the numerator: w1 = w2 iff Z_P = Z_E *)
Theorem potential_game_iff_equal_partition_functions (s ZP ZE : R) :
  0 < ZP -> 0 < ZE -> w1 = exp s / ZP -> w2 = exp s / ZE ->
  (w1 = w2 <-> ZP = ZE).
Proof.
  intros HP HE H1 H2. subst. assert (Hexp := exp_pos s). split; intro Hq.
  - unfold Rdiv in Hq.
    assert (Hm : exp s * / ZP * (ZP * ZE) = exp s * / ZE * (ZP * ZE)) by (rewrite Hq; reflexivity).
    replace (exp s * / ZP * (ZP * ZE)) with (exp s * ZE) in Hm by (field; lra).
    replace (exp s * / ZE * (ZP * ZE)) with (exp s * ZP) in Hm by (field; lra).
    apply Rmult_eq_reg_l with (exp s); [lra | apply Rgt_not_eq; exact Hexp].
  - rewrite Hq. reflexivity.
Qed.

(* |(I + e p^T) v|^2 <= (1 + |e||p|)^2 |v|^2 : the cross block has norm at most
   |w| (1 + |e||p|), so kappa <= |w1 - w2|/2 (1 + |e||p|) *)
Theorem cross_block_norm_bound (v : nat -> R) :
  nsq d (fun i => v i + dotp d p v * e i)
  <= (1 + nrm d e * nrm d p) * (1 + nrm d e * nrm d p) * nsq d v.
Proof.
  set (c := dotp d p v).
  assert (Hcs := cauchy_schwarz d p v). fold c in Hcs.
  assert (Hcs2 := cauchy_schwarz d v e).
  assert (Hv := nsq_nonneg d v). assert (Hp := nsq_nonneg d p). assert (He := nsq_nonneg d e).
  assert (Hnv := nrm_nonneg d v). assert (Hnp := nrm_nonneg d p). assert (Hne := nrm_nonneg d e).
  assert (Hsv := nrm_sqr d v). assert (Hsp := nrm_sqr d p). assert (Hse := nrm_sqr d e).
  assert (E : nsq d (fun i => v i + c * e i) = nsq d v + 2 * c * dotp d v e + c * c * nsq d e).
  { unfold nsq, dotp.
    transitivity (sum_f_R0 (fun i => v i * v i + 2 * c * (v i * e i) + c * c * (e i * e i)) d).
    - apply sum_f_R0_ext. intros i _. ring.
    - rewrite sum_f_R0_plus, sum_f_R0_plus, sum_f_R0_scal, sum_f_R0_scal. reflexivity. }
  rewrite E.
  set (Y := nrm d p * nrm d v * (nrm d v * nrm d e)).
  assert (HY : 0 <= Y) by (unfold Y; repeat apply Rmult_le_pos; assumption).
  (* (c <v,e>)^2 <= (|p||v| |v||e|)^2 *)
  assert (Hsq : (c * dotp d v e) * (c * dotp d v e) <= Y * Y).
  { unfold Y.
    replace (nrm d p * nrm d v * (nrm d v * nrm d e) * (nrm d p * nrm d v * (nrm d v * nrm d e)))
      with ((nrm d p * nrm d p) * (nrm d v * nrm d v) * ((nrm d v * nrm d v) * (nrm d e * nrm d e))) by ring.
    rewrite Hsp, Hsv, Hse.
    replace (c * dotp d v e * (c * dotp d v e)) with ((c * c) * (dotp d v e * dotp d v e)) by ring.
    apply Rmult_le_compat; try apply Rle_0_sqr; assumption. }
  assert (Hcross : c * dotp d v e <= Y) by nra.
  assert (Hc2 : c * c <= nsq d p * nsq d v) by exact Hcs.
  rewrite <- Hsp, <- Hsv in Hc2.
  assert (Hc2e : c * c * nsq d e <= nrm d p * nrm d p * (nrm d v * nrm d v) * nsq d e)
    by (apply Rmult_le_compat_r; [exact He | exact Hc2]).
  rewrite <- Hse in Hc2e. unfold Y in Hcross. rewrite <- Hsv. nra.
Qed.

End CrossBlock.
