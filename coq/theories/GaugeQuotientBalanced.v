(* ==================================================================== *)
(* GaugeQuotientBalanced.v                                              *)
(*                                                                      *)
(* La Proposicion 23(iv): que es el juego factorizado una vez que se    *)
(* le quita el gauge. Dimension GENERAL d = n + 1.                      *)
(*                                                                      *)
(* QUE DICE. Con reglas factorizadas y weight decay mu <> 0, el campo   *)
(* miope es fq = Wk G^T + mu Wq, fk = Wq G + mu Wk, con G = G(A) el      *)
(* gradiente de -ln Z en A = Wq^T Wk (que depende de las reglas SOLO via *)
(* A, tambien a traves de x*(A)). En un estacionario (fq = fk = 0):      *)
(*   (1) Wq Wq^T = Wk Wk^T: todo estacionario es BALANCEADO, para        *)
(*       cualquier G (gqb_stationary_is_balanced). Las dos condiciones   *)
(*       son traspuestas una de la otra;                                 *)
(*   (2) si G = u v^T es de rango uno -- y lo es: G = -q c^T / T --,     *)
(*       Wq = s u^T y Wk = r v^T, y A = Wq^T Wk = (s.r) u v^T es         *)
(*       PROPORCIONAL A G (gqb_stationary_rank_one_Wq/_Wk,               *)
(*       gqb_stationary_A_is_proportional_to_G); y en rango uno el       *)
(*       balance da |A|_F = |Wq|^2 = |theta|^2/2                         *)
(*       (gqb_balanced_rank_one_equal_norms, _cauchy_schwarz_equality);  *)
(*   (3) sobre el rayo de A (no el de theta) con penalizacion de grado  *)
(*       UNO, h(t) = -ln Z(t) + c t, la segunda derivada es -Var:        *)
(*       negativa si las valencias difieren (gqb_degree_one_ray_...).    *)
(* Lectura: sobre los balanceados |theta|^2/2 = ||A||_* (Srebro, Rennie *)
(* y Jaakkola 2005, Lema 1), y sobre rango uno ||A||_* = ||A||_F; asi   *)
(* que el cociente del juego factorizado por su gauge es el juego en A  *)
(* con penalizacion mu ||A||_F, de grado uno, y por (3) la silla del    *)
(* rayo SOBREVIVE al cociente. Lo que la quita en la instancia          *)
(* certificada es cambiar la penalizacion a mu/2 ||A||_F^2 (grado dos), *)
(* no quitar el gauge.                                                  *)
(*                                                                      *)
(* Usa Libertad.ScaleRayNoMyopicNash (sr_M1, sr_Var y sus lemas); los   *)
(* nombres gqb_ no colisionan con nada del arbol.                       *)
(*                                                                      *)
(* 15 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                           *)
(* ==================================================================== *)

Require Import Reals Lra Lia Arith.
Require Import Libertad.ScaleRayNoMyopicNash.
Open Scope R_scope.

Definition gqb_mat := nat -> nat -> R.

Lemma gqb_sum_ext (f g : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> f i = g i) -> sum_f_R0 f n = sum_f_R0 g n.
Proof.
  induction n as [| m IH]; intros H; simpl.
  - apply H. lia.
  - rewrite IH by (intros i Hi; apply H; lia). rewrite H by lia. reflexivity.
Qed.

Lemma gqb_sum_plus (f g : nat -> R) (n : nat) :
  sum_f_R0 (fun i => f i + g i) n = sum_f_R0 f n + sum_f_R0 g n.
