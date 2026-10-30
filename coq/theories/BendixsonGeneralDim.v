(**********************************************************************)
(* Bendixson's inequality and a Weyl-style positive-definiteness       *)
(* certificate, in general dimension, for real square matrices.        *)
(*                                                                      *)
(* Closes two gaps at once: (a) Proposicion 7's own general-dimension   *)
(* Bendixson bound -- sources/coq-verification-table.md marked it       *)
(* PARTIAL [SlowRuleGameLQ.v: solo 2x2; cotas Rayleigh cociente         *)
(* ausentes]; (b) Proposicion 11(ii)/(iii) (BivectorLagrange.v),        *)
(* which cite exactly this bound for general m and were previously      *)
(* flat EMPTY -- BivectorLagrange.v's own header explicitly excludes    *)
(* general-dimension linear algebra as out of scope.                    *)
(*                                                                      *)
(* Deliberately avoids mathcomp's spectral.v (Schur decomposition over  *)
(* numClosedFieldType): this project has never bridged its real-only    *)
(* Rstruct approach to mathcomp's complex-number layer, and building    *)
(* that bridge is a much bigger undertaking than the actual math         *)
(* requires. Bendixson's inequality has an elementary real-arithmetic   *)
(* proof: given J = S + A (S symmetric, A antisymmetric) and AN          *)
(* EIGENPAIR lambda = a + b*i, v = x + y*i -- taken as a HYPOTHESIS      *)
(* (Jv = lambda*v), not proven to exist from scratch, matching this      *)
(* project's established pattern of importing existence facts (e.g.     *)
(* SlowGameStability.v's Lyapunov-P-exists hypothesis, Hecho 5/Borkar)   *)
(* -- splitting Jv=lambda*v into real/imaginary parts gives two real     *)
(* vector equations in x,y, and pure real algebra on those two           *)
(* equations (no complex arithmetic, no spectral decomposition, no       *)
(* square roots) yields both bounds.                                    *)
(*                                                                      *)
(* Proposicion 11(iii)'s Weyl-style certificate needs even less: it      *)
(* only claims positive-definiteness, not an eigenvalue location, so     *)
(* it is proved directly via quadratic forms, reusing the same           *)
(* Cauchy-Schwarz core as the Bendixson bound.                          *)
(*                                                                      *)
(* Proposicion 11 itself (H symmetric, Sigma general, J:=H+Sigma) is     *)
(* instantiated directly at the end (section Proposicion10): S:=H+       *)
(* sym(Sigma), A:=(1/2)(Sigma-Sigma^T) -- exactly (i)'s claim, the        *)
(* definitional choice of A, not a separate theorem. Part (ii) needs     *)
(* one more ingredient the Bendixson section alone doesn't supply:       *)
(* ||A||_2 <= ||Sigma||_2, closed here via opnorm2_le_antisym_half (a    *)
(* sqrt-free self-referential Cauchy-Schwarz squeeze, same technique as  *)
(* the rest of this file). Part (iii) is prop10_iii_stable, a literal    *)
(* instantiation of weyl_positive_definite -- self-contained.            *)
(*                                                                      *)
(* Vectors/matrices are plain nat -> R / nat -> nat -> R functions,      *)
(* restricted to indices 0..n (dimension n+1) -- same convention as      *)
(* BivectorLagrange.v/PopoviciuVarianceBound.v. No matrix library,       *)
(* checkable via jsCoq/check.sh.                                        *)
(*                                                                      *)
(* Verified numerically first (random matrices, n up to 8) before this   *)
(* file was written, per this project's standing discipline.            *)
(**********************************************************************)

Require Import Reals Lra Lia.
Open Scope R_scope.

Section VectorAlgebra.

Variable n : nat.

(* ---- finite-sum helpers (standard pattern, same as this project's    *)
(*      other sum_f_R0 files, e.g. PopoviciuVarianceBound.v) ---- *)

Lemma sum_f_R0_scal (f : nat -> R) (c : R) (k : nat) :
  sum_f_R0 (fun i => c * f i) k = c * sum_f_R0 f k.
Proof. induction k as [|k IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma sum_f_R0_plus (f g : nat -> R) (k : nat) :
  sum_f_R0 (fun i => f i + g i) k = sum_f_R0 f k + sum_f_R0 g k.
Proof. induction k as [|k IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma sum_f_R0_minus (f g : nat -> R) (k : nat) :
  sum_f_R0 (fun i => f i - g i) k = sum_f_R0 f k - sum_f_R0 g k.
Proof. induction k as [|k IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma sum_f_R0_opp (f : nat -> R) (k : nat) :
  sum_f_R0 (fun i => - f i) k = - sum_f_R0 f k.
Proof. induction k as [|k IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma sum_f_R0_ext (f g : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> f i = g i) -> sum_f_R0 f k = sum_f_R0 g k.
Proof.
  induction k as [|k IH]; intro Hext; simpl.
  - apply Hext; lia.
  - rewrite (IH ltac:(intros; apply Hext; lia)). rewrite (Hext (S k) ltac:(lia)). ring.
Qed.

(* double-sum index swap: sum_i sum_j f i j = sum_j sum_i f i j -- the
   algebraic core of every "M vs M^T" identity below. *)
Lemma sum_f_R0_swap (f : nat -> nat -> R) (k m : nat) :
  sum_f_R0 (fun i => sum_f_R0 (fun j => f i j) m) k
  = sum_f_R0 (fun j => sum_f_R0 (fun i => f i j) k) m.
Proof.
  induction k as [|k IH]; simpl.
  - apply sum_f_R0_ext. intros j _. reflexivity.
  - rewrite IH. rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros j _. reflexivity.
Qed.

(* ---- vectors and matrices as functions on 0..n ---- *)

Definition dotp (x y : nat -> R) : R := sum_f_R0 (fun i => x i * y i) n.
Definition nsq (x : nat -> R) : R := dotp x x.
Definition mv (M : nat -> nat -> R) (x : nat -> R) (i : nat) : R :=
  sum_f_R0 (fun j => M i j * x j) n.
Definition qform (M : nat -> nat -> R) (x : nat -> R) : R := dotp x (mv M x).
Definition transp (M : nat -> nat -> R) (i j : nat) : R := M j i.
Definition opnorm2_le (M : nat -> nat -> R) (B : R) : Prop :=
  forall x, nsq (mv M x) <= B * nsq x.

Lemma dotp_sym (x y : nat -> R) : dotp x y = dotp y x.
Proof. unfold dotp. apply sum_f_R0_ext. intros i _. ring. Qed.

Lemma nsq_nonneg (x : nat -> R) : 0 <= nsq x.
Proof.
  unfold nsq, dotp.
  induction n as [|k IH]; simpl.
  - apply Rle_0_sqr.
  - apply Rplus_le_le_0_compat; [apply IH | apply Rle_0_sqr].
Qed.

Lemma sum_f_R0_nonneg (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f k.
Proof.
  induction k as [|k IH]; intro Hnn; simpl.
  - apply Hnn; lia.
  - apply Rplus_le_le_0_compat; [apply IH; intros; apply Hnn; lia | apply Hnn; lia].
Qed.

(* a sum of nonnegative terms is zero only if every term is zero --
   used for Cauchy-Schwarz's degenerate case (nsq y = 0). *)
Lemma sum_f_R0_nonneg_zero (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 <= f i) -> sum_f_R0 f k = 0 ->
  forall i, (i <= k)%nat -> f i = 0.
Proof.
  induction k as [|k IH]; intros Hnn Hsum i Hi; simpl in Hsum.
  - assert (i = 0)%nat by lia. subst. exact Hsum.
  - assert (Hk_nn : 0 <= sum_f_R0 f k) by (apply sum_f_R0_nonneg; intros; apply Hnn; lia).
    assert (HSk_nn : 0 <= f (S k)) by (apply Hnn; lia).
    assert (Hz1 : sum_f_R0 f k = 0) by lra.
    assert (Hz2 : f (S k) = 0) by lra.
    destruct (Nat.eq_dec i (S k)) as [Heq | Hneq].
    + subst. exact Hz2.
    + apply IH; [intros; apply Hnn; lia | exact Hz1 | lia].
Qed.

Lemma sum_f_R0_zero_const (k : nat) : sum_f_R0 (fun _ : nat => 0) k = 0.
Proof. induction k as [|k IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma nsq_zero_dotp_zero (x y : nat -> R) : nsq y = 0 -> dotp x y = 0.
Proof.
  intro Hy0. unfold dotp.
  assert (Hyi : forall i, (i <= n)%nat -> y i = 0).
  { intros i Hi.
    assert (Hsq : y i * y i = 0).
    { apply (sum_f_R0_nonneg_zero (fun j => y j * y j) n);
        [intros; apply Rle_0_sqr | exact Hy0 | exact Hi]. }
    nra. }
  rewrite (sum_f_R0_ext (fun i => x i * y i) (fun _ => 0) n).
  - apply sum_f_R0_zero_const.
  - intros i Hi. rewrite (Hyi i Hi). ring.
Qed.

(* the general bilinear transpose identity: x . (M y) = y . (M^T x).
   Specializing x=y gives "x^T M x = x^T M^T x"; this is the one fact
   every symmetric/antisymmetric argument below reduces to. *)
Lemma dotp_mv_transp (M : nat -> nat -> R) (x y : nat -> R) :
  dotp x (mv M y) = dotp y (mv (transp M) x).
Proof.
  unfold dotp, mv, transp.
  transitivity (sum_f_R0 (fun i => sum_f_R0 (fun j => x i * M i j * y j) n) n).
  - apply sum_f_R0_ext. intros i _.
    rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros j _. ring.
  - rewrite sum_f_R0_swap.
    apply sum_f_R0_ext. intros j _.
    rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros i _. ring.
Qed.

Lemma qform_transp (M : nat -> nat -> R) (x : nat -> R) :
  qform (transp M) x = qform M x.
Proof. unfold qform. rewrite <- (dotp_mv_transp M x x). reflexivity. Qed.

(* ---- unweighted discrete Cauchy-Schwarz ---- *)

Lemma quad_in_t_nonneg (x y : nat -> R) (t : R) :
  0 <= nsq x - 2 * t * dotp x y + t * t * nsq y.
Proof.
  unfold nsq, dotp.
  replace (sum_f_R0 (fun i => x i * x i) n - 2 * t * sum_f_R0 (fun i => x i * y i) n
           + t * t * sum_f_R0 (fun i => y i * y i) n)
    with (sum_f_R0 (fun i => (x i - t * y i) * (x i - t * y i)) n).
  - induction n as [|k IH]; simpl.
    + apply Rle_0_sqr.
    + apply Rplus_le_le_0_compat; [apply IH | apply Rle_0_sqr].
  - rewrite <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_minus.
    rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros i _. nra.
Qed.

Theorem cauchy_schwarz (x y : nat -> R) : dotp x y * dotp x y <= nsq x * nsq y.
Proof.
  destruct (Req_dec (nsq y) 0) as [Hy0 | Hy0].
  - rewrite (nsq_zero_dotp_zero x y Hy0), Hy0. nra.
  - assert (Hypos : 0 < nsq y) by (pose proof (nsq_nonneg y); lra).
    pose proof (quad_in_t_nonneg x y (dotp x y / nsq y)) as H.
    apply (Rmult_le_compat_r (nsq y)) in H; [ | lra].
    field_simplify in H; nra.
Qed.

(* ---- opnorm2_le corollary: bound on the (possibly asymmetric)
   quadratic form x . (M x) via the operator-norm bound on M ---- *)

Lemma qform_bound_from_opnorm (M : nat -> nat -> R) (b : R)
  (Hb : 0 <= b) (HM : opnorm2_le M (b * b)) (x : nat -> R) :
  - (b * nsq x) <= qform M x <= b * nsq x.
Proof.
  unfold qform.
  pose proof (cauchy_schwarz x (mv M x)) as HCS.
  pose proof (HM x) as Hop.
  assert (Hsq : dotp x (mv M x) * dotp x (mv M x) <= (b * nsq x) * (b * nsq x)).
  { apply (Rle_trans _ (nsq x * nsq (mv M x))); [exact HCS |].
    apply (Rle_trans _ (nsq x * (b * b * nsq x))).
    - apply Rmult_le_compat_l; [apply nsq_nonneg | exact Hop].
    - nra. }
  assert (Hbx : 0 <= b * nsq x) by (apply Rmult_le_pos; [exact Hb | apply nsq_nonneg]).
  nra.
Qed.

(* cross-term bound: |x . (M y)| <= opA * (nsq x + nsq y) / 2, squared
   form (sqrt-free), used for Bendixson's imaginary-part bound below. *)
Lemma cross_bound_from_opnorm (M : nat -> nat -> R) (opM : R)
  (Hop : 0 <= opM) (HM : opnorm2_le M (opM * opM)) (x y : nat -> R) :
  4 * (dotp y (mv M x)) * (dotp y (mv M x)) <= opM * opM * (nsq x + nsq y) * (nsq x + nsq y).
Proof.
  pose proof (cauchy_schwarz y (mv M x)) as HCS.
  pose proof (HM x) as Hop_x.
  assert (H1 : dotp y (mv M x) * dotp y (mv M x) <= nsq y * (opM * opM * nsq x)).
  { apply (Rle_trans _ (nsq y * nsq (mv M x))); [exact HCS |].
    apply Rmult_le_compat_l; [apply nsq_nonneg | exact Hop_x]. }
  assert (H2 : 4 * (nsq x * nsq y) <= (nsq x + nsq y) * (nsq x + nsq y))
    by (pose proof (Rle_0_sqr (nsq x - nsq y)); unfold Rsqr in *; nra).
  nra.
Qed.

(* helper: mv/dotp are pointwise-extensional in the matrix argument *)
Lemma mv_ext_matrix (M1 M2 : nat -> nat -> R) (x : nat -> R) (i : nat) :
  (forall j, M1 i j = M2 i j) -> mv M1 x i = mv M2 x i.
Proof. intros H. unfold mv. apply sum_f_R0_ext. intros j _. rewrite H. reflexivity. Qed.

Lemma dotp_ext_matrix (x y : nat -> R) (M1 M2 : nat -> nat -> R) :
  (forall i, forall j, M1 i j = M2 i j) -> dotp y (mv M1 x) = dotp y (mv M2 x).
Proof.
  intros H. unfold dotp. apply sum_f_R0_ext. intros i _.
  rewrite (mv_ext_matrix M1 M2 x i (H i)). reflexivity.
Qed.

(* ---- general qform linearity in the matrix argument, and the
   symmetrization identity x.(Mx) = x.(sym(M)x) -- needed to split a
   quadratic form across a matrix sum without assuming any symmetry. ---- *)

Lemma qform_add (M1 M2 : nat -> nat -> R) (x : nat -> R) :
  qform (fun i j => M1 i j + M2 i j) x = qform M1 x + qform M2 x.
Proof.
  unfold qform, dotp, mv.
  rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros i _.
  rewrite <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_plus.
  apply sum_f_R0_ext. intros j _. ring.
Qed.

Lemma qform_scal (c : R) (M : nat -> nat -> R) (x : nat -> R) :
  qform (fun i j => c * M i j) x = c * qform M x.
Proof.
  unfold qform, dotp, mv.
  rewrite <- sum_f_R0_scal. apply sum_f_R0_ext. intros i _.
  rewrite <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_scal.
  apply sum_f_R0_ext. intros j _. ring.
Qed.

Lemma qform_ext_matrix (M1 M2 : nat -> nat -> R) (x : nat -> R) :
  (forall i j, M1 i j = M2 i j) -> qform M1 x = qform M2 x.
Proof. intros H. unfold qform. apply dotp_ext_matrix. exact H. Qed.

Lemma qform_symmetrize (M : nat -> nat -> R) (x : nat -> R) :
  qform (fun i j => (M i j + M j i) / 2) x = qform M x.
Proof.
  rewrite (qform_ext_matrix (fun i j => (M i j + M j i) / 2)
             (fun i j => (1/2) * (M i j + transp M i j)) x).
  - rewrite (qform_scal (1/2) (fun i j => M i j + transp M i j) x).
    rewrite (qform_add M (transp M) x).
    rewrite (qform_transp M x). lra.
  - intros i j. unfold transp. nra.
Qed.

(* the operator-norm bound "survives" taking the antisymmetric half:
   ||(1/2)(M - M^T)||_2 <= ||M||_2. Needed to instantiate Bendixson's
   imaginary-part bound at Proposicion 11's A := (1/2)(Sigma-Sigma^T)
   without a separate general "||M^T||=||M||" lemma -- proved directly
   via a self-referential Cauchy-Schwarz squeeze (sqrt-free, same style
   as qform_bound_from_opnorm above). *)
Lemma opnorm2_le_antisym_half (M : nat -> nat -> R) (B : R)
  (Hb : 0 <= B) (HM : opnorm2_le M B) (x : nat -> R) :
  nsq (mv (fun i j => (M i j - M j i) / 2) x) <= B * nsq x.
Proof.
  set (w := mv (fun i j => (M i j - M j i) / 2) x).
  assert (Hw_split : dotp w w = (dotp w (mv M x) - dotp x (mv M w)) / 2).
  { assert (Hw_eq : forall i, w i = (mv M x i - mv (transp M) x i) / 2).
    { intro i. unfold w, mv, transp.
      induction n as [|k IH]; simpl; nra. }
    assert (Hstep : dotp w w = dotp w (mv M x) / 2 - dotp w (mv (transp M) x) / 2).
    { unfold dotp at 1.
      rewrite (sum_f_R0_ext (fun i => w i * w i)
        (fun i => w i * ((mv M x i - mv (transp M) x i) / 2)) n)
        by (intros i _; rewrite (Hw_eq i); ring).
      unfold dotp. induction n as [|k IH]; simpl; nra. }
    rewrite Hstep. rewrite (dotp_mv_transp M x w). lra. }
  assert (HL_nonneg : 0 <= dotp w w) by (apply nsq_nonneg).
  assert (Hp2 : (dotp w (mv M x)) * (dotp w (mv M x)) <= dotp w w * (B * nsq x)).
  { apply (Rle_trans _ (nsq w * nsq (mv M x))); [apply cauchy_schwarz |].
    apply Rmult_le_compat_l; [apply nsq_nonneg | apply HM]. }
  assert (Hq2 : (dotp x (mv M w)) * (dotp x (mv M w)) <= nsq x * (B * dotp w w)).
  { apply (Rle_trans _ (nsq x * nsq (mv M w))); [apply cauchy_schwarz |].
    apply Rmult_le_compat_l; [apply nsq_nonneg | apply HM]. }
  unfold nsq at 1.
  destruct (Req_dec (dotp w w) 0) as [HL0 | HLpos].
  - rewrite HL0. apply Rmult_le_pos; [exact Hb | apply nsq_nonneg].
  - assert (HLstrict : 0 < dotp w w) by lra.
    assert (Hw_sq : 4 * (dotp w w) * (dotp w w)
                   = (dotp w (mv M x)) * (dotp w (mv M x))
                     - 2 * (dotp w (mv M x)) * (dotp x (mv M w))
                     + (dotp x (mv M w)) * (dotp x (mv M w)))
      by (rewrite Hw_split; field).
    assert (Hsq : dotp w w * dotp w w <= dotp w w * (B * nsq x)) by nra.
    apply (Rmult_le_reg_l (dotp w w)); [exact HLstrict | exact Hsq].
Qed.

End VectorAlgebra.

(* ==================================================================== *)
(* Bendixson's inequality, general dimension: for J = S + A (S           *)
(* symmetric, A antisymmetric) and an eigenpair lambda = a+bi,           *)
(* v = x+yi (Jv = lambda v, taken as hypothesis), a is bounded by S's     *)
(* quadratic-form range and b by A's operator norm.                      *)
(* ==================================================================== *)

Section Bendixson.

Variable n : nat.
Variable S A : nat -> nat -> R.
Hypothesis HS_sym : forall i j, S i j = S j i.
Hypothesis HA_antisym : forall i j, A i j = - A j i.

Definition J (i j : nat) : R := S i j + A i j.

Lemma transp_S_eq : forall i j, transp S i j = S i j.
Proof. intros i j. unfold transp. symmetry. apply HS_sym. Qed.

Lemma transp_A_eq : forall i j, transp A i j = - A i j.
Proof. intros i j. unfold transp. apply HA_antisym. Qed.

Lemma mv_neg (M : nat -> nat -> R) (x : nat -> R) (i : nat) :
  mv n (fun a b => - M a b) x i = - mv n M x i.
Proof.
  unfold mv. rewrite <- (sum_f_R0_opp (fun j => M i j * x j) n).
  apply sum_f_R0_ext. intros j _. ring.
Qed.

Lemma dotp_mv_neg (M : nat -> nat -> R) (x y : nat -> R) :
  dotp n x (mv n (fun a b => - M a b) y) = - dotp n x (mv n M y).
Proof.
  unfold dotp. rewrite <- (sum_f_R0_opp (fun i => x i * mv n M y i) n).
  apply sum_f_R0_ext. intros i _. rewrite mv_neg. ring.
Qed.

(* x . (A x) = 0 for any antisymmetric A -- the algebraic reason A never
   contributes to a quadratic form. *)
Lemma qform_antisym_zero (x : nat -> R) : qform n A x = 0.
Proof.
  assert (H1 : qform n (transp A) x = qform n A x) by apply qform_transp.
  assert (Heq : forall i j, transp A i j = (fun a b => - A a b) i j)
    by (intros i j; apply transp_A_eq).
  assert (H2 : qform n (transp A) x = - qform n A x).
  { unfold qform. rewrite (dotp_ext_matrix n x x (transp A) (fun a b => - A a b) Heq).
    apply dotp_mv_neg. }
  lra.
Qed.

Variables a b : R.
Variables x y : nat -> R.

Hypothesis Hre : forall i, mv n J x i = a * x i - b * y i.
Hypothesis Him : forall i, mv n J y i = b * x i + a * y i.
Hypothesis Hxy_pos : 0 < nsq n x + nsq n y.

Variables lam_min_S lam_max_S : R.
Hypothesis HS_lb : forall v, lam_min_S * nsq n v <= qform n S v.
Hypothesis HS_ub : forall v, qform n S v <= lam_max_S * nsq n v.

Variable opA : R.
Hypothesis HopA_nonneg : 0 <= opA.
Hypothesis HA_opnorm : opnorm2_le n A (opA * opA).

Lemma qform_J_split (v : nat -> R) : qform n J v = qform n S v + qform n A v.
Proof.
  unfold qform, J, dotp, mv.
  rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros i _.
  rewrite <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_plus.
  apply sum_f_R0_ext. intros j _. ring.
Qed.

Theorem bendixson_real_part :
  lam_min_S * (nsq n x + nsq n y) <= a * (nsq n x + nsq n y) <= lam_max_S * (nsq n x + nsq n y).
Proof.
  assert (Hqx : qform n J x = a * nsq n x - b * dotp n x y).
  { unfold qform, dotp. rewrite (sum_f_R0_ext (fun i => x i * mv n J x i)
      (fun i => x i * (a * x i - b * y i))).
    - unfold nsq, dotp. rewrite <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_minus.
      apply sum_f_R0_ext. intros i _. ring.
    - intros i _. rewrite Hre. ring. }
  assert (Hqy : qform n J y = a * nsq n y + b * dotp n y x).
  { unfold qform, dotp. rewrite (sum_f_R0_ext (fun i => y i * mv n J y i)
      (fun i => y i * (b * x i + a * y i))).
    - unfold nsq, dotp. rewrite <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_plus.
      apply sum_f_R0_ext. intros i _. ring.
    - intros i _. rewrite Him. ring. }
  assert (Hdotp_sym : dotp n y x = dotp n x y) by apply dotp_sym.
  assert (Hqxy_sum : qform n J x + qform n J y = a * (nsq n x + nsq n y))
    by (rewrite Hqx, Hqy, Hdotp_sym; ring).
  assert (Hsplit_x := qform_J_split x).
  assert (Hsplit_y := qform_J_split y).
  assert (HAx0 := qform_antisym_zero x).
  assert (HAy0 := qform_antisym_zero y).
  assert (Hsum : a * (nsq n x + nsq n y) = qform n S x + qform n S y) by lra.
  assert (Hmin : lam_min_S * (nsq n x + nsq n y) = lam_min_S * nsq n x + lam_min_S * nsq n y)
    by ring.
  assert (Hmax : lam_max_S * (nsq n x + nsq n y) = lam_max_S * nsq n x + lam_max_S * nsq n y)
    by ring.
  pose proof (HS_lb x). pose proof (HS_lb y). pose proof (HS_ub x). pose proof (HS_ub y).
  lra.
Qed.

Theorem bendixson_imag_part : - opA <= b <= opA.
Proof.
  (* compute x.(Jy) - y.(Jx) two ways: directly from Hre/Him, and via the
     S+A split (S-terms cancel by symmetry, A-terms give the cross bound) *)
  assert (HxJy : dotp n x (mv n J y) = b * nsq n x + a * dotp n x y).
  { unfold dotp. rewrite (sum_f_R0_ext (fun i => x i * mv n J y i)
      (fun i => x i * (b * x i + a * y i))).
    - unfold nsq, dotp.
      rewrite <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_plus.
      apply sum_f_R0_ext. intros i _. ring.
    - intros i _. rewrite Him. ring. }
  assert (HyJx : dotp n y (mv n J x) = a * dotp n y x - b * nsq n y).
  { unfold dotp. rewrite (sum_f_R0_ext (fun i => y i * mv n J x i)
      (fun i => y i * (a * x i - b * y i))).
    - unfold nsq, dotp.
      rewrite <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_minus.
      apply sum_f_R0_ext. intros i _. ring.
    - intros i _. rewrite Hre. ring. }
  assert (Hdotp_sym2 : dotp n y x = dotp n x y) by apply dotp_sym.
  assert (Hcross2 : dotp n x (mv n J y) - dotp n y (mv n J x) = b * (nsq n x + nsq n y))
    by (rewrite HxJy, HyJx, Hdotp_sym2; ring).
  assert (HeqS : forall i j, transp S i j = S i j) by (intros i j; apply transp_S_eq).
  assert (HSzero : dotp n x (mv n S y) = dotp n y (mv n S x)).
  { rewrite (dotp_mv_transp n S x y). rewrite (dotp_ext_matrix n x y (transp S) S HeqS).
    reflexivity. }
  assert (HJ_as_SA_x : dotp n x (mv n J y) = dotp n x (mv n S y) + dotp n x (mv n A y)).
  { unfold J, dotp, mv. rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros i _.
    rewrite <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_plus.
    apply sum_f_R0_ext. intros j _. ring. }
  assert (HJ_as_SA_y : dotp n y (mv n J x) = dotp n y (mv n S x) + dotp n y (mv n A x)).
  { unfold J, dotp, mv. rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros i _.
    rewrite <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_scal, <- sum_f_R0_plus.
    apply sum_f_R0_ext. intros j _. ring. }
  assert (HeqA : forall i j, transp A i j = (fun a b => - A a b) i j)
    by (intros i j; apply transp_A_eq).
  assert (HAcross : dotp n x (mv n A y) = - dotp n y (mv n A x)).
  { rewrite (dotp_mv_transp n A x y).
    rewrite (dotp_ext_matrix n x y (transp A) (fun a b => - A a b) HeqA).
    apply dotp_mv_neg. }
  assert (Hb2 : b * (nsq n x + nsq n y) = -2 * dotp n y (mv n A x)) by lra.
  pose proof (cross_bound_from_opnorm n A opA HopA_nonneg HA_opnorm x y) as Hcb.
  assert (Hb_sq : b * b * ((nsq n x + nsq n y) * (nsq n x + nsq n y))
                  <= opA * opA * ((nsq n x + nsq n y) * (nsq n x + nsq n y))) by nra.
  assert (Hpos2 : 0 < (nsq n x + nsq n y) * (nsq n x + nsq n y)) by nra.
  assert (Hb_sq2 : b * b <= opA * opA).
  { apply (Rmult_le_reg_r ((nsq n x + nsq n y) * (nsq n x + nsq n y))); [exact Hpos2 | nra]. }
  nra.
Qed.

End Bendixson.

(* ==================================================================== *)
(* Weyl-style positive-definiteness certificate (Proposicion 11(iii)):   *)
(* lambda_min(H) > ||Sigma||_2 ==> H + (Sigma+Sigma^T)/2 is positive     *)
(* definite. Needs only quadratic forms, no eigenvalues.                *)
(* ==================================================================== *)

Section Weyl.

Variable n : nat.
Variable H Sig : nat -> nat -> R.
Variable c b : R.
Hypothesis Hc_lb : forall x, c * nsq n x <= qform n H x.
Hypothesis Hb_nonneg : 0 <= b.
Hypothesis HSig_opnorm : opnorm2_le n Sig (b * b).
Hypothesis Hcb : b < c.

Definition Ssym (i j : nat) : R := H i j + (Sig i j + Sig j i) / 2.

Theorem weyl_positive_definite (x : nat -> R) (Hx : nsq n x <> 0) :
  0 < qform n Ssym x.
Proof.
  assert (Hnsq_pos : 0 < nsq n x) by (pose proof (nsq_nonneg n x); lra).
  assert (Hsplit : qform n Ssym x = qform n H x + dotp n x (mv n Sig x)).
  { unfold Ssym.
    rewrite (qform_add n H (fun i j => (Sig i j + Sig j i) / 2) x).
    rewrite (qform_symmetrize n Sig x).
    unfold qform. reflexivity. }
  pose proof (qform_bound_from_opnorm n Sig b Hb_nonneg HSig_opnorm x) as Hbnd.
  unfold qform in Hbnd.
  pose proof (Hc_lb x) as Hclb.
  nra.
Qed.

End Weyl.

(* ==================================================================== *)
(* Direct instantiation for Proposicion 11 (H symmetric, Sigma general,  *)
(* J := H + Sigma): the connecting tissue that lets bendixson_imag_part  *)
(* and weyl_positive_definite above be invoked AS (ii)/(iii), without    *)
(* redundantly re-deriving Bendixson/Weyl's own general statements.      *)
(* (i) (A := (1/2)(Sigma-Sigma^T), H contributes nothing) is exactly the *)
(* definitional choice of prop10_A below -- not a separate theorem,      *)
(* since that IS what "A :=" means; prop10_J_eq records that J = S + A   *)
(* for this choice, closing the loop back to Bendixson's own J = S + A.  *)
(* ==================================================================== *)

Section RetroalimentacionPura.

Variable n : nat.
Variable H Sig : nat -> nat -> R.
Hypothesis HH_sym : forall i j, H i j = H j i.

Definition prop10_S (i j : nat) : R := H i j + (Sig i j + Sig j i) / 2.
Definition prop10_A (i j : nat) : R := (Sig i j - Sig j i) / 2.
Definition prop10_J (i j : nat) : R := H i j + Sig i j.

Lemma prop10_S_sym : forall i j, prop10_S i j = prop10_S j i.
Proof. intros i j. unfold prop10_S. rewrite HH_sym. lra. Qed.

Lemma prop10_A_antisym : forall i j, prop10_A i j = - prop10_A j i.
Proof. intros i j. unfold prop10_A. lra. Qed.

Lemma prop10_J_eq : forall i j, prop10_J i j = prop10_S i j + prop10_A i j.
Proof. intros i j. unfold prop10_J, prop10_S, prop10_A. lra. Qed.

Variable opSig : R.
Hypothesis HopSig_nonneg : 0 <= opSig.
Hypothesis HSig_opnorm : opnorm2_le n Sig (opSig * opSig).

(* the last remaining gap this project's own coq-verification-table.md
   flagged for Proposicion 11(ii): ||A||_2 <= ||Sigma||_2 for
   A := (1/2)(Sigma - Sigma^T), now closed via opnorm2_le_antisym_half. *)
Lemma prop10_A_opnorm : opnorm2_le n prop10_A (opSig * opSig).
Proof.
  exact (opnorm2_le_antisym_half n Sig (opSig * opSig)
           (Rmult_le_pos _ _ HopSig_nonneg HopSig_nonneg) HSig_opnorm).
Qed.

(* Proposicion 11(iii)'s stability certificate, with H's own quadratic-form
   lower bound c and Sigma's operator-norm bound opSig playing exactly the
   roles the paper's statement gives them ("lambda_min(H) > ||Sigma||_2"). *)
Variable c : R.
Hypothesis Hc_lb : forall x, c * nsq n x <= qform n H x.
Hypothesis Hcb : opSig < c.

Theorem prop10_iii_stable (x : nat -> R) (Hx : nsq n x <> 0) :
  0 < qform n prop10_S x.
Proof. exact (weyl_positive_definite n H Sig c opSig Hc_lb HopSig_nonneg HSig_opnorm Hcb x Hx). Qed.

End RetroalimentacionPura.
