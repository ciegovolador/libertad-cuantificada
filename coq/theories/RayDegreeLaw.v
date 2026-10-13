(* ==================================================================== *)
(* RayDegreeLaw.v                                                       *)
(*                                                                      *)
(* LA LEY DEL GRADO EN EL RAYO DE ESCALA. Un jugador cuya valencia es   *)
(* homogenea de grado k en sus reglas y cuya penalizacion es homogenea  *)
(* de grado m ve, sobre su rayo s -> s*theta,                           *)
(*                                                                      *)
(*     f(s) = - ln Z(s^k) + c s^m,                                      *)
(*                                                                      *)
(* con Z(t) = sum_j exp(t b_j). En un estacionario del rayo (s = 1):    *)
(*                                                                      *)
(*     f''(1) = k (m - k) M1 - k^2 Var,                                 *)
(*                                                                      *)
(* M1 = d/dt ln Z y Var = d2/dt2 ln Z la media y la varianza de Gibbs.  *)
(* Tres resultados del paper son instancias:                            *)
(*   k = 2, m = 2  ->  -4 Var       (Prop. 23(i): (W_q,W_k), weight decay)*)
(*   k = 1, m = 1  ->  -Var         (Prop. 23(iv): el cociente de gauge) *)
(*   k = 1, m = 2  ->  M1 - Var     (la reparacion: A con ||A||_F^2)     *)
(* y el corolario: si m <= k y c > 0, la curvatura es estrictamente     *)
(* negativa en cuanto las valencias no son todas iguales -- la silla es *)
(* forzada. En particular un producto de k >= 2 matrices aprendidas con *)
(* weight decay ordinario (m = 2) nunca tiene minimo en su rayo.        *)
(* m > k es NECESARIO para un minimo, y ray_minimum_iff da el criterio *)
(* exacto: f''(1) > 0 syss (m - k) M1 > k Var.                          *)
(*                                                                      *)
(* Usa Libertad.ScaleRayNoMyopicNash (sr_Z, sr_M1, sr_Var, la derivada  *)
(* de ln Z y la positividad de la varianza de Gibbs).                   *)
(*                                                                      *)
(* 11 Qed, 0 Admitted, 0 Axiom.                                          *)
(* ==================================================================== *)

Require Import Reals Lra Lia Arith.
Require Import Libertad.ScaleRayNoMyopicNash.
Open Scope R_scope.

Section Law.

Variable n : nat.
Variable b : nat -> R.
(* k = S k', m = S m': grados positivos, sin resta natural *)
Variables k' m' : nat.
Variable c : R.

