(**********************************************************************)
(* SmallGainExistenceAndFlow.v                                         *)
(*                                                                     *)
(* La condicion small-gain de K.4 da una contraccion GLOBAL del par    *)
(* (p,e) en norma del maximo (small_gain_contraction, CoupledSmallGain.v)*)
(* y de ella salen dos cosas que el paper atribuia a un limite de la   *)
(* norma: la EXISTENCIA del punto fijo y la contraccion del FLUJO      *)
(* x' = F(x) - x. Ninguna depende de la norma; las dos son             *)
(* consecuencias de la contraccion misma.                              *)
(*                                                                     *)
(* 1. Existencia (small_gain_fixed_point_exists_unique). Banach en la  *)
(*    norma del maximo. Se reutiliza el Banach euclideo de             *)
(*    BanachContractionDecay.v: la iterada k-esima contrae en max con  *)
(*    factor q^k, y como dinf^2 <= nsq <= 2 dinf^2 en R^2, con q^k < 1/2 *)
(*    es una contraccion euclidea. Su punto fijo unico p cumple         *)
(*    F^k(F p) = F(F^k p) = F p, luego F p es otro punto fijo de F^k, y *)
(*    la unicidad da F p = p.                                          *)
(*                                                                     *)
(* 2. Flujo (euler_step_contracts_toward_fixed_point, dini_bound). Con *)
(*    V(x) := dinf(x, pfix), todo paso de Euler del flujo con h en [0,1] *)
(*    cumple V(x + h(F x - x)) <= (1 - h(1 - q)) V(x). Equivalentemente *)
(*    el cociente (V(x + h f(x)) - V(x))/h es <= -(1-q) V(x) para todo  *)
(*    h en (0,1]: la cota de Dini superior que la norma logaritmica    *)
(*    mu_inf(DF - I) <= q - 1 expresa (Dahlquist, 1958; Lozinskii,     *)
(*    1958). El paso de esa cota a V(x(t)) <= e^{-(1-q)t} V(x(0)) es el *)
(*    lema de comparacion, no mecanizado aqui; es el mismo nivel que    *)
(*    la cota de derivada de Lyapunov del Lema de Banach de K.3 (iii).  *)
(*                                                                     *)
(* ALCANCE. El par escalar con las copias EMA congeladas, como en       *)
(* CoupledSmallGain.v. Las copias vivas no estan cubiertas: ahi la     *)
(* fila EMA suma uno y la norma del maximo no contrae (K.4); ese es el *)
(* unico limite que si es de la norma.                                 *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.UniformDecreaseRate.
Require Import Libertad.CoupledSmallGain.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.BanachContractionDecay.
Open Scope R_scope.

Section SmallGainExistence.

Variables PP EE : R -> R -> R.
Variables a b c d : R.
Hypothesis Ha : 0 <= a.  Hypothesis Hb : 0 <= b.
Hypothesis Hc : 0 <= c.  Hypothesis Hd : 0 <= d.
Hypothesis HP : forall p e p' e',
  Rabs (PP p e - PP p' e') <= a * Rabs (p - p') + b * Rabs (e - e').
Hypothesis HE : forall p e p' e',
  Rabs (EE p e - EE p' e') <= c * Rabs (p - p') + d * Rabs (e - e').
Hypothesis Hsmall : Rmax (a + b) (c + d) < 1.

Let q := qgain a b c d.

Lemma sg_q_nonneg : 0 <= q.
Proof. unfold q, qgain. apply Rle_trans with (a + b); [lra | apply Rmax_l]. Qed.

Lemma sg_q_lt_1 : q < 1.
Proof. unfold q, qgain. exact Hsmall. Qed.

(* El par como vector nat -> R sobre los indices 0..1. *)
Definition sgF (x : nat -> R) : nat -> R :=
  fun i => match i with
           | O => PP (x 0%nat) (x 1%nat)
           | _ => EE (x 0%nat) (x 1%nat)
           end.

Definition sgd (x y : nat -> R) : R := dinf (x 0%nat) (x 1%nat) (y 0%nat) (y 1%nat).

Lemma nsq1 (v : nat -> R) : nsq 1 v = v 0%nat * v 0%nat + v 1%nat * v 1%nat.
Proof. unfold nsq, dotp. simpl. ring. Qed.

Lemma sgd_nonneg (x y : nat -> R) : 0 <= sgd x y.
Proof. unfold sgd. apply dinf_nonneg. Qed.

Lemma sgd_sq_le_nsq (x y : nat -> R) : sgd x y * sgd x y <= nsq 1 (vsub x y).
Proof.
  rewrite nsq1. unfold vsub, sgd, dinf.
  set (u := x 0%nat - y 0%nat). set (w := x 1%nat - y 1%nat).
  assert (Hu : Rabs u * Rabs u = u * u) by (rewrite <- Rabs_mult; apply Rabs_right; nra).
  assert (Hw : Rabs w * Rabs w = w * w) by (rewrite <- Rabs_mult; apply Rabs_right; nra).
  assert (H0u := Rabs_pos u). assert (H0w := Rabs_pos w).
  unfold Rmax. destruct (Rle_dec (Rabs u) (Rabs w)); nra.
Qed.

Lemma nsq_le_two_sgd_sq (x y : nat -> R) : nsq 1 (vsub x y) <= 2 * (sgd x y * sgd x y).
Proof.
  rewrite nsq1. unfold vsub, sgd.
  assert (Hl := dinf_l (x 0%nat) (x 1%nat) (y 0%nat) (y 1%nat)).
  assert (Hr := dinf_r (x 0%nat) (x 1%nat) (y 0%nat) (y 1%nat)).
  set (D := dinf (x 0%nat) (x 1%nat) (y 0%nat) (y 1%nat)) in *.
  set (u := x 0%nat - y 0%nat) in *. set (w := x 1%nat - y 1%nat) in *.
  assert (Hu : u * u = Rabs u * Rabs u) by (rewrite <- Rabs_mult; symmetry; apply Rabs_right; nra).
  assert (Hw : w * w = Rabs w * Rabs w) by (rewrite <- Rabs_mult; symmetry; apply Rabs_right; nra).
  assert (H0u := Rabs_pos u). assert (H0w := Rabs_pos w).
  rewrite Hu, Hw. nra.
Qed.

Lemma sgF_contracts (x y : nat -> R) : sgd (sgF x) (sgF y) <= q * sgd x y.
Proof.
  unfold sgd, sgF, q. simpl.
  apply (small_gain_contraction PP EE a b c d Ha Hb Hc Hd HP HE).
Qed.

Definition sgFk (k : nat) (x : nat -> R) : nat -> R := Nat.iter k sgF x.

Lemma sgFk_contracts (k : nat) (x y : nat -> R) :
  sgd (sgFk k x) (sgFk k y) <= q ^ k * sgd x y.
Proof.
  induction k as [| k IH].
  - unfold sgFk. simpl. lra.
  - unfold sgFk in *. simpl Nat.iter.
    assert (H1 := sgF_contracts (Nat.iter k sgF x) (Nat.iter k sgF y)).
    assert (Hq := sg_q_nonneg).
    assert (H2 : q * sgd (Nat.iter k sgF x) (Nat.iter k sgF y) <= q * (q ^ k * sgd x y))
      by (apply Rmult_le_compat_l; assumption).
    simpl. lra.
Qed.

(* Hay k con q^k < 1/2. *)
Lemma sg_some_power_small : exists k : nat, q ^ k < / 2.
Proof.
  assert (Habs : Rabs q < 1).
  { rewrite Rabs_right; [exact sg_q_lt_1 | apply Rle_ge, sg_q_nonneg]. }
  destruct (pow_lt_1_zero q Habs (/ 2) ltac:(lra)) as [N HN].
  exists N. assert (H := HN N (le_n N)).
  rewrite Rabs_right in H; [exact H | apply Rle_ge, pow_le, sg_q_nonneg].
Qed.

Section WithPower.

Variable k : nat.
Hypothesis Hk : q ^ k < / 2.

Let ck := 2 * q ^ k.

Lemma ck_nonneg : 0 <= ck.
Proof. unfold ck. assert (0 <= q ^ k) by (apply pow_le, sg_q_nonneg). lra. Qed.

Lemma ck_lt_1 : ck < 1.
Proof. unfold ck. lra. Qed.

Lemma sgFk_euclidean_contraction (x y : nat -> R) :
  nsq 1 (vsub (sgFk k x) (sgFk k y)) <= ck * ck * nsq 1 (vsub x y).
Proof.
  assert (H1 := nsq_le_two_sgd_sq (sgFk k x) (sgFk k y)).
  assert (H2 := sgFk_contracts k x y).
  assert (H3 := sgd_sq_le_nsq x y).
  assert (Hd0 := sgd_nonneg (sgFk k x) (sgFk k y)).
  assert (Hd1 := sgd_nonneg x y).
  assert (Hqk : 0 <= q ^ k) by (apply pow_le, sg_q_nonneg).
  set (D := sgd (sgFk k x) (sgFk k y)) in *.
  set (E := sgd x y) in *.
  set (Q := q ^ k) in *.
  assert (HDsq : D * D <= (Q * E) * (Q * E))
    by (apply Rmult_le_compat; assumption).
  assert (HQE : (Q * E) * (Q * E) = Q * Q * (E * E)) by ring.
  assert (HQQ : 0 <= Q * Q) by (apply Rmult_le_pos; assumption).
  assert (HEE : Q * Q * (E * E) <= Q * Q * nsq 1 (vsub x y))
    by (apply Rmult_le_compat_l; assumption).
  assert (Hck : ck * ck = 4 * (Q * Q)) by (unfold ck, Q; ring).
  assert (Hn : 0 <= nsq 1 (vsub x y)) by apply nsq_nonneg.
  rewrite Hck. nra.
Qed.

End WithPower.

(* Coordenadas 0 y 1 de dos vectores con nsq 1 de la diferencia nula. *)
Lemma nsq1_zero_coords (u v : nat -> R) :
  nsq 1 (vsub u v) = 0 -> u 0%nat = v 0%nat /\ u 1%nat = v 1%nat.
Proof.
  rewrite nsq1. unfold vsub. intro H.
  assert (H0 := Rle_0_sqr (u 0%nat - v 0%nat)).
  assert (H1 := Rle_0_sqr (u 1%nat - v 1%nat)). unfold Rsqr in H0, H1.
  assert (Z0 : (u 0%nat - v 0%nat) * (u 0%nat - v 0%nat) = 0) by lra.
  assert (Z1 : (u 1%nat - v 1%nat) * (u 1%nat - v 1%nat) = 0) by lra.
  apply Rmult_integral in Z0. apply Rmult_integral in Z1.
  split; [destruct Z0 | destruct Z1]; lra.
Qed.

(* sgF solo lee las coordenadas 0 y 1. *)
Lemma sgF_reads_two (u v : nat -> R) :
  u 0%nat = v 0%nat -> u 1%nat = v 1%nat -> forall i, sgF u i = sgF v i.
Proof. intros H0 H1 i. unfold sgF. destruct i; rewrite H0, H1; reflexivity. Qed.

(* Por induccion, sin Nat.iter_succ_r: la stdlib del bundle jsCoq no lo trae. *)
Lemma sgFk_commutes_fun (k : nat) (x : nat -> R) : sgFk k (sgF x) = sgF (sgFk k x).
Proof.
  unfold sgFk. induction k as [| k IH]; simpl; [reflexivity | rewrite IH; reflexivity].
Qed.

Lemma sgFk_commutes (k : nat) (x : nat -> R) :
  forall i, sgFk k (sgF x) i = sgF (sgFk k x) i.
Proof. intro i. rewrite sgFk_commutes_fun. reflexivity. Qed.


(* La EXISTENCIA y la unicidad del punto fijo del par, por Banach sobre
   la iterada. *)
Theorem small_gain_fixed_point_exists_unique :
  exists p e : R, PP p e = p /\ EE p e = e /\
    forall p' e', PP p' e' = p' -> EE p' e' = e' -> p' = p /\ e' = e.
Proof.
  destruct sg_some_power_small as [k Hk].
  assert (Hqk : 0 <= q ^ k) by (apply pow_le, sg_q_nonneg).
  assert (Hc0 : 0 <= 2 * q ^ k) by lra.
  assert (Hc1 : 2 * q ^ k < 1) by lra.
  assert (Hcon := sgFk_euclidean_contraction k).
  destruct (banach_fixed_point_exists_unique 1 (sgFk k) (2 * q ^ k) Hc0 Hc1 Hcon
              (fun _ : nat => 0)) as [Hfix Huniq].
  remember (pstar 1 (sgFk k) (2 * q ^ k) Hc0 Hc1 Hcon (fun _ : nat => 0)) as pv eqn:Hpv.
  clear Hpv.
  destruct (nsq1_zero_coords _ _ Hfix) as [E0 E1].
  assert (HGs : nsq 1 (vsub (sgFk k (sgF pv)) (sgF pv)) = 0).
  { rewrite nsq1. unfold vsub.
    rewrite (sgFk_commutes k pv 0%nat), (sgFk_commutes k pv 1%nat).
    unfold sgF. rewrite E0, E1. ring. }
  destruct (nsq1_zero_coords _ _ (Huniq (sgF pv) HGs)) as [F0 F1].
  unfold sgF in F0, F1.
  exists (pv 0%nat), (pv 1%nat). split; [exact F0 |]. split; [exact F1 |].
  intros p' e' Hp' He'.
  assert (Hcn := small_gain_contraction PP EE a b c d Ha Hb Hc Hd HP HE
                   p' e' (pv 0%nat) (pv 1%nat)).
  rewrite Hp', He', F0, F1 in Hcn.
  assert (Hn := dinf_nonneg p' e' (pv 0%nat) (pv 1%nat)).
  assert (Hq1 := sg_q_lt_1). assert (Hq0 := sg_q_nonneg).
  unfold q in Hq1, Hq0.
  assert (Hzero : dinf p' e' (pv 0%nat) (pv 1%nat) = 0) by nra.
  assert (Hl := dinf_l p' e' (pv 0%nat) (pv 1%nat)).
  assert (Hr := dinf_r p' e' (pv 0%nat) (pv 1%nat)).
  rewrite Hzero in Hl, Hr.
  split; apply Rminus_diag_uniq; apply Rabs_zero_eq; assumption.
Qed.

(* El flujo. Con pfix el punto fijo, V(x) = dinf(x, pfix). Todo paso de Euler
   de x' = F(x) - x con h en [0,1] contrae V con factor 1 - h(1 - q). *)
Theorem euler_step_contracts_toward_fixed_point (ps es h p e : R)
  (Hfp : PP ps es = ps) (Hfe : EE ps es = es) (Hh0 : 0 <= h) (Hh1 : h <= 1) :
  dinf (p + h * (PP p e - p)) (e + h * (EE p e - e)) ps es
    <= (1 - h * (1 - q)) * dinf p e ps es.
Proof.
  set (D := dinf p e ps es).
  assert (HD := dinf_nonneg p e ps es). fold D in HD.
  assert (Hl := dinf_l p e ps es). assert (Hr := dinf_r p e ps es). fold D in Hl, Hr.
  assert (Hcon := small_gain_contraction PP EE a b c d Ha Hb Hc Hd HP HE p e ps es).
  rewrite Hfp, Hfe in Hcon. fold D in Hcon. fold q in Hcon.
  assert (HPl := dinf_l (PP p e) (EE p e) ps es).
  assert (HEr := dinf_r (PP p e) (EE p e) ps es).
  assert (HP' : Rabs (PP p e - ps) <= q * D) by lra.
  assert (HE' : Rabs (EE p e - es) <= q * D) by lra.
  unfold dinf at 1. apply Rmax_lub.
  - replace (p + h * (PP p e - p) - ps) with ((1 - h) * (p - ps) + h * (PP p e - ps)) by ring.
    eapply Rle_trans; [apply Rabs_triang |].
    rewrite !Rabs_mult, (Rabs_right (1 - h)), (Rabs_right h) by lra.
    assert ((1 - h) * Rabs (p - ps) <= (1 - h) * D) by (apply Rmult_le_compat_l; lra).
    assert (h * Rabs (PP p e - ps) <= h * (q * D)) by (apply Rmult_le_compat_l; lra).
    nra.
  - replace (e + h * (EE p e - e) - es) with ((1 - h) * (e - es) + h * (EE p e - es)) by ring.
    eapply Rle_trans; [apply Rabs_triang |].
    rewrite !Rabs_mult, (Rabs_right (1 - h)), (Rabs_right h) by lra.
    assert ((1 - h) * Rabs (e - es) <= (1 - h) * D) by (apply Rmult_le_compat_l; lra).
    assert (h * Rabs (EE p e - es) <= h * (q * D)) by (apply Rmult_le_compat_l; lra).
    nra.
Qed.

(* La cota de Dini superior: para todo h en (0,1], el cociente incremental
   de V a lo largo del campo es <= -(1 - q) V. Es la norma logaritmica. *)
Corollary dini_bound (ps es h p e : R)
  (Hfp : PP ps es = ps) (Hfe : EE ps es = es) (Hh0 : 0 < h) (Hh1 : h <= 1) :
  (dinf (p + h * (PP p e - p)) (e + h * (EE p e - e)) ps es - dinf p e ps es) / h
    <= - (1 - q) * dinf p e ps es.
Proof.
  assert (H := euler_step_contracts_toward_fixed_point ps es h p e Hfp Hfe
                 (Rlt_le _ _ Hh0) Hh1).
  apply (Rmult_le_reg_r h); [exact Hh0 |].
  replace ((dinf (p + h * (PP p e - p)) (e + h * (EE p e - e)) ps es - dinf p e ps es) / h * h)
    with (dinf (p + h * (PP p e - p)) (e + h * (EE p e - e)) ps es - dinf p e ps es)
    by (field; lra).
  lra.
Qed.

End SmallGainExistence.
