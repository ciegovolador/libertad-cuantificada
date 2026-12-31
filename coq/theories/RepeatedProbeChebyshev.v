(* ==================================================================== *)
(* RepeatedProbeChebyshev.v                                             *)
(*                                                                      *)
(* REPETIR EL TEST DE DOS NIVELES DECIDE EL LADO DEL FILO. El promedio *)
(* de k+1 repeticiones es g + rp_dev: su media g mas el promedio de los *)
(* errores. Con errores no correlacionados (E[e_i e_j] = 0) y de        *)
(* segundo momento a lo sumo s2, la desviacion tiene                    *)
(* segundo momento a lo sumo s2/(k+1) (rp_dev_sq); Chebyshev, para una  *)
(* esperanza abstracta lineal y monotona, acota la probabilidad de una  *)
(* desviacion grande (rp_chebyshev); y si el sesgo |g - gamma1| <= b es *)
(* menor que la distancia |gamma1 - 1| al filo, la probabilidad de caer *)
(* del lado equivocado de 1 es a lo sumo                                *)
(*     s2 / ((k+1) (|gamma1 - 1| - b)^2)          (rp_wrong_side_bound) *)
(* que tiende a 0 con las repeticiones: consistencia del lado.          *)
(* rp_coin_witness: no vacuidad con una moneda de errores +1/-1.        *)
(*                                                                      *)
(* La esperanza es un operador abstracto, lineal y monotono:          *)
(* no hace falta teoria de la medida. La probabilidad de un evento es   *)
(* la esperanza de su indicadora.                                       *)
(*                                                                      *)
(* 10 Qed, 0 Admitted, 0 Axiom propios.                                 *)
(* ==================================================================== *)

Require Import Reals Lra Lia.

Open Scope R_scope.

Section RepeatedProbe.

Variable Omega : Type.
Variable E : (Omega -> R) -> R.
Hypothesis HE_add : forall f g, E (fun w => f w + g w) = E f + E g.
Hypothesis HE_scal : forall c f, E (fun w => c * f w) = c * E f.
Hypothesis HE_mono : forall f g, (forall w, f w <= g w) -> E f <= E g.

Lemma rp_ext (f g : Omega -> R) : (forall w, f w = g w) -> E f = E g.
Proof.
  intros H. apply Rle_antisym; apply HE_mono; intros w; rewrite H; lra.
Qed.

Lemma rp_sum_zero (k : nat) : sum_f_R0 (fun _ => 0) k = 0.
Proof. induction k; simpl; [reflexivity | rewrite IHk; ring]. Qed.

Lemma rp_sum_le (f : nat -> R) (s2 : R) (k : nat) :
  (forall i, (i <= k)%nat -> f i <= s2) -> sum_f_R0 f k <= INR (S k) * s2.
Proof.
  induction k; intros H.
  - simpl. specialize (H 0%nat (le_n 0)). lra.
  - rewrite S_INR. simpl sum_f_R0.
    assert (IH := IHk (fun i Hi => H i (le_S _ _ Hi))).
    assert (Hk := H (S k) (le_n _)).
    replace ((INR (S k) + 1) * s2) with (INR (S k) * s2 + s2) by ring. lra.
Qed.

Lemma rp_E_sum (f : nat -> Omega -> R) (k : nat) :
  E (fun w => sum_f_R0 (fun i => f i w) k) = sum_f_R0 (fun i => E (f i)) k.
Proof.
  induction k.
  - simpl. apply rp_ext. intros w. reflexivity.
  - simpl. rewrite <- IHk.
    rewrite <- (HE_add (fun w => sum_f_R0 (fun i => f i w) k) (f (S k))).
    apply rp_ext. intros w. reflexivity.
Qed.

(* k+1 measurement errors: zero mean, uncorrelated, variance at most s2 *)
Variable e : nat -> Omega -> R.
Variable k : nat.
Variable s2 : R.
Hypothesis He_unc : forall i j, (i <= k)%nat -> (j <= k)%nat -> i <> j ->
  E (fun w => e i w * e j w) = 0.
Hypothesis He_var : forall i, (i <= k)%nat -> E (fun w => e i w * e i w) <= s2.

