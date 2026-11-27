(**********************************************************************)
(* Proposicion23viExistence.v  (2026-11-26)                           *)
(*                                                                    *)
(* The equilibrium attention of the reduced objective EXISTS, in      *)
(* Coq.Reals, for every prior, and the threshold theorem of           *)
(* ReducedObjectiveUniqueBelowThreshold.v is composed with it: its    *)
(* section hypothesis (an equilibrium query qs Theta for every Theta) *)
(* is discharged.                                                     *)
(*                                                                    *)
(* Setting: regions e_0..e_n in R^(d+1), logits s_i + <q, e_i>,       *)
(* phi(q) = ln Z, Gibbs centroid g(q) = <e>_w.  The only hypothesis   *)
(* on the regions is that the origin is interior to their convex      *)
(* hull, in quantitative form: the ball of radius rho > 0 is made of  *)
(* convex combinations of the regions (rc_adm).                       *)
(*                                                                    *)
(* Route, with no compactness of R^(d+1) and no derivatives:          *)
(*  rqe_coercive: phi(q) >= S0 + rho |q|, S0 = -sum |s_i|, so the     *)
(*    sublevel set {phi <= phi(0) + 1} is a ball of radius D.         *)
(*  rqe_w_lower: on it every Gibbs weight is >= om > 0.               *)
(*  rqe_midpoint_gap: STRONG midpoint convexity on the sublevel set,  *)
(*    c |(q2 - q1)/2|^2 <= phi(q1) + phi(q2) - 2 phi((q1 + q2)/2),    *)
(*    from a quantitative Jensen inequality (e^t - 1 - t >= t^2/4 for *)
(*    t >= 0) at two regions on opposite sides of the direction       *)
(*    q2 - q1, and ln(1 + v) >= v / (1 + v).                          *)
(*  rqe_minimizer_exists: a minimizing sequence is Cauchy, R is       *)
(*    complete, and the subgradient inequality shows the limit        *)
(*    attains the infimum.                                            *)
(*  rqe_minimum_is_equilibrium: at a global minimum g = 0, by one     *)
(*    step q - t g(q) and the one-step descent bound.                 *)
(*  rqe_equilibrium_exists: for every prior s there is q with g = 0.  *)
(*                                                                    *)
(* Composition:                                                       *)
(*  rqe_equilibrium_selection: one equilibrium query for every prior. *)
(*  rqe_reduced_value_convex: L(s) = min_q ln Z is attained at the    *)
(*    selected equilibrium and is convex in the tilts.                *)
(*  rqe_objective_selection_free: -L + mu |Theta|_F^2 does not depend *)
(*    on which equilibrium is selected.                               *)
(*  rqe_threshold_minimizer_composed: second-moment tilts             *)
(*    s_i = <e_i, Theta e_i>, |e_i|^4 <= R4 < 2 mu: the regularized   *)
(*    reduced objective has a global minimizer, it is unique (zero    *)
(*    Frobenius distance to any other), and it is the self-consistent *)
(*    covariance 2 mu Theta*_ab = sum_i w*_i e_ia e_ib.               *)
(*  rqe_second_moment_runaway_composed: without penalty,              *)
(*    Theta + t I raises L by at least t r.                           *)
(*  rqe_pm_threshold_witness: non-vacuity, regions +1 and -1.         *)
(*                                                                    *)
(* Axioms: classic (the infimum), ClassicalChoice (the minimizing     *)
(* sequence and the selection), as in the threshold file.             *)
(* 31 Qed, 0 Admitted, 0 Axiom; the two section hypotheses (rho > 0, *)
(* the hull condition) are premises of every exported theorem.       *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Coq.Logic.ClassicalChoice Classical.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.
Require Import Libertad.FreeEnergyRecursionConverges.
Require Import Libertad.ReducedSlowObjectiveIsConvex.
Require Import Libertad.ReducedObjectiveUniqueBelowThreshold.

Open Scope R_scope.

(* h(t) = e^t - 1 - t is nonnegative, and at least t^2/4 for t >= 0:
   e^(t/2) >= 1 + t/2 >= 0, squared. *)
Lemma rqe_h_nonneg (t : R) : 0 <= exp t - 1 - t.
Proof. pose proof (exp_ineq1_le t). lra. Qed.

Lemma rqe_h_quad (t : R) : 0 <= t -> t * t / 4 <= exp t - 1 - t.
Proof.
  intro Ht. pose proof (exp_ineq1_le (t / 2)) as H.
  assert (E : exp t = exp (t / 2) * exp (t / 2)) by (rewrite <- exp_plus; f_equal; field).
  assert (0 <= 1 + t / 2) by lra.
  assert ((1 + t / 2) * (1 + t / 2) <= exp (t / 2) * exp (t / 2)) by (apply Rmult_le_compat; lra).
  rewrite E. nra.
Qed.

(* ln(1 + v) >= v / (1 + v) for v >= 0, from ln y <= y - 1 at y = 1/(1+v). *)
Lemma rqe_ln_lower (v : R) : 0 <= v -> v / (1 + v) <= ln (1 + v).
Proof.
  intro Hv. assert (Hp : 0 < 1 + v) by lra.
  pose proof (mej_ln_le (/ (1 + v)) (Rinv_0_lt_compat _ Hp)) as H.
  rewrite ln_Rinv in H by exact Hp.
  assert (E : / (1 + v) - 1 = - (v / (1 + v))) by (field; lra).
  lra.
Qed.

Section Existence.
Variables (n d : nat) (e : nat -> nat -> R) (s : nat -> R) (rho : R).
Hypothesis Hrho : 0 < rho.
Hypothesis Hadm : rc_adm n d e rho.

Local Notation pr := (fel_pair d).
Local Notation g := (fel_g n d s e).
Local Notation w := (fel_w n d s e).
Local Notation phi := (fel_phi n d s e).
Local Notation dt := (fel_dot d e).

(* bilinear bookkeeping on the pairing *)
Lemma rqe_pr_scal (c : R) (u v : nat -> R) : pr (fun j => c * u j) v = c * pr u v.
Proof. unfold fel_pair. rewrite <- mej_sum_scal. apply mej_sum_ext. intros; ring. Qed.

Lemma rqe_pr_lower (u v : nat -> R) : - (pr u u + pr v v) <= 2 * pr u v.
Proof.
  pose proof (rc_sumsq_nonneg (fun j => u j + v j) d) as H.
  rewrite (mej_sum_ext _ (fun j => u j * u j + (v j * v j + 2 * (u j * v j)))) in H by (intros; ring).
  rewrite !mej_sum_add, mej_sum_scal in H. unfold fel_pair. lra.
Qed.

Lemma rqe_pr_abs (u v : nat -> R) : Rabs (pr u v) <= (pr u u + pr v v) / 2.
Proof.
  pose proof (rqe_pr_lower u v). pose proof (rc_amgm d u v).
  apply Rabs_le. lra.
Qed.

(* the two finite bounds every region obeys, read off the data *)
Definition rqe_R2 : R := sum_f_R0 (fun i => pr (e i) (e i)) n.
Lemma rqe_R2_bound (i : nat) : (i <= n)%nat -> pr (e i) (e i) <= rqe_R2.
Proof.
  intro Hi. apply (rc_sum_ge_term (fun i => pr (e i) (e i))); [intros; apply rc_pr_nonneg | exact Hi].
Qed.
Lemma rqe_R2_nonneg : 0 <= rqe_R2.
Proof. pose proof (rqe_R2_bound 0 (Nat.le_0_l n)). pose proof (rc_pr_nonneg d (e 0%nat)). lra. Qed.

Definition rqe_S0 : R := - sum_f_R0 (fun i => Rabs (s i)) n.
Lemma rqe_S0_bound (i : nat) : (i <= n)%nat -> rqe_S0 <= s i.
Proof.
  intro Hi. unfold rqe_S0.
  pose proof (rc_sum_ge_term (fun i => Rabs (s i)) n i (fun j _ => Rabs_pos (s j)) Hi).
  pose proof (Rle_abs (- s i)). rewrite Rabs_Ropp in *. lra.
Qed.

(* ln Z is at least every logit *)
Lemma rqe_phi_ge_logit (q : nat -> R) (i : nat) : (i <= n)%nat -> s i + dt q i <= phi q.
Proof.
  intro Hi. unfold fel_phi, mej_Z.
  assert (Ht : exp (mej_logit d s e q i) <= sum_f_R0 (fun k => exp (mej_logit d s e q k)) n).
  { apply (rc_sum_ge_term (fun k => exp (mej_logit d s e q k))); [intros; left; apply exp_pos | exact Hi]. }
  apply fel_ln_le in Ht; [| apply exp_pos]. rewrite ln_exp in Ht. exact Ht.
Qed.

(* coercivity: ln Z(q) >= S0 + rho |q| *)
Lemma rqe_coercive (q : nat -> R) : rqe_S0 + rho * sqrt (pr q q) <= phi q.
Proof.
  destruct (rc_support n d e rho q (Rlt_le _ _ Hrho) Hadm) as [i [Hi Hs]].
  pose proof (rqe_phi_ge_logit q i Hi). pose proof (rqe_S0_bound i Hi). lra.
Qed.

Definition rqe_zero : nat -> R := fun _ => 0.
Definition rqe_Phi0 : R := phi rqe_zero + 1.
Definition rqe_D : R := (rqe_Phi0 - rqe_S0) / rho.

Lemma rqe_sublevel_bounded (q : nat -> R) : phi q <= rqe_Phi0 -> pr q q <= rqe_D * rqe_D.
Proof.
  intro Hq. pose proof (rqe_coercive q) as Hc.
  pose proof (sqrt_pos (pr q q)) as Hs0.
  assert (Hsq : sqrt (pr q q) <= rqe_D).
  { unfold rqe_D. apply (Rmult_le_reg_l rho); [exact Hrho |]. unfold Rdiv.
    replace (rho * ((rqe_Phi0 - rqe_S0) * / rho)) with (rqe_Phi0 - rqe_S0) by (field; lra). lra. }
  rewrite <- (sqrt_sqrt (pr q q)) by apply rc_pr_nonneg.
  apply Rmult_le_compat; lra.
Qed.

Lemma rqe_D_nonneg : 0 <= rqe_D.
Proof.
  pose proof (rqe_coercive rqe_zero). pose proof (sqrt_pos (pr rqe_zero rqe_zero)).
  assert (0 <= rho * sqrt (pr rqe_zero rqe_zero)) by (apply Rmult_le_pos; lra).
  unfold rqe_D, rqe_Phi0. unfold Rdiv. apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; exact Hrho].
