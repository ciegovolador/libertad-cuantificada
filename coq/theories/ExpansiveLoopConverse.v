(**********************************************************************)
(* ExpansiveLoopConverse.v                                            *)
(*                                                                    *)
(* PROPOSICION 24(iii), EXACTLY AND IN EVERY DIMENSION (2026-10-24).  *)
(*                                                                    *)
(* Linear value channel V_k = W_v C_k, query W_q p, loop W_qv = W_q W_v. *)
(* If the loop expands along some u, mu := <u, W_qv u> > 0, there is a  *)
(* configuration of keys that fills the space whose equilibrium is    *)
(* linearly unstable for EVERY step eta > 0.                          *)
(*                                                                    *)
(* The keys are +-u and +-g_j, g_j = e_j - (a_j/|a|^2) a, a = W_qv u    *)
(* (the axes projected off a; some may be 0, always at d = 1, and a   *)
(* repeated zero region is legitimate), 2(d+1) regions. Their second *)
(* moment is Sigma_C = (u u^T + I - a a^T/|a|^2)/(d+1), so              *)
(* W_qv Sigma_C a = (mu/(d+1)) a: an EXACT eigenvector, no limit.     *)
(*                                                                    *)
(*  cvKey_centered       : the keys sum to zero, so with the linear   *)
(*      channel the origin is an equilibrium (Definition 2: at p = 0 *)
(*      the partition does not see the keys and b(0) = mean of V).    *)
(*  cv_moment_positive   : Sigma_C is positive definite; the keys     *)
(*      fill the space.                                               *)
(*  cv_Mop_y, cvY_nonzero: y = W_v u is nonzero and the derivative of *)
(*      the real map sends it to (1 + (eta/T) mu/(d+1)) y.            *)
(*  expansive_loop_has_unstable_configuration : all of it, on the    *)
(*      REAL map p -> p + eta b(p) of                                 *)
(*      FluctuationDissipationGeneralDirection.v, via the bridge of   *)
(*      ExplicitRepellerRadius.v.                                     *)
(*                                                                    *)
(*  cv_no_supporting_halfspace : no closed half-space through 0      *)
(*      holds all the keys: 0 in int conv{C_k}, the paper's           *)
(*      admissibility, in the form of FastEquilibriumNeedsOriginInHull *)
(* Coq.Reals, finite sums; no Admitted.                               *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.ExplicitRepellerRadius.
Open Scope R_scope.

Lemma rsum_shift (f : nat -> R) (m : nat) :
  sum_f_R0 f (S m) = f 0%nat + sum_f_R0 (fun j => f (S j)) m.
Proof.
  induction m as [|m IH].
  - simpl. ring.
  - rewrite tech5, IH, tech5. ring.
Qed.

Section Converse.
Variable n : nat.                      (* coordinates 0..n, d = n+1 *)
Variables Wq Wv : nat -> nat -> R.     (* query and value readings *)
Variable u : nat -> R.                 (* a direction where the loop expands *)
Variables T eta : R.
Hypothesis T_pos : 0 < T.
Hypothesis eta_pos : 0 < eta.

(* the loop W_qv = W_q W_v applied to u, and how much it expands along u *)
Definition cvA : nat -> R := fdg_mv n Wq (fdg_mv n Wv u).
Definition cvS : R := rnsq n cvA.
Definition cvMu : R := rdot n u cvA.
Hypothesis mu_pos : 0 < cvMu.

Lemma cvS_pos : 0 < cvS.
Proof.
  pose proof (rnsq_nonneg n cvA) as H. unfold cvS.
  destruct (Rle_lt_or_eq_dec 0 (rnsq n cvA) H) as [Hp | H0]; [exact Hp |].
  exfalso. pose proof (rnsq_zero_dot_zero n u cvA (eq_sym H0)) as Hd.
  unfold cvMu in mu_pos. lra.
Qed.

Lemma cvS_neq : cvS <> 0.
Proof. apply Rgt_not_eq. exact cvS_pos. Qed.

Lemma INR_SSn_neq : INR (S (S n)) <> 0.
Proof. apply Rgt_not_eq. apply lt_0_INR. lia. Qed.

(* g_j = e_j - (a_j / |a|^2) a : the coordinate axes projected off a *)
Definition cvG (j i : nat) : R := kron j i - cvA j * cvA i / cvS.
Definition cvF (p : nat) : nat -> R := match p with O => u | S j => cvG j end.
(* the keys: +F_p and -F_p, p = 0..n+1, so 2(n+2) regions, indices 0..2(n+1)+1 *)
Definition cvKey (k i : nat) : R := csign k * cvF (Nat.div2 k) i.
(* the linear value channel of Definition 1: V_k = W_v C_k *)
Definition cvVal (k i : nat) : R := fdg_mv n Wv (cvKey k) i.
Definition cvDel (k i : nat) : R := cvVal k i - cvKey k i.
Definition cvR : nat := (2 * S n + 1)%nat.

Lemma cvKey_even (p i : nat) : cvKey (2 * p) i = cvF p i.
Proof. unfold cvKey. rewrite csign_even, Nat.div2_double. ring. Qed.

Lemma cvKey_odd (p i : nat) : cvKey (2 * p + 1) i = - cvF p i.
Proof.
  unfold cvKey. rewrite csign_odd.
  replace (2 * p + 1)%nat with (S (2 * p)) by lia.
  rewrite Nat.div2_succ_double. ring.
Qed.

Theorem cvKey_centered (i : nat) : sum_f_R0 (fun k => cvKey k i) cvR = 0.
Proof.
  unfold cvR. rewrite rsum_pairs. apply sum_f_R0_all_zero. intros p Hp.
  rewrite cvKey_even, cvKey_odd. ring.
Qed.

Lemma cvVal_centered (i : nat) : sum_f_R0 (fun k => cvVal k i) cvR = 0.
Proof.
  unfold cvVal, fdg_mv.
  rewrite (rsum_swap (fun k l => Wv i l * cvKey k l) cvR n).
  apply sum_f_R0_all_zero. intros l Hl.
  rewrite fdg_sum_f_R0_scal, cvKey_centered. ring.
Qed.

Lemma cvVrad (k i : nat) : Vrad cvKey cvDel k i = cvVal k i.
Proof. unfold Vrad, cvDel. ring. Qed.

Lemma cv_centered_V : forall i, (i <= n)%nat -> sum_f_R0 (fun k => Vrad cvKey cvDel k i) cvR = 0.
Proof.
  intros i Hi. rewrite <- (cvVal_centered i).
  apply fdg_sum_f_R0_ext. intros k Hk. apply cvVrad.
Qed.

(* the second moment of the keys, applied to z *)
Definition cvSig (z : nat -> R) (i : nat) : R :=
  / Nr cvR * sum_f_R0 (fun k => cvKey k i * rdot n (cvKey k) z) cvR.

Lemma rdot_cvKey_odd (p : nat) (z : nat -> R) :
  rdot n (cvKey (2 * p + 1)) z = - rdot n (cvF p) z.
Proof.
  unfold rdot. rewrite <- (Rmult_1_l (sum_f_R0 (fun i => cvF p i * z i) n)).
  rewrite Ropp_mult_distr_l, <- fdg_sum_f_R0_scal.
  apply fdg_sum_f_R0_ext. intros i Hi. rewrite cvKey_odd. ring.
Qed.

Lemma rdot_cvKey_even (p : nat) (z : nat -> R) :
  rdot n (cvKey (2 * p)) z = rdot n (cvF p) z.
Proof. unfold rdot. apply fdg_sum_f_R0_ext. intros i Hi. rewrite cvKey_even. reflexivity. Qed.

Lemma cvKey_moment (z : nat -> R) (i : nat) :
  sum_f_R0 (fun k => cvKey k i * rdot n (cvKey k) z) cvR
  = 2 * (u i * rdot n u z + sum_f_R0 (fun j => cvG j i * rdot n (cvG j) z) n).
Proof.
  unfold cvR. rewrite rsum_pairs.
  transitivity (sum_f_R0 (fun p => 2 * (cvF p i * rdot n (cvF p) z)) (S n)).
  - apply fdg_sum_f_R0_ext. intros p Hp.
    rewrite cvKey_even, cvKey_odd, rdot_cvKey_even, rdot_cvKey_odd. ring.
  - rewrite fdg_sum_f_R0_scal, rsum_shift. simpl cvF. reflexivity.
Qed.

Lemma rdot_cvG (j : nat) (z : nat -> R) : (j <= n)%nat ->
  rdot n (cvG j) z = z j - cvA j * rdot n cvA z / cvS.
Proof.
  intro Hj. unfold rdot, cvG.
  transitivity (sum_f_R0 (fun l => kron j l * z l) n
                - cvA j / cvS * sum_f_R0 (fun l => cvA l * z l) n).
  - rewrite <- fdg_sum_f_R0_scal, <- fdg_sum_f_R0_minus.
    apply fdg_sum_f_R0_ext. intros l Hl. unfold Rdiv. ring.
  - rewrite (kron_sum z n j Hj). unfold Rdiv. ring.
Qed.

Lemma kron_col (x : nat -> R) (i : nat) : (i <= n)%nat ->
  sum_f_R0 (fun j => kron j i * x j) n = x i.
Proof.
  intro Hi. rewrite <- (kron_sum x n i Hi).
  apply fdg_sum_f_R0_ext. intros j Hj. unfold kron. rewrite Nat.eqb_sym. reflexivity.
Qed.

(* sum_j g_j <g_j, z> is the projection of z off a *)
Lemma cvG_projection (z : nat -> R) (i : nat) : (i <= n)%nat ->
  sum_f_R0 (fun j => cvG j i * rdot n (cvG j) z) n
  = z i - cvA i * rdot n cvA z / cvS.
Proof.
  intro Hi.
  set (az := rdot n cvA z).
  transitivity (sum_f_R0 (fun j => kron j i * z j - (az / cvS) * (kron j i * cvA j)
                                   - (cvA i / cvS) * (cvA j * z j)
                                   + (cvA i * az / (cvS * cvS)) * (cvA j * cvA j)) n).
  - apply fdg_sum_f_R0_ext. intros j Hj. rewrite (rdot_cvG j z Hj). fold az. unfold cvG.
    field; repeat split; auto using cvS_neq, INR_SSn_neq.
  - rewrite fdg_sum_f_R0_plus, fdg_sum_f_R0_minus, fdg_sum_f_R0_minus.
    rewrite fdg_sum_f_R0_scal, fdg_sum_f_R0_scal, fdg_sum_f_R0_scal.
    rewrite (kron_col z i Hi), (kron_col cvA i Hi).
    fold (rdot n cvA z). fold az.
    replace (sum_f_R0 (fun j => cvA j * cvA j) n) with cvS by reflexivity.
    field; repeat split; auto using cvS_neq, INR_SSn_neq.
Qed.

Lemma Nr_cvR : Nr cvR = 2 * INR (S (S n)).
Proof. unfold Nr, cvR. replace (S (2 * S n + 1)) with (2 * S (S n))%nat by lia. rewrite mult_INR. simpl. ring. Qed.

Definition cvLam : R := cvMu / INR (S (S n)).

Lemma cvSig_formula (z : nat -> R) (i : nat) : (i <= n)%nat ->
  cvSig z i = / INR (S (S n)) * (u i * rdot n u z + z i - cvA i * rdot n cvA z / cvS).
Proof.
  intro Hi. unfold cvSig. rewrite cvKey_moment, (cvG_projection z i Hi), Nr_cvR.
  field; repeat split; auto using cvS_neq, INR_SSn_neq.
Qed.

(* (a) the key configuration fills the space: its second moment is positive definite *)
Theorem cv_moment_positive (z : nat -> R) : 0 < rnsq n z -> 0 < rdot n z (cvSig z).
Proof.
  intro Hz.
  set (uz := rdot n u z). set (az := rdot n cvA z).
  assert (HN : 0 < INR (S (S n))) by (apply lt_0_INR; lia).
  assert (E : rdot n z (cvSig z) = / INR (S (S n)) * (uz * uz + rnsq n z - az * az / cvS)).
  { unfold rdot at 1.
    transitivity (sum_f_R0 (fun i => / INR (S (S n)) * (uz * (u i * z i) + z i * z i
                                       - (az / cvS) * (cvA i * z i))) n).
    - apply fdg_sum_f_R0_ext. intros i Hi. rewrite (cvSig_formula z i Hi). fold uz az.
      field; repeat split; auto using cvS_neq, INR_SSn_neq.
    - rewrite fdg_sum_f_R0_scal, fdg_sum_f_R0_minus, fdg_sum_f_R0_plus, fdg_sum_f_R0_scal, fdg_sum_f_R0_scal.
      change (sum_f_R0 (fun i => u i * z i) n) with uz.
      change (sum_f_R0 (fun i => cvA i * z i) n) with az.
      change (sum_f_R0 (fun i => z i * z i) n) with (rnsq n z).
      field; repeat split; auto using cvS_neq, INR_SSn_neq. }
  rewrite E.
  apply Rmult_lt_0_compat; [apply Rinv_0_lt_compat; lra |].
  pose proof cvS_pos as Hs.
  pose proof (rcauchy_schwarz n cvA z) as Hcs. fold az in Hcs.
  (* the CS gap, as the norm of w = s z - (a.z) a *)
  set (w := fun i => cvS * z i - az * cvA i).
  assert (Ew : rnsq n w = cvS * (cvS * rnsq n z - az * az)).
  { unfold rnsq, rdot, w.
    transitivity (sum_f_R0 (fun i => cvS * cvS * (z i * z i) - (2 * cvS * az) * (cvA i * z i)
                                     + az * az * (cvA i * cvA i)) n).
    - apply fdg_sum_f_R0_ext. intros i Hi. ring.
    - rewrite fdg_sum_f_R0_plus, fdg_sum_f_R0_minus, fdg_sum_f_R0_scal, fdg_sum_f_R0_scal, fdg_sum_f_R0_scal.
      fold (rdot n cvA z). fold az.
      replace (sum_f_R0 (fun i => z i * z i) n) with (rnsq n z) by reflexivity.
      replace (sum_f_R0 (fun i => cvA i * cvA i) n) with cvS by reflexivity.
      ring. }
  assert (Hgap : 0 <= cvS * rnsq n z - az * az) by (unfold cvS; lra).
  assert (Huu : 0 <= uz * uz) by nra.
  destruct (Rle_lt_or_eq_dec 0 (uz * uz + rnsq n z - az * az / cvS)) as [Hlt | Heq].
  - assert (0 <= uz * uz + rnsq n z - az * az / cvS).
    { assert (rnsq n z - az * az / cvS = (cvS * rnsq n z - az * az) / cvS)
        by (field; repeat split; auto using cvS_neq, INR_SSn_neq).
      assert (0 <= (cvS * rnsq n z - az * az) / cvS)
        by (apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra]).
      lra. }
    exact H.
  - exact Hlt.
  - exfalso.
    assert (Hz2 : rnsq n z - az * az / cvS = (cvS * rnsq n z - az * az) / cvS)
      by (field; repeat split; auto using cvS_neq, INR_SSn_neq).
    assert (Hq : 0 <= (cvS * rnsq n z - az * az) / cvS)
      by (apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra]).
    assert (Huz : uz * uz = 0) by lra.
    assert (Hg0 : (cvS * rnsq n z - az * az) / cvS = 0) by lra.
    assert (Hg : cvS * rnsq n z - az * az = 0).
    { assert (cvS * rnsq n z - az * az = cvS * ((cvS * rnsq n z - az * az) / cvS))
        by (field; repeat split; auto using cvS_neq, INR_SSn_neq).
      rewrite H, Hg0. ring. }
    assert (Hw0 : rnsq n w = 0) by (rewrite Ew, Hg; ring).
    assert (Hwi : forall i, (i <= n)%nat -> w i = 0).
    { intros i Hi.
      pose proof (rsum_nonneg_zero (fun i => w i * w i) n
                   (fun i _ => Rle_0_sqr (w i)) Hw0 i Hi) as H0.
      cbv beta in H0. nra. }
    assert (Huz0 : uz = 0) by nra.
    (* s (u.z) = (a.z) mu *)
    assert (Hsu : cvS * uz = az * cvMu).
    { change uz with (rdot n u z). unfold cvMu, rdot.
      rewrite <- fdg_sum_f_R0_scal, <- fdg_sum_f_R0_scal.
      apply fdg_sum_f_R0_ext. intros i Hi.
      pose proof (Hwi i Hi) as H0. unfold w in H0.
      assert (E1 : cvS * z i = az * cvA i) by lra.
      replace (cvS * (u i * z i)) with (u i * (cvS * z i)) by ring.
      rewrite E1. ring. }
    rewrite Huz0 in Hsu.
    assert (Haz : az = 0) by (destruct (Rmult_integral az cvMu) as [H0|H0]; [lra | exact H0 | lra]).
    assert (Hzi : forall i, (i <= n)%nat -> z i = 0).
    { intros i Hi. pose proof (Hwi i Hi) as H0. unfold w in H0. rewrite Haz in H0.
      destruct (Rmult_integral cvS (z i)) as [H1|H1]; [lra | lra | exact H1]. }
    assert (rnsq n z = 0).
    { unfold rnsq, rdot. apply sum_f_R0_all_zero. intros i Hi. rewrite (Hzi i Hi). ring. }
    lra.
