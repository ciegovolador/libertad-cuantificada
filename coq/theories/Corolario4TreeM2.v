(*
 * Corolario 4 (arbol de decision completo a m=2): the exhaustive,
 * mutually exclusive 5-way case split on (trSJ, detSJ, omega), plus the
 * spectral content of each branch (real vs. complex eigenvalues, sign of
 * real part) -- reusing Proposicion 12's ("11" pre-renumeracion) determinant/trace split
 * (BivectorLagrange.v, det_splits_symmetric_plus_omega_sq /
 * trace_equals_symmetric_trace) and RouthHurwitzLQ.v's already-proven,
 * fully general 2x2 quadratic root engine (root1/root2/disc/
 * root_real_part_pos, parametrized by ANY tr,det -- not LQ-specific
 * despite the file's name, this is the same engine SlowRuleGameLQ.v and
 * LinearAttention.v already share). No new eigenvalue machinery is built
 * here; this file only assembles what both already give, matching the
 * paper's own remark that Corolario 4 is "ensamblaje directo... sin
 * insumos nuevos."
 *
 * What is proved:
 *   - corolario4_exhaustive: the 5 branches cover every (trSJ,detSJ,omega).
 *   - corolario4_branch_i: detJ<0 (silla) -- real, opposite-sign
 *     eigenvalues, unconditionally.
 *   - corolario4_positive_stable / corolario4_negative_real_parts:
 *     detJ>0 -- both eigenvalues' real part has the sign of trSJ
 *     (branches ii/iii's positive/negative-stable content).
 *   - corolario4_branch_iv_center: detJ>0, trSJ=0 -- both eigenvalues
 *     are purely imaginary (centro lineal, branch iv).
 *   - corolario4_nodo_espiral: within detJ>0, trSJ>0 (branch ii), the
 *     nodo/espiral split is exactly the sign of omega vs
 *     (1/2)(lambda1(S_J)-lambda2(S_J)), matching Proposicion 12(c)'s ("11" pre-renumeracion) own
 *     threshold, via the disc>=0 / disc<0 case split.
 *   - corolario4_branch_v_degenerate: detJ=0 -- 0 is an eigenvalue.
 *
 * What is NOT proved (descriptive vocabulary, not new mathematical
 * content beyond the above): the ODE-level phase-portrait names
 * (nodo/espiral/repulsor/filo as literal orbit shapes) are Teorema 1
 * (i)/(ii)/(iii)'s own vocabulary, established there from the same
 * eigenvalue sign facts assembled here -- this file does not re-derive
 * Teorema 1's linearization argument.
 *)

Require Import Reals Lra Lia.
Require Import Libertad.BivectorLagrange.
Require Import Libertad.RouthHurwitzLQ.
Open Scope R_scope.

Section Corolario4.

Variables s1 s2 s3 omega : R.

(* ---- exhaustive, mutually exclusive 5-way split ---- *)

Theorem corolario4_exhaustive :
  detJ s1 s2 s3 omega < 0
  \/ (detJ s1 s2 s3 omega > 0 /\ trSJ s1 s3 > 0)
  \/ (detJ s1 s2 s3 omega > 0 /\ trSJ s1 s3 < 0)
  \/ (detJ s1 s2 s3 omega > 0 /\ trSJ s1 s3 = 0)
  \/ detJ s1 s2 s3 omega = 0.
Proof.
  destruct (Rtotal_order (detJ s1 s2 s3 omega) 0) as [H | [H | H]].
  - left. exact H.
  - right; right; right; right. exact H.
  - destruct (Rtotal_order (trSJ s1 s3) 0) as [H2 | [H2 | H2]].
    + right; right; left. split; assumption.
    + right; right; right; left. split; assumption.
    + right; left. split; assumption.
Qed.

(* ---- branch (i): silla -- real, opposite-sign eigenvalues ---- *)

Theorem corolario4_branch_i (H : detJ s1 s2 s3 omega < 0) :
  0 <= disc (trJ s1 s3) (detJ s1 s2 s3 omega)
  /\ Cre (root1 (trJ s1 s3) (detJ s1 s2 s3 omega))
     * Cre (root2 (trJ s1 s3) (detJ s1 s2 s3 omega)) < 0.
Proof.
  split.
  - unfold disc. nra.
  - unfold Cre, root1, root2.
    destruct (Rle_dec 0 (disc (trJ s1 s3) (detJ s1 s2 s3 omega))) as [Hd | Hd]; simpl.
    + assert (Hs2 : sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega))
                    * sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega))
                  = disc (trJ s1 s3) (detJ s1 s2 s3 omega))
        by (apply sqrt_sqrt; lra).
      unfold disc in Hs2 |- *. nra.
    + exfalso. apply Hd. unfold disc. nra.
Qed.

(* ---- branches (ii)/(iii): sign of real part matches sign of trSJ,
   whenever detJ>0 ---- *)

Theorem corolario4_positive_stable (H : detJ s1 s2 s3 omega > 0) :
  trSJ s1 s3 > 0
  <-> (Cre (root1 (trJ s1 s3) (detJ s1 s2 s3 omega)) > 0
       /\ Cre (root2 (trJ s1 s3) (detJ s1 s2 s3 omega)) > 0).
