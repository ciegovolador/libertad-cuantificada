(* ==================================================================== *)
(* ReducedSlowObjectiveIsConvex.v                                       *)
(*                                                                      *)
(* LA MITAD LENTA DE LA MISMA CONVEXIDAD. Logits a_i = s_i + <q,e_i>,   *)
(* con s una inclinacion propia de cada region que las reglas mueven    *)
(* (el acoplamiento de segundo momento s_i = <e_i, Theta e_i> es el     *)
(* caso minimo). En un equilibrio rapido (centroide cero) la energia    *)
(* libre del jugador es -L(s), con L(s) = ln Z(q*(s), s) = min_q ln Z.  *)
(*                                                                      *)
(* Se prueba, en d y numero de regiones generales:                      *)
(*  rso_joint_ascent / rso_joint_descent: ln Z es convexa CONJUNTAMENTE *)
(*    en (q, s), con la cota de descenso de un paso (e^x <= 1+x+2x^2).  *)
(*  rso_subgradient: L(s') >= L(s) + <s'-s, w*(s)> -- la atencion de   *)
(*    equilibrio es un subgradiente de L (la envolvente, sin derivar). *)
(*  rso_convex: L es CONVEXA en s. El objetivo reducido del jugador,   *)
(*    -L, es concavo: minimizar un concavo no tiene minimo interior.    *)
(*  rso_upper: L(s') <= L(s) + <s'-s, w*(s)> + 2B si cada inclinacion  *)
(*    se mueve a lo sumo 1/2 y su cuadrado a lo sumo B.                 *)
(*  rso_runaway: si todas las inclinaciones suben al menos c, L sube al *)
(*    menos c. rso_second_moment_runaway: Theta -> Theta + t I sube     *)
(*    cada s_i en t |e_i|^2; con |e_i|^2 >= r, L(t) >= L(0) + t r: el   *)
(*    objetivo del jugador baja sin cota y NINGUN Theta es minimo local *)
(*    sin penalizacion.                                                 *)
(*  rso_pm_witness: no vacuidad.                                        *)
(*                                                                      *)
(* CORRIGE una lectura: con inclinaciones NO normalizadas el jugador no *)
(* "aprende el prior menos sorprendido en KL" -- infla la funcion de    *)
(* particion. La lectura KL vale para priors normalizados.              *)
(*                                                                      *)
(* ALCANCE. Un jugador, regiones DADAS. El umbral de weight decay que   *)
(* da un minimo global unico (2 mu > R^4, por la cota del Hessiano) se  *)
(* comprueba numericamente (analysis/reduced_slow_objective_check.py);  *)
(* aca esta la cota de suavidad de la que sale una version mas gruesa.  *)
(*                                                                      *)
(* 12 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                          *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.
Open Scope R_scope.

Section Reduced.
Variables (n d : nat) (e : nat -> nat -> R).

Definition rso_lnZ (s q : nat -> R) : R := ln (mej_Z n (mej_logit d s e q)).
Definition rso_x (s q s' q' : nat -> R) (i : nat) : R :=
  (s' i - s i) + sum_f_R0 (fun j => (q' j - q j) * e i j) d.
Definition rso_eq (s q : nat -> R) : Prop := forall j, (j <= d)%nat -> fel_g n d s e q j = 0.
Definition rso_tilt (s s' q : nat -> R) : R :=
  sum_f_R0 (fun i => fel_w n d s e q i * (s' i - s i)) n.

Lemma rso_logit_shift (s q s' q' : nat -> R) i :
  mej_logit d s' e q' i = mej_logit d s e q i + rso_x s q s' q' i.
Proof.
  unfold mej_logit, rso_x.
  rewrite (mej_sum_ext (fun j => q' j * e i j) (fun j => q j * e i j + (q' j - q j) * e i j))
    by (intros; ring).
  rewrite mej_sum_add. ring.
Qed.

Lemma rso_Z_shift (s q s' q' : nat -> R) :
  mej_Z n (mej_logit d s' e q') =
  mej_Z n (mej_logit d s e q) * sum_f_R0 (fun i => fel_w n d s e q i * exp (rso_x s q s' q' i)) n.
Proof.
  pose proof (mej_Z_pos n (mej_logit d s e q)) as HZ.
  unfold mej_Z at 1.
  rewrite (mej_sum_ext _ (fun i => mej_Z n (mej_logit d s e q) *
                             (fel_w n d s e q i * exp (rso_x s q s' q' i)))).
  - apply mej_sum_scal.
  - intros i _. rewrite (rso_logit_shift s q s' q' i), exp_plus.
    unfold fel_w, mej_w. field. lra.
Qed.

Lemma rso_mean (s q s' q' : nat -> R) :
  sum_f_R0 (fun i => fel_w n d s e q i * rso_x s q s' q' i) n =
  rso_tilt s s' q + fel_pair d (fun j => q' j - q j) (fel_g n d s e q).
Proof.
  unfold rso_tilt, rso_x.
  rewrite (mej_sum_ext _ (fun i => fel_w n d s e q i * (s' i - s i) +
                               fel_w n d s e q i * fel_dot d e (fun j => q' j - q j) i))
    by (intros; unfold fel_dot; ring).
  rewrite mej_sum_add, fel_mean_dot. reflexivity.
Qed.

(* ln Z es convexa CONJUNTAMENTE en (q, s). *)
Theorem rso_joint_ascent (s q s' q' : nat -> R) :
  rso_lnZ s q + rso_tilt s s' q + fel_pair d (fun j => q' j - q j) (fel_g n d s e q)
  <= rso_lnZ s' q'.
Proof.
  set (x := rso_x s q s' q').
  set (m := rso_tilt s s' q + fel_pair d (fun j => q' j - q j) (fel_g n d s e q)).
  assert (Hm : sum_f_R0 (fun i => fel_w n d s e q i * x i) n = m) by (apply rso_mean).
  assert (HS : exp m <= sum_f_R0 (fun i => fel_w n d s e q i * exp (x i)) n).
  { assert (Hlow : sum_f_R0 (fun i => fel_w n d s e q i * (exp m * (1 + (x i - m)))) n
                   <= sum_f_R0 (fun i => fel_w n d s e q i * exp (x i)) n).
    { apply mej_sum_le. intros i _. apply Rmult_le_compat_l; [left; apply fel_w_pos |].
      replace (x i) with (m + (x i - m)) at 2 by ring. rewrite exp_plus.
      apply Rmult_le_compat_l; [left; apply exp_pos | apply exp_ineq1_le]. }
    rewrite (mej_sum_ext _ (fun i => exp m * fel_w n d s e q i + exp m * (fel_w n d s e q i * x i)
                                     + (- (exp m * m)) * fel_w n d s e q i)) in Hlow by (intros; ring).
    rewrite !mej_sum_add, !mej_sum_scal, Hm, fel_w_sum in Hlow. lra. }
  assert (HSpos : 0 < sum_f_R0 (fun i => fel_w n d s e q i * exp (x i)) n)
    by (apply (Rlt_le_trans _ (exp m)); [apply exp_pos | exact HS]).
  unfold rso_lnZ. rewrite (rso_Z_shift s q s' q'). fold x.
  pose proof (mej_Z_pos n (mej_logit d s e q)) as HZ.
  rewrite ln_mult by assumption.
  assert (Hl : m <= ln (sum_f_R0 (fun i => fel_w n d s e q i * exp (x i)) n)).
  { rewrite <- (ln_exp m) at 1. apply fel_ln_le; [apply exp_pos | exact HS]. }
  unfold m in Hl. lra.
Qed.

Theorem rso_joint_descent (s q s' q' : nat -> R) (B : R) :
  (forall i, (i <= n)%nat -> rso_x s q s' q' i <= /2) ->
  (forall i, (i <= n)%nat -> rso_x s q s' q' i * rso_x s q s' q' i <= B) ->
  rso_lnZ s' q' <= rso_lnZ s q + rso_tilt s s' q
                   + fel_pair d (fun j => q' j - q j) (fel_g n d s e q) + 2 * B.
Proof.
  intros Hhalf HB.
  set (x := rso_x s q s' q').
  set (m := rso_tilt s s' q + fel_pair d (fun j => q' j - q j) (fel_g n d s e q)).
  assert (Hm : sum_f_R0 (fun i => fel_w n d s e q i * x i) n = m) by (apply rso_mean).
  set (S := sum_f_R0 (fun i => fel_w n d s e q i * exp (x i)) n).
  assert (HSpos : 0 < S)
    by (apply mej_sum_pos; intros; apply Rmult_lt_0_compat; [apply fel_w_pos | apply exp_pos]).
  assert (HSle : S <= 1 + m + 2 * B).
  { assert (H : S <= sum_f_R0 (fun i => fel_w n d s e q i * (1 + x i + 2 * B)) n).
    { apply mej_sum_le. intros i Hi. apply Rmult_le_compat_l; [left; apply fel_w_pos |].
      pose proof (fel_exp_upper (x i) (Hhalf i Hi)) as E1. pose proof (HB i Hi) as E2.
      unfold x in *. set (y := rso_x s q s' q' i) in *.
      apply (Rle_trans _ _ _ E1). apply Rplus_le_compat_l. replace (2 * y * y) with (2 * (y * y)) by ring. apply Rmult_le_compat_l; lra. }
    rewrite (mej_sum_ext _ (fun i => (1 + 2 * B) * fel_w n d s e q i + fel_w n d s e q i * x i)) in H
      by (intros; ring).
    rewrite mej_sum_add, mej_sum_scal, Hm, fel_w_sum in H. lra. }
  unfold rso_lnZ. rewrite (rso_Z_shift s q s' q'). fold x. fold S.
  pose proof (mej_Z_pos n (mej_logit d s e q)) as HZ.
  rewrite ln_mult by lra.
  pose proof (mej_ln_le S HSpos). unfold m in HSle. lra.
Qed.

Lemma rso_pair_zero (s q v : nat -> R) : rso_eq s q -> fel_pair d v (fel_g n d s e q) = 0.
Proof.
  intro H0. unfold fel_pair.
  rewrite (mej_sum_ext _ (fun j => 0 * 0)) by (intros j Hj; rewrite H0 by exact Hj; ring).
  rewrite (mej_sum_scal 0 (fun _ => 0)). ring.
Qed.

(* La atencion de equilibrio es un SUBGRADIENTE de L. *)
Theorem rso_subgradient (s q s' q' : nat -> R) :
  rso_eq s q -> rso_lnZ s q + rso_tilt s s' q <= rso_lnZ s' q'.
Proof.
  intro Hq. pose proof (rso_joint_ascent s q s' q') as H.
  rewrite (rso_pair_zero s q) in H by exact Hq. lra.
Qed.

(* L es CONVEXA en las inclinaciones. *)
Theorem rso_convex (lam : R) (sa sb sc qa qb qc : nat -> R) :
  0 <= lam <= 1 ->
  (forall i, (i <= n)%nat -> sc i = lam * sa i + (1 - lam) * sb i) ->
  rso_eq sc qc ->
  rso_lnZ sc qc <= lam * rso_lnZ sa qa + (1 - lam) * rso_lnZ sb qb.
Proof.
  intros Hl Hc Hqc.
  pose proof (rso_subgradient sc qc sa qa Hqc) as Ha.
  pose proof (rso_subgradient sc qc sb qb Hqc) as Hb.
  assert (Hz : lam * rso_tilt sc sa qc + (1 - lam) * rso_tilt sc sb qc = 0).
  { unfold rso_tilt. rewrite <- !mej_sum_scal, <- mej_sum_add.
    rewrite (mej_sum_ext _ (fun _ => 0 * 0)).
    - rewrite (mej_sum_scal 0 (fun _ => 0)). ring.
    - intros i Hi. rewrite (Hc i Hi). ring. }
  assert (lam * (rso_lnZ sc qc + rso_tilt sc sa qc) <= lam * rso_lnZ sa qa)
    by (apply Rmult_le_compat_l; lra).
  assert ((1 - lam) * (rso_lnZ sc qc + rso_tilt sc sb qc) <= (1 - lam) * rso_lnZ sb qb)
    by (apply Rmult_le_compat_l; lra).
  lra.
Qed.

(* Suavidad: cota superior de L con el mismo subgradiente. *)
Theorem rso_upper (s q s' q' : nat -> R) (B : R) :
  rso_eq s' q' ->
  (forall i, (i <= n)%nat -> s' i - s i <= /2) ->
  (forall i, (i <= n)%nat -> (s' i - s i) * (s' i - s i) <= B) ->
  rso_lnZ s' q' <= rso_lnZ s q + rso_tilt s s' q + 2 * B.
Proof.
  intros Hq' Hh HB.
  assert (Hx : forall i, rso_x s q s' q i = s' i - s i).
  { intro i. unfold rso_x.
    rewrite (mej_sum_ext _ (fun j => 0 * e i j)) by (intros; ring).
    rewrite (mej_sum_scal 0 (e i)). ring. }
  assert (Hmin : rso_lnZ s' q' <= rso_lnZ s' q)
    by (apply (fel_equilibrium_is_global_min n d s' e q' q); exact Hq').
  pose proof (rso_joint_descent s q s' q B) as H.
  assert (Hp : fel_pair d (fun j => q j - q j) (fel_g n d s e q) = 0).
  { unfold fel_pair. rewrite (mej_sum_ext _ (fun j => 0 * fel_g n d s e q j)) by (intros; ring).
    rewrite mej_sum_scal. ring. }
  rewrite Hp in H.
  assert (rso_lnZ s' q <= rso_lnZ s q + rso_tilt s s' q + 0 + 2 * B).
  { apply H; intros i Hi; rewrite Hx; auto. }
  lra.
Qed.

(* EL DESBORDE: si todas las inclinaciones suben al menos c, L sube al menos c. *)
Theorem rso_runaway (s q s' q' : nat -> R) (c : R) :
  rso_eq s q -> (forall i, (i <= n)%nat -> c <= s' i - s i) ->
  rso_lnZ s q + c <= rso_lnZ s' q'.
Proof.
  intros Hq Hc. pose proof (rso_subgradient s q s' q' Hq) as H.
  assert (c <= rso_tilt s s' q).
  { unfold rso_tilt.
    apply (Rle_trans _ (sum_f_R0 (fun i => fel_w n d s e q i * c) n)).
    - rewrite (mej_sum_ext _ (fun i => c * fel_w n d s e q i)) by (intros; ring).
      rewrite mej_sum_scal, fel_w_sum. lra.
    - apply mej_sum_le. intros i Hi. apply Rmult_le_compat_l; [left; apply fel_w_pos | auto]. }
  lra.
Qed.

(* Segundo momento: Theta -> Theta + t I sube s_i = <e_i, Theta e_i> en t |e_i|^2. Con todas las
   regiones de norma al cuadrado >= r, L sube al menos t r: sin penalizacion el objetivo del
   jugador, -L, no tiene minimo local en ningun Theta. *)
Corollary rso_second_moment_runaway (s q s' q' : nat -> R) (t r : R) :
  0 <= t -> rso_eq s q ->
  (forall i, (i <= n)%nat -> r <= sum_f_R0 (fun j => e i j * e i j) d) ->
  (forall i, (i <= n)%nat -> s' i = s i + t * sum_f_R0 (fun j => e i j * e i j) d) ->
  rso_lnZ s q + t * r <= rso_lnZ s' q'.
Proof.
  intros Ht Hq Hr Hs. apply rso_runaway; [exact Hq |].
  intros i Hi. rewrite (Hs i Hi).
  assert (t * r <= t * sum_f_R0 (fun j => e i j * e i j) d) by (apply Rmult_le_compat_l; auto).
  lra.
Qed.

End Reduced.

(* NO VACUIDAD: regiones +1, -1, inclinacion cero, q = 0 es un equilibrio. *)
Lemma rso_pm_witness : rso_eq 1 0 mej_pm (fun _ => 0) (fun _ => 0).
Proof.
  intros j Hj. assert (j = 0)%nat by lia. subst. apply fel_pm_witness.
Qed.
