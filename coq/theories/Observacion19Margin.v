(* ==================================================================== *)
(* Observacion19Margin.v                                                *)
(*                                                                      *)
(* OBSERVACION 19 SIN SUPONER EL MARGEN NI EL PUNTO FIJO. La 19 dice    *)
(* «sea r0 > 0 el margen de coercividad de la parte atada-saciada de    *)
(* D_p b en una region acotada K», y «sea p* el punto fijo de la        *)
(* Observacion 11». Observacion19RealDynamics.v toma las dos cosas como *)
(* hipotesis de seccion (Hmargin, Htied). Aca se derivan las dos.       *)
(*                                                                      *)
(* Todo sale de las Definiciones 1-2: logits <W_q z, C_i>/T, pesos      *)
(* softmax w_i, a_i = W_q^T C_i.                                        *)
(*  o19m_logit_bound: en la bola B(xh, r), |<W_q z, C_i>| <= sqrt K2,   *)
(*    K2 = bq (2|xh|^2 + 2 r^2) RE2 (Cauchy-Schwarz y |W_q v| acotada). *)
(*  o19m_wmin: cada peso es >= e^(-2M)/(R+1), M = sqrt K2 / T (R+1     *)
(*    regiones, indices 0..R).                                          *)
(*  o19_margin_derived: con l11_margin (la admisibilidad da            *)
(*    Var_w(a.v) >= w_min rho^2 |v|^2/(|Mi|_F^2 + 1)), el margen        *)
(*    r0 = (-c/T) e^(-2M) rho^2 / ((R+1)(|Mi|_F^2 + 1)) vale en toda la *)
(*    bola, y r0 > 0 (o19_r0_pos). No es hipotesis: es una formula.     *)
(*  o19m_tied_of_zero: el punto fijo de la Observacion 11 (observacion11_a) *)
(*    es un cero atado, sum_i w_i(pstar) a_i = 0.                          *)
(*  observacion19: la 19(ii) entera, para la dinamica real: existe p*,  *)
(*    y para todo Delta cuya contribucion a la parte simetrica quede    *)
(*    bajo r0 en la bola (la (i)), si el paso en p* cabe en la bola,    *)
(*    hay un unico punto fijo en ella y el paso no lineal contrae.      *)
(*                                                                      *)
(* Hipotesis, las del enunciado: c < 0, W_q invertible (inversa a       *)
(* izquierda Mi), admisibilidad rho > 0, las cotas bq de W_q y RE2 de   *)
(* |C_i|^2, y el rango del paso de la Observacion 11 para que exista p*. *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Require Import Libertad.BanachOnInvariantBall.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.
Require Import Libertad.FreeEnergyRecursionConverges.
Require Import Libertad.MonotoneGameClosesH1OnBall.
Require Import Libertad.JacobianBoundsOnBallGiveMonotoneCocoercive.
Require Import Libertad.SegmentAverageFromJacobian.
Require Import Libertad.Observacion19RealDynamics.
Require Import Libertad.Observacion11SpectralRadius.
Require Import Libertad.SoftmaxQueryBounds.
Require Import Libertad.SatiatedMonotoneGradientDischarge.
Require Import Libertad.SatiatedDescentLemma.
Require Import Libertad.Observacion11FixedPointExists.
Open Scope R_scope.

Section Margin.
Variables (nR d : nat) (Ccal Wq : nat -> nat -> R) (T : R).
Hypothesis HT : T > 0.
Variables (bq RE2 : R).
Hypothesis hq : forall v : nat -> R, dotv d (fdg_mv d Wq v) (fdg_mv d Wq v) <= bq * dotv d v v.
Hypothesis hRE : forall j : nat, dotv d (Ccal j) (Ccal j) <= RE2.
Hypothesis bq0 : 0 <= bq.
Variable Mi : nat -> nat -> R.
Hypothesis HMi : forall (x : nat -> R) j, (j <= d)%nat ->
  sum_f_R0 (fun l => Mi j l * sum_f_R0 (fun k => Wq l k * x k) d) d = x j.
Variable rho : R.
Hypothesis Hrho : 0 < rho.
Hypothesis Hadm : rc_adm nR d Ccal rho.
Variable c : R.
Hypothesis Hc : c < 0.
Variables (xh : nat -> R) (r : R).

Local Notation w := (weightvec nR d Ccal Wq T).

Lemma o19m_RE2_nonneg : 0 <= RE2.
Proof. pose proof (hRE 0%nat). pose proof (nsq_nonneg d (Ccal 0%nat)). unfold nsq, dotp in *. unfold dotv in *. lra. Qed.

Lemma o19m_sq_split (z : nat -> R) : nsq d z <= 2 * nsq d xh + 2 * nsq d (vsub z xh).
Proof.
  unfold nsq, dotp, vsub.
  apply Rle_trans with (sum_f_R0 (fun k => 2 * (xh k * xh k) + 2 * ((z k - xh k) * (z k - xh k))) d).
  - apply mej_sum_le. intros i _. pose proof (Rle_0_sqr (z i - 2 * xh i)) as H. unfold Rsqr in H. nra.
  - rewrite mej_sum_add, !mej_sum_scal. lra.
Qed.

Definition o19m_K2 : R := bq * (2 * nsq d xh + 2 * (r * r)) * RE2.
Definition o19m_M : R := sqrt o19m_K2 / T.

Lemma o19m_K2_nonneg : 0 <= o19m_K2.
Proof.
  unfold o19m_K2. pose proof o19m_RE2_nonneg. pose proof (nsq_nonneg d xh).
  apply Rmult_le_pos; [apply Rmult_le_pos; nra | lra].
Qed.

Lemma o19m_logit_bound (z : nat -> R) (i : nat) :
  in_ball d xh r z -> Rabs (alphavec d Ccal Wq z i / T) <= o19m_M.
Proof.
  intros Hz. unfold in_ball in Hz.
  set (a := alphavec d Ccal Wq z i).
  assert (Hcs : a * a <= nsq d (fdg_mv d Wq z) * nsq d (Ccal i)) by exact (cauchy_schwarz d (fdg_mv d Wq z) (Ccal i)).
  assert (H1 : nsq d (fdg_mv d Wq z) <= bq * nsq d z) by exact (hq z).
  assert (H2 : nsq d (Ccal i) <= RE2) by exact (hRE i).
  pose proof (o19m_sq_split z) as H3.
  pose proof (nsq_nonneg d (fdg_mv d Wq z)) as N1. pose proof (nsq_nonneg d (Ccal i)) as N2.
  pose proof (nsq_nonneg d z) as N3. pose proof o19m_RE2_nonneg as HR.
  assert (H4 : nsq d (fdg_mv d Wq z) <= bq * (2 * nsq d xh + 2 * (r * r))).
  { apply Rle_trans with (bq * nsq d z); [exact H1 |]. apply Rmult_le_compat_l; [exact bq0 | lra]. }
  assert (H5 : nsq d (fdg_mv d Wq z) * nsq d (Ccal i) <= o19m_K2).
  { unfold o19m_K2. apply Rmult_le_compat; assumption. }
  assert (Ha : Rabs a <= sqrt o19m_K2).
  { rewrite <- sqrt_Rsqr_abs. apply sqrt_le_1_alt. unfold Rsqr. lra. }
  unfold o19m_M. unfold Rdiv. rewrite Rabs_mult, (Rabs_right (/ T)) by (left; apply Rinv_0_lt_compat; lra).
  apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; lra | exact Ha].
