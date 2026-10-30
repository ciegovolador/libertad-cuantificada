(*
 * Proposicion 13(i): e2(J) = e2(S_J) + ||B_A||^2, general dimension m.
 * J = S_J + A (Proposicion 5's Bendixson split), S_J symmetric, A
 * antisymmetric, e2 the second elementary symmetric function of J's
 * eigenvalues, computed via the trace identity e2(M) = (tr(M)^2 -
 * tr(M^2))/2 -- a pure matrix-algebra fact (Newton's identity relating
 * power sums to elementary symmetric polynomials), needing no
 * eigenvalues or existence hypotheses at all: this is exactly how the
 * paper's own demostracion (i) computes it (tr(S_JA)=0, tr(A^2)=
 * -2||B_A||^2), and both steps are plain sum_f_R0 algebra reusing
 * BendixsonGeneralDim.v's sum_f_R0_swap/opp/ext.
 *
 * Proposicion 13(ii): the m=3 cross-product identity det(S_J+[w]_x) =
 * det S_J + w^T S_J w, done concretely with explicit 3x3 entries (no
 * general determinant machinery needed at m=3).
 *
 * Proposicion 13(v): the explicit numeric refutation of Proposicion
 * 11(a)'s "rotation never destabilizes" slogan at m=3, both worked
 * examples from the paper, checked by direct real-number computation.
 *
 * Proposicion 13(iii): the cubic Routh-Hurwitz criterion (m=3),
 * tr S_J>0, det J>0, tr S_J*(e2(J))>det J => J positive-stable. Proved
 * NOT via root extraction (RouthHurwitzLQ.v's quadratic-formula approach
 * is a dead end past degree 2, Abel-Ruffini) but by degree reduction:
 * hypothesize one real root r of the cubic (existence guaranteed by IVT
 * for any real cubic -- taken as a hypothesis, same "existence taken as
 * hypothesis" convention as Hecho 5/Borkar and SlowGameStability.v's
 * P,Q pattern), factor it out via a pure polynomial identity, and reduce
 * the remaining quadratic factor to RouthHurwitzLQ.v's ALREADY-PROVEN
 * general 2x2 criterion (root_real_part_pos) -- reusing the existing
 * engine rather than building new cubic-root machinery from scratch.
 *)

Require Import Reals Lra Lia Arith.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.RouthHurwitzLQ.
Require Import Libertad.CubicRealRootExists.
Open Scope R_scope.

(* ============================================================ *)
(* Part 0: a standalone combinatorial fact -- the full square    *)
(* sum of an antisymmetric matrix over 0..bd is twice its         *)
(* strict-upper-triangle square sum. Proved with its own bound    *)
(* parameter (not the Section n used later) so it can be applied  *)
(* by induction on that bound directly.                           *)
(* ============================================================ *)

Lemma sq_sum_S (A : nat -> nat -> R) (bd : nat) :
  sum_f_R0 (fun i => sum_f_R0 (fun k => A i k * A i k) (S bd)) (S bd)
  = sum_f_R0 (fun i => sum_f_R0 (fun k => A i k * A i k) bd) bd
    + sum_f_R0 (fun i => A i (S bd) * A i (S bd)) bd
    + sum_f_R0 (fun k => A (S bd) k * A (S bd) k) bd
    + A (S bd) (S bd) * A (S bd) (S bd).
Proof.
  change (sum_f_R0 (fun i => sum_f_R0 (fun k => A i k * A i k) (S bd)) (S bd))
    with (sum_f_R0 (fun i => sum_f_R0 (fun k => A i k * A i k) (S bd)) bd
          + sum_f_R0 (fun k => A (S bd) k * A (S bd) k) (S bd)).
  assert (Hrow : sum_f_R0 (fun i => sum_f_R0 (fun k => A i k * A i k) (S bd)) bd
               = sum_f_R0 (fun i => sum_f_R0 (fun k => A i k * A i k) bd
                                     + A i (S bd) * A i (S bd)) bd).
  { apply sum_f_R0_ext. intros i _. reflexivity. }
  rewrite Hrow, sum_f_R0_plus.
  change (sum_f_R0 (fun k => A (S bd) k * A (S bd) k) (S bd))
    with (sum_f_R0 (fun k => A (S bd) k * A (S bd) k) bd
          + A (S bd) (S bd) * A (S bd) (S bd)).
  ring.