Qed.

(* (b) admissible in Proposicion 24's sense: no closed half-space through the origin holds all
   the keys, which for a finite set is 0 in int conv{C_k} (the form the project's hull
   certificate, FastEquilibriumNeedsOriginInHull.v, uses) *)
Theorem cv_no_supporting_halfspace (z : nat -> R) :
  0 < rnsq n z -> ~ (forall k, (k <= cvR)%nat -> 0 <= rdot n (cvKey k) z).
Proof.
  intros Hz Hall.
  assert (HF : forall p, (p <= S n)%nat -> rdot n (cvF p) z = 0).
  { intros p Hp.
    assert (H1 : 0 <= rdot n (cvKey (2 * p)) z) by (apply Hall; unfold cvR; lia).
    assert (H2 : 0 <= rdot n (cvKey (2 * p + 1)) z) by (apply Hall; unfold cvR; lia).
    rewrite rdot_cvKey_even in H1. rewrite rdot_cvKey_odd in H2. lra. }
  assert (Hu : rdot n u z = 0) by exact (HF 0%nat ltac:(lia)).
  assert (Hg : forall j, (j <= n)%nat -> rdot n (cvG j) z = 0)
    by (intros j Hj; exact (HF (S j) ltac:(lia))).
  assert (Hsig : forall i, cvSig z i = 0).
  { intro i. unfold cvSig. rewrite cvKey_moment, Hu.
    rewrite (sum_f_R0_all_zero (fun j => cvG j i * rdot n (cvG j) z) n);
      [ring | intros j Hj; rewrite (Hg j Hj); ring]. }
  pose proof (cv_moment_positive z Hz) as Hpos.
  assert (rdot n z (cvSig z) = 0).
  { unfold rdot. apply sum_f_R0_all_zero. intros i Hi. rewrite Hsig. ring. }
  lra.
