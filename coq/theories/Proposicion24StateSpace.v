(* ==================================================================== *)
(* Proposicion24StateSpace.v                                            *)
(*                                                                      *)
(* PROPOSICION 24(ii) EN EL ESTADO. proposicion24_ii_no_approach         *)
(* (FreeEnergyExpansiveNoApproach.v) probaba "ninguna orbita se acerca"  *)
(* para la orbita de la CONSULTA q = W_q p / T; el enunciado es para el  *)
(* estado p (encontrado por una lectura de arbitro, 2026-10-30). Aca el  *)
(* puente:                                                              *)
(*                                                                      *)
(*  p24s_query_diff: la diferencia de consultas es W_q (p - p') / T.    *)
(*  proposicion24_ii_state: con el lazo W_q W_v semidefinido positivo,  *)
(*    W_q con inversa a izquierda, regiones admisibles y un ps con       *)
(*    <C>_w = 0, toda orbita del estado que arranca fuera de ps queda a *)
(*    distancia de ps acotada por debajo, para todo paso eta >= 0.      *)
(*    Ida: p0 - ps = Mi (T (q0 - qs)) por la inversa, asi que q0 != qs. *)
(*    Vuelta: |q_t - qs|^2 <= (sum |W_q j|^2 / T^2) |p_t - ps|^2 por     *)
(*    Frobenius, y rc_query_orbit dice que q_t es la orbita de la        *)
(*    consulta.                                                         *)
(*  proposicion24_ii_state_witness: no vacuidad con el ejemplo de una   *)
(*    dimension (claves +1/-1, W_q = W_v = 1).                         *)
(*                                                                      *)
(* 5 Qed, 0 Admitted, 0 Axiom propios. Print Assumptions               *)
(* proposicion24_ii_state: los axiomas de Coq.Reals mas                 *)
(* Classical_Prop.classic y functional_extensionality_dep.              *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import FunctionalExtensionality.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.
Require Import Libertad.FreeEnergyRecursionConverges.
Require Import Libertad.FreeEnergyExpansiveNoApproach.
Open Scope R_scope.

Section StateSpace.
Variables (n d : nat) (s : nat -> R) (e : nat -> nat -> R).
Local Notation pr := (fel_pair d).
Local Notation g := (fel_g n d s e).

Lemma p24s_pr_ext (u v : nat -> R) :
  (forall j, (j <= d)%nat -> u j = v j) -> pr u u = pr v v.
Proof. intro H. unfold fel_pair. apply mej_sum_ext. intros j Hj. rewrite H by exact Hj. reflexivity. Qed.

(* the query difference is W_q (p - p') / T *)
Lemma p24s_query_diff (Wq : nat -> nat -> R) (T : R) (p p' : nat -> R) (j : nat) :
  0 < T ->
  rc_qof d Wq T p j - rc_qof d Wq T p' j = / T * rc_Kv d Wq (fun k => p k - p' k) j.
Proof.
  intro HT. unfold rc_qof, rc_Kv.
  rewrite (mej_sum_ext (fun k => Wq j k * (p k - p' k)) (fun k => Wq j k * p k + - (Wq j k * p' k)))
    by (intros; ring).
  rewrite mej_sum_add.
  rewrite (mej_sum_ext (fun k => - (Wq j k * p' k)) (fun k => -1 * (Wq j k * p' k))) by (intros; ring).
  rewrite mej_sum_scal. field. lra.
Qed.

Lemma p24s_pr_scal (c : R) (v : nat -> R) : pr (fun j => c * v j) (fun j => c * v j) = c * c * pr v v.
Proof.
  unfold fel_pair. rewrite <- mej_sum_scal. apply mej_sum_ext. intros; ring.
Qed.

(* PROPOSICION 24(ii) EN EL ESTADO: con el lazo semidefinido positivo, ninguna orbita del
   estado que arranque fuera de p* se le acerca. *)
Theorem proposicion24_ii_state (Wq Wv Mi : nat -> nat -> R) (T eta R2 rho : R) (p0 ps : nat -> R) :
  0 < T -> 0 <= eta ->
  (forall x j, (j <= d)%nat -> sum_f_R0 (fun l => Mi j l * sum_f_R0 (fun k => Wq l k * x k) d) d = x j) ->
  (forall v, 0 <= fel_quad d (rc_mat d Wq Wv) v) ->
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  0 < rho -> rc_adm n d e rho ->
  (forall j, (j <= d)%nat -> g (rc_qof d Wq T ps) j = 0) ->
  0 < pr (fun j => p0 j - ps j) (fun j => p0 j - ps j) ->
  exists m, 0 < m /\ forall t,
    m <= pr (fun j => rc_porb n d s e Wq Wv T eta p0 t j - ps j)
            (fun j => rc_porb n d s e Wq Wv T eta p0 t j - ps j).
Proof.
  intros HT Heta HMi HK HR Hrho Hadm Hps H0.
  set (Fq := sum_f_R0 (fun j => pr (Wq j) (Wq j)) d).
  set (Fm := sum_f_R0 (fun j => pr (Mi j) (Mi j)) d).
  assert (HFq : 0 <= Fq) by (apply cond_pos_sum; intro; apply rc_pr_nonneg).
  assert (HFm : 0 <= Fm) by (apply cond_pos_sum; intro; apply rc_pr_nonneg).
  set (qs := rc_qof d Wq T ps). set (q0 := rc_qof d Wq T p0).
  (* p0 - ps = Mi (T (q0 - qs)), so the query starts off q* too *)
  assert (Hback : forall j, (j <= d)%nat ->
            p0 j - ps j = rc_Kv d Mi (fun l => T * (q0 l - qs l)) j).
  { intros j Hj. unfold rc_Kv.
    rewrite <- (HMi (fun k => p0 k - ps k) j Hj).
    apply mej_sum_ext. intros l Hl. f_equal.
    unfold q0, qs. rewrite p24s_query_diff by exact HT. unfold rc_Kv. field. lra. }
  assert (Hq0 : 0 < pr (fun j => q0 j - qs j) (fun j => q0 j - qs j)).
  { assert (Hle : pr (fun j => p0 j - ps j) (fun j => p0 j - ps j)
                  <= Fm * (T * T) * pr (fun j => q0 j - qs j) (fun j => q0 j - qs j)).
    { rewrite (p24s_pr_ext _ (rc_Kv d Mi (fun l => T * (q0 l - qs l))) Hback).
      pose proof (rc_frobenius d Mi (fun l => T * (q0 l - qs l))) as Hf. fold Fm in Hf.
      rewrite (p24s_pr_scal T (fun l => q0 l - qs l)) in Hf. lra. }
    pose proof (rc_pr_nonneg d (fun j => q0 j - qs j)) as Hnn.
    destruct (Rle_lt_dec (pr (fun j => q0 j - qs j) (fun j => q0 j - qs j)) 0) as [Hz | Hp]; [| exact Hp].
    exfalso.
    assert (Hx : pr (fun j => q0 j - qs j) (fun j => q0 j - qs j) = 0) by lra.
    rewrite Hx, Rmult_0_r in Hle. lra. }
  destruct (proposicion24_ii_no_approach n d s e (rc_mat d Wq Wv) (eta / T) R2 rho q0 qs
              ltac:(apply Rmult_le_pos; [exact Heta | left; apply Rinv_0_lt_compat; exact HT])
              HK HR Hrho Hadm Hps Hq0) as [mq [Hmq Hall]].
  exists (mq * (T * T) / (Fq + 1)). split.
  { apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat; [exact Hmq | nra] | lra]. }
  intro t.
  set (P := rc_porb n d s e Wq Wv T eta p0 t).
  pose proof (Hall t) as Ht.
  rewrite (p24s_pr_ext (fun j => fel_orbit n d s e (rc_mat d Wq Wv) (eta / T) q0 t j - qs j)
             (fun j => / T * rc_Kv d Wq (fun k => P k - ps k) j)) in Ht.
  2:{ intros j Hj. unfold q0. rewrite <- (rc_query_orbit n d s e Wq Wv T eta p0 HT t j Hj).
      fold P. unfold qs. apply p24s_query_diff. exact HT. }
  rewrite (p24s_pr_scal (/ T) (rc_Kv d Wq (fun k => P k - ps k))) in Ht.
  pose proof (rc_frobenius d Wq (fun k => P k - ps k)) as Hf. fold Fq in Hf.
  pose proof (rc_pr_nonneg d (fun k => P k - ps k)) as Hpn.
  assert (HiT : / T * / T = / (T * T)) by (field; lra).
  rewrite HiT in Ht.
  assert (HT2 : 0 < T * T) by nra.
  assert (Hm : mq * (T * T) <= Fq * pr (fun k => P k - ps k) (fun k => P k - ps k)).
  { apply (Rmult_le_reg_r (/ (T * T))); [apply Rinv_0_lt_compat; exact HT2 |].
    replace (mq * (T * T) * / (T * T)) with mq by (field; lra).
    apply Rle_trans with (/ (T * T) * pr (rc_Kv d Wq (fun k => P k - ps k)) (rc_Kv d Wq (fun k => P k - ps k)));
      [exact Ht |].
    rewrite Rmult_comm. apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; exact HT2 | exact Hf]. }
  apply (Rmult_le_reg_r (Fq + 1)); [lra |].
  replace (mq * (T * T) / (Fq + 1) * (Fq + 1)) with (mq * (T * T)) by (field; lra).
  nra.
Qed.
End StateSpace.

(* NO VACUIDAD: el ejemplo de una dimension con c = +1 (valores iguales a las claves): claves +1 y -1,
   W_q = W_v = 1, T = 1, paso 1/4, arranque en p0 = 1/10. Todas las hipotesis valen a la vez. *)
Lemma proposicion24_ii_state_witness :
  exists m, 0 < m /\ forall t,
    m <= fel_pair 0 (fun j => rc_porb 1 0 (fun _ => 0) mej_pm (fun _ _ => 1) (fun _ _ => 1) 1 (/ 4) (fun _ => / 10) t j - 0)
                    (fun j => rc_porb 1 0 (fun _ => 0) mej_pm (fun _ _ => 1) (fun _ _ => 1) 1 (/ 4) (fun _ => / 10) t j - 0).
Proof.
  apply (proposicion24_ii_state 1 0 (fun _ => 0) mej_pm (fun _ _ => 1) (fun _ _ => 1) (fun _ _ => 1) 1 (/ 4) 1 1).
  - lra.
  - lra.
  - intros x j Hj. replace j with 0%nat by lia. simpl. ring.
  - intro v. unfold fel_quad, rc_mat. simpl. nra.
  - intros i Hi. unfold fel_pair, mej_pm. simpl. destruct i; lra.
  - lra.
  - exact rc_pm_admissible.
  - intros j Hj. replace j with 0%nat by lia.
    replace (rc_qof 0 (fun _ _ => 1) 1 (fun _ => 0)) with (fun _ : nat => 0).
    + exact fel_pm_witness.
    + apply FunctionalExtensionality.functional_extensionality. intro k. unfold rc_qof. simpl. field.
  - unfold fel_pair. simpl. lra.
Qed.

