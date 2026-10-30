(**********************************************************************)
(* The generic mean-value-theorem/segment-integral bound: if a         *)
(* Jacobian Gamma(p) has operator norm <= 1 at every point p on the     *)
(* segment [v1,v2], then the SAME bound holds for the segment-averaged  *)
(* Jacobian Gammabar := int_0^1 Gamma(seg t) dt (PerturbationMeasurementSegmentTFC *)
(* .v's own object). Composed with that file's [vector_TFC]             *)
(* (b(v2)-b(v1) = Gammabar*(v2-v1)), this gives: pointwise Jacobian      *)
(* operator-norm <= 1 on a segment implies b itself is nonexpansive      *)
(* between the segment's endpoints -- exactly the hypothesis three       *)
(* separate files in this project cite almost verbatim -- out of         *)
(* scope, needs an MVT/segment-integral argument this WASM Coq.Reals      *)
(* build does not have --:                                                *)
(*   - DampedWiringKMConvergence.v's [jacobian_bound_implies_nonexpansive]*)
(*   - BaillonHaddadSatiatedConvergence.v's [cocoercive_gradient] and     *)
(*     [monotone_gradient] (both branches of Observacion 11)             *)
(*                                                                        *)
(* Found via a missing-connections pass (2026-08-24,                     *)
(* sources/mvt-segmento-hueco-convergente-2026-08-24.md): this project    *)
(* already HAS the segment-integral machinery, built and verified for     *)
(* Proposicion 20(c)'s vector TFC (Coq.Reals.RiemannInt, confirmed        *)
(* loading under check.sh) -- nobody had connected it to these three      *)
(* structurally identical gaps.                                          *)
(*                                                                        *)
(* Proof idea (polarization, no square roots -- same style as this        *)
(* project's other Cauchy-Schwarz-style arguments): for w := the          *)
(* segment-averaged image mv n Gammabar z, and F(t) := mv n (Gamma(seg    *)
(* t)) z the pointwise image along the segment,                          *)
(*   int_0^1 nsq(F(t) - w) dt = int_0^1 nsq(F(t)) dt - nsq(w)             *)
(* (expand the square, use that int F(t) dt = w termwise and int w dt =   *)
(* w since w doesn't depend on t). The LHS is an integral of a            *)
(* nonnegative integrand, hence >= 0, giving nsq(w) <= int nsq(F(t)) dt.  *)
(* Combined with the pointwise hypothesis nsq(F(t)) <= nsq(z) for every   *)
(* t (from opnorm2_le on the Jacobian at that point) and integral          *)
(* monotonicity, int nsq(F(t)) dt <= nsq(z). Chaining gives nsq(w) <=     *)
(* nsq(z), i.e. opnorm2_le n Gammabar 1.                                  *)
(*                                                                        *)
(* HONEST SCOPE: this closes the segment-integral step ITSELF. It does   *)
(* NOT derive Hchain/Hbound for any concrete b (differentiating softmax,  *)
(* or proving a concrete Jacobian's operator norm <=1 pointwise) -- those *)
(* stay the responsibility of whoever instantiates this lemma, same as    *)
(* PerturbationMeasurementSegmentTFC.v's own Hchain/Hcont_entry convention.         *)
(*                                                                        *)
(* Verification: `./coq/check.sh theories/JacobianSegmentIntegralBound.v` *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import FunctionalExtensionality.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.PerturbationMeasurementSegmentTFC.
Open Scope R_scope.

(* ==================================================================== *)
(* Part 1: a fully generic -- pull a finite sum through RiemannInt --    *)
(* combinator -- same technique as PerturbationMeasurementSegmentTFC.v's own       *)
(* [sum_integrable]/[sum_integral_eq], generalized so it can be reused    *)
(* for more than one specific coefficient/integrand family.               *)
(* ==================================================================== *)

Section GenSumIntegral.

Definition zero_pr2 : Riemann_integrable (fun _ : R => 0) 0 1 :=
  RiemannInt_P14 0 1 0.

Fixpoint sum_integrable_gen (G : nat -> R -> R)
    (HG : forall i, Riemann_integrable (G i) 0 1) (coef : nat -> R) (m : nat) :
    Riemann_integrable (fun t => sum_f_R0 (fun i => coef i * G i t) m) 0 1 :=
  match m with
  | 0%nat =>
      Riemann_integrable_ext (fun t => coef 0%nat * G 0%nat t)
        (fun x _ => Rplus_0_l _)
        (RiemannInt_P10 (coef 0%nat) zero_pr2 (HG 0%nat))
  | S m' =>
      RiemannInt_P10 (coef (S m')) (sum_integrable_gen G HG coef m') (HG (S m'))
  end.

Theorem sum_integral_eq_gen (G : nat -> R -> R)
    (HG : forall i, Riemann_integrable (G i) 0 1) (coef : nat -> R) (m : nat) :
  RiemannInt (sum_integrable_gen G HG coef m) = sum_f_R0 (fun i => coef i * RiemannInt (HG i)) m.
Proof.
induction m as [|m IH].
- change (RiemannInt (sum_integrable_gen G HG coef 0%nat) = coef 0%nat * RiemannInt (HG 0%nat)).
  assert (H := @RiemannInt_P13 (fun _ : R => 0) (G 0%nat) 0 1 (coef 0%nat)
                 zero_pr2 (HG 0%nat) (RiemannInt_P10 (coef 0%nat) zero_pr2 (HG 0%nat))).
  assert (Hz : RiemannInt zero_pr2 = 0).
  { pose proof (RiemannInt_const_bound zero_pr2 Rle_0_1
                  (fun x _ => conj (Rle_refl 0) (Rle_refl 0))) as Hb.
    lra. }
  assert (Hbridge := RiemannInt_P18
                 (RiemannInt_P10 (coef 0%nat) zero_pr2 (HG 0%nat))
                 (sum_integrable_gen G HG coef 0%nat) Rle_0_1 (fun x _ => Rplus_0_l _)).
  rewrite <- Hbridge, H, Hz. ring.
- change (RiemannInt (sum_integrable_gen G HG coef (S m)) =
            sum_f_R0 (fun i => coef i * RiemannInt (HG i)) m
            + coef (S m) * RiemannInt (HG (S m))).
  transitivity (RiemannInt (sum_integrable_gen G HG coef m)
                + coef (S m) * RiemannInt (HG (S m))).
  + exact (@RiemannInt_P13
             (fun t => sum_f_R0 (fun i => coef i * G i t) m) (G (S m)) 0 1 (coef (S m))
             (sum_integrable_gen G HG coef m) (HG (S m)) (sum_integrable_gen G HG coef (S m))).
  + rewrite IH. reflexivity.
Qed.

End GenSumIntegral.

(* ==================================================================== *)
(* Part 2: the segment-integral bound itself -- pointwise opnorm2_le on  *)
(* the segment [v1,v2] implies opnorm2_le for the segment-averaged        *)
(* Jacobian Gammabar (PerturbationMeasurementSegmentTFC.v's own object).            *)
(* ==================================================================== *)

Section JacobianSegmentIntegralBound.

Variable n : nat.
Variable Gamma : (nat -> R) -> nat -> nat -> R.
Variable v1 v2 : nat -> R.
Variable B : R.
Hypothesis B0 : 0 <= B.
Hypothesis Hcont_entry :
  forall k l t, 0 <= t <= 1 -> continuity_pt (fun s => Gamma (seg v1 v2 s) k l) t.
Hypothesis Hbound :
  forall t, 0 <= t <= 1 -> opnorm2_le n (Gamma (seg v1 v2 t)) B.

Variable z : nat -> R.

(* Fi i t := the i-th entry of Gamma(seg t) applied to z, in the         *)
(* [z l]-coefficient order [sum_integrable_gen] needs (matches after      *)
(* commuting mv's own [M i l * x l] order -- Fi_eq_mv bridges the two).   *)
Definition Fi (i : nat) (t : R) : R := sum_f_R0 (fun l => z l * Gamma (seg v1 v2 t) i l) n.

Lemma Fi_eq_mv (i : nat) (t : R) : Fi i t = mv n (Gamma (seg v1 v2 t)) z i.
Proof. unfold Fi, mv. apply sum_f_R0_ext. intros l _. ring. Qed.

Definition Fi_integrable (i : nat) : Riemann_integrable (Fi i) 0 1 :=
  sum_integrable_gen (fun l t => Gamma (seg v1 v2 t) i l)
    (fun l => Gamma_entry_pr Gamma v1 v2 Hcont_entry i l) z n.

(* w i := the i-th entry of the segment-averaged image mv n Gammabar z.  *)
Definition w (i : nat) : R := RiemannInt (Fi_integrable i).

Lemma w_eq_mv_Gammabar (i : nat) :
  w i = mv n (Gammabar Gamma v1 v2 Hcont_entry) z i.
Proof.
unfold w, mv, Fi_integrable.
transitivity (sum_f_R0 (fun l => z l * RiemannInt (Gamma_entry_pr Gamma v1 v2 Hcont_entry i l)) n).
- exact (sum_integral_eq_gen (fun l t => Gamma (seg v1 v2 t) i l)
           (fun l => Gamma_entry_pr Gamma v1 v2 Hcont_entry i l) z n).
- apply sum_f_R0_ext. intros l _. unfold Gammabar. ring.
Qed.

Lemma Fi_continuous (i : nat) (t : R) (Ht : 0 <= t <= 1) : continuity_pt (Fi i) t.
Proof.
unfold Fi. apply continuity_pt_sum_f_R0. intros l _.
apply (continuity_pt_mult (fun _ => z l) (fun s => Gamma (seg v1 v2 s) i l) t).
- apply continuity_pt_const. unfold constant. reflexivity.
- apply Hcont_entry, Ht.
Qed.

(* ---- nsqFi t := nsq n (mv n (Gamma(seg t)) z), as a scalar curve ----- *)

Definition nsqFi (t : R) : R := sum_f_R0 (fun i => Fi i t * Fi i t) n.

Lemma nsqFi_continuous (t : R) (Ht : 0 <= t <= 1) : continuity_pt nsqFi t.
Proof.
unfold nsqFi. apply continuity_pt_sum_f_R0. intros i _.
apply (continuity_pt_mult (Fi i) (Fi i) t); apply Fi_continuous, Ht.
Qed.

Definition nsqFi_integrable : Riemann_integrable nsqFi 0 1 :=
  continuity_implies_RiemannInt Rle_0_1 nsqFi_continuous.

(* ---- dotpFiw t := sum_i w_i Fi(i,t), linear in Fi -- integrable via   *)
(*      [sum_integrable_gen] directly, unlike nsqFi (quadratic). ------- *)

Definition dotpFiw (t : R) : R := sum_f_R0 (fun i => w i * Fi i t) n.

Definition dotpFiw_integrable : Riemann_integrable dotpFiw 0 1 :=
  sum_integrable_gen Fi Fi_integrable w n.

Lemma dotpFiw_integral_eq : RiemannInt dotpFiw_integrable = nsq n w.
Proof.
unfold nsq, dotp.
exact (sum_integral_eq_gen Fi Fi_integrable w n).
Qed.

(* ---- polarization: nsqFi(t) - (2 dotpFiw(t) - nsq w) = ||Fi(t)-w||^2  *)
(*      >= 0, pointwise -- no square roots, same style as this          *)
(*      project's other Cauchy-Schwarz-family arguments. ---------------- *)

Lemma nsqFi_ge (t : R) : 2 * dotpFiw t - nsq n w <= nsqFi t.
Proof.
unfold nsqFi, dotpFiw, nsq, dotp.
assert (Hid : sum_f_R0 (fun i => Fi i t * Fi i t) n
            - (2 * sum_f_R0 (fun i => w i * Fi i t) n - sum_f_R0 (fun i => w i * w i) n)
            = sum_f_R0 (fun i => (Fi i t - w i) * (Fi i t - w i)) n).
{ rewrite <- (sum_f_R0_scal (fun i => w i * Fi i t) 2).
  rewrite <- sum_f_R0_minus, <- sum_f_R0_minus.
  apply sum_f_R0_ext. intros i _. ring. }
assert (Hnonneg : 0 <= sum_f_R0 (fun i => (Fi i t - w i) * (Fi i t - w i)) n).
{ apply sum_f_R0_nonneg. intros i _.
  pose proof (Rle_0_sqr (Fi i t - w i)) as Hsq. unfold Rsqr in Hsq. nra. }
lra.
Qed.

(* ---- integrate the pointwise polarization bound: nsq w <= int nsqFi -- *)

Definition const_pr (c : R) : Riemann_integrable (fct_cte c) 0 1 := RiemannInt_P14 0 1 c.

Lemma const_integral_eq (c : R) : RiemannInt (const_pr c) = c.
Proof.
pose proof (RiemannInt_const_bound (const_pr c) Rle_0_1
              (fun x _ => conj (Rle_refl c) (Rle_refl c))) as Hb.
lra.
Qed.

Definition shifted_pr : Riemann_integrable (fun t => fct_cte (- nsq n w) t + 2 * dotpFiw t) 0 1 :=
  RiemannInt_P10 2 (const_pr (- nsq n w)) dotpFiw_integrable.

Lemma shifted_eq (t : R) : fct_cte (- nsq n w) t + 2 * dotpFiw t = 2 * dotpFiw t - nsq n w.
Proof. unfold fct_cte. ring. Qed.

Definition shifted_pr' : Riemann_integrable (fun t => 2 * dotpFiw t - nsq n w) 0 1 :=
  Riemann_integrable_ext (fun t => 2 * dotpFiw t - nsq n w) (fun x _ => shifted_eq x) shifted_pr.

Lemma shifted_integral_eq : RiemannInt shifted_pr' = 2 * nsq n w - nsq n w.
Proof.
transitivity (RiemannInt shifted_pr).
- exact (eq_sym (RiemannInt_P18 shifted_pr shifted_pr' Rle_0_1 (fun x _ => shifted_eq x))).
- transitivity (RiemannInt (const_pr (- nsq n w)) + 2 * RiemannInt dotpFiw_integrable).
  + exact (@RiemannInt_P13 (fct_cte (- nsq n w)) dotpFiw 0 1 2 (const_pr (- nsq n w))
             dotpFiw_integrable shifted_pr).
  + rewrite const_integral_eq, dotpFiw_integral_eq. ring.
Qed.

Lemma nsq_w_le_integral_nsqFi : nsq n w <= RiemannInt nsqFi_integrable.
Proof.
assert (H := RiemannInt_P19 shifted_pr' nsqFi_integrable Rle_0_1
               (fun x _ => nsqFi_ge x)).
rewrite shifted_integral_eq in H. lra.
Qed.

(* ---- integrate the pointwise Hbound: int nsqFi <= nsq n z ------------ *)

Lemma nsqFi_le_nsq_z (t : R) (Ht : 0 <= t <= 1) : nsqFi t <= B * nsq n z.
Proof.
assert (Heq : nsqFi t = nsq n (mv n (Gamma (seg v1 v2 t)) z)).
{ unfold nsqFi, nsq, dotp. apply sum_f_R0_ext. intros i _.
  rewrite <- (Fi_eq_mv i t). reflexivity. }
rewrite Heq.
apply (Hbound t Ht z).
Qed.

Lemma integral_nsqFi_le_nsq_z : RiemannInt nsqFi_integrable <= B * nsq n z.
Proof.
assert (H := RiemannInt_P19 nsqFi_integrable (const_pr (B * nsq n z)) Rle_0_1
               (fun x Hx => nsqFi_le_nsq_z x (conj (Rlt_le _ _ (proj1 Hx)) (Rlt_le _ _ (proj2 Hx))))).
rewrite const_integral_eq in H. exact H.
Qed.

(* ---- assembly: opnorm2_le n Gammabar B --------------------------------- *)

Theorem gammabar_opnorm2_le_z : nsq n (mv n (Gammabar Gamma v1 v2 Hcont_entry) z) <= B * nsq n z.
Proof.
assert (Heq : nsq n (mv n (Gammabar Gamma v1 v2 Hcont_entry) z) = nsq n w).
{ unfold nsq, dotp. apply sum_f_R0_ext. intros i _. rewrite <- (w_eq_mv_Gammabar i). reflexivity. }
rewrite Heq.
apply (Rle_trans _ (RiemannInt nsqFi_integrable)).
- exact nsq_w_le_integral_nsqFi.
- exact integral_nsqFi_le_nsq_z.
Qed.

End JacobianSegmentIntegralBound.

Theorem gammabar_opnorm2_le (n : nat) (Gamma : (nat -> R) -> nat -> nat -> R) (v1 v2 : nat -> R)
    (B : R) (B0 : 0 <= B)
    (Hcont_entry : forall k l t, 0 <= t <= 1 -> continuity_pt (fun s => Gamma (seg v1 v2 s) k l) t)
    (Hbound : forall t, 0 <= t <= 1 -> opnorm2_le n (Gamma (seg v1 v2 t)) B) :
  opnorm2_le n (Gammabar Gamma v1 v2 Hcont_entry) B.
Proof.
intro z.
exact (gammabar_opnorm2_le_z n Gamma v1 v2 B Hcont_entry Hbound z).
Qed.

(* ==================================================================== *)
(* Part 3: the payoff -- composed with vector_TFC, a pointwise Jacobian  *)
(* operator-norm bound on a segment gives non-expansivity between the    *)
(* segment's endpoints, with NO hypothesis left beyond Hchain (b is C^1   *)
(* via its Jacobian Gamma, same convention as vector_TFC itself) and      *)
(* Hbound (the operator-norm bound the caller is actually asserting).     *)
(* This is exactly the three hypotheses this file's header names --       *)
(* [jacobian_bound_implies_nonexpansive], [cocoercive_gradient],          *)
(* [monotone_gradient] -- discharged as a theorem instead of cited.       *)
(* ==================================================================== *)

Definition jsb_vsub (x y : nat -> R) : nat -> R := fun i => x i - y i.

Theorem contractive_from_jacobian_bound
    (n : nat) (u_ : nat -> (nat -> R) -> R) (Gamma : (nat -> R) -> nat -> nat -> R)
    (v1 v2 : nat -> R) (B : R) (B0 : 0 <= B)
    (Hchain : forall k t, 0 <= t <= 1 -> derivable_pt_lim (g u_ v1 v2 k) t (Dg n Gamma v1 v2 k t))
    (Hcont_entry : forall k l t, 0 <= t <= 1 -> continuity_pt (fun s => Gamma (seg v1 v2 s) k l) t)
    (Hbound : forall t, 0 <= t <= 1 -> opnorm2_le n (Gamma (seg v1 v2 t)) B) :
  nsq n (jsb_vsub (fun k => u_ k v2) (fun k => u_ k v1)) <= B * nsq n (jsb_vsub v2 v1).
Proof.
assert (Heq : jsb_vsub (fun k => u_ k v2) (fun k => u_ k v1)
            = mv n (Gammabar Gamma v1 v2 Hcont_entry) (jsb_vsub v2 v1)).
{ apply functional_extensionality. intros k.
  unfold jsb_vsub at 1, mv.
  transitivity (sum_f_R0 (fun l => (v2 l - v1 l) * Gammabar Gamma v1 v2 Hcont_entry k l) n).
  - exact (vector_TFC n u_ Gamma v1 v2 Hchain Hcont_entry k).
  - apply sum_f_R0_ext. intros l _. unfold jsb_vsub. ring. }
rewrite Heq.
apply (gammabar_opnorm2_le n Gamma v1 v2 B B0 Hcont_entry Hbound).
Qed.

(* Original B=1 (nonexpansive) specialization, kept under its original name. *)
Theorem nonexpansive_from_jacobian_bound
    (n : nat) (u_ : nat -> (nat -> R) -> R) (Gamma : (nat -> R) -> nat -> nat -> R)
    (v1 v2 : nat -> R)
    (Hchain : forall k t, 0 <= t <= 1 -> derivable_pt_lim (g u_ v1 v2 k) t (Dg n Gamma v1 v2 k t))
    (Hcont_entry : forall k l t, 0 <= t <= 1 -> continuity_pt (fun s => Gamma (seg v1 v2 s) k l) t)
    (Hbound : forall t, 0 <= t <= 1 -> opnorm2_le n (Gamma (seg v1 v2 t)) 1) :
  nsq n (jsb_vsub (fun k => u_ k v2) (fun k => u_ k v1)) <= nsq n (jsb_vsub v2 v1).
Proof.
replace (nsq n (jsb_vsub v2 v1)) with (1 * nsq n (jsb_vsub v2 v1)) by ring.
apply (contractive_from_jacobian_bound n u_ Gamma v1 v2 1 Rle_0_1 Hchain Hcont_entry Hbound).
Qed.
