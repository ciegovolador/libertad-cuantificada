(**********************************************************************)
(* LA LIBERTAD POSICIONAL ES DE SUMA CERO                              *)
(*                                                                    *)
(* AttentionWeightedContainment.v probo que el factor de contencion es *)
(* 1/w_j — TOPOCRATICO: no depende de ningun atributo de la persona,   *)
(* solo de cuanta atencion recibe. Este archivo saca la consecuencia   *)
(* que eso tiene, y es fuerte.                                        *)
(*                                                                    *)
(* La atencion es un recurso CONSERVADO: sum_i w_i = 1, porque es una  *)
(* softmax. Luego NO SE PUEDE aliviar la contencion de una persona sin *)
(* agravar la de otra:                                                *)
(*                                                                    *)
(*  - `positional_freedom_is_zero_sum`: es IMPOSIBLE subirle el peso a *)
(*    j dejando a todos los demas iguales o mejor;                     *)
(*  - `someone_must_lose`: y ademas hay un perdedor CONCRETO — se lo   *)
(*    exhibe, sin logica clasica, por busqueda acotada con Rlt_dec.    *)
(*                                                                    *)
(* EL CONTRASTE ES EL PUNTO. La libertad INTRINSECA —el margen         *)
(* 1-|1-lambda'|, el canal propio— NO es de suma cero: todos los       *)
(* agentes pueden maximizar su propio margen a la vez, sin quitarselo  *)
(* a nadie. La libertad POSICIONAL si lo es, y estrictamente.          *)
(*                                                                    *)
(*   LIBERTAD INTRINSECA  -> no suma cero (cada uno la suya)          *)
(*   LIBERTAD POSICIONAL  -> SUMA CERO (recurso conservado)           *)
(*                                                                    *)
(* Esto le agrega al nucleo una distincion que no tenia: la libertad   *)
(* no es una sola cosa con dos medidas, sino dos cosas con REGIMENES   *)
(* DISTRIBUTIVOS distintos.                                            *)
(*                                                                    *)
(* Y HABILITA UNA LECTURA OPERATIVA. Subir la TEMPERATURA de la        *)
(* softmax aplana los pesos, sube el numero efectivo y por lo tanto    *)
(* IGUALA los factores 1/w_j. Cruzado con ValueChannelCriterion.v —que *)
(* prueba que la temperatura NO desacopla a los jugadores— queda:      *)
(* la temperatura no compra ESTABILIDAD, pero si compra IGUALDAD       *)
(* posicional. Son dos efectos distintos del mismo parametro y no hay  *)
(* que confundirlos.                                                   *)
(*                                                                    *)
(* ALCANCE: pide sum w = 1 (la normalizacion de la softmax); la        *)
(* lectura de temperatura NO esta mecanizada aca (haria falta la       *)
(* softmax explicita), se declara. Lineal en e, como todo el canal.    *)
(*                                                                    *)
(* ESTRECHADO EL MISMO DIA por TippingBreaksPositionalDestiny.v: fuera *)
(* del regimen lineal el factor de contencion es                       *)
(*   (sum_i w_i dg_i) / (w_j dg_j),                                    *)
(* o sea POSICION por SENSIBILIDAD, y solo la posicion se conserva. Lo *)
(* de aca vale para la COMPONENTE DE ATENCION, no para la contencion   *)
(* entera. NO citar como "la libertad posicional es de suma cero" a    *)
(* secas: la frase correcta lleva "en el regimen de sensibilidad       *)
(* uniforme".                                                          *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Lia.
Require Import Reals Lra.
Require Import Libertad.AttentionWeightedContainment.
Open Scope R_scope.

Lemma sum_le (f g : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> f i <= g i) -> sum_f_R0 f n <= sum_f_R0 g n.
Proof.
  induction n as [|k IH]; intro H; simpl.
  - apply H; lia.
  - assert (H1 : sum_f_R0 f k <= sum_f_R0 g k) by (apply IH; intros; apply H; lia).
    assert (H2 : f (S k) <= g (S k)) by (apply H; lia).
    lra.
Qed.

Lemma sum_lt_of_le_and_strict (f g : nat -> R) (n j : nat) :
  (j <= n)%nat -> (forall i, (i <= n)%nat -> f i <= g i) -> f j < g j ->
  sum_f_R0 f n < sum_f_R0 g n.
Proof.
  revert j. induction n as [|k IH]; intros j Hj Hle Hstrict; simpl.
  - assert (j = 0)%nat by lia. subst. exact Hstrict.
  - destruct (Nat.eq_dec j (S k)) as [Heq | Hne].
    + subst j.
      assert (H1 : sum_f_R0 f k <= sum_f_R0 g k)
        by (apply sum_le; intros; apply Hle; lia).
      lra.
    + assert (H1 : sum_f_R0 f k < sum_f_R0 g k)
        by (apply (IH j); [lia | intros; apply Hle; lia | exact Hstrict]).
      assert (H2 : f (S k) <= g (S k)) by (apply Hle; lia).
      lra.
Qed.

(* ================================================================== *)
(*  LA LIBERTAD POSICIONAL ES DE SUMA CERO                            *)
(* ================================================================== *)
(* La atencion es un recurso CONSERVADO: sum_i w_i = 1 (softmax). Y el
   factor de contencion es 1/w_j. Luego NO SE PUEDE aliviar la
   contencion de una persona sin agravar la de otra: es imposible
   subirle el peso a j dejando a todos los demas iguales o mejor.    *)
Theorem positional_freedom_is_zero_sum
  (w w' : nat -> R) (n j : nat)
  (Hnorm : sum_f_R0 w n = 1) (Hnorm' : sum_f_R0 w' n = 1)
  (Hj : (j <= n)%nat)
  (Hgain : w j < w' j)
  (Hothers : forall i, (i <= n)%nat -> i <> j -> w i <= w' i) :
  False.
Proof.
  assert (Hle : forall i, (i <= n)%nat -> w i <= w' i).
  { intros i Hi. destruct (Nat.eq_dec i j) as [He | Hne].
    - subst. lra.
    - apply Hothers; assumption. }
  assert (Hlt : sum_f_R0 w n < sum_f_R0 w' n)
    by (apply (sum_lt_of_le_and_strict w w' n j); assumption).
  lra.
Qed.

(* Version constructiva: si a j le sube el peso, ALGUIEN lo pierde.
   Sin logica clasica: Rlt_dec da la decidibilidad y se busca acotado. *)
Lemma exists_smaller_dec (f g : nat -> R) (n : nat) :
  (exists k, (k <= n)%nat /\ g k < f k) \/ (forall k, (k <= n)%nat -> f k <= g k).
Proof.
  induction n as [|m IH].
  - destruct (Rlt_dec (g 0%nat) (f 0%nat)) as [H|H].
    + left. exists 0%nat. split; [lia | exact H].
    + right. intros k Hk. assert (k = 0)%nat by lia. subst. lra.
  - destruct IH as [[k [Hk Hlt]] | Hall].
    + left. exists k. split; [lia | exact Hlt].
    + destruct (Rlt_dec (g (S m)) (f (S m))) as [H|H].
      * left. exists (S m). split; [lia | exact H].
      * right. intros k Hk. destruct (Nat.eq_dec k (S m)) as [He|Hne].
        -- subst. lra.
        -- apply Hall. lia.
Qed.

Theorem someone_must_lose
  (w w' : nat -> R) (n j : nat)
  (Hnorm : sum_f_R0 w n = 1) (Hnorm' : sum_f_R0 w' n = 1)
  (Hj : (j <= n)%nat) (Hgain : w j < w' j) :
  exists k, (k <= n)%nat /\ k <> j /\ w' k < w k.
Proof.
  destruct (exists_smaller_dec w w' n) as [[k [Hk Hlt]] | Hall].
  - exists k. repeat split; try assumption.
    intro Heq. subst k. lra.
  - exfalso. apply (positional_freedom_is_zero_sum w w' n j); try assumption.
    intros i Hi Hne. apply Hall; assumption.
Qed.
