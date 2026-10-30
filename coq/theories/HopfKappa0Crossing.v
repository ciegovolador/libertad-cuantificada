(*
 * HopfKappa0Crossing.v -- Apendice K.1: la forma normal de Hopf en el
 * cruce min Re lambda = 0 (kappa0 = 0). The paper declares K.1 an
 * un-instantiated procedure ("Forma normal de Hopf en el cruce
 * min Re lambda = 0 -- procedimiento no instanciado en este trabajo").
 * This file closes the LINEAR spectral content of that crossing for the
 * 2x2 Jacobian -- the part that IS a statement about the spectrum of a
 * real matrix, expressible in Coq.Reals -- and does NOT close the cubic
 * Lyapunov coefficient l1 (left sub/supercritical sign), which needs a
 * third-order Taylor computation entirely out of Coq.Reals' reach and
 * stays empty exactly as K.1 declares (source: m(3,m(6)), puntos 4 y 6
 * de series-plan.md item 4; the degenerate LQ instance has l1 identically
 * 0, so the sign question is vacuous there: this file keeps that scope).
 *
 * Reuses, not re-derives:
 *   - the shared Cplx/root1/root2/disc/solves_quadratic/root_real_part_pos
 *     engine from RouthHurwitzLQ.v, section-generalized over (tr,det) --
 *     the SAME engine Corolario4TreeM2.v / SlowRuleGameLQ.v /
 *     LinearAttention.v already share;
 *   - the bridge to the actual dimensional lagrangian Jacobian S_J/A
 *     (trace_equals_symmetric_trace / det_splits_symmetric_plus_omega_sq)
 *     lives in BivectorLagrange.v and is already assembled in
 *     Corolario4TreeM2.v's corolario4_branch_iv_center (detJ>0, trSJ=0 =>
 *     both eigenvalues purely imaginary = branch iv "centro lineal"):
 *     that fact is NOT re-proved here, it is imported content.
 *
 * What is proved (all under the crossing hypothesis tr = 0, det > 0):
 *   - hopf_crossing_conjugate_pair: disc = tr^2 - 4 det < 0 -- the two
 *     eigenvalues form a complex-conjugate pair (non-real).
 *   - hopf_crossing_imag_freq: Im(root1)^2 = Im(root2)^2 = det -- the
 *     frequency is omega = sqrt det, i.e. the pair is (+/- i omega), and
 *     omega^2 = det (K.1 step 2's eigenvalues are exactly +/- i sqrt det).
 *   - hopf_crossing_root_conjugate: snd root2 = - snd root1 -- the pair is
 *     genuinely conjugate (opposite imaginary parts; both real parts 0).
 *   - hopf_crossing_no_real_eigenvalue: no real t satisfies
 *       t^2 - tr t + det = 0
 *     (poles of the resolvent off the real axis exactly at the crossing).
 *   - hopf_crossing_kappa0_zero: Rmin (Re root1) (Re root2) = 0 -- this is
 *     the Teorema 1 trichotomy margin kappa0 := min Re lambda evaluated
 *     exactly at the crossing: kappa0 = 0.
 *   - hopf_crossing_any_root_pure_imag: EVERY solution of the spectral
 *     equation has real part 0 and Im^2 = det (the crossing is
 *     structurally pure: no real eigenvalue can hide among det>0,tr=0).
 *   - hopf_crossing_roots_solve: root1/root2 actually solve it (so the
 *     pure-imag fact above applies to the computed pair).
 *   - hopf_crossing_step_never_contracts: for every step size eta > 0,
 *     |1 - eta * Re lambda|^2 ... -- NO finite Euler/LQ step contracts at
 *     the crossing: (1 - eta Re z)^2 + (eta Im z)^2 = 1 + eta^2 det > 1.
 *     This is the fourth-scale fact (Ap. B): at kappa0 = 0 no eta_s > 0
 *     makes mode M := I - eta_s J a contraction.
 *   - hopf_crossing_matrix_center: with a+d = 0 (tr = 0) J^2 = -det I
 *     entrywise (Cayley-Hamilton specialized to the crossing -- the
 *     algebraic signature of a center: J is an infinitesimal scaled
 *     rotation, J^2 = -det I). cayley_hamilton_2x2 is the general
 *     entrywise statement J^2 - tr J + det I = 0 for any 2x2 real matrix.
 *
 * Not proved here, with the same status K.1/§6.4 assign it: the cubic
 * Lyapunov coefficient l1 (sub/supercritical side of the branch) -- the
 * LINEAR spectral content above is necessary for a Hopf bifurcation, not
 * sufficient for one (that also needs the generic transversality
 * condition); nothing here claims a bifurcation theorem.
 *
 * Toolchain: check.sh (jsCoq WASM) and coqc native (Rocq 9.1.1) both
 * clean -- 0 errors. Imports only Reals/Lra + Libertad.RouthHurwitzLQ
 * (self-contained dependency-wise; the dependency engine/bundle covers
 * Require Import Libertad.RouthHurwitzLQ).
 *)

Require Import Reals Lra.
Require Import Libertad.RouthHurwitzLQ.
Open Scope R_scope.

Section HopfKappa0Crossing.

Variables tr det : R.
Hypothesis Htr : tr = 0.
Hypothesis Hdet : det > 0.

Theorem hopf_crossing_conjugate_pair : disc tr det < 0.
Proof.
  unfold disc. rewrite Htr. nra.
Qed.

Lemma square_half (x : R) : x / 2 * (x / 2) = x * x / 4.
Proof. field. Qed.

Lemma square_half_neg (x : R) : - x / 2 * (- x / 2) = x * x / 4.
Proof. field. Qed.

Theorem hopf_crossing_imag_freq :
  snd (root1 tr det) * snd (root1 tr det) = det /\
  snd (root2 tr det) * snd (root2 tr det) = det.
Proof.
  unfold root1, root2.
  destruct (Rle_dec 0 (disc tr det)) as [Hd | Hd]; simpl.
  - exfalso. unfold disc in Hd. rewrite Htr in Hd. nra.
  - assert (Hs : sqrt (- disc tr det) * sqrt (- disc tr det) = - disc tr det)
      by (apply sqrt_sqrt; unfold disc; rewrite Htr; nra).
    split.
    + rewrite (square_half (sqrt (- disc tr det))), Hs.
      unfold disc. rewrite Htr. field.
    + rewrite (square_half_neg (sqrt (- disc tr det))), Hs.
      unfold disc. rewrite Htr. field.
Qed.

Theorem hopf_crossing_root_conjugate :
  snd (root2 tr det) = - snd (root1 tr det).
Proof.
  unfold root1, root2.
  destruct (Rle_dec 0 (disc tr det)) as [Hd | Hd]; simpl.
  - exfalso. unfold disc in Hd. rewrite Htr in Hd. nra.
  - field.
Qed.

Theorem hopf_crossing_no_real_eigenvalue (t : R) :
  t * t - tr * t + det <> 0.
Proof.
  rewrite Htr. nra.
Qed.

Theorem hopf_crossing_kappa0_zero :
  Rmin (Cre (root1 tr det)) (Cre (root2 tr det)) = 0.
Proof.
  unfold Cre, root1, root2.
  destruct (Rle_dec 0 (disc tr det)) as [Hd | Hd]; simpl.
  - exfalso. unfold disc in Hd. rewrite Htr in Hd. nra.
  - assert (Hhalf : 0 / 2 = 0) by field.
    rewrite Htr. rewrite Hhalf.
    apply Rmin_left. lra.
Qed.

Theorem hopf_crossing_any_root_pure_imag (z : Cplx) :
  solves_quadratic tr det z -> Cre z = 0 /\ snd z * snd z = det.
Proof.
  destruct z as [x y]. simpl. intros [Hq1 Hq2].
  rewrite Htr in Hq1, Hq2. simpl in Hq1, Hq2.
  assert (Hp : 2 * x * y = 0) by nra.
  destruct (Req_dec x 0) as [Hx0 | Hx0].
  - split; [exact Hx0 | rewrite Hx0 in Hq1; nra].
  - exfalso.
    assert (H2x : 2 * x <> 0) by nra.
    destruct (Rmult_integral (2 * x) y Hp) as [H2x0 | Hy0].
    + nra.
    + rewrite Hy0 in Hq1.
      nra.
Qed.

Theorem hopf_crossing_roots_solve :
  solves_quadratic tr det (root1 tr det) /\
  solves_quadratic tr det (root2 tr det).
Proof.
  split; apply (root1_solves tr det) || apply (root2_solves tr det).
Qed.

Theorem hopf_crossing_step_never_contracts (eta : R) (z : Cplx) :
  eta > 0 -> solves_quadratic tr det z ->
  1 < (1 - eta * Cre z) * (1 - eta * Cre z) + (eta * snd z) * (eta * snd z).
Proof.
  intros Heta Hz.
  destruct (hopf_crossing_any_root_pure_imag z Hz) as [Hzre Hzim].
  assert (Heta2 : 0 < eta * eta) by (apply Rlt_0_sqr; lra).
  assert (Heta2det : 0 < (eta * eta) * det)
    by (apply Rmult_lt_0_compat; [exact Heta2 | exact Hdet]).
  nra.
Qed.

End HopfKappa0Crossing.

Theorem cayley_hamilton_2x2 (a b c d : R) :
  (a * a + b * c - (a + d) * a + (a * d - b * c) = 0) /\
  (a * b + b * d - (a + d) * b = 0) /\
  (c * a + d * c - (a + d) * c = 0) /\
  (c * b + d * d - (a + d) * d + (a * d - b * c) = 0).
Proof.
  repeat split; ring.
Qed.

Theorem hopf_crossing_matrix_center (a b c d : R) :
  a + d = 0 ->
  (a * a + b * c + (a * d - b * c) = 0) /\
  (a * b + b * d = 0) /\
  (c * a + d * c = 0) /\
  (c * b + d * d + (a * d - b * c) = 0).
Proof.
  intro H. repeat split; nra.
Qed.
