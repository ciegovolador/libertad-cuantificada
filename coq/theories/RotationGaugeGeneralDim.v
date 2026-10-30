(* ==================================================================== *)
(* RotationGaugeGeneralDim.v                                            *)
(*                                                                      *)
(* La Proposicion 23(iii) a dimension GENERAL d >= 2. La version d = 2  *)
(* vive en ScaleRayNoMyopicNash.v (seccion 6); aca la misma cuenta con  *)
(* sumas finitas, sin fijar d.                                          *)
(*                                                                      *)
(* QUE DICE. Con reglas factorizadas, la conducta ve solo A = Wq^T Wk.  *)
(* Para Omega ANTISIMETRICA d x d:                                      *)
(*   (1) dA(Omega Wq, Omega Wk) = Wq^T (Omega^T + Omega) Wk = 0         *)
(*       (rgd_rotation_leaves_A_fixed: intercambio de suma doble);      *)
(*   (2) la linealizacion del campo miope                               *)
(*         fq = Wk G^T + mu Wq,  fk = Wq G + mu Wk,  G = G(A)           *)
(*       manda (Omega Wq, Omega Wk) a (Omega fq, Omega fk), para        *)
(*       CUALQUIER sensibilidad lineal DG con DG 0 = 0                  *)
(*       (rgd_rotation_direction_maps_to_rotated_field);                *)
(*   (3) en un estacionario esa direccion esta en el nucleo de J        *)
(*       (rgd_rotation_gauge_is_a_zero_eigenvector);                    *)
(*   (4) y no es nula: si Wq tiene una entrada no nula y d >= 2, la     *)
(*       antisimetrica elemental e_b e_a^T - e_a e_b^T la mueve         *)
(*       (rgd_rotation_direction_is_nonzero).                           *)
(* Luego kappa_0 <= 0 en todo estacionario con reglas no nulas: el      *)
(* Teorema 1(i) no se aplica nunca con reglas factorizadas, a ningun    *)
(* d >= 2, con o sin weight decay.                                      *)
(*                                                                      *)
(* Autocontenido: no importa modulos Libertad.* (los nombres rgd_ no    *)
(* colisionan con nada del arbol).                                      *)
(*                                                                      *)
(* 15 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                           *)
(* ==================================================================== *)

Require Import Reals Lra Lia Arith.
Require Import FunctionalExtensionality.
Open Scope R_scope.

Definition rgd_mat := nat -> nat -> R.

(* sumas sobre 0..n *)
Lemma rgd_sum_ext (f g : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> f i = g i) -> sum_f_R0 f n = sum_f_R0 g n.
Proof.
  induction n as [| m IH]; intros H; simpl.
  - apply H. lia.
  - rewrite IH by (intros i Hi; apply H; lia). rewrite H by lia. reflexivity.
Qed.

Lemma rgd_sum_plus (f g : nat -> R) (n : nat) :
  sum_f_R0 (fun i => f i + g i) n = sum_f_R0 f n + sum_f_R0 g n.
