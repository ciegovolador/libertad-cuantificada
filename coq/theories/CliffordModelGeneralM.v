(*
 * CliffordModelGeneralM.v -- a model of Cl(d,0) for every dimension d >= 1 (2026-11-06).
 *
 * CliffordActionGeneralM.v proves the action identity iota(B)v = (1/2)(Bv - vB) inside a
 * Section that postulates the algebra: a type Cl, its operations, generators e and nineteen
 * Hypotheses. Every result there was conditional on such an algebra existing, and
 * CliffordModelCl20.v exhibited one only for d = 2.
 *
 * Existence alone would not have been enough: a one-point type satisfies all nineteen
 * Hypotheses, and there the identity reads 0 = 0. What gives it content is that the generators,
 * and the products e_i e_j with i < j, are linearly independent. So this file proves three things.
 *
 * 1. The model. A_0 = R and A_(n+1) = 2x2 matrices over A_n, as nested records, so equality is
 *    structural and no functional extensionality is needed. The generators are
 *      f_0 = [[0, 1], [1, 0]],   f_(j+1) = [[e_j, 0], [0, -e_j]],
 *    where e_j are those of A_n. Every ring and module law is an induction on n
 *    (cm_add_assoc ... cm_mul_assoc), and so are f_i^2 = 1 and f_i f_j = -f_j f_i for i <> j
 *    (cm_gen_sq, cm_gen_anticomm). lema3_action_model instantiates lema3_action_general:
 *    the action identity holds with no hypothesis on the algebra, for every m.
 *
 * 2. The content. cm_coef reads the coefficient of e_i and cm_bcoef that of e_i e_j (i < j).
 *    Both are linear, and cm_coef_gen / cm_bcoef_pair give Kronecker deltas on the basis. Hence:
 *      - cm_vec_inj: the generators are independent;
 *      - lema3_commutator_coordinates: the coordinates of (1/2)(Bv - vB) are those of iota(B)v;
 *      - lema3_iota_iso: bivec B = bivec B' iff lift B = lift B', so iota := lift is well
 *        defined and injective on the bivectors of Cl(m+1,0); lema3_iota_onto gives
 *        surjectivity onto the antisymmetric matrices (lift_restore).
 *
 * 3. The geometric product. definicion11_geometric_product: for vectors u, w,
 *      u w = <u, w> 1 + sum_(i<j) (u_i w_j - u_j w_i) e_i e_j,
 *    by induction on the bound (the new generator e_s contributes the column
 *    (u_k w_s - u_s w_k) e_k e_s and the scalar u_s w_s), and definicion11_wedge_coef reads the
 *    wedge back from the bivector part, so the decomposition is unique.
 *
 * Index convention, as in CliffordActionGeneralM.v: the Section's m indexes e_0..e_m, so the
 * model at m is Cl(m+1,0). Names carry the prefix cm_ (the WASM checker flattens every import
 * into one namespace). Print Assumptions on the main theorems lists only the two axioms of the
 * stdlib's construction of R (sig_forall_dec, functional_extensionality_dep), no classic.
 *
 * 61 Qed, 0 Admitted.
 *)
Require Import Reals Lra Lia Arith Bool.
Require Import Libertad.BivectorLagrange.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.CliffordActionGeneralM.

Open Scope R_scope.

(* ---- the type: A_0 = R, A_(n+1) = 2x2 matrices over A_n ---- *)
Record cm_M2 (A : Type) : Type := cm_mk { cm11 : A; cm12 : A; cm21 : A; cm22 : A }.
Arguments cm_mk {A} _ _ _ _.
Arguments cm11 {A} _.
Arguments cm12 {A} _.
Arguments cm21 {A} _.
Arguments cm22 {A} _.

Fixpoint cm_T (n : nat) : Type :=
  match n with
  | O => R
  | S k => cm_M2 (cm_T k)
  end.

Fixpoint cm_add (n : nat) : cm_T n -> cm_T n -> cm_T n :=
  match n as n0 return cm_T n0 -> cm_T n0 -> cm_T n0 with
  | O => fun x y => Rplus x y
  | S k => fun x y =>
      cm_mk (cm_add k (cm11 x) (cm11 y)) (cm_add k (cm12 x) (cm12 y))
            (cm_add k (cm21 x) (cm21 y)) (cm_add k (cm22 x) (cm22 y))
  end.

Fixpoint cm_scal (n : nat) : R -> cm_T n -> cm_T n :=
  match n as n0 return R -> cm_T n0 -> cm_T n0 with
  | O => fun a x => Rmult a x
  | S k => fun a x =>
      cm_mk (cm_scal k a (cm11 x)) (cm_scal k a (cm12 x))
            (cm_scal k a (cm21 x)) (cm_scal k a (cm22 x))
  end.

