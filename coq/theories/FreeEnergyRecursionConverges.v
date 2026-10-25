(* ==================================================================== *)
(* FreeEnergyRecursionConverges.v                                       *)
(*                                                                      *)
(* PROPOSICION 24(i), LA RECURSION: EL PASO AL LIMITE, SIN COMPACIDAD.  *)
(* FreeEnergyIsFastLyapunov.v prueba el descenso de un paso y el        *)
(* presupuesto de disipacion; aca se cierra lo que faltaba: la orbita   *)
(* de la conducta converge al equilibrio rapido, y a tasa GEOMETRICA.   *)
(*                                                                      *)
(* Todo sale de la Definicion 2: logits <q,C_i> + s_i, phi = ln Z,      *)
(* g = <C>_w, consulta q = W_q p / T, conducta b = W_v g. Hipotesis,    *)
(* las del paper y nada mas:                                            *)
(*  - lazo disipativo: v^T W_qv v <= -kappa |v|^2 (definicion de kappa);*)
(*  - |W_qv v|^2 <= Wn2 |v|^2 (Wn2 = |W_qv|^2; rc_frobenius muestra que *)
(*    toda matriz tiene una cota asi);                                  *)
(*  - |C_i|^2 <= R_C^2;                                                 *)
(*  - el umbral del paper, (eta/T)|W_qv| R_C^2 <= 1/2 y                 *)
(*    2 (eta/T) |W_qv|^2 R_C^2 < kappa;                                 *)
(*  - ADMISIBILIDAD, 0 en el interior de conv{C_i}, en forma            *)
(*    cuantitativa: la bola de radio rho > 0 esta hecha de combinaciones*)
(*    convexas de las regiones (rc_adm);                                *)
(*  - un equilibrio q_star, g(q_star) = 0. Su existencia es el bloque   *)
(*    nativo (FastEquilibriumExistsInteriorHull.v, con una caja; la     *)
(*    bola de radio rho contiene la caja de semilado rho/sqrt(d+1)).    *)
(*                                                                      *)
(* La ruta, sin derivadas, sin compacidad y sin teorema de limite:      *)
(*  rc_step_descent: phi baja en c1 |g|^2, c1 = eta(kappa-2eta|W|^2R^2).*)
(*  rc_support: toda direccion u ve una region con <u,C_i> >= rho |u|.  *)
(*  rc_coercive: phi(q) - phi(q_star) >= ln w_i(q_star) + <q-q_star,C_i>*)
(*    asi que el subnivel {phi <= phi(q_0)} es una bola de radio D.     *)
(*  rc_xexp: x (e^x - 1) >= e^(-L) x^2 en |x| <= L -- la desigualdad de *)
(*    la unicidad del bloque nativo, hecha cuantitativa.                *)
(*  rc_strong_mono: en esa bola <g(q), q - q_star> >= cm |q - q_star|^2.*)
(*  Con la convexidad (fel_ascent) y Cauchy-Schwarz:                    *)
(*    phi_t - phi_star <= |g_t|^2 / cm, y el decremento c1 |g_t|^2 es   *)
(*    una fraccion fija de la brecha: phi_(t+1) - phi_star <=           *)
(*    (1 - cm c1)(phi_t - phi_star).                                    *)
(*  rc_recursion_converges: |q_t - q_star|^2 <= A r^t, 0 <= r < 1.      *)
(*  rc_recursion_limit: la forma epsilon-N.                             *)
(*  proposicion24_i_recursion: lo mismo EN EL ESTADO p, con W_q         *)
(*    invertible y el lazo K = W_q W_v (rc_query_orbit: la consulta de  *)
(*    la orbita del estado ES la orbita de la consulta, paso eta/T).    *)
(*  rc_pm_witness_converges: no vacuidad -- regiones +1 y -1, lazo -1,  *)
(*    paso 1/4: todas las hipotesis valen a la vez.                     *)
(*                                                                      *)
(* ALCANCE. Regiones DADAS y tiempo DISCRETO. El flujo dp/dt = b(p) de  *)
(* (i) y el par con la copia lenta de (iv) piden soluciones de una EDO  *)
(* y LaSalle, que no estan aca. El mapa acoplado F tampoco.             *)
(*                                                                      *)
(* 31 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                          *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.

Lemma rc_sumsq_nonneg (u : nat -> R) (k : nat) : 0 <= sum_f_R0 (fun j => u j * u j) k.
Proof.
  induction k as [| k IH]; simpl.
  - nra.
  - assert (0 <= u (S k) * u (S k)) by nra. lra.
Qed.

Lemma rc_sum_nonneg (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f k.
Proof.
  induction k as [| k IH]; intro H; simpl.
  - apply H; lia.
  - assert (0 <= sum_f_R0 f k) by (apply IH; intros; apply H; lia).
    pose proof (H (S k) (le_n _)). lra.
Qed.

Lemma rc_sum_ge_term (f : nat -> R) (k i : nat) :
  (forall j, (j <= k)%nat -> 0 <= f j) -> (i <= k)%nat -> f i <= sum_f_R0 f k.
Proof.
  induction k as [| k IH]; intros H Hi; simpl.
  - replace i with 0%nat by lia. lra.
  - destruct (Nat.eq_dec i (S k)) as [-> | Hne].
    + assert (0 <= sum_f_R0 f k) by (apply rc_sum_nonneg; intros; apply H; lia). lra.
    + assert (f i <= sum_f_R0 f k) by (apply IH; [intros; apply H; lia | lia]).
      pose proof (H (S k) (le_n _)). lra.
Qed.

Lemma rc_finite_dec (a : nat -> R) (M : R) (k : nat) :
  (exists i, (i <= k)%nat /\ M <= a i) \/ (forall i, (i <= k)%nat -> a i < M).
Proof.
  induction k as [| k IH].
  - destruct (Rle_lt_dec M (a 0%nat)) as [H | H].
    + left. exists 0%nat. split; [lia | exact H].
    + right. intros i Hi. replace i with 0%nat by lia. exact H.
  - destruct IH as [[i [Hi H]] | H].
    + left. exists i. split; [lia | exact H].
    + destruct (Rle_lt_dec M (a (S k))) as [H' | H'].
      * left. exists (S k). split; [lia | exact H'].
      * right. intros i Hi. destruct (Nat.eq_dec i (S k)) as [-> | Hne]; [exact H' | apply H; lia].
Qed.

Lemma rc_weighted_strict (lam a : nat -> R) (M : R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 <= lam i) -> (forall i, (i <= k)%nat -> a i < M) ->
  0 <= sum_f_R0 (fun i => lam i * (M - a i)) k /\
  (0 < sum_f_R0 lam k -> 0 < sum_f_R0 (fun i => lam i * (M - a i)) k).
Proof.
  intros Hl Ha. induction k as [| k IH]; simpl.
  - pose proof (Hl 0%nat (le_n 0)). pose proof (Ha 0%nat (le_n 0)).
    split; [nra | intro Hp; apply Rmult_lt_0_compat; lra].
  - destruct IH as [IH1 IH2]; [intros; apply Hl; lia | intros; apply Ha; lia |].
    pose proof (Hl (S k) (le_n _)). pose proof (Ha (S k) (le_n _)).
    assert (Ht : 0 <= lam (S k) * (M - a (S k))) by (apply Rmult_le_pos; lra).
    split; [lra |]. intro Hpos.
    assert (Hs0 : 0 <= sum_f_R0 lam k) by (apply rc_sum_nonneg; intros; apply Hl; lia).
    destruct (Rlt_le_dec 0 (sum_f_R0 lam k)) as [Hp | Hp].
    + specialize (IH2 Hp). lra.
    + assert (0 < lam (S k)) by lra.
      assert (0 < lam (S k) * (M - a (S k))) by (apply Rmult_lt_0_compat; lra). lra.
Qed.

Fixpoint rc_min (f : nat -> R) (k : nat) : R :=
  match k with O => f O | S k' => Rmin (rc_min f k') (f (S k')) end.

Lemma rc_min_le (f : nat -> R) (k i : nat) : (i <= k)%nat -> rc_min f k <= f i.
Proof.
  induction k as [| k IH]; intro Hi; simpl.
  - replace i with 0%nat by lia. lra.
  - destruct (Nat.eq_dec i (S k)) as [-> | Hne]; [apply Rmin_r |].
    apply (Rle_trans _ (rc_min f k)); [apply Rmin_l | apply IH; lia].
Qed.

Lemma rc_min_pos (f : nat -> R) (k : nat) : (forall i, (i <= k)%nat -> 0 < f i) -> 0 < rc_min f k.
Proof.
  induction k as [| k IH]; intro H; simpl.
  - apply H; lia.
  - apply Rmin_glb_lt; [apply IH; intros; apply H; lia | apply H; lia].
Qed.

Lemma rc_exp_mono (x y : R) : x <= y -> exp x <= exp y.
Proof.
  intro H. destruct (Rle_lt_or_eq_dec _ _ H) as [Hl | ->]; [left; apply exp_increasing; exact Hl | lra].
Qed.

(* x (e^x - 1) >= e^(-L) x^2 en |x| <= L: la desigualdad de la unicidad, cuantitativa. *)
Lemma rc_xexp (x L : R) : 0 <= L -> Rabs x <= L -> exp (- L) * (x * x) <= x * (exp x - 1).
Proof.
  intros HL Hx.
  assert (HeL : exp (- L) <= 1).
  { replace 1 with (exp 0) by apply exp_0. apply rc_exp_mono. lra. }
  pose proof (exp_pos (- L)) as HeL0.
  assert (Hxx : 0 <= x * x) by nra.
  destruct (Rle_lt_dec 0 x) as [Hp | Hn].
  - pose proof (exp_ineq1_le x) as E.
    assert (H1 : 0 <= x * (exp x - 1 - x)) by (apply Rmult_le_pos; lra).
    assert (H2 : exp (- L) * (x * x) <= 1 * (x * x)) by (apply Rmult_le_compat_r; lra).
    lra.
  - pose proof (exp_ineq1_le (- x)) as E.
    pose proof (exp_pos x) as Hex.
    assert (Hm : exp x * (1 + - x) <= exp x * exp (- x)) by (apply Rmult_le_compat_l; lra).
    rewrite <- exp_plus in Hm. replace (x + - x) with 0 in Hm by ring. rewrite exp_0 in Hm.
    assert (Hge : exp (- L) <= exp x).
    { apply rc_exp_mono. pose proof (Rle_abs (- x)) as Ha. rewrite Rabs_Ropp in Ha. lra. }
    assert (H1 : x * x * exp (- L) <= x * x * exp x) by (apply Rmult_le_compat_l; lra).
    assert (H2 : x * x * exp x <= x * (exp x - 1)).
    { assert (E2 : x * (exp x - 1) - x * x * exp x = (- x) * (1 - exp x - (- x) * exp x)) by ring.
      assert (0 <= (- x) * (1 - exp x - (- x) * exp x)) by (apply Rmult_le_pos; lra). lra. }
    lra.
Qed.

Section RecursionConverges.
Variables (n d : nat) (s : nat -> R) (e : nat -> nat -> R).

Local Notation pr := (fel_pair d).
Local Notation g := (fel_g n d s e).
Local Notation w := (fel_w n d s e).
Local Notation phi := (fel_phi n d s e).
Local Notation dt := (fel_dot d e).

Lemma rc_pr_nonneg (u : nat -> R) : 0 <= pr u u.
Proof. unfold fel_pair. apply rc_sumsq_nonneg. Qed.

Lemma rc_quad (u v : nat -> R) (t : R) :
  0 <= pr u u - 2 * t * pr u v + t * t * pr v v.
Proof.
  pose proof (rc_pr_nonneg (fun j => u j - t * v j)) as H.
  unfold fel_pair in *.
  rewrite (mej_sum_ext _ (fun j => u j * u j + (- (2 * t)) * (u j * v j) + (t * t) * (v j * v j)))
    in H by (intros; ring).
  rewrite !mej_sum_add, !mej_sum_scal in H. lra.
Qed.

Theorem rc_cs (u v : nat -> R) : pr u v * pr u v <= pr u u * pr v v.
Proof.
  pose proof (rc_pr_nonneg u). pose proof (rc_pr_nonneg v).
  destruct (Req_dec (pr v v) 0) as [Hv0 | Hv0].
  - destruct (Req_dec (pr u v) 0) as [H1 | H1].
    + rewrite H1, Hv0. nra.
    + exfalso. pose proof (rc_quad u v ((pr u u + 1) / (2 * pr u v))) as Hq.
      assert (E : 2 * ((pr u u + 1) / (2 * pr u v)) * pr u v = pr u u + 1) by (field; exact H1).
      rewrite E, Hv0, Rmult_0_r in Hq. lra.
  - assert (Hp : 0 < pr v v) by lra.
    pose proof (rc_quad u v (pr u v / pr v v)) as Hq.
    assert (E1 : 2 * (pr u v / pr v v) * pr u v = 2 * (pr u v * pr u v / pr v v)) by (field; lra).
    assert (E2 : pr u v / pr v v * (pr u v / pr v v) * pr v v = pr u v * pr u v / pr v v) by (field; lra).
    rewrite E1, E2 in Hq.
    assert (Hd : pr u v * pr u v / pr v v <= pr u u) by lra.
    assert (Heq : pr u v * pr u v = (pr u v * pr u v / pr v v) * pr v v) by (field; lra).
    rewrite Heq. apply Rmult_le_compat_r; lra.
Qed.

Lemma rc_amgm (u v : nat -> R) : 2 * pr u v <= pr u u + pr v v.
Proof. pose proof (rc_quad u v 1). lra. Qed.

Lemma rc_dot_is_pair (v : nat -> R) i : dt v i = pr v (e i).
Proof. reflexivity. Qed.

(* El centroide de Gibbs esta en la bola de las regiones: |g|^2 <= R_C^2. *)
Lemma rc_g_bound (R2 : R) (q : nat -> R) :
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) -> pr (g q) (g q) <= R2.
Proof.
  intro HR.
  pose proof (fel_mean_dot n d s e q (g q)) as Hm.
  assert (Hle : sum_f_R0 (fun i => w q i * dt (g q) i) n
                <= sum_f_R0 (fun i => ((pr (g q) (g q) + R2) / 2) * w q i) n).
  { apply mej_sum_le. intros i Hi.
    pose proof (rc_amgm (g q) (e i)) as H2. pose proof (HR i Hi).
    pose proof (fel_w_pos n d s e q i) as Hw.
    rewrite rc_dot_is_pair.
    assert (pr (g q) (e i) <= (pr (g q) (g q) + R2) / 2) by lra.
    rewrite (Rmult_comm ((pr (g q) (g q) + R2) / 2)).
    apply Rmult_le_compat_l; lra. }
  rewrite mej_sum_scal in Hle.
  rewrite (fel_w_sum n d s e q) in Hle. lra.
Qed.

Definition rc_Kv (K : nat -> nat -> R) (v : nat -> R) (j : nat) : R :=
  sum_f_R0 (fun k => K j k * v k) d.

Lemma rc_step_dot (K : nat -> nat -> R) (eta : R) (q : nat -> R) i :
  dt (fun j => fel_step n d s e K eta q j - q j) i = eta * pr (rc_Kv K (g q)) (e i).
Proof.
  unfold fel_dot, fel_pair, fel_step, rc_Kv. rewrite <- mej_sum_scal.
  apply mej_sum_ext. intros; ring.
Qed.

(* UN PASO de la recursion, bajo el umbral del paper: baja phi en
   eta (kappa - 2 eta |W|^2 R_C^2) |g|^2. *)
Theorem rc_step_descent (K : nat -> nat -> R) (eta kappa Wn2 R2 : R) (q : nat -> R) :
  0 < eta -> 0 <= Wn2 ->
  (forall v, fel_quad d K v <= - kappa * pr v v) ->
  (forall v, pr (rc_Kv K v) (rc_Kv K v) <= Wn2 * pr v v) ->
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  eta * eta * Wn2 * R2 * R2 <= / 4 ->
  phi (fel_step n d s e K eta q) <= phi q - eta * (kappa - 2 * eta * Wn2 * R2) * pr (g q) (g q).
Proof.
  intros Heta HW0 HK HW HR Hhalf.
  set (G := pr (g q) (g q)).
  assert (HG0 : 0 <= G) by apply rc_pr_nonneg.
  assert (HGR : G <= R2) by (apply rc_g_bound; exact HR).
  set (A := pr (rc_Kv K (g q)) (rc_Kv K (g q))).
  assert (HA0 : 0 <= A) by apply rc_pr_nonneg.
  assert (HAW : A <= Wn2 * G) by apply HW.
  assert (Hsq : forall i, (i <= n)%nat ->
            dt (fun j => fel_step n d s e K eta q j - q j) i *
            dt (fun j => fel_step n d s e K eta q j - q j) i <= eta * eta * Wn2 * R2 * G).
  { intros i Hi. rewrite rc_step_dot.
    pose proof (rc_cs (rc_Kv K (g q)) (e i)) as HCS. fold A in HCS.
    pose proof (rc_pr_nonneg (e i)) as He0. pose proof (HR i Hi) as HeR.
    assert (HAB : A * pr (e i) (e i) <= (Wn2 * G) * R2) by (apply Rmult_le_compat; lra).
    set (X := pr (rc_Kv K (g q)) (e i)) in *.
    assert (Hee : 0 <= eta * eta) by nra.
    assert (H3 : eta * eta * (X * X) <= eta * eta * (Wn2 * G * R2))
      by (apply Rmult_le_compat_l; lra).
    replace (eta * X * (eta * X)) with (eta * eta * (X * X)) by ring.
    replace (eta * eta * Wn2 * R2 * G) with (eta * eta * (Wn2 * G * R2)) by ring. exact H3. }
  assert (HR0 : 0 <= R2).
  { pose proof (rc_pr_nonneg (e 0%nat)). pose proof (HR 0%nat (Nat.le_0_l n)). lra. }
  apply (Rle_trans _ (phi q - eta * kappa * G + 2 * (eta * eta * Wn2 * R2 * G))).
  - apply fel_dissipative_step.
    + lra.
    + apply HK.
    + intros i Hi. pose proof (Hsq i Hi) as H.
      assert (Hc : eta * eta * Wn2 * R2 * G <= eta * eta * Wn2 * R2 * R2).
      { apply Rmult_le_compat_l; [| exact HGR].
        assert (0 <= eta * eta) by nra. assert (0 <= eta * eta * Wn2) by (apply Rmult_le_pos; lra).
        apply Rmult_le_pos; lra. }
      set (y := dt (fun j => fel_step n d s e K eta q j - q j) i) in *. nra.
    + exact Hsq.
  - assert (E : phi q - eta * kappa * G + 2 * (eta * eta * Wn2 * R2 * G)
                = phi q - eta * (kappa - 2 * eta * Wn2 * R2) * G) by ring.
    rewrite E. lra.
Qed.

(* ADMISIBILIDAD, la hipotesis del paper (0 en el interior de conv{C_i}) en forma
   cuantitativa: la bola de radio rho alrededor del origen esta hecha de
   combinaciones convexas de las regiones. *)
Definition rc_adm (rho : R) : Prop :=
  forall x : nat -> R, pr x x <= rho * rho ->
  exists lam : nat -> R, (forall i, (i <= n)%nat -> 0 <= lam i) /\ sum_f_R0 lam n = 1 /\
    (forall j, (j <= d)%nat -> x j = sum_f_R0 (fun i => lam i * e i j) n).

(* Cota de soporte: toda direccion u ve alguna region a altura >= rho |u|. *)
Lemma rc_support (rho : R) (u : nat -> R) :
  0 <= rho -> rc_adm rho -> exists i, (i <= n)%nat /\ rho * sqrt (pr u u) <= dt u i.
Proof.
  intros Hrho Hadm.
  pose proof (rc_pr_nonneg u) as Hu0.
  destruct (Req_dec (pr u u) 0) as [Hz | Hz].
  - exists 0%nat. split; [lia |]. rewrite Hz, sqrt_0, Rmult_0_r.
    pose proof (rc_cs u (e 0%nat)) as H. rewrite Hz, Rmult_0_l in H. rewrite rc_dot_is_pair.
    assert (pr u (e 0%nat) = 0) by nra. lra.
  - set (N := sqrt (pr u u)).
    assert (HN : 0 < N) by (apply sqrt_lt_R0; lra).
    assert (HNN : N * N = pr u u) by (apply sqrt_sqrt; lra).
    set (x := fun j => (rho / N) * u j).
    assert (Hxx : pr x x = rho * rho).
    { unfold x, fel_pair.
      rewrite (mej_sum_ext _ (fun j => (rho / N * (rho / N)) * (u j * u j))) by (intros; ring).
      rewrite mej_sum_scal. change (sum_f_R0 (fun j => u j * u j) d) with (pr u u).
      rewrite <- HNN. field. lra. }
    destruct (Hadm x (Req_le _ _ Hxx)) as [lam [Hl [Hs Hx]]].
    assert (Hux : pr u x = rho * N).
    { unfold x, fel_pair.
      rewrite (mej_sum_ext _ (fun j => (rho / N) * (u j * u j))) by (intros; ring).
      rewrite mej_sum_scal. change (sum_f_R0 (fun j => u j * u j) d) with (pr u u).
      rewrite <- HNN. field. lra. }
    assert (Hux2 : pr u x = sum_f_R0 (fun i => lam i * dt u i) n).
    { unfold fel_pair.
      rewrite (mej_sum_ext (fun j => u j * x j) (fun j => sum_f_R0 (fun i => u j * (lam i * e i j)) n)).
      2:{ intros j Hj. rewrite (Hx j Hj). rewrite <- mej_sum_scal. reflexivity. }
      rewrite mej_sum_swap. apply mej_sum_ext. intros i Hi. unfold fel_dot.
      rewrite <- mej_sum_scal. apply mej_sum_ext. intros; ring. }
    destruct (rc_finite_dec (dt u) (rho * N) n) as [Hex | Hall]; [exact Hex |].
    exfalso. destruct (rc_weighted_strict lam (dt u) (rho * N) n Hl Hall) as [_ H2].
    rewrite Hs in H2. specialize (H2 Rlt_0_1).
    rewrite (mej_sum_ext _ (fun i => (rho * N) * lam i + (-1) * (lam i * dt u i))) in H2 by (intros; ring).
    rewrite mej_sum_add, !mej_sum_scal, Hs, <- Hux2, Hux in H2. lra.
Qed.

(* Coercividad: phi(q) - phi(q_star) >= ln w_i(q_star) + <q - q_star, C_i> para cada region. *)
Lemma rc_coercive (qs q : nat -> R) (i : nat) :
  (i <= n)%nat -> ln (w qs i) + dt (fun j => q j - qs j) i <= phi q - phi qs.
Proof.
  intro Hi. set (x := dt (fun j => q j - qs j)).
  set (S := sum_f_R0 (fun k => w qs k * exp (x k)) n).
  assert (HS : 0 < S) by (apply mej_sum_pos; intros; apply Rmult_lt_0_compat; [apply fel_w_pos | apply exp_pos]).
  assert (Hterm : w qs i * exp (x i) <= S).
  { apply (rc_sum_ge_term (fun k => w qs k * exp (x k))); [| exact Hi].
    intros; left; apply Rmult_lt_0_compat; [apply fel_w_pos | apply exp_pos]. }
  pose proof (fel_w_pos n d s e qs i) as Hw.
  assert (Hln : ln (w qs i * exp (x i)) <= ln S)
    by (apply fel_ln_le; [apply Rmult_lt_0_compat; [exact Hw | apply exp_pos] | exact Hterm]).
  rewrite ln_mult, ln_exp in Hln by (try exact Hw; apply exp_pos).
  unfold fel_phi. rewrite (fel_Z_shift n d s e qs q). fold x. fold S.
  pose proof (mej_Z_pos n (mej_logit d s e qs)) as HZ.
  rewrite ln_mult by lra. lra.
Qed.

Lemma rc_w_shift (qs q : nat -> R) (i : nat) :
  w q i = w qs i * exp (dt (fun j => q j - qs j) i) /
          sum_f_R0 (fun k => w qs k * exp (dt (fun j => q j - qs j) k)) n.
Proof.
  set (S := sum_f_R0 (fun k => w qs k * exp (dt (fun j => q j - qs j) k)) n).
  assert (HS : 0 < S) by (apply mej_sum_pos; intros; apply Rmult_lt_0_compat; [apply fel_w_pos | apply exp_pos]).
  pose proof (mej_Z_pos n (mej_logit d s e qs)) as HZ.
  unfold fel_w at 1, mej_w. rewrite (fel_Z_shift n d s e qs q). fold S.
  rewrite (fel_logit_shift d s e qs q i), exp_plus.
  unfold fel_w, mej_w. field. split; lra.
Qed.

Lemma rc_pair_zero (u v : nat -> R) : (forall j, (j <= d)%nat -> v j = 0) -> pr u v = 0.
Proof.
  intro H. unfold fel_pair.
  rewrite (mej_sum_ext _ (fun j => 0 * 0)) by (intros j Hj; rewrite H by exact Hj; ring).
  rewrite (mej_sum_scal 0 (fun _ => 0)). ring.
Qed.

(* MONOTONIA FUERTE en la region donde las valencias relativas estan acotadas por L:
   <q - q_star, g(q)> >= e^(-2L) w_min rho^2 |q - q_star|^2. Sin derivadas: es la
   desigualdad de la unicidad, x(e^x - 1) >= 0, hecha cuantitativa. *)
Theorem rc_strong_mono (qs q : nat -> R) (L rho : R) :
  (forall j, (j <= d)%nat -> g qs j = 0) -> 0 <= L -> 0 <= rho -> rc_adm rho ->
  (forall i, (i <= n)%nat -> Rabs (dt (fun j => q j - qs j) i) <= L) ->
  exp (- L) * exp (- L) * rc_min (w qs) n * (rho * rho) *
    pr (fun j => q j - qs j) (fun j => q j - qs j)
  <= pr (fun j => q j - qs j) (g q).
Proof.
  intros Hqs HL Hrho Hadm HxL.
  set (u := fun j => q j - qs j).
  set (x := dt u).
  set (S := sum_f_R0 (fun k => w qs k * exp (x k)) n).
  assert (HS : 0 < S) by (apply mej_sum_pos; intros; apply Rmult_lt_0_compat; [apply fel_w_pos | apply exp_pos]).
  set (Y := sum_f_R0 (fun k => w qs k * (x k * (exp (x k) - 1))) n).
  (* <u, g(q)> = Y / S *)
  assert (H1 : pr u (g q) = Y / S).
  { rewrite <- (fel_mean_dot n d s e q u).
    rewrite (mej_sum_ext _ (fun k => / S * (w qs k * exp (x k) * x k))).
    2:{ intros k Hk. rewrite (rc_w_shift qs q k). fold u. fold x. fold S. unfold Rdiv. ring. }
    rewrite mej_sum_scal.
    assert (H0 : sum_f_R0 (fun k => w qs k * x k) n = 0).
    { unfold x. rewrite (fel_mean_dot n d s e qs u). apply rc_pair_zero. exact Hqs. }
    assert (E : sum_f_R0 (fun k => w qs k * exp (x k) * x k) n
                = Y + sum_f_R0 (fun k => w qs k * x k) n).
    { unfold Y. rewrite <- mej_sum_add. apply mej_sum_ext. intros; ring. }
    rewrite E, H0. unfold Rdiv. ring. }
  (* Y >= e^(-L) w_min rho^2 |u|^2 *)
  destruct (rc_support rho u Hrho Hadm) as [i0 [Hi0 Hsup]].
  fold x in Hsup.
  assert (Huu0 : 0 <= pr u u) by apply rc_pr_nonneg.
  assert (Hsq : rho * rho * pr u u <= x i0 * x i0).
  { pose proof (sqrt_sqrt (pr u u) Huu0) as Hs.
    pose proof (sqrt_pos (pr u u)) as Hs0.
    assert (0 <= rho * sqrt (pr u u)) by (apply Rmult_le_pos; lra).
    assert (rho * sqrt (pr u u) * (rho * sqrt (pr u u)) <= x i0 * x i0) by (apply Rmult_le_compat; lra).
    assert (E : rho * sqrt (pr u u) * (rho * sqrt (pr u u)) = rho * rho * (sqrt (pr u u) * sqrt (pr u u))) by ring.
    rewrite Hs in E. lra. }
  pose proof (exp_pos (- L)) as HeL.
  assert (Hwmin : 0 < rc_min (w qs) n) by (apply rc_min_pos; intros; apply fel_w_pos).
  assert (HY : exp (- L) * rc_min (w qs) n * (rho * rho * pr u u) <= Y).
  { apply (Rle_trans _ (w qs i0 * (exp (- L) * (x i0 * x i0)))).
    - pose proof (rc_min_le (w qs) n i0 Hi0) as Hm.
      assert (0 <= rho * rho * pr u u) by (apply Rmult_le_pos; [nra | lra]).
      assert (A1 : rc_min (w qs) n * (rho * rho * pr u u) <= w qs i0 * (x i0 * x i0))
        by (apply Rmult_le_compat; lra).
      assert (A2 : exp (- L) * (rc_min (w qs) n * (rho * rho * pr u u))
                   <= exp (- L) * (w qs i0 * (x i0 * x i0))) by (apply Rmult_le_compat_l; lra).
      replace (exp (- L) * rc_min (w qs) n * (rho * rho * pr u u))
        with (exp (- L) * (rc_min (w qs) n * (rho * rho * pr u u))) by ring.
      replace (w qs i0 * (exp (- L) * (x i0 * x i0))) with (exp (- L) * (w qs i0 * (x i0 * x i0))) by ring.
      exact A2.
    - apply (Rle_trans _ (w qs i0 * (x i0 * (exp (x i0) - 1)))).
      + apply Rmult_le_compat_l; [left; apply fel_w_pos |]. apply rc_xexp; [exact HL | apply HxL; exact Hi0].
      + apply (rc_sum_ge_term (fun k => w qs k * (x k * (exp (x k) - 1)))); [| exact Hi0].
        intros k Hk. apply Rmult_le_pos; [left; apply fel_w_pos |].
        pose proof (rc_xexp (x k) L HL (HxL k Hk)).
        assert (0 <= exp (- L) * (x k * x k)) by (apply Rmult_le_pos; nra). lra. }
  (* S <= e^L *)
  assert (HSL : S <= exp L).
  { apply (Rle_trans _ (sum_f_R0 (fun k => exp L * w qs k) n)).
    - apply mej_sum_le. intros k Hk. rewrite Rmult_comm. apply Rmult_le_compat_r; [left; apply fel_w_pos |].
      apply rc_exp_mono. pose proof (HxL k Hk) as Hb. pose proof (Rle_abs (x k)) as Hr. change (Rabs (x k) <= L) in Hb. lra.
    - rewrite mej_sum_scal, (fel_w_sum n d s e qs). lra. }
  assert (HY0 : 0 <= Y).
  { assert (0 <= rho * rho) by nra.
    assert (0 <= rho * rho * pr u u) by (apply Rmult_le_pos; lra).
    assert (0 <= exp (- L) * rc_min (w qs) n) by (apply Rmult_le_pos; lra).
    assert (0 <= exp (- L) * rc_min (w qs) n * (rho * rho * pr u u)) by (apply Rmult_le_pos; lra).
    lra. }
  rewrite H1.
  assert (Hinv : exp (- L) <= / S).
  { rewrite exp_Ropp. apply Rinv_le_contravar; [exact HS | exact HSL]. }
  assert (HYS : exp (- L) * Y <= Y / S).
  { unfold Rdiv. rewrite Rmult_comm. apply Rmult_le_compat_l; [exact HY0 | exact Hinv]. }
  assert (Hc : exp (- L) * (exp (- L) * rc_min (w qs) n * (rho * rho * pr u u)) <= exp (- L) * Y)
    by (apply Rmult_le_compat_l; lra).
  replace (exp (- L) * exp (- L) * rc_min (w qs) n * (rho * rho) * pr u u)
    with (exp (- L) * (exp (- L) * rc_min (w qs) n * (rho * rho * pr u u))) by ring.
  lra.
Qed.

Lemma rc_pair_flip (q qs v : nat -> R) :
  pr (fun j => qs j - q j) v = - pr (fun j => q j - qs j) v.
Proof.
  unfold fel_pair. rewrite <- (Rmult_1_l (sum_f_R0 _ d)) at 1.
  rewrite (mej_sum_ext _ (fun j => (-1) * ((q j - qs j) * v j))) by (intros; ring).
  rewrite mej_sum_scal. ring.
Qed.

(* PROPOSICION 24(i), RECURSION: bajo el umbral del paper, con regiones admisibles y un
   equilibrio q_star, la orbita converge a q_star EXPONENCIALMENTE:
   |q_t - q_star|^2 <= A r^t con 0 <= r < 1. Sin compacidad, sin limite: las constantes
   son explicitas (ver la prueba). *)
Theorem rc_recursion_converges (K : nat -> nat -> R) (eta kappa Wn2 R2 rho : R) (q0 qs : nat -> R) :
  0 < eta -> 0 <= Wn2 ->
  (forall v, fel_quad d K v <= - kappa * pr v v) ->
  (forall v, pr (rc_Kv K v) (rc_Kv K v) <= Wn2 * pr v v) ->
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  eta * eta * Wn2 * R2 * R2 <= / 4 ->
  2 * eta * Wn2 * R2 < kappa ->
  0 < rho -> rc_adm rho ->
  (forall j, (j <= d)%nat -> g qs j = 0) ->
  exists r A, 0 <= r < 1 /\ 0 <= A /\
    forall t, pr (fun j => fel_orbit n d s e K eta q0 t j - qs j)
                 (fun j => fel_orbit n d s e K eta q0 t j - qs j) <= A * r ^ t.
Proof.
  intros Heta HW0 HK HW HR Hhalf Hgap Hrho Hadm Hqs.
  set (orb := fel_orbit n d s e K eta q0).
  set (c1 := eta * (kappa - 2 * eta * Wn2 * R2)).
  assert (Hc1 : 0 < c1) by (apply Rmult_lt_0_compat; lra).
  set (wm := rc_min (w qs) n).
  assert (Hwm : 0 < wm) by (apply rc_min_pos; intros; apply fel_w_pos).
  set (E0 := phi q0 - phi qs).
  set (D := (E0 - ln wm) / rho).
  set (L := D * sqrt R2).
  set (cm := exp (- L) * exp (- L) * wm * (rho * rho)).
  assert (HR0 : 0 <= R2).
  { pose proof (rc_pr_nonneg (e 0%nat)). pose proof (HR 0%nat (Nat.le_0_l n)). lra. }
  set (G := fun t => pr (g (orb t)) (g (orb t))).
  set (Ph := fun t => phi (orb t) - phi qs).
  assert (HG0 : forall t, 0 <= G t) by (intro; apply rc_pr_nonneg).
  assert (Hdesc : forall t, Ph (S t) <= Ph t - c1 * G t).
  { intro t. unfold Ph, G, c1. change (orb (S t)) with (fel_step n d s e K eta (orb t)).
    pose proof (rc_step_descent K eta kappa Wn2 R2 (orb t) Heta HW0 HK HW HR Hhalf). lra. }
  assert (Hmin : forall t, 0 <= Ph t).
  { intro t. unfold Ph. pose proof (fel_equilibrium_is_global_min n d s e qs (orb t) Hqs). lra. }
  assert (Hmono : forall t, Ph t <= E0).
  { induction t as [| t IH].
    - unfold Ph, E0. change (orb O) with q0. lra.
    - pose proof (Hdesc t). pose proof (HG0 t).
      assert (0 <= c1 * G t) by (apply Rmult_le_pos; lra). lra. }
  (* the orbit stays in the ball |q - q_star| <= D *)
  assert (Hball : forall t, sqrt (pr (fun j => orb t j - qs j) (fun j => orb t j - qs j)) <= D).
  { intro t. set (u := fun j => orb t j - qs j).
    destruct (rc_support rho u (Rlt_le _ _ Hrho) Hadm) as [i0 [Hi0 Hs]].
    pose proof (rc_coercive qs (orb t) i0 Hi0) as Hc. fold u in Hc.
    assert (Hl : ln wm <= ln (w qs i0)).
    { apply fel_ln_le; [exact Hwm | apply rc_min_le; exact Hi0]. }
    pose proof (Hmono t) as Hm. unfold Ph in Hm.
    assert (Hk : rho * sqrt (pr u u) <= E0 - ln wm) by lra.
    unfold D. apply (Rmult_le_reg_l rho); [exact Hrho |].
    replace (rho * ((E0 - ln wm) / rho)) with (E0 - ln wm) by (field; lra). exact Hk. }
  assert (HD0 : 0 <= D).
  { pose proof (Hball O). pose proof (sqrt_pos (pr (fun j => orb O j - qs j) (fun j => orb O j - qs j))). lra. }
  assert (HL0 : 0 <= L) by (apply Rmult_le_pos; [exact HD0 | apply sqrt_pos]).
  assert (HxL : forall t i, (i <= n)%nat -> Rabs (dt (fun j => orb t j - qs j) i) <= L).
  { intros t i Hi. set (u := fun j => orb t j - qs j).
    pose proof (rc_cs u (e i)) as HCS. rewrite <- rc_dot_is_pair in HCS.
    pose proof (Hball t) as Hb. fold u in Hb.
    pose proof (rc_pr_nonneg u) as Hu0. pose proof (rc_pr_nonneg (e i)) as He0.
    assert (Huu : pr u u <= D * D).
    { rewrite <- (sqrt_sqrt (pr u u) Hu0). pose proof (sqrt_pos (pr u u)).
      apply Rmult_le_compat; lra. }
    assert (HLL : L * L = D * D * R2).
    { unfold L. replace (D * sqrt R2 * (D * sqrt R2)) with (D * D * (sqrt R2 * sqrt R2)) by ring.
      rewrite sqrt_sqrt by exact HR0. ring. }
    assert (Hx2 : dt u i * dt u i <= L * L).
    { rewrite HLL. apply (Rle_trans _ _ _ HCS). apply Rmult_le_compat; [exact Hu0 | exact He0 | exact Huu | apply HR; exact Hi]. }
    set (y := dt u i) in *. destruct (Rle_lt_dec 0 y) as [Hy | Hy].
    - rewrite Rabs_right by lra. nra.
    - rewrite Rabs_left by lra. nra. }
  assert (Hcm : 0 < cm).
  { unfold cm. assert (0 < rho * rho) by (apply Rmult_lt_0_compat; lra).
    repeat apply Rmult_lt_0_compat; try apply exp_pos; lra. }
  (* the key inequalities: cm Ph_t <= G_t and cm^2 |delta_t|^2 <= G_t *)
  assert (Hkey : forall t, cm * Ph t <= G t /\
                   cm * cm * pr (fun j => orb t j - qs j) (fun j => orb t j - qs j) <= G t).
  { intro t. set (u := fun j => orb t j - qs j).
    set (M := pr u (g (orb t))). set (Pq := pr u u).
    assert (HSM : cm * Pq <= M).
    { unfold cm, Pq, M, u. apply rc_strong_mono; [exact Hqs | exact HL0 | lra | exact Hadm |].
      intros i Hi. apply HxL. exact Hi. }
    assert (HE : Ph t <= M).
    { unfold Ph, M. pose proof (fel_ascent n d s e (orb t) qs) as Ha.
      rewrite rc_pair_flip in Ha. fold u in Ha. lra. }
    pose proof (rc_cs u (g (orb t))) as HCS. fold M Pq in HCS.
    pose proof (rc_pr_nonneg u) as HP0. fold Pq in HP0.
    pose proof (HG0 t) as HGt. unfold G in HGt |- *.
    set (Gt := pr (g (orb t)) (g (orb t))) in *.
    pose proof (Hmin t) as HPh.
    assert (HM0 : 0 <= M) by (apply (Rle_trans _ (cm * Pq)); [apply Rmult_le_pos; lra | exact HSM]).
    assert (HcM : cm * M <= Gt).
    { destruct (Rle_lt_or_eq_dec _ _ HM0) as [HMp | HMz].
      - assert (A1 : cm * (M * M) <= cm * (Pq * Gt)) by (apply Rmult_le_compat_l; lra).
        assert (A2 : cm * Pq * Gt <= M * Gt) by (apply Rmult_le_compat_r; lra).
        apply (Rmult_le_reg_r M); [exact HMp |].
        replace (cm * M * M) with (cm * (M * M)) by ring.
        replace (Gt * M) with (M * Gt) by ring.
        replace (cm * (Pq * Gt)) with (cm * Pq * Gt) in A1 by ring. lra.
      - rewrite <- HMz. lra. }
    split.
    - assert (cm * Ph t <= cm * M) by (apply Rmult_le_compat_l; lra). lra.
    - assert (cm * (cm * Pq) <= cm * M) by (apply Rmult_le_compat_l; lra).
      replace (cm * cm * Pq) with (cm * (cm * Pq)) by ring. lra. }
  set (r := Rmax 0 (1 - cm * c1)).
  assert (Hr0 : 0 <= r) by apply Rmax_l.
  assert (Hr1 : r < 1).
  { apply Rmax_lub_lt; [lra |]. assert (0 < cm * c1) by (apply Rmult_lt_0_compat; lra). lra. }
  assert (Hcontr : forall t, Ph (S t) <= r * Ph t).
  { intro t. pose proof (Hdesc t). destruct (Hkey t) as [Hk _].
    assert (c1 * (cm * Ph t) <= c1 * G t) by (apply Rmult_le_compat_l; lra).
    assert (1 - cm * c1 <= r) by apply Rmax_r.
    assert ((1 - cm * c1) * Ph t <= r * Ph t) by (apply Rmult_le_compat_r; [apply Hmin | lra]).
    replace (c1 * (cm * Ph t)) with (cm * c1 * Ph t) in * by ring. lra. }
  assert (Hgeo : forall t, Ph t <= r ^ t * E0).
  { induction t as [| t IH].
    - unfold Ph, E0. change (orb O) with q0. lra.
    - simpl. pose proof (Hcontr t).
      assert (r * Ph t <= r * (r ^ t * E0)) by (apply Rmult_le_compat_l; lra). lra. }
  exists r, (E0 / (c1 * (cm * cm))). split; [lra | split].
  - unfold Rdiv. apply Rmult_le_pos.
    + pose proof (Hmin O) as H0. unfold Ph in H0. change (orb O) with q0 in H0. unfold E0. lra.
    + left. apply Rinv_0_lt_compat. apply Rmult_lt_0_compat; [lra | apply Rmult_lt_0_compat; lra].
  - intro t. fold orb.
    destruct (Hkey t) as [_ Hk2].
    pose proof (Hdesc t). pose proof (Hmin (S t)).
    assert (HGt : c1 * G t <= r ^ t * E0) by (pose proof (Hgeo t); lra).
    assert (Hcc : 0 < c1 * (cm * cm)) by (apply Rmult_lt_0_compat; [lra | apply Rmult_lt_0_compat; lra]).
    apply (Rmult_le_reg_l (c1 * (cm * cm))); [exact Hcc |].
    replace (c1 * (cm * cm) * (E0 / (c1 * (cm * cm)) * r ^ t)) with (r ^ t * E0) by (field; lra).
    assert (c1 * (cm * cm * pr (fun j => orb t j - qs j) (fun j => orb t j - qs j)) <= c1 * G t)
      by (apply Rmult_le_compat_l; lra).
    replace (c1 * (cm * cm) * pr (fun j => orb t j - qs j) (fun j => orb t j - qs j))
      with (c1 * (cm * cm * pr (fun j => orb t j - qs j) (fun j => orb t j - qs j))) by ring.
    lra.
Qed.

(* Y por lo tanto converge: para todo eps > 0 la orbita queda eventualmente a distancia^2 < eps. *)
Corollary rc_recursion_limit (K : nat -> nat -> R) (eta kappa Wn2 R2 rho : R) (q0 qs : nat -> R) :
  0 < eta -> 0 <= Wn2 ->
  (forall v, fel_quad d K v <= - kappa * pr v v) ->
  (forall v, pr (rc_Kv K v) (rc_Kv K v) <= Wn2 * pr v v) ->
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  eta * eta * Wn2 * R2 * R2 <= / 4 ->
  2 * eta * Wn2 * R2 < kappa ->
  0 < rho -> rc_adm rho ->
  (forall j, (j <= d)%nat -> g qs j = 0) ->
  forall eps, 0 < eps -> exists N, forall t, (N <= t)%nat ->
    pr (fun j => fel_orbit n d s e K eta q0 t j - qs j)
       (fun j => fel_orbit n d s e K eta q0 t j - qs j) < eps.
Proof.
  intros Heta HW0 HK HW HR Hhalf Hgap Hrho Hadm Hqs eps Heps.
  destruct (rc_recursion_converges K eta kappa Wn2 R2 rho q0 qs Heta HW0 HK HW HR Hhalf Hgap Hrho Hadm Hqs)
    as [r [A [[Hr0 Hr1] [HA Hb]]]].
  assert (Hra : Rabs r < 1) by (rewrite Rabs_right; lra).
  destruct (pow_lt_1_zero r Hra (eps / (A + 1))) as [N HN].
  { apply Rdiv_lt_0_compat; lra. }
  exists N. intros t Ht. specialize (HN t Ht). rewrite Rabs_right in HN by (apply Rle_ge, pow_le; lra).
  apply (Rle_lt_trans _ _ _ (Hb t)).
  apply (Rle_lt_trans _ ((A + 1) * r ^ t)).
  - apply Rmult_le_compat_r; [apply pow_le; lra | lra].
  - apply (Rmult_lt_reg_l (/ (A + 1))); [apply Rinv_0_lt_compat; lra |].
    replace (/ (A + 1) * ((A + 1) * r ^ t)) with (r ^ t) by (field; lra).
    replace (/ (A + 1) * eps) with (eps / (A + 1)) by (unfold Rdiv; ring). exact HN.
Qed.

(* ===== EN EL ESTADO p (Definicion 2): consulta q = W_q p / T, conducta b = W_v g. ===== *)

Definition rc_mat (A B : nat -> nat -> R) (j k : nat) : R := sum_f_R0 (fun l => A j l * B l k) d.
Definition rc_qof (Wq : nat -> nat -> R) (T : R) (p : nat -> R) (j : nat) : R :=
  sum_f_R0 (fun l => Wq j l * p l) d / T.

Fixpoint rc_porb (Wq Wv : nat -> nat -> R) (T eta : R) (p0 : nat -> R) (t : nat) : nat -> R :=
  match t with
  | O => p0
  | S t' => fun j => rc_porb Wq Wv T eta p0 t' j +
                     eta * sum_f_R0 (fun k => Wv j k * g (rc_qof Wq T (rc_porb Wq Wv T eta p0 t')) k) d
  end.

(* El campo de atencion solo lee las coordenadas 0..d de la consulta. *)
Lemma rc_g_local (q q' : nat -> R) :
  (forall j, (j <= d)%nat -> q j = q' j) -> forall k, g q k = g q' k.
Proof.
  intros H k.
  assert (Hl : forall i, mej_logit d s e q i = mej_logit d s e q' i).
  { intro i. unfold mej_logit. f_equal. apply mej_sum_ext. intros j Hj. rewrite H by exact Hj. reflexivity. }
  assert (HZ : mej_Z n (mej_logit d s e q) = mej_Z n (mej_logit d s e q')).
  { unfold mej_Z. apply mej_sum_ext. intros i _. rewrite Hl. reflexivity. }
  unfold fel_g. apply mej_sum_ext. intros i _. unfold fel_w, mej_w. rewrite HZ, Hl. reflexivity.
Qed.

(* La consulta de la orbita del estado ES la orbita de la consulta, con el lazo K = W_q W_v y
   el paso eta/T: el lazo consulta-valor del paper. *)
Lemma rc_query_orbit (Wq Wv : nat -> nat -> R) (T eta : R) (p0 : nat -> R) :
  0 < T -> forall t j, (j <= d)%nat ->
  rc_qof Wq T (rc_porb Wq Wv T eta p0 t) j =
  fel_orbit n d s e (rc_mat Wq Wv) (eta / T) (rc_qof Wq T p0) t j.
Proof.
  intros HT t. induction t as [| t IH]; intros j Hj.
  - reflexivity.
  - change (fel_orbit n d s e (rc_mat Wq Wv) (eta / T) (rc_qof Wq T p0) (S t) j)
      with (fel_step n d s e (rc_mat Wq Wv) (eta / T) (fel_orbit n d s e (rc_mat Wq Wv) (eta / T) (rc_qof Wq T p0) t) j).
    unfold fel_step. rewrite <- (IH j Hj).
    set (P := rc_porb Wq Wv T eta p0 t).
    assert (Hg : forall k, g (fel_orbit n d s e (rc_mat Wq Wv) (eta / T) (rc_qof Wq T p0) t) k
                           = g (rc_qof Wq T P) k).
    { apply rc_g_local. intros l Hl. symmetry. apply IH. exact Hl. }
    rewrite (mej_sum_ext (fun k => rc_mat Wq Wv j k * g (fel_orbit n d s e (rc_mat Wq Wv) (eta / T) (rc_qof Wq T p0) t) k)
                         (fun k => rc_mat Wq Wv j k * g (rc_qof Wq T P) k))
      by (intros k _; rewrite Hg; reflexivity).
    set (G := g (rc_qof Wq T P)).
    unfold rc_qof. simpl rc_porb. fold P.
    rewrite (mej_sum_ext (fun l => Wq j l * (P l + eta * sum_f_R0 (fun k => Wv l k * G k) d))
                         (fun l => Wq j l * P l + eta * sum_f_R0 (fun k => Wq j l * (Wv l k * G k)) d)).
    2:{ intros l _. rewrite <- mej_sum_scal. rewrite Rmult_plus_distr_l. f_equal.
        rewrite <- mej_sum_scal. rewrite <- mej_sum_scal. apply mej_sum_ext. intros; ring. }
    rewrite mej_sum_add, mej_sum_scal, mej_sum_swap.
    unfold rc_mat.
    rewrite (mej_sum_ext (fun k => sum_f_R0 (fun l => Wq j l * Wv l k) d * G k)
                         (fun k => sum_f_R0 (fun l => Wq j l * (Wv l k * G k)) d)).
    2:{ intros k _. rewrite Rmult_comm, <- mej_sum_scal. apply mej_sum_ext. intros; ring. }
    field. lra.
Qed.

(* Frobenius: |M v|^2 <= (sum M_jk^2) |v|^2, de modo que toda matriz tiene una cota de operador. *)
Lemma rc_frobenius (M : nat -> nat -> R) (v : nat -> R) :
  pr (rc_Kv M v) (rc_Kv M v) <= sum_f_R0 (fun j => pr (M j) (M j)) d * pr v v.
Proof.
  unfold fel_pair at 1. rewrite Rmult_comm, <- mej_sum_scal.
  apply mej_sum_le. intros j _. unfold rc_Kv.
  change (sum_f_R0 (fun k => M j k * v k) d) with (pr (M j) v).
  pose proof (rc_cs (M j) v). lra.
Qed.

(* PROPOSICION 24(i) EN EL ESTADO: p_{t+1} = p_t + eta W_v <C>_w, consulta W_q p_t / T, con
   W_q invertible (inversa a izquierda Mi), lazo W_qv = W_q W_v con
   v^T W_qv v <= -kappa |v|^2 y |W_qv v| <= |W_qv| |v|, regiones admisibles y un
   equilibrio p_star: bajo el umbral del paper, |p_t - p_star|^2 <= A r^t con r < 1. *)
Theorem proposicion24_i_recursion (Wq Wv Mi : nat -> nat -> R) (T eta kappa Wn2 R2 rho : R)
    (p0 ps : nat -> R) :
  0 < T -> 0 < eta -> 0 <= Wn2 ->
  (forall x j, (j <= d)%nat -> sum_f_R0 (fun l => Mi j l * sum_f_R0 (fun k => Wq l k * x k) d) d = x j) ->
  (forall v, fel_quad d (rc_mat Wq Wv) v <= - kappa * pr v v) ->
  (forall v, pr (rc_Kv (rc_mat Wq Wv) v) (rc_Kv (rc_mat Wq Wv) v) <= Wn2 * pr v v) ->
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  (eta / T) * (eta / T) * Wn2 * R2 * R2 <= / 4 ->
  2 * (eta / T) * Wn2 * R2 < kappa ->
  0 < rho -> rc_adm rho ->
  (forall j, (j <= d)%nat -> g (rc_qof Wq T ps) j = 0) ->
  exists r A, 0 <= r < 1 /\ 0 <= A /\
    forall t, pr (fun j => rc_porb Wq Wv T eta p0 t j - ps j)
                 (fun j => rc_porb Wq Wv T eta p0 t j - ps j) <= A * r ^ t.
Proof.
  intros HT Heta HW0 HMi HK HW HR Hhalf Hgap Hrho Hadm Hps.
  assert (Heta' : 0 < eta / T) by (apply Rdiv_lt_0_compat; lra).
  destruct (rc_recursion_converges (rc_mat Wq Wv) (eta / T) kappa Wn2 R2 rho
              (rc_qof Wq T p0) (rc_qof Wq T ps) Heta' HW0 HK HW HR Hhalf Hgap Hrho Hadm Hps)
    as [r [A [Hr [HA Hb]]]].
  set (F := sum_f_R0 (fun j => pr (Mi j) (Mi j)) d).
  assert (HF : 0 <= F) by (apply rc_sum_nonneg; intros; apply rc_pr_nonneg).
  exists r, (T * T * F * A). split; [exact Hr | split].
  - apply Rmult_le_pos; [apply Rmult_le_pos; [nra | exact HF] | exact HA].
  - intro t.
    set (P := rc_porb Wq Wv T eta p0 t).
    set (dq := fun l => fel_orbit n d s e (rc_mat Wq Wv) (eta / T) (rc_qof Wq T p0) t l - rc_qof Wq T ps l).
    (* p_t - p_star = T Mi (q_t - q_star) *)
    assert (Hrep : forall j, (j <= d)%nat -> P j - ps j = T * rc_Kv Mi dq j).
    { intros j Hj.
      rewrite <- (HMi (fun k => P k - ps k) j Hj).
      unfold rc_Kv. rewrite <- mej_sum_scal. apply mej_sum_ext. intros l Hl.
      unfold dq. pose proof (rc_query_orbit Wq Wv T eta p0 HT t l Hl) as Hq. fold P in Hq. rewrite <- Hq.
      unfold rc_qof.
      rewrite (mej_sum_ext (fun k => Wq l k * (P k - ps k)) (fun k => Wq l k * P k + (-1) * (Wq l k * ps k)))
        by (intros; ring).
      rewrite mej_sum_add, mej_sum_scal. field. lra. }
    assert (Hpp : pr (fun j => P j - ps j) (fun j => P j - ps j) = T * T * pr (rc_Kv Mi dq) (rc_Kv Mi dq)).
    { unfold fel_pair at 1. rewrite (mej_sum_ext _ (fun j => T * T * (rc_Kv Mi dq j * rc_Kv Mi dq j))).
      - rewrite mej_sum_scal. reflexivity.
      - intros j Hj. rewrite (Hrep j Hj). ring. }
    rewrite Hpp.
    pose proof (rc_frobenius Mi dq) as Hfr. fold F in Hfr.
    pose proof (Hb t) as Hbt. fold dq in Hbt.
    assert (HTT : 0 <= T * T) by nra.
    assert (H1 : T * T * pr (rc_Kv Mi dq) (rc_Kv Mi dq) <= T * T * (F * pr dq dq)) by (apply Rmult_le_compat_l; lra).
    assert (H2 : F * pr dq dq <= F * (A * r ^ t)) by (apply Rmult_le_compat_l; lra).
    assert (H3 : T * T * (F * pr dq dq) <= T * T * (F * (A * r ^ t))) by (apply Rmult_le_compat_l; lra).
    replace (T * T * F * A * r ^ t) with (T * T * (F * (A * r ^ t))) by ring. lra.
Qed.

End RecursionConverges.

(* NO VACUIDAD: regiones +1 y -1 (d = 0, n = 1), prior cero, lazo K = -1 (kappa = 1,
   |K| = 1), R_C = 1, paso 1/4, bola de radio 1: todas las hipotesis valen y el teorema
   da la convergencia de toda orbita al equilibrio q = 0. *)
Lemma rc_pm_admissible : rc_adm 1 0 mej_pm 1.
Proof.
  intros x Hx. unfold fel_pair in Hx. simpl in Hx.
  assert (Hb : -1 <= x 0%nat <= 1) by nra.
  exists (fun i => match i with O => (1 + x 0%nat) / 2 | _ => (1 - x 0%nat) / 2 end).
  split; [| split].
  - intros i Hi. destruct i as [| i]; lra.
  - simpl. field.
  - intros j Hj. replace j with 0%nat by lia. simpl. unfold mej_pm. field.
Qed.

Lemma rc_pm_witness_converges (q0 : nat -> R) :
  exists r A, 0 <= r < 1 /\ 0 <= A /\
    forall t, fel_pair 0 (fun j => fel_orbit 1 0 (fun _ => 0) mej_pm (fun _ _ => -1) (/ 4) q0 t j - 0)
                         (fun j => fel_orbit 1 0 (fun _ => 0) mej_pm (fun _ _ => -1) (/ 4) q0 t j - 0)
              <= A * r ^ t.
Proof.
  apply (rc_recursion_converges 1 0 (fun _ => 0) mej_pm (fun _ _ => -1) (/ 4) 1 1 1 1 q0 (fun _ => 0)).
  - lra.
  - lra.
  - intro v. unfold fel_quad, fel_pair. simpl. nra.
  - intro v. unfold rc_Kv, fel_pair. simpl. nra.
  - intros i Hi. unfold fel_pair, mej_pm. simpl. destruct i; lra.
  - lra.
  - lra.
  - lra.
  - exact rc_pm_admissible.
  - intros j Hj. replace j with 0%nat by lia. exact fel_pm_witness.
Qed.
