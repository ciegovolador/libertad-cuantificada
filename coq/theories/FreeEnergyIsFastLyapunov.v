(* ==================================================================== *)
(* FreeEnergyIsFastLyapunov.v                                           *)
(*                                                                      *)
(* LA ENERGIA LIBRE ES LA FUNCION DE LYAPUNOV DE LA CAPA RAPIDA.        *)
(* Logits a_i = s_i + <q,e_i> (s un prior; s = 0 es atencion estandar), *)
(* q la consulta efectiva, phi(q) = ln Z(q), g(q) = <e>_w el centroide  *)
(* de Gibbs (el gradiente de phi). Con canal de valor lineal            *)
(* b = W_v <e>_w y q = M p (M = W_k^T W_q / T), un paso de la conducta  *)
(* mueve la consulta en delta = eta K g, con K = M W_v: el lazo QK-OV.  *)
(*                                                                      *)
(* Se prueba, en d y numero de regiones generales:                      *)
(*  fel_ascent: phi(q') >= phi(q) + <q'-q, g(q)> para TODO par -- la    *)
(*    convexidad de ln Z sin derivadas (exp x >= 1 + x).                *)
(*  fel_descent: si todo <delta,e_i> <= 1/2 y <delta,e_i>^2 <= B,       *)
(*    phi(q+delta) <= phi(q) + <delta,g(q)> + 2B (exp x <= 1+x+2x^2     *)
(*    para x <= 1/2, via exp(-x) >= 1-x, y ln y <= y-1).                *)
(*  fel_centroid_monotone: <q1-q2, g(q1)-g(q2)> >= 0 -- el campo de     *)
(*    atencion es monotono.                                             *)
(*  fel_equilibrium_is_global_min: centroide cero => minimo GLOBAL.     *)
(*  fel_dissipative_step: si g^T K g <= -kappa |g|^2 el paso baja phi   *)
(*    en al menos eta*kappa|g|^2 - 2B: rama disipativa.                 *)
(*  fel_expansive_step / fel_expansive_orbit_never_descends: si         *)
(*    g^T K g >= 0, phi NO baja, para TODO paso eta >= 0, y la orbita   *)
(*    entera queda en phi >= phi(q_0): rama expansiva, sin cota de paso.*)
(*  fel_dissipation_budget: la suma de los decrementos de una orbita    *)
(*    disipativa esta acotada por phi(q_0) - phi(q_star).               *)
(*  fel_ema_lyapunov: con la copia EMA (p' <- beta(p - p')), la         *)
(*    derivada de V = phi(p) + (lambda/beta) phi(p') es                 *)
(*    <grad phi(p), b> - lambda <p-p', grad phi(p) - grad phi(p')>      *)
(*    y el segundo termino es <= 0 por monotonia: la copia NO rompe la  *)
(*    disipacion. fel_pullback_monotone lleva la monotonia a p          *)
(*    (grad phi(p) = M^T g(Mp)).                                        *)
(*  fel_pm_witness: no vacuidad.                                        *)
(*                                                                      *)
(* ALCANCE. Regiones DADAS (el otro jugador congelado). La convergencia *)
(* de la orbita (presupuesto finito => g -> 0 => q -> q_star) usa la    *)
(* coercividad y la unicidad del bloque nativo                          *)
(* (FastEquilibriumExistsInteriorHull.v) mas compacidad; aca se prueban *)
(* el descenso, el presupuesto y la monotonia, no el paso al limite.    *)
(* El mapa acoplado F (regiones = estado del otro) NO esta cubierto.    *)
(* La reciproca (u^T K u > 0 => alguna configuracion inestable) se      *)
(* comprueba numericamente (analysis/fast_lyapunov_check.py), no aca.   *)
(*                                                                      *)
(* 20 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                          *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.EquilibriumIsIProjection.
Open Scope R_scope.

(* exp x <= 1 + x + 2 x^2 para x <= 1/2. *)
Lemma fel_exp_upper (x : R) : x <= /2 -> exp x <= 1 + x + 2 * x * x.
Proof.
  intro Hx.
  pose proof (exp_ineq1_le (- x)) as H.
  assert (Hpos : 0 < 1 - x) by lra.
  assert (Hexp : exp x * exp (- x) = 1) by (rewrite <- exp_plus; replace (x + - x) with 0 by ring; apply exp_0).
  assert (Hex : 0 < exp x) by apply exp_pos.
  assert (H1 : exp x * (1 - x) <= 1).
  { rewrite <- Hexp. apply Rmult_le_compat_l; lra. }
  assert (H2 : 1 <= (1 + x + 2 * x * x) * (1 - x)).
  { replace ((1 + x + 2 * x * x) * (1 - x)) with (1 + x * x * (1 - 2 * x)) by ring.
    assert (0 <= x * x) by nra. nra. }
  apply (Rmult_le_reg_r (1 - x)); lra.
Qed.

Lemma fel_ln_le (x y : R) : 0 < x -> x <= y -> ln x <= ln y.
Proof.
  intros Hx [Hlt | Heq]; [left; apply ln_increasing; auto | subst; right; reflexivity].
Qed.

Section Lyapunov.
Variables (n d : nat) (s : nat -> R) (e : nat -> nat -> R).

Definition fel_dot (v : nat -> R) (i : nat) : R := sum_f_R0 (fun j => v j * e i j) d.
Definition fel_phi (q : nat -> R) : R := ln (mej_Z n (mej_logit d s e q)).
Definition fel_w (q : nat -> R) (i : nat) : R := mej_w n (mej_logit d s e q) i.
Definition fel_g (q : nat -> R) (j : nat) : R := sum_f_R0 (fun i => fel_w q i * e i j) n.
Definition fel_pair (u v : nat -> R) : R := sum_f_R0 (fun j => u j * v j) d.

Lemma fel_logit_shift (q q' : nat -> R) i :
  mej_logit d s e q' i = mej_logit d s e q i + fel_dot (fun j => q' j - q j) i.
Proof.
  unfold mej_logit, fel_dot.
  rewrite (mej_sum_ext (fun j => q' j * e i j) (fun j => q j * e i j + (q' j - q j) * e i j))
    by (intros; ring).
  rewrite mej_sum_add. ring.
Qed.

(* <x>_w, con x_i = <v,e_i>, es <v, g>. *)
Lemma fel_mean_dot (q v : nat -> R) :
  sum_f_R0 (fun i => fel_w q i * fel_dot v i) n = fel_pair v (fel_g q).
Proof.
  unfold fel_dot, fel_pair, fel_g.
  rewrite (mej_sum_ext (fun i => fel_w q i * sum_f_R0 (fun j => v j * e i j) d)
                       (fun i => sum_f_R0 (fun j => fel_w q i * (v j * e i j)) d))
    by (intros; rewrite <- mej_sum_scal; reflexivity).
  rewrite mej_sum_swap.
  apply mej_sum_ext. intros j _.
  rewrite <- mej_sum_scal. apply mej_sum_ext. intros; ring.
Qed.

(* Z(q') = Z(q) * sum_i w_i(q) exp(x_i). *)
Lemma fel_Z_shift (q q' : nat -> R) :
  mej_Z n (mej_logit d s e q') =
  mej_Z n (mej_logit d s e q) *
  sum_f_R0 (fun i => fel_w q i * exp (fel_dot (fun j => q' j - q j) i)) n.
Proof.
  pose proof (mej_Z_pos n (mej_logit d s e q)) as HZ.
  unfold mej_Z at 1.
  rewrite (mej_sum_ext _ (fun i => mej_Z n (mej_logit d s e q) *
                             (fel_w q i * exp (fel_dot (fun j => q' j - q j) i)))).
  - apply mej_sum_scal.
  - intros i _. rewrite (fel_logit_shift q q' i), exp_plus.
    unfold fel_w, mej_w. field. lra.
Qed.

Lemma fel_w_sum (q : nat -> R) : sum_f_R0 (fel_w q) n = 1.
Proof. unfold fel_w. apply mej_w_sum. Qed.

Lemma fel_w_pos (q : nat -> R) i : 0 < fel_w q i.
Proof. unfold fel_w. apply mej_w_pos. Qed.

(* CONVEXIDAD sin derivadas: phi(q') >= phi(q) + <q'-q, g(q)>. *)
Theorem fel_ascent (q q' : nat -> R) :
  fel_phi q + fel_pair (fun j => q' j - q j) (fel_g q) <= fel_phi q'.
Proof.
  set (x := fel_dot (fun j => q' j - q j)).
  set (m := fel_pair (fun j => q' j - q j) (fel_g q)).
  assert (Hm : sum_f_R0 (fun i => fel_w q i * x i) n = m) by (apply fel_mean_dot).
  assert (HS : exp m <= sum_f_R0 (fun i => fel_w q i * exp (x i)) n).
  { assert (Hlow : sum_f_R0 (fun i => fel_w q i * (exp m * (1 + (x i - m)))) n
                   <= sum_f_R0 (fun i => fel_w q i * exp (x i)) n).
    { apply mej_sum_le. intros i _. apply Rmult_le_compat_l; [left; apply fel_w_pos |].
      replace (x i) with (m + (x i - m)) at 2 by ring. rewrite exp_plus.
      apply Rmult_le_compat_l; [left; apply exp_pos | apply exp_ineq1_le]. }
    rewrite (mej_sum_ext _ (fun i => exp m * fel_w q i + exp m * (fel_w q i * x i) + (- (exp m * m)) * fel_w q i))
      in Hlow by (intros; ring).
    rewrite !mej_sum_add, !mej_sum_scal, Hm, fel_w_sum in Hlow. lra. }
  unfold fel_phi. rewrite (fel_Z_shift q q'). fold x.
  pose proof (mej_Z_pos n (mej_logit d s e q)) as HZ.
  assert (HSpos : 0 < sum_f_R0 (fun i => fel_w q i * exp (x i)) n)
    by (apply (Rlt_le_trans _ (exp m)); [apply exp_pos | exact HS]).
  rewrite ln_mult by assumption.
  apply Rplus_le_compat_l.
  rewrite <- (ln_exp m) at 1. apply fel_ln_le; [apply exp_pos | exact HS].
Qed.

(* DESCENSO: con todo x_i <= 1/2 y x_i^2 <= B, phi(q+delta) <= phi(q) + <delta,g> + 2B. *)
Theorem fel_descent (q q' : nat -> R) (B : R) :
  (forall i, (i <= n)%nat -> fel_dot (fun j => q' j - q j) i <= /2) ->
  (forall i, (i <= n)%nat -> fel_dot (fun j => q' j - q j) i * fel_dot (fun j => q' j - q j) i <= B) ->
  fel_phi q' <= fel_phi q + fel_pair (fun j => q' j - q j) (fel_g q) + 2 * B.
Proof.
  intros Hhalf HB.
  set (x := fel_dot (fun j => q' j - q j)).
  set (m := fel_pair (fun j => q' j - q j) (fel_g q)).
  assert (Hm : sum_f_R0 (fun i => fel_w q i * x i) n = m) by (apply fel_mean_dot).
  set (S := sum_f_R0 (fun i => fel_w q i * exp (x i)) n).
  assert (HSpos : 0 < S) by (apply mej_sum_pos; intros; apply Rmult_lt_0_compat; [apply fel_w_pos | apply exp_pos]).
  assert (HSle : S <= 1 + m + 2 * B).
  { assert (H : S <= sum_f_R0 (fun i => fel_w q i * (1 + x i + 2 * B)) n).
    { apply mej_sum_le. intros i Hi. apply Rmult_le_compat_l; [left; apply fel_w_pos |].
      pose proof (fel_exp_upper (x i) (Hhalf i Hi)) as E1. pose proof (HB i Hi) as E2. unfold x in *. set (y := fel_dot (fun j => q' j - q j) i) in *. assert (2 * y * y = 2 * (y * y)) by ring. lra. }
    rewrite (mej_sum_ext _ (fun i => (1 + 2 * B) * fel_w q i + fel_w q i * x i)) in H by (intros; ring).
    rewrite mej_sum_add, mej_sum_scal, Hm, fel_w_sum in H. lra. }
  unfold fel_phi. rewrite (fel_Z_shift q q'). fold x. fold S.
  pose proof (mej_Z_pos n (mej_logit d s e q)) as HZ.
  rewrite ln_mult by lra.
  pose proof (mej_ln_le S HSpos). lra.
Qed.

(* El campo de atencion es MONOTONO. *)
Theorem fel_centroid_monotone (q1 q2 : nat -> R) :
  0 <= fel_pair (fun j => q1 j - q2 j) (fun j => fel_g q1 j - fel_g q2 j).
Proof.
  pose proof (fel_ascent q1 q2) as H1. pose proof (fel_ascent q2 q1) as H2.
  unfold fel_pair in *.
  rewrite (mej_sum_ext (fun j => (q1 j - q2 j) * (fel_g q1 j - fel_g q2 j))
                       (fun j => (-1) * ((q2 j - q1 j) * fel_g q1 j) + (-1) * ((q1 j - q2 j) * fel_g q2 j)))
    by (intros; ring).
  rewrite mej_sum_add, !mej_sum_scal. lra.
Qed.

(* Un equilibrio (centroide cero) es el minimo GLOBAL de phi. *)
Theorem fel_equilibrium_is_global_min (qs q : nat -> R) :
  (forall j, (j <= d)%nat -> fel_g qs j = 0) -> fel_phi qs <= fel_phi q.
Proof.
  intro H0. pose proof (fel_ascent qs q) as H.
  assert (Hz : fel_pair (fun j => q j - qs j) (fel_g qs) = 0).
  { unfold fel_pair. rewrite (mej_sum_ext _ (fun j => 0 * 0)) by (intros j Hj; rewrite H0 by exact Hj; ring).
    rewrite (mej_sum_scal 0 (fun _ => 0)). ring. }
  lra.
Qed.

(* El paso de la conducta: delta_j = eta * sum_k K_jk g_k. *)
Definition fel_step (K : nat -> nat -> R) (eta : R) (q : nat -> R) (j : nat) : R :=
  q j + eta * sum_f_R0 (fun k => K j k * fel_g q k) d.

Definition fel_quad (K : nat -> nat -> R) (g : nat -> R) : R :=
  sum_f_R0 (fun j => g j * sum_f_R0 (fun k => K j k * g k) d) d.

Lemma fel_step_pair (K : nat -> nat -> R) (eta : R) (q : nat -> R) :
  fel_pair (fun j => fel_step K eta q j - q j) (fel_g q) = eta * fel_quad K (fel_g q).
Proof.
  unfold fel_pair, fel_step, fel_quad. rewrite <- mej_sum_scal.
  apply mej_sum_ext. intros; ring.
Qed.

(* RAMA DISIPATIVA: g^T K g <= -kappa |g|^2 => el paso baja phi en eta kappa |g|^2 - 2B. *)
Theorem fel_dissipative_step (K : nat -> nat -> R) (eta kappa B : R) (q : nat -> R) :
  0 <= eta ->
  fel_quad K (fel_g q) <= - kappa * fel_pair (fel_g q) (fel_g q) ->
  (forall i, (i <= n)%nat -> fel_dot (fun j => fel_step K eta q j - q j) i <= /2) ->
  (forall i, (i <= n)%nat -> fel_dot (fun j => fel_step K eta q j - q j) i *
                              fel_dot (fun j => fel_step K eta q j - q j) i <= B) ->
  fel_phi (fel_step K eta q) <= fel_phi q - eta * kappa * fel_pair (fel_g q) (fel_g q) + 2 * B.
Proof.
  intros Heta Hdis Hh HB.
  pose proof (fel_descent q (fel_step K eta q) B Hh HB) as H.
  rewrite fel_step_pair in H.
  assert (eta * fel_quad K (fel_g q) <= eta * (- kappa * fel_pair (fel_g q) (fel_g q)))
    by (apply Rmult_le_compat_l; lra).
  lra.
Qed.

(* RAMA EXPANSIVA: g^T K g >= 0 => phi no baja, para TODO eta >= 0. *)
Theorem fel_expansive_step (K : nat -> nat -> R) (eta : R) (q : nat -> R) :
  0 <= eta -> 0 <= fel_quad K (fel_g q) -> fel_phi q <= fel_phi (fel_step K eta q).
Proof.
  intros Heta Hexp. pose proof (fel_ascent q (fel_step K eta q)) as H.
  rewrite fel_step_pair in H. assert (0 <= eta * fel_quad K (fel_g q)) by (apply Rmult_le_pos; lra).
  lra.
Qed.

Fixpoint fel_orbit (K : nat -> nat -> R) (eta : R) (q0 : nat -> R) (t : nat) : nat -> R :=
  match t with O => q0 | S t' => fel_step K eta (fel_orbit K eta q0 t') end.

(* Con K expansivo (forma cuadratica >= 0 en todo punto), la orbita entera queda en phi >= phi(q0):
   ninguna orbita que arranque fuera del equilibrio puede acercarse a el. *)
Theorem fel_expansive_orbit_never_descends (K : nat -> nat -> R) (eta : R) (q0 : nat -> R) :
  0 <= eta -> (forall g : nat -> R, 0 <= fel_quad K g) ->
  forall t, fel_phi q0 <= fel_phi (fel_orbit K eta q0 t).
Proof.
  intros Heta HK t. induction t as [| t IH]; simpl.
  - lra.
  - apply (Rle_trans _ _ _ IH). apply fel_expansive_step; auto.
Qed.

(* PRESUPUESTO: si cada paso baja phi en c_t >= 0, la suma de los c_t esta acotada por
   phi(q0) - phi(q_star), con q_star un equilibrio. *)
Theorem fel_dissipation_budget (K : nat -> nat -> R) (eta : R) (q0 qs : nat -> R) (c : nat -> R) :
  (forall j, (j <= d)%nat -> fel_g qs j = 0) ->
  (forall t, fel_phi (fel_orbit K eta q0 (S t)) <= fel_phi (fel_orbit K eta q0 t) - c t) ->
  forall T, sum_f_R0 c T <= fel_phi q0 - fel_phi qs.
Proof.
  intros Hqs Hstep.
  assert (Htel : forall T, sum_f_R0 c T <= fel_phi q0 - fel_phi (fel_orbit K eta q0 (S T))).
  { induction T as [| T IH]; simpl.
    - pose proof (Hstep O). simpl in *. lra.
    - pose proof (Hstep (S T)). simpl in *. lra. }
  intro T. pose proof (Htel T). pose proof (fel_equilibrium_is_global_min qs (fel_orbit K eta q0 (S T)) Hqs). lra.
Qed.

End Lyapunov.

(* LA COPIA EMA. Estado (p, p'), dinamica p_dot = lambda (p' - p) + b, p'_dot = beta (p - p').
   Con G = grad phi(p), G' = grad phi(p'), la derivada de V = phi(p) + (lambda/beta) phi(p') es
   <G, p_dot> + (lambda/beta) <G', p'_dot>, y vale <G, b> - lambda <p - p', G - G'>. *)
Section EMA.
Variable d : nat.
Definition fel_ip (u v : nat -> R) : R := sum_f_R0 (fun j => u j * v j) d.

Theorem fel_ema_lyapunov (lambda beta : R) (p pp G G' b : nat -> R) :
  beta <> 0 ->
  fel_ip G (fun j => lambda * (pp j - p j) + b j)
  + (lambda / beta) * fel_ip G' (fun j => beta * (p j - pp j))
  = fel_ip G b - lambda * fel_ip (fun j => p j - pp j) (fun j => G j - G' j).
Proof.
  intro Hb. unfold fel_ip.
  transitivity (sum_f_R0 (fun j => G j * b j + (- lambda) * ((p j - pp j) * (G j - G' j))) d).
  - rewrite <- mej_sum_scal, <- mej_sum_add. apply mej_sum_ext. intros; field. exact Hb.
  - rewrite mej_sum_add, mej_sum_scal. ring.
Qed.

(* Con monotonia del gradiente y lambda >= 0, la derivada de V es <= <G, b> = g^T K g. *)
Corollary fel_ema_dissipates (lambda beta : R) (p pp G G' b : nat -> R) :
  beta <> 0 -> 0 <= lambda ->
  0 <= fel_ip (fun j => p j - pp j) (fun j => G j - G' j) ->
  fel_ip G (fun j => lambda * (pp j - p j) + b j)
  + (lambda / beta) * fel_ip G' (fun j => beta * (p j - pp j)) <= fel_ip G b.
Proof.
  intros Hb Hl Hmono. rewrite fel_ema_lyapunov by exact Hb.
  assert (0 <= lambda * fel_ip (fun j => p j - pp j) (fun j => G j - G' j)) by (apply Rmult_le_pos; auto).
  lra.
Qed.
End EMA.

(* LA MONOTONIA SE TRASLADA AL ESTADO. grad phi(p) = M^T g(M p), y
   <p1 - p2, M^T (u1 - u2)> = <M p1 - M p2, u1 - u2>. *)
Lemma fel_pullback_monotone (dq dp : nat) (M : nat -> nat -> R) (p1 p2 u1 u2 : nat -> R) :
  sum_f_R0 (fun j => (p1 j - p2 j) * (sum_f_R0 (fun k => M k j * u1 k) dq - sum_f_R0 (fun k => M k j * u2 k) dq)) dp
  = sum_f_R0 (fun k => (sum_f_R0 (fun j => M k j * p1 j) dp - sum_f_R0 (fun j => M k j * p2 j) dp) * (u1 k - u2 k)) dq.
Proof.
  rewrite (mej_sum_ext (fun j => (p1 j - p2 j) * (sum_f_R0 (fun k => M k j * u1 k) dq - sum_f_R0 (fun k => M k j * u2 k) dq))
                       (fun j => sum_f_R0 (fun k => (p1 j - p2 j) * (M k j * (u1 k - u2 k))) dq)).
  - rewrite mej_sum_swap. apply mej_sum_ext. intros k _.
    rewrite (mej_sum_ext (fun j => (p1 j - p2 j) * (M k j * (u1 k - u2 k)))
                         (fun j => (u1 k - u2 k) * (M k j * p1 j) + (- (u1 k - u2 k)) * (M k j * p2 j)))
      by (intros; ring).
    rewrite mej_sum_add, !mej_sum_scal. ring.
  - intros j _.
    rewrite (mej_sum_ext (fun k => (p1 j - p2 j) * (M k j * (u1 k - u2 k)))
                         (fun k => (p1 j - p2 j) * (M k j * u1 k) + (- (p1 j - p2 j)) * (M k j * u2 k)))
      by (intros; ring).
    rewrite mej_sum_add, !mej_sum_scal. ring.
Qed.

(* NO VACUIDAD: regiones +1, -1 (d = 0, n = 1), prior cero: q = 0 es un equilibrio, de modo que
   el lema de descenso no es vacuo sobre ella. *)
Lemma fel_pm_witness :
  fel_g 1 0 (fun _ => 0) mej_pm (fun _ => 0) 0 = 0.
Proof.
  unfold fel_g, fel_w, mej_w, mej_logit, mej_Z, mej_pm. simpl.
  replace (0 + 0 * 1) with 0 by ring. replace (0 + 0 * -1) with 0 by ring. rewrite exp_0.
  field.
Qed.