Fixpoint cm_zero (n : nat) : cm_T n :=
  match n as n0 return cm_T n0 with
  | O => 0
  | S k => cm_mk (cm_zero k) (cm_zero k) (cm_zero k) (cm_zero k)
  end.

Fixpoint cm_one (n : nat) : cm_T n :=
  match n as n0 return cm_T n0 with
  | O => 1
  | S k => cm_mk (cm_one k) (cm_zero k) (cm_zero k) (cm_one k)
  end.

Fixpoint cm_mul (n : nat) : cm_T n -> cm_T n -> cm_T n :=
  match n as n0 return cm_T n0 -> cm_T n0 -> cm_T n0 with
  | O => fun x y => Rmult x y
  | S k => fun x y =>
      cm_mk (cm_add k (cm_mul k (cm11 x) (cm11 y)) (cm_mul k (cm12 x) (cm21 y)))
            (cm_add k (cm_mul k (cm11 x) (cm12 y)) (cm_mul k (cm12 x) (cm22 y)))
            (cm_add k (cm_mul k (cm21 x) (cm11 y)) (cm_mul k (cm22 x) (cm21 y)))
            (cm_add k (cm_mul k (cm21 x) (cm12 y)) (cm_mul k (cm22 x) (cm22 y)))
  end.

Definition cm_opp (n : nat) (x : cm_T n) : cm_T n := cm_scal n (-1) x.

Lemma cm_eta (n : nat) (x : cm_T (S n)) :
  x = cm_mk (cm11 x) (cm12 x) (cm21 x) (cm22 x).
Proof. destruct x; reflexivity. Qed.

(* ---- additive and scalar laws ---- *)
Lemma cm_add_assoc (n : nat) : forall x y z : cm_T n,
  cm_add n x (cm_add n y z) = cm_add n (cm_add n x y) z.
Proof. induction n; intros x y z; simpl; [ring | f_equal; apply IHn]. Qed.

Lemma cm_add_comm (n : nat) : forall x y : cm_T n, cm_add n x y = cm_add n y x.
Proof. induction n; intros x y; simpl; [ring | f_equal; apply IHn]. Qed.

Lemma cm_add_0_l (n : nat) : forall x : cm_T n, cm_add n (cm_zero n) x = x.
Proof.
  induction n; intros x; simpl; [ring |].
  rewrite (cm_eta n x) at 5. f_equal; apply IHn.
Qed.

Lemma cm_add_zero_r (n : nat) : forall x : cm_T n, cm_add n x (cm_zero n) = x.
Proof. intros x. rewrite cm_add_comm. apply cm_add_0_l. Qed.

Lemma cm_scal_distr_add (n : nat) : forall a (x y : cm_T n),
  cm_scal n a (cm_add n x y) = cm_add n (cm_scal n a x) (cm_scal n a y).
Proof. induction n; intros a x y; simpl; [ring | f_equal; apply IHn]. Qed.

Lemma cm_scal_distr_scal (n : nat) : forall a b (x : cm_T n),
  cm_scal n (a + b) x = cm_add n (cm_scal n a x) (cm_scal n b x).
Proof. induction n; intros a b x; simpl; [ring | f_equal; apply IHn]. Qed.

Lemma cm_scal_assoc (n : nat) : forall a b (x : cm_T n),
  cm_scal n a (cm_scal n b x) = cm_scal n (a * b) x.
Proof. induction n; intros a b x; simpl; [ring | f_equal; apply IHn]. Qed.

Lemma cm_scal_1 (n : nat) : forall x : cm_T n, cm_scal n 1 x = x.
Proof.
  induction n; intros x; simpl; [ring |].
  rewrite (cm_eta n x) at 5. f_equal; apply IHn.
Qed.

Lemma cm_scal_zero (n : nat) : forall x : cm_T n, cm_scal n 0 x = cm_zero n.
Proof. induction n; intros x; simpl; [ring | f_equal; apply IHn]. Qed.

Lemma cm_scal_zero_vec (n : nat) : forall a, cm_scal n a (cm_zero n) = cm_zero n.
Proof. induction n; intros a; simpl; [ring | f_equal; apply IHn]. Qed.

Lemma cm_add_opp_r (n : nat) : forall x : cm_T n, cm_add n x (cm_opp n x) = cm_zero n.
Proof. unfold cm_opp. induction n; intros x; simpl; [ring | f_equal; apply IHn]. Qed.

Lemma cm_add_middle4 (n : nat) (a b c d : cm_T n) :
  cm_add n (cm_add n a b) (cm_add n c d) = cm_add n (cm_add n a c) (cm_add n b d).
Proof.
  rewrite <- !cm_add_assoc. f_equal.
  rewrite !cm_add_assoc. f_equal. apply cm_add_comm.
Qed.

