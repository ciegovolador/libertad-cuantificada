(* ==================================================================== *)
(* Proposicion24Closed.v                                                *)
(*                                                                      *)
(* PROPOSICION 24(i) SIN SUPONER EL EQUILIBRIO. proposicion24_i_recursion *)
(* (FreeEnergyRecursionConverges.v) tomaba como premisa un p* con       *)
(* <C>_w(W_q p*/T) = 0; la existencia estaba demostrada aparte          *)
(* (o11x_fixed_point_exists, Observacion11FixedPointExists.v) y las dos *)
(* se componian solo en prosa. Aca se componen en un teorema.           *)
(*                                                                      *)
(* Leido desde las Definiciones 1-2: la existencia es la de un cero del *)
(* gradiente de phi(p) = ln Z(W_q p/T), grad phi = W_q^T <C>_w / T, y no *)
(* depende del canal de valor. Para pasar de grad phi = 0 a <C>_w = 0   *)
(* hace falta que W_q^T sea inyectiva: es la otra mitad de "W_q         *)
(* invertible" del enunciado (la inversa a izquierda Mi es la primera). *)
(*                                                                      *)
(*  p24_trunc_g: las claves de indice > n no entran en la conducta.     *)
(*  p24_grad_is_WqT_g: grad phi = W_q^T <C>_w / T.                      *)
(*  proposicion24_i_closed: existe p* con <C>_w = 0, y toda orbita de   *)
(*    la Definicion 1 converge a el a tasa geometrica.                  *)
(*  proposicion24_i_closed_witness: no vacuidad, regiones +1 y -1.      *)
(*                                                                      *)
(* Las cotas que la existencia pide (|W_q v|^2 <= bq |v|^2, claves      *)
(* acotadas, Lc > 0) se DERIVAN: bq por Frobenius (rc_frobenius), las   *)
(* claves por la cota R2 del enunciado. Ninguna hipotesis nueva salvo   *)
(* la inyectividad de W_q^T.                                            *)
(*                                                                      *)
(* 4 Qed, 0 Admitted, 0 Axiom propios. Print Assumptions               *)
(* proposicion24_i_closed: los axiomas de Coq.Reals mas                  *)
(* Classical_Prop.classic y functional_extensionality_dep.              *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import FunctionalExtensionality.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.SatiatedDescentLemma.
Require Import Libertad.SatiatedMonotoneGradientDischarge.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.
Require Import Libertad.FreeEnergyRecursionConverges.
Require Import Libertad.Observacion11GeometricConvergence.
Require Import Libertad.Observacion11FixedPointExists.
Open Scope R_scope.

Definition p24_trunc (n : nat) (e : nat -> nat -> R) (i j : nat) : R :=
  if Nat.leb i n then e i j else 0.

Lemma p24_trunc_g (n d : nat) (e : nat -> nat -> R) (q : nat -> R) (j : nat) :
  fel_g n d (fun _ => 0) (p24_trunc n e) q j = fel_g n d (fun _ => 0) e q j.
Proof.
  assert (HZ : mej_Z n (mej_logit d (fun _ => 0) (p24_trunc n e) q)
             = mej_Z n (mej_logit d (fun _ => 0) e q)).
  { unfold mej_Z. apply fdg_sum_f_R0_ext. intros i Hi. unfold mej_logit, p24_trunc.
    replace (Nat.leb i n) with true by (symmetry; apply Nat.leb_le; exact Hi). reflexivity. }
  unfold fel_g, fel_w, mej_w. apply fdg_sum_f_R0_ext. intros i Hi.
  rewrite HZ. unfold mej_logit at 1, p24_trunc.
  replace (Nat.leb i n) with true by (symmetry; apply Nat.leb_le; exact Hi). reflexivity.
Qed.

Lemma p24_grad_is_WqT_g (n d : nat) (E Wq : nat -> nat -> R) (T : R) (p : nat -> R) (k : nat) :
  grad n d E Wq T p k
  = sum_f_R0 (fun l => Wq l k * fel_g n d (fun _ => 0) E (rc_qof d Wq T p) l) d / T.
Proof.
  unfold grad, fdg_mv, WqT. f_equal. apply fdg_sum_f_R0_ext. intros l _.
  rewrite <- o11_g. reflexivity.
Qed.

(* PROPOSICION 24(i), CERRADA: el equilibrio ya no es premisa. *)
Theorem proposicion24_i_closed (n d : nat) (e Wq Wv Mi : nat -> nat -> R)
    (T eta kappa Wn2 R2 rho : R) (p0 : nat -> R) :
  0 < T -> 0 < eta -> 0 <= Wn2 ->
  (forall x j, (j <= d)%nat -> sum_f_R0 (fun l => Mi j l * sum_f_R0 (fun k => Wq l k * x k) d) d = x j) ->
  (forall v, (forall k, (k <= d)%nat -> sum_f_R0 (fun l => Wq l k * v l) d = 0) ->
             forall k, (k <= d)%nat -> v k = 0) ->
  (forall v, fel_quad d (rc_mat d Wq Wv) v <= - kappa * fel_pair d v v) ->
  (forall v, fel_pair d (rc_Kv d (rc_mat d Wq Wv) v) (rc_Kv d (rc_mat d Wq Wv) v) <= Wn2 * fel_pair d v v) ->
  (forall i, (i <= n)%nat -> fel_pair d (e i) (e i) <= R2) ->
  (eta / T) * (eta / T) * Wn2 * R2 * R2 <= / 4 ->
  2 * (eta / T) * Wn2 * R2 < kappa ->
  0 < rho -> rc_adm n d e rho ->
  exists ps,
    (forall j, (j <= d)%nat -> fel_g n d (fun _ => 0) e (rc_qof d Wq T ps) j = 0) /\
    exists r A, 0 <= r < 1 /\ 0 <= A /\
      forall t, fel_pair d (fun j => rc_porb n d (fun _ => 0) e Wq Wv T eta p0 t j - ps j)
                           (fun j => rc_porb n d (fun _ => 0) e Wq Wv T eta p0 t j - ps j) <= A * r ^ t.
Proof.
  intros HT Heta HW0 HMi HWqT HK HW HR Hhalf Hgap Hrho Hadm.
  set (E := p24_trunc n e).
  assert (HR0 : 0 <= R2) by (pose proof (rc_pr_nonneg d (e 0%nat)); pose proof (HR 0%nat ltac:(lia)); lra).
  set (bq := sum_f_R0 (fun j => fel_pair d (Wq j) (Wq j)) d + 1).
  assert (Hfr0 : 0 <= sum_f_R0 (fun j => fel_pair d (Wq j) (Wq j)) d).
  { apply cond_pos_sum. intro j. apply rc_pr_nonneg. }
  assert (Hq : forall v, dotv d (fdg_mv d Wq v) (fdg_mv d Wq v) <= bq * dotv d v v).
  { intro v. pose proof (rc_frobenius d Wq v) as Hf. pose proof (rc_pr_nonneg d v).
    change (dotv d (fdg_mv d Wq v) (fdg_mv d Wq v)) with (fel_pair d (rc_Kv d Wq v) (rc_Kv d Wq v)).
    change (dotv d v v) with (fel_pair d v v). unfold bq. nra. }
  assert (HRE : forall j, dotv d (E j) (E j) <= R2 + 1).
  { intro j. unfold E, p24_trunc. destruct (Nat.leb j n) eqn:Hj.
    - apply Nat.leb_le in Hj. pose proof (HR j Hj) as Hj'. cbv beta iota.
      change (dotv d (fun k => e j k) (fun k => e j k)) with (fel_pair d (e j) (e j)). lra.
    - cbv beta iota. unfold dotv. rewrite (fdg_sum_f_R0_ext _ (fun _ => 0)) by (intros; ring). rewrite sum_cte. lra. }
  assert (HLc : 0 < Lc T bq (R2 + 1)).
  { unfold Lc, bq. apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat; lra | apply Rmult_lt_0_compat; lra]. }
  assert (HadmE : rc_adm n d E rho).
  { intros x Hx. destruct (Hadm x Hx) as [lam [H1 [H2 H3]]]. exists lam. split; [exact H1 | split; [exact H2 |]].
    intros j Hj. rewrite (H3 j Hj). apply fdg_sum_f_R0_ext. intros i Hi. unfold E, p24_trunc.
    replace (Nat.leb i n) with true by (symmetry; apply Nat.leb_le; exact Hi). reflexivity. }
  destruct (o11x_fixed_point_exists n d E Wq T HT bq (R2 + 1) Hq HRE ltac:(unfold bq; lra) HLc Mi HMi rho Hrho HadmE
              (/ Lc T bq (R2 + 1)) ltac:(apply Rinv_0_lt_compat; exact HLc)
              ltac:(rewrite Rinv_l by lra; lra)) as [ps Hgr].
  assert (Hg : forall j, (j <= d)%nat -> fel_g n d (fun _ => 0) e (rc_qof d Wq T ps) j = 0).
  { apply HWqT. intros k Hk. pose proof (Hgr k Hk) as H. rewrite p24_grad_is_WqT_g in H.
    unfold E in H.
    rewrite (fdg_sum_f_R0_ext _ (fun l => Wq l k * fel_g n d (fun _ => 0) e (rc_qof d Wq T ps) l)) in H
      by (intros l _; rewrite p24_trunc_g; reflexivity).
    unfold Rdiv in H. apply Rmult_integral in H. destruct H as [H | H]; [exact H |].
    exfalso. exact (Rinv_neq_0_compat T ltac:(lra) H). }
  exists ps. split; [exact Hg |].
  exact (proposicion24_i_recursion n d (fun _ => 0) e Wq Wv Mi T eta kappa Wn2 R2 rho p0 ps
           HT Heta HW0 HMi HK HW HR Hhalf Hgap Hrho Hadm Hg).
Qed.

(* NO VACUIDAD: regiones +1 y -1 (d = 0, n = 1), W_q = 1, W_v = -1 (lazo -1, kappa = 1),
   T = 1, paso 1/4, bola de radio 1: todas las hipotesis valen a la vez, y el teorema
   entrega el equilibrio que nadie le dio. *)
Lemma proposicion24_i_closed_witness (p0 : nat -> R) :
  exists ps,
    (forall j, (j <= 0)%nat -> fel_g 1 0 (fun _ => 0) mej_pm (rc_qof 0 (fun _ _ => 1) 1 ps) j = 0) /\
    exists r A, 0 <= r < 1 /\ 0 <= A /\
      forall t, fel_pair 0 (fun j => rc_porb 1 0 (fun _ => 0) mej_pm (fun _ _ => 1) (fun _ _ => -1) 1 (/ 4) p0 t j - ps j)
                           (fun j => rc_porb 1 0 (fun _ => 0) mej_pm (fun _ _ => 1) (fun _ _ => -1) 1 (/ 4) p0 t j - ps j)
                <= A * r ^ t.
Proof.
  apply (proposicion24_i_closed 1 0 mej_pm (fun _ _ => 1) (fun _ _ => -1) (fun _ _ => 1) 1 (/ 4) 1 1 1 1 p0).
  - lra.
  - lra.
  - lra.
  - intros x j Hj. replace j with 0%nat by lia. simpl. ring.
  - intros v Hv k Hk. replace k with 0%nat by lia. pose proof (Hv 0%nat ltac:(lia)) as H. simpl in H. lra.
  - intro v. unfold fel_quad, fel_pair, rc_mat. simpl. nra.
  - intro v. unfold rc_Kv, rc_mat, fel_pair. simpl. nra.
  - intros i Hi. unfold fel_pair, mej_pm. simpl. destruct i; lra.
  - lra.
  - lra.
  - lra.
  - exact rc_pm_admissible.
Qed.

