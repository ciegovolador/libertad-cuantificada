(* ==================================================================== *)
(* FourierWalshGeneralN.v                                               *)
(*                                                                      *)
(* LA LIBRERIA DE FOURIER-WALSH FINITO que el proyecto declaraba no      *)
(* tener, y con ella la Proposicion 21 (i), (ii) y (iii) en GENERAL n,   *)
(* no en una instancia.                                                 *)
(*                                                                      *)
(* La laguna, tal como la declaraba la fila del ledger: el caso general *)
(* n de (i) y (iii) en su forma general, que piden una librería de       *)
(* Fourier-Walsh finito que este proyecto no tiene -- y por esa via la   *)
(* conclusion de (ii) en general n, que la necesita.                    *)
(*                                                                      *)
(* LA PIEZA QUE FALTABA es una sola: la suma sobre el hipercubo de un    *)
(* producto por coordenada FACTORIZA (fwcube_fubini). Los atomos por     *)
(* coordenada ya existian en FourierWalshAtomosCoordenada.v (atomo_par,  *)
(* atomo_impar); lo que no existia era el paso de producto sobre las n   *)
(* coordenadas. Con el, todo lo demas es ensamblaje.                     *)
(*                                                                      *)
(* QUE SE PRUEBA                                                        *)
(*                                                                      *)
(* (i) prop21i_general_n: la esperanza normalizada del caracter chi_U    *)
(*     bajo el kernel de atencion sobre claves de cubo es                *)
(*       rho^|U| * chi_U(istar),   rho = tanh(theta),                       *)
(*     para TODO n, TODO U y TODO vector de signos istar. Es exactamente el *)
(*     operador de ruido de Boole actuando diagonalmente sobre el        *)
(*     espectro -- el puente atencion <-> canal binario simetrico.       *)
(*                                                                      *)
(* (ii) prop21ii_ratio_general_n + prop21ii_positive_general_n: para una *)
(*     regla LINEAL (espectro concentrado en un solo U_0) el cociente    *)
(*     b(T)/phi(istar) es rho^|U_0|, y es ESTRICTAMENTE POSITIVO para todo  *)
(*     t>0: el redondeo recupera la regla sin umbral de temperatura.     *)
(*                                                                      *)
(* (iii) prop21iii_mean_dominates_general_n: CUANTITATIVO, y por eso mas *)
(*     fuerte que el argumento de limite del paper. En cuanto            *)
(*       rho * sum |coeficientes no constantes| < |termino constante|,   *)
(*     la conducta blanda tiene el signo de la MEDIA, sea cual sea el    *)
(*     vecindario. En un vecindario minoritario -- donde el valor de la  *)
(*     regla tiene el signo opuesto -- el redondeo falla ahi. El paper   *)
(*     decia existe T suficientemente grande; esto da el umbral.       *)
(*                                                                      *)
(* DECISION DE ENCODING. La regla entra por su expansion de              *)
(* Fourier-Walsh PRESENTADA -- termino constante c0 mas una lista de     *)
(* pares (coeficiente, subconjunto) con todo subconjunto no vacio --,    *)
(* que es como se escribe una expansion en la practica. Eso evita        *)
(* enumerar el conjunto potencia y deja (iii) general en n, en el numero *)
(* de terminos, y sin ninguna hipotesis de simetria sobre la regla.      *)
(*                                                                      *)
(* ALCANCE, sin inflar. Esto NO toca la herencia de la inestabilidad de  *)
(* la Observacion 7 al caso diagonal, que sigue comprobada numericamente *)
(* y no demostrada (Apendice F.6). Y (iii) se prueba en la forma         *)
(* cuantitativa de arriba; la formulacion existe i* minoritario la da   *)
(* MinorityNeighbourhoodFails.v: una regla que toma los dos valores +-1  *)
(* toma el signo opuesto a c0 en algun vecindario.                       *)
(*                                                                      *)
(* 25 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                           *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Coq.Lists.List.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.FourierWalshAtomosCoordenada.
Import ListNotations.
Open Scope R_scope.

(* ---- the hypercube {-1,+1}^n, enumerated ---- *)
Fixpoint fwcube (n : nat) : list (list R) :=
  match n with
  | O => [ [] ]
  | S m => flat_map (fun s => [ (1 :: s) ; ((-1) :: s) ]) (fwcube m)
  end.

(* prod_l g_l (s_l) *)
Fixpoint fwprodl (gs : list (R -> R)) (s : list R) : R :=
  match gs, s with
  | g :: gs', x :: s' => g x * fwprodl gs' s'
  | _, _ => 1
  end.

Definition fwRsum (l : list R) : R := fold_right Rplus 0 l.

(* the sum over the whole cube -- enumerated independently of any product structure *)
Definition fwcubesum (gs : list (R -> R)) : R :=
  fwRsum (map (fwprodl gs) (fwcube (length gs))).

(* the factorized form *)
Fixpoint fwsplitprod (gs : list (R -> R)) : R :=
  match gs with
  | [] => 1
  | g :: gs' => (g 1 + g (-1)) * fwsplitprod gs'
  end.

Lemma fwRsum_app (l1 l2 : list R) : fwRsum (l1 ++ l2) = fwRsum l1 + fwRsum l2.
Proof.
  induction l1 as [| x l1 IH]; simpl; unfold fwRsum in *; simpl.
  - ring.
  - rewrite IH. ring.
Qed.

Lemma fwRsum_scal (c : R) (l : list R) :
  fwRsum (map (fun x => c * x) l) = c * fwRsum l.
Proof.
  induction l as [| x l IH]; simpl; unfold fwRsum in *; simpl.
  - ring.
  - rewrite IH. ring.
Qed.

(* summing over a flat_map is summing the inner sums *)
Lemma fwRsum_map_flat_map (f : list R -> R) (h : list R -> list (list R))
      (l : list (list R)) :
  fwRsum (map f (flat_map h l))
  = fwRsum (map (fun s => fwRsum (map f (h s))) l).
Proof.
  induction l as [| s l IH]; simpl.
  - reflexivity.
  - rewrite map_app, fwRsum_app, IH. unfold fwRsum at 3. simpl. reflexivity.
Qed.

(* THE MASTER LEMMA: the cube sum of a product factorizes coordinatewise.
   This is the finite Fourier-Walsh step the project did not have. *)
Theorem fwcube_fubini (gs : list (R -> R)) : fwcubesum gs = fwsplitprod gs.
Proof.
  induction gs as [| g gs IH].
  - unfold fwcubesum, fwRsum. simpl. ring.
  - unfold fwcubesum in *. simpl (length (g :: gs)). simpl (fwcube (S (length gs))).
    rewrite fwRsum_map_flat_map.
    simpl (fwsplitprod (g :: gs)).
    rewrite <- IH.
    transitivity (fwRsum (map (fun s => (g 1 + g (-1)) * fwprodl gs s) (fwcube (length gs)))).
    + f_equal. apply map_ext. intro s.
      unfold fwRsum. simpl. simpl (fwprodl (g :: gs) (1 :: s)).
      simpl (fwprodl (g :: gs) (-1 :: s)). ring.
    + rewrite <- (fwRsum_scal (g 1 + g (-1)) (map (fwprodl gs) (fwcube (length gs)))).
      f_equal. rewrite map_map. apply map_ext. intro s. reflexivity.
Qed.

(* ---- the attention kernel on cube keys ---- *)

Definition fwpm1 (x : R) : Prop := x = 1 \/ x = -1.

(* g_l(sigma) = exp(t * a_l * sigma) * (sigma if l in U, else 1) *)
Fixpoint fwgs (t : R) (a : list R) (u : list bool) : list (R -> R) :=
  match a, u with
  | al :: a', ul :: u' =>
      (fun x => exp (t * al * x) * (if ul then x else 1)) :: fwgs t a' u'
  | _, _ => []
  end.

Fixpoint fwchi (a : list R) (u : list bool) : R :=
  match a, u with
  | al :: a', ul :: u' => (if ul then al else 1) * fwchi a' u'
  | _, _ => 1
  end.

Fixpoint fwRHS (t : R) (a : list R) (u : list bool) : R :=
  match a, u with
  | al :: a', ul :: u' =>
      (if ul then al * (exp t - exp (-t)) else exp t + exp (-t)) * fwRHS t a' u'
  | _, _ => 1
  end.

Lemma fwsplit_is_RHS (t : R) (a : list R) (u : list bool) :
  Forall fwpm1 a -> fwsplitprod (fwgs t a u) = fwRHS t a u.
Proof.
  revert u. induction a as [| al a IH]; intros u Ha.
  - destruct u; simpl; reflexivity.
  - inversion Ha as [| x l Hal Ha' Heq]; subst.
    destruct u as [| ul u]; simpl; [reflexivity |].
    rewrite (IH u Ha'). f_equal.
    replace (t * al * 1) with (t * al) by ring.
    replace (t * al * -1) with (t * (- al)) by ring.
    destruct ul.
    + rewrite <- (atomo_impar al t Hal). ring.
    + rewrite <- (atomo_par al t Hal). ring.
Qed.

Fixpoint fwcountU (u : list bool) : nat :=
  match u with [] => O | true :: u' => S (fwcountU u') | false :: u' => fwcountU u' end.

Fixpoint fwcountF (u : list bool) : nat :=
  match u with [] => O | false :: u' => S (fwcountF u') | true :: u' => fwcountF u' end.

Lemma fwRHS_powers (t : R) (a : list R) (u : list bool) :
  length a = length u ->
  fwRHS t a u
  = (exp t + exp (-t)) ^ (fwcountF u) * (exp t - exp (-t)) ^ (fwcountU u) * fwchi a u.
Proof.
  revert u. induction a as [| al a IH]; intros u Hlen.
  - destruct u; simpl in *; [ring | discriminate].
  - destruct u as [| ul u]; simpl in Hlen; [discriminate |].
    injection Hlen as Hlen. simpl. rewrite (IH u Hlen).
    destruct ul; simpl; ring.
Qed.

(* ---- normalization: U = emptyset gives the partition function ---- *)

Fixpoint fwallfalse (n : nat) : list bool :=
  match n with O => [] | S m => false :: fwallfalse m end.

Lemma fwallfalse_len (n : nat) : length (fwallfalse n) = n.
Proof. induction n as [| n IH]; simpl; [reflexivity | rewrite IH; reflexivity]. Qed.

Lemma fwRHS_allfalse (t : R) (a : list R) :
  fwRHS t a (fwallfalse (length a)) = (exp t + exp (-t)) ^ (length a).
Proof.
  induction a as [| al a IH]; simpl; [reflexivity |]. rewrite IH. reflexivity.
Qed.

Lemma fwcount_split (u : list bool) : (fwcountF u + fwcountU u)%nat = length u.
Proof.
  induction u as [| ul u IH]; simpl; [reflexivity |].
  destruct ul; simpl; lia.
Qed.

Lemma fwA_pos (t : R) : 0 < exp t + exp (-t).
Proof. pose proof (exp_pos t); pose proof (exp_pos (-t)); lra. Qed.

Lemma fwA_pow_ne (t : R) (k : nat) : (exp t + exp (-t)) ^ k <> 0.
Proof. apply pow_nonzero, Rgt_not_eq, fwA_pos. Qed.

Lemma fwpow_div (x y : R) (k : nat) : y <> 0 -> (x / y) ^ k = x ^ k / y ^ k.
Proof.
  intros Hy. induction k as [| k IH]; simpl; [field |].
  rewrite IH. field. split; [apply pow_nonzero |]; assumption.
Qed.

(* PROPOSICION 21(i), GENERAL n: the normalized character expectation is
   rho^|U| times the character at the query, with rho = tanh(theta).
   This is the noise-operator identity, for every n, every U and every
   sign vector -- not an instance. *)
Theorem prop21i_general_n (t : R) (a : list R) (u : list bool) :
  Forall fwpm1 a -> length a = length u ->
  fwcubesum (fwgs t a u) / fwcubesum (fwgs t a (fwallfalse (length a)))
  = (mytanh t) ^ (fwcountU u) * fwchi a u.
Proof.
  intros Ha Hlen.
  rewrite !fwcube_fubini.
  rewrite !fwsplit_is_RHS by assumption.
  rewrite fwRHS_allfalse.
  rewrite (fwRHS_powers t a u Hlen).
  replace (length a) with (fwcountF u + fwcountU u)%nat
    by (rewrite fwcount_split; symmetry; exact Hlen).
  rewrite pow_add.
  unfold mytanh.
  rewrite fwpow_div by (apply Rgt_not_eq, fwA_pos).
  field. split; apply fwA_pow_ne.
Qed.

Lemma fwchi_pm1 (a : list R) (u : list bool) :
  Forall fwpm1 a -> fwchi a u = 1 \/ fwchi a u = -1.
Proof.
  revert u. induction a as [| al a IH]; intros u Ha.
  - destruct u; simpl; left; reflexivity.
  - inversion Ha as [| x l Hal Ha' Heq]; subst.
    destruct u as [| ul u]; simpl; [left; reflexivity |].
    destruct (IH u Ha') as [H | H]; rewrite H; destruct ul;
      unfold fwpm1 in Hal; destruct Hal as [H2 | H2]; rewrite ?H2;
      try (left; ring); try (right; ring).
Qed.

Lemma fwchi_ne0 (a : list R) (u : list bool) :
  Forall fwpm1 a -> fwchi a u <> 0.
Proof. intro Ha. destruct (fwchi_pm1 a u Ha) as [H | H]; rewrite H; lra. Qed.

(* the soft behaviour of a LINEAR rule phi = c * chi_U, and its hard value *)
Definition fwb_linear (t : R) (a : list R) (u : list bool) (c : R) : R :=
  c * (fwcubesum (fwgs t a u) / fwcubesum (fwgs t a (fwallfalse (length a)))).

Definition fwphi_linear (a : list R) (u : list bool) (c : R) : R := c * fwchi a u.

(* PROPOSICION 21(ii), GENERAL n: for a linear rule the ratio is rho^|U|,
   with no temperature threshold at all. *)
Theorem prop21ii_ratio_general_n (t : R) (a : list R) (u : list bool) (c : R) :
  Forall fwpm1 a -> length a = length u -> c <> 0 ->
  fwb_linear t a u c / fwphi_linear a u c = mytanh t ^ (fwcountU u).
Proof.
  intros Ha Hlen Hc.
  unfold fwb_linear, fwphi_linear.
  rewrite (prop21i_general_n t a u Ha Hlen).
  field. split; [apply fwchi_ne0; assumption | assumption].
Qed.

Theorem prop21ii_positive_general_n (t : R) (k : nat) :
  0 < t -> 0 < mytanh t ^ k.
Proof.
  intro Ht. apply pow_lt. destruct (mytanh_between_0_1 t Ht) as [H1 H2]. exact H1.
Qed.

(* ---- (iii): the minority neighbourhood, QUANTITATIVELY ---- *)
(* A rule is presented as constant term c0 plus a list of (coefficient, subset)
   with every subset NONEMPTY -- which is how a Fourier-Walsh expansion is
   actually written.  No power-set enumeration needed.                        *)

Lemma fwRsum_abs_triangle (l : list R) : Rabs (fwRsum l) <= fwRsum (map Rabs l).
Proof.
  induction l as [| x l IH]; unfold fwRsum in *; simpl.
  - rewrite Rabs_R0. lra.
  - eapply Rle_trans; [apply Rabs_triang |]. lra.
Qed.

Lemma fwRsum_le (l1 l2 : list R) :
  Forall2 Rle l1 l2 -> fwRsum l1 <= fwRsum l2.
Proof.
  intro H. induction H as [| x y l1 l2 Hxy Hl IH]; unfold fwRsum in *; simpl; lra.
Qed.

Lemma fwpow_le_1 (m : R) (k : nat) : 0 <= m <= 1 -> m ^ k <= 1.
Proof.
  intros [H0 H1]. induction k as [| k IH]; simpl; [lra |].
  assert (Hpz : 0 <= m ^ k) by (apply pow_le; lra). nra.
Qed.

Lemma fwpow_le_base (m : R) (k : nat) :
  0 <= m <= 1 -> (1 <= k)%nat -> m ^ k <= m.
Proof.
  intros [H0 H1] Hk. destruct k as [| k]; [lia |]. simpl.
  assert (Hpz : 0 <= m ^ k) by (apply pow_le; lra).
  assert (Hp1 : m ^ k <= 1) by (apply fwpow_le_1; lra).
  nra.
Qed.

Lemma fwchi_abs (a : list R) (u : list bool) :
  Forall fwpm1 a -> Rabs (fwchi a u) = 1.
Proof.
  intro Ha. destruct (fwchi_pm1 a u Ha) as [H | H]; rewrite H;
    unfold Rabs; destruct (Rcase_abs _); lra.
Qed.

Lemma fwterm_bound (t : R) (a : list R) (c : R) (u : list bool) :
  0 < t -> Forall fwpm1 a -> (1 <= fwcountU u)%nat ->
  Rabs (c * mytanh t ^ (fwcountU u) * fwchi a u) <= mytanh t * Rabs c.
Proof.
  intros Ht Ha Hu.
  destruct (mytanh_between_0_1 t Ht) as [Hm0 Hm1].
  rewrite !Rabs_mult, (fwchi_abs a u Ha), Rmult_1_r.
  assert (Hpow : Rabs (mytanh t ^ (fwcountU u)) = mytanh t ^ (fwcountU u))
    by (apply Rabs_pos_eq, pow_le; lra).
  rewrite Hpow, (Rmult_comm (mytanh t) (Rabs c)).
  apply Rmult_le_compat_l; [apply Rabs_pos |].
  apply fwpow_le_base; [lra | exact Hu].
Qed.

Definition fwbexp_list (t : R) (a : list R) (c0 : R) (terms : list (R * list bool)) : R :=
  c0 + fwRsum (map (fun p => fst p * (mytanh t ^ (fwcountU (snd p))) * fwchi a (snd p)) terms).

Lemma fwbexp_rest_bound (t : R) (a : list R) (terms : list (R * list bool)) :
  0 < t -> Forall fwpm1 a ->
  Forall (fun p => (1 <= fwcountU (snd p))%nat) terms ->
  Rabs (fwRsum (map (fun p => fst p * (mytanh t ^ (fwcountU (snd p))) * fwchi a (snd p)) terms))
  <= mytanh t * fwRsum (map (fun p => Rabs (fst p)) terms).
Proof.
  intros Ht Ha Hterms.
  eapply Rle_trans; [apply fwRsum_abs_triangle |].
  rewrite <- fwRsum_scal, map_map, map_map.
  apply fwRsum_le.
  induction Hterms as [| p terms Hp Hterms IH]; simpl; constructor; [| exact IH].
  apply fwterm_bound; assumption.
Qed.

(* PROPOSICION 21(iii), GENERAL n, quantitative: once the noise parameter is
   below |c0| / sum|coefficients|, the soft behaviour has the sign of the MEAN
   c0, whatever the neighbourhood -- so at a minority neighbourhood, where the
   rule's own value has the opposite sign, the rounding fails.               *)
Theorem prop21iii_mean_dominates_general_n
  (t : R) (a : list R) (c0 : R) (terms : list (R * list bool)) :
  0 < t -> Forall fwpm1 a ->
  Forall (fun p => (1 <= fwcountU (snd p))%nat) terms ->
  mytanh t * fwRsum (map (fun p => Rabs (fst p)) terms) < Rabs c0 ->
  (0 < c0 -> 0 < fwbexp_list t a c0 terms)
  /\ (c0 < 0 -> fwbexp_list t a c0 terms < 0).
Proof.
  intros Ht Ha Hterms Hdom.
  pose proof (fwbexp_rest_bound t a terms Ht Ha Hterms) as Hb.
  unfold fwbexp_list.
  set (R0 := fwRsum (map (fun p => fst p * (mytanh t ^ (fwcountU (snd p))) * fwchi a (snd p)) terms)) in *.
  assert (HR : Rabs R0 < Rabs c0) by lra.
  split; intro Hc.
  - rewrite (Rabs_pos_eq c0) in HR by lra.
    pose proof (Rabs_def2 R0 c0 HR) as [H1 H2]. lra.
  - assert (Hc0 : Rabs c0 = - c0) by (rewrite Rabs_left; lra).
    rewrite Hc0 in HR. pose proof (Rabs_def2 R0 (- c0) HR) as [H1 H2]. lra.
Qed.