(* ---- multiplicative laws, each by induction on the level ---- *)
Lemma cm_mul_zero_l (n : nat) : forall x : cm_T n, cm_mul n (cm_zero n) x = cm_zero n.
Proof.
  induction n; intros x; simpl; [ring |].
  f_equal; rewrite !IHn; apply cm_add_0_l.
Qed.

Lemma cm_mul_zero_r (n : nat) : forall x : cm_T n, cm_mul n x (cm_zero n) = cm_zero n.
Proof.
  induction n; intros x; simpl; [ring |].
  f_equal; rewrite !IHn; apply cm_add_0_l.
Qed.

Lemma cm_mul_distr_l (n : nat) : forall x y z : cm_T n,
  cm_mul n x (cm_add n y z) = cm_add n (cm_mul n x y) (cm_mul n x z).
Proof.
  induction n; intros x y z; simpl; [ring |].
  f_equal; rewrite !IHn; apply cm_add_middle4.
Qed.

Lemma cm_mul_distr_r (n : nat) : forall x y z : cm_T n,
  cm_mul n (cm_add n x y) z = cm_add n (cm_mul n x z) (cm_mul n y z).
Proof.
  induction n; intros x y z; simpl; [ring |].
  f_equal; rewrite !IHn; apply cm_add_middle4.
Qed.

Lemma cm_scal_mul_l (n : nat) : forall a (x y : cm_T n),
  cm_scal n a (cm_mul n x y) = cm_mul n (cm_scal n a x) y.
Proof.
  induction n; intros a x y; simpl; [ring |].
  f_equal; rewrite cm_scal_distr_add, !IHn; reflexivity.
Qed.

Lemma cm_scal_mul_r (n : nat) : forall a (x y : cm_T n),
  cm_scal n a (cm_mul n x y) = cm_mul n x (cm_scal n a y).
Proof.
  induction n; intros a x y; simpl; [ring |].
  f_equal; rewrite cm_scal_distr_add, !IHn; reflexivity.
Qed.

Lemma cm_mul_one_l (n : nat) : forall x : cm_T n, cm_mul n (cm_one n) x = x.
Proof.
  induction n; intros x; simpl; [ring |].
  rewrite (cm_eta n x) at 9. f_equal;
    rewrite IHn, cm_mul_zero_l; [apply cm_add_zero_r | apply cm_add_zero_r
                                | apply cm_add_0_l | apply cm_add_0_l].
Qed.

Lemma cm_mul_one_r (n : nat) : forall x : cm_T n, cm_mul n x (cm_one n) = x.
Proof.
  induction n; intros x; simpl; [ring |].
  rewrite (cm_eta n x) at 9. f_equal;
    rewrite IHn, cm_mul_zero_r; [apply cm_add_zero_r | apply cm_add_0_l
                                | apply cm_add_zero_r | apply cm_add_0_l].
Qed.

Lemma cm_mul_assoc (n : nat) : forall x y z : cm_T n,
  cm_mul n x (cm_mul n y z) = cm_mul n (cm_mul n x y) z.
Proof.
  induction n; intros x y z; simpl; [ring |].
  f_equal; rewrite !cm_mul_distr_l, !cm_mul_distr_r, !IHn; apply cm_add_middle4.
Qed.

(* ---- sign helpers ---- *)
Lemma cm_scal_m1m1 (n : nat) (x : cm_T n) : cm_scal n (-1 * -1) x = x.
Proof. replace (-1 * -1) with 1 by ring. apply cm_scal_1. Qed.

Lemma cm_mulm1m1 (n : nat) (x y : cm_T n) :
  cm_mul n (cm_scal n (-1) x) (cm_scal n (-1) y) = cm_mul n x y.
Proof.
  rewrite <- cm_scal_mul_l, <- cm_scal_mul_r, cm_scal_assoc. apply cm_scal_m1m1.
Qed.

Ltac cm_simp :=
  do 3 (rewrite ?cm_mul_zero_l, ?cm_mul_zero_r, ?cm_mul_one_l, ?cm_mul_one_r,
          ?cm_add_0_l, ?cm_add_zero_r, ?cm_scal_zero_vec, ?cm_mulm1m1,
          ?cm_scal_assoc, ?cm_scal_m1m1).

(* ---- the generators: f_0 = [[0,1],[1,0]], f_(j+1) = diag(e_j, -e_j) ---- *)
Fixpoint cm_gen (n : nat) : nat -> cm_T n :=
  match n as n0 return nat -> cm_T n0 with
  | O => fun _ => 0
  | S k => fun i =>
      match i with
      | O => cm_mk (cm_zero k) (cm_one k) (cm_one k) (cm_zero k)
      | S j => cm_mk (cm_gen k j) (cm_zero k) (cm_zero k) (cm_opp k (cm_gen k j))
      end
  end.

Theorem cm_gen_sq (n : nat) : forall i, (i < n)%nat ->
  cm_mul n (cm_gen n i) (cm_gen n i) = cm_one n.
