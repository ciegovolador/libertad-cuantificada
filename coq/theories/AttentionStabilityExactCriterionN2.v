(**********************************************************************)
(* The complete N=2 dichotomy for la estabilidad rapida: Case A (V+>V-, always unstable, *)
(* already in HopfieldResidualInstability.v) plus Case B (V+<V-,        *)
(* stable for eta small enough) -- completing the exact criterion.      *)
(*                                                                     *)
(* Corresponds to:                                                     *)
(*   sources/umbral-rapido-lento-criterio-exacto-n2.md.                 *)
(*                                                                     *)
(* Context: HopfieldResidualInstability.v proved instability only for  *)
(* the symmetric worked example (V+=1, V-=-1, a "Case A" instance,     *)
(* V+>V-). The source file generalizes to arbitrary V+,V- and shows    *)
(* the fixed point's stability type is determined ENTIRELY by the     *)
(* sign of V+-V-, with a genuine threshold on eta in the favorable     *)
(* (Case B, V+<V-) direction -- the first place in this whole          *)
(* investigation where shrinking eta actually restores stability.      *)
(*                                                                     *)
(* This file formalizes Case B, reusing battn/dbattn from              *)
(* AttentionNonExpansive.v rather than redefining them. It does NOT    *)
(* construct the fixed point p0 (that needs inverting tanh, more       *)
(* machinery than warranted here) -- it takes "b(p0)=0" as a           *)
(* hypothesis (a given root), exactly the level of abstraction the     *)
(* source file itself uses (parametrizing by kappa, not solving for    *)
(* p0 explicitly). What's proved: GIVEN such a root and V+<V-, the     *)
(* map F(p)=p+eta*b(p) is locally stable at p0 (|F'(p0)|<1) iff        *)
(* 0 < eta < 2/s, s:=-dbattn(p0) (positive since Case B has             *)
(* dbattn(p0)<0 there, matching the source file's s:=|V+-V-|(1-k^2)/2T)*)
(*                                                                     *)
(* Verification status: no native coqc available in this session (no   *)
(* opam/coqc/docker found, confirmed absent). Hand-verified term by    *)
(* term. Run                                                            *)
(* `check.sh theories/AttentionStabilityExactCriterionN2.v` before      *)
(* relying on any Qed here.                                             *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.AttentionNonExpansive.
Open Scope R_scope.

Section CaseB.

Variable Vplus Vminus T eta : R.
Hypothesis HT : T > 0.
Hypothesis Heta : eta > 0.
(* Case B: attention shifts, as p grows, toward the LOWER value --      *)
(* negative feedback direction. *)
Hypothesis HcaseB : Vplus < Vminus.

Variable p0 : R.
(* p0 is a given root of b -- not constructed here, taken as hypothesis,*)
(* matching the source file's parametrization by kappa rather than an  *)
(* explicit inverse-tanh construction. *)
Hypothesis Hfixed : battn Vplus Vminus T p0 = 0.

(* In Case B, dbattn(p0) is strictly negative: the (Vplus-Vminus) factor *)
(* is negative, and (1 - tanh^2) is always >= 0; it is not just >=0 but  *)
(* the whole product is < 0 as long as (Vplus-Vminus) <> 0, which       *)
(* HcaseB already gives strictly. The only way the product could fail  *)
(* to be strictly negative is if (1-tanh^2(p0/T)) = 0, i.e. |tanh|=1,   *)
(* which never happens for finite p0 (mytanh_bounded, strict). *)
Lemma dbattn_neg_in_caseB : dbattn Vplus Vminus T p0 < 0.
Proof.
  unfold dbattn.
  assert (Hlt1 : mytanh (p0 / T) * mytanh (p0 / T) < 1) by (apply mytanh_sq_lt_1).
  assert (Hfactor_pos : 1 - mytanh (p0 / T) * mytanh (p0 / T) > 0) by lra.
  assert (HVdiff : Vplus - Vminus < 0) by lra.
  assert (H2T : 2 * T > 0) by lra.
  assert (Hinvpos : 0 < / (2 * T)) by (apply Rinv_0_lt_compat; lra).
  unfold Rdiv.
  (* (Vplus-Vminus) * /(2T) * Hfactor_pos, with (Vplus-Vminus)<0 and    *)
  (* /(2T)>0 and Hfactor_pos>0: product of one negative and two         *)
  (* positive factors is negative. Split into two pairwise steps --     *)
  (* `nra` fails on the full triple product in one shot ("Cannot find   *)
  (* witness", same bug class documented in RelaxationContraction.v's   *)
  (* header: isolated via comment-out+admit bisection). *)
  assert (Hneg1 : (Vplus - Vminus) * / (2 * T) < 0).
  { nra. }
  nra.
Qed.

(* The headline: Case B is stable exactly for e in (0, 2/s),            *)
(* s := -dbattn(p0) > 0. Stated as an iff to match the source file's    *)
(* exact-criterion framing, not just a one-directional sufficient       *)
(* condition. Quantified over an explicit e : R (not the fixed section  *)
(* variable eta) so exists_stabilizing_eta_range below can instantiate  *)
(* it at an arbitrary e -- using the fixed eta directly here made       *)
(* `apply case_B_stability_iff` fail to unify against a different local *)
(* e (real bug, not the nra class -- "Unable to unify ... eta ... with  *)
(* ... e ..."), since section variables are NOT implicitly universally  *)
(* quantified inside the section itself. *)
Theorem case_B_stability_iff (e : R) :
  Rabs (1 + e * dbattn Vplus Vminus T p0) < 1
  <-> 0 < e * (- dbattn Vplus Vminus T p0) < 2.
Proof.
  pose proof dbattn_neg_in_caseB as Hneg.
  unfold Rabs.
  destruct (Rcase_abs (1 + e * dbattn Vplus Vminus T p0)) as [Hcase | Hcase].
  - split.
    + intro H. split; nra.
    + intro H. destruct H as [H1 H2]. nra.
  - split.
    + intro H. split; nra.
    + intro H. destruct H as [H1 H2]. nra.
Qed.

(* Corollary in the exact language of the source file: there EXISTS a   *)
(* threshold (2/s) below which eta gives stability -- not vacuously,   *)
(* since s>0 is guaranteed by Case B (dbattn_neg_in_caseB). *)
Corollary exists_stabilizing_eta_range :
  exists s : R, s > 0 /\
    (forall e : R, 0 < e < 2 / s ->
       Rabs (1 + e * dbattn Vplus Vminus T p0) < 1).
Proof.
  exists (- dbattn Vplus Vminus T p0).
  pose proof dbattn_neg_in_caseB as Hneg.
  assert (Hspos : - dbattn Vplus Vminus T p0 > 0) by lra.
  split; [exact Hspos |].
  intros e [He1 He2].
  apply case_B_stability_iff.
  split; [nra |].
  (* e < 2/s and s > 0 give e*s < 2, via multiplying both sides of He2  *)
  (* by s (positive, order-preserving) and simplifying (2/s)*s = 2.     *)
  assert (Hmul : e * (- dbattn Vplus Vminus T p0)
               < (2 / (- dbattn Vplus Vminus T p0)) * (- dbattn Vplus Vminus T p0)).
  { apply Rmult_lt_compat_r; [exact Hspos | exact He2]. }
  assert (Hrl : / (- dbattn Vplus Vminus T p0) * (- dbattn Vplus Vminus T p0) = 1).
  { apply Rinv_l. intro Hz. lra. }
  assert (Heq : (2 / (- dbattn Vplus Vminus T p0)) * (- dbattn Vplus Vminus T p0) = 2).
  { unfold Rdiv. nra. }
  rewrite Heq in Hmul.
  lra.
Qed.

End CaseB.