Qed.

(* PESO MINIMO EN LA BOLA *)
Lemma o19m_wmin (z : nat -> R) :
  in_ball d xh r z -> exp (- o19m_M) * exp (- o19m_M) / INR (S nR) <= rc_min (fun i => w z i) nR.
Proof.
  intros Hz. apply o11x_rc_min_ge. intros i Hi.
  set (M := o19m_M).
  assert (HM : forall k, - M <= alphavec d Ccal Wq z k / T <= M).
  { intro k. pose proof (o19m_logit_bound z k Hz) as H. fold M in H.
    pose proof (Rle_abs (alphavec d Ccal Wq z k / T)). pose proof (Rle_abs (- (alphavec d Ccal Wq z k / T))).
    rewrite Rabs_Ropp in *. lra. }
  assert (HZ : Zpartvec nR d Ccal Wq T z <= exp M * INR (S nR)).
  { unfold Zpartvec. rewrite <- sum_cte. apply mej_sum_le. intros k _. unfold expwvec.
    apply rc_exp_mono. apply HM. }
  pose proof (Zpartvec_pos nR d Ccal Wq T z) as HZ0.
  assert (Hn : 0 < INR (S nR)) by (apply lt_0_INR; lia).
  assert (Hea : exp (- M) <= expwvec d Ccal Wq T z i) by (unfold expwvec; apply rc_exp_mono; apply HM).
  assert (HeM : exp M * exp (- M) = 1) by (rewrite <- exp_plus; replace (M + - M) with 0 by ring; apply exp_0).
  pose proof (exp_pos M). pose proof (exp_pos (- M)).
  unfold weightvec.
  apply (Rmult_le_reg_r (INR (S nR) * Zpartvec nR d Ccal Wq T z)); [apply Rmult_lt_0_compat; lra |].
  replace (exp (- M) * exp (- M) / INR (S nR) * (INR (S nR) * Zpartvec nR d Ccal Wq T z))
    with (exp (- M) * exp (- M) * Zpartvec nR d Ccal Wq T z) by (field; lra).
  replace (expwvec d Ccal Wq T z i / Zpartvec nR d Ccal Wq T z * (INR (S nR) * Zpartvec nR d Ccal Wq T z))
    with (expwvec d Ccal Wq T z i * INR (S nR)) by (field; lra).
  apply Rle_trans with (exp (- M) * exp (- M) * (exp M * INR (S nR))).
  - apply Rmult_le_compat_l; [nra | exact HZ].
  - replace (exp (- M) * exp (- M) * (exp M * INR (S nR))) with (exp (- M) * INR (S nR) * (exp M * exp (- M))) by ring.
    rewrite HeM, Rmult_1_r. apply Rmult_le_compat_r; lra.