Qed.

(* the direction that grows: y = W_v u *)
Definition cvY : nat -> R := fdg_mv n Wv u.

Lemma cvSig_at_a (l : nat) : (l <= n)%nat -> cvSig cvA l = cvLam * u l.
Proof.
  intro Hl. rewrite (cvSig_formula cvA l Hl).
  fold cvMu. replace (rdot n cvA cvA) with cvS by reflexivity.
  unfold cvLam. field; repeat split; auto using cvS_neq, INR_SSn_neq.
Qed.

Lemma cv_Mop_y (i : nat) : (i <= n)%nat ->
  Mop n cvR cvKey cvDel (Qw n Wq) cvY i = cvLam * cvY i.
Proof.
  intro Hi. unfold Mop.
  assert (EQ : Qw n Wq cvY = cvA) by reflexivity. rewrite EQ.
  transitivity (sum_f_R0 (fun l => Wv i l * cvSig cvA l) n).
  - unfold cvSig.
    transitivity (/ Nr cvR * sum_f_R0 (fun l => Wv i l * sum_f_R0
                    (fun k => cvKey k l * rdot n (cvKey k) cvA) cvR) n).
    + f_equal.
      transitivity (sum_f_R0 (fun k => sum_f_R0 (fun l => Wv i l * (cvKey k l * rdot n (cvKey k) cvA)) n) cvR).
      * apply fdg_sum_f_R0_ext. intros k Hk. rewrite cvVrad. unfold cvVal, fdg_mv.
        rewrite Rmult_comm, <- fdg_sum_f_R0_scal. apply fdg_sum_f_R0_ext. intros l Hl. ring.
      * rewrite (rsum_swap (fun k l => Wv i l * (cvKey k l * rdot n (cvKey k) cvA)) cvR n).
        apply fdg_sum_f_R0_ext. intros l Hl. rewrite fdg_sum_f_R0_scal. reflexivity.
    + rewrite <- fdg_sum_f_R0_scal. apply fdg_sum_f_R0_ext. intros l Hl. ring.
  - transitivity (sum_f_R0 (fun l => cvLam * (Wv i l * u l)) n).
    + apply fdg_sum_f_R0_ext. intros l Hl. rewrite (cvSig_at_a l Hl). ring.
    + rewrite fdg_sum_f_R0_scal. reflexivity.