Definition rdl_f (s : R) : R := - ln (sr_Z n b (s ^ S k')) + c * s ^ S m'.

Definition rdl_fprime (s : R) : R :=
  - INR (S k') * s ^ k' * sr_M1 n b (s ^ S k') + c * (INR (S m') * s ^ m').

Lemma rdl_dpow (j : nat) (s : R) :
  derivable_pt_lim (fun x => x ^ S j) s (INR (S j) * s ^ j).
Proof.
  pose proof (derivable_pt_lim_pow s (S j)) as H.
  simpl Nat.pred in H. exact H.
Qed.

Lemma rdl_first_derivative (s : R) : derivable_pt_lim rdl_f s (rdl_fprime s).
Proof.
  pose proof (derivable_pt_lim_comp (fun x => x ^ S k') (fun x => ln (sr_Z n b x)) s
                (INR (S k') * s ^ k') (sr_M1 n b (s ^ S k'))
                (rdl_dpow k' s) (sr_dlnZ n b (s ^ S k'))) as Hl.
  unfold comp in Hl.
  pose proof (derivable_pt_lim_opp _ s _ Hl) as Ho.
  pose proof (derivable_pt_lim_scal (fun x => x ^ S m') c s _ (rdl_dpow m' s)) as Hq.
  pose proof (derivable_pt_lim_plus _ _ s _ _ Ho Hq) as H.
  unfold plus_fct, opp_fct, mult_real_fct in H.
  replace (- (sr_M1 n b (s ^ S k') * (INR (S k') * s ^ k')) + c * (INR (S m') * s ^ m'))
     with (rdl_fprime s) in H by (unfold rdl_fprime; ring).
  apply (sr_dpl_ext _ _ _ _ (fun x => eq_refl) H).
Qed.

(* d/ds de s^j, valido tambien para j = 0 (derivada 0) *)
Lemma rdl_dpow0 (j : nat) (s : R) :
  derivable_pt_lim (fun x => x ^ j) s (INR j * s ^ Nat.pred j).
Proof. exact (derivable_pt_lim_pow s j). Qed.

Lemma rdl_second_derivative_at_one :
  derivable_pt_lim rdl_fprime 1
    (- INR (S k') * (INR k' * sr_M1 n b 1 + INR (S k') * sr_Var n b 1)
     + c * INR (S m') * INR m').
Proof.
  pose proof (derivable_pt_lim_comp (fun x => x ^ S k') (sr_M1 n b) 1
                (INR (S k') * 1 ^ k') (sr_Var n b (1 ^ S k'))
                (rdl_dpow k' 1) (logZ_second_derivative_is_the_variance n b (1 ^ S k')))
    as HM.
  unfold comp in HM.
  pose proof (derivable_pt_lim_mult (fun x => x ^ k') (fun x => sr_M1 n b (x ^ S k')) 1
                _ _ (rdl_dpow0 k' 1) HM) as Hp.
  pose proof (derivable_pt_lim_scal _ (- INR (S k')) 1 _ Hp) as Hs.
  pose proof (derivable_pt_lim_scal _ (c * INR (S m')) 1 _ (rdl_dpow0 m' 1)) as Hc.
  pose proof (derivable_pt_lim_plus _ _ 1 _ _ Hs Hc) as H.
  unfold plus_fct, mult_fct, mult_real_fct in H.
  rewrite !pow1 in H.
  replace (- INR (S k') * (INR k' * 1 * sr_M1 n b 1 + 1 * (sr_Var n b 1 * (INR (S k') * 1)))
           + c * INR (S m') * (INR m' * 1))
     with (- INR (S k') * (INR k' * sr_M1 n b 1 + INR (S k') * sr_Var n b 1)
           + c * INR (S m') * INR m') in H by ring.
  refine (sr_dpl_ext _ rdl_fprime _ _ _ H).
  intro x. unfold rdl_fprime. ring.
Qed.

(* LA LEY: en un estacionario del rayo, f''(1) = k(m-k) M1 - k^2 Var. *)
Theorem ray_degree_law :
  rdl_fprime 1 = 0 ->
  derivable_pt_lim rdl_fprime 1
    (INR (S k') * (INR (S m') - INR (S k')) * sr_M1 n b 1
     - INR (S k') * INR (S k') * sr_Var n b 1).
Proof.
  intros Hst.
  pose proof rdl_second_derivative_at_one as H.
  unfold rdl_fprime in Hst. rewrite !pow1 in Hst.
  rewrite !S_INR in *.
  set (K := INR k') in *. set (M := INR m') in *.
  set (M1 := sr_M1 n b 1) in *. set (V := sr_Var n b 1) in *.
  replace ((K + 1) * (M + 1 - (K + 1)) * M1 - (K + 1) * (K + 1) * V)
     with (- (K + 1) * (K * M1 + (K + 1) * V) + c * (M + 1) * M) .
  - exact H.
  - assert (E : - (K + 1) * (K * M1 + (K + 1) * V) + c * (M + 1) * M
                - ((K + 1) * (M + 1 - (K + 1)) * M1 - (K + 1) * (K + 1) * V)
                = M * (c * (M + 1) - (K + 1) * M1)) by ring.
    assert (Hc : c * (M + 1) - (K + 1) * M1 = 0) by lra.
    rewrite Hc, Rmult_0_r in E. lra.
Qed.

(* EL COROLARIO: m <= k, c > 0 y valencias no todas iguales -> la curvatura del
   rayo es estrictamente negativa. La silla es forzada. *)
Theorem ray_degree_law_forces_the_saddle :
  (m' <= k')%nat -> 0 < c -> rdl_fprime 1 = 0 ->
  (exists i j, (i <= n)%nat /\ (j <= n)%nat /\ b i <> b j) ->
  INR (S k') * (INR (S m') - INR (S k')) * sr_M1 n b 1
  - INR (S k') * INR (S k') * sr_Var n b 1 < 0.
Proof.
  intros Hmk Hc Hst Hnc.
  pose proof (gibbs_variance_positive_unless_constant n b Hnc) as HV.
  pose proof (le_INR _ _ Hmk) as Hle.
  pose proof (pos_INR k') as Hk. pose proof (pos_INR m') as Hm.
  unfold rdl_fprime in Hst. rewrite !pow1 in Hst. rewrite !S_INR in *.
  (* estacionariedad: (k'+1) M1 = c (m'+1) > 0 *)
  assert (HM1 : 0 < sr_M1 n b 1).
  { assert (0 < c * (INR m' + 1)) by (apply Rmult_lt_0_compat; lra).
    assert ((INR k' + 1) * sr_M1 n b 1 = c * (INR m' + 1)) by lra.
    apply (Rmult_lt_reg_l (INR k' + 1)); lra. }
  assert (0 <= (INR k' + 1) * (INR k' - INR m') * sr_M1 n b 1).
  { apply Rmult_le_pos; [apply Rmult_le_pos|]; lra. }
  assert (0 < (INR k' + 1) * (INR k' + 1) * sr_Var n b 1).
  { apply Rmult_lt_0_compat; [apply Rmult_lt_0_compat|]; lra. }
  nra.
Qed.

(* EL CRITERIO EXACTO: la curvatura del rayo es positiva SYSS
   (m - k) M1 > k Var -- en la lectura de temperatura inversa, la convexidad de la
   penalizacion en beta = s^k le gana a la capacidad calorifica. Reemplaza el
   "m > k necesario, no suficiente" por la condicion exacta. *)
Theorem ray_minimum_iff :
  0 < INR (S k') * (INR (S m') - INR (S k')) * sr_M1 n b 1
      - INR (S k') * INR (S k') * sr_Var n b 1
  <-> INR (S k') * sr_Var n b 1 < (INR (S m') - INR (S k')) * sr_M1 n b 1.
Proof.
  assert (Hk : 0 < INR (S k')) by (apply lt_0_INR; lia).
  set (D := (INR (S m') - INR (S k')) * sr_M1 n b 1 - INR (S k') * sr_Var n b 1).
  replace (INR (S k') * (INR (S m') - INR (S k')) * sr_M1 n b 1
           - INR (S k') * INR (S k') * sr_Var n b 1) with (INR (S k') * D)
    by (unfold D; ring).
  split; intro H.
  - assert (0 < D) by nra. unfold D in *. lra.
  - apply Rmult_lt_0_compat; [exact Hk | unfold D; lra].
Qed.

End Law.

(* Las tres instancias del paper, como corolarios de la ley (k = S k', m = S m'). *)
Corollary ray_law_factorized_weight_decay (n : nat) (b : nat -> R) (c : R) :
  (* k = 2, m = 2: Prop. 23(i) *)
  rdl_fprime n b 1 1 c 1 = 0 ->
  derivable_pt_lim (rdl_fprime n b 1 1 c) 1 (- 4 * sr_Var n b 1).
Proof.
  intros Hst. pose proof (ray_degree_law n b 1 1 c Hst) as H.
  replace (- 4 * sr_Var n b 1) with
    (INR 2 * (INR 2 - INR 2) * sr_M1 n b 1 - INR 2 * INR 2 * sr_Var n b 1)
    by (simpl; ring).
  exact H.
Qed.

Corollary ray_law_gauge_quotient (n : nat) (b : nat -> R) (c : R) :
  (* k = 1, m = 1: Prop. 23(iv) *)
  rdl_fprime n b 0 0 c 1 = 0 ->
  derivable_pt_lim (rdl_fprime n b 0 0 c) 1 (- sr_Var n b 1).
Proof.
  intros Hst. pose proof (ray_degree_law n b 0 0 c Hst) as H.
  replace (- sr_Var n b 1) with
    (INR 1 * (INR 1 - INR 1) * sr_M1 n b 1 - INR 1 * INR 1 * sr_Var n b 1)
    by (simpl; ring).
  exact H.
Qed.

Corollary ray_law_repair (n : nat) (b : nat -> R) (c : R) :
  (* k = 1, m = 2: la reparacion, A con penalizacion cuadratica *)
  rdl_fprime n b 0 1 c 1 = 0 ->
  derivable_pt_lim (rdl_fprime n b 0 1 c) 1 (sr_M1 n b 1 - sr_Var n b 1).
Proof.
  intros Hst. pose proof (ray_degree_law n b 0 1 c Hst) as H.
  replace (sr_M1 n b 1 - sr_Var n b 1) with
    (INR 1 * (INR 2 - INR 1) * sr_M1 n b 1 - INR 1 * INR 1 * sr_Var n b 1)
    by (simpl; ring).
  exact H.
Qed.

(* Profundidad: k = 3 con weight decay ordinario (m = 2), -3 M1 - 9 Var < 0. *)
Corollary ray_law_three_factors_is_a_saddle (n : nat) (b : nat -> R) (c : R) :
  0 < c -> rdl_fprime n b 2 1 c 1 = 0 ->
  (exists i j, (i <= n)%nat /\ (j <= n)%nat /\ b i <> b j) ->
  INR 3 * (INR 2 - INR 3) * sr_M1 n b 1 - INR 3 * INR 3 * sr_Var n b 1 < 0.
Proof.
  intros Hc Hst Hnc.
  exact (ray_degree_law_forces_the_saddle n b 2 1 c ltac:(lia) Hc Hst Hnc).
Qed.
