(**********************************************************************)
(* Relaxation ("Opción C") derivative-bound contraction, for the        *)
(* paper's own N=2 worked example.                                     *)
(*                                                                     *)
(* Corresponds to:                                                     *)
(*   sources/puente-energia-hopfield-inestabilidad-punto-fijo.md, §5,   *)
(*   "NUEVO (2026-07-25) — Opción C: relajación, no reemplazo ni       *)
(* residual crudo". Adversarially reviewed by an independent agent     *)
(* (2026-07-25), verdict: SURVIVES (core claim TRUE for strict          *)
(* 2*T > |V+-V-|; eta range widened from (0,1) to (0,1] with no loss). *)
(*                                                                     *)
(* Context. HopfieldResidualInstability.v already proves the paper's   *)
(* LITERAL residual recursion F(p) = p + eta*b(p) (Definición 1, line  *)
(* 145) is globally UNSTABLE at this instance: |F(p)| > |p| for every  *)
(* p <> 0. Apéndice C's own table (line 1432) names that same formula  *)
(* under four readings, but two disagree: "conexión residual" matches  *)
(* p + eta*b(p) literally; "relajación al equilibrio" does not -- a    *)
(* relaxation toward a target b(p) is (1-eta)*p + eta*b(p), not        *)
(* p + eta*b(p), since b is defined as an absolute quantity (media     *)
(* posterior, promedio térmico), not a displacement. This file checks  *)
(* whether that second, textually-motivated reading actually fixes     *)
(* the instability.                                                    *)
(*                                                                     *)
(* What is proved: the RELAXATION map                                  *)
(*   G(p) := (1-eta)*p + eta*battn(p)                                  *)
(* has a bounded "derivative" dG(p) := (1-eta) + eta*dbattn(p) with     *)
(*   |dG(p)| <= 1 - eta*(1 - |V+-V-|/(2T))  <  1                       *)
(* for EVERY p (not just near the fixed point), whenever eta in (0,1]  *)
(* and 2*T > |V+-V-| STRICTLY -- i.e. G is an infinitesimal contraction*)
(* everywhere, with a strict, uniform gap below 1. This is exactly the *)
(* structural fact the paper's own residual recursion categorically    *)
(* lacks (there, the analogous quantity is ALWAYS > 1, ResidualInsta-  *)
(* bility.v).                                                          *)
(*                                                                     *)
(* What is NOT mechanized here (same disclosure convention as          *)
(* AttentionNonExpansive.v's own header): lifting a pointwise           *)
(* derivative bound to an actual global Lipschitz / Banach fixed-point *)
(* conclusion (geometric convergence from every p0) is standard         *)
(* calculus (mean value theorem on R, a complete metric space) -- taken*)
(* as given, not mechanized in Coq in this file. The bound proved here *)
(* is exactly the uniform derivative hypothesis that theorem needs.    *)
(* Numerically verified (Python, not Coq) separately: T=2 gives         *)
(* geometric convergence (2.0 -> 5e-8 in 59 steps); the boundary T=1   *)
(* (2T = |V+-V-| exactly, hypothesis Hstrict fails) gives only slow,   *)
(* sub-geometric convergence, consistent with the derivative bound      *)
(* degenerating to exactly 1 at p=0 in that boundary case -- i.e. the  *)
(* strict inequality here is load-bearing, not a technicality.          *)
(*                                                                     *)
(* Verification status: COMPILES CLEAN via ./check.sh, 0 Admitted,     *)
(* 2026-07-26. Debugging note for future editors: `dbattn_bound`'s      *)
(* final `nra` needs BOTH intermediate asserts `Habs_nn` (the plain     *)
(* numerator fact, no division) AND `Hpos` (the actual divided          *)
(* quantity's sign) in context -- dropping either one (as an earlier    *)
(* draft did, keeping only `Hpos`) makes jsCoq's `nra` fail with an     *)
(* uninformative "Cannot find witness", even though the goal is         *)
(* mathematically identical either way. Matched verbatim against the    *)
(* working AttentionNonExpansive.v proof to find this. *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Open Scope R_scope.

Section RelaxationContraction.

(* Local re-derivation of the sech^2-style bound |tanh x| < 1, matching *)
(* AttentionNonExpansive.v's mytanh_bounded proof term for term.       *)
Lemma mytanh_bounded' (x : R) : -1 < mytanh x < 1.
Proof.
  unfold mytanh.
  pose proof (exp_pos x) as Hex.
  pose proof (exp_pos (-x)) as Hemx.
  assert (Hd : exp x + exp (-x) > 0) by lra.
  assert (Hinv : / (exp x + exp (-x)) > 0) by (apply Rinv_0_lt_compat; lra).
  assert (Hrr : (exp x + exp (-x)) * / (exp x + exp (-x)) = 1).
  { apply Rinv_r. intro Hz. lra. }
  unfold Rdiv.
  split.
  - assert (Hstep : (- (exp x + exp (-x))) * / (exp x + exp (-x))
                   < (exp x - exp (-x)) * / (exp x + exp (-x))).
    { apply Rmult_lt_compat_r; [exact Hinv | lra]. }
    assert (Hval : (- (exp x + exp (-x))) * / (exp x + exp (-x)) = -1).
    { rewrite <- Ropp_mult_distr_l. rewrite Hrr. reflexivity. }
    lra.
  - assert (Hstep : (exp x - exp (-x)) * / (exp x + exp (-x))
                   < (exp x + exp (-x)) * / (exp x + exp (-x))).
    { apply Rmult_lt_compat_r; [exact Hinv | lra]. }
    rewrite Hrr in Hstep.
    lra.
Qed.

Corollary mytanh_sq_lt_1' (x : R) : mytanh x * mytanh x < 1.
Proof. pose proof (mytanh_bounded' x) as [Hlo Hhi]. nra. Qed.

Corollary mytanh_sq_nonneg' (x : R) : mytanh x * mytanh x >= 0.
Proof. nra. Qed.

Variable Vplus Vminus T eta : R.
Hypothesis HT : T > 0.
Hypothesis Heta_lo : eta > 0.
Hypothesis Heta_hi : eta <= 1.
Hypothesis Hstrict : Rabs (Vplus - Vminus) < 2 * T.

(* Same N=2 attention output as AttentionNonExpansive.v. *)
Definition battn (p : R) : R :=
  (Vplus + Vminus) / 2 + (Vplus - Vminus) / 2 * mytanh (p / T).

Definition dbattn (p : R) : R :=
  (Vplus - Vminus) / (2 * T) * (1 - mytanh (p / T) * mytanh (p / T)).

(* The relaxation map and its (given, not re-derived) derivative. *)
Definition G (p : R) : R := (1 - eta) * p + eta * battn p.

Definition dG (p : R) : R := (1 - eta) + eta * dbattn p.

Theorem dbattn_bound (p : R) :
  Rabs (dbattn p) <= Rabs (Vplus - Vminus) / (2 * T).
Proof.
  unfold dbattn.
  assert (Hfactor : 0 <= 1 - mytanh (p / T) * mytanh (p / T) <= 1).
  { split.
    - pose proof (mytanh_sq_lt_1' (p / T)). lra.
    - pose proof (mytanh_sq_nonneg' (p / T)). lra. }
  rewrite Rabs_mult.
  assert (Heq : Rabs (1 - mytanh (p / T) * mytanh (p / T))
              = 1 - mytanh (p / T) * mytanh (p / T)).
  { apply Rabs_right. lra. }
  rewrite Heq.
  assert (Hnn : Rabs ((Vplus - Vminus) / (2 * T)) = Rabs (Vplus - Vminus) / (2 * T)).
  { unfold Rdiv. rewrite Rabs_mult.
    assert (Hinvpos : 0 < / (2 * T)) by (apply Rinv_0_lt_compat; lra).
    assert (Habsinv : Rabs (/ (2 * T)) = / (2 * T)) by (apply Rabs_right; lra).
    rewrite Habsinv. reflexivity. }
  rewrite Hnn.
  assert (Habs_nn : 0 <= Rabs (Vplus - Vminus)) by (apply Rabs_pos).
  assert (Hpos : 0 <= Rabs (Vplus - Vminus) / (2 * T)).
  { assert (Hinvp : 0 < / (2 * T)) by (apply Rinv_0_lt_compat; lra).
    unfold Rdiv. nra. }
  nra.
Qed.

(* The strict gap |V+-V-|/(2T) < 1, from Hstrict. Used both to show the*)
(* contraction factor is genuinely < 1 and inside dG_contraction itself.*)
Lemma spread_ratio_lt_1 : Rabs (Vplus - Vminus) / (2 * T) < 1.
Proof.
  assert (Hinv2T : 0 < / (2 * T)) by (apply Rinv_0_lt_compat; lra).
  assert (Hmul : Rabs (Vplus - Vminus) * / (2 * T) < (2 * T) * / (2 * T)).
  { apply Rmult_lt_compat_r; [exact Hinv2T | exact Hstrict]. }
  assert (Hrr : (2 * T) * / (2 * T) = 1).
  { apply Rinv_r. intro Hz. lra. }
  unfold Rdiv. rewrite Hrr in Hmul. exact Hmul.
Qed.

(* Headline: dG is bounded, uniformly over ALL p, by a factor strictly *)
(* below 1 -- the infinitesimal-level content of the Opción C claim.   *)
Theorem dG_contraction (p : R) :
  Rabs (dG p) <= 1 - eta * (1 - Rabs (Vplus - Vminus) / (2 * T)).
Proof.
  unfold dG.
  remember (Rabs (Vplus - Vminus) / (2 * T)) as B eqn:HB.
  pose proof (dbattn_bound p) as Hb.
  rewrite <- HB in Hb.
  assert (Hub : dbattn p <= B).
  { pose proof (Rle_abs (dbattn p)) as H1. lra. }
  assert (Hlb : - B <= dbattn p).
  { destruct (Rle_or_lt 0 (dbattn p)) as [Hge | Hlt].
    - assert (HBnn : 0 <= B) by (pose proof (Rabs_pos (dbattn p)); lra).
      lra.
    - assert (Heql : Rabs (dbattn p) = - dbattn p) by (apply Rabs_left; exact Hlt).
      lra. }
  apply Rabs_le.
  split; nra.
Qed.

(* Corollary: the contraction factor is a genuine, strict, uniform gap *)
(* below 1 -- the exact structural feature the paper's residual        *)
(* recursion (F'(0) = 1 + eta/T > 1 ALWAYS, HopfieldResidualInstability)*)
(* categorically cannot have. *)
Corollary contraction_factor_lt_1 :
  1 - eta * (1 - Rabs (Vplus - Vminus) / (2 * T)) < 1.
Proof.
  remember (Rabs (Vplus - Vminus) / (2 * T)) as B eqn:HB.
  pose proof spread_ratio_lt_1 as Hr.
  rewrite <- HB in Hr.
  nra.
Qed.

(* Fixed point check: G(0) = 0 exactly when Vplus = -Vminus (centered  *)
(* values, matching the paper's own worked example V+=1,V-=-1), same   *)
(* centering hypothesis HopfieldResidualInstability.v's fixed_point_at_*)
(* zero relies on. Included here so the contraction bound above and the*)
(* fixed point it contracts toward are visibly the same p*=0. *)
Theorem G_fixed_point_at_zero (Hcenter : Vplus = - Vminus) : G 0 = 0.
Proof.
  unfold G, battn.
  replace (0 / T) with 0 by (field; lra).
  rewrite tanh_zero.
  nra.
Qed.

End RelaxationContraction.
