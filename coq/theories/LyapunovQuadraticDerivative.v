(*
 * Teorema 1, general dimension n: item (b) of the honest scope notes in
 * coq/theories_native/SlowGameStability.v and manuscript/paper.md's
 * SS6.4 -- "la derivada de theta(t)^T P theta(t) a lo largo de una curva
 * que satisface la EDO linealizada... necesitaria el aparato de
 * diferenciacion de mathcomp-analysis para curvas 'cV_m-valuadas, no
 * usado en ningun archivo de este proyecto todavia".
 *
 * That assumption turns out to be avoidable. A curve into R^{n+1} is
 * just n+1 ordinary real-valued coordinate functions of t; the
 * quadratic form theta(t)^T P theta(t) is a finite DOUBLE SUM of
 * products of those coordinate functions; differentiating it along the
 * linear ODE delta-theta' = -J delta-theta is nothing but the ordinary
 * single-variable product rule and sum rule, applied termwise and
 * summed -- exactly the technique GronwallExponentialDecay.v already
 * used for the exponential-tilt trick. No vector-space calculus, no
 * mathcomp-analysis: this file is Coq.Reals only, WASM-compatible.
 *
 * What is proved: given a curve theta : nat -> R -> R (theta i is the
 * i-th coordinate, a function of t) whose derivative at every t is
 * given (Hderiv) and satisfies the linear ODE theta'(t) = -J theta(t)
 * componentwise (HODE), and given the Lyapunov equation J^T P + P J = Q
 * holds entrywise (HLyap, P symmetric) -- exactly the certificate
 * SlowGameStability.v already takes as a hypothesis, restated here in
 * plain nat -> nat -> R form to match this project's WASM-compatible
 * convention -- then V(t) := theta(t)^T P theta(t) has derivative
 * -theta(t)^T Q theta(t) at every t. This is precisely the fact the
 * paper's own Teorema 1(i) proof needs to combine SlowGameStability.v's
 * Rayleigh-sandwich rate with GronwallExponentialDecay.v's exponential
 * bound into the full decay estimate.
 *
 * What is still NOT proved here, honestly: (a) existence of P solving
 * the Lyapunov equation for a general positive-stable J (imported, same
 * status as Hecho 5/Borkar -- SlowGameStability.v's own scope note,
 * unchanged); (d) the Lyapunov linearization reduction (stability of the
 * nonlinear ODE near theta* from its linearization's stability) --
 * a separate, classical, unmechanized step.
 *)

Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Open Scope R_scope.

(* rotate a triple sum: (i outer, j mid, k inner) -> (k outer, j mid, i inner) *)
Lemma sum3_rotate (f : nat -> nat -> nat -> R) (bd : nat) :
  sum_f_R0 (fun i => sum_f_R0 (fun j => sum_f_R0 (fun k => f i j k) bd) bd) bd
  = sum_f_R0 (fun k => sum_f_R0 (fun j => sum_f_R0 (fun i => f i j k) bd) bd) bd.
Proof.
  transitivity (sum_f_R0 (fun i => sum_f_R0 (fun k => sum_f_R0 (fun j => f i j k) bd) bd) bd).
  { apply sum_f_R0_ext. intros i _. apply (sum_f_R0_swap (fun j k => f i j k) bd bd). }
  transitivity (sum_f_R0 (fun k => sum_f_R0 (fun i => sum_f_R0 (fun j => f i j k) bd) bd) bd).
  { apply (sum_f_R0_swap (fun i k => sum_f_R0 (fun j => f i j k) bd) bd bd). }
  apply sum_f_R0_ext. intros k _. apply (sum_f_R0_swap (fun i j => f i j k) bd bd).
Qed.

Section LyapunovQuadraticDerivative.

Variable n : nat. (* dimension d = n+1, indices 0..n *)

Variable theta thetaprime : nat -> R -> R.
Variable J P Q : nat -> nat -> R.

Hypothesis HPsym : forall i j, (i <= n)%nat -> (j <= n)%nat -> P i j = P j i.

Hypothesis Hderiv : forall i, (i <= n)%nat ->
  forall t, derivable_pt_lim (theta i) t (thetaprime i t).

(* the linearized slow-game ODE, componentwise: delta-theta' = -J delta-theta *)
Hypothesis HODE : forall i, (i <= n)%nat ->
  forall t, thetaprime i t = - sum_f_R0 (fun j => J i j * theta j t) n.

(* the Lyapunov equation J^T P + P J = Q, entrywise (SlowGameStability.v's
   own certificate, restated in plain nat -> nat -> R form) *)
Hypothesis HLyap : forall i j, (i <= n)%nat -> (j <= n)%nat ->
  sum_f_R0 (fun k => J k i * P k j) n + sum_f_R0 (fun k => P i k * J k j) n = Q i j.

Definition V (t : R) : R :=
  sum_f_R0 (fun i => sum_f_R0 (fun j => theta i t * P i j * theta j t) n) n.

(* ---- the sum rule for a finite sum_f_R0 of differentiable functions ---- *)

Lemma derivable_pt_lim_sum_f_R0 (f fprime : nat -> R -> R) (t : R) (bd : nat) :
  (forall i, (i <= bd)%nat -> derivable_pt_lim (f i) t (fprime i t)) ->
  derivable_pt_lim (fun s => sum_f_R0 (fun i => f i s) bd) t (sum_f_R0 (fun i => fprime i t) bd).
Proof.
  induction bd as [| bd IH]; intros H; simpl.
  - apply H. lia.
  - assert (Hn : derivable_pt_lim (fun s => sum_f_R0 (fun i => f i s) bd) t (sum_f_R0 (fun i => fprime i t) bd))
      by (apply IH; intros; apply H; lia).
    assert (Hlast := H (S bd) (le_n (S bd))).
    exact (derivable_pt_lim_plus (fun s => sum_f_R0 (fun i => f i s) bd) (f (S bd)) t
             (sum_f_R0 (fun i => fprime i t) bd) (fprime (S bd) t) Hn Hlast).
Qed.

(* ---- each term theta_i(s) * P_ij * theta_j(s), product rule twice ---- *)

Lemma term_deriv (i j : nat) (Hi : (i <= n)%nat) (Hj : (j <= n)%nat) (t : R) :
  derivable_pt_lim (fun s => theta i s * P i j * theta j s) t
    (thetaprime i t * P i j * theta j t + theta i t * P i j * thetaprime j t).
Proof.
  assert (Hij : derivable_pt_lim (fun s => theta i s * theta j s) t
                  (thetaprime i t * theta j t + theta i t * thetaprime j t))
    by exact (derivable_pt_lim_mult (theta i) (theta j) t (thetaprime i t) (thetaprime j t)
                (Hderiv i Hi t) (Hderiv j Hj t)).
  assert (Hscal := derivable_pt_lim_scal (fun s => theta i s * theta j s) (P i j) t
                      (thetaprime i t * theta j t + theta i t * thetaprime j t) Hij).
  unfold mult_real_fct in Hscal.
  assert (Heq : forall s, P i j * (theta i s * theta j s) = theta i s * P i j * theta j s)
    by (intros s; ring).
  assert (Hscal' : derivable_pt_lim (fun s => theta i s * P i j * theta j s) t
                      (P i j * (thetaprime i t * theta j t + theta i t * thetaprime j t))).
  { assert (Hext : forall s, (fun s => P i j * (theta i s * theta j s)) s
                            = (fun s => theta i s * P i j * theta j s) s)
      by (intros s'; apply Heq).
    unfold derivable_pt_lim in *. intros eps Heps.
    destruct (Hscal eps Heps) as [delta Hdelta].
    exists delta. intros h Hh0 Hhd.
    rewrite <- (Heq (t + h)), <- (Heq t).
    apply Hdelta; assumption. }
  replace (thetaprime i t * P i j * theta j t + theta i t * P i j * thetaprime j t)
    with (P i j * (thetaprime i t * theta j t + theta i t * thetaprime j t)) by ring.
  exact Hscal'.
Qed.

(* ---- the inner sum (fixed i): sum_j theta_i(s) P_ij theta_j(s) ---- *)

Lemma inner_deriv (i : nat) (Hi : (i <= n)%nat) (t : R) :
  derivable_pt_lim (fun s => sum_f_R0 (fun j => theta i s * P i j * theta j s) n) t
    (sum_f_R0 (fun j => thetaprime i t * P i j * theta j t + theta i t * P i j * thetaprime j t) n).
Proof.
  apply (derivable_pt_lim_sum_f_R0
    (fun j s => theta i s * P i j * theta j s)
    (fun j t => thetaprime i t * P i j * theta j t + theta i t * P i j * thetaprime j t)
    t n).
  intros j Hj. apply term_deriv; [exact Hi | exact Hj].
Qed.

(* ---- BigA = BigB: the two symmetric cross terms coincide, for ANY
   thetaprime (P symmetric is all that's needed, no ODE yet) ---- *)

Definition BigA (t : R) : R :=
  sum_f_R0 (fun i => sum_f_R0 (fun j => thetaprime i t * P i j * theta j t) n) n.
Definition BigB (t : R) : R :=
  sum_f_R0 (fun i => sum_f_R0 (fun j => theta i t * P i j * thetaprime j t) n) n.

Lemma BigA_eq_BigB (t : R) : BigA t = BigB t.
Proof.
  unfold BigA, BigB.
  rewrite (sum_f_R0_swap (fun i j => thetaprime i t * P i j * theta j t) n n).
  apply sum_f_R0_ext. intros j Hj. apply sum_f_R0_ext. intros i Hi.
  rewrite (HPsym i j Hi Hj). ring.
Qed.

(* ---- after substituting the ODE, BigA is (minus) a quadratic form in
   the J^T P half of the Lyapunov equation ---- *)

Definition QF1 (t : R) : R :=
  sum_f_R0 (fun i => sum_f_R0 (fun j => theta i t * sum_f_R0 (fun l => J l i * P l j) n * theta j t) n) n.
Definition QF2 (t : R) : R :=
  sum_f_R0 (fun i => sum_f_R0 (fun j => theta i t * sum_f_R0 (fun l => P i l * J l j) n * theta j t) n) n.

Lemma sum_scal_distribute (f : nat -> R) (c : R) (bd : nat) :
  (- sum_f_R0 f bd) * c = sum_f_R0 (fun k => - (f k * c)) bd.
Proof. induction bd as [| bd IH]; simpl; [ring | rewrite <- IH; ring]. Qed.

Definition TripleRot (t : R) : R :=
  sum_f_R0 (fun k => sum_f_R0 (fun j => sum_f_R0 (fun i => J i k * theta k t * (P i j * theta j t)) n) n) n.

Lemma BigA_after_ODE_rot (t : R) : BigA t = - TripleRot t.
Proof.
  unfold BigA, TripleRot.
  assert (Hrw : forall i, (i <= n)%nat ->
    sum_f_R0 (fun j => thetaprime i t * P i j * theta j t) n
    = sum_f_R0 (fun j => sum_f_R0 (fun k => - (J i k * theta k t * (P i j * theta j t))) n) n).
  { intros i Hi.
    apply sum_f_R0_ext. intros j Hj.
    rewrite (HODE i Hi t).
    replace ((- sum_f_R0 (fun k => J i k * theta k t) n) * P i j * theta j t)
      with ((- sum_f_R0 (fun k => J i k * theta k t) n) * (P i j * theta j t)) by ring.
    apply sum_scal_distribute. }
  rewrite (sum_f_R0_ext _ _ n Hrw).
  assert (Hneg : sum_f_R0 (fun i => sum_f_R0 (fun j => sum_f_R0 (fun k => - (J i k * theta k t * (P i j * theta j t))) n) n) n
               = - sum_f_R0 (fun i => sum_f_R0 (fun j => sum_f_R0 (fun k => J i k * theta k t * (P i j * theta j t)) n) n) n).
  { rewrite <- (sum_f_R0_opp (fun i => sum_f_R0 (fun j => sum_f_R0 (fun k => J i k * theta k t * (P i j * theta j t)) n) n) n).
    apply sum_f_R0_ext. intros i _.
    rewrite <- (sum_f_R0_opp (fun j => sum_f_R0 (fun k => J i k * theta k t * (P i j * theta j t)) n) n).
    apply sum_f_R0_ext. intros j _.
    apply sum_f_R0_opp. }
  rewrite Hneg.
  f_equal.
  exact (sum3_rotate (fun i j k => J i k * theta k t * (P i j * theta j t)) n).
Qed.

Lemma TripleRot_eq_QF1 (t : R) : TripleRot t = QF1 t.
Proof.
  unfold TripleRot, QF1.
  apply sum_f_R0_ext. intros k Hk.
  apply sum_f_R0_ext. intros j Hj.
  assert (Hscal : sum_f_R0 (fun i => J i k * theta k t * (P i j * theta j t)) n
                = sum_f_R0 (fun i => (theta k t * theta j t) * (J i k * P i j)) n).
  { apply sum_f_R0_ext. intros i _. ring. }
  assert (Hrhs : theta k t * sum_f_R0 (fun l => J l k * P l j) n * theta j t
               = sum_f_R0 (fun l => (theta k t * theta j t) * (J l k * P l j)) n).
  { rewrite (sum_f_R0_scal (fun l => J l k * P l j) (theta k t * theta j t) n). ring. }
  rewrite Hrhs, Hscal. reflexivity.
Qed.

Lemma BigA_after_ODE (t : R) : BigA t = - QF1 t.
Proof.
  rewrite (BigA_after_ODE_rot t), (TripleRot_eq_QF1 t). reflexivity.
Qed.

(* ---- QF1 = QF2: the two halves of the Lyapunov equation give the same
   quadratic form -- the general fact x^T M x = x^T M^T x ---- *)

Lemma QF1_eq_QF2 (t : R) : QF1 t = QF2 t.
Proof.
  unfold QF1, QF2.
  rewrite (sum_f_R0_swap (fun i j => theta i t * sum_f_R0 (fun l => J l i * P l j) n * theta j t) n n).
  apply sum_f_R0_ext. intros j Hj. apply sum_f_R0_ext. intros i Hi.
  assert (Heq : sum_f_R0 (fun l => J l i * P l j) n = sum_f_R0 (fun l => P j l * J l i) n).
  { apply sum_f_R0_ext. intros l Hl. rewrite (HPsym l j Hl Hj). ring. }
  rewrite Heq. ring.
Qed.

(* ---- headline: V'(t) = -theta(t)^T Q theta(t) ---- *)

Theorem V_deriv (t : R) :
  derivable_pt_lim V t
    (- sum_f_R0 (fun i => sum_f_R0 (fun j => theta i t * Q i j * theta j t) n) n).
Proof.
  unfold V.
  assert (Houter := derivable_pt_lim_sum_f_R0
    (fun i s => sum_f_R0 (fun j => theta i s * P i j * theta j s) n)
    (fun i t => sum_f_R0 (fun j => thetaprime i t * P i j * theta j t + theta i t * P i j * thetaprime j t) n)
    t n
    (fun i Hi => inner_deriv i Hi t)).
  assert (Hrw : sum_f_R0 (fun i => sum_f_R0 (fun j => thetaprime i t * P i j * theta j t + theta i t * P i j * thetaprime j t) n) n
              = - sum_f_R0 (fun i => sum_f_R0 (fun j => theta i t * Q i j * theta j t) n) n).
  { assert (Hsplit : sum_f_R0 (fun i => sum_f_R0 (fun j => thetaprime i t * P i j * theta j t + theta i t * P i j * thetaprime j t) n) n
                    = BigA t + BigB t).
    { unfold BigA, BigB. rewrite <- sum_f_R0_plus.
      apply sum_f_R0_ext. intros i _. apply sum_f_R0_plus. }
    rewrite Hsplit, <- (BigA_eq_BigB t), (BigA_after_ODE t).
    assert (HQ : sum_f_R0 (fun i => sum_f_R0 (fun j => theta i t * Q i j * theta j t) n) n
               = QF1 t + QF2 t).
    { unfold QF1, QF2. rewrite <- sum_f_R0_plus.
      apply sum_f_R0_ext. intros i Hi. rewrite <- sum_f_R0_plus.
      apply sum_f_R0_ext. intros j Hj.
      rewrite <- (HLyap i j Hi Hj). ring. }
    rewrite HQ, (QF1_eq_QF2 t). ring. }
  rewrite <- Hrw.
  exact Houter.
Qed.

End LyapunovQuadraticDerivative.