Proof.
  induction n; intros i Hi; [lia |].
  destruct i as [| j]; simpl; unfold cm_opp; f_equal; cm_simp; try reflexivity;
    apply IHn; lia.
Qed.

Theorem cm_gen_anticomm (n : nat) : forall i j, (i < n)%nat -> (j < n)%nat -> i <> j ->
  cm_mul n (cm_gen n i) (cm_gen n j) = cm_opp n (cm_mul n (cm_gen n j) (cm_gen n i)).
Proof.
  induction n; intros i j Hi Hj Hij; [lia |].
  destruct i as [| i]; destruct j as [| j]; [lia | | |];
    simpl; unfold cm_opp; simpl; f_equal; cm_simp; try reflexivity.
  all: specialize (IHn i j ltac:(lia) ltac:(lia) ltac:(lia)); unfold cm_opp in IHn;
       exact IHn.
Qed.

(* ---- the instantiation: the action identity, for every m ---- *)
Section Instance.
Variable m : nat.
Let cmN := S m.

Lemma cm_e_sq : forall i, (i <= m)%nat -> cm_mul cmN (cm_gen cmN i) (cm_gen cmN i) = cm_one cmN.
Proof. intros i Hi. apply cm_gen_sq. unfold cmN; lia. Qed.

Lemma cm_e_anticomm : forall i j, (i <= m)%nat -> (j <= m)%nat -> i <> j ->
  cm_mul cmN (cm_gen cmN i) (cm_gen cmN j) = cm_opp cmN (cm_mul cmN (cm_gen cmN j) (cm_gen cmN i)).
Proof. intros i j Hi Hj Hij. apply cm_gen_anticomm; unfold cmN; lia. Qed.

Theorem lema3_action_model (B : TriCoef) (v : nat -> R) :
  comm (cm_T cmN) (cm_add cmN) (cm_mul cmN) (cm_scal cmN)
       (bivec_gen (cm_T cmN) (cm_add cmN) (cm_mul cmN) (cm_scal cmN) (cm_gen cmN) B m)
       (vec m (cm_T cmN) (cm_add cmN) (cm_scal cmN) (cm_gen cmN) v)
  = vec m (cm_T cmN) (cm_add cmN) (cm_scal cmN) (cm_gen cmN) (mv m (lift B) v).
Proof.
  exact (lema3_action_general m (cm_T cmN) (cm_add cmN) (cm_mul cmN) (cm_scal cmN)
           (cm_zero cmN) (cm_one cmN) (cm_gen cmN)
           (cm_add_assoc cmN) (cm_add_comm cmN) (cm_add_0_l cmN) (cm_add_opp_r cmN)
           (cm_mul_assoc cmN) (cm_mul_distr_l cmN) (cm_mul_distr_r cmN)
           (cm_mul_one_l cmN) (cm_mul_one_r cmN) (cm_scal_distr_add cmN)
           (cm_scal_distr_scal cmN) (cm_scal_assoc cmN) (cm_scal_1 cmN)
           (cm_scal_mul_l cmN) (cm_scal_mul_r cmN) (cm_scal_zero cmN) (cm_add_zero_r cmN)
           cm_e_sq cm_e_anticomm B v).
Qed.
End Instance.

(* ---- coordinates: the model is not degenerate ---- *)
(* A one-point type satisfies every Hypothesis of CliffordActionGeneralM.v, and there the
   identity reads 0 = 0. What gives it content is that the generators are linearly
   independent, so that Bv - vB determines the vector iota(B)v. cm_coef n i reads the
   coefficient of e_i. *)
Fixpoint cm_c0 (n : nat) : cm_T n -> R :=
  match n as n0 return cm_T n0 -> R with
  | O => fun x => x
  | S k => fun x => cm_c0 k (cm11 x)
  end.

Fixpoint cm_coef (n : nat) : nat -> cm_T n -> R :=
  match n as n0 return nat -> cm_T n0 -> R with
  | O => fun _ _ => 0
  | S k => fun i x =>
      match i with
      | O => cm_c0 k (cm12 x)
      | S j => cm_coef k j (cm11 x)
      end
  end.

Lemma cm_c0_add (n : nat) : forall x y, cm_c0 n (cm_add n x y) = cm_c0 n x + cm_c0 n y.
Proof. induction n; intros x y; simpl; [reflexivity | apply IHn]. Qed.

Lemma cm_c0_scal (n : nat) : forall a x, cm_c0 n (cm_scal n a x) = a * cm_c0 n x.
Proof. induction n; intros a x; simpl; [reflexivity | apply IHn]. Qed.

Lemma cm_c0_zero (n : nat) : cm_c0 n (cm_zero n) = 0.
Proof. induction n; simpl; [reflexivity | apply IHn]. Qed.