Qed.

(* ln Z is midpoint convex *)
Definition rqe_mid (q1 q2 : nat -> R) : nat -> R := fun j => (q1 j + q2 j) / 2.

Lemma rqe_mid_convex (q1 q2 : nat -> R) : phi (rqe_mid q1 q2) <= (phi q1 + phi q2) / 2.
Proof.
  set (m := rqe_mid q1 q2).
  pose proof (fel_ascent n d s e m q1) as A1. pose proof (fel_ascent n d s e m q2) as A2.
  assert (E : pr (fun j => q1 j - m j) (g m) = (-1) * pr (fun j => q2 j - m j) (g m)).
  { rewrite <- rqe_pr_scal. unfold fel_pair. apply mej_sum_ext. intros; unfold m, rqe_mid; field. }
  lra.
Qed.

(* on the bounded sublevel set every weight is bounded below *)
Definition rqe_om : R := exp (rqe_S0 - (rqe_D * rqe_D + rqe_R2) / 2 - rqe_Phi0).
Lemma rqe_om_pos : 0 < rqe_om.
Proof. apply exp_pos. Qed.

Lemma rqe_w_lower (q : nat -> R) (i : nat) : (i <= n)%nat -> phi q <= rqe_Phi0 -> rqe_om <= w q i.
Proof.
  intros Hi Hq. pose proof (rqe_sublevel_bounded q Hq) as Hb.
  assert (Hw : w q i = exp (mej_logit d s e q i - phi q)).
  { unfold fel_w, mej_w, fel_phi. pose proof (mej_Z_pos n (mej_logit d s e q)) as HZ.
    unfold Rminus. rewrite exp_plus, exp_Ropp, exp_ln by exact HZ. reflexivity. }
  rewrite Hw. unfold rqe_om. apply rc_exp_mono.
  change (mej_logit d s e q i) with (s i + dt q i).
  rewrite rc_dot_is_pair.
  pose proof (rqe_pr_lower q (e i)). pose proof (rqe_R2_bound i Hi). pose proof (rqe_S0_bound i Hi).
  lra.
