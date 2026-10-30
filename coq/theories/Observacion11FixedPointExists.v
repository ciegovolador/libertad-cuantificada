(* ==================================================================== *)
(* Observacion11FixedPointExists.v                                      *)
(*                                                                      *)
(* OBSERVACION 11(a) ENTERA, SIN SUPONER EL PUNTO FIJO: en la rama      *)
(* saciada existe un unico punto fijo, y toda orbita de la Definicion 1 *)
(* converge a el a tasa geometrica. Observacion11GeometricConvergence.v *)
(* tomaba el equilibrio como hipotesis (un cero de g); aca se construye *)
(* dentro de Coq.Reals, sin compacidad.                                 *)
(*                                                                      *)
(* Todo sale de las Definiciones 1-2 y de las dos hipotesis geometricas *)
(* del enunciado (0 en el interior de conv{C_i}, W_q invertible):       *)
(*  o11x_strong_two: monotonia fuerte de g ENTRE DOS PUNTOS cualesquiera *)
(*    de una region acotada -- rc_strong_mono pedia que uno fuera cero  *)
(*    de g. Se centra x_i = <q - q', C_i> en su media bajo w(q').       *)
(*  o11x_wmin: el peso softmax minimo esta acotado por debajo en una    *)
(*    region acotada, e^(-2M)/(R+1).                                    *)
(*  o11x_coercive: <q, g(q)> > 0 si rho |q| > R (R+1 regiones): por     *)
(*    admisibilidad una region esta a altura >= rho |q|, y x e^x >= -1. *)
(*  o11x_contract: el paso S p = p - h grad phi(p) contrae en toda bola *)
(*    B(0, Rb) (cocoercividad demostrada + o11x_strong_two).            *)
(*  o11x_fixed_point_exists: S compuesto con la retraccion radial sobre *)
(*    la bola es una contraccion GLOBAL (BanachOnInvariantBall.v); su   *)
(*    punto fijo p no puede estar fuera de la bola: alli p = S z con z  *)
(*    en el borde y z = t p, t < 1, daria <grad phi(z), z> < 0, contra  *)
(*    o11x_coercive. Asi p esta en la bola y S p = p: grad phi(p) = 0.  *)
(*  observacion11_a: existe ps con b(ps) = 0, es el unico cero de b, y  *)
(*    toda orbita cumple |p_t - ps|^2 <= A r^t, 0 <= r < 1, sin crecer. *)
(*  o11x_pm_witness: no vacuidad, regiones +1 y -1.                     *)
(*                                                                      *)
(* Hipotesis, las del enunciado y nada mas: c < 0; eta |c| T Lc < 2     *)
(* (eta < eta* del paper); W_q invertible (inversa a izquierda Mi);     *)
(* admisibilidad cuantitativa rc_adm rho, rho > 0. Ningun equilibrio    *)
(* se supone.                                                           *)
(*                                                                      *)
(* Para que este archivo compile en WASM, donde check.sh aplana todas   *)
(* las dependencias en un solo archivo, la cadena saciada renombro sus  *)
(* dotp/vsub a sdotp/svsub (y cuatro lemas auxiliares): coincidian con  *)
(* los de BendixsonGeneralDim.v/BanachContractionDecay.v.               *)
(*                                                                      *)
(* 21 Qed, 0 Admitted, 0 Axiom propios. Print Assumptions               *)
(* observacion11_a: los axiomas de Coq.Reals mas Classical_Prop.classic *)
(* y functional_extensionality_dep.                                     *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import FunctionalExtensionality.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Require Import Libertad.BanachOnInvariantBall.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.SatiatedMonotoneGradientDischarge.
Require Import Libertad.SatiatedDescentLemma.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.
Require Import Libertad.FreeEnergyRecursionConverges.
Require Import Libertad.SoftmaxQueryBounds.
Require Import Libertad.Observacion11GeometricConvergence.
Open Scope R_scope.


(* ---------------------------------------------------------------------- *)
(* En el estado (las cotas en la consulta: SoftmaxQueryBounds.v):       *)
(* contraccion del paso en toda bola, existencia,         *)
(*    unicidad y convergencia.                                             *)
(* ---------------------------------------------------------------------- *)

Section State.
Variables (nR d : nat) (Ccal Wq : nat -> nat -> R) (T : R).
Hypothesis HT : T > 0.
Variables (bq RE2 : R).
Hypothesis hq : forall v : nat -> R, dotv d (fdg_mv d Wq v) (fdg_mv d Wq v) <= bq * dotv d v v.
Hypothesis hRE : forall j : nat, dotv d (Ccal j) (Ccal j) <= RE2.
Hypothesis bq0 : 0 <= bq.
Hypothesis HLc : 0 < Lc T bq RE2.
Variable Mi : nat -> nat -> R.
Hypothesis HMi : forall (x : nat -> R) j, (j <= d)%nat ->
  sum_f_R0 (fun l => Mi j l * sum_f_R0 (fun k => Wq l k * x k) d) d = x j.
Variable rho : R.
Hypothesis Hrho : 0 < rho.
Hypothesis Hadm : rc_adm nR d Ccal rho.

Local Notation s0 := (fun _ : nat => 0).
Local Notation z0 := (fun _ : nat => 0).
Local Notation q := (o11_q d Wq T).
Local Notation gr := (grad nR d Ccal Wq T).
Local Notation Lc' := (Lc T bq RE2).
Local Notation X v := (sdotp d v v).

Definition o11x_L (Rb : R) : R := sqrt (Lc' * (4 * (Rb * Rb))).
Definition o11x_M (Rb : R) : R := sqrt (Lc' * (Rb * Rb)).
Definition o11x_m (Rb : R) : R :=
  exp (- (2 * o11x_L Rb)) * exp (- (2 * o11x_L Rb)) *
  (exp (- o11x_M Rb) * exp (- o11x_M Rb) / INR (S nR)) * (rho * rho)
  / ((o11_FM d Mi + 1) * (T * T)).

Lemma o11x_FM_nonneg : 0 <= o11_FM d Mi.
Proof. unfold o11_FM. apply rc_sum_nonneg. intros. apply rc_pr_nonneg. Qed.

Lemma o11x_m_pos (Rb : R) : 0 < o11x_m Rb.
Proof.
  unfold o11x_m. pose proof o11x_FM_nonneg.
  assert (Hn : 0 < INR (S nR)) by (apply lt_0_INR; lia).
  assert (Hw : 0 < exp (- o11x_M Rb) * exp (- o11x_M Rb) / INR (S nR))
    by (apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat; apply exp_pos | exact Hn]).
  apply Rdiv_lt_0_compat; [| apply Rmult_lt_0_compat; nra].
  apply Rmult_lt_0_compat; [| nra].
  apply Rmult_lt_0_compat; [apply Rmult_lt_0_compat; apply exp_pos | exact Hw].
Qed.

Lemma o11x_q0 (j : nat) : q z0 j = 0.
Proof.
  unfold o11_q, fdg_mv. rewrite (fdg_sum_f_R0_ext _ (fun _ => 0) d) by (intros; ring).
  rewrite sum_cte. unfold Rdiv. ring.
Qed.

Lemma o11x_sub0 (p : nat -> R) : sdotp d (svsub p z0) (svsub p z0) = X p.
Proof. unfold sdotp, svsub. apply fdg_sum_f_R0_ext. intros; ring. Qed.

Lemma o11x_sq_sum (x y : nat -> R) : X (svsub x y) <= 2 * X x + 2 * X y.
Proof.
  unfold sdotp, svsub.
  apply Rle_trans with (sum_f_R0 (fun k => 2 * (x k * x k) + 2 * (y k * y k)) d).
  - apply mej_sum_le. intros i _. pose proof (Rle_0_sqr (x i + y i)) as H. unfold Rsqr in H. nra.
  - rewrite mej_sum_add, !mej_sum_scal. lra.
Qed.

Lemma o11x_dotp_sub_l (a b v : nat -> R) : sdotp d (svsub a b) v = sdotp d a v - sdotp d b v.
Proof.
  unfold sdotp, svsub. rewrite <- fdg_sum_f_R0_minus. apply fdg_sum_f_R0_ext. intros; ring.
Qed.

Lemma o11x_dotp_flip (a x y : nat -> R) : sdotp d a (svsub x y) = - sdotp d a (svsub y x).
Proof.
  unfold sdotp, svsub.
  rewrite (mej_sum_ext (fun i => a i * (x i - y i)) (fun i => (-1) * (a i * (y i - x i))) d) by (intros; ring).
  rewrite mej_sum_scal. ring.
Qed.

Lemma o11x_dotp_zero_on (a b : nat -> R) : (forall k, (k <= d)%nat -> a k = 0) -> sdotp d a b = 0.
Proof.
  intros Ha. unfold sdotp. rewrite (fdg_sum_f_R0_ext _ (fun _ => 0) d) by (intros k Hk; rewrite Ha by exact Hk; ring).
  rewrite sum_cte. ring.
Qed.

Lemma o11x_X_zero (v : nat -> R) : X v <= 0 -> forall k, (k <= d)%nat -> v k = 0.
Proof.
  intros H k Hk.
  assert (Ht : v k * v k <= X v).
  { unfold sdotp. apply (rc_sum_ge_term (fun i => v i * v i) d k); [intros; apply Rle_0_sqr | exact Hk]. }
  nra.
Qed.

(* los logits en y estan acotados por la bola: |<q y, C_i>| <= M *)
Lemma o11x_logit_bound (y : nat -> R) (Rb : R) :
  X y <= Rb * Rb -> forall i, (i <= nR)%nat -> Rabs (mej_logit d s0 Ccal (q y) i) <= o11x_M Rb.
Proof.
  intros Hy i Hi.
  assert (E : mej_logit d s0 Ccal (q y) i = fel_dot d Ccal (fun j => q y j - q z0 j) i).
  { unfold mej_logit, fel_dot. rewrite Rplus_0_l. apply fdg_sum_f_R0_ext. intros j _. rewrite o11x_q0. ring. }
  rewrite E. apply (o11_ball nR d Ccal Wq T HT bq RE2 hq hRE bq0 z0 y (Rb * Rb)); [| exact Hi].
  rewrite o11x_sub0. exact Hy.
Qed.

(* MONOTONIA FUERTE EN EL ESTADO, ENTRE DOS PUNTOS DE LA BOLA B(0, Rb). *)
Theorem o11x_strong_state (x y : nat -> R) (Rb : R) :
  X x <= Rb * Rb -> X y <= Rb * Rb ->
  o11x_m Rb * X (svsub x y) <= sdotp d (svsub (gr x) (gr y)) (svsub x y).
Proof.
  intros Hx Hy.
  set (u := fun j => q x j - q y j).
  (* el par de la Proposicion 24 entre dos puntos *)
  assert (Hpair : sdotp d (svsub (gr x) (gr y)) (svsub x y)
                  = fel_pair d u (fel_g nR d s0 Ccal (q x)) - fel_pair d u (fel_g nR d s0 Ccal (q y))).
  { rewrite o11x_dotp_sub_l, (o11_grad_pair nR d Ccal Wq T x y).
    rewrite (o11x_dotp_flip (gr y) x y), (o11_grad_pair nR d Ccal Wq T y x).
    rewrite (rc_pair_flip d (q x) (q y)). fold u. ring. }
  assert (Hxy : X (svsub x y) <= 4 * (Rb * Rb)) by (pose proof (o11x_sq_sum x y); lra).
  assert (HL : forall i, (i <= nR)%nat -> Rabs (fel_dot d Ccal u i) <= o11x_L Rb).
  { intros i Hi. exact (o11_ball nR d Ccal Wq T HT bq RE2 hq hRE bq0 y x (4 * (Rb * Rb)) Hxy i Hi). }
  pose proof (o11x_strong_two nR d s0 Ccal (q x) (q y) (o11x_L Rb) rho (sqrt_pos _) (Rlt_le _ _ Hrho) Hadm HL) as Hs.
  fold u in Hs.
  pose proof (o11x_wmin nR d s0 Ccal (q y) (o11x_M Rb) (o11x_logit_bound y Rb Hy)) as Hw.
  pose proof (o11_lower d Wq T HT Mi HMi y x) as Hl. fold u in Hl.
  pose proof o11x_FM_nonneg as HFM.
  pose proof (rc_pr_nonneg d u) as Hu.
  assert (HK : 0 < (o11_FM d Mi + 1) * (T * T)) by (apply Rmult_lt_0_compat; nra).
  set (E2 := exp (- (2 * o11x_L Rb)) * exp (- (2 * o11x_L Rb))) in *.
  assert (HE2 : 0 < E2) by (unfold E2; apply Rmult_lt_0_compat; apply exp_pos).
  set (wb := exp (- o11x_M Rb) * exp (- o11x_M Rb) / INR (S nR)) in *.
  assert (Hwb : 0 <= wb).
  { unfold wb. apply Rmult_le_pos; [apply Rmult_le_pos; left; apply exp_pos |].
    left. apply Rinv_0_lt_compat. apply lt_0_INR. lia. }
  rewrite Hpair.
  apply Rle_trans with (E2 * rc_min (fel_w nR d s0 Ccal (q y)) nR * (rho * rho) * fel_pair d u u); [| exact Hs].
  apply Rle_trans with (E2 * wb * (rho * rho) * fel_pair d u u).
  - unfold o11x_m. fold E2 wb.
    assert (Hc : 0 <= E2 * wb * (rho * rho)) by (apply Rmult_le_pos; [apply Rmult_le_pos; lra | nra]).
    replace (E2 * wb * (rho * rho) / ((o11_FM d Mi + 1) * (T * T)) * X (svsub x y))
      with (E2 * wb * (rho * rho) * (X (svsub x y) / ((o11_FM d Mi + 1) * (T * T)))) by (field; lra).
    apply Rmult_le_compat_l; [exact Hc |].
    apply (Rmult_le_reg_r ((o11_FM d Mi + 1) * (T * T))); [exact HK |].
    replace (X (svsub x y) / ((o11_FM d Mi + 1) * (T * T)) * ((o11_FM d Mi + 1) * (T * T))) with (X (svsub x y)) by (field; lra).
    rewrite Rmult_comm. exact Hl.
  - apply Rmult_le_compat_r; [exact Hu |]. apply Rmult_le_compat_r; [nra |].
    apply Rmult_le_compat_l; [lra | exact Hw].
Qed.

Definition o11x_step (h : R) (p : nat -> R) (k : nat) : R := p k - h * gr p k.

(* EL PASO CONTRAE EN LA BOLA: cocoercividad demostrada + monotonia fuerte de dos puntos. *)
Theorem o11x_contract (h Rb : R) (x y : nat -> R) :
  0 < h -> h * Lc' < 2 -> X x <= Rb * Rb -> X y <= Rb * Rb ->
  X (svsub (o11x_step h x) (o11x_step h y)) <= (1 - h * (2 - h * Lc') * o11x_m Rb) * X (svsub x y).
Proof.
  intros Hh HhL Hx Hy.
  pose proof (satiated_cocoercive nR d Ccal Wq T HT bq RE2 hq hRE bq0 x y HLc) as Hco.
  set (P := sdotp d (svsub (gr x) (gr y)) (svsub x y)) in *.
  set (G := sdotp d (svsub (gr x) (gr y)) (svsub (gr x) (gr y))) in *.
  assert (Hinv : Lc' * (1 / Lc' * G) = G) by (field; lra).
  assert (HG : G <= Lc' * P) by (apply Rge_le in Hco; apply (Rmult_le_compat_l Lc') in Hco; lra).
  assert (Hexp : X (svsub (o11x_step h x) (o11x_step h y)) = X (svsub x y) - 2 * h * P + h * h * G).
  { unfold P, G, sdotp, svsub, o11x_step.
    rewrite (fdg_sum_f_R0_ext _ (fun k => ((x k - y k) - h * (gr x k - gr y k)) * ((x k - y k) - h * (gr x k - gr y k))) d)
      by (intros; ring).
    apply (o11_expand_m d (fun k => x k - y k) (fun k => gr x k - gr y k) h). }
  pose proof (o11x_strong_state x y Rb Hx Hy) as Hs. fold P in Hs.
  assert (Hc1 : 0 <= h * (2 - h * Lc')) by (apply Rmult_le_pos; lra).
  assert (Hh2 : h * h * G <= h * h * (Lc' * P)) by (apply Rmult_le_compat_l; [nra | exact HG]).
  assert (Hms : h * (2 - h * Lc') * (o11x_m Rb * X (svsub x y)) <= h * (2 - h * Lc') * P)
    by (apply Rmult_le_compat_l; assumption).
  rewrite Hexp. nra.
Qed.

Definition o11x_k (h Rb : R) : R := Rmax (1 - h * (2 - h * Lc') * o11x_m Rb) 0.

Lemma o11x_k_range (h Rb : R) : 0 < h -> h * Lc' < 2 -> 0 <= o11x_k h Rb < 1.
Proof.
  intros Hh HhL. unfold o11x_k. pose proof (o11x_m_pos Rb).
  assert (0 < h * (2 - h * Lc') * o11x_m Rb) by (apply Rmult_lt_0_compat; [apply Rmult_lt_0_compat |]; lra).
  split; [apply Rmax_r | apply Rmax_lub_lt; lra].
Qed.

Lemma o11x_contract_k (h Rb : R) (x y : nat -> R) :
  0 < h -> h * Lc' < 2 -> X x <= Rb * Rb -> X y <= Rb * Rb ->
  X (svsub (o11x_step h x) (o11x_step h y)) <= o11x_k h Rb * X (svsub x y).
Proof.
  intros Hh HhL Hx Hy. apply Rle_trans with ((1 - h * (2 - h * Lc') * o11x_m Rb) * X (svsub x y)).
  - apply o11x_contract; assumption.
  - apply Rmult_le_compat_r; [apply rc_pr_nonneg | apply Rmax_l].
Qed.

(* El radio: fuera de la bola la coercividad gana. *)
Definition o11x_R : R := (INR nR + 1) * (o11_FM d Mi + 1) * T / rho.

Lemma o11x_R_pos : 0 < o11x_R.
Proof.
  unfold o11x_R. pose proof (pos_INR nR). pose proof o11x_FM_nonneg.
  apply Rdiv_lt_0_compat; [repeat apply Rmult_lt_0_compat; lra | exact Hrho].
Qed.

(* en el borde de la bola (y fuera), <grad phi(z), z> > 0 *)
Lemma o11x_coercive_state (z : nat -> R) :
  o11x_R * o11x_R <= X z -> 0 < sdotp d (gr z) z.
Proof.
  intros Hz.
  assert (Hpair : sdotp d (gr z) z = fel_pair d (q z) (fel_g nR d s0 Ccal (q z))).
  { transitivity (sdotp d (gr z) (svsub z z0)); [unfold sdotp, svsub; apply fdg_sum_f_R0_ext; intros; ring |].
    rewrite (o11_grad_pair nR d Ccal Wq T z z0).
    unfold fel_pair. apply fdg_sum_f_R0_ext. intros j _. rewrite o11x_q0. ring. }
  rewrite Hpair.
  apply (o11x_coercive nR d s0 Ccal (q z) rho (fun _ => eq_refl) (Rlt_le _ _ Hrho) Hadm).
  pose proof (o11_lower d Wq T HT Mi HMi z0 z) as Hl. rewrite o11x_sub0 in Hl.
  assert (Eq : fel_pair d (fun j => q z j - q z0 j) (fun j => q z j - q z0 j) = fel_pair d (q z) (q z)).
  { unfold fel_pair. apply fdg_sum_f_R0_ext. intros j _. rewrite o11x_q0. ring. }
  rewrite Eq in Hl.
  set (P := fel_pair d (q z) (q z)) in *.
  pose proof o11x_FM_nonneg as HFM. pose proof (pos_INR nR) as Hn.
  assert (HP0 : 0 <= P) by apply rc_pr_nonneg.
  set (K := (o11_FM d Mi + 1) * (T * T)) in *.
  assert (HK : 0 < K) by (unfold K; apply Rmult_lt_0_compat; nra).
  (* rho^2 P >= rho^2 R^2 / K = (n+1)^2 (FM+1) > n^2 *)
  assert (HRR : rho * rho * (o11x_R * o11x_R) = (INR nR + 1) * (INR nR + 1) * ((o11_FM d Mi + 1) * K)).
  { unfold o11x_R, K. field. lra. }
  assert (Hbig : INR nR * INR nR < rho * rho * P).
  { assert (H1 : rho * rho * (o11x_R * o11x_R) <= rho * rho * K * P).
    { replace (rho * rho * K * P) with (rho * rho * (K * P)) by ring.
      apply Rmult_le_compat_l; [nra | lra]. }
    rewrite HRR in H1.
    assert (H2 : (INR nR + 1) * (INR nR + 1) * K <= (INR nR + 1) * (INR nR + 1) * ((o11_FM d Mi + 1) * K)).
    { apply Rmult_le_compat_l; [nra |]. rewrite <- (Rmult_1_l K) at 1. apply Rmult_le_compat_r; lra. }
    assert (H3 : (INR nR + 1) * (INR nR + 1) * K <= rho * rho * P * K) by lra.
    assert (H4 : (INR nR + 1) * (INR nR + 1) <= rho * rho * P) by (apply (Rmult_le_reg_r K); lra).
    nra. }
  rewrite <- (sqrt_square (INR nR)) by exact Hn.
  rewrite <- (sqrt_square rho) at 1 by lra.
  rewrite <- sqrt_mult by nra.
  apply sqrt_lt_1; [nra | nra | nra].
Qed.

Lemma o11x_nsq_is_X (u v : nat -> R) :
  nsq d (vsub u v) = X (svsub u v).
Proof. reflexivity. Qed.

(* EXISTENCIA: el paso compuesto con la retraccion radial es una contraccion global; su punto
   fijo esta en la bola (fuera, la coercividad lo prohibe) y es un cero del gradiente. *)
Theorem o11x_fixed_point_exists (h : R) :
  0 < h -> h * Lc' < 2 -> exists ps, forall k, (k <= d)%nat -> gr ps k = 0.
Proof.
  intros Hh HhL.
  set (Rb := o11x_R). pose proof o11x_R_pos as HRb.
  set (kk := o11x_k h Rb). pose proof (o11x_k_range h Rb Hh HhL) as Hkk. fold kk in Hkk.
  set (c := sqrt kk).
  assert (Hcc : c * c = kk) by (apply sqrt_sqrt; lra).
  assert (c0 : 0 <= c) by apply sqrt_pos.
  assert (c1 : c < 1) by (unfold c; rewrite <- sqrt_1; apply sqrt_lt_1; lra).
  set (Sm := o11x_step h).
  assert (Hcb : forall x y, in_ball d z0 Rb x -> in_ball d z0 Rb y ->
     nsq d (vsub (Sm x) (Sm y))
     <= c * c * nsq d (vsub x y)).
  { intros x y Hx Hy. unfold in_ball in Hx, Hy. rewrite o11x_nsq_is_X, o11x_sub0 in Hx, Hy.
    rewrite !o11x_nsq_is_X, Hcc. apply o11x_contract_k; assumption. }
  pose proof (bp_contracts d Sm z0 Rb c HRb Hcb) as Hbp.
  destruct (banach_fixed_point_exists_unique d (bp d Sm z0 Rb) c c0 c1 Hbp z0) as [Hfix _].
  set (p := pstar d (bp d Sm z0 Rb) c c0 c1 Hbp z0) in *.
  rewrite o11x_nsq_is_X in Hfix.
  pose proof (o11x_X_zero _ (Req_le _ _ Hfix)) as Hfk.
  set (t := tfac d z0 Rb p).
  assert (Hz : ballproj d z0 Rb p = fun i => t * p i).
  { apply functional_extensionality. intro i. unfold ballproj, vadd, scalv, vsub. fold t. ring. }
  assert (Hbpz : forall k, (k <= d)%nat -> (t * p k) - h * gr (fun i => t * p i) k = p k).
  { intros k Hk. specialize (Hfk k Hk). unfold svsub, bp in Hfk. rewrite Hz in Hfk.
    unfold Sm, o11x_step in Hfk. lra. }
  destruct (Rle_dec (nsq d (vsub p z0)) (Rb * Rb)) as [Hin | Hout].
  - exists p. intros k Hk.
    assert (Ht : t = 1) by exact (tfac_inside d z0 Rb p Hin).
    pose proof (Hbpz k Hk) as H. rewrite Ht in H.
    assert (Hp1 : (fun i => 1 * p i) = p) by (apply functional_extensionality; intro; ring).
    rewrite Hp1 in H.
    assert (h * gr p k = 0) by lra.
    destruct (Rmult_integral _ _ H0) as [H1 | H1]; [lra | exact H1].
  - exfalso.
    pose proof (tfac_outside d z0 Rb p Hout) as Htn. fold t in Htn.
    pose proof (tfac_bounds d z0 Rb HRb p) as Htb. fold t in Htb.
    rewrite o11x_nsq_is_X, o11x_sub0 in Hout.
    set (N := nrm d (vsub p z0)) in *.
    assert (HNN : N * N = X p).
    { unfold N. rewrite (nrm_sqr d (vsub p z0)). rewrite o11x_nsq_is_X. apply o11x_sub0. }
    assert (HN0 : 0 <= N) by apply nrm_nonneg.
    assert (HNbig : Rb < N) by (destruct (Rle_lt_dec N Rb) as [Hle | Hlt]; [exfalso; apply Hout; rewrite <- HNN; apply Rmult_le_compat; lra | exact Hlt]).
    assert (Ht1 : t < 1) by nra.
    set (z := fun i => t * p i).
    assert (HXz : X z = Rb * Rb).
    { unfold z, sdotp. rewrite (fdg_sum_f_R0_ext _ (fun i => (t * t) * (p i * p i)) d) by (intros; ring).
      rewrite fdg_sum_f_R0_scal. fold (sdotp d p p). rewrite <- HNN, <- Htn. ring. }
    pose proof (o11x_coercive_state z (Req_le _ _ (eq_sym HXz))) as Hpos.
    (* pero <grad z, z> = (t - 1) t / h |p|^2 < 0 *)
    assert (Hgz : sdotp d (gr z) z = (t - 1) * t / h * X p).
    { unfold sdotp. rewrite <- fdg_sum_f_R0_scal. apply fdg_sum_f_R0_ext. intros k Hk.
      pose proof (Hbpz k Hk) as H. fold z in H.
      assert (Hg : gr z k = (t - 1) / h * p k).
      { apply (Rmult_eq_reg_l h); [| lra]. replace (h * ((t - 1) / h * p k)) with ((t - 1) * p k) by (field; lra). lra. }
      rewrite Hg. unfold z. field. lra. }
    assert (HXp : 0 < X p) by nra.
    assert (Hneg : (t - 1) * t / h * X p < 0).
    { assert (0 < (1 - t) * t / h * X p) by (apply Rmult_lt_0_compat; [apply Rdiv_lt_0_compat; [nra | lra] | lra]).
      replace ((t - 1) * t / h * X p) with (- ((1 - t) * t / h * X p)) by (field; lra). lra. }
    lra.
Qed.

Lemma o11x_sq_split (p ps : nat -> R) : X p <= 2 * X ps + 2 * X (svsub p ps).
Proof.
  unfold sdotp, svsub.
  apply Rle_trans with (sum_f_R0 (fun k => 2 * (ps k * ps k) + 2 * ((p k - ps k) * (p k - ps k))) d).
  - apply mej_sum_le. intros i _. pose proof (Rle_0_sqr (p i - 2 * ps i)) as H. unfold Rsqr in H. nra.
  - rewrite mej_sum_add, !mej_sum_scal. lra.
Qed.

(* OBSERVACION 11(a), ENSAMBLADA: existe el punto fijo, es el unico cero de la conducta, y
   toda orbita de la Definicion 1 converge a el a tasa geometrica, sin crecer. *)
Theorem observacion11_a (eta c : R) :
  c < 0 -> 0 < eta -> eta * (- c) * T * Lc' < 2 ->
  exists ps,
    (forall k, (k <= d)%nat ->
       behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T ps k = 0) /\
    (forall pz, (forall k, (k <= d)%nat ->
       behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T pz k = 0) ->
       forall k, (k <= d)%nat -> pz k = ps k) /\
    (forall p0, exists r A, 0 <= r < 1 /\ 0 <= A /\
       forall t, X (svsub (o11_orbit nR d Ccal Wq T eta c p0 t) ps) <= A * r ^ t /\
                 X (svsub (o11_orbit nR d Ccal Wq T eta c p0 (S t)) ps)
                   <= X (svsub (o11_orbit nR d Ccal Wq T eta c p0 t) ps)).
Proof.
  intros Hc Heta HhL.
  set (h := eta * (- c) * T) in *.
  assert (Hh : 0 < h) by (unfold h; apply Rmult_lt_0_compat; [apply Rmult_lt_0_compat |]; lra).
  destruct (o11x_fixed_point_exists h Hh HhL) as [ps Hps].
  assert (HcT : c * T <> 0) by (apply Rmult_integral_contrapositive; split; lra).
  assert (Hbg : forall p k, behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T p k
                            = c * T * gr p k) by (intros; apply o11_behavior_is_gradient; exact HT).
  exists ps. split; [| split].
  - intros k Hk. rewrite Hbg, (Hps k Hk). ring.
  - intros pz Hz k Hk.
    assert (Hgz : forall j, (j <= d)%nat -> gr pz j = 0).
    { intros j Hj. pose proof (Hz j Hj) as H. rewrite Hbg in H.
      destruct (Rmult_integral _ _ H) as [H1 | H1]; [contradiction | exact H1]. }
    set (Rb := sqrt (X pz + X ps)).
    assert (H0z : 0 <= X pz) by apply rc_pr_nonneg. assert (H0s : 0 <= X ps) by apply rc_pr_nonneg.
    assert (HRb : Rb * Rb = X pz + X ps) by (apply sqrt_sqrt; lra).
    pose proof (o11x_strong_state pz ps Rb ltac:(lra) ltac:(lra)) as Hs.
    rewrite (o11x_dotp_zero_on (svsub (gr pz) (gr ps)) (svsub pz ps)) in Hs
      by (intros j Hj; unfold svsub; rewrite (Hgz j Hj), (Hps j Hj); ring).
    pose proof (o11x_m_pos Rb) as Hm.
    assert (HX : X (svsub pz ps) <= 0).
    { pose proof (rc_pr_nonneg d (svsub pz ps)). apply (Rmult_le_reg_l (o11x_m Rb)); [exact Hm |]. lra. }
    pose proof (o11x_X_zero _ HX k Hk) as H. unfold svsub in H. lra.
  - intros p0.
    set (X0 := X (svsub p0 ps)).
    assert (HX0 : 0 <= X0) by apply rc_pr_nonneg.
    assert (H0s : 0 <= X ps) by apply rc_pr_nonneg.
    set (Rb := sqrt (2 * X ps + 2 * X0)).
    assert (HRb : Rb * Rb = 2 * X ps + 2 * X0) by (apply sqrt_sqrt; lra).
    set (kk := o11x_k h Rb).
    pose proof (o11x_k_range h Rb Hh HhL) as Hkk. fold kk in Hkk.
    assert (Hfix : forall p, X (svsub (o11x_step h p) ps) = X (svsub (o11x_step h p) (o11x_step h ps))).
    { intro p. unfold sdotp, svsub. apply fdg_sum_f_R0_ext. intros k Hk.
      assert (E : o11x_step h ps k = ps k) by (unfold o11x_step; rewrite (Hps k Hk); ring).
      rewrite E. ring. }
    assert (Horb : forall t, X (svsub (o11_orbit nR d Ccal Wq T eta c p0 (S t)) ps)
                             = X (svsub (o11x_step h (o11_orbit nR d Ccal Wq T eta c p0 t)) ps)).
    { intro t. unfold sdotp, svsub. apply fdg_sum_f_R0_ext. intros k _.
      simpl. rewrite Hbg. unfold o11x_step, h. ring. }
    assert (Key : forall p, X (svsub p ps) <= X0 -> X (svsub (o11x_step h p) ps) <= kk * X (svsub p ps)).
    { intros p Hp. rewrite Hfix. apply o11x_contract_k; [exact Hh | exact HhL | |].
      - pose proof (o11x_sq_split p ps). lra.
      - lra. }
    assert (Hall : forall t, X (svsub (o11_orbit nR d Ccal Wq T eta c p0 t) ps) <= kk ^ t * X0).
    { induction t as [| t IH].
      - simpl. fold X0. lra.
      - rewrite Horb.
        assert (Hpw : kk ^ t <= 1) by (apply o11_pow_le1; lra).
        pose proof (pow_le kk t (proj1 Hkk)).
        assert (Ht : X (svsub (o11_orbit nR d Ccal Wq T eta c p0 t) ps) <= X0) by nra.
        apply Rle_trans with (kk * X (svsub (o11_orbit nR d Ccal Wq T eta c p0 t) ps)); [exact (Key _ Ht) |].
        simpl. replace (kk * kk ^ t * X0) with (kk * (kk ^ t * X0)) by ring.
        apply Rmult_le_compat_l; [lra | exact IH]. }
    exists kk, X0. split; [exact Hkk |]. split; [exact HX0 |].
    intro t. split; [rewrite Rmult_comm; exact (Hall t) |].
    rewrite Horb.
    assert (Hpw : kk ^ t <= 1) by (apply o11_pow_le1; lra).
    pose proof (pow_le kk t (proj1 Hkk)).
    pose proof (Hall t) as Ht.
    assert (Ht' : X (svsub (o11_orbit nR d Ccal Wq T eta c p0 t) ps) <= X0) by nra.
    pose proof (Key _ Ht') as HK.
    assert (H0t : 0 <= X (svsub (o11_orbit nR d Ccal Wq T eta c p0 t) ps))
      by exact (rc_pr_nonneg d (svsub (o11_orbit nR d Ccal Wq T eta c p0 t) ps)).
    set (Xt := X (svsub (o11_orbit nR d Ccal Wq T eta c p0 t) ps)) in *.
    assert (kk * Xt <= Xt) by (apply Rle_trans with (1 * Xt); [apply Rmult_le_compat_r; lra | lra]).
    lra.
Qed.

End State.

(* NO VACUIDAD: regiones +1 y -1 (d = 0, nR = 1), W_q = 1 (inversa Mi = 1), T = 1, c = -1,
   eta = 1/2: todas las hipotesis valen a la vez, y el teorema entrega un punto fijo que
   nadie le dio. *)
Lemma o11x_pm_witness :
  exists ps : nat -> R, forall k, (k <= 0)%nat ->
    behaviorvec 1 0 mej_pm (fun i l => (-1) * fdg_mv 0 (WqT (fun _ _ : nat => 1)) (mej_pm i) l)
                (fun _ _ : nat => 1) 1 ps k = 0.
Proof.
  assert (HL : Lc 1 1 1 = 1) by (unfold Lc; field).
  edestruct (observacion11_a 1 0 mej_pm (fun _ _ : nat => 1) 1 ltac:(lra) 1 1) with
    (Mi := fun _ _ : nat => 1) (rho := 1) (eta := / 2) (c := -1) as [ps [Hps _]].
  - intro v. unfold dotv, fdg_mv. simpl. nra.
  - intro j. unfold dotv, mej_pm. simpl. destruct j; lra.
  - lra.
  - rewrite HL. lra.
  - intros x j Hj. replace j with 0%nat by lia. simpl. ring.
  - exact Rlt_0_1.
  - exact rc_pm_admissible.
  - lra.
  - lra.
  - rewrite HL. lra.
  - exists ps. exact Hps.
Qed.