Lemma cm_c0_one (n : nat) : cm_c0 n (cm_one n) = 1.
Proof. induction n; simpl; [reflexivity | apply IHn]. Qed.

Lemma cm_coef_add (n : nat) : forall i x y,
  cm_coef n i (cm_add n x y) = cm_coef n i x + cm_coef n i y.
Proof.
  induction n; intros i x y; simpl; [ring |].
  destruct i; [apply cm_c0_add | apply IHn].
Qed.

Lemma cm_coef_scal (n : nat) : forall i a x, cm_coef n i (cm_scal n a x) = a * cm_coef n i x.
Proof.
  induction n; intros i a x; simpl; [ring |].
  destruct i; [apply cm_c0_scal | apply IHn].
Qed.

Lemma cm_coef_zero (n : nat) : forall i, cm_coef n i (cm_zero n) = 0.
Proof.
  induction n; intros i; simpl; [reflexivity |].
  destruct i; [apply cm_c0_zero | apply IHn].
Qed.

Theorem cm_coef_gen (n : nat) : forall i j, (i < n)%nat -> (j < n)%nat ->
  cm_coef n i (cm_gen n j) = if Nat.eqb i j then 1 else 0.
Proof.
  induction n; intros i j Hi Hj; [lia |].
  destruct i as [| i]; destruct j as [| j]; simpl.
  - apply cm_c0_one.
  - apply cm_c0_zero.
  - apply cm_coef_zero.
  - apply IHn; lia.
Qed.

Lemma cm_coef_Clsum (n : nat) (i : nat) (f : nat -> cm_T n) (b : nat) :
  cm_coef n i (Clsum (cm_T n) (cm_add n) f b) = sum_f_R0 (fun k => cm_coef n i (f k)) b.
Proof.
  induction b; simpl; [reflexivity |].
  rewrite cm_coef_add, IHb. reflexivity.
Qed.

Lemma cm_sum_delta (c : nat -> R) (l b : nat) :
  sum_f_R0 (fun k => c k * (if Nat.eqb l k then 1 else 0)) b
  = if Nat.leb l b then c l else 0.
Proof.
  induction b; simpl.
  - destruct (Nat.eqb_spec l 0), (Nat.leb_spec l 0); subst; try lia; ring.
  - rewrite IHb.
    destruct (Nat.leb_spec l b), (Nat.eqb_spec l (S b)), (Nat.leb_spec l (S b));
      subst; try lia; ring.
Qed.

Section Coordinates.
Variable m : nat.
Let cmN := S m.

Theorem cm_vec_coef (v : nat -> R) (l : nat) : (l <= m)%nat ->
  cm_coef cmN l (vec m (cm_T cmN) (cm_add cmN) (cm_scal cmN) (cm_gen cmN) v) = v l.
Proof.
  intros Hl. unfold vec. rewrite cm_coef_Clsum.
  rewrite (sum_eq _ (fun k => v k * (if Nat.eqb l k then 1 else 0))).
  - rewrite cm_sum_delta. destruct (Nat.leb_spec l m); [reflexivity | lia].
  - intros k Hk. rewrite cm_coef_scal, cm_coef_gen; unfold cmN; [reflexivity | lia | lia].
Qed.

(* the generators are linearly independent: a vector of the algebra fixes its coefficients *)
Theorem cm_vec_inj (v w : nat -> R) :
  vec m (cm_T cmN) (cm_add cmN) (cm_scal cmN) (cm_gen cmN) v
  = vec m (cm_T cmN) (cm_add cmN) (cm_scal cmN) (cm_gen cmN) w ->
  forall l, (l <= m)%nat -> v l = w l.
Proof.
  intros H l Hl. rewrite <- (cm_vec_coef v l Hl), <- (cm_vec_coef w l Hl), H. reflexivity.
Qed.

(* with content: the coordinates of (1/2)(Bv - vB) are those of iota(B)v *)
Theorem lema3_commutator_coordinates (B : TriCoef) (v : nat -> R) (l : nat) :
  (l <= m)%nat ->
  cm_coef cmN l
    (comm (cm_T cmN) (cm_add cmN) (cm_mul cmN) (cm_scal cmN)
          (bivec_gen (cm_T cmN) (cm_add cmN) (cm_mul cmN) (cm_scal cmN) (cm_gen cmN) B m)
          (vec m (cm_T cmN) (cm_add cmN) (cm_scal cmN) (cm_gen cmN) v))
  = mv m (lift B) v l.
Proof.
  intros Hl. unfold cmN. rewrite lema3_action_model. apply cm_vec_coef; exact Hl.
Qed.
End Coordinates.

(* ---- bivectors: e_i e_j (i<j) are independent, so iota is defined on Lambda^2 in Cl ---- *)
(* cm_bcoef n i j reads the coefficient of e_i e_j, for i < j. At level k+1,
   e_0 e_(j+1) = [[0, -e_j], [e_j, 0]] and e_(i+1) e_(j+1) = diag(e_i e_j, e_i e_j). *)
