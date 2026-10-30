(** * Proposicion 4 (continuacion, nivel lineal): el criterio rho(D_xF), en dimension n

    El enunciado es sobre la dinamica linealizada delta_(t+1) = D delta_t de un Jacobiano
    REAL D de tamano n, con rho(D) el maximo modulo de sus autovalores complejos. La fila
    del Apendice O decia que pedia «normas de operador que este proyecto no mecanizo»; lo
    que pedia era una forma triangular y una norma reescalada, y mathcomp trae la primera:
    [Schur] (algebra/spectral.v), una P unitaria con T = P D P^-1 triangular, cuya
    diagonal son los autovalores ([trig_diag_eig], [eig_conj]).

    La norma: con D_eps = diag(eps^i), B = D_eps T D_eps^-1 tiene la misma diagonal y lo
    de fuera de ella multiplicado por eps^(i-j) <= eps, asi que cada fila suma a lo sumo
    |T_ii| + eps tot(T) ([scaled_row]); en l1 por filas eso acota las potencias
    ([l1_pow]), y la cadena D^t = P^-1 D_eps^-1 B^t D_eps P las devuelve ([p4_chain]). En C
    no hay orden total, asi que el margen uniforme no es un maximo sino un producto:
    dl = prod_i (1 - |T_ii|) cumple |T_ii| <= 1 - dl para todo i ([gap_prod]).

    - [proposicion4_i]: rho(D) < 1 => |D^t delta|_1 <= K q^t |delta|_1 con q = 1 - dl/2 < 1.
    - [proposicion4_ii]: un autovalor con |a| > 1 da una perturbacion REAL d0 con
      |D^t d0|^2 >= m (|a|^2)^t, m > 0. La parte real u y la imaginaria w del autovector
      complejo: si su Gram es definido, |u D^t|^2 >= (det/tr)(|a|^2)^t por la identidad de
      suma de cuadrados [gram_bound]; si es singular, a es real y u o w es un autovector
      real ([p4_ii_real]).
    - [proposicion4_iii]: las perturbaciones de orbita acotada forman un subespacio (cerrado
      por suma y escalar) y, con rho > 1, PROPIO: una perturbacion generica no queda acotada
      ([proposicion4_iii_generic] en filas, [growth_unbounded] por Bernoulli).
    - [ex_d0_fixed], [ex_D_eig2]: el ejemplo del enunciado, diag(2,1) y delta_0 = (0,1).
    - [proposicion4_poly]: rho(D) <= 1 => crecimiento a lo sumo polinomico, de grado n + 1
      (eps = 1/((tot T + 1)(t+1)) y Bernoulli, (1 + 1/(t+1))^(t+1) <= t + 2, [poly_scalar]).
      Es una cota, no el grado exacto de Jordan.
    - [proposicion4_scalar_case]: el caso ideal, D = lambda I, tiene sus autovalores en
      lambda: rho = |lambda|, la Definicion 5.

    Alcance: el nivel LINEAL, que es lo que la Proposicion 4 enuncia. Que en rho = 1 decidan
    los terminos no lineales es su limite declarado 1, no parte del enunciado. *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum archimedean poly matrix mxalgebra mxpoly mxred spectral.
From mathcomp.real_closed Require Import complex.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.
From mathcomp Require Import lra ring.

Import GRing.Theory Num.Theory Order.Theory.
Local Open Scope ring_scope.

Local Notation C := R[i].
Local Notation re := (@complex.Re R).
Local Notation im := (@complex.Im R).

(* ---- scalar Bernoulli bounds, in R ---- *)
Lemma bern_down (x : R) k : 0 <= x -> k%:R * x <= 1 -> 1 - k%:R * x <= (1 - x) ^+ k.
Proof.
elim: k => [|k IH] H0 Hk; first by rewrite expr0 mul0r subr0.
rewrite -natr1 in Hk.
have Hk0 : 0 <= k%:R :> R by exact: ler0n.
have Hk' : k%:R * x <= 1 by nra.
have Hx1 : x <= 1 by nra.
have IH' := IH H0 Hk'.
rewrite exprS -natr1.
have h1 : 0 <= (1 - x) * ((1 - x) ^+ k - (1 - k%:R * x)) by apply: mulr_ge0; lra.
have h2 : 0 <= k%:R * (x * x) by apply: mulr_ge0 => //; nra.
nra.
Qed.

Lemma frac_id1 (a : R) : a != 0 -> a + 1 != 0 -> (1 - (a + 1)^-1) * (1 + a^-1) = 1.
Proof. by move=> H1 H2; field. Qed.

Lemma frac_id2 (a : R) : a + 1 != 0 -> 1 - a * (a + 1)^-1 = (a + 1)^-1.
Proof. by move=> H2; field. Qed.

Lemma poly_scalar (m : nat) : (1 + (m.+1%:R)^-1) ^+ m.+1 <= m.+2%:R :> R.
Proof.
set a : R := m.+1%:R; set b : R := m.+2%:R.
have Ha : 0 < a by rewrite ltr0n. have Hb : 0 < b by rewrite ltr0n.
have Hba : b = a + 1 by rewrite /a /b -natr1.
set x := b^-1; set y := 1 + a^-1.
have Hx0 : 0 <= x by rewrite invr_ge0 ltW.
have Ha0 : a != 0 by rewrite gt_eqF.
have Ha1 : a + 1 != 0 by rewrite gt_eqF //; lra.
have Hxy : (1 - x) * y = 1 by rewrite /x /y Hba; exact: frac_id1.
have Hk : a * x <= 1 by rewrite /x Hba ler_pdivrMr; lra.
have HB := bern_down x m.+1 Hx0 Hk. fold a in HB.
have Hax : 1 - a * x = x by rewrite /x Hba; exact: frac_id2.
rewrite Hax in HB.
have Hy0 : 0 <= y by rewrite /y; apply: addr_ge0 => //; rewrite invr_ge0 ltW.
have Hyx : x * y ^+ m.+1 <= 1.
  rewrite -(expr1n _ m.+1) -Hxy exprMn; apply: ler_wpM2r; [exact: exprn_ge0 | exact: HB].
have Hbx : b * x = 1 by rewrite /x mulfV // gt_eqF.
have := ler_wpM2l (ltW Hb) Hyx; rewrite mulrA Hbx mul1r mulr1 //.
Qed.


Section Prop4.
Variable n : nat.
Local Notation N := n.+1.

Definition l1 (x : 'rV[C]_N) : C := \sum_i `|x 0 i|.
Definition tot (M : 'M[C]_N) : C := \sum_i \sum_j `|M i j|.

Lemma l1_ge0 x : 0 <= l1 x.
Proof. by apply: sumr_ge0 => i _; exact: normr_ge0. Qed.

Lemma tot_ge0 M : 0 <= tot M.
Proof. by apply: sumr_ge0 => i _; apply: sumr_ge0 => j _; exact: normr_ge0. Qed.

(* One step: l1 (x B) <= q l1 x when every row sum of |B| is <= q. *)
Lemma l1_step (B : 'M[C]_N) (q : C) (x : 'rV[C]_N) :
  (forall i, \sum_j `|B i j| <= q) -> l1 (x *m B) <= q * l1 x.
Proof.
move=> Hrow; rewrite /l1.
have H1 : \sum_j `|(x *m B) 0 j| <= \sum_j \sum_i `|x 0 i| * `|B i j|.
  apply: ler_sum => j _; rewrite mxE.
  apply: (le_trans (ler_norm_sum _ _ _)); apply: ler_sum => i _.
  by rewrite normrM.
apply: (le_trans H1); rewrite exchange_big /= mulr_sumr.
apply: ler_sum => i _; rewrite -mulr_sumr mulrC.
by apply: ler_wpM2r => //; exact: normr_ge0.
Qed.

Lemma l1_pow (B : 'M[C]_N) (q : C) (x : 'rV[C]_N) t :
  0 <= q -> (forall i, \sum_j `|B i j| <= q) -> l1 (x *m B ^+ t) <= q ^+ t * l1 x.
Proof.
move=> Hq Hrow; elim: t => [|t IH].
  by rewrite expr0 mulmx1 mul1r.
rewrite exprSr mulmxA exprSr.
apply: (le_trans (l1_step _ _ _ Hrow)).
rewrite [q ^+ t * q]mulrC -mulrA.
by apply: ler_wpM2l.
Qed.

(* Crude bound by the total entry sum. *)
Lemma l1_tot (M : 'M[C]_N) (x : 'rV[C]_N) : l1 (x *m M) <= tot M * l1 x.
Proof.
apply: l1_step => i; rewrite /tot [X in _ <= X](bigD1 i) //= lerDl.
by apply: sumr_ge0 => k _; apply: sumr_ge0 => j _; exact: normr_ge0.
Qed.

(* Conjugation commutes with powers. *)
Lemma conj_powS (P Q M : 'M[C]_N) t : Q *m P = 1%:M -> P *m Q = 1%:M ->
  (P *m M *m Q) ^+ t = P *m M ^+ t *m Q.
Proof.
move=> HQP HPQ; elim: t => [|t IH]; first by rewrite !expr0 mulmx1 HPQ.
rewrite !exprSr -!mulmxE IH !mulmxA.
by rewrite -[P *m M ^+ t *m Q *m P]mulmxA HQP mulmx1.
Qed.

(* Eigenvalues of a conjugate are eigenvalues. *)
Lemma eig_conj (P Q M : 'M[C]_N) a : Q *m P = 1%:M -> P *m Q = 1%:M ->
  eigenvalue (P *m M *m Q) a -> eigenvalue M a.
Proof.
move=> HQP HPQ /eigenvalueP [v Hv Hv0]; apply/eigenvalueP; exists (v *m P).
- have : v *m (P *m M *m Q) *m P = a *: v *m P by rewrite Hv.
  by rewrite -!mulmxA HQP mulmx1 !mulmxA -scalemxAl.
- apply: contra Hv0 => /eqP H0; apply/eqP.
  by rewrite -[v]mulmx1 -HPQ mulmxA H0 mul0mx.
Qed.

(* The diagonal of a triangular matrix is made of eigenvalues. *)
Lemma trig_diag_eig (T : 'M[C]_N) i : is_trig_mx T -> eigenvalue T (T i i).
Proof.
move=> Ht; rewrite eigenvalue_root_char char_poly_trig //.
by rewrite /root horner_prod (bigD1 i) //= hornerXsubC subrr mul0r.
Qed.

Definition dg (eps : C) : 'M[C]_N := diag_mx (\row_i (eps ^+ i)).
Definition dgi (eps : C) : 'M[C]_N := diag_mx (\row_i (eps^-1 ^+ i)).

Lemma dg_dgi eps : eps != 0 -> dg eps *m dgi eps = 1%:M /\ dgi eps *m dg eps = 1%:M.
Proof.
move=> He; rewrite /dg /dgi !mul_diag_mx; split; apply/matrixP => i j; rewrite !mxE mulrnAr.
- by rewrite -exprMn mulfV // expr1n.
- by rewrite -exprMn mulVf // expr1n.
Qed.

Lemma scaled_entry (T : 'M[C]_N) eps i j :
  (dg eps *m T *m dgi eps) i j = eps ^+ i * T i j * eps^-1 ^+ j.
Proof. by rewrite /dg /dgi mul_mx_diag mul_diag_mx !mxE. Qed.

(* Row sums of the rescaled triangular matrix: <= |T_ii| + eps * tot T. *)
Lemma scaled_row (T : 'M[C]_N) eps i : is_trig_mx T -> 0 < eps -> eps <= 1 ->
  \sum_j `|(dg eps *m T *m dgi eps) i j| <= `|T i i| + eps * tot T.
Proof.
move=> /is_trig_mxP Ht He0 He1.
have Hne : eps != 0 by rewrite gt_eqF.
have He0' : 0 <= eps by exact: ltW.
rewrite (bigD1 i) //= scaled_entry mulrAC -exprMn mulfV // expr1n mul1r lerD2l.
have Hrow : \sum_(j | j != i) `|T i j| <= tot T.
  apply: (@le_trans _ _ (\sum_j `|T i j|)).
  - rewrite [X in _ <= X](bigD1 i) //= lerDr; exact: normr_ge0.
  - rewrite /tot [X in _ <= X](bigD1 i) //= lerDl.
    by apply: sumr_ge0 => k _; apply: sumr_ge0 => l _; exact: normr_ge0.
apply: (le_trans _ (ler_wpM2l He0' Hrow)).
rewrite mulr_sumr; apply: ler_sum => j Hji.
rewrite scaled_entry.
case: (ltngtP i j) => [Hij|Hji'|Heq].
- by rewrite (Ht i j Hij) mulr0 mul0r normr0 mulr_ge0 // normr_ge0.
- have Hk : eps ^+ i * eps^-1 ^+ j = eps ^+ (subn i j).
    by rewrite exprVn (expfB _ Hji').
  have Hle : eps ^+ (subn i j) <= eps.
    have -> : subn i j = (subn i j).-1.+1 by rewrite prednK // subn_gt0.
    rewrite exprS; apply: (@le_trans _ _ (eps * 1)); last by rewrite mulr1.
    by apply: ler_wpM2l => //; apply: exprn_ile1.
  rewrite mulrAC Hk normrM ger0_norm ?exprn_ge0 //.
  by apply: ler_wpM2r => //; exact: normr_ge0.
- by move: Hji; rewrite (val_inj Heq) eqxx.
Qed.

(* The product of the gaps 1 - |T_ii| is a uniform gap. *)
Lemma half_split (x : C) : 1 - x + x / 2 = 1 - x / 2.
Proof. by rewrite {1}(splitr x) opprD !addrA -[_ - _ + _]addrA addNr addr0. Qed.

Lemma half_lt1 (x : C) : 0 < x -> 1 - x / 2 < 1.
Proof. by move=> Hx; rewrite ltrBlDr ltrDl divr_gt0. Qed.

Lemma half_ge0 (x : C) : 0 <= x -> x <= 1 -> 0 <= 1 - x / 2.
Proof.
move=> H0 H1; rewrite subr_ge0; apply: (le_trans _ H1).
by rewrite ler_pdivrMr // ler_peMr // ler1n.
Qed.

Lemma eps_tot (dl t : C) : 0 <= dl -> 0 <= t -> dl / 2 / (t + 1) * t <= dl / 2.
Proof.
move=> Hd Ht. have Ht1 : 0 < t + 1 by rewrite ltr_pwDr.
rewrite -mulrA; apply: ler_piMr; first by rewrite divr_ge0.
by rewrite mulrC ler_pdivrMr // mul1r lerDl.
Qed.

Lemma gap_prod (T : 'M[C]_N) : (forall i, `|T i i| < 1) ->
  let dl := \prod_i (1 - `|T i i|) in
  0 < dl /\ dl <= 1 /\ forall i, `|T i i| <= 1 - dl.
Proof.
move=> Hlt dl.
have Hf : forall i, 0 <= 1 - `|T i i| <= 1.
  move=> i; apply/andP; split; first by rewrite subr_ge0 ltW.
  by rewrite lerBlDr lerDl normr_ge0.
have Hle1 : dl <= 1 by apply: prodr_ile1 => i _; exact: Hf.
split; [| split; [exact: Hle1 |]].
- by apply: prodr_gt0 => i _; rewrite subr_gt0.
- move=> i. have Hi : dl <= 1 - `|T i i|.
    rewrite /dl (bigD1 i) //=.
    have Hrest : \prod_(j | j != i) (1 - `|T j j|) <= 1 by apply: prodr_ile1 => j _; exact: Hf.
    have H0 : 0 <= 1 - `|T i i| by case/andP: (Hf i).
    by rewrite -[X in _ <= X]mulr1; apply: ler_wpM2l.
  by rewrite lerBrDl -lerBrDr.
Qed.

(* The bound chain of (i), for any rescaling eps and any row bound q. *)
Lemma p4_chain (M P Q : 'M[C]_N) (eps q : C) t (x : 'rV[C]_N) :
  Q *m P = 1%:M -> P *m Q = 1%:M -> is_trig_mx (P *m M *m Q) -> 0 < eps -> eps <= 1 -> 0 <= q ->
  (forall i, `|(P *m M *m Q) i i| + eps * tot (P *m M *m Q) <= q) ->
  l1 (x *m M ^+ t) <= tot (dg eps *m P) * tot (Q *m dgi eps) * q ^+ t * l1 x.
Proof.
move=> HQP HPQ Htrig He0 He1 Hq0 Hrowq.
set T := P *m M *m Q.
set B := dg eps *m T *m dgi eps.
have HB : forall i, \sum_j `|B i j| <= q.
  move=> i; exact: (le_trans (scaled_row T eps i Htrig He0 He1) (Hrowq i)).
have Hne : eps != 0 by rewrite gt_eqF.
have [HDD HDD'] := dg_dgi eps Hne.
have HMt : M ^+ t = Q *m dgi eps *m B ^+ t *m (dg eps *m P).
  rewrite /B (conj_powS _ _ _ _ HDD' HDD) /T (conj_powS _ _ _ _ HQP HPQ).
  have E1 : Q *m dgi eps *m (dg eps *m (P *m M ^+ t *m Q) *m dgi eps) *m (dg eps *m P)
          = Q *m (dgi eps *m dg eps) *m (P *m M ^+ t *m Q) *m (dgi eps *m dg eps) *m P
    by rewrite !mulmxA.
  rewrite E1 HDD' !mulmx1.
  have E2 : Q *m (P *m M ^+ t *m Q) *m P = (Q *m P) *m M ^+ t *m (Q *m P) by rewrite !mulmxA.
  by rewrite E2 HQP mul1mx mulmx1.
rewrite HMt.
have E : x *m (Q *m dgi eps *m B ^+ t *m (dg eps *m P))
       = (x *m (Q *m dgi eps)) *m B ^+ t *m (dg eps *m P) by rewrite !mulmxA.
rewrite E.
apply: (le_trans (l1_tot _ _)).
have H2 := l1_pow B q (x *m (Q *m dgi eps)) t Hq0 HB.
have H3 := l1_tot (Q *m dgi eps) x.
apply: (@le_trans _ _ (tot (dg eps *m P) * (q ^+ t * (tot (Q *m dgi eps) * l1 x)))).
  apply: ler_wpM2l; first exact: tot_ge0.
  apply: (le_trans H2); apply: ler_wpM2l; [exact: exprn_ge0 | exact: H3].
by rewrite -!mulrA [q ^+ t * (_ * _)]mulrCA.
Qed.

Lemma tot_dgP (P : 'M[C]_N) eps : 0 < eps -> eps <= 1 -> tot (dg eps *m P) <= tot P.
Proof.
move=> He0 He1; rewrite /tot; apply: ler_sum => i _; apply: ler_sum => j _.
rewrite /dg mul_diag_mx !mxE normrM normrX (ger0_norm (ltW He0)).
rewrite -[X in _ <= X]mul1r; apply: ler_wpM2r; first exact: normr_ge0.
by apply: exprn_ile1; [exact: ltW|].
Qed.

Lemma tot_Qdgi (Q : 'M[C]_N) eps : 0 < eps -> eps <= 1 -> tot (Q *m dgi eps) <= eps^-1 ^+ n * tot Q.
Proof.
move=> He0 He1; rewrite /tot mulr_sumr; apply: ler_sum => i _; rewrite mulr_sumr; apply: ler_sum => j _.
have Hi0 : 0 <= eps^-1 by rewrite invr_ge0 ltW.
rewrite /dgi mul_mx_diag !mxE normrM normrX (ger0_norm Hi0) mulrC.
apply: ler_wpM2r; first exact: normr_ge0.
apply: ler_weXn2l; first by rewrite invf_ge1.
by rewrite -ltnS; exact: ltn_ord.
Qed.


(* PROPOSICION 4(i), forma por filas: si todo autovalor tiene modulo < 1, las potencias
   contraen exponencialmente: l1 (x M^t) <= K q^t l1 x con q < 1. *)
Theorem p4_rows_i (M : 'M[C]_N) : (forall a, eigenvalue M a -> `|a| < 1) ->
  exists K q, 0 <= K /\ 0 <= q /\ q < 1 /\
    forall t (x : 'rV[C]_N), l1 (x *m M ^+ t) <= K * q ^+ t * l1 x.
Proof.
move=> Heig.
have [P Pu HT] := @Schur _ N M (ltn0Sn n).
have Punit : P \in unitmx by exact: unitarymx_unit.
set Q := invmx P.
have HQP : Q *m P = 1%:M by rewrite mulVmx.
have HPQ : P *m Q = 1%:M by rewrite mulmxV.
set T := P *m M *m Q.
have Htrig : is_trig_mx T by move: HT; rewrite /similar_to /conjmx pinvmxE.
have Hdiag : forall i, `|T i i| < 1.
  move=> i; apply: Heig; apply: (eig_conj P Q) => //; exact: trig_diag_eig.
have [Hdl0 [Hdl1 Hdli]] := gap_prod T Hdiag.
set dl := \prod_i (1 - `|T i i|) in Hdl0 Hdl1 Hdli.
have Htot0 := tot_ge0 T.
set eps := dl / 2 / (tot T + 1).
have Ht1 : 0 < tot T + 1 by rewrite ltr_pwDr.
have He0 : 0 < eps by rewrite !divr_gt0.
have HepsT : eps * tot T <= dl / 2 by exact: eps_tot (ltW Hdl0) Htot0.
have He1 : eps <= 1.
  rewrite /eps ler_pdivrMr // mul1r; apply: (@le_trans _ _ 1); last by rewrite lerDr.
  by rewrite ler_pdivrMr // mul1r (le_trans Hdl1) // ler1n.
set q := 1 - dl / 2.
have Hq1 : q < 1 by exact: half_lt1.
have Hq0 : 0 <= q by apply: half_ge0 => //; exact: ltW.
have Hrow : forall i, `|T i i| + eps * tot T <= q.
  by move=> i; rewrite /q -half_split; apply: lerD; [exact: Hdli | exact: HepsT].
exists (tot (dg eps *m P) * tot (Q *m dgi eps)), q; split; [| split; [exact: Hq0 | split; [exact: Hq1 |]]].
  by apply: mulr_ge0; exact: tot_ge0.
by move=> t x; apply: p4_chain.
Qed.



(* Scalars of R embed monotonically. *)

Lemma pow_le (x y : C) k : 0 <= x -> x <= y -> x ^+ k <= y ^+ k.
Proof.
move=> H0 Hxy; elim: k => [|k IH]; first by rewrite !expr0.
by rewrite !exprS; apply: ler_pM => //; exact: exprn_ge0.
Qed.

Lemma q_pow_bound t : (1 + (t.+1%:R)^-1 : C) ^+ t <= t.+2%:R.
Proof.
have Hq1 : (1 : C) <= 1 + (t.+1%:R)^-1 by rewrite lerDl invr_ge0 ler0n.
apply: (@le_trans _ _ ((1 + (t.+1%:R)^-1 : C) ^+ t.+1)).
  by rewrite exprS ler_peMl // exprn_ge0 // (le_trans ler01 Hq1).
have E : (1 + (t.+1%:R)^-1 : C) = real_complex R (1 + (t.+1%:R)^-1 : R).
  by rewrite rmorphD rmorph1 fmorphV rmorph_nat.
rewrite E -rmorphXn -(rmorph_nat (real_complex R)) lecR; exact: poly_scalar.
Qed.

(* PROPOSICION 4(iii), el filo: si todo autovalor tiene modulo <= 1, el crecimiento es a lo
   sumo polinomico, de grado n + 1. *)
Theorem p4_rows_poly (M : 'M[C]_N) : (forall a, eigenvalue M a -> `|a| <= 1) ->
  exists K, 0 <= K /\ forall t (x : 'rV[C]_N), l1 (x *m M ^+ t) <= K * (t.+2%:R) ^+ n.+1 * l1 x.
Proof.
move=> Heig.
have [P Pu HT] := @Schur _ N M (ltn0Sn n).
have Punit : P \in unitmx by exact: unitarymx_unit.
set Q := invmx P.
have HQP : Q *m P = 1%:M by rewrite mulVmx.
have HPQ : P *m Q = 1%:M by rewrite mulmxV.
set T := P *m M *m Q.
have Htrig : is_trig_mx T by move: HT; rewrite /similar_to /conjmx pinvmxE.
have Hdiag : forall i, `|T i i| <= 1.
  move=> i; apply: Heig; apply: (eig_conj P Q) => //; exact: trig_diag_eig.
have Htot0 := tot_ge0 T.
have Ht1 : 1 <= tot T + 1 by rewrite lerDr.
exists (tot P * tot Q * (tot T + 1) ^+ n); split.
  by apply: mulr_ge0; [apply: mulr_ge0; exact: tot_ge0 | apply: exprn_ge0; exact: (le_trans ler01 Ht1)].
move=> t x.
have Hs1 : (1 : C) <= t.+1%:R by rewrite ler1n.
set D := (tot T + 1) * t.+1%:R.
have HD1 : 1 <= D.
  apply: (le_trans Ht1); rewrite /D -[X in X <= _]mulr1.
  by apply: ler_wpM2l => //; exact: (le_trans ler01 Ht1).
have HD0 : 0 < D by exact: (lt_le_trans ltr01 HD1).
set eps := D^-1.
have He0 : 0 < eps by rewrite invr_gt0.
have He1 : eps <= 1 by rewrite invf_le1.
set q := 1 + (t.+1%:R)^-1 : C.
have Hq0 : 0 <= q by rewrite /q addr_ge0 // invr_ge0 ler0n.
have Hrow : forall i, `|T i i| + eps * tot T <= q.
  move=> i; rewrite /q; apply: lerD; first exact: Hdiag.
  rewrite /eps /D invfM mulrAC; rewrite -[X in _ <= X]mul1r.
  apply: ler_wpM2r; first by rewrite invr_ge0 ler0n.
  rewrite mulrC ler_pdivrMr ?mul1r ?lerDl //; exact: (lt_le_trans ltr01 Ht1).
have Hch := p4_chain M P Q eps q t x HQP HPQ Htrig He0 He1 Hq0 Hrow.
apply: (le_trans Hch).
have H1 := tot_dgP P eps He0 He1.
have H2 := tot_Qdgi Q eps He0 He1.
have H3 := q_pow_bound t.
rewrite /eps invrK in H2.
have HDn : D ^+ n <= (tot T + 1) ^+ n * t.+2%:R ^+ n.
  rewrite /D exprMn; apply: ler_wpM2l; first by apply: exprn_ge0; exact: (le_trans ler01 Ht1).
  by apply: pow_le; [exact: ler0n | rewrite ler_nat].
have Hl := l1_ge0 x.
(* assemble: tot(dgP) * tot(Q dgi) * q^t * l1 x <= tot P * (D^n tot Q) * (t+2) * l1 x <= K (t+2)^(n+1) l1 x *)
apply: (@le_trans _ _ (tot P * (D ^+ n * tot Q) * t.+2%:R * l1 x)).
  apply: ler_wpM2r => //; apply: ler_pM; try apply: mulr_ge0; try exact: tot_ge0;
    try (apply: exprn_ge0; exact: Hq0); try exact: H3.
  by apply: ler_pM => //; exact: tot_ge0.
rewrite exprSr.
apply: ler_wpM2r => //.
have HQ0 := tot_ge0 Q. have HP0 := tot_ge0 P.
have Hs0 : 0 <= (t.+2%:R : C) by exact: ler0n.
apply: (@le_trans _ _ (tot P * ((tot T + 1) ^+ n * t.+2%:R ^+ n * tot Q) * t.+2%:R)).
  apply: ler_wpM2r => //; apply: ler_wpM2l => //; apply: ler_wpM2r => //.
by rewrite le_eqVlt; apply/orP; left; apply/eqP; ring.
Qed.

End Prop4.


Lemma reD (x y : C) : re (x + y) = re x + re y. Proof. by case: x => ? ?; case: y => ? ?. Qed.
Lemma imD (x y : C) : im (x + y) = im x + im y. Proof. by case: x => ? ?; case: y => ? ?. Qed.
Lemma reM (x y : C) : re (x * y) = re x * re y - im x * im y. Proof. by case: x => ? ?; case: y => ? ?. Qed.
Lemma imM (x y : C) : im (x * y) = re x * im y + im x * re y. Proof. by case: x => ? ?; case: y => ? ? /=; ring. Qed.

Lemma test (a b : R) : 0 < a -> a * a <= a * a + b * b.
Proof. move=> ?; nra. Qed.

Section Growth.
Variable n : nat.
Local Notation N := n.+1.
Local Notation toC := (real_complex R).

Definition n2 (x : 'rV[R]_N) : R := \sum_j x 0 j ^+ 2.

Lemma re_sum (F : 'I_N -> C) : re (\sum_i F i) = \sum_i re (F i).
Proof. by apply: (big_morph re reD). Qed.
Lemma im_sum (F : 'I_N -> C) : im (\sum_i F i) = \sum_i im (F i).
Proof. by apply: (big_morph im imD). Qed.

Lemma map_pow (A : 'M[R]_N) t : (map_mx toC A) ^+ t = map_mx toC (A ^+ t).
Proof.
elim: t => [|t IH]; first by rewrite !expr0 map_mx1.
by rewrite !exprSr -!mulmxE IH map_mxM.
Qed.

Definition rpw (v : 'rV[C]_N) : 'rV[R]_N := \row_j re (v 0 j).
Definition ipw (v : 'rV[C]_N) : 'rV[R]_N := \row_j im (v 0 j).

Lemma rpw_mul (v : 'rV[C]_N) (B : 'M[R]_N) : rpw (v *m map_mx toC B) = rpw v *m B.
Proof.
apply/rowP => j; rewrite !mxE re_sum; apply: eq_bigr => i _.
by rewrite !mxE reM /= mulr0 subr0.
Qed.

Lemma ipw_mul (v : 'rV[C]_N) (B : 'M[R]_N) : ipw (v *m map_mx toC B) = ipw v *m B.
Proof.
apply/rowP => j; rewrite !mxE im_sum; apply: eq_bigr => i _.
by rewrite !mxE imM /= mulr0 add0r.
Qed.

Lemma rpw_scale (z : C) (v : 'rV[C]_N) : rpw (z *: v) = re z *: rpw v - im z *: ipw v.
Proof. by apply/rowP => j; rewrite !mxE reM. Qed.

Lemma ipw_scale (z : C) (v : 'rV[C]_N) : ipw (z *: v) = re z *: ipw v + im z *: rpw v.
Proof. by apply/rowP => j; rewrite !mxE imM addrC. Qed.

(* |z^t|^2 = (|z|^2)^t in coordinates. *)
Lemma modsq_pow (z : C) t :
  re (z ^+ t) ^+ 2 + im (z ^+ t) ^+ 2 = (re z ^+ 2 + im z ^+ 2) ^+ t.
Proof.
elim: t => [|t IH]; first by rewrite !expr0 /=; ring.
rewrite (exprS z t) reM imM (exprS (re z ^+ 2 + im z ^+ 2) t) -IH; ring.
Qed.

(* The quadratic form of the pair (u, w) along c u - s w, and its Gram lower bound. *)
Definition dotr (x y : 'rV[R]_N) : R := \sum_j x 0 j * y 0 j.

Lemma n2_comb (c s : R) (u w : 'rV[R]_N) :
  n2 (c *: u - s *: w) = c ^+ 2 * n2 u - 2 * c * s * dotr u w + s ^+ 2 * n2 w.
Proof.
rewrite /n2 /dotr !mulr_sumr -!sumrN -!big_split /=.
by apply: eq_bigr => j _; rewrite !mxE; ring.
Qed.

Lemma gram_bound (g11 g12 g22 c s : R) :
  (g11 + g22) * (c ^+ 2 * g11 - 2 * c * s * g12 + s ^+ 2 * g22)
  = (g11 * g22 - g12 ^+ 2) * (c ^+ 2 + s ^+ 2) + (g11 * c - g12 * s) ^+ 2 + (g22 * s - g12 * c) ^+ 2.
Proof. ring. Qed.

Lemma eig_pow (M : 'M[C]_N) (a : C) (v : 'rV[C]_N) t :
  v *m M = a *: v -> v *m M ^+ t = a ^+ t *: v.
Proof.
move=> Hv; elim: t => [|t IH]; first by rewrite !expr0 mulmx1 scale1r.
by rewrite exprSr -mulmxE mulmxA IH -scalemxAl Hv scalerA -exprSr.
Qed.

Lemma n2_ge0 x : 0 <= n2 x.
Proof. by apply: sumr_ge0 => j _; exact: sqr_ge0. Qed.

Lemma n2_eq0 x : n2 x = 0 -> x = 0.
Proof.
move=> H; apply/rowP => j; rewrite mxE.
have Hj : x 0 j ^+ 2 <= n2 x.
  rewrite /n2 (bigD1 j) //= lerDl; apply: sumr_ge0 => k _; exact: sqr_ge0.
have H0 : x 0 j ^+ 2 = 0 by apply/eqP; rewrite eq_le sqr_ge0 andbT -H.
by move/eqP: H0; rewrite sqrf_eq0 => /eqP.
Qed.

Lemma n2_scale (c : R) x : n2 (c *: x) = c ^+ 2 * n2 x.
Proof. rewrite /n2 mulr_sumr; apply: eq_bigr => j _; rewrite mxE; ring. Qed.

Lemma imX0 (z : C) t : im z = 0 -> im (z ^+ t) = 0.
Proof.
move=> H; elim: t => [|t IH]; first by rewrite expr0.
by rewrite exprS imM H IH; ring.
Qed.

Lemma rpw_ip_eq0 (v : 'rV[C]_N) : rpw v = 0 -> ipw v = 0 -> v = 0.
Proof.
move=> Hr Hi; apply/rowP => j; rewrite mxE.
have Hr' := congr1 (fun x : 'rV[R]_N => x 0 j) Hr; have Hi' := congr1 (fun x : 'rV[R]_N => x 0 j) Hi.
move: Hr' Hi'; rewrite /= !mxE; case: (v 0 j) => x y /= -> ->; done.
Qed.

Lemma dotr_sym x y : dotr x y = dotr y x.
Proof. by apply: eq_bigr => j _; rewrite mulrC. Qed.

Lemma real_growth (A : 'M[R]_N) (a : C) (d : 'rV[R]_N) :
  (forall t, d *m A ^+ t = re (a ^+ t) *: d) -> im a = 0 ->
  forall t, n2 d * (re a ^+ 2 + im a ^+ 2) ^+ t <= n2 (d *m A ^+ t).
Proof.
move=> Hd Hia t. rewrite Hd n2_scale -modsq_pow (imX0 _ t Hia) expr0n /= addr0 mulrC.
done.
Qed.

(* PROPOSICION 4(ii), real: un autovalor a de la matriz real A da una perturbacion REAL
   d0 con |d0 A^t|^2 >= m (|a|^2)^t, m > 0. *)
Theorem p4_ii_real (A : 'M[R]_N) (a : C) (v : 'rV[C]_N) :
  v *m map_mx toC A = a *: v -> v != 0 ->
  exists d0 : 'rV[R]_N, exists m : R, 0 < m /\
    forall t, m * (re a ^+ 2 + im a ^+ 2) ^+ t <= n2 (d0 *m A ^+ t).
Proof.
move=> Hv Hv0.
set u := rpw v; set w := ipw v.
have Hu t : u *m A ^+ t = re (a ^+ t) *: u - im (a ^+ t) *: w.
  by rewrite /u -rpw_mul -map_pow (eig_pow _ _ _ _ Hv) rpw_scale.
have Hw t : w *m A ^+ t = re (a ^+ t) *: w + im (a ^+ t) *: u.
  by rewrite /w -ipw_mul -map_pow (eig_pow _ _ _ _ Hv) ipw_scale.
set g11 := n2 u; set g22 := n2 w; set g12 := dotr u w.
have H11 := n2_ge0 u; have H22 := n2_ge0 w.
case: (ltrP 0 (g11 * g22 - g12 ^+ 2)) => HD.
- (* Gram definite: d0 = u *)
  have Htr : 0 < g11 + g22.
    have : 0 < g11 * g22 by nra.
    by move=> H; rewrite /g11 /g22 in H H11 H22 *; nra.
  exists u, ((g11 * g22 - g12 ^+ 2) / (g11 + g22)); split; first by rewrite divr_gt0.
  move=> t; rewrite Hu n2_comb -/g11 -/g22 -/g12 -modsq_pow.
  set c := re (a ^+ t); set s0 := im (a ^+ t).
  have Hg := gram_bound g11 g12 g22 c s0.
  have HX : (g11 * g22 - g12 ^+ 2) * (c ^+ 2 + s0 ^+ 2)
             <= (g11 + g22) * (c ^+ 2 * g11 - 2 * c * s0 * g12 + s0 ^+ 2 * g22).
    by rewrite Hg -addrA lerDl addr_ge0 // sqr_ge0.
  rewrite mulrAC ler_pdivrMr //; lra.
- (* degenerate Gram: a is real and u or w is a real eigenvector *)
  have Hu1 := Hu 1%N; have Hw1 := Hw 1%N; rewrite !expr1 in Hu1 Hw1.
  case: (ltrP 0 g11) => H11p.
  + set k := g12 / g11.
    have Hn : n2 (1 *: w - k *: u) = 0.
      apply/eqP; rewrite eq_le n2_ge0 andbT n2_comb -/g11 -/g22 dotr_sym -/g12.
      have Hk : k * g11 = g12 by rewrite /k divfK // gt_eqF.
      have HE : g11 * (1 ^+ 2 * g22 - 2 * 1 * k * g12 + k ^+ 2 * g11) = g11 * g22 - g12 ^+ 2.
        by rewrite -Hk; ring.
      move: HE HD H11p; set X := 1 ^+ 2 * g22 - 2 * 1 * k * g12 + k ^+ 2 * g11 => HE HD H11p.
      nra.
    have Hwk : w = k *: u by apply/eqP; rewrite -subr_eq0 -[w]scale1r; apply/eqP; exact: n2_eq0.
    have Hu0 : u != 0.
      apply/eqP => Hz; move: H11p; rewrite /g11 Hz /n2 big1 ?ltxx // => j _.
      by rewrite mxE expr0n.
    have Hia : im a = 0.
      have E : (k * re a - k * (im a * k)) *: u = (re a * k + im a) *: u.
        have E1 := Hw1; rewrite Hwk in E1.
        rewrite -scalemxAl Hu1 Hwk scalerBr !scalerA in E1.
        by rewrite scalerBl scalerDl.
      have /eqP : ((k * re a - k * (im a * k)) - (re a * k + im a)) *: u = 0 by rewrite scalerBl E subrr.
      rewrite scaler_eq0 (negbTE Hu0) orbF => /eqP Hs; nra.
    exists u, g11; split; first exact: H11p.
    apply: real_growth => // t; rewrite Hu (imX0 _ t Hia) scale0r subr0 //.
  + have Hg11 : g11 = 0 by apply/eqP; rewrite eq_le H11p H11.
    have Hu0 : u = 0 by exact: n2_eq0.
    have Hw0 : w != 0 by apply: contra Hv0 => /eqP Hw0; apply/eqP; exact: rpw_ip_eq0.
    have Hia : im a = 0.
      move: Hu1; rewrite Hu0 mul0mx scaler0 sub0r => /eqP; rewrite eq_sym oppr_eq0 scaler_eq0 (negbTE Hw0) orbF.
      by move/eqP.
    exists w, g22; split.
      rewrite lt_def n2_ge0 andbT; apply: contra Hw0 => /eqP H; apply/eqP; exact: n2_eq0.
    apply: real_growth => // t; rewrite Hw (imX0 _ t Hia) Hu0 scaler0 addr0 //.
Qed.

(* ---- (iii): genericidad. Las perturbaciones de orbita acotada forman un subespacio, y con
   rho > 1 es PROPIO: una perturbacion generica crece. ---- *)
Definition bounded_orbit (A : 'M[R]_N) (d : 'rV[R]_N) : Prop :=
  exists B : R, forall t, n2 (d *m A ^+ t) <= B.

Lemma n2_add_le x y : n2 (x + y) <= 2 * n2 x + 2 * n2 y.
Proof.
rewrite /n2 !mulr_sumr -big_split /=; apply: ler_sum => j _; rewrite !mxE.
have := sqr_ge0 (x 0 j - y 0 j); nra.
Qed.

Lemma bounded_add A d1 d2 : bounded_orbit A d1 -> bounded_orbit A d2 -> bounded_orbit A (d1 + d2).
Proof.
move=> [B1 H1] [B2 H2]; exists (2 * B1 + 2 * B2) => t.
rewrite mulmxDl; apply: (le_trans (n2_add_le _ _)).
have := H1 t; have := H2 t; lra.
Qed.

Lemma bounded_scale A (c : R) d : bounded_orbit A d -> bounded_orbit A (c *: d).
Proof.
move=> [B H]; exists (c ^+ 2 * B) => t; rewrite -scalemxAl n2_scale.
by apply: ler_wpM2l; [exact: sqr_ge0 | exact: H].
Qed.

Lemma bernoulli_up (r : R) t : 1 <= r -> 1 + t%:R * (r - 1) <= r ^+ t.
Proof.
move=> Hr; elim: t => [|t IH]; first by rewrite expr0 mul0r addr0.
rewrite exprS -natr1.
have H0 : 0 <= r ^+ t by apply: exprn_ge0; lra.
have Ht : 0 <= t%:R :> R by exact: ler0n.
have h1 : 0 <= (r - 1) * (r ^+ t - 1 - t%:R * (r - 1)) by apply: mulr_ge0; lra.
have h2 : 0 <= t%:R * ((r - 1) * (r - 1)) by apply: mulr_ge0 => //; nra.
nra.
Qed.

Lemma growth_unbounded A (d : 'rV[R]_N) (m rho2 : R) :
  0 < m -> 1 < rho2 -> (forall t, m * rho2 ^+ t <= n2 (d *m A ^+ t)) -> ~ bounded_orbit A d.
Proof.
move=> Hm Hr Hg [B HB].
set x := (B / m) / (rho2 - 1).
have Hx0 : 0 <= `|x| by exact: normr_ge0.
have Ht := archi_boundP Hx0. set t := Num.bound `|x| in Ht.
have Hb := bernoulli_up rho2 t (ltW Hr).
have Hle : x <= `|x| by exact: ler_norm.
have Hxe : x * (rho2 - 1) = B / m by rewrite /x divfK // subr_eq0 gt_eqF.
have Hc : B / m < t%:R * (rho2 - 1).
  rewrite -Hxe ltr_pM2r ?subr_gt0 //; exact: (le_lt_trans Hle Ht).
have HBm : B = m * (B / m) by rewrite mulrC divfK // gt_eqF.
have h1 := ler_wpM2l (ltW Hm) Hb; rewrite mulrDr mulr1 in h1.
have h2 : m * (B / m) < m * (t%:R * (rho2 - 1)) by rewrite ltr_pM2l.
clearbody x t; have := HB t; have := Hg t; lra.
Qed.

Theorem proposicion4_iii_generic (A : 'M[R]_N) (a : C) (v : 'rV[C]_N) :
  v *m map_mx toC A = a *: v -> v != 0 -> 1 < re a ^+ 2 + im a ^+ 2 ->
  (forall d1 d2, bounded_orbit A d1 -> bounded_orbit A d2 -> bounded_orbit A (d1 + d2)) /\
  (forall c d, bounded_orbit A d -> bounded_orbit A (c *: d)) /\
  exists d0, ~ bounded_orbit A d0.
Proof.
move=> Hv Hv0 Hr; split; [exact: bounded_add | split; [exact: bounded_scale |]].
have [d0 [m [Hm Hg]]] := p4_ii_real A a v Hv Hv0.
by exists d0; apply: (growth_unbounded _ _ m (re a ^+ 2 + im a ^+ 2)).
Qed.

End Growth.

(* El ejemplo de la Proposicion 4(iii): D = diag(2,1) tiene el autovalor 2, y sin embargo
   delta_0 = (0,1) no se mueve: una direccion no generica dentro de un autoespacio de modulo 1. *)
Definition ex_D : 'M[R]_2 := diag_mx (\row_i (if i == 0 :> 'I_2 then 2 else 1)).
Definition ex_d0 : 'rV[R]_2 := \row_j (if j == 0 :> 'I_2 then 0 else 1).

Lemma ex_d0_fixed t : ex_d0 *m ex_D ^+ t = ex_d0.
Proof.
elim: t => [|t IH]; first by rewrite expr0 mulmx1.
rewrite exprSr -mulmxE mulmxA IH /ex_d0 /ex_D mul_mx_diag.
by apply/rowP => j; rewrite !mxE; case: (j == 0 :> 'I_2); rewrite ?mul0r ?mulr1.
Qed.

Lemma ex_D_eig2 : eigenvalue (map_mx (real_complex R) ex_D) 2.
Proof.
apply/eigenvalueP; exists (\row_j (if j == 0 :> 'I_2 then 1 else 0)).
- rewrite /ex_D map_diag_mx mul_mx_diag; apply/rowP => j; rewrite !mxE.
  by case: (j == 0 :> 'I_2); rewrite ?mul1r ?mulr1 ?mul0r ?mulr0 ?rmorph_nat.
- by apply/eqP => /rowP /(_ 0); rewrite !mxE eqxx; move/eqP; rewrite oner_eq0.
Qed.

(* ===== Las formas del enunciado: matriz REAL D_xF, perturbaciones REALES en columna,
   delta_t = D^t delta_0. ===== *)
Section Columns.
Variable n : nat.
Local Notation N := n.+1.
Local Notation toC := (real_complex R).

Definition l1R (d : 'cV[R]_N) : R := \sum_i `|d i 0|.
Definition n2c (d : 'cV[R]_N) : R := \sum_i d i 0 ^+ 2.

Lemma trmx_pow (A : 'M[R]_N) t : (A ^+ t)^T = (A^T) ^+ t.
Proof.
elim: t => [|t IH]; first by rewrite !expr0 trmx1.
by rewrite exprS -mulmxE trmx_mul IH exprSr -mulmxE.
Qed.

Lemma char_poly_tr (A : 'M[C]_N) : char_poly A^T = char_poly A.
Proof.
rewrite /char_poly -det_tr; congr (\det _); apply/matrixP => i j.
by rewrite !mxE eq_sym.
Qed.

Lemma eig_tr (A : 'M[C]_N) a : eigenvalue A^T a = eigenvalue A a.
Proof. by rewrite !eigenvalue_root_char char_poly_tr. Qed.

Lemma normC_real (r : R) : `|toC r| = toC `|r|.
Proof. by rewrite normc_def /= expr0n addr0 sqrtr_sqr. Qed.

Lemma l1_map (d : 'cV[R]_N) : l1 n (map_mx toC d^T) = toC (l1R d).
Proof.
rewrite /l1 /l1R rmorph_sum; apply: eq_bigr => i _.
by rewrite !mxE normC_real.
Qed.

Lemma real_of_ge0 (x : C) : 0 <= x -> toC (re x) = x.
Proof. by move=> H; apply: RRe_real; exact: ger0_real. Qed.

Lemma rows_of_cols (A : 'M[R]_N) (d : 'cV[R]_N) t :
  map_mx toC d^T *m (map_mx toC A^T) ^+ t = map_mx toC (A ^+ t *m d)^T.
Proof. by rewrite map_pow trmx_mul trmx_pow map_mxM. Qed.

(* PROPOSICION 4(i): rho(D) < 1 => |D^t delta|_1 <= K q^t |delta|_1, q < 1. *)
Theorem proposicion4_i (A : 'M[R]_N) :
  (forall a, eigenvalue (map_mx toC A) a -> `|a| < 1) ->
  exists K q : R, 0 <= K /\ 0 <= q /\ q < 1 /\
    forall t (d : 'cV[R]_N), l1R (A ^+ t *m d) <= K * q ^+ t * l1R d.
Proof.
move=> Heig.
have Heig' : forall a, eigenvalue (map_mx toC A^T) a -> `|a| < 1.
  by move=> a; rewrite -map_trmx eig_tr; exact: Heig.
have [K [q [HK [Hq0 [Hq1 Hb]]]]] := p4_rows_i n (map_mx toC A^T) Heig'.
exists (re K), (re q); split; [|split; [|split]].
- by rewrite -lecR real_of_ge0.
- by rewrite -lecR real_of_ge0.
- by rewrite -ltcR real_of_ge0 // ltW.
move=> t d; have := Hb t (map_mx toC d^T).
rewrite rows_of_cols !l1_map -(real_of_ge0 _ HK) -(real_of_ge0 _ Hq0) -rmorphXn -!rmorphM lecR.
by rewrite !real_of_ge0.
Qed.

(* PROPOSICION 4(iii), el filo: rho(D) <= 1 => crecimiento a lo sumo polinomico. *)
Theorem proposicion4_poly (A : 'M[R]_N) :
  (forall a, eigenvalue (map_mx toC A) a -> `|a| <= 1) ->
  exists K : R, 0 <= K /\
    forall t (d : 'cV[R]_N), l1R (A ^+ t *m d) <= K * (t.+2%:R) ^+ n.+1 * l1R d.
Proof.
move=> Heig.
have Heig' : forall a, eigenvalue (map_mx toC A^T) a -> `|a| <= 1.
  by move=> a; rewrite -map_trmx eig_tr; exact: Heig.
have [K [HK Hb]] := p4_rows_poly n (map_mx toC A^T) Heig'.
exists (re K); split; first by rewrite -lecR real_of_ge0.
move=> t d; have := Hb t (map_mx toC d^T).
rewrite rows_of_cols !l1_map -(real_of_ge0 _ HK) -(rmorph_nat toC) -rmorphXn -!rmorphM lecR.
by rewrite real_of_ge0.
Qed.

(* PROPOSICION 4(ii): rho(D) > 1 => una perturbacion REAL con |D^t delta|^2 >= m (|a|^2)^t,
   |a|^2 > 1: explosion exponencial. *)
Theorem proposicion4_ii (A : 'M[R]_N) (a : C) :
  eigenvalue (map_mx toC A) a -> 1 < `|a| ->
  1 < re a ^+ 2 + im a ^+ 2 /\
  exists (d0 : 'cV[R]_N) (m : R), 0 < m /\ forall t, m * (re a ^+ 2 + im a ^+ 2) ^+ t <= n2c (A ^+ t *m d0).
Proof.
move=> Hea Ha; split.
  have H2 : 1 < `|a| ^+ 2 by rewrite (exprn_egt1 _ Ha).
  by rewrite -ltcR add_Re2_Im2; exact: H2.
have : eigenvalue (map_mx toC A^T) a by rewrite -map_trmx eig_tr.
move=> /eigenvalueP [v Hv Hv0].
have [d0 [m [Hm Hg]]] := p4_ii_real n A^T a v Hv Hv0.
exists d0^T, m; split => // t.
have -> : n2c (A ^+ t *m d0^T) = n2 n (d0 *m A^T ^+ t).
  rewrite /n2c /n2; apply: eq_bigr => i _.
  by rewrite -trmx_pow -[d0 *m _]trmxK trmx_mul trmxK [in RHS]mxE.
exact: Hg.
Qed.
(* El caso ideal de la Proposicion 4: si el Jacobiano actua como el escalar lambda, todo
   autovalor es lambda y rho = |lambda| (Definicion 5). *)
Lemma proposicion4_scalar_case (lam : R) a :
  eigenvalue (map_mx toC (lam%:M : 'M[R]_N)) a -> a = toC lam.
Proof.
move=> /eigenvalueP [v Hv Hv0].
have Hs : map_mx toC (lam%:M : 'M[R]_N) = (toC lam)%:M.
  by apply/matrixP => i j; rewrite !mxE rmorphMn.
rewrite Hs mul_mx_scalar in Hv.
have /eqP : (toC lam - a) *: v = 0 by rewrite scalerBl Hv subrr.
by rewrite scaler_eq0 (negbTE Hv0) orbF subr_eq0 => /eqP ->.
Qed.

(* PROPOSICION 4(iii), en columnas: con un autovalor |a| > 1, las perturbaciones de orbita
   acotada forman un subespacio PROPIO, asi que una perturbacion generica no queda acotada. *)
Lemma n2c_rows (A : 'M[R]_N) (r : 'rV[R]_N) t : n2c (A ^+ t *m r^T) = n2 n (r *m A^T ^+ t).
Proof.
rewrite /n2c /n2; apply: eq_bigr => i _.
by rewrite -trmx_pow -[r *m _]trmxK trmx_mul trmxK [in RHS]mxE.
Qed.

Definition bounded_orbitc (A : 'M[R]_N) (d : 'cV[R]_N) : Prop :=
  exists B : R, forall t, n2c (A ^+ t *m d) <= B.

Lemma bounded_orbitcE (A : 'M[R]_N) d : bounded_orbitc A d <-> bounded_orbit n A^T d^T.
Proof.
have E t : n2c (A ^+ t *m d) = n2 n (d^T *m A^T ^+ t) by rewrite -n2c_rows trmxK.
by split=> [] [B HB]; exists B => t; [rewrite -E | rewrite E].
Qed.

Theorem proposicion4_iii (A : 'M[R]_N) (a : C) :
  eigenvalue (map_mx toC A) a -> 1 < `|a| ->
  (forall d1 d2, bounded_orbitc A d1 -> bounded_orbitc A d2 -> bounded_orbitc A (d1 + d2)) /\
  (forall (c : R) d, bounded_orbitc A d -> bounded_orbitc A (c *: d)) /\
  exists d0, ~ bounded_orbitc A d0.
Proof.
move=> Hea Ha.
have Hr : 1 < re a ^+ 2 + im a ^+ 2.
  have H2 : 1 < `|a| ^+ 2 by rewrite (exprn_egt1 _ Ha).
  by rewrite -ltcR add_Re2_Im2; exact: H2.
have : eigenvalue (map_mx toC A^T) a by rewrite -map_trmx eig_tr.
move=> /eigenvalueP [v Hv Hv0].
have [Hadd [Hsc [r Hr0]]] := proposicion4_iii_generic n A^T a v Hv Hv0 Hr.
split; [|split].
- move=> d1 d2 /bounded_orbitcE H1 /bounded_orbitcE H2; apply/bounded_orbitcE.
  by rewrite linearD; exact: Hadd.
- move=> c d /bounded_orbitcE H; apply/bounded_orbitcE; rewrite linearZ; exact: Hsc.
- by exists r^T => /bounded_orbitcE; rewrite trmxK.
Qed.

End Columns.
