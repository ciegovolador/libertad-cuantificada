(**********************************************************************)
(* TiedLineMultiRegionInstance.v                                       *)
(*                                                                      *)
(* Instantiates NearTiedLineLocalStability.v's abstract Tier-1          *)
(* combinator against the REAL multi-region Sigma_C/E(Delta) objects,   *)
(* closing the "adjacent, not linked" gap the 2026-08-22 audit found:    *)
(* the abstract theorem's M1/M2 were never actually built from the      *)
(* softmax field's own region-indexed data.                             *)
(*                                                                      *)
(* Gets -- correctly, this time -- the exact normalization              *)
(* PsdRepeller.v's own header documents finding and backing out         *)
(* (2026-08-21): an unnormalized region-sum bound is FALSE for more     *)
(* than one region (summing R copies of a fixed bound scales with R,    *)
(* it doesn't stay fixed). The fix, verified explicitly below via       *)
(* [sum_f_R0_const]: divide the region sum by INR(Rm+1) (the region      *)
(* count) so the two factors of (Rm+1) -- one from summing Rm+1 copies   *)
(* of a per-region bound, one from the averaging denominator -- cancel   *)
(* EXACTLY, giving a bound genuinely independent of the region count.    *)
(*                                                                      *)
(* Scope, stated plainly: [Hpert_instance] (the perturbation bound DC)   *)
(* is fully DERIVED here from elementary per-region Cauchy-Schwarz+AM-GM *)
(* bounds -- the actual fix. [Hcoercive]/[HL] are kept as explicit       *)
(* hypotheses directly on the concrete M1tied/M2pert objects, matching   *)
(* PsdRepeller.v's own [open_ball_repeller] convention: turning "the     *)
(* C_i affinely span" into a NUMERIC coercivity margin r0, or bounding   *)
(* the operator norm of a matrix sum, needs an eigenvalue/compactness    *)
(* argument this project's WASM build does not have -- not attempted,    *)
(* not silently assumed away either.                                    *)
(*                                                                      *)
(* Verification: run                                                    *)
(* `./coq/check.sh theories/TiedLineMultiRegionInstance.v`.             *)
(**********************************************************************)

Require Import Libertad.PsdRepeller.
Require Import Libertad.RankOnePrimitives.
Require Import Reals Lra Lia.
Require Import Libertad.NearTiedLineLocalStability.
Open Scope R_scope.

(* --- small generic helpers, proved before any Section opens --- *)

Lemma sum_f_R0_le (f g : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> f i <= g i) -> sum_f_R0 f m <= sum_f_R0 g m.
Proof.
  induction m as [|m IH]; intro H; simpl.
  - apply H, le_n.
  - assert (Hm : sum_f_R0 f m <= sum_f_R0 g m) by (apply IH; intros i Hi; apply H, le_S, Hi).
    assert (Hlast := H (S m) (le_n (S m))).
    lra.
Qed.

Lemma sum_f_R0_const (k : R) (m : nat) : sum_f_R0 (fun _ => k) m = INR (m + 1) * k.
Proof.
  induction m as [|m IH].
  - simpl. ring.
  - simpl sum_f_R0. rewrite IH.
    assert (Heq : INR (S m + 1) = INR (m + 1) + 1).
    { assert (Hnat : (S m + 1)%nat = S (m + 1)) by lia.
      rewrite Hnat. apply S_INR. }
    rewrite Heq. ring.
Qed.

Lemma bil_mscale (n : nat) (s : R) (K : Mat) (x y : Vec) :
  bil n (mscale s K) x y = s * bil n K x y.
Proof.
  unfold bil, mscale.
  transitivity (sum_f_R0 (fun i => sum_f_R0 (fun j => s * (K i j * (x i * y j))) n) n).
  - apply sum_f_R0_ext; intros i _; apply sum_f_R0_ext; intros j _; ring.
  - transitivity (sum_f_R0 (fun i => s * sum_f_R0 (fun j => K i j * (x i * y j)) n) n).
    + apply sum_f_R0_ext; intros i _; apply sum_f_R0_scal_l.
    + apply sum_f_R0_scal_l.
Qed.

(* Direct (non-outer-product) form of PsdRepeller.v's outer_perturbation_bound, *)
(* the UPPER-bound companion (needed here; that file only proves the lower     *)
(* bound, built for the repelling case). *)
Lemma dot_prod_upper_bound (n : nat) (u v x : Vec) (UB VB : R)
    (HU : nsq n u <= UB * UB) (HV : nsq n v <= VB * VB) :
  dot n u x * dot n v x <= ((UB * UB + VB * VB) / 2) * nsq n x.
Proof.
  assert (Hnsqx : 0 <= nsq n x) by (pose proof (nsq_nonneg n x); lra).
  assert (HUSi : dot n u x * dot n u x <= UB * UB * nsq n x).
  { pose proof (cauchy_schwarz_vec n u x) as HCS.
    pose proof (Rmult_le_compat_r (nsq n x) (nsq n u) (UB * UB) Hnsqx HU) as Hscaled.
    lra. }
  assert (HVSi : dot n v x * dot n v x <= VB * VB * nsq n x).
  { pose proof (cauchy_schwarz_vec n v x) as HCS.
    pose proof (Rmult_le_compat_r (nsq n x) (nsq n v) (VB * VB) Hnsqx HV) as Hscaled.
    lra. }
  pose proof (Rle_0_sqr (dot n u x - dot n v x)) as Hpq.
  unfold Rsqr in Hpq. nra.
Qed.

Section TiedLineMultiRegionInstance.

Variable n Rm : nat.
Variable Ctilde Dtilde : nat -> Vec.
Variable c T CB DB r0 L : R.
Hypothesis HT_pos : T > 0.
Hypothesis HCB : forall i, (i <= Rm)%nat -> nsq n (Ctilde i) <= CB * CB.
Hypothesis HDB : forall i, (i <= Rm)%nat -> nsq n (Dtilde i) <= DB * DB.

Lemma INR_Rm1_pos : INR (Rm + 1) > 0.
Proof. apply lt_0_INR. lia. Qed.

(* The tied-satiated contribution: (c/T) * (average of C_i C_i^T),        *)
(* already conjugated by Wq (Ctilde i := Wq^T C_i, computed elsewhere).   *)
Definition M1tied : Mat :=
  mscale (c / (T * INR (Rm + 1))) (fun j k => sum_f_R0 (fun i => Ctilde i j * Ctilde i k) Rm).

(* The perturbation contribution: (1/T) * (average of Delta_i C_i^T). *)
Definition M2pert : Mat :=
  mscale (/ (T * INR (Rm + 1))) (fun j k => sum_f_R0 (fun i => Dtilde i j * Ctilde i k) Rm).

(* The crux fix: the (Rm+1) from summing Rm+1 per-region bounds cancels   *)
(* exactly against the (Rm+1) in the averaging denominator, giving a      *)
(* bound genuinely independent of the region count -- the fact whose      *)
(* ABSENCE (an unnormalized sum) broke the earlier PsdRepeller.v attempt. *)
Theorem Hpert_instance :
  forall x : Vec, bil n M2pert x x <= ((DB * DB + CB * CB) / (2 * T)) * nsq n x.
Proof.
  intro x.
  unfold M2pert. rewrite bil_mscale, bil_region_sum_eq.
  assert (Hterm : forall i, (i <= Rm)%nat ->
            dot n (Dtilde i) x * dot n (Ctilde i) x <= ((DB * DB + CB * CB) / 2) * nsq n x).
  { intros i Hi. apply dot_prod_upper_bound; [apply HDB, Hi | apply HCB, Hi]. }
  assert (Hsum : sum_f_R0 (fun i => dot n (Dtilde i) x * dot n (Ctilde i) x) Rm
               <= sum_f_R0 (fun _ : nat => ((DB * DB + CB * CB) / 2) * nsq n x) Rm)
    by (apply sum_f_R0_le, Hterm).
  rewrite sum_f_R0_const in Hsum.
  assert (HRpos := INR_Rm1_pos).
  assert (Hinv_pos : 0 <= / (T * INR (Rm + 1))).
  { apply Rlt_le, Rinv_0_lt_compat. apply Rmult_lt_0_compat; [exact HT_pos | exact HRpos]. }
  assert (Hscaled : / (T * INR (Rm + 1)) * sum_f_R0 (fun i => dot n (Dtilde i) x * dot n (Ctilde i) x) Rm
                  <= / (T * INR (Rm + 1)) * (INR (Rm + 1) * (((DB * DB + CB * CB) / 2) * nsq n x))).
  { apply Rmult_le_compat_l; [exact Hinv_pos | exact Hsum]. }
  assert (Hfield : / (T * INR (Rm + 1)) * (INR (Rm + 1) * (((DB * DB + CB * CB) / 2) * nsq n x))
                  = ((DB * DB + CB * CB) / (2 * T)) * nsq n x).
  { field. split; [lra | ]. lra. }
  lra.
Qed.

(* The final assembled corollary: plug the derived Hpert_instance (real    *)
(* fix) together with Hcoercive/HL (supplied, matching open_ball_repeller's *)
(* own convention) into NearTiedLineLocalStability.v's abstract theorem.   *)
Theorem tied_line_multi_region_local_stability (eta : R)
    (Hcoercive : forall x : Vec, bil n M1tied x x <= - r0 * nsq n x)
    (HL : forall x : Vec,
            nsq n (mvec n (fun j k => M1tied j k + M2pert j k) x) <= L * L * nsq n x)
    (Hr0_pos : r0 > 0)
    (Hmargin : (DB * DB + CB * CB) / (2 * T) < r0)
    (Heta_pos : eta > 0)
    (Heta_small : eta * (L * L) < 2 * (r0 - (DB * DB + CB * CB) / (2 * T)))
    (x : Vec) (Hx : vnonzero n x) :
  nsq n (step n (fun j k => M1tied j k + M2pert j k) eta x) < nsq n x.
Proof.
  apply (near_tied_line_local_stability n M1tied M2pert r0 ((DB * DB + CB * CB) / (2 * T)) L eta
           Hr0_pos Hcoercive Hpert_instance HL Hmargin Heta_pos Heta_small x Hx).
Qed.

End TiedLineMultiRegionInstance.
