(**********************************************************************)
(* EL FACTOR DE CONTENCION ES EL INVERSO DEL PESO DE ATENCION          *)
(*                                                                    *)
(* Todo el arco de contencion se hizo a PESOS UNIFORMES: bunif =       *)
(* (Wv/R) * sum_i e_i, de donde el factor de contencion salia R. Pero  *)
(* los pesos de la atencion NO son uniformes en general. Con pesos     *)
(* generales, b = Wv * sum_i w_i e_i, y las dos ganancias cruzadas     *)
(* pasan a ser:                                                        *)
(*                                                                    *)
(*   coherente (todo el entorno se mueve d):  Wv * d * sum_i w_i       *)
(*                                            = Wv * d  si sum w = 1   *)
(*   local (la region j se mueve d):          Wv * w_j * d             *)
(*                                                                    *)
(* Luego el factor de contencion es 1/w_j (`containment_factor_is_     *)
(* inverse_weight`), NO R. El caso uniforme w_j = 1/R lo recupera.     *)
(*                                                                    *)
(* LECTURA, y es fuerte: la asimetria de contencion de una persona es  *)
(* el INVERSO DE CUANTA ATENCION RECIBE. Una persona muy atendida      *)
(* (w_j grande) tiene poca asimetria; una periferica (w_j chico) tiene *)
(* enormisima. La contencion deja de ser una propiedad del TAMANO del  *)
(* entorno y pasa a ser una propiedad de la POSICION de la persona en  *)
(* la distribucion de atencion — o sea, desigual entre personas del    *)
(* MISMO entorno.                                                      *)
(*                                                                    *)
(* Y EL "R TIPICO" ES UN NUMERO EFECTIVO. `eff_number` es              *)
(* 1 / sum_i w_i^2, que es exactamente el indice de Laakso-Taagepera   *)
(* (numero efectivo de partidos), el inverso del indice de            *)
(* participacion, y el numero de Hill de orden 2 — o sea exp de la     *)
(* entropia de Renyi de orden 2 de la distribucion de atencion.        *)
(* `eff_number_uniform` da que a pesos uniformes vale R.               *)
(*                                                                    *)
(* CONEXION CON LA ENTROPIA (no mecanizada aca, se declara): el numero *)
(* efectivo es la "perplejidad" de la distribucion de atencion. Un     *)
(* entorno concentrado (entropia baja) tiene numero efectivo chico y   *)
(* por lo tanto MENOS asimetria tipica que uno difuso con las mismas   *)
(* R regiones. La temperatura de la softmax mueve esa entropia         *)
(* directamente.                                                       *)
(*                                                                    *)
(* ALCANCE: lineal en e — igual que todo el canal de valor. La lectura *)
(* de "posicion en la distribucion de atencion" supone sum w = 1, que  *)
(* es lo que da la softmax. NO se mecaniza aca la identidad con la     *)
(* entropia de Renyi (haria falta exp/log); se declara y se cita.      *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Libertad.ValueChannelCoherentLocal.
Require Import Lia.
Require Import Reals Lra.
Require Import Libertad.EffortReadingAmbiguity.
Open Scope R_scope.

(* Conducta con PESOS GENERALES (los pesos de atencion), no uniformes:
   b = Wv * sum_i w_i e_i.  El caso uniforme w_i = 1/R es bunif.     *)
Definition bw (Wv : R) (w e : nat -> R) (n : nat) : R :=
  Wv * sum_f_R0 (fun i => w i * e i) n.

Lemma sum_w_shift (w e : nat -> R) (d : R) (n : nat) :
  sum_f_R0 (fun i => w i * (e i + d)) n
  = sum_f_R0 (fun i => w i * e i) n + d * sum_f_R0 w n.
Proof.
  induction n as [|k IH]; simpl; [ring | rewrite IH; ring].
Qed.

Lemma sum_w_local (w e e' : nat -> R) (d : R) (j n : nat) :
  (j <= n)%nat -> e' j = e j + d ->
  (forall i, (i <= n)%nat -> i <> j -> e' i = e i) ->
  sum_f_R0 (fun i => w i * e' i) n = sum_f_R0 (fun i => w i * e i) n + w j * d.
Proof.
  revert j. induction n as [|k IH]; intros j Hj Hej Hother; simpl.
  - assert (j = 0)%nat by lia. subst. rewrite Hej. ring.
  - destruct (Nat.eq_dec j (S k)) as [Heq | Hne].
    + subst j. rewrite Hej.
      rewrite (sum_ext_le (fun i => w i * e' i) (fun i => w i * e i) k)
        by (intros i Hi; rewrite (Hother i); [reflexivity | lia | lia]).
      ring.
    + rewrite (Hother (S k)) by lia.
      rewrite (IH j); [ring | lia | exact Hej | intros; apply Hother; lia].
Qed.

(* --- LA GANANCIA COHERENTE: pesa la SUMA de los pesos --- *)
Theorem bw_coherent_gain (Wv : R) (w e : nat -> R) (d : R) (n : nat) :
  bw Wv w (fun i => e i + d) n - bw Wv w e n = Wv * d * sum_f_R0 w n.
Proof. unfold bw. rewrite sum_w_shift. ring. Qed.

Theorem bw_coherent_gain_normalized (Wv : R) (w e : nat -> R) (d : R) (n : nat)
  (Hnorm : sum_f_R0 w n = 1) :
  bw Wv w (fun i => e i + d) n - bw Wv w e n = Wv * d.
Proof. rewrite bw_coherent_gain, Hnorm. ring. Qed.

(* --- LA GANANCIA LOCAL: pesa el PESO DE ESA REGION --- *)
Theorem bw_local_gain (Wv : R) (w e e' : nat -> R) (d : R) (j n : nat) :
  (j <= n)%nat -> e' j = e j + d ->
  (forall i, (i <= n)%nat -> i <> j -> e' i = e i) ->
  bw Wv w e' n - bw Wv w e n = Wv * w j * d.
Proof.
  intros Hj Hej Hother. unfold bw.
  rewrite (sum_w_local w e e' d j n Hj Hej Hother). ring.
Qed.

(* EL FACTOR DE CONTENCION ES EL INVERSO DEL PESO DE ATENCION.
   No es R: es 1/w_j. La persona pesada por la atencion tiene poca
   asimetria; la persona periferica tiene muchisima.               *)
Theorem containment_factor_is_inverse_weight (Wv : R) (w : nat -> R) (j : nat)
  (d : R) (HW : Wv <> 0) (Hd : d <> 0) (Hwj : w j <> 0) :
  (Wv * d) / (Wv * w j * d) = / w j.
Proof. field. repeat split; assumption. Qed.

(* El caso uniforme recupera exactamente el R de antes. *)
Theorem uniform_weight_recovers_R (Rr : R) (HR : 0 < Rr) :
  / (1 / Rr) = Rr.
Proof. field. lra. Qed.

(* --- EL NUMERO EFECTIVO: 1 / sum w_i^2 (Laakso-Taagepera / Renyi-2) --- *)
Definition eff_number (w : nat -> R) (n : nat) : R :=
  1 / sum_f_R0 (fun i => w i * w i) n.

(* A pesos uniformes el numero efectivo es R = n+1. *)
Lemma sum_const (c : R) (n : nat) : sum_f_R0 (fun _ => c) n = INR (S n) * c.
Proof.
  induction n as [|k IH].
  - simpl. ring.
  - replace (sum_f_R0 (fun _ => c) (S k)) with (sum_f_R0 (fun _ => c) k + c)
      by reflexivity.
    rewrite IH, (S_INR (S k)). ring.
Qed.

Theorem eff_number_uniform (n : nat) :
  eff_number (fun _ => 1 / INR (S n)) n = INR (S n).
Proof.
  assert (HR : 0 < INR (S n)) by (apply lt_0_INR; lia).
  unfold eff_number.
  rewrite (sum_const (1 / INR (S n) * (1 / INR (S n))) n).
  field. lra.
Qed.

(* ================================================================== *)
(*  MERITOCRACIA vs TOPOCRACIA (Borondo-Borondo-Rodriguez-Sickert-    *)
(*  Hidalgo, Sci. Rep. 4:3784, 2014)                                  *)
(* ================================================================== *)
(* Un sistema es MERITOCRATICO si lo que a uno le toca depende de sus *)
(* atributos, y TOPOCRATICO si depende de su POSICION en la red. Ese  *)
(* paper prueba que su modelo es meritocratico en redes completas y   *)
(* se vuelve topocratico en redes RALAS.                              *)
(*                                                                    *)
(* El factor de contencion 1/w_j es topocratico por construccion: no  *)
(* depende de ningun atributo de la persona, solo de cuanta atencion  *)
(* recibe. Lo que sigue mide CUANTO.                                  *)

(* La razon de contencion entre dos personas es la razon INVERSA de
   sus pesos de atencion. *)
Theorem topocracy_ratio (wj wk : R) (Hj : wj <> 0) (Hk : wk <> 0) :
  (/ wj) / (/ wk) = wk / wj.
Proof. field. split; assumption. Qed.

(* A pesos IGUALES la posicion no diferencia: razon 1. Es el extremo
   "meritocratico" del eje — con la conducta como unico diferenciador. *)
Theorem uniform_weights_no_topocracy (w : R) (Hw : w <> 0) :
  (/ w) / (/ w) = 1.
Proof. field. assumption. Qed.

(* Y la desigualdad de contencion es EXACTAMENTE la desigualdad de la
   distribucion de atencion, leida al reves: mas concentracion en unos
   pocos pesos = mas dispersion de factores 1/w_j. El numero efectivo
   eff_number = 1/sum w_i^2 es el dial entre los dos extremos.        *)
