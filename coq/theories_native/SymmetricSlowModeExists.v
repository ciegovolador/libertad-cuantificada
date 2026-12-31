(** * A real symmetric form has a least eigenvalue that bounds it, and a slow mode

    For a real symmetric matrix S of size k+1, let d be its least eigenvalue.
    Then

      - a nonzero real vector v has v S = d v      (sme_slow_mode);
      - d |x|^2 <= x S x^T for every real x          (sme_rayleigh).

    On nat-indexed vectors and finite sums over 0..k, the same two facts read

      slow_mode_exists : exists d v, (forall x, d |x|^2 <= <x, S x>) /                         (forall i <= k, (S v)_i = d v_i) /\ 0 < |v|^2,

    with |x|^2, <x, S x> and (S v)_i written as [sum_f_R0] sums
    ([sme_nsq], [sme_qform], [sme_mv]).

    The route uses mathcomp's complex unitary diagonalization of a Hermitian
    matrix: S embedded in C is P^* D P with P unitary and D real.  The least
    diagonal entry d has an eigenvector in C, so det(S - d) = 0 over C.  The
    determinant commutes with the real embedding, so det(S - d) = 0 over R,
    and a real kernel vector exists (det0P).  No compactness, no Re/Im split.
    The Rayleigh bound is x S x^T = sum_j D_j |y_j|^2 >= d |y|^2 = d |x|^2,
    with y = x P^*.

    Axioms (Print Assumptions slow_mode_exists): those of Coq's classical
    reals (sig_not_dec, sig_forall_dec) and of mathcomp's Rstruct
    (functional_extensionality_dep, epsilon_statement).

    REQUIRES the native Coq + mathcomp toolchain (opam switch libertad-coq);
    does not compile under check.sh (jsCoq/WASM). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra spectral sesquilinear.
From mathcomp.real_closed Require Import complex.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.
Local Open Scope sesquilinear_scope.
Local Open Scope complex_scope.

Section LeastEigen.

Variable k : nat.
Local Notation n := k.+1.
Local Notation C := R[i].

Variable S : 'M[R]_n.
Hypothesis Ssym : forall i j, S i j = S j i.

Definition sme_Sc : 'M[C]_n := map_mx (real_complex R) S.

Lemma sme_Sc_hermsym : sme_Sc \is hermsymmx.
Proof.
apply: realsym_hermsym.
- apply/is_hermitianmxP; rewrite expr0 scale1r.
  by apply/matrixP => i j; rewrite !mxE Ssym.
- apply/mxOverP => i j; rewrite mxE; apply/complex_realP. by exists (S i j).
Qed.

Local Notation P := (spectralmx sme_Sc).
Local Notation D := (spectral_diag sme_Sc).

Lemma sme_Sc_eq : sme_Sc = invmx P *m diag_mx D *m P.
Proof. apply/orthomx_spectralP; exact: hermitian_normalmx sme_Sc_hermsym. Qed.

Lemma sme_PPt : P *m P^t* = 1%:M.
Proof. by apply/unitarymxP; exact: spectral_unitarymx. Qed.

Lemma sme_PtP : P^t* *m P = 1%:M.
Proof. exact: mulmx1C sme_PPt. Qed.

Lemma sme_invP : invmx P = P^t*.
Proof.
have HPu : P \in unitmx := spectral_unit sme_Sc.
by rewrite -[RHS]mul1mx -(mulVmx HPu) -mulmxA sme_PPt mulmx1.
Qed.

Lemma sme_D_real j : D 0 j \is Num.real.
Proof.
by have /mxOverP H := hermitian_spectral_diag_real sme_Sc_hermsym; exact: H.
Qed.

Definition sme_dr (j : 'I_n) : R := complex.Re (D 0 j).

Lemma sme_drE j : D 0 j = (sme_dr j)%:C.
Proof. by rewrite /sme_dr RRe_real // sme_D_real. Qed.

Definition sme_j0 : 'I_n := Order.arg_min (ord0 : 'I_n) xpredT sme_dr.
Definition sme_d : R := sme_dr sme_j0.

Lemma sme_d_min j : sme_d <= sme_dr j.
Proof.
rewrite /sme_d /sme_j0.
by case: (@Order.TotalTheory.arg_minP _ _ _ (ord0 : 'I_n) xpredT sme_dr isT) => i _ /(_ j isT).
Qed.

Lemma sme_eigen_row :
  row sme_j0 P *m sme_Sc = (sme_d)%:C *: row sme_j0 P.
Proof.
have HPu : P \in unitmx := spectral_unit sme_Sc.
have -> : row sme_j0 P *m sme_Sc = row sme_j0 P *m (invmx P *m diag_mx D *m P).
  by rewrite -sme_Sc_eq.
rewrite -row_mul !mulmxA (mulmxV HPu) mul1mx row_mul row_diag_mx.
by rewrite -scalemxAl -rowE sme_drE.
Qed.

Lemma sme_row_neq0 : row sme_j0 P != 0.
Proof.
apply/eqP => H.
have := congr1 (fun M => M *m P^t*) H.
rewrite mul0mx -row_mul sme_PPt row1 => /matrixP /(_ 0 sme_j0).
by rewrite !mxE !eqxx /= => /eqP; rewrite oner_eq0.
Qed.

Lemma sme_det : \det (S - sme_d%:M) = 0.
Proof.
have Hc : \det (sme_Sc - ((sme_d)%:C)%:M) == 0.
  apply/det0P; exists (row sme_j0 P); first exact: sme_row_neq0.
  by rewrite mulmxBr sme_eigen_row mul_mx_scalar subrr.
have Hmap : sme_Sc - ((sme_d)%:C)%:M = map_mx (real_complex R) (S - sme_d%:M).
  by rewrite map_mxB map_scalar_mx.
move: Hc; rewrite Hmap det_map_mx => /eqP H.
by apply/eqP; rewrite -(fmorph_eq0 (real_complex R)) H.
Qed.

Theorem sme_slow_mode : exists2 v : 'rV[R]_n, v != 0 & v *m S = sme_d *: v.
Proof.
have /det0P [v Hv0 Hv] : \det (S - sme_d%:M) == 0 by rewrite sme_det.
exists v => //. by move: Hv; rewrite mulmxBr mul_mx_scalar => /eqP; rewrite subr_eq0 => /eqP.
Qed.

Lemma sme_adjM (m1 m2 m3 : nat) (A : 'M[C]_(m1, m2)) (B : 'M[C]_(m2, m3)) :
  (A *m B)^t* = B^t* *m A^t*.
Proof. by rewrite trmx_mul map_mxM. Qed.

Lemma sme_adj_real (m1 m2 : nat) (A : 'M[R]_(m1, m2)) :
  (map_mx (real_complex R) A)^t* = map_mx (real_complex R) A^T.
Proof.
apply/matrixP => i j; rewrite !mxE; apply: conj_Creal; apply/complex_realP.
by exists (A j i).
Qed.

Theorem sme_rayleigh (x : 'rV[R]_n) :
  sme_d * (x *m x^T) 0 0 <= (x *m S *m x^T) 0 0.
Proof.
set xc := map_mx (real_complex R) x.
set y := xc *m P^t*.
have Hq : ((x *m S *m x^T) 0 0)%:C = (y *m diag_mx D *m y^t*) 0 0.
  have -> : ((x *m S *m x^T) 0 0)%:C = (xc *m sme_Sc *m xc^t*) 0 0.
    by rewrite /xc /sme_Sc sme_adj_real -!map_mxM [RHS]mxE.
  have HS : xc *m sme_Sc = xc *m (P^t* *m diag_mx D *m P).
    by rewrite -sme_invP -sme_Sc_eq.
  by rewrite HS /y sme_adjM trmxCK !mulmxA.
have Hn : ((x *m x^T) 0 0)%:C = (y *m y^t*) 0 0.
  have -> : ((x *m x^T) 0 0)%:C = (xc *m xc^t*) 0 0.
    by rewrite /xc sme_adj_real -map_mxM [RHS]mxE.
  by rewrite /y sme_adjM trmxCK mulmxA -(mulmxA xc) sme_PtP mulmx1.
rewrite -lecR rmorphM /= Hq Hn mul_mx_diag !mxE mulr_sumr.
apply: ler_sum => j _.
rewrite !mxE sme_drE.
have Hre : forall (u r : C), u * r * u^* = r * (u * u^*).
  by move=> u r; rewrite mulrAC mulrC.
rewrite Hre.
apply: ler_wpM2r; first by rewrite mul_conjC_ge0.
by rewrite lecR sme_d_min.
Qed.

End LeastEigen.

(* ---- the same facts on nat-indexed vectors and finite sums 0..k ---- *)

Lemma sme_sum_bridge (m : nat) (f : nat -> R) :
  sum_f_R0 f m = \sum_(i < m.+1) f i.
Proof.
elim: m => [|m IH] /=; first by rewrite big_ord1.
by rewrite big_ord_recr /= IH.
Qed.

Definition sme_dotp (k : nat) (x y : nat -> R) : R := sum_f_R0 (fun i => Rmult (x i) (y i)) k.
Definition sme_nsq (k : nat) (x : nat -> R) : R := sme_dotp k x x.
Definition sme_mv (k : nat) (M : nat -> nat -> R) (x : nat -> R) (i : nat) : R :=
  sum_f_R0 (fun j => Rmult (M i j) (x j)) k.
Definition sme_qform (k : nat) (M : nat -> nat -> R) (x : nat -> R) : R :=
  sme_dotp k x (sme_mv k M x).

Section NatForm.

Variable k : nat.
Variable Sf : nat -> nat -> R.
Hypothesis Sf_sym : forall i j, Sf i j = Sf j i.

Definition sme_Sm : 'M[R]_k.+1 := \matrix_(i, j) Sf i j.
Definition sme_row (x : nat -> R) : 'rV[R]_k.+1 := \row_i x i.

Lemma sme_Sm_sym i j : sme_Sm i j = sme_Sm j i.
Proof. by rewrite !mxE Sf_sym. Qed.

Lemma sme_nsqE (x : nat -> R) : sme_nsq k x = (sme_row x *m (sme_row x)^T) 0 0.
Proof.
rewrite /sme_nsq /sme_dotp sme_sum_bridge mxE.
by apply: eq_bigr => i _; rewrite !mxE.
Qed.

Lemma sme_qformE (x : nat -> R) :
  sme_qform k Sf x = (sme_row x *m sme_Sm *m (sme_row x)^T) 0 0.
Proof.
have Hm : forall a b : R, Rmult a b = a * b := fun _ _ => erefl.
rewrite /sme_qform /sme_dotp /sme_mv sme_sum_bridge mxE.
under eq_bigr => i _ do rewrite Hm sme_sum_bridge mulr_sumr.
rewrite exchange_big /=.
apply: eq_bigr => j _; rewrite !mxE mulr_suml.
apply: eq_bigr => i _; rewrite !mxE Hm.
by rewrite mulrA.
Qed.

(* a real symmetric form has a least eigenvalue d that is a margin of the form, and a
   nonzero slow mode at d *)
Theorem slow_mode_exists :
  exists (d : R) (v : nat -> R),
    (forall x, Rle (Rmult d (sme_nsq k x)) (sme_qform k Sf x)) /\
    (forall i, (i <= k)%nat -> sme_mv k Sf v i = Rmult d (v i)) /\
    Rlt 0 (sme_nsq k v).
Proof.
have Hm : forall a b : R, Rmult a b = a * b := fun _ _ => erefl.
have [w Hw0 Hw] := @sme_slow_mode k sme_Sm sme_Sm_sym.
exists (@sme_d k sme_Sm), (fun i => w 0 (inord i)).
have Hrow : sme_row (fun i => w 0 (inord i)) = w.
  by apply/rowP => j; rewrite mxE inord_val.
split; [| split].
- move=> x. rewrite Hm sme_nsqE sme_qformE.
  apply/RleP. exact: (@sme_rayleigh k sme_Sm sme_Sm_sym).
- move=> i Hi.
  have -> : sme_mv k Sf (fun i0 => w 0 (inord i0)) i = (w *m sme_Sm) 0 (inord i).
    rewrite /sme_mv sme_sum_bridge mxE.
    apply: eq_bigr => j _; rewrite !mxE Hm inord_val mulrC.
    by rewrite Sf_sym inordK // ltnS.
  by rewrite Hw mxE Hm.
- rewrite sme_nsqE Hrow mxE.
  apply/RltP.
  have [j Hj] : exists j, w 0 j != 0 by apply/rV0Pn.
  rewrite (bigD1 j) //= !mxE.
  apply: ltr_wpDr.
  + by apply: sumr_ge0 => i _; rewrite !mxE -expr2 sqr_ge0.
  + by rewrite lt0r -expr2 sqr_ge0 andbT expf_neq0.
Qed.

End NatForm.
