(* ==================================================================== *)
(* Observacion11GeometricConvergence.v                                  *)
(*                                                                      *)
(* OBSERVACION 11(a), LA CONVERGENCIA, SIN OPIAL: la recursion de la    *)
(* Definicion 1 en la rama saciada converge al punto fijo desde todo    *)
(* arranque, a tasa GEOMETRICA, y el punto fijo es unico.               *)
(*                                                                      *)
(* Todo sale de las Definiciones 1-2: logits <W_q p, C_i>/T, pesos      *)
(* softmax w_i, conducta b = sum_i w_i V_i, recursion p + eta b(p).     *)
(* La rama saciada es V_i = c W_q^T C_i con c < 0.                      *)
(*  o11_behavior_is_gradient: b = c T grad phi, phi = ln Z(W_q p / T),  *)
(*    asi que p + eta b(p) ES p - h grad phi(p), h = eta |c| T.         *)
(*  o11_grad_pair: <grad phi(p), p - ps> = <q - qs, g(q)>, q = W_q p/T, *)
(*    el par de la Proposicion 24 en la consulta.                       *)
(*  o11_fejer: con la cocoercividad DEMOSTRADA (satiated_cocoercive),   *)
(*    |p' - ps|^2 <= |p - ps|^2 - h (2 - h Lc) <grad, p - ps>: la       *)
(*    orbita no sale de la bola de radio |p0 - ps|.                     *)
(*  o11_ball + o11_strong: en esa bola la monotonia fuerte de la        *)
(*    consulta (rc_strong_mono, por admisibilidad) baja al estado por   *)
(*    la inversa a izquierda Mi de W_q y rc_frobenius:                  *)
(*    <grad, p - ps> >= m |p - ps|^2, m > 0 explicito.                  *)
(*  observacion11_converges: |p_t - ps|^2 <= A r^t con 0 <= r < 1, y    *)
(*    |p_t - ps| no crece (Observacion 11(c)).                          *)
(*  observacion11_unique: todo cero del campo es ps.                    *)
(*  observacion11_b_lipschitz: Observacion 11(b), b es (|c| T Lc)-      *)
(*    Lipschitz en todo R^d (cocoercividad mas Cauchy-Schwarz).         *)
(*  o11_pm_witness: no vacuidad, regiones +1 y -1.                      *)
(*                                                                      *)
(* Hipotesis, las del enunciado y nada mas: c < 0; eta |c| T Lc < 2,    *)
(* que es eta < eta* del paper (Lc = bq RE2 / T^2, bq = |W_q|^2,        *)
(* RE2 la cota de |C_i|^2); W_q invertible (inversa a izquierda Mi);    *)
(* 0 en el interior de conv{C_i} en forma cuantitativa (rc_adm rho,     *)
(* rho > 0); un equilibrio ps. Su EXISTENCIA la demuestra el bloque     *)
(* nativo (FastEquilibriumExistsInteriorHull.v) bajo esas mismas        *)
(* hipotesis geometricas; aca entra como el cero g(rc_qof ps) = 0, en   *)
(* la misma forma que proposicion24_i_recursion.                        *)
(*                                                                      *)
(* Lo que cambia respecto de BaillonHaddadSatiatedConvergence.v: alli   *)
(* la convergencia venia de Opial, un hecho importado como hipotesis,   *)
(* y sin tasa. Aca no hay Opial ni teorema de limite: Fejer mas         *)
(* monotonia fuerte en la bola que la orbita no abandona dan una        *)
(* contraccion geometrica del cuadrado de la distancia.                 *)
(*                                                                      *)
(* 27 Qed, 0 Admitted, 0 Axiom propios. Print Assumptions: los axiomas  *)
(* de Coq.Reals mas Classical_Prop.classic y functional_extensionality, *)
(* heredados de satiated_cocoercive y rc_strong_mono.                   *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.SatiatedMonotoneGradientDischarge.
Require Import Libertad.SatiatedDescentLemma.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.
Require Import Libertad.FreeEnergyRecursionConverges.
Open Scope R_scope.

Section Observacion11.
Variables (nR d : nat) (Ccal Wq : nat -> nat -> R) (T : R).
Hypothesis HT : T > 0.

(* La consulta en coordenadas de logit: q = W_q p / T, regiones e_i = C_i, sin prior. *)
Definition o11_q (p : nat -> R) (j : nat) : R := fdg_mv d Wq p j / T.
Local Notation s0 := (fun _ : nat => 0).

Lemma o11_logit (p : nat -> R) (i : nat) :
  mej_logit d s0 Ccal (o11_q p) i = alphavec d Ccal Wq p i / T.
Proof.
  unfold mej_logit, o11_q, alphavec, dotv. rewrite Rplus_0_l.
  rewrite (fdg_sum_f_R0_ext _ (fun j => / T * (fdg_mv d Wq p j * Ccal i j)) d)
    by (intros; unfold Rdiv; ring).
  rewrite fdg_sum_f_R0_scal. unfold Rdiv. ring.
Qed.

Lemma o11_w (p : nat -> R) (i : nat) :
  fel_w nR d s0 Ccal (o11_q p) i = weightvec nR d Ccal Wq T p i.
Proof.
  unfold fel_w, mej_w, mej_Z, weightvec, expwvec, Zpartvec.
  rewrite o11_logit. f_equal. apply fdg_sum_f_R0_ext. intros j _. rewrite o11_logit. reflexivity.
Qed.

Lemma o11_g (p : nat -> R) (j : nat) :
  fel_g nR d s0 Ccal (o11_q p) j = behaviorvec nR d Ccal Ccal Wq T p j.
Proof.
  unfold fel_g, behaviorvec. apply fdg_sum_f_R0_ext. intros i _. rewrite o11_w. reflexivity.
Qed.

Lemma o11_q_sub (p ps : nat -> R) (j : nat) :
  o11_q p j - o11_q ps j = fdg_mv d Wq (fun k => p k - ps k) j / T.
Proof.
  unfold o11_q, fdg_mv, Rdiv. rewrite <- Rmult_minus_distr_r, <- fdg_sum_f_R0_minus.
  f_equal. apply fdg_sum_f_R0_ext. intros; ring.
Qed.

(* <grad p, p - ps> es el par de Prop. 24 en coordenadas de logit. *)
Lemma o11_grad_pair (p ps : nat -> R) :
  sdotp d (grad nR d Ccal Wq T p) (svsub p ps)
  = fel_pair d (fun j => o11_q p j - o11_q ps j) (fel_g nR d s0 Ccal (o11_q p)).
Proof.
  unfold fel_pair.
  rewrite (fdg_sum_f_R0_ext (fun j => (o11_q p j - o11_q ps j) * fel_g nR d s0 Ccal (o11_q p) j)
             (fun j => / T * (fdg_mv d Wq (svsub p ps) j * behaviorvec nR d Ccal Ccal Wq T p j)) d)
    by (intros j _; rewrite o11_q_sub, o11_g; unfold svsub, Rdiv; ring).
  rewrite fdg_sum_f_R0_scal.
  unfold sdotp, grad.
  rewrite (fdg_sum_f_R0_ext (fun i => fdg_mv d (WqT Wq) (behaviorvec nR d Ccal Ccal Wq T p) i / T * svsub p ps i)
             (fun i => / T * (fdg_mv d (WqT Wq) (behaviorvec nR d Ccal Ccal Wq T p) i * svsub p ps i)) d)
    by (intros; unfold Rdiv; ring).
  rewrite fdg_sum_f_R0_scal. f_equal.
  fold (dotv d (fdg_mv d (WqT Wq) (behaviorvec nR d Ccal Ccal Wq T p)) (svsub p ps)).
  rewrite (dotv_adjoint d (WqT Wq) Wq (fun k l => eq_refl)).
  unfold dotv. apply fdg_sum_f_R0_ext. intros; ring.
Qed.

Lemma o11_q_is_rc_qof (p : nat -> R) (j : nat) : o11_q p j = rc_qof d Wq T p j.
Proof. reflexivity. Qed.

(* La recursion de la Definicion 1 en la rama saciada, V_i = c W_q^T C_i: p + eta b(p) es
   EXACTAMENTE el paso de gradiente p - (eta |c| T) grad phi(p). *)
Lemma o11_behavior_is_gradient (c : R) (p : nat -> R) (k : nat) :
  behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T p k
  = c * T * grad nR d Ccal Wq T p k.
Proof.
  unfold behaviorvec, grad, fdg_mv, WqT.
  rewrite (fdg_sum_f_R0_ext _ (fun i => sum_f_R0 (fun l => c * (Wq l k * (weightvec nR d Ccal Wq T p i * Ccal i l))) d) nR)
    by (intros i _; transitivity ((weightvec nR d Ccal Wq T p i * c) * sum_f_R0 (fun l => Wq l k * Ccal i l) d);
        [ring | rewrite <- fdg_sum_f_R0_scal; apply fdg_sum_f_R0_ext; intros; ring]).
  rewrite mej_sum_swap.
  rewrite (fdg_sum_f_R0_ext _ (fun l => c * (Wq l k * sum_f_R0 (fun i => weightvec nR d Ccal Wq T p i * Ccal i l) nR)) d)
    by (intros l _; transitivity ((c * Wq l k) * sum_f_R0 (fun i => weightvec nR d Ccal Wq T p i * Ccal i l) nR);
        [rewrite <- fdg_sum_f_R0_scal; apply fdg_sum_f_R0_ext; intros; ring | ring]).
  rewrite fdg_sum_f_R0_scal. unfold behaviorvec.
  assert (Hid : forall S0, c * S0 = c * T * (S0 / T)) by (intro; field; lra).
  apply Hid.
Qed.

Lemma o11_expand_m (m : nat) (x g : nat -> R) (h : R) :
  sum_f_R0 (fun k => (x k - h * g k) * (x k - h * g k)) m
  = sum_f_R0 (fun k => x k * x k) m - 2 * h * sum_f_R0 (fun k => g k * x k) m
    + h * h * sum_f_R0 (fun k => g k * g k) m.
Proof. induction m as [| m IH]; simpl; [ring | rewrite IH; ring]. Qed.


Section Convergence.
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
Variable ps : nat -> R.
Hypothesis Hps : forall j, (j <= d)%nat -> fel_g nR d s0 Ccal (rc_qof d Wq T ps) j = 0.

Local Notation Lc' := (Lc T bq RE2).
Local Notation gr := (grad nR d Ccal Wq T).
Local Notation X p := (sdotp d (svsub p ps) (svsub p ps)).
Local Notation dq p := (fun j => o11_q p j - o11_q ps j).

Definition o11_FM : R := sum_f_R0 (fun j => fel_pair d (Mi j) (Mi j)) d.
Definition o11_cm (D2 : R) : R :=
  exp (- sqrt (Lc' * D2)) * exp (- sqrt (Lc' * D2)) *
  rc_min (fel_w nR d s0 Ccal (o11_q ps)) nR * (rho * rho).
Definition o11_m (D2 : R) : R := o11_cm D2 / ((o11_FM + 1) * (T * T)).

Lemma o11_Hps' : forall j, (j <= d)%nat -> fel_g nR d s0 Ccal (o11_q ps) j = 0.
Proof. exact Hps. Qed.

Lemma o11_grad_zero_at (pz : nat -> R) :
  (forall j, (j <= d)%nat -> fel_g nR d s0 Ccal (o11_q pz) j = 0) -> forall k, gr pz k = 0.
Proof.
  intros Hz k. unfold grad, fdg_mv.
  rewrite (fdg_sum_f_R0_ext _ (fun _ => 0) d).
  - rewrite sum_cte. unfold Rdiv. ring.
  - intros l Hl. rewrite <- o11_g, Hz by exact Hl. ring.
Qed.

Lemma o11_dotp_zero (u w : nat -> R) : (forall k, u k = 0) -> sdotp d u w = 0.
Proof.
  intros Hu. unfold sdotp.
  rewrite (fdg_sum_f_R0_ext _ (fun _ => 0) d) by (intros k _; rewrite Hu; ring).
  rewrite sum_cte. ring.
Qed.

Lemma o11_sub_zero_l (u v w : nat -> R) : (forall k, v k = 0) -> sdotp d (svsub u v) w = sdotp d u w.
Proof. intros Hv. unfold sdotp, svsub. apply fdg_sum_f_R0_ext. intros k _. rewrite Hv. ring. Qed.

Lemma o11_sub_zero_r (u v w : nat -> R) : (forall k, v k = 0) -> sdotp d u (svsub w v) = sdotp d u w.
Proof. intros Hv. unfold sdotp, svsub. apply fdg_sum_f_R0_ext. intros k _. rewrite Hv. ring. Qed.

(* Fejer: un paso de gradiente no aleja del equilibrio, y el descuento es c1 <grad, p - ps>. *)
Lemma o11_fejer (p p' : nat -> R) (h : R) :
  (forall k, p' k = p k - h * gr p k) -> 0 <= h ->
  X p' <= X p - h * (2 - h * Lc') * sdotp d (gr p) (svsub p ps).
Proof.
  intros Hp' Hh.
  pose proof (o11_grad_zero_at ps o11_Hps') as Hg0.
  pose proof (satiated_cocoercive nR d Ccal Wq T HT bq RE2 hq hRE bq0 p ps HLc) as Hco.
  rewrite (o11_sub_zero_l _ _ (svsub p ps) Hg0) in Hco.
  rewrite (o11_sub_zero_l _ _ (svsub (gr p) (gr ps)) Hg0) in Hco.
  rewrite (o11_sub_zero_r _ _ (gr p) Hg0) in Hco.
  assert (Hinv : Lc' * (1 / Lc' * sdotp d (gr p) (gr p)) = sdotp d (gr p) (gr p)) by (field; lra).
  assert (Hg2 : sdotp d (gr p) (gr p) <= Lc' * sdotp d (gr p) (svsub p ps)).
  { apply Rge_le in Hco. apply (Rmult_le_compat_l Lc') in Hco; [lra | lra]. }
  assert (Hh2 : h * h * sdotp d (gr p) (gr p) <= h * h * (Lc' * sdotp d (gr p) (svsub p ps)))
    by (apply Rmult_le_compat_l; [nra | exact Hg2]).
  assert (Hexp : X p' = X p - 2 * h * sdotp d (gr p) (svsub p ps) + h * h * sdotp d (gr p) (gr p)).
  { unfold sdotp, svsub.
    rewrite (fdg_sum_f_R0_ext _ (fun k => ((p k - ps k) - h * gr p k) * ((p k - ps k) - h * gr p k)) d)
      by (intros k _; rewrite Hp'; ring).
    apply (o11_expand_m d (fun k => p k - ps k) (gr p) h). }
  rewrite Hexp. nra.
Qed.

(* Observacion 11(b): b es globalmente Lipschitz en R^d, constante |c| T Lc. *)
Lemma o11_grad_lipschitz (x y : nat -> R) :
  sdotp d (svsub (gr x) (gr y)) (svsub (gr x) (gr y)) <= Lc' * Lc' * sdotp d (svsub x y) (svsub x y).
Proof.
  pose proof (satiated_cocoercive nR d Ccal Wq T HT bq RE2 hq hRE bq0 x y HLc) as Hco.
  set (G := sdotp d (svsub (gr x) (gr y)) (svsub (gr x) (gr y))) in *.
  set (P := sdotp d (svsub (gr x) (gr y)) (svsub x y)) in *.
  set (N := sdotp d (svsub x y) (svsub x y)).
  assert (Hcs : P * P <= G * N) by exact (rc_cs d (svsub (gr x) (gr y)) (svsub x y)).
  assert (HG : 0 <= G) by exact (rc_pr_nonneg d (svsub (gr x) (gr y))).
  assert (HN : 0 <= N) by exact (rc_pr_nonneg d (svsub x y)).
  assert (Hinv : Lc' * (1 / Lc' * G) = G) by (field; lra).
  assert (HGP : G <= Lc' * P) by (apply Rge_le in Hco; apply (Rmult_le_compat_l Lc') in Hco; lra).
  assert (HP : 0 <= P) by nra.
  assert (HG2 : G * G <= Lc' * Lc' * (G * N)).
  { apply Rle_trans with ((Lc' * P) * (Lc' * P)); [apply Rmult_le_compat; assumption |].
    replace (Lc' * P * (Lc' * P)) with (Lc' * Lc' * (P * P)) by ring.
    apply Rmult_le_compat_l; [nra | exact Hcs]. }
  destruct (Req_dec G 0) as [H0 | H0]; [rewrite H0; nra |].
  assert (HGp : 0 < G) by lra.
  apply (Rmult_le_reg_l G); [exact HGp |]. nra.
Qed.

Lemma observacion11_b_lipschitz (c : R) (x y : nat -> R) :
  sdotp d (fun k => behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T x k
                   - behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T y k)
         (fun k => behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T x k
                   - behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T y k)
  <= (c * T * Lc') * (c * T * Lc') * sdotp d (svsub x y) (svsub x y).
Proof.
  assert (E : sdotp d (fun k => behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T x k
                   - behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T y k)
         (fun k => behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T x k
                   - behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T y k)
              = (c * T) * (c * T) * sdotp d (svsub (gr x) (gr y)) (svsub (gr x) (gr y))).
  { unfold sdotp. rewrite <- fdg_sum_f_R0_scal. apply fdg_sum_f_R0_ext. intros k _.
    rewrite !o11_behavior_is_gradient. unfold svsub. ring. }
  rewrite E. pose proof (o11_grad_lipschitz x y) as H.
  replace ((c * T * Lc') * (c * T * Lc') * sdotp d (svsub x y) (svsub x y))
    with ((c * T) * (c * T) * (Lc' * Lc' * sdotp d (svsub x y) (svsub x y))) by ring.
  apply Rmult_le_compat_l; [nra | exact H].
Qed.

(* W_q invertible (inversa a izquierda Mi): |p - ps|^2 <= (|Mi|_F^2 + 1) T^2 |q - qs|^2. *)
Lemma o11_lower (p : nat -> R) :
  X p <= (o11_FM + 1) * (T * T) * fel_pair d (dq p) (dq p).
Proof.
  assert (Hx : X p = fel_pair d (rc_Kv d Mi (rc_Kv d Wq (svsub p ps))) (rc_Kv d Mi (rc_Kv d Wq (svsub p ps)))).
  { unfold sdotp, fel_pair. apply fdg_sum_f_R0_ext. intros j Hj. unfold rc_Kv.
    rewrite (HMi (svsub p ps) j Hj). reflexivity. }
  pose proof (rc_frobenius d Mi (rc_Kv d Wq (svsub p ps))) as Hf.
  assert (Hq : fel_pair d (rc_Kv d Wq (svsub p ps)) (rc_Kv d Wq (svsub p ps)) = T * T * fel_pair d (dq p) (dq p)).
  { unfold fel_pair. rewrite <- fdg_sum_f_R0_scal. apply fdg_sum_f_R0_ext. intros j _.
    rewrite o11_q_sub. unfold rc_Kv, fdg_mv, svsub. field. lra. }
  assert (HFM : 0 <= o11_FM) by (unfold o11_FM; apply rc_sum_nonneg; intros; apply rc_pr_nonneg).
  pose proof (rc_pr_nonneg d (dq p)) as HP.
  assert (HTP : 0 <= T * T * fel_pair d (dq p) (dq p)) by (apply Rmult_le_pos; nra).
  rewrite Hq in Hf. fold o11_FM in Hf. rewrite Hx. nra.
Qed.

(* En la bola |p - ps|^2 <= D2, |<q - qs, C_i>| <= sqrt (Lc D2): Cauchy-Schwarz y |W_q v|^2 <= bq |v|^2. *)
Lemma o11_ball (p : nat -> R) (D2 : R) :
  X p <= D2 -> forall i, (i <= nR)%nat -> Rabs (fel_dot d Ccal (dq p) i) <= sqrt (Lc' * D2).
Proof.
  intros HD i Hi. rewrite rc_dot_is_pair.
  pose proof (rc_cs d (dq p) (Ccal i)) as Hcs.
  assert (HC : fel_pair d (Ccal i) (Ccal i) <= RE2) by exact (hRE i).
  assert (HRE0 : 0 <= RE2) by (pose proof (rc_pr_nonneg d (Ccal i)); lra).
  pose proof (rc_pr_nonneg d (dq p)) as HP.
  assert (Hq : fel_pair d (dq p) (dq p) * (T * T) <= bq * D2).
  { pose proof (hq (svsub p ps)) as H.
    assert (E : fel_pair d (dq p) (dq p) * (T * T)
                = dotv d (fdg_mv d Wq (svsub p ps)) (fdg_mv d Wq (svsub p ps))).
    { unfold fel_pair, dotv. rewrite Rmult_comm, <- fdg_sum_f_R0_scal.
      apply fdg_sum_f_R0_ext. intros j _. rewrite o11_q_sub. unfold svsub. field. lra. }
    assert (HD' : dotv d (svsub p ps) (svsub p ps) <= D2) by exact HD.
    rewrite E. apply Rle_trans with (bq * dotv d (svsub p ps) (svsub p ps)); [exact H |].
    apply Rmult_le_compat_l; assumption. }
  assert (H1 : fel_pair d (dq p) (Ccal i) * fel_pair d (dq p) (Ccal i) <= fel_pair d (dq p) (dq p) * RE2).
  { apply Rle_trans with (fel_pair d (dq p) (dq p) * fel_pair d (Ccal i) (Ccal i)); [exact Hcs |].
    apply Rmult_le_compat_l; assumption. }
  assert (H2 : fel_pair d (dq p) (dq p) * RE2 <= Lc' * D2).
  { unfold Lc. assert (TT : 0 < T * T) by nra.
    apply (Rmult_le_reg_r (T * T)); [exact TT |].
    replace (bq * RE2 / (T * T) * D2 * (T * T)) with (bq * D2 * RE2) by (field; lra).
    replace (fel_pair d (dq p) (dq p) * RE2 * (T * T)) with (fel_pair d (dq p) (dq p) * (T * T) * RE2) by ring.
    apply Rmult_le_compat_r; [exact HRE0 | exact Hq]. }
  rewrite <- sqrt_Rsqr_abs. apply sqrt_le_1_alt. unfold Rsqr. lra.
Qed.

Lemma o11_cm_pos (D2 : R) : 0 < o11_cm D2.
Proof.
  unfold o11_cm.
  assert (Hmin : 0 < rc_min (fel_w nR d s0 Ccal (o11_q ps)) nR) by (apply rc_min_pos; intros; apply fel_w_pos).
  pose proof (exp_pos (- sqrt (Lc' * D2))) as He.
  assert (Hr2 : 0 < rho * rho) by nra.
  repeat apply Rmult_lt_0_compat; assumption.
Qed.

Lemma o11_m_pos (D2 : R) : 0 < o11_m D2.
Proof.
  unfold o11_m. apply Rdiv_lt_0_compat; [apply o11_cm_pos |].
  assert (HFM : 0 <= o11_FM) by (unfold o11_FM; apply rc_sum_nonneg; intros; apply rc_pr_nonneg).
  apply Rmult_lt_0_compat; nra.
Qed.

(* Monotonia fuerte en la bola, EN EL ESTADO p: la de rc_strong_mono en la consulta, bajada por Mi. *)
Lemma o11_strong (p : nat -> R) (D2 : R) :
  X p <= D2 -> o11_m D2 * X p <= sdotp d (gr p) (svsub p ps).
Proof.
  intros HD.
  pose proof (rc_strong_mono nR d s0 Ccal (o11_q ps) (o11_q p) (sqrt (Lc' * D2)) rho
                o11_Hps' (sqrt_pos _) (Rlt_le _ _ Hrho) Hadm (o11_ball p D2 HD)) as Hs.
  assert (Hs' : o11_cm D2 * fel_pair d (dq p) (dq p)
                <= fel_pair d (dq p) (fel_g nR d s0 Ccal (o11_q p))) by exact Hs.
  rewrite o11_grad_pair.
  pose proof (o11_lower p) as Hl.
  pose proof (o11_cm_pos D2) as Hcm.
  assert (HFM : 0 <= o11_FM) by (unfold o11_FM; apply rc_sum_nonneg; intros; apply rc_pr_nonneg).
  assert (HK : 0 < (o11_FM + 1) * (T * T)) by (apply Rmult_lt_0_compat; nra).
  apply Rle_trans with (o11_cm D2 * fel_pair d (dq p) (dq p)); [| exact Hs'].
  unfold o11_m, Rdiv.
  replace (o11_cm D2 * / ((o11_FM + 1) * (T * T)) * X p)
    with (o11_cm D2 * (X p * / ((o11_FM + 1) * (T * T)))) by ring.
  apply Rmult_le_compat_l; [lra |].
  apply (Rmult_le_reg_r ((o11_FM + 1) * (T * T))); [exact HK |].
  rewrite Rmult_assoc, Rinv_l, Rmult_1_r by lra.
  replace (fel_pair d (dq p) (dq p) * ((o11_FM + 1) * (T * T)))
    with ((o11_FM + 1) * (T * T) * fel_pair d (dq p) (dq p)) by ring.
  exact Hl.
Qed.

Lemma o11_contract (h D2 : R) (p p' : nat -> R) :
  0 < h -> h * Lc' < 2 -> (forall k, p' k = p k - h * gr p k) -> X p <= D2 ->
  X p' <= (1 - h * (2 - h * Lc') * o11_m D2) * X p.
Proof.
  intros Hh HhL Hp' HD.
  pose proof (o11_fejer p p' h Hp' (Rlt_le _ _ Hh)) as Hf.
  pose proof (o11_strong p D2 HD) as Hs.
  assert (Hc1 : 0 <= h * (2 - h * Lc')) by (apply Rmult_le_pos; lra).
  assert (Hcs : h * (2 - h * Lc') * (o11_m D2 * X p) <= h * (2 - h * Lc') * sdotp d (gr p) (svsub p ps))
    by (apply Rmult_le_compat_l; assumption).
  nra.
Qed.

(* La orbita de la Definicion 1 tal cual, con V_i = c W_q^T C_i. *)
Fixpoint o11_orbit (eta c : R) (p0 : nat -> R) (t : nat) : nat -> R :=
  match t with
  | O => p0
  | S t' => fun k => o11_orbit eta c p0 t' k
            + eta * behaviorvec nR d Ccal (fun i l => c * fdg_mv d (WqT Wq) (Ccal i) l) Wq T
                      (o11_orbit eta c p0 t') k
  end.

Lemma o11_pow_le1 (r : R) (t : nat) : 0 <= r <= 1 -> r ^ t <= 1.
Proof.
  intros Hr. induction t as [| t IH]; simpl; [lra |].
  pose proof (pow_le r t (proj1 Hr)). nra.
Qed.

Theorem observacion11_converges (eta c : R) (p0 : nat -> R) :
  c < 0 -> 0 < eta -> eta * (- c) * T * Lc' < 2 ->
  exists r A, 0 <= r < 1 /\ 0 <= A /\
    forall t, X (o11_orbit eta c p0 t) <= A * r ^ t
              /\ X (o11_orbit eta c p0 (S t)) <= X (o11_orbit eta c p0 t).
Proof.
  intros Hc Heta HhL.
  assert (Hh : 0 < eta * (- c) * T) by (apply Rmult_lt_0_compat; [apply Rmult_lt_0_compat |]; lra).
  pose proof (o11_m_pos (X p0)) as Hm.
  assert (Hc1 : 0 < eta * (- c) * T * (2 - eta * (- c) * T * Lc')) by (apply Rmult_lt_0_compat; lra).
  pose proof (Rmult_lt_0_compat _ _ Hc1 Hm) as Hc1m.
  assert (HD0 : 0 <= X p0) by exact (rc_pr_nonneg d (svsub p0 ps)).
  assert (Hrr : 0 <= Rmax (1 - eta * (- c) * T * (2 - eta * (- c) * T * Lc') * o11_m (X p0)) 0 < 1).
  { split; [apply Rmax_r | apply Rmax_lub_lt; lra]. }
  assert (Hstep : forall t, (forall k, o11_orbit eta c p0 (S t) k
                    = o11_orbit eta c p0 t k - eta * (- c) * T * gr (o11_orbit eta c p0 t) k)).
  { intros t k. simpl. rewrite o11_behavior_is_gradient. ring. }
  assert (Hall : forall t, X (o11_orbit eta c p0 t)
                   <= X p0 * Rmax (1 - eta * (- c) * T * (2 - eta * (- c) * T * Lc') * o11_m (X p0)) 0 ^ t
                   /\ X (o11_orbit eta c p0 (S t)) <= X (o11_orbit eta c p0 t)).
  { induction t as [| t IH].
    - assert (Hb : X (o11_orbit eta c p0 0) <= X p0 * Rmax (1 - eta * (- c) * T * (2 - eta * (- c) * T * Lc') * o11_m (X p0)) 0 ^ 0)
        by (simpl; lra).
      split; [exact Hb |].
      pose proof (o11_contract _ (X p0) _ _ Hh HhL (Hstep 0%nat) (Rle_refl _)) as Hk.
      assert (H0 : 0 <= X p0) by exact (rc_pr_nonneg d (svsub p0 ps)). simpl in Hk |- *. nra.
    - destruct IH as [IH _].
      set (rr := Rmax (1 - eta * (- c) * T * (2 - eta * (- c) * T * Lc') * o11_m (X p0)) 0) in *.
      assert (Hpw : rr ^ t <= 1) by (apply o11_pow_le1; lra).
      assert (HtD : X (o11_orbit eta c p0 t) <= X p0) by nra.
      pose proof (o11_contract _ (X p0) _ _ Hh HhL (Hstep t) HtD) as Hk.
      assert (Hxt : 0 <= X (o11_orbit eta c p0 t)) by exact (rc_pr_nonneg d (svsub (o11_orbit eta c p0 t) ps)).
      assert (Hr0 : (1 - eta * (- c) * T * (2 - eta * (- c) * T * Lc') * o11_m (X p0)) <= rr) by apply Rmax_l.
      assert (Hnext : X (o11_orbit eta c p0 (S t)) <= X p0 * rr ^ S t).
      { simpl pow.
        apply Rle_trans with (rr * X (o11_orbit eta c p0 t)); [| nra].
        apply Rle_trans with ((1 - eta * (- c) * T * (2 - eta * (- c) * T * Lc') * o11_m (X p0)) * X (o11_orbit eta c p0 t));
          [exact Hk | apply Rmult_le_compat_r; assumption]. }
      split; [exact Hnext |].
      assert (HSD : X (o11_orbit eta c p0 (S t)) <= X p0).
      { pose proof (pow_le rr (S t) (proj1 Hrr)). pose proof (o11_pow_le1 rr (S t) (conj (proj1 Hrr) (Rlt_le _ _ (proj2 Hrr)))). nra. }
      pose proof (o11_contract _ (X p0) _ _ Hh HhL (Hstep (S t)) HSD) as Hk2.
      assert (Hxs : 0 <= X (o11_orbit eta c p0 (S t))) by exact (rc_pr_nonneg d (svsub (o11_orbit eta c p0 (S t)) ps)).
      apply Rle_trans with ((1 - eta * (- c) * T * (2 - eta * (- c) * T * Lc') * o11_m (X p0)) * X (o11_orbit eta c p0 (S t)));
        [exact Hk2 |].
      assert (Hr1 : 1 - eta * (- c) * T * (2 - eta * (- c) * T * Lc') * o11_m (X p0) <= 1) by lra.
      pose proof (Rmult_le_compat_r _ _ _ Hxs Hr1). lra. }
  exists (Rmax (1 - eta * (- c) * T * (2 - eta * (- c) * T * Lc') * o11_m (X p0)) 0), (X p0).
  split; [exact Hrr |]. split; [exact HD0 |]. exact Hall.
Qed.

(* Unicidad: todo cero del campo es ps, por la misma monotonia fuerte (sin existencia aparte). *)
Theorem observacion11_unique (pz : nat -> R) :
  (forall j, (j <= d)%nat -> fel_g nR d s0 Ccal (rc_qof d Wq T pz) j = 0) ->
  forall k, (k <= d)%nat -> pz k = ps k.
Proof.
  intros Hz k Hk.
  pose proof (o11_grad_zero_at pz Hz) as Hg.
  pose proof (o11_strong pz (X pz) (Rle_refl _)) as Hs.
  rewrite (o11_dotp_zero _ _ Hg) in Hs.
  pose proof (o11_m_pos (X pz)) as Hm.
  assert (H0 : 0 <= X pz) by exact (rc_pr_nonneg d (svsub pz ps)).
  assert (HX : X pz <= 0) by nra.
  assert (Hterm : (pz k - ps k) * (pz k - ps k) <= X pz).
  { unfold sdotp, svsub. apply (rc_sum_ge_term (fun i => (pz i - ps i) * (pz i - ps i)) d k); [intros j _; apply Rle_0_sqr | exact Hk]. }
  nra.
Qed.

End Convergence.
End Observacion11.

(* NO VACUIDAD: regiones +1 y -1 (d = 0, nR = 1), W_q = 1 (inversa Mi = 1), T = 1, c = -1,
   eta = 1/2, bola de radio 1: todas las hipotesis valen a la vez y toda orbita de la
   Definicion 1 converge al equilibrio p = 0 a tasa geometrica. *)
Lemma o11_pm_query_zero : rc_qof 0 (fun _ _ => 1) 1 (fun _ => 0) 0%nat = 0.
Proof. unfold rc_qof. simpl. field. Qed.

Lemma o11_pm_witness (p0 : nat -> R) :
  exists r A, 0 <= r < 1 /\ 0 <= A /\
    forall t,
      sdotp 0 (svsub (o11_orbit 1 0 mej_pm (fun _ _ => 1) 1 (/ 2) (-1) p0 t) (fun _ => 0))
             (svsub (o11_orbit 1 0 mej_pm (fun _ _ => 1) 1 (/ 2) (-1) p0 t) (fun _ => 0))
      <= A * r ^ t /\
      sdotp 0 (svsub (o11_orbit 1 0 mej_pm (fun _ _ => 1) 1 (/ 2) (-1) p0 (S t)) (fun _ => 0))
             (svsub (o11_orbit 1 0 mej_pm (fun _ _ => 1) 1 (/ 2) (-1) p0 (S t)) (fun _ => 0))
      <= sdotp 0 (svsub (o11_orbit 1 0 mej_pm (fun _ _ => 1) 1 (/ 2) (-1) p0 t) (fun _ => 0))
                (svsub (o11_orbit 1 0 mej_pm (fun _ _ => 1) 1 (/ 2) (-1) p0 t) (fun _ => 0)).
Proof.
  assert (HL : Lc 1 1 1 = 1) by (unfold Lc; field).
  apply (observacion11_converges 1 0 mej_pm (fun _ _ => 1) 1 ltac:(lra) 1 1) with (Mi := fun _ _ => 1) (rho := 1).
  - intro v. unfold dotv, fdg_mv. simpl. nra.
  - intro j. unfold dotv, mej_pm. simpl. destruct j; lra.
  - lra.
  - rewrite HL. lra.
  - intros x j Hj. replace j with 0%nat by lia. simpl. ring.
  - exact (Rlt_0_1).
  - exact rc_pm_admissible.
  - intros j Hj. replace j with 0%nat by lia.
    unfold fel_g, fel_w, mej_w, mej_logit, mej_Z, mej_pm. simpl. rewrite o11_pm_query_zero.
    replace (0 + 0 * 1) with 0 by ring. replace (0 + 0 * -1) with 0 by ring. rewrite exp_0. field.
  - lra.
  - lra.
  - rewrite HL. lra.
Qed.