Qed.

(* shifting the query: ln Z(q) = ln Z(m) + ln sum_i w_i(m) e^(<q - m, e_i>) *)
Lemma rqe_shift (m q : nat -> R) :
  phi q = phi m + ln (sum_f_R0 (fun i => w m i * exp (dt (fun j => q j - m j) i)) n).
Proof.
  unfold fel_phi at 1. rewrite (fel_Z_shift n d s e m q).
  pose proof (mej_Z_pos n (mej_logit d s e m)) as HZ.
  assert (HS : 0 < sum_f_R0 (fun i => w m i * exp (dt (fun j => q j - m j) i)) n)
    by (apply mej_sum_pos; intros; apply Rmult_lt_0_compat; [apply fel_w_pos | apply exp_pos]).
  rewrite ln_mult by assumption. reflexivity.
Qed.

(* quantitative Jensen: sum_i w_i e^(x_i) >= e^(xb) (1 + w_k h(x_k - xb)), xb the mean *)
Lemma rqe_factor (m x : nat -> R) (xb : R) (k : nat) :
  (k <= n)%nat -> sum_f_R0 (fun i => w m i * x i) n = xb ->
  exp xb * (1 + w m k * (exp (x k - xb) - 1 - (x k - xb))) <= sum_f_R0 (fun i => w m i * exp (x i)) n.
Proof.
  intros Hk Hxb.
  rewrite (mej_sum_ext _ (fun i => exp xb * (w m i + (w m i * x i + (- xb) * w m i)
                                          + w m i * (exp (x i - xb) - 1 - (x i - xb))))).
  2:{ intros i _. replace (exp (x i)) with (exp xb * exp (x i - xb)) by (rewrite <- exp_plus; f_equal; ring). ring. }
  rewrite mej_sum_scal, !mej_sum_add, mej_sum_scal, Hxb, (fel_w_sum n d s e m).
  apply Rmult_le_compat_l; [left; apply exp_pos |].
  assert (Ht : w m k * (exp (x k - xb) - 1 - (x k - xb))
               <= sum_f_R0 (fun i => w m i * (exp (x i - xb) - 1 - (x i - xb))) n).
  { apply (rc_sum_ge_term (fun i => w m i * (exp (x i - xb) - 1 - (x i - xb)))); [| exact Hk].
    intros j _. apply Rmult_le_pos; [left; apply fel_w_pos | apply rqe_h_nonneg]. }
  lra.
Qed.

Definition rqe_V : R := rqe_om * (rho * rho) * (rqe_D * rqe_D) / 4.
Definition rqe_c : R := rqe_om * (rho * rho) / (4 * (1 + rqe_V)).

Lemma rqe_V_nonneg : 0 <= rqe_V.
Proof.
  unfold rqe_V. pose proof rqe_om_pos. pose proof rqe_D_nonneg.
  assert (0 <= rho * rho) by nra. assert (0 <= rqe_D * rqe_D) by nra.
  assert (0 <= rqe_om * (rho * rho)) by (apply Rmult_le_pos; lra).
  assert (0 <= rqe_om * (rho * rho) * (rqe_D * rqe_D)) by (apply Rmult_le_pos; lra). lra.
Qed.

Lemma rqe_c_pos : 0 < rqe_c.
Proof.
  unfold rqe_c. pose proof rqe_om_pos. pose proof rqe_V_nonneg.
  assert (0 < rho * rho) by nra.
  unfold Rdiv. apply Rmult_lt_0_compat; [apply Rmult_lt_0_compat; lra | apply Rinv_0_lt_compat; lra].
Qed.

(* STRONG MIDPOINT CONVEXITY on the sublevel set: with u = (q2 - q1)/2,
   c |u|^2 <= ln Z(q1) + ln Z(q2) - 2 ln Z((q1 + q2)/2). *)
Theorem rqe_midpoint_gap (q1 q2 : nat -> R) :
  phi q1 <= rqe_Phi0 -> phi q2 <= rqe_Phi0 ->
  rqe_c * pr (fun j => (q2 j - q1 j) / 2) (fun j => (q2 j - q1 j) / 2)
    <= phi q1 + phi q2 - 2 * phi (rqe_mid q1 q2).
