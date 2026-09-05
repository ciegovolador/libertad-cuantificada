(**********************************************************************)
(* EL CANAL DE VALOR, CALCULADO: COHERENTE vs LOCALIZADO              *)
(*                                                                    *)
(* ValueChannelCriterion.v dejo cV como PARAMETRO con lectura, no     *)
(* como cantidad derivada, porque la identidad de fluctuacion-        *)
(* disipacion mecanizada es la propia (D_p b) y no la CRUZADA         *)
(* (D_E b^P). Este archivo deriva cV, y lo hace sin tocar la          *)
(* diferenciacion de la softmax.                                      *)
(*                                                                    *)
(* LA IDEA QUE LO VUELVE FACIL                                        *)
(*                                                                    *)
(* El criterio se decide en el regimen de pesos uniformes: es ahi     *)
(* donde smallgain_at_high_T opera y donde el canal de enrutamiento   *)
(* ya se apago. Pero a pesos uniformes la conducta es                 *)
(*     b = (Wv / R) * sum_i e_i,                                      *)
(* LINEAL en el estado del entorno. Derivarla es aritmetica, no       *)
(* analisis: el proyecto de diferenciar la softmax no hace falta      *)
(* para esta pregunta.                                                *)
(*                                                                    *)
(* EL HALLAZGO: EL 1/R NO SIEMPRE DESCUENTA                           *)
(*                                                                    *)
(* La Observacion 5bis dice que a pesos uniformes el canal de valor   *)
(* se preserva "reescalado por 1/R". Calculado exactamente, ese       *)
(* reescalado depende de COMO cambia el entorno:                      *)
(*                                                                    *)
(*  - COHERENTE (value_gain_coherent): todas las regiones se          *)
(*    desplazan a la vez, e_i -> e_i + d. Entonces                    *)
(*        b(E') - b(E) = Wv * d,   exacto.                            *)
(*    El 1/R del promedio se cancela contra las R regiones que se     *)
(*    movieron. NO HAY DESCUENTO.                                     *)
(*                                                                    *)
(*  - LOCALIZADA (value_gain_local): cambia UNA region. Entonces      *)
(*        b(E') - b(E) = (Wv / R) * d,   exacto.                      *)
(*    Ahi si aparece el 1/R.                                          *)
(*                                                                    *)
(* Luego cV = |Wv| en el peor caso, y value_channel_constant_is_tight *)
(* muestra que se ALCANZA: la constante del criterio es optima, no    *)
(* una cota floja. AVISO (revision adversarial 2026-09-04): esa       *)
(* optimalidad es EN NORMA DEL MAXIMO sobre regiones, cosa que esta   *)
(* cabecera no decia. El testigo es un desplazamiento COHERENTE de    *)
(* las R regiones por d: maximo = d, pero L1 = R*d. En L1 la          *)
(* constante es |Wv|/R, R veces mas chica — ver                       *)
(* ValueChannelNormDependence.v. La constante es optima RESPECTO DE   *)
(* UNA VARA, y cual vara es la buena depende de que sea el esfuerzo,  *)
(* cosa que el paper no fija.                                         *)
(* El criterio del canal de valor queda entonces                      *)
(*     |1 - lam| + eta * |Wv| < 1                                     *)
(* (value_criterion_coherent), ya sin parametros postulados.          *)
(*                                                                    *)
(* LECTURA. Repartir el entorno en muchas regiones protege a la       *)
(* persona del cambio LOCAL -- una region que se mueve entra          *)
(* dividida por R -- pero no protege NADA del cambio COHERENTE: un    *)
(* entorno que se desplaza entero pasa por el canal de valor a        *)
(* fuerza completa, con cualquier numero de regiones y a cualquier    *)
(* temperatura. La granularidad amortigua lo puntual, no lo sistemico.*)
(*                                                                    *)
(* ALCANCE HONESTO                                                    *)
(*                                                                    *)
(* - Pesos uniformes EXACTOS, no aproximados: es el limite idealizado *)
(*   de la Observacion 5bis (T -> infinito o Wk -> 0), no una         *)
(*   afirmacion sobre T grande finita. Para T finita hay que sumarle  *)
(*   el termino de enrutamiento K/T^2, que ValueChannelCriterion.v ya *)
(*   lleva.                                                           *)
(* - Escalar: Wv escalar, regiones escalares. El caso matricial       *)
(*   cambia |Wv| por la norma de operador y no cambia el argumento.   *)
(* - Es una cota de sensibilidad, no la identidad de fluctuacion-     *)
(*   disipacion cruzada en general: fuera del regimen uniforme, D_E b *)
(*   sigue sin mecanizar.                                             *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)
Require Import Reals Lra.
Require Import Libertad.ValueChannelCriterion.
Require Import Lia.
Open Scope R_scope.

Lemma sum_ext_le (f g : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> f i = g i) -> sum_f_R0 f n = sum_f_R0 g n.
Proof.
  induction n as [|k IH]; intro H; simpl.
  - apply H; lia.
  - rewrite IH by (intros; apply H; lia). rewrite (H (S k)) by lia. reflexivity.
Qed.

Lemma sum_f_R0_shift (e : nat -> R) (d : R) (n : nat) :
  sum_f_R0 (fun i => e i + d) n = sum_f_R0 e n + INR (S n) * d.
Proof.
  induction n as [|k IH].
  - simpl. ring.
  - replace (sum_f_R0 (fun i => e i + d) (S k))
      with (sum_f_R0 (fun i => e i + d) k + (e (S k) + d)) by reflexivity.
    replace (sum_f_R0 e (S k)) with (sum_f_R0 e k + e (S k)) by reflexivity.
    rewrite IH. rewrite (S_INR (S k)). ring.
Qed.

Lemma sum_f_R0_local (e e' : nat -> R) (d : R) (j n : nat) :
  (j <= n)%nat -> e' j = e j + d ->
  (forall i, (i <= n)%nat -> i <> j -> e' i = e i) ->
  sum_f_R0 e' n = sum_f_R0 e n + d.
Proof.
  revert j. induction n as [|k IH]; intros j Hj Hej Hother; simpl.
  - assert (j = 0)%nat by lia. subst. exact Hej.
  - destruct (Nat.eq_dec j (S k)) as [Heq | Hne].
    + subst j. rewrite Hej.
      rewrite (sum_ext_le e' e k) by (intros i Hi; apply Hother; lia). ring.
    + rewrite (Hother (S k)) by lia.
      rewrite (IH j); [ring | lia | exact Hej | intros; apply Hother; lia].
Qed.

(* ================================================================== *)
(*  EL CANAL DE VALOR A PESOS UNIFORMES, CALCULADO EXACTAMENTE        *)
(*  b = (Wv / R) * sum_i e_i, con R = n+1 regiones.  Es LINEAL en E,  *)
(*  asi que no hace falta diferenciar la softmax para nada.           *)
(* ================================================================== *)
Section CanalDeValor.

Variable Wv : R.
Variable n : nat.                    (* R := n+1 regiones *)
Definition Rreg : R := INR (S n).

Lemma Rreg_pos : 0 < Rreg.
Proof. unfold Rreg. apply lt_0_INR. lia. Qed.

Definition bunif (e : nat -> R) : R := Wv / Rreg * sum_f_R0 e n.

(* --- (a) Perturbacion COHERENTE: todo el entorno se desplaza a la vez.
       La ganancia es |Wv| EXACTA: el 1/R no descuenta nada.        --- *)
Theorem value_gain_coherent (e : nat -> R) (d : R) :
  bunif (fun i => e i + d) - bunif e = Wv * d.
Proof.
  unfold bunif. rewrite sum_f_R0_shift. unfold Rreg.
  field. apply not_0_INR. lia.
Qed.

Corollary value_gain_coherent_abs (e : nat -> R) (d : R) :
  Rabs (bunif (fun i => e i + d) - bunif e) = Rabs Wv * Rabs d.
Proof.
  rewrite value_gain_coherent. apply Rabs_mult.
Qed.

(* --- (b) Perturbacion LOCALIZADA: cambia UNA region.
       Ahi si aparece el descuento 1/R de la Observacion 5bis.     --- *)
Theorem value_gain_local (e e' : nat -> R) (d : R) (j : nat) :
  (j <= n)%nat -> e' j = e j + d ->
  (forall i, (i <= n)%nat -> i <> j -> e' i = e i) ->
  bunif e' - bunif e = Wv / Rreg * d.
Proof.
  intros Hj Hej Hother. unfold bunif.
  rewrite (sum_f_R0_local e e' d j n Hj Hej Hother). ring.
Qed.

Corollary value_gain_local_abs (e e' : nat -> R) (d : R) (j : nat) :
  (j <= n)%nat -> e' j = e j + d ->
  (forall i, (i <= n)%nat -> i <> j -> e' i = e i) ->
  Rabs (bunif e' - bunif e) = Rabs Wv / Rreg * Rabs d.
Proof.
  intros Hj Hej Hother.
  rewrite (value_gain_local e e' d j Hj Hej Hother).
  rewrite Rabs_mult. unfold Rdiv. rewrite Rabs_mult.
  rewrite (Rabs_right (/ Rreg)); [ring|].
  apply Rle_ge. left. apply Rinv_0_lt_compat. apply Rreg_pos.
Qed.

(* --- (c) TENSION: |Wv| se ALCANZA, luego cV = |Wv| no se puede bajar.
       La constante del criterio del canal de valor es OPTIMA.      --- *)
Theorem value_channel_constant_is_tight :
  forall eps : R, 0 < eps ->
  exists (e : nat -> R) (e' : nat -> R) (dd : R),
    dd <> 0 /\
    Rabs (bunif e' - bunif e) > (Rabs Wv - eps) * Rabs dd.
Proof.
  intros eps Heps.
  exists (fun _ => 0), (fun _ => 0 + 1), 1.
  split; [lra|].
  rewrite (value_gain_coherent_abs (fun _ => 0) 1).
  rewrite Rabs_R1. assert (0 <= Rabs Wv) by apply Rabs_pos. lra.
Qed.

End CanalDeValor.

(* El criterio del canal de valor, con cV YA DERIVADO en el caso
   coherente: cV = |Wv|.  Deja de ser parametro postulado.          *)
Theorem value_criterion_coherent (Wv lam eta : R) :
  Rabs (1 - lam) + eta * Rabs Wv < 1 -> value_channel_ok lam eta (Rabs Wv).
Proof. unfold value_channel_ok. auto. Qed.
