(* ==================================================================== *)
(* SoftmaxQueryBounds.v                                                 *)
(*                                                                      *)
(* Tres cotas de la atencion softmax en coordenadas de consulta, todas  *)
(* desde las Definiciones 1-2 (pesos w_i(q) = softmax de los logits     *)
(* s_i + <q, C_i>, centroide g(q) = sum_i w_i(q) C_i):                  *)
(*  o11x_strong_two: monotonia fuerte de g ENTRE DOS PUNTOS cualesquiera *)
(*    de una region acotada, <q - q', g(q) - g(q')> >=                  *)
(*    e^(-4L) w_min(q') rho^2 |q - q'|^2 -- sin que q' sea cero de g.   *)
(*  o11x_wmin: si los logits estan en [-M, M], cada peso es             *)
(*    >= e^(-2M)/(R+1).                                                 *)
(*  o11x_coercive: <q, g(q)> > 0 si rho |q| > R (R+1 regiones, sin      *)
(*    prior), porque x e^x >= -1.                                       *)
(* rho es el radio de admisibilidad (rc_adm): 0 en el interior del casco *)
(* convexo de las regiones. Las usan Observacion11FixedPointExists.v    *)
(* (existencia del punto fijo) y Observacion19Margin.v (el margen r0).   *)
(* Solo Coq.Reals; 0 Axiom propios.                                      *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.
Require Import Libertad.FreeEnergyRecursionConverges.
Open Scope R_scope.

(* ---------------------------------------------------------------------- *)
(* 1. En la consulta: monotonia fuerte entre dos puntos, peso minimo,      *)
(*    coercividad del gradiente.                                           *)
(* ---------------------------------------------------------------------- *)

Section Query.
Variables (n d : nat) (s : nat -> R) (e : nat -> nat -> R).

Local Notation pr := (fel_pair d).
Local Notation g := (fel_g n d s e).
Local Notation w := (fel_w n d s e).
Local Notation dt := (fel_dot d e).

Lemma o11x_abs_between (x L : R) : Rabs x <= L -> - L <= x <= L.
Proof. intro H. pose proof (Rle_abs x). pose proof (Rle_abs (- x)). rewrite Rabs_Ropp in *. lra. Qed.

Lemma o11x_mean_bound (qs u : nat -> R) (L : R) :
  (forall i, (i <= n)%nat -> Rabs (dt u i) <= L) ->
  Rabs (sum_f_R0 (fun k => w qs k * dt u k) n) <= L.
Proof.
  intro HL.
  assert (Hup : sum_f_R0 (fun k => w qs k * dt u k) n <= sum_f_R0 (fun k => L * w qs k) n).
  { apply mej_sum_le. intros k Hk. pose proof (HL k Hk) as H. pose proof (Rle_abs (dt u k)).
    pose proof (fel_w_pos n d s e qs k). rewrite (Rmult_comm L). apply Rmult_le_compat_l; lra. }
  assert (Hlo : sum_f_R0 (fun k => (- L) * w qs k) n <= sum_f_R0 (fun k => w qs k * dt u k) n).
  { apply mej_sum_le. intros k Hk. pose proof (HL k Hk) as H. pose proof (Rle_abs (- dt u k)).
    rewrite Rabs_Ropp in *. pose proof (fel_w_pos n d s e qs k).
    rewrite (Rmult_comm (- L)). apply Rmult_le_compat_l; lra. }
  rewrite mej_sum_scal, (fel_w_sum n d s e qs) in Hup, Hlo.
  apply Rabs_le. lra.
Qed.

(* MONOTONIA FUERTE ENTRE DOS PUNTOS: <q - q', g(q) - g(q')> >= e^(-4L) w_min(q') rho^2 |q - q'|^2
   donde |<q - q', C_i>| <= L. Sin que q' sea cero de g. *)
Theorem o11x_strong_two (q qs : nat -> R) (L rho : R) :
  0 <= L -> 0 <= rho -> rc_adm n d e rho ->
  (forall i, (i <= n)%nat -> Rabs (dt (fun j => q j - qs j) i) <= L) ->
  exp (- (2 * L)) * exp (- (2 * L)) * rc_min (w qs) n * (rho * rho) *
    pr (fun j => q j - qs j) (fun j => q j - qs j)
  <= pr (fun j => q j - qs j) (g q) - pr (fun j => q j - qs j) (g qs).
Proof.
  intros HL Hrho Hadm HxL.
  set (u := fun j => q j - qs j) in *.
  set (x := dt u) in *.
  set (mu := sum_f_R0 (fun k => w qs k * x k) n).
  set (y := fun k => x k - mu).
  assert (Hmu : Rabs mu <= L) by exact (o11x_mean_bound qs u L HxL).
  assert (Hy : forall k, (k <= n)%nat -> Rabs (y k) <= 2 * L).
  { intros k Hk. unfold y. pose proof (HxL k Hk) as H1.
    apply Rabs_le. apply o11x_abs_between in H1. apply o11x_abs_between in Hmu. lra. }
  set (Sy := sum_f_R0 (fun k => w qs k * exp (y k)) n).
  assert (HSy : 0 < Sy) by (apply mej_sum_pos; intros; apply Rmult_lt_0_compat; [apply fel_w_pos | apply exp_pos]).
  set (S := sum_f_R0 (fun k => w qs k * exp (x k)) n).
  assert (HSe : S = exp mu * Sy).
  { unfold S, Sy. rewrite <- mej_sum_scal. apply mej_sum_ext. intros k _.
    unfold y. replace (x k) with (mu + (x k - mu)) at 1 by ring. rewrite exp_plus. ring. }
  assert (HS : 0 < S) by (rewrite HSe; apply Rmult_lt_0_compat; [apply exp_pos | exact HSy]).
  (* <u, g(q)> = sum w' e^x x / S *)
  assert (H1 : pr u (g q) = sum_f_R0 (fun k => w qs k * exp (x k) * x k) n / S).
  { rewrite <- (fel_mean_dot n d s e q u).
    rewrite (mej_sum_ext _ (fun k => / S * (w qs k * exp (x k) * x k))).
    2:{ intros k Hk. rewrite (rc_w_shift n d s e qs q k). fold u. fold x. fold S. unfold Rdiv. ring. }
    rewrite mej_sum_scal. unfold Rdiv. ring. }
  assert (H2 : pr u (g qs) = mu) by (unfold mu, x; rewrite (fel_mean_dot n d s e qs u); reflexivity).
  (* sum w' y = 0 *)
  assert (Hy0 : sum_f_R0 (fun k => w qs k * y k) n = 0).
  { unfold y. rewrite (mej_sum_ext _ (fun k => w qs k * x k + (- mu) * w qs k)) by (intros; ring).
    rewrite mej_sum_add, mej_sum_scal, (fel_w_sum n d s e qs). fold mu. ring. }
  set (Y := sum_f_R0 (fun k => w qs k * (y k * (exp (y k) - 1))) n).
  (* <u, g(q) - g(qs)> = Y / Sy *)
  assert (Hdiff : pr u (g q) - pr u (g qs) = Y / Sy).
  { rewrite H1, H2.
    assert (E1 : sum_f_R0 (fun k => w qs k * exp (x k) * x k) n
                 = exp mu * (Y + mu * Sy)).
    { rewrite (mej_sum_ext _ (fun k => exp mu * (w qs k * (y k * (exp (y k) - 1))
                                   + (mu * (w qs k * exp (y k)) + w qs k * y k)))).
      2:{ intros k _. unfold y. replace (x k) with (mu + (x k - mu)) at 1 2 by ring. rewrite exp_plus. ring. }
      rewrite mej_sum_scal, !mej_sum_add, mej_sum_scal, Hy0. fold Y Sy. ring. }
    rewrite E1, HSe. field. split; [lra | apply Rgt_not_eq, exp_pos]. }
  (* Y >= e^(-2L) w_min rho^2 |u|^2 *)
  assert (Huu0 : 0 <= pr u u) by apply rc_pr_nonneg.
  set (N := sqrt (pr u u)).
  assert (HN0 : 0 <= N) by apply sqrt_pos.
  assert (HNN : N * N = pr u u) by (apply sqrt_sqrt; exact Huu0).
  destruct (rc_support n d e rho u Hrho Hadm) as [i0 [Hi0 Hsup]]. fold x N in Hsup.
  destruct (rc_support n d e rho (fun j => - u j) Hrho Hadm) as [j0 [Hj0 Hsup']].
  assert (Hneg : fel_dot d e (fun j => - u j) j0 = - x j0).
  { unfold x, fel_dot. rewrite <- (Rmult_1_l (sum_f_R0 _ d)).
    rewrite (mej_sum_ext _ (fun j => (-1) * (u j * e j0 j))) by (intros; ring).
    rewrite mej_sum_scal. ring. }
  assert (Hnn : fel_pair d (fun j => - u j) (fun j => - u j) = pr u u).
  { unfold fel_pair. apply mej_sum_ext. intros; ring. }
  rewrite Hneg, Hnn in Hsup'. fold N in Hsup'.
  (* one of y i0, y j0 has |.| >= rho N *)
  assert (Hpick : exists k, (k <= n)%nat /\ rho * N * (rho * N) <= y k * y k).
  { assert (HrN : 0 <= rho * N) by (apply Rmult_le_pos; lra).
    destruct (Rle_lt_dec (rho * N) (y i0)) as [Hi | Hi].
    - exists i0. split; [exact Hi0 | apply Rmult_le_compat; lra].
    - exists j0. split; [exact Hj0 |]. unfold y in *.
      assert (y_j0 : x j0 - mu <= - (rho * N)) by lra.
      nra. }
  destruct Hpick as [k0 [Hk0 Hyk]].
  pose proof (exp_pos (- (2 * L))) as HeL.
  assert (H2L : 0 <= 2 * L) by lra.
  assert (Hwmin : 0 < rc_min (w qs) n) by (apply rc_min_pos; intros; apply fel_w_pos).
  assert (Hrr : rho * rho * pr u u = rho * N * (rho * N)) by (rewrite <- HNN; ring).
  assert (HY : exp (- (2 * L)) * rc_min (w qs) n * (rho * rho * pr u u) <= Y).
  { apply (Rle_trans _ (w qs k0 * (exp (- (2 * L)) * (y k0 * y k0)))).
    - pose proof (rc_min_le (w qs) n k0 Hk0) as Hm.
      rewrite Hrr.
      assert (0 <= rho * N * (rho * N)) by nra.
      assert (A1 : rc_min (w qs) n * (rho * N * (rho * N)) <= w qs k0 * (y k0 * y k0))
        by (apply Rmult_le_compat; lra).
      replace (exp (- (2 * L)) * rc_min (w qs) n * (rho * N * (rho * N)))
        with (exp (- (2 * L)) * (rc_min (w qs) n * (rho * N * (rho * N)))) by ring.
      replace (w qs k0 * (exp (- (2 * L)) * (y k0 * y k0))) with (exp (- (2 * L)) * (w qs k0 * (y k0 * y k0))) by ring.
      apply Rmult_le_compat_l; lra.
    - apply (Rle_trans _ (w qs k0 * (y k0 * (exp (y k0) - 1)))).
      + apply Rmult_le_compat_l; [left; apply fel_w_pos |]. apply rc_xexp; [exact H2L | apply Hy; exact Hk0].
      + apply (rc_sum_ge_term (fun k => w qs k * (y k * (exp (y k) - 1)))); [| exact Hk0].
        intros k Hk. apply Rmult_le_pos; [left; apply fel_w_pos |].
        pose proof (rc_xexp (y k) (2 * L) H2L (Hy k Hk)).
        assert (0 <= exp (- (2 * L)) * (y k * y k)) by (apply Rmult_le_pos; nra). lra. }
  assert (HSL : Sy <= exp (2 * L)).
  { apply (Rle_trans _ (sum_f_R0 (fun k => exp (2 * L) * w qs k) n)).
    - apply mej_sum_le. intros k Hk. rewrite Rmult_comm. apply Rmult_le_compat_r; [left; apply fel_w_pos |].
      apply rc_exp_mono. pose proof (Hy k Hk) as Hb. pose proof (Rle_abs (y k)). lra.
    - rewrite mej_sum_scal, (fel_w_sum n d s e qs). lra. }
  assert (HY0 : 0 <= Y).
  { assert (0 <= rho * rho * pr u u) by (apply Rmult_le_pos; nra).
    assert (0 <= exp (- (2 * L)) * rc_min (w qs) n) by (apply Rmult_le_pos; lra).
    assert (0 <= exp (- (2 * L)) * rc_min (w qs) n * (rho * rho * pr u u)) by (apply Rmult_le_pos; lra).
    lra. }
  rewrite Hdiff.
  assert (Hinv : exp (- (2 * L)) <= / Sy).
  { rewrite exp_Ropp. apply Rinv_le_contravar; [exact HSy | exact HSL]. }
  assert (HYS : exp (- (2 * L)) * Y <= Y / Sy).
  { unfold Rdiv. rewrite Rmult_comm. apply Rmult_le_compat_l; [exact HY0 | exact Hinv]. }
  assert (Hc : exp (- (2 * L)) * (exp (- (2 * L)) * rc_min (w qs) n * (rho * rho * pr u u)) <= exp (- (2 * L)) * Y)
    by (apply Rmult_le_compat_l; lra).
  replace (exp (- (2 * L)) * exp (- (2 * L)) * rc_min (w qs) n * (rho * rho) * pr u u)
    with (exp (- (2 * L)) * (exp (- (2 * L)) * rc_min (w qs) n * (rho * rho * pr u u))) by ring.
  lra.
Qed.

Lemma o11x_rc_min_ge (f : nat -> R) (B : R) (k : nat) :
  (forall i, (i <= k)%nat -> B <= f i) -> B <= rc_min f k.
Proof.
  induction k as [| k IH]; intro H; simpl.
  - apply H; lia.
  - apply Rmin_glb; [apply IH; intros; apply H; lia | apply H; lia].
Qed.

(* PESO MINIMO: si todos los logits estan en [-M, M], cada peso es >= e^(-2M)/(n+1). *)
Lemma o11x_wmin (q : nat -> R) (M : R) :
  (forall i, (i <= n)%nat -> Rabs (mej_logit d s e q i) <= M) ->
  exp (- M) * exp (- M) / INR (S n) <= rc_min (w q) n.
Proof.
  intro HM. apply o11x_rc_min_ge. intros i Hi.
  pose proof (HM i Hi) as Hi'. apply o11x_abs_between in Hi'.
  assert (HZ : mej_Z n (mej_logit d s e q) <= exp M * INR (S n)).
  { unfold mej_Z. rewrite <- sum_cte. apply mej_sum_le. intros k Hk.
    apply rc_exp_mono. pose proof (HM k Hk) as H. apply o11x_abs_between in H. lra. }
  pose proof (mej_Z_pos n (mej_logit d s e q)) as HZ0.
  assert (Hn : 0 < INR (S n)) by (apply lt_0_INR; lia).
  assert (Hea : exp (- M) <= exp (mej_logit d s e q i)) by (apply rc_exp_mono; lra).
  unfold fel_w, mej_w.
  assert (HeM : exp M * exp (- M) = 1) by (rewrite <- exp_plus; replace (M + - M) with 0 by ring; apply exp_0).
  pose proof (exp_pos M). pose proof (exp_pos (- M)).
  apply (Rmult_le_reg_r (INR (S n) * mej_Z n (mej_logit d s e q))); [apply Rmult_lt_0_compat; lra |].
  replace (exp (- M) * exp (- M) / INR (S n) * (INR (S n) * mej_Z n (mej_logit d s e q)))
    with (exp (- M) * exp (- M) * mej_Z n (mej_logit d s e q)) by (field; lra).
  replace (exp (mej_logit d s e q i) / mej_Z n (mej_logit d s e q) * (INR (S n) * mej_Z n (mej_logit d s e q)))
    with (exp (mej_logit d s e q i) * INR (S n)) by (field; lra).
  apply Rle_trans with (exp (- M) * exp (- M) * (exp M * INR (S n))).
  - apply Rmult_le_compat_l; [nra | exact HZ].
  - replace (exp (- M) * exp (- M) * (exp M * INR (S n))) with (exp (- M) * INR (S n) * (exp M * exp (- M))) by ring.
    rewrite HeM, Rmult_1_r. apply Rmult_le_compat_r; lra.
Qed.

Lemma o11x_xexp_ge (z : R) : - 1 <= z * exp z.
Proof.
  destruct (Rle_lt_dec 0 z) as [Hz | Hz].
  - pose proof (exp_pos z). nra.
  - destruct (Rle_lt_dec (- 1) z) as [Hz1 | Hz1].
    + assert (exp z <= 1) by (rewrite <- exp_0; apply rc_exp_mono; lra).
      pose proof (exp_pos z). nra.
    + (* -z <= e^(-z), so z e^z = -(-z) e^z >= -1 *)
      pose proof (exp_ineq1 (- z)) as H.
      assert (Hm : - z < exp (- z)) by (destruct (Req_dec (- z) 0); [lra | specialize (H ltac:(lra)); lra]).
      assert (Hp : exp z * exp (- z) = 1) by (rewrite <- exp_plus; replace (z + - z) with 0 by ring; apply exp_0).
      pose proof (exp_pos z).
      assert (- z * exp z <= exp (- z) * exp z) by (apply Rmult_le_compat_r; lra). nra.
Qed.

(* COERCIVIDAD DEL GRADIENTE, sin prior: si rho |q| > n (hay n+1 regiones), <q, g(q)> > 0. *)
Lemma o11x_coercive (q : nat -> R) (rho : R) :
  (forall i, s i = 0) -> 0 <= rho -> rc_adm n d e rho ->
  INR n < rho * sqrt (pr q q) -> 0 < pr q (g q).
Proof.
  intros Hs Hrho Hadm Hbig.
  destruct (rc_support n d e rho q Hrho Hadm) as [m [Hm Hsup]].
  assert (Hlog : forall i, mej_logit d s e q i = dt q i).
  { intro i. unfold mej_logit, fel_dot. rewrite Hs, Rplus_0_l. reflexivity. }
  rewrite <- (fel_mean_dot n d s e q q).
  set (Z := mej_Z n (mej_logit d s e q)).
  assert (HZ : 0 < Z) by apply mej_Z_pos.
  assert (E : sum_f_R0 (fun i => w q i * dt q i) n = / Z * sum_f_R0 (fun i => dt q i * exp (dt q i)) n).
  { rewrite <- mej_sum_scal. apply mej_sum_ext. intros i _. unfold fel_w, mej_w. rewrite Hlog.
    fold Z. unfold Rdiv. ring. }
  rewrite E. apply Rmult_lt_0_compat; [apply Rinv_0_lt_compat; exact HZ |].
  (* sum (f k + 1) >= f m + 1, each term >= 0 *)
  assert (Hge : dt q m * exp (dt q m) + 1 <= sum_f_R0 (fun k => dt q k * exp (dt q k) + 1) n).
  { apply (rc_sum_ge_term (fun k => dt q k * exp (dt q k) + 1)); [| exact Hm].
    intros k _. pose proof (o11x_xexp_ge (dt q k)). lra. }
  rewrite mej_sum_add, sum_cte, Rmult_1_l in Hge.
  rewrite S_INR in Hge.
  assert (Hpos : INR n < dt q m) by lra.
  pose proof (pos_INR n).
  assert (H1 : 1 <= exp (dt q m)) by (rewrite <- exp_0; apply rc_exp_mono; lra).
  assert (dt q m <= dt q m * exp (dt q m)) by nra.
  lra.
Qed.

End Query.
