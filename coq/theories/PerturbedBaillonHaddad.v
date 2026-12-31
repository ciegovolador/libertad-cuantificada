(**********************************************************************)
(* PerturbedBaillonHaddad.v                                           *)
(*                                                                    *)
(* Why the satiated softmax game is cocoercive with beta ~ 1/L even    *)
(* though it is not a gradient flow -- and the bound that turns the    *)
(* measured beta of MonotoneGameClosesH1OnBall.v into a theorem        *)
(* (2026-09-11, night; P1-b of PLAN-FALSABILIDAD §12).                 *)
(*                                                                    *)
(* Baillon-Haddad: the gradient of a convex L-smooth function is       *)
(* (1/L)-cocoercive.  The game's pseudo-gradient has Jacobian          *)
(* M = S + K with S symmetric (mu I <= S <= L I) and K antisymmetric   *)
(* (|K| <= kappa, the cross term's asymmetry, measured ~ 1 %).  This   *)
(* file proves, at the level of the linear map M on R^{n+1}:           *)
(*                                                                    *)
(*     |M d|^2  <=  (sqrt L + kappa / sqrt mu)^2  <M d, d>              *)
(*                                                                    *)
(* (perturbed_baillon_haddad), i.e. cocoercivity constant               *)
(* beta >= 1 / (sqrt L + kappa / sqrt mu)^2, which is 1/L at kappa = 0. *)
(* Stated sqrt-free: L = s^2, mu = m^2.  Ingredients: the Cauchy-      *)
(* Schwarz inequality in the S-semi-inner-product (sform_cauchy_       *)
(* schwarz, from qform S (u - t v) >= 0), which gives |S d|^2 <= L     *)
(* <S d, d> without a spectral theorem (sq_le_L_qform); the standard   *)
(* Cauchy-Schwarz for the cross term; and |K d|^2 <= kappa^2 |d|^2.    *)
(*                                                                    *)
(* Consequence (with monotone_cocoercive_step_contracts): the step    *)
(* threshold eta < 2 beta of the game is at least 2/(sqrt L +          *)
(* kappa/sqrt mu)^2 -- and the eta_0 = 2 beta measured on the        *)
(* satiated game is the kappa -> 0 limit 2/L.  Coq.Reals +            *)
(* BendixsonGeneralDim's vectors.                                     *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Open Scope R_scope.

Section PBH.

Variable n : nat.
Variable S K : nat -> nat -> R.
Hypothesis S_sym : forall i j, S i j = S j i.
Hypothesis K_anti : forall d, dotp n d (mv n K d) = 0.
Variable s m kappa : R.
Hypothesis s_pos : 0 < s.
Hypothesis m_pos : 0 < m.
Hypothesis kappa_nonneg : 0 <= kappa.
(* mu I <= S <= L I with mu = m^2, L = s^2 *)
Hypothesis S_lo : forall d, m * m * nsq n d <= qform n S d.
Hypothesis S_hi : forall d, qform n S d <= s * s * nsq n d.
(* |K d|^2 <= kappa^2 |d|^2 *)
Hypothesis K_bound : forall d, nsq n (mv n K d) <= kappa * kappa * nsq n d.

(* ---- linear algebra of the encoding ---- *)

Lemma dotp_ext (x f g : nat -> R) :
  (forall i, (i <= n)%nat -> f i = g i) -> dotp n x f = dotp n x g.
Proof. intro H. unfold dotp. apply sum_f_R0_ext. intros i Hi. rewrite (H i Hi). reflexivity. Qed.

Lemma mv_sub_scal (u v : nat -> R) (t : R) (j : nat) :
  mv n S (fun i => u i - t * v i) j = mv n S u j - t * mv n S v j.
Proof.
  unfold mv. rewrite <- sum_f_R0_scal, <- sum_f_R0_minus. apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma dotp_sub_scal_l (u v w : nat -> R) (t : R) :
  dotp n (fun i => u i - t * v i) w = dotp n u w - t * dotp n v w.
Proof.
  unfold dotp. rewrite <- sum_f_R0_scal, <- sum_f_R0_minus. apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma dotp_sub_scal_r (w u v : nat -> R) (t : R) :
  dotp n w (fun i => u i - t * v i) = dotp n w u - t * dotp n w v.
Proof.
  unfold dotp. rewrite <- sum_f_R0_scal, <- sum_f_R0_minus. apply sum_f_R0_ext. intros i _. ring.
Qed.

(* symmetry of S as an adjointness identity *)
Lemma S_adjoint (u v : nat -> R) : dotp n u (mv n S v) = dotp n v (mv n S u).
Proof.
  rewrite (dotp_mv_transp n S u v).
  apply dotp_ext. intros i _. unfold mv, transp. apply sum_f_R0_ext. intros j _.
  rewrite (S_sym i j). reflexivity.
Qed.

Lemma qform_sub_scal (u v : nat -> R) (t : R) :
  qform n S (fun i => u i - t * v i)
  = qform n S u - 2 * t * dotp n u (mv n S v) + t * t * qform n S v.
Proof.
  unfold qform.
  rewrite (dotp_ext (fun i => u i - t * v i) (mv n S (fun i => u i - t * v i))
                    (fun j => mv n S u j - t * mv n S v j))
    by (intros j _; apply mv_sub_scal).
  rewrite dotp_sub_scal_l.
  rewrite (dotp_sub_scal_r u (mv n S u) (mv n S v) t).
  rewrite (dotp_sub_scal_r v (mv n S u) (mv n S v) t).
  rewrite (S_adjoint v u). ring.
Qed.

Lemma qform_S_nonneg (d : nat -> R) : 0 <= qform n S d.
Proof.
  apply Rle_trans with (m * m * nsq n d); [| apply S_lo].
  apply Rmult_le_pos; [nra | apply nsq_nonneg].
Qed.

(* Cauchy-Schwarz in the S-semi-inner-product *)
Theorem sform_cauchy_schwarz (u v : nat -> R) :
  dotp n u (mv n S v) * dotp n u (mv n S v) <= qform n S u * qform n S v.
Proof.
  set (A := qform n S u). set (B := dotp n u (mv n S v)). set (C := qform n S v).
  assert (Hq : forall t, 0 <= A - 2 * t * B + t * t * C).
  { intro t. unfold A, B, C. rewrite <- qform_sub_scal. apply qform_S_nonneg. }
  assert (HA := qform_S_nonneg u). assert (HC := qform_S_nonneg v). fold A in HA. fold C in HC.
  destruct HC as [HCpos | HCzero].
  - assert (H := Hq (B / C)).
    assert (Heq : A - 2 * (B / C) * B + B / C * (B / C) * C = A - B * B / C) by (field; lra).
    rewrite Heq in H.
    apply Rmult_le_reg_r with (/ C); [apply Rinv_0_lt_compat; exact HCpos |].
    replace (A * C * / C) with A by (field; lra).
    unfold Rdiv in H. lra.
  - rewrite <- HCzero. rewrite Rmult_0_r.
    (* q(t) = A - 2 t B >= 0 for all t forces B = 0 *)
    destruct (Req_dec B 0) as [HB | HB]; [rewrite HB; lra |].
    exfalso.
    assert (H := Hq ((A + 1) / (2 * B))).
    rewrite <- HCzero in H.
    assert (Heq : A - 2 * ((A + 1) / (2 * B)) * B + (A + 1) / (2 * B) * ((A + 1) / (2 * B)) * 0 = -1)
      by (field; lra).
    lra.
Qed.

(* |S d|^2 <= L <S d, d>, without a spectral theorem *)
Theorem sq_le_L_qform (d : nat -> R) :
  nsq n (mv n S d) <= s * s * qform n S d.
Proof.
  set (g := mv n S d).
  (* <d, S g> = |g|^2 by adjointness; CS in S-form: <d,Sg>^2 <= q(d) q(g); q(g) <= L |g|^2 *)
  assert (Hadj : dotp n d (mv n S g) = nsq n g).
  { rewrite (S_adjoint d g). unfold nsq. unfold g at 2. reflexivity. }
  assert (Hcs := sform_cauchy_schwarz d g).
  rewrite Hadj in Hcs.
  assert (Hg := S_hi g).
  assert (Hnn := nsq_nonneg n g).
  assert (Hqd := qform_S_nonneg d).
  destruct Hnn as [Hpos | Hzero].
  - (* N^2 <= q(d) * q(g) <= q(d) * L N, divide by N > 0 *)
    apply Rmult_le_reg_r with (nsq n g); [exact Hpos |].
    apply Rle_trans with (qform n S d * qform n S g); [exact Hcs |].
    apply Rle_trans with (qform n S d * (s * s * nsq n g)).
    + apply Rmult_le_compat_l; [exact Hqd | exact Hg].
    + right. ring.
  - rewrite <- Hzero. apply Rmult_le_pos; [nra | exact Hqd].
Qed.

(* ---- the theorem ---- *)

Definition mvM (d : nat -> R) : nat -> R := fun i => mv n S d i + mv n K d i.

Lemma nsq_mvM (d : nat -> R) :
  nsq n (mvM d) = nsq n (mv n S d) + 2 * dotp n (mv n S d) (mv n K d) + nsq n (mv n K d).
Proof.
  unfold nsq, dotp, mvM.
  transitivity (sum_f_R0 (fun i => mv n S d i * mv n S d i
                                   + 2 * (mv n S d i * mv n K d i)
                                   + mv n K d i * mv n K d i) n).
  - apply sum_f_R0_ext. intros i _. ring.
  - rewrite sum_f_R0_plus, sum_f_R0_plus, sum_f_R0_scal. reflexivity.
Qed.

Lemma dotp_mvM (d : nat -> R) : dotp n (mvM d) d = qform n S d.
Proof.
  unfold qform. rewrite (dotp_sym n (mvM d) d).
  unfold mvM. unfold dotp.
  transitivity (sum_f_R0 (fun i => d i * mv n S d i + d i * mv n K d i) n).
  - apply sum_f_R0_ext. intros i _. ring.
  - rewrite sum_f_R0_plus. assert (HK := K_anti d). unfold dotp in HK. rewrite HK. ring.
Qed.

Theorem perturbed_baillon_haddad (d : nat -> R) :
  nsq n (mvM d) <= (s + kappa / m) * (s + kappa / m) * dotp n (mvM d) d.
Proof.
  rewrite nsq_mvM, dotp_mvM.
  set (Q := qform n S d).
  set (A := nsq n (mv n S d)). set (B := nsq n (mv n K d)). set (X := dotp n (mv n S d) (mv n K d)).
  assert (HQ := qform_S_nonneg d). fold Q in HQ.
  assert (HA : A <= s * s * Q) by (apply sq_le_L_qform).
  assert (HB : B <= kappa * kappa * Q / (m * m)).
  { assert (H1 := K_bound d). assert (H2 := S_lo d). fold Q in H2. fold B in H1.
    assert (Hd : nsq n d <= Q / (m * m)).
    { apply Rmult_le_reg_l with (m * m); [nra |].
      replace (m * m * (Q / (m * m))) with Q by (field; lra). exact H2. }
    apply Rle_trans with (kappa * kappa * nsq n d); [exact H1 |].
    replace (kappa * kappa * Q / (m * m)) with (kappa * kappa * (Q / (m * m))) by (field; lra).
    apply Rmult_le_compat_l; [nra | exact Hd]. }
  assert (HX : X <= s * kappa * Q / m).
  { assert (Hcs := cauchy_schwarz n (mv n S d) (mv n K d)). fold A B X in Hcs.
    assert (HAnn := nsq_nonneg n (mv n S d)). assert (HBnn := nsq_nonneg n (mv n K d)).
    fold A in HAnn. fold B in HBnn.
    (* X^2 <= A B <= (s^2 Q)(kappa^2 Q / m^2) = (s kappa Q / m)^2 *)
    assert (Hsq : X * X <= (s * kappa * Q / m) * (s * kappa * Q / m)).
    { apply Rle_trans with (A * B); [exact Hcs |].
      apply Rle_trans with ((s * s * Q) * (kappa * kappa * Q / (m * m))).
      - apply Rmult_le_compat; try lra.
      - right. field. lra. }
    assert (Hrhs : 0 <= s * kappa * Q / m).
    { unfold Rdiv. repeat apply Rmult_le_pos; try lra. left. apply Rinv_0_lt_compat. exact m_pos. }
    nra. }
  assert (Heq : (s + kappa / m) * (s + kappa / m) * Q
                = s * s * Q + 2 * (s * kappa * Q / m) + kappa * kappa * Q / (m * m)) by (field; lra).
  rewrite Heq. lra.
Qed.

(* the two limits *)
Corollary baillon_haddad_symmetric (d : nat -> R) :
  kappa = 0 -> nsq n (mvM d) <= s * s * dotp n (mvM d) d.
Proof.
  intro Hk. assert (H := perturbed_baillon_haddad d). rewrite Hk in H.
  replace (s + 0 / m) with s in H by (field; lra). exact H.
Qed.

End PBH.
