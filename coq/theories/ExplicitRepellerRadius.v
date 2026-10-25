(**********************************************************************)
(* ExplicitRepellerRadius.v                                           *)
(*                                                                    *)
(* OBSERVACION 8 WITH ITS EXPLICIT RADIUS (2026-10-24).               *)
(*                                                                    *)
(* Keys C_k, N = R_+1 regions, coordinates 0..n, values               *)
(* V_k = C_k + D_k. The ONE centering hypothesis is on the values,    *)
(* sum_k V_k = 0: at p = 0 the need W_q p is 0, every valence is 0,   *)
(* the partition Z(C) = N does not see the keys, and b(0) is the mean *)
(* of the values. Keys need not be centered. lambda_min(Sigma_C)      *)
(* enters in variational form, ell |x|^2 <= (1/N) sum_k <C_k,x>^2;    *)
(* c bounds |C_k| and delta bounds |D_k|.                              *)
(*                                                                    *)
(*  origin_is_fixed_point : p = 0 is a fixed point of the REAL map    *)
(*      p -> p + eta b(p), b the softmax attention field of           *)
(*      FluctuationDissipationGeneralDirection.v.                     *)
(*  DF_is_the_derivative : along every direction x, the derivative    *)
(*      of that map at 0 is DF x = x + (eta/T) M x, with              *)
(*      M x = (1/N) sum_k V_k <C_k, W_q x>.                           *)
(*  form_lower_bound : <x, M x> >= margin |x|^2,                      *)
(*      margin = ell - delta c - (c + delta) c omega, where omega     *)
(*      bounds |W_q x - x| / |x|.                                     *)
(*  every_eigenvalue_outside_the_disc : on the real form (u, v) of an *)
(*      eigenvector with eigenvalue alpha + i beta,                   *)
(*      alpha^2 + beta^2 >= (1 + (eta/T) margin)^2. No complex        *)
(*      numbers, no spectral theorem: Cauchy-Schwarz gives            *)
(*      |M x| >= margin |x|, so every direction is stretched.         *)
(*  repeller_explicit_radius : the paper's statement. W_q = I and     *)
(*      delta < rstar = ell / c give a fixed point that repels,       *)
(*      every eigenvalue of modulus >= 1 + (eta/T)(ell - delta c) > 1, *)
(*      for every eta, T > 0.                                         *)
(*  repeller_near_identity : the open neighbourhood of W_q = I, with  *)
(*      a SECOND explicit radius,                                     *)
(*      omega < (ell - delta c) / ((c + delta) c).                    *)
(*  cross_polytope_repels : the hypotheses hold in EVERY dimension    *)
(*      d = n+1. The cross-polytope (2d regions +e_i, -e_i) is        *)
(*      centered with Sigma_C = I/d and |C_k| = 1, so rstar = 1/d and *)
(*      every centered Delta with max |Delta_k| < 1/d repels. At d = 1 *)
(*      it is Observacion 7's C = +1, -1.                             *)
(*  regular_simplex_repels : the paper's own witness. d+1 unit        *)
(*      vertices in R^d (Csimp_centered, Csimp_unit, Csimp_regular:   *)
(*      distinct vertices meet at inner product -1/d), a tight frame  *)
(*      (Csimp_tight), so Sigma_C = I/d and rstar = 1/d with the      *)
(*      FEWEST regions that fill the space; simplex_d1_is_obs7: at    *)
(*      d = 1 the vertices are exactly +1, -1.                        *)
(*  repeller_from_regions : the statement in Definition 1's own       *)
(*      primitives, C_i = W_k e_i, V_i = W_v e_i. The fixed point     *)
(*      needs W_v (sum_i e_i) = 0, never anything of W_k              *)
(*      (values_centered_iff); a centered environment gives it for    *)
(*      every W_v (centered_environment_centers_values). The radius   *)
(*      condition reads |W_v - W_k| max|e_i| < rstar.                 *)
(*  positive_margin_needs_d_plus_1_regions : with sum_i V_i = 0 a     *)
(*      positive margin forces R >= d+1 regions; the simplex attains  *)
(*      it. underdetermined_has_nonzero_solution is the elimination.  *)
(*  repeller_joint_radius : one explicit ball in (W_q, W_k, W_v):     *)
(*      keys moved by eps, values within delta of the reference keys, *)
(*      W_q within omega of I; the margin is ell - 2 c eps            *)
(*      - (delta+eps)(c+eps) - (c+delta+2 eps)(c+eps) omega. T free.  *)
(*                                                                    *)
(* Scope: "the eigenvalue" is the real-form statement above.          *)
(* Coq.Reals, finite sums; no Admitted.                               *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Open Scope R_scope.

(* ---- a local vector kit on 0..n (prefixed r, so that no name collides with
        BendixsonGeneralDim.v, whose sum helpers would clash with this file's
        dependency under check.sh's flat inlining) ---- *)
Section RadiusVectorKit.
Variable n : nat.

Definition rdot (x y : nat -> R) : R := sum_f_R0 (fun i => x i * y i) n.
Definition rnsq (x : nat -> R) : R := rdot x x.

Lemma rsum_swap (f : nat -> nat -> R) (k m : nat) :
  sum_f_R0 (fun i => sum_f_R0 (fun j => f i j) m) k
  = sum_f_R0 (fun j => sum_f_R0 (fun i => f i j) k) m.
Proof.
  induction k as [|k IH]; simpl.
  - apply fdg_sum_f_R0_ext. intros j Hj. reflexivity.
  - rewrite IH. rewrite <- fdg_sum_f_R0_plus. apply fdg_sum_f_R0_ext. intros j Hj. reflexivity.
Qed.

Lemma rdot_sym (x y : nat -> R) : rdot x y = rdot y x.
Proof. unfold rdot. apply fdg_sum_f_R0_ext. intros i Hi. ring. Qed.

Lemma rdot_add_l (x y z : nat -> R) : rdot (fun i => x i + y i) z = rdot x z + rdot y z.
Proof. unfold rdot. rewrite <- fdg_sum_f_R0_plus. apply fdg_sum_f_R0_ext. intros i Hi. ring. Qed.

Lemma rdot_add_r (x y z : nat -> R) : rdot z (fun i => x i + y i) = rdot z x + rdot z y.
Proof. unfold rdot. rewrite <- fdg_sum_f_R0_plus. apply fdg_sum_f_R0_ext. intros i Hi. ring. Qed.

Lemma rdot_sub_r (x y z : nat -> R) : rdot z (fun i => x i - y i) = rdot z x - rdot z y.
Proof. unfold rdot. rewrite <- fdg_sum_f_R0_minus. apply fdg_sum_f_R0_ext. intros i Hi. ring. Qed.

Lemma rsum_nonneg (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f k.
Proof.
  induction k as [|k IH]; intro Hnn; simpl.
  - apply Hnn; lia.
  - apply Rplus_le_le_0_compat; [apply IH; intros; apply Hnn; lia | apply Hnn; lia].
Qed.

Lemma rnsq_nonneg (x : nat -> R) : 0 <= rnsq x.
Proof. unfold rnsq, rdot. apply rsum_nonneg. intros i Hi. apply Rle_0_sqr. Qed.

Lemma rsum_nonneg_zero (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 <= f i) -> sum_f_R0 f k = 0 ->
  forall i, (i <= k)%nat -> f i = 0.
Proof.
  induction k as [|k IH]; intros Hnn Hsum i Hi; simpl in Hsum.
  - assert (i = 0)%nat by lia. subst. exact Hsum.
  - assert (Hk_nn : 0 <= sum_f_R0 f k) by (apply rsum_nonneg; intros; apply Hnn; lia).
    assert (HSk_nn : 0 <= f (S k)) by (apply Hnn; lia).
    assert (Hz1 : sum_f_R0 f k = 0) by lra.
    assert (Hz2 : f (S k) = 0) by lra.
    destruct (Nat.eq_dec i (S k)) as [Heq | Hneq].
    + subst. exact Hz2.
    + apply IH; [intros; apply Hnn; lia | exact Hz1 | lia].
Qed.

Lemma rnsq_zero_dot_zero (x y : nat -> R) : rnsq y = 0 -> rdot x y = 0.
Proof.
  intro Hy0. unfold rdot.
  assert (Hyi : forall i, (i <= n)%nat -> y i = 0).
  { intros i Hi.
    assert (Hsq : y i * y i = 0).
    { apply (rsum_nonneg_zero (fun j => y j * y j) n);
        [intros; apply Rle_0_sqr | exact Hy0 | exact Hi]. }
    nra. }
  transitivity (sum_f_R0 (fun _ => 0) n).
  - apply fdg_sum_f_R0_ext. intros i Hi. rewrite (Hyi i Hi). ring.
  - rewrite sum_cte. ring.
Qed.

Lemma rquad_nonneg (x y : nat -> R) (t : R) :
  0 <= rnsq x - 2 * t * rdot x y + t * t * rnsq y.
Proof.
  unfold rnsq, rdot.
  replace (sum_f_R0 (fun i => x i * x i) n - 2 * t * sum_f_R0 (fun i => x i * y i) n
           + t * t * sum_f_R0 (fun i => y i * y i) n)
    with (sum_f_R0 (fun i => (x i - t * y i) * (x i - t * y i)) n).
  - apply rsum_nonneg. intros i Hi. apply Rle_0_sqr.
  - rewrite <- fdg_sum_f_R0_scal, <- fdg_sum_f_R0_scal, <- fdg_sum_f_R0_minus.
    rewrite <- fdg_sum_f_R0_plus. apply fdg_sum_f_R0_ext. intros i Hi. nra.
Qed.

Theorem rcauchy_schwarz (x y : nat -> R) : rdot x y * rdot x y <= rnsq x * rnsq y.
Proof.
  destruct (Req_dec (rnsq y) 0) as [Hy0 | Hy0].
  - rewrite (rnsq_zero_dot_zero x y Hy0), Hy0. nra.
  - assert (Hypos : 0 < rnsq y) by (pose proof (rnsq_nonneg y); lra).
    pose proof (rquad_nonneg x y (rdot x y / rnsq y)) as H.
    apply (Rmult_le_compat_r (rnsq y)) in H; [ | lra].
    field_simplify in H; nra.
Qed.

End RadiusVectorKit.

(* product of two inner products, each bounded by Cauchy-Schwarz: p q >= - a b X *)
Lemma prod_lower_from_squares (p q a b X : R) :
  0 <= a -> 0 <= b -> 0 <= X -> p * p <= a * a * X -> q * q <= b * b * X ->
  - (a * b * X) <= p * q.
Proof.
  intros Ha Hb HX Hp Hq.
  destruct (Rle_lt_dec (- (a * b * X)) (p * q)) as [Hok | Hlt]; [exact Hok |].
  exfalso.
  assert (Habx : 0 <= a * b * X) by (apply Rmult_le_pos; [apply Rmult_le_pos|]; lra).
  assert (Hneg : p * q < 0) by lra.
  assert (Hsq : (a * b * X) * (a * b * X) < (p * q) * (p * q)) by nra.
  assert (Hpq : (p * q) * (p * q) = (p * p) * (q * q)) by ring.
  assert (Hpp : 0 <= p * p) by nra. assert (Hqq : 0 <= q * q) by nra.
  assert (Hle : (p * p) * (q * q) <= (a * a * X) * (b * b * X)).
  { apply Rmult_le_compat; assumption. }
  assert (Hr : (a * a * X) * (b * b * X) = (a * b * X) * (a * b * X)) by ring.
  lra.
Qed.

Section Repeller.

Variable n R_ : nat.                    (* coordinates 0..n, regions 0..R_ *)
Variable C D : nat -> nat -> R.         (* keys C k and value perturbations D k *)
Variable Q : (nat -> R) -> (nat -> R).  (* the query reading W_q *)
Variable T eta : R.
Hypothesis T_pos : 0 < T.
Hypothesis eta_pos : 0 < eta.
Definition Nr : R := INR (S R_).
Lemma Nr_pos : 0 < Nr.
Proof. unfold Nr. apply lt_0_INR. lia. Qed.

Definition Vrad (k : nat) : nat -> R := fun i => C k i + D k i.

(* the linearization at 0 (softmax Jacobian at uniform weights, centered keys and values):
   D_pF(0) x = x + (eta/T) M x,  M x = (1/N) sum_k V_k <C_k, W_q x>;
   that this IS the derivative of the real map is proved in Section Bridge below *)
Definition Mop (x : nat -> R) (i : nat) : R :=
  / Nr * sum_f_R0 (fun k => Vrad k i * rdot n (C k) (Q x)) R_.
Definition DF (x : nat -> R) (i : nat) : R := x i + eta / T * Mop x i.

Variables ell c delta omega : R.
Hypothesis c_nn : 0 <= c.
Hypothesis delta_nn : 0 <= delta.
Hypothesis omega_nn : 0 <= omega.
(* lambda_min(Sigma_C) in variational form *)
Hypothesis coercive : forall x, ell * rnsq n x <= / Nr * sum_f_R0 (fun k => rdot n (C k) x * rdot n (C k) x) R_.
Hypothesis C_bound : forall k, rnsq n (C k) <= c * c.
Hypothesis D_bound : forall k, rnsq n (D k) <= delta * delta.
Hypothesis Q_close : forall x, rnsq n (fun i => Q x i - x i) <= omega * omega * rnsq n x.

Definition rmargin : R := ell - delta * c - (c + delta) * c * omega.

(* <x, s * sum_k a_k W_k> = s * sum_k <x, W_k> a_k, with every sum kept atomic *)
Lemma dotp_region_lincomb (x : nat -> R) (W : nat -> nat -> R) (a : nat -> R) (s : R) :
  rdot n x (fun i => s * sum_f_R0 (fun k => W k i * a k) R_)
  = s * sum_f_R0 (fun k => rdot n x (W k) * a k) R_.
Proof.
  unfold rdot.
  transitivity (sum_f_R0 (fun i => s * sum_f_R0 (fun k => x i * W k i * a k) R_) n).
  - apply fdg_sum_f_R0_ext. intros i Hi.
    transitivity (s * (x i * sum_f_R0 (fun k => W k i * a k) R_)); [ring |].
    f_equal. rewrite <- fdg_sum_f_R0_scal. apply fdg_sum_f_R0_ext. intros k Hk. ring.
  - pose proof (fdg_sum_f_R0_scal (fun i => sum_f_R0 (fun k => x i * W k i * a k) R_) s n) as H1.
    cbv beta in H1. rewrite H1. f_equal.
    pose proof (rsum_swap (fun i k => x i * W k i * a k) n R_) as H2.
    cbv beta in H2. rewrite H2.
    apply fdg_sum_f_R0_ext. intros k Hk.
    pose proof (fdg_sum_f_R0_scal (fun i => x i * W k i) (a k) n) as H3. cbv beta in H3.
    transitivity (a k * sum_f_R0 (fun i => x i * W k i) n); [| ring].
    rewrite <- H3. apply fdg_sum_f_R0_ext. intros i Hi. ring.
Qed.

Lemma form_split (x : nat -> R) :
  rdot n x (Mop x)
  = / Nr * (sum_f_R0 (fun k => rdot n (C k) x * rdot n (C k) x) R_
            + sum_f_R0 (fun k => rdot n x (D k) * rdot n (C k) x) R_
            + sum_f_R0 (fun k => rdot n x (Vrad k) * rdot n (C k) (fun i => Q x i - x i)) R_).
Proof.
  assert (Edot : forall k, rdot n (C k) (Q x) = rdot n (C k) x + rdot n (C k) (fun i => Q x i - x i)).
  { intro k. rewrite rdot_sub_r. ring. }
  assert (EV : forall k, rdot n x (Vrad k) = rdot n x (C k) + rdot n x (D k)).
  { intro k. unfold Vrad. apply rdot_add_r. }
  unfold Mop.
  pose proof (dotp_region_lincomb x Vrad (fun k => rdot n (C k) (Q x)) (/ Nr)) as HL. cbv beta in HL.
  rewrite HL.
  transitivity (/ Nr * sum_f_R0 (fun k => rdot n x (Vrad k) * rdot n (C k) (Q x)) R_).
  - reflexivity.
  - f_equal.
    rewrite <- !fdg_sum_f_R0_plus. apply fdg_sum_f_R0_ext. intros k _.
    rewrite Edot, EV, (rdot_sym n x (C k)). ring.
Qed.

(* (3) the form is coercive with constant margin *)
Theorem form_lower_bound (x : nat -> R) :
  rmargin * rnsq n x <= rdot n x (Mop x).
Proof.
  rewrite form_split.
  assert (HN := Nr_pos). assert (HNi : 0 < / Nr) by (apply Rinv_0_lt_compat; lra).
  assert (Hx := rnsq_nonneg n x).
  set (X := rnsq n x).
  (* each cross term is at least -delta c X, each W_q term at least -(c+delta) c omega X *)
  assert (Hcross : forall k, - (delta * c * X) <= rdot n x (D k) * rdot n (C k) x).
  { intro k.
    assert (BD : rdot n x (D k) * rdot n x (D k) <= delta * delta * X).
    { pose proof (rcauchy_schwarz n x (D k)) as Hcs. pose proof (D_bound k) as Hd.
      unfold X in *.
      assert (Hm : rnsq n x * rnsq n (D k) <= rnsq n x * (delta * delta))
        by (apply Rmult_le_compat_l; assumption).
      lra. }
    assert (BC : rdot n (C k) x * rdot n (C k) x <= c * c * X).
    { pose proof (rcauchy_schwarz n (C k) x) as Hcs. pose proof (C_bound k) as Hc.
      unfold X in *.
      assert (Hm : rnsq n (C k) * rnsq n x <= (c * c) * rnsq n x)
        by (apply Rmult_le_compat_r; [exact (rnsq_nonneg n x) | assumption]).
      lra. }
    apply prod_lower_from_squares; assumption. }
  assert (HV : forall k, rnsq n (Vrad k) <= (c + delta) * (c + delta)).
  { intro k. unfold Vrad.
    pose proof (rcauchy_schwarz n (C k) (D k)) as Hcs.
    assert (E : rnsq n (fun i => C k i + D k i) = rnsq n (C k) + 2 * rdot n (C k) (D k) + rnsq n (D k)).
    { unfold rnsq. rewrite rdot_add_l, rdot_add_r, rdot_add_r. rewrite (rdot_sym n (D k) (C k)). ring. }
    rewrite E.
    assert (Hcd : rdot n (C k) (D k) <= c * delta).
    { assert (Hsq : rdot n (C k) (D k) * rdot n (C k) (D k) <= (c * delta) * (c * delta)).
      { pose proof (C_bound k). pose proof (D_bound k).
        pose proof (rnsq_nonneg n (C k)). pose proof (rnsq_nonneg n (D k)).
        apply Rle_trans with (rnsq n (C k) * rnsq n (D k)); [exact Hcs |].
        replace ((c * delta) * (c * delta)) with ((c * c) * (delta * delta)) by ring.
        apply Rmult_le_compat; assumption. }
      assert (0 <= c * delta) by (apply Rmult_le_pos; lra). nra. }
    pose proof (C_bound k). pose proof (D_bound k). nra. }
  assert (Hq : forall k, - ((c + delta) * (c * omega) * X)
                         <= rdot n x (Vrad k) * rdot n (C k) (fun i => Q x i - x i)).
  { intro k.
    assert (BV : rdot n x (Vrad k) * rdot n x (Vrad k) <= (c + delta) * (c + delta) * X).
    { pose proof (rcauchy_schwarz n x (Vrad k)) as Hcs. pose proof (HV k) as Hv.
      unfold X in *.
      assert (Hm : rnsq n x * rnsq n (Vrad k) <= rnsq n x * ((c + delta) * (c + delta)))
        by (apply Rmult_le_compat_l; assumption).
      lra. }
    assert (BQ : rdot n (C k) (fun i => Q x i - x i) * rdot n (C k) (fun i => Q x i - x i)
                 <= (c * omega) * (c * omega) * X).
    { pose proof (rcauchy_schwarz n (C k) (fun i => Q x i - x i)) as Hcs.
      pose proof (C_bound k) as Hc. pose proof (Q_close x) as Hw.
      unfold X in *.
      assert (Hm : rnsq n (C k) * rnsq n (fun i => Q x i - x i)
                   <= (c * c) * (omega * omega * rnsq n x)).
      { apply Rmult_le_compat;
          [exact (rnsq_nonneg n (C k)) | exact (rnsq_nonneg n _) | exact Hc | exact Hw]. }
      assert (Er : (c * c) * (omega * omega * rnsq n x) = (c * omega) * (c * omega) * rnsq n x)
        by ring.
      lra. }
    apply prod_lower_from_squares; try assumption.
    - lra.
    - apply Rmult_le_pos; assumption. }
  assert (S2 : - (Nr * (delta * c * X)) <= sum_f_R0 (fun k => rdot n x (D k) * rdot n (C k) x) R_).
  { apply Rle_trans with (sum_f_R0 (fun _ => - (delta * c * X)) R_).
    - rewrite sum_cte. unfold Nr. lra.
    - apply sum_Rle. intros k _. apply Hcross. }
  assert (S3 : - (Nr * ((c + delta) * (c * omega) * X))
               <= sum_f_R0 (fun k => rdot n x (Vrad k) * rdot n (C k) (fun i => Q x i - x i)) R_).
  { apply Rle_trans with (sum_f_R0 (fun _ => - ((c + delta) * (c * omega) * X)) R_).
    - rewrite sum_cte. unfold Nr. lra.
    - apply sum_Rle. intros k _. apply Hq. }
  assert (S1 := coercive x). fold X in S1.
  set (A := sum_f_R0 (fun k => rdot n (C k) x * rdot n (C k) x) R_) in *.
  set (B := sum_f_R0 (fun k => rdot n x (D k) * rdot n (C k) x) R_) in *.
  set (G := sum_f_R0 (fun k => rdot n x (Vrad k) * rdot n (C k) (fun i => Q x i - x i)) R_) in *.
  assert (E1 : / Nr * (- (Nr * (delta * c * X))) = - (delta * c * X)) by (field; lra).
  assert (E2 : / Nr * (- (Nr * ((c + delta) * (c * omega) * X))) = - ((c + delta) * (c * omega) * X))
    by (field; lra).
  assert (B' : / Nr * (- (Nr * (delta * c * X))) <= / Nr * B) by (apply Rmult_le_compat_l; lra).
  assert (G' : / Nr * (- (Nr * ((c + delta) * (c * omega) * X))) <= / Nr * G)
    by (apply Rmult_le_compat_l; lra).
  unfold rmargin.
  replace (/ Nr * (A + B + G)) with (/ Nr * A + / Nr * B + / Nr * G) by ring.
  lra.
Qed.

(* (4) every direction is stretched by at least 1 + (eta/T) margin *)
Theorem every_direction_expands (x : nat -> R) :
  0 <= rmargin ->
  (1 + eta / T * rmargin) * (1 + eta / T * rmargin) * rnsq n x <= rnsq n (DF x).
Proof.
  intro Hm.
  set (h := eta / T).
  assert (Hh : 0 < h) by (unfold h; apply Rdiv_lt_0_compat; lra).
  assert (Hform := form_lower_bound x).
  assert (Hx := rnsq_nonneg n x).
  assert (E : rnsq n (DF x) = rnsq n x + 2 * h * rdot n x (Mop x) + h * h * rnsq n (Mop x)).
  { unfold DF, rnsq. fold h.
    transitivity (rdot n (fun i => x i + h * Mop x i) (fun i => x i + h * Mop x i)); [reflexivity |].
    rewrite rdot_add_l, rdot_add_r, rdot_add_r.
    assert (Es : forall y, rdot n (fun i => h * Mop x i) y = h * rdot n (Mop x) y).
    { intro y. unfold rdot. rewrite <- fdg_sum_f_R0_scal. apply fdg_sum_f_R0_ext. intros i _. ring. }
    assert (Es' : forall y, rdot n y (fun i => h * Mop x i) = h * rdot n y (Mop x)).
    { intro y. unfold rdot. rewrite <- fdg_sum_f_R0_scal. apply fdg_sum_f_R0_ext. intros i _. ring. }
    rewrite Es, Es, Es', Es'. rewrite (rdot_sym n (Mop x) x). ring. }
  rewrite E.
  (* |M x|^2 >= margin^2 |x|^2 from Cauchy-Schwarz and the form bound *)
  assert (HM : rmargin * rmargin * rnsq n x <= rnsq n (Mop x)).
  { destruct (Req_dec (rnsq n x) 0) as [H0 | H0].
    - rewrite H0. pose proof (rnsq_nonneg n (Mop x)). nra.
    - assert (Hxp : 0 < rnsq n x) by lra.
      pose proof (rcauchy_schwarz n x (Mop x)) as Hcs.
      assert (Hf2 : (rmargin * rnsq n x) * (rmargin * rnsq n x)
                    <= rdot n x (Mop x) * rdot n x (Mop x)).
      { apply Rmult_le_compat; try nra. }
      assert (Hk : rnsq n x * (rmargin * rmargin * rnsq n x) <= rnsq n x * rnsq n (Mop x)).
      { replace (rnsq n x * (rmargin * rmargin * rnsq n x))
          with ((rmargin * rnsq n x) * (rmargin * rnsq n x)) by ring.
        lra. }
      apply Rmult_le_reg_l with (rnsq n x); assumption. }
  assert (H1 : 2 * h * (rmargin * rnsq n x) <= 2 * h * rdot n x (Mop x)).
  { apply Rmult_le_compat_l; [lra | exact Hform]. }
  assert (H2 : h * h * (rmargin * rmargin * rnsq n x) <= h * h * rnsq n (Mop x)).
  { apply Rmult_le_compat_l; [nra | exact HM]. }
  nra.
Qed.

(* (5) the spectral form, without complex numbers: if (u, v) is the real form of an
   eigenvector of D_pF(0) with eigenvalue alpha + i beta, then alpha^2 + beta^2 >= (1+h m)^2 *)
Theorem every_eigenvalue_outside_the_disc (u v : nat -> R) (alpha beta : R) :
  0 <= rmargin ->
  0 < rnsq n u + rnsq n v ->
  (forall i, (i <= n)%nat -> DF u i = alpha * u i - beta * v i) ->
  (forall i, (i <= n)%nat -> DF v i = beta * u i + alpha * v i) ->
  (1 + eta / T * rmargin) * (1 + eta / T * rmargin) <= alpha * alpha + beta * beta.
Proof.
  intros Hm Huv Hu Hv.
  assert (Eu : rnsq n (DF u) = rnsq n (fun i => alpha * u i - beta * v i)).
  { unfold rnsq, rdot. apply fdg_sum_f_R0_ext. intros i Hi. rewrite (Hu i Hi). reflexivity. }
  assert (Ev : rnsq n (DF v) = rnsq n (fun i => beta * u i + alpha * v i)).
  { unfold rnsq, rdot. apply fdg_sum_f_R0_ext. intros i Hi. rewrite (Hv i Hi). reflexivity. }
  assert (Esum : rnsq n (fun i => alpha * u i - beta * v i) + rnsq n (fun i => beta * u i + alpha * v i)
                 = (alpha * alpha + beta * beta) * (rnsq n u + rnsq n v)).
  { unfold rnsq, rdot. rewrite <- fdg_sum_f_R0_plus.
    transitivity (sum_f_R0 (fun i => (alpha * alpha + beta * beta) * (u i * u i) +
                                      (alpha * alpha + beta * beta) * (v i * v i)) n).
    - apply fdg_sum_f_R0_ext. intros i _. ring.
    - rewrite fdg_sum_f_R0_plus, fdg_sum_f_R0_scal, fdg_sum_f_R0_scal. ring. }
  pose proof (every_direction_expands u Hm) as Gu.
  pose proof (every_direction_expands v Hm) as Gv.
  rewrite Eu in Gu. rewrite Ev in Gv.
  set (k := (1 + eta / T * rmargin) * (1 + eta / T * rmargin)) in *.
  assert (Hsum : k * (rnsq n u + rnsq n v) <= (alpha * alpha + beta * beta) * (rnsq n u + rnsq n v)) by lra.
  apply Rmult_le_reg_r with (rnsq n u + rnsq n v); [exact Huv |]. exact Hsum.
Qed.

End Repeller.

(* the explicit radius: with W_q = I (omega = 0) the margin is positive exactly below
   r* = ell / c, so the origin repels with spectral radius at least 1 + (eta/T)(ell - delta c) *)
Theorem margin_positive_below_radius (ell c delta : R) :
  0 < c -> 0 <= delta -> delta < ell / c -> 0 < ell - delta * c - (c + delta) * c * 0.
Proof.
  intros Hc Hd Hr.
  assert (H : delta * c < ell).
  { apply Rmult_lt_compat_r with (r := c) in Hr; [| exact Hc].
    unfold Rdiv in Hr. rewrite Rmult_assoc, Rinv_l in Hr by lra. lra. }
  lra.
Qed.

(* and with W_q near I, a second explicit radius: omega < (ell - delta c) / ((c + delta) c) *)
Theorem margin_positive_near_identity (ell c delta omega : R) :
  0 < c -> 0 <= delta -> 0 < ell - delta * c ->
  omega < (ell - delta * c) / ((c + delta) * c) ->
  0 < ell - delta * c - (c + delta) * c * omega.
Proof.
  intros Hc Hd Hgap Hw.
  assert (Hpos : 0 < (c + delta) * c) by (apply Rmult_lt_0_compat; lra).
  apply Rmult_lt_compat_r with (r := (c + delta) * c) in Hw; [| exact Hpos].
  unfold Rdiv in Hw. rewrite Rmult_assoc, Rinv_l in Hw by lra. lra.
Qed.


Lemma sum_f_R0_all_zero (f : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> f i = 0) -> sum_f_R0 f m = 0.
Proof.
  intro H. transitivity (sum_f_R0 (fun _ => 0) m).
  - apply fdg_sum_f_R0_ext. exact H.
  - rewrite sum_cte. ring.
Qed.

(* centered keys and centered perturbations are one way to get centered values *)
Lemma centered_values (n R_ : nat) (C D : nat -> nat -> R) :
  (forall i, (i <= n)%nat -> sum_f_R0 (fun k => C k i) R_ = 0) ->
  (forall i, (i <= n)%nat -> sum_f_R0 (fun k => D k i) R_ = 0) ->
  forall i, (i <= n)%nat -> sum_f_R0 (fun k => Vrad C D k i) R_ = 0.
Proof.
  intros HC HD i Hi. unfold Vrad. rewrite fdg_sum_f_R0_plus, (HC i Hi), (HD i Hi). ring.
Qed.

(* the real slow map: p -> p + eta b(p), b the attention field of
   FluctuationDissipationGeneralDirection.v (weights softmax(<W_q p, C_k>/T), values V_k).
   The ONLY centering it needs is on the values, sum_k V_k = 0: at p = 0 the need W_q p is 0,
   every valence is 0, and the partition Z(C) = N does not see the keys at all, so
   b(0) = (1/N) sum_k V_k. The keys enter only through the derivative. *)
Section Bridge.

Variable n R_ : nat.
Variable C D W : nat -> nat -> R.
Variable T eta : R.
Hypothesis T_pos : 0 < T.
Hypothesis eta_pos : 0 < eta.
Hypothesis centered_V : forall i, (i <= n)%nat -> sum_f_R0 (fun k => Vrad C D k i) R_ = 0.

Definition Qw (x : nat -> R) : nat -> R := fdg_mv n W x.
Definition field (p : nat -> R) (i : nat) : R := behaviorvec R_ n C (Vrad C D) W T p i.
Definition origin : nat -> R := fun _ => 0.

Lemma expw_origin (k : nat) : expwvec n C W T origin k = 1.
Proof.
  unfold expwvec, alphavec, dotv, fdg_mv, origin.
  rewrite (sum_f_R0_all_zero (fun i => sum_f_R0 (fun l => W i l * 0) n * C k i) n).
  - unfold Rdiv. rewrite Rmult_0_l. apply exp_0.
  - intros i Hi. rewrite (sum_f_R0_all_zero (fun l => W i l * 0) n); [ring |]. intros l Hl. ring.
Qed.

Lemma weight_origin (k : nat) : weightvec R_ n C W T origin k = / Nr R_.
Proof.
  unfold weightvec, Zpartvec. rewrite expw_origin.
  assert (EZ : sum_f_R0 (expwvec n C W T origin) R_ = Nr R_).
  { transitivity (sum_f_R0 (fun _ => 1) R_).
    - apply fdg_sum_f_R0_ext. intros j Hj. apply expw_origin.
    - rewrite sum_cte. unfold Nr. ring. }
  rewrite EZ. unfold Rdiv. ring.
Qed.

(* (1) the origin is a fixed point of the real map *)
Theorem origin_is_fixed_point (i : nat) : (i <= n)%nat -> field origin i = 0.
Proof.
  intro Hi.
  unfold field, behaviorvec.
  transitivity (sum_f_R0 (fun k => / Nr R_ * Vrad C D k i) R_).
  - apply fdg_sum_f_R0_ext. intros k Hk. rewrite weight_origin. reflexivity.
  - rewrite fdg_sum_f_R0_scal, (centered_V i Hi). ring.
Qed.

Lemma Ctilde_is_dotp (x : nat -> R) (k : nat) :
  Ctilde n C W origin x k = rdot n (C k) (Qw x).
Proof.
  unfold Ctilde, dotv, rdot, Qw. apply fdg_sum_f_R0_ext. intros i Hi. ring.
Qed.

(* (2) the derivative of the field at the origin, along any direction x, is (1/T) M x *)
Theorem field_derivative (x : nat -> R) (k : nat) : (k <= n)%nat ->
  derivable_pt_lim (fun t => field (alongu origin x t) k) 0 (/ T * Mop n R_ C D Qw x k).
Proof.
  pose proof (fluctuation_dissipation_general_direction R_ n C (Vrad C D) W T T_pos origin x k) as H.
  intro Hk.
  assert (Eb : behaviorvec R_ n C (Vrad C D) W T origin k = 0) by (apply origin_is_fixed_point; exact Hk).
  rewrite Eb in H.
  assert (E1 : sum_f_R0 (fun i => weightvec R_ n C W T origin i * Vrad C D i k
                                  * Ctilde n C W origin x i) R_
               = / Nr R_ * sum_f_R0 (fun i => Vrad C D i k * rdot n (C i) (Qw x)) R_).
  { rewrite <- fdg_sum_f_R0_scal. apply fdg_sum_f_R0_ext. intros i Hi.
    rewrite weight_origin, Ctilde_is_dotp. ring. }
  rewrite E1 in H.
  replace (/ T * Mop n R_ C D Qw x k)
    with ((/ Nr R_ * sum_f_R0 (fun i => Vrad C D i k * rdot n (C i) (Qw x)) R_
           - 0 * sum_f_R0 (fun j => weightvec R_ n C W T origin j * Ctilde n C W origin x j) R_)
          / T).
  - exact H.
  - unfold Mop, Rdiv. ring.
Qed.

(* (3) so DF is the derivative of the real map p -> p + eta b(p) at the origin *)
Theorem DF_is_the_derivative (x : nat -> R) (k : nat) : (k <= n)%nat ->
  derivable_pt_lim (fun t => alongu origin x t k + eta * field (alongu origin x t) k) 0
    (DF n R_ C D Qw T eta x k).
Proof.
  intro Hk.
  pose proof (lin_deriv (x k) 0) as H1.
  pose proof (derivable_pt_lim_scal (fun t => field (alongu origin x t) k) eta 0 _
                (field_derivative x k Hk)) as H2.
  pose proof (derivable_pt_lim_plus _ _ 0 _ _ H1 H2) as H3.
  unfold DF.
  replace (x k + eta / T * Mop n R_ C D Qw x k)
    with (x k + eta * (/ T * Mop n R_ C D Qw x k)) by (unfold Rdiv; ring).
  apply (derivable_pt_lim_pointwise_eq
           (plus_fct (fun t => t * x k) (mult_real_fct eta (fun t => field (alongu origin x t) k)))).
  - intro t. unfold plus_fct, mult_real_fct, alongu, origin. ring.
  - exact H3.
Qed.

Variables ell c delta : R.
Hypothesis c_pos : 0 < c.
Hypothesis delta_nn : 0 <= delta.
Hypothesis coercive : forall x, ell * rnsq n x
  <= / Nr R_ * sum_f_R0 (fun k => rdot n (C k) x * rdot n (C k) x) R_.
Hypothesis C_bound : forall k, rnsq n (C k) <= c * c.
Hypothesis D_bound : forall k, rnsq n (D k) <= delta * delta.

(* (4) Observacion 8, open neighbourhood of W_q = I: if W_q moves no vector by more than
   omega |x| and the margin is positive, the origin is a fixed point of the real map, DF is
   its derivative, and every eigenvalue of DF has modulus at least 1 + (eta/T) margin > 1 *)
Theorem repeller_near_identity (omega : R) :
  0 <= omega ->
  (forall x, rnsq n (fun i => Qw x i - x i) <= omega * omega * rnsq n x) ->
  0 < rmargin ell c delta omega ->
  (forall i, (i <= n)%nat -> field origin i = 0) /\
  (forall x k, (k <= n)%nat -> derivable_pt_lim
                 (fun t => alongu origin x t k + eta * field (alongu origin x t) k) 0
                 (DF n R_ C D Qw T eta x k)) /\
  (forall u v alpha beta,
     0 < rnsq n u + rnsq n v ->
     (forall i, (i <= n)%nat -> DF n R_ C D Qw T eta u i = alpha * u i - beta * v i) ->
     (forall i, (i <= n)%nat -> DF n R_ C D Qw T eta v i = beta * u i + alpha * v i) ->
     (1 + eta / T * rmargin ell c delta omega) * (1 + eta / T * rmargin ell c delta omega)
       <= alpha * alpha + beta * beta) /\
  1 < 1 + eta / T * rmargin ell c delta omega.
Proof.
  intros Hw Hclose Hm.
  split; [exact origin_is_fixed_point |].
  split; [exact DF_is_the_derivative |].
  split.
  - intros u v alpha beta Huv Hu Hv.
    exact (every_eigenvalue_outside_the_disc n R_ C D Qw T eta T_pos eta_pos
             ell c delta omega (Rlt_le _ _ c_pos) delta_nn Hw coercive C_bound D_bound Hclose
             u v alpha beta (Rlt_le _ _ Hm) Huv Hu Hv).
  - assert (Hh : 0 < eta / T) by (apply Rdiv_lt_0_compat; assumption).
    assert (0 < eta / T * rmargin ell c delta omega) by (apply Rmult_lt_0_compat; assumption).
    lra.
Qed.

(* (5) Observacion 8 as the paper states it: W_q = I and max |Delta_i| < r* = ell / c *)
Theorem repeller_explicit_radius :
  (forall x i, (i <= n)%nat -> Qw x i = x i) ->
  delta < ell / c ->
  (forall i, (i <= n)%nat -> field origin i = 0) /\
  (forall x k, (k <= n)%nat -> derivable_pt_lim
                 (fun t => alongu origin x t k + eta * field (alongu origin x t) k) 0
                 (DF n R_ C D Qw T eta x k)) /\
  (forall u v alpha beta,
     0 < rnsq n u + rnsq n v ->
     (forall i, (i <= n)%nat -> DF n R_ C D Qw T eta u i = alpha * u i - beta * v i) ->
     (forall i, (i <= n)%nat -> DF n R_ C D Qw T eta v i = beta * u i + alpha * v i) ->
     (1 + eta / T * (ell - delta * c)) * (1 + eta / T * (ell - delta * c))
       <= alpha * alpha + beta * beta) /\
  1 < 1 + eta / T * (ell - delta * c).
Proof.
  intros Hid Hr.
  assert (Em : rmargin ell c delta 0 = ell - delta * c) by (unfold rmargin; ring).
  assert (Hclose : forall x, rnsq n (fun i => Qw x i - x i) <= 0 * 0 * rnsq n x).
  { intro x. unfold rnsq, rdot.
    rewrite (sum_f_R0_all_zero (fun i => (Qw x i - x i) * (Qw x i - x i)) n).
    - right. ring.
    - intros i Hi. rewrite (Hid x i Hi). ring. }
  pose proof (margin_positive_below_radius ell c delta c_pos delta_nn Hr) as Hm.
  replace (ell - delta * c - (c + delta) * c * 0) with (rmargin ell c delta 0) in Hm
    by (unfold rmargin; ring).
  rewrite <- Em. apply repeller_near_identity; [lra | exact Hclose | exact Hm].
Qed.

End Bridge.

(* Definition 2 read at p = 0: the need is 0, the partition does not see the keys, and the
   field is the plain mean of the values. So the origin is an equilibrium IFF the values are
   centered: on that family Observacion 9's local criterion comes with existence included *)
Lemma field_at_origin_is_mean (n R_ : nat) (C D W : nat -> nat -> R) (T : R) (i : nat) :
  field n R_ C D W T origin i = / Nr R_ * sum_f_R0 (fun k => Vrad C D k i) R_.
Proof.
  unfold field, behaviorvec. rewrite <- fdg_sum_f_R0_scal.
  apply fdg_sum_f_R0_ext. intros k Hk. rewrite weight_origin. reflexivity.
Qed.

Theorem origin_is_equilibrium_iff_values_centered (n R_ : nat) (C D W : nat -> nat -> R) (T : R) :
  (forall i, (i <= n)%nat -> field n R_ C D W T origin i = 0)
  <-> (forall i, (i <= n)%nat -> sum_f_R0 (fun k => Vrad C D k i) R_ = 0).
Proof.
  split; intros H i Hi.
  - pose proof (H i Hi) as H0. rewrite field_at_origin_is_mean in H0.
    assert (HN : 0 < / Nr R_) by (apply Rinv_0_lt_compat; apply Nr_pos).
    destruct (Rmult_integral _ _ H0) as [H1 | H1]; [lra | exact H1].
  - rewrite field_at_origin_is_mean, (H i Hi). ring.
Qed.

(* (6) the hypotheses are satisfiable in EVERY dimension d = n+1: the cross-polytope, 2d
   regions +e_i and -e_i, is centered with Sigma_C = I/d and |C_k| = 1, so rstar = 1/d.
   (The regular simplex of the paper's proof, below, does it with d+1 regions.) *)
(* sum over 0..2m+1 = sum over pairs (2i, 2i+1), i in 0..m *)
Lemma rsum_pairs (g : nat -> R) (m : nat) :
  sum_f_R0 g (2 * m + 1) = sum_f_R0 (fun i => g (2 * i)%nat + g (2 * i + 1)%nat) m.
Proof.
  induction m as [|m IH].
  - simpl. reflexivity.
  - replace (2 * S m + 1)%nat with (S (S (2 * m + 1))) by lia.
    rewrite (tech5 g (S (2 * m + 1))), (tech5 g (2 * m + 1)), IH.
    rewrite (tech5 (fun i => g (2 * i)%nat + g (2 * i + 1)%nat) m). cbv beta.
    replace (S (2 * m + 1)) with (2 * S m)%nat by lia.
    replace (S (2 * S m)) with (2 * S m + 1)%nat by lia.
    ring.
Qed.

Definition kron (i j : nat) : R := if Nat.eqb i j then 1 else 0.

Lemma kron_sum (x : nat -> R) (m i : nat) :
  (i <= m)%nat -> sum_f_R0 (fun j => kron i j * x j) m = x i.
Proof.
  induction m as [|m IH]; intro Hi.
  - assert (i = 0)%nat by lia. subst. unfold kron. simpl. ring.
  - simpl. destruct (Nat.eq_dec i (S m)) as [He | Hne].
    + subst.
      assert (Z : sum_f_R0 (fun j => kron (S m) j * x j) m = 0).
      { transitivity (sum_f_R0 (fun _ => 0) m).
        - apply fdg_sum_f_R0_ext. intros j Hj. unfold kron.
          destruct (Nat.eqb (S m) j) eqn:E.
          + apply Nat.eqb_eq in E. lia.
          + ring.
        - rewrite sum_cte. ring. }
      rewrite Z. unfold kron. rewrite Nat.eqb_refl. ring.
    + rewrite IH by lia. unfold kron.
      destruct (Nat.eqb i (S m)) eqn:E.
      * apply Nat.eqb_eq in E. lia.
      * ring.
Qed.

(* the cross-polytope: region 2i is +e_i, region 2i+1 is -e_i *)
Definition csign (k : nat) : R := if Nat.even k then 1 else -1.
Definition Ccross (k j : nat) : R := csign k * kron (Nat.div2 k) j.

Lemma csign_even (i : nat) : csign (2 * i) = 1.
Proof.
  unfold csign. replace (Nat.even (2 * i)) with true; [reflexivity |].
  symmetry. apply Nat.even_spec. exists i. reflexivity.
Qed.

Lemma csign_odd (i : nat) : csign (2 * i + 1) = -1.
Proof.
  unfold csign. replace (Nat.even (2 * i + 1)) with false; [reflexivity |].
  symmetry. rewrite <- Nat.negb_odd.
  replace (Nat.odd (2 * i + 1)) with true; [reflexivity |].
  symmetry. apply Nat.odd_spec. exists i. reflexivity.
Qed.

Lemma Ccross_even (i j : nat) : Ccross (2 * i) j = kron i j.
Proof. unfold Ccross. rewrite csign_even, Nat.div2_double. ring. Qed.

Lemma Ccross_odd (i j : nat) : Ccross (2 * i + 1) j = - kron i j.
Proof.
  unfold Ccross. rewrite csign_odd.
  replace (2 * i + 1)%nat with (S (2 * i)) by lia.
  rewrite Nat.div2_succ_double. ring.
Qed.

Lemma rdot_Ccross_even (n i : nat) (x : nat -> R) :
  (i <= n)%nat -> rdot n (Ccross (2 * i)) x = x i.
Proof.
  intro Hi. unfold rdot. rewrite <- (kron_sum x n i Hi).
  apply fdg_sum_f_R0_ext. intros j Hj. rewrite Ccross_even. reflexivity.
Qed.

Lemma rdot_Ccross_odd (n i : nat) (x : nat -> R) :
  (i <= n)%nat -> rdot n (Ccross (2 * i + 1)) x = - x i.
Proof.
  intro Hi. unfold rdot. rewrite <- (kron_sum x n i Hi).
  transitivity (sum_f_R0 (fun j => -1 * (kron i j * x j)) n).
  - apply fdg_sum_f_R0_ext. intros j Hj. rewrite Ccross_odd. ring.
  - rewrite fdg_sum_f_R0_scal. ring.
Qed.

Lemma Ccross_centered (n j : nat) : sum_f_R0 (fun k => Ccross k j) (2 * n + 1) = 0.
Proof.
  rewrite rsum_pairs. apply sum_f_R0_all_zero. intros i Hi.
  rewrite Ccross_even, Ccross_odd. ring.
Qed.

Lemma Ccross_coercive (n : nat) (x : nat -> R) :
  / INR (S n) * rnsq n x
  <= / Nr (2 * n + 1) * sum_f_R0 (fun k => rdot n (Ccross k) x * rdot n (Ccross k) x) (2 * n + 1).
Proof.
  rewrite rsum_pairs.
  assert (E : sum_f_R0 (fun i => rdot n (Ccross (2 * i)) x * rdot n (Ccross (2 * i)) x
                               + rdot n (Ccross (2 * i + 1)) x * rdot n (Ccross (2 * i + 1)) x) n
              = 2 * rnsq n x).
  { transitivity (sum_f_R0 (fun i => 2 * (x i * x i)) n).
    - apply fdg_sum_f_R0_ext. intros i Hi.
      rewrite (rdot_Ccross_even n i x Hi), (rdot_Ccross_odd n i x Hi). ring.
    - rewrite fdg_sum_f_R0_scal. reflexivity. }
  rewrite E.
  assert (EN : Nr (2 * n + 1) = 2 * INR (S n)).
  { unfold Nr. replace (S (2 * n + 1)) with (2 * S n)%nat by lia. rewrite mult_INR. simpl. ring. }
  rewrite EN.
  assert (HS : 0 < INR (S n)) by (apply lt_0_INR; lia).
  right. field. lra.
Qed.

Lemma csign_sq (k : nat) : csign k * csign k = 1.
Proof. unfold csign. destruct (Nat.even k); ring. Qed.

Lemma Ccross_unit (n k : nat) : rnsq n (Ccross k) <= 1 * 1.
Proof.
  unfold rnsq, rdot.
  apply Rle_trans with (sum_f_R0 (fun j => kron (Nat.div2 k) j * kron (Nat.div2 k) j) n).
  - right. apply fdg_sum_f_R0_ext. intros j Hj. unfold Ccross.
    transitivity ((csign k * csign k) * (kron (Nat.div2 k) j * kron (Nat.div2 k) j)); [ring |].
    rewrite csign_sq. ring.
  - destruct (Compare_dec.le_lt_dec (Nat.div2 k) n) as [Hin | Hout].
    + rewrite (kron_sum (kron (Nat.div2 k)) n (Nat.div2 k) Hin). unfold kron.
      rewrite Nat.eqb_refl. lra.
    + rewrite sum_f_R0_all_zero; [lra |]. intros j Hj. unfold kron.
      destruct (Nat.eqb (Nat.div2 k) j) eqn:E.
      * apply Nat.eqb_eq in E. lia.
      * ring.
Qed.

Lemma kron_is_identity (n : nat) (x : nat -> R) (i : nat) :
  (i <= n)%nat -> Qw n kron x i = x i.
Proof. intro Hi. unfold Qw, fdg_mv. apply kron_sum. exact Hi. Qed.

(* Observacion 8 at the cross-polytope, d = n+1: every centered perturbation with
   max |Delta_k| < 1/d leaves the origin a fixed point and a strict repeller *)
Theorem cross_polytope_repels (n : nat) (D : nat -> nat -> R) (T eta delta : R) :
  0 < T -> 0 < eta -> 0 <= delta ->
  (forall i, (i <= n)%nat -> sum_f_R0 (fun k => D k i) (2 * n + 1) = 0) ->
  (forall k, rnsq n (D k) <= delta * delta) ->
  delta < / INR (S n) ->
  (forall i, (i <= n)%nat -> field n (2 * n + 1) Ccross D kron T origin i = 0) /\
  (forall u v alpha beta,
     0 < rnsq n u + rnsq n v ->
     (forall i, (i <= n)%nat -> DF n (2 * n + 1) Ccross D (Qw n kron) T eta u i = alpha * u i - beta * v i) ->
     (forall i, (i <= n)%nat -> DF n (2 * n + 1) Ccross D (Qw n kron) T eta v i = beta * u i + alpha * v i) ->
     (1 + eta / T * (/ INR (S n) - delta * 1)) * (1 + eta / T * (/ INR (S n) - delta * 1))
       <= alpha * alpha + beta * beta) /\
  1 < 1 + eta / T * (/ INR (S n) - delta * 1).
Proof.
  intros HT Heta Hd HcD HbD Hr.
  assert (Hr' : delta < / INR (S n) / 1) by (unfold Rdiv; rewrite Rinv_1, Rmult_1_r; exact Hr).
  destruct (repeller_explicit_radius n (2 * n + 1) Ccross D kron T eta HT Heta
              (centered_values n _ Ccross D (fun j _ => Ccross_centered n j) HcD) (/ INR (S n)) 1 delta Rlt_0_1 Hd
              (Ccross_coercive n) (Ccross_unit n) HbD (kron_is_identity n) Hr')
    as [Hfix [Hder [Heig Hgt]]].
  split; [exact Hfix | split; [exact Heig | exact Hgt]].
Qed.

(* (7) the regular simplex: d+1 regions in R^d, d = n+1, the fewest that can fill the space *)
Lemma kron_sym (i j : nat) : kron i j = kron j i.
Proof. unfold kron. rewrite Nat.eqb_sym. reflexivity. Qed.

Lemma kron_col_sum (m j : nat) : (j <= m)%nat -> sum_f_R0 (fun k => kron k j) m = 1.
Proof.
  intro Hj. rewrite <- (kron_sum (fun _ => 1) m j Hj).
  apply fdg_sum_f_R0_ext. intros k Hk. rewrite (kron_sym k j). ring.
Qed.

Section Simplex.
Variable n : nat.

Definition dS : R := INR (S n).
Definition sS : R := sqrt (dS + 1).
Definition kS : R := sqrt ((dS + 1) / dS).
Definition bS : R := (1 - / sS) / dS.

(* vertex k <= n is kS (e_k - bS 1); vertex n+1 (and beyond) is -(kS/sS) 1 *)
Definition Csimp (k j : nat) : R :=
  if Nat.leb j n then kS * (if Nat.leb k n then kron k j - bS else - / sS) else 0.

Lemma dS_pos : 0 < dS.
Proof. unfold dS. apply lt_0_INR. lia. Qed.

Lemma sS_pos : 0 < sS.
Proof. unfold sS. apply sqrt_lt_R0. pose proof dS_pos. lra. Qed.

Lemma sS_sq : sS * sS = dS + 1.
Proof. unfold sS. apply sqrt_sqrt. pose proof dS_pos. lra. Qed.

Lemma dS_neq : dS <> 0.
Proof. apply Rgt_not_eq. exact dS_pos. Qed.

Lemma sS_neq : sS <> 0.
Proof. apply Rgt_not_eq. exact sS_pos. Qed.

Lemma dS1_neq : dS + 1 <> 0.
Proof. apply Rgt_not_eq. pose proof dS_pos. lra. Qed.

Lemma kS_sq : kS * kS = (dS + 1) / dS.
Proof.
  unfold kS. apply sqrt_sqrt. pose proof dS_pos.
  apply Rlt_le. apply Rdiv_lt_0_compat; lra.
Qed.

Lemma bS_d : dS * bS = 1 - / sS.
Proof. unfold bS. field; repeat split; auto using sS_neq, dS_neq, dS1_neq. Qed.

Lemma invs_sq : / sS * / sS = / (dS + 1).
Proof.
  rewrite <- sS_sq. field; repeat split; auto using sS_neq, dS_neq, dS1_neq.
Qed.

Lemma kS_invs_sq : kS * kS * (/ sS * / sS) = / dS.
Proof.
  rewrite kS_sq, invs_sq. pose proof dS_pos.
  field; repeat split; auto using sS_neq, dS_neq, dS1_neq.
Qed.

Lemma kS_beta : kS * kS * (bS * (1 + / sS)) = / dS.
Proof.
  assert (E : bS * (1 + / sS) = (1 - / sS * / sS) / dS).
  { unfold bS. pose proof dS_pos. field; repeat split; auto using sS_neq, dS_neq, dS1_neq. }
  rewrite E, invs_sq, kS_sq. pose proof dS_pos.
  field; repeat split; auto using sS_neq, dS_neq, dS1_neq.
Qed.

Lemma simplex_identity : -2 * bS + dS * bS * bS + / sS * / sS = 0.
Proof.
  pose proof dS_pos as Hd.
  assert (Hu : / sS * / sS * (dS + 1) = 1).
  { rewrite invs_sq. field; repeat split; auto using sS_neq, dS_neq, dS1_neq. }
  assert (H : dS * (-2 * bS + dS * bS * bS + / sS * / sS) = 0).
  { replace (dS * (-2 * bS + dS * bS * bS + / sS * / sS))
      with (-2 * (dS * bS) + (dS * bS) * (dS * bS) + / sS * / sS * dS) by ring.
    rewrite bS_d. nra. }
  destruct (Rmult_integral _ _ H) as [H0 | H0]; [lra | exact H0].
Qed.

Lemma Csimp_low (k j : nat) : (k <= n)%nat -> (j <= n)%nat ->
  Csimp k j = kS * (kron k j - bS).
Proof.
  intros Hk Hj. unfold Csimp.
  replace (Nat.leb j n) with true by (symmetry; apply Nat.leb_le; exact Hj).
  replace (Nat.leb k n) with true by (symmetry; apply Nat.leb_le; exact Hk).
  reflexivity.
Qed.

Lemma Csimp_high (k j : nat) : (n < k)%nat -> (j <= n)%nat ->
  Csimp k j = - (kS * / sS).
Proof.
  intros Hk Hj. unfold Csimp.
  replace (Nat.leb j n) with true by (symmetry; apply Nat.leb_le; exact Hj).
  replace (Nat.leb k n) with false by (symmetry; apply Nat.leb_gt; exact Hk).
  ring.
Qed.

Lemma rdot_Csimp_low (k : nat) (x : nat -> R) : (k <= n)%nat ->
  rdot n (Csimp k) x = kS * (x k - bS * sum_f_R0 x n).
Proof.
  intro Hk. unfold rdot.
  transitivity (sum_f_R0 (fun j => kS * (kron k j * x j) - (kS * bS) * x j) n).
  - apply fdg_sum_f_R0_ext. intros j Hj. rewrite (Csimp_low k j Hk Hj). ring.
  - rewrite fdg_sum_f_R0_minus, fdg_sum_f_R0_scal, fdg_sum_f_R0_scal, (kron_sum x n k Hk). ring.
Qed.

Lemma rdot_Csimp_high (k : nat) (x : nat -> R) : (n < k)%nat ->
  rdot n (Csimp k) x = - (kS * / sS) * sum_f_R0 x n.
Proof.
  intro Hk. unfold rdot. rewrite <- fdg_sum_f_R0_scal.
  apply fdg_sum_f_R0_ext. intros j Hj. rewrite (Csimp_high k j Hk Hj). reflexivity.
Qed.

Lemma Csimp_row_sum_low (k : nat) : (k <= n)%nat ->
  sum_f_R0 (Csimp k) n = kS * / sS.
Proof.
  intro Hk.
  transitivity (rdot n (Csimp k) (fun _ => 1)).
  - unfold rdot. apply fdg_sum_f_R0_ext. intros j Hj. ring.
  - rewrite (rdot_Csimp_low k (fun _ => 1) Hk), sum_cte.
    fold dS. replace (1 - bS * (1 * dS)) with (1 - dS * bS) by ring.
    rewrite bS_d. ring.
Qed.

Lemma Csimp_row_sum_high (k : nat) : (n < k)%nat ->
  sum_f_R0 (Csimp k) n = - (kS * / sS) * dS.
Proof.
  intro Hk.
  transitivity (rdot n (Csimp k) (fun _ => 1)).
  - unfold rdot. apply fdg_sum_f_R0_ext. intros j Hj. ring.
  - rewrite (rdot_Csimp_high k (fun _ => 1) Hk), sum_cte. fold dS. ring.
Qed.

(* centered: the d+1 vertices sum to zero, in every coordinate *)
Theorem Csimp_centered (j : nat) : sum_f_R0 (fun k => Csimp k j) (S n) = 0.
Proof.
  destruct (Compare_dec.le_lt_dec j n) as [Hj | Hj].
  - rewrite tech5.
    rewrite (Csimp_high (S n) j (Nat.lt_succ_diag_r n) Hj).
    assert (E : sum_f_R0 (fun k => Csimp k j) n = kS * (1 - bS * dS)).
    { transitivity (sum_f_R0 (fun k => kS * kron k j - kS * bS) n).
      - apply fdg_sum_f_R0_ext. intros k Hk. rewrite (Csimp_low k j Hk Hj). ring.
      - rewrite fdg_sum_f_R0_minus, fdg_sum_f_R0_scal, (kron_col_sum n j Hj), sum_cte.
        fold dS. ring. }
    rewrite E. replace (1 - bS * dS) with (1 - dS * bS) by ring. rewrite bS_d. ring.
  - apply sum_f_R0_all_zero. intros k Hk. unfold Csimp.
    replace (Nat.leb j n) with false by (symmetry; apply Nat.leb_gt; exact Hj).
    reflexivity.
Qed.

(* tight frame: sum_k <C_k, x>^2 = kS^2 |x|^2, i.e. Sigma_C is a multiple of I *)
Theorem Csimp_tight (x : nat -> R) :
  sum_f_R0 (fun k => rdot n (Csimp k) x * rdot n (Csimp k) x) (S n) = kS * kS * rnsq n x.
Proof.
  set (sg := sum_f_R0 x n).
  rewrite tech5.
  rewrite (rdot_Csimp_high (S n) x (Nat.lt_succ_diag_r n)). fold sg.
  assert (E : sum_f_R0 (fun k => rdot n (Csimp k) x * rdot n (Csimp k) x) n
              = kS * kS * rnsq n x - 2 * kS * kS * bS * sg * sg + kS * kS * bS * bS * sg * sg * dS).
  { transitivity (sum_f_R0 (fun k => kS * kS * (x k * x k) - (2 * kS * kS * bS * sg) * x k
                                      + kS * kS * bS * bS * sg * sg) n).
    - apply fdg_sum_f_R0_ext. intros k Hk. rewrite (rdot_Csimp_low k x Hk). fold sg. ring.
    - rewrite fdg_sum_f_R0_plus, fdg_sum_f_R0_minus, fdg_sum_f_R0_scal, fdg_sum_f_R0_scal, sum_cte.
      fold sg. fold dS. unfold rnsq, rdot. ring. }
  rewrite E.
  pose proof simplex_identity as Hi.
  assert (Hk : kS * kS * sg * sg * (-2 * bS + dS * bS * bS + / sS * / sS) = 0)
    by (rewrite Hi; ring).
  replace (kS * kS * rnsq n x - 2 * kS * kS * bS * sg * sg + kS * kS * bS * bS * sg * sg * dS
           + - (kS * / sS) * sg * (- (kS * / sS) * sg))
    with (kS * kS * rnsq n x + kS * kS * sg * sg * (-2 * bS + dS * bS * bS + / sS * / sS))
    by ring.
  rewrite Hk. ring.
Qed.

(* regular: unit vertices, and every pair of distinct vertices has inner product -1/d *)
Theorem Csimp_unit (k : nat) : rnsq n (Csimp k) = 1.
Proof.
  unfold rnsq.
  destruct (Compare_dec.le_lt_dec k n) as [Hk | Hk].
  - rewrite (rdot_Csimp_low k (Csimp k) Hk), (Csimp_row_sum_low k Hk).
    rewrite (Csimp_low k k Hk Hk). unfold kron. rewrite Nat.eqb_refl.
    replace (kS * (kS * (1 - bS) - bS * (kS * / sS)))
      with (kS * kS - kS * kS * (bS * (1 + / sS))) by ring.
    rewrite kS_beta, kS_sq. pose proof dS_pos.
    field; repeat split; auto using sS_neq, dS_neq, dS1_neq.
  - rewrite (rdot_Csimp_high k (Csimp k) Hk), (Csimp_row_sum_high k Hk).
    replace (- (kS * / sS) * (- (kS * / sS) * dS)) with (kS * kS * (/ sS * / sS) * dS) by ring.
    rewrite kS_invs_sq. pose proof dS_pos.
    field; repeat split; auto using sS_neq, dS_neq, dS1_neq.
Qed.

Lemma Csimp_pair_low_low (i k : nat) : (i <= n)%nat -> (k <= n)%nat -> i <> k ->
  rdot n (Csimp i) (Csimp k) = - / dS.
Proof.
  intros Hi Hk Hik.
  rewrite (rdot_Csimp_low i (Csimp k) Hi), (Csimp_row_sum_low k Hk), (Csimp_low k i Hk Hi).
  assert (Z : kron k i = 0).
  { unfold kron. destruct (Nat.eqb k i) eqn:E; [apply Nat.eqb_eq in E; lia | reflexivity]. }
  rewrite Z.
  replace (kS * (kS * (0 - bS) - bS * (kS * / sS))) with (- (kS * kS * (bS * (1 + / sS)))) by ring.
  rewrite kS_beta. reflexivity.
Qed.

Lemma Csimp_pair_low_top (i : nat) : (i <= n)%nat ->
  rdot n (Csimp i) (Csimp (S n)) = - / dS.
Proof.
  intro Hi.
  rewrite (rdot_Csimp_low i (Csimp (S n)) Hi), (Csimp_row_sum_high (S n) (Nat.lt_succ_diag_r n)),
          (Csimp_high (S n) i (Nat.lt_succ_diag_r n) Hi).
  replace (kS * (- (kS * / sS) - bS * (- (kS * / sS) * dS)))
    with (kS * kS * / sS * (dS * bS - 1)) by ring.
  rewrite bS_d.
  replace (kS * kS * / sS * (1 - / sS - 1)) with (- (kS * kS * (/ sS * / sS))) by ring.
  rewrite kS_invs_sq. reflexivity.
Qed.

Theorem Csimp_regular (i k : nat) : (i <= S n)%nat -> (k <= S n)%nat -> i <> k ->
  rdot n (Csimp i) (Csimp k) = - / dS.
Proof.
  intros Hi Hk Hik.
  destruct (Compare_dec.le_lt_dec i n) as [Hi' | Hi'];
  destruct (Compare_dec.le_lt_dec k n) as [Hk' | Hk'].
  - exact (Csimp_pair_low_low i k Hi' Hk' Hik).
  - assert (k = S n) by lia. subst k. exact (Csimp_pair_low_top i Hi').
  - assert (i = S n) by lia. subst i. rewrite rdot_sym. exact (Csimp_pair_low_top k Hk').
  - lia.
Qed.

Lemma Csimp_coercive (x : nat -> R) :
  / dS * rnsq n x
  <= / Nr (S n) * sum_f_R0 (fun k => rdot n (Csimp k) x * rdot n (Csimp k) x) (S n).
Proof.
  rewrite Csimp_tight, kS_sq.
  assert (EN : Nr (S n) = dS + 1) by (unfold Nr, dS; rewrite (S_INR (S n)); reflexivity).
  rewrite EN. pose proof dS_pos.
  right. field; repeat split; auto using sS_neq, dS_neq, dS1_neq.
Qed.

Lemma Csimp_bound (k : nat) : rnsq n (Csimp k) <= 1 * 1.
Proof. rewrite Csimp_unit. right. ring. Qed.

End Simplex.

(* Observacion 8 at the paper's own witness: the regular simplex, d+1 unit vertices in R^d,
   d = n+1. Sigma_C = I/d, so rstar = 1/d, with the FEWEST regions that can fill the space;
   at d = 1 the vertices are exactly Observacion 7's C = +1, -1 *)
Theorem regular_simplex_repels (n : nat) (D : nat -> nat -> R) (T eta delta : R) :
  0 < T -> 0 < eta -> 0 <= delta ->
  (forall i, (i <= n)%nat -> sum_f_R0 (fun k => D k i) (S n) = 0) ->
  (forall k, rnsq n (D k) <= delta * delta) ->
  delta < / INR (S n) ->
  (forall i, (i <= n)%nat -> field n (S n) (Csimp n) D kron T origin i = 0) /\
  (forall u v alpha beta,
     0 < rnsq n u + rnsq n v ->
     (forall i, (i <= n)%nat -> DF n (S n) (Csimp n) D (Qw n kron) T eta u i = alpha * u i - beta * v i) ->
     (forall i, (i <= n)%nat -> DF n (S n) (Csimp n) D (Qw n kron) T eta v i = beta * u i + alpha * v i) ->
     (1 + eta / T * (/ INR (S n) - delta * 1)) * (1 + eta / T * (/ INR (S n) - delta * 1))
       <= alpha * alpha + beta * beta) /\
  1 < 1 + eta / T * (/ INR (S n) - delta * 1).
Proof.
  intros HT Heta Hd HcD HbD Hr.
  assert (Hr' : delta < / INR (S n) / 1) by (unfold Rdiv; rewrite Rinv_1, Rmult_1_r; exact Hr).
  destruct (repeller_explicit_radius n (S n) (Csimp n) D kron T eta HT Heta
              (centered_values n _ (Csimp n) D (fun j _ => Csimp_centered n j) HcD) (/ INR (S n)) 1 delta Rlt_0_1 Hd
              (Csimp_coercive n) (Csimp_bound n) HbD (kron_is_identity n) Hr')
    as [Hfix [Hder [Heig Hgt]]].
  split; [exact Hfix | split; [exact Heig | exact Hgt]].
Qed.

Lemma simplex_d1_is_obs7 : Csimp 0 0 0 = 1 /\ Csimp 0 1 0 = -1.
Proof.
  assert (Hd : dS 0 = 1) by (unfold dS; simpl; reflexivity).
  assert (Hs : sS 0 * sS 0 = 2) by (rewrite sS_sq, Hd; ring).
  assert (Hk : kS 0 * kS 0 = 2) by (rewrite kS_sq, Hd; field).
  assert (Hsp : 0 < sS 0) by apply sS_pos.
  assert (Hkp : 0 < kS 0) by (unfold kS; apply sqrt_lt_R0; rewrite Hd; lra).
  assert (Hks : kS 0 = sS 0) by (unfold kS, sS; rewrite Hd; f_equal; field).
  split.
  - rewrite (Csimp_low 0 0 0 (le_n 0) (le_n 0)). unfold kron, bS. simpl Nat.eqb. rewrite Hd, Hks.
    field_simplify; [lra | lra].
  - rewrite (Csimp_high 0 1 0 (Nat.lt_0_1) (le_n 0)). rewrite Hks.
    field. lra.
Qed.

(* (8) Observacion 8 read in Definition 1's own primitives, C_i := W_k e_i, V_i := W_v e_i.
   The fixed point needs sum_i V_i = W_v (sum_i e_i) = 0: a condition on the VALUE reading and
   the environment only, never on W_k (values_centered_iff). A centered environment,
   sum_i e_i = 0, gives it for EVERY W_v (centered_environment_centers_values). The
   perturbation radius is how far the value reading is from the key reading, times how far
   the regions reach: |W_v - W_k| max|e_i| < rstar *)
Section Regions.
Variables n m R_ : nat.            (* comparison coordinates 0..n, environment 0..m *)
Variable e : nat -> nat -> R.      (* region k is e k *)
Variables Wk Wv W : nat -> nat -> R.
Variables T eta : R.
Hypothesis T_pos : 0 < T.
Hypothesis eta_pos : 0 < eta.

Definition rmv (A : nat -> nat -> R) (x : nat -> R) (i : nat) : R :=
  sum_f_R0 (fun j => A i j * x j) m.
Definition esum (j : nat) : R := sum_f_R0 (fun k => e k j) R_.
Definition Ce (k : nat) : nat -> R := rmv Wk (e k).
Definition Ve (k : nat) : nat -> R := rmv Wv (e k).
Definition De (k : nat) : nat -> R := fun i => Ve k i - Ce k i.

Lemma values_are_C_plus_D (k i : nat) : Vrad Ce De k i = Ve k i.
Proof. unfold Vrad, De. ring. Qed.

(* summing the readings is reading the sum *)
Lemma sum_of_readings (A : nat -> nat -> R) (i : nat) :
  sum_f_R0 (fun k => rmv A (e k) i) R_ = rmv A esum i.
Proof.
  unfold rmv, esum.
  rewrite (rsum_swap (fun k j => A i j * e k j) R_ m).
  apply fdg_sum_f_R0_ext. intros j Hj. rewrite fdg_sum_f_R0_scal. reflexivity.
Qed.

Theorem values_centered_iff :
  (forall i, (i <= n)%nat -> sum_f_R0 (fun k => Vrad Ce De k i) R_ = 0)
  <-> (forall i, (i <= n)%nat -> rmv Wv esum i = 0).
Proof.
  assert (E : forall i, sum_f_R0 (fun k => Vrad Ce De k i) R_ = rmv Wv esum i).
  { intro i. rewrite <- (sum_of_readings Wv i).
    apply fdg_sum_f_R0_ext. intros k Hk. apply values_are_C_plus_D. }
  split; intros H i Hi; [rewrite <- E | rewrite E]; apply H; exact Hi.
Qed.

Theorem centered_environment_centers_values :
  (forall j, esum j = 0) -> forall i, (i <= n)%nat -> rmv Wv esum i = 0.
Proof.
  intros He i Hi. unfold rmv.
  apply sum_f_R0_all_zero. intros j Hj. rewrite He. ring.
Qed.

Variables ell c mu eps : R.
Hypothesis c_pos : 0 < c.
Hypothesis mu_nn : 0 <= mu.
Hypothesis eps_nn : 0 <= eps.
Hypothesis value_reading_kills_the_sum : forall i, (i <= n)%nat -> rmv Wv esum i = 0.
Hypothesis coercive : forall x, ell * rnsq n x
  <= / Nr R_ * sum_f_R0 (fun k => rdot n (Ce k) x * rdot n (Ce k) x) R_.
Hypothesis C_bound : forall k, rnsq n (Ce k) <= c * c.
(* |(W_v - W_k) x| <= mu |x| and |e_k| <= eps *)
Hypothesis reading_gap : forall x, rnsq n (fun i => rmv Wv x i - rmv Wk x i) <= mu * mu * rnsq m x.
Hypothesis regions_bound : forall k, rnsq m (e k) <= eps * eps.

Lemma De_bound (k : nat) : rnsq n (De k) <= (mu * eps) * (mu * eps).
Proof.
  unfold De, Ve, Ce.
  apply Rle_trans with (mu * mu * rnsq m (e k)); [apply reading_gap |].
  replace (mu * eps * (mu * eps)) with (mu * mu * (eps * eps)) by ring.
  apply Rmult_le_compat_l; [apply Rmult_le_pos; assumption | apply regions_bound].
Qed.

(* Observacion 8 from the field's primitives: W_q = I, W_v (sum_i e_i) = 0, and
   |W_v - W_k| max|e_k| < rstar = ell / c *)
Theorem repeller_from_regions :
  (forall x i, (i <= n)%nat -> Qw n W x i = x i) ->
  mu * eps < ell / c ->
  (forall i, (i <= n)%nat -> field n R_ Ce De W T origin i = 0) /\
  (forall u v alpha beta,
     0 < rnsq n u + rnsq n v ->
     (forall i, (i <= n)%nat -> DF n R_ Ce De (Qw n W) T eta u i = alpha * u i - beta * v i) ->
     (forall i, (i <= n)%nat -> DF n R_ Ce De (Qw n W) T eta v i = beta * u i + alpha * v i) ->
     (1 + eta / T * (ell - mu * eps * c)) * (1 + eta / T * (ell - mu * eps * c))
       <= alpha * alpha + beta * beta) /\
  1 < 1 + eta / T * (ell - mu * eps * c).
Proof.
  intros Hid Hr.
  destruct (repeller_explicit_radius n R_ Ce De W T eta T_pos eta_pos
              (proj2 values_centered_iff value_reading_kills_the_sum)
              ell c (mu * eps) c_pos (Rmult_le_pos _ _ mu_nn eps_nn)
              coercive C_bound De_bound Hid Hr)
    as [Hfix [Hder [Heig Hgt]]].
  split; [exact Hfix | split; [exact Heig | exact Hgt]].
Qed.

End Regions.

(* (9) a joint explicit radius in (W_q, W_k, W_v). Reference keys C0 with ell and c; the
   actual keys are C0 + E with |E_k| <= eps (the key reading moved), the values V are centered
   with |V_k - C0_k| <= delta, and |W_q x - x| <= omega |x|. Then every eigenvalue has modulus
   >= 1 + (eta/T) jmargin, jmargin = ell - 2 c eps - (delta+eps)(c+eps) - (c+delta+2eps)(c+eps) omega.
   At eps = 0 it is repeller_near_identity's margin. T is free. *)
Lemma rdot_le_from_squares (n : nat) (x y : nat -> R) (a b : R) :
  0 <= a -> 0 <= b -> rnsq n x <= a * a -> rnsq n y <= b * b -> rdot n x y <= a * b.
Proof.
  intros Ha Hb Hx Hy.
  pose proof (rcauchy_schwarz n x y) as Hcs.
  pose proof (rnsq_nonneg n x) as Hx0. pose proof (rnsq_nonneg n y) as Hy0.
  assert (Hp : rnsq n x * rnsq n y <= (a * a) * (b * b)) by (apply Rmult_le_compat; assumption).
  assert (Hab : 0 <= a * b) by (apply Rmult_le_pos; assumption).
  destruct (Rle_lt_dec (rdot n x y) (a * b)) as [Hok | Hlt]; [exact Hok |].
  exfalso.
  assert ((a * b) * (a * b) < rdot n x y * rdot n x y) by nra.
  lra.
Qed.

Lemma rnsq_add_le (n : nat) (x y : nat -> R) (a b : R) :
  0 <= a -> 0 <= b -> rnsq n x <= a * a -> rnsq n y <= b * b ->
  rnsq n (fun i => x i + y i) <= (a + b) * (a + b).
Proof.
  intros Ha Hb Hx Hy.
  assert (E : rnsq n (fun i => x i + y i) = rnsq n x + 2 * rdot n x y + rnsq n y).
  { unfold rnsq. rewrite rdot_add_l, rdot_add_r, rdot_add_r, (rdot_sym n y x). ring. }
  rewrite E.
  pose proof (rdot_le_from_squares n x y a b Ha Hb Hx Hy). nra.
Qed.

Lemma rnsq_opp (n : nat) (x : nat -> R) : rnsq n (fun i => - x i) = rnsq n x.
Proof. unfold rnsq, rdot. apply fdg_sum_f_R0_ext. intros i Hi. ring. Qed.

Lemma coercive_shift (n R_ : nat) (C0 E : nat -> nat -> R) (ell c eps : R) :
  0 <= c -> 0 <= eps ->
  (forall x, ell * rnsq n x
     <= / Nr R_ * sum_f_R0 (fun k => rdot n (C0 k) x * rdot n (C0 k) x) R_) ->
  (forall k, rnsq n (C0 k) <= c * c) ->
  (forall k, rnsq n (E k) <= eps * eps) ->
  forall x, (ell - 2 * c * eps) * rnsq n x
     <= / Nr R_ * sum_f_R0 (fun k => rdot n (fun i => C0 k i + E k i) x
                                      * rdot n (fun i => C0 k i + E k i) x) R_.
Proof.
  intros Hc He Hco HC HE x.
  pose proof (rnsq_nonneg n x) as Hx0.
  assert (Hk : forall k, rdot n (C0 k) x * rdot n (C0 k) x - 2 * c * eps * rnsq n x
                 <= rdot n (fun i => C0 k i + E k i) x * rdot n (fun i => C0 k i + E k i) x).
  { intro k. rewrite rdot_add_l.
    set (a := rdot n (C0 k) x). set (b := rdot n (E k) x).
    assert (Ha : a * a <= c * c * rnsq n x).
    { apply Rle_trans with (rnsq n (C0 k) * rnsq n x); [apply rcauchy_schwarz |].
      apply Rmult_le_compat_r; [exact Hx0 | apply HC]. }
    assert (Hb : b * b <= eps * eps * rnsq n x).
    { apply Rle_trans with (rnsq n (E k) * rnsq n x); [apply rcauchy_schwarz |].
      apply Rmult_le_compat_r; [exact Hx0 | apply HE]. }
    pose proof (prod_lower_from_squares a b c eps (rnsq n x) Hc He Hx0 Ha Hb) as Hab.
    assert (Hbb : 0 <= b * b) by nra.
    nra. }
  assert (Hs : sum_f_R0 (fun k => rdot n (C0 k) x * rdot n (C0 k) x - 2 * c * eps * rnsq n x) R_
               <= sum_f_R0 (fun k => rdot n (fun i => C0 k i + E k i) x
                                      * rdot n (fun i => C0 k i + E k i) x) R_).
  { apply sum_Rle. intros k Hk'. apply Hk. }
  rewrite fdg_sum_f_R0_minus, sum_cte in Hs.
  assert (HN : 0 < / Nr R_) by (apply Rinv_0_lt_compat; apply Nr_pos).
  pose proof (Hco x) as H0.
  assert (Hm : / Nr R_ * (sum_f_R0 (fun k => rdot n (C0 k) x * rdot n (C0 k) x) R_
                          - 2 * c * eps * rnsq n x * INR (S R_))
               <= / Nr R_ * sum_f_R0 (fun k => rdot n (fun i => C0 k i + E k i) x
                                                * rdot n (fun i => C0 k i + E k i) x) R_)
    by (apply Rmult_le_compat_l; [lra | exact Hs]).
  assert (EN : / Nr R_ * (2 * c * eps * rnsq n x * INR (S R_)) = 2 * c * eps * rnsq n x).
  { unfold Nr. pose proof (Nr_pos R_) as HP. unfold Nr in HP. field. lra. }
  assert (Hsplit : / Nr R_ * (sum_f_R0 (fun k => rdot n (C0 k) x * rdot n (C0 k) x) R_
                              - 2 * c * eps * rnsq n x * INR (S R_))
                   = / Nr R_ * sum_f_R0 (fun k => rdot n (C0 k) x * rdot n (C0 k) x) R_
                     - / Nr R_ * (2 * c * eps * rnsq n x * INR (S R_))) by ring.
  rewrite Hsplit, EN in Hm. lra.
Qed.

Definition jmargin (ell c delta eps omega : R) : R :=
  ell - 2 * c * eps - (delta + eps) * (c + eps) - (c + delta + 2 * eps) * (c + eps) * omega.

Theorem repeller_joint_radius (n R_ : nat) (C0 E V W : nat -> nat -> R)
    (T eta ell c delta eps omega : R) :
  0 < T -> 0 < eta -> 0 < c -> 0 <= delta -> 0 <= eps -> 0 <= omega ->
  (forall i, (i <= n)%nat -> sum_f_R0 (fun k => V k i) R_ = 0) ->
  (forall x, ell * rnsq n x
     <= / Nr R_ * sum_f_R0 (fun k => rdot n (C0 k) x * rdot n (C0 k) x) R_) ->
  (forall k, rnsq n (C0 k) <= c * c) ->
  (forall k, rnsq n (E k) <= eps * eps) ->
  (forall k, rnsq n (fun i => V k i - C0 k i) <= delta * delta) ->
  (forall x, rnsq n (fun i => Qw n W x i - x i) <= omega * omega * rnsq n x) ->
  0 < jmargin ell c delta eps omega ->
  let Ck := fun k i => C0 k i + E k i in
  let Dk := fun k i => V k i - C0 k i - E k i in
  (forall i, (i <= n)%nat -> field n R_ Ck Dk W T origin i = 0) /\
  (forall k i, Vrad Ck Dk k i = V k i) /\
  (forall u v alpha beta,
     0 < rnsq n u + rnsq n v ->
     (forall i, (i <= n)%nat -> DF n R_ Ck Dk (Qw n W) T eta u i = alpha * u i - beta * v i) ->
     (forall i, (i <= n)%nat -> DF n R_ Ck Dk (Qw n W) T eta v i = beta * u i + alpha * v i) ->
     (1 + eta / T * jmargin ell c delta eps omega) * (1 + eta / T * jmargin ell c delta eps omega)
       <= alpha * alpha + beta * beta) /\
  1 < 1 + eta / T * jmargin ell c delta eps omega.
Proof.
  intros HT Heta Hc Hd He Hw HV Hco HC HE HD Hclose Hm Ck Dk.
  assert (HVr : forall k i, Vrad Ck Dk k i = V k i) by (intros k i; unfold Vrad, Ck, Dk; ring).
  assert (HcV : forall i, (i <= n)%nat -> sum_f_R0 (fun k => Vrad Ck Dk k i) R_ = 0).
  { intros i Hi. rewrite <- (HV i Hi). apply fdg_sum_f_R0_ext. intros k Hk. apply HVr. }
  assert (HCk : forall k, rnsq n (Ck k) <= (c + eps) * (c + eps)).
  { intro k. apply rnsq_add_le; [lra | exact He | apply HC | apply HE]. }
  assert (HDk : forall k, rnsq n (Dk k) <= (delta + eps) * (delta + eps)).
  { intro k.
    assert (EDk : Dk k = fun i => (V k i - C0 k i) + - E k i)
      by (unfold Dk; reflexivity).
    rewrite EDk. apply rnsq_add_le; [exact Hd | exact He | apply HD |].
    rewrite (rnsq_opp n (E k)). apply HE. }
  assert (Hcok : forall x, (ell - 2 * c * eps) * rnsq n x
             <= / Nr R_ * sum_f_R0 (fun k => rdot n (Ck k) x * rdot n (Ck k) x) R_).
  { intro x. exact (coercive_shift n R_ C0 E ell c eps (Rlt_le _ _ Hc) He Hco HC HE x). }
  assert (Em : rmargin (ell - 2 * c * eps) (c + eps) (delta + eps) omega
               = jmargin ell c delta eps omega) by (unfold rmargin, jmargin; ring).
  rewrite <- Em in Hm |- *.
  destruct (repeller_near_identity n R_ Ck Dk W T eta HT Heta HcV
              (ell - 2 * c * eps) (c + eps) (delta + eps) ltac:(lra) ltac:(lra)
              Hcok HCk HDk omega Hw Hclose Hm)
    as [Hfix [Hder [Heig Hgt]]].
  split; [exact Hfix | split; [exact HVr | split; [exact Heig | exact Hgt]]].
Qed.

(* ---- (10) how many regions a positive margin needs: R >= d+1 (2026-10-25) ----
   At p = 0 the derivative is M x = (1/N) sum_k V_k <C_k, W_q x> (Definition 2: the
   valences vanish, Z(C) = N), so <x, M x> = (1/N) sum_k <x, V_k> <C_k, W_q x>. A positive
   margin makes this form coercive (form_lower_bound). If R <= d, the R-1 equations
   <x, V_k> = 0 (k < R_) in d unknowns have a nonzero solution (by elimination), and
   sum_k V_k = 0 makes x orthogonal to the last value too; then <x, M x> = 0 < margin |x|^2.
   No rank theory: the elimination is an induction on the number of unknowns. The simplex
   (regular_simplex_repels, R = d+1) shows the bound is attained. *)

(* ---- fewer equations than unknowns: a nonzero solution, by elimination ---- *)

Lemma rdot_lincomb (n : nat) (a b y : nat -> R) (s : R) :
  rdot n (fun j => a j - s * b j) y = rdot n a y - s * rdot n b y.
Proof.
  unfold rdot. induction n as [|n IH]; simpl; [ring | rewrite IH; ring].
Qed.

Lemma find_pivot (f : nat -> R) (m : nat) :
  (exists r, (r < m)%nat /\ f r <> 0) \/ (forall r, (r < m)%nat -> f r = 0).
Proof.
  induction m as [|m IH].
  - right. intros r Hr. lia.
  - destruct IH as [[r [Hr Hf]] | Hall].
    + left. exists r. split; [lia | exact Hf].
    + destruct (Req_dec (f m) 0) as [H0 | H0].
      * right. intros r Hr. destruct (Nat.eq_dec r m) as [-> | Hne]; [exact H0 |].
        apply Hall. lia.
      * left. exists m. split; [lia | exact H0].
Qed.

Definition swap_row (r0 m r : nat) : nat := if Nat.eqb r r0 then (m - 1)%nat else r.

Lemma swap_row_pivot (r0 m : nat) : swap_row r0 m r0 = (m - 1)%nat.
Proof. unfold swap_row. rewrite Nat.eqb_refl. reflexivity. Qed.

Lemma swap_row_other (r0 m r : nat) : r <> r0 -> swap_row r0 m r = r.
Proof.
  intro H. unfold swap_row. destruct (Nat.eqb_spec r r0); [contradiction | reflexivity].
Qed.

Definition elim_row (A : nat -> nat -> R) (r0 m piv r j : nat) : R :=
  A (swap_row r0 m r) j - A (swap_row r0 m r) piv / A r0 piv * A r0 j.

Lemma elim_row_dot (A : nat -> nat -> R) (r0 m piv r n : nat) (y : nat -> R) :
  rdot n (elim_row A r0 m piv r) y
  = rdot n (A (swap_row r0 m r)) y - A (swap_row r0 m r) piv / A r0 piv * rdot n (A r0) y.
Proof. unfold elim_row. apply rdot_lincomb. Qed.

Definition lift_sol (n : nat) (y a : nat -> R) (p : R) (j : nat) : R :=
  if Nat.leb j n then y j else - / p * rdot n a y.

Lemma lift_sol_dot (n : nat) (y a b : nat -> R) (p : R) :
  rdot (S n) b (lift_sol n y a p) = rdot n b y - b (S n) / p * rdot n a y.
Proof.
  unfold rdot at 1. rewrite tech5.
  assert (Ef : sum_f_R0 (fun j => b j * lift_sol n y a p j) n = rdot n b y).
  { unfold rdot. apply fdg_sum_f_R0_ext. intros j Hj. unfold lift_sol.
    replace (Nat.leb j n) with true by (symmetry; apply Nat.leb_le; exact Hj). reflexivity. }
  rewrite Ef. unfold lift_sol.
  replace (Nat.leb (S n) n) with false by (symmetry; apply Nat.leb_gt; lia).
  unfold Rdiv. ring.
Qed.

(* m homogeneous linear equations in the n+1 unknowns x 0 .. x n, with m <= n,
   have a solution that is not identically zero *)
Theorem underdetermined_has_nonzero_solution (n : nat) :
  forall (m : nat) (A : nat -> nat -> R), (m <= n)%nat ->
  exists x, (exists j, (j <= n)%nat /\ x j <> 0) /\
            (forall r, (r < m)%nat -> rdot n (A r) x = 0).
Proof.
  induction n as [|n IH]; intros m A Hm.
  - (* one unknown, no equations *)
    exists (fun _ => 1). split.
    + exists 0%nat. split; [lia | lra].
    + intros r Hr. lia.
  - destruct (find_pivot (fun r => A r (S n)) m) as [[r0 [Hr0 Hp]] | Hzero].
    + (* eliminate the last unknown with the pivot row r0 *)
      set (p := A r0 (S n)) in *.
      destruct (IH (m - 1)%nat (elim_row A r0 m (S n)) ltac:(lia)) as [y [[j0 [Hj0 Hy0]] Hy]].
      exists (lift_sol n y (A r0) p). split.
      * exists j0. split; [lia |]. unfold lift_sol.
        replace (Nat.leb j0 n) with true by (symmetry; apply Nat.leb_le; exact Hj0).
        exact Hy0.
      * intros r Hr. rewrite lift_sol_dot.
        destruct (Nat.eq_dec r r0) as [-> | Hne].
        -- fold p. field. exact Hp.
        -- destruct (Nat.eq_dec r (m - 1)) as [Hlast | Hnl].
           ++ (* the last row was moved into the pivot's slot *)
              pose proof (Hy r0 ltac:(lia)) as H.
              rewrite elim_row_dot, swap_row_pivot, <- Hlast in H. fold p in H. exact H.
           ++ pose proof (Hy r ltac:(lia)) as H.
              rewrite elim_row_dot, (swap_row_other r0 m r Hne) in H. fold p in H. exact H.
    + (* no equation sees the last unknown: take x = e_(S n) *)
      exists (fun j => kron (S n) j). split.
      * exists (S n). split; [lia |]. unfold kron. rewrite Nat.eqb_refl. lra.
      * intros r Hr. unfold rdot.
        rewrite (fdg_sum_f_R0_ext (fun j => A r j * kron (S n) j) (fun j => kron (S n) j * A r j))
          by (intros; ring).
        rewrite kron_sum by lia. apply Hzero. exact Hr.
Qed.

(* ---- a coercive form built from centered values needs at least d+1 regions ---- *)

Theorem coercive_centered_needs_d_plus_1 (n R_ : nat) (V : nat -> nat -> R)
    (g : nat -> (nat -> R) -> R) (s mu : R) :
  0 < mu ->
  (forall i, (i <= n)%nat -> sum_f_R0 (fun k => V k i) R_ = 0) ->
  (forall x, mu * rnsq n x <= s * sum_f_R0 (fun k => rdot n x (V k) * g k x) R_) ->
  (S n <= R_)%nat.
Proof.
  intros Hmu Hc Hco.
  destruct (Nat.le_gt_cases (S n) R_) as [ok | bad]; [exact ok | exfalso].
  destruct (underdetermined_has_nonzero_solution n R_ V ltac:(lia))
    as [x [[j0 [Hj0 Hx0]] Hx]].
  (* x is orthogonal to the first R_ values, and centering gives the last one *)
  assert (Hall : forall k, (k <= R_)%nat -> rdot n x (V k) = 0).
  { assert (Hsum : sum_f_R0 (fun k => rdot n (V k) x) R_ = 0).
    { unfold rdot. rewrite rsum_swap.
      apply sum_f_R0_all_zero. intros i Hi.
      rewrite (fdg_sum_f_R0_ext (fun k => V k i * x i) (fun k => x i * V k i)) by (intros; ring).
      rewrite (fdg_sum_f_R0_scal (fun k => V k i) (x i) R_). rewrite (Hc i Hi). ring. }
    intros k Hk. rewrite rdot_sym.
    destruct (Nat.eq_dec k R_) as [-> | Hne]; [| apply Hx; lia].
    destruct R_ as [|q]; [simpl in Hsum; exact Hsum |].
    rewrite tech5 in Hsum.
    rewrite (sum_f_R0_all_zero (fun k0 => rdot n (V k0) x) q) in Hsum
      by (intros k0 Hk0; apply Hx; lia).
    lra. }
  assert (Hz : sum_f_R0 (fun k => rdot n x (V k) * g k x) R_ = 0).
  { apply sum_f_R0_all_zero. intros k Hk. rewrite (Hall k Hk). ring. }
  pose proof (Hco x) as H. rewrite Hz, Rmult_0_r in H.
  assert (Hnn := rnsq_nonneg n x).
  assert (H0 : rnsq n x = 0).
  { assert (mu * rnsq n x <= 0) by exact H.
    destruct (Rle_lt_or_eq_dec 0 (rnsq n x) Hnn) as [Hpos | Heq]; [| lra].
    assert (0 < mu * rnsq n x) by (apply Rmult_lt_0_compat; assumption). lra. }
  unfold rnsq, rdot in H0.
  pose proof (rsum_nonneg_zero (fun i => x i * x i) n) as Hz0.
  assert (Hsq : forall i, (i <= n)%nat -> 0 <= x i * x i)
    by (intros i Hi; destruct (Rle_lt_dec 0 (x i)); nra).
  pose proof (Hz0 Hsq H0 j0 Hj0) as Hj. simpl in Hj.
  apply Hx0. destruct (Rle_lt_dec 0 (x j0)); nra.
Qed.

(* Observacion 8 in the paper's terms: a positive margin with sum_i V_i = 0 forces
   R = R_+1 >= d+1 = n+2 regions *)
Theorem positive_margin_needs_d_plus_1_regions (n R_ : nat) (C D : nat -> nat -> R)
    (Q : (nat -> R) -> (nat -> R)) (ell c delta omega : R) :
  0 <= c -> 0 <= delta -> 0 <= omega ->
  (forall x, ell * rnsq n x <= / Nr R_ * sum_f_R0 (fun k => rdot n (C k) x * rdot n (C k) x) R_) ->
  (forall k, rnsq n (C k) <= c * c) ->
  (forall k, rnsq n (D k) <= delta * delta) ->
  (forall x, rnsq n (fun i => Q x i - x i) <= omega * omega * rnsq n x) ->
  (forall i, (i <= n)%nat -> sum_f_R0 (fun k => Vrad C D k i) R_ = 0) ->
  0 < rmargin ell c delta omega ->
  (S n <= R_)%nat.
Proof.
  intros Hc Hd Hw Hco HC HD HQ HV Hm.
  apply (coercive_centered_needs_d_plus_1 n R_ (Vrad C D)
           (fun k x => rdot n (C k) (Q x)) (/ Nr R_) (rmargin ell c delta omega) Hm HV).
  intro x. rewrite <- dotp_region_lincomb.
  exact (form_lower_bound n R_ C D Q ell c delta omega Hc Hd Hw Hco HC HD HQ x).
Qed.
