(* ==================================================================== *)
(* Observacion19RealDynamics.v                                          *)
(*                                                                      *)
(* OBSERVACION 19(ii) PARA LA DINAMICA REAL, SIN COTA o(|x|) IMPORTADA. *)
(* LinearizationImpliesLocalStability.v probaba (ii) tomando como       *)
(* hipotesis HRem_bound: que el campo real se desvia de su propia       *)
(* linealizacion a lo sumo eps |x| en una bola. Ese era el paso de la   *)
(* linealizacion a la dinamica real que la 19 afirma. Aca se deriva     *)
(* del campo softmax mismo, y la hipotesis desaparece.                  *)
(*                                                                      *)
(* Todo sale de las Definiciones 1-2. Campo b(p) = sum_i w_i(p) V_i,    *)
(* pesos softmax de los logits <W_q p, C_i>/T, valores V_i LIBRES.      *)
(* a_i := W_q^T C_i. Delta se DEFINE: Delta_i := V_i - c a_i, asi que   *)
(* V = c W_q^T C + Delta no es una hipotesis sino una lectura.          *)
(*  o19_DG: el Jacobiano de G = -b, la identidad de fluctuacion-        *)
(*    disipacion en dimension general.                                  *)
(*  o19_chain: G a lo largo de todo segmento es derivable en todo t con *)
(*    derivada DG(z) u (weight_along_deriv, en t arbitrario).           *)
(*  o19_DG_cont: DG es continuo a lo largo de segmentos.                *)
(*  o19_qform_DG: <v, DG v> = (-c/T) Var_w(a.v) - Cov_w(Delta.v, a.v)/T *)
(*    exacto: la parte atada menos la covarianza de Delta.              *)
(*  o19_cov_bound, o19_S_hi, o19_K_hi: cotas por entradas, con          *)
(*    constantes EXPLICITAS hechas de los datos (sumas de |V_ik|,       *)
(*    |a_il|, |Delta_ik|), validas para todos los pesos.                *)
(*  o19_S_lo: en la bola, parte simetrica >= (r0 - DC) I.               *)
(*  o19_segment: SegmentAverageFromJacobian.v instanciado: G x - G y =  *)
(*    Mbar (x - y) con Mbar heredando las cotas.                        *)
(*  observacion19_ii_real: punto fijo en la bola, unico en ella, y el   *)
(*    paso no lineal p + eta b(p) CONTRAE en la bola con factor < 1.    *)
(*  o19_pm_witness: no vacuidad (regiones +1 y -1, Delta = 0, r0 = 1/9).*)
(*                                                                      *)
(* Hipotesis, las del enunciado: c < 0 no hace falta como hipotesis --  *)
(* entra solo por el margen. r0 es el margen de coercividad de la parte *)
(* atada en la region acotada K (aca la bola de radio r alrededor de    *)
(* pstar): r0 |v|^2 <= (-c/T) Var_w(a.v) en K, como la 19 nombra r0.  *)
(* (i): la contribucion de Delta queda estrictamente dentro del margen, *)
(* DC < r0, con DC = 2 |Delta|_1 |a|_1 (d+1) / T. El residuo en pstar: si  *)
(* pstar es el punto fijo atado de la Observacion 11 (sum_i w_i a_i = 0),  *)
(* el paso en pstar mueve solo eta |sum_i w_i(pstar) Delta_i| (o19_residual), *)
(* y eso debe caber en (1 - c) r. No queda ninguna cota sobre el resto  *)
(* no lineal: la da el promedio del Jacobiano sobre el segmento.        *)
(*                                                                      *)
(* 69 Qed, 0 Admitted, 0 Axiom propios. Print Assumptions: los axiomas  *)
(* de Coq.Reals mas Classical_Prop.classic y functional_extensionality, *)
(* heredados de la cadena SegmentAverageFromJacobian.v.                 *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Require Import Libertad.BanachOnInvariantBall.
Require Import Libertad.MonotoneGameClosesH1OnBall.
Require Import Libertad.JacobianBoundsOnBallGiveMonotoneCocoercive.
Require Import Libertad.SegmentAverageFromJacobian.
Open Scope R_scope.

(* --- cotas elementales, genericas en la longitud de la suma --- *)
Lemma o19_abs_bounds (x M : R) : Rabs x <= M -> - M <= x <= M.
Proof.
  intros H. pose proof (Rle_abs x) as H1. pose proof (Rle_abs (- x)) as H2.
  rewrite Rabs_Ropp in H2. lra.
Qed.

Lemma o19_sum_le (f g : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> f i <= g i) -> sum_f_R0 f m <= sum_f_R0 g m.
Proof.
  induction m as [| m IH]; intro H; simpl; [apply H; lia |].
  apply Rplus_le_compat; [apply IH; intros; apply H; lia | apply H; lia].
Qed.

Lemma o19_abs_sum (f : nat -> R) (m : nat) :
  Rabs (sum_f_R0 f m) <= sum_f_R0 (fun i => Rabs (f i)) m.
Proof.
  induction m as [| m IH]; simpl; [lra |].
  eapply Rle_trans; [apply Rabs_triang | lra].
Qed.

Lemma o19_sum_nonneg (f : nat -> R) (m : nat) :
  (forall i, (i <= m)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f m.
Proof.
  induction m as [| m IH]; intro H; simpl; [apply H; lia |].
  assert (0 <= f (S m)) by (apply H; lia). assert (0 <= sum_f_R0 f m) by (apply IH; intros; apply H; lia). lra.
Qed.

Lemma o19_term_le_sum (f : nat -> R) (m i : nat) :
  (forall j, (j <= m)%nat -> 0 <= f j) -> (i <= m)%nat -> f i <= sum_f_R0 f m.
Proof.
  induction m as [| m IH]; intros H Hi; simpl.
  - replace i with 0%nat by lia. lra.
  - destruct (Nat.eq_dec i (S m)) as [-> | Hne].
    + assert (0 <= sum_f_R0 f m) by (apply o19_sum_nonneg; intros; apply H; lia). lra.
    + assert (f i <= sum_f_R0 f m) by (apply IH; [intros; apply H; lia | lia]).
      assert (0 <= f (S m)) by (apply H; lia). lra.
Qed.

Lemma o19_sq_le (x a : R) : Rabs x <= a -> x * x <= a * a.
Proof.
  intros H. pose proof (Rabs_pos x) as H0.
  assert (E : x * x = Rabs x * Rabs x) by (rewrite <- Rabs_mult; symmetry; apply Rabs_pos_eq; nra).
  rewrite E. apply Rmult_le_compat; assumption.
Qed.

Section Observacion19.
Variables (nR d : nat) (Ccal Vcal Wq : nat -> nat -> R) (T : R).
Hypothesis HT : T > 0.

Local Notation w := (weightvec nR d Ccal Wq T).

(* El campo de la Definicion 1, b(p) = sum_i w_i(p) V_i, y G := -b, para que el paso
   p - eta G(p) sea p + eta b(p). *)
Definition o19_Vn (i k : nat) : R := - Vcal i k.
Definition o19_G (p : nat -> R) (k : nat) : R := behaviorvec nR d Ccal o19_Vn Wq T p k.

(* a_i := W_q^T C_i, la clave vista desde el estado. *)
Definition o19_a (i l : nat) : R := sum_f_R0 (fun m => Wq m l * Ccal i m) d.

(* El Jacobiano de G, la identidad de fluctuacion-disipacion en dimension general:
   DG(z)_kl = ( sum_i w_i Vn_ik a_il - G_k sum_j w_j a_jl ) / T. *)
Definition o19_DG (z : nat -> R) (k l : nat) : R :=
  (sum_f_R0 (fun i => w z i * o19_Vn i k * o19_a i l) nR
   - o19_G z k * sum_f_R0 (fun j => w z j * o19_a j l) nR) / T.

Lemma o19_swap (f : nat -> nat -> R) (n m : nat) :
  sum_f_R0 (fun i => sum_f_R0 (fun j => f i j) m) n = sum_f_R0 (fun j => sum_f_R0 (fun i => f i j) n) m.
Proof.
  induction n as [| n IH]; simpl; [reflexivity |].
  rewrite IH, <- fdg_sum_f_R0_plus. reflexivity.
Qed.

Lemma o19_scal_r (f : nat -> R) (c : R) (m : nat) :
  sum_f_R0 f m * c = sum_f_R0 (fun i => f i * c) m.
Proof. induction m as [| m IH]; simpl; [reflexivity | rewrite <- IH; ring]. Qed.

Lemma o19_lin (c : nat -> R) (a : nat -> nat -> R) (u : nat -> R) :
  sum_f_R0 (fun l => sum_f_R0 (fun i => c i * a i l) nR * u l) d
  = sum_f_R0 (fun i => c i * sum_f_R0 (fun l => a i l * u l) d) nR.
Proof.
  rewrite (fdg_sum_f_R0_ext _ (fun l => sum_f_R0 (fun i => c i * (a i l * u l)) nR) d)
    by (intros l _; rewrite o19_scal_r; apply fdg_sum_f_R0_ext; intros; ring).
  rewrite <- o19_swap. apply fdg_sum_f_R0_ext. intros i _. rewrite <- fdg_sum_f_R0_scal. reflexivity.
Qed.

Lemma o19_Ctilde (p0 u : nat -> R) (i : nat) :
  Ctilde d Ccal Wq p0 u i = sum_f_R0 (fun l => o19_a i l * u l) d.
Proof.
  unfold Ctilde, dotv, fdg_mv, o19_a.
  rewrite (fdg_sum_f_R0_ext _ (fun m => sum_f_R0 (fun l => Wq m l * Ccal i m * u l) d) d)
    by (intros m _; rewrite o19_scal_r; apply fdg_sum_f_R0_ext; intros; ring).
  rewrite o19_swap. apply fdg_sum_f_R0_ext. intros l _. rewrite o19_scal_r. reflexivity.
Qed.

Lemma o19_dphi_value (z y u : nat -> R) (k : nat) :
  sum_f_R0 (fun l => o19_DG z k l * u l) d
  = (sum_f_R0 (fun i => w z i * o19_Vn i k * Ctilde d Ccal Wq y u i) nR
     - o19_G z k * sum_f_R0 (fun j => w z j * Ctilde d Ccal Wq y u j) nR) / T.
Proof.
  unfold o19_DG.
  rewrite (fdg_sum_f_R0_ext _
     (fun l => / T * (sum_f_R0 (fun i => (w z i * o19_Vn i k) * o19_a i l) nR * u l)
               - (o19_G z k / T) * (sum_f_R0 (fun j => w z j * o19_a j l) nR * u l)) d)
    by (intros; unfold Rdiv; ring).
  rewrite fdg_sum_f_R0_minus, !fdg_sum_f_R0_scal.
  pose proof (o19_lin (fun i => w z i * o19_Vn i k) o19_a u) as E1. cbv beta in E1.
  pose proof (o19_lin (fun i => w z i) o19_a u) as E2. cbv beta in E2.
  rewrite E1, E2.
  rewrite (fdg_sum_f_R0_ext (fun i => w z i * o19_Vn i k * sum_f_R0 (fun l => o19_a i l * u l) d)
             (fun i => w z i * o19_Vn i k * Ctilde d Ccal Wq y u i) nR)
    by (intros i _; rewrite o19_Ctilde; reflexivity).
  rewrite (fdg_sum_f_R0_ext (fun i => w z i * sum_f_R0 (fun l => o19_a i l * u l) d)
             (fun j => w z j * Ctilde d Ccal Wq y u j) nR)
    by (intros i _; rewrite o19_Ctilde; reflexivity).
  unfold Rdiv. ring.
Qed.

Lemma o19_raw_value (y u : nat -> R) (t : R) (k : nat) :
  sum_f_R0 (fun i => w (alongu y u t) i
                     * (Ctilde d Ccal Wq y u i / T - Susc nR d Ccal Wq T y u t) * o19_Vn i k) nR
  = (sum_f_R0 (fun i => w (alongu y u t) i * o19_Vn i k * Ctilde d Ccal Wq y u i) nR
     - o19_G (alongu y u t) k * sum_f_R0 (fun j => w (alongu y u t) j * Ctilde d Ccal Wq y u j) nR) / T.
Proof.
  rewrite Susc_eq_weighted_avg.
  set (S := sum_f_R0 (fun j => w (alongu y u t) j * (Ctilde d Ccal Wq y u j / T)) nR).
  assert (HS : S = / T * sum_f_R0 (fun j => w (alongu y u t) j * Ctilde d Ccal Wq y u j) nR).
  { unfold S. rewrite <- fdg_sum_f_R0_scal. apply fdg_sum_f_R0_ext. intros; unfold Rdiv; ring. }
  rewrite (fdg_sum_f_R0_ext _
     (fun i => / T * (w (alongu y u t) i * o19_Vn i k * Ctilde d Ccal Wq y u i)
               - S * (w (alongu y u t) i * o19_Vn i k)) nR)
    by (intros; unfold Rdiv; ring).
  rewrite fdg_sum_f_R0_minus, !fdg_sum_f_R0_scal.
  unfold o19_G, behaviorvec. rewrite HS. unfold Rdiv. ring.
Qed.

Lemma o19_dmul_const (f : R -> R) (t l c : R) :
  derivable_pt_lim f t l -> derivable_pt_lim (fun s => f s * c) t (l * c).
Proof.
  intros H.
  assert (Hm := derivable_pt_lim_mult f (fun _ => c) t l 0 H (derivable_pt_lim_const c t)).
  replace (l * c) with (l * (fun _ : R => c) t + f t * 0) by ring. exact Hm.
Qed.

(* La regla de la cadena a lo largo de todo segmento, en todo t. *)
Lemma o19_chain (y u : nat -> R) (k : nat) (t : R) :
  derivable_pt_lim (fun s => o19_G (segpt y u s) k) t (dphi d o19_DG y u k t).
Proof.
  assert (Hraw : derivable_pt_lim
            (fun s => sum_f_R0 (fun i => w (alongu y u s) i * o19_Vn i k) nR) t
            (sum_f_R0 (fun i => w (alongu y u t) i
                     * (Ctilde d Ccal Wq y u i / T - Susc nR d Ccal Wq T y u t) * o19_Vn i k) nR)).
  { apply (sum_f_R0_derivable (fun i s => w (alongu y u s) i * o19_Vn i k)
             (fun i s => w (alongu y u s) i
                     * (Ctilde d Ccal Wq y u i / T - Susc nR d Ccal Wq T y u s) * o19_Vn i k) t nR).
    intros i _. apply o19_dmul_const. apply (weight_along_deriv nR d Ccal Wq T HT). }
  rewrite o19_raw_value in Hraw.
  unfold dphi. rewrite (o19_dphi_value (segpt y u t) y u k).
  exact Hraw.
Qed.


Lemma o19_alpha_ext (u v : nat -> R) : (forall m, u m = v m) ->
  forall i, alphavec d Ccal Wq u i = alphavec d Ccal Wq v i.
Proof.
  intros H i. unfold alphavec, dotv, fdg_mv. apply fdg_sum_f_R0_ext. intros m _. f_equal.
  apply fdg_sum_f_R0_ext. intros l _. rewrite H. reflexivity.
Qed.

Lemma o19_w_ext (u v : nat -> R) : (forall m, u m = v m) -> forall i, w u i = w v i.
Proof.
  intros H i. unfold weightvec, expwvec, Zpartvec. rewrite (o19_alpha_ext u v H i). f_equal.
  apply fdg_sum_f_R0_ext. intros j _. unfold expwvec. rewrite (o19_alpha_ext u v H j). reflexivity.
Qed.

Lemma o19_G_ext (u v : nat -> R) : (forall m, u m = v m) -> forall k, o19_G u k = o19_G v k.
Proof.
  intros H k. unfold o19_G, behaviorvec. apply fdg_sum_f_R0_ext. intros i _.
  rewrite (o19_w_ext u v H i). reflexivity.
Qed.

Lemma o19_w_cont (y u : nat -> R) (i : nat) : continuity (fun t => w (segpt y u t) i).
Proof.
  intro t0. apply derivable_continuous_pt.
  exact (exist _ _ (weight_along_deriv nR d Ccal Wq T HT y u i t0)).
Qed.

Lemma o19_G_cont (y u : nat -> R) (k : nat) : continuity (fun t => o19_G (segpt y u t) k).
Proof.
  unfold o19_G, behaviorvec.
  apply (continuity_sum (fun i t => w (segpt y u t) i * o19_Vn i k)).
  intros i _. apply continuity_scal, o19_w_cont.
Qed.

Lemma o19_DG_cont (y u : nat -> R) (k l : nat) : continuity (fun t => o19_DG (segpt y u t) k l).
Proof.
  unfold o19_DG, Rdiv. apply continuity_scal. apply continuity_minus.
  - apply (continuity_sum (fun i t => w (segpt y u t) i * o19_Vn i k * o19_a i l)).
    intros i _. apply continuity_scal, continuity_scal, o19_w_cont.
  - apply continuity_mult; [apply o19_G_cont |].
    apply (continuity_sum (fun j t => w (segpt y u t) j * o19_a j l)).
    intros j _. apply continuity_scal, o19_w_cont.
Qed.


(* --- pesos, l1, y las cotas por entradas --- *)
Lemma o19_w_pos (z : nat -> R) (i : nat) : 0 < w z i.
Proof. unfold weightvec. apply Rdiv_lt_0_compat; [apply expwvec_pos | apply Zpartvec_pos]. Qed.

Lemma o19_w_sum1 (z : nat -> R) : sum_f_R0 (fun j => w z j) nR = 1.
Proof.
  unfold weightvec.
  rewrite (fdg_sum_f_R0_ext _ (fun j => / Zpartvec nR d Ccal Wq T z * expwvec d Ccal Wq T z j) nR)
    by (intros; unfold Rdiv; ring).
  rewrite fdg_sum_f_R0_scal. unfold Zpartvec.
  pose proof (Zpartvec_pos nR d Ccal Wq T z) as HZ. unfold Zpartvec in HZ. field. lra.
Qed.

Lemma o19_avg_abs (z y : nat -> R) (M : R) :
  (forall i, (i <= nR)%nat -> Rabs (y i) <= M) -> Rabs (sum_f_R0 (fun i => w z i * y i) nR) <= M.
Proof.
  intros H. apply Rabs_le. pose proof (o19_w_sum1 z) as H1.
  assert (Hlo : sum_f_R0 (fun i => w z i * - M) nR <= sum_f_R0 (fun i => w z i * y i) nR).
  { apply o19_sum_le. intros i Hi. apply Rmult_le_compat_l; [left; apply o19_w_pos |].
    exact (proj1 (o19_abs_bounds _ _ (H i Hi))). }
  assert (Hhi : sum_f_R0 (fun i => w z i * y i) nR <= sum_f_R0 (fun i => w z i * M) nR).
  { apply o19_sum_le. intros i Hi. apply Rmult_le_compat_l; [left; apply o19_w_pos |].
    exact (proj2 (o19_abs_bounds _ _ (H i Hi))). }
  assert (H1' : sum_f_R0 (w z) nR = 1) by exact H1.
  rewrite <- o19_scal_r in Hlo, Hhi. try rewrite H1 in Hlo, Hhi. try rewrite H1' in Hlo, Hhi. lra.
Qed.

Definition o19_l1 (v : nat -> R) : R := sum_f_R0 (fun k => Rabs (v k)) d.

Lemma o19_l1_nonneg (v : nat -> R) : 0 <= o19_l1 v.
Proof. unfold o19_l1. apply o19_sum_nonneg. intros; apply Rabs_pos. Qed.

Lemma o19_lin_abs (M v : nat -> R) (e : R) :
  (forall k, (k <= d)%nat -> Rabs (M k) <= e) -> Rabs (sum_f_R0 (fun k => M k * v k) d) <= e * o19_l1 v.
Proof.
  intros H. eapply Rle_trans; [apply o19_abs_sum |].
  unfold o19_l1. rewrite <- fdg_sum_f_R0_scal. apply o19_sum_le. intros k Hk.
  rewrite Rabs_mult. apply Rmult_le_compat_r; [apply Rabs_pos | exact (H k Hk)].
Qed.

Lemma o19_l1_sq (v : nat -> R) : o19_l1 v * o19_l1 v <= INR (S d) * nsq d v.
Proof.
  pose proof (cauchy_schwarz d (fun k => Rabs (v k)) (fun _ => 1)) as H.
  assert (E1 : dotp d (fun k => Rabs (v k)) (fun _ => 1) = o19_l1 v)
    by (unfold dotp, o19_l1; apply fdg_sum_f_R0_ext; intros; ring).
  assert (E2 : nsq d (fun k => Rabs (v k)) = nsq d v).
  { unfold nsq, dotp. apply fdg_sum_f_R0_ext. intros k _.
    rewrite <- Rabs_mult. apply Rabs_pos_eq. nra. }
  assert (E3 : nsq d (fun _ => 1) = INR (S d)).
  { unfold nsq, dotp. rewrite (fdg_sum_f_R0_ext _ (fun _ => 1) d) by (intros; ring).
    rewrite sum_cte. ring. }
  rewrite E1, E2, E3 in H. lra.
Qed.

Lemma o19_qform_abs (M : nat -> nat -> R) (v : nat -> R) (e : R) :
  (forall k l, (k <= d)%nat -> (l <= d)%nat -> Rabs (M k l) <= e) ->
  Rabs (qform d M v) <= e * (o19_l1 v * o19_l1 v).
Proof.
  intros H. unfold qform, dotp, mv.
  eapply Rle_trans; [apply o19_abs_sum |].
  apply Rle_trans with (sum_f_R0 (fun k => Rabs (v k) * (e * o19_l1 v)) d).
  - apply o19_sum_le. intros k Hk. rewrite Rabs_mult.
    apply Rmult_le_compat_l; [apply Rabs_pos |]. apply o19_lin_abs. intros l Hl. apply H; assumption.
  - rewrite <- o19_scal_r. unfold o19_l1. lra.
Qed.

Lemma o19_mv_sq (M : nat -> nat -> R) (v : nat -> R) (e : R) :
  (forall k l, (k <= d)%nat -> (l <= d)%nat -> Rabs (M k l) <= e) ->
  nsq d (mv d M v) <= INR (S d) * (e * e) * (o19_l1 v * o19_l1 v).
Proof.
  intros H. unfold nsq, dotp.
  apply Rle_trans with (sum_f_R0 (fun _ => (e * o19_l1 v) * (e * o19_l1 v)) d).
  - apply o19_sum_le. intros k Hk. apply o19_sq_le. unfold mv.
    apply o19_lin_abs. intros l Hl. apply H; assumption.
  - rewrite sum_cte. right. ring.
Qed.

Definition o19_BV : R := sum_f_R0 (fun i => sum_f_R0 (fun k => Rabs (Vcal i k)) d) nR.
Definition o19_BA : R := sum_f_R0 (fun i => sum_f_R0 (fun l => Rabs (o19_a i l)) d) nR.

Lemma o19_double_bound (f : nat -> nat -> R) (i k : nat) : (i <= nR)%nat -> (k <= d)%nat ->
  Rabs (f i k) <= sum_f_R0 (fun i => sum_f_R0 (fun k => Rabs (f i k)) d) nR.
Proof.
  intros Hi Hk.
  apply Rle_trans with (sum_f_R0 (fun k => Rabs (f i k)) d).
  - apply (o19_term_le_sum (fun k => Rabs (f i k)) d k); [intros; apply Rabs_pos | exact Hk].
  - apply (o19_term_le_sum (fun i => sum_f_R0 (fun k => Rabs (f i k)) d) nR i); [| exact Hi].
    intros; apply o19_sum_nonneg; intros; apply Rabs_pos.
Qed.

Lemma o19_BV_nonneg : 0 <= o19_BV.
Proof. unfold o19_BV. apply o19_sum_nonneg; intros; apply o19_sum_nonneg; intros; apply Rabs_pos. Qed.
Lemma o19_BA_nonneg : 0 <= o19_BA.
Proof. unfold o19_BA. apply o19_sum_nonneg; intros; apply o19_sum_nonneg; intros; apply Rabs_pos. Qed.

Lemma o19_G_bound (z : nat -> R) (k : nat) : (k <= d)%nat -> Rabs (o19_G z k) <= o19_BV.
Proof.
  intros Hk. unfold o19_G, behaviorvec. apply o19_avg_abs. intros i Hi.
  unfold o19_Vn. rewrite Rabs_Ropp. apply (o19_double_bound Vcal); assumption.
Qed.

Definition o19_e : R := 2 * o19_BV * o19_BA / T.

Lemma o19_DG_bound (z : nat -> R) (k l : nat) : (k <= d)%nat -> (l <= d)%nat ->
  Rabs (o19_DG z k l) <= o19_e.
Proof.
  intros Hk Hl. unfold o19_DG, o19_e, Rdiv.
  rewrite Rabs_mult, (Rabs_pos_eq (/ T)) by (left; apply Rinv_0_lt_compat; lra).
  apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; lra |].
  assert (HA : Rabs (sum_f_R0 (fun i => w z i * o19_Vn i k * o19_a i l) nR) <= o19_BV * o19_BA).
  { rewrite (fdg_sum_f_R0_ext _ (fun i => w z i * (o19_Vn i k * o19_a i l)) nR) by (intros; ring).
    apply o19_avg_abs. intros i Hi. rewrite Rabs_mult. unfold o19_Vn. rewrite Rabs_Ropp.
    apply Rmult_le_compat; try apply Rabs_pos;
      [apply (o19_double_bound Vcal) | apply (o19_double_bound o19_a)]; assumption. }
  assert (HC : Rabs (sum_f_R0 (fun j => w z j * o19_a j l) nR) <= o19_BA).
  { apply o19_avg_abs. intros j Hj. apply (o19_double_bound o19_a); assumption. }
  pose proof (o19_G_bound z k Hk) as HB.
  pose proof o19_BV_nonneg. pose proof o19_BA_nonneg.
  eapply Rle_trans; [apply Rabs_triang |]. rewrite Rabs_Ropp, Rabs_mult.
  assert (Rabs (o19_G z k) * Rabs (sum_f_R0 (fun j => w z j * o19_a j l) nR) <= o19_BV * o19_BA)
    by (apply Rmult_le_compat; try apply Rabs_pos; assumption).
  lra.
Qed.

Lemma o19_S_bound (z : nat -> R) (k l : nat) : (k <= d)%nat -> (l <= d)%nat ->
  Rabs (Sfield o19_DG z k l) <= o19_e.
Proof.
  intros Hk Hl. unfold Sfield, Rdiv. rewrite Rabs_mult, (Rabs_pos_eq (/ 2)) by lra.
  pose proof (o19_DG_bound z k l Hk Hl). pose proof (o19_DG_bound z l k Hl Hk).
  pose proof (Rabs_triang (o19_DG z k l) (o19_DG z l k)). lra.
Qed.

Lemma o19_K_bound (z : nat -> R) (k l : nat) : (k <= d)%nat -> (l <= d)%nat ->
  Rabs (Kfield o19_DG z k l) <= o19_e.
Proof.
  intros Hk Hl. unfold Kfield, Rdiv. rewrite Rabs_mult, (Rabs_pos_eq (/ 2)) by lra.
  pose proof (o19_DG_bound z k l Hk Hl). pose proof (o19_DG_bound z l k Hl Hk).
  pose proof (Rabs_triang (o19_DG z k l) (- o19_DG z l k)). rewrite Rabs_Ropp in *. unfold Rminus. lra.
Qed.


(* --- la parte simetrica: varianza de la parte atada menos covarianza de Delta --- *)
Lemma o19_qform_transp (M : nat -> nat -> R) (v : nat -> R) :
  sum_f_R0 (fun k => v k * sum_f_R0 (fun l => M l k * v l) d) d
  = sum_f_R0 (fun k => v k * sum_f_R0 (fun l => M k l * v l) d) d.
Proof.
  rewrite (fdg_sum_f_R0_ext _ (fun k => sum_f_R0 (fun l => v k * M l k * v l) d) d)
    by (intros k _; rewrite <- fdg_sum_f_R0_scal; apply fdg_sum_f_R0_ext; intros; ring).
  rewrite o19_swap. apply fdg_sum_f_R0_ext. intros l _.
  rewrite <- fdg_sum_f_R0_scal. apply fdg_sum_f_R0_ext. intros; ring.
Qed.

Lemma o19_qform_sym (z v : nat -> R) : qform d (Sfield o19_DG z) v = qform d (o19_DG z) v.
Proof.
  unfold qform, dotp, mv, Sfield.
  rewrite (fdg_sum_f_R0_ext _
     (fun k => / 2 * (v k * sum_f_R0 (fun l => o19_DG z k l * v l) d)
               + / 2 * (v k * sum_f_R0 (fun l => o19_DG z l k * v l) d)) d).
  2: { intros k _.
       assert (E : sum_f_R0 (fun l => (o19_DG z k l + o19_DG z l k) / 2 * v l) d
                   = / 2 * sum_f_R0 (fun l => o19_DG z k l * v l) d
                     + / 2 * sum_f_R0 (fun l => o19_DG z l k * v l) d).
       { rewrite <- !fdg_sum_f_R0_scal, <- fdg_sum_f_R0_plus. apply fdg_sum_f_R0_ext.
         intros; unfold Rdiv; ring. }
       rewrite E. ring. }
  rewrite fdg_sum_f_R0_plus, !fdg_sum_f_R0_scal, (o19_qform_transp (o19_DG z) v). field.
Qed.

Definition o19_X (v : nat -> R) (i : nat) : R := Ctilde d Ccal Wq v v i.
Definition o19_Dl (c : R) (i k : nat) : R := Vcal i k - c * o19_a i k.
Definition o19_D (c : R) (v : nat -> R) (i : nat) : R := sum_f_R0 (fun k => o19_Dl c i k * v k) d.
Definition o19_mean (z f : nat -> R) : R := sum_f_R0 (fun i => w z i * f i) nR.
Definition o19_var (z v : nat -> R) : R :=
  sum_f_R0 (fun i => w z i * (o19_X v i * o19_X v i)) nR - o19_mean z (o19_X v) * o19_mean z (o19_X v).
Definition o19_cov (c : R) (z v : nat -> R) : R :=
  sum_f_R0 (fun i => w z i * (o19_D c v i * o19_X v i)) nR - o19_mean z (o19_D c v) * o19_mean z (o19_X v).

Lemma o19_Vn_v (c : R) (v : nat -> R) (i : nat) :
  sum_f_R0 (fun k => o19_Vn i k * v k) d = - (c * o19_X v i + o19_D c v i).
Proof.
  unfold o19_X. rewrite o19_Ctilde. unfold o19_D, o19_Dl, o19_Vn.
  rewrite (fdg_sum_f_R0_ext _ (fun k => (- c) * (o19_a i k * v k) - ((Vcal i k - c * o19_a i k) * v k)) d)
    by (intros; ring).
  rewrite fdg_sum_f_R0_minus, fdg_sum_f_R0_scal. ring.
Qed.

Lemma o19_qform_DG (c : R) (z v : nat -> R) :
  qform d (o19_DG z) v = (- c / T) * o19_var z v - o19_cov c z v / T.
Proof.
  unfold qform, dotp, mv.
  rewrite (fdg_sum_f_R0_ext _
     (fun k => / T * (sum_f_R0 (fun i => (w z i * o19_X v i) * o19_Vn i k) nR * v k)
               - (o19_mean z (o19_X v) / T) * (sum_f_R0 (fun i => w z i * o19_Vn i k) nR * v k)) d).
  2: { intros k _. rewrite (o19_dphi_value z v v k). unfold o19_G, behaviorvec, o19_mean, o19_X.
       rewrite (fdg_sum_f_R0_ext (fun i => w z i * o19_Vn i k * Ctilde d Ccal Wq v v i)
                  (fun i => w z i * Ctilde d Ccal Wq v v i * o19_Vn i k) nR) by (intros; ring).
       unfold Rdiv. ring. }
  rewrite fdg_sum_f_R0_minus, !fdg_sum_f_R0_scal.
  pose proof (o19_lin (fun i => w z i * o19_X v i) o19_Vn v) as E1. cbv beta in E1. rewrite E1.
  pose proof (o19_lin (fun i => w z i) o19_Vn v) as E2. cbv beta in E2. rewrite E2.
  rewrite (fdg_sum_f_R0_ext (fun i => w z i * o19_X v i * sum_f_R0 (fun l => o19_Vn i l * v l) d)
             (fun i => (- c) * (w z i * (o19_X v i * o19_X v i)) - w z i * (o19_D c v i * o19_X v i)) nR)
    by (intros; rewrite (o19_Vn_v c); ring).
  rewrite (fdg_sum_f_R0_ext (fun i => w z i * sum_f_R0 (fun l => o19_Vn i l * v l) d)
             (fun i => (- c) * (w z i * o19_X v i) - w z i * o19_D c v i) nR)
    by (intros; rewrite (o19_Vn_v c); ring).
  rewrite !fdg_sum_f_R0_minus, !fdg_sum_f_R0_scal.
  unfold o19_var, o19_cov, o19_mean. unfold Rdiv. ring.
Qed.

Definition o19_BD (c : R) : R := sum_f_R0 (fun i => sum_f_R0 (fun k => Rabs (o19_Dl c i k)) d) nR.

Lemma o19_BD_nonneg (c : R) : 0 <= o19_BD c.
Proof. unfold o19_BD. apply o19_sum_nonneg; intros; apply o19_sum_nonneg; intros; apply Rabs_pos. Qed.

Lemma o19_X_bound (v : nat -> R) (i : nat) : (i <= nR)%nat -> Rabs (o19_X v i) <= o19_BA * o19_l1 v.
Proof.
  intros Hi. unfold o19_X. rewrite o19_Ctilde. apply o19_lin_abs. intros l Hl.
  apply (o19_double_bound o19_a); assumption.
Qed.

Lemma o19_D_bound (c : R) (v : nat -> R) (i : nat) : (i <= nR)%nat -> Rabs (o19_D c v i) <= o19_BD c * o19_l1 v.
Proof.
  intros Hi. unfold o19_D. apply o19_lin_abs. intros k Hk.
  apply (o19_double_bound (o19_Dl c)); assumption.
Qed.

Lemma o19_cov_bound (c : R) (z v : nat -> R) :
  Rabs (o19_cov c z v) <= 2 * (o19_BD c * o19_BA) * (o19_l1 v * o19_l1 v).
Proof.
  pose proof (o19_l1_nonneg v) as Hl1. pose proof (o19_BD_nonneg c) as HBD. pose proof o19_BA_nonneg as HBA.
  assert (Hc1 : Rabs (sum_f_R0 (fun i => w z i * (o19_D c v i * o19_X v i)) nR)
               <= (o19_BD c * o19_l1 v) * (o19_BA * o19_l1 v)).
  { apply o19_avg_abs. intros i Hi. rewrite Rabs_mult.
    apply Rmult_le_compat; try apply Rabs_pos; [apply o19_D_bound | apply o19_X_bound]; assumption. }
  assert (Hc2 : Rabs (o19_mean z (o19_D c v)) <= o19_BD c * o19_l1 v)
    by (apply o19_avg_abs; intros; apply o19_D_bound; assumption).
  assert (Hc3 : Rabs (o19_mean z (o19_X v)) <= o19_BA * o19_l1 v)
    by (apply o19_avg_abs; intros; apply o19_X_bound; assumption).
  assert (Hc4 : Rabs (o19_mean z (o19_D c v)) * Rabs (o19_mean z (o19_X v))
               <= (o19_BD c * o19_l1 v) * (o19_BA * o19_l1 v))
    by (apply Rmult_le_compat; try apply Rabs_pos; assumption).
  unfold o19_cov. eapply Rle_trans; [apply Rabs_triang |]. rewrite Rabs_Ropp, Rabs_mult. lra.
Qed.


(* --- la bola: el margen r0 del enunciado, y las tres cotas del Jacobiano --- *)
Definition o19_DC (c : R) : R := 2 * (o19_BD c * o19_BA) * INR (S d) / T.
Definition o19_m (D r0 : R) : R := sqrt (r0 - D).
Definition o19_s : R := o19_e * INR (S d) + 1.
Definition o19_kap : R := INR (S d) * o19_e.

(* La cota explicita: o19_DC acota la contribucion de Delta para TODO peso, asi que es un D
   admisible en la seccion Ball. Es una instancia de la hipotesis (i), no la hipotesis. *)
Lemma o19_cov_explicit (c : R) (z v : nat -> R) : o19_cov c z v / T <= o19_DC c * nsq d v.
Proof.
  pose proof (o19_cov_bound c z v) as Hc. pose proof (Rle_abs (o19_cov c z v)) as Ha.
  pose proof (o19_l1_sq v) as Hl. pose proof (o19_BD_nonneg c). pose proof o19_BA_nonneg.
  assert (Hk : 0 <= 2 * (o19_BD c * o19_BA)) by nra.
  assert (H2 : 2 * (o19_BD c * o19_BA) * (o19_l1 v * o19_l1 v) <= 2 * (o19_BD c * o19_BA) * (INR (S d) * nsq d v))
    by (apply Rmult_le_compat_l; assumption).
  assert (HT' : 0 < / T) by (apply Rinv_0_lt_compat; lra).
  assert (H3 : o19_cov c z v * / T <= 2 * (o19_BD c * o19_BA) * (INR (S d) * nsq d v) * / T)
    by (apply Rmult_le_compat_r; lra).
  unfold o19_DC. unfold Rdiv in *. nra.
Qed.

Lemma o19_e_nonneg : 0 <= o19_e.
Proof.
  unfold o19_e, Rdiv. pose proof o19_BV_nonneg. pose proof o19_BA_nonneg.
  apply Rmult_le_pos; [nra | left; apply Rinv_0_lt_compat; lra].
Qed.

Lemma o19_INR_pos : 0 < INR (S d).
Proof. apply lt_0_INR. lia. Qed.

Lemma o19_s_pos : 0 < o19_s.
Proof. unfold o19_s. pose proof o19_e_nonneg. pose proof o19_INR_pos. nra. Qed.

Lemma o19_kap_nonneg : 0 <= o19_kap.
Proof. unfold o19_kap. pose proof o19_e_nonneg. pose proof o19_INR_pos. nra. Qed.

Lemma o19_S_hi (z v : nat -> R) : qform d (Sfield o19_DG z) v <= o19_s * o19_s * nsq d v.
Proof.
  pose proof (o19_qform_abs (Sfield o19_DG z) v o19_e (o19_S_bound z)) as H.
  pose proof (o19_l1_sq v) as Hl. pose proof (nsq_nonneg d v) as HN.
  pose proof o19_e_nonneg as He. pose proof o19_INR_pos as HI.
  pose proof (Rle_abs (qform d (Sfield o19_DG z) v)) as Ha.
  assert (H2 : o19_e * (o19_l1 v * o19_l1 v) <= o19_e * (INR (S d) * nsq d v))
    by (apply Rmult_le_compat_l; assumption).
  assert (H3 : o19_e * INR (S d) * nsq d v <= o19_s * o19_s * nsq d v).
  { apply Rmult_le_compat_r; [exact HN |]. unfold o19_s. nra. }
  lra.
Qed.

Lemma o19_K_hi (z v : nat -> R) : nsq d (mv d (Kfield o19_DG z) v) <= o19_kap * o19_kap * nsq d v.
Proof.
  pose proof (o19_mv_sq (Kfield o19_DG z) v o19_e (o19_K_bound z)) as H.
  pose proof (o19_l1_sq v) as Hl. pose proof o19_e_nonneg as He. pose proof o19_INR_pos as HI.
  assert (H2 : INR (S d) * (o19_e * o19_e) * (o19_l1 v * o19_l1 v)
               <= INR (S d) * (o19_e * o19_e) * (INR (S d) * nsq d v))
    by (apply Rmult_le_compat_l; [nra | exact Hl]).
  unfold o19_kap. nra.
Qed.

Section Ball.
Variables (c r0 D r : R) (xh : nat -> R).
Hypothesis Hr : 0 < r.
(* el margen de coercividad de la parte atada-saciada en la region acotada K: aca, la bola.
   Observacion19Margin.v lo DERIVA de la admisibilidad (o19_margin_derived). *)
Hypothesis Hmargin : forall z, in_ball d xh r z -> forall v, r0 * nsq d v <= (- c / T) * o19_var z v.
(* (i), como la enuncia el paper: la contribucion de Delta a la parte simetrica,
   Cov_w(Delta.v, a.v)/T, queda estrictamente dentro del margen en K. o19_cov_explicit muestra
   que D := o19_DC c sirve siempre. *)
Hypothesis Hcov : forall z, in_ball d xh r z -> forall v, o19_cov c z v / T <= D * nsq d v.
Hypothesis Hgap : D < r0.

Lemma o19_m_sq : o19_m D r0 * o19_m D r0 = r0 - D.
Proof. unfold o19_m. apply sqrt_sqrt. lra. Qed.

Lemma o19_m_pos : 0 < o19_m D r0.
Proof. unfold o19_m. apply sqrt_lt_R0. lra. Qed.

Lemma o19_S_lo (z : nat -> R) : in_ball d xh r z ->
  forall v, o19_m D r0 * o19_m D r0 * nsq d v <= qform d (Sfield o19_DG z) v.
Proof.
  intros Hz v. rewrite o19_qform_sym, (o19_qform_DG c), o19_m_sq.
  pose proof (Hmargin z Hz v) as Hm. pose proof (Hcov z Hz v) as Hc.
  unfold Rdiv in *. lra.
Qed.

Lemma o19_in_ball_center : in_ball d xh r xh.
Proof.
  unfold in_ball, nsq, dotp, vsub.
  rewrite (fdg_sum_f_R0_ext _ (fun _ => 0) d) by (intros; ring).
  rewrite sum_cte. nra.
Qed.

Lemma o19_m_le_s : o19_m D r0 <= o19_s.
Proof.
  pose proof (o19_S_lo xh o19_in_ball_center (fun _ => 1)) as Hlo.
  pose proof (o19_S_hi xh (fun _ => 1)) as Hhi.
  assert (HN : nsq d (fun _ => 1) = INR (S d)).
  { unfold nsq, dotp. rewrite (fdg_sum_f_R0_ext _ (fun _ => 1) d) by (intros; ring).
    rewrite sum_cte. ring. }
  rewrite HN in Hlo, Hhi. pose proof o19_INR_pos. pose proof o19_m_pos. pose proof o19_s_pos.
  assert (o19_m D r0 * o19_m D r0 <= o19_s * o19_s).
  { apply (Rmult_le_reg_r (INR (S d))); [assumption | lra]. }
  nra.
Qed.

Lemma o19_mbeta_le_one :
  o19_m D r0 * o19_m D r0 * beta_link o19_s (o19_m D r0) o19_kap <= 1.
Proof.
  pose proof o19_m_pos as Hm. pose proof o19_s_pos as Hs. pose proof o19_kap_nonneg as Hk.
  pose proof o19_m_le_s as Hms.
  assert (Hq : 0 <= o19_kap / o19_m D r0) by (unfold Rdiv; apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra]).
  unfold beta_link.
  set (X := (o19_s + o19_kap / o19_m D r0) * (o19_s + o19_kap / o19_m D r0)).
  assert (HX : o19_m D r0 * o19_m D r0 <= X) by (unfold X; nra).
  assert (HX0 : 0 < X) by nra.
  apply (Rmult_le_reg_r X); [exact HX0 |].
  rewrite Rmult_assoc, Rinv_l, Rmult_1_r by lra. lra.
Qed.

Lemma o19_segment :
  forall x y, in_ball d xh r x -> in_ball d xh r y ->
  exists Sb Kb : nat -> nat -> R,
    (forall i j, Sb i j = Sb j i) /\
    (forall v, dotp d v (mv d Kb v) = 0) /\
    (forall v, o19_m D r0 * o19_m D r0 * nsq d v <= qform d Sb v) /\
    (forall v, qform d Sb v <= o19_s * o19_s * nsq d v) /\
    (forall v, nsq d (mv d Kb v) <= o19_kap * o19_kap * nsq d v) /\
    (forall i, (i <= d)%nat -> o19_G x i - o19_G y i = mv d Sb (vsub x y) i + mv d Kb (vsub x y) i).
Proof.
  exact (segment_average_from_jacobian d o19_G o19_DG o19_G_ext o19_chain o19_DG_cont
           xh r (o19_m D r0) o19_s o19_kap o19_kap_nonneg
           o19_S_lo (fun z _ v => o19_S_hi z v) (fun z _ v => o19_K_hi z v)).
Qed.

(* El residuo en el centro: si xh es el punto fijo atado (sum_i w_i a_i = 0, el gradiente
   de phi se anula), el paso solo mueve por la parte Delta, eta |sum_i w_i Delta_i|. *)
Lemma o19_residual (eta : R) : 0 <= eta ->
  (forall k, (k <= d)%nat -> sum_f_R0 (fun i => w xh i * o19_a i k) nR = 0) ->
  nrm d (vsub (stepF o19_G eta xh) xh)
  = eta * nrm d (fun k => sum_f_R0 (fun i => w xh i * o19_Dl c i k) nR).
Proof.
  intros Heta Htied.
  assert (E : nsq d (vsub (stepF o19_G eta xh) xh)
              = (eta * eta) * nsq d (fun k => sum_f_R0 (fun i => w xh i * o19_Dl c i k) nR)).
  { unfold nsq, dotp. rewrite <- fdg_sum_f_R0_scal. apply fdg_sum_f_R0_ext. intros k Hk.
    unfold vsub, stepF, o19_G, behaviorvec, o19_Vn.
    assert (Hb : sum_f_R0 (fun i => w xh i * - Vcal i k) nR
                 = - (c * sum_f_R0 (fun i => w xh i * o19_a i k) nR)
                   - sum_f_R0 (fun i => w xh i * o19_Dl c i k) nR).
    { rewrite <- fdg_sum_f_R0_scal.
      rewrite (fdg_sum_f_R0_ext (fun i => w xh i * - Vcal i k)
                 (fun i => - (c * (w xh i * o19_a i k)) - w xh i * o19_Dl c i k) nR)
        by (intros; unfold o19_Dl; ring).
      rewrite fdg_sum_f_R0_minus.
      rewrite (fdg_sum_f_R0_ext (fun i => - (c * (w xh i * o19_a i k))) (fun i => (-1) * (c * (w xh i * o19_a i k))) nR)
        by (intros; ring).
      rewrite fdg_sum_f_R0_scal. ring. }
    rewrite Hb, (Htied k Hk). ring. }
  unfold nrm. rewrite E, sqrt_mult_alt by nra. rewrite sqrt_square by exact Heta. reflexivity.
Qed.

(* OBSERVACION 19(ii), para la dinamica REAL: sin cota o(|x|) importada. *)
Theorem observacion19_ii_real (eta : R) :
  0 < eta ->
  eta < 2 * beta_link o19_s (o19_m D r0) o19_kap ->
  (forall k, (k <= d)%nat -> sum_f_R0 (fun i => w xh i * o19_a i k) nR = 0) ->
  eta * nrm d (fun k => sum_f_R0 (fun i => w xh i * o19_Dl c i k) nR)
    <= (1 - ccoco (o19_m D r0 * o19_m D r0) (beta_link o19_s (o19_m D r0) o19_kap) eta) * r ->
  (exists p, in_ball d xh r p /\ nsq d (vsub (stepF o19_G eta p) p) = 0)
  /\ (forall p q, in_ball d xh r p -> in_ball d xh r q ->
        nsq d (vsub (stepF o19_G eta p) p) = 0 -> nsq d (vsub (stepF o19_G eta q) q) = 0 ->
        nsq d (vsub p q) = 0)
  /\ (forall x y, in_ball d xh r x -> in_ball d xh r y ->
        nsq d (vsub (stepF o19_G eta x) (stepF o19_G eta y))
        <= qcoco (o19_m D r0 * o19_m D r0) (beta_link o19_s (o19_m D r0) o19_kap) eta * nsq d (vsub x y))
  /\ qcoco (o19_m D r0 * o19_m D r0) (beta_link o19_s (o19_m D r0) o19_kap) eta < 1.
Proof.
  intros Heta Hlt Htied Hres.
  pose proof o19_m_pos as Hm. pose proof o19_s_pos as Hs. pose proof o19_kap_nonneg as Hk.
  pose proof (beta_link_pos _ _ _ Hs Hm Hk) as Hb.
  pose proof o19_mbeta_le_one as Hmb.
  assert (Hmm : 0 < o19_m D r0 * o19_m D r0) by nra.
  rewrite <- (o19_residual eta (Rlt_le _ _ Heta) Htied) in Hres.
  destruct (jacobian_bounds_give_local_H1 d o19_G xh r Hr o19_s (o19_m D r0) o19_kap Hs Hm Hk
              o19_segment eta Heta Hlt Hmb Hres) as [Hex Huq].
  split; [exact Hex |]. split; [exact Huq |]. split.
  - apply (monotone_cocoercive_step_contracts d o19_G xh r _ _ eta Hb Heta (Rlt_le _ _ Hlt)).
    + exact (monotone_on_ball d o19_G xh r o19_s (o19_m D r0) o19_kap o19_segment).
    + exact (cocoercive_on_ball d o19_G xh r o19_s (o19_m D r0) o19_kap Hs Hm Hk o19_segment).
  - pose proof (ccoco_lt_one _ _ eta Hmm Hb Heta Hmb Hlt) as H1.
    pose proof (ccoco_sq _ _ eta Hmm Hb Hmb) as H2.
    assert (H0 : 0 <= ccoco (o19_m D r0 * o19_m D r0) (beta_link o19_s (o19_m D r0) o19_kap) eta)
      by (unfold ccoco; apply sqrt_pos).
    rewrite <- H2. nra.
Qed.

End Ball.
End Observacion19.

(* NO VACUIDAD: d = 0, dos regiones en +1 y -1, W_q = 1, T = 1, c = -1 y Delta = 0 (sobre
   la linea atada), bola de radio 1 en el punto fijo atado p = 0. El margen es r0 = 1/9:
   Var_w(a.v) = 4 w_0 w_1 v^2 = 4 v^2 / (e^z + e^-z)^2 >= v^2/9 porque e^(+-z) <= e < 3. *)
Definition o19_pmC (i j : nat) : R := match i with O => 1 | _ => -1 end.
Definition o19_pmV (i k : nat) : R := match i with O => -1 | _ => 1 end.
Local Notation pmW := (fun _ _ : nat => 1).

Lemma o19_pm_w0 (z : nat -> R) :
  weightvec 1 0 o19_pmC pmW 1 z 0 = exp (z 0%nat) / (exp (z 0%nat) + exp (- z 0%nat)).
Proof.
  unfold weightvec, Zpartvec, expwvec, alphavec, dotv, fdg_mv, o19_pmC. simpl.
  replace (1 * z 0%nat * 1 / 1) with (z 0%nat) by field.
  replace (1 * z 0%nat * -1 / 1) with (- z 0%nat) by field. reflexivity.
Qed.

Lemma o19_pm_w1 (z : nat -> R) :
  weightvec 1 0 o19_pmC pmW 1 z 1 = exp (- z 0%nat) / (exp (z 0%nat) + exp (- z 0%nat)).
Proof.
  unfold weightvec, Zpartvec, expwvec, alphavec, dotv, fdg_mv, o19_pmC. simpl.
  replace (1 * z 0%nat * 1 / 1) with (z 0%nat) by field.
  replace (1 * z 0%nat * -1 / 1) with (- z 0%nat) by field. reflexivity.
Qed.

Lemma o19_pm_X0 (v : nat -> R) : o19_X 0 o19_pmC pmW v 0 = v 0%nat.
Proof. unfold o19_X, Ctilde, dotv, fdg_mv, o19_pmC. simpl. ring. Qed.
Lemma o19_pm_X1 (v : nat -> R) : o19_X 0 o19_pmC pmW v 1 = - v 0%nat.
Proof. unfold o19_X, Ctilde, dotv, fdg_mv, o19_pmC. simpl. ring. Qed.

Lemma o19_pm_margin (z v : nat -> R) : in_ball 0 (fun _ => 0) 1 z ->
  / 9 * nsq 0 v <= (- (-1) / 1) * o19_var 1 0 o19_pmC pmW 1 z v.
Proof.
  intros Hz. unfold in_ball, nsq, dotp, vsub in Hz. simpl in Hz.
  unfold o19_var, o19_mean. simpl. rewrite o19_pm_w0, o19_pm_w1, o19_pm_X0, o19_pm_X1.
  unfold nsq, dotp. simpl.
  set (a := exp (z 0%nat)). set (b := exp (- z 0%nat)).
  assert (Ha : 0 < a) by apply exp_pos. assert (Hb : 0 < b) by apply exp_pos.
  assert (Hab : a * b = 1) by (unfold a, b; rewrite <- exp_plus; replace (z 0%nat + - z 0%nat) with 0 by ring; apply exp_0).
  assert (Hz1 : -1 <= z 0%nat <= 1) by nra.
  assert (Ha3 : a <= 3).
  { unfold a. apply Rle_trans with (exp 1); [| exact exp_le_3].
    destruct (Req_dec (z 0%nat) 1) as [-> | Hne]; [lra | left; apply exp_increasing; lra]. }
  assert (Hb3 : b <= 3).
  { unfold b. apply Rle_trans with (exp 1); [| exact exp_le_3].
    destruct (Req_dec (- z 0%nat) 1) as [-> | Hne]; [lra | left; apply exp_increasing; lra]. }
  set (u := v 0%nat).
  assert (E : - (-1) / 1 * (a / (a + b) * (u * u) + b / (a + b) * (- u * - u)
               - (a / (a + b) * u + b / (a + b) * - u) * (a / (a + b) * u + b / (a + b) * - u))
              = 4 * (a * b) * (u * u) / ((a + b) * (a + b))) by (field; lra).
  rewrite E, Hab.
  assert (HS : 0 < (a + b) * (a + b)) by nra.
  assert (HS36 : (a + b) * (a + b) <= 36) by nra.
  unfold Rdiv. apply (Rmult_le_reg_r ((a + b) * (a + b))); [exact HS |].
  rewrite (Rmult_assoc (4 * 1 * (u * u))), Rinv_l, Rmult_1_r by lra.
  assert (Hu : 0 <= u * u) by nra. nra.
Qed.

Lemma o19_pm_Dl_zero (i k : nat) : (i <= 1)%nat -> (k <= 0)%nat ->
  o19_Dl 0 o19_pmC o19_pmV pmW (-1) i k = 0.
Proof.
  intros Hi Hk. replace k with 0%nat by lia.
  destruct i as [| [| i]]; [| | lia]; unfold o19_Dl, o19_a, o19_pmV, o19_pmC; simpl; ring.
Qed.

Lemma o19_pm_BD : o19_BD 1 0 o19_pmC o19_pmV pmW (-1) = 0.
Proof.
  unfold o19_BD.
  rewrite (fdg_sum_f_R0_ext _ (fun _ => 0) 1).
  - rewrite sum_cte. ring.
  - intros i Hi. rewrite (fdg_sum_f_R0_ext _ (fun _ => 0) 0).
    + rewrite sum_cte. ring.
    + intros k Hk. rewrite (o19_pm_Dl_zero i k Hi Hk). apply Rabs_R0.
Qed.

Lemma o19_pm_gap : o19_DC 1 0 o19_pmC o19_pmV pmW 1 (-1) < / 9.
Proof. unfold o19_DC. rewrite o19_pm_BD. replace (2 * (0 * o19_BA 1 0 o19_pmC pmW) * INR 1 / 1) with 0 by field. lra. Qed.

Lemma o19_pm_tied (k : nat) : (k <= 0)%nat ->
  sum_f_R0 (fun i => weightvec 1 0 o19_pmC pmW 1 (fun _ => 0) i * o19_a 0 o19_pmC pmW i k) 1 = 0.
Proof.
  intros Hk. replace k with 0%nat by lia. simpl. rewrite o19_pm_w0, o19_pm_w1.
  unfold o19_a, o19_pmC. simpl. rewrite Ropp_0. field.
  pose proof (exp_pos 0). lra.
Qed.

Theorem o19_pm_witness :
  exists eta q : R, 0 < eta /\ 0 <= q < 1 /\
    (exists p, in_ball 0 (fun _ => 0) 1 p
               /\ nsq 0 (vsub (stepF (o19_G 1 0 o19_pmC o19_pmV pmW 1) eta p) p) = 0) /\
    (forall x y, in_ball 0 (fun _ => 0) 1 x -> in_ball 0 (fun _ => 0) 1 y ->
       nsq 0 (vsub (stepF (o19_G 1 0 o19_pmC o19_pmV pmW 1) eta x) (stepF (o19_G 1 0 o19_pmC o19_pmV pmW 1) eta y))
       <= q * nsq 0 (vsub x y)).
Proof.
  assert (HT : (1 : R) > 0) by lra.
  set (m := o19_m (o19_DC 1 0 o19_pmC o19_pmV pmW 1 (-1)) (/ 9)).
  set (s := o19_s 1 0 o19_pmC o19_pmV pmW 1).
  set (k := o19_kap 1 0 o19_pmC o19_pmV pmW 1).
  set (D := o19_DC 1 0 o19_pmC o19_pmV pmW 1 (-1)) in *.
  assert (Hcov : forall z, in_ball 0 (fun _ => 0) 1 z -> forall v,
            o19_cov 1 0 o19_pmC o19_pmV pmW 1 (-1) z v / 1 <= D * nsq 0 v)
    by (intros z _ v; exact (o19_cov_explicit 1 0 o19_pmC o19_pmV pmW 1 HT (-1) z v)).
  pose proof (o19_m_pos (/ 9) D o19_pm_gap) as Hm. fold m in Hm.
  pose proof (o19_s_pos 1 0 o19_pmC o19_pmV pmW 1 HT) as Hs. fold s in Hs.
  pose proof (o19_kap_nonneg 1 0 o19_pmC o19_pmV pmW 1 HT) as Hk. fold k in Hk.
  pose proof (beta_link_pos s m k Hs Hm Hk) as Hb.
  pose proof (o19_mbeta_le_one 1 0 o19_pmC o19_pmV pmW 1 HT (-1) (/ 9) D 1 (fun _ => 0)
                (fun z Hz v => o19_pm_margin z v Hz) Hcov o19_pm_gap) as Hmb. fold m s k in Hmb.
  assert (Hlt : beta_link s m k < 2 * beta_link s m k) by lra.
  assert (Hmm : 0 < m * m) by nra.
  pose proof (ccoco_lt_one (m * m) (beta_link s m k) (beta_link s m k) Hmm Hb Hb Hmb Hlt) as Hc1.
  assert (Hc0 : 0 <= ccoco (m * m) (beta_link s m k) (beta_link s m k)) by (unfold ccoco; apply sqrt_pos).
  assert (Hres : beta_link s m k
                 * nrm 0 (fun k0 => sum_f_R0 (fun i => weightvec 1 0 o19_pmC pmW 1 (fun _ => 0) i
                                                       * o19_Dl 0 o19_pmC o19_pmV pmW (-1) i k0) 1)
                 <= (1 - ccoco (m * m) (beta_link s m k) (beta_link s m k)) * 1).
  { unfold nrm, nsq, dotp. simpl. rewrite !o19_pm_Dl_zero by lia.
    replace ((weightvec 1 0 o19_pmC pmW 1 (fun _ => 0) 0 * 0 + weightvec 1 0 o19_pmC pmW 1 (fun _ => 0) 1 * 0)
             * (weightvec 1 0 o19_pmC pmW 1 (fun _ => 0) 0 * 0 + weightvec 1 0 o19_pmC pmW 1 (fun _ => 0) 1 * 0))
      with 0 by ring.
    rewrite sqrt_0. lra. }
  destruct (observacion19_ii_real 1 0 o19_pmC o19_pmV pmW 1 HT (-1) (/ 9) D 1 (fun _ => 0) Rlt_0_1
              (fun z Hz v => o19_pm_margin z v Hz) Hcov o19_pm_gap (beta_link s m k) Hb Hlt o19_pm_tied Hres)
    as [Hex [_ [Hcon Hq]]].
  exists (beta_link s m k), (qcoco (m * m) (beta_link s m k) (beta_link s m k)).
  split; [exact Hb |]. split; [| split; [exact Hex | exact Hcon]].
  split; [| exact Hq].
  rewrite <- (ccoco_sq (m * m) (beta_link s m k) (beta_link s m k) Hmm Hb Hmb). nra.
Qed.
