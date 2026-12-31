(* ==================================================================== *)
(* Proposicion2NoisyProbe.v                                             *)
(*                                                                      *)
(* LA PROPOSICION 2 CON SU RUIDO. El paper enuncia el test de dos       *)
(* niveles con mediciones ruidosas, s'_k = u(v_k) - v_k + eps_k, y una  *)
(* esperanza: E[gamma_hat] = gamma(xi) para algun xi en (v1, v2).       *)
(* Pursuit.v (two_level_estimator) probaba la version sin ruido: el     *)
(* paper marcaba ⊢ un enunciado estocastico respaldado por uno          *)
(* determinista. Encontrado por una lectura de arbitro de 'La libertad se mide',   *)
(* 2026-10-30. Aca el enunciado del paper, entero:                      *)
(*                                                                      *)
(*  p2n_E_gamma_hat: con una esperanza lineal (E de una constante es la *)
(*    constante) y errores de media cero, E[gamma_hat] = Delta u/Delta v.*)
(*  proposicion2_noisy: ese cociente es u'(xi) para algun xi en (v1,v2).*)
(*  proposicion2_bias_bound: si |u''| <= M en [v1, v2], la pendiente    *)
(*    devuelta difiere de la de v1 a lo sumo en M (v2 - v1): el sesgo   *)
(*    "O(Delta v), fijado por la curvatura" del paper, como teorema.   *)
(*  proposicion2_noisy_witness: no vacuidad, una moneda con errores     *)
(*    +1/-1 y la meta de Zenon u(v) = 1 + v/2: el test da 1/2.          *)
(*                                                                      *)
(*  ..._local: las dos con la derivabilidad pedida solo en [v1, v2].    *)
(*                                                                      *)
(* La esperanza se toma como un operador lineal abstracto, que es todo  *)
(* lo que el enunciado usa: no hace falta teoria de la medida.          *)
(*                                                                      *)
(* 7 Qed, 0 Admitted, 0 Axiom propios. Print Assumptions               *)
(* proposicion2_noisy: los axiomas de Coq.Reals mas                     *)
(* Classical_Prop.classic y functional_extensionality_dep.              *)
(* ==================================================================== *)

Require Import Reals Lra.
Require Import FunctionalExtensionality.
Open Scope R_scope.

Section NoisyProbe.

Variables (u u' u'' : R -> R).
Hypothesis Hd1 : forall x, derivable_pt_lim u x (u' x).

(* the noise: random variables on a sample space, a linear expectation, zero-mean errors *)
Variable Omega : Type.
Variable E : (Omega -> R) -> R.
Hypothesis HE_add : forall f g, E (fun w => f w + g w) = E f + E g.
Hypothesis HE_scal : forall c f, E (fun w => c * f w) = c * E f.
Hypothesis HE_const : forall c, E (fun _ => c) = c.
Variables eps1 eps2 : Omega -> R.
Hypothesis Heps1 : E eps1 = 0.
Hypothesis Heps2 : E eps2 = 0.

Definition p2n_gap_rate (v : R) (eps : Omega -> R) (w : Omega) : R := u v - v + eps w.

Definition p2n_gamma_hat (v1 v2 : R) (w : Omega) : R :=
  1 + (p2n_gap_rate v2 eps2 w - p2n_gap_rate v1 eps1 w) / (v2 - v1).

Lemma p2n_E_gamma_hat (v1 v2 : R) :
  v1 < v2 -> E (p2n_gamma_hat v1 v2) = (u v2 - u v1) / (v2 - v1).
Proof.
  intros Hv. assert (Hne : v2 - v1 <> 0) by lra.
  set (k := / (v2 - v1)).
  assert (Hform : p2n_gamma_hat v1 v2
                  = fun w => (1 + k * ((u v2 - v2) - (u v1 - v1)))
                             + (k * eps2 w + (- k) * eps1 w)).
  { apply FunctionalExtensionality.functional_extensionality. intro w.
    unfold p2n_gamma_hat, p2n_gap_rate, k. field. exact Hne. }
  rewrite Hform, HE_add, HE_const, HE_add, HE_scal, HE_scal, Heps1, Heps2.
  unfold k. field. exact Hne.
Qed.

(* PROPOSICION 2, CON RUIDO: E[gamma_hat] es la pendiente gamma en algun punto intermedio. *)
Theorem proposicion2_noisy (v1 v2 : R) :
  v1 < v2 -> exists xi, v1 < xi < v2 /\ E (p2n_gamma_hat v1 v2) = u' xi.
Proof.
  intros Hv. rewrite (p2n_E_gamma_hat v1 v2 Hv).
  pose (pr := fun x => exist (fun l => derivable_pt_lim u x l) (u' x) (Hd1 x) : derivable_pt u x).
  destruct (MVT_cor1 u v1 v2 pr Hv) as [xi [Heq Hxi]].
  exists xi. split; [exact Hxi |].
  assert (Hd : derive_pt u xi (pr xi) = u' xi) by (apply derive_pt_eq; apply Hd1).
  rewrite <- Hd, Heq. field. lra.
Qed.

(* La misma conclusion con la derivabilidad pedida solo en [v1, v2], la clase C1 del enunciado:
   la hipotesis de seccion Hd1 (derivable en todo R) no se usa. *)
Theorem proposicion2_noisy_local (v1 v2 : R) :
  v1 < v2 -> (forall x, v1 <= x <= v2 -> derivable_pt_lim u x (u' x)) ->
  exists xi, v1 < xi < v2 /\ E (p2n_gamma_hat v1 v2) = u' xi.
Proof.
  intros Hv Hloc. rewrite (p2n_E_gamma_hat v1 v2 Hv).
  destruct (MVT_cor2 u u' v1 v2 Hv Hloc) as [xi [Heq Hxi]].
  exists xi. split; [exact Hxi |]. rewrite Heq. field. lra.
Qed.

(* EL SESGO, ACOTADO POR LA CURVATURA: si |u''| <= M en [v1, v2], la pendiente que el test
   devuelve difiere de la pendiente en v1 a lo sumo en M (v2 - v1). *)
Hypothesis Hd2 : forall x, derivable_pt_lim u' x (u'' x).

Theorem proposicion2_bias_bound (v1 v2 M xi : R) :
  v1 < v2 -> v1 < xi < v2 -> (forall x, v1 <= x <= v2 -> Rabs (u'' x) <= M) ->
  Rabs (u' xi - u' v1) <= M * (v2 - v1).
Proof.
  intros Hv Hxi HM.
  pose (pr := fun x => exist (fun l => derivable_pt_lim u' x l) (u'' x) (Hd2 x) : derivable_pt u' x).
  destruct (MVT_cor1 u' v1 xi pr (proj1 Hxi)) as [eta [Heq Heta]].
  assert (Hd : derive_pt u' eta (pr eta) = u'' eta) by (apply derive_pt_eq; apply Hd2).
  rewrite Hd in Heq. rewrite Heq.
  assert (Hb : Rabs (u'' eta) <= M) by (apply HM; lra).
  rewrite Rabs_mult, (Rabs_right (xi - v1)) by lra.
  assert (0 <= M) by (pose proof (Rabs_pos (u'' eta)); lra).
  apply Rle_trans with (M * (xi - v1)); [apply Rmult_le_compat_r; lra |].
  apply Rmult_le_compat_l; lra.
Qed.

(* La cota del sesgo con u' derivable solo en [v1, v2]: Hd2 no se usa. *)
Theorem proposicion2_bias_bound_local (v1 v2 M xi : R) :
  v1 < v2 -> v1 < xi < v2 ->
  (forall x, v1 <= x <= v2 -> derivable_pt_lim u' x (u'' x)) ->
  (forall x, v1 <= x <= v2 -> Rabs (u'' x) <= M) ->
  Rabs (u' xi - u' v1) <= M * (v2 - v1).
Proof.
  intros Hv Hxi Hloc HM.
  assert (Hloc' : forall c, v1 <= c <= xi -> derivable_pt_lim u' c (u'' c))
    by (intros c Hc; apply Hloc; lra).
  destruct (MVT_cor2 u' u'' v1 xi (proj1 Hxi) Hloc') as [eta [Heq Heta]].
  rewrite Heq.
  assert (Hb : Rabs (u'' eta) <= M) by (apply HM; lra).
  rewrite Rabs_mult, (Rabs_right (xi - v1)) by lra.
  assert (0 <= M) by (pose proof (Rabs_pos (u'' eta)); lra).
  apply Rle_trans with (M * (xi - v1)); [apply Rmult_le_compat_r; lra |].
  apply Rmult_le_compat_l; lra.
Qed.

End NoisyProbe.

(* NO VACUIDAD: una moneda (bool) con esperanza (f true + f false)/2, errores +1/-1 de media
   cero, y la meta de Zenon u(v) = 1 + v/2: todas las hipotesis valen a la vez, y el test
   devuelve en esperanza la pendiente 1/2. *)
Definition p2n_coin (f : bool -> R) : R := (f true + f false) / 2.
Definition p2n_pm (w : bool) : R := if w then 1 else -1.

Lemma p2n_zeno_deriv (x : R) : derivable_pt_lim (fun v => 1 + v / 2) x ((fun _ : R => / 2) x).
Proof.
  cbv beta.
  assert (H : derivable_pt_lim (fun v => 1 + / 2 * v) x (0 + / 2 * 1)).
  { apply derivable_pt_lim_plus; [apply derivable_pt_lim_const |].
    apply (derivable_pt_lim_scal (fun v => v)). apply derivable_pt_lim_id. }
  replace (0 + / 2 * 1) with (/ 2) in H by ring.
  replace (fun v => 1 + v / 2) with (fun v => 1 + / 2 * v)
    by (apply functional_extensionality; intro v; field).
  exact H.
Qed.

Lemma proposicion2_noisy_witness :
  exists xi, 4 < xi < 6 /\ p2n_coin (p2n_gamma_hat (fun v => 1 + v / 2) bool p2n_pm p2n_pm 4 6) = (/ 2).
Proof.
  assert (Hadd : forall f g : bool -> R, p2n_coin (fun w => f w + g w) = p2n_coin f + p2n_coin g)
    by (intros f g; unfold p2n_coin; field).
  assert (Hscal : forall (c : R) (f : bool -> R), p2n_coin (fun w => c * f w) = c * p2n_coin f)
    by (intros c f; unfold p2n_coin; field).
  assert (Hconst : forall c : R, p2n_coin (fun _ => c) = c) by (intro c; unfold p2n_coin; field).
  assert (H0 : p2n_coin p2n_pm = 0) by (unfold p2n_coin, p2n_pm; field).
  destruct (proposicion2_noisy (fun v => 1 + v / 2) (fun _ => / 2) p2n_zeno_deriv bool p2n_coin
              Hadd Hscal Hconst p2n_pm p2n_pm H0 H0 4 6 ltac:(lra)) as [xi [Hxi HE]].
  exists xi. split; [exact Hxi | exact HE].
Qed.

