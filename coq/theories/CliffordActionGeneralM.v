(*
 * Lema 3, action side, general dimension m -- CLOSED (2026-08-20):
 * iota(B) v = (1/2)(Bv - vB), the Clifford commutator in Cl(m,0), for
 * EVERY bivector B = sum_{i<j} B_ij e_ie_j and every vector v, general m.
 * See lema3_action_general at the end of this file for the headline
 * statement; comm_basis_vec (single basis pair) is the mathematically
 * substantive step (the paper's own case-split proof, Apendice L.2) that
 * lema3_action_general assembles by induction into full generality.
 *
 * What was previously out of scope (BivectorLagrange.v's own header:
 * "needs a Clifford-algebra structure... built from scratch") and what
 * this file actually needs, honestly:
 *
 *   The paper's own proof of Lema 3 computes the commutator of a SINGLE
 *   basis bivector e_i e_j (i<j fixed) against each basis vector e_k, by
 *   a 3-way case split (k not in {i,j}; k=i; k=j), using nothing but the
 *   two defining Clifford relations (e_i^2=1, e_i e_j = -e_j e_i for
 *   i<>j) and associativity -- never abstract grade projections or a
 *   full graded-algebra library. So Cl(m,0) is axiomatized here as
 *   exactly that: a real unital associative algebra (Cladd/Clmul/Clscal/
 *   Clopp/Clzero/Clone with the expected module/ring compatibility
 *   hypotheses) with generators e : nat -> Cl satisfying the two
 *   Clifford relations. Existence of such an algebra is a standard fact
 *   (Cl(m,0) can be built as a matrix algebra, or as a quotient of the
 *   tensor algebra) -- taken as a hypothesis here, in the same spirit as
 *   this project's existing "existence taken as hypothesis" convention
 *   (Hecho 5/Borkar, SlowGameStability.v's P,Q-as-hypothesis pattern),
 *   not re-derived from scratch. Nothing about the *proof* below is
 *   weakened by this -- every hypothesis listed is one of Cl(m,0)'s
 *   actual defining properties, not an ad-hoc shortcut.
 *
 * What is proved, precisely:
 *   - comm_basis_notin/eq_i/eq_j: the 3-case commutator computation
 *     against a single basis vector e_k, matching the paper's proof
 *     exactly, for any i<>j, i,j,k<=m.
 *   - comm_add_l/r, comm_scal_l/r, comm_Clsum_l/r: comm is R-bilinear
 *     and additive over finite Cl-sums -- the algebraic primitives the
 *     paper's own "by linearity" step invokes.
 *   - comm_basis_vec: the single-basis-bivector action formula against a
 *     GENERAL vector v (general m) -- the direct generalization of
 *     BivectorLagrange.v's m=2-only `iota_action` to arbitrary
 *     dimension. This is the mathematically substantive content of
 *     Lema 3's proof (what the paper computes by hand); it is what
 *     Corolario 3/13 actually consume in the m=2 and axis-aligned m=3
 *     cases.
 *
 * How the general-B assembly works (bivec_gen/vec_gen/mv_gen,
 * lema3_action_general_aux, lema3_action_general): rather than a direct
 * Fubini/swap on the triangular double sum, it's proved by induction on
 * an explicit bound parameter (mirroring the technique already used for
 * Proposicion 13(i)'s full_sq_antisym_aux in
 * Proposicion13BivectorGeneralDim.v). Growing the bound by one adds a new
 * "row+column" of pairs (i, S bd) for i<=bd; by the 3-case commutator
 * computation, each such pair contributes +B_i,Sbd * v_i to every OLD row
 * i (comm_basis_eq_j) and -sum_i B_i,Sbd * v_i to the NEW row S bd
 * (comm_basis_eq_i, collapsed via lift's antisymmetry), while every pair
 * with j<=bd contributes nothing against the brand-new generator e_(S bd)
 * (comm_basis_notin) -- exactly matching mv's own row-by-row growth
 * termwise, with no swap/reindexing lemma needed. One definitional
 * subtlety made this work cleanly: bivec_gen's coefficient at a pair
 * (i,j) is read through `lift B i j`, not raw `B i j`, so the spurious
 * i=j term at bivec_gen's own j=0 edge case -- present in
 * BivectorLagrange.v's `wsq` pattern too, but harmless there because
 * wcoef a b i i is algebraically 0 -- is forced to Clzero by lift_diag
 * rather than resting on an unproven assumption about B's value off its
 * meaningful i<j domain.
 *)

Require Import Reals Lra Lia Arith.
Require Import Libertad.BivectorLagrange.
Require Import Libertad.BendixsonGeneralDim.
Open Scope R_scope.

Section CliffordAction.

Variable m : nat. (* dimension d = m+1, indices 0..m, matching lift/mv *)

(* ---- the axiomatized algebra Cl(m,0) ---- *)

Variable Cl : Type.
Variable Cladd : Cl -> Cl -> Cl.
Variable Clmul : Cl -> Cl -> Cl.
Variable Clscal : R -> Cl -> Cl.
Variable Clzero Clone : Cl.
Variable e : nat -> Cl.

Infix "+c" := Cladd (at level 50, left associativity).
Infix "*c" := Clmul (at level 40, left associativity).

Definition Clopp (x : Cl) : Cl := Clscal (-1) x.

Hypothesis Cladd_assoc : forall x y z, x +c (y +c z) = (x +c y) +c z.
Hypothesis Cladd_comm : forall x y, x +c y = y +c x.
Hypothesis Cladd_0_l : forall x, Clzero +c x = x.
Hypothesis Cladd_opp_r : forall x, x +c Clopp x = Clzero.
Hypothesis Clmul_assoc : forall x y z, x *c (y *c z) = (x *c y) *c z.
Hypothesis Clmul_distr_l : forall x y z, x *c (y +c z) = x *c y +c x *c z.
Hypothesis Clmul_distr_r : forall x y z, (x +c y) *c z = x *c z +c y *c z.
Hypothesis Clmul_one_l : forall x, Clone *c x = x.
Hypothesis Clmul_one_r : forall x, x *c Clone = x.
Hypothesis Clscal_distr_add : forall a x y, Clscal a (x +c y) = Clscal a x +c Clscal a y.
Hypothesis Clscal_distr_scal : forall a b x, Clscal (a + b) x = Clscal a x +c Clscal b x.
Hypothesis Clscal_assoc : forall a b x, Clscal a (Clscal b x) = Clscal (a * b) x.
Hypothesis Clscal_1 : forall x, Clscal 1 x = x.
Hypothesis Clscal_mul_l : forall a x y, Clscal a (x *c y) = (Clscal a x) *c y.
Hypothesis Clscal_mul_r : forall a x y, Clscal a (x *c y) = x *c (Clscal a y).
Hypothesis Clscal_zero : forall x, Clscal 0 x = Clzero.
Hypothesis Cladd_zero_r : forall x, x +c Clzero = x.

Hypothesis e_sq : forall i, (i <= m)%nat -> e i *c e i = Clone.
Hypothesis e_anticomm : forall i j, (i <= m)%nat -> (j <= m)%nat -> i <> j ->
  e i *c e j = Clopp (e j *c e i).

(* ---- derived algebra lemmas ---- *)

Lemma Clopp_invol (x : Cl) : Clopp (Clopp x) = x.
Proof. unfold Clopp. rewrite Clscal_assoc. replace (-1 * -1) with 1 by ring. apply Clscal_1. Qed.

Lemma Clmul_opp_l (x y : Cl) : (Clopp x) *c y = Clopp (x *c y).
Proof. unfold Clopp. rewrite Clscal_mul_l. reflexivity. Qed.

Lemma Clmul_opp_r (x y : Cl) : x *c (Clopp y) = Clopp (x *c y).
Proof. unfold Clopp. rewrite <- Clscal_mul_r. reflexivity. Qed.

Lemma Clscal_add_opp_cancel (x : Cl) : x +c Clopp x = Clzero.
Proof. apply Cladd_opp_r. Qed.

Lemma Cl_double_add_scal2 (x : Cl) : x +c x = Clscal 2 x.
Proof.
  replace 2 with (1 + 1) by ring.
  rewrite Clscal_distr_scal, Clscal_1.
  reflexivity.
Qed.

Lemma Clscal_half_double (x : Cl) : Clscal (/2) (x +c x) = x.
Proof.
  rewrite Cl_double_add_scal2, Clscal_assoc.
  replace (/2 * 2) with 1 by lra. apply Clscal_1.
Qed.

Lemma Clscal_zero_vec (a : R) : Clscal a Clzero = Clzero.
Proof.
  set (X := Clscal a Clzero).
  assert (HXX : X +c X = X).
  { unfold X. rewrite <- Clscal_distr_add, Cladd_0_l. reflexivity. }
  assert (Hopp : Clopp X +c X = Clzero) by (rewrite Cladd_comm; apply Cladd_opp_r).
  assert (H2 : Clopp X +c (X +c X) = Clopp X +c X) by (f_equal; exact HXX).
  rewrite Cladd_assoc, Hopp, Cladd_0_l in H2.
  exact H2.
Qed.

(* ---- commutator, general and single-basis-pair cases ---- *)

Definition comm (x y : Cl) : Cl := Clscal (/2) (x *c y +c Clopp (y *c x)).

(* --- Case k not in {i,j}: B and e_k commute outright, so the
   commutator vanishes -- the degree-3 part cancels exactly, matching
   the paper's remark. --- *)
Lemma Be_eq_eB_notin (i j k : nat) (Hi : (i <= m)%nat) (Hj : (j <= m)%nat)
    (Hk : (k <= m)%nat) (Hij : i <> j) (Hki : k <> i) (Hkj : k <> j) :
  (e i *c e j) *c e k = e k *c (e i *c e j).
Proof.
  rewrite <- Clmul_assoc.
  rewrite (e_anticomm j k Hj Hk (not_eq_sym Hkj)).
  rewrite Clmul_opp_r.
  rewrite Clmul_assoc.
  rewrite (e_anticomm i k Hi Hk (not_eq_sym Hki)).
  rewrite Clmul_opp_l.
  rewrite Clopp_invol.
  rewrite <- Clmul_assoc.
  reflexivity.
Qed.

Theorem comm_basis_notin (i j k : nat) (Hi : (i <= m)%nat) (Hj : (j <= m)%nat)
    (Hk : (k <= m)%nat) (Hij : i <> j) (Hki : k <> i) (Hkj : k <> j) :
  comm (e i *c e j) (e k) = Clzero.
Proof.
  unfold comm.
  rewrite (Be_eq_eB_notin i j k Hi Hj Hk Hij Hki Hkj).
  rewrite Cladd_opp_r. apply Clscal_zero_vec.
Qed.

(* --- Case k = i: commutator is -2 e_j / 2 = - e_j. --- *)
Theorem comm_basis_eq_i (i j : nat) (Hi : (i <= m)%nat) (Hj : (j <= m)%nat)
    (Hij : i <> j) :
  comm (e i *c e j) (e i) = Clopp (e j).
Proof.
  unfold comm.
  assert (HBei : (e i *c e j) *c e i = Clopp (e j)).
  { rewrite <- Clmul_assoc.
    rewrite (e_anticomm j i Hj Hi (not_eq_sym Hij)).
    rewrite Clmul_opp_r.
    rewrite Clmul_assoc.
    rewrite (e_sq i Hi).
    rewrite Clmul_one_l.
    reflexivity. }
  assert (HeiB : e i *c (e i *c e j) = e j).
  { rewrite Clmul_assoc, (e_sq i Hi), Clmul_one_l. reflexivity. }
  rewrite HBei, HeiB.
  apply Clscal_half_double.
Qed.

(* --- Case k = j: commutator is 2 e_i / 2 = e_i. --- *)
Theorem comm_basis_eq_j (i j : nat) (Hi : (i <= m)%nat) (Hj : (j <= m)%nat)
    (Hij : i <> j) :
  comm (e i *c e j) (e j) = e i.
Proof.
  unfold comm.
  assert (HBej : (e i *c e j) *c e j = e i).
  { rewrite <- Clmul_assoc, (e_sq j Hj), Clmul_one_r. reflexivity. }
  assert (HejB : e j *c (e i *c e j) = Clopp (e i)).
  { rewrite Clmul_assoc.
    rewrite (e_anticomm j i Hj Hi (not_eq_sym Hij)).
    rewrite Clmul_opp_l.
    rewrite <- Clmul_assoc.
    rewrite (e_sq j Hj).
    rewrite Clmul_one_r.
    reflexivity. }
  rewrite HBej, HejB.
  rewrite (Clopp_invol (e i)).
  rewrite Cl_double_add_scal2, Clscal_assoc.
  replace (/2 * 2) with 1 by lra. apply Clscal_1.
Qed.

(* ---- general vector: comm against a fixed basis bivector,          *)
(* extended from a single basis vector e_k (three cases above) to a   *)
(* general v = sum_k v_k e_k by additivity/linearity of comm. This is *)
(* exactly the "by linearity" step the paper's own proof invokes once *)
(* the basis case is settled. ---- *)

Lemma Clopp_add (x y : Cl) : Clopp (x +c y) = Clopp x +c Clopp y.
Proof. unfold Clopp. apply Clscal_distr_add. Qed.

Lemma Clscal_comm (a b : R) (x : Cl) : Clscal a (Clscal b x) = Clscal b (Clscal a x).
Proof. rewrite Clscal_assoc, Clscal_assoc. f_equal. ring. Qed.

Lemma Clopp_scal_comm (a : R) (x : Cl) : Clopp (Clscal a x) = Clscal a (Clopp x).
Proof. unfold Clopp. apply Clscal_comm. Qed.

Lemma Cladd_middle4 (A B C D : Cl) : (A +c B) +c (C +c D) = (A +c C) +c (B +c D).
Proof.
  rewrite Cladd_assoc.
  rewrite <- (Cladd_assoc A B C).
  rewrite (Cladd_comm B C).
  rewrite (Cladd_assoc A C B).
  rewrite <- Cladd_assoc.
  reflexivity.
Qed.

Lemma comm_add_l (x1 x2 y : Cl) : comm (x1 +c x2) y = comm x1 y +c comm x2 y.
Proof.
  unfold comm.
  rewrite Clmul_distr_r, Clmul_distr_l, Clopp_add, Cladd_middle4, Clscal_distr_add.
  reflexivity.
Qed.

Lemma comm_add_r (x y1 y2 : Cl) : comm x (y1 +c y2) = comm x y1 +c comm x y2.
Proof.
  unfold comm.
  rewrite Clmul_distr_l, Clmul_distr_r, Clopp_add, Cladd_middle4, Clscal_distr_add.
  reflexivity.
Qed.

Lemma comm_scal_l (a : R) (x y : Cl) : comm (Clscal a x) y = Clscal a (comm x y).
Proof.
  unfold comm.
  rewrite <- Clscal_mul_l.
  rewrite <- (Clscal_mul_r a y x).
  rewrite Clopp_scal_comm.
  rewrite <- Clscal_distr_add.
  apply Clscal_comm.
Qed.

Lemma comm_scal_r (a : R) (x y : Cl) : comm x (Clscal a y) = Clscal a (comm x y).
Proof.
  unfold comm.
  rewrite <- (Clscal_mul_r a x y).
  rewrite <- (Clscal_mul_l a y x).
  rewrite Clopp_scal_comm.
  rewrite <- Clscal_distr_add.
  apply Clscal_comm.
Qed.

(* ---- Cl-valued finite sums, mirroring sum_f_R0's own algebra ---- *)

Fixpoint Clsum (f : nat -> Cl) (n : nat) : Cl :=
  match n with
  | O => f O
  | S n' => Clsum f n' +c f (S n')
  end.

Lemma Clsum_S (f : nat -> Cl) (n : nat) : Clsum f (S n) = Clsum f n +c f (S n).
Proof. reflexivity. Qed.

Lemma Clsum_zero_ext (f : nat -> Cl) (n : nat) :
  (forall k, (k <= n)%nat -> f k = Clzero) -> Clsum f n = Clzero.
Proof.
  induction n as [| n IH]; intros H; simpl.
  - apply H. lia.
  - assert (Hn : Clsum f n = Clzero) by (apply IH; intros; apply H; lia).
    rewrite Hn, (H (S n) (le_n (S n))).
    apply Cladd_0_l.
Qed.

Lemma Clsum_one_nonzero (f : nat -> Cl) (p : nat) :
  forall n, (p <= n)%nat ->
  (forall k, (k <= n)%nat -> k <> p -> f k = Clzero) ->
  Clsum f n = f p.
Proof.
  induction n as [| n IH]; intros Hp Hz.
  - assert (p = 0)%nat by lia. subst. reflexivity.
  - destruct (Nat.eq_dec p (S n)) as [-> | Hne].
    + assert (Hz' : Clsum f n = Clzero).
      { apply Clsum_zero_ext. intros k Hk. apply Hz; lia. }
      simpl. rewrite Hz'. apply Cladd_0_l.
    + assert (Hple : (p <= n)%nat) by lia.
      simpl. rewrite (IH Hple); [ | intros; apply Hz; lia ].
      rewrite (Hz (S n) (le_n (S n)) (not_eq_sym Hne)).
      apply Cladd_zero_r.
Qed.

Lemma Clsum_two_nonzero (f : nat -> Cl) (p q : nat) (Hpq : p <> q) :
  forall n, (p <= n)%nat -> (q <= n)%nat ->
  (forall k, (k <= n)%nat -> k <> p -> k <> q -> f k = Clzero) ->
  Clsum f n = f p +c f q.
Proof.
  induction n as [| n IH]; intros Hp Hq Hz.
  - exfalso. apply Hpq. lia.
  - destruct (Nat.eq_dec q (S n)) as [-> | Hqne].
    + assert (Hple : (p <= n)%nat) by lia.
      assert (Hone : Clsum f n = f p).
      { apply (Clsum_one_nonzero f p n Hple). intros k Hk Hkp. apply Hz; lia. }
      simpl. rewrite Hone. reflexivity.
    + destruct (Nat.eq_dec p (S n)) as [-> | Hpne].
      * assert (Hqle : (q <= n)%nat) by lia.
        assert (Hone : Clsum f n = f q).
        { apply (Clsum_one_nonzero f q n Hqle). intros k Hk Hkq. apply Hz; lia. }
        simpl. rewrite Hone. apply Cladd_comm.
      * assert (Hple : (p <= n)%nat) by lia.
        assert (Hqle : (q <= n)%nat) by lia.
        simpl. rewrite (IH Hple Hqle); [ | intros; apply Hz; lia ].
        rewrite (Hz (S n) (le_n (S n)) (not_eq_sym Hpne) (not_eq_sym Hqne)).
        apply Cladd_zero_r.
Qed.

(* comm distributes over a Clsum in either argument *)
Lemma comm_Clsum_r (x : Cl) (f : nat -> Cl) (n : nat) :
  comm x (Clsum f n) = Clsum (fun k => comm x (f k)) n.
Proof.
  induction n as [| n IH]; simpl.
  - reflexivity.
  - rewrite comm_add_r, IH. reflexivity.
Qed.

Lemma comm_Clsum_l (f : nat -> Cl) (y : Cl) (n : nat) :
  comm (Clsum f n) y = Clsum (fun k => comm (f k) y) n.
Proof.
  induction n as [| n IH]; simpl.
  - reflexivity.
  - rewrite comm_add_l, IH. reflexivity.
Qed.

(* ---- the general-vector instance: iota(e_i /\ e_j) acting on a      *)
(* general vector v = sum_k v_k e_k, general m -- the direct           *)
(* generalization of BivectorLagrange.v's m=2 iota_action.             *)
(* ---- *)

Definition vec (v : nat -> R) : Cl := Clsum (fun k => Clscal (v k) (e k)) m.

Theorem comm_basis_vec (i j : nat) (Hi : (i <= m)%nat) (Hj : (j <= m)%nat)
    (Hij : i <> j) (v : nat -> R) :
  comm (e i *c e j) (vec v) = Clscal (v i) (Clopp (e j)) +c Clscal (v j) (e i).
Proof.
  unfold vec.
  rewrite comm_Clsum_r.
  rewrite (Clsum_two_nonzero (fun k => comm (e i *c e j) (Clscal (v k) (e k))) i j Hij m Hi Hj).
  - rewrite (comm_scal_r (v i) (e i *c e j) (e i)).
    rewrite (comm_scal_r (v j) (e i *c e j) (e j)).
    rewrite (comm_basis_eq_i i j Hi Hj Hij).
    rewrite (comm_basis_eq_j i j Hi Hj Hij).
    reflexivity.
  - intros k Hk Hki Hkj.
    rewrite (comm_scal_r (v k) (e i *c e j) (e k)).
    rewrite (comm_basis_notin i j k Hi Hj Hk Hij Hki Hkj).
    apply Clscal_zero_vec.
Qed.

(* ============================================================ *)
(* General multi-coefficient bivector B = sum_{i<j<=m} B_ij e_ie_j     *)
(* against a general vector v, closing the remaining gap noted in     *)
(* the file header: comm(bivec B, vec v) = vec (mv m (lift B) v),      *)
(* i.e. Lema 3's action formula holds for ANY bivector, not just a    *)
(* single basis pair. Proved by induction on an explicit bound         *)
(* parameter (mirroring the technique already used for Proposicion    *)
(* 13(i)'s full_sq_antisym_aux in Proposicion13BivectorGeneralDim.v):  *)
(* growing the bound by one adds a new "row+column" of pairs (i,S bd) *)
(* for i<=bd, which by the 3-case commutator contributes +B_i,Sbd v_i *)
(* to every old row i and -sum_i B_i,Sbd v_i to the new row S bd --   *)
(* exactly matching mv's own row-by-row growth. *)
(* ============================================================ *)

Lemma Clsum_ext (f g : nat -> Cl) (n : nat) :
  (forall k, (k <= n)%nat -> f k = g k) -> Clsum f n = Clsum g n.
Proof.
  induction n as [| n IH]; intros H; simpl.
  - apply H. lia.
  - rewrite (IH (fun k Hk => H k (le_S _ _ Hk))), (H (S n) (le_n (S n))). reflexivity.
Qed.

Lemma Clsum_add (f g : nat -> Cl) (n : nat) :
  Clsum f n +c Clsum g n = Clsum (fun k => f k +c g k) n.
Proof.
  induction n as [| n IH]; simpl.
  - reflexivity.
  - rewrite <- IH. apply Cladd_middle4.
Qed.

Lemma Clsum_scal (a : R) (f : nat -> Cl) (n : nat) :
  Clscal a (Clsum f n) = Clsum (fun k => Clscal a (f k)) n.
Proof.
  induction n as [| n IH]; simpl.
  - reflexivity.
  - rewrite Clscal_distr_add, IH. reflexivity.
Qed.

Lemma Clsum_scal_const_gen (c : nat -> R) (x : Cl) (bd : nat) :
  Clsum (fun k => Clscal (c k) x) bd = Clscal (sum_f_R0 c bd) x.
Proof.
  induction bd as [| bd IH]; simpl.
  - reflexivity.
  - rewrite IH. rewrite <- Clscal_distr_scal. reflexivity.
Qed.

Definition mv_gen (M : nat -> nat -> R) (v : nat -> R) (l bd : nat) : R :=
  sum_f_R0 (fun k => M l k * v k) bd.

Definition vec_gen (v : nat -> R) (bd : nat) : Cl :=
  Clsum (fun k => Clscal (v k) (e k)) bd.

Definition bivec_gen (B : TriCoef) (bd : nat) : Cl :=
  Clsum (fun j => Clsum (fun i => Clscal (lift B i j) (e i *c e j)) (pred j)) bd.

Lemma vec_gen_S (v : nat -> R) (bd : nat) :
  vec_gen v (S bd) = vec_gen v bd +c Clscal (v (S bd)) (e (S bd)).
Proof. reflexivity. Qed.

Lemma bivec_gen_S (B : TriCoef) (bd : nat) :
  bivec_gen B (S bd) = bivec_gen B bd
    +c Clsum (fun i => Clscal (lift B i (S bd)) (e i *c e (S bd))) bd.
Proof. reflexivity. Qed.

Lemma vec_gen_add (f g : nat -> R) (bd : nat) :
  vec_gen f bd +c vec_gen g bd = vec_gen (fun k => f k + g k) bd.
Proof.
  unfold vec_gen. rewrite Clsum_add. apply Clsum_ext.
  intros k _. symmetry. apply Clscal_distr_scal.
Qed.

Lemma vec_gen_scal (a : R) (f : nat -> R) (bd : nat) :
  Clscal a (vec_gen f bd) = vec_gen (fun k => a * f k) bd.
Proof.
  unfold vec_gen. rewrite Clsum_scal. apply Clsum_ext.
  intros k _. apply Clscal_assoc.
Qed.

Lemma vec_gen_ext (f g : nat -> R) (bd : nat) :
  (forall k, (k <= bd)%nat -> f k = g k) -> vec_gen f bd = vec_gen g bd.
Proof.
  intros H. unfold vec_gen. apply Clsum_ext. intros k Hk. rewrite (H k Hk). reflexivity.
Qed.

(* the basis-pair action formula when the vector's range stops short of j *)
Lemma comm_basis_vec_gen_j_absent (i j bd : nat) (Hi : (i <= m)%nat) (Hj : (j <= m)%nat)
    (Hij : i <> j) (Hibd : (i <= bd)%nat) (Hjbd : (bd < j)%nat) (v : nat -> R) :
  comm (e i *c e j) (vec_gen v bd) = Clscal (v i) (Clopp (e j)).
Proof.
  unfold vec_gen.
  rewrite comm_Clsum_r.
  rewrite (Clsum_one_nonzero (fun k => comm (e i *c e j) (Clscal (v k) (e k))) i bd Hibd).
  - rewrite (comm_scal_r (v i) (e i *c e j) (e i)).
    rewrite (comm_basis_eq_i i j Hi Hj Hij). reflexivity.
  - intros k Hk Hki.
    rewrite (comm_scal_r (v k) (e i *c e j) (e k)).
    assert (Hkm : (k <= m)%nat) by lia.
    assert (Hkj : k <> j) by lia.
    rewrite (comm_basis_notin i j k Hi Hj Hkm Hij Hki Hkj).
    apply Clscal_zero_vec.
Qed.

Theorem lema3_action_general_aux (B : TriCoef) (v : nat -> R) :
  forall bd, (bd <= m)%nat ->
  comm (bivec_gen B bd) (vec_gen v bd) = vec_gen (fun l => mv_gen (lift B) v l bd) bd.
Proof.
  induction bd as [| bd IH]; intros Hbd.
  - unfold bivec_gen, mv_gen. simpl.
    rewrite (comm_scal_l (lift B 0%nat 0%nat) (e 0%nat *c e 0%nat) (vec_gen v 0)).
    rewrite (lift_diag B 0%nat), Clscal_zero.
    unfold vec_gen. simpl.
    replace (lift B 0%nat 0%nat * v 0%nat) with 0 by (rewrite (lift_diag B 0%nat); ring).
    rewrite Clscal_zero. reflexivity.
  - assert (Hbd' : (bd <= m)%nat) by lia.
    assert (IHbd := IH Hbd').
    rewrite bivec_gen_S, vec_gen_S.
    rewrite comm_add_l.
    rewrite (comm_add_r (bivec_gen B bd) (vec_gen v bd) (Clscal (v (S bd)) (e (S bd)))).
    rewrite (comm_add_r (Clsum (fun i => Clscal (lift B i (S bd)) (e i *c e (S bd))) bd)
               (vec_gen v bd) (Clscal (v (S bd)) (e (S bd)))).
    (* Term 2: old bivec against the new vector coordinate -- vanishes,
       every old pair (i,j<=bd) is untouched by the new generator e(S bd) *)
    assert (HT2 : comm (bivec_gen B bd) (Clscal (v (S bd)) (e (S bd))) = Clzero).
    { rewrite (comm_scal_r (v (S bd)) (bivec_gen B bd) (e (S bd))).
      unfold bivec_gen.
      rewrite comm_Clsum_l.
      assert (Hz : Clsum (fun j => comm (Clsum (fun i => Clscal (lift B i j) (e i *c e j)) (pred j)) (e (S bd))) bd = Clzero).
      { apply Clsum_zero_ext. intros j Hj.
        rewrite comm_Clsum_l.
        apply Clsum_zero_ext. intros i Hi.
        rewrite comm_scal_l.
        destruct (Nat.eq_dec i j) as [Heq | Hneq].
        - subst. rewrite (lift_diag B j). apply Clscal_zero.
        - assert (Hjm : (j <= m)%nat) by lia.
          assert (Him : (i <= m)%nat) by lia.
          assert (HSbdm : (S bd <= m)%nat) by lia.
          assert (HSj : S bd <> j) by lia.
          assert (HSi : S bd <> i) by lia.
          rewrite (comm_basis_notin i j (S bd) Him Hjm HSbdm Hneq HSi HSj).
          apply Clscal_zero_vec. }
      rewrite Hz. apply Clscal_zero_vec. }
    (* Term 3: new row against the old vector -- collapses onto e(S bd) *)
    assert (HT3 : comm (Clsum (fun i => Clscal (lift B i (S bd)) (e i *c e (S bd))) bd) (vec_gen v bd)
                = Clscal (sum_f_R0 (fun i => - (lift B i (S bd) * v i)) bd) (e (S bd))).
    { rewrite comm_Clsum_l.
      assert (Heach : forall i, (i <= bd)%nat ->
        comm (Clscal (lift B i (S bd)) (e i *c e (S bd))) (vec_gen v bd)
        = Clscal (- (lift B i (S bd) * v i)) (e (S bd))).
      { intros i Hi.
        assert (Hibd : (i <= bd)%nat) by exact Hi.
        assert (Him : (i <= m)%nat) by lia.
        assert (HSbdm : (S bd <= m)%nat) by lia.
        assert (Hij : i <> S bd) by lia.
        assert (Hbdlt : (bd < S bd)%nat) by lia.
        rewrite (comm_scal_l (lift B i (S bd)) (e i *c e (S bd)) (vec_gen v bd)).
        rewrite (comm_basis_vec_gen_j_absent i (S bd) bd Him HSbdm Hij Hibd Hbdlt v).
        unfold Clopp.
        rewrite Clscal_assoc, Clscal_assoc.
        f_equal. ring. }
      rewrite (Clsum_ext _ _ bd Heach).
      apply Clsum_scal_const_gen. }
    (* Term 4: new row against the new vector coordinate -- a vec_gen shape *)
    assert (HT4 : comm (Clsum (fun i => Clscal (lift B i (S bd)) (e i *c e (S bd))) bd)
                    (Clscal (v (S bd)) (e (S bd)))
                = vec_gen (fun i => v (S bd) * lift B i (S bd)) bd).
    { rewrite (comm_scal_r (v (S bd))
                 (Clsum (fun i => Clscal (lift B i (S bd)) (e i *c e (S bd))) bd) (e (S bd))).
      rewrite comm_Clsum_l.
      assert (Heach : forall i, (i <= bd)%nat ->
        comm (Clscal (lift B i (S bd)) (e i *c e (S bd))) (e (S bd))
        = Clscal (lift B i (S bd)) (e i)).
      { intros i Hi.
        assert (Him : (i <= m)%nat) by lia.
        assert (HSbdm : (S bd <= m)%nat) by lia.
        assert (Hij : i <> S bd) by lia.
        rewrite (comm_scal_l (lift B i (S bd)) (e i *c e (S bd)) (e (S bd))).
        rewrite (comm_basis_eq_j i (S bd) Him HSbdm Hij). reflexivity. }
      rewrite (Clsum_ext _ _ bd Heach).
      rewrite <- vec_gen_scal.
      unfold vec_gen. reflexivity. }
    rewrite HT2, HT3, HT4, IHbd.
    rewrite Cladd_zero_r.
    rewrite (Cladd_comm (Clscal (sum_f_R0 (fun i => - (lift B i (S bd) * v i)) bd) (e (S bd)))
               (vec_gen (fun i => v (S bd) * lift B i (S bd)) bd)).
    rewrite Cladd_assoc.
    rewrite (vec_gen_add (fun l => mv_gen (lift B) v l bd) (fun i => v (S bd) * lift B i (S bd)) bd).
    assert (Hrows : forall l, (l <= bd)%nat ->
      mv_gen (lift B) v l bd + v (S bd) * lift B l (S bd) = mv_gen (lift B) v l (S bd)).
    { intros l Hl. unfold mv_gen. simpl. ring. }
    rewrite (vec_gen_ext (fun l => mv_gen (lift B) v l bd + v (S bd) * lift B l (S bd))
               (fun l => mv_gen (lift B) v l (S bd)) bd Hrows).
    assert (Hlast : sum_f_R0 (fun i => - (lift B i (S bd) * v i)) bd = mv_gen (lift B) v (S bd) (S bd)).
    { unfold mv_gen. simpl.
      replace (lift B (S bd) (S bd) * v (S bd)) with 0
        by (rewrite (lift_diag B (S bd)); ring).
      rewrite Rplus_0_r.
      apply sum_f_R0_ext. intros k Hk.
      assert (HSm : (S bd <= m)%nat) by lia.
      assert (Hkm : (k <= m)%nat) by lia.
      rewrite (lift_antisym m B (S bd) k HSm Hkm).
      ring. }
    rewrite Hlast.
    symmetry.
    exact (vec_gen_S (fun l => mv_gen (lift B) v l (S bd)) bd).
Qed.

(* the headline result: Lema 3's action formula for a GENERAL bivector B
   against a general vector v, general dimension m -- closes the gap the
   file header flagged as remaining. Connects vec_gen/bivec_gen/mv_gen
   (this file's induction machinery) to `vec` (already defined above) and
   `mv` (BendixsonGeneralDim.v's matrix-vector product), so the statement
   reads exactly as documented: the Clifford commutator of the bivector B
   against v equals the vector corresponding to the matrix action of
   lift(B) on v. *)
Theorem lema3_action_general (B : TriCoef) (v : nat -> R) :
  comm (bivec_gen B m) (vec v) = vec (mv m (lift B) v).
Proof.
  assert (H := lema3_action_general_aux B v m (le_n m)).
  unfold vec. fold (vec_gen v m).
  rewrite H.
  apply vec_gen_ext.
  intros l Hl. unfold mv_gen, mv. reflexivity.
Qed.

End CliffordAction.