Proof.
  intros H1 H2.
  set (m := rqe_mid q1 q2).
  set (u := fun j => (q2 j - q1 j) / 2).
  assert (Hm : phi m <= rqe_Phi0) by (pose proof (rqe_mid_convex q1 q2); fold m in H; lra).
  set (x := dt u).
  assert (E2 : forall i, dt (fun j => q2 j - m j) i = x i).
  { intro i. unfold x, fel_dot. apply mej_sum_ext. intros; unfold u, m, rqe_mid; field. }
  assert (E1 : forall i, dt (fun j => q1 j - m j) i = - x i).
  { intro i. unfold x, fel_dot.
    transitivity ((-1) * sum_f_R0 (fun j => u j * e i j) d); [| ring].
    rewrite <- mej_sum_scal. apply mej_sum_ext. intros; unfold u, m, rqe_mid; field. }
  set (xb := pr u (g m)).
  assert (Hx : sum_f_R0 (fun i => w m i * x i) n = xb) by (apply fel_mean_dot).
  assert (Hnx : sum_f_R0 (fun i => w m i * (- x i)) n = - xb).
  { rewrite (mej_sum_ext _ (fun i => (-1) * (w m i * x i))) by (intros; ring). rewrite mej_sum_scal, Hx. ring. }
  set (A := sum_f_R0 (fun i => w m i * exp (x i)) n).
  set (B := sum_f_R0 (fun i => w m i * exp (- x i)) n).
  assert (P2 : phi q2 = phi m + ln A).
  { rewrite (rqe_shift m q2). unfold A. f_equal. f_equal. apply mej_sum_ext. intros; rewrite E2; reflexivity. }
  assert (P1 : phi q1 = phi m + ln B).
  { rewrite (rqe_shift m q1). unfold B. f_equal. f_equal. apply mej_sum_ext. intros; rewrite E1; reflexivity. }
  (* two regions on opposite sides *)
  set (N := sqrt (pr u u)).
  assert (HN0 : 0 <= N) by apply sqrt_pos.
  assert (HNN : N * N = pr u u) by (apply sqrt_sqrt; apply rc_pr_nonneg).
  destruct (rc_support n d e rho u (Rlt_le _ _ Hrho) Hadm) as [i0 [Hi0 Hs0]]. fold N in Hs0. change (fel_dot d e u i0) with (x i0) in Hs0.
  destruct (rc_support n d e rho (fun j => - u j) (Rlt_le _ _ Hrho) Hadm) as [j0 [Hj0 Hs1]].
  assert (Hmu : pr (fun j => - u j) (fun j => - u j) = pr u u)
    by (unfold fel_pair; apply mej_sum_ext; intros; ring).
  assert (Hmx : dt (fun j => - u j) j0 = - x j0).
  { unfold x, fel_dot.
    transitivity ((-1) * sum_f_R0 (fun j => u j * e j0 j) d); [| ring].
    rewrite <- mej_sum_scal. apply mej_sum_ext. intros; ring. }
  rewrite Hmu, Hmx in Hs1. fold N in Hs1.
  (* the factored lower bounds *)
  pose proof (rqe_factor m x xb i0 Hi0 Hx) as FA. fold A in FA.
  pose proof (rqe_factor m (fun i => - x i) (- xb) j0 Hj0 Hnx) as FB. fold B in FB.
  cbv beta in FB.
  set (ha := exp (x i0 - xb) - 1 - (x i0 - xb)) in *.
  set (hb := exp (- x j0 - - xb) - 1 - (- x j0 - - xb)) in *.
  assert (Ha0 : 0 <= ha) by apply rqe_h_nonneg.
  assert (Hb0 : 0 <= hb) by apply rqe_h_nonneg.
  pose proof (rqe_w_lower m i0 Hi0 Hm) as Wa. pose proof (rqe_w_lower m j0 Hj0 Hm) as Wb.
  pose proof rqe_om_pos as Hom.
  assert (FA' : exp xb * (1 + rqe_om * ha) <= A).
  { apply Rle_trans with (exp xb * (1 + w m i0 * ha)); [| exact FA].
    apply Rmult_le_compat_l; [left; apply exp_pos |]. assert (rqe_om * ha <= w m i0 * ha) by (apply Rmult_le_compat_r; lra). lra. }
  assert (FB' : exp (- xb) * (1 + rqe_om * hb) <= B).
  { apply Rle_trans with (exp (- xb) * (1 + w m j0 * hb)); [| exact FB].
    apply Rmult_le_compat_l; [left; apply exp_pos |]. assert (rqe_om * hb <= w m j0 * hb) by (apply Rmult_le_compat_r; lra). lra. }
  (* h(a) + h(b) >= rho^2 N^2 / 4 *)
  assert (Hhab : rho * N * (rho * N) / 4 <= ha + hb).
  { assert (Hsum : (x i0 - xb) + (- x j0 - - xb) >= 2 * (rho * N)) by lra.
    assert (HrN : 0 <= rho * N) by (apply Rmult_le_pos; lra).
    destruct (Rle_lt_dec (rho * N) (x i0 - xb)) as [Hal | Hal].
    - pose proof (rqe_h_quad (x i0 - xb) ltac:(lra)) as Q. fold ha in Q.
      assert (rho * N * (rho * N) <= (x i0 - xb) * (x i0 - xb)) by (apply Rmult_le_compat; lra).
      lra.
    - assert (Hbl : rho * N <= - x j0 - - xb) by lra.
      pose proof (rqe_h_quad (- x j0 - - xb) ltac:(lra)) as Q. fold hb in Q.
      assert (rho * N * (rho * N) <= (- x j0 - - xb) * (- x j0 - - xb)) by (apply Rmult_le_compat; lra).
      lra. }
  set (v0 := rqe_om * (rho * rho) * pr u u / 4).
  assert (Hv0 : 0 <= v0).
  { unfold v0. pose proof (rc_pr_nonneg d u). assert (0 <= rho * rho) by nra.
    assert (0 <= rqe_om * (rho * rho)) by (apply Rmult_le_pos; lra).
    assert (0 <= rqe_om * (rho * rho) * pr u u) by (apply Rmult_le_pos; lra). lra. }
  assert (HAB : 1 + v0 <= A * B).
  { assert (Hexp : exp xb * exp (- xb) = 1) by (rewrite <- exp_plus; replace (xb + - xb) with 0 by ring; apply exp_0).
    assert (Hp1 : 0 <= exp xb * (1 + rqe_om * ha)) by (apply Rmult_le_pos; [left; apply exp_pos | nra]).
    assert (Hp2 : 0 <= exp (- xb) * (1 + rqe_om * hb)) by (apply Rmult_le_pos; [left; apply exp_pos | nra]).
    assert (Hprod : exp xb * (1 + rqe_om * ha) * (exp (- xb) * (1 + rqe_om * hb)) <= A * B)
      by (apply Rmult_le_compat; assumption).
    assert (Hexpand : exp xb * (1 + rqe_om * ha) * (exp (- xb) * (1 + rqe_om * hb))
                      = (exp xb * exp (- xb)) * (1 + rqe_om * (ha + hb) + (rqe_om * ha) * (rqe_om * hb))) by ring.
    rewrite Hexpand, Hexp in Hprod.
    assert (0 <= (rqe_om * ha) * (rqe_om * hb)) by (apply Rmult_le_pos; apply Rmult_le_pos; lra).
    assert (v0 <= rqe_om * (ha + hb)).
    { unfold v0. rewrite <- HNN.
      assert (rqe_om * (rho * N * (rho * N) / 4) <= rqe_om * (ha + hb)) by (apply Rmult_le_compat_l; lra).
      replace (rqe_om * (rho * rho) * (N * N) / 4) with (rqe_om * (rho * N * (rho * N) / 4)) by field. lra. }
    lra. }
  assert (HApos : 0 < A) by (apply mej_sum_pos; intros; apply Rmult_lt_0_compat; [apply fel_w_pos | apply exp_pos]).
  assert (HBpos : 0 < B) by (apply mej_sum_pos; intros; apply Rmult_lt_0_compat; [apply fel_w_pos | apply exp_pos]).
  assert (Hln : ln (1 + v0) <= ln A + ln B).
  { rewrite <- ln_mult by assumption. apply fel_ln_le; lra. }
  pose proof (rqe_ln_lower v0 Hv0) as Hl.
  (* |u|^2 <= D^2, so v0 <= V *)
  assert (Huu : pr u u <= rqe_D * rqe_D).
  { pose proof (rqe_sublevel_bounded q1 H1). pose proof (rqe_sublevel_bounded q2 H2).
    pose proof (rqe_pr_lower q1 q2).
    assert (Ex : pr u u = (pr q2 q2 + pr q1 q1 - 2 * pr q1 q2) / 4).
    { unfold u, fel_pair.
      rewrite (mej_sum_ext _ (fun j => / 4 * (q2 j * q2 j) + ((/ 4) * (q1 j * q1 j) + (- (2 / 4)) * (q1 j * q2 j))))
        by (intros; field).
      rewrite !mej_sum_add, !mej_sum_scal. field. }
    lra. }
  assert (HvV : v0 <= rqe_V).
  { unfold v0, rqe_V. pose proof rqe_om_pos. assert (0 <= rho * rho) by nra.
    assert (0 <= rqe_om * (rho * rho)) by (apply Rmult_le_pos; lra).
    assert (rqe_om * (rho * rho) * pr u u <= rqe_om * (rho * rho) * (rqe_D * rqe_D)) by (apply Rmult_le_compat_l; lra).
    lra. }
  pose proof rqe_V_nonneg as HV.
  assert (Hfrac : v0 / (1 + rqe_V) <= v0 / (1 + v0)).
  { unfold Rdiv. apply Rmult_le_compat_l; [exact Hv0 |]. apply Rinv_le_contravar; lra. }
  assert (Hc : rqe_c * pr u u = v0 / (1 + rqe_V)) by (unfold rqe_c, v0; field; lra).
  rewrite Hc. lra.
Qed.

(* the infimum of ln Z over queries, by completeness of R *)
Lemma rqe_inf : exists M, (forall q, M <= phi q) /\ (forall eps, 0 < eps -> exists q, phi q < M + eps).
Proof.
  set (E := fun y => exists q, y = - phi q).
  assert (HB : bound E).
  { exists (- rqe_S0). intros y [q ->]. pose proof (rqe_coercive q). pose proof (sqrt_pos (pr q q)).
    assert (0 <= rho * sqrt (pr q q)) by (apply Rmult_le_pos; lra). lra. }
  assert (HE : exists y, E y) by (exists (- phi rqe_zero); exists rqe_zero; reflexivity).
  destruct (completeness E HB HE) as [M [Hub Hlub]].
  exists (- M). split.
  - intro q. assert (E (- phi q)) by (exists q; reflexivity). specialize (Hub _ H). lra.
  - intros eps He. destruct (classic (exists q, phi q < - M + eps)) as [Hx | Hn]; [exact Hx | exfalso].
    assert (Hup : is_upper_bound E (M - eps)).
    { intros y [q ->]. destruct (Rlt_le_dec (phi q) (- M + eps)) as [Hl | Hg].
      - exfalso. apply Hn. exists q. exact Hl.
      - lra. }
    specialize (Hlub _ Hup). lra.
Qed.

(* EXISTENCE OF THE MINIMUM: a minimizing sequence is Cauchy by the midpoint gap,
   R is complete, and convexity (the subgradient inequality) shows the limit attains
   the infimum. *)
Theorem rqe_minimizer_exists : exists qs, forall q, phi qs <= phi q.
Proof.
  destruct rqe_inf as [M [HM Heps]].
  assert (Hseq : forall k : nat, exists q, phi q < M + / (INR k + 1)).
  { intro k. apply Heps. apply Rinv_0_lt_compat. pose proof (pos_INR k). lra. }
  destruct (choice (fun (k : nat) (q : nat -> R) => phi q < M + / (INR k + 1)) Hseq) as [sq Hsq].
  assert (Hinv : forall k, 0 < / (INR k + 1) <= 1).
  { intro k. pose proof (pos_INR k). split; [apply Rinv_0_lt_compat; lra |].
    rewrite <- Rinv_1. apply Rinv_le_contravar; lra. }
  assert (Hsub : forall k, phi (sq k) <= rqe_Phi0).
  { intro k. pose proof (Hsq k). pose proof (HM rqe_zero). pose proof (Hinv k). unfold rqe_Phi0. lra. }
  pose proof rqe_c_pos as Hc.
  (* each coordinate of the sequence is Cauchy *)
  assert (Hcau : forall k j a, (a <= d)%nat ->
            rqe_c * (((sq j a - sq k a) / 2) * ((sq j a - sq k a) / 2)) <= / (INR k + 1) + / (INR j + 1)).
  { intros k j a Ha.
    pose proof (rqe_midpoint_gap (sq k) (sq j) (Hsub k) (Hsub j)) as G.
    pose proof (HM (rqe_mid (sq k) (sq j))). pose proof (Hsq k). pose proof (Hsq j).
    assert (Ht : ((sq j a - sq k a) / 2) * ((sq j a - sq k a) / 2)
                 <= pr (fun l => (sq j l - sq k l) / 2) (fun l => (sq j l - sq k l) / 2)).
    { unfold fel_pair. apply (rc_sum_ge_term (fun l => (sq j l - sq k l) / 2 * ((sq j l - sq k l) / 2))); [| exact Ha].
      intros l _. pose proof (Rle_0_sqr ((sq j l - sq k l) / 2)). unfold Rsqr in *. lra. }
    assert (rqe_c * (((sq j a - sq k a) / 2) * ((sq j a - sq k a) / 2))
            <= rqe_c * pr (fun l => (sq j l - sq k l) / 2) (fun l => (sq j l - sq k l) / 2))
      by (apply Rmult_le_compat_l; lra).
    lra. }
  set (U := fun (a : nat) (k : nat) => if Nat.leb a d then sq k a else 0).
  assert (HC : forall a, Cauchy_crit (U a)).
  { intros a eps He. unfold U. destruct (Nat.leb a d) eqn:Ha.
    - apply Nat.leb_le in Ha.
      destruct (archimed_cor1 (rqe_c * (eps * eps) / 8)) as [N [HN HN0]].
      { unfold Rdiv. apply Rmult_lt_0_compat; [apply Rmult_lt_0_compat; nra | lra]. }
      exists N. intros k j Hk Hj. unfold R_dist.
      assert (HNp : 0 < INR N) by (apply lt_0_INR; exact HN0).
      assert (Hkb : / (INR k + 1) <= / INR N).
      { apply Rinv_le_contravar; [exact HNp |]. pose proof (le_INR N k Hk). lra. }
      assert (Hjb : / (INR j + 1) <= / INR N).
      { apply Rinv_le_contravar; [exact HNp |]. pose proof (le_INR N j Hj). lra. }
      pose proof (Hcau k j a Ha) as Hkj.
      set (z := sq k a - sq j a) in *.
      assert (Ez : (sq j a - sq k a) / 2 * ((sq j a - sq k a) / 2) = z * z / 4) by (unfold z; field).
      rewrite Ez in Hkj.
      assert (Hsm : z * z < eps * eps).
      { assert (rqe_c * (z * z) < rqe_c * (eps * eps)) by lra.
        apply (Rmult_lt_reg_l rqe_c); assumption. }
      destruct (Rlt_le_dec (Rabs z) eps) as [Hl | Hg]; [exact Hl | exfalso].
      assert (Rabs z * Rabs z = z * z) by (rewrite <- Rabs_mult; apply Rabs_pos_eq; nra).
      assert (eps * eps <= Rabs z * Rabs z) by (apply Rmult_le_compat; lra).
      lra.
    - exists 0%nat. intros k j _ _. unfold R_dist. rewrite Rminus_diag_eq, Rabs_R0 by reflexivity. exact He. }
  set (qs := fun a => proj1_sig (R_complete (U a) (HC a))).
  assert (Hcv : forall a, (a <= d)%nat -> Un_cv (fun k => sq k a) (qs a)).
  { intros a Ha. pose proof (proj2_sig (R_complete (U a) (HC a))) as P. fold (qs a) in P.
    unfold U in P. apply Nat.leb_le in Ha. rewrite Ha in P. exact P. }
  exists qs.
  (* the subgradient term vanishes along the sequence *)
  assert (Hpair : Un_cv (fun k => pr (fun j => sq k j - qs j) (g qs)) 0).
  { unfold fel_pair.
    replace 0 with (sum_f_R0 (fun _ => 0) d) by (rewrite (mej_sum_ext _ (fun _ => 0 * 0)) by (intros; ring); rewrite (mej_sum_scal 0 (fun _ => 0)); ring).
    apply (th_cv_sum (fun k j => (sq k j - qs j) * g qs j) (fun _ => 0) d).
    intros j Hj. replace 0 with (0 * g qs j) by ring.
    apply (CV_mult (fun k => sq k j - qs j) (fun _ => g qs j)); [| apply th_cv_const].
    intros eps He. destruct (Hcv j Hj eps He) as [N HN]. exists N. intros k Hk. specialize (HN k Hk).
    unfold R_dist in *. replace (sq k j - qs j - 0) with (sq k j - qs j) by ring. exact HN. }
  assert (Hf : Un_cv (fun k => phi (sq k)) M).
  { intros eps He. destruct (archimed_cor1 eps He) as [N [HN HN0]]. exists N. intros k Hk.
    assert (HNp : 0 < INR N) by (apply lt_0_INR; exact HN0).
    assert (Hkb : / (INR k + 1) <= / INR N) by (apply Rinv_le_contravar; [exact HNp | pose proof (le_INR N k Hk); lra]).
    pose proof (Hsq k). pose proof (HM (sq k)). unfold R_dist. rewrite Rabs_pos_eq by lra. lra. }
  assert (Hle : forall k, phi qs <= phi (sq k) - pr (fun j => sq k j - qs j) (g qs)).
  { intro k. pose proof (fel_ascent n d s e qs (sq k)). lra. }
  assert (Hlim : phi qs <= M - 0).
  { eapply Rle_cv_lim; [exact Hle | apply th_cv_const | apply CV_minus; assumption]. }
  intro q. pose proof (HM q). lra.
Qed.

(* FIRST ORDER, without derivatives: at a global minimum of ln Z the Gibbs centroid
   is zero.  One step q - t g(q) with t = 1/(4 R2 + 1) would lower ln Z by
   t (1 - 2 t R2) |g|^2. *)
Theorem rqe_minimum_is_equilibrium (q : nat -> R) :
  (forall q', phi q <= phi q') -> forall j, (j <= d)%nat -> g q j = 0.
Proof.
  intro Hmin.
  pose proof rqe_R2_nonneg as HR.
  set (t := / (4 * rqe_R2 + 1)).
  assert (Ht : 0 < t) by (unfold t; apply Rinv_0_lt_compat; lra).
  assert (HtR : t * rqe_R2 <= / 4).
  { unfold t. apply (Rmult_le_reg_l (4 * (4 * rqe_R2 + 1))); [lra |].
    replace (4 * (4 * rqe_R2 + 1) * (/ (4 * rqe_R2 + 1) * rqe_R2)) with (4 * rqe_R2) by (field; lra).
    replace (4 * (4 * rqe_R2 + 1) * / 4) with (4 * rqe_R2 + 1) by field. lra. }
  set (G := pr (g q) (g q)).
  assert (HG0 : 0 <= G) by apply rc_pr_nonneg.
  assert (HGR : G <= rqe_R2) by (apply rc_g_bound; apply rqe_R2_bound).
  set (q' := fun j => q j - t * g q j).
  assert (Hdx : forall i, dt (fun j => q' j - q j) i = - t * pr (g q) (e i)).
  { intro i. rewrite rc_dot_is_pair. rewrite <- rqe_pr_scal. unfold fel_pair. apply mej_sum_ext. intros; unfold q'; ring. }
  assert (Hpq : pr (fun j => q' j - q j) (g q) = - t * G).
  { unfold G. rewrite <- rqe_pr_scal. unfold fel_pair. apply mej_sum_ext. intros; unfold q'; ring. }
  assert (Hhalf : forall i, (i <= n)%nat -> dt (fun j => q' j - q j) i <= / 2).
  { intros i Hi. rewrite Hdx. pose proof (rqe_pr_abs (g q) (e i)) as Habs. pose proof (rqe_R2_bound i Hi).
    pose proof (Rle_abs (- pr (g q) (e i))). rewrite Rabs_Ropp in *. change (pr (g q) (g q)) with G in Habs.
    assert (- t * pr (g q) (e i) = t * (- pr (g q) (e i))) by ring.
    assert (t * (- pr (g q) (e i)) <= t * rqe_R2) by (apply Rmult_le_compat_l; lra).
    lra. }
  assert (HB : forall i, (i <= n)%nat ->
            dt (fun j => q' j - q j) i * dt (fun j => q' j - q j) i <= t * t * (G * rqe_R2)).
  { intros i Hi. rewrite Hdx. pose proof (rc_cs d (g q) (e i)) as Cs. pose proof (rqe_R2_bound i Hi).
    assert (G * pr (e i) (e i) <= G * rqe_R2) by (apply Rmult_le_compat_l; lra).
    assert (Ht2 : 0 <= t * t) by nra.
    replace (- t * pr (g q) (e i) * (- t * pr (g q) (e i))) with (t * t * (pr (g q) (e i) * pr (g q) (e i))) by ring.
    apply Rmult_le_compat_l; [exact Ht2 |]. fold G in Cs. lra. }
  pose proof (fel_descent n d s e q q' (t * t * (G * rqe_R2)) Hhalf HB) as Hd.
  rewrite Hpq in Hd. pose proof (Hmin q') as Hm.
  (* 0 <= - t G + 2 t^2 G R2 = - t G (1 - 2 t R2), with 2 t R2 <= 1/2 *)
  assert (HGz : G = 0).
  { assert (Hk : t * G * (1 - 2 * (t * rqe_R2)) <= 0).
    { replace (t * G * (1 - 2 * (t * rqe_R2))) with (t * G - 2 * (t * t * (G * rqe_R2))) by ring. lra. }
    assert (Hpos : 0 < 1 - 2 * (t * rqe_R2)) by lra.
    destruct (Rle_lt_or_eq_dec 0 G HG0) as [Hlt | Heq]; [| lra].
    exfalso. assert (0 < t * G) by (apply Rmult_lt_0_compat; lra).
    assert (0 < t * G * (1 - 2 * (t * rqe_R2))) by (apply Rmult_lt_0_compat; lra). lra. }
  intros j Hj.
  assert (Hj2 : g q j * g q j <= G).
  { unfold G, fel_pair. apply (rc_sum_ge_term (fun l => g q l * g q l)); [intros l _; pose proof (Rle_0_sqr (g q l)); unfold Rsqr in *; lra | exact Hj]. }
  rewrite HGz in Hj2. nra.
Qed.

(* the fast equilibrium exists for every prior s *)
Theorem rqe_equilibrium_exists : exists q, rso_eq n d e s q.
Proof.
  destruct rqe_minimizer_exists as [q Hq]. exists q. unfold rso_eq.
  apply rqe_minimum_is_equilibrium. exact Hq.
Qed.

End Existence.

(* ==== Composition with the reduced objective ==== *)

(* an equilibrium query for every prior, chosen once *)
Theorem rqe_equilibrium_selection (n d : nat) (e : nat -> nat -> R) (rho : R) :
  0 < rho -> rc_adm n d e rho ->
  exists qL : (nat -> R) -> nat -> R, forall s, rso_eq n d e s (qL s).
Proof.
  intros Hrho Hadm. apply choice. intro s. exact (rqe_equilibrium_exists n d e s rho Hrho Hadm).
Qed.

(* the reduced value L(s) = min_q ln Z is attained at the equilibrium, whichever one
   is selected, and it is convex in the tilts, with no equilibrium assumed *)
Theorem rqe_reduced_value_convex (n d : nat) (e : nat -> nat -> R) (rho : R) :
  0 < rho -> rc_adm n d e rho ->
  exists qL : (nat -> R) -> nat -> R,
    (forall s, rso_eq n d e s (qL s)) /\
    (forall s q, rso_lnZ n d e s (qL s) <= rso_lnZ n d e s q) /\
    (forall (lam : R) (sa sb sc : nat -> R), 0 <= lam <= 1 ->
       (forall i, (i <= n)%nat -> sc i = lam * sa i + (1 - lam) * sb i) ->
       rso_lnZ n d e sc (qL sc) <= lam * rso_lnZ n d e sa (qL sa) + (1 - lam) * rso_lnZ n d e sb (qL sb)).
Proof.
  intros Hrho Hadm. destruct (rqe_equilibrium_selection n d e rho Hrho Hadm) as [qL HqL].
  exists qL. split; [exact HqL | split].
  - intros s q. apply (fel_equilibrium_is_global_min n d s e). exact (HqL s).
  - intros lam sa sb sc Hl Hc. apply rso_convex; [exact Hl | exact Hc | exact (HqL sc)].
Qed.

(* with the second-moment tilts, the objective -L + mu |Theta|_F^2 does not depend on
   which equilibrium is selected *)
Theorem rqe_objective_selection_free (n d : nat) (e : nat -> nat -> R) (qs1 qs2 : (nat -> nat -> R) -> nat -> R) (mu : R) :
  (forall Th, rso_eq n d e (th_s d e Th) (qs1 Th)) ->
  (forall Th, rso_eq n d e (th_s d e Th) (qs2 Th)) ->
  forall Th, th_f n d e qs1 mu Th = th_f n d e qs2 mu Th.
Proof.
  intros H1 H2 Th. unfold th_f.
  pose proof (fel_equilibrium_is_global_min n d (th_s d e Th) e (qs1 Th) (qs2 Th) (H1 Th)).
  pose proof (fel_equilibrium_is_global_min n d (th_s d e Th) e (qs2 Th) (qs1 Th) (H2 Th)).
  unfold rso_lnZ, fel_phi in *. lra.
Qed.

(* THE COMPOSED STATEMENT.  Regions with the origin inside their hull (a ball of
   radius rho of convex combinations), second-moment tilts s_i = <e_i, Theta e_i>,
   |e_i|^4 <= R4 and 2 mu > R4: the equilibrium attention exists for every Theta,
   and the regularized reduced objective -min_q ln Z + mu |Theta|_F^2 has a global
   minimizer, unique, which is the self-consistent covariance. *)
Theorem rqe_threshold_minimizer_composed (n d : nat) (e : nat -> nat -> R) (rho R4 mu : R) :
  0 < rho -> rc_adm n d e rho ->
  (forall i, (i <= n)%nat -> th_nsq d e i * th_nsq d e i <= R4) -> 0 <= R4 -> R4 < 2 * mu ->
  exists (qs : (nat -> nat -> R) -> nat -> R) (Ths : nat -> nat -> R),
    (forall Th, rso_eq n d e (th_s d e Th) (qs Th)) /\
    (forall Th q, rso_lnZ n d e (th_s d e Th) (qs Th) <= rso_lnZ n d e (th_s d e Th) q) /\
    (forall Th, th_f n d e qs mu Ths <= th_f n d e qs mu Th) /\
    (forall Th1, (forall Th, th_f n d e qs mu Th1 <= th_f n d e qs mu Th) ->
       th_fro d (fun a b => Th1 a b - Ths a b) = 0) /\
    (forall a b, (a <= d)%nat -> (b <= d)%nat ->
       2 * mu * Ths a b = sum_f_R0 (fun i => fel_w n d (th_s d e Ths) e (qs Ths) i * (e i a * e i b)) n).
Proof.
  intros Hrho Hadm HR HR0 Hmu.
  destruct (rqe_equilibrium_selection n d e rho Hrho Hadm) as [qL HqL].
  set (qs := fun Th => qL (th_s d e Th)).
  assert (Hqs : forall Th, rso_eq n d e (th_s d e Th) (qs Th)) by (intro Th; exact (HqL (th_s d e Th))).
  destruct (proposicion23_vi_minimizer_exists n d e R4 HR HR0 qs Hqs mu Hmu) as [Ths HThs].
  exists qs, Ths. split; [exact Hqs | split; [| split; [exact HThs | split]]].
  - intros Th q. apply (fel_equilibrium_is_global_min n d (th_s d e Th) e). exact (Hqs Th).
  - intros Th1 H1. exact (proposicion23_vi_unique_minimizer n d e R4 HR HR0 qs Hqs mu Th1 Ths Hmu H1 HThs).
  - intros a b Ha Hb. exact (proposicion23_vi_self_consistent n d e R4 HR0 qs Hqs mu Hmu Ths HThs a b Ha Hb).
Qed.

(* the second-moment runaway, with the equilibrium no longer assumed: without
   penalty, Theta + t I raises L by at least t r *)
Theorem rqe_second_moment_runaway_composed (n d : nat) (e : nat -> nat -> R) (rho t r : R) :
  0 < rho -> rc_adm n d e rho -> 0 <= t ->
  (forall i, (i <= n)%nat -> r <= th_nsq d e i) ->
  exists qs : (nat -> nat -> R) -> nat -> R,
    (forall Th, rso_eq n d e (th_s d e Th) (qs Th)) /\
    forall Th Th', (forall i, (i <= n)%nat -> th_s d e Th' i = th_s d e Th i + t * th_nsq d e i) ->
      rso_lnZ n d e (th_s d e Th) (qs Th) + t * r <= rso_lnZ n d e (th_s d e Th') (qs Th').
Proof.
  intros Hrho Hadm Ht Hr.
  destruct (rqe_equilibrium_selection n d e rho Hrho Hadm) as [qL HqL].
  exists (fun Th => qL (th_s d e Th)). split; [intro Th; exact (HqL (th_s d e Th)) |].
  intros Th Th' Hs. apply (rso_second_moment_runaway n d e); [exact Ht | exact (HqL _) | exact Hr | exact Hs].
Qed.

(* NON-VACUITY: regions +1 and -1 on the line, R4 = 1, mu = 1 *)
Lemma rqe_pm_threshold_witness :
  exists (qs : (nat -> nat -> R) -> nat -> R) (Ths : nat -> nat -> R),
    (forall Th, rso_eq 1 0 mej_pm (th_s 0 mej_pm Th) (qs Th)) /\
    (forall Th, th_f 1 0 mej_pm qs 1 Ths <= th_f 1 0 mej_pm qs 1 Th).
Proof.
  assert (HR : forall i, (i <= 1)%nat -> th_nsq 0 mej_pm i * th_nsq 0 mej_pm i <= 1).
  { intros i Hi. unfold th_nsq. simpl. destruct i as [| [| i]]; simpl; [lra | lra | lia]. }
  destruct (rqe_threshold_minimizer_composed 1 0 mej_pm 1 1 1 Rlt_0_1 rc_pm_admissible HR ltac:(lra) ltac:(lra))
    as [qs [Ths [H1 [_ [H3 _]]]]].
  exists qs, Ths. split; assumption.
Qed.