Fixpoint cm_bcoef (n : nat) : nat -> nat -> cm_T n -> R :=
  match n as n0 return nat -> nat -> cm_T n0 -> R with
  | O => fun _ _ _ => 0
  | S k => fun i j x =>
      match i, j with
      | O, S j' => cm_coef k j' (cm21 x)
      | S i', S j' => cm_bcoef k i' j' (cm11 x)
      | _, O => 0
      end
  end.

Lemma cm_bcoef_add (n : nat) : forall i j x y,
  cm_bcoef n i j (cm_add n x y) = cm_bcoef n i j x + cm_bcoef n i j y.
Proof.
  induction n; intros i j x y; simpl; [ring |].
  destruct i, j; [ring | apply cm_coef_add | ring | apply IHn].
Qed.

Lemma cm_bcoef_scal (n : nat) : forall i j a x,
  cm_bcoef n i j (cm_scal n a x) = a * cm_bcoef n i j x.
Proof.
  induction n; intros i j a x; simpl; [ring |].
  destruct i, j; [ring | apply cm_coef_scal | ring | apply IHn].
Qed.

Lemma cm_bcoef_zero (n : nat) : forall i j, cm_bcoef n i j (cm_zero n) = 0.
Proof.
  induction n; intros i j; simpl; [reflexivity |].
  destruct i, j; [reflexivity | apply cm_coef_zero | reflexivity | apply IHn].
Qed.

Theorem cm_bcoef_pair (n : nat) : forall i j a b,
  (i < j)%nat -> (j < n)%nat -> (a < b)%nat -> (b < n)%nat ->
  cm_bcoef n i j (cm_mul n (cm_gen n a) (cm_gen n b))
  = if andb (Nat.eqb i a) (Nat.eqb j b) then 1 else 0.
Proof.
  induction n; intros i j a b Hij Hj Hab Hb; [lia |].
  destruct j as [| j]; [lia |]; destruct b as [| b]; [lia |].
  destruct i as [| i]; destruct a as [| a]; simpl; unfold cm_opp; cm_simp.
  - apply cm_coef_gen; lia.
  - apply cm_coef_zero.
  - apply cm_bcoef_zero.
  - apply IHn; lia.
Qed.

Lemma cm_bcoef_Clsum (n i j : nat) (f : nat -> cm_T n) (b : nat) :
  cm_bcoef n i j (Clsum (cm_T n) (cm_add n) f b)
  = sum_f_R0 (fun k => cm_bcoef n i j (f k)) b.
Proof.
  induction b; simpl; [reflexivity |].
  rewrite cm_bcoef_add, IHb. reflexivity.
Qed.

Section Bivectors.
Variable m : nat.
Let cmN := S m.

Lemma cm_bivec_column (B : TriCoef) (i j b : nat) :
  (i < j)%nat -> (j <= m)%nat -> (b <= m)%nat ->
  sum_f_R0 (fun a => cm_bcoef cmN i j
              (cm_scal cmN (lift B a b) (cm_mul cmN (cm_gen cmN a) (cm_gen cmN b)))) (pred b)
  = lift B i b * (if Nat.eqb j b then 1 else 0).
Proof.
  intros Hij Hj Hb.
  destruct b as [| b].
  - cbn [sum_f_R0 pred]. rewrite cm_bcoef_scal, lift_diag.
    destruct (Nat.eqb_spec j 0); [lia | ring].
  - simpl pred.
    destruct (Nat.eqb_spec j (S b)) as [Ejb | Ejb].
    + rewrite (sum_eq _ (fun a => lift B a (S b) * (if Nat.eqb i a then 1 else 0))).
      * rewrite cm_sum_delta. destruct (Nat.leb_spec i b); [ring | lia].
      * intros a Ha. rewrite cm_bcoef_scal, cm_bcoef_pair; unfold cmN; try lia.
        rewrite Ejb, Nat.eqb_refl, andb_true_r. reflexivity.
    + rewrite (sum_eq _ (fun a => 0 * (if Nat.eqb i a then 1 else 0))).
      * rewrite cm_sum_delta. destruct (Nat.leb i b); ring.
      * intros a Ha. rewrite cm_bcoef_scal, cm_bcoef_pair; unfold cmN; try lia.
        destruct (Nat.eqb_spec j (S b)); [lia |]. rewrite andb_false_r. ring.
Qed.

Theorem cm_bivec_coef (B : TriCoef) (i j : nat) : (i < j)%nat -> (j <= m)%nat ->
  cm_bcoef cmN i j (bivec_gen (cm_T cmN) (cm_add cmN) (cm_mul cmN) (cm_scal cmN) (cm_gen cmN) B m)
  = B i j.