Qed.

Lemma cvY_nonzero : 0 < rnsq n cvY.
Proof.
  pose proof (rnsq_nonneg n cvY) as H.
  destruct (Rle_lt_or_eq_dec 0 (rnsq n cvY) H) as [Hp | H0]; [exact Hp |].
  exfalso.
  assert (Hyi : forall l, (l <= n)%nat -> cvY l = 0).
  { intros l Hl.
    pose proof (rsum_nonneg_zero (fun i => cvY i * cvY i) n
                 (fun i _ => Rle_0_sqr (cvY i)) (eq_sym H0) l Hl) as H1.
    cbv beta in H1. nra. }
  assert (cvS = 0).
  { unfold cvS, rnsq, rdot. apply sum_f_R0_all_zero. intros i Hi.
    assert (cvA i = 0).
    { unfold cvA. fold cvY. unfold fdg_mv. apply sum_f_R0_all_zero. intros l Hl.
      rewrite (Hyi l Hl). ring. }
    rewrite H1. ring. }
  pose proof cvS_pos. lra.
Qed.

(* Proposicion 24(iii), exactly and in every dimension: if the loop W_qv = W_q W_v expands along
   some u (u . W_qv u > 0), the centered keys +-u, +-g_j (they fill the space) with the linear
   value channel V_k = W_v C_k have the origin as an exact equilibrium of the REAL map, and
   y = W_v u is an eigenvector of its derivative with eigenvalue 1 + (eta/T) mu/(d+1) > 1,
   for EVERY step eta > 0. No limit, no spectral theorem. *)
