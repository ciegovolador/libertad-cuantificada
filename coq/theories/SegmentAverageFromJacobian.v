(**********************************************************************)
(* SegmentAverageFromJacobian.v                                       *)
(*                                                                    *)
(* THE VECTOR FUNDAMENTAL THEOREM OF CALCULUS THAT THE LINK NEEDED,   *)
(* mechanized (2026-09-12).  JacobianBoundsOnBallGiveMonotoneCocoercive *)
(* .v took as its one analytic hypothesis `segment_average`: for every *)
(* pair in the ball there is a matrix Mbar = Sbar + Kbar with the      *)
(* pointwise Jacobian bounds and G x - G y = Mbar (x - y).  This file   *)
(* PROVES it (segment_average_from_jacobian) from derivative-level     *)
(* data:                                                              *)
(*   Hchain  : each coordinate t -> G(y + t d)_i is differentiable     *)
(*             with derivative sum_j DG(y + t d)_ij d_j (the chain      *)
(*             rule for the given Jacobian field DG);                  *)
(*   HDG_cont: the Jacobian is continuous along segments;              *)
(*   G_ext   : G respects pointwise equality of its argument;          *)
(*   S_lo/S_hi/K_bound: mu I <= sym DG(z) <= L I and |antisym DG(z)|   *)
(*             <= kappa for z in the ball.                             *)
(* Route: Coq.Reals' Riemann integral.  Mbar_ij := int_0^1 DG_ij along  *)
(* the segment (continuity_implies_RiemannInt); the coordinate         *)
(* function is a C1_fun whose derivative is dphi BY CONVERSION (the     *)
(* derivable structure carries the value), so FTC_Riemann gives         *)
(* G(x)_i - G(y)_i = int dphi_i = sum_j Mbar_ij d_j (RiemannInt_sum,     *)
(* linearity over finite sums by induction on RiemannInt_P13).          *)
(* The ball is convex along the segment (segpt_in_ball, an exact          *)
(* identity plus nra), so the pointwise bounds hold on (0,1) and pass   *)
(* to the integrals by RiemannInt_P19 (qform_Sbar / dotp_Kbar express    *)
(* the bilinear forms of Sbar, Kbar as integrals of the pointwise ones,  *)
(* int_form).  Kbar's operator bound uses the w-trick: <w, Kbar v> <=    *)
(* kappa |v||w| for every w, then w := Kbar v.                            *)
(*                                                                    *)
(* What is now the ONLY hand fact in the la estabilidad rapida-local chain: that the    *)
(* explicit softmax pseudo-gradient has the Jacobian field DG written   *)
(* in analysis/delay_general_softmax.py (chain rule through exp), and   *)
(* a Lipschitz constant for it on the ball (L_DG <= 16 R_c^3).           *)
(* No axioms: extensionality of G is a hypothesis, not funext.          *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Coq.Reals.RiemannInt.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Require Import Libertad.BanachOnInvariantBall.
Open Scope R_scope.

(* ---- finite sums of continuous functions are continuous ---- *)
Lemma continuity_sum (f : nat -> R -> R) (m : nat) :
  (forall j, (j <= m)%nat -> continuity (f j)) ->
  continuity (fun t => sum_f_R0 (fun j => f j t) m).
Proof.
  induction m as [| m IH]; intro H.
  - simpl. exact (H 0%nat (le_n 0)).
  - simpl. apply continuity_plus.
    + apply IH. intros j Hj. apply H. lia.
    + apply H. lia.
Qed.

Lemma continuity_scal (f : R -> R) (c : R) :
  continuity f -> continuity (fun t => f t * c).
Proof. intro H. apply continuity_mult; [exact H | apply continuity_const; intros x y; reflexivity]. Qed.

(* ---- integrals of finite sums ---- *)
Section SumInt.
Variable f : nat -> R -> R.
Variable a b : R.
Hypothesis Hab : a <= b.
Hypothesis Hcont : forall j, continuity (f j).

Lemma int_f (j : nat) : Riemann_integrable (f j) a b.
Proof. apply continuity_implies_RiemannInt; [exact Hab | intros; apply Hcont]. Qed.

Lemma int_sum (m : nat) (c : nat -> R) :
  Riemann_integrable (fun t => sum_f_R0 (fun j => f j t * c j) m) a b.
Proof.
  apply continuity_implies_RiemannInt; [exact Hab | intros x _].
  apply continuity_sum. intros j _. apply continuity_scal. apply Hcont.
Qed.

(* int (sum_j f_j c_j) = sum_j (int f_j) c_j *)
Lemma RiemannInt_sum (m : nat) (c : nat -> R) :
  RiemannInt (int_sum m c) = sum_f_R0 (fun j => RiemannInt (int_f j) * c j) m.
Proof.
  induction m as [| m IH].
  - pose (pr0 := RiemannInt_P14 a b 0).
    assert (pr3 : Riemann_integrable (fun t => fct_cte 0 t + c 0%nat * f 0%nat t) a b)
      by (apply RiemannInt_P10; [exact pr0 | apply int_f]).
    assert (E : RiemannInt (int_sum 0 c) = RiemannInt pr3).
    { apply RiemannInt_P18; [exact Hab | intros x _]. cbn [sum_f_R0]. unfold fct_cte. ring. }
    rewrite E. rewrite (RiemannInt_P13 pr0 (int_f 0%nat) pr3).
    assert (E0 : RiemannInt pr0 = 0) by (unfold pr0; rewrite RiemannInt_P15; ring).
    rewrite E0. cbn [sum_f_R0]. ring.
  - assert (pr3 : Riemann_integrable
                    (fun t => sum_f_R0 (fun j => f j t * c j) m + c (S m) * f (S m) t) a b)
      by (apply RiemannInt_P10; [apply int_sum | apply int_f]).
    assert (E : RiemannInt (int_sum (S m) c) = RiemannInt pr3).
    { apply RiemannInt_P18; [exact Hab | intros x _]. cbn [sum_f_R0]. ring. }
    rewrite E. rewrite (RiemannInt_P13 (int_sum m c) (int_f (S m)) pr3). rewrite IH.
    cbn [sum_f_R0]. ring.
Qed.

(* monotonicity against a constant: g <= f pointwise on (a,b) gives g (b-a) <= int f *)
Lemma RiemannInt_ge_const (g : R) (j : nat) :
  (forall t, a < t < b -> g <= f j t) -> g * (b - a) <= RiemannInt (int_f j).
Proof.
  intro H.
  rewrite <- (RiemannInt_P15 (RiemannInt_P14 a b g)).
  apply RiemannInt_P19; [exact Hab | intros x Hx]. unfold fct_cte. apply H. exact Hx.
Qed.

Lemma RiemannInt_le_const (g : R) (j : nat) :
  (forall t, a < t < b -> f j t <= g) -> RiemannInt (int_f j) <= g * (b - a).
Proof.
  intro H.
  rewrite <- (RiemannInt_P15 (RiemannInt_P14 a b g)).
  apply RiemannInt_P19; [exact Hab | intros x Hx]. unfold fct_cte. apply H. exact Hx.
Qed.
End SumInt.

Section Segment.
Variable n : nat.
Variable G : (nat -> R) -> (nat -> R).
Variable DG : (nat -> R) -> nat -> nat -> R.      (* the Jacobian field, i j *)

Definition segpt (y d : nat -> R) (t : R) : nat -> R := fun i => y i + t * d i.

(* the derivative of a coordinate along the segment: the chain rule, as hypothesis *)
Definition dphi (y d : nat -> R) (i : nat) (t : R) : R :=
  sum_f_R0 (fun j => DG (segpt y d t) i j * d j) n.

Hypothesis G_ext : forall u v, (forall i, u i = v i) -> forall i, G u i = G v i.
Hypothesis Hchain : forall y d i t, derivable_pt_lim (fun s => G (segpt y d s) i) t (dphi y d i t).
Hypothesis HDG_cont : forall y d i j, continuity (fun t => DG (segpt y d t) i j).

(* ---- the FTC along the segment ---- *)

Lemma dphi_cont (y d : nat -> R) (i : nat) : continuity (dphi y d i).
Proof.
  unfold dphi. apply continuity_sum. intros j _. apply continuity_scal. apply HDG_cont.
Qed.

(* the derivable structure carries the derivative VALUE, so derive is dphi by conversion *)
Definition phi_derivable (y d : nat -> R) (i : nat) : derivable (fun s => G (segpt y d s) i) :=
  fun t => exist _ (dphi y d i t) (Hchain y d i t).

Lemma phi_derive (y d : nat -> R) (i : nat) (t : R) :
  derive (fun s => G (segpt y d s) i) (phi_derivable y d i) t = dphi y d i t.
Proof. reflexivity. Qed.

Lemma dphi_cont_derive (y d : nat -> R) (i : nat) :
  continuity (derive (fun s => G (segpt y d s) i) (phi_derivable y d i)).
Proof. exact (dphi_cont y d i). Qed.

Definition phiC1 (y d : nat -> R) (i : nat) : C1_fun :=
  @mkC1 (fun s => G (segpt y d s) i) (phi_derivable y d i) (dphi_cont_derive y d i).

Lemma int_DG (y d : nat -> R) (i j : nat) :
  Riemann_integrable (fun t => DG (segpt y d t) i j) 0 1.
Proof. apply continuity_implies_RiemannInt; [lra | intros; apply HDG_cont]. Qed.

Lemma int_dphi (y d : nat -> R) (i : nat) : Riemann_integrable (dphi y d i) 0 1.
Proof. apply continuity_implies_RiemannInt; [lra | intros; apply dphi_cont]. Qed.

(* Mbar i j := int_0^1 DG(segpt y d t) i j dt *)
Definition Mbar (y d : nat -> R) (i j : nat) : R := RiemannInt (int_DG y d i j).

Lemma ftc_segment (y d : nat -> R) (i : nat) :
  G (segpt y d 1) i - G (segpt y d 0) i = RiemannInt (int_dphi y d i).
Proof.
  assert (pr : Riemann_integrable (derive (phiC1 y d i) (diff0 (phiC1 y d i))) 0 1).
  { apply continuity_implies_RiemannInt; [lra | intros; apply (cont1 (phiC1 y d i))]. }
  assert (H := FTC_Riemann (phiC1 y d i) pr).
  simpl in H. rewrite <- H.
  apply RiemannInt_P18; [lra | intros t _]. symmetry. apply phi_derive.
Qed.


(* ---- G x - G y = Mbar d ---- *)

Lemma segpt1_ext (y d : nat -> R) (i : nat) : segpt y d 1 i = y i + d i.
Proof. unfold segpt. ring. Qed.
Lemma segpt0_ext (y d : nat -> R) (i : nat) : segpt y d 0 i = y i.
Proof. unfold segpt. ring. Qed.

Theorem difference_is_average_jacobian (y d : nat -> R) (i : nat) :
  G (fun k => y k + d k) i - G y i = sum_f_R0 (fun j => Mbar y d i j * d j) n.
Proof.
  rewrite <- (G_ext (segpt y d 1) (fun k => y k + d k) (segpt1_ext y d) i).
  rewrite <- (G_ext (segpt y d 0) y (segpt0_ext y d) i).
  rewrite ftc_segment.
  unfold Mbar.
  transitivity (sum_f_R0 (fun j => RiemannInt (int_f (fun j t => DG (segpt y d t) i j) 0 1 Rle_0_1
                                                      (fun j => HDG_cont y d i j) j) * d j) n).
  - rewrite <- (RiemannInt_sum (fun j t => DG (segpt y d t) i j) 0 1 Rle_0_1 (fun j => HDG_cont y d i j) n d).
    apply RiemannInt_P5.
  - apply sum_f_R0_ext. intros j _. f_equal. apply RiemannInt_P5.
Qed.

(* ---- pointwise bounds on the ball transfer to Mbar ---- *)

Variable xh : nat -> R.
Variable r : R.
Hypothesis r_pos : 0 < r.
Variable m s kappa : R.
Hypothesis m_pos : 0 < m.
Hypothesis kappa_nonneg : 0 <= kappa.

(* S(z) := sym DG(z), K(z) := antisym DG(z) *)
Definition Sfield (z : nat -> R) (i j : nat) : R := (DG z i j + DG z j i) / 2.
Definition Kfield (z : nat -> R) (i j : nat) : R := (DG z i j - DG z j i) / 2.

Hypothesis S_lo : forall z, in_ball n xh r z -> forall v, m * m * nsq n v <= qform n (Sfield z) v.
Hypothesis S_hi : forall z, in_ball n xh r z -> forall v, qform n (Sfield z) v <= s * s * nsq n v.
Hypothesis K_bound : forall z, in_ball n xh r z -> forall v, nsq n (mv n (Kfield z) v) <= kappa * kappa * nsq n v.

Definition Sbar (y d : nat -> R) (i j : nat) : R := (Mbar y d i j + Mbar y d j i) / 2.
Definition Kbar (y d : nat -> R) (i j : nat) : R := (Mbar y d i j - Mbar y d j i) / 2.

Lemma Sbar_sym (y d : nat -> R) (i j : nat) : Sbar y d i j = Sbar y d j i.
Proof. unfold Sbar. field. Qed.

Lemma Mbar_split (y d : nat -> R) (i j : nat) : Mbar y d i j = Sbar y d i j + Kbar y d i j.
Proof. unfold Sbar, Kbar. field. Qed.

(* convexity of the ball along the segment *)
Lemma segpt_in_ball (y d : nat -> R) (t : R) :
  in_ball n xh r y -> in_ball n xh r (fun k => y k + d k) -> 0 <= t <= 1 ->
  in_ball n xh r (segpt y d t).
Proof.
  intros Hy Hx [Ht0 Ht1]. unfold in_ball in *.
  (* segpt - xh = (1-t)(y - xh) + t (x - xh); |.|^2 <= (1-t)|y-xh|^2 + t|x-xh|^2 by convexity *)
  set (a := vsub y xh) in *. set (b := vsub (fun k => y k + d k) xh) in *.
  assert (E : nsq n (vsub (segpt y d t) xh)
              = (1 - t) * nsq n a + t * nsq n b - t * (1 - t) * nsq n (vsub b a)).
  { unfold nsq, dotp.
    transitivity (sum_f_R0 (fun i => (1 - t) * (a i * a i) + t * (b i * b i)
                                     - (t * (1 - t)) * (vsub b a i * vsub b a i)) n).
    - apply sum_f_R0_ext. intros i _. unfold a, b, vsub, segpt. ring.
    - rewrite sum_f_R0_minus, sum_f_R0_plus, !sum_f_R0_scal. reflexivity. }
  rewrite E.
  assert (Hnn := nsq_nonneg n (vsub b a)).
  assert (Ht : 0 <= t * (1 - t)) by nra.
  nra.
Qed.

(* ---- the quadratic form of Sbar is the integral of the pointwise forms ---- *)

(* integrability of the pointwise S and K entries along the segment *)
Lemma S_cont (y d : nat -> R) (i j : nat) : continuity (fun t => Sfield (segpt y d t) i j).
Proof.
  unfold Sfield. apply continuity_mult.
  - apply continuity_plus; apply HDG_cont.
  - apply continuity_const; intros x z; reflexivity.
Qed.
Lemma K_cont (y d : nat -> R) (i j : nat) : continuity (fun t => Kfield (segpt y d t) i j).
Proof.
  unfold Kfield. apply continuity_mult.
  - apply continuity_minus; apply HDG_cont.
  - apply continuity_const; intros x z; reflexivity.
Qed.

Lemma int_S (y d : nat -> R) (i j : nat) : Riemann_integrable (fun t => Sfield (segpt y d t) i j) 0 1.
Proof. apply continuity_implies_RiemannInt; [lra | intros; apply S_cont]. Qed.
Lemma int_K (y d : nat -> R) (i j : nat) : Riemann_integrable (fun t => Kfield (segpt y d t) i j) 0 1.
Proof. apply continuity_implies_RiemannInt; [lra | intros; apply K_cont]. Qed.

(* Sbar i j = int S i j, Kbar i j = int K i j *)
Lemma Sbar_int (y d : nat -> R) (i j : nat) : Sbar y d i j = RiemannInt (int_S y d i j).
Proof.
  unfold Sbar, Mbar.
  assert (pr3 : Riemann_integrable (fun t => DG (segpt y d t) i j + 1 * DG (segpt y d t) j i) 0 1)
    by (apply RiemannInt_P10; apply int_DG).
  assert (E : RiemannInt (int_S y d i j) = RiemannInt pr3 / 2).
  { assert (pr4 : Riemann_integrable (fun t => fct_cte 0 t + (1/2) * (DG (segpt y d t) i j + 1 * DG (segpt y d t) j i)) 0 1)
      by (apply RiemannInt_P10; [apply RiemannInt_P14 | exact pr3]).
    assert (E1 : RiemannInt (int_S y d i j) = RiemannInt pr4).
    { apply RiemannInt_P18; [lra | intros t _]. unfold Sfield, fct_cte. field. }
    rewrite E1. rewrite (RiemannInt_P13 (RiemannInt_P14 0 1 0) pr3 pr4). rewrite RiemannInt_P15. field. }
  rewrite E. rewrite (RiemannInt_P13 (int_DG y d i j) (int_DG y d j i) pr3). field.
Qed.

Lemma Kbar_int (y d : nat -> R) (i j : nat) : Kbar y d i j = RiemannInt (int_K y d i j).
Proof.
  unfold Kbar, Mbar.
  assert (pr3 : Riemann_integrable (fun t => DG (segpt y d t) i j + (-1) * DG (segpt y d t) j i) 0 1)
    by (apply RiemannInt_P10; apply int_DG).
  assert (E : RiemannInt (int_K y d i j) = RiemannInt pr3 / 2).
  { assert (pr4 : Riemann_integrable (fun t => fct_cte 0 t + (1/2) * (DG (segpt y d t) i j + (-1) * DG (segpt y d t) j i)) 0 1)
      by (apply RiemannInt_P10; [apply RiemannInt_P14 | exact pr3]).
    assert (E1 : RiemannInt (int_K y d i j) = RiemannInt pr4).
    { apply RiemannInt_P18; [lra | intros t _]. unfold Kfield, fct_cte. field. }
    rewrite E1. rewrite (RiemannInt_P13 (RiemannInt_P14 0 1 0) pr3 pr4). rewrite RiemannInt_P15. field. }
  rewrite E. rewrite (RiemannInt_P13 (int_DG y d i j) (int_DG y d j i) pr3). field.
Qed.

(* a bilinear form in an integrated matrix is the integral of the pointwise form *)
Lemma int_form (F : (nat -> R) -> nat -> nat -> R)
  (Fcont : forall y d i j, continuity (fun t => F (segpt y d t) i j))
  (y d v w : nat -> R)
  (intF : forall i j, Riemann_integrable (fun t => F (segpt y d t) i j) 0 1)
  (prF : Riemann_integrable
           (fun t => sum_f_R0 (fun i => v i * sum_f_R0 (fun j => F (segpt y d t) i j * w j) n) n) 0 1) :
  sum_f_R0 (fun i => v i * sum_f_R0 (fun j => RiemannInt (intF i j) * w j) n) n = RiemannInt prF.
Proof.
  assert (Hin : forall i, sum_f_R0 (fun j => RiemannInt (intF i j) * w j) n
                          = RiemannInt (int_sum (fun j t => F (segpt y d t) i j) 0 1 Rle_0_1 (fun j => Fcont y d i j) n w)).
  { intro i. rewrite RiemannInt_sum. apply sum_f_R0_ext. intros j _. f_equal. apply RiemannInt_P5. }
  transitivity (sum_f_R0 (fun i => RiemannInt (int_sum (fun j t => F (segpt y d t) i j) 0 1 Rle_0_1 (fun j => Fcont y d i j) n w) * v i) n).
  - apply sum_f_R0_ext. intros i _. rewrite Hin. ring.
  - set (g := fun i t => sum_f_R0 (fun j => F (segpt y d t) i j * w j) n).
    set (gc := fun i => continuity_sum _ n (fun j _ => continuity_scal _ _ (Fcont y d i j))
                 : continuity (g i)).
    transitivity (sum_f_R0 (fun i => RiemannInt (int_f g 0 1 Rle_0_1 gc i) * v i) n).
    + apply sum_f_R0_ext. intros i _. f_equal. apply RiemannInt_P5.
    + rewrite <- (RiemannInt_sum g 0 1 Rle_0_1 gc n v).
      apply RiemannInt_P18; [lra | intros t _]. unfold g. apply sum_f_R0_ext. intros i _. ring.
Qed.

(* ---- bounds on Sbar and Kbar on the ball ---- *)

Section Pair.
Variable y d : nat -> R.
Hypothesis Hy : in_ball n xh r y.
Hypothesis Hx : in_ball n xh r (fun k => y k + d k).

Lemma pt_in_ball (t : R) : 0 < t < 1 -> in_ball n xh r (segpt y d t).
Proof. intro Ht. apply segpt_in_ball; [exact Hy | exact Hx | lra]. Qed.

(* integrability of the pointwise quadratic forms *)
Definition prS (v : nat -> R) :
  Riemann_integrable (fun t => sum_f_R0 (fun i => v i * sum_f_R0 (fun j => Sfield (segpt y d t) i j * v j) n) n) 0 1.
Proof.
  apply continuity_implies_RiemannInt; [lra | intros t _].
  apply continuity_sum. intros i _. apply continuity_mult.
  - apply continuity_const; intros a b; reflexivity.
  - apply continuity_sum. intros j _. apply continuity_scal. apply S_cont.
Defined.

Definition prK (v w : nat -> R) :
  Riemann_integrable (fun t => sum_f_R0 (fun i => w i * sum_f_R0 (fun j => Kfield (segpt y d t) i j * v j) n) n) 0 1.
Proof.
  apply continuity_implies_RiemannInt; [lra | intros t _].
  apply continuity_sum. intros i _. apply continuity_mult.
  - apply continuity_const; intros a b; reflexivity.
  - apply continuity_sum. intros j _. apply continuity_scal. apply K_cont.
Defined.

(* qform Sbar v = int qform S(z_t) v *)
Lemma qform_Sbar (v : nat -> R) : qform n (Sbar y d) v = RiemannInt (prS v).
Proof.
  unfold qform, dotp, mv.
  transitivity (sum_f_R0 (fun i => v i * sum_f_R0 (fun j => RiemannInt (int_S y d i j) * v j) n) n).
  - apply sum_f_R0_ext. intros i _. f_equal. apply sum_f_R0_ext. intros j _. rewrite Sbar_int. reflexivity.
  - exact (int_form Sfield S_cont y d v v (int_S y d) (prS v)).
Qed.

Lemma dotp_Kbar (v w : nat -> R) : dotp n w (mv n (Kbar y d) v) = RiemannInt (prK v w).
Proof.
  unfold dotp, mv.
  transitivity (sum_f_R0 (fun i => w i * sum_f_R0 (fun j => RiemannInt (int_K y d i j) * v j) n) n).
  - apply sum_f_R0_ext. intros i _. f_equal. apply sum_f_R0_ext. intros j _. rewrite Kbar_int. reflexivity.
  - exact (int_form Kfield K_cont y d w v (int_K y d) (prK v w)).
Qed.

(* pointwise forms as the project's qform/dotp, to use the ball hypotheses *)
Lemma pt_form_S (t : R) (v : nat -> R) :
  sum_f_R0 (fun i => v i * sum_f_R0 (fun j => Sfield (segpt y d t) i j * v j) n) n = qform n (Sfield (segpt y d t)) v.
Proof. reflexivity. Qed.
Lemma pt_form_K (t : R) (v w : nat -> R) :
  sum_f_R0 (fun i => w i * sum_f_R0 (fun j => Kfield (segpt y d t) i j * v j) n) n = dotp n w (mv n (Kfield (segpt y d t)) v).
Proof. reflexivity. Qed.

Theorem Sbar_lo (v : nat -> R) : m * m * nsq n v <= qform n (Sbar y d) v.
Proof.
  rewrite qform_Sbar.
  replace (m * m * nsq n v) with ((m * m * nsq n v) * (1 - 0)) by ring.
  rewrite <- (RiemannInt_P15 (RiemannInt_P14 0 1 (m * m * nsq n v))).
  apply RiemannInt_P19; [lra | intros t Ht]. unfold fct_cte. rewrite pt_form_S.
  apply S_lo. apply pt_in_ball. exact Ht.
Qed.

Theorem Sbar_hi (v : nat -> R) : qform n (Sbar y d) v <= s * s * nsq n v.
Proof.
  rewrite qform_Sbar.
  replace (s * s * nsq n v) with ((s * s * nsq n v) * (1 - 0)) by ring.
  rewrite <- (RiemannInt_P15 (RiemannInt_P14 0 1 (s * s * nsq n v))).
  apply RiemannInt_P19; [lra | intros t Ht]. unfold fct_cte. rewrite pt_form_S.
  apply S_hi. apply pt_in_ball. exact Ht.
Qed.

(* K antisymmetric pointwise => <v, K v> = 0 pointwise; the integral of 0 is 0 *)
Lemma Kfield_anti_form (z v : nat -> R) : dotp n v (mv n (Kfield z) v) = 0.
Proof.
  unfold dotp, mv, Kfield.
  (* sum_i v_i sum_j (M_ij - M_ji)/2 v_j = 0 by the swap *)
  transitivity (sum_f_R0 (fun i => sum_f_R0 (fun j => (v i * DG z i j * v j - v i * DG z j i * v j) / 2) n) n).
  - apply sum_f_R0_ext. intros i _. rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros j _. field.
  - rewrite <- (sum_f_R0_zero_const n).
    assert (Hsw : sum_f_R0 (fun i => sum_f_R0 (fun j => v i * DG z j i * v j / 2) n) n
                  = sum_f_R0 (fun i => sum_f_R0 (fun j => v i * DG z i j * v j / 2) n) n).
    { rewrite sum_f_R0_swap. apply sum_f_R0_ext. intros i _. apply sum_f_R0_ext. intros j _. field. }
    transitivity (sum_f_R0 (fun i => sum_f_R0 (fun j => v i * DG z i j * v j / 2) n) n
                  - sum_f_R0 (fun i => sum_f_R0 (fun j => v i * DG z j i * v j / 2) n) n).
    + rewrite <- sum_f_R0_minus. apply sum_f_R0_ext. intros i _. rewrite <- sum_f_R0_minus.
      apply sum_f_R0_ext. intros j _. field.
    + rewrite Hsw. rewrite sum_f_R0_zero_const. ring.
Qed.

Theorem Kbar_anti (v : nat -> R) : dotp n v (mv n (Kbar y d) v) = 0.
Proof.
  rewrite dotp_Kbar.
  rewrite <- (Rmult_0_l (1 - 0)).
  rewrite <- (RiemannInt_P15 (RiemannInt_P14 0 1 0)).
  apply RiemannInt_P18; [lra | intros t _]. unfold fct_cte. rewrite pt_form_K. apply Kfield_anti_form.
Qed.

(* |Kbar v|^2 <= kappa^2 |v|^2 via the w-trick: <w, Kbar v> <= kappa |v| |w| for every w *)
Lemma Kfield_pt_bound (t : R) (v w : nat -> R) :
  0 < t < 1 -> dotp n w (mv n (Kfield (segpt y d t)) v) <= kappa * nrm n v * nrm n w.
Proof.
  intro Ht.
  assert (Hb := K_bound (segpt y d t) (pt_in_ball t Ht) v).
  assert (Hcs := cauchy_schwarz n w (mv n (Kfield (segpt y d t)) v)).
  assert (Hnw := nsq_nonneg n w). assert (Hnv := nsq_nonneg n v).
  assert (Hsw := nrm_sqr n w). assert (Hsv := nrm_sqr n v).
  assert (Hw0 := nrm_nonneg n w). assert (Hv0 := nrm_nonneg n v).
  assert (Hk0 : 0 <= kappa) by exact kappa_nonneg.
  (* dotp^2 <= nsq w * nsq (K v) <= nsq w * kappa^2 nsq v = (kappa |v| |w|)^2 *)
  assert (Hsq : dotp n w (mv n (Kfield (segpt y d t)) v) * dotp n w (mv n (Kfield (segpt y d t)) v)
                <= (kappa * nrm n v * nrm n w) * (kappa * nrm n v * nrm n w)).
  { apply Rle_trans with (nsq n w * nsq n (mv n (Kfield (segpt y d t)) v)); [exact Hcs |].
    apply Rle_trans with (nsq n w * (kappa * kappa * nsq n v)).
    - apply Rmult_le_compat_l; [exact Hnw | exact Hb].
    - rewrite <- Hsw, <- Hsv. right. ring. }
  assert (Hrhs : 0 <= kappa * nrm n v * nrm n w) by (repeat apply Rmult_le_pos; assumption).
  nra.
Qed.

(* <w, Kbar v> <= kappa |v| |w| by integrating the pointwise bound *)
Lemma Kbar_dotp_bound (v w : nat -> R) :
  dotp n w (mv n (Kbar y d) v) <= kappa * nrm n v * nrm n w.
Proof.
  rewrite dotp_Kbar.
  replace (kappa * nrm n v * nrm n w) with ((kappa * nrm n v * nrm n w) * (1 - 0)) by ring.
  rewrite <- (RiemannInt_P15 (RiemannInt_P14 0 1 (kappa * nrm n v * nrm n w))).
  apply RiemannInt_P19; [lra | intros t Ht]. unfold fct_cte. rewrite pt_form_K.
  apply Kfield_pt_bound. exact Ht.
Qed.

Theorem Kbar_bound (v : nat -> R) : nsq n (mv n (Kbar y d) v) <= kappa * kappa * nsq n v.
Proof.
  (* w := Kbar v: nsq (Kbar v) = <Kbar v, Kbar v> <= kappa |v| |Kbar v| *)
  assert (H := Kbar_dotp_bound v (mv n (Kbar y d) v)).
  assert (Hsq := nrm_sqr n (mv n (Kbar y d) v)). assert (Hsv := nrm_sqr n v).
  assert (H0 := nrm_nonneg n (mv n (Kbar y d) v)). assert (Hv0 := nrm_nonneg n v).
  unfold nsq in *. rewrite <- Hsq, <- Hsv.
  set (K := nrm n (mv n (Kbar y d) v)) in *. set (V := nrm n v) in *.
  (* K * K <= kappa V K  =>  K <= kappa V (K >= 0)  =>  K^2 <= kappa^2 V^2 *)
  assert (HK : K <= kappa * V).
  { destruct H0 as [Hpos | Hzero].
    - apply Rmult_le_reg_r with K; [exact Hpos |]. nra.
    - rewrite <- Hzero. apply Rmult_le_pos; assumption. }
  assert (Hk := kappa_nonneg). nra.
Qed.

End Pair.

(* ---- THE DISCHARGE: the segment_average hypothesis of                    *)
(* JacobianBoundsOnBallGiveMonotoneCocoercive.v, from Jacobian data          *)
Theorem segment_average_from_jacobian (x y : nat -> R) :
  in_ball n xh r x -> in_ball n xh r y ->
  exists Sb Kb : nat -> nat -> R,
    (forall i j, Sb i j = Sb j i) /\
    (forall v, dotp n v (mv n Kb v) = 0) /\
    (forall v, m * m * nsq n v <= qform n Sb v) /\
    (forall v, qform n Sb v <= s * s * nsq n v) /\
    (forall v, nsq n (mv n Kb v) <= kappa * kappa * nsq n v) /\
    (forall i, (i <= n)%nat -> G x i - G y i = mv n Sb (vsub x y) i + mv n Kb (vsub x y) i).
Proof.
  intros Hx Hy.
  set (d := vsub x y).
  assert (Hx' : in_ball n xh r (fun k => y k + d k)).
  { unfold in_ball in *.
    replace (nsq n (vsub (fun k => y k + d k) xh)) with (nsq n (vsub x xh)); [exact Hx |].
    unfold nsq, dotp. apply sum_f_R0_ext. intros i _. unfold d, vsub. ring. }
  exists (Sbar y d), (Kbar y d).
  split; [intros i j; apply Sbar_sym |].
  split; [intro v; apply Kbar_anti |].
  split; [intro v; apply Sbar_lo; assumption |].
  split; [intro v; apply Sbar_hi; assumption |].
  split; [intro v; apply Kbar_bound; assumption |].
  intros i Hi.
  assert (Hdiff := difference_is_average_jacobian y d i).
  assert (Hxi : G x i = G (fun k => y k + d k) i).
  { apply G_ext. intro k. unfold d, vsub. ring. }
  rewrite Hxi. rewrite Hdiff.
  unfold mv. rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros j _.
  rewrite Mbar_split. unfold d. ring.
Qed.

End Segment.
