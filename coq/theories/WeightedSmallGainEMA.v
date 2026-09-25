(**********************************************************************)
(* SMALL-GAIN PONDERADO EN DIMENSION n, Y POR QUE LOS TEACHERS EMA    *)
(* NO ENTRAN SIN PONDERAR                                             *)
(*                                                                    *)
(* CoupledSmallGain.v cerro el par (p,E) con los teachers CONGELADOS  *)
(* -dos de las cuatro componentes de x = (p,p',E,E')-. El registro de *)
(* este proyecto dejo anotado que descongelarlos era categoria (a):   *)
(* "la matriz de ganancias pasa de 2x2 a 4x4 y el nucleo abstracto no *)
(* se reescribe". Lo primero es cierto y lo segundo tambien; la       *)
(* CONCLUSION que se les colgaba -que por eso el caso EMA se cierra   *)
(* igual- es FALSA, y este archivo la corrige demostrando por que.    *)
(*                                                                    *)
(* LA OBSTRUCCION                                                     *)
(*                                                                    *)
(* La actualizacion EMA p'_{t+1} = (1-beta) p'_t + beta p_t es una    *)
(* COMBINACION CONVEXA. Sus ganancias son |beta| y |1-beta|, que para *)
(* beta en [0,1] suman EXACTAMENTE 1 (convex_row_sum_is_one). Una     *)
(* fila que suma 1 no contrae en norma del maximo lisa: es no         *)
(* expansiva y nada mas. Peor aun, la fila del propio jugador tiene   *)
(* |1-lam| + |lam| = 1 en cuanto p' deja de ser constante -antes      *)
(* aportaba 0 porque lam*pbar era un termino fijo-, y el termino de   *)
(* conducta eta*(Lpp+Lpe) se SUMA encima en vez de competir, asi que  *)
(* esa fila es >= 1 siempre (person_row_ge_one).                      *)
(*                                                                    *)
(* Es decir: descongelar los teachers no vuelve dificil el argumento  *)
(* de norma del maximo, lo vuelve IMPOSIBLE. No es cuestion de        *)
(* ajustar parametros.                                                *)
(*                                                                    *)
(* EL RESCATE, Y SU PRECIO                                            *)
(*                                                                    *)
(* La salida estandar es PONDERAR: contraer en max_i |x_i|/d_i con    *)
(* pesos d_i > 0. weighted_small_gain da el teorema general en        *)
(* dimension n: si cada fila cumple sum_j G_ij d_j <= q d_i, el mapa  *)
(* contrae con factor q en esa norma. (El caso sin ponderar es d = 1, *)
(* y CoupledSmallGain.v es el caso n = 2.)                            *)
(*                                                                    *)
(* Con pesos, la fila del teacher SI baja de 1, y hace falta          *)
(* exactamente d0 < d1 -el teacher "mide" mas que el estado que lo    *)
(* alimenta- (ema_row_weighted_ok). Pero eso no es gratis:            *)
(* person_row_weighted_increases_in_d1 muestra que la fila del        *)
(* jugador CRECE con d1, porque contiene |lam| d1. Hay una tension    *)
(* real entre las dos filas, y la existencia de un ponderado valido   *)
(* es la condicion espectral rho(G) < 1, no una eleccion libre.       *)
(*                                                                    *)
(* ALCANCE HONESTO                                                    *)
(*                                                                    *)
(* - La forma EMA p'_{t+1} = (1-beta)p'_t + beta p_t es la ESTANDAR;  *)
(*   §2.2 nombra el teacher EMA pero no escribe su actualizacion, asi *)
(*   que se declara aqui, no se deriva del paper.                     *)
(* - weighted_small_gain es el teorema; NO se instancia todavia el    *)
(*   mapa de 4 componentes ni se exhibe un d que funcione. Lo que se  *)
(*   prueba de las cuatro filas son las cotas fila a fila que deciden *)
(*   si tal d puede existir, no su existencia.                        *)
(* - Sigue siendo escalar por componente, y sigue sin tocar la pieza  *)
(*   2 de la estabilidad rapida (estabilidad asintotica global de la EDO).             *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)
Require Import Reals Lra.
Require Import Libertad.ValueChannelCoherentLocal.
Require Import Lia.
Open Scope R_scope.

(* max sobre 0..n *)
Fixpoint vmax (f : nat -> R) (n : nat) : R :=
  match n with O => f O | S k => Rmax (vmax f k) (f (S k)) end.

Lemma vmax_ge (f : nat -> R) (n i : nat) : (i <= n)%nat -> f i <= vmax f n.
Proof.
  revert i. induction n as [|k IH]; intros i Hi; simpl.
  - assert (i = 0)%nat by lia. subst. apply Rle_refl.
  - destruct (Nat.eq_dec i (S k)) as [->|Hne].
    + apply Rmax_r.
    + apply Rle_trans with (vmax f k); [apply IH; lia | apply Rmax_l].
Qed.

Lemma vmax_lub (f : nat -> R) (n : nat) (b : R) :
  (forall i, (i <= n)%nat -> f i <= b) -> vmax f n <= b.
Proof.
  induction n as [|k IH]; intro H; simpl.
  - apply H; lia.
  - apply Rmax_lub; [apply IH; intros; apply H; lia | apply H; lia].
Qed.

Lemma sum_f_R0_le_pt (f g : nat -> R) (n : nat) :
  (forall j, (j <= n)%nat -> f j <= g j) -> sum_f_R0 f n <= sum_f_R0 g n.
Proof.
  induction n as [|k IH]; intro H; simpl.
  - apply H; lia.
  - apply Rplus_le_compat; [apply IH; intros; apply H; lia | apply H; lia].
Qed.

Lemma sum_f_R0_mult_r (f : nat -> R) (c : R) (n : nat) :
  sum_f_R0 (fun j => f j * c) n = sum_f_R0 f n * c.
Proof.
  induction n as [|k IH]; simpl; [ring | rewrite IH; ring].
Qed.

(* Distancia sup PONDERADA: max_i |x_i - y_i| / d_i *)
Definition dsupw (d : nat -> R) (n : nat) (x y : nat -> R) : R :=
  vmax (fun i => Rabs (x i - y i) / d i) n.

Section WeightedSmallGain.

Variable n : nat.
Variable G : nat -> nat -> R.        (* matriz de ganancias, >= 0 *)
Variable d : nat -> R.               (* pesos, > 0 *)
Variable Phi : (nat -> R) -> nat -> R.  (* el mapa acoplado *)
Variable q : R.

Hypothesis HG : forall i j, 0 <= G i j.
Hypothesis Hd : forall i, 0 < d i.
Hypothesis Hq : 0 <= q.

(* Condicion small-gain PONDERADA, fila a fila *)
Hypothesis Hrow : forall i, (i <= n)%nat ->
  sum_f_R0 (fun j => G i j * d j) n <= q * d i.

Hypothesis HPhi : forall x y i, (i <= n)%nat ->
  Rabs (Phi x i - Phi y i) <= sum_f_R0 (fun j => G i j * Rabs (x j - y j)) n.

Lemma dsupw_nonneg (x y : nat -> R) : 0 <= dsupw d n x y.
Proof.
  unfold dsupw. apply Rle_trans with (Rabs (x 0%nat - y 0%nat) / d 0%nat).
  - unfold Rdiv. apply Rmult_le_pos; [apply Rabs_pos|].
    left. apply Rinv_0_lt_compat. apply Hd.
  - apply (vmax_ge (fun k => Rabs (x k - y k) / d k) n 0%nat). lia.
Qed.

Lemma dsupw_bound (x y : nat -> R) (j : nat) : (j <= n)%nat ->
  Rabs (x j - y j) <= dsupw d n x y * d j.
Proof.
  intro Hj.
  assert (Hdj : 0 < d j) by apply Hd.
  assert (H : Rabs (x j - y j) / d j <= dsupw d n x y)
    by (unfold dsupw; apply (vmax_ge (fun k => Rabs (x k - y k) / d k) n j); exact Hj).
  assert (H2 : (Rabs (x j - y j) / d j) * d j <= dsupw d n x y * d j)
    by (apply Rmult_le_compat_r; lra).
  assert (Hid : (Rabs (x j - y j) / d j) * d j = Rabs (x j - y j))
    by (field; lra).
  lra.
Qed.

(* ================================================================== *)
(*  SMALL-GAIN PONDERADO EN DIMENSION n                               *)
(* ================================================================== *)
Theorem weighted_small_gain (x y : nat -> R) :
  dsupw d n (Phi x) (Phi y) <= q * dsupw d n x y.
Proof.
  set (M := dsupw d n x y).
  assert (HM : 0 <= M) by apply dsupw_nonneg.
  unfold dsupw. apply vmax_lub. intros i Hi.
  assert (Hdi : 0 < d i) by apply Hd.
  (* |Phi x i - Phi y i| <= (sum_j G i j * d j) * M <= q * d i * M *)
  assert (Hstep1 : Rabs (Phi x i - Phi y i)
                   <= sum_f_R0 (fun j => G i j * Rabs (x j - y j)) n)
    by (apply HPhi; exact Hi).
  assert (Hstep2 : sum_f_R0 (fun j => G i j * Rabs (x j - y j)) n
                   <= sum_f_R0 (fun j => (G i j * d j) * M) n).
  { apply sum_f_R0_le_pt. intros j Hj.
    assert (Hxy : Rabs (x j - y j) <= M * d j) by (apply dsupw_bound; exact Hj).
    assert (HGij : 0 <= G i j) by apply HG.
    assert (G i j * Rabs (x j - y j) <= G i j * (M * d j))
      by (apply Rmult_le_compat_l; lra).
    lra. }
  rewrite sum_f_R0_mult_r in Hstep2.
  assert (Hstep3 : sum_f_R0 (fun j => G i j * d j) n * M <= (q * d i) * M).
  { apply Rmult_le_compat_r; [lra | apply Hrow; exact Hi]. }
  assert (Hfin : Rabs (Phi x i - Phi y i) <= q * d i * M) by lra.
  assert (Hgoal : Rabs (Phi x i - Phi y i) / d i <= (q * d i * M) / d i).
  { unfold Rdiv. apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; lra | lra]. }
  assert (Hid : (q * d i * M) / d i = q * M) by (field; lra).
  unfold M in *. lra.
Qed.

End WeightedSmallGain.

(* ================================================================== *)
(*  LA OBSTRUCCION DE LAS COPIAS EMA                                  *)
(*  Toda fila que sea COMBINACION CONVEXA suma exactamente 1 sin      *)
(*  ponderar. Por eso descongelar los teachers NO se arregla con el   *)
(*  small-gain de norma del maximo lisa.                              *)
(* ================================================================== *)

Lemma convex_row_sum_is_one (a : R) (Ha : 0 <= a <= 1) :
  Rabs a + Rabs (1 - a) = 1.
Proof.
  rewrite (Rabs_right a) by lra. rewrite (Rabs_right (1 - a)) by lra. ring.
Qed.

(* Fila del teacher EMA: p'_{t+1} = (1-beta) p'_t + beta p_t *)
Theorem ema_row_blocks_unweighted (beta : R) (Hb : 0 <= beta <= 1) :
  ~ (Rabs beta + Rabs (1 - beta) < 1).
Proof.
  rewrite (convex_row_sum_is_one beta Hb). lra.
Qed.

(* Fila de la persona: el termino de conducta se SUMA sobre 1, no compite *)
Theorem person_row_ge_one (lam eta Lpp Lpe : R)
  (Hlam : 0 <= lam <= 1) (Heta : 0 <= eta)
  (HLpp : 0 <= Lpp) (HLpe : 0 <= Lpe) :
  1 <= (Rabs (1 - lam) + eta * Lpp) + Rabs lam + eta * Lpe.
Proof.
  rewrite (Rabs_right lam) by lra. rewrite (Rabs_right (1 - lam)) by lra.
  assert (0 <= eta * Lpp) by (apply Rmult_le_pos; lra).
  assert (0 <= eta * Lpe) by (apply Rmult_le_pos; lra).
  lra.
Qed.

(* --- El rescate: PONDERAR. Con d0 < d1 la fila del teacher si baja de 1 --- *)
Theorem ema_row_weighted_ok (beta d0 d1 : R)
  (Hb : 0 < beta <= 1) (Hd0 : 0 < d0) (Hd1 : 0 < d1) (Hlt : d0 < d1) :
  Rabs beta * d0 + Rabs (1 - beta) * d1 < 1 * d1.
Proof.
  rewrite (Rabs_right beta) by lra. rewrite (Rabs_right (1 - beta)) by lra.
  assert (beta * d0 < beta * d1) by (apply Rmult_lt_compat_l; lra).
  lra.
Qed.

(* --- ...pero al costo de la fila del jugador: crece con d1 --- *)
Theorem person_row_weighted_increases_in_d1
  (lam eta Lpp Lpe d0 d1 d1' d2 : R)
  (Hlam : 0 <= lam) (Hle : d1 <= d1') :
  (Rabs (1 - lam) + eta * Lpp) * d0 + Rabs lam * d1 + eta * Lpe * d2
  <= (Rabs (1 - lam) + eta * Lpp) * d0 + Rabs lam * d1' + eta * Lpe * d2.
Proof.
  assert (Rabs lam * d1 <= Rabs lam * d1')
    by (apply Rmult_le_compat_l; [apply Rabs_pos | exact Hle]).
  lra.
Qed.