Definition rp_S (n : nat) (w : Omega) : R := sum_f_R0 (fun i => e i w) n.

Lemma rp_sq_sum (n : nat) : (n <= k)%nat ->
  E (fun w => rp_S n w * rp_S n w) = sum_f_R0 (fun i => E (fun w => e i w * e i w)) n.
Proof.
  induction n; intros Hn.
  - simpl. apply rp_ext. intros w. unfold rp_S. reflexivity.
  - assert (IH := IHn ltac:(lia)).
    (* the cross term vanishes: E[S_n e_(n+1)] = sum_i E[e_i e_(n+1)] = 0 *)
    assert (Hcross : E (fun w => rp_S n w * e (S n) w) = 0).
    { rewrite (rp_ext _ (fun w => sum_f_R0 (fun i => e i w * e (S n) w) n)).
      - rewrite (rp_E_sum (fun i w => e i w * e (S n) w) n).
        rewrite (sum_eq _ (fun _ => 0)).
        + apply rp_sum_zero.
        + intros i Hi. apply He_unc; lia.
      - intros w. unfold rp_S. rewrite Rmult_comm, scal_sum. reflexivity. }
    simpl sum_f_R0.
    rewrite (rp_ext _ (fun w => (rp_S n w * rp_S n w + 2 * (rp_S n w * e (S n) w)) + e (S n) w * e (S n) w)).
    + rewrite (HE_add (fun w => rp_S n w * rp_S n w + 2 * (rp_S n w * e (S n) w))
                      (fun w => e (S n) w * e (S n) w)).
      rewrite (HE_add (fun w => rp_S n w * rp_S n w) (fun w => 2 * (rp_S n w * e (S n) w))).
      rewrite (HE_scal 2 (fun w => rp_S n w * e (S n) w)).
      rewrite IH, Hcross. ring.
    + intros w. unfold rp_S. simpl. ring.
Qed.

