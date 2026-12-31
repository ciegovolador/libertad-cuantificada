(* ==================================================================== *)
(* CubePushResponse.v                                                   *)
(*                                                                      *)
(* La respuesta a un empujón, sobre claves de cubo: lo que una regla     *)
(* deja hacer se ve empujándola, y para la atención esa respuesta es la *)
(* derivada discreta de la regla, suavizada por el operador de ruido.   *)
(*                                                                      *)
(* Leído desde las Definiciones 1-2. Claves de cubo: las regiones son    *)
(* los 2^n vértices, C_x = x; la consulta es a (N = W_q p con p el       *)
(* vecindario y W_q diagonal); la virtud es la regla, V_x = phi(x),      *)
(* arbitraria (W_v lee la región one-hot, sin atadura a la clave). La    *)
(* conducta es b(a) = E_a[phi], la esperanza bajo los pesos softmax      *)
(* w_x ∝ exp(t <a, x>). Todo lo que sigue es sobre la LECTURA b; no usa  *)
(* el cableado (suma de la Definición 1 o reemplazo del autómata).       *)
(*                                                                      *)
(*  eur_fwE: E_a[chi_U] = prod_{l en U} tanh(t a_l), para TODA consulta   *)
(*    real a (la Proposición 21(i) la daba en los vértices).            *)
(*  eur_char_push / eur_B_push: empujar la coordenada l de la consulta  *)
(*    mueve la conducta a tasa t Cov(phi, x_l): fluctuación-disipación   *)
(*    (Observación 9) en esta familia, demostrada desde la factorización. *)
(*  eur_char_flip / eur_B_flip: tanh(t) por esa tasa es                  *)
(*    t (1 - tanh^2(t a_l)) por la mitad de la diferencia al voltear el  *)
(*    bit l: el empujón de un bit es la sonda EXACTA, sin el sesgo de     *)
(*    valor medio de la Proposición 2 (cada coordenada tiene dos puntos). *)
(*  cube_push_response: las dos cosas para la regla entera, b = E_a[phi]. *)
(*  cube_push_response_en_el_cubo: en los vértices, compuesta con la     *)
(*    Observación 16 (rule_covariance_is_the_smoothed_discrete_derivative): *)
(*    la respuesta es t (1 - rho^2) (T_rho D_l phi)(a), rho = tanh t, y   *)
(*    rho por ella es t (1 - rho^2) por la mitad del volteo.             *)
(*  cube_push_response_paridad(_no_trivial): no vacuidad con la paridad  *)
(*    de dos bits (grado 2), una regla que la Proposición 24 excluye.    *)
(*                                                                      *)
(* 27 Qed, 0 Admitted, 0 Axiom propios. Print Assumptions               *)
(* cube_push_response_en_el_cubo: los axiomas de Coq.Reals más            *)
(* functional_extensionality_dep.                                       *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Coq.Lists.List.
Require Import Coq.Bool.Bool.
Require Import FunctionalExtensionality.
Import ListNotations.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.RelaxationGlobalContraction.
Require Import Libertad.FourierWalshAtomosCoordenada.
Require Import Libertad.FourierWalshGeneralN.
Require Import Libertad.CharacterCovarianceUnderAttention.
Require Import Libertad.DiscreteDerivativeFromCovariance.
Require Import Libertad.Observacion16ClosedForm.
Require Import Libertad.CubeExpectationIsLinear.
Open Scope R_scope.

(* the character expectation as a product of tanh's, for ANY real query *)
Fixpoint eur_th (t : R) (a : list R) (u : list bool) : R :=
  match a, u with
  | al :: a', ul :: u' => (if ul then mytanh (t * al) else 1) * eur_th t a' u'
  | _, _ => 1
  end.

Lemma eur_coord_even (t al : R) :
  exp (t * al * 1) * 1 + exp (t * al * -1) * 1 = exp (t * al) + exp (- (t * al)).
Proof. replace (t * al * 1) with (t * al) by ring. replace (t * al * -1) with (- (t * al)) by ring. ring. Qed.

Lemma eur_coord_odd (t al : R) :
  exp (t * al * 1) * 1 + exp (t * al * -1) * -1
  = (exp (t * al) + exp (- (t * al))) * mytanh (t * al).
Proof.
  replace (t * al * 1) with (t * al) by ring. replace (t * al * -1) with (- (t * al)) by ring.
  unfold mytanh. field. pose proof (exp_pos (t * al)); pose proof (exp_pos (- (t * al))); lra.
Qed.

Lemma eur_split (t : R) (a : list R) (u : list bool) :
  length a = length u ->
  fwsplitprod (fwgs t a u) = fwsplitprod (fwgs t a (fwallfalse (length a))) * eur_th t a u.
Proof.
  revert u. induction a as [| al a IH]; intros u Hlen.
  - destruct u; simpl; [ring | discriminate].
  - destruct u as [| ul u]; simpl in Hlen; [discriminate |]. injection Hlen as Hlen.
    simpl. rewrite (IH u Hlen). destruct ul.
    + rewrite eur_coord_odd, eur_coord_even. ring.
    + rewrite eur_coord_even. ring.
Qed.

Lemma eur_splitprod_pos (t : R) (a : list R) :
  0 < fwsplitprod (fwgs t a (fwallfalse (length a))).
Proof.
  induction a as [| al a IH]; simpl; [lra |].
  rewrite eur_coord_even. apply Rmult_lt_0_compat; [| exact IH].
  pose proof (exp_pos (t * al)); pose proof (exp_pos (- (t * al))); lra.
Qed.

(* PROPOSICION 21(i) PARA TODA CONSULTA REAL: E_a[chi_U] = prod_{l in U} tanh(t a_l). *)
Theorem eur_fwE (t : R) (a : list R) (u : list bool) :
  length a = length u -> fwE t a u = eur_th t a u.
Proof.
  intros Hlen. unfold fwE. rewrite !fwcube_fubini, (eur_split t a u Hlen).
  field. apply Rgt_not_eq, eur_splitprod_pos.
Qed.

(* push the l-th coordinate of the query to s *)
Fixpoint eur_set (a : list R) (l : nat) (s : R) : list R :=
  match a, l with
  | [], _ => []
  | _ :: a', O => s :: a'
  | x :: a', S l' => x :: eur_set a' l' s
  end.

(* the factors other than the l-th one *)
Fixpoint eur_thx (t : R) (a : list R) (u : list bool) (l : nat) : R :=
  match a, u, l with
  | _ :: a', _ :: u', O => eur_th t a' u'
  | al :: a', ul :: u', S l' => (if ul then mytanh (t * al) else 1) * eur_thx t a' u' l'
  | _, _, _ => 1
  end.

Lemma eur_set_length (a : list R) (l : nat) (s : R) : length (eur_set a l s) = length a.
Proof. revert l. induction a as [| x a IH]; intros [| l]; simpl; try reflexivity. rewrite IH. reflexivity. Qed.

Lemma eur_thx_set (t : R) (a : list R) (u : list bool) (l : nat) (s : R) :
  eur_thx t (eur_set a l s) u l = eur_thx t a u l.
Proof.
  revert u l. induction a as [| x a IH]; intros u l; [reflexivity |].
  destruct u as [| ul u]; destruct l as [| l]; simpl; try reflexivity.
  rewrite IH. reflexivity.
Qed.

Lemma eur_th_set (t : R) (a : list R) (u : list bool) (l : nat) (s : R) :
  (l < length a)%nat -> length a = length u ->
  eur_th t (eur_set a l s) u = (if nth l u false then mytanh (t * s) else 1) * eur_thx t a u l.
Proof.
  revert u l. induction a as [| x a IH]; intros u l Hl Hlen; simpl in Hl; [lia |].
  destruct u as [| ul u]; simpl in Hlen; [discriminate |]. injection Hlen as Hlen.
  destruct l as [| l]; simpl; [reflexivity |].
  rewrite (IH u l ltac:(lia) Hlen). destruct (nth l u false); ring.
Qed.

Lemma eur_th_split (t : R) (a : list R) (u : list bool) (l : nat) :
  (l < length a)%nat -> length a = length u ->
  eur_th t a u = (if nth l u false then mytanh (t * nth l a 0) else 1) * eur_thx t a u l.
Proof.
  revert u l. induction a as [| x a IH]; intros u l Hl Hlen; simpl in Hl; [lia |].
  destruct u as [| ul u]; simpl in Hlen; [discriminate |]. injection Hlen as Hlen.
  destruct l as [| l]; simpl; [reflexivity |].
  rewrite (IH u l ltac:(lia) Hlen). destruct (nth l u false); ring.
Qed.

Lemma eur_tanh_odd (x : R) : mytanh (- x) = - mytanh x.
Proof.
  unfold mytanh. rewrite Ropp_involutive. field.
  pose proof (exp_pos x); pose proof (exp_pos (- x)); lra.
Qed.

Lemma eur_th_allfalse (t : R) (a : list R) (m : nat) : eur_th t a (fwallfalse m) = 1.
Proof.
  revert m. induction a as [| x a IH]; intros [| m]; simpl; try reflexivity. rewrite IH. ring.
Qed.

Lemma eur_xor_allfalse (u : list bool) : xorl u (fwallfalse (length u)) = u.
Proof. induction u as [| ul u IH]; simpl; [reflexivity |]. rewrite IH, xorb_false_r. reflexivity. Qed.

Lemma eur_th_sing (t : R) (a : list R) (l : nat) :
  (l < length a)%nat -> eur_th t a (fwsingleton (length a) l) = mytanh (t * nth l a 0).
Proof.
  revert l. induction a as [| x a IH]; intros l Hl; simpl in Hl; [lia |].
  destruct l as [| l]; simpl.
  - rewrite eur_th_allfalse. ring.
  - rewrite (IH l ltac:(lia)). ring.
Qed.

Lemma eur_th_xor_sing (t : R) (a : list R) (u : list bool) (l : nat) :
  (l < length a)%nat -> length a = length u ->
  eur_th t a (xorl u (fwsingleton (length u) l))
  = (if nth l u false then 1 else mytanh (t * nth l a 0)) * eur_thx t a u l.
Proof.
  revert u l. induction a as [| x a IH]; intros u l Hl Hlen; simpl in Hl; [lia |].
  destruct u as [| ul u]; simpl in Hlen; [discriminate |]. injection Hlen as Hlen.
  destruct l as [| l]; simpl.
  - rewrite eur_xor_allfalse. destruct ul; simpl; ring.
  - rewrite (IH u l ltac:(lia) Hlen). rewrite xorb_false_r.
    destruct (nth l u false); ring.
Qed.

(* THE COVARIANCE OF A CHARACTER WITH COORDINATE l, for ANY real query *)
Lemma eur_char_cov (t : R) (a : list R) (u : list bool) (l : nat) :
  (l < length a)%nat -> length a = length u ->
  fwE t a (xorl u (fwsingleton (length u) l)) - fwE t a u * fwE t a (fwsingleton (length u) l)
  = (if nth l u false then 1 - mytanh (t * nth l a 0) * mytanh (t * nth l a 0) else 0)
    * eur_thx t a u l.
Proof.
  intros Hl Hlen.
  assert (Hs : length a = length (fwsingleton (length u) l)) by (rewrite fwsingleton_length; exact Hlen).
  assert (Hx : length a = length (xorl u (fwsingleton (length u) l)))
    by (rewrite xorl_length; [exact Hlen | rewrite fwsingleton_length; reflexivity]).
  rewrite (eur_fwE t a _ Hx), (eur_fwE t a u Hlen), (eur_fwE t a _ Hs).
  rewrite (eur_th_xor_sing t a u l Hl Hlen), (eur_th_split t a u l Hl Hlen).
  rewrite <- Hlen, (eur_th_sing t a l Hl).
  destruct (nth l u false); ring.
Qed.

Lemma eur_tanh_scaled_deriv (t K x : R) :
  derivable_pt_lim (fun s => mytanh (t * s) * K) x ((1 - mytanh (t * x) * mytanh (t * x)) * t * K).
Proof.
  assert (H1 : derivable_pt_lim (fun s => t * s) x t).
  { pose proof (derivable_pt_lim_scal id t x 1 (derivable_pt_lim_id x)) as H.
    unfold mult_real_fct, id in H. replace (t * 1) with t in H by ring. exact H. }
  pose proof (derivable_pt_lim_comp (fun s => t * s) mytanh x t _ H1 (mytanh_derivable (t * x))) as Hc.
  pose proof (derivable_pt_lim_mult (comp mytanh (fun s => t * s)) (fun _ => K) x _ 0 Hc
                (derivable_pt_lim_const K x)) as Hm.
  unfold mult_fct, comp in Hm. replace ((1 - mytanh (t * x) * mytanh (t * x)) * t * K)
    with ((1 - mytanh (t * x) * mytanh (t * x)) * t * K + mytanh (t * x) * 0) by ring.
  exact Hm.
Qed.

(* FLUCTUACION-DISIPACION SOBRE CLAVES DE CUBO (Observacion 9 en esta familia), para toda
   consulta real: empujar la coordenada l de la consulta mueve la esperanza de chi_U a tasa
   t por la covarianza de chi_U con esa coordenada. *)
Lemma eur_char_push (t : R) (a : list R) (u : list bool) (l : nat) :
  (l < length a)%nat -> length a = length u ->
  derivable_pt_lim (fun s => fwE t (eur_set a l s) u) (nth l a 0)
    (t * (fwE t a (xorl u (fwsingleton (length u) l))
          - fwE t a u * fwE t a (fwsingleton (length u) l))).
Proof.
  intros Hl Hlen.
  assert (Hf : (fun s => fwE t (eur_set a l s) u)
             = (fun s => (if nth l u false then mytanh (t * s) else 1) * eur_thx t a u l)).
  { apply functional_extensionality. intro s.
    rewrite (eur_fwE t (eur_set a l s) u) by (rewrite eur_set_length; exact Hlen).
    exact (eur_th_set t a u l s Hl Hlen). }
  rewrite Hf, (eur_char_cov t a u l Hl Hlen).
  destruct (nth l u false).
  - replace (t * ((1 - mytanh (t * nth l a 0) * mytanh (t * nth l a 0)) * eur_thx t a u l))
      with ((1 - mytanh (t * nth l a 0) * mytanh (t * nth l a 0)) * t * eur_thx t a u l) by ring.
    apply eur_tanh_scaled_deriv.
  - replace (t * (0 * eur_thx t a u l)) with 0 by ring.
    apply (derivable_pt_lim_const (1 * eur_thx t a u l)).
Qed.

(* EL EMPUJON DE UN BIT ES LA SONDA EXACTA: voltear la coordenada l mide lo mismo que el
   empujon infinitesimal, salvo un factor explicito; sin sesgo de valor medio. *)
Lemma eur_char_flip (t : R) (a : list R) (u : list bool) (l : nat) :
  (l < length a)%nat -> length a = length u ->
  mytanh t * (t * (fwE t a (xorl u (fwsingleton (length u) l))
                   - fwE t a u * fwE t a (fwsingleton (length u) l)))
  = t * (1 - mytanh (t * nth l a 0) * mytanh (t * nth l a 0))
      * ((fwE t (eur_set a l 1) u - fwE t (eur_set a l (-1)) u) / 2).
Proof.
  intros Hl Hlen.
  rewrite (eur_char_cov t a u l Hl Hlen).
  rewrite (eur_fwE t (eur_set a l 1) u) by (rewrite eur_set_length; exact Hlen).
  rewrite (eur_fwE t (eur_set a l (-1)) u) by (rewrite eur_set_length; exact Hlen).
  rewrite (eur_th_set t a u l 1 Hl Hlen), (eur_th_set t a u l (-1) Hl Hlen).
  replace (t * 1) with t by ring. replace (t * -1) with (- t) by ring. rewrite eur_tanh_odd.
  destruct (nth l u false); field.
Qed.

(* the rule by its presented expansion, as the sum over its terms *)
Definition eur_B (t : R) (a : list R) (terms : list (R * list bool)) : R :=
  fwRsum (map (fun q => fst q * fwE t a (snd q)) terms).

Lemma eur_terms_set (a : list R) (l : nat) (s : R) (terms : list (R * list bool)) :
  Forall (fun q => length (snd q) = length a) terms ->
  Forall (fun q => length (snd q) = length (eur_set a l s)) terms.
Proof. intro H. rewrite eur_set_length. exact H. Qed.

Lemma eur_B_push (t : R) (a : list R) (l : nat) (terms : list (R * list bool)) :
  (l < length a)%nat -> Forall (fun q => length (snd q) = length a) terms ->
  derivable_pt_lim (fun s => eur_B t (eur_set a l s) terms) (nth l a 0) (t * rule_cov t a l terms).
Proof.
  intros Hl Hterms. unfold eur_B, rule_cov.
  induction Hterms as [| q qs Hq Hqs IH].
  - simpl. unfold fwRsum. simpl. replace (t * 0) with 0 by ring. apply derivable_pt_lim_const.
  - simpl. unfold fwRsum in *. simpl.
    replace (t * (term_cov t a l q + fold_right Rplus 0 (map (term_cov t a l) qs)))
      with (fst q * (t * (fwE t a (xorl (snd q) (fwsingleton (length (snd q)) l))
                          - fwE t a (snd q) * fwE t a (fwsingleton (length (snd q)) l)))
            + t * fold_right Rplus 0 (map (term_cov t a l) qs))
      by (unfold term_cov, sing_of; ring).
    apply (derivable_pt_lim_plus (fun s => fst q * fwE t (eur_set a l s) (snd q))
             (fun s => fold_right Rplus 0 (map (fun q0 => fst q0 * fwE t (eur_set a l s) (snd q0)) qs))).
    + apply (derivable_pt_lim_scal (fun s => fwE t (eur_set a l s) (snd q))).
      apply eur_char_push; [exact Hl | symmetry; exact Hq].
    + exact IH.
Qed.

Lemma eur_B_flip (t : R) (a : list R) (l : nat) (terms : list (R * list bool)) :
  (l < length a)%nat -> Forall (fun q => length (snd q) = length a) terms ->
  mytanh t * (t * rule_cov t a l terms)
  = t * (1 - mytanh (t * nth l a 0) * mytanh (t * nth l a 0))
      * ((eur_B t (eur_set a l 1) terms - eur_B t (eur_set a l (-1)) terms) / 2).
Proof.
  intros Hl Hterms. unfold eur_B, rule_cov.
  induction Hterms as [| q qs Hq Hqs IH].
  - unfold fwRsum. simpl. field.
  - unfold fwRsum in *. simpl.
    pose proof (eur_char_flip t a (snd q) l Hl (eq_sym Hq)) as Hc.
    set (X := fwE t a (xorl (snd q) (fwsingleton (length (snd q)) l))
              - fwE t a (snd q) * fwE t a (fwsingleton (length (snd q)) l)) in Hc.
    set (Rest := fold_right Rplus 0 (map (term_cov t a l) qs)) in *.
    change (term_cov t a l q) with (fst q * X).
    transitivity (fst q * (mytanh t * (t * X)) + mytanh t * (t * Rest)); [ring |].
    rewrite Hc, IH. field.
Qed.

Lemma eur_b_is_B (t : R) (terms : list (R * list bool)) (a : list R) (l : nat) :
  Forall (fun q => length (snd q) = length a) terms ->
  (fun s => fwEf t (eur_set a l s) (fwphi_at terms)) = (fun s => eur_B t (eur_set a l s) terms).
Proof.
  intro H. apply functional_extensionality. intro s. unfold eur_B.
  apply fwEf_of_expansion. apply eur_terms_set. exact H.
Qed.

(* LA RESPUESTA A UN EMPUJÓN, para toda consulta real. b(a) = E_a[phi] es la conducta de la
   Definicion 1 con claves de cubo y la regla phi como virtud.
   (i) empujar la coordenada l de la consulta mueve la conducta a tasa t Cov(phi, x_l);
   (ii) el empujon de un bit mide lo mismo, salvo un factor explicito. *)
Theorem cube_push_response (t : R) (a : list R) (l : nat) (terms : list (R * list bool)) :
  (l < length a)%nat -> Forall (fun q => length (snd q) = length a) terms ->
  derivable_pt_lim (fun s => fwEf t (eur_set a l s) (fwphi_at terms)) (nth l a 0)
                   (t * rule_cov t a l terms) /\
  mytanh t * (t * rule_cov t a l terms)
  = t * (1 - mytanh (t * nth l a 0) * mytanh (t * nth l a 0))
      * ((fwEf t (eur_set a l 1) (fwphi_at terms) - fwEf t (eur_set a l (-1)) (fwphi_at terms)) / 2).
Proof.
  intros Hl Hterms. split.
  - rewrite (eur_b_is_B t terms a l Hterms). exact (eur_B_push t a l terms Hl Hterms).
  - rewrite (fwEf_of_expansion t (eur_set a l 1) terms (eur_terms_set a l 1 terms Hterms)).
    rewrite (fwEf_of_expansion t (eur_set a l (-1)) terms (eur_terms_set a l (-1) terms Hterms)).
    exact (eur_B_flip t a l terms Hl Hterms).
Qed.

Lemma eur_vertex_sq (t : R) (a : list R) (l : nat) :
  Forall fwpm1 a -> (l < length a)%nat ->
  mytanh (t * nth l a 0) * mytanh (t * nth l a 0) = mytanh t * mytanh t.
Proof.
  intros Ha Hl. assert (H : fwpm1 (nth l a 0)) by (apply Forall_nth; assumption).
  destruct H as [H | H]; rewrite H.
  - replace (t * 1) with t by ring. reflexivity.
  - replace (t * -1) with (- t) by ring. rewrite eur_tanh_odd. ring.
Qed.

(* EN LOS VERTICES, compuesta con la Observacion 16: la respuesta al empujon es la derivada
   discreta de la regla suavizada por el operador de ruido, y el empujon de un bit la mide
   exacta, con rho = tanh t. *)
Corollary cube_push_response_en_el_cubo (t : R) (a : list R) (l : nat) (terms : list (R * list bool)) :
  Forall fwpm1 a -> (l < length a)%nat -> Forall (fun q => length (snd q) = length a) terms ->
  derivable_pt_lim (fun s => fwEf t (eur_set a l s) (fwphi_at terms)) (nth l a 0)
                   (t * (1 - mytanh t * mytanh t) * rule_Dl t a l terms) /\
  mytanh t * (t * (1 - mytanh t * mytanh t) * rule_Dl t a l terms)
  = t * (1 - mytanh t * mytanh t)
      * ((fwEf t (eur_set a l 1) (fwphi_at terms) - fwEf t (eur_set a l (-1)) (fwphi_at terms)) / 2).
Proof.
  intros Ha Hl Hterms.
  destruct (cube_push_response t a l terms Hl Hterms) as [Hd Hf].
  rewrite (rule_covariance_is_the_smoothed_discrete_derivative t a l terms Ha Hl Hterms) in Hd, Hf.
  rewrite (eur_vertex_sq t a l Ha Hl) in Hf.
  split.
  - replace (t * (1 - mytanh t * mytanh t) * rule_Dl t a l terms)
      with (t * ((1 - mytanh t * mytanh t) * rule_Dl t a l terms)) by ring. exact Hd.
  - rewrite <- Hf. ring.
Qed.

(* NO VACUIDAD, y fuera del alcance de la Proposicion 24: la paridad de dos bits (grado 2 de
   Fourier, la regla 90 en su vecindario) con la consulta en el vertice (1, -1) cumple todas
   las hipotesis. Proposicion 24 la excluye: su virtud no es lineal en la clave. *)
Lemma cube_push_response_paridad (t : R) :
  derivable_pt_lim (fun s => fwEf t (eur_set [1; -1] 0 s) (fwphi_at [(1, [true; true])])) 1
                   (t * (1 - mytanh t * mytanh t) * rule_Dl t [1; -1] 0 [(1, [true; true])]) /\
  mytanh t * (t * (1 - mytanh t * mytanh t) * rule_Dl t [1; -1] 0 [(1, [true; true])])
  = t * (1 - mytanh t * mytanh t)
      * ((fwEf t (eur_set [1; -1] 0 1) (fwphi_at [(1, [true; true])])
          - fwEf t (eur_set [1; -1] 0 (-1)) (fwphi_at [(1, [true; true])])) / 2).
Proof.
  apply (cube_push_response_en_el_cubo t [1; -1] 0 [(1, [true; true])]).
  - apply Forall_cons; [left; reflexivity |].
    apply Forall_cons; [right; reflexivity | apply Forall_nil].
  - simpl. lia.
  - repeat constructor.
Qed.

Lemma cube_push_response_paridad_no_trivial (t : R) :
  0 < t -> rule_Dl t [1; -1] 0 [(1, [true; true])] <> 0.
Proof.
  intro Ht. unfold rule_Dl, term_Dl, sing_of, fwRsum. simpl.
  pose proof (tanh_pos t Ht). nra.
Qed.

