(** * La ley reducida del observable, en dimension general

    La fila del Apendice O «Ley reducida del observable y radio de la cuenca» tenia todo lo
    escalar (R = 2, c = (+1,-1), T = 1) y dejaba «todo fuera de la instancia escalar». El texto
    afirma fuera de ella tres cosas, para matrices W_q, W_k de m x d con observable
    u = W_q^T W_k (la conducta ve las reglas solo por u) y campo lento con weight decay mu,
      dW_q = W_k Gamma(u)^T - mu W_q,  dW_k = W_q Gamma(u) - mu W_k:

    - [imbalance_identity]: el desbalance B = W_q W_q^T - W_k W_k^T cumple dB = -2 mu B,
      identidad algebraica.
    - [imbalance_decays_exponentially]: a lo largo de toda solucion (entradas derivables con la
      derivada del campo), cada entrada de B es B(0) e^(-2 mu t).
    - [observable_autonomous]: sobre la rebanada balanceada B = 0 la dinamica del observable es
      AUTONOMA: dos pares balanceados con el mismo u tienen la misma velocidad du
      ([dobs_formula]: du = Gamma(u) W_k^T W_k + W_q^T W_q Gamma(u) - 2 mu u). La razon:
      (W_q^T W_q)^2 = u u^T y (W_k^T W_k)^2 = u^T u ([balanced_squares]), y la raiz
      semidefinida es unica ([psd_sqrt_unique], por un autovector de P - Q: si
      P^2 = Q^2 la forma de cada autovalor no nulo se anula, y [psd_kernel] mata al vector).

    En la instancia escalar m = d = 1, [dobs_formula] es u' = (q^2 + k^2) Gamma(u) - 2 mu u,
    la observable_general_law de WeightDecayObservableDynamics.v.

    Axiomas: los de Coq.Reals y Rstruct; [observable_autonomous] hereda ademas el tercero
    excluido (Classical_Prop.classic) del teorema espectral real del bloque nativo. *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.
From mathcomp Require Import lra ring.
Require Import Libertad.RealSpectralInduction.
Import GRing.Theory Num.Theory Order.Theory.
Local Open Scope ring_scope.

Lemma mself (x : R) : 0 <= x * x.
Proof. by rewrite -expr2 sqr_ge0. Qed.

Lemma mself_eq0 (x : R) : x * x = 0 -> x = 0.
Proof. by move/eqP; rewrite mulf_eq0 orbb => /eqP. Qed.

Section Psd.
Variable n : nat.
Local Notation V := 'rV[R]_n.
Local Notation M := 'M[R]_n.

Definition qfp (P : M) (v : V) : R := (v *m P *m v^T) 0 0.
Definition psd (P : M) : Prop := P^T = P /\ forall v : V, 0 <= qfp P v.

Lemma sq_entries_ge0 (w : V) : 0 <= (w *m w^T) 0 0.
Proof. by rewrite mxE; apply: sumr_ge0 => j _; rewrite mxE; exact: mself. Qed.

Lemma sq_entries_eq0 (w : V) : (w *m w^T) 0 0 = 0 -> w = 0.
Proof.
rewrite mxE => H; apply/rowP => j; rewrite mxE.
have Hj : w 0 j * w 0 j <= \sum_k w 0 k * w^T k 0.
  rewrite (bigD1 j) //= mxE lerDl; apply: sumr_ge0 => k _; rewrite mxE; exact: mself.
rewrite H in Hj; have := mself (w 0 j); move: Hj.
by move=> h1 h2; apply: mself_eq0; lra.
Qed.

Lemma qfp_cross (P : M) (v w : V) : P^T = P -> (w *m P *m v^T) 0 0 = (v *m P *m w^T) 0 0.
Proof.
move=> HP.
have E : w *m P *m v^T = (v *m P *m w^T)^T by rewrite !trmx_mul !trmxK HP mulmxA.
by rewrite E mxE.
Qed.

Lemma e00D (A B : 'M[R]_1) : (A + B) 0 0 = A 0 0 + B 0 0. Proof. by rewrite mxE. Qed.
Lemma e00Z (k : R) (A : 'M[R]_1) : (k *: A) 0 0 = k * A 0 0. Proof. by rewrite mxE. Qed.

Definition bf (P : M) (x y : V) : R := (x *m P *m y^T) 0 0.
Lemma bfDl P x y z : bf P (x + y) z = bf P x z + bf P y z.
Proof. by rewrite /bf !mulmxDl e00D. Qed.
Lemma bfZl P (k : R) x z : bf P (k *: x) z = k * bf P x z.
Proof. by rewrite /bf -!scalemxAl e00Z. Qed.
Lemma bfDr P x y z : bf P x (y + z) = bf P x y + bf P x z.
Proof. by rewrite /bf linearD /= mulmxDr e00D. Qed.
Lemma bfZr P (k : R) x z : bf P x (k *: z) = k * bf P x z.
Proof. by rewrite /bf linearZ /= -scalemxAr e00Z. Qed.

(* Una forma semidefinida que se anula en v mata a v. *)
Lemma psd_kernel (P : M) (v : V) : psd P -> qfp P v = 0 -> v *m P = 0.
Proof.
move=> [HS Hge] H0.
have Hc : forall w : V, bf P v w = 0.
  move=> w.
  set a := bf P v w.
  set b := qfp P w.
  have b0 : 0 <= b := Hge w.
  have E : forall t : R, qfp P (v + t *: w) = 2 * t * a + t ^+ 2 * b.
    move=> t; rewrite -[qfp P _]/(bf P _ _) bfDl !bfDr !bfZl !bfZr.
    rewrite -[bf P v v]/(qfp P v) H0 -[bf P w w]/(qfp P w) -/b.
    have Ec : bf P w v = bf P v w := @qfp_cross P v w HS.
    rewrite Ec -/a; ring.
  have := Hge (v + (- a / (b + 1)) *: w); rewrite E => h.
  clearbody a b.
  have b1 : 0 < b + 1 by lra.
  have bn : b + 1 != 0 by rewrite gt_eqF.
  have Ht : 2 * (- a / (b + 1)) * a + (- a / (b + 1)) ^+ 2 * b = - ((a ^+ 2) * (b + 2)) / (b + 1) ^+ 2.
    by field.
  rewrite Ht in h.
  have hb : 0 < (b + 1) ^+ 2 by apply: exprn_gt0.
  have h2 : 0 <= - ((a ^+ 2) * (b + 2)).
    by move: h; rewrite pmulr_lge0 // invr_gt0.
  have ha := sqr_ge0 a.
  have h4 : (a ^+ 2) * (b + 2) <= 0 by lra.
  have hb2 : 0 < b + 2 by lra.
  have h3 : a ^+ 2 <= 0 by nra.
  have : a ^+ 2 = 0 by apply/eqP; rewrite eq_le h3 ha.
  by move/eqP; rewrite sqrf_eq0 => /eqP.
apply: sq_entries_eq0.
exact: Hc (v *m P).
Qed.

(* La raiz semidefinida es unica: P, Q semidefinidas con P^2 = Q^2 son iguales. *)
Lemma psd_sqrt_unique (P Q : M) : psd P -> psd Q -> P *m P = Q *m Q -> P = Q.
Proof.
move=> [HPs HPg] [HQs HQg] E.
pose S := P - Q.
have HS : S^T = S by rewrite /S linearB /= HPs HQs.
have [B [Dg [HB HD]]] := real_spectral_theorem n S HS.
have HBt : B^T *m B = 1%:M := mulmx1C HB.
have Hrow : forall i, row i B *m S = Dg 0 i *: row i B.
  move=> i.
  have HBS : B *m S = diag_mx Dg *m B by rewrite -HD -!mulmxA HBt mulmx1.
  rewrite -row_mul HBS mul_diag_mx; apply/rowP => j; by rewrite !mxE.
have Hzero : forall i, Dg 0 i = 0.
  move=> i; set v := row i B; set lam := Dg 0 i.
  have Hv : v *m S = lam *: v := Hrow i.
  have Hvn : (v *m v^T) 0 0 = 1.
    have H1 : (B *m B^T) i i = 1 by rewrite HB mxE eqxx.
    rewrite -H1 !mxE; apply: eq_bigr => j _; by rewrite !mxE.
  have Hsplit : P *m P - Q *m Q = P *m S + S *m Q.
    by rewrite /S mulmxBr mulmxBl addrA subrK.
  have HSv : S *m v^T = lam *: v^T by rewrite -HS -trmx_mul Hv linearZ.
  have K : lam * (qfp P v + qfp Q v) = 0.
    have Z : (v *m (P *m P - Q *m Q) *m v^T) 0 0 = 0 by rewrite E subrr mulmx0 mul0mx mxE.
    rewrite Hsplit mulmxDr mulmxDl e00D in Z.
    have T1 : (v *m (P *m S) *m v^T) 0 0 = lam * qfp P v.
      by rewrite mulmxA -(mulmxA (v *m P)) HSv -scalemxAr e00Z.
    have T2 : (v *m (S *m Q) *m v^T) 0 0 = lam * qfp Q v.
      by rewrite mulmxA Hv -!scalemxAl e00Z.
    rewrite T1 T2 in Z; lra.
  apply/eqP; apply: contraT => Hl.
  have Hsum : qfp P v + qfp Q v = 0 by move/eqP: K; rewrite mulf_eq0 (negbTE Hl) /= => /eqP.
  have hp := HPg v; have hq := HQg v.
  have qp : qfp P v = 0 by lra.
  have qq : qfp Q v = 0 by lra.
  have vP := @psd_kernel P v (conj HPs HPg) qp.
  have vQ := @psd_kernel Q v (conj HQs HQg) qq.
  have : lam *: v = 0 by rewrite -Hv /S mulmxBr vP vQ subrr.
  move/eqP; rewrite scaler_eq0 (negbTE Hl) /= => /eqP v0.
  by move: Hvn; rewrite v0 mul0mx mxE; lra.
have HDz : diag_mx Dg = 0 by apply/matrixP => i j; rewrite !mxE Hzero mul0rn.
have ES : S = B^T *m (B *m S *m B^T) *m B.
  by rewrite !mulmxA HBt mul1mx -mulmxA HBt mulmx1.
rewrite HD HDz mulmx0 mul0mx in ES.
by apply/subr0_eq; exact: ES.
Qed.
End Psd.
Arguments psd {n}. Arguments qfp {n}. Arguments psd_sqrt_unique {n}. Arguments sq_entries_ge0 {n}.
Arguments psd_kernel {n}.

(* ---- La ley reducida del observable, en dimension general. La conducta ve las reglas solo
   por u = W_q^T W_k, asi que el campo lento con weight decay mu es
     dW_q = W_k Gamma(u)^T - mu W_q,  dW_k = W_q Gamma(u) - mu W_k,
   con Gamma el gradiente del objetivo en u. ---- *)
Section Observable.
Variables m d : nat.
Local Notation W := 'M[R]_(m, d).
Variable Gamma : 'M[R]_d -> 'M[R]_d.
Variable mu : R.

Definition obs (Wq Wk : W) : 'M[R]_d := Wq^T *m Wk.
Definition dWq (Wq Wk : W) : W := Wk *m (Gamma (obs Wq Wk))^T - mu *: Wq.
Definition dWk (Wq Wk : W) : W := Wq *m Gamma (obs Wq Wk) - mu *: Wk.
(* la velocidad del observable: d/dt (W_q^T W_k) *)
Definition dobs (Wq Wk : W) : 'M[R]_d := (dWq Wq Wk)^T *m Wk + Wq^T *m dWk Wq Wk.
Definition imb (Wq Wk : W) : 'M[R]_m := Wq *m Wq^T - Wk *m Wk^T.
Definition dimb (Wq Wk : W) : 'M[R]_m :=
  dWq Wq Wk *m Wq^T + Wq *m (dWq Wq Wk)^T - (dWk Wq Wk *m Wk^T + Wk *m (dWk Wq Wk)^T).

(* El desbalance decae: dB = -2 mu B, identidad algebraica en matrices. *)
Theorem imbalance_identity Wq Wk : dimb Wq Wk = (- 2 * mu) *: imb Wq Wk.
Proof.
rewrite /dimb /dWq /dWk /imb.
set G := Gamma (obs Wq Wk).
have e1 : (Wk *m G^T - mu *: Wq) *m Wq^T = Wk *m G^T *m Wq^T - mu *: (Wq *m Wq^T).
  by rewrite mulmxBl -scalemxAl.
have e2 : Wq *m (Wk *m G^T - mu *: Wq)^T = Wq *m G *m Wk^T - mu *: (Wq *m Wq^T).
  by rewrite linearB linearZ /= trmx_mul trmxK mulmxBr -scalemxAr mulmxA.
have e3 : (Wq *m G - mu *: Wk) *m Wk^T = Wq *m G *m Wk^T - mu *: (Wk *m Wk^T).
  by rewrite mulmxBl -scalemxAl.
have e4 : Wk *m (Wq *m G - mu *: Wk)^T = Wk *m G^T *m Wq^T - mu *: (Wk *m Wk^T).
  by rewrite linearB linearZ /= trmx_mul mulmxBr -scalemxAr mulmxA.
rewrite e1 e2 e3 e4.
move: (Wk *m G^T *m Wq^T) (Wq *m G *m Wk^T) (Wq *m Wq^T) (Wk *m Wk^T) => X Y A Bk.
by apply/matrixP => i j; rewrite !mxE; ring.
Qed.

Theorem dobs_formula Wq Wk :
  dobs Wq Wk = Gamma (obs Wq Wk) *m (Wk^T *m Wk) + (Wq^T *m Wq) *m Gamma (obs Wq Wk)
               - (2 * mu) *: obs Wq Wk.
Proof.
rewrite /dobs /dWq /dWk.
set G := Gamma (obs Wq Wk).
have e1 : (Wk *m G^T - mu *: Wq)^T *m Wk = G *m (Wk^T *m Wk) - mu *: obs Wq Wk.
  by rewrite linearB linearZ /= trmx_mul trmxK mulmxBl -scalemxAl mulmxA.
have e2 : Wq^T *m (Wq *m G - mu *: Wk) = (Wq^T *m Wq) *m G - mu *: obs Wq Wk.
  by rewrite mulmxBr -scalemxAr mulmxA.
rewrite e1 e2.
move: (G *m (Wk^T *m Wk)) ((Wq^T *m Wq) *m G) (obs Wq Wk) => X Y U.
by apply/matrixP => i j; rewrite !mxE; ring.
Qed.

Lemma gram_psd (A : W) : psd (A^T *m A).
Proof.
split; first by rewrite trmx_mul trmxK.
move=> v; rewrite /qfp !mulmxA -[v *m A^T *m A *m v^T]mulmxA.
have -> : A *m v^T = (v *m A^T)^T by rewrite trmx_mul trmxK.
exact: sq_entries_ge0.
Qed.

Lemma balanced_squares Wq Wk : imb Wq Wk = 0 ->
  (Wq^T *m Wq) *m (Wq^T *m Wq) = obs Wq Wk *m (obs Wq Wk)^T /\
  (Wk^T *m Wk) *m (Wk^T *m Wk) = (obs Wq Wk)^T *m obs Wq Wk.
Proof.
move=> /eqP; rewrite /imb subr_eq0 => /eqP Hb; rewrite /obs trmx_mul trmxK; split.
- by rewrite !mulmxA -(mulmxA Wq^T Wk) -(mulmxA _ _ Wq) -Hb !mulmxA.
- by rewrite !mulmxA -(mulmxA Wk^T Wq) -(mulmxA _ _ Wk) Hb !mulmxA.
Qed.

(* La ley reducida es AUTONOMA sobre la rebanada balanceada: dos pares balanceados con el mismo
   observable tienen la misma velocidad del observable. *)
Theorem observable_autonomous (Wq Wk Wq' Wk' : W) :
  imb Wq Wk = 0 -> imb Wq' Wk' = 0 -> obs Wq Wk = obs Wq' Wk' -> dobs Wq Wk = dobs Wq' Wk'.
Proof.
move=> Hb Hb' Eu.
have [Sq Sk] := @balanced_squares Wq Wk Hb.
have [Sq' Sk'] := @balanced_squares Wq' Wk' Hb'.
have Eq : Wq^T *m Wq = Wq'^T *m Wq'.
  by apply: psd_sqrt_unique; [exact: gram_psd | exact: gram_psd | rewrite Sq Sq' Eu].
have Ek : Wk^T *m Wk = Wk'^T *m Wk'.
  by apply: psd_sqrt_unique; [exact: gram_psd | exact: gram_psd | rewrite Sk Sk' Eu].
by rewrite !dobs_formula Eq Ek Eu.
Qed.
End Observable.
Arguments obs {m d}. Arguments dWq {m d}. Arguments dWk {m d}. Arguments dobs {m d}.
Arguments imb {m d}. Arguments dimb {m d}. Arguments imbalance_identity {m d}.

(* ---- ... y a lo largo de toda solucion, cada entrada del desbalance decae exactamente:
   B(t) = B(0) e^(-2 mu t). Soluciones: entradas derivables con derivada igual al campo. ---- *)
Section Trajectory.
Variables m d : nat.
Local Notation W := 'M[R]_(m, d).
Variable Gamma : 'M[R]_d -> 'M[R]_d.
Variable mu : R.
Variables (Wq Wk : R -> W).
Hypothesis HQ : forall t i j, derivable_pt_lim (fun s => Wq s i j) t (dWq Gamma mu (Wq t) (Wk t) i j).
Hypothesis HK : forall t i j, derivable_pt_lim (fun s => Wk s i j) t (dWk Gamma mu (Wq t) (Wk t) i j).

Lemma dpl_ext (f g : R -> R) x l : (forall s, f s = g s) -> derivable_pt_lim f x l -> derivable_pt_lim g x l.
Proof.
move=> E H eps Heps; have [del Hd] := H eps Heps; exists del => h h0 hd.
by rewrite -!E; exact: Hd.
Qed.

Lemma decay_alg (a b c : R) : Rmult a (exp c) = b -> a = Rmult b (exp (Ropp c)).
Proof.
move=> E; rewrite -E Rmult_assoc -exp_plus Rplus_opp_r exp_0 Rmult_1_r; reflexivity.
Qed.

Lemma dpl_val (f : R -> R) x l1 l2 : l1 = l2 -> derivable_pt_lim f x l1 -> derivable_pt_lim f x l2.
Proof. by move=> ->. Qed.

Lemma dpl_sum (I : finType) (F : I -> R -> R) (dF : I -> R) x :
  (forall k, derivable_pt_lim (F k) x (dF k)) ->
  derivable_pt_lim (fun s => \sum_k F k s) x (\sum_k dF k).
Proof.
move=> H; rewrite /index_enum; elim: (Finite.enum I) => [|k r IH].
  apply: (@dpl_ext (fun _ => 0)) => [s|]; first by rewrite big_nil.
  by rewrite big_nil; exact: derivable_pt_lim_const.
rewrite big_cons; apply: (@dpl_ext ((F k + (fun s => \sum_(j <- r) F j s))%F)).
  by move=> s; rewrite big_cons.
exact: derivable_pt_lim_plus (H k) IH.
Qed.

Lemma imb_entry_deriv t i j :
  derivable_pt_lim (fun s => imb (Wq s) (Wk s) i j) t (dimb Gamma mu (Wq t) (Wk t) i j).
Proof.
apply: (@dpl_ext (fun s => \sum_k (Wq s i k * Wq s j k) - \sum_k (Wk s i k * Wk s j k))).
  by move=> s; rewrite /imb !mxE; congr (_ - _); apply: eq_bigr => k _; rewrite mxE.
have -> : dimb Gamma mu (Wq t) (Wk t) i j =
  \sum_k (dWq Gamma mu (Wq t) (Wk t) i k * Wq t j k + Wq t i k * dWq Gamma mu (Wq t) (Wk t) j k)
  - \sum_k (dWk Gamma mu (Wq t) (Wk t) i k * Wk t j k + Wk t i k * dWk Gamma mu (Wq t) (Wk t) j k).
  rewrite /dimb !mxE !big_split /=; congr (_ + _ - (_ + _)); apply: eq_bigr => k _; by rewrite !mxE.
apply: (@dpl_ext (((fun s => \sum_k (Wq s i k * Wq s j k)) - (fun s => \sum_k (Wk s i k * Wk s j k)))%F)).
  by [].
apply: derivable_pt_lim_minus; apply: dpl_sum => k; exact: derivable_pt_lim_mult.
Qed.

Theorem imbalance_decays_exponentially t i j :
  imb (Wq t) (Wk t) i j = imb (Wq 0) (Wk 0) i j * exp (- (2 * mu * t)).
Proof.
pose h := fun s => imb (Wq s) (Wk s) i j * exp (2 * mu * s).
have Dh : forall x, derivable_pt_lim h x 0.
  move=> x.
  have Dexp : derivable_pt_lim (fun s => exp (2 * mu * s)) x (exp (2 * mu * x) * (2 * mu)).
    apply: (@dpl_ext (comp exp (fun s => 2 * mu * s))) => [s //|].
    apply: derivable_pt_lim_comp; last exact: derivable_pt_lim_exp.
    apply: (@dpl_ext (mult_real_fct (2 * mu) id)) => [s //|].
    have := derivable_pt_lim_scal id (2 * mu) x 1 (derivable_pt_lim_id x).
    by rewrite Rmult_1_r.
  have E := imbalance_identity Gamma mu (Wq x) (Wk x).
  have Ei : dimb Gamma mu (Wq x) (Wk x) i j = (- 2 * mu) * imb (Wq x) (Wk x) i j.
    by rewrite E mxE.
  have Hm := derivable_pt_lim_mult _ _ x _ _ (imb_entry_deriv x i j) Dexp.
  have Z : dimb Gamma mu (Wq x) (Wk x) i j * exp (2 * mu * x)
            + imb (Wq x) (Wk x) i j * (exp (2 * mu * x) * (2 * mu)) = 0.
    by rewrite Ei; ring.
  exact: (@dpl_ext _ h x 0 (fun s => erefl) (@dpl_val _ x _ 0 Z Hm)).
pose pr := fun x => exist (derivable_pt_lim h x) 0 (Dh x) : derivable_pt h x.
have Hc := null_derivative_1 h pr (fun x => erefl).
have E := Hc t (IZR Z0); rewrite /h in E.
have e0 : exp (2 * mu * 0) = 1 by rewrite Rmult_0_r exp_0.
have E2 : imb (Wq t) (Wk t) i j * exp (2 * mu * t) = imb (Wq 0) (Wk 0) i j.
  by rewrite E e0 mulr1.
have Hconv : forall x y : R, x * y = Rmult x y := fun x y => erefl.
rewrite Hconv in E2; rewrite Hconv; apply: decay_alg; exact: E2.
Qed.
End Trajectory.
