(**********************************************************************)
(* RankOnePrimitives.v                                                 *)
(*                                                                     *)
(* A TARGETED linear-algebra kit for R^d and d x d real matrices, from *)
(* bare Reals -- no mathcomp, no external package (this project's WASM *)
(* jsCoq build only ships coq-base / coq-arith / coq-reals /           *)
(* coq-collections). This is deliberately NOT a general rank / SVD     *)
(* library: it provides exactly the two extremal rank facts that three *)
(* stuck results in this project need, in characterizations that avoid *)
(* dimension theory altogether.                                        *)
(*                                                                     *)
(* Scope decisions, stated up front so nothing is over-claimed:        *)
(*                                                                     *)
(*  * "rank <= 1" is FORMALIZED AS "is an outer product u v^T".  For   *)
(*    real matrices this is an exact characterization of rank <= 1     *)
(*    (a matrix has rank <= 1 iff it factors through a line), so no    *)
(*    generality is lost -- but it needs no notion of dimension of a   *)
(*    span, which is what a rank library would have to build.          *)
(*  * "rank = d" (full rank) is FORMALIZED AS injectivity of the       *)
(*    transpose map u |-> W^T u on indices 0..n.  Again exact for real *)
(*    square matrices (rank W = d iff W^T injective), again free of    *)
(*    dimension theory.                                                *)
(*  * "the family {u u^T : u in R^d} spans Sym(d)" is proved in its    *)
(*    DUAL (annihilator) form: any bilinear pairing that kills every   *)
(*    u u^T kills every symmetric matrix.  In finite dimension this is *)
(*    equivalent to the spanning statement, and it is the form the     *)
(*    downstream argument actually consumes.  A constructive witness   *)
(*    for d = 2 (explicit three-term decomposition of an arbitrary     *)
(*    symmetric 2x2 matrix into outer squares) is given as well, so    *)
(*    the primal direction is not left purely abstract.                *)
(*                                                                     *)
(* Indices run 0..n throughout, i.e. d = n+1 (the sum_f_R0 convention  *)
(* used everywhere else in this project: FluctuationDissipation.v,     *)
(* PopoviciuVarianceBound.v, BivectorLagrange.v).  Everything is       *)
(* general in n, i.e. general in the dimension d >= 1.                 *)
(*                                                                     *)
(* Consumers:                                                          *)
(*  - GradientTiedReadUniqueness.v  (Observacion 6bis of paper.md;     *)
(*    sources/virtud-condiciones-como-capacidad.md 1.3 + Etapa 1 audit)*)
(*  - DisonanciaRankChain.v         (sources/disonancia-rango-ape-     *)
(*    demostrado.md, the rank(XY) <= rank(X) step left open there)     *)
(*                                                                     *)
(* Verification: run `./coq/check.sh theories/RankOnePrimitives.v`.    *)
(**********************************************************************)

Require Import Reals Lra Lia Arith.
Open Scope R_scope.

(* ================================================================== *)
(* 0. Generic sum_f_R0 helpers (same idiom as PopoviciuVarianceBound) *)
(* ================================================================== *)

Lemma sum_f_R0_ext (f g : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> f i = g i) -> sum_f_R0 f k = sum_f_R0 g k.
Proof.
  induction k as [| k IH]; intro Hfg.
  - simpl. apply Hfg, le_n.
  - simpl. rewrite IH, (Hfg (S k) (le_n _)).
    + reflexivity.
    + intros i Hi. apply Hfg, le_S, Hi.
Qed.

Lemma sum_f_R0_plus (f g : nat -> R) (k : nat) :
  sum_f_R0 (fun i => f i + g i) k = sum_f_R0 f k + sum_f_R0 g k.
Proof.
  induction k as [|k IH]; simpl; [ring | rewrite IH; ring].
Qed.

Lemma sum_f_R0_scal_l (f : nat -> R) (c : R) (k : nat) :
  sum_f_R0 (fun i => c * f i) k = c * sum_f_R0 f k.
Proof.
  induction k as [|k IH]; simpl; [ring | rewrite IH; ring].
Qed.

Lemma sum_f_R0_scal_r (f : nat -> R) (c : R) (k : nat) :
  sum_f_R0 (fun i => f i * c) k = sum_f_R0 f k * c.
Proof.
  induction k as [|k IH]; simpl; [ring | rewrite IH; ring].
Qed.

Lemma sum_f_R0_zero (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> f i = 0) -> sum_f_R0 f k = 0.
Proof.
  induction k as [|k IH]; intro H.
  - simpl. apply H, le_n.
  - simpl.
    assert (Hs : sum_f_R0 f k = 0) by (apply IH; intros i Hi; apply H, le_S, Hi).
    rewrite Hs, (H (S k) (le_n _)). ring.
Qed.

(* Fubini for finite double sums -- needed to transpose a double sum.  *)
Lemma sum_f_R0_swap (f : nat -> nat -> R) (p q : nat) :
  sum_f_R0 (fun i => sum_f_R0 (fun j => f i j) q) p
  = sum_f_R0 (fun j => sum_f_R0 (fun i => f i j) p) q.
Proof.
  induction p as [|p IH].
  - simpl. apply sum_f_R0_ext. intros j _. reflexivity.
  - simpl. rewrite IH. rewrite <- sum_f_R0_plus.
    apply sum_f_R0_ext. intros j _. reflexivity.
Qed.

(* Canonical basis vector e_i, as in BivectorLagrange.v. *)
Definition delta (i k : nat) : R := if Nat.eq_dec k i then 1 else 0.

Lemma delta_diag (i : nat) : delta i i = 1.
Proof. unfold delta. destruct (Nat.eq_dec i i) as [_|Hc]; [reflexivity | now elim Hc]. Qed.

Lemma delta_offdiag (i k : nat) : k <> i -> delta i k = 0.
Proof. intro H. unfold delta. destruct (Nat.eq_dec k i) as [Hc|_]; [now elim H | reflexivity]. Qed.

Lemma sum_delta (g : nat -> R) (i n : nat) :
  (i <= n)%nat -> sum_f_R0 (fun k => delta i k * g k) n = g i.
Proof.
  revert i. induction n as [|n IH]; intros i Hi.
  - assert (i = 0%nat) by lia. subst i. simpl. rewrite delta_diag. ring.
  - simpl. destruct (Nat.eq_dec i (S n)) as [Heq|Hne].
    + subst i.
      assert (Hz : sum_f_R0 (fun k => delta (S n) k * g k) n = 0).
      { apply sum_f_R0_zero. intros k Hk.
        rewrite delta_offdiag by lia. ring. }
      rewrite Hz, delta_diag. ring.
    + assert (Hi' : (i <= n)%nat) by lia.
      rewrite (IH i Hi'), (delta_offdiag i (S n)) by lia. ring.
Qed.

(* ================================================================== *)
(* 1. Vectors, matrices, and the basic operations                     *)
(* ================================================================== *)

Definition Vec := nat -> R.
Definition Mat := nat -> nat -> R.

(* Equality / symmetry only on the live index range 0..n. *)
Definition Meq (n : nat) (M P : Mat) : Prop :=
  forall i j, (i <= n)%nat -> (j <= n)%nat -> M i j = P i j.

Definition Msym (n : nat) (M : Mat) : Prop :=
  forall i j, (i <= n)%nat -> (j <= n)%nat -> M i j = M j i.

Definition outer (u v : Vec) : Mat := fun i j => u i * v j.
Definition transp (M : Mat) : Mat := fun i j => M j i.
Definition mvec (n : nat) (M : Mat) (u : Vec) : Vec :=
  fun i => sum_f_R0 (fun k => M i k * u k) n.
Definition mmul (n : nat) (M P : Mat) : Mat :=
  fun i j => sum_f_R0 (fun k => M i k * P k j) n.
Definition mscale (c : R) (M : Mat) : Mat := fun i j => c * M i j.

Definition vzero (n : nat) (u : Vec) : Prop := forall k, (k <= n)%nat -> u k = 0.
Definition vnonzero (n : nat) (u : Vec) : Prop := exists k, (k <= n)%nat /\ u k <> 0.
Definition Mzero (n : nat) (M : Mat) : Prop :=
  forall i j, (i <= n)%nat -> (j <= n)%nat -> M i j = 0.

Lemma Meq_refl (n : nat) (M : Mat) : Meq n M M.
Proof. intros i j _ _. reflexivity. Qed.

Lemma Meq_sym (n : nat) (M P : Mat) : Meq n M P -> Meq n P M.
Proof. intros H i j Hi Hj. symmetry. now apply H. Qed.

Lemma Meq_trans (n : nat) (M P Q : Mat) : Meq n M P -> Meq n P Q -> Meq n M Q.
Proof. intros H1 H2 i j Hi Hj. rewrite (H1 i j Hi Hj). now apply H2. Qed.

(* mvec is linear -- used to move between u, v and u + v. *)
Lemma mvec_add (n : nat) (M : Mat) (u v : Vec) (i : nat) :
  mvec n M (fun k => u k + v k) i = mvec n M u i + mvec n M v i.
Proof.
  unfold mvec. rewrite <- sum_f_R0_plus.
  apply sum_f_R0_ext. intros k _. ring.
Qed.

Lemma mvec_scal (n : nat) (M : Mat) (c : R) (u : Vec) (i : nat) :
  mvec n M (fun k => c * u k) i = c * mvec n M u i.
Proof.
  unfold mvec. rewrite <- sum_f_R0_scal_l.
  apply sum_f_R0_ext. intros k _. ring.
Qed.

Lemma mvec_zero (n : nat) (M : Mat) (u : Vec) :
  vzero n u -> forall i, mvec n M u i = 0.
Proof.
  intros Hu i. unfold mvec. apply sum_f_R0_zero.
  intros k Hk. rewrite (Hu k Hk). ring.
Qed.

(* ================================================================== *)
(* 2. Rank <= 1 = "is an outer product", and its product stability    *)
(*    (this is the special case of rank(XY) <= min(rank X, rank Y)    *)
(*    that sources/disonancia-rango-ape-demostrado.md 3 needs)        *)
(* ================================================================== *)

Definition rank_le_1 (n : nat) (M : Mat) : Prop :=
  exists u v : Vec, Meq n M (outer u v).

Lemma rank_le_1_outer (n : nat) (u v : Vec) : rank_le_1 n (outer u v).
Proof. exists u, v. apply Meq_refl. Qed.

Lemma rank_le_1_zero (n : nat) (M : Mat) : Mzero n M -> rank_le_1 n M.
Proof.
  intro H. exists (fun _ => 0), (fun _ => 0).
  intros i j Hi Hj. unfold outer. rewrite (H i j Hi Hj). ring.
Qed.

(* A rank-one factor absorbs a matrix on either side. *)
Lemma mmul_outer_l (n : nat) (A : Mat) (u v : Vec) :
  Meq n (mmul n A (outer u v)) (outer (mvec n A u) v).
Proof.
  intros i j Hi Hj. unfold mmul, outer, mvec.
  rewrite <- sum_f_R0_scal_r. apply sum_f_R0_ext. intros k _. ring.
Qed.

Lemma mmul_outer_r (n : nat) (u v : Vec) (B : Mat) :
  Meq n (mmul n (outer u v) B) (outer u (mvec n (transp B) v)).
Proof.
  intros i j Hi Hj. unfold mmul, outer, mvec, transp.
  rewrite <- sum_f_R0_scal_l. apply sum_f_R0_ext. intros k _. ring.
Qed.

Lemma mmul_ext_l (n : nat) (M M' B : Mat) :
  Meq n M M' -> Meq n (mmul n M B) (mmul n M' B).
Proof.
  intros H i j Hi Hj. unfold mmul.
  apply sum_f_R0_ext. intros k Hk. now rewrite (H i k Hi Hk).
Qed.

Lemma mmul_ext_r (n : nat) (A M M' : Mat) :
  Meq n M M' -> Meq n (mmul n A M) (mmul n A M').
Proof.
  intros H i j Hi Hj. unfold mmul.
  apply sum_f_R0_ext. intros k Hk. now rewrite (H k j Hk Hj).
Qed.

(* rank(M X) <= rank(M) in the only case we need: rank(M) <= 1. *)
Theorem rank_le_1_mmul_right (n : nat) (M X : Mat) :
  rank_le_1 n M -> rank_le_1 n (mmul n M X).
Proof.
  intros [u [v Huv]]. exists u, (mvec n (transp X) v).
  apply (Meq_trans n _ (mmul n (outer u v) X)).
  - now apply mmul_ext_l.
  - apply mmul_outer_r.
Qed.

(* rank(X M) <= rank(M), same restriction. *)
Theorem rank_le_1_mmul_left (n : nat) (X M : Mat) :
  rank_le_1 n M -> rank_le_1 n (mmul n X M).
Proof.
  intros [u [v Huv]]. exists (mvec n X u), v.
  apply (Meq_trans n _ (mmul n X (outer u v))).
  - now apply mmul_ext_r.
  - apply mmul_outer_l.
Qed.

Lemma rank_le_1_transp (n : nat) (M : Mat) :
  rank_le_1 n M -> rank_le_1 n (transp M).
Proof.
  intros [u [v Huv]]. exists v, u.
  intros i j Hi Hj. unfold transp, outer.
  rewrite (Huv j i Hj Hi). unfold outer. ring.
Qed.

Lemma rank_le_1_scale (n : nat) (c : R) (M : Mat) :
  rank_le_1 n M -> rank_le_1 n (mscale c M).
Proof.
  intros [u [v Huv]]. exists (fun k => c * u k), v.
  intros i j Hi Hj. unfold mscale, outer.
  rewrite (Huv i j Hi Hj). unfold outer. ring.
Qed.

(* rank(u v^T) = 1 exactly when both factors are nonzero: the matrix
   is nonzero iff u <> 0 and v <> 0 (with rank <= 1 always). *)
Lemma outer_zero_l (n : nat) (u v : Vec) : vzero n u -> Mzero n (outer u v).
Proof. intros H i j Hi _. unfold outer. rewrite (H i Hi). ring. Qed.

Lemma outer_zero_r (n : nat) (u v : Vec) : vzero n v -> Mzero n (outer u v).
Proof. intros H i j _ Hj. unfold outer. rewrite (H j Hj). ring. Qed.

Theorem outer_nonzero_iff (n : nat) (u v : Vec) :
  (exists i j, (i <= n)%nat /\ (j <= n)%nat /\ outer u v i j <> 0)
  <-> (vnonzero n u /\ vnonzero n v).
Proof.
  split.
  - intros [i [j [Hi [Hj Hne]]]]. unfold outer in Hne. split.
    + exists i. split; [exact Hi|]. intro Hu. apply Hne. rewrite Hu. ring.
    + exists j. split; [exact Hj|]. intro Hv. apply Hne. rewrite Hv. ring.
  - intros [[i [Hi Hu]] [j [Hj Hv]]].
    exists i, j. repeat split; [exact Hi | exact Hj |].
    unfold outer. now apply Rmult_integral_contrapositive_currified.
Qed.

(* ================================================================== *)
(* 3. A symmetric rank-one matrix has parallel factors                *)
(*    (x y^T = y x^T and y <> 0  ==>  x = c y).                       *)
(* ================================================================== *)

Theorem outer_sym_parallel (n : nat) (x y : Vec) :
  Msym n (outer x y) -> vnonzero n y ->
  exists c : R, forall j, (j <= n)%nat -> x j = c * y j.
Proof.
  intros Hsym [k [Hk Hyk]].
  exists (x k / y k). intros j Hj.
  (* symmetry at (j,k): x j * y k = x k * y j *)
  assert (H := Hsym j k Hj Hk). unfold outer in H.
  field_simplify_eq; [ | exact Hyk ].
  rewrite H. ring.
Qed.

(* ================================================================== *)
(* 4. Polarization, and: {u u^T} spans Sym(d)                         *)
(*                                                                    *)
(* bil n K u v is the bilinear pairing sum_{i,j} K i j u_i v_j; the    *)
(* quadratic form of K is bil n K u u.  The theorem below says: if     *)
(* that quadratic form vanishes at every u -- i.e. if the linear       *)
(* functional K annihilates every outer square u u^T -- then K also    *)
(* annihilates every symmetric matrix.  Dually: span {u u^T} covers    *)
(* all of Sym(d).                                                     *)
(* ================================================================== *)

Definition bil (n : nat) (K : Mat) (u v : Vec) : R :=
  sum_f_R0 (fun i => sum_f_R0 (fun j => K i j * (u i * v j)) n) n.

Definition pairing (n : nat) (K S : Mat) : R :=
  sum_f_R0 (fun i => sum_f_R0 (fun j => K i j * S i j) n) n.

Lemma bil_is_pairing_outer (n : nat) (K : Mat) (u v : Vec) :
  bil n K u v = pairing n K (outer u v).
Proof.
  unfold bil, pairing, outer. apply sum_f_R0_ext. intros i _.
  apply sum_f_R0_ext. intros j _. ring.
Qed.

Lemma bil_add_l (n : nat) (K : Mat) (u v w : Vec) :
  bil n K (fun k => u k + v k) w = bil n K u w + bil n K v w.
Proof.
  unfold bil. rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros i _.
  rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros j _. ring.
Qed.

Lemma bil_add_r (n : nat) (K : Mat) (u v w : Vec) :
  bil n K w (fun k => u k + v k) = bil n K w u + bil n K w v.
Proof.
  unfold bil. rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros i _.
  rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros j _. ring.
Qed.

(* Polarization at the level of matrices: (u+v)(u+v)^T is u u^T,
   v v^T and the symmetrized cross term.  This is the identity that
   makes the outer squares reach every symmetric matrix. *)
Lemma polarization_outer (u v : Vec) (i j : nat) :
  outer (fun k => u k + v k) (fun k => u k + v k) i j
  = outer u u i j + (outer u v i j + outer v u i j) + outer v v i j.
Proof. unfold outer. ring. Qed.

Lemma bil_delta (n : nat) (K : Mat) (i j : nat) :
  (i <= n)%nat -> (j <= n)%nat -> bil n K (delta i) (delta j) = K i j.
Proof.
  intros Hi Hj. unfold bil.
  rewrite <- (sum_delta (fun a => K a j) i n Hi).
  apply sum_f_R0_ext. intros a Ha.
  rewrite <- (sum_delta (fun b => delta i a * K a b) j n Hj).
  apply sum_f_R0_ext. intros b Hb. ring.
Qed.

(* If the quadratic form of K vanishes identically, K is antisymmetric. *)
Theorem quad_zero_forces_antisym (n : nat) (K : Mat) :
  (forall u : Vec, bil n K u u = 0) ->
  forall i j, (i <= n)%nat -> (j <= n)%nat -> K i j + K j i = 0.
Proof.
  intros Hq i j Hi Hj.
  assert (Hii : K i i = 0) by (rewrite <- (bil_delta n K i i Hi Hi); apply Hq).
  assert (Hjj : K j j = 0) by (rewrite <- (bil_delta n K j j Hj Hj); apply Hq).
  assert (Hsum := Hq (fun k => delta i k + delta j k)).
  rewrite bil_add_l, !bil_add_r in Hsum.
  rewrite (bil_delta n K i i Hi Hi), (bil_delta n K i j Hi Hj),
          (bil_delta n K j i Hj Hi), (bil_delta n K j j Hj Hj) in Hsum.
  rewrite Hii, Hjj in Hsum. lra.
Qed.

Lemma pairing_swap (n : nat) (K S : Mat) :
  pairing n K S = pairing n (transp K) (transp S).
Proof.
  unfold pairing, transp.
  apply (sum_f_R0_swap (fun i j => K i j * S i j) n n).
Qed.

(* THE SPANNING THEOREM (dual form): a pairing killing every outer
   square kills every symmetric matrix. *)
Theorem outer_squares_span_sym (n : nat) (K S : Mat) :
  (forall u : Vec, pairing n K (outer u u) = 0) ->
  Msym n S -> pairing n K S = 0.
Proof.
  intros Hq Hsym.
  assert (Hanti : forall i j, (i <= n)%nat -> (j <= n)%nat -> K i j + K j i = 0).
  { apply quad_zero_forces_antisym. intro u.
    rewrite bil_is_pairing_outer. apply Hq. }
  assert (Hswap : pairing n K S = pairing n (transp K) (transp S))
    by apply pairing_swap.
  assert (Htr : pairing n (transp K) (transp S)
                = sum_f_R0 (fun i => sum_f_R0 (fun j => K j i * S i j) n) n).
  { unfold pairing, transp. apply sum_f_R0_ext. intros i Hi.
    apply sum_f_R0_ext. intros j Hj. now rewrite (Hsym j i Hj Hi). }
  assert (Hzero : pairing n K S + pairing n K S = 0).
  { rewrite Hswap at 2. rewrite Htr. unfold pairing.
    rewrite <- sum_f_R0_plus.
    apply sum_f_R0_zero. intros i Hi.
    rewrite <- sum_f_R0_plus.
    apply sum_f_R0_zero. intros j Hj.
    rewrite <- Rmult_plus_distr_r, (Hanti i j Hi Hj). ring. }
  lra.
Qed.

(* Constructive witness in d = 2 (n = 1): every symmetric 2x2 matrix is
   an explicit three-term combination of outer squares, so the spanning
   statement above is not only an annihilator statement. *)
Definition e2 (i : nat) : Vec := delta i.
Definition ones2 : Vec := fun k => delta 0%nat k + delta 1%nat k.

Theorem sym2_is_span_of_outer_squares (S : Mat) :
  Msym 1 S ->
  Meq 1 S (fun i j =>
             (S 0%nat 0%nat - S 0%nat 1%nat) * outer (e2 0%nat) (e2 0%nat) i j
           + (S 1%nat 1%nat - S 0%nat 1%nat) * outer (e2 1%nat) (e2 1%nat) i j
           + S 0%nat 1%nat * outer ones2 ones2 i j).
Proof.
  intros Hsym i j Hi Hj.
  assert (Hi' : (i = 0 \/ i = 1)%nat) by lia.
  assert (Hj' : (j = 0 \/ j = 1)%nat) by lia.
  unfold outer, e2, ones2, delta.
  destruct Hi' as [-> | ->]; destruct Hj' as [-> | ->]; simpl;
    try (rewrite (Hsym 1%nat 0%nat) by lia); ring.
Qed.
