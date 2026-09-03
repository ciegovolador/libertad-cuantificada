(**********************************************************************)
(* Principio (medicion por perturbacion, forma general), part (c):      *)
(* "medicion por par finito, exacta solo si p=q=1" -- the vector TFC,    *)
(* Proposicion 20's own headline claim: u(v2)-u(v1) = Gammabar(v2-v1),   *)
(* Gammabar := int_0^1 Gamma(seg(t)) dt, seg(t):=v1+t(v2-v1).           *)
(*                                                                       *)
(* Confirmed via probe (2026-08-21, Check/Search through check.sh) that  *)
(* Coq.Reals.RiemannInt -- RiemannInt_P20/P29, FTC_P1, primitive,        *)
(* antiderivative_Ucte, RiemannInt_P10/P13 -- IS present, compiled,      *)
(* inside the coq-reals.coq-pkg bundle check.sh loads. The biggest risk  *)
(* flagged when this was deferred in the Phase-1 plan ("unknown whether  *)
(* RiemannInt loads under jsCoq") no longer applies.                    *)
(*                                                                       *)
(* Proof recipe: g_k(t):=u_k(seg t) restricted to the segment is a       *)
(* plain R->R curve (same "vector = family of scalar functions"          *)
(* convention as PerturbationMeasurementAxisProbe.v/LyapunovQuadraticDerivative). *)
(* Its derivative Dg_k(t) is the chain-rule expression through Gamma     *)
(* (Hchain -- "u is C^1" mechanized through its consequence, same        *)
(* import-not-rederive convention as Pursuit.v's Hderiv). g_k is then    *)
(* an antiderivative of Dg_k on [0,1] by construction; RiemannInt_P29     *)
(* gives Coq's own canonical antiderivative for the SAME Dg_k (built     *)
(* from continuity, Hcont_entry -- Gamma continuous along the segment,   *)
(* entrywise); antiderivative_Ucte says two antiderivatives of the same  *)
(* function differ by a constant, which cancels in g_k(1)-g_k(0);        *)
(* RiemannInt_P20 relates that canonical antiderivative's endpoint        *)
(* difference to RiemannInt itself. Finally RiemannInt_P10/P13 (finite    *)
(* linearity, by induction on the entrywise sum, same technique as        *)
(* BendixsonGeneralDim.v's own sum_f_R0_plus/scal) pull the sum out of    *)
(* the integral entrywise, giving Gammabar directly.                     *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import FunctionalExtensionality.
Open Scope R_scope.

Section PrincipioC.

Variable n : nat.
Variable u_ : nat -> (nat -> R) -> R.
Variable Gamma : (nat -> R) -> nat -> nat -> R.
Variable v1 v2 : nat -> R.

Definition seg (t : R) (i : nat) : R := v1 i + t * (v2 i - v1 i).
Definition g (k : nat) (t : R) : R := u_ k (seg t).
Definition Dg (k : nat) (t : R) : R :=
  sum_f_R0 (fun l => (v2 l - v1 l) * Gamma (seg t) k l) n.

Hypothesis Hchain : forall k t, 0 <= t <= 1 -> derivable_pt_lim (g k) t (Dg k t).
Hypothesis Hcont_entry :
  forall k l t, 0 <= t <= 1 -> continuity_pt (fun s => Gamma (seg s) k l) t.

(* ---- continuity of the assembled derivative Dg k, from entrywise      *)
(*      continuity of Gamma along the segment ------------------------- *)

Lemma continuity_pt_sum_f_R0 (F : nat -> R -> R) (m : nat) (t : R) :
  (forall l, (l <= m)%nat -> continuity_pt (F l) t) ->
  continuity_pt (fun s => sum_f_R0 (fun l => F l s) m) t.
Proof.
  induction m as [|m IH]; intro HF; simpl.
  - apply HF. lia.
  - apply (continuity_pt_plus (fun s => sum_f_R0 (fun l => F l s) m) (F (S m)) t).
    + apply IH. intros l Hl. apply HF. lia.
    + apply HF. lia.
Qed.

Lemma Dg_continuous (k : nat) (t : R) (Ht : 0 <= t <= 1) : continuity_pt (Dg k) t.
Proof.
  unfold Dg. apply continuity_pt_sum_f_R0. intros l _.
  apply (continuity_pt_mult (fun _ => v2 l - v1 l) (fun s => Gamma (seg s) k l) t).
  - apply continuity_pt_const. unfold constant. reflexivity.
  - apply Hcont_entry, Ht.
Qed.

(* ---- FTC glue: g k is one antiderivative of Dg k on [0,1]; Coq's own  *)
(*      canonical antiderivative (via continuity) is another; they       *)
(*      differ by a constant that cancels at the endpoints -------------- *)

Lemma g_is_antiderivative (k : nat) : antiderivative (Dg k) (g k) 0 1.
Proof.
  split; [| exact Rle_0_1].
  intros t Ht.
  assert (Hdpl := Hchain k t Ht).
  pose (pr := exist (fun l => derivable_pt_lim (g k) t l) (Dg k t) Hdpl
              : derivable_pt (g k) t).
  exists pr. symmetry.
  exact (proj2 (derive_pt_eq (g k) t (Dg k t) pr) Hdpl).
Qed.

Definition Dg_pr (k : nat) : forall x, 0 <= x -> x <= 1 -> Riemann_integrable (Dg k) 0 x.
Proof. apply FTC_P1; [exact Rle_0_1 | exact (Dg_continuous k)]. Defined.

Definition Ph (k : nat) : R -> R := primitive Rle_0_1 (Dg_pr k).

Lemma Ph_is_antiderivative (k : nat) : antiderivative (Dg k) (Ph k) 0 1.
Proof. unfold Ph, Dg_pr. apply RiemannInt_P29. Qed.

Lemma g_minus_Ph_const (k : nat) :
  exists c : R, forall x, 0 <= x <= 1 -> g k x = Ph k x + c.
Proof.
  apply (antiderivative_Ucte (Dg k) (g k) (Ph k) 0 1).
  - apply g_is_antiderivative.
  - apply Ph_is_antiderivative.
Qed.

Lemma g_endpoints_eq_Ph_endpoints (k : nat) :
  g k 1 - g k 0 = Ph k 1 - Ph k 0.
Proof.
  destruct (g_minus_Ph_const k) as [c Hc].
  rewrite (Hc 1 (conj Rle_0_1 (Rle_refl 1))).
  rewrite (Hc 0 (conj (Rle_refl 0) Rle_0_1)).
  ring.
Qed.

Lemma Ph_endpoints_eq_RiemannInt (k : nat) (pr0 : Riemann_integrable (Dg k) 0 1) :
  Ph k 1 - Ph k 0 = RiemannInt pr0.
Proof.
  unfold Ph.
  rewrite (RiemannInt_P20 Rle_0_1 (Dg_pr k) pr0).
  reflexivity.
Qed.

Theorem g_FTC (k : nat) (pr0 : Riemann_integrable (Dg k) 0 1) :
  g k 1 - g k 0 = RiemannInt pr0.
Proof.
  rewrite g_endpoints_eq_Ph_endpoints. apply Ph_endpoints_eq_RiemannInt.
Qed.

(* ---- entrywise integrability and Gammabar := int_0^1 Gamma(seg t) dt  *)

Definition Gamma_entry_pr (k l : nat) : Riemann_integrable (fun t => Gamma (seg t) k l) 0 1 :=
  continuity_implies_RiemannInt Rle_0_1 (Hcont_entry k l).

Definition Gammabar (k l : nat) : R := RiemannInt (Gamma_entry_pr k l).

Definition zero_pr : Riemann_integrable (fun _ : R => 0) 0 1.
Proof.
  apply continuity_implies_RiemannInt; [exact Rle_0_1 |].
  intros x _. apply continuity_pt_const. unfold constant. reflexivity.
Defined.

(* ---- entrywise integrability of the scaled entry, by induction over  *)
(*      the sum -- same recursive shape as BendixsonGeneralDim.v's own  *)
(*      sum_f_R0_plus/scal, transparent (Fixpoint, not Qed) so its exact *)
(*      construction is available for the value identity below. -------- *)

Fixpoint sum_integrable (k m : nat) :
    Riemann_integrable (fun t => sum_f_R0 (fun l => (v2 l - v1 l) * Gamma (seg t) k l) m) 0 1 :=
  match m with
  | 0%nat =>
      Riemann_integrable_ext (fun t => (v2 0 - v1 0) * Gamma (seg t) k 0)
        (fun x _ => Rplus_0_l _)
        (RiemannInt_P10 (v2 0 - v1 0) zero_pr (Gamma_entry_pr k 0))
  | S m' =>
      RiemannInt_P10 (v2 (S m') - v1 (S m')) (sum_integrable k m') (Gamma_entry_pr k (S m'))
  end.

(* ---- the value identity: pulling the sum out of the integral --------- *)

Theorem sum_integral_eq (k m : nat) :
  RiemannInt (sum_integrable k m) = sum_f_R0 (fun l => (v2 l - v1 l) * Gammabar k l) m.
Proof.
  induction m as [|m IH].
  - change (RiemannInt (sum_integrable k 0) = (v2 0 - v1 0) * Gammabar k 0).
    assert (H := RiemannInt_P13 zero_pr (Gamma_entry_pr k 0)
                   (RiemannInt_P10 (v2 0 - v1 0) zero_pr (Gamma_entry_pr k 0))).
    assert (Hz : RiemannInt zero_pr = 0).
    { pose proof (RiemannInt_const_bound zero_pr Rle_0_1
                    (fun x _ => conj (Rle_refl 0) (Rle_refl 0))) as Hb.
      lra. }
    assert (Hbridge := RiemannInt_P18
                   (RiemannInt_P10 (v2 0 - v1 0) zero_pr (Gamma_entry_pr k 0))
                   (sum_integrable k 0) Rle_0_1 (fun x _ => Rplus_0_l _)).
    unfold Gammabar. rewrite <- Hbridge, H, Hz. ring.
  - change (RiemannInt (sum_integrable k (S m)) =
              sum_f_R0 (fun l => (v2 l - v1 l) * Gammabar k l) m
              + (v2 (S m) - v1 (S m)) * Gammabar k (S m)).
    transitivity (RiemannInt (sum_integrable k m)
                  + (v2 (S m) - v1 (S m)) * RiemannInt (Gamma_entry_pr k (S m))).
    + exact (@RiemannInt_P13
               (fun t => sum_f_R0 (fun l0 => (v2 l0 - v1 l0) * Gamma (seg t) k l0) m)
               (fun t => Gamma (seg t) k (S m)) 0 1 (v2 (S m) - v1 (S m))
               (sum_integrable k m) (Gamma_entry_pr k (S m)) (sum_integrable k (S m))).
    + rewrite IH. unfold Gammabar. reflexivity.
Qed.

(* ---- assembly: the headline vector TFC identity ----------------------- *)

Theorem vector_TFC (k : nat) :
  u_ k v2 - u_ k v1 = sum_f_R0 (fun l => (v2 l - v1 l) * Gammabar k l) n.
Proof.
  rewrite <- sum_integral_eq.
  assert (Hseg1 : seg 1 = v2).
  { apply functional_extensionality. intros i. unfold seg. ring. }
  assert (Hseg0 : seg 0 = v1).
  { apply functional_extensionality. intros i. unfold seg. ring. }
  assert (Hg1 : g k 1 = u_ k v2) by (unfold g; rewrite Hseg1; reflexivity).
  assert (Hg0 : g k 0 = u_ k v1) by (unfold g; rewrite Hseg0; reflexivity).
  rewrite <- Hg1, <- Hg0.
  apply (g_FTC k (sum_integrable k n)).
Qed.

End PrincipioC.
