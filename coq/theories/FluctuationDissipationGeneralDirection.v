(**********************************************************************)
(* FluctuationDissipationGeneralDirection.v                            *)
(*                                                                      *)
(* Generalizes FluctuationDissipationGeneralDim.v's own generalization  *)
(* (Tier 0 of sources/campo-libre-ataque-plan-2026-08-22.md) one step    *)
(* further: that file restricts the field to a COORDINATE line          *)
(* p0+t*e_l; nothing in its proof chain actually uses e_l's coordinate   *)
(* structure (it is only ever used as "some fixed vector" via            *)
(* fdg_mv Wq (e_ l)), so the exact same chain-rule argument, entry by entry, *)
(* carries over VERBATIM with e_l replaced by an arbitrary fixed          *)
(* direction u : nat -> R -- mechanical adaptation, not new mathematics. *)
(*                                                                      *)
(* Built 2026-08-27 as the first piece of the chain needed to close       *)
(* `cocoercive_gradient`/`monotone_gradient`                              *)
(* (`coq/theories/BaillonHaddadSatiatedConvergence.v`, Observacion 11)    *)
(* for real: those need the field's Jacobian evaluated along a GENERAL    *)
(* two-point segment (y-x direction), not just coordinate axes -- see     *)
(* `sources/observacion11-cocoercividad-desde-hessiano-2026-08-27.md`.    *)
(* This file supplies exactly that: `fluctuation_dissipation_general_    *)
(* direction` is the same Jacobian identity as Tier 0's own theorem,      *)
(* but for `alongu p0 u t := p0 + t*u`, ANY fixed `u`, not just `e_l`.    *)
(*                                                                        *)
(* Scope, stated honestly: proves the directional derivative identity     *)
(* AT t=0 (matching Tier 0's own scope exactly), for the FREE field (V     *)
(* and C unrelated) -- no tied-gradient assumption anywhere in this file. *)
(* Does NOT itself give the SECOND derivative (the Hessian's action        *)
(* along a general direction, needed for the actual cocoercivity/          *)
(* monotonicity closure) -- that is a further differentiation of THIS      *)
(* file's own derivative formula, not attempted here; a separate,          *)
(* explicitly scoped next step (see the sources doc).                      *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/FluctuationDissipationGeneralDirection.v`.    *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section FluctuationDissipationGeneralDirection.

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

Lemma fdg_sum_f_R0_ext (f g : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> f i = g i) -> sum_f_R0 f m = sum_f_R0 g m.
Proof.
  induction m as [| m IH]; intro Hfg.
  - simpl. apply Hfg, le_n.
  - simpl. rewrite IH, (Hfg (S m) (le_n _)).
    + reflexivity.
    + intros i Hi. apply Hfg, le_S, Hi.
Qed.

Lemma fdg_sum_f_R0_scal (f : nat -> R) (c : R) (m : nat) :
  sum_f_R0 (fun i => c * f i) m = c * sum_f_R0 f m.
Proof. induction m as [| m IH]; simpl; [reflexivity | rewrite IH; ring]. Qed.

Lemma fdg_sum_f_R0_plus (f g : nat -> R) (m : nat) :
  sum_f_R0 (fun i => f i + g i) m = sum_f_R0 f m + sum_f_R0 g m.
Proof. induction m as [| m IH]; simpl; [reflexivity | rewrite IH; ring]. Qed.

Lemma fdg_sum_f_R0_minus (f g : nat -> R) (m : nat) :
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
Definition fdg_mv (M : nat -> nat -> R) (u : nat -> R) : nat -> R :=
  fun k => sum_f_R0 (fun l => M k l * u l) d.

Definition alphavec (p : nat -> R) (i : nat) : R := dotv (fdg_mv Wq p) (Ccal i).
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

Definition alongu (p0 : nat -> R) (u : nat -> R) (t : R) : nat -> R :=
  fun m => p0 m + t * u m.

(* The exponent restricted to the line is AFFINE in t: a constant term
   (the exponent's own value at p0) plus t times a slope that does not
   depend on t -- the one genuine difference from FluctuationDissipation.v's
   purely linear alpha(N,i):=N*C(i). Generalizes FluctuationDissipationGeneralDim.v's
   `along`/`e_` (a coordinate axis direction) to an ARBITRARY fixed direction
   `u : nat -> R` -- nothing below exploits `e_ l`'s coordinate structure, so
   the exact same proof shape carries over verbatim with `fdg_mv Wq (e_ l)`
   replaced by `fdg_mv Wq u`. *)
Definition Kconst (p0 : nat -> R) (i : nat) : R := alphavec p0 i.
Definition Ctilde (p0 : nat -> R) (u : nat -> R) (i : nat) : R := dotv (fdg_mv Wq u) (Ccal i).

Lemma mv_along (p0 : nat -> R) (u : nat -> R) (t : R) (m : nat) :
  fdg_mv Wq (alongu p0 u t) m = fdg_mv Wq p0 m + t * fdg_mv Wq u m.
Proof.
  unfold fdg_mv, alongu.
  transitivity (sum_f_R0 (fun j => Wq m j * p0 j + t * (Wq m j * u j)) d).
  - apply fdg_sum_f_R0_ext. intros j _. ring.
  - rewrite fdg_sum_f_R0_plus, fdg_sum_f_R0_scal. reflexivity.
Qed.

Lemma alphavec_along (p0 : nat -> R) (u : nat -> R) (i : nat) (t : R) :
  alphavec (alongu p0 u t) i = Kconst p0 i + t * Ctilde p0 u i.
Proof.
  unfold alphavec, dotv, Kconst, Ctilde.
  transitivity (sum_f_R0 (fun m => (fdg_mv Wq p0 m + t * fdg_mv Wq u m) * Ccal i m) d).
  - apply fdg_sum_f_R0_ext. intros m _. rewrite mv_along. reflexivity.
  - transitivity (sum_f_R0 (fun m => fdg_mv Wq p0 m * Ccal i m) d
                  + t * sum_f_R0 (fun m => fdg_mv Wq u m * Ccal i m) d).
    + rewrite <- fdg_sum_f_R0_scal, <- fdg_sum_f_R0_plus.
      apply fdg_sum_f_R0_ext. intros m _. ring.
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

Lemma alphaT_along_deriv (p0 : nat -> R) (u : nat -> R) (i : nat) (t0 : R) :
  derivable_pt_lim (fun t => alphavec (alongu p0 u t) i / T) t0 (Ctilde p0 u i / T).
Proof.
  apply (derivable_pt_lim_pointwise_eq (fun t => (Kconst p0 i + t * Ctilde p0 u i) / T)).
  - intro t. rewrite (alphavec_along p0 u i t). reflexivity.
  - assert (Hnum : derivable_pt_lim (fun t => Kconst p0 i + t * Ctilde p0 u i) t0
                     (0 + Ctilde p0 u i)).
    { apply derivable_pt_lim_plus.
      - apply derivable_pt_lim_const.
      - apply lin_deriv. }
    replace (0 + Ctilde p0 u i) with (Ctilde p0 u i) in Hnum by ring.
    pose proof (derivable_pt_lim_div
                  (fun t => Kconst p0 i + t * Ctilde p0 u i) (fun _ => T) t0
                  (Ctilde p0 u i) 0 Hnum (derivable_pt_lim_const T t0) Tne) as Hd.
    simpl in Hd.
    match type of Hd with
    | derivable_pt_lim _ _ ?e => replace e with (Ctilde p0 u i / T) in Hd
        by (unfold Rsqr; field; exact Tne)
    end.
    exact Hd.
Qed.

Lemma expw_along_deriv (p0 : nat -> R) (u : nat -> R) (i : nat) (t0 : R) :
  derivable_pt_lim (fun t => expwvec (alongu p0 u t) i) t0
                    (Ctilde p0 u i / T * expwvec (alongu p0 u t0) i).
Proof.
  pose proof (derivable_pt_lim_comp
                (fun t => alphavec (alongu p0 u t) i / T) exp t0
                (Ctilde p0 u i / T) (exp (alphavec (alongu p0 u t0) i / T))
                (alphaT_along_deriv p0 u i t0)
                (derivable_pt_lim_exp (alphavec (alongu p0 u t0) i / T))) as H.
  simpl in H.
  unfold expwvec.
  match type of H with
  | derivable_pt_lim _ _ ?e => replace e
      with (Ctilde p0 u i / T * exp (alphavec (alongu p0 u t0) i / T)) in H by ring
  end.
  exact H.
Qed.

Lemma Zpart_along_deriv (p0 : nat -> R) (u : nat -> R) (t0 : R) :
  derivable_pt_lim (fun t => Zpartvec (alongu p0 u t)) t0
    (sum_f_R0 (fun i => Ctilde p0 u i / T * expwvec (alongu p0 u t0) i) nR).
Proof.
  unfold Zpartvec.
  apply (sum_f_R0_derivable (fun i t => expwvec (alongu p0 u t) i)
           (fun i t => Ctilde p0 u i / T * expwvec (alongu p0 u t) i) t0 nR).
  intros i _. apply expw_along_deriv.
Qed.

Definition Susc (p0 : nat -> R) (u : nat -> R) (t0 : R) : R :=
  sum_f_R0 (fun j => Ctilde p0 u j / T * expwvec (alongu p0 u t0) j) nR
  / Zpartvec (alongu p0 u t0).

Lemma weight_deriv_algebra (p0 : nat -> R) (u : nat -> R) (i : nat) (t0 : R) :
  (Ctilde p0 u i / T * expwvec (alongu p0 u t0) i * Zpartvec (alongu p0 u t0)
   - expwvec (alongu p0 u t0) i
     * sum_f_R0 (fun j => Ctilde p0 u j / T * expwvec (alongu p0 u t0) j) nR)
  / (Zpartvec (alongu p0 u t0) * Zpartvec (alongu p0 u t0))
  = weightvec (alongu p0 u t0) i * (Ctilde p0 u i / T - Susc p0 u t0).
Proof.
  assert (HZ : Zpartvec (alongu p0 u t0) <> 0) by (apply Rgt_not_eq, Zpartvec_pos).
  unfold weightvec, Susc.
  field. split; [exact HZ | exact Tne].
Qed.

Lemma weight_along_deriv (p0 : nat -> R) (u : nat -> R) (i : nat) (t0 : R) :
  derivable_pt_lim (fun t => weightvec (alongu p0 u t) i) t0
    (weightvec (alongu p0 u t0) i * (Ctilde p0 u i / T - Susc p0 u t0)).
Proof.
  pose proof (derivable_pt_lim_div
                (fun t => expwvec (alongu p0 u t) i) (fun t => Zpartvec (alongu p0 u t)) t0
                (Ctilde p0 u i / T * expwvec (alongu p0 u t0) i)
                (sum_f_R0 (fun j => Ctilde p0 u j / T * expwvec (alongu p0 u t0) j) nR)
                (expw_along_deriv p0 u i t0) (Zpart_along_deriv p0 u t0)
                (Rgt_not_eq _ _ (Zpartvec_pos (alongu p0 u t0))))
    as H.
  simpl in H.
  rewrite <- (weight_deriv_algebra p0 u i t0).
  replace ((Ctilde p0 u i / T * expwvec (alongu p0 u t0) i * Zpartvec (alongu p0 u t0)
            - sum_f_R0 (fun j => Ctilde p0 u j / T * expwvec (alongu p0 u t0) j) nR
              * expwvec (alongu p0 u t0) i) / (Zpartvec (alongu p0 u t0))²)
    with ((Ctilde p0 u i / T * expwvec (alongu p0 u t0) i * Zpartvec (alongu p0 u t0)
           - expwvec (alongu p0 u t0) i
             * sum_f_R0 (fun j => Ctilde p0 u j / T * expwvec (alongu p0 u t0) j) nR)
          / (Zpartvec (alongu p0 u t0) * Zpartvec (alongu p0 u t0))) in H.
  - exact H.
  - unfold Rsqr. field. split; [exact Tne | apply Rgt_not_eq, Zpartvec_pos].
Qed.

Lemma Susc_eq_weighted_avg (p0 : nat -> R) (u : nat -> R) (t0 : R) :
  Susc p0 u t0 = sum_f_R0 (fun j => weightvec (alongu p0 u t0) j * (Ctilde p0 u j / T)) nR.
Proof.
  unfold Susc.
  rewrite (fdg_sum_f_R0_ext (fun j => weightvec (alongu p0 u t0) j * (Ctilde p0 u j / T))
                         (fun j => / Zpartvec (alongu p0 u t0)
                                    * (Ctilde p0 u j / T * expwvec (alongu p0 u t0) j)) nR).
  - rewrite fdg_sum_f_R0_scal. unfold Rdiv. ring.
  - intros j _. unfold weightvec, Rdiv. ring.
Qed.

(* --- values at t=0 collapse back to the un-restricted field: pointwise --- *)
(* --- facts, not function equalities, so no extensionality is needed.   --- *)

Lemma mv_along0 (p0 : nat -> R) (u : nat -> R) (m : nat) : fdg_mv Wq (alongu p0 u 0) m = fdg_mv Wq p0 m.
Proof. rewrite (mv_along p0 u 0 m). ring. Qed.

Lemma alphavec_along0 (p0 : nat -> R) (u : nat -> R) (i : nat) :
  alphavec (alongu p0 u 0) i = alphavec p0 i.
Proof. rewrite (alphavec_along p0 u i 0). unfold Kconst. ring. Qed.

Lemma expwvec_along0 (p0 : nat -> R) (u : nat -> R) (i : nat) :
  expwvec (alongu p0 u 0) i = expwvec p0 i.
Proof. unfold expwvec. rewrite alphavec_along0. reflexivity. Qed.

Lemma Zpartvec_along0 (p0 : nat -> R) (u : nat -> R) :
  Zpartvec (alongu p0 u 0) = Zpartvec p0.
Proof.
  unfold Zpartvec. apply fdg_sum_f_R0_ext. intros i _. apply expwvec_along0.
Qed.

Lemma weightvec_along0 (p0 : nat -> R) (u : nat -> R) (i : nat) :
  weightvec (alongu p0 u 0) i = weightvec p0 i.
Proof.
  unfold weightvec. rewrite expwvec_along0, Zpartvec_along0. reflexivity.
Qed.

Lemma Susc_along0 (p0 : nat -> R) (u : nat -> R) :
  Susc p0 u 0 = sum_f_R0 (fun j => weightvec p0 j * Ctilde p0 u j) nR / T.
Proof.
  rewrite Susc_eq_weighted_avg.
  rewrite (fdg_sum_f_R0_ext (fun j => weightvec (alongu p0 u 0) j * (Ctilde p0 u j / T))
                         (fun j => weightvec p0 j * (Ctilde p0 u j / T)) nR).
  - rewrite (fdg_sum_f_R0_ext (fun j => weightvec p0 j * (Ctilde p0 u j / T))
                           (fun j => / T * (weightvec p0 j * Ctilde p0 u j)) nR).
    + rewrite fdg_sum_f_R0_scal. unfold Rdiv. ring.
    + intros j _. unfold Rdiv. ring.
  - intros j _. rewrite weightvec_along0. reflexivity.
Qed.

(* --- the entry-wise Jacobian identity: the main theorem of this file --- *)

Theorem fluctuation_dissipation_general_direction (p0 : nat -> R) (u : nat -> R) (k : nat) :
  derivable_pt_lim (fun t => behaviorvec (alongu p0 u t) k) 0
    ((sum_f_R0 (fun i => weightvec p0 i * Vcal i k * Ctilde p0 u i) nR
      - behaviorvec p0 k * sum_f_R0 (fun j => weightvec p0 j * Ctilde p0 u j) nR) / T).
Proof.
  unfold behaviorvec at 1.
  assert (Hraw : derivable_pt_lim (fun t => sum_f_R0 (fun i => weightvec (alongu p0 u t) i * Vcal i k) nR) 0
                   (sum_f_R0 (fun i => weightvec (alongu p0 u 0) i
                                        * (Ctilde p0 u i / T - Susc p0 u 0) * Vcal i k) nR)).
  { apply (sum_f_R0_derivable (fun i t => weightvec (alongu p0 u t) i * Vcal i k)
             (fun i t => weightvec (alongu p0 u t) i * (Ctilde p0 u i / T - Susc p0 u t) * Vcal i k)
             0 nR).
    intros i _.
    assert (H := weight_along_deriv p0 u i 0).
    assert (Hm : derivable_pt_lim (fun t => weightvec (alongu p0 u t) i * Vcal i k) 0
                   (weightvec (alongu p0 u 0) i * (Ctilde p0 u i / T - Susc p0 u 0) * Vcal i k
                    + weightvec (alongu p0 u 0) i * 0)).
    { apply derivable_pt_lim_mult.
      - exact H.
      - apply derivable_pt_lim_const. }
    replace (weightvec (alongu p0 u 0) i * (Ctilde p0 u i / T - Susc p0 u 0) * Vcal i k
             + weightvec (alongu p0 u 0) i * 0)
      with (weightvec (alongu p0 u 0) i * (Ctilde p0 u i / T - Susc p0 u 0) * Vcal i k) in Hm
      by ring.
    exact Hm. }
  assert (Hraw' : derivable_pt_lim (fun t => sum_f_R0 (fun i => weightvec (alongu p0 u t) i * Vcal i k) nR) 0
                    (sum_f_R0 (fun i => weightvec p0 i
                                         * (Ctilde p0 u i / T - Susc p0 u 0) * Vcal i k) nR)).
  { assert (Hval : sum_f_R0 (fun i => weightvec (alongu p0 u 0) i
                                       * (Ctilde p0 u i / T - Susc p0 u 0) * Vcal i k) nR
                  = sum_f_R0 (fun i => weightvec p0 i
                                       * (Ctilde p0 u i / T - Susc p0 u 0) * Vcal i k) nR).
    { apply fdg_sum_f_R0_ext. intros i _. rewrite weightvec_along0. reflexivity. }
    rewrite Hval in Hraw. exact Hraw. }
  clear Hraw.
  assert (Hpt : sum_f_R0 (fun i => weightvec p0 i * (Ctilde p0 u i / T - Susc p0 u 0) * Vcal i k) nR
              = sum_f_R0 (fun i => weightvec p0 i * Vcal i k * Ctilde p0 u i / T) nR
                - sum_f_R0 (fun i => Susc p0 u 0 * (weightvec p0 i * Vcal i k)) nR).
  { rewrite <- fdg_sum_f_R0_minus. apply fdg_sum_f_R0_ext. intros i _. unfold Rdiv. ring. }
  assert (H1 : sum_f_R0 (fun i => weightvec p0 i * Vcal i k * Ctilde p0 u i / T) nR
             = sum_f_R0 (fun i => weightvec p0 i * Vcal i k * Ctilde p0 u i) nR / T).
  { rewrite (fdg_sum_f_R0_ext (fun i => weightvec p0 i * Vcal i k * Ctilde p0 u i / T)
                           (fun i => / T * (weightvec p0 i * Vcal i k * Ctilde p0 u i)) nR).
    - rewrite fdg_sum_f_R0_scal. unfold Rdiv. ring.
    - intros i _. unfold Rdiv. ring. }
  assert (H2 : sum_f_R0 (fun i => Susc p0 u 0 * (weightvec p0 i * Vcal i k)) nR
             = Susc p0 u 0 * behaviorvec p0 k).
  { unfold behaviorvec. rewrite fdg_sum_f_R0_scal. reflexivity. }
  assert (H3 : Susc p0 u 0 = sum_f_R0 (fun j => weightvec p0 j * Ctilde p0 u j) nR / T)
    by (apply Susc_along0).
  assert (Heq :
    sum_f_R0 (fun i => weightvec p0 i * (Ctilde p0 u i / T - Susc p0 u 0) * Vcal i k) nR
    = (sum_f_R0 (fun i => weightvec p0 i * Vcal i k * Ctilde p0 u i) nR
       - behaviorvec p0 k * sum_f_R0 (fun j => weightvec p0 j * Ctilde p0 u j) nR) / T).
  { rewrite Hpt, H1, H2, H3. unfold Rdiv. ring. }
  rewrite Heq in Hraw'.
  exact Hraw'.
Qed.

End FluctuationDissipationGeneralDirection.
