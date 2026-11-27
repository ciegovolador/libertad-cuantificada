(*
 * Bivector algebra for the Clifford coupling kappa and the Red Queen bivector.
 * Corresponds to Apendice L (Lema 3 at m=2, Corolario 3) and Apendice M
 * (Proposicion 19, Proposicion 20) of the paper (numbering current as of the
 * 2026-08-07 renumbering; this file predates it, hence the internal names below).
 *
 * What is formalized here, honestly:
 *   - Proposicion 19, "16" pre-renumeración (simetria de kappa), in GENERAL dimension d:
 *     (i) symmetry of the inner product (ip_sym), (ii) antisymmetry of the
 *     wedge coefficients (wcoef_antisym), (iii) the wedge norm-squared
 *     vanishes iff the two vectors are linearly dependent, both directions
 *     (wedge_sq_zero_iff_collinear). Vectors are functions nat -> R restricted to indices
 *     0..n (dimension d = n+1), inner products are sum_f_R0 finite sums,
 *     and the wedge norm-squared is defined directly by its component
 *     formula ||a /\ b||^2 = sum_{i<j} (a_i b_j - a_j b_i)^2 -- no
 *     Clifford-algebra structure is needed to state or prove any of this.
 *   - Proposicion 20, "17" pre-renumeración (identidad de Lagrange), in GENERAL dimension d:
 *     <a,b>^2 + ||a /\ b||^2 = ||a||^2 ||b||^2 (lagrange_identity), proved
 *     by induction on the dimension with a from-scratch cross-term lemma.
 *   - Lema 3 restricted to m=2 ONLY: the isomorphism iota between
 *     Lambda^2(R^2) (one real coefficient, beta e1e2) and 2x2 antisymmetric
 *     matrices, done concretely with a 4-field record (iota_antisym,
 *     iota_inj, iota_surj, iota_add, iota_scale, iota_zero_iff), plus the
 *     m=2 instance of Lema 3's action formula iota(B)v = beta(v2 e1 - v1 e2)
 *     (iota_action) as plain matrix-vector algebra.
 *   - Lema 3 in GENERAL dimension m, coefficient side (Part 2.5): the
 *     bijection Lambda^2(R^m) ~ so(m) -- strict-upper-triangle coefficient
 *     functions B_ij (i<j) <-> antisymmetric matrices on indices 0..m,
 *     mechanized as lift/lift_restore/lift_restrict (antisymM for the
 *     matrix side, lift for the antisymmetric extension of strict-pair
 *     data, so every antisymmetric matrix is lift of its own strict
 *     triangle and the strict triangle of a lift is the original data:
 *     m(m-1)/2 free coefficients = dim Lambda^2(R^m)), plus the pure-wedge
 *     instance (wcoef_antisymM, wcoef_diag, wcoef_lift). This is the
 *     linear-algebra half of Lema 3, valid at any m without any Clifford
 *     structure.
 *   - Corolario 3 restricted to the LQ case (m=2, Proposicion 7): the
 *     antisymmetric part A of SlowRuleGameLQ.v's Jacobiano is iota of the single
 *     bivector coefficient B_A = -(2+c0-a0)/(2D) (lq_antisym_is_iota_bivector,
 *     lq_bivector_value), A = 0 iff B_A = 0 iff c0-a0 = -2 under the
 *     standing hypothesis |a0*c0| < 1 (lq_bivector_zero_iff). This
 *     connects to SlowRuleGameLQ.v's existing A12/A21 definitions rather than
 *     redefining them.
 *
 * What is NOT formalized here, and why:
 *   - Lema 3 in general dimension m, ACTION side: the commutator-product
 *     identity iota(B)v = (Bv-vB)/2 in the Clifford algebra Cl(m,0)
 *     genuinely needs a Clifford-algebra structure (graded products, grade
 *     projections) that would have to be built from scratch on top of
 *     Coq.Reals; out of scope for this pass. At m=2 the "Clifford
 *     commutator" side is replaced by its concrete matrix action
 *     (iota_action). At general m, the coefficient bijection is fully
 *     mechanized (Part 2.5 above); what remains is the action identity.
 *   - Proposicion 10, 16 and the general-m parts of Corolario 3 stay with
 *     the general-dimension linear algebra listed as out of scope in
 *     SlowRuleGameLQ.v's header.
 *   - Proposicion 14 (el conflicto en el puente AC<->atencion: nulo en el
 *     acierto, unitario en todo error), in GENERAL dimension d: with
 *     one-hot keys C_i = delta_i (Kronecker delta, as a function nat ->
 *     R matching Part 1's vector representation) and query N = delta_i*,
 *     (i) the wedge norm-squared vanishes on the hit (wedge_sq_zero_at_self_hit, a direct
 *     instance of wsq_self_zero) and (ii) equals exactly 1 on any miss
 *     i <> i* (wedge_sq_unit_at_miss), independent of which pair (i*, i) is compared
 *     -- proved directly from lagrange_identity plus <delta_i*, delta_i>
 *     = 0, <delta_i*, delta_i*> = <delta_i, delta_i> = 1, no new
 *     machinery beyond Part 1.
 *)

Require Import Reals Lra Lia Arith.
Open Scope R_scope.

(* ============================================================ *)
(* Part 1. Apendice E: the Clifford coupling kappa(P,E) = <bP,bE>
   + bP /\ bE, componentwise over R^d, d = n+1, no library.       *)
(* ============================================================ *)

(* inner product <a,b> over indices 0..n *)
Definition ip (a b : nat -> R) (n : nat) : R :=
  sum_f_R0 (fun k => a k * b k) n.

(* the (i,j) coefficient of the wedge a /\ b in the basis e_i /\ e_j *)
Definition wcoef (a b : nat -> R) (i j : nat) : R :=
  a i * b j - a j * b i.

(* ||a /\ b||^2 = sum_{i<j<=n} wcoef(i,j)^2. The inner sum runs over
   i <= pred j; for j = 0 the only term is wcoef(0,0)^2 = 0, so this is
   exactly the sum over strict pairs i < j <= n. *)
Definition wsq (a b : nat -> R) (n : nat) : R :=
  sum_f_R0
    (fun j => sum_f_R0 (fun i => wcoef a b i j * wcoef a b i j) (pred j))
    n.

(* unfolding lemmas, kept explicit so the induction steps below are
   single rewrites *)
Lemma ip_S (a b : nat -> R) (n : nat) :
  ip a b (S n) = ip a b n + a (S n) * b (S n).
Proof. reflexivity. Qed.

Lemma wsq_S (a b : nat -> R) (n : nat) :
  wsq a b (S n)
  = wsq a b n
    + sum_f_R0 (fun i => wcoef a b i (S n) * wcoef a b i (S n)) n.
Proof. reflexivity. Qed.

(* --- Proposicion 16(i): <kappa(P,E)>_0 = <kappa(E,P)>_0 --- *)
Theorem ip_sym (a b : nat -> R) (n : nat) : ip a b n = ip b a n.
Proof.
  unfold ip. induction n as [| n IH]; simpl.
  - ring.
  - rewrite IH. ring.
Qed.

(* --- Proposicion 16(ii): <kappa(P,E)>_2 = - <kappa(E,P)>_2, at the
   level of every wedge coefficient --- *)
Theorem wcoef_antisym (a b : nat -> R) (i j : nat) :
  wcoef a b i j = - wcoef b a i j.
Proof. unfold wcoef. ring. Qed.

(* swapping the two indices also flips the sign *)
Lemma wcoef_swap (a b : nat -> R) (i j : nat) :
  wcoef a b i j = - wcoef a b j i.
Proof. unfold wcoef. ring. Qed.

(* consequence of (ii) at the norm level: ||a /\ b||^2 = ||b /\ a||^2 *)
Lemma wsq_sym (a b : nat -> R) (n : nat) : wsq a b n = wsq b a n.
Proof.
  unfold wsq. apply sum_eq. intros j _.
  apply sum_eq. intros i _.
  rewrite (wcoef_antisym a b i j). ring.
Qed.

(* --- the cross-term engine: sum_{i<=n} wcoef(i,m)^2 in closed form --- *)
Lemma cross_sum (a b : nat -> R) (m n : nat) :
  sum_f_R0 (fun i => wcoef a b i m * wcoef a b i m) n
  = b m * b m * ip a a n + a m * a m * ip b b n
    - 2 * a m * b m * ip a b n.
Proof.
  unfold wcoef, ip. induction n as [| n IH]; simpl.
  - ring.
  - rewrite IH. ring.
Qed.

(* --- Proposicion 17 (identidad de Lagrange):
   <a,b>^2 + ||a /\ b||^2 = ||a||^2 ||b||^2, general dimension --- *)
Theorem lagrange_identity (a b : nat -> R) (n : nat) :
  ip a b n * ip a b n + wsq a b n = ip a a n * ip b b n.
Proof.
  induction n as [| n IH].
  - unfold ip, wsq, wcoef. simpl. ring.
  - rewrite ip_S, ip_S, ip_S, wsq_S.
    rewrite (cross_sum a b (S n) n).
    assert (Hw : wsq a b n = ip a a n * ip b b n - ip a b n * ip a b n)
      by lra.
    rewrite Hw. ring.
Qed.

(* ------------------------------------------------------------ *)
(* Proposicion 16(iii): ||a /\ b||^2 = 0 iff a, b are linearly
   dependent (as vectors over indices 0..n). Both directions.    *)
(* ------------------------------------------------------------ *)

(* helper: a sum of terms that all vanish is zero *)
Lemma sum_all_zero (f : nat -> R) (n : nat) :
  (forall i : nat, (i <= n)%nat -> f i = 0) -> sum_f_R0 f n = 0.
Proof.
  induction n as [| n IH]; intros H; simpl.
  - apply H. lia.
  - rewrite IH, H; [ring | lia | intros; apply H; lia].
Qed.

(* helper: a finite sum of nonnegative terms is nonnegative *)
Lemma sum_nonneg (f : nat -> R) (n : nat) :
  (forall i : nat, (i <= n)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f n.
Proof.
  induction n as [| n IH]; intros H; simpl.
  - apply H. lia.
  - assert (0 <= sum_f_R0 f n) by (apply IH; intros; apply H; lia).
    assert (0 <= f (S n)) by (apply H; lia).
    lra.
Qed.

(* helper: if a sum of nonnegative terms is zero, every term is zero *)
Lemma sum_nonneg_all_zero (f : nat -> R) (n : nat) :
  (forall i : nat, (i <= n)%nat -> 0 <= f i) ->
  sum_f_R0 f n = 0 ->
  forall i : nat, (i <= n)%nat -> f i = 0.
Proof.
  induction n as [| n IH]; intros Hpos Hsum i Hi.
  - simpl in Hsum. assert (i = 0)%nat by lia. subst. exact Hsum.
  - simpl in Hsum.
    assert (Hs : 0 <= sum_f_R0 f n)
      by (apply sum_nonneg; intros; apply Hpos; lia).
    assert (Hl : 0 <= f (S n)) by (apply Hpos; lia).
    destruct (Nat.eq_dec i (S n)) as [-> | Hne].
    + lra.
    + apply IH; [intros; apply Hpos; lia | lra | lia].
Qed.

(* if ||a /\ b||^2 = 0 then every wedge coefficient over 0..n vanishes *)
Lemma wsq_zero_coef (a b : nat -> R) (n : nat) :
  wsq a b n = 0 ->
  forall i j : nat, (i <= n)%nat -> (j <= n)%nat -> wcoef a b i j = 0.
Proof.
  intros H i j Hi Hj.
  (* every inner sum vanishes *)
  assert (Hinner : forall j', (j' <= n)%nat ->
    sum_f_R0 (fun i' => wcoef a b i' j' * wcoef a b i' j') (pred j') = 0).
  { intros j' Hj'.
    apply (sum_nonneg_all_zero
      (fun j0 => sum_f_R0
        (fun i0 => wcoef a b i0 j0 * wcoef a b i0 j0) (pred j0)) n);
      [| exact H | exact Hj'].
    intros k _. apply sum_nonneg. intros l _. nra. }
  (* hence every square vanishes, for i' <= pred j' *)
  assert (Hsq : forall i' j', (j' <= n)%nat -> (i' <= pred j')%nat ->
    wcoef a b i' j' = 0).
  { intros i' j' Hj' Hi'.
    assert (Hz : wcoef a b i' j' * wcoef a b i' j' = 0).
    { apply (sum_nonneg_all_zero
        (fun i0 => wcoef a b i0 j' * wcoef a b i0 j') (pred j'));
        [intros l _; nra | apply Hinner; exact Hj' | exact Hi']. }
    destruct (Rmult_integral _ _ Hz); assumption. }
  destruct (lt_eq_lt_dec i j) as [[Hlt | Heq] | Hgt].
  - apply Hsq; lia.
  - subst. unfold wcoef. ring.
  - rewrite (wcoef_swap a b i j), (Hsq j i); [ring | lia | lia].
Qed.

(* either a vanishes on 0..n, or it has a nonzero coordinate there *)
Lemma find_nonzero (a : nat -> R) (n : nat) :
  (forall k : nat, (k <= n)%nat -> a k = 0)
  \/ (exists k : nat, (k <= n)%nat /\ a k <> 0).
Proof.
  induction n as [| n IH].
  - destruct (Req_dec (a 0%nat) 0) as [H | H].
    + left. intros k Hk. assert (k = 0)%nat by lia. subst. exact H.
    + right. exists 0%nat. split; [lia | exact H].
  - destruct (Req_dec (a (S n)) 0) as [H | H].
    + destruct IH as [Hall | [k [Hk Hne]]].
      * left. intros k Hk.
        destruct (Nat.eq_dec k (S n)) as [-> | Hne];
          [exact H | apply Hall; lia].
      * right. exists k. split; [lia | exact Hne].
    + right. exists (S n). split; [lia | exact H].
Qed.

(* forward direction: linear dependence kills the wedge *)
Lemma dep_wsq_zero (a b : nat -> R) (n : nat) (t : R) :
  (forall k : nat, (k <= n)%nat -> b k = t * a k) -> wsq a b n = 0.
Proof.
  intros H. unfold wsq.
  apply sum_all_zero. intros j Hj.
  apply sum_all_zero. intros i Hi.
  unfold wcoef. rewrite (H i), (H j); [ring | lia | lia].
Qed.

(* backward direction: zero wedge forces proportionality *)
Lemma wsq_zero_dep (a b : nat -> R) (n : nat) :
  wsq a b n = 0 ->
  (exists t : R, forall k : nat, (k <= n)%nat -> b k = t * a k)
  \/ (exists t : R, forall k : nat, (k <= n)%nat -> a k = t * b k).
Proof.
  intros H.
  destruct (find_nonzero a n) as [Hall | [k0 [Hk0 Hne]]].
  - (* a = 0 on 0..n: then a = 0 * b *)
    right. exists 0. intros k Hk. rewrite (Hall k Hk). ring.
  - left. exists (b k0 / a k0). intros k Hk.
    assert (Hc := wsq_zero_coef a b n H k0 k Hk0 Hk).
    unfold wcoef in Hc.
    apply Rmult_eq_reg_l with (r := a k0); [| exact Hne].
    replace (a k0 * (b k0 / a k0 * a k)) with (a k * b k0)
      by (field; exact Hne).
    lra.
Qed.

(* --- Proposicion 16(iii), both directions --- *)
Theorem wedge_sq_zero_iff_collinear (a b : nat -> R) (n : nat) :
  wsq a b n = 0
  <-> ((exists t : R, forall k : nat, (k <= n)%nat -> b k = t * a k)
       \/ (exists t : R, forall k : nat, (k <= n)%nat -> a k = t * b k)).
Proof.
  split.
  - apply wsq_zero_dep.
  - intros [[t Ht] | [t Ht]].
    + apply (dep_wsq_zero a b n t Ht).
    + rewrite wsq_sym. apply (dep_wsq_zero b a n t Ht).
Qed.

(* the "in particular" cases of Proposicion 16(iii) *)
Corollary wsq_self_zero (a : nat -> R) (n : nat) : wsq a a n = 0.
Proof. apply (dep_wsq_zero a a n 1). intros. ring. Qed.

Corollary wsq_left_zero (a b : nat -> R) (n : nat) :
  (forall k : nat, (k <= n)%nat -> a k = 0) -> wsq a b n = 0.
Proof.
  intros H. rewrite wsq_sym. apply (dep_wsq_zero b a n 0).
  intros k Hk. rewrite (H k Hk). ring.
Qed.

(* ============================================================ *)
(* Part 1b. Proposicion 14: one-hot keys, general dimension.       *)
(* Kronecker delta as a vector nat -> R, matching ip/wsq's        *)
(* representation (indices 0..n).                                 *)
(* ============================================================ *)

Definition delta (i k : nat) : R := if Nat.eq_dec k i then 1 else 0.

Lemma delta_diag (i : nat) : delta i i = 1.
Proof. unfold delta. destruct (Nat.eq_dec i i); [reflexivity | contradiction]. Qed.

Lemma delta_offdiag (i k : nat) : k <> i -> delta i k = 0.
Proof. unfold delta. intros H. destruct (Nat.eq_dec k i); [contradiction | reflexivity]. Qed.

(* <delta_i, delta_i> = 1 as soon as the dimension n reaches i *)
Lemma ip_delta_self (i n : nat) : (i <= n)%nat -> ip (delta i) (delta i) n = 1.
Proof.
  unfold ip. induction n as [| n IH]; intros Hi.
  - assert (Hi0 : i = 0%nat) by lia. subst. simpl. rewrite delta_diag. ring.
  - simpl. destruct (Nat.eq_dec i (S n)) as [-> | Hne].
    + assert (Hz : sum_f_R0 (fun k => delta (S n) k * delta (S n) k) n = 0).
      { apply sum_all_zero. intros k Hk. rewrite (delta_offdiag (S n) k); [ring | lia]. }
      rewrite Hz, delta_diag. ring.
    + assert (Hile : (i <= n)%nat) by lia.
      rewrite (IH Hile). rewrite (delta_offdiag i (S n)); [ring | lia].
Qed.

(* distinct one-hot vectors are orthogonal, at every dimension n *)
Lemma ip_delta_diff (i j n : nat) : i <> j -> ip (delta i) (delta j) n = 0.
Proof.
  intros Hij. unfold ip. apply sum_all_zero. intros k _.
  destruct (Nat.eq_dec k i) as [-> | Hki].
  - rewrite delta_diag, (delta_offdiag j i); [ring | intros ->; apply Hij; reflexivity].
  - rewrite (delta_offdiag i k); [ring | exact Hki].
Qed.

(* --- Proposicion 14(i): the bivector vanishes exactly on the hit --- *)
Theorem wedge_sq_zero_at_self_hit (istar n : nat) : wsq (delta istar) (delta istar) n = 0.
Proof. apply wsq_self_zero. Qed.

(* --- Proposicion 14(ii): on any miss, the bivector norm-squared is
   exactly 1 -- independent of n, of istar, and of which miss i is
   compared, as soon as both indices are within the dimension 0..n --- *)
Theorem wedge_sq_unit_at_miss (istar i n : nat) (Hdiff : i <> istar)
    (Histar : (istar <= n)%nat) (Hi : (i <= n)%nat) :
  wsq (delta istar) (delta i) n = 1.
Proof.
  assert (Hlag := lagrange_identity (delta istar) (delta i) n).
  rewrite (ip_delta_diff istar i n (not_eq_sym Hdiff)) in Hlag.
  rewrite (ip_delta_self istar n Histar) in Hlag.
  rewrite (ip_delta_self i n Hi) in Hlag.
  lra.
Qed.

(* ============================================================ *)
(* Part 2. Apendice D: Lema 3 at m = 2 and Corolario 3 (LQ case). *)
(* A 2x2 antisymmetric matrix has one free parameter; the bivector *)
(* B = beta e1e2 is that parameter relabeled.                      *)
(* ============================================================ *)

Record Mat2 : Type := mkMat2 { m11 : R; m12 : R; m21 : R; m22 : R }.

Definition antisym (A : Mat2) : Prop :=
  m11 A = 0 /\ m22 A = 0 /\ m12 A = - m21 A.

Definition madd (A B : Mat2) : Mat2 :=
  mkMat2 (m11 A + m11 B) (m12 A + m12 B) (m21 A + m21 B) (m22 A + m22 B).

Definition mscale (s : R) (A : Mat2) : Mat2 :=
  mkMat2 (s * m11 A) (s * m12 A) (s * m21 A) (s * m22 A).

Definition mzero : Mat2 := mkMat2 0 0 0 0.

(* Lema 3's map iota at m=2: iota(e1 /\ e2) = E12 - E21, so
   iota(beta e1e2) = [[0, beta], [-beta, 0]]. *)
Definition iota (beta : R) : Mat2 := mkMat2 0 beta (- beta) 0.

Theorem iota_antisym (beta : R) : antisym (iota beta).
Proof. unfold antisym, iota; simpl. repeat split; ring. Qed.

(* iota is injective ... *)
Theorem iota_inj (b1 b2 : R) : iota b1 = iota b2 -> b1 = b2.
Proof.
  intros H. apply (f_equal m12) in H. exact H.
Qed.

(* ... and surjective onto the antisymmetric matrices: every 2x2
   antisymmetric A is iota of its single free coefficient m12 A. With
   iota_inj this is the m=2 case of Lema 3's linear isomorphism
   Lambda^2(R^2) ~ so(2). *)
Theorem iota_surj (A : Mat2) : antisym A -> A = iota (m12 A).
Proof.
  destruct A as [a11 a12 a21 a22].
  unfold antisym, iota; simpl.
  intros (H11 & H22 & H12). subst. f_equal; lra.
Qed.

(* linearity of iota *)
Theorem iota_add (b1 b2 : R) : iota (b1 + b2) = madd (iota b1) (iota b2).
Proof. unfold iota, madd; simpl. f_equal; ring. Qed.

Theorem iota_scale (s beta : R) : iota (s * beta) = mscale s (iota beta).
Proof. unfold iota, mscale; simpl. f_equal; ring. Qed.

(* A != 0 iff B_A != 0, at m=2 *)
Theorem iota_zero_iff (beta : R) : iota beta = mzero <-> beta = 0.
Proof.
  split.
  - intros H. apply (f_equal m12) in H. exact H.
  - intros ->. unfold iota, mzero. f_equal; ring.
Qed.

(* the m=2 instance of Lema 3's action formula: for B = beta e1e2 and
   v = v1 e1 + v2 e2, iota(B) v = beta (v2 e1 - v1 e2). (In Lema 3 this
   equals the Clifford commutator (Bv - vB)/2; here, without a Clifford
   structure, only the matrix side is stated.) *)
Definition matvec (A : Mat2) (v1 v2 : R) : R * R :=
  (m11 A * v1 + m12 A * v2, m21 A * v1 + m22 A * v2).

Theorem iota_action (beta v1 v2 : R) :
  matvec (iota beta) v1 v2 = (beta * v2, - (beta * v1)).
Proof. unfold matvec, iota; simpl. f_equal; ring. Qed.

(* ============================================================ *)
(* Part 2.5. Lema 3 in GENERAL dimension m: the coefficient      *)
(* bijection Lambda^2(R^m) ~ so(m)                              *)
(*                                                              *)
(* The part of Lema 3 that needs no Clifford algebra is the      *)
(* linear isomorphism between bivector coefficients and          *)
(* antisymmetric matrices: a bivector is determined by its       *)
(* strict-upper-triangle coefficient function B_ij (i<j), and    *)
(* the matrix side is the antisymmetric extension                *)
(*   A_ij = B_ij (i<j), A_ij = -B_ji (i>j), A_ii = 0,           *)
(* which is exactly so(m). The two directions below:             *)
(*   - lift extends strict-pair data to an antisymmetric         *)
(*     matrix, pointwise for all indices;                        *)
(*   - every antisymmetric matrix (on 0..m) is lift of its own   *)
(*     strict triangle (antisym => lift A = A pointwise),        *)
(*     so the strict triangle is a bijective parametrization     *)
(*     of so(m): m(m-1)/2 free coefficients, the dimension of    *)
(*     Lambda^2(R^m).                                            *)
(* The pure wedge a /\ b is an instance: wcoef a b is           *)
(* antisymmetric (wcoef_swap below) and coincides with its       *)
(* own lift (wcoef_lift), so every pure wedge embeds into       *)
(* so(m) by this map.                                           *)
(* What stays m=2 ONLY is the action formula iota(B)v =          *)
(* (Bv-vB)/2 (needs the Clifford commutator) -- see the file     *)
(* header; at general m the matrix action of the antisymmetric  *)
(* extension is the plain matrix-vector product, which is just  *)
(* linear algebra and could be added on the matrix side without *)
(* any Clifford structure.                                       *)
(* ============================================================ *)

Section GeneralMBivectorCoef.

Variable m : nat.  (* dimension d = m+1, indices 0..m *)

(* an antisymmetric matrix on indices 0..m *)
Definition antisymM (A : nat -> nat -> R) : Prop :=
  forall i j, (i <= m)%nat -> (j <= m)%nat -> A i j = - A j i.

Lemma antisymM_diag (A : nat -> nat -> R) :
  antisymM A -> forall i, (i <= m)%nat -> A i i = 0.
Proof.
  intros HA i Hi.
  specialize (HA i i Hi Hi).
  lra.
Qed.

(* strict-upper-triangle coefficient data (bivector coefficients) *)
Definition TriCoef := nat -> nat -> R.  (* meaningful on i < j *)

(* extend strict-pair data to the antisymmetric matrix on all pairs *)
Definition lift (B : TriCoef) (i j : nat) : R :=
  if Nat.ltb i j then B i j
  else if Nat.ltb j i then - B j i
  else 0.

Lemma lift_antisym (B : TriCoef) : antisymM (lift B).
Proof.
  intros i j Hi Hj.
  unfold lift.
  destruct (Nat.ltb i j) eqn:Hij.
  - simpl.
    destruct (Nat.ltb j i) eqn:Hji.
    + exfalso. apply (Nat.lt_asymm i j). apply Nat.ltb_lt. exact Hij. apply Nat.ltb_lt. exact Hji.
    + simpl. ring.
  - destruct (Nat.ltb j i) eqn:Hji.
    + simpl. ring.
    + simpl. ring.
Qed.

Lemma lift_diag (B : TriCoef) (i : nat) : lift B i i = 0.
Proof.
  unfold lift.
  destruct (Nat.ltb i i) eqn:E.
  - apply Nat.ltb_lt in E. lia.
  - destruct (Nat.ltb i i) eqn:E'.
    + apply Nat.ltb_lt in E'. lia.
    + reflexivity.
Qed.

(* every antisymmetric matrix is the lift of its own strict triangle *)
Theorem lift_restore (A : nat -> nat -> R) :
  antisymM A -> forall i j, (i <= m)%nat -> (j <= m)%nat ->
    A i j = lift A i j.
Proof.
  intros HA i j Hi Hj.
  unfold lift.
  destruct (Nat.ltb i j) eqn:Hij.
  - reflexivity.
  - destruct (Nat.ltb j i) eqn:Hji.
    + rewrite (HA i j Hi Hj). reflexivity.
    + apply Nat.ltb_ge in Hij. apply Nat.ltb_ge in Hji.
      assert (Hi': i = j) by lia. subst j.
      rewrite (antisymM_diag A HA i Hi). reflexivity.
Qed.

(* and the strict triangle of a lift is the original data: the strict
   triangle is a bijective parametrization of so(m) (m(m-1)/2 free
   coefficients = dim Lambda^2(R^m)). *)
Theorem lift_restrict (B : TriCoef) :
  forall i j, (i < j)%nat -> lift B i j = B i j.
Proof.
  intros i j Hij.
  unfold lift.
  destruct (Nat.ltb i j) eqn:E.
  - reflexivity.
  - exfalso. apply Nat.ltb_ge in E. lia.
Qed.

(* the pure wedge is an antisymmetric matrix under this map
   (wcoef_swap is proved in Part 1) *)
Lemma wcoef_antisymM (a b : nat -> R) : antisymM (wcoef a b).
Proof.
  intros i j Hi Hj. apply wcoef_swap.
Qed.

Lemma wcoef_diag (a b : nat -> R) (i : nat) : wcoef a b i i = 0.
Proof. unfold wcoef. ring. Qed.

(* and the strict triangle of the wedge is its own data *)
Theorem wcoef_lift (a b : nat -> R) :
  forall i j, (i < j)%nat -> wcoef a b i j = lift (wcoef a b) i j.
Proof.
  intros i j Hij. rewrite (lift_restrict (wcoef a b) i j Hij). reflexivity.
Qed.

End GeneralMBivectorCoef.

(* ------------------------------------------------------------ *)
(* Corolario 3, LQ case (m=2): the antisymmetric part A of the LQ
   Jacobiano (SlowRuleGameLQ.v, Proposicion 7(v)) is iota of the single
   bivector coefficient B_A = -(2+c0-a0)/(2D).                    *)
(* ------------------------------------------------------------ *)

Section LQAntisymmetricBivector.

Variables a0 c0 : R.

(* replicated from SlowRuleGameLQ.v:238-241 for jsCoq standalone *)
Let Dlq : R := 1 - a0 * c0.
Lemma Dlq_pos (Hac : Rabs (a0 * c0) < 1) : Dlq > 0.
Proof.
  unfold Dlq.
  destruct (Rabs_def2 (a0 * c0) 1 Hac) as [Hlow _].
  lra.
Qed.
Let A12 : R := - (2 + c0 - a0) / (2 * Dlq).
Let A21 : R := (2 + c0 - a0) / (2 * Dlq).

(* B_A := sum_{i<j} A_ij e_i e_j has, at m=2, the single coefficient
   A_12 -- exactly SlowRuleGameLQ.v's A12. *)
Definition B_A : R := A12.

(* the paper's closed form: B_A = -(2+c0-a0)/(2D) *)
Theorem lq_bivector_value : B_A = - (2 + c0 - a0) / (2 * Dlq).
Proof. reflexivity. Qed.

(* A = iota(B_A): the antisymmetric part of the LQ Jacobiano, assembled
   from SlowRuleGameLQ.v's A12/A21, is exactly the image of the bivector
   coefficient under Lema 3's m=2 isomorphism. *)
Theorem lq_antisym_is_iota_bivector :
  mkMat2 0 A12 A21 0 = iota B_A.
Proof.
  unfold iota, B_A, A12, A21, Rdiv. f_equal. ring.
Qed.

(* A != 0 iff B_A != 0, instantiated on the LQ matrix *)
Theorem lq_antisym_nonzero_iff :
  mkMat2 0 A12 A21 0 <> mzero <-> B_A <> 0.
Proof.
  rewrite lq_antisym_is_iota_bivector.
  split; intros H Hz; apply H.
  - rewrite Hz. apply (proj2 (iota_zero_iff 0)). reflexivity.
  - exact (proj1 (iota_zero_iff B_A) Hz).
Qed.

(* under the standing LQ hypothesis |a0*c0| < 1 (so D > 0):
   B_A = 0 iff c0 - a0 = -2 -- the interior point of the convergent
   regime singled out by Corolario 3. *)
Theorem lq_bivector_zero_iff (Hac : Rabs (a0 * c0) < 1) :
  B_A = 0 <-> c0 - a0 = -2.
Proof.
  assert (Hd : Dlq > 0) by (exact (Dlq_pos Hac)).
  unfold B_A, A12. split.
  - intros H.
    assert (Hinv : / (2 * Dlq) <> 0)
      by (apply Rinv_neq_0_compat; lra).
    unfold Rdiv in H.
    destruct (Rmult_integral _ _ H) as [Hnum | Habs];
      [lra | exact (False_ind _ (Hinv Habs))].
  - intros H. replace (- (2 + c0 - a0)) with 0 by lra.
    unfold Rdiv. ring.
Qed.

End LQAntisymmetricBivector.

(* ================================================================= *)
(* Part 4: Proposicion 12, "11" pre-renumeracion (exact m=2 criterion, bivector vocabulary). *)
(* J = S_J + A with S_J = (s1,s2;s2,s3) symmetric and                *)
(* A = (0,-omega;omega,0) antisymmetric (omega = A_21 = -A_12,       *)
(* so ||B_A|| = |omega|, matching LQAntisymmetricBivector's convention above).  *)
(* Pure 2x2 algebra: det(S_J+A) = det S_J + omega^2, tr(S_J+A) =     *)
(* tr S_J -- and the gyroscopic-stabilization corollary (b): a saddle *)
(* S_J (det S_J < 0) with tr S_J > 0 is stabilized by the coupling   *)
(* exactly when omega^2 > -det S_J.                                 *)
(* ================================================================= *)

Section BivectorDeterminantTraceSplit.

Variables s1 s2 s3 omega : R.

Definition detSJ : R := s1 * s3 - s2 * s2.
Definition trSJ : R := s1 + s3.

(* J = S_J + A entrywise: (s1, s2-omega; s2+omega, s3) *)
Definition detJ : R := s1 * s3 - (s2 - omega) * (s2 + omega).
Definition trJ : R := s1 + s3.

Theorem det_splits_symmetric_plus_omega_sq : detJ = detSJ + omega * omega.
Proof. unfold detJ, detSJ. ring. Qed.

Theorem trace_equals_symmetric_trace : trJ = trSJ.
Proof. reflexivity. Qed.

(* (a) the rotational part never destabilizes at m=2: at fixed S_J,
   increasing |omega| only increases det J. *)
(* NAME SCOPE, m = 2 ONLY. The slogan "the rotational part never
   destabilizes" is FALSE in general -- this same project refutes it at
   m >= 3 (refutation_example1_decreasing). What is true, and all that is
   claimed here, is the m=2 determinant inequality det J >= det S_J. The
   dimension is in the name so a reader scanning names is not misled. *)
Theorem rotational_part_never_lowers_det_m2 (Hge : omega * omega >= 0) : detJ >= detSJ.
Proof. rewrite det_splits_symmetric_plus_omega_sq. lra. Qed.

(* (b) gyroscopic stabilization: a saddle (det S_J < 0) with
   tr S_J > 0 is stabilized (positive-stable J, Routh-Hurwitz deg 2)
   exactly when omega^2 > -det S_J. *)
Theorem gyroscopic_stabilization_threshold (Hsaddle : detSJ < 0) (Htr : trSJ > 0) :
  (trJ > 0 /\ detJ > 0) <-> omega * omega > - detSJ.
Proof.
  unfold trJ, detJ, detSJ, trSJ in *.
  split.
  - intros [_ Hd]. nra.
  - intros Hw. split; [nra | nra].
Qed.

End BivectorDeterminantTraceSplit.