Theorem expansive_loop_has_unstable_configuration :
  (forall i, sum_f_R0 (fun k => cvKey k i) cvR = 0) /\
  (forall z, 0 < rnsq n z -> 0 < rdot n z (cvSig z)) /\
  (forall z, 0 < rnsq n z -> ~ (forall k, (k <= cvR)%nat -> 0 <= rdot n (cvKey k) z)) /\
  (forall k i, Vrad cvKey cvDel k i = fdg_mv n Wv (cvKey k) i) /\
  (forall i, (i <= n)%nat -> field n cvR cvKey cvDel Wq T origin i = 0) /\
  (forall x k, (k <= n)%nat ->
     derivable_pt_lim (fun t => alongu origin x t k + eta * field n cvR cvKey cvDel Wq T (alongu origin x t) k) 0
       (DF n cvR cvKey cvDel (Qw n Wq) T eta x k)) /\
  0 < rnsq n cvY /\
  (forall i, (i <= n)%nat -> DF n cvR cvKey cvDel (Qw n Wq) T eta cvY i = (1 + eta / T * cvLam) * cvY i) /\
  1 < 1 + eta / T * cvLam.
Proof.
  split; [exact cvKey_centered |].
  split; [exact cv_moment_positive |].
  split; [exact cv_no_supporting_halfspace |].
  split; [intros k i; rewrite cvVrad; reflexivity |].
  split; [exact (origin_is_fixed_point n cvR cvKey cvDel Wq T cv_centered_V) |].
  split; [exact (DF_is_the_derivative n cvR cvKey cvDel Wq T eta T_pos cv_centered_V) |].
  split; [exact cvY_nonzero |].
  split.
  - intros i Hi. unfold DF. rewrite (cv_Mop_y i Hi). ring.
  - assert (Hl : 0 < cvLam).
    { unfold cvLam. apply Rdiv_lt_0_compat; [exact mu_pos | apply lt_0_INR; lia]. }
    assert (Hh : 0 < eta / T) by (apply Rdiv_lt_0_compat; assumption).
    assert (0 < eta / T * cvLam) by (apply Rmult_lt_0_compat; assumption).
    lra.
Qed.

End Converse.
