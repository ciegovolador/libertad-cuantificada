(** * Scalar transport for rectangular query and key maps

    Setting.  A state [p] lives in [R^n], regions [e] in [R^m], and both are
    read in a common space [R^d]: the query is [Wq p] with [Wq : d x n], a
    condition is [Wk e] with [Wk : d x m].  The read is [A : n x d], so a
    region's contribution to the state is [A (Wk e)].  The Jacobian of the
    read in [p] is [(1/T) A Sigma Wq], with [Sigma] the weighted covariance of
    the conditions; it is symmetric (the read is a gradient) exactly when
    [A Sigma Wq] is.

    Claim.  If [rank Wq = d] and [rank Wk = d] (so [d <= n] and [d <= m];
    neither map need be square), the symmetry of [A Sigma Wq] over every
    covariance that two regions realize holds if and only if [A = c Wq^T],
    and then [c] is unique.

    What the rank is used for.  Only a ONE-SIDED inverse, never a singular
    value decomposition:
    - [rank Wq = d] means [Wq] has a right inverse [H] ([Wq H = 1_d]).  Then
      [L := H^T] is a left inverse of [Wq^T], so [Wq^T] is injective, and
      [P := L A] is a [d x d] matrix for which every vector is an
      eigenvector.  That forces [P = c 1], and then [A = c Wq^T].
    - [rank Wk = d] gives a right inverse [K] of [Wk], so the region [K C]
      realizes any prescribed condition [C].
    Both inverses come from [row_freeP] (rank equal to the number of rows
    iff a right inverse exists), which is Gaussian elimination in
    [mxalgebra], not a spectral fact.  So over [Coq.Reals] the same argument
    runs with the hypothesis [exists H, Wq H = 1] in place of the rank (a
    one-sided witness, weaker than a two-sided inverse of a square [Wq]);
    what [Coq.Reals] lacks is only the step from the rank to that witness,
    which is [rank_gives_right_inverse] below.

    Pieces:
    - [rank_gives_right_inverse] : [rank W = d] for [W : d x k] gives [H] with
      [W H = 1].
    - [right_inverse_forces_scalar_transport] : with a right inverse of
      [Wq], symmetry on every [u u^T] forces [A = c Wq^T].
    - [scalar_transport_symmetric] : the converse, for every symmetric
      [Sigma].
    - [rect_scalar_transport_iff], [rect_scalar_unique] : the biconditional
      under [rank Wq = d], and uniqueness of [c].
    - [rank_regions_realize_conditions] : under [rank Wk = d], every
      condition comes from a region.
    - [rt_cov2_scaled_outer], [rt_sm2_pos], [rt_sm2_sum1] : the covariance of two
      regions under the two-region softmax weights is a positive multiple
      of [(x - y)(x - y)^T].
    - [rect_regions_symmetry_iff] : the composition.  Symmetry of
      [A Sigma Wq] for every pair of regions, every state and every
      temperature [T > 0] holds iff [A = c Wq^T].

    Requires the native Coq + mathcomp toolchain (opam switch [libertad-coq]). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop tuple.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.
From mathcomp Require Import ring.
Require Import Libertad.SymmetricRankOneSpan.

Set Implicit Arguments.
Unset Strict Implicit.
Unset Printing Implicit Defensive.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

(** ** A full-row-rank matrix has a right inverse *)

Lemma rank_gives_right_inverse (d k : nat) (W : 'M[R]_(d, k)) :
  \rank W = d -> exists H : 'M[R]_(k, d), W *m H = 1%:M.
Proof. by move=> h; apply/row_freeP; rewrite /row_free h. Qed.

Section RectangularTransport.

Variables d n : nat.
Variable A : 'M[R]_(n, d).
Variable Wq : 'M[R]_(d, n).

(** Reading entry [(i, 0)] of [M *m e_j] gives [M i j]. *)
Lemma rt_col_entry (k : nat) (M : 'M[R]_(k, d)) (i : 'I_k) (j : 'I_d) :
  (M *m (delta_mx j 0 : 'cV[R]_d)) i 0 = M i j.
Proof. by rewrite -colE mxE. Qed.

Lemma rt_ev_neq0 (j : 'I_d) : (delta_mx j 0 : 'cV[R]_d) != 0.
Proof.
apply/eqP => /matrixP/(_ j 0).
by rewrite !mxE !eqxx /= => /eqP; rewrite oner_eq0.
Qed.

Theorem right_inverse_forces_scalar_transport :
  (exists H : 'M[R]_(n, d), Wq *m H = 1%:M) ->
  (forall u : 'cV[R]_d, (A *m (u *m u^T) *m Wq)^T = A *m (u *m u^T) *m Wq) ->
  exists c : R, A = c *: Wq^T.
Proof.
move=> [H WH] Hsym.
pose L : 'M[R]_(d, n) := H^T.
have LW : L *m Wq^T = 1%:M by rewrite /L -trmx_mul WH trmx1.
(* every u gives A u parallel to Wq^T u, whenever u is nonzero *)
have par : forall u : 'cV[R]_d, u != 0 ->
    exists c : R, A *m u = c *: (Wq^T *m u).
  move=> u un0.
  have yn0 : Wq^T *m u != 0.
    apply/eqP => h; move/eqP: un0; apply.
    by rewrite -[u]mul1mx -LW -mulmxA h mulmx0.
  have expand : A *m (u *m u^T) *m Wq = (A *m u) *m (Wq^T *m u)^T.
    by rewrite trmx_mul trmxK !mulmxA.
  have hs : (A *m u) *m (Wq^T *m u)^T = (Wq^T *m u) *m (A *m u)^T.
    have h := Hsym u; rewrite -expand -h !trmx_mul !trmxK.
    by rewrite !mulmxA.
  exact: (@rank1_sym_parallel n (A *m u) (Wq^T *m u) yn0 hs).
pose P : 'M[R]_d := L *m A.
have eig : forall v : 'cV[R]_d, v != 0 -> exists c : R, P *m v = c *: v.
  move=> v vn0; case: (par v vn0) => c hc.
  by exists c; rewrite /P -mulmxA hc -scalemxAr mulmxA LW mul1mx.
case: (@all_vectors_eigen_scalar d P eig) => c0 Pc0.
exists c0; apply/matrixP => i j.
case: (par _ (rt_ev_neq0 j)) => cj hcj.
(* applying L identifies cj with c0 *)
have hL : (cj - c0) *: (delta_mx j 0 : 'cV[R]_d) = 0.
  have e1 : L *m (A *m delta_mx j 0) = cj *: (delta_mx j 0 : 'cV[R]_d).
    by rewrite hcj -scalemxAr mulmxA LW mul1mx.
  have e2 : L *m (A *m delta_mx j 0) = c0 *: (delta_mx j 0 : 'cV[R]_d).
    by rewrite mulmxA -/P Pc0 -scalemxAl mul1mx.
  by rewrite scalerBl -e1 -e2 subrr.
have ceq : cj = c0.
  move/eqP: hL; rewrite scalemx_eq0 (negbTE (rt_ev_neq0 j)) orbF subr_eq0.
  by move/eqP.
have := congr1 (fun M : 'cV[R]_n => M i 0) hcj.
rewrite rt_col_entry ceq => ->.
by rewrite mxE rt_col_entry !mxE.
Qed.

Theorem scalar_transport_symmetric (c : R) :
  A = c *: Wq^T ->
  forall Sigma : 'M[R]_d, Sigma^T = Sigma ->
    (A *m Sigma *m Wq)^T = A *m Sigma *m Wq.
Proof.
move=> -> Sigma Ssym.
rewrite -!scalemxAl trmxZ !trmx_mul trmxK Ssym.
by rewrite mulmxA.
Qed.

Hypothesis rkWq : \rank Wq = d.

Theorem rect_scalar_transport_iff :
  (forall u : 'cV[R]_d, (A *m (u *m u^T) *m Wq)^T = A *m (u *m u^T) *m Wq)
  <-> exists c : R, A = c *: Wq^T.
Proof.
split=> [H|[c Ac] u].
  exact: (right_inverse_forces_scalar_transport (rank_gives_right_inverse rkWq) H).
apply: (scalar_transport_symmetric Ac).
by rewrite trmx_mul trmxK.
Qed.

Theorem rect_scalar_unique (c1 c2 : R) :
  (0 < d)%nat -> c1 *: Wq^T = c2 *: Wq^T -> c1 = c2.
Proof.
move=> dpos e.
case: (rank_gives_right_inverse rkWq) => H WH.
have LW : H^T *m Wq^T = 1%:M by rewrite -trmx_mul WH trmx1.
have := congr1 (fun M : 'M[R]_(n, d) => H^T *m M) e.
rewrite /= -!scalemxAr LW => /matrixP/(_ (Ordinal dpos) (Ordinal dpos)).
by rewrite !mxE eqxx /= !mulr1.
Qed.

End RectangularTransport.

(** ** Regions realize every condition when the key map has rank [d] *)

Lemma rank_regions_realize_conditions (d m : nat) (Wk : 'M[R]_(d, m)) :
  \rank Wk = d -> forall C : 'cV[R]_d, exists e : 'cV[R]_m, Wk *m e = C.
Proof.
move=> h C; case: (rank_gives_right_inverse h) => K WK.
by exists (K *m C); rewrite mulmxA WK mul1mx.
Qed.

(** ** Two regions: softmax weights and their covariance *)

Definition rt_sm2 (a1 a2 T : R) : R :=
  exp (Rdiv a1 T) / (exp (Rdiv a1 T) + exp (Rdiv a2 T)).

Lemma rt_exp_gt0 (x : R) : 0 < exp x.
Proof. by apply/RltP; exact: exp_pos. Qed.

Lemma rt_sm2_den_gt0 (a1 a2 T : R) : 0 < exp (Rdiv a1 T) + exp (Rdiv a2 T).
Proof. by apply: addr_gt0; exact: rt_exp_gt0. Qed.

Lemma rt_sm2_pos (a1 a2 T : R) : 0 < rt_sm2 a1 a2 T.
Proof. by rewrite /rt_sm2 divr_gt0 // ?rt_exp_gt0 // rt_sm2_den_gt0. Qed.

Lemma rt_sm2_sum1 (a1 a2 T : R) : rt_sm2 a1 a2 T + rt_sm2 a2 a1 T = 1.
Proof.
have hd := rt_sm2_den_gt0 a1 a2 T.
rewrite /rt_sm2; move: hd.
set x := exp (Rdiv a1 T); set y := exp (Rdiv a2 T) => hd.
rewrite ?RdivE ?RplusE.
by rewrite [y + x]addrC -mulrDl divff // lt0r_neq0.
Qed.

Section TwoRegionCovariance.

Variable d : nat.

(** Weighted covariance of two conditions [x], [y] with weights [w1], [w2]. *)
Definition rt_cov2 (w1 w2 : R) (x y : 'cV[R]_d) : 'M[R]_d :=
  w1 *: (x *m x^T) + w2 *: (y *m y^T)
  - (w1 *: x + w2 *: y) *m (w1 *: x + w2 *: y)^T.

Lemma rt_cov2_scaled_outer (w1 w2 : R) (x y : 'cV[R]_d) :
  w1 + w2 = 1 -> rt_cov2 w1 w2 x y = (w1 * w2) *: ((x - y) *m (x - y)^T).
Proof.
move=> hw.
have w2E : w2 = 1 - w1 by rewrite -hw addrC addKr.
apply/matrixP => i j.
rewrite /rt_cov2 !mxE !big_ord1 !mxE w2E.
ring.
Qed.

End TwoRegionCovariance.

(** ** The composition: symmetry over the field's own two-region covariances *)

Section RegionsForceScalarTransport.

Variables d n m : nat.
Variable A : 'M[R]_(n, d).
Variable Wq : 'M[R]_(d, n).
Variable Wk : 'M[R]_(d, m).

(** Valence of region [e] at state [p]: the inner product of query and
    condition. *)
Definition rt_valence (p : 'cV[R]_n) (e : 'cV[R]_m) : R :=
  ((Wq *m p)^T *m (Wk *m e)) 0 0.

(** The covariance that two regions [e1], [e2] realize at state [p] and
    temperature [T]. *)
Definition rt_region_cov (e1 e2 : 'cV[R]_m) (p : 'cV[R]_n) (T : R) : 'M[R]_d :=
  rt_cov2 (rt_sm2 (rt_valence p e1) (rt_valence p e2) T) (rt_sm2 (rt_valence p e2) (rt_valence p e1) T)
       (Wk *m e1) (Wk *m e2).

Definition rt_regions_symmetric : Prop :=
  forall (e1 e2 : 'cV[R]_m) (p : 'cV[R]_n) (T : R), 0 < T ->
    (A *m rt_region_cov e1 e2 p T *m Wq)^T = A *m rt_region_cov e1 e2 p T *m Wq.

Hypothesis rkWq : \rank Wq = d.
Hypothesis rkWk : \rank Wk = d.

Theorem rect_regions_symmetry_iff :
  rt_regions_symmetric <-> exists c : R, A = c *: Wq^T.
Proof.
split=> [Hreg|[c Ac] e1 e2 p T _]; last first.
  apply: (scalar_transport_symmetric Ac).
  rewrite /rt_region_cov rt_cov2_scaled_outer ?rt_sm2_sum1 //.
  by rewrite trmxZ trmx_mul trmxK.
apply/(rect_scalar_transport_iff A rkWq) => u.
case: (rank_regions_realize_conditions rkWk u) => e1 he1.
case: (rank_regions_realize_conditions rkWk 0) => e2 he2.
have h := Hreg e1 e2 0 1 ltr01.
move: h; rewrite /rt_region_cov he1 he2 rt_cov2_scaled_outer ?rt_sm2_sum1 // subr0.
set k := _ * _.
have kpos : 0 < k by rewrite /k mulr_gt0 // rt_sm2_pos.
rewrite -!scalemxAr -!scalemxAl trmxZ => /(congr1 (fun M => k^-1 *: M)).
by rewrite !scalerA mulVf ?lt0r_neq0 // !scale1r.
Qed.

End RegionsForceScalarTransport.
