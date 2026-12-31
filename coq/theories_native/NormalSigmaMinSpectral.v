(** * A normal matrix: operator norm and least singular value by the spectral radius

    For a real matrix D of size k+1 with D D^T = D^T D, let r >= 0 bound the
    modulus of every complex eigenvalue of D (r is any bound above rho(D)).
    Then, for every real vector y,

      - |D y|^2 <= r^2 |y|^2, so ||D||_2 <= rho(D)        (normal_opnorm_spectral);
      - (1 - r)^2 |y|^2 <= |(I - D) y|^2 when r <= 1,
        so sigma_min(I - D) >= 1 - rho(D)                   (normal_sigma_min_spectral).

    Both are stated on nat-indexed vectors and finite sums over 0..k:
    |y|^2, (D y)_i and ((I - D) y)_i are [nsm_nsq], [nsm_mv], [nsm_imv]; the
    normality D D^T = D^T D is written entrywise; and "every complex eigenvalue
    has modulus at most r" is written by real and imaginary parts: whenever
    D u = a u - b w and D w = b u + a w with u, w not both zero (that is,
    D (u + i w) = (a + i b)(u + i w)), then a^2 + b^2 <= r^2.

    Route. Over C, mathcomp's unitary diagonalization of a normal matrix
    ([orthomx_spectralP]) writes A = P^-1 diag(s) P with P unitary. With
    y = x P-adjoint, x A = y diag(s) P and x (1 - A) = y diag(1 - s) P, and P
    preserves the Hermitian norm, so

      |x A|^2       = sum_j |y_j|^2 |s_j|^2       <= r^2 |x|^2,
      |x (1 - A)|^2 = sum_j |y_j|^2 |1 - s_j|^2   >= (1 - r)^2 |x|^2,

    since |1 - s_j| >= 1 - |s_j| >= 1 - r >= 0 ([nsm_opnorm_C],
    [nsm_sigma_min_C]; more generally any c <= min_j |1 - s_j| works,
    [nsm_sigma_min_gen], and the j-th row of P attains |1 - s_j|,
    [nsm_sigma_attained], so sigma_min(1 - A) = min_j |1 - s_j| over C). The
    entries s_j are eigenvalues: the j-th row of P is an eigenvector
    ([nsm_eigen_row]). A real D embeds in C, real vectors keep their norm
    there ([nsm_real_opnorm], [nsm_real_sigma_min]). The column action
    y |-> D y is the row action by D^T ([nsm_Mt]), which is normal when D is,
    and a complex row eigenvector of D^T splits into the real pair (u, w) of
    the hypothesis ([nsm_Mt_spec]).

    Normality carries weight ([normality_is_needed]): the nilpotent
    D = [[0, 1], [0, 0]] has every complex eigenvalue equal to 0, is not
    normal, and |(I - D) y|^2 = 1 < 2 = |y|^2 at y = (1, 1), so the margin
    1 - rho(D) = 1 fails.

    Axioms (Print Assumptions normal_sigma_min_spectral): those of Coq's
    classical reals (sig_not_dec, sig_forall_dec) and of mathcomp's Rstruct
    (functional_extensionality_dep, epsilon_statement).

    REQUIRES the native Coq + mathcomp toolchain (opam switch libertad-coq);
    does not compile under check.sh (jsCoq/WASM). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra spectral sesquilinear.
From mathcomp.real_closed Require Import complex.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals Lra.

Import GRing.Theory Num.Theory Order.Theory.
Local Open Scope ring_scope.
Local Open Scope sesquilinear_scope.

Section NormalCore.

Variable k : nat.
Local Notation n := k.+1.
Local Notation C := R[i].

Variable A : 'M[C]_n.
Hypothesis A_normal : A \is normalmx.
Variable r : R.
Hypothesis Hspec : forall (a : C) (v : 'rV[C]_n), v != 0 -> v *m A = a *: v -> `|a| <= r%:C%C.

Local Notation P := (spectralmx A).
Local Notation s := (spectral_diag A).

Lemma nsm_A_eq : A = invmx P *m diag_mx s *m P.
Proof. exact/orthomx_spectralP. Qed.

Lemma nsm_PPt : P *m P^t* = 1%:M.
Proof. by apply/unitarymxP; exact: spectral_unitarymx. Qed.

Lemma nsm_PtP : P^t* *m P = 1%:M.
Proof. exact: mulmx1C nsm_PPt. Qed.

Lemma nsm_invP : invmx P = P^t*.
Proof. exact/invmx_unitary/spectral_unitarymx. Qed.

Lemma nsm_eigen_row j : row j P *m A = s 0 j *: row j P.
Proof.
have HPu : P \in unitmx := spectral_unit A.
have -> : row j P *m A = row j P *m (invmx P *m diag_mx s *m P) by rewrite -nsm_A_eq.
by rewrite -row_mul !mulmxA (mulmxV HPu) mul1mx row_mul row_diag_mx -scalemxAl -rowE.
Qed.

Lemma nsm_row_neq0 j : row j P != 0.
Proof.
apply/eqP => H.
have := congr1 (fun M => M *m P^t*) H.
rewrite mul0mx -row_mul nsm_PPt row1 => /matrixP /(_ 0 j).
by rewrite !mxE !eqxx /= => /eqP; rewrite oner_eq0.
Qed.

Lemma nsm_s_le j : `|s 0 j| <= r%:C%C.
Proof. exact: Hspec (nsm_row_neq0 j) (nsm_eigen_row j). Qed.

(* the squared Hermitian norm of a row vector *)
Definition nsm_nrm (x : 'rV[C]_n) : C := (x *m x^t*) 0 0.

Lemma nsm_nrmE x : nsm_nrm x = \sum_j x 0 j * (x 0 j)^*.
Proof. by rewrite /nsm_nrm mxE; apply: eq_bigr => j _; rewrite !mxE. Qed.

Lemma nsm_adjM (m1 m2 m3 : nat) (X : 'M[C]_(m1, m2)) (Y : 'M[C]_(m2, m3)) :
  (X *m Y)^t* = Y^t* *m X^t*.
Proof. by rewrite trmx_mul map_mxM. Qed.

Lemma nsm_nrm_P (z : 'rV[C]_n) : nsm_nrm (z *m P) = nsm_nrm z.
Proof. by rewrite /nsm_nrm nsm_adjM mulmxA -(mulmxA z) nsm_PPt mulmx1. Qed.

Lemma nsm_nrm_Pt (z : 'rV[C]_n) : nsm_nrm (z *m P^t*) = nsm_nrm z.
Proof. by rewrite /nsm_nrm nsm_adjM trmxCK mulmxA -(mulmxA z) nsm_PtP mulmx1. Qed.

(* the change of coordinates: with y = x P-adjoint, x A = y diag(s) P and x = y P *)
Lemma nsm_xA (x : 'rV[C]_n) : x *m A = (x *m P^t*) *m diag_mx s *m P.
Proof. by rewrite {1}nsm_A_eq nsm_invP !mulmxA. Qed.

Lemma nsm_x (x : 'rV[C]_n) : x = (x *m P^t*) *m P.
Proof. by rewrite -mulmxA nsm_PtP mulmx1. Qed.

Lemma nsm_term (u t : C) : (u * t) * (u * t)^* = (u * u^*) * `|t| ^+ 2.
Proof. by rewrite normCK rmorphM mulrACA. Qed.

(* the operator norm is the spectral radius: |x A|^2 <= r^2 |x|^2 *)
Theorem nsm_opnorm_C (x : 'rV[C]_n) : nsm_nrm (x *m A) <= (r ^+ 2)%:C%C * nsm_nrm x.
Proof.
set y := x *m P^t*.
rewrite nsm_xA -/y nsm_nrm_P -[in X in _ <= _ * X](nsm_nrm_Pt x) -/y.
rewrite !nsm_nrmE mulr_sumr; apply: ler_sum => j _.
rewrite mul_mx_diag mxE nsm_term mulrC.
apply: ler_wpM2r; first exact: mul_conjC_ge0.
rewrite rmorphXn /=.
apply: lerXn2r; [by rewrite nnegrE | | exact: nsm_s_le].
by rewrite nnegrE; apply: le_trans (nsm_s_le j).
Qed.

(* the least singular value of 1 - A is at least any c below every |1 - s_j| *)
Theorem nsm_sigma_min_gen (c : R) (x : 'rV[C]_n) : 0 <= c ->
  (forall j, c%:C%C <= `|1 - s 0 j|) ->
  ((c ^+ 2)%:C%C * nsm_nrm x) <= nsm_nrm (x - x *m A).
Proof.
move=> Hc0 Hc.
set y := x *m P^t*.
have -> : x - x *m A = (y - y *m diag_mx s) *m P.
  by rewrite mulmxBl -nsm_x nsm_xA.
rewrite nsm_nrm_P -[in X in _ * X <= _](nsm_nrm_Pt x) -/y.
rewrite !nsm_nrmE mulr_sumr; apply: ler_sum => j _.
have -> : (y - y *m diag_mx s) 0 j = y 0 j * (1 - s 0 j).
  by rewrite mul_mx_diag !mxE mulrBr mulr1.
rewrite nsm_term [X in X <= _]mulrC.
apply: ler_wpM2l; first exact: mul_conjC_ge0.
rewrite rmorphXn /=.
apply: lerXn2r; [by rewrite nnegrE ler0c | | exact: Hc].
by rewrite nnegrE; apply: le_trans (Hc j); rewrite ler0c.
Qed.

(* with every |s_j| <= r <= 1, the margin is 1 - r *)
Theorem nsm_sigma_min_C (x : 'rV[C]_n) : r <= 1 ->
  (((1 - r) ^+ 2)%:C%C * nsm_nrm x) <= nsm_nrm (x - x *m A).
Proof.
move=> Hr1; apply: nsm_sigma_min_gen; first by rewrite subr_ge0.
move=> j.
have Hd := lerB_dist (1 : C) (s 0 j).
rewrite normr1 in Hd.
apply: le_trans Hd.
by rewrite rmorphB /= lerD2l lerN2; exact: nsm_s_le.
Qed.

(* the bound is attained: the j-th row of P is a unit vector on which
   |x - x A|^2 = |1 - s_j|^2, so sigma_min(1 - A) = min_j |1 - s_j| *)
Lemma nsm_row_unit j : nsm_nrm (row j P) = 1.
Proof.
rewrite rowE nsm_nrm_P /nsm_nrm.
have -> : (delta_mx 0 j : 'rV[C]_n)^t* = delta_mx j 0.
  by apply/matrixP => a b; rewrite !mxE conjC_nat andbC.
by rewrite mul_delta_mx mxE !eqxx.
Qed.

Lemma nsm_nrmZ (c : C) (v : 'rV[C]_n) : nsm_nrm (c *: v) = `|c| ^+ 2 * nsm_nrm v.
Proof.
rewrite /nsm_nrm linearZ /= map_mxZ -scalemxAl -scalemxAr !mxE normCK.
by rewrite mulrA.
Qed.

Theorem nsm_sigma_attained j :
  nsm_nrm (row j P - row j P *m A) = `|1 - s 0 j| ^+ 2 * nsm_nrm (row j P).
Proof.
rewrite nsm_eigen_row.
have -> : row j P - s 0 j *: row j P = (1 - s 0 j) *: row j P.
  by rewrite scalerBl scale1r.
exact: nsm_nrmZ.
Qed.

End NormalCore.

(* ---- a real normal matrix, embedded in C ---- *)

Section RealNormal.

Variable k : nat.
Local Notation n := k.+1.
Local Notation C := R[i].

Variable D : 'M[R]_n.
Hypothesis D_normal : D *m D^T = D^T *m D.
Variable r : R.
Local Notation Dc := (map_mx (real_complex R) D).
Hypothesis Hspec : forall (a : C) (v : 'rV[C]_n), v != 0 -> v *m Dc = a *: v -> `|a| <= r%:C%C.

Lemma nsm_adj_real (m1 m2 : nat) (X : 'M[R]_(m1, m2)) :
  (map_mx (real_complex R) X)^t* = map_mx (real_complex R) X^T.
Proof.
apply/matrixP => i j; rewrite !mxE; apply: conj_Creal; apply/complex_realP.
by exists (X j i).
Qed.

Lemma nsm_Dc_normal : Dc \is normalmx.
Proof. by apply/normalmxP; rewrite nsm_adj_real -!map_mxM D_normal. Qed.

Lemma nsm_nrm_real (x : 'rV[R]_n) :
  @nsm_nrm k (map_mx (real_complex R) x) = ((x *m x^T) 0 0)%:C%C.
Proof. by rewrite /nsm_nrm nsm_adj_real -map_mxM mxE. Qed.

(* the operator norm of a real normal matrix is at most its spectral radius *)
Theorem nsm_real_opnorm (x : 'rV[R]_n) :
  (x *m D *m (x *m D)^T) 0 0 <= r ^+ 2 * (x *m x^T) 0 0.
Proof.
rewrite -lecR rmorphM /= -!nsm_nrm_real map_mxM.
exact: (@nsm_opnorm_C k Dc nsm_Dc_normal r Hspec).
Qed.

(* the least singular value of I - D is at least 1 - rho(D) *)
Theorem nsm_real_sigma_min (x : 'rV[R]_n) : r <= 1 ->
  (1 - r) ^+ 2 * (x *m x^T) 0 0 <= ((x - x *m D) *m (x - x *m D)^T) 0 0.
Proof.
move=> Hr1.
rewrite -lecR rmorphM /= -!nsm_nrm_real map_mxB map_mxM.
exact: (@nsm_sigma_min_C k Dc nsm_Dc_normal r Hspec _ Hr1).
Qed.

End RealNormal.

(* ---- the same facts on nat-indexed vectors and finite sums 0..k ---- *)

Lemma nsm_sum_bridge (m : nat) (f : nat -> R) :
  sum_f_R0 f m = \sum_(i < m.+1) f i.
Proof.
elim: m => [|m IH] /=; first by rewrite big_ord1.
by rewrite big_ord_recr /= IH.
Qed.

Definition nsm_dotp (k : nat) (x y : nat -> R) : R := sum_f_R0 (fun i => Rmult (x i) (y i)) k.
Definition nsm_nsq (k : nat) (x : nat -> R) : R := nsm_dotp k x x.
Definition nsm_mv (k : nat) (M : nat -> nat -> R) (x : nat -> R) (i : nat) : R :=
  sum_f_R0 (fun j => Rmult (M i j) (x j)) k.
Definition nsm_imv (k : nat) (M : nat -> nat -> R) (y : nat -> R) (i : nat) : R :=
  Rminus (y i) (nsm_mv k M y i).

Lemma nsm_Re_sum (I : finType) (F : I -> R[i]) :
  complex.Re (\sum_i F i) = \sum_i complex.Re (F i).
Proof.
elim/big_rec2: _ => // i y1 y2 _ <-.
by case: (F i) => a b; case: y2 => c d.
Qed.

Lemma nsm_Im_sum (I : finType) (F : I -> R[i]) :
  complex.Im (\sum_i F i) = \sum_i complex.Im (F i).
Proof.
elim/big_rec2: _ => // i y1 y2 _ <-.
by case: (F i) => a b; case: y2 => c d.
Qed.

Section NatForm.

Variable k : nat.
Local Notation n := k.+1.
Local Notation C := R[i].
Variable Df : nat -> nat -> R.

(* D D^T = D^T D, entrywise *)
Hypothesis Df_normal : forall i j, (i <= k)%nat -> (j <= k)%nat ->
  sum_f_R0 (fun l => Rmult (Df i l) (Df j l)) k = sum_f_R0 (fun l => Rmult (Df l i) (Df l j)) k.

(* rho(D) <= r: every complex eigenpair D (u + i w) = (a + i b)(u + i w),
   written by real and imaginary parts, has a^2 + b^2 <= r^2 *)
Variable r : R.
Hypothesis Hr0 : Rle 0 r.
Hypothesis Hrho : forall (a b : R) (u w : nat -> R),
  Rlt 0 (Rplus (nsm_nsq k u) (nsm_nsq k w)) ->
  (forall i, (i <= k)%nat -> nsm_mv k Df u i = Rminus (Rmult a (u i)) (Rmult b (w i))) ->
  (forall i, (i <= k)%nat -> nsm_mv k Df w i = Rplus (Rmult b (u i)) (Rmult a (w i))) ->
  Rle (Rplus (Rmult a a) (Rmult b b)) (Rmult r r).

(* the row-vector matrix of x |-> D x is the transpose *)
Definition nsm_Mt : 'M[R]_n := \matrix_(i, j) Df j i.
Definition nsm_row (x : nat -> R) : 'rV[R]_n := \row_i x i.

Lemma nsm_Rmult : forall a b : R, Rmult a b = a * b.
Proof. by []. Qed.

Lemma nsm_mvE (x : nat -> R) (i : 'I_n) :
  nsm_mv k Df x i = (nsm_row x *m nsm_Mt) 0 i.
Proof.
rewrite /nsm_mv nsm_sum_bridge mxE.
by apply: eq_bigr => j _; rewrite !mxE nsm_Rmult mulrC.
Qed.

Lemma nsm_nsqE (x : nat -> R) : nsm_nsq k x = (nsm_row x *m (nsm_row x)^T) 0 0.
Proof.
rewrite /nsm_nsq /nsm_dotp nsm_sum_bridge mxE.
by apply: eq_bigr => i _; rewrite !mxE.
Qed.

Lemma nsm_Mt_normal : nsm_Mt *m nsm_Mt^T = nsm_Mt^T *m nsm_Mt.
Proof.
apply/matrixP => i j; rewrite !mxE.
have H := Df_normal i j (ltn_ord i) (ltn_ord j).
rewrite !nsm_sum_bridge in H.
under eq_bigr => l _ do rewrite !mxE.
under [RHS]eq_bigr => l _ do rewrite !mxE.
exact: esym H.
Qed.

Lemma nsm_Re_mul_real (z : C) (c : R) : complex.Re (z * c%:C%C) = complex.Re z * c.
Proof. by case: z => a b /=; rewrite mulr0 subr0. Qed.

Lemma nsm_Im_mul_real (z : C) (c : R) : complex.Im (z * c%:C%C) = complex.Im z * c.
Proof. by case: z => a b /=; rewrite mulr0 add0r. Qed.

Lemma nsm_Re_mul (a z : C) :
  complex.Re (a * z) = complex.Re a * complex.Re z - complex.Im a * complex.Im z.
Proof. by case: a => a1 a2; case: z => z1 z2. Qed.

Lemma nsm_Im_mul (a z : C) :
  complex.Im (a * z) = complex.Im a * complex.Re z + complex.Re a * complex.Im z.
Proof. by case: a => a1 a2; case: z => z1 z2 /=; rewrite addrC [a1 * _]mulrC [a2 * _]mulrC. Qed.

Local Notation Mtc := (map_mx (real_complex R) nsm_Mt).

(* a complex eigenpair of the row-vector matrix splits into the real pair of
   the hypothesis, so every complex eigenvalue has modulus at most r *)
Lemma nsm_Mt_spec (a : C) (v : 'rV[C]_n) : v != 0 -> v *m Mtc = a *: v -> `|a| <= r%:C%C.
Proof.
move=> Hv Heq.
pose u := fun i : nat => complex.Re (v 0 (inord i)).
pose w := fun i : nat => complex.Im (v 0 (inord i)).
have HRe : forall i : 'I_n, (nsm_row u *m nsm_Mt) 0 i = complex.Re ((v *m Mtc) 0 i).
  move=> i; rewrite !mxE nsm_Re_sum; apply: eq_bigr => j _.
  by rewrite !mxE nsm_Re_mul_real /u inord_val.
have HIm : forall i : 'I_n, (nsm_row w *m nsm_Mt) 0 i = complex.Im ((v *m Mtc) 0 i).
  move=> i; rewrite !mxE nsm_Im_sum; apply: eq_bigr => j _.
  by rewrite !mxE nsm_Im_mul_real /w inord_val.
have Hu : forall i, (i <= k)%nat ->
    nsm_mv k Df u i = Rminus (Rmult (complex.Re a) (u i)) (Rmult (complex.Im a) (w i)).
  move=> i Hi; pose i' : 'I_n := inord i.
  have Hii : (i' : nat) = i by rewrite inordK.
  rewrite -Hii nsm_mvE HRe Heq mxE nsm_Re_mul /u /w inord_val.
  by [].
have Hw : forall i, (i <= k)%nat ->
    nsm_mv k Df w i = Rplus (Rmult (complex.Im a) (u i)) (Rmult (complex.Re a) (w i)).
  move=> i Hi; pose i' : 'I_n := inord i.
  have Hii : (i' : nat) = i by rewrite inordK.
  rewrite -Hii nsm_mvE HIm Heq mxE nsm_Im_mul /u /w inord_val.
  by [].
have Hpos : Rlt 0 (Rplus (nsm_nsq k u) (nsm_nsq k w)).
  apply/RltP.
  have -> : Rplus (nsm_nsq k u) (nsm_nsq k w)
      = \sum_(i < n) (complex.Re (v 0 i) ^+ 2 + complex.Im (v 0 i) ^+ 2).
    rewrite /nsm_nsq /nsm_dotp !nsm_sum_bridge -big_split /=.
    by apply: eq_bigr => i _; rewrite /u /w inord_val !expr2.
  rewrite -ltcR rmorph_sum /=.
  under eq_bigr => i _ do rewrite add_Re2_Im2.
  have [j Hj] : exists j, v 0 j != 0 by apply/rV0Pn.
  rewrite (bigD1 j) //=.
  apply: ltr_wpDr.
  + by apply: sumr_ge0 => i _; rewrite exprn_ge0.
  + by rewrite exprn_gt0 // normr_gt0.
have Hab := Hrho (complex.Re a) (complex.Im a) u w Hpos Hu Hw.
have Hsq : `|a| ^+ 2 <= (r%:C%C) ^+ 2.
  rewrite -add_Re2_Im2 -rmorphXn lecR !expr2.
  by apply/RleP.
have Hn : `|a| \in Num.nneg by rewrite nnegrE normr_ge0.
have Hr : r%:C%C \in Num.nneg by rewrite nnegrE ler0c; apply/RleP.
have Hm := @ler_pXn2r C 2%N erefl _ _ Hn Hr.
by rewrite /= -Hm.
Qed.

Lemma nsm_Rminus (a b : R) : Rminus a b = a - b.
Proof. by []. Qed.

(* ||D||_2 <= rho(D) for a real normal D *)
Theorem normal_opnorm_spectral (y : nat -> R) :
  Rle (nsm_nsq k (nsm_mv k Df y)) (Rmult (Rmult r r) (nsm_nsq k y)).
Proof.
have Hrow : nsm_row (nsm_mv k Df y) = nsm_row y *m nsm_Mt.
  by apply/rowP => i; rewrite mxE nsm_mvE.
rewrite !nsm_nsqE Hrow !nsm_Rmult; apply/RleP.
rewrite -expr2.
exact: (@nsm_real_opnorm k nsm_Mt nsm_Mt_normal r nsm_Mt_spec (nsm_row y)).
Qed.

(* sigma_min(I - D) >= 1 - rho(D) for a real normal D with rho(D) <= 1 *)
Theorem normal_sigma_min_spectral (y : nat -> R) : Rle r 1 ->
  Rle (Rmult (Rmult (Rminus 1 r) (Rminus 1 r)) (nsm_nsq k y)) (nsm_nsq k (nsm_imv k Df y)).
Proof.
move=> /RleP Hr1.
have Hrow : nsm_row (nsm_imv k Df y) = nsm_row y - nsm_row y *m nsm_Mt.
  by apply/rowP => i; rewrite mxE /nsm_imv nsm_mvE !mxE.
rewrite !nsm_nsqE Hrow !nsm_Rmult nsm_Rminus; apply/RleP.
rewrite -expr2.
exact: (@nsm_real_sigma_min k nsm_Mt nsm_Mt_normal r nsm_Mt_spec (nsm_row y) Hr1).
Qed.

End NatForm.

(* ---- normality carries weight: a nilpotent matrix has spectral radius 0,
        and I - D still shrinks a vector ---- *)

Local Close Scope ring_scope.
Local Open Scope R_scope.

Definition nsm_nil (i j : nat) : R := if andb (Nat.eqb i 0) (Nat.eqb j 1) then 1 else 0.

Lemma nsm_nil_spectral_radius_zero (a b : R) (u w : nat -> R) :
  0 < nsm_nsq 1 u + nsm_nsq 1 w ->
  (forall i, (i <= 1)%nat -> nsm_mv 1 nsm_nil u i = a * u i - b * w i) ->
  (forall i, (i <= 1)%nat -> nsm_mv 1 nsm_nil w i = b * u i + a * w i) ->
  a * a + b * b <= 0 * 0.
Proof.
intros Hpos Hu Hw.
pose proof (Hu 0%nat isT) as Hu0. pose proof (Hu 1%nat isT) as Hu1.
pose proof (Hw 0%nat isT) as Hw0. pose proof (Hw 1%nat isT) as Hw1.
unfold nsm_mv, nsm_nil in Hu0, Hu1, Hw0, Hw1; simpl in Hu0, Hu1, Hw0, Hw1.
unfold nsm_nsq, nsm_dotp in Hpos; simpl in Hpos.
destruct (Req_dec (a * a + b * b) 0) as [H0 | Hne]; [lra |].
exfalso.
assert (A1 : a * u 1%nat - b * w 1%nat = 0) by lra.
assert (B1 : b * u 1%nat + a * w 1%nat = 0) by lra.
assert (E1 : (a * a + b * b) * u 1%nat
             = a * (a * u 1%nat - b * w 1%nat) + b * (b * u 1%nat + a * w 1%nat)) by ring.
assert (E2 : (a * a + b * b) * w 1%nat
             = - b * (a * u 1%nat - b * w 1%nat) + a * (b * u 1%nat + a * w 1%nat)) by ring.
rewrite A1 B1 Rmult_0_r Rmult_0_r Rplus_0_r in E1, E2.
assert (U1 : u 1%nat = 0).
{ destruct (Req_dec (u 1%nat) 0) as [|Hn]; [assumption|].
  exfalso. apply Hne. apply (Rmult_eq_reg_r (u 1%nat)); [lra | exact Hn]. }
assert (W1 : w 1%nat = 0).
{ destruct (Req_dec (w 1%nat) 0) as [|Hn]; [assumption|].
  exfalso. apply Hne. apply (Rmult_eq_reg_r (w 1%nat)); [lra | exact Hn]. }
rewrite U1 W1 in Hu0 Hw0, Hpos.
assert (A0 : a * u 0%nat - b * w 0%nat = 0) by lra.
assert (B0 : b * u 0%nat + a * w 0%nat = 0) by lra.
assert (E3 : (a * a + b * b) * u 0%nat
             = a * (a * u 0%nat - b * w 0%nat) + b * (b * u 0%nat + a * w 0%nat)) by ring.
assert (E4 : (a * a + b * b) * w 0%nat
             = - b * (a * u 0%nat - b * w 0%nat) + a * (b * u 0%nat + a * w 0%nat)) by ring.
rewrite A0 B0 Rmult_0_r Rmult_0_r Rplus_0_r in E3, E4.
assert (U0 : u 0%nat = 0).
{ destruct (Req_dec (u 0%nat) 0) as [|Hn]; [assumption|].
  exfalso. apply Hne. apply (Rmult_eq_reg_r (u 0%nat)); [lra | exact Hn]. }
assert (W0 : w 0%nat = 0).
{ destruct (Req_dec (w 0%nat) 0) as [|Hn]; [assumption|].
  exfalso. apply Hne. apply (Rmult_eq_reg_r (w 0%nat)); [lra | exact Hn]. }
rewrite U0 W0 in Hpos. lra.
Qed.

Lemma nsm_nil_not_normal :
  ~ (sum_f_R0 (fun l => nsm_nil 0 l * nsm_nil 0 l) 1 = sum_f_R0 (fun l => nsm_nil l 0 * nsm_nil l 0) 1).
Proof. unfold nsm_nil; simpl. lra. Qed.

(* without normality the margin 1 - rho fails: rho = 0, yet |(I - D) y|^2 = 1 < 2 = |y|^2 *)
Theorem nonnormal_sigma_min_fails :
  ~ (forall y : nat -> R, (1 - 0) * (1 - 0) * nsm_nsq 1 y <= nsm_nsq 1 (nsm_imv 1 nsm_nil y)).
Proof.
intro H. specialize (H (fun _ => 1)).
unfold nsm_nsq, nsm_dotp, nsm_imv, nsm_mv, nsm_nil in H; simpl in H. lra.
Qed.

Theorem normality_is_needed :
  (forall (a b : R) (u w : nat -> R),
     0 < nsm_nsq 1 u + nsm_nsq 1 w ->
     (forall i, (i <= 1)%nat -> nsm_mv 1 nsm_nil u i = a * u i - b * w i) ->
     (forall i, (i <= 1)%nat -> nsm_mv 1 nsm_nil w i = b * u i + a * w i) ->
     a * a + b * b <= 0 * 0) /\
  ~ (sum_f_R0 (fun l => nsm_nil 0 l * nsm_nil 0 l) 1 = sum_f_R0 (fun l => nsm_nil l 0 * nsm_nil l 0) 1) /\
  ~ (forall y : nat -> R, (1 - 0) * (1 - 0) * nsm_nsq 1 y <= nsm_nsq 1 (nsm_imv 1 nsm_nil y)).
Proof.
split; [exact nsm_nil_spectral_radius_zero |].
split; [exact nsm_nil_not_normal | exact nonnormal_sigma_min_fails].
Qed.
