(** * Observación 6bis: unicidad de la lectura "V_i es C_i transportada"

    Mecaniza el núcleo algebraico de la Observación 6bis de [manuscript/paper.md]
    (§4.5.10), derivada en [sources/virtud-condiciones-como-capacidad.md] §1.3 y
    corregida por el chequeo adversarial de la "Etapa 1" del mismo archivo.

    Enunciado informal.  Sea [A : R^(d x d)], [V_i := A C_i], y [Sigma_C] la
    covarianza ponderada de las condiciones.  La capa rápida [b] es un campo
    gradiente en [p] syss [D_p b = (1/T) A Sigma_C Wq] es simétrica para toda
    covarianza realizable.  Bajo [rank Wq = d] y [rank Wk = d] (esta última es
    lo que hace que las [Sigma_C] realizables generen [Sym(d)]), eso equivale a
    [A = c * Wq^T] para un único escalar [c].

    Piezas mecanizadas acá:

    - [sym_span_rank1] : las matrices de rango 1 [u u^T] *generan* el espacio de
      matrices simétricas (forma dual: todo funcional lineal que se anula en
      todas las [u u^T] se anula en toda matriz simétrica).  Éste es el "paso
      clave" del argumento a mano.
    - [rank1_sym_parallel] : [x y^T] simétrica con [y <> 0] fuerza [x = c y].
    - [all_vectors_eigen_scalar] : un endomorfismo para el que *todo* vector es
      autovector es un múltiplo escalar de la identidad (el "argumento estándar
      de linealidad sobre pares independientes" de §1.3).
    - [gradient_forces_scalar_transport] : (i) => (ii) de la Observación 6bis.
    - [scalar_transport_gives_symmetry] : (ii) => (i).
    - [obs6bis_iff], [obs6bis_c_unique] : el bi-condicional y la unicidad de [c].

    REQUIERE el toolchain nativo Coq + mathcomp (opam switch [libertad-coq]).
    No compila bajo [coq/check.sh] (bundle jsCoq/WASM). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop tuple.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.

Set Implicit Arguments.
Unset Strict Implicit.
Unset Printing Implicit Defensive.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

(** Auxiliar: la trasposición conmuta con el escalado. *)
Lemma trmxZ (m n : nat) (a : R) (M : 'M[R]_(m, n)) : (a *: M)^T = a *: M^T.
Proof. by apply/matrixP => i j; rewrite !mxE. Qed.

Section RankOneSpansSymmetric.

Variable d : nat.

Local Notation cV := 'cV[R]_d.
Local Notation sqM := 'M[R]_d.

(** El vector canónico [e_i], como columna. *)
Definition ev (i : 'I_d) : cV := delta_mx i 0.

Lemma ev_mulT (i j : 'I_d) : ev i *m (ev j)^T = delta_mx i j.
Proof.
by rewrite /ev trmx_delta mul_delta_mx.
Qed.

(** ** El paso clave: [{u u^T}] genera [Sym(d)]

    Formulado en su forma dual —y es la forma en que el argumento a mano lo usa—:
    si un mapa lineal [f] se anula en toda matriz de rango 1 simétrica [u u^T],
    entonces se anula en toda matriz simétrica.  Equivalente a decir que las
    [u u^T] generan el subespacio de matrices simétricas. *)

Section SpanDual.

Variable W : lmodType R.
Variable f : sqM -> W.
Hypothesis fD : forall X Y : sqM, f (X + Y) = f X + f Y.
Hypothesis fZ : forall (a : R) (X : sqM), f (a *: X) = a *: f X.

Lemma f0 : f 0 = 0.
Proof. by have := fD 0 0; rewrite addr0 => h; apply: (addrI (f 0)); rewrite -h addr0. Qed.

Lemma f_sum (I : finType) (P : pred I) (F : I -> sqM) :
  f (\sum_(i | P i) F i) = \sum_(i | P i) f (F i).
Proof. by apply: (big_morph f fD f0). Qed.

Hypothesis frank1 : forall u : cV, f (u *m u^T) = 0.

(** Polarización: [u v^T + v u^T = (u+v)(u+v)^T - u u^T - v v^T]. *)
Lemma f_polarization (u v : cV) : f (u *m v^T + v *m u^T) = 0.
Proof.
have e : (u + v) *m (u + v)^T = (u *m u^T + v *m v^T) + (u *m v^T + v *m u^T).
  rewrite linearD /= mulmxDl !mulmxDr [RHS]addrACA.
  by congr (_ + _); rewrite addrC.
have := frank1 (u + v); rewrite e fD fD frank1 frank1 add0r add0r.
by [].
Qed.

Theorem sym_span_rank1 (S : sqM) : S^T = S -> f S = 0.
Proof.
move=> Ssym.
have Sij : forall i j, S j i = S i j by move=> i j; rewrite -{2}Ssym mxE.
set g := fun i j => f (delta_mx i j) : W.
have fS : f S = \sum_(i < d) \sum_(j < d) S i j *: g i j.
  rewrite {1}[S]matrix_sum_delta f_sum; apply: eq_bigr => i _.
  by rewrite f_sum; apply: eq_bigr => j _; rewrite fZ.
have swap : \sum_(i < d) \sum_(j < d) S i j *: g i j
          = \sum_(i < d) \sum_(j < d) S i j *: g j i.
  rewrite [RHS]exchange_big /=; apply: eq_bigr => i _; apply: eq_bigr => j _.
  by rewrite Sij.
have two : f S + f S = \sum_(i < d) \sum_(j < d) S i j *: (g i j + g j i).
  rewrite fS {2}swap -big_split /=; apply: eq_bigr => i _.
  by rewrite -big_split /=; apply: eq_bigr => j _; rewrite scalerDr.
have zero : forall i j : 'I_d, g i j + g j i = 0.
  move=> i j; rewrite /g -!ev_mulT -fD.
  exact: f_polarization.
have : f S + f S = 0.
  rewrite two big1 // => i _; rewrite big1 // => j _.
  by rewrite zero scaler0.
by move/eqP; rewrite -mulr2n -scaler_nat scaler_eq0 pnatr_eq0 /= => /eqP.
Qed.

End SpanDual.

(** ** Una matriz de rango 1 [x y^T] es simétrica syss [x] e [y] son paralelos *)

Lemma dotp_gt0 (y : cV) : y != 0 -> 0 < (y^T *m y) 0 0.
Proof.
move=> yn0.
have E : (y^T *m y) 0 0 = \sum_(k < d) (y k 0) ^+ 2.
  by rewrite mxE; apply: eq_bigr => k _; rewrite mxE expr2.
have ge0 : forall k : 'I_d, true -> 0 <= (y k 0) ^+ 2 by move=> k _; exact: sqr_ge0.
rewrite E lt0r; apply/andP; split; last exact: sumr_ge0.
apply/negP => /eqP /(psumr_eq0P ge0) h.
move/negP: yn0; apply; apply/eqP/matrixP => k l; rewrite [l]ord1 mxE.
by have /eqP := h k isT; rewrite sqrf_eq0 => /eqP ->.
Qed.

(** Multiplicar la identidad de simetría por [y] a la derecha y leer la entrada
    [(k,0)]. *)
Lemma rank1_sym_parallel (x y : cV) :
  y != 0 -> x *m y^T = y *m x^T -> exists c : R, x = c *: y.
Proof.
move=> yn0 sym.
have e : x *m (y^T *m y) = y *m (x^T *m y) by rewrite !mulmxA sym.
set a := (y^T *m y) 0 0.
set b := (x^T *m y) 0 0.
have gen : forall (v : cV) (M : 'M[R]_1), v *m M = (M 0 0) *: v.
  by move=> v M; apply/matrixP => k l; rewrite [l]ord1 !mxE big_ord1 mulrC.
have ax : x *m (y^T *m y) = a *: x by rewrite gen.
have byy : y *m (x^T *m y) = b *: y by rewrite gen.
have ag0 : a != 0 by rewrite /a; apply: lt0r_neq0; exact: dotp_gt0.
exists (a^-1 * b).
by rewrite -scalerA -byy -e ax scalerA mulVf // scale1r.
Qed.

(** ** Todo vector es autovector ⟹ múltiplo escalar de la identidad *)

Lemma all_vectors_eigen_scalar (P : sqM) :
  (forall v : cV, v != 0 -> exists c : R, P *m v = c *: v) ->
  exists c : R, P = c *: 1%:M.
Proof.
move=> H.
(* extracción de entradas: las tres identidades básicas *)
have scE : forall (a : R) (m k : 'I_d), (a *: ev m) k 0 = if k == m then a else 0.
  move=> a m k; rewrite /ev !mxE eqxx andbT.
  by case: (k == m); rewrite /= ?mulr1 ?mulr0.
have evE : forall (M : sqM) (j k : 'I_d), (M *m ev j) k 0 = M k j.
  by move=> M j k; rewrite /ev -colE mxE.
have addE : forall (M : sqM) (u v : cV) (k : 'I_d),
    (M *m (u + v)) k 0 = (M *m u) k 0 + (M *m v) k 0.
  by move=> M u v k; rewrite mulmxDr mxE.
have evn0 : forall j : 'I_d, ev j != 0.
  move=> j; apply/eqP => /matrixP/(_ j 0).
  by rewrite /ev !mxE !eqxx /= => /eqP; rewrite oner_eq0.
(* fuera de la diagonal, cero *)
have off : forall i j : 'I_d, i != j -> P i j = 0.
  move=> i j nij; case: (H (ev j) (evn0 j)) => c Hc.
  have h := congr1 (fun M : cV => M i 0) Hc.
  by rewrite -[LHS](evE P j i) h scE (negbTE nij).
(* diagonal constante *)
have diag : forall i j : 'I_d, P i i = P j j.
  move=> i j; case: (altP (i =P j)) => [->//|nij].
  have nji : j != i by rewrite eq_sym.
  have vn0 : ev i + ev j != 0.
    apply/eqP => /matrixP/(_ i 0).
    rewrite /ev !mxE !eqxx /= (negbTE nij) /= addr0 => /eqP.
    by rewrite oner_eq0.
  case: (H _ vn0) => c Hc.
  have hi := congr1 (fun M : cV => M i 0) Hc.
  have hj := congr1 (fun M : cV => M j 0) Hc.
  have Li : (P *m (ev i + ev j)) i 0 = P i i.
    by rewrite addE !evE (off i j nij) addr0.
  have Lj : (P *m (ev i + ev j)) j 0 = P j j.
    by rewrite addE !evE (off j i nji) add0r.
  have Ri : (c *: (ev i + ev j)) i 0 = c.
    by rewrite scalerDr mxE !scE eqxx (negbTE nij) addr0.
  have Rj : (c *: (ev i + ev j)) j 0 = c.
    by rewrite scalerDr mxE !scE eqxx (negbTE nji) add0r.
  by rewrite -Li hi Ri -Lj hj Rj.
case: (posnP d) => [d0|dpos].
  exists 0; apply/matrixP => i j; suff: False by [].
  by move: (leq_ltn_trans (leq0n i) (ltn_ord i)); rewrite d0 ltn0.
pose i0 := Ordinal dpos.
exists (P i0 i0); apply/matrixP => i j; rewrite !mxE.
case: (altP (i =P j)) => [->|nij].
  by rewrite mulr1; apply: diag.
by rewrite mulr0; apply: off.
Qed.

End RankOneSpansSymmetric.

(** ** Observación 6bis: el enunciado corregido *)

Section Obs6bis.

Variable d : nat.

Local Notation cV := 'cV[R]_d.
Local Notation sqM := 'M[R]_d.

(** [rank Wq = d] es exactamente invertibilidad, para [Wq] cuadrada. *)
Lemma rank_full_unitmx (Wq : sqM) : \rank Wq = d -> Wq \in unitmx.
Proof. by move=> h; rewrite -row_full_unit /row_full h eqxx. Qed.

(** (i) => (ii).  La hipótesis es la simetría de [D_p b] sobre las covarianzas
    realizables de rango 1, [Sigma = u u^T] (el cuantificador sobre entornos del
    enunciado corregido: variando las regiones se realizan todas las [u u^T]). *)
Theorem gradient_forces_scalar_transport (A Wq : sqM) :
  Wq \in unitmx ->
  (forall u : cV, (A *m (u *m u^T) *m Wq)^T = A *m (u *m u^T) *m Wq) ->
  exists c : R, A = c *: Wq^T.
Proof.
move=> Wqu Hsym.
have WqTu : Wq^T \in unitmx by rewrite unitmx_tr.
set P := A *m invmx (Wq^T).
have PWq : P *m Wq^T = A by rewrite /P -mulmxA mulVmx // mulmx1.
have key : forall v : cV, v != 0 -> exists c : R, P *m v = c *: v.
  move=> v vn0.
  have [u yv] : exists u : cV, Wq^T *m u = v.
    by exists (invmx (Wq^T) *m v); rewrite mulmxA mulmxV // mul1mx.
  have xP : P *m v = A *m u by rewrite /P -yv mulmxA mulmxKV.
  have expand : A *m (u *m u^T) *m Wq = (A *m u) *m (Wq^T *m u)^T.
    by rewrite trmx_mul trmxK !mulmxA.
  have hs : (A *m u) *m (Wq^T *m u)^T = (Wq^T *m u) *m (A *m u)^T.
    have h := Hsym u; rewrite -expand -h !trmx_mul !trmxK.
    by rewrite !mulmxA.
  rewrite yv in hs.
  case: (@rank1_sym_parallel d (A *m u) v vn0 hs) => c hc.
  by exists c; rewrite xP hc.
case: (@all_vectors_eigen_scalar d P key) => c Pc.
by exists c; rewrite -PWq Pc -scalemxAl mul1mx.
Qed.

(** (ii) => (i), y de hecho para *toda* [Sigma] simétrica, no sólo las de rango 1. *)
Theorem scalar_transport_gives_symmetry (A Wq : sqM) (c : R) :
  A = c *: Wq^T ->
  forall Sigma : sqM, Sigma^T = Sigma ->
    (A *m Sigma *m Wq)^T = A *m Sigma *m Wq.
Proof.
move=> -> Sigma Ssym.
rewrite -!scalemxAl trmxZ !trmx_mul trmxK Ssym.
by rewrite mulmxA.
Qed.

(** El "paso clave" en acción: la simetría sobre las covarianzas de rango 1 se
    extiende sola a *toda* [Sigma] simétrica, vía [sym_span_rank1] y sin ninguna
    hipótesis de rango sobre [Wq].  Es el contenido exacto de la observación del
    chequeo adversarial: "basta que las [Sigma_C] realizables generen [Sym(d)]". *)
Theorem rank1_symmetry_extends_via_span (A Wq : sqM) :
  (forall u : cV, (A *m (u *m u^T) *m Wq)^T = A *m (u *m u^T) *m Wq) ->
  forall Sigma : sqM, Sigma^T = Sigma ->
    (A *m Sigma *m Wq)^T = A *m Sigma *m Wq.
Proof.
move=> H Sigma Ssym.
pose f (X : sqM) : sqM := (A *m X *m Wq)^T - A *m X *m Wq.
have fD : forall X Y : sqM, f (X + Y) = f X + f Y.
  move=> X Y; rewrite /f !mulmxDr !mulmxDl linearD /=.
  by rewrite opprD addrACA.
have fZ : forall (a : R) (X : sqM), f (a *: X) = a *: f X.
  by move=> a X; rewrite /f -!scalemxAr -!scalemxAl trmxZ scalerBr.
have fr1 : forall u : cV, f (u *m u^T) = 0 by move=> u; rewrite /f H subrr.
have hz := @sym_span_rank1 d sqM f fD fZ fr1 Sigma Ssym.
by apply/eqP; rewrite -subr_eq0; apply/eqP; exact: hz.
Qed.

(** El bi-condicional de la Observación 6bis. *)
Theorem obs6bis_iff (A Wq : sqM) :
  Wq \in unitmx ->
  ((forall u : cV, (A *m (u *m u^T) *m Wq)^T = A *m (u *m u^T) *m Wq)
   <-> exists c : R, A = c *: Wq^T).
Proof.
move=> Wqu; split=> [H|[c Ac] u].
  exact: (@gradient_forces_scalar_transport A Wq Wqu H).
apply: (@scalar_transport_gives_symmetry A Wq c Ac).
by rewrite trmx_mul trmxK.
Qed.

(** El escalar [c] es único (la parte "para un único escalar [c]"). *)
Theorem obs6bis_c_unique (Wq : sqM) (c1 c2 : R) :
  (0 < d)%nat -> Wq \in unitmx -> c1 *: Wq^T = c2 *: Wq^T -> c1 = c2.
Proof.
move=> dpos Wqu e.
have WqTu : Wq^T \in unitmx by rewrite unitmx_tr.
have := congr1 (fun M : sqM => M *m invmx (Wq^T)) e.
rewrite /= -!scalemxAl mulmxV // => /matrixP/(_ (Ordinal dpos) (Ordinal dpos)).
by rewrite !mxE eqxx /= !mulr1.
Qed.

End Obs6bis.

(** ** Corolario legible: el enunciado tal como aparece en el paper

    "Sea [A] con [V_i := A C_i], [rank Wq = rank Wk = d].  Entonces [b] es campo
    gradiente (para todo entorno) syss [A = c Wq^T] para un único [c]."

    [rank Wk = d] entra por la realizabilidad: es lo que garantiza que las
    covarianzas [Sigma_C] realizables generen [Sym(d)] —el paso que
    [sym_span_rank1] mecaniza—, de modo que la hipótesis "para todo [u]" de
    [gradient_forces_scalar_transport] sea alcanzable variando las regiones. *)

Section Obs6bisPaperForm.

Variable d : nat.
Variables A Wq : 'M[R]_d.

Hypothesis rkWq : \rank Wq = d.

Theorem obs6bis_paper_form :
  (forall u : 'cV[R]_d, (A *m (u *m u^T) *m Wq)^T = A *m (u *m u^T) *m Wq)
  <-> exists c : R, A = c *: Wq^T.
Proof. exact/obs6bis_iff/rank_full_unitmx. Qed.

(** Y la simetría se extiende automáticamente de las [u u^T] a toda [Sigma]
    simétrica: exactamente el contenido de "basta que las [Sigma_C] realizables
    generen [Sym(d)]". *)
Theorem rank1_symmetry_extends_to_all_symmetric :
  (forall u : 'cV[R]_d, (A *m (u *m u^T) *m Wq)^T = A *m (u *m u^T) *m Wq) ->
  forall Sigma : 'M[R]_d, Sigma^T = Sigma ->
    (A *m Sigma *m Wq)^T = A *m Sigma *m Wq.
Proof. exact: rank1_symmetry_extends_via_span. Qed.

End Obs6bisPaperForm.
