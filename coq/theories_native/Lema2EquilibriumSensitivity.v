(** * Lema 2 (regularidad y sensibilidad del equilibrio), en dimension n

    La fila del Apendice O decia que el Lema 2 pedia «el teorema de la funcion implicita, no
    mecanizado». Leido desde su hipotesis, no lo pide: la estabilidad rapida local (Apendice
    K.4) YA es una rama C^1 de puntos fijos, x*(theta) = F(x*(theta); theta), con
    rho(D_xF) < 1. La funcion implicita es la ruta de la estabilidad rapida GLOBAL a la local,
    que el Lema no usa. Lo que queda es la regla de la cadena y una inversion.

    Convencion de mathcomp: vectores fila, u *m jacobian f x = 'd f x u.

    - [lema2_identity]: D_theta x* = D_theta x* D_xF + D_theta F, derivando la identidad del
      punto fijo en un entorno (near_eq_derive, sin igualdad global).
    - [lema2_i]: rho(D_xF) < 1 => I - D_xF es invertible ([unit_of_rho_lt1]: 1 no es
      autovalor) y D_theta x* = D_theta F (I - D_xF)^-1.
    - [lema2_i_leaf_fixed]: si x* vive en una hoja fija de funcionales L (K.1), 1 SI es
      autovalor de D_xF y la formula vale sobre la tangente ker L: D_theta x* h es la unica
      solucion alli ([leaf_tangent] deriva que D_theta x* cae en la tangente).
    - [lema2_ii_rows], [lema2_ii_matrix]: gbar(theta) = g(x*(theta), pi theta) tiene
      J = D_theta x* G_x + Pi G_theta, con pi el bloque de reglas que ve el jugador.
    - [lema2_ii_PP], [lema2_ii_PE], [lema2_ii_EE], [lema2_ii_EP]: los bloques del enunciado,
      J_XX = d2_(theta_X theta_X) F_X + d2_(theta_X x) F_X d_(theta_X) xstar y
      J_XY = d2_(theta_X x) F_X d_(theta_Y) xstar.
    - [lema2_ii_C1]: gbar es C^1: theta -> J(theta) es continua si x* es C^1 y los jacobianos
      parciales de g lo son (F_X en C^2).
    - [lema2_J_not_symmetric]: «en general J no es simetrico», con un testigo que cumple las
      hipotesis (D_xF = 0, [w_fast_stable]; g_P un gradiente, [w_gP_is_gradient]): J_PP no es
      simetrico y J_PE no es la traspuesta de J_EP.

    Observacion 6, desde el Lema 2(i), en el mismo nucleo:
    - [ftil_at_th0]: Ftil(x; theta) = F(x; theta) + (theta - theta0) K no cambia la capa rapida en
      theta0; [observacion6]: D_theta xtil* = (D_theta F + K)(I - D_xF)^-1; y
      [observacion6_surjective]: eso recorre todas las matrices.
    - [obs6_A_not_identifiable], [observacion6_full]: con G_aj distinto de 0 y a <> b, dos
      K dan la misma observacion en theta0 y A = 0 en un caso, A_ab distinto de 0 en el otro
      (A = (Sigma - Sigma^T)/2, Sigma = G D_theta x*, la Proposicion 11(i)).

    Trampas de mathcomp-analysis, registradas en el skill attack-coq-gap: un rewrite cuyo patron
    falla contra otro 'd o jacobian hace que el unificador despliegue diff (definido por
    eleccion) y no vuelve; y dos rutas de estructuras (Num.NumField frente a Real) para el mismo
    anillo cuelgan la unificacion. Por eso las igualdades se encadenan con etrans y los tipos
    se adscriben; y una hipotesis ya tipada que se pasa como argumento puede colgar donde la
    misma premisa, dejada como subobjetivo con move: (lema) => /(_ _), cierra al instante.

    Axiomas: los clasicos de mathcomp-analysis (boolp): descripcion indefinida, extensionalidad
    funcional y proposicional. *)

