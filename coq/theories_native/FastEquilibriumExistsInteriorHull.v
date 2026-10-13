(* ==================================================================== *)
(* FastEquilibriumExistsInteriorHull.v                                  *)
(*                                                                      *)
(* LA RECIPROCA del criterio del casco convexo, que                     *)
(* FastEquilibriumNeedsOriginInHull.v dejaba en vacio "por falta de     *)
(* compacidad en R^d". La compacidad esta: mathcomp-analysis da         *)
(* bounded/rV_compact y el teorema del valor extremo (EVT_min_rV), y    *)
(* este archivo los usa SOLO para obtener el minimizador; la condicion  *)
(* de primer orden se prueba sin derivadas.                             *)
(*                                                                      *)
(* HIPOTESIS (origin_interior r): una caja de semilado r > 0 alrededor  *)
(* del origen esta hecha de combinaciones convexas de las regiones --   *)
(* para una familia finita, es "0 en el interior del casco".            *)
(*                                                                      *)
(* LOGITS CON PRIOR: s_i + <q,e_i>. Con s = 0 es la atencion estandar; *)
(* un s(Theta) que dependa de las reglas (segundo momento) inclina la   *)
(* medida de referencia, y el equilibrio es la proyeccion-I de ese      *)
(* prior (EquilibriumIsIProjection.v da la identidad variacional).      *)
(*                                                                      *)
(* QUE SE PRUEBA, con las regiones dadas y para todo prior s:           *)
(*  fast_equilibrium_exists: existe una consulta efectiva q con         *)
(*    sum_i e^{s_i+<q,e_i>} e_i = 0, centroide de Gibbs cero (la        *)
(*    condicion exacta de equilibrio rapido con W_v inyectiva,          *)
(*    fast_equilibrium_is_exactly_zero_centroid). Via: Z(q) >= m (1 +   *)
(*    r |q|_1), m = 1/(1 + sum e^{-s}) (coercividad, sin compacidad de  *)
(*    la esfera: se usa el                                              *)
(*    vector de signos de q), minimo de Z en una caja compacta, y en    *)
(*    el minimo e^x <= 1 + x + 2x^2 (x <= 1/2) obliga la derivada       *)
(*    direccional a ser cero.                                           *)
(*  fast_equilibrium_unique: esa q es UNICA. Si q1 y q2 son equilibrios *)
(*    y u = q2 - q1, b_i = <u,e_i>: sum_i a_i b_i (e^{b_i} - 1) = 0     *)
(*    con cada termino >= 0, luego todo b_i = 0, y la caja interior     *)
(*    fuerza u = 0. Sin convexidad estricta postulada.                  *)
(*  fast_equilibrium_exists_gibbs: la misma existencia en la forma del  *)
(*    paper -- pesos > 0 que suman 1 y centroide cero.                  *)
(*  fast_equilibrium_exists_for_the_state / _state_unique: si q = p M   *)
(*    con M invertible a derecha (resp. izquierda), el ESTADO de        *)
(*    equilibrio existe (resp. es unico).                               *)
(*  origin_interior_is_satisfiable: no vacuidad (regiones +1 y -1).     *)
(*                                                                      *)
(* ALCANCE, sin inflar. Regiones DADAS: el equilibrio rapido de un      *)
(* jugador con la configuracion de regiones fija. Sobre el mapa         *)
(* acoplado las regiones incluyen el estado del otro jugador y se       *)
(* mueven con la capa rapida; la existencia conjunta NO es esto.        *)
(* Cierra existencia y unicidad (clausulas 1 y 2 de la estabilidad      *)
(* rapida) con W_v inyectiva; la estabilidad asintotica global          *)
(* (clausula 3) sigue abierta, y es falsa en los subsistemas ya         *)
(* analizados.                                                          *)
(*                                                                      *)
(* 24 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis. *)
(* ==================================================================== *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice fintype finfun bigop order ssralg ssrnum matrix.
From mathcomp Require Import boolp classical_sets functions reals topology normedtype sequences set_interval interval derive.
From mathcomp.analysis Require Import exp.
From mathcomp Require Import lra ring.
Set Implicit Arguments. Unset Strict Implicit. Unset Printing Implicit Defensive.
Import Order.TTheory GRing.Theory Num.Theory.
Import numFieldTopology.Exports numFieldNormedType.Exports.
Local Open Scope classical_set_scope.
Local Open Scope ring_scope.

Section S.
Variable R : realType.

Lemma expR_upper (x : R) : x <= 2^-1 -> expR x <= 1 + x + 2 * x ^+ 2.
Proof.
move=> hx.
have hy : 1 - x <= expR (- x) by have := expR_ge1Dx (- x).
have hprod : expR x * expR (- x) = 1 by rewrite -expRD subrr expR0.
have he : 0 < expR x := expR_gt0 x.
have hp : 1 <= (1 + x + 2 * x ^+ 2) * (1 - x).
  have : 0 <= x ^+ 2 * (1 - 2 * x) by rewrite mulr_ge0 ?sqr_ge0 //; lra.
  have -> : (1 + x + 2 * x ^+ 2) * (1 - x) = 1 + x ^+ 2 * (1 - 2 * x).
    by rewrite !expr2; ring.
  lra.
have hP : 0 <= 1 + x + 2 * x ^+ 2.
  have : 0 <= (x + 4^-1) ^+ 2 by exact: sqr_ge0.
  rewrite !expr2. nra.
nra.
Qed.

Lemma first_order_at_minimum (k : nat) (a b : 'I_k -> R) :
  (forall i, 0 < a i) ->
  (forall t, \sum_i a i <= \sum_i a i * expR (t * b i)) ->
  \sum_i a i * b i = 0.
Proof.
move=> ha hmin.
set A := \sum_i a i. set S := \sum_i a i * b i.
set B := \sum_i a i * b i ^+ 2. set M := \sum_i `|b i|.
have hB : 0 <= B by apply: sumr_ge0 => i _; rewrite mulr_ge0 ?sqr_ge0 // ltW.
have hM : 0 <= M by apply: sumr_ge0.
have hbM : forall i, `|b i| <= M.
  by move=> i; rewrite /M (bigD1 i) //= lerDl; exact: sumr_ge0.
apply/eqP; apply/negPn/negP => hS.
have hSa : 0 <= `|S| := normr_ge0 S.
set C := 1 + 4 * B + 2 * `|S| * M.
have hC : 0 < C by rewrite /C; nra.
set Ci := C^-1.
have hCi : C * Ci = 1 by rewrite /Ci mulfV // gt_eqF.
have hCi0 : 0 < Ci by rewrite /Ci invr_gt0.
set t := - (S * Ci).
have hexp : forall i, expR (t * b i) <= 1 + t * b i + 2 * (t * b i) ^+ 2.
  move=> i; apply: expR_upper.
  have h1 : t * b i <= `|t| * `|b i| by rewrite -normrM ler_norm.
  have ht : `|t| = `|S| * Ci by rewrite /t normrN normrM (gtr0_norm hCi0).
  rewrite ht in h1.
  have hbi := hbM i.
  have hbi0 : 0 <= `|b i| := normr_ge0 _.
  have h2 : `|S| * Ci * `|b i| <= `|S| * Ci * M.
    by apply: ler_wpM2l => //; rewrite mulr_ge0 // ltW.
  have h3 : `|S| * Ci * M * 2 <= 1.
    have : 2 * `|S| * M <= C by rewrite /C; nra.
    move=> h.
    have -> : `|S| * Ci * M * 2 = Ci * (2 * `|S| * M) by ring.
    have h4 : Ci * (2 * `|S| * M) <= Ci * C by apply: ler_wpM2l => //; exact: ltW.
    by rewrite [Ci * C]mulrC hCi in h4.
  lra.
have hsum : \sum_i a i * expR (t * b i) <= A + t * S + 2 * t ^+ 2 * B.
  have -> : A + t * S + 2 * t ^+ 2 * B =
            \sum_i a i * (1 + t * b i + 2 * (t * b i) ^+ 2).
    rewrite /A /S /B !mulr_sumr -!big_split /=; apply: eq_bigr => i _; ring.
  by apply: ler_sum => i _; apply: ler_wpM2l; [exact: ltW | exact: hexp].
have hS2 : 0 < S ^+ 2 by rewrite lt0r sqrf_eq0 hS sqr_ge0.
have hneg : t * S + 2 * t ^+ 2 * B < 0.
  have -> : t * S + 2 * t ^+ 2 * B = S ^+ 2 * Ci * (2 * (Ci * B) - 1).
    by rewrite /t; ring.
  have hCB : 4 * (Ci * B) < 1.
    have -> : 4 * (Ci * B) = Ci * (4 * B) by ring.
    have h4 : Ci * (4 * B) < Ci * C by rewrite ltr_pM2l // /C; nra.
    by rewrite [Ci * C]mulrC hCi in h4.
  have hp : 0 < S ^+ 2 * Ci by rewrite mulr_gt0.
  by rewrite pmulr_rlt0 //; lra.
have h := hmin t; rewrite -/A in h; lra.
Qed.

Lemma continuous_bigsum (T : topologicalType) (I : Type) (s : seq I)
    (f : I -> T -> R) :
  (forall i, continuous (f i)) -> continuous (fun x => \sum_(i <- s) f i x).
Proof.
move=> hf; apply: continuous_big => [|i _]; last exact: hf.
first [exact: tvs.add_continuous | exact: pseudometric_normed_Zmodule.add_continuous | (move=> z; exact: (@pseudometric_normed_Zmodule.add_continuous _ R z)) | (move=> z; apply: cvgD; [exact: cvg_fst | exact: cvg_snd])].
Qed.

Section Regions.
Variables (n k : nat) (e : 'I_k -> 'rV[R]_n) (s : 'I_k -> R).

Definition feq_dot (q v : 'rV[R]_n) : R := \sum_j q ord0 j * v ord0 j.
(* logits con un PRIOR s: s = 0 es la atencion estandar; s(Theta) dependiente de las reglas
   (p. ej. el acoplamiento de segundo momento <e_i, Theta e_i>) inclina la medida de
   referencia, y el equilibrio pasa a ser la proyeccion-I de ese prior. *)
Definition feq_logit (q : 'rV[R]_n) (i : 'I_k) : R := s i + feq_dot q (e i).
Definition Zf (q : 'rV[R]_n) : R := \sum_i expR (feq_logit q i).
Definition mz : R := (1 + \sum_i expR (- s i))^-1.

(* the origin is interior to the hull: a box of half-side r around 0 is made of
   convex combinations of the regions *)
Definition origin_interior (r : R) : Prop :=
  0 < r /\ forall v : 'rV[R]_n, (forall j, `|v ord0 j| <= r) ->
    exists l : 'I_k -> R, (forall i, 0 <= l i) /\ \sum_i l i = 1 /\
      forall j, v ord0 j = \sum_i l i * e i ord0 j.

Lemma dot_combination (q v : 'rV[R]_n) (l : 'I_k -> R) :
  (forall j, v ord0 j = \sum_i l i * e i ord0 j) ->
  feq_dot q v = \sum_i l i * feq_dot q (e i).
Proof.
move=> hv; rewrite /feq_dot.
transitivity (\sum_j \sum_i l i * (q ord0 j * e i ord0 j)).
  by apply: eq_bigr => j _; rewrite hv mulr_sumr; apply: eq_bigr => i _; ring.
by rewrite exchange_big; apply: eq_bigr => i _; rewrite mulr_sumr.
Qed.

Lemma dot_sign (q : 'rV[R]_n) (r : R) :
  feq_dot q (\row_j (r * Num.sg (q ord0 j))) = r * \sum_j `|q ord0 j|.
Proof.
rewrite /feq_dot mulr_sumr; apply: eq_bigr => j _; rewrite mxE normrEsg; ring.
Qed.

Lemma sign_row_in_box (q : 'rV[R]_n) (r : R) : 0 < r ->
  forall j, `|(\row_j (r * Num.sg (q ord0 j))) ord0 j| <= r.
Proof.
move=> hr j; rewrite mxE normrM (gtr0_norm hr) normr_sg.
by case: (q ord0 j != 0); rewrite /= ?mulr1 ?mulr0 // ltW.
Qed.

Lemma mz_pos : 0 < mz.
Proof.
rewrite /mz invr_gt0; have : 0 <= \sum_i expR (- s i) by apply: sumr_ge0 => i _; exact: expR_ge0.
lra.
Qed.

Lemma mz_le (i : 'I_k) : mz <= expR (s i).
Proof.
have hD : expR (- s i) <= 1 + \sum_i expR (- s i).
  rewrite (bigD1 i) //=; have : 0 <= \sum_(j | j != i) expR (- s j)
    by apply: sumr_ge0 => j _; exact: expR_ge0.
  lra.
have hDm : (1 + \sum_i expR (- s i)) * mz = 1.
  by rewrite /mz mulfV // gt_eqF //; have := mz_pos; rewrite /mz invr_gt0.
have hE : expR (s i) * expR (- s i) = 1 by rewrite -expRD subrr expR0.
have := mz_pos; have := expR_gt0 (s i); have := expR_gt0 (- s i).
nra.
Qed.

Lemma Zf_coercive (r : R) : origin_interior r ->
  forall q : 'rV[R]_n, mz * (1 + r * \sum_j `|q ord0 j|) <= Zf q.
Proof.
move=> [hr hhull] q.
have [l [hl0 [hl1 hlv]]] := hhull _ (sign_row_in_box q hr).
rewrite -dot_sign (dot_combination q hlv).
have hle1 : forall i, l i <= 1.
  by move=> i; rewrite -hl1 (bigD1 i) //= lerDl; exact: sumr_ge0.
apply: (@le_trans _ _ (mz * \sum_i l i * expR (feq_dot q (e i)))).
  apply: ler_wpM2l; first exact: ltW mz_pos.
  rewrite -hl1 -big_split /=; apply: ler_sum => i _.
  rewrite -[X in X + _]mulr1 -mulrDr; apply: ler_wpM2l => //.
  exact: expR_ge1Dx.
rewrite mulr_sumr; apply: ler_sum => i _.
rewrite /feq_logit expRD.
set E := expR (feq_dot q (e i)).
have hE : 0 <= E by exact: expR_ge0.
have h1 : mz * (l i * E) <= mz * E.
  apply: ler_wpM2l; first exact: ltW mz_pos.
  have := hl0 i; have := hle1 i; nra.
apply: (le_trans h1); apply: ler_wpM2r => //; exact: mz_le.
Qed.

Lemma dot_continuous (v : 'rV[R]_n) : continuous (fun q : 'rV[R]_n => feq_dot q v).
Proof.
rewrite /feq_dot; apply: (@continuous_bigsum _ _ _ (fun j (q : 'rV[R]_n) => q ord0 j * v ord0 j)).
move=> j y; apply: continuousM; [exact: coord_continuous | exact: cst_continuous].
Qed.

Lemma Zf_continuous : continuous Zf.
Proof.
apply: continuous_bigsum => i x.
apply: continuous_comp; last exact: continuous_expR.
rewrite /feq_logit.
have -> : (fun q : 'rV[R]_n => s i + feq_dot q (e i)) =
          ((fun=> s i) + (fun q : 'rV[R]_n => feq_dot q (e i)))%R by apply: funext.
by apply: continuousD; [exact: cst_continuous | exact: dot_continuous].
Qed.

Lemma Zf_zero : Zf 0 = \sum_i expR (s i).
Proof.
apply: eq_bigr => i _; rewrite /feq_logit /feq_dot big1 ?addr0 // => j _.
by rewrite mxE mul0r.
Qed.

Lemma Zf_has_a_minimum (r : R) : origin_interior r ->
  exists c, forall q, Zf c <= Zf q.
Proof.
move=> hint; have hr := hint.1.
set Z0 := \sum_i expR (s i).
have hmz := mz_pos.
set rho := Z0 / (mz * r).
have hrho : mz * (r * rho) = Z0
  by rewrite mulrA /rho mulrC divfK // gt_eqF // mulr_gt0.
pose Seg : set R := `[- rho, rho]%classic.
pose Box := [set v : 'rV[R]_n | forall j : 'I_n, Seg (v ord0 j)].
have hk0 : 0 <= Z0 by apply: sumr_ge0 => i _; exact: expR_ge0.
have hrho0 : 0 <= rho by rewrite /rho divr_ge0 // ltW // mulr_gt0.
have segE : forall x, Seg x <-> `|x| <= rho
  by move=> x; rewrite /Seg set_itvcc /= ler_norml.
have B0 : Box 0 by move=> j; apply/segE; rewrite mxE normr0.
have cB : compact Box by apply: (@rV_compact _ n (fun=> Seg)) => j; exact: segment_compact.
have cZ : {within Box, continuous Zf}
  by apply: continuous_subspaceT; exact: Zf_continuous.
have [c cin cmin] := EVT_min_rV (ex_intro _ 0 B0) cB cZ.
exists c => q.
have hc0 : Zf c <= Z0 by rewrite /Z0 -Zf_zero; apply: cmin; rewrite inE.
case: (pselect (Box q)) => hq; first by apply: cmin; rewrite inE.
have [j hj] : exists j, rho < `|q ord0 j|.
  apply: contrapT => hno; apply: hq => j; apply/segE.
  by rewrite leNgt; apply/negP => h; apply: hno; exists j.
have hsum : `|q ord0 j| <= \sum_j `|q ord0 j|.
  by rewrite (bigD1 j) //= lerDl; exact: sumr_ge0.
have hco := Zf_coercive hint q.
have h1 : mz * (r * rho) < mz * (r * \sum_j `|q ord0 j|).
  by rewrite ltr_pM2l // ltr_pM2l //; exact: (lt_le_trans hj hsum).
have hx : mz * (1 + r * \sum_j `|q ord0 j|) = mz + mz * (r * \sum_j `|q ord0 j|) by ring.
lra.
Qed.

Lemma dot_shift (c : 'rV[R]_n) (t : R) (j : 'I_n) (v : 'rV[R]_n) :
  feq_dot (c + t *: delta_mx ord0 j) v = feq_dot c v + t * v ord0 j.
Proof.
rewrite /feq_dot.
transitivity (\sum_l (c ord0 l * v ord0 l + t * ((l == j)%:R * v ord0 l))).
  by apply: eq_bigr => l _; rewrite !mxE eqxx /=; ring.
rewrite big_split /= -mulr_sumr; congr (_ + t * _).
rewrite (bigD1 j) //= eqxx mul1r big1 ?addr0 //.
by move=> l /negbTE ->; rewrite mul0r.
Qed.

(* EXISTENCIA: con el origen interior al casco, hay una consulta efectiva cuyo
   centroide de Gibbs es exactamente cero. *)
Theorem fast_equilibrium_exists (r : R) : origin_interior r ->
  exists q, forall j, \sum_i expR (feq_logit q i) * e i ord0 j = 0.
Proof.
move=> hint; have [c cmin] := Zf_has_a_minimum hint.
exists c => j.
apply: (@first_order_at_minimum k (fun i => expR (feq_logit c i)) (fun i => e i ord0 j)).
  by move=> i; exact: expR_gt0.
move=> t; have h := cmin (c + t *: delta_mx ord0 j).
have hZ : Zf (c + t *: delta_mx ord0 j) =
          \sum_i expR (feq_logit c i) * expR (t * e i ord0 j).
  by rewrite /Zf; apply: eq_bigr => i _; rewrite /feq_logit dot_shift addrA [LHS]expRD.
by rewrite hZ in h.
Qed.
Lemma pair_with_direction (q w : 'rV[R]_n) :
  (forall j, \sum_i expR (feq_logit q i) * e i ord0 j = 0) ->
  \sum_i expR (feq_logit q i) * feq_dot w (e i) = 0.
Proof.
move=> hq.
transitivity (\sum_j w ord0 j * \sum_i expR (feq_logit q i) * e i ord0 j).
  transitivity (\sum_i \sum_j w ord0 j * (expR (feq_logit q i) * e i ord0 j)).
    by apply: eq_bigr => i _; rewrite /feq_dot mulr_sumr; apply: eq_bigr => j _; ring.
  by rewrite exchange_big; apply: eq_bigr => j _; rewrite mulr_sumr.
by rewrite big1 // => j _; rewrite hq mulr0.
Qed.

Lemma b_times_expm1_ge0 (b : R) : 0 <= b * (expR b - 1).
Proof.
have [hb|hb] := leP 0 b.
  have := expR_ge1Dx b; nra.
have : expR b < 1 by rewrite expR_lt1.
nra.
Qed.

Lemma b_times_expm1_eq0 (b : R) : b * (expR b - 1) = 0 -> b = 0.
Proof.
move/eqP; rewrite mulf_eq0 => /orP[/eqP //|]; rewrite subr_eq0 => /eqP h1.
have [hb|hb|hb] := ltgtP b 0 => //.
  by have := expR_lt1 b; rewrite h1 ltxx hb.
by have := expR_gt1 b; rewrite h1 ltxx hb.
Qed.

(* UNICIDAD: bajo la misma hipotesis, la consulta efectiva de equilibrio es unica. *)
Theorem fast_equilibrium_unique (r : R) : origin_interior r ->
  forall q1 q2 : 'rV[R]_n,
  (forall j, \sum_i expR (feq_logit q1 i) * e i ord0 j = 0) ->
  (forall j, \sum_i expR (feq_logit q2 i) * e i ord0 j = 0) ->
  q1 = q2.
Proof.
move=> [hr hhull] q1 q2 h1 h2.
pose u := q2 - q1.
have dotD : forall v, feq_dot q2 v = feq_dot q1 v + feq_dot u v.
  by move=> v; rewrite /feq_dot -big_split; apply: eq_bigr => j _; rewrite /u !mxE /=; ring.
pose a i := expR (feq_logit q1 i).
pose b i := feq_dot u (e i).
have S1 : \sum_i a i * b i = 0 := pair_with_direction u h1.
have S2 : \sum_i a i * expR (b i) * b i = 0.
  transitivity (\sum_i expR (feq_logit q2 i) * feq_dot u (e i));
    last exact: pair_with_direction u h2.
  by apply: eq_bigr => i _; rewrite /a /b /feq_logit dotD addrA (expRD (s i + feq_dot q1 (e i))).
have S : \sum_i a i * (b i * (expR (b i) - 1)) = 0.
  transitivity (\sum_i (a i * expR (b i) * b i - a i * b i)).
    by apply: eq_bigr => i _; ring.
  by rewrite sumrB S1 S2 subrr.
have hb : forall i, b i = 0.
  have hnn : forall i, 0 <= a i * (b i * (expR (b i) - 1)).
    by move=> i; rewrite mulr_ge0 ?b_times_expm1_ge0 // ltW // expR_gt0.
  move=> i; apply: b_times_expm1_eq0.
  have hall := psumr_eq0P (P := fun=> true)
    (F := fun i => a i * (b i * (expR (b i) - 1))) (fun i _ => hnn i) S.
  have := hall i isT.
  by move/eqP; rewrite mulf_eq0 gt_eqF ?expR_gt0 //= => /eqP.
have [l [hl0 [hl1 hlv]]] := hhull _ (sign_row_in_box u hr).
have h0 := dot_combination u hlv.
have hb' : forall i, feq_dot u (e i) = 0 := hb.
have hz : \sum_i l i * feq_dot u (e i) = 0 by rewrite big1 // => i _; rewrite hb' mulr0.
rewrite dot_sign hz in h0.
have hs : \sum_j `|u ord0 j| = 0.
  by move/eqP: h0; rewrite mulf_eq0 gt_eqF //= => /eqP.
have hu : forall j, u ord0 j = 0.
  have hall := psumr_eq0P (P := fun=> true) (F := fun j => `|u ord0 j|)
    (fun j _ => normr_ge0 (u ord0 j)) hs.
  move=> j; apply/eqP; rewrite -normr_eq0; apply/eqP; exact: hall j isT.
apply/esym/subr0_eq; apply/rowP => j; rewrite [RHS]mxE; exact: hu j.
Qed.

Definition gibbs (q : 'rV[R]_n) (i : 'I_k) : R := expR (feq_logit q i) / Zf q.

Lemma Zf_gt0 (r : R) : origin_interior r -> forall q, 0 < Zf q.
Proof.
move=> hint q; have hco := Zf_coercive hint q.
have : 0 <= r * \sum_j `|q ord0 j| by rewrite mulr_ge0 ?sumr_ge0 // ltW; case: hint.
move=> h; apply: (lt_le_trans _ hco); apply: mulr_gt0; [exact: mz_pos | lra].
Qed.

(* La forma del paper: pesos softmax estrictamente positivos, que suman 1, con
   centroide de las regiones exactamente cero. *)
Corollary fast_equilibrium_exists_gibbs (r : R) : origin_interior r ->
  exists q, (forall i, 0 < gibbs q i) /\ \sum_i gibbs q i = 1 /\
            forall j, \sum_i gibbs q i * e i ord0 j = 0.
Proof.
move=> hint; have [q hq] := fast_equilibrium_exists hint.
have hZ := Zf_gt0 hint q.
exists q; split; [|split].
- by move=> i; rewrite /gibbs divr_gt0 // expR_gt0.
- by rewrite /gibbs -mulr_suml mulfV // gt_eqF.
- move=> j; rewrite /gibbs.
  transitivity ((\sum_i expR (feq_logit q i) * e i ord0 j) / Zf q).
    by rewrite mulr_suml; apply: eq_bigr => i _; ring.
  by rewrite hq mul0r.
Qed.

(* Del estado a la consulta: si la consulta efectiva es p M con M invertible a
   derecha (N M = 1), todo q se alcanza desde un estado p; si M lo es a izquierda
   (M N = 1), el estado de equilibrio es unico. *)
Corollary fast_equilibrium_exists_for_the_state (m : nat) (M : 'M[R]_(m, n))
    (N : 'M[R]_(n, m)) (r : R) :
  origin_interior r -> N *m M = 1%:M ->
  exists p : 'rV[R]_m, forall j, \sum_i expR (feq_logit (p *m M) i) * e i ord0 j = 0.
Proof.
move=> hint hNM; have [q hq] := fast_equilibrium_exists hint.
by exists (q *m N); rewrite -mulmxA hNM mulmx1.
Qed.

Corollary fast_equilibrium_state_unique (m : nat) (M : 'M[R]_(m, n))
    (N : 'M[R]_(n, m)) (r : R) :
  origin_interior r -> M *m N = 1%:M ->
  forall p1 p2 : 'rV[R]_m,
  (forall j, \sum_i expR (feq_logit (p1 *m M) i) * e i ord0 j = 0) ->
  (forall j, \sum_i expR (feq_logit (p2 *m M) i) * e i ord0 j = 0) ->
  p1 = p2.
Proof.
move=> hint hMN p1 p2 h1 h2.
have hq := fast_equilibrium_unique hint h1 h2.
by rewrite -[p1]mulmx1 -[p2]mulmx1 -hMN !mulmxA hq.
Qed.
End Regions.

(* NO VACUIDAD: dos regiones en +1 y -1 en dimension uno cumplen la hipotesis con
   r = 1 -- todo v en [-1, 1] es (1+v)/2 * (+1) + (1-v)/2 * (-1). *)
Definition pm_regions (i : 'I_2) : 'rV[R]_1 := const_mx (if val i == 0%N then 1 else -1).

Lemma origin_interior_is_satisfiable : origin_interior pm_regions 1.
Proof.
split; first exact: ltr01.
move=> v hv; have := hv ord0; rewrite ler_norml => /andP[hlo hhi].
exists (fun i : 'I_2 => if val i == 0%N then (1 + v ord0 ord0) / 2
                        else (1 - v ord0 ord0) / 2).
split; [|split].
- move=> i; case: (val i == 0%N); apply: divr_ge0; lra.
- by rewrite big_ord_recl big_ord1 /=; field.
- move=> j; rewrite (ord1 j) big_ord_recl big_ord1 /= !mxE /=; field.
Qed.
End S.
