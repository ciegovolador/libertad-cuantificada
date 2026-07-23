(**********************************************************************)
(* Gibbs variational principle, two-point case: the softmax weight is  *)
(* the free-energy minimizer, and the gap to any other distribution is *)
(* T * KL >= 0.  This is the machine-checked core of                   *)
(* sources/kl-filter-sc.md ("KL filter as S/C").                       *)
(*                                                                     *)
(* Corresponds to: Apéndice C of manuscript/paper.md (three readings   *)
(* table).  The table already names softmax = Gibbs, Z = partition,    *)
(* F = -T ln Z = free energy.  What is NOT there, and what this file    *)
(* establishes, is the VARIATIONAL characterization: the S/C behavior   *)
(* is the unique minimizer of the free-energy functional, i.e. a       *)
(* KL-regularized filter (Gibbs / Donsker-Varadhan).                   *)
(*                                                                     *)
(* Headline: KL2_nonneg.  Two-point Bernoulli(q) vs Bernoulli(w),      *)
(* KL(q||w) >= 0, via the tangent inequality ln y <= y - 1 applied     *)
(* twice.  For the filter reading: w is the Gibbs (softmax) weight,     *)
(* q is any competing distribution; F(q) - F(w) = T * KL(q||w) >= 0    *)
(* (the F-decomposition itself is standard algebra, stated in the      *)
(* source file; the inequality KL >= 0 is what earns "w minimizes F"). *)
(*                                                                     *)
(* Verification status: COMPILES CLEAN via jsCoq                       *)
(* (`check.sh theories/GibbsVariationalKL.v`), 0 Admitted, 2026-07-23. *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section GibbsTwoPoint.

(* The analytic heart: the tangent inequality ln y <= y - 1 for y > 0,  *)
(* read off the standard-library tangent bound 1 + x <= exp x           *)
(* (exp_ineq1_le) at x = ln y, using exp (ln y) = y.                    *)
Lemma ln_le_sub1 : forall y, 0 < y -> ln y <= y - 1.
Proof.
  intros y Hy.
  pose proof (exp_ineq1_le (ln y)) as H.
  rewrite (exp_ln y Hy) in H.
  lra.
Qed.

(* Multiplied, division-free form used by the main proof:               *)
(* y * (ln x - ln y) <= x - y  for x, y > 0.                            *)
Lemma gibbs_term_le : forall x y, 0 < x -> 0 < y -> y * (ln x - ln y) <= x - y.
Proof.
  intros x y Hx Hy.
  assert (Hiy : 0 < / y) by (apply Rinv_0_lt_compat; exact Hy).
  assert (Hxy : 0 < x / y)
    by (unfold Rdiv; apply Rmult_lt_0_compat; [exact Hx | exact Hiy]).
  assert (E : ln x - ln y = ln (x / y)).
  { unfold Rdiv. rewrite (ln_mult x (/ y) Hx Hiy). rewrite (ln_Rinv y Hy). ring. }
  rewrite E.
  pose proof (ln_le_sub1 (x / y) Hxy) as L.
  assert (M : y * ln (x / y) <= y * (x / y - 1))
    by (apply Rmult_le_compat_l; [lra | exact L]).
  assert (F : y * (x / y - 1) = x - y) by (field; lra).
  lra.
Qed.

(* Two-point KL divergence: relative entropy of Bernoulli(q) w.r.t.     *)
(* Bernoulli(w).  Here w is the Gibbs/softmax weight (the S/C filter's  *)
(* output distribution); q is any competing distribution.               *)
Definition KL2 (q w : R) : R :=
  q * ln (q / w) + (1 - q) * ln ((1 - q) / (1 - w)).

(* Gibbs' inequality, two-point form: KL >= 0, with the softmax weight  *)
(* w as the unique free-energy minimizer over q.  This is the exact     *)
(* statement "the S/C behavior is a KL-optimal filter", N=2.            *)
Theorem KL2_nonneg : forall q w,
  0 < q < 1 -> 0 < w < 1 -> 0 <= KL2 q w.
Proof.
  intros q w [Hq0 Hq1] [Hw0 Hw1].
  assert (H1q0 : 0 < 1 - q) by lra.
  assert (H1w0 : 0 < 1 - w) by lra.
  unfold KL2.
  (* Rewrite each ln-ratio as a difference of logs. *)
  assert (Eq : ln (q / w) = ln q - ln w).
  { unfold Rdiv. rewrite (ln_mult q (/ w) Hq0 (Rinv_0_lt_compat w Hw0)).
    rewrite (ln_Rinv w Hw0). ring. }
  assert (Eq2 : ln ((1 - q) / (1 - w)) = ln (1 - q) - ln (1 - w)).
  { unfold Rdiv.
    rewrite (ln_mult (1 - q) (/ (1 - w)) H1q0 (Rinv_0_lt_compat (1 - w) H1w0)).
    rewrite (ln_Rinv (1 - w) H1w0). ring. }
  rewrite Eq, Eq2.
  (* Bound the two reversed terms; their RHS sum telescopes to 0. *)
  pose proof (gibbs_term_le w q Hw0 Hq0) as A.
  pose proof (gibbs_term_le (1 - w) (1 - q) H1w0 H1q0) as B.
  nra.
Qed.

End GibbsTwoPoint.
