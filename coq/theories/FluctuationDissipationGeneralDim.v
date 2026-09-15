(**********************************************************************)
(* FluctuationDissipationGeneralDim.v                                  *)
(*                                                                      *)
(* Tier 0 of sources/campo-libre-ataque-plan-2026-08-22.md: generalizes *)
(* FluctuationDissipation.v's scalar (d=1) fluctuation-dissipation      *)
(* identity D_pb=(1/T)Cov_w(V,C)Wq to general dimension d, general      *)
(* region count R. Prerequisite for Tier 1 (local monotonicity survives *)
(* a perturbation of V away from the tied line) -- nothing there can be *)
(* stated precisely without this Jacobian identity in general dimension.*)
(*                                                                      *)
(* Technique: for a fixed axis l, the field's exponent restricted to    *)
(* the line p0+t*e_l is AFFINE in the scalar t (not purely linear, the  *)
(* way FluctuationDissipation.v's own alpha(N,i):=N*C(i) is) -- it has  *)
(* an extra region-dependent constant term dot(Wq p0, C_i) that does    *)
(* NOT depend on t. This file is self-contained (does not Require      *)
(* Import FluctuationDissipation.v) and re-derives the same chain-rule  *)
(* argument directly for this affine exponent, entry by entry: the      *)
(* extra constant differentiates to 0, so every derivative computation  *)
(* below has exactly the same shape as FluctuationDissipation.v's own,  *)
(* with one extra additive term that vanishes under derivable_pt_lim.   *)
(* Kept self-contained rather than importing that file, matching this   *)
(* project's own documented collision-avoidance precedent (PsdRepeller.v*)
(* re-deriving Cauchy-Schwarz locally rather than fighting a cross-file *)
(* name collision) -- here the risk avoided is relying on the exact,    *)
(* easy-to-get-wrong argument order Coq's Section mechanism assigns to  *)
(* auto-generalized definitions from another file.                      *)
(*                                                                      *)
(* Scope, stated honestly: this proves the Jacobian identity ENTRY BY   *)
(* ENTRY (fixed k, fixed l) via a genuine derivative computation, for   *)
(* the FREE field (V and C unrelated) -- no tied-gradient assumption    *)
(* anywhere in this file. It does not itself say anything about         *)
(* monotonicity, stability, or the tied/satiated branch; it only        *)
(* supplies the identity Tier 1 needs as a building block.               *)
(*                                                                      *)
(* Verification: run                                                    *)
(* `./coq/check.sh theories/FluctuationDissipationGeneralDim.v`.        *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section FluctuationDissipationGeneralDim.

Variable nR : nat.            (* region count is nR+1 *)
Variable d : nat.             (* dimension count is d+1 *)
Variable Ccal : nat -> nat -> R.   (* Ccal i : the i-th region's key vector *)
Variable Vcal : nat -> nat -> R.   (* Vcal i : the i-th region's value vector *)
Variable Wq : nat -> nat -> R.     (* (d+1)x(d+1) matrix *)
Variable T : R.
Hypothesis HT : T > 0.

Lemma Tne : T <> 0.
Proof. apply Rgt_not_eq. exact HT. Qed.

(* --- generic sum_f_R0 helpers (same idiom as every other file) --- *)

Lemma sum_f_R0_ext (f g : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> f i = g i) -> sum_f_R0 f m = sum_f_R0 g m.
Proof.
  induction m as [| m IH]; intro Hfg.
  - simpl. apply Hfg, le_n.
  - simpl. rewrite IH, (Hfg (S m) (le_n _)).
    + reflexivity.
    + intros i Hi. apply Hfg, le_S, Hi.
Qed.

Lemma sum_f_R0_scal (f : nat -> R) (c : R) (m : nat) :
  sum_f_R0 (fun i => c * f i) m = c * sum_f_R0 f m.
Proof. induction m as [| m IH]; simpl; [reflexivity | rewrite IH; ring]. Qed.

Lemma sum_f_R0_plus (f g : nat -> R) (m : nat) :
  sum_f_R0 (fun i => f i + g i) m = sum_f_R0 f m + sum_f_R0 g m.
Proof. induction m as [| m IH]; simpl; [reflexivity | rewrite IH; ring]. Qed.

Lemma sum_f_R0_minus (f g : nat -> R) (m : nat) :
  sum_f_R0 (fun i => f i - g i) m = sum_f_R0 f m - sum_f_R0 g m.
Proof. induction m as [| m IH]; simpl; [reflexivity | rewrite IH; ring]. Qed.

Lemma sum_f_R0_derivable (f f' : nat -> R -> R) (x0 : R) (m : nat) :
  (forall i, (i <= m)%nat -> derivable_pt_lim (f i) x0 (f' i x0)) ->
  derivable_pt_lim (fun x => sum_f_R0 (fun i => f i x) m) x0
                    (sum_f_R0 (fun i => f' i x0) m).
Proof.
  induction m as [| m IH]; intro Hd.
  - simpl. apply Hd, le_n.
  - simpl. apply derivable_pt_lim_plus.
    + apply IH. intros i Hi. apply Hd, le_S, Hi.
    + apply Hd, le_n.
Qed.

Lemma sum_f_R0_pos (f : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> f i > 0) -> sum_f_R0 f m > 0.
Proof.
  induction m as [| m IH]; intro Hf.
  - simpl. apply Hf, le_n.
  - simpl. assert (f (S m) > 0) by (apply Hf, le_n).
    assert (sum_f_R0 f m > 0) by (apply IH; intros i Hi; apply Hf, le_S, Hi).
    lra.
Qed.

(* Transport a derivable_pt_lim fact across two functions that agree
   EVERYWHERE (a pointwise hypothesis, not a function-equality one) --
   avoids depending on Coq.Logic.FunctionalExtensionality, which this
   project's WASM build does not load. *)
Lemma derivable_pt_lim_pointwise_eq (f g : R -> R) (x0 l : R) :
  (forall t, f t = g t) -> derivable_pt_lim f x0 l -> derivable_pt_lim g x0 l.
Proof.
  intros Hfg Hf eps Heps.
  destruct (Hf eps Heps) as [delta Hdelta].
  exists delta. intros h Hh0 Hhd.
  rewrite <- (Hfg (x0 + h)), <- (Hfg x0).
  apply Hdelta; assumption.
Qed.

(* --- vectors, matrices, the field itself (Definicion 1, general dim) --- *)

Definition dotv (u v : nat -> R) : R := sum_f_R0 (fun i => u i * v i) d.
Definition mv (M : nat -> nat -> R) (u : nat -> R) : nat -> R :=
  fun k => sum_f_R0 (fun l => M k l * u l) d.

Definition alphavec (p : nat -> R) (i : nat) : R := dotv (mv Wq p) (Ccal i).
Definition expwvec (p : nat -> R) (i : nat) : R := exp (alphavec p i / T).

Lemma expwvec_pos : forall p i, expwvec p i > 0.
Proof. intros p i. unfold expwvec. apply exp_pos. Qed.

Definition Zpartvec (p : nat -> R) : R := sum_f_R0 (expwvec p) nR.

Lemma Zpartvec_pos : forall p, Zpartvec p > 0.
Proof. intro p. apply sum_f_R0_pos. intros i _. apply expwvec_pos. Qed.

Definition weightvec (p : nat -> R) (i : nat) : R := expwvec p i / Zpartvec p.
Definition behaviorvec (p : nat -> R) (k : nat) : R :=
  sum_f_R0 (fun i => weightvec p i * Vcal i k) nR.

(* --- the restriction to a single coordinate line, matching       --- *)
(* --- PerturbationMeasurementAxisProbe.v's `along` convention exactly.     --- *)

Definition e_ (l : nat) : nat -> R := fun m => if Nat.eq_dec m l then 1 else 0.

Definition along (p0 : nat -> R) (l : nat) (t : R) : nat -> R :=
  fun m => if Nat.eq_dec m l then p0 m + t else p0 m.

(* The exponent restricted to the line is AFFINE in t: a constant term
   (the exponent's own value at p0) plus t times a slope that does not
   depend on t -- the one genuine difference from FluctuationDissipation.v's
   purely linear alpha(N,i):=N*C(i). *)
Definition Kconst (p0 : nat -> R) (i : nat) : R := alphavec p0 i.
Definition Ctilde (p0 : nat -> R) (l i : nat) : R := dotv (mv Wq (e_ l)) (Ccal i).

Lemma mv_along (p0 : nat -> R) (l : nat) (t : R) (m : nat) :
  mv Wq (along p0 l t) m = mv Wq p0 m + t * mv Wq (e_ l) m.
Proof.
  unfold mv, along, e_.
  transitivity (sum_f_R0 (fun j => Wq m j * p0 j + t * (Wq m j * (if Nat.eq_dec j l then 1 else 0))) d).
  - apply sum_f_R0_ext. intros j _.
    destruct (Nat.eq_dec j l); ring.
  - rewrite sum_f_R0_plus, sum_f_R0_scal. reflexivity.
Qed.

Lemma alphavec_along (p0 : nat -> R) (l i : nat) (t : R) :
  alphavec (along p0 l t) i = Kconst p0 i + t * Ctilde p0 l i.
Proof.
  unfold alphavec, dotv, Kconst, Ctilde.
  transitivity (sum_f_R0 (fun m => (mv Wq p0 m + t * mv Wq (e_ l) m) * Ccal i m) d).
  - apply sum_f_R0_ext. intros m _. rewrite mv_along. reflexivity.
  - transitivity (sum_f_R0 (fun m => mv Wq p0 m * Ccal i m) d
                  + t * sum_f_R0 (fun m => mv Wq (e_ l) m * Ccal i m) d).
    + rewrite <- sum_f_R0_scal, <- sum_f_R0_plus.
      apply sum_f_R0_ext. intros m _. ring.
    + reflexivity.
Qed.

(* --- chain-rule derivatives along the line, mirroring                --- *)
(* --- FluctuationDissipation.v's alphaT_deriv/expw_deriv/Zpart_deriv/  --- *)
(* --- weight_deriv exactly, with the extra constant Kconst i vanishing --- *)
(* --- under differentiation (derivable_pt_lim_const). --- *)

Lemma lin_deriv (c t0 : R) : derivable_pt_lim (fun t => t * c) t0 c.
Proof.
  assert (H : derivable_pt_lim (fun t => t * c) t0 (1 * c + t0 * 0)).
  { apply derivable_pt_lim_mult.
    - apply derivable_pt_lim_id.
    - apply derivable_pt_lim_const. }
  replace (1 * c + t0 * 0) with c in H by ring.
  exact H.
Qed.

Lemma alphaT_along_deriv (p0 : nat -> R) (l i : nat) (t0 : R) :
  derivable_pt_lim (fun t => alphavec (along p0 l t) i / T) t0 (Ctilde p0 l i / T).
Proof.
  apply (derivable_pt_lim_pointwise_eq (fun t => (Kconst p0 i + t * Ctilde p0 l i) / T)).
  - intro t. rewrite (alphavec_along p0 l i t). reflexivity.
  - assert (Hnum : derivable_pt_lim (fun t => Kconst p0 i + t * Ctilde p0 l i) t0
                     (0 + Ctilde p0 l i)).
    { apply derivable_pt_lim_plus.
      - apply derivable_pt_lim_const.
      - apply lin_deriv. }
    replace (0 + Ctilde p0 l i) with (Ctilde p0 l i) in Hnum by ring.
    pose proof (derivable_pt_lim_div
                  (fun t => Kconst p0 i + t * Ctilde p0 l i) (fun _ => T) t0
                  (Ctilde p0 l i) 0 Hnum (derivable_pt_lim_const T t0) Tne) as Hd.
    simpl in Hd.
    match type of Hd with
    | derivable_pt_lim _ _ ?e => replace e with (Ctilde p0 l i / T) in Hd
        by (unfold Rsqr; field; exact Tne)
    end.
    exact Hd.
Qed.

Lemma expw_along_deriv (p0 : nat -> R) (l i : nat) (t0 : R) :
  derivable_pt_lim (fun t => expwvec (along p0 l t) i) t0
                    (Ctilde p0 l i / T * expwvec (along p0 l t0) i).
Proof.
  pose proof (derivable_pt_lim_comp
                (fun t => alphavec (along p0 l t) i / T) exp t0
                (Ctilde p0 l i / T) (exp (alphavec (along p0 l t0) i / T))
                (alphaT_along_deriv p0 l i t0)
                (derivable_pt_lim_exp (alphavec (along p0 l t0) i / T))) as H.
  simpl in H.
  unfold expwvec.
  match type of H with
  | derivable_pt_lim _ _ ?e => replace e
      with (Ctilde p0 l i / T * exp (alphavec (along p0 l t0) i / T)) in H by ring
  end.
  exact H.
Qed.

Lemma Zpart_along_deriv (p0 : nat -> R) (l : nat) (t0 : R) :
  derivable_pt_lim (fun t => Zpartvec (along p0 l t)) t0
    (sum_f_R0 (fun i => Ctilde p0 l i / T * expwvec (along p0 l t0) i) nR).
Proof.
  unfold Zpartvec.
  apply (sum_f_R0_derivable (fun i t => expwvec (along p0 l t) i)
           (fun i t => Ctilde p0 l i / T * expwvec (along p0 l t) i) t0 nR).
  intros i _. apply expw_along_deriv.
Qed.

Definition Susc (p0 : nat -> R) (l : nat) (t0 : R) : R :=
  sum_f_R0 (fun j => Ctilde p0 l j / T * expwvec (along p0 l t0) j) nR
  / Zpartvec (along p0 l t0).

Lemma weight_deriv_algebra (p0 : nat -> R) (l i : nat) (t0 : R) :
  (Ctilde p0 l i / T * expwvec (along p0 l t0) i * Zpartvec (along p0 l t0)
   - expwvec (along p0 l t0) i
     * sum_f_R0 (fun j => Ctilde p0 l j / T * expwvec (along p0 l t0) j) nR)
  / (Zpartvec (along p0 l t0) * Zpartvec (along p0 l t0))
  = weightvec (along p0 l t0) i * (Ctilde p0 l i / T - Susc p0 l t0).
Proof.
  assert (HZ : Zpartvec (along p0 l t0) <> 0) by (apply Rgt_not_eq, Zpartvec_pos).
  unfold weightvec, Susc.
  field. split; [exact HZ | exact Tne].
Qed.

Lemma weight_along_deriv (p0 : nat -> R) (l i : nat) (t0 : R) :
  derivable_pt_lim (fun t => weightvec (along p0 l t) i) t0
    (weightvec (along p0 l t0) i * (Ctilde p0 l i / T - Susc p0 l t0)).
Proof.
  pose proof (derivable_pt_lim_div
                (fun t => expwvec (along p0 l t) i) (fun t => Zpartvec (along p0 l t)) t0
                (Ctilde p0 l i / T * expwvec (along p0 l t0) i)
                (sum_f_R0 (fun j => Ctilde p0 l j / T * expwvec (along p0 l t0) j) nR)
                (expw_along_deriv p0 l i t0) (Zpart_along_deriv p0 l t0)
                (Rgt_not_eq _ _ (Zpartvec_pos (along p0 l t0))))
    as H.
  simpl in H.
  rewrite <- (weight_deriv_algebra p0 l i t0).
  replace ((Ctilde p0 l i / T * expwvec (along p0 l t0) i * Zpartvec (along p0 l t0)
            - sum_f_R0 (fun j => Ctilde p0 l j / T * expwvec (along p0 l t0) j) nR
              * expwvec (along p0 l t0) i) / (Zpartvec (along p0 l t0))²)
    with ((Ctilde p0 l i / T * expwvec (along p0 l t0) i * Zpartvec (along p0 l t0)
           - expwvec (along p0 l t0) i
             * sum_f_R0 (fun j => Ctilde p0 l j / T * expwvec (along p0 l t0) j) nR)
          / (Zpartvec (along p0 l t0) * Zpartvec (along p0 l t0))) in H.
  - exact H.
  - unfold Rsqr. field. split; [exact Tne | apply Rgt_not_eq, Zpartvec_pos].
Qed.

Lemma Susc_eq_weighted_avg (p0 : nat -> R) (l : nat) (t0 : R) :
  Susc p0 l t0 = sum_f_R0 (fun j => weightvec (along p0 l t0) j * (Ctilde p0 l j / T)) nR.
Proof.
  unfold Susc.
  rewrite (sum_f_R0_ext (fun j => weightvec (along p0 l t0) j * (Ctilde p0 l j / T))
                         (fun j => / Zpartvec (along p0 l t0)
                                    * (Ctilde p0 l j / T * expwvec (along p0 l t0) j)) nR).
  - rewrite sum_f_R0_scal. unfold Rdiv. ring.
  - intros j _. unfold weightvec, Rdiv. ring.
Qed.

(* --- values at t=0 collapse back to the un-restricted field: pointwise --- *)
(* --- facts, not function equalities, so no extensionality is needed.   --- *)

Lemma mv_along0 (p0 : nat -> R) (l m : nat) : mv Wq (along p0 l 0) m = mv Wq p0 m.
Proof. rewrite (mv_along p0 l 0 m). ring. Qed.

Lemma alphavec_along0 (p0 : nat -> R) (l i : nat) :
  alphavec (along p0 l 0) i = alphavec p0 i.
Proof. rewrite (alphavec_along p0 l i 0). unfold Kconst. ring. Qed.

Lemma expwvec_along0 (p0 : nat -> R) (l i : nat) :
  expwvec (along p0 l 0) i = expwvec p0 i.
Proof. unfold expwvec. rewrite alphavec_along0. reflexivity. Qed.

Lemma Zpartvec_along0 (p0 : nat -> R) (l : nat) :
  Zpartvec (along p0 l 0) = Zpartvec p0.
Proof.
  unfold Zpartvec. apply sum_f_R0_ext. intros i _. apply expwvec_along0.
Qed.

Lemma weightvec_along0 (p0 : nat -> R) (l i : nat) :
  weightvec (along p0 l 0) i = weightvec p0 i.
Proof.
  unfold weightvec. rewrite expwvec_along0, Zpartvec_along0. reflexivity.
Qed.

Lemma Susc_along0 (p0 : nat -> R) (l : nat) :
  Susc p0 l 0 = sum_f_R0 (fun j => weightvec p0 j * Ctilde p0 l j) nR / T.
Proof.
  rewrite Susc_eq_weighted_avg.
  rewrite (sum_f_R0_ext (fun j => weightvec (along p0 l 0) j * (Ctilde p0 l j / T))
                         (fun j => weightvec p0 j * (Ctilde p0 l j / T)) nR).
  - rewrite (sum_f_R0_ext (fun j => weightvec p0 j * (Ctilde p0 l j / T))
                           (fun j => / T * (weightvec p0 j * Ctilde p0 l j)) nR).
    + rewrite sum_f_R0_scal. unfold Rdiv. ring.
    + intros j _. unfold Rdiv. ring.
  - intros j _. rewrite weightvec_along0. reflexivity.
Qed.

(* --- the entry-wise Jacobian identity: the main theorem of this file --- *)

Theorem fluctuation_dissipation_general_dim (p0 : nat -> R) (l k : nat) :
  derivable_pt_lim (fun t => behaviorvec (along p0 l t) k) 0
    ((sum_f_R0 (fun i => weightvec p0 i * Vcal i k * Ctilde p0 l i) nR
      - behaviorvec p0 k * sum_f_R0 (fun j => weightvec p0 j * Ctilde p0 l j) nR) / T).
Proof.
  unfold behaviorvec at 1.
  assert (Hraw : derivable_pt_lim (fun t => sum_f_R0 (fun i => weightvec (along p0 l t) i * Vcal i k) nR) 0
                   (sum_f_R0 (fun i => weightvec (along p0 l 0) i
                                        * (Ctilde p0 l i / T - Susc p0 l 0) * Vcal i k) nR)).
  { apply (sum_f_R0_derivable (fun i t => weightvec (along p0 l t) i * Vcal i k)
             (fun i t => weightvec (along p0 l t) i * (Ctilde p0 l i / T - Susc p0 l t) * Vcal i k)
             0 nR).
    intros i _.
    assert (H := weight_along_deriv p0 l i 0).
    assert (Hm : derivable_pt_lim (fun t => weightvec (along p0 l t) i * Vcal i k) 0
                   (weightvec (along p0 l 0) i * (Ctilde p0 l i / T - Susc p0 l 0) * Vcal i k
                    + weightvec (along p0 l 0) i * 0)).
    { apply derivable_pt_lim_mult.
      - exact H.
      - apply derivable_pt_lim_const. }
    replace (weightvec (along p0 l 0) i * (Ctilde p0 l i / T - Susc p0 l 0) * Vcal i k
             + weightvec (along p0 l 0) i * 0)
      with (weightvec (along p0 l 0) i * (Ctilde p0 l i / T - Susc p0 l 0) * Vcal i k) in Hm
      by ring.
    exact Hm. }
  assert (Hraw' : derivable_pt_lim (fun t => sum_f_R0 (fun i => weightvec (along p0 l t) i * Vcal i k) nR) 0
                    (sum_f_R0 (fun i => weightvec p0 i
                                         * (Ctilde p0 l i / T - Susc p0 l 0) * Vcal i k) nR)).
  { assert (Hval : sum_f_R0 (fun i => weightvec (along p0 l 0) i
                                       * (Ctilde p0 l i / T - Susc p0 l 0) * Vcal i k) nR
                  = sum_f_R0 (fun i => weightvec p0 i
                                       * (Ctilde p0 l i / T - Susc p0 l 0) * Vcal i k) nR).
    { apply sum_f_R0_ext. intros i _. rewrite weightvec_along0. reflexivity. }
    rewrite Hval in Hraw. exact Hraw. }
  clear Hraw.
  assert (Hpt : sum_f_R0 (fun i => weightvec p0 i * (Ctilde p0 l i / T - Susc p0 l 0) * Vcal i k) nR
              = sum_f_R0 (fun i => weightvec p0 i * Vcal i k * Ctilde p0 l i / T) nR
                - sum_f_R0 (fun i => Susc p0 l 0 * (weightvec p0 i * Vcal i k)) nR).
  { rewrite <- sum_f_R0_minus. apply sum_f_R0_ext. intros i _. unfold Rdiv. ring. }
  assert (H1 : sum_f_R0 (fun i => weightvec p0 i * Vcal i k * Ctilde p0 l i / T) nR
             = sum_f_R0 (fun i => weightvec p0 i * Vcal i k * Ctilde p0 l i) nR / T).
  { rewrite (sum_f_R0_ext (fun i => weightvec p0 i * Vcal i k * Ctilde p0 l i / T)
                           (fun i => / T * (weightvec p0 i * Vcal i k * Ctilde p0 l i)) nR).
    - rewrite sum_f_R0_scal. unfold Rdiv. ring.
    - intros i _. unfold Rdiv. ring. }
  assert (H2 : sum_f_R0 (fun i => Susc p0 l 0 * (weightvec p0 i * Vcal i k)) nR
             = Susc p0 l 0 * behaviorvec p0 k).
  { unfold behaviorvec. rewrite sum_f_R0_scal. reflexivity. }
  assert (H3 : Susc p0 l 0 = sum_f_R0 (fun j => weightvec p0 j * Ctilde p0 l j) nR / T)
    by (apply Susc_along0).
  assert (Heq :
    sum_f_R0 (fun i => weightvec p0 i * (Ctilde p0 l i / T - Susc p0 l 0) * Vcal i k) nR
    = (sum_f_R0 (fun i => weightvec p0 i * Vcal i k * Ctilde p0 l i) nR
       - behaviorvec p0 k * sum_f_R0 (fun j => weightvec p0 j * Ctilde p0 l j) nR) / T).
  { rewrite Hpt, H1, H2, H3. unfold Rdiv. ring. }
  rewrite Heq in Hraw'.
  exact Hraw'.
Qed.

End FluctuationDissipationGeneralDim.
