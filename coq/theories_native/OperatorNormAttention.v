(** * Apéndice K.3, N general: la no-expansividad como cota de norma de operador

    [sources/coq-verification-table.md] marca ∅ el "empaquetado como norma de
    operador (sup sobre vectores unitarios)" de la condición de no-expansividad
    de K.3, por falta de "una librería de álgebra lineal que este proyecto no
    carga".  Este archivo construye esa capa sobre mathcomp:

    - [weighted_cauchy_schwarz] : Cauchy-Schwarz ponderado discreto (versión
      mathcomp/bigop de la pieza que [PopoviciuVarianceBound.v] tiene en
      [sum_f_R0]).
    - [dotp], [nsq] : producto interno euclídeo y norma al cuadrado en ['cV_d].
    - [opnorm2_le M B] : `forall x, ||M x||^2 <= B * ||x||^2` — el enunciado
      "sup_{||x||=1} ||Mx|| <= sqrt B" sin necesitar supremos ni raíces.
    - [opnorm2_le_mul] : submultiplicatividad.
    - [opnorm2_le_cov] : la cota matricial (d > 1) para la covarianza ponderada
      Cov_w(V,C) = sum_i w_i (V_i - Vbar)(C_i - Cbar)^T, que es el hueco
      "versión matricial d>1 ∅" de la tabla.
    - [var_le_second_moment], [varv_centered_le] : la varianza centrada no supera
      el segundo momento, que es el paso que lleva de Var_w(V) a max_j ||V_j||^2
      y de ahí a ||Wv||^2 R_E^2.
    - [attention_nonexpansive], [attention_nonexpansive_paper] : el umbral
      explícito T >= ||Wq|| ||Wk|| ||Wv|| R_E^2 de K.3, en forma cuadrada.

    ALCANCE HONESTO: lo mecanizado acá es el *álgebra de normas* — dado que
    D_p b = (1/T) Cov_w(V,C) Wq (la fórmula de fluctuación-disipación), se
    demuestra la cota de operador y la no-expansividad.  La *derivación* de esa
    fórmula (diferenciar la softmax) NO se mecaniza acá; sigue siendo el caso
    escalar de [FluctuationDissipation.v] más el cálculo a mano del Apéndice C.
    Tampoco se mecaniza el paso de no-expansividad a convergencia (Brouwer +
    Opial), que sigue citado.

    REQUIERE el toolchain nativo Coq + mathcomp (opam switch [libertad-coq]).
    No compila bajo [coq/check.sh] (bundle jsCoq/WASM). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop tuple order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.

Set Implicit Arguments.
Unset Strict Implicit.
Unset Printing Implicit Defensive.

Import Order.TTheory GRing.Theory Num.Theory.

(** Identidad polinómica auxiliar, probada con [ring] en el [R_scope] de Coq
    (mathcomp no expone un [ring] para [R] bajo [ring_scope]; las operaciones
    son definicionalmente las mismas, así que [exact:] transfiere). *)
Local Open Scope R_scope.
Lemma wcs_ring_id (t wi ai bi : R) :
  wi * (ai * ai) + t * t * (wi * (bi * bi))
  = t * (wi * (ai * bi)) + t * (wi * (ai * bi))
    + wi * ((ai - t * bi) * (ai - t * bi)).
Proof. ring. Qed.
Lemma nsqZ_ring_id (s xi : R) : s * xi * (s * xi) = s * s * (xi * xi).
Proof. ring. Qed.
Lemma cov_ring_id (vc vx vv py : R) : vc * vx * (vv * py) = vv * vc * vx * py.
Proof. ring. Qed.
Lemma nsqB_ring_id (ai bi : R) :
  (ai - bi) * (ai - bi) = ai * ai - (ai * bi + ai * bi) + bi * bi.
Proof. ring. Qed.
Lemma var_ring_id (wj A B C : R) :
  wj * (A - (B + B) + C) = wj * A - (wj * B + wj * B) + wj * C.
Proof. ring. Qed.
Local Close Scope R_scope.

Local Open Scope ring_scope.

(** ** Cauchy-Schwarz ponderado discreto *)

Section WeightedCauchySchwarz.

Variable I : finType.

Theorem weighted_cauchy_schwarz (w a b : I -> R) :
  (forall i, 0 <= w i) ->
  (\sum_i w i * (a i * b i)) ^+ 2
    <= (\sum_i w i * (a i) ^+ 2) * (\sum_i w i * (b i) ^+ 2).
Proof.
move=> w0.
set A := \sum_i w i * (a i) ^+ 2.
set B := \sum_i w i * (a i * b i).
set C := \sum_i w i * (b i) ^+ 2.
have A0 : 0 <= A by apply: sumr_ge0 => i _; rewrite mulr_ge0 // sqr_ge0.
have C0 : 0 <= C by apply: sumr_ge0 => i _; rewrite mulr_ge0 // sqr_ge0.
have E : forall t : R,
    A + t ^+ 2 * C = t * B + t * B + \sum_i w i * (a i - t * b i) ^+ 2.
  move=> t; rewrite /A /B /C !mulr_sumr -!big_split /=.
  by apply: eq_bigr => i _; rewrite !expr2; exact: wcs_ring_id.
have S0 : forall t : R, 0 <= \sum_i w i * (a i - t * b i) ^+ 2.
  by move=> t; apply: sumr_ge0 => i _; rewrite mulr_ge0 // sqr_ge0.
have ge : forall j : I, true -> 0 <= w j * (b j) ^+ 2.
  by move=> j _; rewrite mulr_ge0 // sqr_ge0.
case: (lerP C 0) => [Cle0|Cgt0].
  have Ceq : C = 0 by apply: Order.POrderTheory.le_anti; rewrite Cle0 C0.
  have Bz : B = 0.
    rewrite /B big1 // => i _.
    have hi : w i * (b i) ^+ 2 = 0 by apply: (psumr_eq0P ge Ceq).
    move: hi => /eqP; rewrite mulf_eq0 sqrf_eq0.
    by case/orP => /eqP ->; rewrite ?mul0r ?mulr0.
  by rewrite Bz expr2 mul0r Ceq mulr0.
have hC : C != 0 by apply: lt0r_neq0.
have e1 : (B / C) ^+ 2 * C = B / C * B.
  by rewrite expr2 -mulrA divfK.
have hE := E (B / C).
rewrite e1 in hE.
have hA : B / C * B <= A.
  have hAX : A = B / C * B + \sum_i w i * (a i - (B / C) * b i) ^+ 2.
    by apply: (addrI (B / C * B)); rewrite addrC hE addrA.
  by rewrite hAX lerDl; exact: S0.
have hA2 : B ^+ 2 / C <= A by rewrite expr2 mulrAC.
by rewrite -(ler_pdivrMr A (B ^+ 2) Cgt0).
Qed.

End WeightedCauchySchwarz.

(** ** Producto interno euclídeo y norma al cuadrado en ['cV_d] *)

Section EuclideanNorm.

Variable d : nat.
Local Notation cV := 'cV[R]_d.

Definition dotp (x y : cV) : R := \sum_(i < d) x i 0 * y i 0.
Definition nsq (x : cV) : R := dotp x x.

Lemma dotpC (x y : cV) : dotp x y = dotp y x.
Proof. by apply: eq_bigr => i _; rewrite mulrC. Qed.

Lemma nsq_ge0 (x : cV) : 0 <= nsq x.
Proof. by apply: sumr_ge0 => i _; rewrite -expr2 sqr_ge0. Qed.

Lemma nsqZ (s : R) (x : cV) : nsq (s *: x) = s ^+ 2 * nsq x.
Proof.
rewrite /nsq /dotp mulr_sumr; apply: eq_bigr => i _.
by rewrite !mxE expr2; exact: nsqZ_ring_id.
Qed.

(** Cauchy-Schwarz vectorial, instancia de [weighted_cauchy_schwarz] con pesos 1. *)
Theorem cauchy_schwarz (x y : cV) : (dotp x y) ^+ 2 <= nsq x * nsq y.
Proof.
have h := weighted_cauchy_schwarz (w := fun _ : 'I_d => 1)
            (fun i => x i 0) (fun i => y i 0) (fun i => ler01).
have e1 : forall u : cV, \sum_(i < d) 1 * (u i 0) ^+ 2 = nsq u.
  by move=> u; apply: eq_bigr => i _; rewrite mul1r expr2.
have e2 : \sum_(i < d) 1 * (x i 0 * y i 0) = dotp x y.
  by apply: eq_bigr => i _; rewrite mul1r.
by rewrite -e2 -[nsq x]e1 -[nsq y]e1; exact: h.
Qed.

(** Desarrollo del cuadrado de una diferencia. *)
Lemma nsqB (a b : cV) : nsq (a - b) = nsq a - (dotp a b + dotp a b) + nsq b.
Proof.
rewrite /nsq /dotp.
transitivity (\sum_(i < d) (a i 0 * a i 0
                         - (a i 0 * b i 0 + a i 0 * b i 0) + b i 0 * b i 0)).
  by apply: eq_bigr => i _; rewrite !mxE; exact: nsqB_ring_id.
by rewrite !big_split /= sumrN !big_split /=.
Qed.

(** Multiplicar por una matriz 1x1 es escalar. *)
Lemma mulmx1E (v : cV) (M : 'M[R]_1) : v *m M = (M 0 0) *: v.
Proof. by apply/matrixP => k l; rewrite [l]ord1 !mxE big_ord1 mulrC. Qed.

Lemma dotpE (c x : cV) : (c^T *m x) 0 0 = dotp c x.
Proof. by rewrite mxE; apply: eq_bigr => k _; rewrite mxE. Qed.

(** La acción de una matriz de rango 1. *)
Lemma mul_outer (v c x : cV) : (v *m c^T) *m x = dotp c x *: v.
Proof. by rewrite -mulmxA mulmx1E dotpE. Qed.

(** Linealidad de [dotp] sobre combinaciones lineales finitas. *)
Lemma dotp_sumZ (J : finType) (F : J -> R) (u : J -> cV) (y : cV) :
  dotp (\sum_j F j *: u j) y = \sum_j F j * dotp (u j) y.
Proof.
rewrite /dotp.
transitivity (\sum_(i < d) \sum_j F j * (u j i 0 * y i 0)).
  apply: eq_bigr => i _; rewrite summxE mulr_suml.
  by apply: eq_bigr => j _; rewrite mxE mulrA.
rewrite exchange_big /=; apply: eq_bigr => j _.
by rewrite -mulr_sumr.
Qed.

(** ** La cota de norma de operador *)

(** [opnorm2_le M B] dice `||M x||^2 <= B ||x||^2` para todo [x]: es
    "sup_{||x||=1} ||M x|| <= sqrt B" sin supremos ni raíces. *)
Definition opnorm2_le (M : 'M[R]_d) (B : R) := forall x : cV, nsq (M *m x) <= B * nsq x.

(** Submultiplicatividad. *)
Lemma opnorm2_le_mul (M N : 'M[R]_d) (a b : R) :
  0 <= a -> opnorm2_le M a -> opnorm2_le N b -> opnorm2_le (M *m N) (a * b).
Proof.
move=> a0 hM hN x; rewrite -mulmxA -mulrA.
by apply: le_trans (hM (N *m x)) _; apply: ler_wpM2l.
Qed.

(** Escalado. *)
Lemma opnorm2_le_scale (M : 'M[R]_d) (B s : R) :
  opnorm2_le M B -> opnorm2_le (s *: M) (s ^+ 2 * B).
Proof.
move=> hM x; rewrite -scalemxAl nsqZ -[s ^+ 2 * B * nsq x]mulrA.
by apply: (ler_wpM2l (sqr_ge0 s)); exact: hM.
Qed.

End EuclideanNorm.

Arguments dotp {d}.
Arguments nsq {d}.
Arguments opnorm2_le {d}.

(** ** La cota matricial (d > 1) para la covarianza ponderada

    [v j] y [c j] son los vectores **ya centrados** ([V_j - Vbar], [C_j - Cbar]),
    de modo que [cov] es exactamente Cov_w(V,C) del Apéndice C. *)

Section CovarianceOperatorNorm.

Variable d : nat.
Variable J : finType.
Local Notation cV := 'cV[R]_d.

Variables (w : J -> R) (v c : J -> cV).
Hypothesis w0 : forall j, 0 <= w j.

Definition cov : 'M[R]_d := \sum_j w j *: (v j *m (c j)^T).
Definition varv : R := \sum_j w j * nsq (v j).
Definition varc : R := \sum_j w j * nsq (c j).

Lemma varv_ge0 : 0 <= varv.
Proof. by apply: sumr_ge0 => j _; rewrite mulr_ge0 // nsq_ge0. Qed.

Lemma varc_ge0 : 0 <= varc.
Proof. by apply: sumr_ge0 => j _; rewrite mulr_ge0 // nsq_ge0. Qed.

Lemma cov_mul (x : cV) : cov *m x = \sum_j (w j * dotp (c j) x) *: v j.
Proof.
rewrite /cov mulmx_suml; apply: eq_bigr => j _.
by rewrite -scalemxAl mul_outer scalerA.
Qed.

(** El resultado central: Cov_w(V,C) tiene norma de operador acotada por
    sqrt(Var_w(V) Var_w(C)) — la versión matricial [d > 1] de la cota de
    Popoviciu/Cauchy-Schwarz de [PopoviciuVarianceBound.v]. *)
Theorem opnorm2_le_cov : opnorm2_le cov (varv * varc).
Proof.
move=> x; set y := cov *m x.
have hy : nsq y = \sum_j w j * (dotp (c j) x * dotp (v j) y).
  rewrite /nsq {1}/y cov_mul dotp_sumZ.
  by apply: eq_bigr => j _; rewrite mulrA.
have hcs := weighted_cauchy_schwarz (w := w) (fun j => dotp (c j) x)
              (fun j => dotp (v j) y) w0.
have b1 : \sum_j w j * (dotp (c j) x) ^+ 2 <= varc * nsq x.
  rewrite /varc mulr_suml; apply: ler_sum => j _.
  by rewrite -mulrA; apply: ler_wpM2l => //; exact: cauchy_schwarz.
have b2 : \sum_j w j * (dotp (v j) y) ^+ 2 <= varv * nsq y.
  rewrite /varv mulr_suml; apply: ler_sum => j _.
  by rewrite -mulrA; apply: ler_wpM2l => //; exact: cauchy_schwarz.
have key : (nsq y) ^+ 2 <= varc * nsq x * (varv * nsq y).
  rewrite {1}hy; apply: le_trans hcs _.
  apply: ler_pM => //; apply: sumr_ge0 => j _; rewrite mulr_ge0 //; exact: sqr_ge0.
have K0 : 0 <= varv * varc * nsq x.
  by rewrite mulr_ge0 ?nsq_ge0 // mulr_ge0 ?varv_ge0 ?varc_ge0.
case: (lerP (nsq y) 0) => [hle|hgt].
  by have -> : nsq y = 0 by apply: Order.POrderTheory.le_anti; rewrite hle nsq_ge0.
have e : varc * nsq x * (varv * nsq y) = varv * varc * nsq x * nsq y.
  exact: cov_ring_id.
rewrite -(ler_pM2r hgt) -expr2.
by apply: le_trans key _; rewrite e.
Qed.

(** Cota de la varianza por el peor caso, cuando los pesos suman 1. *)
Lemma varv_le (B : R) : \sum_j w j = 1 -> (forall j, nsq (v j) <= B) -> varv <= B.
Proof.
move=> w1 hB.
have -> : B = \sum_j w j * B by rewrite -mulr_suml w1 mul1r.
by rewrite /varv; apply: ler_sum => j _; exact: (ler_wpM2l (w0 j) (hB j)).
Qed.

Lemma varc_le (B : R) : \sum_j w j = 1 -> (forall j, nsq (c j) <= B) -> varc <= B.
Proof.
move=> w1 hB.
have -> : B = \sum_j w j * B by rewrite -mulr_suml w1 mul1r.
by rewrite /varc; apply: ler_sum => j _; exact: (ler_wpM2l (w0 j) (hB j)).
Qed.

(** La varianza (centrada) no supera el segundo momento: es lo que permite
    pasar de Var_w(V) a max_j ||V_j||^2, y de ahí al umbral R_E^2 del paper. *)
Lemma var_le_second_moment (u : J -> cV) :
  \sum_j w j = 1 ->
  \sum_j w j * nsq (u j - \sum_k w k *: u k) <= \sum_j w j * nsq (u j).
Proof.
move=> w1; set m := \sum_k w k *: u k.
have hm : \sum_j w j * dotp (u j) m = nsq m by rewrite -dotp_sumZ /nsq.
have hwm : \sum_j w j * nsq m = nsq m by rewrite -mulr_suml w1 mul1r.
have E : \sum_j w j * nsq (u j - m)
       = \sum_j w j * nsq (u j)
         - (\sum_j w j * dotp (u j) m + \sum_j w j * dotp (u j) m)
         + \sum_j w j * nsq m.
  transitivity (\sum_j (w j * nsq (u j)
                       - (w j * dotp (u j) m + w j * dotp (u j) m)
                       + w j * nsq m)).
    by apply: eq_bigr => j _; rewrite nsqB; exact: var_ring_id.
  by rewrite !big_split /= sumrN !big_split /=.
rewrite E hm hwm opprD addrA addrNK.
by rewrite lerBlDr lerDl nsq_ge0.
Qed.

(** El corolario que el paper usa: la varianza centrada queda acotada por el
    peor de los ||u_j||^2 — con u_j = W e_j eso es ||W||^2 R_E^2. *)
Lemma varv_centered_le (u : J -> cV) (B : R) :
  \sum_j w j = 1 -> (forall j, nsq (u j) <= B) ->
  \sum_j w j * nsq (u j - \sum_k w k *: u k) <= B.
Proof.
move=> w1 hB; apply: le_trans (var_le_second_moment u w1) _.
have -> : B = \sum_j w j * B by rewrite -mulr_suml w1 mul1r.
by apply: ler_sum => j _; exact: (ler_wpM2l (w0 j) (hB j)).
Qed.

(** ** El umbral de K.3: T grande hace [b] no-expansiva

    Dado que D_p b = (1/T) Cov_w(V,C) Wq, la condición
    T^2 >= Var_w(V) Var_w(C) ||Wq||^2 da ||D_p b|| <= 1. *)
Theorem attention_nonexpansive (T : R) (Wq : 'M[R]_d) (bq : R) :
  0 < T -> opnorm2_le Wq bq ->
  varv * varc * bq <= T ^+ 2 ->
  opnorm2_le (T^-1 *: (cov *m Wq)) 1.
Proof.
move=> T0 hq hT x.
have h1 : opnorm2_le (cov *m Wq) (varv * varc * bq).
  apply: opnorm2_le_mul; [ | exact: opnorm2_le_cov | exact: hq].
  by apply: mulr_ge0; [exact: varv_ge0 | exact: varc_ge0].
have h2 := opnorm2_le_scale (T^-1) h1.
have hle : (T^-1) ^+ 2 * (varv * varc * bq) <= 1.
  rewrite exprVn mulrC ler_pdivrMr ?mul1r //.
  by rewrite exprn_gt0.
by apply: le_trans (h2 x) _; apply: (ler_wpM2r (nsq_ge0 x)); exact: hle.
Qed.

End CovarianceOperatorNorm.

(** ** El umbral tal como lo enuncia el paper (K.3)

    Con V_j = Wv e_j, C_j = Wk e_j y R_E = max_j ||e_j||, la condición
    T >= ||Wq|| ||Wk|| ||Wv|| R_E^2 (en forma cuadrada,
    ||Wv||^2 R_E^2 * ||Wk||^2 R_E^2 * ||Wq||^2 <= T^2) da ||D_p b|| <= 1. *)

Section AttentionPaperThreshold.

Variable d : nat.
Variable J : finType.
Local Notation cV := 'cV[R]_d.

Variables (w : J -> R) (e : J -> cV).
Hypothesis w0 : forall j, 0 <= w j.
Hypothesis w1 : \sum_j w j = 1.

Variables (Wq Wk Wv : 'M[R]_d).
Variables (bq bk bv RE2 : R).
Hypothesis hq : opnorm2_le Wq bq.
Hypothesis hk : opnorm2_le Wk bk.
Hypothesis hv : opnorm2_le Wv bv.
Hypothesis bq0 : 0 <= bq.
Hypothesis bk0 : 0 <= bk.
Hypothesis bv0 : 0 <= bv.
Hypothesis hRE : forall j, nsq (e j) <= RE2.

Definition Vv (j : J) : cV := Wv *m e j.
Definition Cc (j : J) : cV := Wk *m e j.
Definition Vbar : cV := \sum_k w k *: Vv k.
Definition Cbar : cV := \sum_k w k *: Cc k.

(** Cov_w(V,C), la matriz del Apéndice C. *)
Definition Covw : 'M[R]_d := cov w (fun j => Vv j - Vbar) (fun j => Cc j - Cbar).

Lemma varv_bound : varv w (fun j => Vv j - Vbar) <= bv * RE2.
Proof.
rewrite /varv /Vbar; apply: (varv_centered_le w0 w1) => j.
by apply: le_trans (hv (e j)) _; apply: ler_wpM2l => //; exact: hRE.
Qed.

Lemma varc_bound : varc w (fun j => Cc j - Cbar) <= bk * RE2.
Proof.
rewrite /varc /Cbar; apply: (varv_centered_le w0 w1) => j.
by apply: le_trans (hk (e j)) _; apply: ler_wpM2l => //; exact: hRE.
Qed.

Theorem attention_nonexpansive_paper (T : R) :
  0 < T -> bv * RE2 * (bk * RE2) * bq <= T ^+ 2 ->
  opnorm2_le (T^-1 *: (Covw *m Wq)) 1.
Proof.
move=> T0 hT; apply: (attention_nonexpansive w0 T0 hq).
apply: le_trans hT; apply: ler_pM => //.
- by rewrite mulr_ge0 ?varv_ge0 ?varc_ge0.
- apply: ler_pM => //; [exact: varv_ge0 | exact: varc_ge0 |
                        exact: varv_bound | exact: varc_bound].
Qed.

End AttentionPaperThreshold.

(** ** La suavidad del Hessiano en el campo saciado (Lema 4 de la Observación 9)

    Con V := C (campo saciado), el Hessiano de phi(p) = ln sum exp(<N,C_i>/T)
    es Hess = (1/T^2) Wq^T Cov_w(C,C) Wq (identidad de fluctuación-disipación
    con V := C, §0.1 de la fuente), y su forma cuadrática satisface

        x^T Hess x <= L ||x||^2,   L := ||Wq||^2 ||Wk||^2 R_E^2 / T^2,

    reutilizando la cota Var_w(C) <= ||Wk||^2 R_E^2 de [varc_bound].  Como Hess
    es simétrica semidefinida positiva (conjugación de la autocovarianza, que
    lo es), la cota de forma cuadrática es exactamente ||Hess||_op <= L: el
    supremo de la forma cuadrática sobre la esfera unidad es el mayor autovalor
    de una matriz simétrica.  Esa es la cota de suavidad del Lema 4 de
    [sources/umbral-rapido-lento-cierre-regimen-saciado.md].

    La cota se mecaniza en forma cruzada ([hessian_qform_le]: multiplicar por
    T^2 evita raíces e inversas), y [hessian_smooth] es exactamente el
    enunciado del Lema 4 con L := bq bk RE2 / T^2. *)

Section HessianSmoothness.

Variable d : nat.
Variable J : finType.
Local Notation cV := 'cV[R]_d.

Variables (w : J -> R) (e : J -> cV).
Hypothesis w0 : forall j, 0 <= w j.
Hypothesis w1 : \sum_j w j = 1.

Variables (Wq Wk : 'M[R]_d).
Variables (bq bk RE2 : R).
Hypothesis hq : opnorm2_le Wq bq.
Hypothesis hk : opnorm2_le Wk bk.
Hypothesis bq0 : 0 <= bq.
Hypothesis bk0 : 0 <= bk.
Hypothesis hRE : forall j, nsq (e j) <= RE2.

Definition SCc (j : J) : cV := Wk *m e j.
Definition SCbar : cV := \sum_k w k *: SCc k.

(** La autocovarianza Cov_w(C,C): las dos familias son la misma, centrada. *)
Definition CCov : 'M[R]_d := cov w (fun j => SCc j - SCbar) (fun j => SCc j - SCbar).

(** El Hessiano de phi como matriz: (1/T^2) Wq^T Cov_w(C,C) Wq. *)
Definition Hess (T : R) : 'M[R]_d := (T ^- 1) ^+ 2 *: (Wq^T *m CCov *m Wq).

(** La forma cuadrática de la autocovarianza es la suma ponderada de cuadrados
    de productos internos. *)
Lemma qform_CCov (x : cV) :
  dotp x (CCov *m x) = \sum_j w j * (dotp (SCc j - SCbar) x) ^+ 2.
Proof.
rewrite /CCov cov_mul dotpC dotp_sumZ.
by apply: eq_bigr => j _; rewrite -mulrA -expr2.
Qed.

(** ... y no supera Var_w(C) ||x||^2 (Cauchy-Schwarz por término). *)
Lemma qform_CCov_le (x : cV) :
  dotp x (CCov *m x) <= varc w (fun j => SCc j - SCbar) * nsq x.
Proof.
rewrite qform_CCov /varc mulr_suml; apply: ler_sum => j _.
rewrite -mulrA; apply: ler_wpM2l => //; exact: cauchy_schwarz.
Qed.

(** [dotp x (M^T y) = dotp (M x) y] y linealidad del escalado. *)
Lemma dotpM (M : 'M[R]_d) (x y : cV) : dotp x (M^T *m y) = dotp (M *m x) y.
Proof.
rewrite /dotp.
transitivity (\sum_(i < d) \sum_(k < d) (x i 0 * M k i) * y k 0).
  apply: eq_bigr => i _; rewrite mxE mulr_sumr.
  by apply: eq_bigr => k _; rewrite mxE mulrA.
rewrite exchange_big /=; apply: eq_bigr => k _.
rewrite mxE mulr_suml.
by apply: eq_bigr => i _; rewrite [x i 0 * M k i]mulrC.
Qed.

Lemma dotpZ (s : R) (x y : cV) : dotp x (s *: y) = s * dotp x y.
Proof.
rewrite /dotp.
transitivity (\sum_(i < d) s * (x i 0 * y i 0)).
  by apply: eq_bigr => i _; rewrite mxE mulrA [x i 0 * s]mulrC -mulrA.
by rewrite -mulr_sumr.
Qed.

(** La forma cuadrática del Hessiano es (1/T^2) veces la de la autocovarianza
    evaluada en Wq x. *)
Lemma hess_qform (T : R) (x : cV) :
  dotp x (Hess T *m x)
  = (T ^- 1) ^+ 2 * \sum_j w j * (dotp (SCc j - SCbar) (Wq *m x)) ^+ 2.
Proof.
rewrite /Hess -scalemxAl -mulmxA -mulmxA dotpZ.
rewrite dotpM qform_CCov.
by [].
Qed.

(** Reordenamiento de un producto de cuatro factores: (a b)(c d) = (c a) b d. *)
Lemma rearrange4 (a b c u : R) : (a * b) * (c * u) = (c * a) * b * u.
Proof.
rewrite mulrA.
rewrite [(a * b) * c]mulrC.
rewrite mulrA.
by [].
Qed.

(** Cadena de cotas compartida por los dos enunciados: la forma cuadrática del
    Hessiano queda acotada por (1/T^2) (bq bk RE2) ||x||^2. *)
Lemma hess_qform_chain (T : R) (x : cV) :
  dotp x (Hess T *m x) <= (T ^- 1) ^+ 2 * ((bq * bk * RE2) * nsq x).
Proof.
have hq1 := qform_CCov_le (Wq *m x).
have varc0 : 0 <= varc w (fun j => SCc j - SCbar).
  by apply: sumr_ge0 => j _; rewrite mulr_ge0 // nsq_ge0.
have hq2 : varc w (fun j => SCc j - SCbar) * nsq (Wq *m x)
          <= varc w (fun j => SCc j - SCbar) * (bq * nsq x).
  apply: ler_wpM2l => //; exact: varc0.
have varc_b : varc w (fun j => SCc j - SCbar) <= bk * RE2.
  rewrite /varc /SCbar; apply: (varv_centered_le w0 w1) => j.
  apply: le_trans (hk (e j)) _; apply: ler_wpM2l => //; exact: hRE.
have hq3 : varc w (fun j => SCc j - SCbar) * (bq * nsq x)
          <= (bk * RE2) * (bq * nsq x).
  apply: (ler_wpM2r (mulr_ge0 bq0 (nsq_ge0 x))); exact: varc_b.
have hchain : dotp (Wq *m x) (CCov *m (Wq *m x))
              <= (bk * RE2) * (bq * nsq x).
  exact: le_trans hq1 (le_trans hq2 hq3).
have hmain : dotp x (Hess T *m x) <= (T ^- 1) ^+ 2 * (bk * RE2 * (bq * nsq x)).
  rewrite hess_qform.
  apply: (ler_wpM2l (sqr_ge0 (T ^- 1))).
  rewrite -qform_CCov.
  exact: hchain.
apply: le_trans hmain _.
rewrite (rearrange4 bk RE2 bq (nsq x)).
apply: (ler_wpM2l (sqr_ge0 (T ^- 1))); exact: lexx.
Qed.

(** Forma cruzada (sin divisiones): T^2 x^T Hess x <= (bq bk RE2) ||x||^2. *)
Theorem hessian_qform_le (T : R) :
  0 < T -> forall x : cV,
  T ^+ 2 * dotp x (Hess T *m x) <= (bq * bk * RE2) * nsq x.
Proof.
move=> T0 x.
have hmul : T ^+ 2 * ((T ^- 1) ^+ 2 * ((bq * bk * RE2) * nsq x))
            <= (bq * bk * RE2) * nsq x.
  rewrite mulrA -exprMn.
  rewrite [T * T ^- 1]mulrC.
  rewrite (mulVf (lt0r_neq0 T0)).
  rewrite expr1n mul1r.
  exact: lexx.
by apply: le_trans (ler_wpM2l (sqr_ge0 T) (hess_qform_chain T x)) hmul.
Qed.

(** El enunciado del Lema 4: x^T Hess x <= L ||x||^2 con L = ||Wq||^2 ||Wk||^2
    R_E^2 / T^2. *)
Theorem hessian_smooth (T L : R) :
  0 < T -> L = bq * bk * RE2 / T ^+ 2 ->
  forall x : cV, dotp x (Hess T *m x) <= L * nsq x.
Proof.
move=> T0 hL x.
apply: le_trans (hess_qform_chain T x) _.
rewrite hL.
rewrite mulrA exprVn.
rewrite [(T ^+ 2) ^- 1 * (bq * bk * RE2)]mulrC.
by [].
Qed.

End HessianSmoothness.