Qed.

Lemma full_sq_antisym_aux (A : nat -> nat -> R) :
  forall bd, (forall i j, (i <= bd)%nat -> (j <= bd)%nat -> A i j = - A j i) ->
  sum_f_R0 (fun i => sum_f_R0 (fun k => A i k * A i k) bd) bd
  = 2 * sum_f_R0 (fun j => sum_f_R0 (fun i => A i j * A i j) (pred j)) bd.
Proof.
  induction bd as [| bd IH]; intros HA.
  - simpl. assert (Hd : A 0%nat 0%nat = 0).
    { assert (H := HA 0%nat 0%nat (le_n 0) (le_n 0)). lra. }
    rewrite Hd. ring.
  - assert (HAbd : forall i j, (i <= bd)%nat -> (j <= bd)%nat -> A i j = - A j i)
      by (intros; apply HA; lia).
    assert (IHbd := IH HAbd).
    rewrite (sq_sum_S A bd).
    assert (Hdiag : A (S bd) (S bd) = 0).
    { assert (H := HA (S bd) (S bd) (le_n (S bd)) (le_n (S bd))). lra. }
    assert (Hcol : sum_f_R0 (fun k => A (S bd) k * A (S bd) k) bd
                 = sum_f_R0 (fun i => A i (S bd) * A i (S bd)) bd).
    { apply sum_f_R0_ext. intros k Hk.
      assert (H' : A (S bd) k = - A k (S bd)).
      { apply HA; lia. }
      rewrite H'. ring. }
    rewrite Hdiag, Hcol, IHbd.
    (* RHS: normsq-style sum at S bd, one-step unfold via pred (S bd) = bd *)
    change (sum_f_R0 (fun j => sum_f_R0 (fun i => A i j * A i j) (pred j)) (S bd))
      with (sum_f_R0 (fun j => sum_f_R0 (fun i => A i j * A i j) (pred j)) bd
            + sum_f_R0 (fun i => A i (S bd) * A i (S bd)) (pred (S bd))).
    replace (pred (S bd)) with bd by (simpl; reflexivity).
    ring.
Qed.

(* ============================================================ *)
(* Part 1: e2(S+A) = e2(S) + ||B_A||^2, general dimension.        *)
(* ============================================================ *)

Section E2GeneralDim.

Variable n : nat. (* dimension d = n+1, indices 0..n, matching BendixsonGeneralDim.v *)

Definition trace (M : nat -> nat -> R) : R := sum_f_R0 (fun i => M i i) n.
Definition mmul (M1 M2 : nat -> nat -> R) (i j : nat) : R :=
  sum_f_R0 (fun k => M1 i k * M2 k j) n.
Definition madd (M1 M2 : nat -> nat -> R) (i j : nat) : R := M1 i j + M2 i j.

Definition symM (M : nat -> nat -> R) : Prop :=
  forall i j, (i <= n)%nat -> (j <= n)%nat -> M i j = M j i.
Definition antisymM (M : nat -> nat -> R) : Prop :=
  forall i j, (i <= n)%nat -> (j <= n)%nat -> M i j = - M j i.

Definition normsq (M : nat -> nat -> R) : R :=
  sum_f_R0 (fun j => sum_f_R0 (fun i => M i j * M i j) (pred j)) n.

Definition e2 (M : nat -> nat -> R) : R := (trace M * trace M - trace (mmul M M)) / 2.

Lemma trace_add (M1 M2 : nat -> nat -> R) : trace (madd M1 M2) = trace M1 + trace M2.
Proof. unfold trace, madd. apply sum_f_R0_plus. Qed.

Lemma mmul_distr_r (M1 M2 M3 : nat -> nat -> R) (i j : nat) :
  mmul (madd M1 M2) M3 i j = mmul M1 M3 i j + mmul M2 M3 i j.
Proof.
  unfold mmul, madd. rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros k _. ring.
Qed.

Lemma mmul_distr_l (M1 M2 M3 : nat -> nat -> R) (i j : nat) :
  mmul M1 (madd M2 M3) i j = mmul M1 M2 i j + mmul M1 M3 i j.
Proof.
  unfold mmul, madd. rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros k _. ring.
Qed.

Lemma trace_madd_self (S A : nat -> nat -> R) :
  trace (mmul (madd S A) (madd S A))
  = trace (mmul S S) + trace (mmul S A) + trace (mmul A S) + trace (mmul A A).
Proof.
  unfold trace.
  assert (Hpt : forall i, (i <= n)%nat ->
    mmul (madd S A) (madd S A) i i
    = mmul S S i i + mmul S A i i + mmul A S i i + mmul A A i i).
  { intros i _.
    rewrite (mmul_distr_r S A (madd S A) i i).
    rewrite (mmul_distr_l S S A i i), (mmul_distr_l A S A i i).
    ring. }
  rewrite (sum_f_R0_ext _ _ n Hpt).
  rewrite sum_f_R0_plus, sum_f_R0_plus, sum_f_R0_plus.
  reflexivity.
Qed.

Lemma trace_S_A_zero (S A : nat -> nat -> R) (HS : symM S) (HA : antisymM A) :
  trace (mmul S A) = 0.
Proof.
  unfold trace, mmul.
  set (X := sum_f_R0 (fun i => sum_f_R0 (fun k => S i k * A k i) n) n).
  assert (HXeq : X = - X).
  { unfold X at 1.
    rewrite (sum_f_R0_swap (fun i k => S i k * A k i) n n).
    assert (Hinner : forall k, (k <= n)%nat ->
      sum_f_R0 (fun i => S i k * A k i) n = - sum_f_R0 (fun i => S k i * A i k) n).
    { intros k Hk.
      rewrite <- (sum_f_R0_opp (fun i => S k i * A i k) n).
      apply sum_f_R0_ext. intros i Hi.
      rewrite (HS i k Hi Hk), (HA k i Hk Hi). ring. }
    rewrite (sum_f_R0_ext _ _ n Hinner).
    apply sum_f_R0_opp. }
  lra.
Qed.

Lemma trace_antisym_diag_zero (A : nat -> nat -> R) (HA : antisymM A) (i : nat) (Hi : (i <= n)%nat) :
  A i i = 0.
Proof. assert (H := HA i i Hi Hi). lra. Qed.

Lemma sum_f_R0_const_zero (bd : nat) : sum_f_R0 (fun _ : nat => 0) bd = 0.
Proof. induction bd as [| bd IH]; simpl; lra. Qed.

Lemma trace_antisym_zero (A : nat -> nat -> R) (HA : antisymM A) : trace A = 0.
Proof.
  unfold trace.
  rewrite (sum_f_R0_ext (fun i => A i i) (fun _ => 0) n
    (fun i Hi => trace_antisym_diag_zero A HA i Hi)).
  apply sum_f_R0_const_zero.
Qed.

Lemma trace_A_A (A : nat -> nat -> R) (HA : antisymM A) :
  trace (mmul A A) = - 2 * normsq A.
Proof.
  unfold trace, mmul, normsq.
  assert (Hsq : sum_f_R0 (fun i => sum_f_R0 (fun k => A i k * A k i) n) n
              = - sum_f_R0 (fun i => sum_f_R0 (fun k => A i k * A i k) n) n).
  { rewrite <- (sum_f_R0_opp (fun i => sum_f_R0 (fun k => A i k * A i k) n) n).
    apply sum_f_R0_ext. intros i Hi.
    rewrite <- (sum_f_R0_opp (fun k => A i k * A i k) n).
    apply sum_f_R0_ext. intros k Hk.
    rewrite (HA k i Hk Hi). ring. }
  rewrite Hsq.
  rewrite (full_sq_antisym_aux A n (fun i j Hi Hj => HA i j Hi Hj)).
  ring.
Qed.

Theorem e2_additive (S A : nat -> nat -> R) (HS : symM S) (HA : antisymM A) :
  e2 (madd S A) = e2 S + normsq A.
Proof.
  unfold e2.
  rewrite (trace_add S A), (trace_antisym_zero A HA).
  rewrite (trace_madd_self S A).
  rewrite (trace_S_A_zero S A HS HA).
  assert (Hcyc : trace (mmul A S) = trace (mmul S A)).
  { unfold trace, mmul.
    rewrite (sum_f_R0_swap (fun i k => A i k * S k i) n n).
    apply sum_f_R0_ext. intros j _. apply sum_f_R0_ext. intros i _. ring. }
  rewrite Hcyc, (trace_S_A_zero S A HS HA).
  rewrite (trace_A_A A HA).
  field.
Qed.

End E2GeneralDim.

(* ============================================================ *)
(* Part 2: Proposicion 13(ii), m=3 -- det(S_J + [w]_x) =           *)
(* det S_J + w^T S_J w, concrete 3x3.                              *)
(* ============================================================ *)

Section CrossProductM3.

Variables s11 s12 s13 s22 s23 s33 w1 w2 w3 : R.

(* S_J symmetric 3x3, entries s_ij; [w]_x the cross-product matrix *)
Definition detS3 : R :=
  s11 * (s22 * s33 - s23 * s23)
  - s12 * (s12 * s33 - s23 * s13)
  + s13 * (s12 * s23 - s22 * s13).

Definition quadS3 : R := w1*w1*s11 + w2*w2*s22 + w3*w3*s33
  + 2*w1*w2*s12 + 2*w1*w3*s13 + 2*w2*w3*s23.

(* J = S_J + [w]_x, entrywise:
   [ s11        s12-w3      s13+w2  ]
   [ s12+w3     s22         s23-w1  ]
   [ s13-w2     s23+w1      s33     ] *)
Definition detJ3 : R :=
  s11 * (s22*s33 - (s23-w1)*(s23+w1))
  - (s12-w3) * ((s12+w3)*s33 - (s23-w1)*(s13-w2))
  + (s13+w2) * ((s12+w3)*(s23+w1) - s22*(s13-w2)).

Theorem cross_product_det_identity : detJ3 = detS3 + quadS3.
Proof. unfold detJ3, detS3, quadS3. ring. Qed.

End CrossProductM3.

(* ============================================================ *)
(* Part 3: Proposicion 13(v), explicit numeric refutation at m=3  *)
(* of Proposicion 11(a)'s "rotation never destabilizes" slogan.   *)
(* ============================================================ *)

Section RefutationM3.

(* Example 1: S_J = diag(1,1,-1), axis w=(0,0,w3): det J = -1-w3^2,
   strictly decreasing in the rotation strength -- the exact opposite
   of Proposicion 11(a)'s m=2 monotone-increasing behaviour. *)
Theorem refutation_example1 (w3 : R) :
  detJ3 1 0 0 1 0 (-1) 0 0 w3 = -1 - w3*w3.
Proof. unfold detJ3. ring. Qed.

(* strictly decreasing in the rotation strength: for any w3a,w3b with
   w3a*w3a < w3b*w3b, det J strictly decreases -- the exact opposite of
   Proposicion 11(a)'s m=2 monotone-increasing behaviour *)
Theorem refutation_example1_decreasing (w3a w3b : R) (H : w3a*w3a < w3b*w3b) :
  detJ3 1 0 0 1 0 (-1) 0 0 w3b < detJ3 1 0 0 1 0 (-1) 0 0 w3a.
Proof.
  rewrite (refutation_example1 w3a), (refutation_example1 w3b). lra.
Qed.

(* Example 2: S_J = diag(2,1,-1), axis w=(0,w2,0): J stabilizes
   (positive-stable, all three Routh-Hurwitz conditions) exactly when
   w2 > sqrt 2, i.e. w2^2 > 2. Checked here for w2 = 2 > sqrt 2. *)
Theorem refutation_example2_det (w2 : R) :
  detJ3 2 0 0 1 0 (-1) 0 w2 0 = -2 + w2*w2.
Proof. unfold detJ3. ring. Qed.

Theorem refutation_example2_stabilizes_at_2 :
  let trS := 2 + 1 + (-1) in
  let dJ := detJ3 2 0 0 1 0 (-1) 0 2 0 in
  let e2S := 2*1 + 2*(-1) + 1*(-1) in
  trS > 0 /\ dJ > 0 /\ trS * (e2S + 2*2) > dJ.
Proof.
  simpl. unfold detJ3. simpl.
  repeat split; lra.
Qed.

(* Example 3 -- the one that actually refutes "rotation never
   destabilizes". Example 1 starts from a saddle (det = -1 already at
   w3 = 0): rotation deepens an instability, it does not create one.
   Here J is positive-stable at w = (0,2,0) (Example 2) and adding
   rotation about a second axis, w = (0,2,2), makes det J = -2 < 0, so J
   is no longer positive-stable (a positive-stable real matrix has
   positive determinant). The rotation norm grows from 4 to 8 in
   squared length: MORE rotation, a stable game turned unstable. *)
Theorem rotation_destabilizes_a_stable_game :
  detJ3 2 0 0 1 0 (-1) 0 2 0 > 0 /\
  detJ3 2 0 0 1 0 (-1) 0 2 2 < 0 /\
  0*0 + 2*2 + 0*0 < 0*0 + 2*2 + 2*2.
Proof. unfold detJ3. repeat split; lra. Qed.

End RefutationM3.

(* ============================================================ *)
(* Part 4: Proposicion 13(iii), the cubic Routh-Hurwitz criterion. *)
(* Degree reduction via one hypothesized real root, then reuse of  *)
(* RouthHurwitzLQ.v's already-general 2x2 engine on the quadratic  *)
(* factor -- no new root-finding machinery.                        *)
(* ============================================================ *)

Section CubicRouthHurwitz.

(* the cubic is x^3 - T x^2 + E x - D (T=tr J, E=e2 J, D=det J);
   r is a hypothesized real root (IVT guarantees one exists for any
   real cubic -- existence taken as hypothesis, not re-derived) *)
Variables T E D r : R.
Hypothesis Hroot : D = r * r * r - T * r * r + E * r.

(* the quadratic factor after dividing out (x - r): x^2+(r-T)x+(E+r^2-rT).
   A pure polynomial identity, given Hroot -- no case split, no division. *)
Lemma cubic_factor_identity (x : R) :
  x * x * x - T * x * x + E * x - D
  = (x - r) * (x * x + (r - T) * x + (E + r * r - r * T)).
Proof. rewrite Hroot. ring. Qed.

(* T*E - D = (T - r) * (E + r^2), independent of any sign hypothesis *)
Lemma cubic_TE_minus_D (HT : T > 0) : T * E - D = (T - r) * (E + r * r).
Proof. rewrite Hroot. ring. Qed.

(* D = r * (E + r^2 - r*T) *)
Lemma cubic_D_factor : D = r * (E + r * r - r * T).
Proof. rewrite Hroot. ring. Qed.

Theorem cubic_positive_stable (HT : T > 0) (HD : D > 0) (HTED : T * E > D) :
  r > 0 /\ (T - r) > 0 /\ (E + r * r - r * T) > 0.
Proof.
  assert (Hr0 : r > 0).
  { destruct (Rtotal_order r 0) as [Hneg | [Heq | Hpos]].
    - exfalso.
      assert (HEr : E * r > 0) by (rewrite Hroot in HD; nra).
      assert (HE : E < 0).
      { destruct (Rle_or_lt 0 E) as [HE0 | HE0]; [exfalso; nra | exact HE0]. }
      nra.
    - exfalso. rewrite Heq in Hroot. lra.
    - exact Hpos. }
  split; [exact Hr0 |].
  assert (HEr2 : E + r * r - r * T > 0).
  { assert (Hd := cubic_D_factor).
    assert (Hquot : D / r = E + r * r - r * T).
    { rewrite Hd. field. lra. }
    rewrite <- Hquot. apply Rdiv_lt_0_compat; [lra | lra]. }
  split; [| exact HEr2].
  assert (Hprod : (T - r) * (E + r * r) > 0).
  { assert (H := cubic_TE_minus_D HT). lra. }
  destruct (Rtotal_order (T - r) 0) as [Hneg | [Heq | Hpos]].
  - exfalso.
    assert (HEr2' : E + r * r < 0) by nra.
    (* E + r*r - r*T > 0 and E + r*r < 0 force r*T < 0, contradicting r>0, T>0 *)
    nra.
  - exfalso. rewrite Heq in Hprod. lra.
  - exact Hpos.
Qed.

(* headline result: connect to RouthHurwitzLQ.v's general 2x2 engine on
   the quadratic factor -- all three roots (the real one r, plus the two
   roots of the quadratic factor, real or complex) have positive real
   part exactly when T>0, D>0, T*E>D. *)
Theorem cubic_all_roots_positive_real_part
    (HT : T > 0) (HD : D > 0) (HTED : T * E > D) :
  r > 0
  /\ Cre (root1 (T - r) (E + r * r - r * T)) > 0
  /\ Cre (root2 (T - r) (E + r * r - r * T)) > 0.
Proof.
  destruct (cubic_positive_stable HT HD HTED) as [Hr [HTr HEr]].
  split; [exact Hr |].
  apply (root_real_part_pos (T - r) (E + r * r - r * T)).
  split; assumption.
Qed.

End CubicRouthHurwitz.

(* ============================================================ *)
(* Part 5: discharging the hypothesized root.                    *)
(*                                                               *)
(* The section above proves the criterion GIVEN a real root r,   *)
(* and its own comment excused the gap: IVT guarantees one       *)
(* exists, so existence was taken as hypothesis, not re-derived. *)
(* Meanwhile the paper marked Proposicion 14 fully mechanized,   *)
(* while the SAME table had just fixed the rule that importing a *)
(* fact as an explicit hypothesis is only partial. Two criteria, *)
(* one table. IVT is in Coq.Reals, so the gap is closed here     *)
(* rather than declared: CubicRealRootExists.v supplies r, and   *)
(* the statement below carries no root hypothesis at all.        *)
(* ============================================================ *)

Theorem cubic_all_roots_positive_real_part_unconditional
    (T E D : R) (HT : T > 0) (HD : D > 0) (HTED : T * E > D) :
  exists r : R,
    D = r * r * r - T * r * r + E * r
    /\ r > 0
    /\ Cre (root1 (T - r) (E + r * r - r * T)) > 0
    /\ Cre (root2 (T - r) (E + r * r - r * T)) > 0.
Proof.
  destruct (cubic_has_real_root T E D) as [r Hr].
  exists r. split; [exact Hr |].
  exact (cubic_all_roots_positive_real_part T E D r Hr HT HD HTED).
Qed.