Proof.
  rewrite <- (trace_equals_symmetric_trace s1 s3).
  assert (Hiff := root_real_part_pos (trJ s1 s3) (detJ s1 s2 s3 omega)).
  split.
  - intros Htr. apply Hiff. split; [exact Htr | exact H].
  - intros Hpos. apply Hiff in Hpos. destruct Hpos as [Hpos _]. exact Hpos.
Qed.

(* forward direction only -- the direction Corolario 4 actually uses
   (sign of trSJ determines the eigenvalues' real part) *)
Theorem corolario4_negative_real_parts (H : detJ s1 s2 s3 omega > 0)
    (Htr : trSJ s1 s3 < 0) :
  Cre (root1 (trJ s1 s3) (detJ s1 s2 s3 omega)) < 0
  /\ Cre (root2 (trJ s1 s3) (detJ s1 s2 s3 omega)) < 0.
Proof.
  rewrite <- (trace_equals_symmetric_trace s1 s3) in Htr.
  unfold Cre, root1, root2.
  destruct (Rle_dec 0 (disc (trJ s1 s3) (detJ s1 s2 s3 omega))) as [Hd | Hd]; simpl.
  - assert (Hs2 : sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega))
                  * sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega))
                = disc (trJ s1 s3) (detJ s1 s2 s3 omega)) by (apply sqrt_sqrt; lra).
    assert (Hsd : sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega)) < - trJ s1 s3).
    { apply Rsqr_incrst_0.
      - unfold Rsqr. rewrite Hs2. unfold disc.
        assert (Hid : (- trJ s1 s3) * (- trJ s1 s3) = trJ s1 s3 * trJ s1 s3) by ring.
        rewrite Hid. lra.
      - apply sqrt_pos.
      - lra. }
    assert (Hsp : sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega)) >= 0)
      by (apply Rle_ge, sqrt_pos).
    split; lra.
  - unfold disc in Hd. split; lra.
Qed.

(* ---- branch (iv): filo -- purely imaginary eigenvalues at trSJ=0 ---- *)

Theorem corolario4_branch_iv_center (H : detJ s1 s2 s3 omega > 0)
    (Htr : trSJ s1 s3 = 0) :
  Cre (root1 (trJ s1 s3) (detJ s1 s2 s3 omega)) = 0
  /\ Cre (root2 (trJ s1 s3) (detJ s1 s2 s3 omega)) = 0.
Proof.
  rewrite <- (trace_equals_symmetric_trace s1 s3) in Htr.
  unfold Cre, root1, root2.
  destruct (Rle_dec 0 (disc (trJ s1 s3) (detJ s1 s2 s3 omega))) as [Hd | Hd]; simpl.
  - exfalso. unfold disc in Hd. nra.
  - lra.
Qed.

(* ---- branch (ii) refinement: nodo (real, disc>=0) vs. espiral
   (complex, disc<0) -- exactly Proposicion 12(c)'s ("11" pre-renumeracion) own threshold,
   omega vs. (1/2)(lambda1(S_J)-lambda2(S_J)), rephrased in disc
   vocabulary: (trSJ)^2-4detSJ = (lambda1-lambda2)^2 for symmetric S_J. ---- *)

Theorem corolario4_nodo_espiral :
  disc (trJ s1 s3) (detJ s1 s2 s3 omega) >= 0
  <-> (s1 - s3) * (s1 - s3) + 4 * s2 * s2 >= 4 * omega * omega.
Proof.
  unfold disc.
  rewrite (trace_equals_symmetric_trace s1 s3).
  rewrite (det_splits_symmetric_plus_omega_sq s1 s2 s3 omega).
  unfold trSJ, detSJ. nra.
Qed.

(* ---- branch (v): degenerado -- 0 is an eigenvalue exactly at detJ=0 ---- *)

Theorem corolario4_branch_v_degenerate (H : detJ s1 s2 s3 omega = 0) :
  Cre (root1 (trJ s1 s3) (detJ s1 s2 s3 omega)) = 0
  \/ Cre (root2 (trJ s1 s3) (detJ s1 s2 s3 omega)) = 0.
Proof.
  unfold Cre, root1, root2.
  destruct (Rle_dec 0 (disc (trJ s1 s3) (detJ s1 s2 s3 omega))) as [Hd | Hd]; simpl.
  - assert (Hs2 : sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega))
                  * sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega))
                = disc (trJ s1 s3) (detJ s1 s2 s3 omega))
      by (apply sqrt_sqrt; lra).
    assert (Hs2' : sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega))
                   * sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega))
                 = trJ s1 s3 * trJ s1 s3).
    { rewrite Hs2. unfold disc. rewrite H. ring. }
    assert (Hsq : sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega))
                = trJ s1 s3 \/ sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega))
                = - trJ s1 s3).
    { assert (Hz : (sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega)) - trJ s1 s3)
                   * (sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega)) + trJ s1 s3) = 0).
      { assert (Hexp : (sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega)) - trJ s1 s3)
                     * (sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega)) + trJ s1 s3)
                   = sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega))
                     * sqrt (disc (trJ s1 s3) (detJ s1 s2 s3 omega))
                     - trJ s1 s3 * trJ s1 s3) by ring.
        rewrite Hexp, Hs2'. lra. }
      destruct (Rmult_integral _ _ Hz); [left | right]; lra. }
    destruct Hsq as [Heq | Heq]; [right | left]; lra.
  - left. exfalso. apply Hd. unfold disc. rewrite H. nra.
Qed.

End Corolario4.
