(* ==================================================================== *)
(* CoupledFreeEnergyIsLyapunov.v                                        *)
(*                                                                      *)
(* DOS JUGADORES, UNA ENERGIA LIBRE. Cada jugador lee al otro como una  *)
(* region mas (Apendice K.13). Si los dos puntuan el ENCUENTRO con el   *)
(* mismo numero (acoplamiento reciproco: el circuito QK de E es el de P *)
(* traspuesto), todas las regiones -- los dos repertorios y el          *)
(* encuentro, contado UNA vez -- comparten una funcion de particion     *)
(*        Phi = ln Z,   Z = sum_k exp(a_k)  sobre la UNION.             *)
(* La union se describe con dos indicadores de pertenencia sP, sE       *)
(* (1 si la region es de P / de E; el encuentro es de los dos), con     *)
(* sP + sE - sP sE = 1 en cada region.                                  *)
(*                                                                      *)
(* Se prueba, para cualquier numero de regiones y de encuentros:        *)
(*  cfe_Z_split: Z = Z_P + Z_E - X (X = lo compartido).                 *)
(*  cfe_first_order_split: si un paso mueve cada logit en               *)
(*    u_k + v_k + c_k -- u la parte que P ve moviendo su estado, v la   *)
(*    de E, c el termino cruzado del encuentro bilineal --, el termino  *)
(*    de primer orden de Phi es N_P/Z + N_E/Z + <c>_w: LOS TERMINOS     *)
(*    CRUZADOS SE CANCELAN porque el encuentro es UN logit visto desde  *)
(*    los dos lados. cfe_share_form lo escribe como                     *)
(*    (Z_P/Z) m_P + (Z_E/Z) m_E, con m_X la media del cambio de logit   *)
(*    en la atencion PROPIA de X -- la forma del lazo de la             *)
(*    Proposicion 24 (fel_mean_dot), pesada por la parte de la          *)
(*    particion conjunta que X posee.                                   *)
(*  cfe_ascent / cfe_descent: cotas de un paso para ln Z en los logits  *)
(*    (exp x >= 1+x; exp x <= 1+x+2x^2 para x <= 1/2, ln y <= y-1).     *)
(*  cfe_coupled_step: si los dos lazos son disipativos                  *)
(*    (m_P <= -D_P, m_E <= -D_E), un paso del juego acoplado baja Phi   *)
(*    en al menos (Z_P/Z) D_P + (Z_E/Z) D_E menos el termino cruzado    *)
(*    y el resto de segundo orden: Phi es funcion de Lyapunov del MAPA  *)
(*    ACOPLADO, no solo de un jugador con regiones dadas.               *)
(*  cfe_coercive: ln Z >= todo logit (y por lo tanto, con el origen     *)
(*    interior al casco de cada banco, Phi crece al menos linealmente). *)
(*  cfe_rescaled_symmetric / cfe_asymmetry_is_the_preconditioner: en un *)
(*    equilibrio el Jacobiano es D H con H simetrica y D diagonal       *)
(*    positiva (las razones Z/Z_P, Z/Z_E); su parte antisimetrica es    *)
(*    EXACTAMENTE (d_i - d_j) H_ij, y el reescalado diagonal            *)
(*    S = D^(1/2) la anula: S^-1 (D H) S es simetrica. La asimetria     *)
(*    kappa medida en K.13 es un efecto de unidades (Proposicion        *)
(*    7(iii-bis)), no una perturbacion.                                 *)
(*  cfe_nonreciprocal_no_real_eigenvalue: sin reciprocidad (E puntua el *)
(*    encuentro con el signo opuesto, persecucion-huida) la             *)
(*    linealizacion [[-h,-g],[g,-h]] no tiene autovalor real si g<>0:   *)
(*    sin reciprocidad, la rotacion aparece aun con lazos simetricos.   *)
(*  cfe_nonsymmetric_loop_rotates: y CON reciprocidad, un lazo propio   *)
(*    disipativo pero no simetrico, K = -k I + w R (k > 0, w <> 0),     *)
(*    sobre un bloque de covarianza s I ya da autovalores no reales:    *)
(*    la reciprocidad excluye la rotacion SOLO con lazos simetricos     *)
(*    (rama saciada, Proposicion 25(iv)). Podar esa condicion del       *)
(*    enunciado lo vuelve falso, y este teorema lo exhibe.              *)
(*  cfe_witness: no vacuidad (un banco de P, uno de E, un encuentro).   *)
(*  cfe_Phi_ordinal_split / cfe_ordinal_potential(_strict): POTENCIAL   *)
(*    ORDINAL (Monderer-Shapley): Phi = ln (Z_P + banco propio de E),   *)
(*    asi que con e fijo Phi sube y baja con el costo propio de P.      *)
(*  cfe_alternating_step: actualizando por turnos, cada paso propio que *)
(*    baja el costo propio baja Phi, SIN cota de paso conjunta.         *)
(*  cfe_own_block_is_variance / cfe_own_block_nonneg: el bloque propio  *)
(*    es una varianza; la divergencia del campo es -(Var_P + Var_E).    *)
(*    En el plano (un estado escalar por jugador) Bendixson-Dulac       *)
(*    prohibe ciclos para CUALQUIER acoplamiento; Bendixson no se       *)
(*    mecaniza aca (topologia planar, como la Proposicion 13).          *)
(*  cfe_reciprocal_cross_is_square / cfe_same_sign_is_not_reciprocal / *)
(*    cfe_negative_cross_product_rotates: el encuentro entra como lugar *)
(*    y como puntuacion; el producto cruzado es c(1+gx)(1+cgx), un      *)
(*    cuadrado si c = 1 y negativo en una ventana si c > 0, c <> 1: EL  *)
(*    EJE ES LA RECIPROCIDAD, NO EL SIGNO.                              *)
(*                                                                      *)
(* ALCANCE. Se prueban la identidad, el paso de un descenso y el        *)
(* reescalado; la forma del lazo de cada jugador (m_X <= -D_X) entra    *)
(* como premisa, que FreeEnergyIsFastLyapunov.v identifica con          *)
(* eta g^T K g. El paso al limite (orbita acotada => converge al        *)
(* conjunto de equilibrios, LaSalle/Lojasiewicz) y la realidad del      *)
(* espectro de una matriz simetrica real no se mecanizan aca. Las       *)
(* copias EMA vivas sobre el mapa acoplado NO estan cubiertas: Phi no   *)
(* es conjuntamente convexa (el encuentro es bilineal) y la monotonia   *)
(* que usa fel_ema_lyapunov falla.                                      *)
(*                                                                      *)
(* 26 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                          *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.
Open Scope R_scope.

Lemma cfe_sum_nonneg (f : nat -> R) (n : nat) :
  (forall k, (k <= n)%nat -> 0 <= f k) -> 0 <= sum_f_R0 f n.
Proof.
  induction n as [| n IH]; intro H; simpl.
  - apply H; lia.
  - apply Rplus_le_le_0_compat; [apply IH; intros; apply H; lia | apply H; lia].
Qed.

Lemma cfe_sum_ge_term (f : nat -> R) (n k : nat) :
  (forall j, (j <= n)%nat -> 0 <= f j) -> (k <= n)%nat -> f k <= sum_f_R0 f n.
Proof.
  induction n as [| n IH]; intros H Hk; simpl.
  - replace k with 0%nat by lia. lra.
  - destruct (Nat.eq_dec k (S n)) as [-> | Hne].
    + assert (0 <= sum_f_R0 f n) by (apply cfe_sum_nonneg; intros; apply H; lia). lra.
    + assert (f k <= sum_f_R0 f n) by (apply IH; [intros; apply H; lia | lia]).
      assert (0 <= f (S n)) by (apply H; lia). lra.
Qed.

Section Coupled.
Variables (n : nat) (a sP sE : nat -> R).

Definition cfe_Zw (s : nat -> R) : R := sum_f_R0 (fun k => s k * exp (a k)) n.
Definition cfe_Z : R := mej_Z n a.
Definition cfe_ZP : R := cfe_Zw sP.
Definition cfe_ZE : R := cfe_Zw sE.
Definition cfe_X : R := cfe_Zw (fun k => sP k * sE k).
Definition cfe_Phi : R := ln cfe_Z.
Definition cfe_mean (x : nat -> R) : R := sum_f_R0 (fun k => mej_w n a k * x k) n.

Lemma cfe_Z_pos : 0 < cfe_Z.
Proof. apply mej_Z_pos. Qed.

(* La particion de la union es la suma de las dos propias menos lo compartido. *)
Theorem cfe_Z_split :
  (forall k, (k <= n)%nat -> sP k + sE k - sP k * sE k = 1) ->
  cfe_Z = cfe_ZP + cfe_ZE - cfe_X.
Proof.
  intro Hcov. unfold cfe_Z, cfe_ZP, cfe_ZE, cfe_X, cfe_Zw, mej_Z.
  rewrite (mej_sum_ext (fun k => exp (a k))
             (fun k => sP k * exp (a k) + sE k * exp (a k) + (-1) * (sP k * sE k * exp (a k)))).
  - rewrite !mej_sum_add, mej_sum_scal. ring.
  - intros k Hk. specialize (Hcov k Hk).
    replace (sP k * exp (a k) + sE k * exp (a k) + -1 * (sP k * sE k * exp (a k)))
      with ((sP k + sE k - sP k * sE k) * exp (a k)) by ring.
    rewrite Hcov. ring.
Qed.

(* PRIMER ORDEN: los terminos cruzados se cancelan. *)
Definition cfe_N (s x : nat -> R) : R := sum_f_R0 (fun k => s k * exp (a k) * x k) n.

Theorem cfe_first_order_split (u v c : nat -> R) :
  (forall k, (k <= n)%nat -> sP k * u k = u k) ->
  (forall k, (k <= n)%nat -> sE k * v k = v k) ->
  cfe_mean (fun k => u k + v k + c k) = cfe_N sP u / cfe_Z + cfe_N sE v / cfe_Z + cfe_mean c.
Proof.
  intros Hu Hv. unfold cfe_mean, cfe_N, cfe_Z, mej_w.
  pose proof (mej_Z_pos n a) as HZ.
  rewrite (mej_sum_ext _ (fun k => / mej_Z n a * (sP k * exp (a k) * u k)
                                 + / mej_Z n a * (sE k * exp (a k) * v k)
                                 + exp (a k) / mej_Z n a * c k)).
  - rewrite !mej_sum_add, !mej_sum_scal. unfold Rdiv. ring.
  - intros k Hk. rewrite <- (Hu k Hk) at 1. rewrite <- (Hv k Hk) at 1. field. lra.
Qed.

(* La misma identidad en la forma del lazo: parte de la particion por media propia. *)
Theorem cfe_share_form (u v c : nat -> R) :
  0 < cfe_ZP -> 0 < cfe_ZE ->
  (forall k, (k <= n)%nat -> sP k * u k = u k) ->
  (forall k, (k <= n)%nat -> sE k * v k = v k) ->
  cfe_mean (fun k => u k + v k + c k)
  = (cfe_ZP / cfe_Z) * (cfe_N sP u / cfe_ZP) + (cfe_ZE / cfe_Z) * (cfe_N sE v / cfe_ZE) + cfe_mean c.
Proof.
  intros HP HE Hu Hv. rewrite (cfe_first_order_split u v c Hu Hv).
  pose proof cfe_Z_pos. field. repeat split; lra.
Qed.

Lemma cfe_shift (x : nat -> R) :
  mej_Z n (fun k => a k + x k) = mej_Z n a * sum_f_R0 (fun k => mej_w n a k * exp (x k)) n.
Proof.
  unfold mej_Z at 1. rewrite <- mej_sum_scal.
  apply mej_sum_ext. intros k _. unfold mej_w. rewrite exp_plus.
  pose proof (mej_Z_pos n a). field. lra.
Qed.

(* Convexidad en los logits, sin derivadas. *)
Theorem cfe_ascent (x : nat -> R) :
  cfe_Phi + cfe_mean x <= ln (mej_Z n (fun k => a k + x k)).
Proof.
  set (m := cfe_mean x).
  assert (Hw : sum_f_R0 (mej_w n a) n = 1) by apply mej_w_sum.
  assert (HS : exp m <= sum_f_R0 (fun k => mej_w n a k * exp (x k)) n).
  { assert (Hlow : sum_f_R0 (fun k => mej_w n a k * (exp m * (1 + (x k - m)))) n
                   <= sum_f_R0 (fun k => mej_w n a k * exp (x k)) n).
    { apply mej_sum_le. intros k _. apply Rmult_le_compat_l; [left; apply mej_w_pos |].
      replace (x k) with (m + (x k - m)) at 2 by ring. rewrite exp_plus.
      apply Rmult_le_compat_l; [left; apply exp_pos | apply exp_ineq1_le]. }
    rewrite (mej_sum_ext _ (fun k => exp m * mej_w n a k + exp m * (mej_w n a k * x k) + (- (exp m * m)) * mej_w n a k))
      in Hlow by (intros; ring).
    rewrite !mej_sum_add, !mej_sum_scal, Hw in Hlow. unfold m, cfe_mean in *. lra. }
  unfold cfe_Phi, cfe_Z. rewrite cfe_shift.
  pose proof (mej_Z_pos n a) as HZ.
  assert (HSpos : 0 < sum_f_R0 (fun k => mej_w n a k * exp (x k)) n)
    by (apply (Rlt_le_trans _ (exp m)); [apply exp_pos | exact HS]).
  rewrite ln_mult by assumption. apply Rplus_le_compat_l.
  rewrite <- (ln_exp m) at 1. apply fel_ln_le; [apply exp_pos | exact HS].
Qed.

(* Descenso de un paso: x_k <= 1/2 y x_k^2 <= B. *)
Theorem cfe_descent (x : nat -> R) (B : R) :
  (forall k, (k <= n)%nat -> x k <= /2) ->
  (forall k, (k <= n)%nat -> x k * x k <= B) ->
  ln (mej_Z n (fun k => a k + x k)) <= cfe_Phi + cfe_mean x + 2 * B.
Proof.
  intros Hhalf HB.
  set (S := sum_f_R0 (fun k => mej_w n a k * exp (x k)) n).
  assert (HSpos : 0 < S) by (apply mej_sum_pos; intros; apply Rmult_lt_0_compat; [apply mej_w_pos | apply exp_pos]).
  assert (HSle : S <= 1 + cfe_mean x + 2 * B).
  { assert (H : S <= sum_f_R0 (fun k => mej_w n a k * (1 + x k + 2 * B)) n).
    { apply mej_sum_le. intros k Hk. apply Rmult_le_compat_l; [left; apply mej_w_pos |].
      pose proof (fel_exp_upper (x k) (Hhalf k Hk)) as E1. pose proof (HB k Hk) as E2.
      assert (2 * x k * x k = 2 * (x k * x k)) by ring. lra. }
    rewrite (mej_sum_ext _ (fun k => (1 + 2 * B) * mej_w n a k + mej_w n a k * x k)) in H by (intros; ring).
    rewrite mej_sum_add, mej_sum_scal, mej_w_sum in H. unfold cfe_mean. lra. }
  unfold cfe_Phi, cfe_Z. rewrite cfe_shift. fold S.
  pose proof (mej_Z_pos n a) as HZ.
  rewrite ln_mult by lra. pose proof (mej_ln_le S HSpos). lra.
Qed.

(* EL PASO ACOPLADO: con los dos lazos disipativos, Phi baja. *)
Theorem cfe_coupled_step (u v c : nat -> R) (DP DE B : R) :
  0 < cfe_ZP -> 0 < cfe_ZE ->
  (forall k, (k <= n)%nat -> sP k * u k = u k) ->
  (forall k, (k <= n)%nat -> sE k * v k = v k) ->
  cfe_N sP u / cfe_ZP <= - DP ->
  cfe_N sE v / cfe_ZE <= - DE ->
  (forall k, (k <= n)%nat -> u k + v k + c k <= /2) ->
  (forall k, (k <= n)%nat -> (u k + v k + c k) * (u k + v k + c k) <= B) ->
  ln (mej_Z n (fun k => a k + (u k + v k + c k)))
  <= cfe_Phi - (cfe_ZP / cfe_Z) * DP - (cfe_ZE / cfe_Z) * DE + cfe_mean c + 2 * B.
Proof.
  intros HP HE Hu Hv HmP HmE Hh HB.
  pose proof (cfe_descent (fun k => u k + v k + c k) B Hh HB) as Hd.
  rewrite (cfe_share_form u v c HP HE Hu Hv) in Hd.
  pose proof cfe_Z_pos as HZ.
  assert (HsP : 0 < cfe_ZP / cfe_Z) by (apply Rdiv_lt_0_compat; lra).
  assert (HsE : 0 < cfe_ZE / cfe_Z) by (apply Rdiv_lt_0_compat; lra).
  assert (H1 : (cfe_ZP / cfe_Z) * (cfe_N sP u / cfe_ZP) <= (cfe_ZP / cfe_Z) * (- DP))
    by (apply Rmult_le_compat_l; lra).
  assert (H2 : (cfe_ZE / cfe_Z) * (cfe_N sE v / cfe_ZE) <= (cfe_ZE / cfe_Z) * (- DE))
    by (apply Rmult_le_compat_l; lra).
  lra.
Qed.

(* COERCIVIDAD: ln Z domina cada logit de la union. *)
Theorem cfe_coercive (k : nat) : (k <= n)%nat -> a k <= cfe_Phi.
Proof.
  intro Hk. unfold cfe_Phi, cfe_Z, mej_Z.
  rewrite <- (ln_exp (a k)) at 1.
  apply fel_ln_le; [apply exp_pos |].
  apply (cfe_sum_ge_term (fun j => exp (a j)) n k); [intros; left; apply exp_pos | exact Hk].
Qed.

(* POTENCIAL ORDINAL: Phi = ln (Z_P + (Z_E - X)), y Z_E - X -- el banco propio de E --
   no depende del estado de P. *)
Theorem cfe_Phi_ordinal_split :
  (forall k, (k <= n)%nat -> sP k + sE k - sP k * sE k = 1) ->
  cfe_Phi = ln (cfe_ZP + (cfe_ZE - cfe_X)).
Proof.
  intro Hcov. unfold cfe_Phi. rewrite (cfe_Z_split Hcov). f_equal. ring.
Qed.

(* EL BLOQUE PROPIO ES UNA VARIANZA: sum w (r - m)^2 = <r^2> - <r>^2 >= 0.  Con el logit
   p.r_k, la derivada del centroide propio respecto del estado propio es esta varianza,
   asi que la divergencia del campo -g es -(Var_P + Var_E) <= 0. *)
Theorem cfe_own_block_is_variance (r : nat -> R) :
  sum_f_R0 (fun k => mej_w n a k * ((r k - cfe_mean r) * (r k - cfe_mean r))) n
  = cfe_mean (fun k => r k * r k) - cfe_mean r * cfe_mean r.
Proof.
  set (m := cfe_mean r).
  rewrite (mej_sum_ext _ (fun k => mej_w n a k * (r k * r k)
                                 + (-2 * m) * (mej_w n a k * r k) + (m * m) * mej_w n a k))
    by (intros; ring).
  rewrite !mej_sum_add, !mej_sum_scal, mej_w_sum. unfold m, cfe_mean. ring.
Qed.

Theorem cfe_own_block_nonneg (r : nat -> R) :
  0 <= cfe_mean (fun k => r k * r k) - cfe_mean r * cfe_mean r.
Proof.
  rewrite <- cfe_own_block_is_variance. apply cfe_sum_nonneg. intros k _.
  apply Rmult_le_pos; [left; apply mej_w_pos | apply Rle_0_sqr].
Qed.

End Coupled.

(* ---- Potencial ordinal (Monderer-Shapley) ---- *)

(* Con el banco propio del otro fijo (A >= 0), Phi = ln (Z_P + A) sube y baja con el costo
   propio de P: todo paso unilateral que baja Z_P baja Phi. *)
Theorem cfe_ordinal_potential (zP zP' A : R) :
  0 < zP' -> 0 <= A -> zP' <= zP -> ln (zP' + A) <= ln (zP + A).
Proof. intros H1 H2 H3. apply fel_ln_le; lra. Qed.

Theorem cfe_ordinal_potential_strict (zP zP' A : R) :
  0 < zP' -> 0 <= A -> zP' < zP -> ln (zP' + A) < ln (zP + A).
Proof. intros H1 H2 H3. apply ln_increasing; lra. Qed.

(* ACTUALIZACION ALTERNADA: mueve P con e fijo, despues E con el nuevo p. El mismo Z se
   parte de las dos maneras (zP' + AE = zE + AP'); cada paso propio baja Phi, y no hace
   falta cota de paso conjunta: el incremento bilineal sólo aparece si mueven a la vez. *)
Theorem cfe_alternating_step (zP zP' AE zE zE' AP' : R) :
  0 < zP' -> 0 <= AE -> zP' <= zP ->
  0 < zE' -> 0 <= AP' -> zE' <= zE ->
  zP' + AE = zE + AP' ->
  ln (zE' + AP') <= ln (zP + AE).
Proof.
  intros H1 H2 H3 H4 H5 H6 Hsplit.
  apply (Rle_trans _ (ln (zE + AP'))).
  - apply cfe_ordinal_potential; lra.
  - rewrite <- Hsplit. apply cfe_ordinal_potential; lra.
Qed.

(* ---- Reciprocidad no es signo ---- *)

(* En el canal escalar, en un equilibrio, el encuentro entra dos veces -- como lugar y
   como puntuacion --, y el producto de los acoplamientos cruzados tiene el signo de
   c (1 + g x)(1 + c g x), x = p e.  Reciproco (c = 1): un cuadrado. *)
Theorem cfe_reciprocal_cross_is_square (g x : R) :
  0 <= 1 * (1 + g * x) * (1 + 1 * g * x).
Proof.
  replace (1 * (1 + g * x) * (1 + 1 * g * x)) with ((1 + g * x) * (1 + g * x)) by ring.
  apply Rle_0_sqr.
Qed.

(* Mismo signo nominal, c = 5 > 0, y aun asi producto negativo: la ventana
   x en (-1/g, -1/(c g)). El signo de c no decide; la igualdad si. *)
Theorem cfe_same_sign_is_not_reciprocal :
  5 * (1 + 1 * (-1/2)) * (1 + 5 * 1 * (-1/2)) < 0.
Proof. lra. Qed.

(* Y un producto cruzado negativo da espectro complejo cuando domina: el discriminante
   del 2x2 [[a,b],[c,d]] es (a-d)^2 + 4 b c. *)
Theorem cfe_negative_cross_product_rotates (a b c d : R) :
  (a - d) * (a - d) + 4 * (b * c) < 0 -> b * c < 0.
Proof. intro H. pose proof (Rle_0_sqr (a - d)) as Hs. unfold Rsqr in Hs. lra. Qed.

(* ---- El espectro: kappa es un efecto de unidades ---- *)

(* La parte antisimetrica de D H es exactamente (d_i - d_j) H_ij. *)
Theorem cfe_asymmetry_is_the_preconditioner (dd : nat -> R) (H : nat -> nat -> R) (i j : nat) :
  H i j = H j i -> dd i * H i j - dd j * H j i = (dd i - dd j) * H i j.
Proof. intro Hs. rewrite <- Hs. ring. Qed.

(* El reescalado S = D^(1/2) simetriza D H. *)
Theorem cfe_rescaled_symmetric (dd s : nat -> R) (H : nat -> nat -> R) (i j : nat) :
  H i j = H j i -> 0 < s i -> 0 < s j -> dd i = s i * s i -> dd j = s j * s j ->
  / s i * (dd i * H i j) * s j = / s j * (dd j * H j i) * s i.
Proof.
  intros Hs Hi Hj Hdi Hdj. rewrite Hdi, Hdj, <- Hs. field. split; lra.
Qed.

(* Y el reescalado conserva los bloques: es diagonal, asi que una entrada propia sigue
   siendo propia y una cruzada sigue siendo cruzada; por eso los teoremas nativos de
   retardo y de copia EMA con bloques simetricos se aplican a la instancia. *)
Theorem cfe_rescaled_block_entry (dd s : nat -> R) (H : nat -> nat -> R) (i j : nat) :
  0 < s i -> dd i = s i * s i ->
  / s i * (dd i * H i j) * s j = s i * H i j * s j.
Proof. intros Hi Hdi. rewrite Hdi. field. lra. Qed.

(* SIN RECIPROCIDAD: la linealizacion de persecucion-huida no tiene autovalor real. *)
Theorem cfe_nonreciprocal_no_real_eigenvalue (h g lam : R) :
  g <> 0 -> 0 < (- h - lam) * (- h - lam) - (- g) * g.
Proof.
  intro Hg.
  assert (0 < g * g) by (apply Rsqr_pos_lt in Hg; unfold Rsqr in Hg; exact Hg).
  pose proof (Rle_0_sqr (- h - lam)) as Hs. unfold Rsqr in Hs.
  lra.
Qed.

(* CON RECIPROCIDAD pero lazo propio no simetrico: el bloque propio de un jugador,
   K (s I) con K = [[-k,-w],[w,-k]], tiene polinomio caracteristico
   (-k s - lam)^2 + (w s)^2, que no se anula para lam real si w <> 0.
   K + K^T = -2k I es definida negativa: el lazo esta en el cono disipativo
   de la Proposicion 24 y el par converge, pero girando. *)
Theorem cfe_nonsymmetric_loop_rotates (k w s lam : R) :
  0 < k -> 0 < s -> w <> 0 ->
  0 < (- k * s - lam) * (- k * s - lam) - (- w * s) * (w * s).
Proof.
  intros Hk Hs Hw.
  assert (Hws : w * s <> 0) by (apply Rmult_integral_contrapositive_currified; lra).
  assert (0 < (w * s) * (w * s)) by
    (apply Rsqr_pos_lt in Hws; unfold Rsqr in Hws; exact Hws).
  pose proof (Rle_0_sqr (- k * s - lam)) as Hq. unfold Rsqr in Hq.
  lra.
Qed.

(* No vacuidad: region 0 = banco de P, 1 = banco de E, 2 = el encuentro. *)
Definition cfe_wP (k : nat) : R := match k with 1%nat => 0 | _ => 1 end.
Definition cfe_wE (k : nat) : R := match k with 0%nat => 0 | _ => 1 end.

Lemma cfe_witness :
  (forall k, (k <= 2)%nat -> cfe_wP k + cfe_wE k - cfe_wP k * cfe_wE k = 1) /\
  cfe_Z 2 (fun _ => 0) = 3 /\
  cfe_ZP 2 (fun _ => 0) cfe_wP = 2 /\
  cfe_ZE 2 (fun _ => 0) cfe_wE = 2 /\
  cfe_X 2 (fun _ => 0) cfe_wP cfe_wE = 1.
Proof.
  repeat split.
  - intros k Hk. destruct k as [| [| [| k]]]; simpl; try lia; ring.
  - unfold cfe_Z, mej_Z. simpl. rewrite exp_0. ring.
  - unfold cfe_ZP, cfe_Zw. simpl. rewrite exp_0. ring.
  - unfold cfe_ZE, cfe_Zw. simpl. rewrite exp_0. ring.
  - unfold cfe_X, cfe_Zw. simpl. rewrite exp_0. ring.
Qed.