Qed.

(* EL MARGEN r0, COMO FORMULA DE LOS DATOS *)
Definition o19_r0 : R :=
  (- c / T) * (exp (- o19m_M) * exp (- o19m_M) / INR (S nR)) * (rho * rho) / (l11_FM d Mi + 1).

Lemma o19_r0_pos : 0 < o19_r0.
Proof.
  unfold o19_r0. pose proof (l11_FM_nonneg d Mi).
  assert (Hn : 0 < INR (S nR)) by (apply lt_0_INR; lia).
  assert (Hct : 0 < - c / T) by (apply Rdiv_lt_0_compat; lra).
  assert (Hw : 0 < exp (- o19m_M) * exp (- o19m_M) / INR (S nR))
    by (apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat; apply exp_pos | exact Hn]).
  apply Rdiv_lt_0_compat; [| lra].
  apply Rmult_lt_0_compat; [apply Rmult_lt_0_compat; assumption | nra].
Qed.

Theorem o19_margin_derived (z : nat -> R) :
  in_ball d xh r z -> forall v, o19_r0 * nsq d v <= (- c / T) * o19_var nR d Ccal Wq T z v.
Proof.
  intros Hz v.
  pose proof (l11_margin nR d Ccal Wq T Mi rho z v HMi Hrho Hadm) as Hm.
  pose proof (o19m_wmin z Hz) as Hw.
  pose proof (l11_FM_nonneg d Mi) as HF.
  pose proof (nsq_nonneg d v) as Hv.
  set (wl := exp (- o19m_M) * exp (- o19m_M) / INR (S nR)) in *.
  set (wm := rc_min (fun i => w z i) nR) in *.
  set (Var := o19_var nR d Ccal Wq T z v) in *.
  assert (Hct : 0 < - c / T) by (apply Rdiv_lt_0_compat; lra).
  assert (Hrr : 0 <= rho * rho * nsq d v) by (apply Rmult_le_pos; nra).
  assert (H1 : wl * (rho * rho) * nsq d v <= (l11_FM d Mi + 1) * Var).
  { apply Rle_trans with (wm * (rho * rho) * nsq d v); [| exact Hm].
    rewrite !Rmult_assoc. apply Rmult_le_compat_r; [rewrite <- Rmult_assoc; exact Hrr | exact Hw]. }
  unfold o19_r0. fold wl.
  replace ((- c / T) * wl * (rho * rho) / (l11_FM d Mi + 1) * nsq d v)
    with ((- c / T) * (wl * (rho * rho) * nsq d v / (l11_FM d Mi + 1))) by (field; lra).
  apply Rmult_le_compat_l; [lra |].
  apply (Rmult_le_reg_r (l11_FM d Mi + 1)); [lra |].
  replace (wl * (rho * rho) * nsq d v / (l11_FM d Mi + 1) * (l11_FM d Mi + 1))
    with (wl * (rho * rho) * nsq d v) by (field; lra).
  lra.
