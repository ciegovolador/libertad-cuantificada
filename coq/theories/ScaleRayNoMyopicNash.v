(* ==================================================================== *)
(* ScaleRayNoMyopicNash.v                                               *)
(*                                                                      *)
(* El juego lento de -ln Z NO TIENE Nash miope no trivial, y la causa   *)
(* es la factorizacion Q-K.                                             *)
(*                                                                      *)
(* QUE DICE. La valencia alpha_j = (Wq p)^T (Wk e_j) es BILINEAL en las *)
(* reglas theta = (Wq, Wk): escalar ambas por s multiplica toda         *)
(* valencia por s^2 (valence_is_homogeneous_of_degree_two). A lo largo  *)
(* del rayo de escala, el objetivo propio de un jugador con weight      *)
(* decay mu >= 0 es entonces, con b_j := alpha_j(theta)/T y             *)
(* c := mu |theta|^2,                                                   *)
(*                                                                      *)
(*     f(s) = - ln sum_j exp(s^2 b_j)  +  (c/2) s^2 .                   *)
(*                                                                      *)
(* ln Z es CONVEXA en t = s^2 (su segunda derivada es la varianza de    *)
(* Gibbs, logZ_second_derivative_is_the_variance) y el weight decay es  *)
(* LINEAL en t. En un estacionario f'(1) = 0 los terminos de primer     *)
(* orden se cancelan y queda                                            *)
(*                                                                      *)
(*     f''(1) = -4 Var_w(b)              (ray_second_derivative)        *)
(*                                                                      *)
(* negativo en cuanto las valencias no son todas iguales. Y eso se      *)
(* convierte, SIN postular segundas derivadas, en el enunciado de juego: *)
(* a la derecha de s = 1 hay puntos arbitrariamente cerca con f(s) <     *)
(* f(1) (stationary_point_is_not_a_local_min_on_the_ray, por la         *)
(* definicion de derivada + teorema del valor medio). El estacionario   *)
(* NO es minimo local del objetivo propio: no es Nash miope (Definicion *)
(* 8), para ningun estado x, luego tampoco en ningun punto fijo de F.   *)
(*                                                                      *)
(* LO QUE ESTO NO DICE. Que el FLUJO lento sea inestable: el Jacobiano   *)
(* del juego J no es simetrico y Mazumdar-Ratliff-Sastry (2020) exhiben  *)
(* atractores no-Nash. La curvatura propia negativa es la del bloque     *)
(* diagonal directo; el termino indirecto via x*(theta) y los bloques    *)
(* cruzados no estan acotados aca. Medido (analysis/                     *)
(* scale_ray_no_nash_probe.py): el termino indirecto PUEDE rescatar el  *)
(* rayo (en un estacionario lo hace); la inestabilidad medida vive      *)
(* entonces en otra direccion -- y la seccion 6 cierra el caso d >= 2.  *)
(*                                                                      *)
(* LA REPARACION, y por que es esa. El grado 2 es lo que fuerza el      *)
(* signo: con un parametro de grado k la cuenta da                      *)
(*   f''(1) = -k(k-2) M1 - k^2 Var ,                                    *)
(* y a k = 1 --aprender A = Wq^T Wk directamente, el observable          *)
(* invariante de gauge-- queda M1 - Var, sin signo forzado. No se        *)
(* mecaniza aca; se mide en el mismo probe.                             *)
(*                                                                      *)
(* 27 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                           *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Open Scope R_scope.

(* ---- 0. Homogeneidad: la valencia bilineal es de grado 2 en (Wq,Wk) ---- *)

Definition sr_matvec (d : nat) (W : nat -> nat -> R) (x : nat -> R) : nat -> R :=
  fun k => sum_f_R0 (fun l => W k l * x l) d.

Definition sr_valence (d : nat) (Wq Wk : nat -> nat -> R) (p e : nat -> R) : R :=
  sum_f_R0 (fun k => sr_matvec d Wq p k * sr_matvec d Wk e k) d.

Lemma sr_sum_scal (s : R) (h : nat -> R) (n : nat) :
  sum_f_R0 (fun i => s * h i) n = s * sum_f_R0 h n.
Proof.
  induction n as [| m IH]; simpl.
  - ring.
  - rewrite IH. ring.
Qed.

Lemma sr_sum_ext (h1 h2 : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> h1 i = h2 i) -> sum_f_R0 h1 n = sum_f_R0 h2 n.
Proof.
  induction n as [| m IH]; intros H; simpl.
  - apply H. lia.
  - rewrite IH by (intros i Hi; apply H; lia). rewrite H by lia. reflexivity.
Qed.

Theorem valence_is_homogeneous_of_degree_two
  (d : nat) (Wq Wk : nat -> nat -> R) (p e : nat -> R) (s : R) :
  sr_valence d (fun k l => s * Wq k l) (fun k l => s * Wk k l) p e
  = s * s * sr_valence d Wq Wk p e.
Proof.
  unfold sr_valence.
  rewrite <- sr_sum_scal.
  apply sr_sum_ext. intros k Hk. unfold sr_matvec.
  rewrite (sr_sum_ext (fun l => s * Wq k l * p l) (fun l => s * (Wq k l * p l)))
    by (intros; ring).
  rewrite (sr_sum_ext (fun l => s * Wk k l * e l) (fun l => s * (Wk k l * e l)))
    by (intros; ring).
  rewrite !sr_sum_scal. ring.
Qed.

(* ---- 1. La particion y sus momentos sobre el parametro natural t ---- *)

Section Ray.

Variable n : nat.          (* regiones 0..n *)
Variable b : nat -> R.     (* b_j = alpha_j(theta) / T, el parametro natural en theta *)

Definition sr_Z (t : R) : R := sum_f_R0 (fun j => exp (t * b j)) n.
Definition sr_N (t : R) : R := sum_f_R0 (fun j => exp (t * b j) * b j) n.
Definition sr_N2 (t : R) : R := sum_f_R0 (fun j => exp (t * b j) * (b j * b j)) n.
Definition sr_M1 (t : R) : R := sr_N t / sr_Z t.
Definition sr_Var (t : R) : R := sr_N2 t / sr_Z t - sr_M1 t * sr_M1 t.

Lemma sr_Z_pos (t : R) : 0 < sr_Z t.
Proof.
  unfold sr_Z. induction n as [| m IH]; simpl.
  - apply exp_pos.
  - pose proof (exp_pos (t * b (S m))). lra.
Qed.

Lemma sr_dlin (c t : R) : derivable_pt_lim (fun x => x * c) t c.
Proof.
  pose proof (derivable_pt_lim_mult id (fct_cte c) t 1 0
                (derivable_pt_lim_id t) (derivable_pt_lim_const c t)) as H.
  unfold mult_fct, id, fct_cte in H.
  replace (1 * c + t * 0) with c in H by ring. exact H.
Qed.

(* d/dt sum_j exp(t b_j) w_j = sum_j exp(t b_j) b_j w_j, por induccion. *)
Lemma sr_dsum (w : nat -> R) (t : R) :
  forall m : nat,
  derivable_pt_lim (fun x => sum_f_R0 (fun j => exp (x * b j) * w j) m) t
    (sum_f_R0 (fun j => exp (t * b j) * b j * w j) m).
Proof.
  assert (Hj : forall j, derivable_pt_lim (fun x => exp (x * b j) * w j) t
                             (exp (t * b j) * b j * w j)).
  { intro j.
    pose proof (derivable_pt_lim_comp (fun x => x * b j) exp t (b j) (exp (t * b j))
                  (sr_dlin (b j) t) (derivable_pt_lim_exp (t * b j))) as He.
    unfold comp in He.
    pose proof (derivable_pt_lim_mult (fun x => exp (x * b j)) (fct_cte (w j)) t
                  (exp (t * b j) * b j) 0 He (derivable_pt_lim_const (w j) t)) as Hm.
    unfold mult_fct, fct_cte in Hm.
    replace (exp (t * b j) * b j * w j + exp (t * b j) * 0)
       with (exp (t * b j) * b j * w j) in Hm by ring.
    exact Hm. }
  induction m as [| k IH].
  - simpl. apply Hj.
  - exact (derivable_pt_lim_plus _ _ t _ _ IH (Hj (S k))).
Qed.

Lemma sr_dpl_ext (f g : R -> R) (t l : R) :
  (forall x, f x = g x) -> derivable_pt_lim f t l -> derivable_pt_lim g t l.
Proof.
  intros He H eps Heps. destruct (H eps Heps) as [del Hd].
  exists del. intros h Hh Hhd. rewrite <- !He. apply Hd; assumption.
Qed.

Lemma sr_dZ (t : R) : derivable_pt_lim sr_Z t (sr_N t).
Proof.
  pose proof (sr_dsum (fun _ => 1) t n) as H. cbv beta in H.
  assert (Hv : sum_f_R0 (fun j => exp (t * b j) * b j * 1) n = sr_N t)
    by (unfold sr_N; apply sr_sum_ext; intros; ring).
  rewrite Hv in H.
  apply (sr_dpl_ext (fun x => sum_f_R0 (fun j => exp (x * b j) * 1) n) sr_Z); [| exact H].
  intro x. unfold sr_Z. apply sr_sum_ext. intros; ring.
Qed.

Lemma sr_dN (t : R) : derivable_pt_lim sr_N t (sr_N2 t).
Proof.
  pose proof (sr_dsum b t n) as H.
  replace (sum_f_R0 (fun j => exp (t * b j) * b j * b j) n) with (sr_N2 t) in H
    by (unfold sr_N2; apply sr_sum_ext; intros; ring).
  exact H.
Qed.

(* d/dt ln Z = M1 : la identidad de familia exponencial, aqui sobre t. *)
Lemma sr_dlnZ (t : R) : derivable_pt_lim (fun x => ln (sr_Z x)) t (sr_M1 t).
Proof.
  pose proof (derivable_pt_lim_comp sr_Z ln t (sr_N t) (/ sr_Z t)
                (sr_dZ t) (derivable_pt_lim_ln _ (sr_Z_pos t))) as H.
  unfold comp in H.
  replace (/ sr_Z t * sr_N t) with (sr_M1 t) in H
    by (unfold sr_M1; field; apply Rgt_not_eq, sr_Z_pos).
  exact H.
Qed.

(* d/dt M1 = Var : la segunda derivada de ln Z es la varianza de Gibbs. *)
Theorem logZ_second_derivative_is_the_variance (t : R) :
  derivable_pt_lim sr_M1 t (sr_Var t).
Proof.
  pose proof (sr_Z_pos t) as HZ.
  pose proof (derivable_pt_lim_div sr_N sr_Z t (sr_N2 t) (sr_N t)
                (sr_dN t) (sr_dZ t) (Rgt_not_eq _ _ HZ)) as H.
  replace ((sr_N2 t * sr_Z t - sr_N t * sr_N t) / Rsqr (sr_Z t)) with (sr_Var t) in H
    by (unfold sr_Var, sr_M1, Rsqr; field; lra).
  apply (sr_dpl_ext _ _ _ _ (fun x => eq_refl) H).
Qed.

(* ---- 2. La varianza es no negativa, y positiva si las valencias difieren ---- *)

Lemma sr_spread (m : R) :
  forall k : nat,
  sum_f_R0 (fun j => exp (1 * b j) * ((b j - m) * (b j - m))) k
  = sum_f_R0 (fun j => exp (1 * b j) * (b j * b j)) k
    - 2 * m * sum_f_R0 (fun j => exp (1 * b j) * b j) k
    + m * m * sum_f_R0 (fun j => exp (1 * b j)) k.
Proof.
  induction k as [| k IH]; simpl.
  - ring.
  - rewrite IH. ring.
Qed.

Lemma sr_sum_nonneg (h : nat -> R) (k : nat) :
  (forall j, 0 <= h j) -> 0 <= sum_f_R0 h k.
Proof.
  intros H. induction k as [| k IH]; simpl.
  - apply H.
  - pose proof (H (S k)). lra.
Qed.

Lemma sr_sum_ge_term (h : nat -> R) (k i : nat) :
  (forall j, 0 <= h j) -> (i <= k)%nat -> h i <= sum_f_R0 h k.
Proof.
  intros H. induction k as [| k IH]; intros Hi; simpl.
  - replace i with 0%nat by lia. lra.
  - destruct (Nat.eq_dec i (S k)) as [-> | Hne].
    + pose proof (sr_sum_nonneg h k H). lra.
    + pose proof (IH ltac:(lia)). pose proof (H (S k)). lra.
Qed.

Lemma sr_Var_times_Z :
  sr_Var 1 * sr_Z 1
  = sum_f_R0 (fun j => exp (1 * b j) * ((b j - sr_M1 1) * (b j - sr_M1 1))) n.
Proof.
  rewrite sr_spread.
  pose proof (sr_Z_pos 1) as HZ.
  unfold sr_Var, sr_M1, sr_N2, sr_N, sr_Z in *.
  field. lra.
Qed.

Theorem gibbs_variance_positive_unless_constant :
  (exists i k, (i <= n)%nat /\ (k <= n)%nat /\ b i <> b k) -> 0 < sr_Var 1.
Proof.
  intros [i [k [Hi [Hk Hne]]]].
  pose proof (sr_Z_pos 1) as HZ.
  set (m := sr_M1 1).
  set (h := fun j => exp (1 * b j) * ((b j - m) * (b j - m))).
  assert (Hh : forall j, 0 <= h j).
  { intro j. unfold h. pose proof (exp_pos (1 * b j)).
    apply Rmult_le_pos; [lra | apply Rle_0_sqr]. }
  assert (Hpos : 0 < sum_f_R0 h n).
  { destruct (Req_dec (b i) m) as [Hbi | Hbi].
    - assert (Hbk : b k - m <> 0) by (intro; apply Hne; lra).
      assert (0 < h k).
      { unfold h. apply Rmult_lt_0_compat; [apply exp_pos |].
        fold (Rsqr (b k - m)). apply Rsqr_pos_lt. exact Hbk. }
      pose proof (sr_sum_ge_term h n k Hh Hk). lra.
    - assert (Hbi' : b i - m <> 0) by lra.
      assert (0 < h i).
      { unfold h. apply Rmult_lt_0_compat; [apply exp_pos |].
        fold (Rsqr (b i - m)). apply Rsqr_pos_lt. exact Hbi'. }
      pose proof (sr_sum_ge_term h n i Hh Hi). lra. }
  pose proof sr_Var_times_Z as HV. fold m in HV. fold h in HV.
  rewrite <- HV in Hpos.
  apply (Rmult_lt_reg_r (sr_Z 1)); [exact HZ | lra].
Qed.

(* ---- 3. El rayo de escala: f(s) = -ln Z(s^2) + (c/2) s^2 ---- *)

Definition sr_f (c s : R) : R := - ln (sr_Z (s * s)) + c / 2 * (s * s).
Definition sr_fprime (c s : R) : R := - 2 * s * sr_M1 (s * s) + c * s.

Lemma sr_dsq (s : R) : derivable_pt_lim (fun x => x * x) s (2 * s).
Proof.
  pose proof (derivable_pt_lim_mult id id s 1 1
                (derivable_pt_lim_id s) (derivable_pt_lim_id s)) as H.
  unfold mult_fct, id in H.
  replace (1 * s + s * 1) with (2 * s) in H by ring. exact H.
Qed.

Lemma ray_first_derivative (c s : R) : derivable_pt_lim (sr_f c) s (sr_fprime c s).
Proof.
  pose proof (derivable_pt_lim_comp (fun x => x * x) (fun x => ln (sr_Z x)) s (2 * s)
                (sr_M1 (s * s)) (sr_dsq s) (sr_dlnZ (s * s))) as Hl.
  unfold comp in Hl.
  pose proof (derivable_pt_lim_opp _ s _ Hl) as Ho.
  pose proof (derivable_pt_lim_scal (fun x => x * x) (c / 2) s (2 * s) (sr_dsq s)) as Hq.
  pose proof (derivable_pt_lim_plus _ _ s _ _ Ho Hq) as H.
  unfold plus_fct, opp_fct, mult_real_fct in H.
  replace (- (sr_M1 (s * s) * (2 * s)) + c / 2 * (2 * s)) with (sr_fprime c s) in H
    by (unfold sr_fprime; field).
  apply (sr_dpl_ext _ _ _ _ (fun x => eq_refl) H).
Qed.

Lemma ray_second_derivative_general (c s : R) :
  derivable_pt_lim (sr_fprime c) s
    (- 2 * sr_M1 (s * s) - 4 * (s * s) * sr_Var (s * s) + c).
Proof.
  pose proof (derivable_pt_lim_comp (fun x => x * x) sr_M1 s (2 * s) (sr_Var (s * s))
                (sr_dsq s) (logZ_second_derivative_is_the_variance (s * s))) as HM.
  unfold comp in HM.
  pose proof (derivable_pt_lim_scal id (-2) s 1 (derivable_pt_lim_id s)) as H2.
  pose proof (derivable_pt_lim_mult (mult_real_fct (-2) id) (fun x => sr_M1 (x * x)) s
                (-2 * 1) (sr_Var (s * s) * (2 * s)) H2 HM) as Hp.
  pose proof (derivable_pt_lim_scal id c s 1 (derivable_pt_lim_id s)) as Hc.
  pose proof (derivable_pt_lim_plus _ _ s _ _ Hp Hc) as H.
  unfold plus_fct, mult_fct, mult_real_fct, id in H.
  replace (-2 * 1 * sr_M1 (s * s) + -2 * s * (sr_Var (s * s) * (2 * s)) + c * 1)
     with (- 2 * sr_M1 (s * s) - 4 * (s * s) * sr_Var (s * s) + c) in H by ring.
  apply (sr_dpl_ext _ _ _ _ (fun x => eq_refl) H).
Qed.

(* En un estacionario del rayo, f''(1) = -4 Var: el weight decay se cancela. *)
Theorem ray_second_derivative (c : R) :
  sr_fprime c 1 = 0 -> derivable_pt_lim (sr_fprime c) 1 (- 4 * sr_Var 1).
Proof.
  intros Hst.
  pose proof (ray_second_derivative_general c 1) as H.
  unfold sr_fprime in Hst. rewrite Rmult_1_l in Hst.
  replace (1 * 1) with 1 in * by ring.
  replace (- 2 * sr_M1 1 - 4 * 1 * sr_Var 1 + c) with (- 4 * sr_Var 1) in H by lra.
  exact H.
Qed.

(* ---- 4. El enunciado de juego: el estacionario no es minimo local ---- *)

Theorem stationary_point_is_not_a_local_min_on_the_ray (c : R) :
  sr_fprime c 1 = 0 ->
  (exists i k, (i <= n)%nat /\ (k <= n)%nat /\ b i <> b k) ->
  forall del, 0 < del -> exists s, 1 < s < 1 + del /\ sr_f c s < sr_f c 1.
Proof.
  intros Hst Hnc del Hdel.
  pose proof (gibbs_variance_positive_unless_constant Hnc) as HV.
  set (L := - 4 * sr_Var 1).
  assert (HL : L < 0) by (unfold L; lra).
  destruct (ray_second_derivative c Hst (- L / 2) ltac:(lra)) as [d0 Hd0].
  set (h := Rmin del d0 / 2).
  assert (Hd0p : 0 < d0) by apply cond_pos.
  assert (Hh : 0 < h) by (unfold h; unfold Rmin; destruct (Rle_dec del d0); lra).
  assert (Hhdel : h < del) by (unfold h; unfold Rmin; destruct (Rle_dec del d0); lra).
  assert (Hhd0 : h < d0) by (unfold h; unfold Rmin; destruct (Rle_dec del d0); lra).
  (* f' < 0 a la derecha de 1, dentro de d0 *)
  assert (Hneg : forall u, 0 < u -> u < d0 -> sr_fprime c (1 + u) < 0).
  { intros u Hu Hud.
    assert (Hun : u <> 0) by lra.
    assert (Hua : Rabs u < d0) by (rewrite Rabs_right by lra; exact Hud).
    specialize (Hd0 u Hun Hua).
    rewrite Hst in Hd0.
    apply Rabs_def2 in Hd0. destruct Hd0 as [Hup _].
    assert (Hq : (sr_fprime c (1 + u) - 0) / u < L / 2) by (unfold L in *; lra).
    unfold Rdiv in Hq. rewrite Rminus_0_r in Hq.
    assert (Hlt : sr_fprime c (1 + u) * / u * u < L / 2 * u)
      by (apply Rmult_lt_compat_r; lra).
    replace (sr_fprime c (1 + u) * / u * u) with (sr_fprime c (1 + u)) in Hlt
      by (field; exact Hun).
    assert (L / 2 * u < 0) by nra.
    lra. }
  destruct (MVT_cor2 (sr_f c) (sr_fprime c) 1 (1 + h) ltac:(lra)
              (fun x _ => ray_first_derivative c x)) as [xi [Hmvt [Hx1 Hx2]]].
  exists (1 + h). split; [lra |].
  assert (Hfx : sr_fprime c xi < 0).
  { replace xi with (1 + (xi - 1)) by ring. apply Hneg; lra. }
  assert (sr_fprime c xi * (1 + h - 1) < 0) by nra.
  lra.
Qed.

End Ray.

(* ---- 5. La otra mitad de la dicotomia: W_v singular => hojas conservadas ----

   SlowRuleGameFrozenAtFastEquilibrium.v: con W_v INYECTIVA el campo lento se
   anula en todo punto fijo de F.  Lo que sigue es el otro lado: con W_v
   SINGULAR, todo l con l^T W_v = 0 da una cantidad CONSERVADA del mapa
   acoplado completo, l . (beta p + lam p'), sea cual sea la conducta.  Luego
   D_xF tiene autovalor 1 (l es autovector izquierdo) y rho(D_xF) < 1 es
   imposible sobre el espacio entero: la estabilidad rapida local, tal como
   esta enunciada, falla.  Juntas: sobre F, con -ln Z, "rho < 1" y "J <> 0" no
   valen a la vez en el espacio de estados completo.  Y la salida es exacta:
   como W_v no aprende (Observacion 5), las hojas no dependen de theta, y la
   estabilidad rapida puede enunciarse RELATIVA A LA HOJA. *)

Definition sr_pnext (d : nat) (lam eta : R) (p pp u : nat -> R) : nat -> R :=
  fun k => (1 - lam) * p k + lam * pp k + eta * u k.
Definition sr_ppnext (beta : R) (p pp : nat -> R) : nat -> R :=
  fun k => (1 - beta) * pp k + beta * p k.

Lemma sr_leaf_step (lam beta eta : R) (l p pp u : nat -> R) :
  forall d : nat,
  sum_f_R0 (fun k => l k * (beta * sr_pnext d lam eta p pp u k
                            + lam * sr_ppnext beta p pp k)) d
  = sum_f_R0 (fun k => l k * (beta * p k + lam * pp k)) d
    + beta * eta * sum_f_R0 (fun k => l k * u k) d.
Proof.
  unfold sr_pnext, sr_ppnext.
  induction d as [| m IH]; simpl.
  - ring.
  - rewrite IH. ring.
Qed.

Theorem value_kernel_gives_a_conserved_leaf (d : nat) (lam beta eta : R)
  (l p pp u : nat -> R) :
  sum_f_R0 (fun k => l k * u k) d = 0 ->
  sum_f_R0 (fun k => l k * (beta * sr_pnext d lam eta p pp u k
                            + lam * sr_ppnext beta p pp k)) d
  = sum_f_R0 (fun k => l k * (beta * p k + lam * pp k)) d.
Proof.
  intros Hl. rewrite sr_leaf_step, Hl. ring.
Qed.

(* ---- 6. El gauge de ROTACION sobrevive al weight decay (d = 2) ----

   La conducta ve solo A = Wq^T Wk.  Ademas del gauge de escala (que el weight
   decay rompe, RuleSpaceGaugeRedundancy.v), hay uno de ROTACION del espacio de
   comparacion: (Wq, Wk) -> (O Wq, O Wk) deja A fijo, y el weight decay
   |Wq|^2 + |Wk|^2 es invariante bajo O.  Consecuencia: en TODO estacionario con
   reglas no nulas, (Omega Wq, Omega Wk), Omega antisimetrica, es un autovector
   de J con autovalor CERO.  Luego kappa_0 <= 0 siempre y el Teorema 1(i) no se
   aplica NUNCA con reglas factorizadas a d >= 2 -- con o sin weight decay.

   El campo miope es rg_fq = Wk G^T + mu Wq, rg_fk = Wq G + mu Wk, con G = G(A) (el
   gradiente de -ln Z en A, que depende de las reglas SOLO via A, tambien a
   traves de x*(A)).  Su linealizacion, por regla de la cadena, es
       rg_Lq = dWk G^T + Wk dG^T + mu dWq,   rg_Lk = dWq G + Wq dG + mu dWk,
   con dG = DG(dA), dA = dWq^T Wk + Wq^T dWk, y DG CUALQUIER mapa lineal --
   aca basta que mande 0 a 0. *)

Require Import FunctionalExtensionality.

Definition rg_m2 := nat -> nat -> R.
Definition rg_mmul (X Y : rg_m2) : rg_m2 := fun i j => X i 0%nat * Y 0%nat j + X i 1%nat * Y 1%nat j.
Definition rg_mtr (X : rg_m2) : rg_m2 := fun i j => X j i.
Definition rg_madd (X Y : rg_m2) : rg_m2 := fun i j => X i j + Y i j.
Definition rg_mscal (c : R) (X : rg_m2) : rg_m2 := fun i j => c * X i j.
Definition rg_mzero : rg_m2 := fun _ _ => 0.
Definition rg_skew (w : R) : rg_m2 :=
  fun i j => match i, j with
             | 0%nat, 1%nat => - w
             | 1%nat, 0%nat => w
             | _, _ => 0 end.

Definition rg_dAof (Wq Wk dWq dWk : rg_m2) : rg_m2 :=
  rg_madd (rg_mmul (rg_mtr dWq) Wk) (rg_mmul (rg_mtr Wq) dWk).

Lemma rg_rotation_leaves_A_fixed (w : R) (Wq Wk : rg_m2) :
  rg_dAof Wq Wk (rg_mmul (rg_skew w) Wq) (rg_mmul (rg_skew w) Wk) = rg_mzero.
Proof.
  apply functional_extensionality; intro i.
  apply functional_extensionality; intro j.
  unfold rg_dAof, rg_madd, rg_mmul, rg_mtr, rg_skew, rg_mzero. simpl. ring.
Qed.

Definition rg_fq (mu : R) (Wq Wk G : rg_m2) : rg_m2 := rg_madd (rg_mmul Wk (rg_mtr G)) (rg_mscal mu Wq).
Definition rg_fk (mu : R) (Wq Wk G : rg_m2) : rg_m2 := rg_madd (rg_mmul Wq G) (rg_mscal mu Wk).
Definition rg_Lq (mu : R) (DG : rg_m2 -> rg_m2) (Wq Wk G dWq dWk : rg_m2) : rg_m2 :=
  rg_madd (rg_madd (rg_mmul dWk (rg_mtr G)) (rg_mmul Wk (rg_mtr (DG (rg_dAof Wq Wk dWq dWk))))) (rg_mscal mu dWq).
Definition rg_Lk (mu : R) (DG : rg_m2 -> rg_m2) (Wq Wk G dWq dWk : rg_m2) : rg_m2 :=
  rg_madd (rg_madd (rg_mmul dWq G) (rg_mmul Wq (DG (rg_dAof Wq Wk dWq dWk)))) (rg_mscal mu dWk).

Theorem rg_rotation_direction_maps_to_rotated_field (mu w : R) (DG : rg_m2 -> rg_m2) (Wq Wk G : rg_m2) :
  DG rg_mzero = rg_mzero ->
  rg_Lq mu DG Wq Wk G (rg_mmul (rg_skew w) Wq) (rg_mmul (rg_skew w) Wk) = rg_mmul (rg_skew w) (rg_fq mu Wq Wk G) /\
  rg_Lk mu DG Wq Wk G (rg_mmul (rg_skew w) Wq) (rg_mmul (rg_skew w) Wk) = rg_mmul (rg_skew w) (rg_fk mu Wq Wk G).
Proof.
  intros H0. unfold rg_Lq, rg_Lk. rewrite rg_rotation_leaves_A_fixed, H0.
  split; apply functional_extensionality; intro i;
    apply functional_extensionality; intro j;
    unfold rg_fq, rg_fk, rg_madd, rg_mmul, rg_mtr, rg_mscal, rg_mzero, rg_skew;
    destruct i as [| [| i]]; simpl; ring.
Qed.

(* En un estacionario (rg_fq = rg_fk = 0) la direccion de rotacion esta en el nucleo de J. *)
Theorem rg_rotation_gauge_is_a_zero_eigenvector (mu w : R) (DG : rg_m2 -> rg_m2) (Wq Wk G : rg_m2) :
  DG rg_mzero = rg_mzero -> rg_fq mu Wq Wk G = rg_mzero -> rg_fk mu Wq Wk G = rg_mzero ->
  rg_Lq mu DG Wq Wk G (rg_mmul (rg_skew w) Wq) (rg_mmul (rg_skew w) Wk) = rg_mzero /\
  rg_Lk mu DG Wq Wk G (rg_mmul (rg_skew w) Wq) (rg_mmul (rg_skew w) Wk) = rg_mzero.
Proof.
  intros H0 Hq Hk.
  destruct (rg_rotation_direction_maps_to_rotated_field mu w DG Wq Wk G H0) as [E1 E2].
  rewrite E1, E2, Hq, Hk.
  split; apply functional_extensionality; intro i;
    apply functional_extensionality; intro j;
    unfold rg_mmul, rg_mzero; ring.
Qed.

(* ... y no es el vector nulo: con w <> 0, Omega es invertible, asi que
   Omega Wq = 0 fuerza Wq = 0 (entrada por entrada, en el bloque 2x2). *)
Theorem rg_rotation_direction_is_nonzero (w : R) (Wq : rg_m2) :
  w <> 0 ->
  (forall i j, (i <= 1)%nat -> (j <= 1)%nat -> rg_mmul (rg_skew w) Wq i j = 0) ->
  forall i j, (i <= 1)%nat -> (j <= 1)%nat -> Wq i j = 0.
Proof.
  intros Hw H i j Hi Hj.
  assert (Hrow : forall j, (j <= 1)%nat -> Wq 0%nat j = 0 /\ Wq 1%nat j = 0).
  { intros j' Hj'.
    pose proof (H 0%nat j' ltac:(lia) Hj') as H0.
    pose proof (H 1%nat j' ltac:(lia) Hj') as H1.
    unfold rg_mmul, rg_skew in H0, H1. simpl in H0, H1.
    split.
    - apply (Rmult_eq_reg_l w); [lra |]. lra.
    - apply (Rmult_eq_reg_l (- w)); [lra |]. lra. }
  destruct (Hrow j Hj) as [A0 A1].
  destruct i as [| [| i]]; [exact A0 | exact A1 | lia].
Qed.
