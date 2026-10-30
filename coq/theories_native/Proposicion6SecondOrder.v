(** * Proposicion 6(ii): la condicion de segundo orden, en dimension n

    La fila del Apendice O dejaba la Proposicion 6 en parcial porque la condicion de segundo
    orden estaba mecanizada solo para reglas escalares, y en dimension general «pide Taylor
    multivariado». No lo pide: basta Taylor de UNA variable a lo largo del segmento, dos veces
    el valor medio (MVT de mathcomp-analysis), y una cota uniforme que da la compacidad de la
    esfera.

    Para un jugador X, con el estado congelado en xstar(thetastar) (lo miope), f(theta_X) =
    F_X(xstar(thetastar); theta_X), su gradiente g (con 'd f t h = g(t) . h, [inp]) y su Hessiano H
    (el jacobiano de g), en una bola alrededor de thetastar:

    - [pd_uniform]: H(thetastar) definida positiva => lam |h|^2 <= h H h^T con lam > 0 (minimo de la
      forma sobre la esfera unidad, compacta: [annulus_closed], bounded_closed_compact).
    - [qf_bound]: |h E h^T| <= n^2 |E| |h|^2, asi que la continuidad de H en thetastar conserva la
      mitad de lam cerca de thetastar.
    - [seg_phi_derive], [seg_psi_derive]: con phi(s) = f(thetastar + s h), phi' = psi = g(thetastar + s h) . h y
      psi' = h H(thetastar + s h) h^T ([line_is_derive]).
    - [proposicion6_ii_second_order_n]: g(thetastar) = 0 y H(thetastar) definida positiva dan un minimo
      local ESTRICTO: f(thetastar + h) - f(thetastar) = psi(x1) = x1 h H h^T > 0 para h chico, no nulo.

    Aplicado a cada jugador, es el Nash local miope estricto del enunciado (la condicion de
    segundo orden del equilibrio de Nash diferencial en su version miope).

    Axiomas: los de mathcomp-analysis (boolp). *)

From HB Require Import structures.
From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice fintype finfun bigop order ssralg ssrnum matrix mxalgebra mxpoly.
From mathcomp Require Import boolp classical_sets functions reals topology normedtype derive landau interval set_interval.
From mathcomp.real_closed Require Import complex.
From mathcomp Require Import prodnormedzmodule lra ring.
Require Import Libertad.Lema2EquilibriumSensitivity.
Import Order.TTheory GRing.Theory Num.Theory.
Import numFieldTopology.Exports numFieldNormedType.Exports.
Local Open Scope ring_scope.
Local Open Scope classical_set_scope.

Section Quad.
Variable R : realType.

Lemma entry_le_norm a b (M : 'M[R]_(a, b)) i j : `|M i j| <= `|M|.
Proof.
rewrite -[`|M|]/(mx_norm M) mx_normrE (bigD1 (i, j)) //= le_max lexx //.
Qed.

Lemma annulus_closed n (lo hi : R) : closed [set h : 'rV[R]_n | lo <= `|h| /\ `|h| <= hi].
Proof.
move=> x Hx; split.
- apply/ler_addgt0Pr => e e0.
  have [y [/= [Ly _] Hy]] := Hx _ (nbhsx_ballx x e e0).
  move: Hy; rewrite -ball_normE /ball_ /= => Hy.
  have := ler_normB x (x - y); rewrite subKr => h; lra.
- apply/ler_addgt0Pr => e e0.
  have [y [/= [_ Uy] Hy]] := Hx _ (nbhsx_ballx x e e0).
  move: Hy; rewrite -ball_normE /ball_ /= => Hy.
  have := ler_normB y (y - x); rewrite subKr distrC => h; lra.
Qed.

Definition qf n (A : 'M[R]_n) (h : 'rV[R]_n) : R := (h *m A *m h^T) 0 0.
Arguments qf {n}.

Lemma qfZ n (A : 'M[R]_n) (k : R) h : qf A (k *: h) = k ^+ 2 * qf A h.
Proof. by rewrite /qf linearZ /= -scalemxAr -!scalemxAl !mxE expr2 mulrA. Qed.

Lemma qf0 n (A : 'M[R]_n) : qf A 0 = 0.
Proof. by rewrite /qf !mul0mx mxE. Qed.

Lemma qf_continuous n (A : 'M[R]_n) : continuous (qf A).
Proof.
move=> x.
have -> : qf A = (fun h : 'rV[R]_n => \sum_j (\sum_i h 0 i * A i j) * h 0 j).
  by apply/funext => h; rewrite /qf mxE; apply: eq_bigr => j _; rewrite !mxE.
apply: (@sum_continuous R _ _ _ x) => j.
apply: continuousM; last exact: (@coord_continuous R 1 n 0 j x).
apply: (@sum_continuous R _ _ _ x) => i.
apply: continuousM; first exact: (@coord_continuous R 1 n 0 i x).
exact: cst_continuous.
Qed.

(* Definida positiva da una cota uniforme: lam |h|^2 <= h A h^T, por el minimo en la esfera. *)
Lemma pd_uniform n (A : 'M[R]_n) : (forall h, h != 0 -> 0 < qf A h) ->
  exists2 lam, 0 < lam & forall h, lam * `|h| ^+ 2 <= qf A h.
Proof.
move=> Hpd.
case: n A Hpd => [|n] A Hpd.
  exists 1 => // h; rewrite (_ : h = 0) ?qf0 ?normr0 ?expr0n ?mulr0 //.
  by apply/matrixP => i [].
pose S := [set h : 'rV[R]_n.+1 | 1 <= `|h| /\ `|h| <= 1].
pose v0 : 'rV[R]_n.+1 := delta_mx 0 0.
have v00 : v0 != 0 by apply/eqP => /matrixP /(_ 0 0); rewrite !mxE eqxx /= => /eqP; rewrite oner_eq0.
have nv0 : 0 < `|v0| by rewrite normr_gt0.
have Su : S (`|v0|^-1 *: v0).
  by rewrite /S /= normrZ normrV ?unitfE ?gt_eqF // normr_id mulVf ?gt_eqF //; split.
have cS : compact S.
  apply: bounded_closed_compact; last exact: annulus_closed.
  exists 1; split; first exact: num_real.
  by move=> M HM x [_ Hx]; exact: le_trans Hx (ltW HM).
have [u0 u0S u0min] := EVT_min_rV (ex_intro _ _ Su) cS (continuous_subspaceT (@qf_continuous n.+1 A)).
rewrite inE in u0S.
have u00 : u0 != 0 by apply/eqP => E; case: u0S; rewrite E normr0; lra.
exists (qf A u0); first exact: Hpd.
move=> h; have [->|h0] := eqVneq h 0; first by rewrite qf0 normr0 expr0n mulr0.
have nh : 0 < `|h| by rewrite normr_gt0.
pose u := `|h|^-1 *: h.
have uS : S u by rewrite /S /u /= normrZ normrV ?unitfE ?gt_eqF // normr_id mulVf ?gt_eqF //; split.
have Eh : h = `|h| *: u by rewrite /u scalerA mulfV ?gt_eqF // scale1r.
rewrite {2}Eh qfZ mulrC; apply: ler_wpM2l; first exact: sqr_ge0.
by apply: u0min; rewrite inE.
Qed.
End Quad.
Arguments qf {R n}.

Section Line.
Variable R : realType.
Variable n : nat.
Local Notation P := 'rV[R]_n.

(* d/ds f(t0 + s h) = 'd f (t0 + s h) h. *)
Lemma line_is_derive (W : normedModType R) (f : P -> W) (t0 h : P) (s : R) :
  differentiable f (t0 + s *: h) -> is_derive s 1 (fun r : R => f (t0 + r *: h)) ('d f (t0 + s *: h) h).
Proof.
move=> df.
have dsc : differentiable ( *:%R ^~ h : R -> P) s by exact: ex_diff.
have Dsc : 'd ( *:%R ^~ h : R -> P) s = ( *:%R ^~ h) :> (R -> P) by rewrite diff_val.
have dc : differentiable (cst t0 : R -> P) s by exact: differentiable_cst.
have El : (fun r : R => t0 + r *: h) = cst t0 + ( *:%R ^~ h) by [].
have dl : differentiable (fun r : R => t0 + r *: h) s by rewrite El; exact: differentiableD.
have Dl1 : 'd (fun r : R => t0 + r *: h) s 1 = h.
  rewrite El.
  have HD := diffD dc dsc.
  apply: (etrans (congr1 (fun d => d 1) HD)).
  have e1 := congr1 (fun d => d (1 : R)) (@diff_cst _ R P t0 s).
  have e2 := congr1 (fun d => d (1 : R)) Dsc.
  apply: (etrans (congr2 +%R e1 e2)); by rewrite /= add0r scale1r.
have dcomp : differentiable (f \o (fun r : R => t0 + r *: h)) s := differentiable_comp dl df.
apply: DeriveDef; first exact: diff_derivable.
have E1 := deriveE (1 : R) dcomp.
have E2 := congr1 (fun d => d (1 : R)) (diff_comp dl df).
exact: (etrans E1 (etrans E2 (congr1 ('d f (t0 + s *: h)) Dl1))).
Qed.
End Line.

Section SecondOrder.
Variable R : realType.
Variable n : nat.
Local Notation P := 'rV[R]_n.

Lemma qfD (A E : 'M[R]_n) h : qf (A + E) h = qf A h + qf E h.
Proof. by rewrite /qf mulmxDr mulmxDl mxE. Qed.

Lemma qf_bound (E : 'M[R]_n) (h : P) : `|qf E h| <= (n%:R ^+ 2 * `|E|) * `|h| ^+ 2.
Proof.
rewrite /qf mxE; apply: (le_trans (ler_norm_sum _ _ _)).
have Hj : forall j : 'I_n, `|(h *m E) 0 j * h^T j 0| <= (n%:R * (`|E| * `|h|)) * `|h|.
  move=> j; rewrite normrM; apply: ler_pM; [exact: normr_ge0 | exact: normr_ge0 | | ].
    rewrite mxE; apply: (le_trans (ler_norm_sum _ _ _)).
    have : \sum_(i < n) `|h 0 i * E i j| <= \sum_(i < n) (`|E| * `|h|).
      apply: ler_sum => i _; rewrite normrM mulrC.
      by apply: ler_pM; [exact: normr_ge0 | exact: normr_ge0 | exact: entry_le_norm | exact: entry_le_norm].
    by rewrite sumr_const card_ord -[_ *+ _]mulr_natl.
  by rewrite mxE; exact: entry_le_norm.
have : \sum_(j < n) `|(h *m E) 0 j * h^T j 0| <= \sum_(j < n) ((n%:R * (`|E| * `|h|)) * `|h|).
  by apply: ler_sum => j _; exact: Hj.
rewrite sumr_const card_ord -[_ *+ _]mulr_natl => H.
have -> : (n%:R ^+ 2 * `|E|) * `|h| ^+ 2 = n%:R * (n%:R * (`|E| * `|h|) * `|h|) by rewrite !expr2; ring.
exact: H.
Qed.

(* El funcional u -> (u h^T)_00, lineal y continuo. *)
Definition inp (h : P) (u : P) : R := (u *m h^T) 0 0.

Lemma inp_linear h : linear (inp h).
Proof. by move=> k u v; rewrite /inp mulmxDl -scalemxAl !mxE. Qed.

Lemma inp_continuous h : continuous (inp h).
Proof.
move=> x; rewrite /inp.
have -> : (fun u : P => (u *m h^T) 0 0) = (fun M : 'M[R]_(1, 1) => M 0 0) \o (fun u : P => u *m h^T) by [].
apply: continuous_comp; first exact: (@mulmxr_continuous R 1 n 1 h^T x).
exact: (@coord_continuous R 1 1 0 0 (x *m h^T)).
Qed.
End SecondOrder.

Arguments inp {R n}. Arguments inp_linear {R n}. Arguments inp_continuous {R n}.
Arguments qfD {R n}.
Arguments qf_bound {R n}.

(* ---- PROPOSICION 6(ii), segundo orden en dimension n: gradiente nulo y Hessiano definido
   positivo dan un minimo local ESTRICTO. Hipotesis en una bola |t - th| < r0: f diferenciable
   con 'd f t h = g(t) . h, g diferenciable con jacobiano H(t), H continua en th. ---- *)
Definition strict_local_min (R : realType) n (f : 'rV[R]_n -> R) (th : 'rV[R]_n) :=
  exists2 d, 0 < d & forall h : 'rV[R]_n, h != 0 -> `|h| < d -> f th < f (th + h).
Arguments strict_local_min {R n}.

Section MainSO.
Variable R : realType.
Variable n : nat.
Local Notation P := 'rV[R]_n.
Variables (f : P -> R) (g : P -> P) (H : P -> 'M[R]_n) (th : P) (r0 : R).
Hypotheses (r00 : 0 < r0)
  (df : forall t, `|t - th| < r0 -> differentiable f t)
  (dfE : forall t h, `|t - th| < r0 -> 'd f t h = inp h (g t))
  (dg : forall t, `|t - th| < r0 -> differentiable g t)
  (dgE : forall t, `|t - th| < r0 -> (jacobian g t : 'M[R]_n) = H t)
  (Hc : {for th, continuous H})
  (g0 : g th = 0)
  (Hpd : forall h : P, h != 0 -> 0 < qf (H th) h).

Lemma near_line (h : P) s : `|s *: h| < r0 -> `|(th + s *: h) - th| < r0.
Proof. by rewrite addrC addKr. Qed.

Lemma seg_phi_derive (h : P) s : `|s *: h| < r0 ->
  is_derive s 1 (fun r : R => f (th + r *: h)) (inp h (g (th + s *: h))).
Proof.
move=> hs; have hl := @near_line h s hs.
have D := @line_is_derive R n _ f th h s (df _ hl).
apply: DeriveDef; first exact: (@ex_derive _ _ _ _ _ _ _ D).
exact: (etrans (@derive_val _ _ _ _ _ _ _ D) (dfE _ h hl)).
Qed.

Lemma seg_psi_derive (h : P) s : `|s *: h| < r0 ->
  is_derive s 1 (fun r : R => inp h (g (th + r *: h))) (qf (H (th + s *: h)) h).
Proof.
move=> hs; have hl := @near_line h s hs.
pose Lh : {linear P -> R} := HB.pack (inp h) (GRing.isLinear.Build _ _ _ _ _ (inp_linear h)).
have dL : differentiable (Lh : P -> R) (g (th + s *: h)) by apply: linear_differentiable; exact: inp_continuous.
have dc : differentiable ((Lh : P -> R) \o g) (th + s *: h) := differentiable_comp (dg _ hl) dL.
have D := @line_is_derive R n _ ((Lh : P -> R) \o g) th h s dc.
have HL : 'd (Lh : P -> R) (g (th + s *: h)) = (Lh : P -> R) :> (P -> R) by apply: diff_lin; exact: inp_continuous.
have V : 'd ((Lh : P -> R) \o g) (th + s *: h) h = qf (H (th + s *: h)) h.
  have E1 := congr1 (fun d => d h) (diff_comp (dg _ hl) dL).
  apply: (etrans E1); rewrite /= HL /=.
  have E2 := jacE g (th + s *: h) h.
  by rewrite -E2 (dgE _ hl) /inp /qf.
apply: DeriveDef; first exact: (@ex_derive _ _ _ _ _ _ _ D).
exact: (etrans (@derive_val _ _ _ _ _ _ _ D) V).
Qed.

Theorem proposicion6_ii_second_order_n : strict_local_min f th.
Proof.
have [lam lam0 Hlam] := @pd_uniform R n (H th) Hpd.
have den : 0 < 2 * (n%:R ^+ 2 + 1) :> R.
  by apply: mulr_gt0 => //; apply: ltr_wpDl; [exact: sqr_ge0 | exact: ltr01].
pose eta := lam / (2 * (n%:R ^+ 2 + 1)).
have eta0 : 0 < eta by apply: divr_gt0.
have [d1 d10 Hd1] : exists2 d1, 0 < d1 & forall t, `|t - th| < d1 -> `|H t - H th| < eta.
  have Hn := Hc _ (nbhsx_ballx (H th) eta eta0).
  move: Hn => /nbhs_ballP [d1 d10 Hd]; exists d1 => // t Ht.
  have Hb : ball th d1 t by rewrite -ball_normE /ball_ /= distrC.
  by have := Hd t Hb; rewrite /= -ball_normE /ball_ /= distrC.
exists (Num.min r0 d1); first by rewrite lt_min r00 d10.
move=> h h0; rewrite lt_min => /andP [hr hd].
have nh : 0 < `|h| by rewrite normr_gt0.
have sb : forall s : R, 0 <= s <= 1 -> `|s *: h| <= `|h|.
  move=> s /andP [s0 s1]; rewrite normrZ ger0_norm // -{2}[`|h|]mul1r.
  by apply: ler_wpM2r; [exact: normr_ge0 | exact: s1].
have inr : forall s : R, 0 <= s <= 1 -> `|s *: h| < r0.
  by move=> s hs; exact: le_lt_trans (sb s hs) hr.
pose phi := fun r : R => f (th + r *: h).
pose psi := fun r : R => inp h (g (th + r *: h)).
have Dphi : forall s : R, 0 <= s <= 1 -> is_derive s 1 phi (psi s).
  by move=> s hs; exact: (@seg_phi_derive h s (inr s hs)).
have Dpsi : forall s : R, 0 <= s <= 1 -> is_derive s 1 psi (qf (H (th + s *: h)) h).
  by move=> s hs; exact: (@seg_psi_derive h s (inr s hs)).
have cphi : {within [set` `[0, 1]%R], continuous phi}.
  apply: derivable_within_continuous => s; rewrite in_itv /= => hs.
  exact: (@ex_derive _ _ _ _ _ _ _ (Dphi s hs)).
have Dphi' : forall x : R, x \in `]0, 1[%R -> is_derive x 1 phi (psi x).
  move=> x; rewrite in_itv /= => /andP [h1 h2]; apply: Dphi; apply/andP; split; exact: ltW.
have [x1 x1in E1] := MVT ltr01 Dphi' cphi.
move: x1in; rewrite in_itv /= => /andP [x10 x11].
have cpsi : {within [set` `[0, x1]%R], continuous psi}.
  apply: derivable_within_continuous => s; rewrite in_itv /= => /andP [s0 s1].
  have hs : 0 <= s <= 1 by rewrite s0 /=; exact: le_trans s1 (ltW x11).
  exact: (@ex_derive _ _ _ _ _ _ _ (Dpsi s hs)).
have Dpsi' : forall x : R, x \in `]0, x1[%R -> is_derive x 1 psi (qf (H (th + x *: h)) h).
  move=> x; rewrite in_itv /= => /andP [h1 h2]; apply: Dpsi; apply/andP; split; first exact: ltW.
  exact: le_trans (ltW h2) (ltW x11).
have [x2 x2in E2] := MVT x10 Dpsi' cpsi.
move: x2in; rewrite in_itv /= => /andP [x20 x21].
have psi0 : psi 0 = 0 by rewrite /psi scale0r addr0 g0 /inp mul0mx mxE.
have phi1 : phi 1 = f (th + h) by rewrite /phi scale1r.
have phi0 : phi 0 = f th by rewrite /phi scale0r addr0.
have x2b : 0 <= x2 <= 1 by rewrite (ltW x20) /=; exact: le_trans (ltW x21) (ltW x11).
have hd2 : `|(th + x2 *: h) - th| < d1 by rewrite addrC addKr; exact: le_lt_trans (sb x2 x2b) hd.
have HE := Hd1 _ hd2.
have Q : qf (H (th + x2 *: h)) h = qf (H th) h + qf (H (th + x2 *: h) - H th) h.
  by rewrite -qfD [H th + _]addrC subrK.
have Qb := qf_bound (H (th + x2 *: h) - H th) h.
have Qn : - `|qf (H (th + x2 *: h) - H th) h| <= qf (H (th + x2 *: h) - H th) h.
  by rewrite lerNl -normrN; exact: ler_norm.
have nh2 : 0 < `|h| ^+ 2 by exact: exprn_gt0.
have Eb : n%:R ^+ 2 * `|H (th + x2 *: h) - H th| * `|h| ^+ 2 <= n%:R ^+ 2 * eta * `|h| ^+ 2.
  apply: ler_wpM2r; first exact: ltW.
  by apply: ler_wpM2l; [exact: sqr_ge0 | exact: ltW].
have He : eta * (2 * (n%:R ^+ 2 + 1)) = lam by rewrite /eta divfK // gt_eqF.
have n2 : 0 <= n%:R ^+ 2 :> R by exact: sqr_ge0.
have Hn2 : n%:R ^+ 2 * eta <= lam / 2.
  have : n%:R ^+ 2 * eta <= (n%:R ^+ 2 + 1) * eta by apply: ler_wpM2r; [exact: ltW | lra].
  have -> : lam / 2 = (n%:R ^+ 2 + 1) * eta by rewrite -He; field.
  done.
have Hn3 : n%:R ^+ 2 * eta * `|h| ^+ 2 <= lam / 2 * `|h| ^+ 2 by apply: ler_wpM2r; [exact: ltW | exact: Hn2].
have Hl := Hlam h.
have Hpos : 0 < qf (H (th + x2 *: h)) h.
  rewrite Q; have := mulr_gt0 lam0 nh2; lra.
have : 0 < f (th + h) - f th.
  rewrite -phi1 -phi0 E1 subr0 mulr1.
  have -> : psi x1 = psi x1 - psi 0 by rewrite psi0 subr0.
  by rewrite E2 subr0; apply: mulr_gt0.
by rewrite subr_gt0.
Qed.
End MainSO.