Qed.

End Margin.

(* El punto fijo de la Observacion 11 es un cero atado: sum_i w_i(pstar) a_i = 0. *)
Lemma o19m_tied_of_zero (nR d : nat) (Ccal Wq : nat -> nat -> R) (T c : R) (ps : nat -> R) :
  c <> 0 ->
  (forall k, (k <= d)%nat ->
     behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T ps k = 0) ->
  forall k, (k <= d)%nat -> sum_f_R0 (fun i => weightvec nR d Ccal Wq T ps i * o19_a d Ccal Wq i k) nR = 0.
Proof.
  intros Hc Hz k Hk. pose proof (Hz k Hk) as H. unfold behaviorvec in H.
  assert (E : sum_f_R0 (fun i => weightvec nR d Ccal Wq T ps i * (c * fdg_mv d (WqT Wq) (Ccal i) k)) nR
              = c * sum_f_R0 (fun i => weightvec nR d Ccal Wq T ps i * o19_a d Ccal Wq i k) nR).
  { rewrite <- mej_sum_scal. apply mej_sum_ext. intros i _. unfold o19_a, fdg_mv, WqT. ring. }
  rewrite E in H. destruct (Rmult_integral _ _ H) as [H1 | H1]; [contradiction | exact H1].
Qed.

(* OBSERVACION 19, ENSAMBLADA: p* existe (Observacion 11), el margen r0 es una formula de los
   datos, y para todo Delta que cumpla la (i) en la bola y cuyo paso en p* quepa en ella, la
   dinamica real tiene un unico punto fijo en la bola y el paso no lineal contrae. *)