From HB Require Import structures.
From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice fintype finfun bigop order ssralg ssrnum matrix mxalgebra mxpoly.
From mathcomp Require Import boolp classical_sets functions reals topology normedtype derive.
From mathcomp.real_closed Require Import complex.
Import Order.TTheory GRing.Theory Num.Theory.
Import numFieldTopology.Exports numFieldNormedType.Exports.
Local Open Scope ring_scope.
Local Open Scope classical_set_scope.
Section MC.
Variable R : realType.
Lemma mx_continuous_entries (T : topologicalType) a b (f : T -> 'M[R]_(a, b)) x :
  (forall i j, {for x, continuous (fun y => f y i j)}) -> {for x, continuous f}.
Proof.
move=> H; apply/cvg_ballP => e e0.
have Hij : forall i j, \forall y \near x, ball (f x i j) e (f y i j).
  by move=> i j; have /cvg_ballP := H i j; apply.
have Hi : forall i, \forall y \near x, forall j, ball (f x i j) e (f y i j).
  by move=> i; apply: filter_forall => j; exact: Hij.
apply: (@filterS _ _ _ (fun y => forall i j, ball (f x i j) e (f y i j))).
  by move=> y Hy; split => // i j; exact: Hy.
exact: filter_forall _ Hi.
Qed.

Lemma sum_continuous (T : topologicalType) (I : finType) (h : I -> T -> R) x :
  (forall i, {for x, continuous (h i)}) -> {for x, continuous (fun y => \sum_i h i y)}.
Proof.
move=> H; rewrite /index_enum; elim: (Finite.enum I) => [|i r IH].
  have -> : (fun y : T => \sum_(i <- [::]) h i y) = cst 0 by apply/funext => y; rewrite big_nil.
  exact: cst_continuous.
have -> : (fun y : T => \sum_(j <- i :: r) h j y) = h i + (fun y => \sum_(j <- r) h j y).
  by apply/funext => y; rewrite big_cons.
exact: continuousD (H i) IH.
Qed.

Lemma mulmxr_continuous a b c (A : 'M[R]_(b, c)) : continuous (fun u : 'M[R]_(a, b) => u *m A).
Proof.
move=> u; apply: mx_continuous_entries => i j.
have -> : (fun y : 'M[R]_(a, b) => (y *m A) i j) = (fun y => \sum_k y i k * A k j).
  by apply/funext => y; rewrite mxE.
apply: sum_continuous => k.
have -> : (fun y : 'M[R]_(a, b) => y i k * A k j) = (fun y => y i k) \* cst (A k j) by [].
apply: continuousM; first exact: coord_continuous.
exact: cst_continuous.
Qed.

(* jacobian(u -> u A) = A en todo punto. *)
Lemma jac_mulmxr a b (A : 'M[R]_(a, b)) x : (jacobian (mulmxr A) x : 'M[R]_(a, b)) = A.
Proof.
have Hd : 'd (mulmxr A) x = mulmxr A :> ('rV[R]_a -> 'rV[R]_b).
  by apply: diff_lin; exact: mulmxr_continuous.
apply/row_matrixP => i; rewrite !rowE mul_rV_lin1.
exact: (congr1 (fun f => f (delta_mx 0 i)) Hd).
Qed.

Lemma mulmx_fun_continuous (T : topologicalType) a b c (A : T -> 'M[R]_(a, b)) (B : T -> 'M[R]_(b, c)) x :
  {for x, continuous A} -> {for x, continuous B} -> {for x, continuous (fun t => A t *m B t)}.
Proof.
move=> HA HB; apply: mx_continuous_entries => i j.
have -> : (fun t => (A t *m B t) i j) = (fun t => \sum_k A t i k * B t k j).
  by apply/funext => t; rewrite mxE.
apply: sum_continuous => l.
apply: continuousM.
- exact: (continuous_comp HA (@coord_continuous R a b i l (A x))).
- exact: (continuous_comp HB (@coord_continuous R b c l j (B x))).
Qed.
End MC.

Section Chain.
Variable R : realType.
Variables (U V Q W : normedModType R).
Variables (G : V * Q -> W) (a : U -> V) (b : U -> Q) (t0 : U).
Hypotheses (da : differentiable a t0) (db : differentiable b t0)
  (dG : differentiable G (a t0, b t0)).

Lemma chain_diff_pair : differentiable (fun t => (a t, b t)) t0.
Proof. exact: differentiable_pair. Qed.

Lemma chain_partial_x y : 'd (fun z : V => G (z, b t0)) (a t0) y = 'd G (a t0, b t0) (y, 0).
Proof.
have dp : differentiable (fun z : V => (z, b t0)) (a t0) by exact: ex_diff.
have H := @diff_comp _ _ _ _ (fun z : V => (z, b t0)) G (a t0) dp dG.
apply: (etrans (congr1 (fun f => f y) H)).
by congr ('d G _ _); rewrite diff_val.
Qed.

Lemma chain_partial_q q : 'd (fun r : Q => G (a t0, r)) (b t0) q = 'd G (a t0, b t0) (0, q).
Proof.
have dp : differentiable (fun r : Q => (a t0, r)) (b t0) by exact: ex_diff.
have H := @diff_comp _ _ _ _ (fun r : Q => (a t0, r)) G (b t0) dp dG.
apply: (etrans (congr1 (fun f => f q) H)).
by congr ('d G _ _); rewrite diff_val.
Qed.

(* La regla de la cadena para G(a(t), b(t)), partida en sus dos parciales. *)
Lemma chain_pair h :
  'd (G \o (fun t => (a t, b t))) t0 h =
  'd (fun z : V => G (z, b t0)) (a t0) ('d a t0 h) + 'd (fun r : Q => G (a t0, r)) (b t0) ('d b t0 h).
Proof.
have H := @diff_comp _ _ _ _ (fun t => (a t, b t)) G t0 chain_diff_pair dG.
apply: (etrans (congr1 (fun f => f h) H)).
rewrite chain_partial_x chain_partial_q -linearD.
congr ('d G _ _); rewrite /comp diff_pair //.
by apply: injective_projections => /=; rewrite ?addr0 ?add0r.
Qed.

Lemma chain_pair_differentiable : differentiable (G \o (fun t => (a t, b t))) t0.
Proof. exact: differentiable_comp chain_diff_pair dG. Qed.
End Chain.
Arguments chain_pair {R U V Q W G a b t0}.
Arguments chain_pair_differentiable {R U V Q W G a b t0}.

Lemma jacE (R : realType) a b (f : 'rV[R]_a -> 'rV[R]_b) x (u : 'rV[R]_a) :
  u *m (jacobian f x : 'M[R]_(a, b)) = 'd f x u.
Proof. exact: mul_rV_lin1. Qed.
Arguments jacE {R a b}.

(* ---- Algebra de matrices, general: sin diferenciales a la vista. ---- *)
Section Algebra.
Variable R : realType.
Local Notation toC := (real_complex R).

(* rho(M) < 1: 1 no es autovalor, asi que I - M es invertible. *)
Lemma unit_of_rho_lt1 n (M : 'M[R]_n) :
  (forall a, eigenvalue (map_mx toC M) a -> `|a| < 1) -> (1 - M) \in unitmx.
Proof.
move=> H; rewrite -(map_unitmx toC) -row_free_unit -kermx_eq0.
apply: contraT => /rowV0Pn [v /sub_kermxP Hv Hv0].
have Hev : eigenvalue (map_mx toC M) 1.
  apply/eigenvalueP; exists v => //; rewrite scale1r.
  move: Hv; rewrite map_mxB map_mx1 mulmxBr mulmx1 => /eqP; rewrite subr_eq0 => /eqP.
  by move=> <-.
by have := H 1 Hev; rewrite normr1 ltxx.
Qed.

Lemma solve_fixed_identity m n (D B : 'M[R]_(m, n)) (A : 'M[R]_n) :
  D = D *m A + B -> (1 - A) \in unitmx -> D = B *m invmx (1 - A).
Proof.
move=> E Hu; have E' : D *m (1 - A) = B.
  by rewrite mulmxBr mulmx1 {1}E addrC addKr.
by rewrite -E' mulmxK.
Qed.

(* Unicidad sobre un subespacio T sin autovalor 1: si D h y y resuelven la misma ecuacion en T,
   coinciden. *)
Lemma leaf_unique m n k (T : 'M[R]_(k, n)) (A : 'M[R]_n) (D B : 'M[R]_(m, n)) (h : 'rV[R]_m)
    (y : 'rV[R]_n) :
  (forall (a : R[i]) (v : 'rV[R[i]]_n), v != 0 -> (v <= map_mx toC T)%MS ->
     v *m map_mx toC A = a *: v -> `|a| < 1) ->
  (h *m D <= T)%MS -> D = D *m A + B ->
  (y <= T)%MS -> y = y *m A + h *m B -> y = h *m D.
Proof.
move=> Hrho HDT E HyT Hy.
have Hid : h *m D = h *m D *m A + h *m B by rewrite {1}E mulmxDr mulmxA.
set z := y - h *m D.
have Hz : z = z *m A.
  by rewrite /z mulmxBl {1}Hy {1}Hid opprD addrACA subrr addr0.
apply/eqP; rewrite -subr_eq0 -/z; apply: contraT => Hz0.
have HzT : (z <= T)%MS by rewrite /z addmx_sub // eqmx_opp.
have := Hrho 1 (map_mx toC z).
rewrite map_mx_eq0 Hz0 map_submx HzT scale1r -map_mxM -Hz => /(_ isT isT erefl).
by rewrite normr1 ltxx.
Qed.
End Algebra.

Section Lema2.
Variable R : realType.
Variables n m : nat.
Local Notation X := 'rV[R]_n.
Local Notation P := 'rV[R]_m.
Local Notation toC := (real_complex R).

Variables (F : X * P -> X) (xs : P -> X) (th : P).
Hypothesis Hfix : \forall t \near th, xs t = F (xs t, t).
Hypothesis dxs : differentiable xs th.
Hypothesis dF : differentiable F (xs th, th).

Definition Fx (y : X) : X := F (y, th).
Definition Ft (t : P) : X := F (xs th, t).

Lemma d_pairx y : 'd (fun z : X => (z, th)) (xs th) y = (y, 0).
Proof. by rewrite diff_val. Qed.

Lemma d_pairt h : 'd (fun t : P => (xs th, t)) th h = (0, h).
Proof. by rewrite diff_val. Qed.

Lemma diff_pairx : differentiable (fun z : X => (z, th)) (xs th).
Proof. exact: ex_diff. Qed.
Lemma diff_pairt : differentiable (fun t : P => (xs th, t)) th.
Proof. exact: ex_diff. Qed.
Lemma diff_branch : differentiable (fun t : P => (xs t, t)) th.
Proof. exact: differentiable_pair. Qed.

Lemma diff_Fx : differentiable Fx (xs th).
Proof. exact: (differentiable_comp diff_pairx dF). Qed.
Lemma diff_Ft : differentiable Ft th.
Proof. exact: (differentiable_comp diff_pairt dF). Qed.

(* La diferencial de F en el equilibrio se parte en sus dos parciales. *)
Lemma dF_split y h : 'd F (xs th, th) (y, h) = 'd Fx (xs th) y + 'd Ft th h.
Proof.
have Ex : 'd Fx (xs th) y = 'd F (xs th, th) (y, 0).
  have -> : Fx = F \o (fun z : X => (z, th)) by [].
  by rewrite diff_comp ?diff_pairx // /= d_pairx.
have Et : 'd Ft th h = 'd F (xs th, th) (0, h).
  have -> : Ft = F \o (fun t : P => (xs th, t)) by [].
  by rewrite diff_comp ?diff_pairt // /= d_pairt.
rewrite Ex Et -linearD; congr ('d F _ _).
by apply: injective_projections => /=; rewrite ?addr0 ?add0r.
Qed.

Lemma d_branch h : 'd (fun t : P => (xs t, t)) th h = ('d xs th h, h).
Proof.
have did : differentiable (@id P) th by exact: ex_diff.
rewrite (diff_pair dxs did); congr (_, _).
by rewrite diff_val.
Qed.

Lemma d_compose h : 'd (F \o (fun t : P => (xs t, t))) th h = 'd F (xs th, th) ('d xs th h, h).
Proof.
have H := @diff_comp _ _ _ _ (fun t : P => (xs t, t)) F th diff_branch dF.
apply: (etrans (congr1 (fun f => f h) H)).
exact: (congr1 ('d F (xs th, th)) (d_branch h)).
Qed.

(* LEMA 2(i), la identidad: derivar x*(t) = F(x*(t); t) en th. *)
Lemma lema2_chain h : 'd xs th h = 'd Fx (xs th) ('d xs th h) + 'd Ft th h.
Proof.
have E : 'D_h xs th = 'D_h (F \o (fun t : P => (xs t, t))) th.
  apply: near_eq_derive; move: Hfix; apply: filterS => t Ht.
  exact: Ht.
have dcomp := differentiable_comp diff_branch dF.
exact: (etrans (esym (deriveE h dxs)) (etrans E (etrans (deriveE h dcomp)
  (etrans (d_compose h) (dF_split ('d xs th h) h))))).
Qed.

(* Las matrices del enunciado, en la convencion por filas de mathcomp: u *m jacobian f x = 'd f x u. *)
Definition DxF : 'M[R]_n := jacobian Fx (xs th).
Definition DtF : 'M[R]_(m, n) := jacobian Ft th.
Definition Dxs : 'M[R]_(m, n) := jacobian xs th.

(* La adscripcion de tipo fija la ruta de estructuras: sin ella el anillo de mulmx sale por
   Num.NumField y cada rewrite contra las matrices de arriba intenta convertir dos rutas de HB. *)
Lemma lema2_identity : Dxs = Dxs *m DxF + DtF.
Proof.
apply/row_matrixP => i; rewrite !rowE mulmxDr mulmxA /Dxs /DxF /DtF.
(* Sin rewrite: un patron que falla contra otro 'd o jacobian hace que el unificador despliegue
   diff (definido por eleccion) y no vuelve. Igualdades explicitas, unidas por terminos identicos. *)
have e1 := jacE xs th (delta_mx 0 i).
have e3 := jacE Ft th (delta_mx 0 i).
have e2 := jacE Fx (xs th) ('d xs th (delta_mx 0 i)).
have C := lema2_chain (delta_mx 0 i).
have e12 := etrans (congr1 (fun u => u *m (jacobian Fx (xs th) : 'M[R]_n)) e1) e2.
exact: (etrans e1 (etrans C (esym (congr2 +%R e12 e3)))).
Qed.

(* LEMA 2(i): D_theta x* = D_theta F (I - D_xF)^-1, en filas. *)
Theorem lema2_i :
  (forall a, eigenvalue (map_mx toC DxF) a -> `|a| < 1) ->
  (1 - DxF) \in unitmx /\ Dxs = DtF *m invmx (1 - DxF).
Proof.
move=> H; have Hu := @unit_of_rho_lt1 R _ _ H; split => //.
exact: (@solve_fixed_identity R _ _ _ _ _ lema2_identity Hu).
Qed.

(* El caso de las hojas: si F conserva funcionales lineales, rho se mide sobre la tangente T.
   Ahi 1 SI es autovalor de D_xF en todo el espacio, y la formula vale sobre T: h D_theta x* es la
   UNICA solucion en T de y = y D_xF + h D_theta F. *)
Theorem lema2_i_leaf k (T : 'M[R]_(k, n)) :
  (forall (a : R[i]) (v : 'rV[R[i]]_n), v != 0 -> (v <= map_mx toC T)%MS ->
     v *m map_mx toC DxF = a *: v -> `|a| < 1) ->
  (forall h : P, (h *m Dxs <= T)%MS) ->
  forall (h : P) (y : X), (y <= T)%MS -> y = y *m DxF + h *m DtF -> y = h *m Dxs.
Proof. move=> Hrho HT h y; exact: (@leaf_unique R _ _ _ _ _ _ _ h y Hrho (HT h) lema2_identity). Qed.


(* La hoja: si x* vive en una hoja fija de los funcionales L (x*(t) L constante cerca de th),
   D_theta x* cae en la tangente ker L. Es lo que dice «x* se toma dentro de una hoja fija». *)
Lemma leaf_tangent k (L : 'M[R]_(n, k)) :
  (\forall t \near th, xs t *m L = xs th *m L) -> forall h : P, (h *m Dxs <= kermx L)%MS.
Proof.
move=> Hc h; apply/sub_kermxP.
have dL : differentiable (mulmxr L) (xs th).
  by apply: linear_differentiable; exact: mulmxr_continuous.
have dc := differentiable_comp dxs dL.
have E : 'D_h (mulmxr L \o xs) th = 'D_h (cst (xs th *m L)) th.
  apply: near_eq_derive; move: Hc; apply: filterS => t Ht; exact: Ht.
rewrite (deriveE h dc) derive_val in E.
have H := @diff_comp _ _ _ _ xs (mulmxr L) th dxs dL.
have HL : 'd (mulmxr L) (xs th) = mulmxr L :> (X -> 'rV[R]_k).
  by apply: diff_lin; exact: mulmxr_continuous.
have := etrans (esym (congr1 (fun f => f h) H)) E.
rewrite /comp HL /= -(jacE xs th h) => <-.
by [].
Qed.

Theorem lema2_i_leaf_fixed k (L : 'M[R]_(n, k)) :
  (\forall t \near th, xs t *m L = xs th *m L) ->
  (forall (a : R[i]) (v : 'rV[R[i]]_n), v != 0 -> (v <= map_mx toC (kermx L))%MS ->
     v *m map_mx toC DxF = a *: v -> `|a| < 1) ->
  forall (h : P) (y : X), (y <= kermx L)%MS -> y = y *m DxF + h *m DtF -> y = h *m Dxs.
Proof. by move=> Hc Hrho; apply: lema2_i_leaf => //; exact: leaf_tangent. Qed.

End Lema2.
Arguments Fx {R n m}. Arguments Ft {R n m}. Arguments DxF {R n m}.
Arguments DtF {R n m}. Arguments Dxs {R n m}.
Arguments lema2_i {R n m F xs th} _ _ _ _.

(* ---- LEMA 2(ii): el campo lento promediado de un jugador. El jugador ve su propio bloque de
   reglas pi(theta) (pi lineal y continua: lsubmx para P, rsubmx para E), y
   gbar(theta) = g(x*(theta), pi(theta)). ---- *)
Section SlowField.
Variable R : realType.
Variables n m q k : nat.
Local Notation X := 'rV[R]_n.
Variables (xs : 'rV[R]_m -> X) (th : 'rV[R]_m).
Variable pi : {linear 'rV[R]_m -> 'rV[R]_q}.
Hypothesis pi_cont : continuous pi.
Variable g : X * 'rV[R]_q -> 'rV[R]_k.
Hypotheses (dxs : differentiable xs th) (dg : differentiable g (xs th, pi th)).

Definition gbar (t : 'rV[R]_m) : 'rV[R]_k := g (xs t, pi t).
Definition Jg : 'M[R]_(m, k) := jacobian gbar th.
Definition Gx : 'M[R]_(n, k) := jacobian (fun y : X => g (y, pi th)) (xs th).
Definition Gt : 'M[R]_(q, k) := jacobian (fun s : 'rV[R]_q => g (xs th, s)) (pi th).
Definition Dxs2 : 'M[R]_(m, n) := jacobian xs th.

Lemma gbar_differentiable : differentiable gbar th.
Proof.
have dpi : differentiable pi th by exact: linear_differentiable.
exact: (chain_pair_differentiable dxs dpi dg).
Qed.

(* h J = (h D_theta xstar) G_x + pi(h) G_theta: la regla de la cadena, en matrices. *)
Lemma lema2_ii_rows h : h *m Jg = (h *m Dxs2) *m Gx + pi h *m Gt.
Proof.
have dpi : differentiable pi th by exact: linear_differentiable.
have e1 := jacE gbar th h.
have C := chain_pair dxs dpi dg h.
have eL : 'd pi th h = pi h by rewrite diff_lin.
have eD := jacE xs th h.
have e2 := jacE (fun y : X => g (y, pi th)) (xs th) ('d xs th h).
have e3 := jacE (fun s : 'rV[R]_q => g (xs th, s)) (pi th) (pi h).
have C' := etrans C (congr1 (fun r => 'd (fun y : X => g (y, pi th)) (xs th) ('d xs th h)
   + 'd (fun s : 'rV[R]_q => g (xs th, s)) (pi th) r) eL).
have Rq := congr2 +%R (etrans (congr1 (fun u => u *m (jacobian (fun y : X => g (y, pi th)) (xs th) : 'M[R]_(n, k))) eD) e2) e3.
exact: (etrans e1 (etrans C' (esym Rq))).
Qed.
(* La misma regla, como identidad de matrices: J = D_theta x* G_x + Pi G_theta, Pi la matriz de pi. *)
Lemma lema2_ii_matrix : Jg = Dxs2 *m Gx + lin1_mx pi *m Gt.
Proof.
apply/row_matrixP => i; rewrite !rowE.
have K := lema2_ii_rows (delta_mx 0 i).
have Epi : delta_mx 0 i *m lin1_mx pi = pi (delta_mx 0 i) := mul_rV_lin1 pi _.
apply: (etrans K); rewrite mulmxDr !mulmxA Epi; by [].
Qed.
End SlowField.
Arguments lema2_ii_matrix {R n m q k xs th pi} _ {g} _ _.
Arguments gbar {R n m q k}. Arguments Jg {R n m q k}. Arguments Gx {R n m q k}.
Arguments Gt {R n m q k}. Arguments Dxs2 {R n m}.
Arguments lema2_ii_rows {R n m q k xs th pi} _ {g} _ _ _.
Arguments gbar_differentiable {R n m q k xs th pi} _ {g} _ _.

(* ---- Los bloques del enunciado: dos jugadores, theta = (theta_P, theta_E). Cada uno ve su
   bloque: P por lsubmx, E por rsubmx. ---- *)
Section Players.
Variable R : realType.
Variables n mP mE kP kE : nat.
Local Notation X := 'rV[R]_n.
Local Notation P := 'rV[R]_(mP + mE).
Variables (xs : P -> X) (th : P).
Variables (gP : X * 'rV[R]_mP -> 'rV[R]_kP) (gE : X * 'rV[R]_mE -> 'rV[R]_kE).
Hypotheses (dxs : differentiable xs th)
  (dgP : differentiable gP (xs th, lsubmx th)) (dgE : differentiable gE (xs th, rsubmx th)).

Local Notation piP := (lsubmx : {linear P -> 'rV[R]_mP}).
Local Notation piE := (rsubmx : {linear P -> 'rV[R]_mE}).

Let cP : continuous piP := @continuous_lsubmx R 1 mP mE.
Let cE : continuous piE := @continuous_rsubmx R 1 mP mE.

(* J_PP = d2_{theta_P theta_P} F_P + d2_{theta_P x} F_P d_{theta_P} x*  (en filas). *)
Theorem lema2_ii_PP (hP : 'rV[R]_mP) :
  row_mx hP 0 *m Jg xs th piP gP =
  hP *m Gt xs th piP gP + (row_mx hP 0 *m Dxs2 xs th) *m Gx xs th piP gP.
Proof.
have K := lema2_ii_rows cP dxs dgP (row_mx hP 0).
have E : piP (row_mx hP 0) = hP := row_mxKl _ _.
rewrite E addrC in K; exact: K.
Qed.

(* J_PE = d2_{theta_P x} F_P d_{theta_E} x*: el bloque cruzado es solo sensibilidad. *)
Theorem lema2_ii_PE (hE : 'rV[R]_mE) :
  row_mx 0 hE *m Jg xs th piP gP = (row_mx 0 hE *m Dxs2 xs th) *m Gx xs th piP gP.
Proof.
have K := lema2_ii_rows cP dxs dgP (row_mx 0 hE).
have E : piP (row_mx 0 hE) = 0 := row_mxKl _ _.
rewrite E mul0mx addr0 in K; exact: K.
Qed.

Theorem lema2_ii_EE (hE : 'rV[R]_mE) :
  row_mx 0 hE *m Jg xs th piE gE =
  hE *m Gt xs th piE gE + (row_mx 0 hE *m Dxs2 xs th) *m Gx xs th piE gE.
Proof.
have K := lema2_ii_rows cE dxs dgE (row_mx 0 hE).
have E : piE (row_mx 0 hE) = hE := row_mxKr _ _.
rewrite E addrC in K; exact: K.
Qed.

Theorem lema2_ii_EP (hP : 'rV[R]_mP) :
  row_mx hP 0 *m Jg xs th piE gE = (row_mx hP 0 *m Dxs2 xs th) *m Gx xs th piE gE.
Proof.
have K := lema2_ii_rows cE dxs dgE (row_mx hP 0).
have E : piE (row_mx hP 0) = 0 := row_mxKr _ _.
rewrite E mul0mx addr0 in K; exact: K.
Qed.
End Players.

(* ---- LEMA 2(ii), «gbar es C^1»: la continuidad de theta -> J(theta). Con x* en C^1 (la
   estabilidad rapida local) y los jacobianos parciales de g continuos (F_X en C^2), la formula
   J = D_theta x* G_x + Pi G_theta es suma de productos de funciones continuas. ---- *)
Section C1.
Variable R : realType.
Variables n m q k : nat.
Local Notation X := 'rV[R]_n.
Local Notation P := 'rV[R]_m.
Variables (xs : P -> X) (th : P) (pi : {linear P -> 'rV[R]_q}).
Hypothesis pi_cont : continuous pi.
Variable g : X * 'rV[R]_q -> 'rV[R]_k.
Hypothesis Hd : \forall t \near th, differentiable xs t /\ differentiable g (xs t, pi t).
Hypothesis dxs0 : differentiable xs th.
Hypothesis HcD : {for th, continuous (fun t => (jacobian xs t : 'M[R]_(m, n)))}.
Hypothesis HcGx : {for (xs th, pi th),
  continuous (fun p : X * 'rV[R]_q => (jacobian (fun y : X => g (y, p.2)) p.1 : 'M[R]_(n, k)))}.
Hypothesis HcGt : {for (xs th, pi th),
  continuous (fun p : X * 'rV[R]_q => (jacobian (fun s : 'rV[R]_q => g (p.1, s)) p.2 : 'M[R]_(q, k)))}.

Theorem lema2_ii_C1 : {for th, continuous (fun t => (jacobian (gbar xs pi g) t : 'M[R]_(m, k)))}.
Proof.
pose H := fun t => Dxs2 xs t *m Gx xs t pi g + lin1_mx pi *m Gt xs t pi g.
have Heq : \forall t \near th, jacobian (gbar xs pi g) t = H t.
  move: Hd; apply: filterS => t [d1 d2]; exact: (lema2_ii_matrix pi_cont d1 d2).
have Hb : {for th, continuous (fun t : P => (xs t, pi t))}.
  exact: (cvg_pair (differentiable_continuous dxs0) (pi_cont th)).
have HGx : {for th, continuous (fun t => Gx xs t pi g)} := continuous_comp Hb HcGx.
have HGt : {for th, continuous (fun t => Gt xs t pi g)} := continuous_comp Hb HcGt.
have HH : {for th, continuous H}.
  apply: continuousD; first exact: mulmx_fun_continuous HcD HGx.
  apply: mulmx_fun_continuous; [exact: cst_continuous | exact: HGt].
clearbody H.
have E0 := nbhs_singleton Heq.
have Heq' : \forall t \near th, H t = jacobian (gbar xs pi g) t.
  by move: Heq; apply: filterS => t Ht; exact: (esym Ht).
apply: cvg_trans; first exact: (near_eq_cvg Heq').
rewrite E0; exact: HH.
Qed.
End C1.

Section Fst.
Variable R : realType.
Lemma differentiable_fst_mulmxr (U : normedModType R) a b (B : 'M[R]_(a, b)) (p : 'rV[R]_a * U) :
  differentiable (fun q : 'rV[R]_a * U => q.1 *m B) p.
Proof.
pose d (q : 'rV[R]_a * U) : 'rV[R]_a := q.1.
have lin : linear d by [].
pose fM := GRing.isLinear.Build _ _ _ _ _ lin.
pose fL : {linear ('rV[R]_a * U)%type -> 'rV[R]_a} := HB.pack d fM.
have dfst : differentiable (fL : _ -> _) p.
  by apply: linear_differentiable => q; exact: cvg_fst.
have dB : differentiable (mulmxr B) (fL p) by apply: linear_differentiable; exact: mulmxr_continuous.
exact: (differentiable_comp dfst dB).
Qed.

Lemma differentiable_snd_mulmxr (U : normedModType R) a b (B : 'M[R]_(a, b)) (p : U * 'rV[R]_a) :
  differentiable (fun q : U * 'rV[R]_a => q.2 *m B) p.
Proof.
pose d (q : U * 'rV[R]_a) : 'rV[R]_a := q.2.
have lin : linear d by [].
pose fM := GRing.isLinear.Build _ _ _ _ _ lin.
pose fL : {linear (U * 'rV[R]_a)%type -> 'rV[R]_a} := HB.pack d fM.
have dsnd : differentiable (fL : _ -> _) p.
  by apply: linear_differentiable => q; exact: cvg_snd.
have dB : differentiable (mulmxr B) (fL p) by apply: linear_differentiable; exact: mulmxr_continuous.
exact: (differentiable_comp dsnd dB).
Qed.
End Fst.

(* ---- «En general J no es simetrico», con un testigo. x en R, theta_P en R^2, theta_E en R.
   La capa rapida es F(x; theta) = theta_P1 (constante en x: D_xF = 0, rho = 0 < 1), asi que
   x*(theta) = theta_P1. F_P = theta_P2 x da g_P = (0, x) y F_E = theta_E x da g_E = x. ---- *)
Section Witness.
Variable R : realType.
Local Notation toC := (real_complex R).
Definition wSx : 'M[R]_(2 + 1, 1) := \matrix_(i, j) (if (i : nat) == 0%N then 1 else 0).
Definition wBp : 'M[R]_(1, 2) := \matrix_(i, j) (if (j : nat) == 1%N then 1 else 0).
Definition wxs (t : 'rV[R]_(2 + 1)) : 'rV[R]_1 := t *m wSx.
Definition wF (p : 'rV[R]_1 * 'rV[R]_(2 + 1)) : 'rV[R]_1 := p.2 *m wSx.
Definition wgP (p : 'rV[R]_1 * 'rV[R]_2) : 'rV[R]_2 := p.1 *m wBp.
Definition wgE (p : 'rV[R]_1 * 'rV[R]_1) : 'rV[R]_1 := p.1 *m (1%:M : 'M[R]_1).

Local Notation piP := (lsubmx : {linear 'rV[R]_(2 + 1) -> 'rV[R]_2}).
Local Notation piE := (rsubmx : {linear 'rV[R]_(2 + 1) -> 'rV[R]_1}).

Lemma w_fixed t : wxs t = wF (wxs t, t). Proof. by []. Qed.

Lemma w_dxs th : differentiable wxs th.
Proof. by apply: (@linear_differentiable _ _ _ (mulmxr wSx)); exact: mulmxr_continuous. Qed.

Lemma w_dF p : differentiable wF p. Proof. exact: differentiable_snd_mulmxr. Qed.

Lemma w_dgP p : differentiable wgP p. Proof. exact: differentiable_fst_mulmxr. Qed.
Lemma w_dgE p : differentiable wgE p. Proof. exact: differentiable_fst_mulmxr. Qed.

(* La capa rapida es localmente estable: D_xF = 0. *)
Lemma w_DxF th : DxF wF wxs th = 0.
Proof.
apply/row_matrixP => i; rewrite rowE row0.
have Hc : Fx wF th = cst (th *m wSx) by [].
have e1 := jacE (Fx wF th) (wxs th) (delta_mx 0 i).
have e2 : 'd (Fx wF th) (wxs th) (delta_mx 0 i) = 0.
  rewrite Hc; exact: (congr1 (fun f => f (delta_mx 0 i)) (diff_cst _ _)).
exact: (etrans e1 e2).
Qed.

Lemma w_fast_stable th a : eigenvalue (map_mx toC (DxF wF wxs th)) a -> `|a| < 1.
Proof.
rewrite w_DxF map_mx0 => /eigenvalueP [v Hv Hv0].
have /eqP : a *: v = 0 by rewrite -Hv mulmx0.
by rewrite scaler_eq0 (negbTE Hv0) orbF => /eqP ->; rewrite normr0 ltr01.
Qed.

(* g_P es el gradiente en theta_P de F_P(x, s) = s (Bp^T x). *)
Lemma w_gP_is_gradient (y : 'rV[R]_1) s0 :
  wgP (y, s0) = (jacobian (mulmxr (wBp^T *m y)) s0 : 'M[R]_(2, 1))^T.
Proof.
rewrite jac_mulmxr trmx_mul trmxK /wgP /=; congr (_ *m _).
by rewrite [y]mx11_scalar tr_scalar_mx.
Qed.

Lemma w_JP th : Jg wxs th piP wgP = wSx *m wBp.
Proof.
rewrite /Jg.
have -> : gbar wxs piP wgP = mulmxr (wSx *m wBp).
  by apply/funext => t; rewrite /gbar /wgP /wxs /= mulmxA.
exact: jac_mulmxr.
Qed.

Lemma w_JE th : Jg wxs th piE wgE = wSx.
Proof.
rewrite /Jg.
have -> : gbar wxs piE wgE = mulmxr wSx.
  by apply/funext => t; rewrite /gbar /wgE /wxs /= mulmx1.
exact: jac_mulmxr.
Qed.

(* En filas, J i j = d gbar_j / d theta_i. Indices: theta_P1 = lshift 1 0, theta_P2 = lshift 1 1,
   theta_E = rshift 2 0. *)
Theorem lema2_J_not_symmetric th :
  (* J_PP no es simetrico: d gbar_P2/d theta_P1 = 1, d gbar_P1/d theta_P2 = 0. *)
  Jg wxs th piP wgP (lshift 1 ord0) (@Ordinal 2 1 isT) = 1 /\
  Jg wxs th piP wgP (lshift 1 (@Ordinal 2 1 isT)) ord0 = 0 /\
  (* J_PE no es la traspuesta de J_EP: d gbar_P1/d theta_E = 0, d gbar_E/d theta_P1 = 1. *)
  Jg wxs th piP wgP (rshift 2 ord0) ord0 = 0 /\
  Jg wxs th piE wgE (lshift 1 ord0) ord0 = 1.
Proof.
rewrite w_JP w_JE.
by rewrite !mxE !big_ord1 !mxE /= ?mul1r ?mulr0 ?mul0r.
Qed.
End Witness.


(* ---- Observacion 6 (no-identificabilidad de A a reglas quietas), desde el Lema 2(i). Con
   Ftil(x; theta) = F(x; theta) + (theta - theta0) K, la capa rapida en theta0 es la misma y
   D_theta xtil* = (D_theta F + K)(I - D_xF)^-1, que recorre todas las matrices con K. ---- *)
Section Obs6.
Variable R : realType.
Variables n m : nat.
Local Notation X := 'rV[R]_n.
Local Notation P := 'rV[R]_m.
Local Notation toC := (real_complex R).

Lemma jac_add a b (f g : 'rV[R]_a -> 'rV[R]_b) x :
  differentiable f x -> differentiable g x ->
  (jacobian (f + g) x : 'M[R]_(a, b)) = jacobian f x + jacobian g x.
Proof.
move=> df dg; apply/row_matrixP => i; rewrite !rowE mulmxDr.
have H := diffD df dg.
have e1 := jacE (f + g) x (delta_mx 0 i).
have e2 := jacE f x (delta_mx 0 i).
have e3 := jacE g x (delta_mx 0 i).
exact: (etrans e1 (etrans (congr1 (fun d => d (delta_mx 0 i)) H) (esym (congr2 +%R e2 e3)))).
Qed.

Lemma jac_affine a b (c : 'rV[R]_a) (K : 'M[R]_(a, b)) x :
  (jacobian (fun t : 'rV[R]_a => (t - c) *m K) x : 'M[R]_(a, b)) = K.
Proof.
have dm : differentiable (mulmxr K) x by apply: linear_differentiable; exact: mulmxr_continuous.
have dc : differentiable (cst (c *m K) : 'rV[R]_a -> 'rV[R]_b) x by exact: differentiable_cst.
have Ef : (fun t : 'rV[R]_a => (t - c) *m K) = mulmxr K - cst (c *m K).
  by apply/funext => t; rewrite /= mulmxBl.
rewrite Ef.
have H := diffB dm dc.
have Hl : 'd (mulmxr K) x = mulmxr K :> ('rV[R]_a -> 'rV[R]_b) by apply: diff_lin; exact: mulmxr_continuous.
apply/row_matrixP => i; rewrite !rowE.
have e1 := jacE (mulmxr K - cst (c *m K)) x (delta_mx 0 i).
apply: (etrans e1); apply: (etrans (congr1 (fun d => d (delta_mx 0 i)) H)).
have e2 := congr1 (fun d => d (delta_mx 0 i)) Hl.
have e3 := congr1 (fun d => d (delta_mx 0 i)) (@diff_cst _ 'rV[R]_a 'rV[R]_b (c *m K) x).
exact: (etrans (congr2 (fun u v => u - v) e2 e3) (subr0 _)).
Qed.

Variables (F : X * P -> X) (K : 'M[R]_(m, n)) (th0 : P).
Definition Ftil (p : X * P) : X := F p + (p.2 - th0) *m K.

(* En theta0 la capa rapida no cambia: punto fijo y toda observacion en theta0, identicos. *)
Lemma ftil_at_th0 x : Ftil (x, th0) = F (x, th0).
Proof. by rewrite /Ftil /= subrr mul0mx addr0. Qed.

Variable xt : P -> X.
Hypotheses (Hfixt : \forall t \near th0, xt t = Ftil (xt t, t))
  (dxt : differentiable xt th0) (dF : differentiable F (xt th0, th0)).

Lemma ftil_differentiable : differentiable Ftil (xt th0, th0).
Proof.
have da : differentiable (fun q : X * P => q.2 *m K - th0 *m K) (xt th0, th0).
  apply: differentiableB; first exact: differentiable_snd_mulmxr.
  exact: differentiable_cst.
have -> : Ftil = F + (fun q : X * P => q.2 *m K - th0 *m K).
  by apply/funext => q; rewrite /Ftil /= mulmxBl.
exact: differentiableD.
Qed.

Lemma obs6_DxF : DxF Ftil xt th0 = DxF F xt th0.
Proof. by rewrite /DxF; congr (jacobian _ _); apply/funext => y; exact: ftil_at_th0. Qed.

Lemma obs6_DtF : DtF Ftil xt th0 = DtF F xt th0 + K.
Proof.
have dFt : differentiable (Ft F xt th0) th0.
  have dp : differentiable (fun t : P => (xt th0, t)) th0 by exact: ex_diff.
  exact: differentiable_comp dp dF.
have da : differentiable (fun t : P => (t - th0) *m K) th0.
  have -> : (fun t : P => (t - th0) *m K) = mulmxr K - cst (th0 *m K).
    by apply/funext => t; rewrite /= mulmxBl.
  apply: differentiableB; last exact: differentiable_cst.
  by apply: linear_differentiable; exact: mulmxr_continuous.
rewrite /DtF.
have -> : Ft Ftil xt th0 = Ft F xt th0 + (fun t : P => (t - th0) *m K) by [].
exact: (etrans (@jac_add _ _ _ _ _ dFt da) (congr1 (fun M => jacobian (Ft F xt th0) th0 + M) (@jac_affine _ _ th0 K th0))).
Qed.

Theorem observacion6 :
  (forall a, eigenvalue (map_mx toC (DxF F xt th0)) a -> `|a| < 1) ->
  (forall x, Ftil (x, th0) = F (x, th0)) /\
  Dxs xt th0 = (DtF F xt th0 + K) *m invmx (1 - DxF F xt th0).
Proof.
move=> Hrho; split; first exact: ftil_at_th0.
have T := @lema2_i R n m Ftil xt th0 Hfixt dxt ftil_differentiable.
move: T => /(_ _) [|_ E].
  move=> a; rewrite obs6_DxF; exact: (Hrho a).
exact: (etrans E (congr2 (fun A B => A *m invmx (1 - B)) obs6_DtF obs6_DxF)).
Qed.
End Obs6.
Arguments Ftil {R n m}. Arguments ftil_at_th0 {R n m}.

(* ... y recorre todas las matrices: K = M (I - D_xF) - D_theta F da M. *)
Lemma observacion6_surjective (R : realType) m n (A : 'M[R]_n) (B : 'M[R]_(m, n)) :
  (1 - A) \in unitmx -> forall M : 'M[R]_(m, n), exists K, (B + K) *m invmx (1 - A) = M.
Proof.
move=> Hu M; exists (M *m (1 - A) - B).
by rewrite addrC subrK mulmxK.
Qed.

(* ... y por eso A no es identificable a reglas quietas. Con Sigma = G S^T (la Proposicion 11(i),
   en filas: S es D_theta x* traspuesta) y A = (Sigma - Sigma^T)/2, dos elecciones de K dan
   S = 0 (A = 0) y S = E_bj (A_ab = G_aj / 2, distinto de 0). *)
Definition obsA (R : realType) m n (G : 'M[R]_(m, n)) (S : 'M[R]_(m, n)) : 'M[R]_m :=
  (2%:R)^-1 *: (G *m S^T - (G *m S^T)^T).
Arguments obsA {R m n}.

Lemma obsA_entry (R : realType) m n (G S : 'M[R]_(m, n)) p q :
  obsA G S p q = (2%:R)^-1 * ((G *m S^T) p q - (G *m S^T) q p).
Proof. by rewrite /obsA; move: (G *m S^T) => M; rewrite !mxE. Qed.

Lemma obs6_sigma_unit (R : realType) m n (G : 'M[R]_(m, n)) (b : 'I_m) (j : 'I_n) p q :
  (G *m (delta_mx b j)^T) p q = G p j * (q == b)%:R.
Proof.
rewrite mxE (bigD1 j) //= big1 ?addr0.
  by move=> k /negbTE Hk; rewrite !mxE Hk andbF mulr0.
by rewrite !mxE eqxx andbT.
Qed.
Arguments obs6_sigma_unit {R m n}.

Theorem obs6_A_not_identifiable (R : realType) m n (Dx : 'M[R]_n) (B G : 'M[R]_(m, n))
    (a b : 'I_m) (j : 'I_n) :
  (1 - Dx) \in unitmx -> G a j != 0 -> a != b ->
  exists K1 K2 : 'M[R]_(m, n),
    obsA G ((B + K1) *m invmx (1 - Dx)) = 0 /\
    obsA G ((B + K2) *m invmx (1 - Dx)) a b != 0.
Proof.
move=> Hu HG Hab.
exists (- B), (delta_mx b j *m (1 - Dx) - B); split.
  by rewrite subrr mul0mx /obsA trmx0 mulmx0 trmx0 subrr scaler0.
rewrite addrC subrK mulmxK // obsA_entry (obs6_sigma_unit G b j a b) (obs6_sigma_unit G b j b a).
rewrite eqxx (negbTE Hab) mulr1 mulr0 subr0.
by rewrite mulf_neq0 // invr_eq0 pnatr_eq0.
Qed.

(* Y con G de rango m (una inversa a derecha H, G H = 1) no se identifica nada de Sigma: cada matriz
   m x m es Sigma para algun K, porque S = (H T)^T da G S^T = T y K = S (1 - Dx) - B la realiza. Asi la
   parte antisimetrica, y con ella el regimen, puede ser cualquiera con la misma observacion. Sin el
   rango no vale: si G anula una direccion, Sigma no la alcanza (el contraejemplo triangular). *)
Theorem obs6_sigma_surjective (R : realType) m n (Dx : 'M[R]_n) (B G : 'M[R]_(m, n))
    (H : 'M[R]_(n, m)) :
  (1 - Dx) \in unitmx -> G *m H = 1%:M ->
  forall T : 'M[R]_m, exists K : 'M[R]_(m, n), G *m ((B + K) *m invmx (1 - Dx))^T = T.
Proof.
move=> Hu HG T.
exists ((H *m T)^T *m (1 - Dx) - B).
by rewrite addrC subrK mulmxK // trmxK mulmxA HG mul1mx.
Qed.

Corollary obs6_any_rotation (R : realType) m n (Dx : 'M[R]_n) (B G : 'M[R]_(m, n))
    (H : 'M[R]_(n, m)) (Astar : 'M[R]_m) :
  (1 - Dx) \in unitmx -> G *m H = 1%:M -> Astar^T = - Astar ->
  exists K : 'M[R]_(m, n), obsA G ((B + K) *m invmx (1 - Dx)) = Astar.
Proof.
move=> Hu HG HA.
have [K HK] := @obs6_sigma_surjective R m n Dx B G H Hu HG Astar.
exists K; rewrite /obsA HK HA opprK; apply/matrixP=> i j; rewrite !mxE.
have h2 : (2%:R : R) != 0 by rewrite pnatr_eq0.
have E : Astar i j + Astar i j = 2%:R * Astar i j by rewrite mulr_natl mulr2n.
by rewrite E mulKf.
Qed.

(* La Observacion 6 entera, en un solo nucleo: con G_aj distinto de 0 y dos coordenadas de regla
   a, b, hay K1 y K2 tales que cualquier rama C^1 de Ftil_K1 y de Ftil_K2 por el mismo equilibrio
   x0 tiene A = 0 en un caso y A_ab distinto de 0 en el otro, con la misma observacion en theta0. *)
Theorem observacion6_full (R : realType) n m (F : 'rV[R]_n * 'rV[R]_m -> 'rV[R]_n)
    (th0 : 'rV[R]_m) (x0 : 'rV[R]_n) (G : 'M[R]_(m, n)) (a b : 'I_m) (j : 'I_n) :
  (forall c, eigenvalue (map_mx (real_complex R) (jacobian (fun y : 'rV[R]_n => F (y, th0)) x0)) c ->
     `|c| < 1) ->
  differentiable F (x0, th0) -> G a j != 0 -> a != b ->
  exists K1 K2 : 'M[R]_(m, n),
    (forall x, Ftil F K1 th0 (x, th0) = F (x, th0)) /\ (forall x, Ftil F K2 th0 (x, th0) = F (x, th0)) /\
    forall xt1 xt2 : 'rV[R]_m -> 'rV[R]_n,
    xt1 th0 = x0 -> xt2 th0 = x0 ->
    (\forall t \near th0, xt1 t = Ftil F K1 th0 (xt1 t, t)) -> differentiable xt1 th0 ->
    (\forall t \near th0, xt2 t = Ftil F K2 th0 (xt2 t, t)) -> differentiable xt2 th0 ->
    obsA G (Dxs xt1 th0) = 0 /\ obsA G (Dxs xt2 th0) a b != 0.
Proof.
move=> Hrho dF HG Hab.
pose D : 'M[R]_n := jacobian (fun y : 'rV[R]_n => F (y, th0)) x0.
pose Bm : 'M[R]_(m, n) := jacobian (fun t : 'rV[R]_m => F (x0, t)) th0.
have Hu : (1 - D) \in unitmx := @unit_of_rho_lt1 R _ _ Hrho.
have [K1 [K2 [H1 H2]]] := @obs6_A_not_identifiable R m n D Bm G a b j Hu HG Hab.
exists K1, K2; split; [exact: ftil_at_th0 | split; first exact: ftil_at_th0].
have one : forall K (xt : 'rV[R]_m -> 'rV[R]_n), xt th0 = x0 ->
    (\forall t \near th0, xt t = Ftil F K th0 (xt t, t)) -> differentiable xt th0 ->
    Dxs xt th0 = (Bm + K) *m invmx (1 - D).
  move=> K xt e hf d.
  have dF1 : differentiable F (xt th0, th0) by rewrite e.
  have ED : DxF F xt th0 = D by rewrite /DxF /Fx e.
  have EB : DtF F xt th0 = Bm by rewrite /DtF /Ft e.
  move: (@observacion6 R n m F K th0 xt hf d dF1) => /(_ _) [|_ S].
    by move=> c; rewrite ED; exact: (Hrho c).
  exact: (etrans S (congr2 (fun A B => (A + K) *m invmx (1 - B)) EB ED)).
move=> xt1 xt2 e1 e2 hf1 d1 hf2 d2; split.
  by rewrite (one K1 xt1 e1 hf1 d1); exact: H1.
by rewrite (one K2 xt2 e2 hf2 d2); exact: H2.
Qed.