Proof. induction n as [| m IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma rgd_sum_scal (c : R) (f : nat -> R) (n : nat) :
  sum_f_R0 (fun i => c * f i) n = c * sum_f_R0 f n.
Proof. induction n as [| m IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma rgd_sum_zero (f : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> f i = 0) -> sum_f_R0 f n = 0.
Proof.
  intros H. rewrite (rgd_sum_ext f (fun _ => 0) n H).
  clear H. induction n as [| m IH]; simpl; [ring | rewrite IH; ring].
Qed.

(* Fubini finito: intercambio del orden de una suma doble. *)
Lemma rgd_sum_swap (f : nat -> nat -> R) (n : nat) :
  sum_f_R0 (fun i => sum_f_R0 (fun j => f i j) n) n
  = sum_f_R0 (fun j => sum_f_R0 (fun i => f i j) n) n.
Proof.
  assert (Hgen : forall p q,
    sum_f_R0 (fun i => sum_f_R0 (fun j => f i j) q) p
    = sum_f_R0 (fun j => sum_f_R0 (fun i => f i j) p) q).
  { induction p as [| p IH]; intros q; simpl.
    - reflexivity.
    - rewrite IH. rewrite <- rgd_sum_plus. reflexivity. }
  apply Hgen.
Qed.

(* d = n + 1; indices 0..n *)
Section Dim.
Variable n : nat.

Definition rgd_mul (X Y : rgd_mat) : rgd_mat :=
  fun i j => sum_f_R0 (fun k => X i k * Y k j) n.
Definition rgd_tr (X : rgd_mat) : rgd_mat := fun i j => X j i.
Definition rgd_add (X Y : rgd_mat) : rgd_mat := fun i j => X i j + Y i j.
Definition rgd_scal (c : R) (X : rgd_mat) : rgd_mat := fun i j => c * X i j.
Definition rgd_zero : rgd_mat := fun _ _ => 0.
Definition rgd_skew (O : rgd_mat) : Prop := forall i j, O i j = - O j i.

Definition rgd_dA (Wq Wk dWq dWk : rgd_mat) : rgd_mat :=
  rgd_add (rgd_mul (rgd_tr dWq) Wk) (rgd_mul (rgd_tr Wq) dWk).

Lemma rgd_mul_assoc (X Y Z : rgd_mat) (i j : nat) :
  rgd_mul (rgd_mul X Y) Z i j = rgd_mul X (rgd_mul Y Z) i j.
Proof.
  unfold rgd_mul.
  transitivity (sum_f_R0 (fun k => sum_f_R0 (fun m => X i m * Y m k * Z k j) n) n).
  - apply rgd_sum_ext; intros k _.
    rewrite (Rmult_comm (sum_f_R0 _ n) (Z k j)), <- rgd_sum_scal.
    apply rgd_sum_ext; intros m _; ring.
  - rewrite rgd_sum_swap. apply rgd_sum_ext; intros m _.
    rewrite <- rgd_sum_scal. apply rgd_sum_ext; intros k _; ring.
Qed.

Theorem rgd_rotation_leaves_A_fixed (O Wq Wk : rgd_mat) :
  rgd_skew O -> forall i j, rgd_dA Wq Wk (rgd_mul O Wq) (rgd_mul O Wk) i j = 0.
Proof.
  intros HO i j. unfold rgd_dA, rgd_add, rgd_tr.
  (* (O Wq)^T Wk + Wq^T (O Wk) = Wq^T (O^T + O) Wk, entrada a entrada *)
  replace (rgd_mul (fun i0 j0 => rgd_mul O Wq j0 i0) Wk i j)
     with (sum_f_R0 (fun m => sum_f_R0 (fun k => O m k * Wq k i * Wk m j) n) n).
  2:{ unfold rgd_mul. apply rgd_sum_ext; intros m _.
      rewrite (Rmult_comm (sum_f_R0 _ n) (Wk m j)), <- rgd_sum_scal.
      apply rgd_sum_ext; intros k _; ring. }
  replace (rgd_mul (fun i0 j0 => Wq j0 i0) (rgd_mul O Wk) i j)
     with (sum_f_R0 (fun k => sum_f_R0 (fun m => O k m * Wq k i * Wk m j) n) n).
  2:{ unfold rgd_mul. apply rgd_sum_ext; intros k _.
      rewrite <- rgd_sum_scal. apply rgd_sum_ext; intros m _; ring. }
  rewrite (rgd_sum_swap (fun k m => O k m * Wq k i * Wk m j)).
  rewrite <- rgd_sum_plus. apply rgd_sum_zero; intros m _.
  rewrite <- rgd_sum_plus. apply rgd_sum_zero; intros k _.
  rewrite (HO m k). ring.
Qed.

Definition rgd_fq (mu : R) (Wq Wk G : rgd_mat) : rgd_mat :=
  rgd_add (rgd_mul Wk (rgd_tr G)) (rgd_scal mu Wq).
Definition rgd_fk (mu : R) (Wq Wk G : rgd_mat) : rgd_mat :=
  rgd_add (rgd_mul Wq G) (rgd_scal mu Wk).
Definition rgd_Lq (mu : R) (DG : rgd_mat -> rgd_mat) (Wq Wk G dWq dWk : rgd_mat) : rgd_mat :=
  rgd_add (rgd_add (rgd_mul dWk (rgd_tr G)) (rgd_mul Wk (rgd_tr (DG (rgd_dA Wq Wk dWq dWk)))))
          (rgd_scal mu dWq).
Definition rgd_Lk (mu : R) (DG : rgd_mat -> rgd_mat) (Wq Wk G dWq dWk : rgd_mat) : rgd_mat :=
  rgd_add (rgd_add (rgd_mul dWq G) (rgd_mul Wq (DG (rgd_dA Wq Wk dWq dWk))))
          (rgd_scal mu dWk).

Lemma rgd_dA_is_zero (O Wq Wk : rgd_mat) :
  rgd_skew O -> rgd_dA Wq Wk (rgd_mul O Wq) (rgd_mul O Wk) = rgd_zero.
Proof.
  intros HO. apply functional_extensionality; intro i.
  apply functional_extensionality; intro j.
  apply rgd_rotation_leaves_A_fixed; exact HO.
Qed.

Lemma rgd_mul_zero_r (X : rgd_mat) (i j : nat) : rgd_mul X rgd_zero i j = 0.
Proof. unfold rgd_mul, rgd_zero. apply rgd_sum_zero; intros; ring. Qed.

Lemma rgd_mul_add_scal (O X Y : rgd_mat) (mu : R) (i j : nat) :
  rgd_mul O (rgd_add X (rgd_scal mu Y)) i j = rgd_mul O X i j + mu * rgd_mul O Y i j.
Proof.
  unfold rgd_mul, rgd_add, rgd_scal. rewrite <- rgd_sum_scal, <- rgd_sum_plus.
  apply rgd_sum_ext; intros; ring.
Qed.

Theorem rgd_rotation_direction_maps_to_rotated_field
  (mu : R) (DG : rgd_mat -> rgd_mat) (O Wq Wk G : rgd_mat) :
  rgd_skew O -> DG rgd_zero = rgd_zero ->
  (forall i j, rgd_Lq mu DG Wq Wk G (rgd_mul O Wq) (rgd_mul O Wk) i j
               = rgd_mul O (rgd_fq mu Wq Wk G) i j) /\
  (forall i j, rgd_Lk mu DG Wq Wk G (rgd_mul O Wq) (rgd_mul O Wk) i j
               = rgd_mul O (rgd_fk mu Wq Wk G) i j).
Proof.
  intros HO H0. unfold rgd_Lq, rgd_Lk.
  rewrite (rgd_dA_is_zero O Wq Wk HO), H0.
  split; intros i j; unfold rgd_fq, rgd_fk; rewrite rgd_mul_add_scal;
    unfold rgd_add at 1 2; unfold rgd_scal at 1.
  - rewrite rgd_mul_assoc.
    assert (Hz : rgd_mul Wk (rgd_tr rgd_zero) i j = 0)
      by (unfold rgd_mul, rgd_tr, rgd_zero; apply rgd_sum_zero; intros; ring).
    rewrite Hz. ring.
  - rewrite rgd_mul_assoc, rgd_mul_zero_r. ring.
Qed.

Theorem rgd_rotation_gauge_is_a_zero_eigenvector
  (mu : R) (DG : rgd_mat -> rgd_mat) (O Wq Wk G : rgd_mat) :
  rgd_skew O -> DG rgd_zero = rgd_zero ->
  rgd_fq mu Wq Wk G = rgd_zero -> rgd_fk mu Wq Wk G = rgd_zero ->
  (forall i j, rgd_Lq mu DG Wq Wk G (rgd_mul O Wq) (rgd_mul O Wk) i j = 0) /\
  (forall i j, rgd_Lk mu DG Wq Wk G (rgd_mul O Wq) (rgd_mul O Wk) i j = 0).
Proof.
  intros HO H0 Hq Hk.
  destruct (rgd_rotation_direction_maps_to_rotated_field mu DG O Wq Wk G HO H0) as [E1 E2].
  split; intros i j; [rewrite E1, Hq | rewrite E2, Hk]; apply rgd_mul_zero_r.
Qed.

(* (4) la direccion no es nula. La antisimetrica elemental en el plano (a,b). *)
Definition rgd_elem (a b : nat) : rgd_mat :=
  fun i j => (if Nat.eq_dec i b then if Nat.eq_dec j a then 1 else 0 else 0)
           - (if Nat.eq_dec i a then if Nat.eq_dec j b then 1 else 0 else 0).

Lemma rgd_elem_skew (a b : nat) : rgd_skew (rgd_elem a b).
Proof.
  intros i j. unfold rgd_elem.
  destruct (Nat.eq_dec i b), (Nat.eq_dec j a), (Nat.eq_dec i a), (Nat.eq_dec j b); lra.
Qed.

(* sum_k elem(b,k) X(k,c) = X(a,c) cuando a <> b, a, b <= n *)
Lemma rgd_sum_delta (f : nat -> R) (a : nat) :
  (a <= n)%nat ->
  sum_f_R0 (fun k => (if Nat.eq_dec k a then 1 else 0) * f k) n = f a.
Proof.
  intros Ha.
  assert (Hg : forall m, sum_f_R0 (fun k => (if Nat.eq_dec k a then 1 else 0) * f k) m
                        = if Compare_dec.le_dec a m then f a else 0).
  { induction m as [| m IH].
    - cbn [sum_f_R0]. destruct (Nat.eq_dec 0 a) as [Heq | Hne];
      destruct (Compare_dec.le_dec a 0) as [Hle | Hnle]; try lia; [subst a; ring | ring].
    - rewrite tech5, IH. destruct (Nat.eq_dec (S m) a) as [Heq | Hne].
      + subst a. destruct (Compare_dec.le_dec (S m) m); [lia |]. destruct (Compare_dec.le_dec (S m) (S m)); [ring | lia].
      + destruct (Compare_dec.le_dec a m); destruct (Compare_dec.le_dec a (S m)); try lia; ring. }
  rewrite Hg. destruct (Compare_dec.le_dec a n); [reflexivity | lia].
Qed.

Theorem rgd_rotation_direction_is_nonzero (Wq : rgd_mat) (a b c : nat) :
  (a <= n)%nat -> (b <= n)%nat -> a <> b -> Wq a c <> 0 ->
  rgd_skew (rgd_elem a b) /\ rgd_mul (rgd_elem a b) Wq b c <> 0.
Proof.
  intros Ha Hb Hab Hw. split; [apply rgd_elem_skew |].
  unfold rgd_mul, rgd_elem.
  rewrite (rgd_sum_ext _ (fun k => (if Nat.eq_dec k a then 1 else 0) * Wq k c) n).
  - rewrite rgd_sum_delta by exact Ha. exact Hw.
  - intros k _. destruct (Nat.eq_dec b b) as [_ | Hbb]; [| lia].
    destruct (Nat.eq_dec b a) as [Hba | _]; [lia |]. ring.
Qed.

End Dim.
