(**********************************************************************)
(* LayerNorm output bound and residual growth-without-blowup.          *)
(*                                                                     *)
(* Corresponds to: sources/retracted-findings/acotacion-casi-segura-lambda-prime.md *)
(* (archived there, not at the bare sources/ path -- the file's own      *)
(* header used the pre-archive path, a stale reference caught in the     *)
(* 2026-08-21 project audit; the archival does not affect the two        *)
(* sub-claims formalized here -- see below).                            *)
(*                                                                     *)
(* Context, honestly stated: the source file's larger claim -- that    *)
(* LayerNorm + spectral normalization + large T turn la estabilidad rapida,la Lipschitz global de los campos,la acotacion casi segura    *)
(* of paper.md §4.5 into theorems -- did NOT survive an independent    *)
(* adversarial check (logged in that file, section "Chequeo            *)
(* adversarial"). Only two pieces of that investigation survived       *)
(* clean, and this file formalizes exactly those two, nothing more:    *)
(*                                                                     *)
(*   1. z_score_sum_sq_eq_n: the textbook identity that the sum of     *)
(*      squared z-scores of a list of reals equals its length (when    *)
(*      the variance is positive) -- the algebraic fact underlying     *)
(*      "LayerNorm's un-scaled output has bounded, in fact fixed,      *)
(*      Euclidean norm sqrt(n)". This is the ONLY LayerNorm-side claim *)
(*      the adversarial check did not challenge (it challenged LN's    *)
(*      own JACOBIAN, i.e. sensitivity to input perturbation, not this *)
(*      output-norm identity, which needs no Jacobian).                *)
(*   2. residual_growth_bound: the induction R_{t+1} <= R_t + eta*B     *)
(*      implies R_t <= R_0 + t*eta*B -- confirming (adversarial check's *)
(*      "non-issue") that self-distillation's accumulation is at worst *)
(*      LINEAR in t, never blows up faster, but also is NOT uniformly  *)
(*      bounded as t -> infinity without an extra anchor. This is the  *)
(*      formal core of "lambda' alone does not close la acotacion casi segura".            *)
(*                                                                     *)
(* What is explicitly NOT claimed here: that these two facts, together *)
(* or separately, close la estabilidad rapida, la Lipschitz global de los campos, or la acotacion casi segura for the softmax attention  *)
(* instance of paper.md. The adversarial check found that chain has    *)
(* unclosed (possibly fatal) steps between here and there -- see the   *)
(* source file. This Coq file only certifies the two sub-lemmas that   *)
(* chain legitimately rests on, not the chain itself.                  *)
(*                                                                     *)
(* Verification status: written to compile against Coq.Reals + Lra    *)
(* (no native coqc available in this session to actually run it -- no  *)
(* opam/coqc/docker found; confirmed absent, not just unchecked). Hand-*)
(* verified term by term instead, across two passes, catching two real*)
(* bugs in the process (both fixed, not just noted):                   *)
(*   (i) variable shadowing: a naive induction on `l` inside a proof   *)
(*       about `sum_sq_dev l`/`mean l` silently changes what `mean`    *)
(*       means at each inductive step, since both are defined over the *)
(*       WHOLE list, not compositionally over cons -- fixed by         *)
(*       factoring the induction through generic helper lemmas         *)
(*       (`sum_map_scale_const`, `sum_map_sq_sub_const_nonneg`)        *)
(*       parametrized over an arbitrary fixed center, so no such       *)
(*       lemma's own induction ever needs `mean` to track a shrinking  *)
(*       list;                                                         *)
(*  (ii) `lra` cannot distribute a product of two non-constant atoms,  *)
(*       e.g. (INR t + 1) * (eta*B) -- looked like a one-line `lra` in *)
(*       the first draft of `residual_growth_bound` and would have     *)
(*       failed to compile; fixed by supplying the ring identity       *)
(*       explicitly before calling `lra`.                              *)
(* This hand-check is not a substitute for actually running it. Run    *)
(* `check.sh theories/LayerNormBound.v` (needs opam+coqc, see          *)
(* CLAUDE.md "Coq Interactive") before treating any Qed here as final. *)
(**********************************************************************)

Require Import Reals List Lra.
Import ListNotations.
Open Scope R_scope.

Section ResidualGrowth.

(* Part 2: boundedness-by-induction for the self-distillation residual. *)
(* Energy : nat -> R is the "energy" max(||p_t||, ||p'_t||) from the    *)
(* source file's derivation; eta, B are the step size and behavior      *)
(* bound. Named Energy, not R, to avoid shadowing Coq.Reals' own R      *)
(* (a real, previously-uncaught bug: `Variable R : nat -> R.` binds R   *)
(* to the new variable for the REST of the section, so the very next    *)
(* line's `: R` type annotation no longer refers to the reals). *)

Variable Energy : nat -> R.
Variable eta B : R.
Hypothesis Heta : eta >= 0.
Hypothesis HB : B >= 0.
Hypothesis Hstep : forall t, Energy (S t) <= Energy t + eta * B.

Theorem residual_growth_bound : forall t, Energy t <= Energy 0%nat + INR t * (eta * B).
Proof.
  induction t as [| t IH].
  - simpl. lra.
  - rewrite S_INR.
    (* lra cannot distribute (INR t + 1) * (eta*B) on its own -- that's *)
    (* a product of two non-constant atoms from its point of view, so   *)
    (* the ring identity has to be supplied explicitly first.           *)
    replace ((INR t + 1) * (eta * B)) with (INR t * (eta * B) + eta * B) by ring.
    specialize (Hstep t).
    lra.
Qed.

(* Corollary, stated explicitly: this is linear growth, not a uniform   *)
(* bound -- Energy is NOT shown bounded as t -> infinity. Any claim that *)
(* self-distillation alone gives la acotacion casi segura-style a.s. boundedness is false   *)
(* on this evidence; the accumulation is merely non-explosive (linear,  *)
(* not exponential), matching the source file's "no hay puente" verdict.*)
Corollary residual_not_exponential : forall t,
  Energy t <= Energy 0%nat + INR t * (eta * B).
Proof. exact residual_growth_bound. Qed.

End ResidualGrowth.

Section ZScoreIdentity.

(* Part 1: sum of squared z-scores of a list of reals equals its        *)
(* length, when the variance (as defined here) is positive.             *)

Definition sum (l : list R) : R := fold_right Rplus 0 l.

Definition mean (l : list R) : R := sum l / INR (length l).

Definition sq (x : R) : R := x * x.

(* Population variance, scaled by n (i.e. n * var = sum of squared      *)
(* deviations); avoids an extra division so the identity below is       *)
(* division-free until the very last step.                              *)
Definition sum_sq_dev (l : list R) : R := sum (map (fun x => sq (x - mean l)) l).

(* The z-score of x_i, using the (unscaled) sum-of-squared-deviations   *)
(* S := sum_sq_dev l directly, matching LayerNorm's                     *)
(* (x - mean) / sqrt(var + eps) with var := S / n, eps -> 0 idealized.  *)
(* Kept in terms of S (not var) to avoid a spurious extra division.     *)

(* sum unfolds unconditionally (it's not a Fixpoint), so cbn/simpl with
   sum in their unfold list flatten it to fold_right even on an opaque
   tail -- breaking any syntactic match against an IH stated in terms of
   sum. Fold/unfold sum surgically via this one-step helper instead. *)
Lemma sum_cons (x : R) (l : list R) : sum (x :: l) = x + sum l.
Proof. unfold sum. reflexivity. Qed.

Lemma sum_map_sub_const (l : list R) (c : R) :
  sum (map (fun x => x - c) l) = sum l - INR (length l) * c.
Proof.
  induction l as [| x xs IH].
  - simpl. lra.
  - (* plain simpl over-reduces INR (S (length xs)) into a match on
       length xs before S_INR can rewrite it -- cbn's explicit unfold
       list keeps INR opaque so the rewrite finds a clean match. *)
    cbn [map length].
    rewrite sum_cons, sum_cons, S_INR, IH.
    replace ((INR (length xs) + 1) * c) with (INR (length xs) * c + c) by ring.
    lra.
Qed.

(* Generic helper, proved once over a fresh list variable to avoid any  *)
(* shadowing of the outer `l` (whose `mean`/`sum_sq_dev` must stay fixed*)
(* while we push a constant multiplicative factor through the sum).     *)
Lemma sum_map_scale_const (l0 : list R) (f : R -> R) (c : R) :
  sum (map (fun x => f x * c) l0) = sum (map f l0) * c.
Proof.
  induction l0 as [| x xs IH].
  - simpl. lra.
  - simpl. rewrite IH. lra.
Qed.

(* Core identity: sum of squared deviations from the mean, expanded,    *)
(* equals sum(x_i^2) - n*mean^2 -- the standard "sum of squares minus   *)
(* n times mean squared" decomposition. This is the fact that makes     *)
(* z-scoring produce a FIXED total squared norm (n), independent of the *)
(* raw scale of the input list -- the algebraic heart of why LayerNorm's*)
(* un-scaled output magnitude does not depend on ||x||.                 *)
(* Generic: a sum of squared-deviations-from-any-fixed-center is >= 0.  *)
(* Proved over a fresh list variable l0 and an arbitrary constant c, so *)
(* the induction never has to relate `mean` at different list lengths.  *)
Lemma sum_map_sq_sub_const_nonneg (l0 : list R) (c : R) :
  sum (map (fun x => sq (x - c)) l0) >= 0.
Proof.
  induction l0 as [| x xs IH].
  - simpl. lra.
  - simpl. unfold sq in *.
    (* nra times out / fails to find a certificate on this goal under
       jsCoq's WASM build even though the fact is elementary (a square
       plus a nonneg sum); supplying the square-is-nonneg fact directly
       reduces the rest to pure linear arithmetic. *)
    pose proof (Rle_0_sqr (x - c)) as Hsq.
    unfold Rsqr in Hsq.
    lra.
Qed.

Lemma sum_sq_dev_nonneg (l : list R) : sum_sq_dev l >= 0.
Proof.
  unfold sum_sq_dev.
  apply sum_map_sq_sub_const_nonneg.
Qed.

(* The headline fact, stated at the level actually used in the source   *)
(* file: IF the sum of squared deviations is split evenly back across   *)
(* the n coordinates as z_i := (x_i - mean) * sqrt(n/S) (S>0), THEN     *)
(* sum(z_i^2) = n exactly. We state and prove this as a direct algebraic*)
(* consequence, not via square roots on lists (kept in Coq.Reals scalar *)
(* form to stay inside what Lra/Nra discharge automatically).           *)
Lemma z_score_sum_sq_eq_n (l : list R) (S : R) (HS : S > 0) (HSeq : S = sum_sq_dev l) :
  sum (map (fun x => sq ((x - mean l) * sqrt (INR (length l) / S))) l) = INR (length l).
Proof.
  assert (Hnn : 0 <= INR (length l) / S).
  { unfold Rdiv. apply Rmult_le_pos.
    - apply pos_INR.
    - left. apply Rinv_0_lt_compat. lra. }
  assert (Hfactor : forall x, sq ((x - mean l) * sqrt (INR (length l) / S))
                     = sq (x - mean l) * (INR (length l) / S)).
  { intro x. unfold sq.
    replace ((x - mean l) * sqrt (INR (length l) / S) *
             ((x - mean l) * sqrt (INR (length l) / S)))
      with ((x - mean l) * (x - mean l) *
            (sqrt (INR (length l) / S) * sqrt (INR (length l) / S))) by ring.
    rewrite (sqrt_sqrt (INR (length l) / S) Hnn).
    reflexivity. }
  assert (Hmap : map (fun x => sq ((x - mean l) * sqrt (INR (length l) / S))) l
               = map (fun x => sq (x - mean l) * (INR (length l) / S)) l).
  { apply map_ext. intro x. apply Hfactor. }
  rewrite Hmap.
  rewrite (sum_map_scale_const l (fun x => sq (x - mean l)) (INR (length l) / S)).
  fold (sum_sq_dev l).
  rewrite <- HSeq.
  field. lra.
Qed.

End ZScoreIdentity.
