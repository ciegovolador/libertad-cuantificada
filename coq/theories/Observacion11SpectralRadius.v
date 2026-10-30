(* ==================================================================== *)
(* Observacion11SpectralRadius.v                                        *)
(*                                                                      *)
(* OBSERVACION 11(a), LA CLAUSULA ESPECTRAL: rho(D_pF(p)) < 1. En la    *)
(* rama saciada V_i = c W_q^T C_i, c < 0, todo autovalor de la          *)
(* linealizacion de la recursion de la Definicion 1, real o complejo,   *)
(* tiene modulo < 1, en todo punto p -- en particular en el punto fijo. *)
(*                                                                      *)
(* Todo sale de las Definiciones 1-2, via Observacion19RealDynamics.v:  *)
(*  l11_qform: <v, DG v> = (-c/T) Var_w(a.v), a_i = W_q^T C_i: sobre    *)
(*    la linea atada la covarianza de Delta es cero.                    *)
(*  l11_DGv + l11_wcs: (DG v)_k = (-c/T) Cov_w(a_k, a.v), y Cauchy-     *)
(*    Schwarz ponderado da la cota cruzada AGUDA                        *)
(*    |DG v|^2 <= (-c/T) A2 <v, DG v>, A2 >= |a_i|^2 -- sin teorema     *)
(*    espectral.                                                        *)
(*  l11_margin: Var_w(a.v) >= w_min rho^2 |v|^2 / (|Mi|_F^2 + 1): por   *)
(*    admisibilidad (rc_support) hay regiones a altura >= rho |W_q v|  *)
(*    y <= -rho |W_q v|, y W_q es invertible. El margen se DERIVA.      *)
(*  l11_D_contract: |D x|^2 <= q |x|^2, q < 1, D = I - eta DG(p).       *)
(*  l11_eigen: si D a = lr a - li b y D b = li a + lr b (a + i b        *)
(*    autovector de lr + i li), entonces lr^2 + li^2 <= q.              *)
(*  l11_D_is_derivative: D es la derivada de p + eta b(p) a lo largo de *)
(*    v (o19_chain en t = 0).                                           *)
(*  observacion11_spectral_radius: lo anterior junto.                   *)
(*  l11_pm_witness: no vacuidad, regiones +1 y -1.                      *)
(*                                                                      *)
(* Rango del paso: eta |c| A2 / T < 2. Como |a_i| = |W_q^T W_k e_i| <=  *)
(* |W_q| |W_k| R_E, ese rango CONTIENE el 0 < eta < eta* del paper.     *)
(*                                                                      *)
(* 19 Qed, 0 Admitted, 0 Axiom propios. Print Assumptions: los axiomas  *)
(* de Coq.Reals mas Classical_Prop.classic y functional_extensionality, *)
(* heredados de las dependencias.                                       *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.
Require Import Libertad.FreeEnergyRecursionConverges.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Require Import Libertad.BanachOnInvariantBall.
Require Import Libertad.MonotoneGameClosesH1OnBall.
Require Import Libertad.SegmentAverageFromJacobian.
Require Import Libertad.Observacion19RealDynamics.
Open Scope R_scope.

Section Linearizacion.
Variables (nR d : nat) (Ccal Wq : nat -> nat -> R) (T c : R).
Hypothesis HT : T > 0.
Hypothesis Hc : c < 0.

(* La rama saciada: V_i = c W_q^T C_i = c a_i. *)
Definition l11_V (i k : nat) : R := c * o19_a d Ccal Wq i k.

Local Notation w := (weightvec nR d Ccal Wq T).
Local Notation DG := (o19_DG nR d Ccal l11_V Wq T).
Local Notation X := (o19_X d Ccal Wq).
Local Notation a := (o19_a d Ccal Wq).

Lemma l11_sum1 (z : nat -> R) : sum_f_R0 (fun j => w z j) nR = 1.
Proof. apply o19_w_sum1. Qed.

(* centrar con pesos que suman 1 *)
Lemma l11_center (z y u : nat -> R) :
  sum_f_R0 (fun i => w z i * ((y i - sum_f_R0 (fun j => w z j * y j) nR)
                              * (u i - sum_f_R0 (fun j => w z j * u j) nR))) nR
  = sum_f_R0 (fun i => w z i * (y i * u i)) nR
    - sum_f_R0 (fun j => w z j * y j) nR * sum_f_R0 (fun j => w z j * u j) nR.
Proof.
  set (yb := sum_f_R0 (fun j => w z j * y j) nR). set (ub := sum_f_R0 (fun j => w z j * u j) nR).
  rewrite (fdg_sum_f_R0_ext _ (fun i => w z i * (y i * u i) - ub * (w z i * y i) - yb * (w z i * u i)
                                        + (yb * ub) * w z i) nR) by (intros; ring).
  rewrite !fdg_sum_f_R0_plus, !fdg_sum_f_R0_minus, !fdg_sum_f_R0_scal, l11_sum1.
  fold yb ub. ring.
Qed.

Lemma l11_wcs (z y u : nat -> R) :
  sum_f_R0 (fun i => w z i * (y i * u i)) nR * sum_f_R0 (fun i => w z i * (y i * u i)) nR
  <= sum_f_R0 (fun i => w z i * (y i * y i)) nR * sum_f_R0 (fun i => w z i * (u i * u i)) nR.
Proof.
  set (A := sum_f_R0 (fun i => w z i * (y i * y i)) nR).
  set (B := sum_f_R0 (fun i => w z i * (y i * u i)) nR).
  set (C := sum_f_R0 (fun i => w z i * (u i * u i)) nR).
  assert (Hq : forall t, 0 <= A * (t * t) - 2 * B * t + C).
  { intro t.
    assert (E : A * (t * t) - 2 * B * t + C
                = sum_f_R0 (fun i => w z i * ((t * y i - u i) * (t * y i - u i))) nR).
    { unfold A, B, C.
      rewrite (fdg_sum_f_R0_ext (fun i => w z i * ((t * y i - u i) * (t * y i - u i)))
                 (fun i => (t * t) * (w z i * (y i * y i)) - (2 * t) * (w z i * (y i * u i))
                           + w z i * (u i * u i)) nR) by (intros; ring).
      rewrite fdg_sum_f_R0_plus, fdg_sum_f_R0_minus, !fdg_sum_f_R0_scal. ring. }
    rewrite E. apply o19_sum_nonneg. intros i _.
    apply Rmult_le_pos; [left; apply o19_w_pos | apply Rle_0_sqr]. }
  assert (HA : 0 <= A) by (unfold A; apply o19_sum_nonneg; intros;
    apply Rmult_le_pos; [left; apply o19_w_pos | apply Rle_0_sqr]).
  destruct (Req_dec A 0) as [HA0 | HA0].
  - assert (HB : B = 0).
    { destruct (Req_dec B 0) as [| HB]; [assumption |].
      pose proof (Hq ((C + 1) / (2 * B))) as H. rewrite HA0 in H.
      replace (0 * ((C + 1) / (2 * B) * ((C + 1) / (2 * B))) - 2 * B * ((C + 1) / (2 * B)) + C)
        with (-1) in H by (field; exact HB). lra. }
    rewrite HB, HA0. lra.
  - pose proof (Hq (B / A)) as H.
    replace (A * (B / A * (B / A)) - 2 * B * (B / A) + C) with (C - B * B / A) in H by (field; exact HA0).
    assert (HA' : 0 < A) by lra.
    apply (Rmult_le_reg_r (/ A)); [apply Rinv_0_lt_compat; exact HA' |].
    replace (A * C * / A) with C by (field; exact HA0).
    unfold Rdiv in H. lra.
Qed.


Lemma l11_D_zero (v : nat -> R) (i : nat) : o19_D d Ccal l11_V Wq c v i = 0.
Proof.
  unfold o19_D, o19_Dl, l11_V.
  rewrite (fdg_sum_f_R0_ext _ (fun _ => 0) d) by (intros; ring).
  rewrite sum_cte. ring.
Qed.

(* <v, DG v> = (-c/T) Var_w(a.v): sobre la linea atada no hay covarianza de Delta. *)
Lemma l11_qform (z v : nat -> R) : qform d (DG z) v = (- c / T) * o19_var nR d Ccal Wq T z v.
Proof.
  rewrite (o19_qform_DG nR d Ccal l11_V Wq T c z v).
  unfold o19_cov, o19_mean.
  rewrite (fdg_sum_f_R0_ext (fun i => w z i * (o19_D d Ccal l11_V Wq c v i * X v i)) (fun _ => 0) nR)
    by (intros; rewrite l11_D_zero; ring).
  rewrite (fdg_sum_f_R0_ext (fun i => w z i * o19_D d Ccal l11_V Wq c v i) (fun _ => 0) nR)
    by (intros; rewrite l11_D_zero; ring).
  rewrite sum_cte. unfold Rdiv. ring.
Qed.

(* (DG v)_k = (-c/T) Cov_w(a_k, a.v), en forma centrada. *)
Lemma l11_DGv (z v : nat -> R) (k : nat) :
  mv d (DG z) v k
  = (- c / T) * sum_f_R0 (fun i => w z i * ((a i k - sum_f_R0 (fun j => w z j * a j k) nR)
                                            * (X v i - sum_f_R0 (fun j => w z j * X v j) nR))) nR.
Proof.
  unfold mv. rewrite (o19_dphi_value nR d Ccal l11_V Wq T z v v k).
  rewrite (l11_center z (fun i => a i k) (X v)).
  unfold o19_G, behaviorvec, o19_Vn, l11_V, o19_X.
  rewrite (fdg_sum_f_R0_ext (fun i => w z i * - (c * a i k) * Ctilde d Ccal Wq v v i)
             (fun i => (- c) * (w z i * (a i k * Ctilde d Ccal Wq v v i))) nR) by (intros; ring).
  rewrite (fdg_sum_f_R0_ext (fun i => w z i * - (c * a i k))
             (fun i => (- c) * (w z i * a i k)) nR) by (intros; ring).
  rewrite !fdg_sum_f_R0_scal. unfold Rdiv. ring.
Qed.

Lemma l11_var_nonneg (z v : nat -> R) : 0 <= o19_var nR d Ccal Wq T z v.
Proof.
  unfold o19_var, o19_mean. rewrite <- l11_center.
  apply o19_sum_nonneg. intros i _. apply Rmult_le_pos; [left; apply o19_w_pos | apply Rle_0_sqr].
Qed.

(* La cota cruzada AGUDA: |DG v|^2 <= lambda <v, DG v>, lambda = (-c/T) A2, A2 >= |a_i|^2. *)
Lemma l11_DG_sq (z v : nat -> R) (A2 : R) :
  (forall i, (i <= nR)%nat -> sum_f_R0 (fun k => a i k * a i k) d <= A2) ->
  nsq d (mv d (DG z) v) <= (- c / T) * A2 * qform d (DG z) v.
Proof.
  intros HA2. rewrite l11_qform.
  set (V := o19_var nR d Ccal Wq T z v).
  assert (HV : 0 <= V) by apply l11_var_nonneg.
  assert (HVc : V = sum_f_R0 (fun i => w z i * ((X v i - sum_f_R0 (fun j => w z j * X v j) nR)
                                               * (X v i - sum_f_R0 (fun j => w z j * X v j) nR))) nR).
  { unfold V, o19_var, o19_mean. rewrite l11_center. reflexivity. }
  unfold nsq, dotp.
  apply Rle_trans with (sum_f_R0 (fun k => ((- c / T) * (- c / T) * V) * sum_f_R0 (fun i => w z i * (a i k * a i k)) nR) d).
  - apply o19_sum_le. intros k Hk. rewrite l11_DGv.
    set (ab := sum_f_R0 (fun j => w z j * a j k) nR).
    pose proof (l11_wcs z (fun i => a i k - ab) (fun i => X v i - sum_f_R0 (fun j => w z j * X v j) nR)) as Hcs.
    cbv beta in Hcs. rewrite <- HVc in Hcs.
    assert (Ha : sum_f_R0 (fun i => w z i * ((a i k - ab) * (a i k - ab))) nR
                 <= sum_f_R0 (fun i => w z i * (a i k * a i k)) nR).
    { pose proof (l11_center z (fun i => a i k) (fun i => a i k)) as E. cbv beta in E. fold ab in E.
      rewrite E. pose proof (Rle_0_sqr ab). unfold Rsqr in *. lra. }
    set (Sx := sum_f_R0 (fun i => w z i * ((a i k - ab) * (X v i - sum_f_R0 (fun j => w z j * X v j) nR))) nR) in *.
    assert (Hc2 : 0 <= (- c / T) * (- c / T)) by apply Rle_0_sqr.
    assert (Hm : Sx * Sx <= V * sum_f_R0 (fun i => w z i * (a i k * a i k)) nR).
    { eapply Rle_trans; [exact Hcs |]. rewrite (Rmult_comm _ V). apply Rmult_le_compat_l; [exact HV | exact Ha]. }
    replace (- c / T * Sx * (- c / T * Sx)) with ((- c / T) * (- c / T) * (Sx * Sx)) by ring.
    replace ((- c / T) * (- c / T) * V * sum_f_R0 (fun i => w z i * (a i k * a i k)) nR)
      with ((- c / T) * (- c / T) * (V * sum_f_R0 (fun i => w z i * (a i k * a i k)) nR)) by ring.
    apply Rmult_le_compat_l; assumption.
  - rewrite fdg_sum_f_R0_scal.
    pose proof (o19_swap (fun i k => w z i * (a i k * a i k)) nR d) as Esw. cbv beta in Esw.
    rewrite <- Esw.
    assert (Hs : sum_f_R0 (fun i => sum_f_R0 (fun k => w z i * (a i k * a i k)) d) nR <= A2).
    { apply Rle_trans with (sum_f_R0 (fun i => w z i * A2) nR).
      - apply o19_sum_le. intros i Hi. rewrite fdg_sum_f_R0_scal.
        apply Rmult_le_compat_l; [left; apply o19_w_pos | apply HA2; exact Hi].
      - rewrite <- o19_scal_r, l11_sum1. lra. }
    assert (Hc2 : 0 <= (- c / T) * (- c / T) * V) by (apply Rmult_le_pos; [apply Rle_0_sqr | exact HV]).
    assert (Hfin : (- c / T) * (- c / T) * V * sum_f_R0 (fun i => sum_f_R0 (fun k => w z i * (a i k * a i k)) d) nR
                   <= (- c / T) * (- c / T) * V * A2) by (apply Rmult_le_compat_l; assumption).
    lra.
Qed.


(* --- el margen, DERIVADO de la admisibilidad y de W_q invertible --- *)
Definition l11_FM (Mi : nat -> nat -> R) : R := sum_f_R0 (fun j => fel_pair d (Mi j) (Mi j)) d.

Lemma l11_FM_nonneg (Mi : nat -> nat -> R) : 0 <= l11_FM Mi.
Proof. unfold l11_FM. apply rc_sum_nonneg. intros; apply rc_pr_nonneg. Qed.

Lemma l11_lower (Mi : nat -> nat -> R) :
  (forall (x : nat -> R) j, (j <= d)%nat ->
     sum_f_R0 (fun l => Mi j l * sum_f_R0 (fun k => Wq l k * x k) d) d = x j) ->
  forall v, nsq d v <= (l11_FM Mi + 1) * fel_pair d (fdg_mv d Wq v) (fdg_mv d Wq v).
Proof.
  intros HMi v.
  assert (Hx : nsq d v = fel_pair d (rc_Kv d Mi (rc_Kv d Wq v)) (rc_Kv d Mi (rc_Kv d Wq v))).
  { unfold nsq, dotp, fel_pair. apply fdg_sum_f_R0_ext. intros j Hj. unfold rc_Kv.
    rewrite (HMi v j Hj). reflexivity. }
  pose proof (rc_frobenius d Mi (rc_Kv d Wq v)) as Hf.
  assert (Hq : fel_pair d (rc_Kv d Wq v) (rc_Kv d Wq v) = fel_pair d (fdg_mv d Wq v) (fdg_mv d Wq v))
    by reflexivity.
  rewrite Hq in Hf. fold (l11_FM Mi) in Hf.
  pose proof (rc_pr_nonneg d (fdg_mv d Wq v)). pose proof (l11_FM_nonneg Mi). rewrite Hx. nra.
Qed.

Lemma l11_dt_neg (u : nat -> R) (i : nat) : fel_dot d Ccal (fun k => - u k) i = - fel_dot d Ccal u i.
Proof.
  unfold fel_dot. rewrite (fdg_sum_f_R0_ext _ (fun k => (-1) * (u k * Ccal i k)) d) by (intros; ring).
  rewrite fdg_sum_f_R0_scal. ring.
Qed.

Lemma l11_margin (Mi : nat -> nat -> R) (rho : R) (z v : nat -> R) :
  (forall (x : nat -> R) j, (j <= d)%nat ->
     sum_f_R0 (fun l => Mi j l * sum_f_R0 (fun k => Wq l k * x k) d) d = x j) ->
  0 < rho -> rc_adm nR d Ccal rho ->
  rc_min (fun i => w z i) nR * (rho * rho) * nsq d v <= (l11_FM Mi + 1) * o19_var nR d Ccal Wq T z v.
Proof.
  intros HMi Hrho Hadm.
  set (u := fdg_mv d Wq v).
  assert (HX : forall i, X v i = fel_dot d Ccal u i) by (intros; reflexivity).
  destruct (rc_support nR d Ccal rho u (Rlt_le _ _ Hrho) Hadm) as [i [Hi Hsi]].
  destruct (rc_support nR d Ccal rho (fun k => - u k) (Rlt_le _ _ Hrho) Hadm) as [j [Hj Hsj]].
  rewrite l11_dt_neg in Hsj.
  assert (Epr : fel_pair d (fun k => - u k) (fun k => - u k) = fel_pair d u u)
    by (unfold fel_pair; apply fdg_sum_f_R0_ext; intros; ring).
  rewrite Epr in Hsj. rewrite <- !HX in Hsi, Hsj.
  set (s := sqrt (fel_pair d u u)) in *.
  assert (Hs0 : 0 <= s) by apply sqrt_pos.
  assert (Hss : s * s = fel_pair d u u) by (apply sqrt_sqrt; apply rc_pr_nonneg).
  set (Xb := sum_f_R0 (fun k => w z k * X v k) nR).
  assert (HVc : o19_var nR d Ccal Wq T z v
                = sum_f_R0 (fun k => w z k * ((X v k - Xb) * (X v k - Xb))) nR).
  { unfold o19_var, o19_mean. rewrite l11_center. reflexivity. }
  set (wm := rc_min (fun k => w z k) nR).
  assert (Hwm0 : 0 < wm) by (apply rc_min_pos; intros; apply o19_w_pos).
  assert (Hterm : forall k, (k <= nR)%nat -> wm * ((X v k - Xb) * (X v k - Xb)) <= o19_var nR d Ccal Wq T z v).
  { intros k Hk. rewrite HVc.
    apply Rle_trans with (w z k * ((X v k - Xb) * (X v k - Xb))).
    - apply Rmult_le_compat_r; [apply Rle_0_sqr | apply (rc_min_le (fun k => w z k) nR k Hk)].
    - apply (o19_term_le_sum (fun k => w z k * ((X v k - Xb) * (X v k - Xb))) nR k); [| exact Hk].
      intros; apply Rmult_le_pos; [left; apply o19_w_pos | apply Rle_0_sqr]. }
  pose proof (Hterm i Hi) as Ti. pose proof (Hterm j Hj) as Tj.
  assert (Hgap : 2 * rho * s <= X v i - X v j) by lra.
  assert (Hgap0 : 0 <= 2 * rho * s) by nra.
  assert (Hsq : (2 * rho * s) * (2 * rho * s) <= (X v i - X v j) * (X v i - X v j))
    by (apply Rmult_le_compat; assumption).
  assert (Hpq : (X v i - X v j) * (X v i - X v j)
                <= 2 * ((X v i - Xb) * (X v i - Xb) + (X v j - Xb) * (X v j - Xb))).
  { pose proof (Rle_0_sqr (X v i + X v j - 2 * Xb)). unfold Rsqr in *. nra. }
  assert (Hvar : wm * (rho * rho) * fel_pair d u u <= o19_var nR d Ccal Wq T z v).
  { rewrite <- Hss. nra. }
  pose proof (l11_lower Mi HMi v) as Hl. fold u in Hl.
  pose proof (l11_FM_nonneg Mi). assert (0 <= wm * (rho * rho)) by nra.
  assert (H1 : wm * (rho * rho) * nsq d v <= wm * (rho * rho) * ((l11_FM Mi + 1) * fel_pair d u u))
    by (apply Rmult_le_compat_l; assumption).
  fold wm. nra.
Qed.

(* --- el paso linealizado contrae, y todo autovalor (real o complejo) tiene modulo < 1 --- *)
Definition l11_D (z : nat -> R) (eta : R) (x : nat -> R) (k : nat) : R :=
  x k - eta * mv d (DG z) x k.

Lemma l11_expand_m (m : nat) (x g : nat -> R) (h : R) :
  sum_f_R0 (fun k => (x k - h * g k) * (x k - h * g k)) m
  = sum_f_R0 (fun k => x k * x k) m - 2 * h * sum_f_R0 (fun k => x k * g k) m
    + h * h * sum_f_R0 (fun k => g k * g k) m.
Proof. induction m as [| m IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma l11_D_contract (z : nat -> R) (eta A2 r0 : R) :
  (forall i, (i <= nR)%nat -> sum_f_R0 (fun k => a i k * a i k) d <= A2) ->
  (forall v, r0 * nsq d v <= qform d (DG z) v) ->
  0 <= eta -> eta * ((- c / T) * A2) <= 2 ->
  forall x, nsq d (l11_D z eta x) <= (1 - eta * (2 - eta * ((- c / T) * A2)) * r0) * nsq d x.
Proof.
  intros HA2 Hr0 Heta Hstep x.
  assert (E : nsq d (l11_D z eta x)
              = nsq d x - 2 * eta * qform d (DG z) x + eta * eta * nsq d (mv d (DG z) x)).
  { unfold nsq, dotp, qform, l11_D. apply (l11_expand_m d x (mv d (DG z) x) eta). }
  rewrite E.
  pose proof (l11_DG_sq z x A2 HA2) as Hsq. pose proof (Hr0 x) as Hm.
  assert (H1 : eta * eta * nsq d (mv d (DG z) x) <= eta * eta * ((- c / T) * A2 * qform d (DG z) x))
    by (apply Rmult_le_compat_l; [nra | exact Hsq]).
  assert (Hc1 : 0 <= eta * (2 - eta * ((- c / T) * A2))) by (apply Rmult_le_pos; lra).
  assert (H2 : eta * (2 - eta * ((- c / T) * A2)) * (r0 * nsq d x)
               <= eta * (2 - eta * ((- c / T) * A2)) * qform d (DG z) x)
    by (apply Rmult_le_compat_l; assumption).
  nra.
Qed.

Lemma l11_eigen (z : nat -> R) (eta q lr li : R) (va vb : nat -> R) :
  (forall x, nsq d (l11_D z eta x) <= q * nsq d x) ->
  (forall k, (k <= d)%nat -> l11_D z eta va k = lr * va k - li * vb k) ->
  (forall k, (k <= d)%nat -> l11_D z eta vb k = li * va k + lr * vb k) ->
  0 < nsq d va + nsq d vb -> lr * lr + li * li <= q.
Proof.
  intros Hq Ha Hb Hpos.
  assert (E : nsq d (l11_D z eta va) + nsq d (l11_D z eta vb) = (lr * lr + li * li) * (nsq d va + nsq d vb)).
  { unfold nsq, dotp.
    rewrite (fdg_sum_f_R0_ext (fun i => l11_D z eta va i * l11_D z eta va i)
               (fun i => (lr * va i - li * vb i) * (lr * va i - li * vb i)) d)
      by (intros k Hk; rewrite (Ha k Hk); reflexivity).
    rewrite (fdg_sum_f_R0_ext (fun i => l11_D z eta vb i * l11_D z eta vb i)
               (fun i => (li * va i + lr * vb i) * (li * va i + lr * vb i)) d)
      by (intros k Hk; rewrite (Hb k Hk); reflexivity).
    rewrite <- fdg_sum_f_R0_plus.
    rewrite (fdg_sum_f_R0_ext _ (fun i => (lr * lr + li * li) * (va i * va i + vb i * vb i)) d) by (intros; ring).
    rewrite fdg_sum_f_R0_scal, fdg_sum_f_R0_plus. reflexivity. }
  pose proof (Hq va) as H1. pose proof (Hq vb) as H2.
  assert (H3 : (lr * lr + li * li) * (nsq d va + nsq d vb) <= q * (nsq d va + nsq d vb)) by lra.
  apply (Rmult_le_reg_r (nsq d va + nsq d vb)); assumption.
Qed.

(* --- l11_D ES la derivada de la recursion de la Definicion 1 a lo largo de v --- *)
Lemma l11_DG_ext (u u' : nat -> R) : (forall m, u m = u' m) -> forall k l, DG u k l = DG u' k l.
Proof.
  intros H k l. unfold o19_DG.
  rewrite (o19_G_ext nR d Ccal l11_V Wq T u u' H k).
  rewrite (fdg_sum_f_R0_ext (fun i => w u i * o19_Vn l11_V i k * a i l) (fun i => w u' i * o19_Vn l11_V i k * a i l) nR)
    by (intros; rewrite (o19_w_ext nR d Ccal Wq T u u' H); reflexivity).
  rewrite (fdg_sum_f_R0_ext (fun j => w u j * a j l) (fun j => w u' j * a j l) nR)
    by (intros; rewrite (o19_w_ext nR d Ccal Wq T u u' H); reflexivity).
  reflexivity.
Qed.

Lemma l11_D_is_derivative (ps v : nat -> R) (eta : R) (k : nat) :
  derivable_pt_lim (fun s => stepF (o19_G nR d Ccal l11_V Wq T) eta (segpt ps v s) k) 0 (l11_D ps eta v k).
Proof.
  pose proof (o19_chain nR d Ccal l11_V Wq T HT ps v k 0) as Hch.
  assert (Hid : derivable_pt_lim (fun s => segpt ps v s k) 0 (v k)).
  { unfold segpt. replace (v k) with (0 + v k * 1) by ring.
    apply derivable_pt_lim_plus; [apply derivable_pt_lim_const |].
    pose proof (derivable_pt_lim_mult (fun s => v k) (fun s => s) 0 0 1 (derivable_pt_lim_const (v k) 0) (derivable_pt_lim_id 0)) as Hm.
    replace (v k * 1) with (0 * (fun s : R => s) 0 + (fun _ : R => v k) 0 * 1) by ring.
    eapply derivable_pt_lim_pointwise_eq; [| exact Hm]. intro t. unfold mult_fct. ring. }
  assert (Hs : derivable_pt_lim (fun s => eta * o19_G nR d Ccal l11_V Wq T (segpt ps v s) k) 0
                 (eta * dphi d DG ps v k 0)).
  { pose proof (derivable_pt_lim_scal (fun s => o19_G nR d Ccal l11_V Wq T (segpt ps v s) k) eta 0 _ Hch) as H.
    eapply derivable_pt_lim_pointwise_eq; [| exact H]. intro t. reflexivity. }
  pose proof (derivable_pt_lim_minus _ _ 0 _ _ Hid Hs) as Hm.
  assert (Hval : v k - eta * dphi d DG ps v k 0 = l11_D ps eta v k).
  { unfold l11_D, dphi, mv. f_equal. f_equal. apply fdg_sum_f_R0_ext. intros l _.
    rewrite (l11_DG_ext (segpt ps v 0) ps) by (intro m; unfold segpt; ring). reflexivity. }
  rewrite Hval in Hm.
  eapply derivable_pt_lim_pointwise_eq; [| exact Hm]. intro t. unfold stepF, minus_fct. reflexivity.
Qed.


(* OBSERVACION 11(a), la clausula espectral: en todo punto p (en particular en el punto fijo),
   todo autovalor lambda = lr + i li de D_pF(p) tiene |lambda|^2 <= q < 1, para todo
   0 < eta < 2 T / (|c| A2), con A2 >= |W_q^T C_i|^2. Como |W_q^T C_i| <= |W_q| |W_k| R_E,
   el rango contiene el eta < eta* del paper. *)
Theorem observacion11_spectral_radius (Mi : nat -> nat -> R) (rho A2 eta : R) (ps : nat -> R) :
  (forall (x : nat -> R) j, (j <= d)%nat ->
     sum_f_R0 (fun l => Mi j l * sum_f_R0 (fun k => Wq l k * x k) d) d = x j) ->
  0 < rho -> rc_adm nR d Ccal rho ->
  (forall i, (i <= nR)%nat -> sum_f_R0 (fun k => a i k * a i k) d <= A2) ->
  0 < eta -> eta * ((- c / T) * A2) < 2 ->
  exists q, q < 1 /\
    (forall v k, derivable_pt_lim (fun s => stepF (o19_G nR d Ccal l11_V Wq T) eta (segpt ps v s) k) 0
                                  (l11_D ps eta v k)) /\
    (forall lr li va vb,
       (forall k, (k <= d)%nat -> l11_D ps eta va k = lr * va k - li * vb k) ->
       (forall k, (k <= d)%nat -> l11_D ps eta vb k = li * va k + lr * vb k) ->
       0 < nsq d va + nsq d vb -> lr * lr + li * li <= q).
Proof.
  intros HMi Hrho Hadm HA2 Heta Hstep.
  set (wm := rc_min (fun i => w ps i) nR).
  assert (Hwm : 0 < wm) by (apply rc_min_pos; intros; apply o19_w_pos).
  pose proof (l11_FM_nonneg Mi) as HFM.
  assert (HcT : 0 < - c / T) by (apply Rdiv_lt_0_compat; lra).
  set (r0 := (- c / T) * (wm * (rho * rho) / (l11_FM Mi + 1))).
  assert (Hr0pos : 0 < r0).
  { unfold r0. apply Rmult_lt_0_compat; [exact HcT |]. apply Rdiv_lt_0_compat; [| lra].
    apply Rmult_lt_0_compat; [exact Hwm | nra]. }
  assert (Hr0 : forall v, r0 * nsq d v <= qform d (DG ps) v).
  { intro v. rewrite l11_qform. pose proof (l11_margin Mi rho ps v HMi Hrho Hadm) as Hm. fold wm in Hm.
    unfold r0. rewrite Rmult_assoc. apply Rmult_le_compat_l; [lra |].
    unfold Rdiv. rewrite Rmult_assoc, (Rmult_comm (/ (l11_FM Mi + 1))), <- Rmult_assoc.
    apply (Rmult_le_reg_r (l11_FM Mi + 1)); [lra |].
    rewrite Rmult_assoc, Rinv_l, Rmult_1_r by lra. lra. }
  exists (1 - eta * (2 - eta * ((- c / T) * A2)) * r0).
  split; [| split].
  - assert (0 < eta * (2 - eta * ((- c / T) * A2))) by (apply Rmult_lt_0_compat; lra).
    pose proof (Rmult_lt_0_compat _ _ H Hr0pos). lra.
  - intros v k. apply l11_D_is_derivative.
  - intros lr li va vb Ha Hb Hpos.
    apply (l11_eigen ps eta _ lr li va vb); try assumption.
    apply (l11_D_contract ps eta A2 r0 HA2 Hr0); lra.
Qed.

End Linearizacion.

(* NO VACUIDAD: regiones +1 y -1 (d = 0, nR = 1), W_q = 1 (Mi = 1), T = 1, c = -1, A2 = 1,
   eta = 1/2, bola de radio 1 en conv{C_i}. *)
Lemma l11_pm_witness (ps : nat -> R) :
  exists q, q < 1 /\
    (forall lr li va vb,
       (forall k, (k <= 0)%nat -> l11_D 1 0 mej_pm (fun _ _ => 1) 1 (-1) ps (/ 2) va k = lr * va k - li * vb k) ->
       (forall k, (k <= 0)%nat -> l11_D 1 0 mej_pm (fun _ _ => 1) 1 (-1) ps (/ 2) vb k = li * va k + lr * vb k) ->
       0 < nsq 0 va + nsq 0 vb -> lr * lr + li * li <= q).
Proof.
  destruct (observacion11_spectral_radius 1 0 mej_pm (fun _ _ => 1) 1 (-1) ltac:(lra) ltac:(lra)
              (fun _ _ => 1) 1 1 (/ 2) ps) as [q [Hq [_ He]]].
  - intros x j Hj. replace j with 0%nat by lia. simpl. ring.
  - lra.
  - exact rc_pm_admissible.
  - intros i Hi. unfold o19_a, mej_pm. simpl. destruct i; lra.
  - lra.
  - lra.
  - exists q. split; [exact Hq | exact He].
Qed.
