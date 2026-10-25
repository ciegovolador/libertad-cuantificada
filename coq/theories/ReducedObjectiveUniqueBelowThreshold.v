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
(* Not here: EXISTENCE of the minimizer, which needs a compactness    *)
(* argument (coercivity in R^((d+1)^2)).                              *)
(*                                                                    *)
(* Nothing admitted, no axioms of its own.                            *)
(**********************************************************************)

Require Import Reals Lra Lia FunctionalExtensionality.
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

End Threshold.
