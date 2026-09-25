(* ==================================================================== *)
(* SlowRuleGameFrozenAtFastEquilibrium.v                                *)
(*                                                                      *)
(* EL JUEGO LENTO DE REGLAS (Definicion 7) NO TIENE DINAMICA sobre el    *)
(* mapa acoplado F de 2.2: en TODO punto fijo de F con W_v inyectiva,    *)
(* el campo lento miope se anula. Campo LIBRE: sin atadura saciada, con  *)
(* W_q, W_k, W_v arbitrarias, y para todo lambda' (rigidez de identidad).*)
(*                                                                      *)
(* LA CADENA, en cuatro pasos, todos mecanizados abajo:                  *)
(*                                                                      *)
(* (1) En un punto fijo de F el TEACHER IGUALA AL JUGADOR. De            *)
(*     p' = (1-beta)p' + beta p con beta <> 0 sale p' = p.               *)
(* (2) Entonces el termino de auto-destilacion SE CANCELA EXACTAMENTE y  *)
(*     p = (1-lam)p + lam p' + eta b colapsa a  b = 0, PARA TODO lam.    *)
(*     No hay fuga: lambda' no sostiene el juego lento.                  *)
(* (3) b = sum_i w_i W_v e_i = W_v <e>_w, asi que con W_v inyectiva      *)
(*     b = 0 fuerza <e>_w = 0 (centroide ponderado de las REGIONES).     *)
(* (4) Los DOS gradientes lentos son multiplos de ese mismo <e>_w        *)
(*       grad_Wq ln Z = (1/T) W_k <e>_w p^T                              *)
(*       grad_Wk ln Z = (1/T) W_q p <e>_w^T                              *)
(*     luego ambos se anulan. (grad_Wv = 0 ya por la Observacion 5.)     *)
(*                                                                      *)
(* POR QUE IMPORTA. gbar == 0 implica J = D gbar = 0. Consecuencias:     *)
(*  - El cruce de Hopf del Apendice K.1 pide det J > 0: NO TIENE         *)
(*    INSTANCIA sobre F. El coeficiente l1 no se calculo; se probo que   *)
(*    no hay donde evaluarlo.                                            *)
(*  - La Definicion 8 pide 0 no en spec(J): tampoco se puede satisfacer. *)
(*  - LA DICOTOMIA: o la capa rapida equilibra —y entonces el juego      *)
(*    lento esta congelado— o no equilibra —y entonces la estabilidad    *)
(*    rapida falla por AUSENCIA de equilibrio, no por inestabilidad—.    *)
(*    <e>_w = 0 pide que 0 este en el casco convexo de las regiones,     *)
(*    porque los pesos softmax son estrictamente positivos.              *)
(*                                                                      *)
(* LA CAUSA RAIZ, y lo que habria que cambiar: F = -ln Z no depende de   *)
(* W_v (Observacion 5) y su gradiente en theta es proporcional al MISMO  *)
(* <e>_w del que b es imagen lineal. O sea: la ruta deja de sorprender *)
(* y el paso residual se detiene son LA MISMA condicion. La propia     *)
(* Observacion 5 ya nombra el arreglo —mover W_v exige otro objetivo,   *)
(* p. ej. un error de prediccion completo—; lo que este archivo muestra *)
(* es que esa salvedad no es una nota al pie sino la que sostiene todo   *)
(* el juego lento.                                                       *)
(*                                                                      *)
(* ALCANCE, sin inflar. NO refuta el Teorema 1, que es un teorema        *)
(* condicional correcto sobre la EDO lenta; muestra que su objeto es el  *)
(* campo cero en la instancia softmax de la Definicion 7. Las clausuras  *)
(* del paper sobre objetos REDUCIDOS (par escalar con EMA congeladas,    *)
(* rama saciada, instancia LQ de la Proposicion 9 —donde gbar = J theta  *)
(* es no nulo porque su capa rapida NO es el mapa residual de atencion—) *)
(* no quedan tocadas. Lo que queda tocado es la lectura de esas          *)
(* clausuras como si hablaran de F.                                      *)
(*                                                                      *)
(* La inyectividad de W_v es hipotesis EXACTA, con contraejemplo dentro  *)
(* del archivo: con la matriz singular, un punto en equilibrio rapido    *)
(* tiene gradiente lento 1/2. Podar la hipotesis rompe la compilacion.   *)
(*                                                                      *)
(* 0 Admitted, 0 Axiom, 0 Hypothesis.                                   *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.RankOnePrimitives.
Open Scope R_scope.

(* ---- vectores y matrices como funciones sobre 0..d ---- *)

Definition satdot (d : nat) (u v : nat -> R) : R := sum_f_R0 (fun l => u l * v l) d.

Definition satmv (d : nat) (M : nat -> nat -> R) (u : nat -> R) : nat -> R :=
  fun k => sum_f_R0 (fun l => M k l * u l) d.

Definition satmvT (d : nat) (M : nat -> nat -> R) (u : nat -> R) : nat -> R :=
  fun k => sum_f_R0 (fun l => M l k * u l) d.

(* ---- la capa de atencion (Definicion 1 / Definicion 7) ---- *)

Definition satalpha (d : nat) (Wq Ccal : nat -> nat -> R) (p : nat -> R) (i : nat) : R :=
  satdot d (satmv d Wq p) (Ccal i).

Definition satexp (d : nat) (Wq Ccal : nat -> nat -> R) (T : R) (p : nat -> R) (i : nat) : R :=
  exp (satalpha d Wq Ccal p i / T).

Definition satZ (nR d : nat) (Wq Ccal : nat -> nat -> R) (T : R) (p : nat -> R) : R :=
  sum_f_R0 (satexp d Wq Ccal T p) nR.

Definition satweight (nR d : nat) (Wq Ccal : nat -> nat -> R) (T : R) (p : nat -> R) (i : nat) : R :=
  satexp d Wq Ccal T p i / satZ nR d Wq Ccal T p.

(* el centroide ponderado de las regiones, <C>_w *)
Definition satcbar (nR d : nat) (Wq Ccal : nat -> nat -> R) (T : R) (p : nat -> R) : nat -> R :=
  fun l => sum_f_R0 (fun i => satweight nR d Wq Ccal T p i * Ccal i l) nR.

(* la rama saciada: V_i = c Wq^T C_i  (Observacion 10/11) *)
Definition satV (d : nat) (Wq Ccal : nat -> nat -> R) (c : R) (i : nat) : nat -> R :=
  fun k => c * satmvT d Wq (Ccal i) k.

(* la conducta b = sum_i w_i V_i *)
Definition satb (nR d : nat) (Wq Ccal : nat -> nat -> R) (T c : R) (p : nat -> R) : nat -> R :=
  fun k => sum_f_R0 (fun i => satweight nR d Wq Ccal T p i * satV d Wq Ccal c i k) nR.

(* los dos gradientes lentos miopes de ln Z (Definicion 7) *)
Definition satgradWq (nR d : nat) (Wq Wk Ccal : nat -> nat -> R) (T : R) (p : nat -> R)
  : nat -> nat -> R :=
  fun i k => / T * (satmv d Wk (satcbar nR d Wq Ccal T p) i * p k).

Definition satgradWk (nR d : nat) (Wq Ccal : nat -> nat -> R) (T : R) (p : nat -> R)
  : nat -> nat -> R :=
  fun i k => / T * (satmv d Wq p i * satcbar nR d Wq Ccal T p k).

(* ==================================================================== *)
(* 1. El nucleo algebraico: b es c veces Wq^T aplicado al centroide.     *)
(* ==================================================================== *)

Lemma satb_is_c_WqT_centroid (nR d : nat) (Wq Ccal : nat -> nat -> R) (T c : R)
      (p : nat -> R) (k : nat) :
  satb nR d Wq Ccal T c p k = c * satmvT d Wq (satcbar nR d Wq Ccal T p) k.
Proof.
  unfold satb, satV, satmvT, satcbar.
  transitivity (sum_f_R0 (fun i => sum_f_R0
     (fun l => satweight nR d Wq Ccal T p i * (c * (Wq l k * Ccal i l))) d) nR).
  - apply sum_f_R0_ext. intros i _.
    rewrite sum_f_R0_scal_l. rewrite sum_f_R0_scal_l. reflexivity.
  - rewrite (sum_f_R0_swap
      (fun i l => satweight nR d Wq Ccal T p i * (c * (Wq l k * Ccal i l))) nR d).
    rewrite <- sum_f_R0_scal_l.
    apply sum_f_R0_ext. intros l _.
    rewrite <- sum_f_R0_scal_l. rewrite <- sum_f_R0_scal_l.
    apply sum_f_R0_ext. intros i _.
    ring.
Qed.

(* ==================================================================== *)
(* 2. El equilibrio rapido fuerza centroide cero, y el campo lento se anula. *)
(* ==================================================================== *)

Definition WqT_injective (d : nat) (Wq : nat -> nat -> R) : Prop :=
  forall v : nat -> R,
    (forall k, (k <= d)%nat -> satmvT d Wq v k = 0) ->
    (forall k, (k <= d)%nat -> v k = 0).

Theorem satiated_equilibrium_forces_zero_centroid
  (nR d : nat) (Wq Ccal : nat -> nat -> R) (T c : R) (p : nat -> R) :
  c <> 0 ->
  WqT_injective d Wq ->
  (forall k, (k <= d)%nat -> satb nR d Wq Ccal T c p k = 0) ->
  forall k, (k <= d)%nat -> satcbar nR d Wq Ccal T p k = 0.
Proof.
  intros Hc Hinj Hb. apply Hinj. intros k Hk.
  specialize (Hb k Hk). rewrite satb_is_c_WqT_centroid in Hb.
  destruct (Rmult_integral _ _ Hb) as [H | H].
  - contradiction.
  - exact H.
Qed.

Theorem satiated_slow_field_vanishes
  (nR d : nat) (Wq Wk Ccal : nat -> nat -> R) (T c : R) (p : nat -> R) :
  c <> 0 ->
  WqT_injective d Wq ->
  (forall k, (k <= d)%nat -> satb nR d Wq Ccal T c p k = 0) ->
  (forall i k, (i <= d)%nat -> (k <= d)%nat -> satgradWq nR d Wq Wk Ccal T p i k = 0)
  /\ (forall i k, (i <= d)%nat -> (k <= d)%nat -> satgradWk nR d Wq Ccal T p i k = 0).
Proof.
  intros Hc Hinj Hb.
  assert (Hz : forall k, (k <= d)%nat -> satcbar nR d Wq Ccal T p k = 0).
  { apply satiated_equilibrium_forces_zero_centroid with (c := c); assumption. }
  split.
  - intros i k Hi Hk. unfold satgradWq, satmv.
    assert (H0 : sum_f_R0 (fun l => Wk i l * satcbar nR d Wq Ccal T p l) d = 0).
    { apply sum_f_R0_zero. intros l Hl. rewrite Hz by assumption. ring. }
    rewrite H0. ring.
  - intros i k Hi Hk. unfold satgradWk. rewrite Hz by assumption. ring.
Qed.

(* ==================================================================== *)
(* 3. No vacuidad: la regla identidad SI satisface la hipotesis.         *)
(* ==================================================================== *)

Definition satidmat : nat -> nat -> R := fun i j => delta j i.

Lemma identity_rule_is_injective (d : nat) : WqT_injective d satidmat.
Proof.
  intros v Hv k Hk. specialize (Hv k Hk).
  unfold satmvT, satidmat in Hv.
  rewrite (sum_delta v k d Hk) in Hv. exact Hv.
Qed.

(* ==================================================================== *)
(* 4. La cautela no es decorativa: con Wq SINGULAR la conclusion falla.  *)
(*    d = 1 (dos coordenadas), nR = 1 (dos regiones), T = 1, c = -1.     *)
(* ==================================================================== *)

Definition Wq_w : nat -> nat -> R :=
  fun i j => match i, j with | O, O => 1 | _, _ => 0 end.

Definition Ccal_w : nat -> nat -> R :=
  fun i l => match i, l with
             | O, O => 1 | O, S O => 1
             | S O, O => -1 | _, _ => 0 end.

Definition p_w : nat -> R := fun l => match l with | S O => 1 | _ => 0 end.

Lemma sum2 (f : nat -> R) : sum_f_R0 f 1 = f 0%nat + f 1%nat.
Proof. reflexivity. Qed.

Lemma w_alpha_zero : forall i, satalpha 1 Wq_w Ccal_w p_w i = 0.
Proof.
  intro i. unfold satalpha, satdot, satmv, Wq_w, p_w.
  rewrite !sum2. cbv beta. ring.
Qed.

Lemma w_exp_one : forall i, satexp 1 Wq_w Ccal_w 1 p_w i = 1.
Proof.
  intro i. unfold satexp. rewrite w_alpha_zero.
  replace (0 / 1) with 0 by field. apply exp_0.
Qed.

Lemma w_Z_two : satZ 1 1 Wq_w Ccal_w 1 p_w = 2.
Proof. unfold satZ. rewrite sum2. cbv beta. rewrite !w_exp_one. ring. Qed.

Lemma w_weight_half : forall i, satweight 1 1 Wq_w Ccal_w 1 p_w i = 1 / 2.
Proof.
  intro i. unfold satweight. rewrite w_exp_one, w_Z_two. reflexivity.
Qed.

(* el testigo ESTA en equilibrio rapido: b = 0 en las dos coordenadas *)
Lemma w_is_fast_equilibrium :
  forall k, (k <= 1)%nat -> satb 1 1 Wq_w Ccal_w 1 (-1) p_w k = 0.
Proof.
  intros k Hk. unfold satb, satV, satmvT.
  rewrite !sum2. cbv beta. rewrite !w_weight_half. unfold Wq_w, Ccal_w.
  destruct k as [| k']; [cbv beta iota; field |].
  destruct k' as [| k'']; [cbv beta iota; field | exfalso; lia].
Qed.

(* y sin embargo el centroide NO es cero *)
Lemma w_centroid_nonzero : satcbar 1 1 Wq_w Ccal_w 1 p_w 1 = 1 / 2.
Proof.
  unfold satcbar. rewrite sum2. cbv beta. rewrite !w_weight_half.
  unfold Ccal_w. cbv beta iota. field.
Qed.

(* ... y el campo lento TAMPOCO: vale 1/2, no 0 *)
Lemma w_slow_field_nonzero :
  satgradWq 1 1 Wq_w satidmat Ccal_w 1 p_w 1 1 = 1 / 2.
Proof.
  unfold satgradWq, satmv. rewrite sum2. cbv beta.
  unfold satcbar. rewrite !sum2. cbv beta. rewrite !w_weight_half.
  unfold satidmat, Ccal_w, p_w. cbv beta iota.
  rewrite delta_diag, (delta_offdiag 0 1) by lia. field.
Qed.

(* la razon exacta: para este Wq la hipotesis de inyectividad es FALSA *)
Lemma w_WqT_not_injective : ~ WqT_injective 1 Wq_w.
Proof.
  intro H. unfold WqT_injective in H.
  assert (Hz : forall k, (k <= 1)%nat -> satmvT 1 Wq_w p_w k = 0).
  { intros k Hk. unfold satmvT. rewrite sum2. cbv beta. unfold Wq_w, p_w.
    destruct k as [| k']; [cbv beta iota; ring |].
    destruct k' as [| k'']; [cbv beta iota; ring | exfalso; lia]. }
  specialize (H p_w Hz 1%nat (le_n 1)). unfold p_w in H. cbv beta iota in H. lra.
Qed.

(* ==================================================================== *)
(* 5. EL CASO GENERAL: campo libre, W_v arbitraria, todo lambda'.        *)
(*    Los pasos (1)-(4) del encabezado, en orden.                        *)
(* ==================================================================== *)

(* (1) en un punto fijo de F el teacher iguala al jugador *)
Lemma teacher_equals_player (beta pt p : R) :
  beta <> 0 -> pt = (1 - beta) * pt + beta * p -> pt = p.
Proof.
  intros Hb Hfix.
  assert (H : beta * (p - pt) = 0) by (ring_simplify in Hfix; lra).
  destruct (Rmult_integral _ _ H) as [H1 | H1]; [contradiction | lra].
Qed.

(* (2) entonces el termino de auto-destilacion se cancela y queda b = 0,
       cualquiera sea lambda' -- no hay fuga que sostenga el juego lento *)
Lemma residual_fixed_point_forces_zero_behaviour (lam eta p pt b : R) :
  eta <> 0 -> pt = p -> p = (1 - lam) * p + lam * pt + eta * b -> b = 0.
Proof.
  intros He Hpt Hfix. subst pt.
  assert (H : eta * b = 0) by (ring_simplify in Hfix; lra).
  destruct (Rmult_integral _ _ H) as [H1 | H1]; [contradiction | exact H1].
Qed.

(* the FREE field: keys C_i = W_k e_i, values V_i = W_v e_i, no tie *)
Definition freealpha (d : nat) (Wq Wk Evec : nat -> nat -> R) (p : nat -> R) (i : nat) : R :=
  satdot d (satmv d Wq p) (satmv d Wk (Evec i)).

Definition freeexp (d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R) (p : nat -> R) (i : nat) : R :=
  exp (freealpha d Wq Wk Evec p i / T).

Definition freeZ (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R) (p : nat -> R) : R :=
  sum_f_R0 (freeexp d Wq Wk Evec T p) nR.

Definition freeweight (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R) (p : nat -> R) (i : nat) : R :=
  freeexp d Wq Wk Evec T p i / freeZ nR d Wq Wk Evec T p.

(* the weighted centroid of the REGIONS themselves *)
Definition freeebar (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R) (p : nat -> R) : nat -> R :=
  fun l => sum_f_R0 (fun i => freeweight nR d Wq Wk Evec T p i * Evec i l) nR.

(* the behaviour b = sum_i w_i W_v e_i *)
Definition freeb (nR d : nat) (Wq Wk Wv Evec : nat -> nat -> R) (T : R) (p : nat -> R) : nat -> R :=
  fun k => sum_f_R0 (fun i => freeweight nR d Wq Wk Evec T p i * satmv d Wv (Evec i) k) nR.

Definition freegradWq (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R) (p : nat -> R)
  : nat -> nat -> R :=
  fun i k => / T * (satmv d Wk (freeebar nR d Wq Wk Evec T p) i * p k).

Definition freegradWk (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R) (p : nat -> R)
  : nat -> nat -> R :=
  fun i k => / T * (satmv d Wq p i * freeebar nR d Wq Wk Evec T p k).

(* (3a) b is the linear image of the centroid under W_v *)
Lemma freeb_is_Wv_of_centroid (nR d : nat) (Wq Wk Wv Evec : nat -> nat -> R) (T : R)
      (p : nat -> R) (k : nat) :
  freeb nR d Wq Wk Wv Evec T p k = satmv d Wv (freeebar nR d Wq Wk Evec T p) k.
Proof.
  unfold freeb, satmv, freeebar.
  transitivity (sum_f_R0 (fun i => sum_f_R0
     (fun l => freeweight nR d Wq Wk Evec T p i * (Wv k l * Evec i l)) d) nR).
  - apply sum_f_R0_ext. intros i _. rewrite sum_f_R0_scal_l. reflexivity.
  - rewrite (sum_f_R0_swap
      (fun i l => freeweight nR d Wq Wk Evec T p i * (Wv k l * Evec i l)) nR d).
    apply sum_f_R0_ext. intros l _.
    rewrite <- sum_f_R0_scal_l.
    apply sum_f_R0_ext. intros i _. ring.
Qed.

Definition Wv_injective (d : nat) (Wv : nat -> nat -> R) : Prop :=
  forall v : nat -> R,
    (forall k, (k <= d)%nat -> satmv d Wv v k = 0) ->
    (forall k, (k <= d)%nat -> v k = 0).

(* (3b) a fast equilibrium of the FREE field forces the centroid to vanish *)
Theorem free_equilibrium_forces_zero_centroid
  (nR d : nat) (Wq Wk Wv Evec : nat -> nat -> R) (T : R) (p : nat -> R) :
  Wv_injective d Wv ->
  (forall k, (k <= d)%nat -> freeb nR d Wq Wk Wv Evec T p k = 0) ->
  forall k, (k <= d)%nat -> freeebar nR d Wq Wk Evec T p k = 0.
Proof.
  intros Hinj Hb. apply Hinj. intros k Hk.
  rewrite <- freeb_is_Wv_of_centroid. apply Hb, Hk.
Qed.

(* (4) THE RESULT: the whole myopic slow rule-game field vanishes *)
Theorem free_slow_field_vanishes
  (nR d : nat) (Wq Wk Wv Evec : nat -> nat -> R) (T : R) (p : nat -> R) :
  Wv_injective d Wv ->
  (forall k, (k <= d)%nat -> freeb nR d Wq Wk Wv Evec T p k = 0) ->
  (forall i k, (i <= d)%nat -> (k <= d)%nat -> freegradWq nR d Wq Wk Evec T p i k = 0)
  /\ (forall i k, (i <= d)%nat -> (k <= d)%nat -> freegradWk nR d Wq Wk Evec T p i k = 0).
Proof.
  intros Hinj Hb.
  assert (Hz : forall k, (k <= d)%nat -> freeebar nR d Wq Wk Evec T p k = 0).
  { apply free_equilibrium_forces_zero_centroid with (Wv := Wv); assumption. }
  split.
  - intros i k Hi Hk. unfold freegradWq, satmv.
    assert (H0 : sum_f_R0 (fun l => Wk i l * freeebar nR d Wq Wk Evec T p l) d = 0).
    { apply sum_f_R0_zero. intros l Hl. rewrite Hz by assumption. ring. }
    rewrite H0. ring.
  - intros i k Hi Hk. unfold freegradWk. rewrite Hz by assumption. ring.
Qed.

(* the whole chain, assembled from a fixed point of F written out in full:
   the teacher equation, the residual equation with its lambda' term, and
   W_v injective -- nothing about the satiated branch anywhere *)
Theorem fixed_point_of_F_freezes_the_slow_game
  (nR d : nat) (Wq Wk Wv Evec : nat -> nat -> R) (T lam eta beta : R)
  (p pt : nat -> R) :
  eta <> 0 -> beta <> 0 ->
  Wv_injective d Wv ->
  (forall k, (k <= d)%nat -> pt k = (1 - beta) * pt k + beta * p k) ->
  (forall k, (k <= d)%nat ->
     p k = (1 - lam) * p k + lam * pt k + eta * freeb nR d Wq Wk Wv Evec T p k) ->
  (forall i k, (i <= d)%nat -> (k <= d)%nat -> freegradWq nR d Wq Wk Evec T p i k = 0)
  /\ (forall i k, (i <= d)%nat -> (k <= d)%nat -> freegradWk nR d Wq Wk Evec T p i k = 0).
Proof.
  intros He Hbeta Hinj Hteacher Hresidual.
  apply free_slow_field_vanishes with (Wv := Wv); [assumption |].
  intros k Hk.
  apply (residual_fixed_point_forces_zero_behaviour lam eta (p k) (pt k)); try assumption.
  - apply (teacher_equals_player beta); [assumption | apply Hteacher, Hk].
  - apply Hresidual, Hk.
Qed.