Theorem observacion19 (nR d : nat) (Ccal Wq : nat -> nat -> R) (T : R) (HT : T > 0)
  (bq RE2 : R)
  (hq : forall v : nat -> R, dotv d (fdg_mv d Wq v) (fdg_mv d Wq v) <= bq * dotv d v v)
  (hRE : forall j : nat, dotv d (Ccal j) (Ccal j) <= RE2) (bq0 : 0 <= bq)
  (HLc : 0 < Lc T bq RE2)
  (Mi : nat -> nat -> R)
  (HMi : forall (x : nat -> R) j, (j <= d)%nat ->
     sum_f_R0 (fun l => Mi j l * sum_f_R0 (fun k => Wq l k * x k) d) d = x j)
  (rho : R) (Hrho : 0 < rho) (Hadm : rc_adm nR d Ccal rho)
  (c eta0 : R) (Hc : c < 0) (Heta0 : 0 < eta0) (Heta0L : eta0 * (- c) * T * Lc T bq RE2 < 2) :
  exists ps,
    (forall k, (k <= d)%nat ->
       behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T ps k = 0) /\
    forall (r : R) (Vcal : nat -> nat -> R) (D eta : R),
      0 < r ->
      (forall z, in_ball d ps r z -> forall v,
         o19_cov nR d Ccal Vcal Wq T c z v / T <= D * nsq d v) ->
      D < o19_r0 nR d T bq RE2 Mi rho c ps r ->
      0 < eta ->
      eta < 2 * beta_link (o19_s nR d Ccal Vcal Wq T) (o19_m D (o19_r0 nR d T bq RE2 Mi rho c ps r))
                          (o19_kap nR d Ccal Vcal Wq T) ->
      eta * nrm d (fun k => sum_f_R0 (fun i => weightvec nR d Ccal Wq T ps i * o19_Dl d Ccal Vcal Wq c i k) nR)
        <= (1 - ccoco (o19_m D (o19_r0 nR d T bq RE2 Mi rho c ps r)
                       * o19_m D (o19_r0 nR d T bq RE2 Mi rho c ps r))
                      (beta_link (o19_s nR d Ccal Vcal Wq T)
                                 (o19_m D (o19_r0 nR d T bq RE2 Mi rho c ps r))
                                 (o19_kap nR d Ccal Vcal Wq T)) eta) * r ->
      (exists p, in_ball d ps r p /\ nsq d (vsub (stepF (o19_G nR d Ccal Vcal Wq T) eta p) p) = 0)
      /\ (forall p q, in_ball d ps r p -> in_ball d ps r q ->
            nsq d (vsub (stepF (o19_G nR d Ccal Vcal Wq T) eta p) p) = 0 ->
            nsq d (vsub (stepF (o19_G nR d Ccal Vcal Wq T) eta q) q) = 0 ->
            nsq d (vsub p q) = 0)
      /\ (forall x y, in_ball d ps r x -> in_ball d ps r y ->
            nsq d (vsub (stepF (o19_G nR d Ccal Vcal Wq T) eta x) (stepF (o19_G nR d Ccal Vcal Wq T) eta y))
            <= qcoco (o19_m D (o19_r0 nR d T bq RE2 Mi rho c ps r)
                      * o19_m D (o19_r0 nR d T bq RE2 Mi rho c ps r))
                     (beta_link (o19_s nR d Ccal Vcal Wq T)
                                (o19_m D (o19_r0 nR d T bq RE2 Mi rho c ps r))
                                (o19_kap nR d Ccal Vcal Wq T)) eta
               * nsq d (vsub x y))
      /\ qcoco (o19_m D (o19_r0 nR d T bq RE2 Mi rho c ps r)
                * o19_m D (o19_r0 nR d T bq RE2 Mi rho c ps r))
               (beta_link (o19_s nR d Ccal Vcal Wq T)
                          (o19_m D (o19_r0 nR d T bq RE2 Mi rho c ps r))
                          (o19_kap nR d Ccal Vcal Wq T)) eta < 1.
Proof.
  destruct (observacion11_a nR d Ccal Wq T HT bq RE2 hq hRE bq0 HLc Mi HMi rho Hrho Hadm eta0 c Hc Heta0 Heta0L)
    as [ps [Hps _]].
  exists ps. split; [exact Hps |].
  intros r Vcal D eta Hr Hcov Hgap Heta Hlt Hres.
  apply (observacion19_ii_real nR d Ccal Vcal Wq T HT c (o19_r0 nR d T bq RE2 Mi rho c ps r) D r ps Hr).
  - intros z Hz v. exact (o19_margin_derived nR d Ccal Wq T HT bq RE2 hq hRE bq0 Mi HMi rho Hrho Hadm c Hc ps r z Hz v).
  - exact Hcov.
  - exact Hgap.
  - exact Heta.
  - exact Hlt.
  - apply (o19m_tied_of_zero nR d Ccal Wq T c ps); [lra | exact Hps].
  - exact Hres.
Qed.
