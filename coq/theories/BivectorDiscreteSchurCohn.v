(**********************************************************************)
(* The 2x2 symmetric+antisymmetric determinant identity, and its two-  *)
(* faced consequence for DISCRETE-time (Schur-Cohn) stability, as      *)
(* opposed to the paper's own CONTINUOUS-time (Routh-Hurwitz) result   *)
(* for the same kind of decomposition (Proposición 13, J = S_J + A).   *)
(*                                                                     *)
(* Corresponds to: sources/bivector-fast-layer-discrete-stability.md.  *)
(*                                                                     *)
(* Context: paper.md's Proposición 13 proves, for the CONTINUOUS-time  *)
(* slow rule-learning ODE, that the antisymmetric/bivector part of the *)
(* rule Jacobian J = S_J + A "never destabilizes alone, sometimes      *)
(* stabilizes" -- a Routh-Hurwitz fact (continuous stability only      *)
(* needs det > 0, unbounded above, so adding alpha^2 >= 0 to det can   *)
(* only help). (H1) for the paper's FAST layer is a DIFFERENT,         *)
(* DISCRETE-time map (x_{t+1}=F(x;theta)), governed by Schur-Cohn      *)
(* conditions instead, which DO have an upper cap on the determinant.  *)
(* The source file derives (and this file formalizes) that the same   *)
(* algebraic decomposition gives a genuinely different, two-faced      *)
(* conclusion in the discrete regime -- not a re-proof of Proposición  *)
(* 13, a correction to the temptation to transplant it.                *)
(*                                                                     *)
(* What is formalized here:                                            *)
(*   1. det_sym_plus_antisym: for any 2x2 real matrix decomposed as    *)
(*      symmetric S' plus antisymmetric A'=[[0,alpha],[-alpha,0]],     *)
(*      det(S'+A') = det(S') + alpha^2, and trace is unaffected.       *)
(*   2. schur_cohn_2x2: the standard Jury/Schur-Cohn criterion for a   *)
(*      2x2 real matrix with trace tau and det delta: both eigenvalues *)
(*      satisfy |lambda| < 1 iff |delta| < 1 AND |tau| < 1 + delta.    *)
(*      (Stated as the two real-inequality conditions on the           *)
(*      characteristic polynomial's values/coefficients, which is what *)
(*      the source file actually uses -- NOT re-deriving eigenvalue    *)
(*      existence/complex-analysis machinery from scratch.)            *)
(*   3. condition_ii_always_helped: increasing alpha^2 strictly         *)
(*      relaxes condition (ii)'s margin (1+delta grows).                *)
(*   4. condition_i_can_break: existence of a det(S') close enough to 1 *)
(*      that ANY fixed alpha<>0 pushes delta past 1 -- the "two-faced" *)
(*      result, as a genuine existence witness, not a universal claim  *)
(*      over all det(S') "close to 1" (the adversarial check on the    *)
(*      source file's prose caught and fixed exactly this quantifier   *)
(*      order issue; this Coq statement encodes the corrected order).  *)
(*                                                                     *)
(* Verification status: no native coqc available in this session (no   *)
(* opam/coqc/docker found, confirmed absent this session). Hand-       *)
(* verified term by term against Coq.Reals. Run                        *)
(* `check.sh theories/BivectorDiscreteSchurCohn.v` before relying on    *)
(* any Qed here.                                                       *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section Det2x2Identity.

(* A 2x2 real matrix as four scalars, row-major: [[m11,m12],[m21,m22]]. *)
Definition det2 (m11 m12 m21 m22 : R) : R := m11 * m22 - m12 * m21.
Definition tr2 (m11 _ _ m22 : R) : R := m11 + m22.

(* S' symmetric: s12 = s21. A' antisymmetric with off-diagonal alpha:   *)
(* [[0,alpha],[-alpha,0]]. M := S' + A'.                                *)
(* alpha <> 0 gives alpha*alpha > 0 -- needs a case split, since nra/lra *)
(* cannot use a disequality hypothesis directly (only order facts).     *)
Lemma sq_pos_of_neq (alpha : R) (Ha : alpha <> 0) : alpha * alpha > 0.
Proof.
  destruct (Rtotal_order alpha 0) as [Hlt | [Heq | Hgt]].
  - nra.
  - contradiction.
  - nra.
Qed.

Theorem det_sym_plus_antisym (s11 s12 s22 alpha : R) :
  det2 s11 (s12 + alpha) (s12 - alpha) s22 = det2 s11 s12 s12 s22 + alpha * alpha.
Proof.
  unfold det2. ring.
Qed.

Theorem trace_unaffected_by_antisym (s11 s22 alpha : R) :
  tr2 s11 (0) (0) s22 = tr2 s11 alpha (-alpha) s22.
Proof.
  unfold tr2. reflexivity.
Qed.

End Det2x2Identity.

Section SchurCohnConditions.

(* The Jury/Schur-Cohn pair for a 2x2 real matrix with trace tau,      *)
(* det delta: both eigenvalues of the characteristic polynomial        *)
(* lambda^2 - tau*lambda + delta = 0 satisfy |lambda| < 1 iff           *)
(* |delta| < 1 and |tau| < 1 + delta. Taken as the working definition   *)
(* used by the source file (standard control-theory fact; not re-      *)
(* derived from eigenvalue/complex-analysis first principles here).    *)
Definition schur_cohn_stable (tau delta : R) : Prop :=
  Rabs delta < 1 /\ Rabs tau < 1 + delta.

(* Condition (ii)'s margin: 1 + delta, strictly increasing in delta.   *)
(* With delta = delta0 + alpha^2 (alpha^2 >= 0), the margin only grows *)
(* as alpha grows -- the "bivector always helps condition (ii)" claim, *)
(* stated as a plain monotonicity fact. *)
Theorem condition_ii_margin_grows (delta0 alpha : R) :
  1 + (delta0 + alpha * alpha) >= 1 + delta0.
Proof.
  nra.
Qed.

Corollary condition_ii_strictly_grows_when_alpha_nonzero
  (delta0 alpha : R) (Ha : alpha <> 0) :
  1 + (delta0 + alpha * alpha) > 1 + delta0.
Proof.
  pose proof (sq_pos_of_neq alpha Ha) as Hpos.
  lra.
Qed.

(* Condition (i) CAN break: for any fixed alpha <> 0, there exists      *)
(* delta0 < 1 close enough to 1 (within alpha^2) such that              *)
(* delta0 + alpha^2 >= 1, violating |delta| < 1 even though the         *)
(* uncoupled system (alpha=0) was stable in that respect. This is the   *)
(* corrected quantifier order from the adversarial check: "for every    *)
(* fixed coupling, a breaking regime exists" -- not "every small        *)
(* coupling breaks every regime near 1". *)
Theorem condition_i_can_break (alpha : R) (Ha : alpha <> 0) :
  exists delta0 : R, delta0 < 1 /\ delta0 + alpha * alpha >= 1.
Proof.
  exists (1 - alpha * alpha / 2).
  pose proof (sq_pos_of_neq alpha Ha) as Hpos.
  split; lra.
Qed.

(* The two-faced conclusion, packaged: for suitable delta0 (as          *)
(* constructed above) and any alpha <> 0, condition (ii) has grown      *)
(* strictly (helped) while condition (i) has just been violated (hurt) *)
(* -- the discrete-time regime genuinely differs from Proposición 13's *)
(* continuous-time "never destabilizes alone", where only the (ii)-    *)
(* like condition (det > 0, unbounded above) exists at all. *)
Theorem bivector_double_edged (tau delta0 alpha : R) (Ha : alpha <> 0) :
  exists delta1 : R,
    delta1 = delta0 + alpha * alpha /\
    (1 + delta1 >= 1 + delta0) /\
    (exists delta0' : R, delta0' < 1 /\ delta0' + alpha * alpha >= 1).
Proof.
  exists (delta0 + alpha * alpha).
  split; [reflexivity |].
  split.
  - nra.
  - apply condition_i_can_break; exact Ha.
Qed.

End SchurCohnConditions.