Proof.
  intros Hij Hj. unfold bivec_gen. rewrite cm_bcoef_Clsum.
  rewrite (sum_eq _ (fun b => lift B i b * (if Nat.eqb j b then 1 else 0))).
  - rewrite cm_sum_delta. destruct (Nat.leb_spec j m); [| lia].
    apply lift_restrict; exact Hij.
  - intros b Hb. rewrite cm_bcoef_Clsum. apply cm_bivec_column; assumption.
Qed.

Lemma cm_bivec_ext (B B' : TriCoef) :
  (forall i j, (i <= m)%nat -> (j <= m)%nat -> lift B i j = lift B' i j) ->
  bivec_gen (cm_T cmN) (cm_add cmN) (cm_mul cmN) (cm_scal cmN) (cm_gen cmN) B m
  = bivec_gen (cm_T cmN) (cm_add cmN) (cm_mul cmN) (cm_scal cmN) (cm_gen cmN) B' m.
Proof.
  intros H. unfold bivec_gen. apply Clsum_ext. intros b Hb.
  apply Clsum_ext. intros a Ha. rewrite (H a b); [reflexivity | lia | exact Hb].
Qed.

(* coefficient side inside the algebra: iota(B) := lift B is well defined on the
   bivectors of Cl(m,0) and injective there. Surjectivity onto so(m) is lift_restore. *)
Theorem lema3_iota_iso (B B' : TriCoef) :
  bivec_gen (cm_T cmN) (cm_add cmN) (cm_mul cmN) (cm_scal cmN) (cm_gen cmN) B m
  = bivec_gen (cm_T cmN) (cm_add cmN) (cm_mul cmN) (cm_scal cmN) (cm_gen cmN) B' m
  <-> (forall i j, (i <= m)%nat -> (j <= m)%nat -> lift B i j = lift B' i j).
Proof.
  split.
  - intros H i j Hi Hj. unfold lift.
    destruct (Nat.ltb_spec i j); [| destruct (Nat.ltb_spec j i)].
    + rewrite <- (cm_bivec_coef B i j), <- (cm_bivec_coef B' i j), H; auto.
    + rewrite <- (cm_bivec_coef B j i), <- (cm_bivec_coef B' j i), H; auto.
    + reflexivity.
  - apply cm_bivec_ext.
Qed.

Theorem lema3_iota_onto (A : nat -> nat -> R) : antisymM m A ->
  forall i j, (i <= m)%nat -> (j <= m)%nat -> lift A i j = A i j.
Proof. intros HA i j Hi Hj. symmetry. apply (lift_restore m); assumption. Qed.
End Bivectors.

(* ---- the geometric product of two vectors is scalar + bivector ---- *)
Lemma cm_Clsum_mul_r (n : nat) (f : nat -> cm_T n) (y : cm_T n) (b : nat) :
  cm_mul n (Clsum (cm_T n) (cm_add n) f b) y
  = Clsum (cm_T n) (cm_add n) (fun k => cm_mul n (f k) y) b.
Proof. induction b; [reflexivity |]. rewrite !Clsum_S, cm_mul_distr_r, IHb. reflexivity. Qed.

Lemma cm_Clsum_mul_l (n : nat) (y : cm_T n) (f : nat -> cm_T n) (b : nat) :
  cm_mul n y (Clsum (cm_T n) (cm_add n) f b)
  = Clsum (cm_T n) (cm_add n) (fun k => cm_mul n y (f k)) b.
Proof. induction b; [reflexivity |]. rewrite !Clsum_S, cm_mul_distr_l, IHb. reflexivity. Qed.

Lemma cm_Clsum_add (n : nat) (f g : nat -> cm_T n) (b : nat) :
  Clsum (cm_T n) (cm_add n) (fun k => cm_add n (f k) (g k)) b
  = cm_add n (Clsum (cm_T n) (cm_add n) f b) (Clsum (cm_T n) (cm_add n) g b).
Proof. induction b; [reflexivity |]. rewrite !Clsum_S, IHb. apply cm_add_middle4. Qed.

Lemma cm_mul_scal_scal (n : nat) (a b : R) (x y : cm_T n) :
  cm_mul n (cm_scal n a x) (cm_scal n b y) = cm_scal n (a * b) (cm_mul n x y).
Proof. rewrite <- cm_scal_mul_l, <- cm_scal_mul_r, cm_scal_assoc. reflexivity. Qed.

Lemma cm_add5 (n : nat) (a b c d e : cm_T n) :
  cm_add n (cm_add n (cm_add n a b) c) (cm_add n d e)
  = cm_add n (cm_add n a e) (cm_add n b (cm_add n c d)).
Proof.
  rewrite <- !cm_add_assoc. f_equal.
  rewrite (cm_add_comm n e). rewrite <- !cm_add_assoc. reflexivity.
Qed.

(* the wedge u /\ w, as strict-pair coefficients *)
Definition cm_wedge (u w : nat -> R) : TriCoef := fun i j => u i * w j - u j * w i.

Section GeometricProduct.
Variable m : nat.
Let cmN := S m.

Lemma cm_column_term (u w : nat -> R) (k s : nat) : (k < s)%nat -> (s <= m)%nat ->
  cm_add cmN (cm_mul cmN (cm_scal cmN (u k) (cm_gen cmN k)) (cm_scal cmN (w s) (cm_gen cmN s)))
           (cm_mul cmN (cm_scal cmN (u s) (cm_gen cmN s)) (cm_scal cmN (w k) (cm_gen cmN k)))
  = cm_scal cmN (lift (cm_wedge u w) k s) (cm_mul cmN (cm_gen cmN k) (cm_gen cmN s)).
Proof.
  intros Hks Hs.
  rewrite !cm_mul_scal_scal.
  rewrite (cm_gen_anticomm cmN s k); unfold cmN; try lia.
  unfold cm_opp. rewrite cm_scal_assoc, <- cm_scal_distr_scal.
  rewrite lift_restrict by exact Hks. unfold cm_wedge.
  f_equal. ring.
Qed.

Lemma cm_geometric_product_aux (u w : nat -> R) (bd : nat) : (bd <= m)%nat ->
  cm_mul cmN (vec_gen (cm_T cmN) (cm_add cmN) (cm_scal cmN) (cm_gen cmN) u bd)
           (vec_gen (cm_T cmN) (cm_add cmN) (cm_scal cmN) (cm_gen cmN) w bd)
  = cm_add cmN (cm_scal cmN (sum_f_R0 (fun k => u k * w k) bd) (cm_one cmN))
             (bivec_gen (cm_T cmN) (cm_add cmN) (cm_mul cmN) (cm_scal cmN) (cm_gen cmN)
                        (cm_wedge u w) bd).
Proof.
  induction bd as [| bd IH]; intros Hbd.
  - unfold vec_gen, bivec_gen. cbn [Clsum sum_f_R0 pred].
    rewrite cm_mul_scal_scal, cm_gen_sq by (unfold cmN; lia).
    rewrite lift_diag, cm_scal_zero, cm_add_zero_r. reflexivity.
  - assert (IH' := IH ltac:(lia)).
    unfold vec_gen, bivec_gen in *. rewrite !Clsum_S.
    cbn [pred sum_f_R0].
    rewrite cm_mul_distr_r, !cm_mul_distr_l, IH'.
    rewrite cm_Clsum_mul_r, cm_Clsum_mul_l.
    rewrite cm_mul_scal_scal, cm_gen_sq by (unfold cmN; lia).
    rewrite (Clsum_ext _ _
               (fun i => cm_scal cmN (lift (cm_wedge u w) i (S bd))
                                   (cm_mul cmN (cm_gen cmN i) (cm_gen cmN (S bd))))
               (fun k => cm_add cmN
                  (cm_mul cmN (cm_scal cmN (u k) (cm_gen cmN k))
                            (cm_scal cmN (w (S bd)) (cm_gen cmN (S bd))))
                  (cm_mul cmN (cm_scal cmN (u (S bd)) (cm_gen cmN (S bd)))
                            (cm_scal cmN (w k) (cm_gen cmN k)))) bd).
    + rewrite cm_Clsum_add, cm_scal_distr_scal. apply cm_add5.
    + intros k Hk. symmetry. apply cm_column_term; lia.
Qed.

(* for vectors of Cl(m+1,0): b^P b^E = <b^P, b^E> + b^P /\ b^E *)
Theorem definicion11_geometric_product (u w : nat -> R) :
  cm_mul cmN (vec m (cm_T cmN) (cm_add cmN) (cm_scal cmN) (cm_gen cmN) u)
           (vec m (cm_T cmN) (cm_add cmN) (cm_scal cmN) (cm_gen cmN) w)
  = cm_add cmN (cm_scal cmN (sum_f_R0 (fun k => u k * w k) m) (cm_one cmN))
             (bivec_gen (cm_T cmN) (cm_add cmN) (cm_mul cmN) (cm_scal cmN) (cm_gen cmN)
                        (cm_wedge u w) m).
Proof. unfold vec. apply cm_geometric_product_aux. lia. Qed.

(* and the decomposition is unique: the bivector part is read back as the wedge *)
Theorem definicion11_wedge_coef (u w : nat -> R) (i j : nat) :
  (i < j)%nat -> (j <= m)%nat ->
  cm_bcoef cmN i j (bivec_gen (cm_T cmN) (cm_add cmN) (cm_mul cmN) (cm_scal cmN) (cm_gen cmN)
                            (cm_wedge u w) m)
  = u i * w j - u j * w i.
Proof. intros Hij Hj. apply cm_bivec_coef; assumption. Qed.
End GeometricProduct.
