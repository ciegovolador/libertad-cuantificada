(** * La contraccion uniforme da la rama C^1, sin funcion implicita; la Observacion 6 entera

    La Observacion 6 supone «F contraccion uniforme en x»; para aplicar el Lema 2(i) a
    Ftil = F + (theta - theta0) K hace falta una rama de puntos fijos de Ftil, diferenciable en
    theta0. La ruta clasica es la funcion implicita; aca no hace falta.

    La norma: el enunciado no la nombra, asi que la contraccion se toma en una nu cualquiera,
    subaditiva y homogenea, con a |u| <= nu u <= b |u| frente a la norma del maximo de mathcomp
    ([maxnorm_is_nu]: la del maximo es el caso a = b = 1).

    - [nu_diff_bound]: si f contrae en nu, su diferencial tambien: nu('d f x y) <= c nu(y).
    - [contraction_unit]: por eso I - D_xF es invertible (un punto fijo de D_xF tendria
      nu(y) <= c nu(y)); no hace falta rho(D_xF) < 1 aparte.
    - [contraction_fixed_exists], [contraction_fixed_unique]: el punto fijo de F(.; t) existe y es
      unico. Existencia sin completitud: la nu-bola de radio nu(g 0)/(1 - c) es invariante y
      compacta ([nu_ball_closed], bounded_closed_compact), y el minimo de nu(g x - x) sobre ella
      es cero, porque nu(g(g p) - g p) <= c nu(g p - p).
    - [branch_lipschitz]: la rama es lipschitziana: (1 - c) nu(Delta) <= nu(F(x0; th+h) - F(x0; th)).
    - [contraction_branch_differentiable]: la rama es diferenciable, con
      D_theta x* = D_theta F (I - D_xF)^-1: Delta (I - D_xF) = h D_theta F + r con r = o(h).
    - [observacion6_contraction]: la Observacion 6 bajo su propia hipotesis. Hay K1, K2 y ramas
      de Ftil_K1, Ftil_K2 (construidas, no supuestas) por el mismo equilibrio x0, con la misma
      observacion en theta0, y A = 0 en una, A_ab distinto de 0 en la otra.

    Trampas, registradas en el skill attack-coq-gap (paso 2l): la norma de un par pide
    [From mathcomp Require Import prodnormedzmodule]; el filtro de vecindades de una matriz no
    se infiere en nearW ni en cvgrPdist_le (usar nbhs_ballP); y linearZ_LR para la escala de un
    'd generalizado.

    Axiomas: los de mathcomp-analysis (boolp), como el Lema 2. *)

From HB Require Import structures.
From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice fintype finfun bigop order ssralg ssrnum matrix mxalgebra mxpoly.
From mathcomp Require Import boolp classical_sets functions reals topology normedtype derive landau.
From mathcomp.real_closed Require Import complex.
From mathcomp Require Import prodnormedzmodule lra ring.
Require Import Libertad.Lema2EquilibriumSensitivity.
Import Order.TTheory GRing.Theory Num.Theory.
Import numFieldTopology.Exports numFieldNormedType.Exports.
Local Open Scope ring_scope.
Local Open Scope classical_set_scope.

(* ---- Una norma nu sobre el estado, equivalente a la del maximo: a |u| <= nu u <= b |u|. ---- *)
Section Nu.
Variable R : realType.
Variable n : nat.
Local Notation X := 'rV[R]_n.
Variable nu : X -> R.
Hypotheses (nu_add : forall u v, nu (u + v) <= nu u + nu v)
  (nu_scale : forall (k : R) u, nu (k *: u) = `|k| * nu u).
Variables a b : R.
Hypotheses (a0 : 0 < a) (b0 : 0 < b)
  (nu_lo : forall u, a * `|u| <= nu u) (nu_hi : forall u, nu u <= b * `|u|).

Lemma nu_ge0 u : 0 <= nu u.
Proof. by apply: le_trans (nu_lo u); apply: mulr_ge0 (ltW a0) (normr_ge0 u). Qed.

Lemma nu_opp u : nu (- u) = nu u.
Proof. by rewrite -scaleN1r nu_scale normrN normr1 mul1r. Qed.

(* Una f que contrae en nu tiene diferencial que contrae en nu. *)
Lemma nu_diff_bound (f : X -> X) x c : 0 <= c -> differentiable f x ->
  (forall u v, nu (f u - f v) <= c * nu (u - v)) -> forall y, nu ('d f x y) <= c * nu y.
Proof.
move=> c0 df Hc y.
have Ho := diff_locally df.
move/eqaddoP: Ho; move: ('d f x) => d Ho.
apply/ler_addgt0Pr => e e0.
pose ny := `|y|.
have ny0 : 0 <= ny := normr_ge0 y.
have bny : 0 < b * (ny + 1) by apply: mulr_gt0 => //; lra.
pose eps := e / (b * (ny + 1)).
have eps0 : 0 < eps by apply: divr_gt0.
have /nbhs_ballP [r r0 Hr] := Ho eps eps0.
pose s := r / (2 * (ny + 1)).
have s0 : 0 < s by apply: divr_gt0 => //; lra.
have Hsb : ball (0 : X) r (s *: y).
  rewrite -ball_normE /ball_ /= sub0r normrN normrZ gtr0_norm //.
  have -> : s * `|y| = r * (ny / (2 * (ny + 1))) by rewrite /s /ny mulrAC mulrA.
  have : ny / (2 * (ny + 1)) < 1.
    by rewrite ltr_pdivrMr; lra.
  move=> h; have := mulr_gt0 r0 (ltr01 : (0 : R) < 1); nra.
have P := Hr _ Hsb.
have E : (f \o shift x - (cst (f x) + d)) (s *: y) = f (s *: y + x) - (f x + d (s *: y)) by [].
rewrite E normrZ gtr0_norm // in P.
have Hd : d (s *: y) = s *: d y by rewrite linearZ_LR.
have h1 : nu (d (s *: y)) <= nu (f (s *: y + x) - f x) + nu (d (s *: y) - (f (s *: y + x) - f x)).
  by have := nu_add (f (s *: y + x) - f x) (d (s *: y) - (f (s *: y + x) - f x)); rewrite addrC subrK.
have h2 : nu (f (s *: y + x) - f x) <= c * (s * nu y).
  by have := Hc (s *: y + x) x; rewrite addrK nu_scale gtr0_norm.
have E2 : `|d (s *: y) - (f (s *: y + x) - f x)| = `|f (s *: y + x) - (f x + d (s *: y))|.
  by rewrite -normrN opprB opprD addrA.
have h3 : nu (d (s *: y) - (f (s *: y + x) - f x)) <= b * (eps * (s * ny)).
  apply: (le_trans (nu_hi _)); rewrite E2; apply: ler_wpM2l; [exact: ltW | exact: P].
have h4 : nu (d (s *: y)) = s * nu (d y) by rewrite Hd nu_scale gtr0_norm.
have Hs : s * nu (d y) <= s * (c * nu y + b * eps * ny).
  have := le_trans h1 (lerD h2 h3); rewrite h4; lra.
rewrite ler_pM2l // in Hs.
have He : eps * (b * (ny + 1)) = e by rewrite /eps divfK // gt_eqF.
have := mulr_gt0 eps0 b0; lra.
Qed.

(* ---- La contraccion uniforme en x, en la norma nu. ---- *)
Variable m : nat.
Local Notation P := 'rV[R]_m.
Variables (F : X * P -> X) (c : R).
Hypotheses (c0 : 0 <= c) (c1 : c < 1)
  (Hc : forall x y t, nu (F (x, t) - F (y, t)) <= c * nu (x - y)).

(* I - D_xF es invertible: un punto fijo de D_xF tendria nu(y) <= c nu(y). *)
Lemma contraction_unit (xs : P -> X) (th : P) :
  differentiable F (xs th, th) -> (1 - DxF F xs th) \in unitmx.
Proof.
move=> dF.
have dp : differentiable (fun z : X => (z, th)) (xs th) by exact: ex_diff.
have dFx : differentiable (Fx F th) (xs th) := differentiable_comp dp dF.
have Hb := @nu_diff_bound (Fx F th) (xs th) c c0 dFx (fun u v => Hc u v th).
rewrite -row_free_unit -kermx_eq0; apply: contraT => /rowV0Pn [v /sub_kermxP Hv Hv0].
have Ev : v = 'd (Fx F th) (xs th) v.
  move: Hv; rewrite mulmxBr mulmx1 => /eqP; rewrite subr_eq0 => /eqP Hv.
  exact: (etrans Hv (jacE (Fx F th) (xs th) v)).
have Hvv : nu v <= c * nu v by rewrite {1}Ev; exact: Hb.
have nv0 := nu_ge0 v.
have nv : nu v <= 0.
  have h : (1 - c) * nu v <= 0 by lra.
  by rewrite pmulr_rle0 ?subr_gt0 in h.
have : a * `|v| <= 0 := le_trans (nu_lo v) nv.
rewrite pmulr_rle0 // normr_le0 => /eqP Hv0'.
by rewrite Hv0' eqxx in Hv0.
Qed.

Lemma ball0E (V : normedModType R) (d : R) (q : V) : ball (0 : V) d q <-> `|q| < d.
Proof. by rewrite -ball_normE /ball_ /= sub0r normrN. Qed.

Let XP : normedModType R := (X * P)%type.

Lemma pnorm_le (u : X) (h : P) : `|((u, h) : XP)| <= `|u| + `|h|.
Proof.
rewrite prod_normE /= ge_max; apply/andP; split.
  by rewrite lerDl normr_ge0.
by rewrite lerDr normr_ge0.
Qed.

Lemma pnorm0 (h : P) : `|(((0 : X), h) : XP)| = `|h|.
Proof. by rewrite prod_normE /= normr0 max_r ?normr_ge0. Qed.

(* La diferencial de F en el punto, en matrices. *)
Lemma dF_rows (xs : P -> X) (th : P) (dF : differentiable F (xs th, th)) y h :
  'd F (xs th, th) (y, h) = y *m DxF F xs th + h *m DtF F xs th.
Proof.
have E := @dF_split R n m F xs th dF y h.
exact: (etrans E (esym (congr2 +%R (jacE (Fx F th) (xs th) y) (jacE (Ft F xs th) th h)))).
Qed.

(* (A): la rama es lipschitziana en th. *)
Lemma branch_lipschitz (xs : P -> X) (th : P) :
  (forall t, xs t = F (xs t, t)) -> differentiable F (xs th, th) ->
  exists2 M, 0 < M & \forall h \near (0 : P), `|xs (h + th) - xs th| <= M * `|h|.
Proof.
move=> Hfix dF.
have HD := @dF_rows xs th dF.
have Ho := diff_locally dF; move/eqaddoP: Ho; move: ('d F (xs th, th)) HD => D HD Ho.
have cB : continuous (mulmxr (DtF F xs th) : P -> X) := @mulmxr_continuous R 1 m n (DtF F xs th).
have [kB kB0 HkB] := @linear_lipschitz _ _ _ (mulmxr (DtF F xs th)) cB.
have /nbhs_ballP [d1 d10 Hd1] := Ho 1 ltr01.
have c1' : 0 < 1 - c by rewrite subr_gt0.
have ac : 0 < a * (1 - c) by apply: mulr_gt0.
have kB1 : 0 < kB + 1 by apply: addr_gt0.
exists (b * (kB + 1) / (a * (1 - c))).
  by apply: divr_gt0 => //; apply: mulr_gt0.
apply/nbhs_ballP; exists d1 => // h /ball0E Hh.
have Hq : ball (0 : X * P) d1 ((0 : X), h) by apply/ball0E; rewrite pnorm0.
have P1 := Hd1 _ Hq.
have E1 : (F \o shift (xs th, th) - (cst (F (xs th, th)) + D)) ((0 : X), h)
    = F (xs th, h + th) - (F (xs th, th) + h *m DtF F xs th).
  change (F (((0 : X), h) + (xs th, th)) - (F (xs th, th) + D ((0 : X), h))
    = F (xs th, h + th) - (F (xs th, th) + h *m DtF F xs th)).
  have Ep : ((0 : X), h) + (xs th, th) = (xs th, h + th).
    by apply: injective_projections => /=; rewrite ?add0r.
  by rewrite Ep HD mul0mx add0r.
rewrite E1 pnorm0 mul1r in P1.
have Hf : `|F (xs th, h + th) - F (xs th, th)| <= (kB + 1) * `|h|.
  have T := ler_normD (F (xs th, h + th) - (F (xs th, th) + h *m DtF F xs th)) (h *m DtF F xs th).
  have E3 : F (xs th, h + th) - (F (xs th, th) + h *m DtF F xs th) + h *m DtF F xs th
            = F (xs th, h + th) - F (xs th, th) by rewrite opprD addrA subrK.
  rewrite E3 in T; have HB := HkB h; rewrite /= in HB; lra.
pose Dl := xs (h + th) - xs th.
have Hnu : nu Dl <= c * nu Dl + b * ((kB + 1) * `|h|).
  have E2 : Dl = (F (xs (h + th), h + th) - F (xs th, h + th)) + (F (xs th, h + th) - F (xs th, th)).
    by rewrite /Dl {1}(Hfix (h + th)) {1}(Hfix th) [RHS]addrA subrK.
  rewrite {1}E2; apply: (le_trans (nu_add _ _)); apply: lerD.
    by have := Hc (xs (h + th)) (xs th) (h + th).
  apply: (le_trans (nu_hi _)); apply: ler_wpM2l; [exact: ltW | exact: Hf].
have Hlo := nu_lo Dl.
have nDl := normr_ge0 Dl.
have h1 : (1 - c) * nu Dl <= b * ((kB + 1) * `|h|) by lra.
have h2 : (1 - c) * (a * `|Dl|) <= (1 - c) * nu Dl := ler_wpM2l (ltW c1') Hlo.
have key : `|Dl| * (a * (1 - c)) <= b * ((kB + 1) * `|h|) by lra.
rewrite mulrAC ler_pdivlMr //; lra.
Qed.

(* (B): la rama de puntos fijos de una contraccion uniforme es diferenciable, con
   D_theta x* = D_theta F (I - D_xF)^-1. Sin funcion implicita: (A) y la expansion de F. *)
Theorem contraction_branch_differentiable (xs : P -> X) (th : P) :
  (forall t, xs t = F (xs t, t)) -> differentiable F (xs th, th) -> differentiable xs th.
Proof.
move=> Hfix dF.
have Hu := @contraction_unit xs th dF.
pose S := DtF F xs th *m invmx (1 - DxF F xs th).
have Lc : continuous (mulmxr S : P -> X) := @mulmxr_continuous R 1 m n S.
suff Hexp : xs \o shift th = cst (xs th) + mulmxr S +o_ (0 : P) id.
  apply/diff_locallyP; have Hd := diff_unique Lc Hexp.
  rewrite Hd; split; [exact: Lc | exact: Hexp].
apply/eqaddoP => eps eps0.
have [M M0 HM] := @branch_lipschitz xs th Hfix dF.
have HD := @dF_rows xs th dF.
have Ho := diff_locally dF; move/eqaddoP: Ho; move: ('d F (xs th, th)) HD => D HD Ho.
pose Mi := invmx (1 - DxF F xs th).
have cMi : continuous (mulmxr Mi : X -> X) := @mulmxr_continuous R 1 n n Mi.
have [kI kI0 HkI] := @linear_lipschitz _ _ _ (mulmxr Mi) cMi.
have M1 : 0 < M + 1 by apply: addr_gt0.
have kM : 0 < kI * (M + 1) by apply: mulr_gt0.
pose e2 := eps / (kI * (M + 1)).
have e20 : 0 < e2 by apply: divr_gt0.
have /nbhs_ballP [d2 d20 Hd2] := Ho e2 e20.
have Hsmall : \forall h \near (0 : P), `|h| < d2 / (M + 1).
  apply/nbhs_ballP; exists (d2 / (M + 1)); first exact: divr_gt0.
  by move=> h /ball0E.
apply: filterS2 HM Hsmall => h HMh Hsh.
pose Dl := xs (h + th) - xs th.
have Hq : ball (0 : XP) d2 ((Dl, h) : XP).
  apply/ball0E; apply: (le_lt_trans (pnorm_le _ _)).
  have : `|h| * (M + 1) < d2 by rewrite -ltr_pdivlMr.
  have := normr_ge0 h; rewrite /Dl; lra.
have P2 := Hd2 _ Hq.
have Ep : ((Dl, h) : XP) + (xs th, th) = (xs (h + th), h + th).
  by apply: injective_projections => /=; rewrite /Dl ?subrK.
have E : (F \o shift (xs th, th) - (cst (F (xs th, th)) + D)) (Dl, h)
    = F ((Dl, h) + (xs th, th)) - (F (xs th, th) + D (Dl, h)) by [].
rewrite E Ep HD -(Hfix (h + th)) -(Hfix th) in P2.
have Ealg : xs (h + th) - (xs th + (Dl *m DxF F xs th + h *m DtF F xs th))
    = Dl - Dl *m DxF F xs th - h *m DtF F xs th by rewrite !opprD !addrA.
rewrite Ealg in P2.
pose r := Dl - Dl *m DxF F xs th - h *m DtF F xs th.
have Er : Dl *m (1 - DxF F xs th) = h *m DtF F xs th + r.
  by rewrite /r mulmxBr mulmx1 [RHS]addrC subrK.
have EDl : Dl = h *m S + r *m Mi.
  by rewrite -{1}(mulmxK Hu Dl) Er mulmxDl /S /Mi mulmxA.
have EG : (xs \o shift th - (cst (xs th) + mulmxr S)) h = Dl - h *m S.
  have -> : (xs \o shift th - (cst (xs th) + mulmxr S)) h = xs (h + th) - (xs th + h *m S) by [].
  by rewrite opprD addrA.
have Er2 : Dl - h *m S = r *m Mi by rewrite {1}EDl addrC addKr.
rewrite /id EG Er2.
have HI := HkI r; rewrite /= in HI.
have Hr : `|r| <= e2 * `|((Dl, h) : XP)| by exact: P2.
have Hp := pnorm_le Dl h.
have Hr2 : `|r| <= e2 * ((M + 1) * `|h|).
  apply: (le_trans Hr); apply: ler_wpM2l; first exact: ltW.
  by apply: (le_trans Hp); rewrite /Dl; lra.
have He : e2 * (kI * (M + 1)) = eps by rewrite /e2 divfK // gt_eqF.
have Hk : kI * `|r| <= kI * (e2 * ((M + 1) * `|h|)) by apply: ler_wpM2l; [exact: ltW | exact: Hr2].
have He' : kI * (e2 * ((M + 1) * `|h|)) = eps * `|h| by rewrite -He; ring.
by apply: (le_trans HI); rewrite -He'.
Qed.

(* ---- Existencia de los puntos fijos: minimizar nu(g x - x) sobre una nu-bola invariante. ---- *)
Lemma nu_lip u v : nu u - nu v <= b * `|u - v|.
Proof.
have := nu_add (u - v) v; rewrite subrK => h.
have := nu_hi (u - v); lra.
Qed.

Lemma nu_continuous : continuous nu.
Proof.
move=> x A /nbhs_ballP [e e0 eA]; apply/nbhs_ballP.
exists (e / b) => [|y]; first exact: divr_gt0.
rewrite -ball_normE /ball_ /= => Hy; apply: eA.
rewrite -ball_normE /ball_ /=.
have h1 := nu_lip x y; have h2 := nu_lip y x.
rewrite -normrN opprB in h2.
have hb : b * `|x - y| < e by rewrite -ltr_pdivlMl // mulrC.
rewrite ltr_norml; apply/andP; split; lra.
Qed.


Lemma nu0 : nu 0 = 0.
Proof. by rewrite -(scale0r (0 : X)) nu_scale normr0 mul0r. Qed.

Lemma nu_ball_closed rho : closed [set x : X | nu x <= rho].
Proof.
move=> x Hx; apply/ler_addgt0Pr => e e0.
have [y [/= Ky Hy]] := Hx _ (nbhsx_ballx x (e / b) (divr_gt0 e0 b0)).
move: Hy; rewrite -ball_normE /ball_ /= => Hy.
have hb : b * `|x - y| < e by rewrite -ltr_pdivlMl // mulrC.
have := nu_lip x y; lra.
Qed.

Lemma lip_continuous (f : X -> X) k : 0 < k ->
  (forall x y, `|f x - f y| <= k * `|x - y|) -> continuous f.
Proof.
move=> k0 Hf x A /nbhs_ballP [e e0 eA]; apply/nbhs_ballP.
exists (e / k) => [|y]; first exact: divr_gt0.
rewrite -ball_normE /ball_ /= => Hy; apply: eA.
rewrite -ball_normE /ball_ /=.
have hk : k * `|x - y| < e by rewrite -ltr_pdivlMl // mulrC.
exact: (le_lt_trans (Hf x y) hk).
Qed.

Lemma contraction_fixed_unique t x y : x = F (x, t) -> y = F (y, t) -> x = y.
Proof.
move=> Hx Hy; apply/eqP; rewrite -subr_eq0 -normr_eq0 eq_le normr_ge0 andbT.
have H : nu (x - y) <= c * nu (x - y) by rewrite {1}Hx {1}Hy; exact: Hc.
have nv0 := nu_ge0 (x - y).
have h : (1 - c) * nu (x - y) <= 0 by lra.
rewrite pmulr_rle0 ?subr_gt0 // in h.
have := le_trans (nu_lo (x - y)) h.
by rewrite pmulr_rle0.
Qed.

Lemma contraction_fixed_exists t : exists x, x = F (x, t).
Proof.
pose g := fun x : X => F (x, t).
have c1' : 0 < 1 - c by rewrite subr_gt0.
pose rho := nu (g 0) / (1 - c).
have Hr : rho * (1 - c) = nu (g 0) by rewrite /rho divfK // gt_eqF.
pose K := [set x : X | nu x <= rho].
have Kinv : forall x, K x -> K (g x).
  move=> x Kx; rewrite /K /=.
  have h1 := Hc x 0 t; rewrite subr0 in h1.
  have h2 := nu_add (g x - g 0) (g 0); rewrite subrK in h2.
  have h3 : c * nu x <= c * rho := ler_wpM2l c0 Kx.
  rewrite /g in h2 h1 Hr *; lra.
have K0 : K 0 by rewrite /K /= nu0 /rho; apply: divr_ge0; [exact: nu_ge0 | exact: ltW].
have cK : compact K.
  apply: bounded_closed_compact; last exact: nu_ball_closed.
  exists (rho / a); split; first exact: num_real.
  move=> M HM x Kx /=.
  have h1 := nu_lo x; rewrite /K /= in Kx.
  have : `|x| <= rho / a by rewrite ler_pdivlMr // mulrC; exact: le_trans h1 Kx.
  move=> h; exact: le_trans h (ltW HM).
have gc : continuous g.
  apply: (@lip_continuous g (c * b / a + 1)).
    by apply: ltr_wpDl; [apply: divr_ge0; [apply: mulr_ge0 => //; exact: ltW | exact: ltW] | exact: ltr01].
  move=> x y.
  have h1 := nu_lo (g x - g y); have h2 := Hc x y t; have h3 := nu_hi (x - y).
  have h4 : c * nu (x - y) <= c * (b * `|x - y|) := ler_wpM2l c0 h3.
  have h5 : a * `|g x - g y| <= c * (b * `|x - y|) by rewrite /g; lra.
  have h6 : `|g x - g y| <= c * b / a * `|x - y|.
    rewrite mulrAC ler_pdivlMr // mulrC; lra.
  have := normr_ge0 (x - y); lra.
have phic : continuous (fun x => nu (g x - x)).
  move=> x; apply: (@continuous_comp _ _ _ (fun x => g x - x) nu x).
    by apply: continuousB; [exact: gc | exact: cvg_id].
  exact: nu_continuous.
have [p pK pmin] := EVT_min_rV (ex_intro _ 0 K0) cK (continuous_subspaceT phic).
exists p.
have pK' : K p by rewrite inE in pK.
have gpK : g p \in K by rewrite inE; exact: Kinv.
have Hm := pmin _ gpK.
have Hc' : nu (g (g p) - g p) <= c * nu (g p - p) := Hc (g p) p t.
have nv0 := nu_ge0 (g p - p).
have h : (1 - c) * nu (g p - p) <= 0 by lra.
rewrite pmulr_rle0 // in h.
have := le_trans (nu_lo (g p - p)) h.
rewrite pmulr_rle0 // normr_le0 subr_eq0 => /eqP.
by rewrite /g => ->.
Qed.
End Nu.

(* ---- La Observacion 6 bajo su propia hipotesis: F contraccion uniforme en x, en una norma nu
   cualquiera equivalente a la del maximo. Las ramas de Ftil existen (minimizador), son unicas
   y diferenciables en theta0 (sin funcion implicita), y la conclusion es la de observacion6_full. *)
Section Obs6Contraction.
Variable R : realType.
Variables n m : nat.
Local Notation X := 'rV[R]_n.
Local Notation P := 'rV[R]_m.
Variable nu : X -> R.
Hypotheses (nu_add : forall u v, nu (u + v) <= nu u + nu v)
  (nu_scale : forall (k : R) u, nu (k *: u) = `|k| * nu u).
Variables a b : R.
Hypotheses (a0 : 0 < a) (b0 : 0 < b)
  (nu_lo : forall u, a * `|u| <= nu u) (nu_hi : forall u, nu u <= b * `|u|).
Variables (F : X * P -> X) (c : R).
Hypotheses (c0 : 0 <= c) (c1 : c < 1)
  (Hc : forall x y t, nu (F (x, t) - F (y, t)) <= c * nu (x - y)).
Variable th0 : P.

Lemma ftil_contraction K x y t :
  nu (Ftil F K th0 (x, t) - Ftil F K th0 (y, t)) <= c * nu (x - y).
Proof. by rewrite /Ftil /= opprD addrACA subrr addr0; exact: Hc. Qed.

Theorem observacion6_contraction (x0 : X) (G : 'M[R]_(m, n)) (i1 i2 : 'I_m) (j : 'I_n) :
  x0 = F (x0, th0) -> differentiable F (x0, th0) -> G i1 j != 0 -> i1 != i2 ->
  exists K1 K2 : 'M[R]_(m, n), exists xt1 xt2 : P -> X,
    ((forall t, xt1 t = Ftil F K1 th0 (xt1 t, t)) /\ (forall t, xt2 t = Ftil F K2 th0 (xt2 t, t))) /\
    (xt1 th0 = x0 /\ xt2 th0 = x0) /\
    ((forall x, Ftil F K1 th0 (x, th0) = F (x, th0)) /\ (forall x, Ftil F K2 th0 (x, th0) = F (x, th0))) /\
    (obsA G (Dxs xt1 th0) = 0 /\ obsA G (Dxs xt2 th0) i1 i2 != 0).
Proof.
move=> Hx0 dF HG Hab.
pose D := DxF F (fun _ : P => x0) th0.
pose Bm := DtF F (fun _ : P => x0) th0.
have Hu : (1 - D) \in unitmx :=
  @contraction_unit R n nu nu_add nu_scale a b a0 b0 nu_lo nu_hi m F c c0 c1 Hc (fun _ => x0) th0 dF.
have [K1 [K2 [H1 H2]]] := @obs6_A_not_identifiable R m n D Bm G i1 i2 j Hu HG Hab.
have branch : forall K, exists xt : P -> X,
    (forall t, xt t = Ftil F K th0 (xt t, t)) /\ xt th0 = x0.
  move=> K.
  have Hex := @contraction_fixed_exists R n nu nu_add nu_scale a b a0 b0 nu_lo nu_hi m
    (Ftil F K th0) c c0 c1 (ftil_contraction K).
  exists (fun t => projT1 (cid (Hex t))); split.
    by move=> t; exact: (projT2 (cid (Hex t))).
  apply: (@contraction_fixed_unique R n nu a a0 nu_lo m
    (Ftil F K th0) c c1 (ftil_contraction K) th0).
    exact: (projT2 (cid (Hex th0))).
  by rewrite ftil_at_th0.
have one : forall K (xt : P -> X), (forall t, xt t = Ftil F K th0 (xt t, t)) -> xt th0 = x0 ->
    Dxs xt th0 = (Bm + K) *m invmx (1 - D).
  move=> K xt Hfix e.
  have dF1 : differentiable F (xt th0, th0) by rewrite e.
  have dFt := @ftil_differentiable R n m F K th0 xt dF1.
  have dxt : differentiable xt th0 :=
    @contraction_branch_differentiable R n nu nu_add nu_scale a b a0 b0 nu_lo nu_hi m
      (Ftil F K th0) c c0 c1 (ftil_contraction K) xt th0 Hfix dFt.
  have Hnear : \forall t \near th0, xt t = Ftil F K th0 (xt t, t) by apply/nbhs_ballP; exists 1 => [|t _]; [exact: ltr01 | exact: Hfix].
  have Id := @lema2_identity R n m (Ftil F K th0) xt th0 Hnear dxt dFt.
  have ED : DxF (Ftil F K th0) xt th0 = D by rewrite obs6_DxF /DxF /Fx e.
  have EB : DtF (Ftil F K th0) xt th0 = Bm + K by rewrite (@obs6_DtF R n m F K th0 xt dF1) /DtF /Ft e.
  have Hu' : (1 - DxF (Ftil F K th0) xt th0) \in unitmx by rewrite ED.
  have S := @solve_fixed_identity R m n _ _ _ Id Hu'.
  exact: (etrans S (congr2 (fun A B => A *m invmx (1 - B)) EB ED)).
have [xt1 [Hf1 e1]] := branch K1.
have [xt2 [Hf2 e2]] := branch K2.
exists K1, K2, xt1, xt2; split; first by split.
split; first by split.
split; first by split; exact: ftil_at_th0.
split.
  by rewrite (one K1 xt1 Hf1 e1); exact: H1.
by rewrite (one K2 xt2 Hf2 e2); exact: H2.
Qed.
End Obs6Contraction.

(* La norma del maximo misma cumple las hipotesis sobre nu, con a = b = 1: la contraccion en la
   norma de mathcomp es un caso particular. *)
Lemma maxnorm_is_nu (R : realType) n :
  [/\ forall u v : 'rV[R]_n, `|u + v| <= `|u| + `|v|,
      forall (k : R) (u : 'rV[R]_n), `|k *: u| = `|k| * `|u|,
      forall u : 'rV[R]_n, 1 * `|u| <= `|u| &
      forall u : 'rV[R]_n, `|u| <= 1 * `|u|].
Proof. by split => [u v|k u|u|u]; rewrite ?mul1r ?ler_normD ?normrZ. Qed.
