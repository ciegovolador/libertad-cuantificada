(**********************************************************************)
(* NullRuleFastStability.v                                             *)
(*                                                                      *)
(* WeightDecayOriginIsTheTrivialInstance.v proves that, with weight     *)
(* decay, the slow Jacobian on any branch of fixed points of F with     *)
(* W_v injective is mu*I. That is the slow half of «the null rule is    *)
(* an instance of Theorem 1(i)». The other half is Theorem 1's own      *)
(* hypothesis, local fast stability: rho(D_xF) < 1 at the null rule.    *)
(* This file shows that half is NOT automatic, and says when it holds.  *)
(*                                                                      *)
(* At theta = 0 every valence is zero, so attention is uniform for any   *)
(* state and each player's behaviour depends only on the region it      *)
(* reads from the OTHER player: b^P = c_P * E + const and               *)
(* b^E = c_E * p + const, with c_X = eta * W_v^X / R. In the scalar      *)
(* case the linearization of F = (p, p', E, E') is the matrix M below,   *)
(* exactly (F is affine in x at theta = 0). Its characteristic          *)
(* polynomial is                                                         *)
(*   chi(z) = (z-1)^2 (z-1+lp+bP)(z-1+mp+bE) - cP cE (z-1+bP)(z-1+bE),  *)
(* so chi(1) = - cP cE bP bE (`nr_chi_at_one`).                          *)
(*                                                                      *)
(*  - cP cE > 0 (same-sign cross value loop): chi has a real root        *)
(*    z > 1, and M has an explicit eigenvector for it, so the           *)
(*    linearization expands geometrically                                *)
(*    (`same_sign_value_loop_expands`).                                  *)
(*  - cP cE = 0: M has eigenvalue 1 with an explicit eigenvector, the    *)
(*    consensus direction of the decoupled player                        *)
(*    (`no_value_loop_leaves_a_neutral_direction`).                      *)
(*  - cP cE < 0 (opposite signs) is necessary, and it can suffice: with  *)
(*    lp = mp = bP = bE = 1/2, cP = 1/2, cE = -1/2 an integer Lyapunov    *)
(*    matrix P certifies |M^t x|^2 <= 46 (91/92)^t |x|^2                  *)
(*    (`opposite_value_loop_can_be_fast_stable`).                        *)
(*                                                                      *)
(* So the trivial instance exists exactly where the null rule is fast    *)
(* stable, and that needs an opposite-sign cross value loop.             *)
(*                                                                      *)
(* Verification: run `./coq/check.sh theories/NullRuleFastStability.v`.  *)
(**********************************************************************)

Require Import Reals Lra Ranalysis.
Open Scope R_scope.

(* ================================================================== *)
(* 1. The linearization at the null rule, scalar case.                  *)
(*    Coordinates: 0 = p, 1 = p', 2 = E, 3 = E'.                         *)
(* ================================================================== *)

Definition nr_M (lp mp bP bE cP cE : R) (v : nat -> R) : nat -> R :=
  fun i => match i with
           | 0%nat => (1 - lp) * v 0%nat + lp * v 1%nat + cP * v 2%nat
           | 1%nat => bP * v 0%nat + (1 - bP) * v 1%nat
           | 2%nat => cE * v 0%nat + (1 - mp) * v 2%nat + mp * v 3%nat
           | _ => bE * v 2%nat + (1 - bE) * v 3%nat
           end.

Fixpoint nr_Mpow (lp mp bP bE cP cE : R) (t : nat) (v : nat -> R) : nat -> R :=
  match t with
  | O => v
  | S t' => nr_M lp mp bP bE cP cE (nr_Mpow lp mp bP bE cP cE t' v)
  end.

Definition nr_chi (lp mp bP bE cP cE z : R) : R :=
  (z - 1) * (z - 1) * (z - 1 + lp + bP) * (z - 1 + mp + bE)
  - cP * cE * (z - 1 + bP) * (z - 1 + bE).

Lemma nr_chi_at_one (lp mp bP bE cP cE : R) :
  nr_chi lp mp bP bE cP cE 1 = - (cP * cE) * bP * bE.
Proof. unfold nr_chi. ring. Qed.

(* M is linear, so an eigenvector stays one along the orbit. *)
Lemma nr_M_scale (lp mp bP bE cP cE k : R) (v : nat -> R) (i : nat) :
  nr_M lp mp bP bE cP cE (fun j => k * v j) i = k * nr_M lp mp bP bE cP cE v i.
Proof. destruct i as [|[|[|i]]]; simpl; ring. Qed.

(* M only reads four coordinates, so pointwise-equal inputs give equal outputs
   (no functional extensionality needed). *)
Lemma nr_M_ext (lp mp bP bE cP cE : R) (u w : nat -> R) (i : nat) :
  (forall j, u j = w j) -> nr_M lp mp bP bE cP cE u i = nr_M lp mp bP bE cP cE w i.
Proof.
  intro H. destruct i as [|[|[|i]]]; simpl; rewrite ?(H 0%nat), ?(H 1%nat), ?(H 2%nat), ?(H 3%nat);
    reflexivity.
Qed.

Lemma nr_eigen_orbit (lp mp bP bE cP cE z : R) (v : nat -> R) :
  (forall i, nr_M lp mp bP bE cP cE v i = z * v i) ->
  forall t i, nr_Mpow lp mp bP bE cP cE t v i = z ^ t * v i.
Proof.
  intros Hv t. induction t as [|t IH]; intro i.
  - simpl. ring.
  - simpl.
    rewrite (nr_M_ext lp mp bP bE cP cE _ (fun j => z ^ t * v j) i IH).
    rewrite nr_M_scale, Hv. ring.
Qed.

(* The eigenvector of a root z of chi, written without division. *)
Definition nr_eigvec (lp bP bE cP z : R) : nat -> R :=
  fun i => match i with
           | 0%nat => cP * (z - 1 + bP) * (z - 1 + bE)
           | 1%nat => cP * bP * (z - 1 + bE)
           | 2%nat => (z - 1) * (z - 1 + lp + bP) * (z - 1 + bE)
           | _ => bE * (z - 1) * (z - 1 + lp + bP)
           end.

Lemma nr_eigvec_is_eigenvector (lp mp bP bE cP cE z : R) :
  nr_chi lp mp bP bE cP cE z = 0 ->
  forall i, nr_M lp mp bP bE cP cE (nr_eigvec lp bP bE cP z) i
            = z * nr_eigvec lp bP bE cP z i.
Proof.
  intros Hchi i. unfold nr_chi in Hchi.
  destruct i as [|[|[|i]]]; unfold nr_M, nr_eigvec; simpl.
  - ring.
  - ring.
  - assert (Hid :
      cE * (cP * (z - 1 + bP) * (z - 1 + bE))
      + (1 - mp) * ((z - 1) * (z - 1 + lp + bP) * (z - 1 + bE))
      + mp * (bE * (z - 1) * (z - 1 + lp + bP))
      - z * ((z - 1) * (z - 1 + lp + bP) * (z - 1 + bE))
      = - ((z - 1) * (z - 1) * (z - 1 + lp + bP) * (z - 1 + mp + bE)
           - cP * cE * (z - 1 + bP) * (z - 1 + bE))) by ring.
    lra.
  - ring.
Qed.

(* ================================================================== *)
(* 2. Same-sign cross value loop: a real eigenvalue above one.          *)
(* ================================================================== *)

Lemma nr_chi_derivable (lp mp bP bE cP cE : R) : derivable (nr_chi lp mp bP bE cP cE).
Proof.
  unfold nr_chi. intro z.
  apply derivable_pt_minus.
  - repeat apply derivable_pt_mult;
      repeat (apply derivable_pt_plus || apply derivable_pt_minus);
      (apply derivable_pt_id || apply derivable_pt_const).
  - repeat apply derivable_pt_mult;
      repeat (apply derivable_pt_plus || apply derivable_pt_minus);
      (apply derivable_pt_id || apply derivable_pt_const).
Qed.

Lemma nr_chi_continuous (lp mp bP bE cP cE : R) : continuity (nr_chi lp mp bP bE cP cE).
Proof. apply derivable_continuous. apply nr_chi_derivable. Qed.

(* Far enough to the right chi is positive: with K := 1 + 2c + bP + bE,
   (K+a)(K+b) >= K^2 and (K+bP)(K+bE) <= 4K^2, and K^2 > 4c. *)
Lemma nr_chi_pos_far (lp mp bP bE cP cE : R) :
  0 <= lp -> 0 <= mp -> 0 < bP -> bP <= 1 -> 0 < bE -> bE <= 1 -> 0 < cP * cE ->
  nr_chi lp mp bP bE cP cE (2 + 2 * (cP * cE) + bP + bE) > 0.
Proof.
  intros Hl Hm HbP HbP1 HbE HbE1 Hc.
  unfold nr_chi.
  set (c := cP * cE) in *.
  set (K := 1 + 2 * c + bP + bE).
  replace (2 + 2 * c + bP + bE - 1) with K by (unfold K; ring).
  assert (HK1 : K >= 1) by (unfold K; lra).
  assert (HKbP : K + bP <= 2 * K) by (unfold K; lra).
  assert (HKbE : K + bE <= 2 * K) by (unfold K; lra).
  assert (HKK : K * K > 4 * c) by (unfold K; nra).
  assert (Hlow : K * K * (K + lp + bP) * (K + mp + bE) >= K * K * (K * K)).
  { assert (HA : K + lp + bP >= K) by lra.
    assert (HB : K + mp + bE >= K) by lra.
    assert (HKK0 : K * K >= 0) by nra.
    assert (HAB : (K + lp + bP) * (K + mp + bE) >= K * K) by nra.
    nra. }
  assert (Hup : c * (K + bP) * (K + bE) <= c * (4 * (K * K))).
  { assert (H4 : (K + bP) * (K + bE) <= 4 * (K * K)) by nra. nra. }
  assert (Hkey : K * K * (K * K) > c * (4 * (K * K))) by nra.
  nra.
Qed.

Theorem same_sign_value_loop_expands (lp mp bP bE cP cE : R) :
  0 <= lp -> 0 <= mp -> 0 < bP -> bP <= 1 -> 0 < bE -> bE <= 1 -> 0 < cP * cE ->
  exists z v, z > 1 /\ v 0%nat <> 0 /\
    forall t i, nr_Mpow lp mp bP bE cP cE t v i = z ^ t * v i.
Proof.
  intros Hl Hm HbP HbP1 HbE HbE1 Hc.
  assert (HbPE : 0 < bP * bE) by (apply Rmult_lt_0_compat; lra).
  assert (Hneg : - (cP * cE) * bP * bE < 0).
  { replace (- (cP * cE) * bP * bE) with (- ((cP * cE) * (bP * bE))) by ring.
    assert (0 < (cP * cE) * (bP * bE)) by (apply Rmult_lt_0_compat; lra). lra. }
  destruct (IVT (nr_chi lp mp bP bE cP cE) 1 (2 + 2 * (cP * cE) + bP + bE)
                (nr_chi_continuous lp mp bP bE cP cE))
    as [z [[Hz1 _] Hz]].
  - lra.
  - rewrite nr_chi_at_one. exact Hneg.
  - apply nr_chi_pos_far; assumption.
  - assert (Hz1' : z > 1).
    { destruct (Rle_lt_or_eq_dec 1 z Hz1) as [Hlt | Heq]; [lra |].
      subst z. rewrite nr_chi_at_one in Hz. lra. }
    exists z, (nr_eigvec lp bP bE cP z).
    split; [exact Hz1' |]. split.
    + unfold nr_eigvec. simpl.
      assert (HcP : cP <> 0) by (intro H0; rewrite H0 in Hc; lra).
      assert (H1 : z - 1 + bP > 0) by lra.
      assert (H2 : z - 1 + bE > 0) by lra.
      intro H0. apply Rmult_integral in H0. destruct H0 as [H0 | H0]; [|lra].
      apply Rmult_integral in H0. destruct H0 as [H0 | H0]; lra.
    + apply nr_eigen_orbit. apply nr_eigvec_is_eigenvector. exact Hz.
Qed.

(* ================================================================== *)
(* 3. No cross value loop: a neutral direction.                         *)
(* ================================================================== *)

Theorem no_value_loop_leaves_a_neutral_direction (lp mp bP bE cP cE : R) :
  cP * cE = 0 ->
  exists v, (v 0%nat <> 0 \/ v 2%nat <> 0) /\
    forall i, nr_M lp mp bP bE cP cE v i = v i.
Proof.
  intro Hc. destruct (Rmult_integral _ _ Hc) as [HcP | HcE].
  - exists (fun i => match i with 0%nat | 1%nat => 0 | _ => 1 end).
    split; [right; simpl; lra |].
    intro i. destruct i as [|[|[|i]]]; unfold nr_M; simpl; rewrite ?HcP; ring.
  - exists (fun i => match i with 0%nat | 1%nat => 1 | _ => 0 end).
    split; [left; simpl; lra |].
    intro i. destruct i as [|[|[|i]]]; unfold nr_M; simpl; rewrite ?HcE; ring.
Qed.

(* ================================================================== *)
(* 4. Opposite signs can suffice: an integer Lyapunov certificate.      *)
(*    lp = mp = bP = bE = 1/2, cP = 1/2, cE = -1/2.                      *)
(* ================================================================== *)

Definition nr_nsq (v : nat -> R) : R :=
  v 0%nat * v 0%nat + v 1%nat * v 1%nat + v 2%nat * v 2%nat + v 3%nat * v 3%nat.

(* V(x) = x^T P x, P = [[10,8,0,-5],[8,10,5,0],[0,5,10,8],[-5,0,8,10]]. *)
Definition nr_V (v : nat -> R) : R :=
  let a := v 0%nat in let b := v 1%nat in let c := v 2%nat in let d := v 3%nat in
  10 * a * a + 10 * b * b + 10 * c * c + 10 * d * d
  + 16 * a * b - 10 * a * d + 10 * b * c + 16 * c * d.

(* P - (1/2) I = L D L^T with D = (19/2, 105/38, 19/42, 5/38). *)
Lemma nr_V_lower (v : nat -> R) : nr_V v >= 1/2 * nr_nsq v.
Proof.
  unfold nr_V, nr_nsq.
  set (a := v 0%nat). set (b := v 1%nat). set (c := v 2%nat). set (d := v 3%nat).
  assert (Hid : 10 * a * a + 10 * b * b + 10 * c * c + 10 * d * d
                + 16 * a * b - 10 * a * d + 10 * b * c + 16 * c * d
                - 1/2 * (a * a + b * b + c * c + d * d)
              = 19/2 * (a + 16/19 * b - 10/19 * d) * (a + 16/19 * b - 10/19 * d)
              + 105/38 * (b + 38/21 * c + 32/21 * d) * (b + 38/21 * c + 32/21 * d)
              + 19/42 * (c + 16/19 * d) * (c + 16/19 * d)
              + 5/38 * d * d) by field.
  pose proof (Rle_0_sqr (a + 16/19 * b - 10/19 * d)) as S1.
  pose proof (Rle_0_sqr (b + 38/21 * c + 32/21 * d)) as S2.
  pose proof (Rle_0_sqr (c + 16/19 * d)) as S3.
  pose proof (Rle_0_sqr d) as S4.
  unfold Rsqr in *. nra.
Qed.

(* 23 I - P = L D L^T with D = (13, 105/13, 208/21, 80/13). *)
Lemma nr_V_upper (v : nat -> R) : nr_V v <= 23 * nr_nsq v.
Proof.
  unfold nr_V, nr_nsq.
  set (a := v 0%nat). set (b := v 1%nat). set (c := v 2%nat). set (d := v 3%nat).
  assert (Hid : 23 * (a * a + b * b + c * c + d * d)
                - (10 * a * a + 10 * b * b + 10 * c * c + 10 * d * d
                   + 16 * a * b - 10 * a * d + 10 * b * c + 16 * c * d)
              = 13 * (a - 8/13 * b + 5/13 * d) * (a - 8/13 * b + 5/13 * d)
              + 105/13 * (b - 13/21 * c + 8/21 * d) * (b - 13/21 * c + 8/21 * d)
              + 208/21 * (c - 8/13 * d) * (c - 8/13 * d)
              + 80/13 * d * d) by field.
  pose proof (Rle_0_sqr (a - 8/13 * b + 5/13 * d)) as S1.
  pose proof (Rle_0_sqr (b - 13/21 * c + 8/21 * d)) as S2.
  pose proof (Rle_0_sqr (c - 8/13 * d)) as S3.
  pose proof (Rle_0_sqr d) as S4.
  unfold Rsqr in *. nra.
Qed.

(* P - M^T P M - (1/4) I = L D L^T with D = (3/4, 2/3, 3/8, 1/3). *)
Lemma nr_V_decrease (v : nat -> R) : nr_V (nr_M (1/2) (1/2) (1/2) (1/2) (1/2) (-1/2) v) <= nr_V v - 1/4 * nr_nsq v.
Proof.
  unfold nr_V, nr_nsq, nr_M. simpl.
  set (a := v 0%nat). set (b := v 1%nat). set (c := v 2%nat). set (d := v 3%nat).
  pose proof (Rle_0_sqr (a + 1/3 * b - 2/3 * d)) as S1.
  pose proof (Rle_0_sqr (b + 3/4 * c + 1/4 * d)) as S2.
  pose proof (Rle_0_sqr (c + 1/3 * d)) as S3.
  pose proof (Rle_0_sqr d) as S4.
  unfold Rsqr in *. nra.
Qed.

Lemma nr_V_contracts (v : nat -> R) : nr_V (nr_M (1/2) (1/2) (1/2) (1/2) (1/2) (-1/2) v) <= 91/92 * nr_V v.
Proof.
  pose proof (nr_V_decrease v). pose proof (nr_V_upper v). lra.
Qed.

Lemma nr_V_nonneg (v : nat -> R) : 0 <= nr_V v.
Proof.
  pose proof (nr_V_lower v).
  assert (0 <= nr_nsq v) by (unfold nr_nsq; pose proof (Rle_0_sqr (v 0%nat));
    pose proof (Rle_0_sqr (v 1%nat)); pose proof (Rle_0_sqr (v 2%nat));
    pose proof (Rle_0_sqr (v 3%nat)); unfold Rsqr in *; lra).
  lra.
Qed.

Theorem opposite_value_loop_can_be_fast_stable :
  forall t (x : nat -> R),
    nr_nsq (nr_Mpow (1/2) (1/2) (1/2) (1/2) (1/2) (-1/2) t x)
    <= 46 * (91/92) ^ t * nr_nsq x.
Proof.
  intros t x.
  assert (HV : nr_V (nr_Mpow (1/2) (1/2) (1/2) (1/2) (1/2) (-1/2) t x)
               <= (91/92) ^ t * nr_V x).
  { induction t as [|t IH].
    - simpl. lra.
    - simpl.
      pose proof (nr_V_contracts (nr_Mpow (1/2) (1/2) (1/2) (1/2) (1/2) (-1/2) t x)).
      assert (Hq : 0 <= 91/92) by lra.
      apply Rmult_le_compat_l with (r := 91/92) in IH; [|exact Hq].
      lra. }
  pose proof (nr_V_lower (nr_Mpow (1/2) (1/2) (1/2) (1/2) (1/2) (-1/2) t x)).
  pose proof (nr_V_upper x).
  assert (Hqt : 0 <= (91/92) ^ t) by (apply pow_le; lra).
  apply Rmult_le_compat_l with (r := (91/92) ^ t) in H0; [|exact Hqt].
  lra.
Qed.

(* The witness really has an opposite-sign loop (the necessary condition of
   sections 2-3 is met, not dodged). *)
Lemma witness_loop_is_opposite : (1/2) * (-1/2) < 0.
Proof. lra. Qed.