Proof. induction n as [| m IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma gqb_sum_scal (c : R) (f : nat -> R) (n : nat) :
  sum_f_R0 (fun i => c * f i) n = c * sum_f_R0 f n.
Proof. induction n as [| m IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma gqb_sum_opp (f : nat -> R) (n : nat) :
  sum_f_R0 (fun i => - f i) n = - sum_f_R0 f n.
Proof. induction n as [| m IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma gqb_sum_swap (f : nat -> nat -> R) (n : nat) :
  sum_f_R0 (fun i => sum_f_R0 (fun j => f i j) n) n
  = sum_f_R0 (fun j => sum_f_R0 (fun i => f i j) n) n.
Proof.
  assert (Hgen : forall p q,
    sum_f_R0 (fun i => sum_f_R0 (fun j => f i j) q) p
    = sum_f_R0 (fun j => sum_f_R0 (fun i => f i j) p) q).
  { induction p as [| p IH]; intros q; simpl.
    - reflexivity.
    - rewrite IH. rewrite <- gqb_sum_plus. reflexivity. }
  apply Hgen.
Qed.

Section Dim.
Variable n : nat.

Definition gqb_mul (X Y : gqb_mat) : gqb_mat :=
  fun i j => sum_f_R0 (fun k => X i k * Y k j) n.
Definition gqb_tr (X : gqb_mat) : gqb_mat := fun i j => X j i.

(* fq = Wk G^T + mu Wq = 0  y  fk = Wq G + mu Wk = 0, entrada a entrada *)
Definition gqb_stationary (mu : R) (Wq Wk G : gqb_mat) : Prop :=
  (forall i j, (i <= n)%nat -> (j <= n)%nat ->
     gqb_mul Wk (gqb_tr G) i j + mu * Wq i j = 0) /\
  (forall i j, (i <= n)%nat -> (j <= n)%nat ->
     gqb_mul Wq G i j + mu * Wk i j = 0).

(* (1) estacionario => balanceado *)
Theorem gqb_stationary_is_balanced (mu : R) (Wq Wk G : gqb_mat) :
  mu <> 0 -> gqb_stationary mu Wq Wk G ->
  forall i j, (i <= n)%nat -> (j <= n)%nat ->
    gqb_mul Wq (gqb_tr Wq) i j = gqb_mul Wk (gqb_tr Wk) i j.
Proof.
  intros Hmu [Hq Hk] i j Hi Hj.
  apply (Rmult_eq_reg_l mu); [| exact Hmu].
  unfold gqb_mul, gqb_tr.
  rewrite <- !gqb_sum_scal.
  (* mu (Wq Wq^T)_ij = sum_k -(sum_m Wk_im G_km) Wq_jk *)
  transitivity (sum_f_R0 (fun k => - sum_f_R0 (fun m => Wk i m * G k m * Wq j k) n) n).
  - apply gqb_sum_ext; intros k Hk'.
    pose proof (Hq i k Hi Hk') as E. unfold gqb_mul, gqb_tr in E.
    replace (mu * (Wq i k * Wq j k)) with ((mu * Wq i k) * Wq j k) by ring.
    replace (mu * Wq i k) with (- sum_f_R0 (fun m => Wk i m * G k m) n) by lra.
    rewrite (Rmult_comm (- _) (Wq j k)), Ropp_mult_distr_r_reverse, <- gqb_sum_scal.
    f_equal. apply gqb_sum_ext; intros; ring.
  (* mu (Wk Wk^T)_ij = sum_m Wk_im (-(sum_k Wq_jk G_km)) *)
  - transitivity (sum_f_R0 (fun m => - sum_f_R0 (fun k => Wk i m * G k m * Wq j k) n) n).
    + transitivity (sum_f_R0 (fun k => sum_f_R0 (fun m => - (Wk i m * G k m * Wq j k)) n) n).
      { apply gqb_sum_ext; intros k _. rewrite gqb_sum_opp. reflexivity. }
      rewrite gqb_sum_swap. apply gqb_sum_ext; intros m _. rewrite gqb_sum_opp. reflexivity.
    + apply gqb_sum_ext; intros m Hm.
      pose proof (Hk j m Hj Hm) as E. unfold gqb_mul in E.
      replace (mu * (Wk i m * Wk j m)) with (Wk i m * (mu * Wk j m)) by ring.
      replace (mu * Wk j m) with (- sum_f_R0 (fun k => Wq j k * G k m) n) by lra.
      replace (Wk i m * - sum_f_R0 (fun k => Wq j k * G k m) n)
        with (- (Wk i m * sum_f_R0 (fun k => Wq j k * G k m) n)) by ring.
      f_equal. rewrite <- gqb_sum_scal. apply gqb_sum_ext; intros; ring.
Qed.

(* (2) con G = u v^T de rango uno, Wq = s u^T y Wk = r v^T *)
Definition gqb_outer (u v : nat -> R) : gqb_mat := fun i j => u i * v j.

Theorem gqb_stationary_rank_one_Wq (mu : R) (Wq Wk : gqb_mat) (u v : nat -> R) :
  mu <> 0 -> gqb_stationary mu Wq Wk (gqb_outer u v) ->
  forall i j, (i <= n)%nat -> (j <= n)%nat ->
    Wq i j = (- / mu * sum_f_R0 (fun m => Wk i m * v m) n) * u j.
Proof.
  intros Hmu [Hq _] i j Hi Hj.
  pose proof (Hq i j Hi Hj) as E. unfold gqb_mul, gqb_tr, gqb_outer in E.
  replace (sum_f_R0 (fun k => Wk i k * (u j * v k)) n)
    with (u j * sum_f_R0 (fun m => Wk i m * v m) n) in E
    by (rewrite <- gqb_sum_scal; apply gqb_sum_ext; intros; ring).
  apply (Rmult_eq_reg_l mu); [| exact Hmu].
  replace (mu * ((- / mu * sum_f_R0 (fun m => Wk i m * v m) n) * u j))
    with (- (u j * sum_f_R0 (fun m => Wk i m * v m) n)) by (field; exact Hmu).
  lra.
Qed.

Theorem gqb_stationary_rank_one_Wk (mu : R) (Wq Wk : gqb_mat) (u v : nat -> R) :
  mu <> 0 -> gqb_stationary mu Wq Wk (gqb_outer u v) ->
  forall i j, (i <= n)%nat -> (j <= n)%nat ->
    Wk i j = (- / mu * sum_f_R0 (fun k => Wq i k * u k) n) * v j.
Proof.
  intros Hmu [_ Hk] i j Hi Hj.
  pose proof (Hk i j Hi Hj) as E. unfold gqb_mul, gqb_outer in E.
  replace (sum_f_R0 (fun k => Wq i k * (u k * v j)) n)
    with (v j * sum_f_R0 (fun k => Wq i k * u k) n) in E
    by (rewrite <- gqb_sum_scal; apply gqb_sum_ext; intros; ring).
  apply (Rmult_eq_reg_l mu); [| exact Hmu].
  replace (mu * ((- / mu * sum_f_R0 (fun k => Wq i k * u k) n) * v j))
    with (- (v j * sum_f_R0 (fun k => Wq i k * u k) n)) by (field; exact Hmu).
  lra.
Qed.

(* ... luego A = Wq^T Wk = kappa u v^T: el estacionario es proporcional a G. *)
Theorem gqb_stationary_A_is_proportional_to_G (mu : R) (Wq Wk : gqb_mat) (u v : nat -> R) :
  mu <> 0 -> gqb_stationary mu Wq Wk (gqb_outer u v) ->
  exists kappa, forall a b, (a <= n)%nat -> (b <= n)%nat ->
    gqb_mul (gqb_tr Wq) Wk a b = kappa * (u a * v b).
Proof.
  intros Hmu Hs.
  set (s := fun i => - / mu * sum_f_R0 (fun m => Wk i m * v m) n).
  set (r := fun i => - / mu * sum_f_R0 (fun k => Wq i k * u k) n).
  exists (sum_f_R0 (fun k => s k * r k) n).
  intros a b Ha Hb. unfold gqb_mul, gqb_tr.
  transitivity (sum_f_R0 (fun k => (s k * u a) * (r k * v b)) n).
  - apply gqb_sum_ext; intros k Hk.
    rewrite (gqb_stationary_rank_one_Wq mu Wq Wk u v Hmu Hs k a Hk Ha).
    rewrite (gqb_stationary_rank_one_Wk mu Wq Wk u v Hmu Hs k b Hk Hb).
    reflexivity.
  - rewrite Rmult_comm, <- gqb_sum_scal. apply gqb_sum_ext; intros; ring.
Qed.

(* (2bis) normas en rango uno. Con Wq = s u^T, Wk = r v^T y U = |u|^2, V = |v|^2,
   el balance es s_i s_j U = r_i r_j V. De ahi:
     |Wq|^2 = |s|^2 U = |r|^2 V = |Wk|^2     (la diagonal del balance), y
     |A|_F^2 = (s.r)^2 U V = |Wq|^2 |Wk|^2  (igualdad de Cauchy-Schwarz),
   o sea |A|_F = |Wq|^2 = |theta|^2 / 2. *)
Lemma gqb_sum_prod (f g : nat -> R) :
  sum_f_R0 f n * sum_f_R0 g n
  = sum_f_R0 (fun i => sum_f_R0 (fun j => f i * g j) n) n.
Proof.
  rewrite Rmult_comm, <- gqb_sum_scal. apply gqb_sum_ext; intros i _.
  rewrite Rmult_comm, <- gqb_sum_scal. apply gqb_sum_ext; intros; ring.
Qed.

Theorem gqb_balanced_rank_one_equal_norms (s r : nat -> R) (U V : R) :
  (forall i j, (i <= n)%nat -> (j <= n)%nat -> s i * s j * U = r i * r j * V) ->
  sum_f_R0 (fun i => s i * s i) n * U = sum_f_R0 (fun i => r i * r i) n * V.
Proof.
  intros H.
  replace (sum_f_R0 (fun i => s i * s i) n * U) with (sum_f_R0 (fun i => s i * s i * U) n)
    by (rewrite Rmult_comm, <- gqb_sum_scal; apply gqb_sum_ext; intros; ring).
  replace (sum_f_R0 (fun i => r i * r i) n * V) with (sum_f_R0 (fun i => r i * r i * V) n)
    by (rewrite Rmult_comm, <- gqb_sum_scal; apply gqb_sum_ext; intros; ring).
  apply gqb_sum_ext; intros i Hi. exact (H i i Hi Hi).
Qed.

Theorem gqb_balanced_rank_one_cauchy_schwarz_equality (s r : nat -> R) (U V : R) :
  (forall i j, (i <= n)%nat -> (j <= n)%nat -> s i * s j * U = r i * r j * V) ->
  (sum_f_R0 (fun i => s i * r i) n) ^ 2 * U * V
  = (sum_f_R0 (fun i => s i * s i) n * U) * (sum_f_R0 (fun i => r i * r i) n * V).
Proof.
  intros H.
  rewrite (gqb_balanced_rank_one_equal_norms s r U V H).
  (* (s.r)^2 U = sum_ij r_i r_j (s_i s_j U) = sum_ij r_i r_j r_i r_j V = (|r|^2)^2 V *)
  assert (E : (sum_f_R0 (fun i => s i * r i) n) ^ 2 * U
              = (sum_f_R0 (fun i => r i * r i) n) * (sum_f_R0 (fun i => r i * r i) n) * V).
  { replace ((sum_f_R0 (fun i => s i * r i) n) ^ 2 * U)
      with (U * (sum_f_R0 (fun i => s i * r i) n * sum_f_R0 (fun i => s i * r i) n)) by ring.
    rewrite gqb_sum_prod, <- gqb_sum_scal.
    replace (sum_f_R0 (fun i => r i * r i) n * sum_f_R0 (fun i => r i * r i) n * V)
      with (V * (sum_f_R0 (fun i => r i * r i) n * sum_f_R0 (fun i => r i * r i) n)) by ring.
    rewrite gqb_sum_prod, <- gqb_sum_scal.
    apply gqb_sum_ext; intros i Hi.
    rewrite <- !gqb_sum_scal. apply gqb_sum_ext; intros j Hj.
    replace (U * (s i * r i * (s j * r j))) with (r i * r j * (s i * s j * U)) by ring.
    rewrite (H i j Hi Hj). ring. }
  rewrite E. ring.
Qed.

End Dim.

(* (3) el rayo de A con penalizacion de grado uno: h(t) = -ln Z(t) + c t.
   h'(t) = -M1(t) + c, y su derivada es -Var(t). *)
Definition gqb_hprime (n : nat) (b : nat -> R) (c t : R) : R := - sr_M1 n b t + c.

Lemma gqb_degree_one_ray_first_derivative (n : nat) (b : nat -> R) (c t : R) :
  derivable_pt_lim (fun x => - ln (sr_Z n b x) + c * x) t (gqb_hprime n b c t).
Proof.
  unfold gqb_hprime.
  apply derivable_pt_lim_plus.
  - apply derivable_pt_lim_opp. apply sr_dlnZ.
  - replace c with (c * 1) at 2 by ring.
    apply derivable_pt_lim_scal. apply derivable_pt_lim_id.
Qed.

Theorem gqb_degree_one_ray_second_derivative (n : nat) (b : nat -> R) (c t : R) :
  derivable_pt_lim (gqb_hprime n b c) t (- sr_Var n b t).
Proof.
  unfold gqb_hprime.
  replace (- sr_Var n b t) with (- sr_Var n b t + 0) by ring.
  apply (derivable_pt_lim_plus (fun x => - sr_M1 n b x) (fun _ => c)).
  - apply derivable_pt_lim_opp. apply logZ_second_derivative_is_the_variance.
  - apply derivable_pt_lim_const.
Qed.

(* ... y es estrictamente negativa si las valencias no son todas iguales:
   la silla del rayo sobrevive al cociente por el gauge. *)
Theorem gqb_degree_one_ray_is_a_saddle (n : nat) (b : nat -> R) :
  (exists i k, (i <= n)%nat /\ (k <= n)%nat /\ b i <> b k) ->
  - sr_Var n b 1 < 0.
Proof.
  intros H. pose proof (gibbs_variance_positive_unless_constant n b H). lra.
Qed.
