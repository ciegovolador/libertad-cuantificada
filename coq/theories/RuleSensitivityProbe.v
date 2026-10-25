(**********************************************************************)
(* RuleSensitivityProbe.v  (2026-10-25)                               *)
(*                                                                    *)
(* Why the rule game must be probed, and how: Observacion 6 and       *)
(* Proposicion 5(a), the at-rest half of the measurement principle   *)
(* (proposicion5_a_not_identifiable_at_rest), plus                   *)
(* Proposicion 10, the perturbation principle of Observacion 2 one    *)
(* floor up: (v, u, gamma) become (theta, xstar, D_theta xstar).      *)
(*                                                                    *)
(* Observacion 6.  observacion6_same_at_theta0: the perturbed fast    *)
(* map F~ = F + K (theta - theta0) gives the same observation at      *)
(* theta0 for every K.  observacion6_sensitivity_is_free: if the      *)
(* sensitivity S of F~ solves (I - D_xF) S = D_thetaF + K (the        *)
(* linearized fixed-point equation of Lema 2) and I - D_xF has a left *)
(* inverse, the choice K = (I - D_xF) M - D_thetaF forces S = M, for  *)
(* every M.  observacion6_A_not_identifiable: with G <> 0 and at      *)
(* least two rule coordinates, one frozen-rule observation is         *)
(* compatible with A = 0 and with A <> 0.  Lema 2 itself (the         *)
(* implicit function theorem) is not here.                            *)
(*                                                                    *)
(* Proposicion 10.  Under Lema 2 (x* in C^1, the statement's own      *)
(* hypothesis): p10_mean_value, the difference quotient of axis l     *)
(* is a derivative at an intermediate point; p10_matrix, the whole    *)
(* measured matrix converges with one common probe size;              *)
(* proposicion10_two_level_test, A^ and S_J^ = H + sym(G D^) converge *)
(* to A and S_J entry by entry.                                       *)
(*                                                                    *)
(* Nothing admitted, no axioms of its own.                            *)
(**********************************************************************)

Require Import Reals Lra Lia FunctionalExtensionality.
Require Import Libertad.BivectorLagrange.
Require Import Libertad.AggregateWedgeNormObservacion12.
Require Import Libertad.Proposicion16GramSelfDominance.
Require Import Libertad.AutomatonBridgeSampledChain.
Open Scope R_scope.

(* ---------- Observacion 6: A is not identifiable with the rules frozen ---------- *)

Section Observacion6.

(* state indices 0..n, rule indices 0..m *)
Variables (n m : nat).
Variables (D B G : nat -> nat -> R).
(* I - D_xF has a left inverse L: the fast layer is a contraction *)
Variable L : nat -> nat -> R.
Hypothesis Hinv : forall i k, (i <= n)%nat -> (k <= n)%nat ->
  sum_f_R0 (fun j => L i j * (delta j k - D j k)) n = delta i k.

(* ((I - D) S)_{il} *)
Definition rs_ImD (S : nat -> nat -> R) (j l : nat) : R :=
  sum_f_R0 (fun k => (delta j k - D j k) * S k l) n.

Lemma rs_left_inverse (T : nat -> nat -> R) (i l : nat) : (i <= n)%nat ->
  sum_f_R0 (fun j => L i j * rs_ImD T j l) n = T i l.
Proof.
  intro Hi. unfold rs_ImD.
  rewrite (sum_eq _ (fun j => sum_f_R0 (fun k => L i j * ((delta j k - D j k) * T k l)) n))
    by (intros j _; symmetry; apply cab_sum_scal).
  pose proof (cab_sum_swap (fun j k => L i j * ((delta j k - D j k) * T k l)) n n) as Hs. cbv beta in Hs.
  rewrite Hs.
  rewrite (sum_eq _ (fun k => delta i k * T k l)).
  - apply (p16_sum_delta (fun k => T k l) i n Hi).
  - intros k Hk.
    rewrite (sum_eq _ (fun j => T k l * (L i j * (delta j k - D j k)))) by (intros; ring).
    rewrite cab_sum_scal, (Hinv i k Hi Hk). ring.
Qed.

(* the perturbed fast map F~(x; theta) = F(x; theta) + K (theta - theta0) *)
Definition rs_Ftilde (F : nat -> (nat -> R) -> (nat -> R) -> R) (K : nat -> nat -> R)
  (theta0 : nat -> R) (i : nat) (x theta : nat -> R) : R :=
  F i x theta + sum_f_R0 (fun l => K i l * (theta l - theta0 l)) m.

(* every observation at theta0 (fast layer, fixed point, any measurement) is the same for every K *)
Lemma observacion6_same_at_theta0 F K theta0 i x : rs_Ftilde F K theta0 i x theta0 = F i x theta0.
Proof.
  unfold rs_Ftilde. rewrite (sum_eq _ (fun _ => 0)) by (intros; ring). rewrite cab_sum_zero. ring.
Qed.

(* the sensitivity of F~ solves (I - D) S = B + K (Lema 2's linearized fixed-point equation);
   for every target M the choice K = (I - D) M - B makes M the only solution *)
Definition rs_K (M : nat -> nat -> R) (i l : nat) : R := rs_ImD M i l - B i l.

Theorem observacion6_sensitivity_is_free (M S : nat -> nat -> R) :
  (forall i l, (i <= n)%nat -> (l <= m)%nat -> rs_ImD S i l = B i l + rs_K M i l) ->
  forall i l, (i <= n)%nat -> (l <= m)%nat -> S i l = M i l.
Proof.
  intros HS i l Hi Hl.
  rewrite <- (rs_left_inverse S i l Hi), <- (rs_left_inverse M i l Hi).
  apply sum_eq. intros j Hj. rewrite (HS j l Hj Hl). unfold rs_K. ring.
Qed.

(* Sigma = G S (rule x rule), A = (Sigma - Sigma^T)/2 *)
Definition rs_Sigma (S : nat -> nat -> R) (a b : nat) : R := sum_f_R0 (fun k => G a k * S k b) n.
Definition rs_A (S : nat -> nat -> R) (a b : nat) : R := (rs_Sigma S a b - rs_Sigma S b a) / 2.

(* the single-entry sensitivity E_{jb} *)
Definition rs_E (j b : nat) (k c : nat) : R := delta j k * delta b c.

(* with G <> 0 and two or more rule coordinates, one frozen-rule observation is compatible
   both with A = 0 and with A <> 0 *)
Theorem observacion6_A_not_identifiable (a j : nat) :
  (1 <= m)%nat -> (a <= m)%nat -> (j <= n)%nat -> G a j <> 0 ->
  exists K1 K2 b, (b <= m)%nat /\
    (forall S, (forall i l, (i <= n)%nat -> (l <= m)%nat -> rs_ImD S i l = B i l + K1 i l) ->
       forall p q, (p <= m)%nat -> (q <= m)%nat -> rs_A S p q = 0) /\
    (forall S, (forall i l, (i <= n)%nat -> (l <= m)%nat -> rs_ImD S i l = B i l + K2 i l) ->
       rs_A S a b <> 0).
Proof.
  intros Hm Ha Hj HG.
  set (b := if Nat.eq_dec a 0 then 1%nat else 0%nat).
  assert (Hb : (b <= m)%nat) by (unfold b; destruct (Nat.eq_dec a 0); lia).
  assert (Hab : a <> b) by (unfold b; destruct (Nat.eq_dec a 0); lia).
  exists (rs_K (fun _ _ => 0)), (rs_K (rs_E j b)), b. split; [exact Hb | split].
  - intros S HS p q Hp Hq.
    assert (Hz : forall k c, (k <= n)%nat -> (c <= m)%nat -> S k c = 0).
    { intros k c Hk Hc. exact (observacion6_sensitivity_is_free (fun _ _ => 0) S HS k c Hk Hc). }
    unfold rs_A, rs_Sigma.
    rewrite (sum_eq (fun k => G p k * S k q) (fun _ => 0)) by (intros k Hk; rewrite (Hz k q Hk Hq); ring).
    rewrite (sum_eq (fun k => G q k * S k p) (fun _ => 0)) by (intros k Hk; rewrite (Hz k p Hk Hp); ring).
    rewrite cab_sum_zero. lra.
  - intros S HS.
    assert (HE : forall k c, (k <= n)%nat -> (c <= m)%nat -> S k c = rs_E j b k c).
    { intros k c Hk Hc. exact (observacion6_sensitivity_is_free (rs_E j b) S HS k c Hk Hc). }
    assert (H1 : rs_Sigma S a b = G a j).
    { unfold rs_Sigma.
      rewrite (sum_eq (fun k => G a k * S k b) (fun k => delta j k * G a k)).
      - apply (p16_sum_delta (G a) j n Hj).
      - intros k Hk. rewrite (HE k b Hk Hb). unfold rs_E. rewrite delta_diag. ring. }
    assert (H2 : rs_Sigma S b a = 0).
    { unfold rs_Sigma.
      rewrite (sum_eq (fun k => G b k * S k a) (fun _ => 0)) by
        (intros k Hk; rewrite (HE k a Hk Ha); unfold rs_E; rewrite (delta_offdiag b a Hab); ring).
      apply cab_sum_zero. }
    unfold rs_A. rewrite H1, H2. intro H. apply HG. lra.
Qed.

End Observacion6.

(* ---------- Proposicion 5(a): no identifiability at rest, vector form ---------- *)

(* at a fixed effort v0, u~(v) := u(v0) + G (v - v0) gives the same observation u(v0) for every
   matrix G, and its Jacobian along each axis is exactly G: the level says nothing about the slope *)
Definition rs_utilde (n : nat) (u0 : nat -> R) (G : nat -> nat -> R) (v0 : nat -> R) (i : nat) (v : nat -> R) : R :=
  u0 i + sum_f_R0 (fun l => G i l * (v l - v0 l)) n.

Theorem proposicion5_a_not_identifiable_at_rest (n : nat) (u0 : nat -> R) (G : nat -> nat -> R) (v0 : nat -> R) :
  (forall i, rs_utilde n u0 G v0 i v0 = u0 i) /\
  (forall i l, (l <= n)%nat ->
     derivable_pt_lim (fun s => rs_utilde n u0 G v0 i (fun j => v0 j + s * delta l j)) 0 (G i l)).
Proof.
  split.
  - intro i. unfold rs_utilde. rewrite (sum_eq _ (fun _ => 0)) by (intros; ring). rewrite cab_sum_zero. ring.
  - intros i l Hl. unfold rs_utilde.
    replace (fun s => u0 i + sum_f_R0 (fun l0 => G i l0 * (v0 l0 + s * delta l l0 - v0 l0)) n)
      with (fun s => u0 i + G i l * s).
    + pose proof (derivable_pt_lim_plus (fun _ => u0 i) (fun s => G i l * s) 0 0 (G i l)
                    (derivable_pt_lim_const _ 0)
                    (ltac:(pose proof (derivable_pt_lim_scal (fun s => s) (G i l) 0 1 (derivable_pt_lim_id 0)) as H;
                           unfold mult_real_fct in H; replace (G i l * 1) with (G i l) in H by ring; exact H))) as H.
      unfold plus_fct in H. replace (0 + G i l) with (G i l) in H by ring. exact H.
    + apply functional_extensionality. intro s.
      rewrite (sum_eq _ (fun l0 => delta l l0 * (G i l0 * s))) by (intros; ring).
      rewrite (p16_sum_delta (fun l0 => G i l0 * s) l n Hl). reflexivity.
Qed.

(* ---------- Proposicion 10: the two-level test, axis by axis ---------- *)

(* a finite family of limits has a common delta *)
Lemma rs_common_delta (P : nat -> R -> Prop) (N : nat) :
  (forall k, (k <= N)%nat -> exists d, 0 < d /\ forall h, 0 < h < d -> P k h) ->
  exists d, 0 < d /\ forall h, 0 < h < d -> forall k, (k <= N)%nat -> P k h.
Proof.
  induction N as [| N IH]; intro H.
  - destruct (H 0%nat (le_n 0)) as [d [Hd HP]]. exists d. split; [exact Hd |].
    intros h Hh k Hk. assert (k = 0)%nat by lia. subst. apply HP, Hh.
  - destruct IH as [d1 [Hd1 HP1]]; [intros k Hk; apply H; lia |].
    destruct (H (S N) (le_n _)) as [d2 [Hd2 HP2]].
    exists (Rmin d1 d2). split; [apply Rmin_pos; assumption |].
    intros h [Hh0 Hh] k Hk.
    assert (h < d1) by (apply Rlt_le_trans with (Rmin d1 d2); [exact Hh | apply Rmin_l]).
    assert (h < d2) by (apply Rlt_le_trans with (Rmin d1 d2); [exact Hh | apply Rmin_r]).
    destruct (Nat.eq_dec k (S N)) as [-> | Hne]; [apply HP2; lra | apply HP1; [lra | lia]].
Qed.

Section Proposicion10.

Variables (n m : nat) (r : R).
Hypothesis Hr : 0 < r.
(* phi i l s = x*_i(theta0 + s e_l): the re-equilibrated fast state after probing axis l by s;
   psi i l its derivative.  Lema 2(i) (x* in C^1) is the statement's hypothesis. *)
Variables (phi psi : nat -> nat -> R -> R).
Hypothesis Hd : forall i l s, (i <= n)%nat -> (l <= m)%nat -> 0 <= s < r ->
  derivable_pt_lim (phi i l) s (psi i l s).
Hypothesis Hc : forall i l, (i <= n)%nat -> (l <= m)%nat -> continuity_pt (psi i l) 0.

(* the true sensitivity D_theta x* and the measured difference quotient *)
Definition p10_D (i l : nat) : R := psi i l 0.
Definition p10_Dhat (h : R) (i l : nat) : R := (phi i l h - phi i l 0) / h.

(* the mean value theorem, coordinate by coordinate *)
Lemma p10_mean_value (h : R) (i l : nat) : (i <= n)%nat -> (l <= m)%nat -> 0 < h < r ->
  exists xi, 0 < xi < h /\ p10_Dhat h i l = psi i l xi.
Proof.
  intros Hi Hl Hh.
  destruct (MVT_cor2 (phi i l) (psi i l) 0 h (proj1 Hh)) as [xi [Hxi Hin]].
  - intros c Hc0. apply Hd; [exact Hi | exact Hl | lra].
  - exists xi. split; [exact Hin |]. unfold p10_Dhat. rewrite Hxi. field. lra.
Qed.

Lemma p10_entry (i l : nat) : (i <= n)%nat -> (l <= m)%nat ->
  forall eps, 0 < eps -> exists d, 0 < d /\ forall h, 0 < h < d -> Rabs (p10_Dhat h i l - p10_D i l) < eps.
Proof.
  intros Hi Hl eps He.
  destruct (Hc i l Hi Hl eps He) as [alp [Halp Hcont]].
  exists (Rmin alp r). split; [apply Rmin_pos; lra |].
  intros h [Hh0 Hh].
  assert (Hha : h < alp) by (apply Rlt_le_trans with (Rmin alp r); [exact Hh | apply Rmin_l]).
  assert (Hhr : h < r) by (apply Rlt_le_trans with (Rmin alp r); [exact Hh | apply Rmin_r]).
  destruct (p10_mean_value h i l Hi Hl (conj Hh0 Hhr)) as [xi [Hxi E]].
  rewrite E. unfold p10_D.
  apply (Hcont xi). split.
  - unfold D_x, no_cond. split; [exact I | lra].
  - simpl. unfold R_dist. rewrite Rminus_0_r, Rabs_pos_eq; lra.
Qed.

(* the whole matrix, with one common probe size *)
Lemma p10_matrix (eps : R) : 0 < eps ->
  exists d, 0 < d /\ forall h, 0 < h < d -> forall k l, (k <= n)%nat -> (l <= m)%nat ->
    Rabs (p10_Dhat h k l - p10_D k l) < eps.
Proof.
  intro He.
  destruct (rs_common_delta (fun l h => forall k, (k <= n)%nat -> Rabs (p10_Dhat h k l - p10_D k l) < eps) m)
    as [d [Hd0 HP]].
  - intros l Hl.
    apply (rs_common_delta (fun k h => Rabs (p10_Dhat h k l - p10_D k l) < eps) n).
    intros k Hk. apply p10_entry; assumption.
  - exists d. split; [exact Hd0 |]. intros h Hh k l Hk Hl. apply (HP h Hh l Hl k Hk).
Qed.

(* Sigma^ = G D^, A^ = antisymmetric part, S_J^ = H + symmetric part (H is exact) *)
Variables (G H : nat -> nat -> R).
Definition p10_Sig (M : nat -> nat -> R) (a b : nat) : R := sum_f_R0 (fun k => G a k * M k b) n.
Definition p10_A (M : nat -> nat -> R) (a b : nat) : R := (p10_Sig M a b - p10_Sig M b a) / 2.
Definition p10_SJ (M : nat -> nat -> R) (a b : nat) : R := H a b + (p10_Sig M a b + p10_Sig M b a) / 2.

Lemma p10_Sig_close (h eta : R) (a b : nat) :
  (forall k, (k <= n)%nat -> Rabs (p10_Dhat h k b - p10_D k b) < eta) ->
  Rabs (p10_Sig (p10_Dhat h) a b - p10_Sig p10_D a b) <= sum_f_R0 (fun k => Rabs (G a k)) n * eta.
Proof.
  intro Hk. unfold p10_Sig.
  rewrite <- (minus_sum (fun k => G a k * p10_Dhat h k b) (fun k => G a k * p10_D k b) n).
  apply Rle_trans with (sum_f_R0 (fun k => Rabs (G a k * p10_Dhat h k b - G a k * p10_D k b)) n);
    [apply sum_f_R0_triangle |].
  replace (sum_f_R0 (fun k => Rabs (G a k)) n * eta) with (sum_f_R0 (fun k => Rabs (G a k) * eta) n)
    by (rewrite (sum_eq _ (fun k => eta * Rabs (G a k))) by (intros; ring); rewrite cab_sum_scal; ring).
  apply sum_Rle. intros k Hkn.
  replace (G a k * p10_Dhat h k b - G a k * p10_D k b) with (G a k * (p10_Dhat h k b - p10_D k b)) by ring.
  rewrite Rabs_mult. apply Rmult_le_compat_l; [apply Rabs_pos | left; apply Hk, Hkn].
Qed.

(* Proposicion 10: the measured A^ and S_J^ converge to A and S_J as the probe shrinks *)
Theorem proposicion10_two_level_test (a b : nat) : (a <= m)%nat -> (b <= m)%nat ->
  forall eps, 0 < eps -> exists d, 0 < d /\ forall h, 0 < h < d ->
    Rabs (p10_A (p10_Dhat h) a b - p10_A p10_D a b) < eps /\
    Rabs (p10_SJ (p10_Dhat h) a b - p10_SJ p10_D a b) < eps.
Proof.
  intros Ha Hb eps He.
  set (Ga := sum_f_R0 (fun k => Rabs (G a k)) n). set (Gb := sum_f_R0 (fun k => Rabs (G b k)) n).
  assert (HGa : 0 <= Ga) by (apply cab_sum_nonneg; intros; apply Rabs_pos).
  assert (HGb : 0 <= Gb) by (apply cab_sum_nonneg; intros; apply Rabs_pos).
  set (eta := eps / (Ga + Gb + 1)).
  assert (Heta : 0 < eta) by (unfold eta, Rdiv; apply Rmult_lt_0_compat; [lra | apply Rinv_0_lt_compat; lra]).
  destruct (p10_matrix eta Heta) as [d [Hd0 HM]].
  exists d. split; [exact Hd0 |]. intros h Hh.
  pose proof (p10_Sig_close h eta a b (fun k Hk => HM h Hh k b Hk Hb)) as E1. fold Ga in E1.
  pose proof (p10_Sig_close h eta b a (fun k Hk => HM h Hh k a Hk Ha)) as E2. fold Gb in E2.
  set (u := p10_Sig (p10_Dhat h) a b - p10_Sig p10_D a b) in *.
  set (v := p10_Sig (p10_Dhat h) b a - p10_Sig p10_D b a) in *.
  assert (Hsum : Ga * eta + Gb * eta < eps).
  { unfold eta. replace (Ga * (eps / (Ga + Gb + 1)) + Gb * (eps / (Ga + Gb + 1)))
      with (eps * ((Ga + Gb) / (Ga + Gb + 1))) by (field; lra).
    assert ((Ga + Gb) / (Ga + Gb + 1) < 1).
    { apply (Rmult_lt_reg_r (Ga + Gb + 1)); [lra |]. unfold Rdiv. rewrite Rmult_assoc, Rinv_l by lra. lra. }
    assert (eps * ((Ga + Gb) / (Ga + Gb + 1)) < eps * 1) by (apply Rmult_lt_compat_l; lra). lra. }
  assert (Huv : Rabs u + Rabs v < eps) by lra.
  split.
  - unfold p10_A.
    replace ((p10_Sig (p10_Dhat h) a b - p10_Sig (p10_Dhat h) b a) / 2 - (p10_Sig p10_D a b - p10_Sig p10_D b a) / 2)
      with ((u - v) / 2) by (unfold u, v; field).
    unfold Rdiv. rewrite Rabs_mult, (Rabs_pos_eq (/ 2)) by lra.
    pose proof (Rabs_triang u (- v)) as T. rewrite Rabs_Ropp in T. unfold Rminus. lra.
  - unfold p10_SJ.
    replace (H a b + (p10_Sig (p10_Dhat h) a b + p10_Sig (p10_Dhat h) b a) / 2 -
             (H a b + (p10_Sig p10_D a b + p10_Sig p10_D b a) / 2)) with ((u + v) / 2) by (unfold u, v; field).
    unfold Rdiv. rewrite Rabs_mult, (Rabs_pos_eq (/ 2)) by lra.
    pose proof (Rabs_triang u v) as T. lra.
Qed.

End Proposicion10.
