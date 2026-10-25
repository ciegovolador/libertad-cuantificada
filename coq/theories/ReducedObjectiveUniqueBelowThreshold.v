(**********************************************************************)
(* ReducedObjectiveUniqueBelowThreshold.v  (2026-10-25)               *)
(*                                                                    *)
(* Proposicion 23(vi), the threshold 2 mu > R_e^4, without a Hessian. *)
(*   hoeffding_finite: ln E[e^X] <= E[X] + (b - a)^2 / 8 for a <= X   *)
(*     <= b, finite weights (chord of exp from e^y >= 1 + y, then     *)
(*     ln(1 - p + p e^h) <= p h + h^2/8 by two mean values).          *)
(*   rso_upper_sharp: the reduced objective's smoothness bound of     *)
(*     ReducedSlowObjectiveIsConvex.v with Hoeffding's constant:      *)
(*     global, and four times sharper than rso_upper.                 *)
(*   th_upper: for the second-moment tilts s_i = <e_i, Theta e_i>,    *)
(*     L(Theta') <= L(Theta) + <w*, s' - s> + R_e^4 |dTheta|_F^2 / 2  *)
(*     (Cauchy-Schwarz, th_cs).                                       *)
(*   proposicion23_vi_unique_minimizer: with 2 mu > R_e^4 the         *)
(*     regularized objective -L + mu |Theta|_F^2 has at most one      *)
(*     global minimizer: the tilts are linear so the first-order      *)
(*     terms cancel at the midpoint, and the parallelogram identity   *)
(*     gives curvature mu/2 against R_e^4/4.                          *)
(*   proposicion23_vi_minimizer_exists: the minimizer EXISTS.  The    *)
(*     midpoint gap makes every minimizing sequence Cauchy; R is      *)
(*     complete (R_complete), and the subgradient inequality shows    *)
(*     the limit attains the infimum.  Picking the sequence uses the  *)
(*     standard-library axiom of choice, Coq.Logic.ClassicalChoice    *)
(*     (registered in coq/known-extra-axioms.txt).                    *)
(*   proposicion23_vi_self_consistent: it is the self-consistent      *)
(*     covariance, 2 mu Theta*_ab = sum_i w*_i e_ia e_ib.             *)
(*                                                                    *)
(* Nothing admitted; no axioms of its own beyond ClassicalChoice.     *)
(**********************************************************************)

Require Import Reals Lra Lia FunctionalExtensionality.
Require Import Coq.Logic.ClassicalChoice Classical.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.
Require Import Libertad.ReducedSlowObjectiveIsConvex.
Open Scope R_scope.

Lemma hf_exp_ge (u : R) : 1 + u <= exp u.
Proof.
  destruct (Rle_lt_dec 0 u) as [Hp | Hn].
  - destruct (Rle_lt_or_eq_dec _ _ Hp) as [Hp' | <-].
    + left. apply exp_ineq1; (lra || (apply Rgt_not_eq; lra)).
    + rewrite exp_0. lra.
  - destruct (MVT_cor2 (fun s => exp s - 1 - s) (fun s => exp s - 1) u 0 Hn) as [c [Hc Hcin]].
    + intros c _.
      pose proof (derivable_pt_lim_minus _ _ c _ _ (derivable_pt_lim_minus exp (fun _ => 1) c _ _
                    (derivable_pt_lim_exp c) (derivable_pt_lim_const 1 c)) (derivable_pt_lim_id c)) as H.
      unfold minus_fct in H. replace (exp c - 0 - 1) with (exp c - 1) in H by ring. exact H.
    + rewrite exp_0 in Hc.
      assert (exp c < 1) by (rewrite <- exp_0; apply exp_increasing; lra).
      assert (0 < 0 - u) by lra. assert ((exp c - 1) * (0 - u) < 0) by nra. lra.
Qed.

(* the chord of exp lies above it: for a <= x <= b, a < b *)
Lemma hf_chord (a b x : R) : a < b -> a <= x <= b ->
  exp x <= ((b - x) * exp a + (x - a) * exp b) / (b - a).
Proof.
  intros Hab [Hax Hxb].
  set (lam := (b - x) / (b - a)).
  assert (Hl0 : 0 <= lam) by (unfold lam, Rdiv; apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra]).
  assert (Hl1 : 1 - lam = (x - a) / (b - a)) by (unfold lam; field; lra).
  assert (Hl1' : 0 <= 1 - lam) by (rewrite Hl1; unfold Rdiv; apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra]).
  assert (Hx : x = lam * a + (1 - lam) * b) by (unfold lam; field; lra).
  pose proof (hf_exp_ge (a - x)) as E1. pose proof (hf_exp_ge (b - x)) as E2.
  assert (Hsum : 1 <= lam * exp (a - x) + (1 - lam) * exp (b - x)).
  { assert (lam * (1 + (a - x)) <= lam * exp (a - x)) by (apply Rmult_le_compat_l; lra).
    assert ((1 - lam) * (1 + (b - x)) <= (1 - lam) * exp (b - x)) by (apply Rmult_le_compat_l; lra).
    assert (lam * (1 + (a - x)) + (1 - lam) * (1 + (b - x)) = 1) by (rewrite Hx; ring). lra. }
  assert (Hpos := exp_pos x).
  assert (Hrw : ((b - x) * exp a + (x - a) * exp b) / (b - a) = exp x * (lam * exp (a - x) + (1 - lam) * exp (b - x))).
  { assert (E3 : exp (a - x) = exp a * / exp x) by (unfold Rminus; rewrite exp_plus, exp_Ropp; reflexivity).
    assert (E4 : exp (b - x) = exp b * / exp x) by (unfold Rminus; rewrite exp_plus, exp_Ropp; reflexivity).
    rewrite E3, E4, Hl1. unfold lam. field. split; [apply Rgt_not_eq; apply exp_pos | lra]. }
  rewrite Hrw. replace (exp x) with (exp x * 1) at 1 by ring.
  apply Rmult_le_compat_l; lra.
Qed.

Lemma hf_mono (f f' : R -> R) (s t : R) :
  s <= t -> (forall u, s <= u <= t -> derivable_pt_lim f u (f' u)) ->
  (forall u, s <= u <= t -> 0 <= f' u) -> f s <= f t.
Proof.
  intros Hst Hd Hp. destruct (Rle_lt_or_eq_dec _ _ Hst) as [Hlt | ->]; [| lra].
  destruct (MVT_cor2 f f' s t Hlt Hd) as [c [Hc Hcin]].
  assert (0 <= f' c * (t - s)) by (apply Rmult_le_pos; [apply Hp; lra | lra]). lra.
Qed.

Section Phi.
Variable p : R.
Hypothesis Hp : 0 <= p <= 1.

Definition hf_D (h : R) : R := 1 - p + p * exp h.

Lemma hf_D_pos (h : R) : 0 < hf_D h.
Proof.
  unfold hf_D. pose proof (exp_pos h).
  destruct (Req_dec p 0) as [-> | Hne]; [lra |].
  assert (0 < p * exp h) by (apply Rmult_lt_0_compat; lra). lra.
Qed.

Lemma hf_D_deriv (h : R) : derivable_pt_lim hf_D h (p * exp h).
Proof.
  unfold hf_D.
  pose proof (derivable_pt_lim_plus (fun _ => 1 - p) (fun h => p * exp h) h 0 (p * exp h)
                (derivable_pt_lim_const _ h) (derivable_pt_lim_scal exp p h _ (derivable_pt_lim_exp h))) as H.
  unfold plus_fct, mult_real_fct in H. replace (0 + p * exp h) with (p * exp h) in H by ring. exact H.
Qed.

Definition hf_r (h : R) : R := p * exp h / hf_D h.

(* psi(h) = h^2/8 - (ln D(h) - p h) and its first derivative *)
Definition hf_psi (h : R) : R := h * h / 8 - (ln (hf_D h) - p * h).
Definition hf_psi1 (h : R) : R := h / 4 - (hf_r h - p).

Lemma hf_psi_deriv (h : R) : derivable_pt_lim hf_psi h (hf_psi1 h).
Proof.
  unfold hf_psi, hf_psi1, hf_r.
  assert (Hln : derivable_pt_lim (fun h => ln (hf_D h)) h (p * exp h / hf_D h)).
  { pose proof (derivable_pt_lim_comp hf_D ln h _ _ (hf_D_deriv h) (derivable_pt_lim_ln (hf_D h) (hf_D_pos h))) as C.
    unfold comp in C. replace (p * exp h / hf_D h) with (/ hf_D h * (p * exp h)) by (unfold Rdiv; ring). exact C. }
  assert (Hsq : derivable_pt_lim (fun h => h * h / 8) h (h / 4)).
  { pose proof (derivable_pt_lim_mult (fun h => h) (fun h => h) h 1 1 (derivable_pt_lim_id h) (derivable_pt_lim_id h)) as M.
    unfold mult_fct in M. pose proof (derivable_pt_lim_scal _ (/ 8) h _ M) as S. unfold mult_real_fct in S.
    replace (fun h => h * h / 8) with (fun h => / 8 * (h * h)) by (apply functional_extensionality; intro; unfold Rdiv; ring).
    replace (h / 4) with (/ 8 * (1 * h + h * 1)) by field. exact S. }
  assert (Hph : derivable_pt_lim (fun h => p * h) h p).
  { pose proof (derivable_pt_lim_scal (fun h => h) p h 1 (derivable_pt_lim_id h)) as S. unfold mult_real_fct in S.
    replace (p * 1) with p in S by ring. exact S. }
  pose proof (derivable_pt_lim_minus _ _ h _ _ Hln Hph) as A. unfold minus_fct in A.
  pose proof (derivable_pt_lim_minus _ _ h _ _ Hsq A) as B. unfold minus_fct in B. exact B.
Qed.

Lemma hf_psi1_deriv (h : R) : derivable_pt_lim hf_psi1 h (/ 4 - hf_r h * (1 - hf_r h)).
Proof.
  unfold hf_psi1, hf_r.
  assert (HD := hf_D_pos h).
  pose proof (derivable_pt_lim_div (fun h => p * exp h) hf_D h (p * exp h) (p * exp h)
                (derivable_pt_lim_scal exp p h _ (derivable_pt_lim_exp h)) (hf_D_deriv h) (Rgt_not_eq _ _ HD)) as Q.
  unfold div_fct, mult_real_fct in Q.
  assert (Hlin : derivable_pt_lim (fun h => h / 4) h (/ 4)).
  { pose proof (derivable_pt_lim_scal (fun h => h) (/ 4) h 1 (derivable_pt_lim_id h)) as S. unfold mult_real_fct in S.
    replace (fun h => h / 4) with (fun h => / 4 * h) by (apply functional_extensionality; intro; unfold Rdiv; ring).
    replace (/ 4 * 1) with (/ 4) in S by ring. exact S. }
  pose proof (derivable_pt_lim_minus _ _ h _ _ Q (derivable_pt_lim_const p h)) as A. unfold minus_fct in A.
  pose proof (derivable_pt_lim_minus _ _ h _ _ Hlin A) as B. unfold minus_fct in B.
  replace (/ 4 - p * exp h / hf_D h * (1 - p * exp h / hf_D h))
    with (/ 4 - ((p * exp h * hf_D h - p * exp h * (p * exp h)) / (hf_D h)² - 0)).
  - exact B.
  - unfold Rsqr, hf_D in *. field. lra.
Qed.

Lemma hf_r_quarter (h : R) : hf_r h * (1 - hf_r h) <= / 4.
Proof. pose proof (Rle_0_sqr (hf_r h - / 2)) as H. unfold Rsqr in H. nra. Qed.

Lemma hf_psi_nonneg (h : R) : 0 <= h -> 0 <= hf_psi h.
Proof.
  intro Hh.
  assert (H0 : hf_psi 0 = 0).
  { unfold hf_psi, hf_D. rewrite exp_0. replace (1 - p + p * 1) with 1 by ring. rewrite ln_1. field. }
  assert (H10 : hf_psi1 0 = 0).
  { unfold hf_psi1, hf_r, hf_D. rewrite exp_0. replace (1 - p + p * 1) with 1 by ring. field. }
  assert (H1 : forall u, 0 <= u -> 0 <= hf_psi1 u).
  { intros u Hu. rewrite <- H10. apply (hf_mono hf_psi1 (fun h => / 4 - hf_r h * (1 - hf_r h)) 0 u Hu).
    - intros v _. apply hf_psi1_deriv.
    - intros v _. pose proof (hf_r_quarter v). lra. }
  rewrite <- H0. apply (hf_mono hf_psi hf_psi1 0 h Hh).
  - intros v _. apply hf_psi_deriv.
  - intros v [Hv _]. apply H1. exact Hv.
Qed.

(* the one-variable heart of Hoeffding's lemma *)
Theorem hf_phi_bound (h : R) : 0 <= h -> ln (1 - p + p * exp h) <= p * h + h * h / 8.
Proof. intro Hh. pose proof (hf_psi_nonneg h Hh) as H. unfold hf_psi, hf_D in H. lra. Qed.

End Phi.

Lemma hf_sum_ext (f g : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> f i = g i) -> sum_f_R0 f n = sum_f_R0 g n.
Proof. intro H. induction n as [| n IH]; simpl; [apply H; lia | rewrite IH by (intros; apply H; lia); rewrite H by lia; reflexivity]. Qed.

Lemma hf_sum_affine (w x : nat -> R) (A B : R) (n : nat) :
  sum_f_R0 (fun i => w i * (A + B * x i)) n = A * sum_f_R0 w n + B * sum_f_R0 (fun i => w i * x i) n.
Proof. induction n as [| n IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma hf_sum_le (f g : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> f i <= g i) -> sum_f_R0 f n <= sum_f_R0 g n.
Proof. intro H. apply sum_Rle. exact H. Qed.

(* Hoeffding's lemma, finite form: ln E[e^X] <= E[X] + (b - a)^2 / 8 for a <= X <= b *)
Theorem hoeffding_finite (n : nat) (w x : nat -> R) (a b : R) :
  (forall i, (i <= n)%nat -> 0 <= w i) -> sum_f_R0 w n = 1 ->
  (forall i, (i <= n)%nat -> a <= x i <= b) ->
  ln (sum_f_R0 (fun i => w i * exp (x i)) n) <= sum_f_R0 (fun i => w i * x i) n + (b - a) * (b - a) / 8.
Proof.
  intros Hw H1 Hx.
  set (m := sum_f_R0 (fun i => w i * x i) n).
  assert (Hab : a <= b) by (destruct (Hx 0%nat (Nat.le_0_l n)); lra).
  assert (Hma : a <= m).
  { unfold m. replace a with (sum_f_R0 (fun i => w i * (a + 0 * x i)) n) by (rewrite hf_sum_affine, H1; ring).
    apply hf_sum_le. intros i Hi. destruct (Hx i Hi). apply Rmult_le_compat_l; [apply Hw, Hi | lra]. }
  assert (Hmb : m <= b).
  { unfold m. replace b with (sum_f_R0 (fun i => w i * (b + 0 * x i)) n) by (rewrite hf_sum_affine, H1; ring).
    apply hf_sum_le. intros i Hi. destruct (Hx i Hi). apply Rmult_le_compat_l; [apply Hw, Hi | lra]. }
  set (S := sum_f_R0 (fun i => w i * exp (x i)) n).
  assert (HS : exp a <= S).
  { unfold S. replace (exp a) with (sum_f_R0 (fun i => w i * (exp a + 0 * x i)) n) by (rewrite hf_sum_affine, H1; ring).
    apply hf_sum_le. intros i Hi. destruct (Hx i Hi). apply Rmult_le_compat_l; [apply Hw, Hi |].
    replace (exp a + 0 * x i) with (exp a) by ring.
    destruct (Rle_lt_or_eq_dec _ _ H) as [Hl | ->]; [left; apply exp_increasing; exact Hl | lra]. }
  assert (HS0 : 0 < S) by (pose proof (exp_pos a); lra).
  destruct (Rle_lt_or_eq_dec _ _ Hab) as [Hlt | Heq].
  - set (A := (b * exp a - a * exp b) / (b - a)). set (B := (exp b - exp a) / (b - a)).
    assert (HSc : S <= A + B * m).
    { unfold S, m. replace (A + B * sum_f_R0 (fun i => w i * x i) n) with (sum_f_R0 (fun i => w i * (A + B * x i)) n)
        by (rewrite hf_sum_affine, H1; ring).
      apply hf_sum_le. intros i Hi. apply Rmult_le_compat_l; [apply Hw, Hi |].
      pose proof (hf_chord a b (x i) Hlt (Hx i Hi)) as C.
      replace (A + B * x i) with (((b - x i) * exp a + (x i - a) * exp b) / (b - a)) by (unfold A, B; field; lra). exact C. }
    set (p := (m - a) / (b - a)).
    assert (Hp : 0 <= p <= 1).
    { unfold p. split; [unfold Rdiv; apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra] |].
      apply (Rmult_le_reg_r (b - a)); [lra |]. unfold Rdiv. rewrite Rmult_assoc, Rinv_l by lra. lra. }
    assert (HAB : A + B * m = exp a * (1 - p + p * exp (b - a))).
    { assert (E : exp (b - a) = exp b * / exp a) by (unfold Rminus; rewrite exp_plus, exp_Ropp; reflexivity).
      rewrite E. unfold A, B, p. field. split; [apply Rgt_not_eq; apply exp_pos | lra]. }
    pose proof (hf_phi_bound p Hp (b - a) ltac:(lra)) as Phi.
    assert (HD : 0 < 1 - p + p * exp (b - a)) by (apply (hf_D_pos p Hp)).
    apply Rle_trans with (ln (A + B * m)).
    + destruct (Rle_lt_or_eq_dec _ _ HSc) as [Hl | ->]; [left; apply ln_increasing; [exact HS0 | exact Hl] | lra].
    + rewrite HAB, ln_mult, ln_exp by (apply exp_pos || exact HD).
      replace (p * (b - a)) with (m - a) in Phi by (unfold p; field; lra). lra.
  - subst b.
    assert (HSa : S = exp a).
    { unfold S. rewrite (hf_sum_ext _ (fun i => w i * (exp a + 0 * x i))).
      - rewrite hf_sum_affine, H1. ring.
      - intros i Hi. destruct (Hx i Hi). assert (x i = a) by lra. rewrite H2. ring. }
    rewrite HSa, ln_exp. lra.
Qed.

(* ---------- Proposicion 23(vi): the sharp smoothness bound and the threshold 2 mu > R_e^4 ---------- *)

Section Threshold.
Variables (n d : nat) (e : nat -> nat -> R).

(* rso_upper with Hoeffding's constant: global (no |delta| <= 1/2) and four times sharper *)
Theorem rso_upper_sharp (s q s' q' : nat -> R) (lo hi : R) :
  rso_eq n d e s' q' -> (forall i, (i <= n)%nat -> lo <= s' i - s i <= hi) ->
  rso_lnZ n d e s' q' <= rso_lnZ n d e s q + rso_tilt n d e s s' q + (hi - lo) * (hi - lo) / 8.
Proof.
  intros Hq' Hb.
  assert (Hmin : rso_lnZ n d e s' q' <= rso_lnZ n d e s' q)
    by (apply (fel_equilibrium_is_global_min n d s' e q' q); exact Hq').
  set (a := mej_logit d s e q). set (Z := mej_Z n a).
  assert (HZ : 0 < Z) by apply mej_Z_pos.
  set (w := fel_w n d s e q).
  assert (Hw : forall i, w i = exp (a i) / Z) by reflexivity.
  assert (HZ' : mej_Z n (mej_logit d s' e q) = Z * sum_f_R0 (fun i => w i * exp (s' i - s i)) n).
  { unfold mej_Z. rewrite <- mej_sum_scal. apply mej_sum_ext. intros i _. rewrite Hw.
    replace (mej_logit d s' e q i) with (a i + (s' i - s i)) by (unfold a, mej_logit; ring).
    rewrite exp_plus. field. lra. }
  assert (HS : 0 < sum_f_R0 (fun i => w i * exp (s' i - s i)) n).
  { apply mej_sum_pos. intros i _. apply Rmult_lt_0_compat; [apply fel_w_pos | apply exp_pos]. }
  pose proof (hoeffding_finite n w (fun i => s' i - s i) lo hi
               (fun i _ => Rlt_le _ _ (fel_w_pos n d s e q i)) (fel_w_sum n d s e q) Hb) as Hh.
  cbv beta in Hh.
  assert (Hl : rso_lnZ n d e s' q = rso_lnZ n d e s q + ln (sum_f_R0 (fun i => w i * exp (s' i - s i)) n)).
  { unfold rso_lnZ. rewrite HZ', ln_mult by assumption. reflexivity. }
  unfold rso_tilt. fold w. lra.
Qed.

(* double sums, with explicit bounds *)
Definition th_dsum (na nb : nat) (f : nat -> nat -> R) : R := sum_f_R0 (fun a => sum_f_R0 (fun b => f a b) nb) na.

Lemma th_ss_lin (f g : nat -> R) (c : R) (m : nat) :
  sum_f_R0 (fun i => f i + c * g i) m = sum_f_R0 f m + c * sum_f_R0 g m.
Proof. induction m as [| m IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma th_dsum_lin (na nb : nat) (f g : nat -> nat -> R) (c : R) :
  th_dsum na nb (fun a b => f a b + c * g a b) = th_dsum na nb f + c * th_dsum na nb g.
Proof.
  unfold th_dsum.
  rewrite (mej_sum_ext _ (fun a => sum_f_R0 (fun b => f a b) nb + c * sum_f_R0 (fun b => g a b) nb))
    by (intros a _; apply th_ss_lin).
  apply (th_ss_lin (fun a => sum_f_R0 (fun b => f a b) nb) (fun a => sum_f_R0 (fun b => g a b) nb) c na).
Qed.

Lemma th_dsum_nonneg (na nb : nat) (f : nat -> nat -> R) :
  (forall a b, 0 <= f a b) -> 0 <= th_dsum na nb f.
Proof. intro H. unfold th_dsum. apply cond_pos_sum. intro a. apply cond_pos_sum. intro b. apply H. Qed.

(* Cauchy-Schwarz for double sums, by the discriminant of sum sum (u - t v)^2 *)
Lemma th_cs (na nb : nat) (u v : nat -> nat -> R) :
  th_dsum na nb (fun a b => u a b * v a b) * th_dsum na nb (fun a b => u a b * v a b)
  <= th_dsum na nb (fun a b => u a b * u a b) * th_dsum na nb (fun a b => v a b * v a b).
Proof.
  set (A := th_dsum na nb (fun a b => u a b * u a b)).
  set (B := th_dsum na nb (fun a b => u a b * v a b)).
  set (C := th_dsum na nb (fun a b => v a b * v a b)).
  assert (HP : forall t, 0 <= A - 2 * t * B + t * t * C).
  { intro t.
    assert (E : th_dsum na nb (fun a b => (u a b - t * v a b) * (u a b - t * v a b)) = A - 2 * t * B + t * t * C).
    { transitivity (th_dsum na nb (fun a b => (u a b * u a b + (- (2 * t)) * (u a b * v a b)) + (t * t) * (v a b * v a b))).
      - unfold th_dsum. apply mej_sum_ext. intros a _. apply mej_sum_ext. intros b _. ring.
      - rewrite (th_dsum_lin na nb (fun a b => u a b * u a b + - (2 * t) * (u a b * v a b)) (fun a b => v a b * v a b) (t * t)).
        rewrite (th_dsum_lin na nb (fun a b => u a b * u a b) (fun a b => u a b * v a b) (- (2 * t))).
        fold A B C. ring. }
    rewrite <- E. apply th_dsum_nonneg. intros a b. pose proof (Rle_0_sqr (u a b - t * v a b)). unfold Rsqr in *. lra. }
  assert (HA : 0 <= A) by (unfold A; apply th_dsum_nonneg; intros; pose proof (Rle_0_sqr (u a b)); unfold Rsqr in *; lra).
  assert (HC : 0 <= C) by (unfold C; apply th_dsum_nonneg; intros; pose proof (Rle_0_sqr (v a b)); unfold Rsqr in *; lra).
  destruct (Rle_lt_or_eq_dec _ _ HC) as [Cp | C0].
  - pose proof (HP (B / C)) as H.
    replace (A - 2 * (B / C) * B + B / C * (B / C) * C) with (A - B * B / C) in H by (field; lra).
    assert (B * B / C <= A) by lra.
    assert (B * B <= A * C).
    { apply (Rmult_le_reg_r (/ C)); [apply Rinv_0_lt_compat; lra |].
      replace (B * B * / C) with (B * B / C) by (unfold Rdiv; ring).
      replace (A * C * / C) with A by (field; lra). lra. }
    lra.
  - rewrite <- C0. rewrite Rmult_0_r.
    destruct (Req_dec B 0) as [B0 | Bn]; [rewrite B0; lra |].
    exfalso. pose proof (HP ((A + 1) / (2 * B))) as H. rewrite <- C0 in H.
    replace (A - 2 * ((A + 1) / (2 * B)) * B + (A + 1) / (2 * B) * ((A + 1) / (2 * B)) * 0) with (-1) in H by (field; lra).
    lra.
Qed.

(* the second-moment tilts s_i(Theta) = <e_i, Theta e_i>, the Frobenius norm, |e_i|^2 *)
Definition th_s (Th : nat -> nat -> R) (i : nat) : R := th_dsum d d (fun a b => e i a * Th a b * e i b).
Definition th_fro (Th : nat -> nat -> R) : R := th_dsum d d (fun a b => Th a b * Th a b).
Definition th_nsq (i : nat) : R := sum_f_R0 (fun a => e i a * e i a) d.

Lemma th_dsum_ext (f g : nat -> nat -> R) :
  (forall a b, f a b = g a b) -> th_dsum d d f = th_dsum d d g.
Proof. intro H. unfold th_dsum. apply mej_sum_ext. intros a _. apply mej_sum_ext. intros b _. apply H. Qed.

Lemma th_dsum_prod (f g : nat -> R) : th_dsum d d (fun a b => f a * g b) = sum_f_R0 f d * sum_f_R0 g d.
Proof.
  unfold th_dsum. rewrite (mej_sum_ext _ (fun a => f a * sum_f_R0 g d)) by (intros; apply mej_sum_scal).
  rewrite (mej_sum_ext _ (fun a => sum_f_R0 g d * f a)) by (intros; ring). rewrite mej_sum_scal. ring.
Qed.

(* the change of each tilt is bounded by |e_i|^2 times the Frobenius norm of the change *)
Lemma th_s_change (Th Th' : nat -> nat -> R) (i : nat) :
  (th_s Th' i - th_s Th i) * (th_s Th' i - th_s Th i) <= th_nsq i * th_nsq i * th_fro (fun a b => Th' a b - Th a b).
Proof.
  assert (E : th_s Th' i - th_s Th i = th_dsum d d (fun a b => (e i a * e i b) * (Th' a b - Th a b))).
  { unfold th_s. rewrite <- (Rplus_0_r (th_dsum d d (fun a b => e i a * Th' a b * e i b))).
    replace (th_dsum d d (fun a b => e i a * Th' a b * e i b) + 0 - th_dsum d d (fun a b => e i a * Th a b * e i b))
      with (th_dsum d d (fun a b => e i a * Th' a b * e i b) + (-1) * th_dsum d d (fun a b => e i a * Th a b * e i b)) by ring.
    rewrite <- th_dsum_lin. apply th_dsum_ext. intros; ring. }
  rewrite E.
  pose proof (th_cs d d (fun a b => e i a * e i b) (fun a b => Th' a b - Th a b)) as C. cbv beta in C.
  replace (th_dsum d d (fun a b => e i a * e i b * (e i a * e i b))) with (th_nsq i * th_nsq i) in C.
  - exact C.
  - unfold th_nsq. rewrite <- th_dsum_prod. apply th_dsum_ext. intros; ring.
Qed.

Variable R4 : R.
Hypothesis HR : forall i, (i <= n)%nat -> th_nsq i * th_nsq i <= R4.
Hypothesis HR0 : 0 <= R4.

Lemma th_fro_nonneg (Th : nat -> nat -> R) : 0 <= th_fro Th.
Proof. unfold th_fro. apply th_dsum_nonneg. intros. pose proof (Rle_0_sqr (Th a b)). unfold Rsqr in *. lra. Qed.

(* the sharp smoothness bound in Theta: constant R_e^4 / 2, the paper's *)
Theorem th_upper (Th Th' : nat -> nat -> R) (q q' : nat -> R) :
  rso_eq n d e (th_s Th') q' ->
  rso_lnZ n d e (th_s Th') q' <= rso_lnZ n d e (th_s Th) q + rso_tilt n d e (th_s Th) (th_s Th') q
                                 + R4 * th_fro (fun a b => Th' a b - Th a b) / 2.
Proof.
  intro Hq'.
  set (beta := R4 * th_fro (fun a b => Th' a b - Th a b)).
  assert (Hb0 : 0 <= beta) by (unfold beta; apply Rmult_le_pos; [exact HR0 | apply th_fro_nonneg]).
  set (r := sqrt beta).
  assert (Hr0 : 0 <= r) by apply sqrt_pos.
  assert (Hrr : r * r = beta) by (apply sqrt_sqrt; exact Hb0).
  assert (Hrange : forall i, (i <= n)%nat -> - r <= th_s Th' i - th_s Th i <= r).
  { intros i Hi. pose proof (th_s_change Th Th' i) as Hc. pose proof (HR i Hi) as Hn.
    assert (Hf := th_fro_nonneg (fun a b => Th' a b - Th a b)).
    assert (th_nsq i * th_nsq i * th_fro (fun a b => Th' a b - Th a b) <= beta) by (unfold beta; apply Rmult_le_compat_r; lra).
    set (x := th_s Th' i - th_s Th i) in *.
    split; nra. }
  pose proof (rso_upper_sharp (th_s Th) q (th_s Th') q' (- r) r Hq' Hrange) as H.
  replace ((r - - r) * (r - - r) / 8) with (beta / 2) in H by (rewrite <- Hrr; field).
  lra.
Qed.

(* the threshold: with 2 mu > R_e^4 the regularized objective -L + mu |Theta|_F^2 has at most one
   global minimizer.  Midpoint convexity, no Hessian: the tilts are linear so their first-order
   terms cancel, and the parallelogram identity gives the curvature mu/2 against R_e^4/4 *)
Variable qs : (nat -> nat -> R) -> nat -> R.
Hypothesis Hqs : forall Th, rso_eq n d e (th_s Th) (qs Th).
Variable mu : R.

Definition th_f (Th : nat -> nat -> R) : R := - rso_lnZ n d e (th_s Th) (qs Th) + mu * th_fro Th.

Lemma th_dsum_scal (c : R) (f : nat -> nat -> R) : th_dsum d d (fun a b => c * f a b) = c * th_dsum d d f.
Proof.
  unfold th_dsum. rewrite (mej_sum_ext _ (fun a => c * sum_f_R0 (fun b => f a b) d)) by (intros; apply mej_sum_scal).
  apply mej_sum_scal.
Qed.

Lemma th_dsum_add (f g : nat -> nat -> R) : th_dsum d d (fun a b => f a b + g a b) = th_dsum d d f + th_dsum d d g.
Proof.
  rewrite (th_dsum_ext _ (fun a b => f a b + 1 * g a b)) by (intros; ring). rewrite th_dsum_lin. ring.
Qed.

Lemma th_s_mid (Th1 Th2 : nat -> nat -> R) (i : nat) :
  th_s (fun a b => (Th1 a b + Th2 a b) / 2) i = (th_s Th1 i + th_s Th2 i) / 2.
Proof.
  unfold th_s.
  rewrite (th_dsum_ext _ (fun a b => / 2 * (e i a * Th1 a b * e i b) + / 2 * (e i a * Th2 a b * e i b))) by (intros; field).
  rewrite th_dsum_add, !th_dsum_scal. field.
Qed.

Lemma th_fro_half_diff (Th1 Th2 : nat -> nat -> R) :
  th_fro (fun a b => Th1 a b - (Th1 a b + Th2 a b) / 2) = th_fro (fun a b => Th1 a b - Th2 a b) / 4.
Proof.
  unfold th_fro.
  rewrite (th_dsum_ext _ (fun a b => / 4 * ((Th1 a b - Th2 a b) * (Th1 a b - Th2 a b)))) by (intros; field).
  rewrite th_dsum_scal. field.
Qed.

Lemma th_parallelogram (Th1 Th2 : nat -> nat -> R) :
  th_fro Th1 + th_fro Th2 = 2 * th_fro (fun a b => (Th1 a b + Th2 a b) / 2) + th_fro (fun a b => Th1 a b - Th2 a b) / 2.
Proof.
  unfold th_fro. rewrite <- th_dsum_add.
  rewrite (th_dsum_ext _ (fun a b => 2 * ((Th1 a b + Th2 a b) / 2 * ((Th1 a b + Th2 a b) / 2))
                                   + / 2 * ((Th1 a b - Th2 a b) * (Th1 a b - Th2 a b)))) by (intros; field).
  rewrite th_dsum_add, !th_dsum_scal. field.
Qed.

Theorem proposicion23_vi_unique_minimizer (Th1 Th2 : nat -> nat -> R) :
  R4 < 2 * mu ->
  (forall Th, th_f Th1 <= th_f Th) -> (forall Th, th_f Th2 <= th_f Th) ->
  th_fro (fun a b => Th1 a b - Th2 a b) = 0.
Proof.
  intros Hmu H1 H2.
  set (Thm := fun a b => (Th1 a b + Th2 a b) / 2).
  set (D := th_fro (fun a b => Th1 a b - Th2 a b)).
  assert (HD0 : 0 <= D) by apply th_fro_nonneg.
  pose proof (th_upper Thm Th1 (qs Thm) (qs Th1) (Hqs Th1)) as U1.
  pose proof (th_upper Thm Th2 (qs Thm) (qs Th2) (Hqs Th2)) as U2.
  assert (F1 : th_fro (fun a b => Th1 a b - Thm a b) = D / 4) by (unfold Thm, D; apply th_fro_half_diff).
  assert (F2 : th_fro (fun a b => Th2 a b - Thm a b) = D / 4).
  { transitivity (th_fro (fun a b => Th2 a b - (Th2 a b + Th1 a b) / 2)).
    - unfold th_fro. apply th_dsum_ext. intros a b. unfold Thm. field.
    - rewrite th_fro_half_diff. unfold D. f_equal. unfold th_fro. apply th_dsum_ext. intros; ring. }
  rewrite F1 in U1. rewrite F2 in U2.
  assert (Ht : rso_tilt n d e (th_s Thm) (th_s Th1) (qs Thm) + rso_tilt n d e (th_s Thm) (th_s Th2) (qs Thm) = 0).
  { unfold rso_tilt.
    transitivity (sum_f_R0 (fun i => fel_w n d (th_s Thm) e (qs Thm) i * (th_s Th1 i - th_s Thm i)
                            + 1 * (fel_w n d (th_s Thm) e (qs Thm) i * (th_s Th2 i - th_s Thm i))) n).
    - rewrite th_ss_lin. ring.
    - rewrite (mej_sum_ext _ (fun _ => 0 * 0)).
      + rewrite mej_sum_scal. ring.
      + intros i _. unfold Thm. rewrite th_s_mid. field. }
  pose proof (th_parallelogram Th1 Th2) as P. fold Thm D in P.
  pose proof (H1 Thm) as M1. pose proof (H2 Thm) as M2. unfold th_f in M1, M2.
  assert (Hlin : (2 * mu - R4) * D <= 0).
  { assert (mu * th_fro Th1 + mu * th_fro Th2 = mu * (2 * th_fro Thm) + mu * (D / 2)) by (rewrite <- Rmult_plus_distr_l, P; ring).
    lra. }
  assert (Hpos : 0 < 2 * mu - R4) by lra.
  assert (D <= 0) by (apply (Rmult_le_reg_l (2 * mu - R4)); [exact Hpos | lra]).
  lra.
Qed.

(* ---------- existence: minimizing sequences are Cauchy (choice + completeness of R) ---------- *)

Definition th_zero : nat -> nat -> R := fun _ _ => 0.
Definition th_L (Th : nat -> nat -> R) : R := rso_lnZ n d e (th_s Th) (qs Th).

(* the midpoint gap, the inequality inside the uniqueness proof *)
Lemma th_midpoint_gap (Th1 Th2 : nat -> nat -> R) :
  (2 * mu - R4) / 4 * th_fro (fun a b => Th1 a b - Th2 a b)
  <= th_f Th1 + th_f Th2 - 2 * th_f (fun a b => (Th1 a b + Th2 a b) / 2).
Proof.
  set (Thm := fun a b => (Th1 a b + Th2 a b) / 2).
  set (D := th_fro (fun a b => Th1 a b - Th2 a b)).
  pose proof (th_upper Thm Th1 (qs Thm) (qs Th1) (Hqs Th1)) as U1.
  pose proof (th_upper Thm Th2 (qs Thm) (qs Th2) (Hqs Th2)) as U2.
  assert (F1 : th_fro (fun a b => Th1 a b - Thm a b) = D / 4) by (unfold Thm, D; apply th_fro_half_diff).
  assert (F2 : th_fro (fun a b => Th2 a b - Thm a b) = D / 4).
  { transitivity (th_fro (fun a b => Th2 a b - (Th2 a b + Th1 a b) / 2)).
    - unfold th_fro. apply th_dsum_ext. intros a b. unfold Thm. field.
    - rewrite th_fro_half_diff. unfold D. f_equal. unfold th_fro. apply th_dsum_ext. intros; ring. }
  rewrite F1 in U1. rewrite F2 in U2.
  assert (Ht : rso_tilt n d e (th_s Thm) (th_s Th1) (qs Thm) + rso_tilt n d e (th_s Thm) (th_s Th2) (qs Thm) = 0).
  { unfold rso_tilt.
    transitivity (sum_f_R0 (fun i => fel_w n d (th_s Thm) e (qs Thm) i * (th_s Th1 i - th_s Thm i)
                            + 1 * (fel_w n d (th_s Thm) e (qs Thm) i * (th_s Th2 i - th_s Thm i))) n).
    - rewrite th_ss_lin. ring.
    - rewrite (mej_sum_ext _ (fun _ => 0 * 0)).
      + rewrite mej_sum_scal. ring.
      + intros i _. unfold Thm. rewrite th_s_mid. field. }
  pose proof (th_parallelogram Th1 Th2) as P. fold Thm D in P.
  unfold th_f. fold Thm.
  assert (mu * th_fro Th1 + mu * th_fro Th2 = mu * (2 * th_fro Thm) + mu * (D / 2)) by (rewrite <- Rmult_plus_distr_l, P; ring).
  lra.
Qed.

(* |tilt| <= r when every tilt moves by at most r *)
Lemma th_tilt_abs (s s' q : nat -> R) (r : R) :
  (forall i, (i <= n)%nat -> - r <= s' i - s i <= r) -> Rabs (rso_tilt n d e s s' q) <= r.
Proof.
  intro H. unfold rso_tilt. apply Rabs_le. split.
  - replace (- r) with (sum_f_R0 (fun i => fel_w n d s e q i * (- r)) n).
    + apply sum_Rle. intros i Hi. apply Rmult_le_compat_l; [left; apply fel_w_pos | apply H; exact Hi].
    + rewrite (mej_sum_ext _ (fun i => (- r) * fel_w n d s e q i)) by (intros; ring). rewrite mej_sum_scal, fel_w_sum. ring.
  - replace r with (sum_f_R0 (fun i => fel_w n d s e q i * r) n).
    + apply sum_Rle. intros i Hi. apply Rmult_le_compat_l; [left; apply fel_w_pos | apply H; exact Hi].
    + rewrite (mej_sum_ext _ (fun i => r * fel_w n d s e q i)) by (intros; ring). rewrite mej_sum_scal, fel_w_sum. ring.
Qed.

(* the tilts move by at most sqrt(R4 |dTheta|^2) *)
Lemma th_tilt_range (Th Th' : nat -> nat -> R) :
  forall i, (i <= n)%nat ->
    - sqrt (R4 * th_fro (fun a b => Th' a b - Th a b)) <= th_s Th' i - th_s Th i
      <= sqrt (R4 * th_fro (fun a b => Th' a b - Th a b)).
Proof.
  intros i Hi. set (beta := R4 * th_fro (fun a b => Th' a b - Th a b)).
  assert (Hb0 : 0 <= beta) by (unfold beta; apply Rmult_le_pos; [exact HR0 | apply th_fro_nonneg]).
  pose proof (sqrt_pos beta) as Hr0. pose proof (sqrt_sqrt beta Hb0) as Hrr.
  pose proof (th_s_change Th Th' i) as Hc. pose proof (HR i Hi) as Hn.
  assert (Hf := th_fro_nonneg (fun a b => Th' a b - Th a b)).
  assert (th_nsq i * th_nsq i * th_fro (fun a b => Th' a b - Th a b) <= beta) by (unfold beta; apply Rmult_le_compat_r; lra).
  set (x := th_s Th' i - th_s Th i) in *. set (r := sqrt beta) in *. split; nra.
Qed.

Hypothesis Hmu : R4 < 2 * mu.
Definition th_c : R := mu - R4 / 2.
Lemma th_c_pos : 0 < th_c.
Proof. unfold th_c. lra. Qed.

(* coercivity: f(Theta) >= K0 + (c/2) |Theta|^2 *)
Definition th_K0 : R := - th_L th_zero - R4 / (2 * th_c).

Lemma th_coercive (Th : nat -> nat -> R) : th_K0 + th_c / 2 * th_fro Th <= th_f Th.
Proof.
  pose proof th_c_pos as Hc.
  pose proof (th_upper th_zero Th (qs th_zero) (qs Th) (Hqs Th)) as U.
  assert (Fz : th_fro (fun a b => Th a b - th_zero a b) = th_fro Th) by (unfold th_fro, th_zero; apply th_dsum_ext; intros; ring).
  rewrite Fz in U.
  set (F := th_fro Th) in *. assert (HF : 0 <= F) by apply th_fro_nonneg.
  set (r := sqrt (R4 * F)).
  assert (Hr0 : 0 <= r) by apply sqrt_pos.
  assert (Hrr : r * r = R4 * F) by (apply sqrt_sqrt; apply Rmult_le_pos; lra).
  pose proof (th_tilt_abs (th_s th_zero) (th_s Th) (qs th_zero) r) as Ta.
  assert (Hrange : forall i, (i <= n)%nat -> - r <= th_s Th i - th_s th_zero i <= r).
  { intros i Hi. pose proof (th_tilt_range th_zero Th i Hi) as Hx. rewrite Fz in Hx. exact Hx. }
  specialize (Ta Hrange). pose proof (Rle_abs (rso_tilt n d e (th_s th_zero) (th_s Th) (qs th_zero))) as Ta2.
  (* AM-GM: r <= R4/(2c) + c F / 2 *)
  assert (Ham : r <= R4 / (2 * th_c) + th_c * F / 2).
  { destruct (Rle_lt_or_eq_dec 0 R4 HR0) as [HRp | HR4].
    - assert (Hsq : 0 <= (R4 - th_c * r) * (R4 - th_c * r)) by (pose proof (Rle_0_sqr (R4 - th_c * r)); unfold Rsqr in *; lra).
      assert (E : R4 / (2 * th_c) + th_c * F / 2 - r = (R4 - th_c * r) * (R4 - th_c * r) / (2 * th_c * R4)).
      { replace F with (r * r / R4) by (field_simplify_eq; [lra | lra]). field. split; lra. }
      assert (0 <= (R4 - th_c * r) * (R4 - th_c * r) / (2 * th_c * R4)).
      { unfold Rdiv. apply Rmult_le_pos; [exact Hsq | left; apply Rinv_0_lt_compat; nra]. }
      lra.
    - rewrite <- HR4 in Hrr. assert (Hr : r = 0) by nra. rewrite Hr, <- HR4.
      assert (0 <= th_c * F) by (apply Rmult_le_pos; lra).
      replace (0 / (2 * th_c)) with 0 by (field; lra). lra. }
  unfold th_f, th_K0, th_L. fold F.
  unfold th_c in *. lra.
Qed.

(* the infimum of f, by completeness of R *)
Lemma th_inf : exists m, (forall Th, m <= th_f Th) /\ (forall eps, 0 < eps -> exists Th, th_f Th < m + eps).
Proof.
  pose proof th_c_pos as Hc.
  set (E := fun y => exists Th, y = - th_f Th).
  assert (HB : bound E).
  { exists (- th_K0). intros y [Th ->]. pose proof (th_coercive Th). pose proof (th_fro_nonneg Th).
    assert (0 <= th_c / 2 * th_fro Th) by (apply Rmult_le_pos; lra). lra. }
  assert (HE : exists y, E y) by (exists (- th_f th_zero); exists th_zero; reflexivity).
  destruct (completeness E HB HE) as [M [Hub Hlub]].
  exists (- M). split.
  - intro Th. assert (E (- th_f Th)) by (exists Th; reflexivity). specialize (Hub _ H). lra.
  - intros eps He. destruct (classic (exists Th, th_f Th < - M + eps)) as [Hx | Hn]; [exact Hx | exfalso].
    assert (Hup : is_upper_bound E (M - eps)).
    { intros y [Th ->]. destruct (Rlt_le_dec (th_f Th) (- M + eps)) as [Hl | Hg].
      - exfalso. apply Hn. exists Th. exact Hl.
      - lra. }
    specialize (Hlub _ Hup). lra.
Qed.

Lemma th_sum_nonneg (f : nat -> R) (m : nat) : (forall i, (i <= m)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f m.
Proof.
  intro H. induction m as [| m IH]; simpl; [apply H; lia |].
  assert (0 <= sum_f_R0 f m) by (apply IH; intros; apply H; lia). assert (0 <= f (S m)) by (apply H; lia). lra.
Qed.

Lemma th_term_le (f : nat -> R) (k m : nat) : (forall i, (i <= m)%nat -> 0 <= f i) -> (k <= m)%nat -> f k <= sum_f_R0 f m.
Proof.
  intros H Hk. induction m as [| m IH].
  - assert (k = 0)%nat by lia. subst. simpl. lra.
  - simpl. destruct (Nat.eq_dec k (S m)) as [-> | Hne].
    + assert (0 <= sum_f_R0 f m) by (apply th_sum_nonneg; intros; apply H; lia). lra.
    + assert (f k <= sum_f_R0 f m) by (apply IH; [intros; apply H; lia | lia]). assert (0 <= f (S m)) by (apply H; lia). lra.
Qed.

(* limits of finite sums *)
Lemma th_cv_sum (h : nat -> nat -> R) (l : nat -> R) (N : nat) :
  (forall i, (i <= N)%nat -> Un_cv (fun k => h k i) (l i)) -> Un_cv (fun k => sum_f_R0 (h k) N) (sum_f_R0 l N).
Proof.
  intro H. induction N as [| N IH]; simpl.
  - apply H. lia.
  - apply (CV_plus (fun k => sum_f_R0 (h k) N) (fun k => h k (S N))); [apply IH; intros; apply H; lia | apply H; lia].
Qed.

Lemma th_cv_dsum (g : nat -> nat -> nat -> R) (l : nat -> nat -> R) :
  (forall a b, (a <= d)%nat -> (b <= d)%nat -> Un_cv (fun k => g k a b) (l a b)) ->
  Un_cv (fun k => th_dsum d d (g k)) (th_dsum d d l).
Proof.
  intro H. unfold th_dsum.
  apply (th_cv_sum (fun k a => sum_f_R0 (fun b => g k a b) d) (fun a => sum_f_R0 (fun b => l a b) d) d).
  intros a Ha. apply (th_cv_sum (fun k b => g k a b) (l a) d). intros b Hb. apply H; assumption.
Qed.

Lemma th_cv_const (c : R) : Un_cv (fun _ => c) c.
Proof. intros eps He. exists 0%nat. intros k _. unfold R_dist. rewrite Rminus_diag_eq, Rabs_R0 by reflexivity. exact He. Qed.

(* squeeze: x_k^2 <= y_k -> 0 gives x_k -> 0 *)
Lemma th_cv_sq_zero (x y : nat -> R) : (forall k, x k * x k <= y k) -> Un_cv y 0 -> Un_cv x 0.
Proof.
  intros Hxy Hy eps He.
  destruct (Hy (eps * eps) ltac:(nra)) as [N HN]. exists N. intros k Hk.
  specialize (HN k Hk). unfold R_dist in *. rewrite Rminus_0_r in *.
  pose proof (Hxy k) as H1. pose proof (Rle_abs (y k)) as H2.
  destruct (Rlt_le_dec (Rabs (x k)) eps) as [Hl | Hg]; [exact Hl | exfalso].
  assert (Rabs (x k) * Rabs (x k) = x k * x k) by (rewrite <- Rabs_mult; apply Rabs_pos_eq; pose proof (Rle_0_sqr (x k)); unfold Rsqr in *; lra).
  assert (eps * eps <= Rabs (x k) * Rabs (x k)) by (apply Rmult_le_compat; lra).
  lra.
Qed.

Lemma th_dsum_zero : th_dsum d d (fun _ _ => 0) = 0.
Proof. rewrite (th_dsum_ext _ (fun a b => 0 * 0)) by (intros; ring). rewrite th_dsum_scal. ring. Qed.

(* EXISTENCE: with 2 mu > R_e^4 the regularized objective attains its infimum *)
Theorem proposicion23_vi_minimizer_exists : exists Ths, forall Th, th_f Ths <= th_f Th.
Proof.
  destruct th_inf as [m [Hm Heps]].
  assert (Hseq : forall k : nat, exists Th, th_f Th < m + / (INR k + 1)).
  { intro k. apply Heps. apply Rinv_0_lt_compat. pose proof (pos_INR k). lra. }
  destruct (choice (fun (k : nat) (Th : nat -> nat -> R) => th_f Th < m + / (INR k + 1)) Hseq) as [sq Hsq].
  set (c4 := (2 * mu - R4) / 4). assert (Hc4 : 0 < c4) by (unfold c4; lra).
  (* the minimizing sequence is Cauchy in Frobenius norm *)
  assert (Hcau : forall k j, c4 * th_fro (fun a b => sq k a b - sq j a b) <= / (INR k + 1) + / (INR j + 1)).
  { intros k j. pose proof (th_midpoint_gap (sq k) (sq j)) as G. pose proof (Hm (fun a b => (sq k a b + sq j a b) / 2)) as M.
    pose proof (Hsq k). pose proof (Hsq j). fold c4 in G. lra. }
  (* entries of the truncated sequence are Cauchy in R *)
  set (U := fun (a b : nat) (k : nat) => if andb (Nat.leb a d) (Nat.leb b d) then sq k a b else 0).
  assert (HC : forall a b, Cauchy_crit (U a b)).
  { intros a b eps He. unfold U. destruct (andb (Nat.leb a d) (Nat.leb b d)) eqn:Hab.
    - apply andb_prop in Hab. destruct Hab as [Ha Hb]. apply Nat.leb_le in Ha. apply Nat.leb_le in Hb.
      destruct (archimed_cor1 (c4 * (eps * eps) / 2)) as [N [HN HN0]].
      { unfold Rdiv. apply Rmult_lt_0_compat; [apply Rmult_lt_0_compat; nra | lra]. }
      exists N. intros k j Hk Hj. unfold R_dist.
      assert (HNp : 0 < INR N) by (apply lt_0_INR; exact HN0).
      assert (Hkb : / (INR k + 1) <= / INR N).
      { apply Rinv_le_contravar; [exact HNp |]. pose proof (le_INR N k Hk). lra. }
      assert (Hjb : / (INR j + 1) <= / INR N).
      { apply Rinv_le_contravar; [exact HNp |]. pose proof (le_INR N j Hj). lra. }
      pose proof (Hcau k j) as Hkj.
      assert (Hent : (sq k a b - sq j a b) * (sq k a b - sq j a b) <= th_fro (fun a b => sq k a b - sq j a b)).
      { unfold th_fro, th_dsum.
        apply Rle_trans with (sum_f_R0 (fun b0 => (sq k a b0 - sq j a b0) * (sq k a b0 - sq j a b0)) d).
        - apply (th_term_le (fun b0 => (sq k a b0 - sq j a b0) * (sq k a b0 - sq j a b0)) b d); [| exact Hb].
          intros; pose proof (Rle_0_sqr (sq k a i - sq j a i)); unfold Rsqr in *; lra.
        - apply (th_term_le (fun a0 => sum_f_R0 (fun b0 => (sq k a0 b0 - sq j a0 b0) * (sq k a0 b0 - sq j a0 b0)) d) a d); [| exact Ha].
          intros; apply th_sum_nonneg; intros; pose proof (Rle_0_sqr (sq k i i0 - sq j i i0)); unfold Rsqr in *; lra. }
      assert (Hsm : (sq k a b - sq j a b) * (sq k a b - sq j a b) < eps * eps).
      { assert (c4 * ((sq k a b - sq j a b) * (sq k a b - sq j a b)) < c4 * (eps * eps)).
        { assert (c4 * ((sq k a b - sq j a b) * (sq k a b - sq j a b)) <= c4 * th_fro (fun a b => sq k a b - sq j a b))
            by (apply Rmult_le_compat_l; lra).
          lra. }
        apply (Rmult_lt_reg_l c4); assumption. }
      destruct (Rlt_le_dec (Rabs (sq k a b - sq j a b)) eps) as [Hl | Hg]; [exact Hl | exfalso].
      assert (Rabs (sq k a b - sq j a b) * Rabs (sq k a b - sq j a b) = (sq k a b - sq j a b) * (sq k a b - sq j a b))
        by (rewrite <- Rabs_mult; apply Rabs_pos_eq; pose proof (Rle_0_sqr (sq k a b - sq j a b)); unfold Rsqr in *; lra).
      assert (eps * eps <= Rabs (sq k a b - sq j a b) * Rabs (sq k a b - sq j a b)) by (apply Rmult_le_compat; lra).
      lra.
    - exists 0%nat. intros k j _ _. unfold R_dist. rewrite Rminus_diag_eq, Rabs_R0 by reflexivity. exact He. }
  set (Ths := fun a b => proj1_sig (R_complete (U a b) (HC a b))).
  assert (Hcv : forall a b, (a <= d)%nat -> (b <= d)%nat -> Un_cv (fun k => sq k a b) (Ths a b)).
  { intros a b Ha Hb. pose proof (proj2_sig (R_complete (U a b) (HC a b))) as P. fold (Ths a b) in P.
    unfold U in P. apply Nat.leb_le in Ha. apply Nat.leb_le in Hb. rewrite Ha, Hb in P. exact P. }
  exists Ths.
  (* the pieces converge *)
  assert (Hd : Un_cv (fun k => th_fro (fun a b => Ths a b - sq k a b)) 0).
  { rewrite <- th_dsum_zero. unfold th_fro.
    apply (th_cv_dsum (fun k a b => (Ths a b - sq k a b) * (Ths a b - sq k a b)) (fun _ _ => 0)).
    intros a b Ha Hb. replace 0 with (0 * 0) by ring.
    assert (Hz : Un_cv (fun k => Ths a b - sq k a b) 0).
    { intros eps He. destruct (Hcv a b Ha Hb eps He) as [N HN]. exists N. intros k Hk. specialize (HN k Hk).
      unfold R_dist in *. replace (Ths a b - sq k a b - 0) with (- (sq k a b - Ths a b)) by ring. rewrite Rabs_Ropp. exact HN. }
    exact (CV_mult _ _ 0 0 Hz Hz). }
  assert (Hfro : Un_cv (fun k => th_fro (sq k)) (th_fro Ths)).
  { unfold th_fro. apply (th_cv_dsum (fun k a b => sq k a b * sq k a b) (fun a b => Ths a b * Ths a b)).
    intros a b Ha Hb. exact (CV_mult _ _ _ _ (Hcv a b Ha Hb) (Hcv a b Ha Hb)). }
  set (tl := fun k => rso_tilt n d e (th_s (sq k)) (th_s Ths) (qs (sq k))).
  assert (Htl : Un_cv tl 0).
  { apply (th_cv_sq_zero tl (fun k => R4 * th_fro (fun a b => Ths a b - sq k a b))).
    - intro k. set (r := sqrt (R4 * th_fro (fun a b => Ths a b - sq k a b))).
      assert (Hb0 : 0 <= R4 * th_fro (fun a b => Ths a b - sq k a b)) by (apply Rmult_le_pos; [exact HR0 | apply th_fro_nonneg]).
      pose proof (sqrt_sqrt _ Hb0) as Hrr. pose proof (sqrt_pos (R4 * th_fro (fun a b => Ths a b - sq k a b))) as Hr0.
      pose proof (th_tilt_abs (th_s (sq k)) (th_s Ths) (qs (sq k)) r (th_tilt_range (sq k) Ths)) as Ta. fold r in Hrr, Hr0.
      unfold tl. set (t := rso_tilt n d e (th_s (sq k)) (th_s Ths) (qs (sq k))) in *.
      replace (t * t) with (Rabs t * Rabs t) by (rewrite <- Rabs_mult; apply Rabs_pos_eq; pose proof (Rle_0_sqr t); unfold Rsqr in *; lra).
      rewrite <- Hrr. apply Rmult_le_compat; [apply Rabs_pos | apply Rabs_pos | exact Ta | exact Ta].
    - replace 0 with (R4 * 0) by ring. exact (CV_mult (fun _ => R4) _ R4 0 (th_cv_const R4) Hd). }
  assert (Hf : Un_cv (fun k => th_f (sq k)) m).
  { intros eps He. destruct (archimed_cor1 eps He) as [N [HN HN0]]. exists N. intros k Hk.
    assert (HNp : 0 < INR N) by (apply lt_0_INR; exact HN0).
    assert (Hkb : / (INR k + 1) <= / INR N) by (apply Rinv_le_contravar; [exact HNp | pose proof (le_INR N k Hk); lra]).
    pose proof (Hsq k). pose proof (Hm (sq k)). unfold R_dist. rewrite Rabs_pos_eq by lra. lra. }
  assert (Hle : forall k, th_f Ths <= th_f (sq k) - tl k + mu * (th_fro Ths - th_fro (sq k))).
  { intro k. pose proof (rso_subgradient n d e (th_s (sq k)) (qs (sq k)) (th_s Ths) (qs Ths) (Hqs (sq k))) as Sg.
    unfold th_f, tl. lra. }
  assert (Hrhs : Un_cv (fun k => th_f (sq k) - tl k + mu * (th_fro Ths - th_fro (sq k))) (m - 0 + mu * (th_fro Ths - th_fro Ths))).
  { apply CV_plus; [apply CV_minus; [exact Hf | exact Htl] |].
    apply (CV_mult (fun _ => mu) (fun k => th_fro Ths - th_fro (sq k)) mu (th_fro Ths - th_fro Ths) (th_cv_const mu)).
    apply CV_minus; [apply th_cv_const | exact Hfro]. }
  assert (Hlim : th_f Ths <= m - 0 + mu * (th_fro Ths - th_fro Ths)).
  { eapply Rle_cv_lim; [exact Hle | apply th_cv_const | exact Hrhs]. }
  intro Th. pose proof (Hm Th). lra.
Qed.

(* the minimizer is the self-consistent covariance: 2 mu Theta*_ab = sum_i w*_i e_ia e_ib *)
Definition th_ind (j k : nat) : R := if Nat.eq_dec k j then 1 else 0.

Lemma th_sum_ind (f : nat -> R) (j m : nat) : (j <= m)%nat -> sum_f_R0 (fun k => f k * th_ind j k) m = f j.
Proof.
  intro Hj. induction m as [| m IH].
  - assert (j = 0)%nat by lia. subst. simpl. unfold th_ind. destruct (Nat.eq_dec 0 0); [ring | contradiction].
  - simpl. destruct (Nat.eq_dec j (S m)) as [-> | Hne].
    + rewrite (mej_sum_ext _ (fun _ => 0 * 0)).
      * rewrite mej_sum_scal. unfold th_ind. destruct (Nat.eq_dec (S m) (S m)); [ring | contradiction].
      * intros k Hk. unfold th_ind. destruct (Nat.eq_dec k (S m)); [lia | ring].
    + rewrite IH by lia. unfold th_ind. destruct (Nat.eq_dec (S m) j); [lia | ring].
Qed.

Lemma th_dsum_ind (g : nat -> nat -> R) (a b : nat) : (a <= d)%nat -> (b <= d)%nat ->
  th_dsum d d (fun a' b' => g a' b' * (th_ind a a' * th_ind b b')) = g a b.
Proof.
  intros Ha Hb. unfold th_dsum.
  rewrite (mej_sum_ext _ (fun a' => g a' b * th_ind a a')).
  - exact (th_sum_ind (fun a0 => g a0 b) a d Ha).
  - intros a' _. rewrite (mej_sum_ext _ (fun b' => (g a' b' * th_ind a a') * th_ind b b')) by (intros; ring).
    rewrite (th_sum_ind (fun b' => g a' b' * th_ind a a') b d Hb). ring.
Qed.

Theorem proposicion23_vi_self_consistent (Ths : nat -> nat -> R) :
  (forall Th, th_f Ths <= th_f Th) -> forall a b, (a <= d)%nat -> (b <= d)%nat ->
  2 * mu * Ths a b = sum_f_R0 (fun i => fel_w n d (th_s Ths) e (qs Ths) i * (e i a * e i b)) n.
Proof.
  intros Hmin a b Ha Hb.
  set (S := sum_f_R0 (fun i => fel_w n d (th_s Ths) e (qs Ths) i * (e i a * e i b)) n).
  set (C := 2 * mu * Ths a b - S).
  assert (Hmu0 : 0 < mu) by lra.
  set (Et := fun t (a' b' : nat) => Ths a' b' + t * (th_ind a a' * th_ind b b')).
  assert (Hs : forall t i, th_s (Et t) i - th_s Ths i = t * (e i a * e i b)).
  { intros t i. unfold th_s, Et.
    rewrite (th_dsum_ext _ (fun a' b' => e i a' * Ths a' b' * e i b' + t * ((e i a' * e i b') * (th_ind a a' * th_ind b b'))))
      by (intros; ring).
    rewrite th_dsum_lin, (th_dsum_ind (fun a' b' => e i a' * e i b') a b Ha Hb). ring. }
  assert (Hfro : forall t, th_fro (Et t) = th_fro Ths + 2 * t * Ths a b + t * t).
  { intro t. unfold th_fro, Et.
    rewrite (th_dsum_ext _ (fun a' b' => Ths a' b' * Ths a' b'
               + (2 * t) * (Ths a' b' * (th_ind a a' * th_ind b b'))
               + (t * t) * ((fun _ _ => 1) a' b' * (th_ind a a' * th_ind b b')))).
    - rewrite th_dsum_lin, th_dsum_lin, (th_dsum_ind Ths a b Ha Hb), (th_dsum_ind (fun _ _ => 1) a b Ha Hb). ring.
    - intros a' b'. unfold th_ind. destruct (Nat.eq_dec a' a), (Nat.eq_dec b' b); ring. }
  assert (Hq : forall t, 0 <= t * C + mu * (t * t)).
  { intro t. pose proof (Hmin (Et t)) as M.
    pose proof (rso_subgradient n d e (th_s Ths) (qs Ths) (th_s (Et t)) (qs (Et t)) (Hqs Ths)) as Sg.
    assert (Ht : rso_tilt n d e (th_s Ths) (th_s (Et t)) (qs Ths) = t * S).
    { unfold rso_tilt, S. rewrite (mej_sum_ext _ (fun i => t * (fel_w n d (th_s Ths) e (qs Ths) i * (e i a * e i b)))).
      - apply mej_sum_scal.
      - intros i _. rewrite Hs. ring. }
    rewrite Ht in Sg. unfold th_f in M. rewrite Hfro in M. unfold C. lra. }
  pose proof (Hq (- C / (2 * mu))) as H.
  replace (- C / (2 * mu) * C + mu * (- C / (2 * mu) * (- C / (2 * mu)))) with (- (C * C) / (4 * mu)) in H by (field; lra).
  assert (HC : C * C <= 0).
  { assert (0 <= - (C * C) / (4 * mu)) by exact H.
    apply (Rmult_le_reg_r (/ (4 * mu))); [apply Rinv_0_lt_compat; lra |]. rewrite Rmult_0_l. unfold Rdiv in H. lra. }
  assert (C = 0) by (pose proof (Rle_0_sqr C); unfold Rsqr in *; nra).
  unfold C in *. lra.
Qed.

End Threshold.