(* the average's deviation from its mean *)
Definition rp_dev (w : Omega) : R := / INR (S k) * rp_S k w.

Lemma rp_dev_sq : E (fun w => rp_dev w * rp_dev w) <= s2 / INR (S k).
Proof.
  assert (Hk : 0 < INR (S k)) by (apply lt_0_INR; lia).
  rewrite (rp_ext _ (fun w => (/ INR (S k) * / INR (S k)) * (rp_S k w * rp_S k w))).
  - rewrite HE_scal, rp_sq_sum by lia.
    assert (Hs := rp_sum_le (fun i => E (fun w => e i w * e i w)) s2 k He_var).
    assert (0 < / INR (S k) * / INR (S k)) by (apply Rmult_lt_0_compat; apply Rinv_0_lt_compat; lra).
    apply Rle_trans with ((/ INR (S k) * / INR (S k)) * (INR (S k) * s2)).
    + apply Rmult_le_compat_l; lra.
    + right. field. lra.
  - intros w. unfold rp_dev. ring.
Qed.

(* Chebyshev, for the abstract expectation: P(|X| >= eps) <= E[X^2] / eps^2 *)
Definition rp_ind (P : Omega -> Prop) (dec : forall w, {P w} + {~ P w}) (w : Omega) : R :=
  if dec w then 1 else 0.

Lemma rp_chebyshev (X : Omega -> R) (eps : R) : 0 < eps ->
  E (rp_ind (fun w => eps <= Rabs (X w)) (fun w => Rle_dec eps (Rabs (X w))))
  <= E (fun w => X w * X w) / (eps * eps).
Proof.
  intros He.
  assert (Hee : 0 < eps * eps) by nra.
  apply Rle_trans with (E (fun w => / (eps * eps) * (X w * X w))).
  - apply HE_mono. intros w. unfold rp_ind.
    destruct (Rle_dec eps (Rabs (X w))) as [Hle | Hlt].
    + assert (Hsq : eps * eps <= X w * X w).
      { assert (Rabs (X w) * Rabs (X w) = X w * X w) by (rewrite <- Rabs_mult; apply Rabs_pos_eq; nra).
        assert (0 <= eps) by lra. nra. }
      apply Rmult_le_reg_l with (eps * eps); [exact Hee |].
      rewrite <- Rmult_assoc, Rinv_r by lra. lra.
    + apply Rmult_le_pos; [apply Rlt_le, Rinv_0_lt_compat; exact Hee | nra].
  - rewrite HE_scal. unfold Rdiv. right. ring.
Qed.

(* the side of the edge: g is the estimator's mean, gamma1 the slope at v1, b the bias bound *)
Variables g gamma1 b : R.
Hypothesis Hbias : Rabs (g - gamma1) <= b.
Hypothesis Hmargin : b < Rabs (gamma1 - 1).

Definition rp_avg (w : Omega) : R := g + rp_dev w.

Definition rp_wrong (w : Omega) : R :=
  if Rle_dec ((rp_avg w - 1) * (gamma1 - 1)) 0 then 1 else 0.

Lemma rp_wrong_needs_a_large_deviation (w : Omega) :
  rp_wrong w <= rp_ind (fun w => Rabs (gamma1 - 1) - b <= Rabs (rp_dev w))
                       (fun w => Rle_dec (Rabs (gamma1 - 1) - b) (Rabs (rp_dev w))) w.
Proof.
  unfold rp_wrong, rp_ind, rp_avg.
  destruct (Rle_dec ((g + rp_dev w - 1) * (gamma1 - 1)) 0) as [Hw | Hw];
  destruct (Rle_dec (Rabs (gamma1 - 1) - b) (Rabs (rp_dev w))) as [Hd | Hd]; try lra.
  exfalso. apply Rnot_le_lt in Hd.
  revert Hbias Hmargin Hw Hd.
  unfold Rabs; destruct (Rcase_abs (g - gamma1)); destruct (Rcase_abs (gamma1 - 1));
    destruct (Rcase_abs (rp_dev w)); intros; nra.
Qed.

(* Repeating the two-level test decides the side of the edge: the probability of the wrong side
   is at most s2 / ((k+1) (|gamma1 - 1| - b)^2), so it goes to 0 as the repetitions grow. *)
Theorem rp_wrong_side_bound :
  E rp_wrong <= s2 / (INR (S k) * ((Rabs (gamma1 - 1) - b) * (Rabs (gamma1 - 1) - b))).
Proof.
  set (m := Rabs (gamma1 - 1) - b).
  assert (Hm : 0 < m) by (unfold m; lra).
  assert (Hk : 0 < INR (S k)) by (apply lt_0_INR; lia).
  apply Rle_trans with (E (rp_ind (fun w => m <= Rabs (rp_dev w)) (fun w => Rle_dec m (Rabs (rp_dev w))))).
  - apply HE_mono. intros w. apply rp_wrong_needs_a_large_deviation.
  - apply Rle_trans with (E (fun w => rp_dev w * rp_dev w) / (m * m)).
    + apply rp_chebyshev. exact Hm.
    + assert (Hd := rp_dev_sq).
      assert (0 < m * m) by nra.
      unfold Rdiv. apply Rle_trans with (s2 / INR (S k) * / (m * m)).
      * apply Rmult_le_compat_r; [apply Rlt_le, Rinv_0_lt_compat; lra | exact Hd].
      * right. field. split; lra.
Qed.

End RepeatedProbe.

(* Non-vacuity: a fair coin, one repetition, errors +1/-1, slope 1/2 at v1 and no bias. *)
Definition rp_coin (f : bool -> R) : R := (f true + f false) / 2.

Theorem rp_coin_witness :
  rp_coin (rp_wrong bool (fun _ w => if w then 1 else -1) 0 (1/2) (1/2))
  <= 1 / (INR 1 * ((Rabs (1/2 - 1) - 0) * (Rabs (1/2 - 1) - 0))).
Proof.
  apply rp_wrong_side_bound.
  - intros f g. unfold rp_coin. lra.
  - intros c f. unfold rp_coin. lra.
  - intros f g H. unfold rp_coin. specialize (H true) as H1. specialize (H false) as H2. lra.
  - intros i j Hi Hj. lia.
  - intros i _. unfold rp_coin. destruct i; simpl; lra.
  - unfold Rabs; destruct (Rcase_abs _); lra.
  - unfold Rabs; destruct (Rcase_abs _); lra.
Qed.
