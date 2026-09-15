(**********************************************************************)
(* PLOMERIA DE LA INDUCCION GENERAL-k -- hasta donde llego            *)
(*                                                                    *)
(* DelayLyapunovGeneralKCore.v probo la MATEMATICA: el certificado es  *)
(* Toeplitz en los retardos y el decremento se reduce a cinco          *)
(* identidades exactas, generales en k. Faltaba la contabilidad de     *)
(* sumas. Este archivo la construye, y dice exactamente donde queda.   *)
(*                                                                    *)
(* HECHO Y VERIFICADO:                                                 *)
(*  - lemas de sum_f_R0: `sum_shift`, `sum_split_first`, `sum_ext`,    *)
(*    `sum_scal_l`, `sum_plus`;                                        *)
(*  - `Vq_decompose` -- LA PIEZA GRUESA: toda forma cuadratica         *)
(*    simetrica se parte en fila 0 + columna 0 + bloque de retardos,   *)
(*                                                                    *)
(*      Vq P (S k') x = P00*x0^2 + 2*x0*sum_j P0(Sj)*x(Sj)            *)
(*                      + [bloque de retardos]                         *)
(*                                                                    *)
(*  - `Vq_step_delay_block` / `Vq_plain_delay_block`: los bloques de   *)
(*    retardo de V(step x) y de V(x) son AMBOS Vq del certificado      *)
(*    DESPLAZADO -- el primero aplicado al estado sin desplazar, el    *)
(*    segundo al estado desplazado. Ahi, y solo ahi, vive lo que falta.*)
(*                                                                    *)
(* LO QUE FALTA, exacto: relacionar                                    *)
(*     Vq (shift P) k' x     con    Vq (shift P) k' (x o S)            *)
(* y combinar con las cinco identidades del core. Es la induccion      *)
(* sobre el numero de retardos, y NO esta hecha.                       *)
(*                                                                    *)
(* Estado honesto del objetivo §3.b item 1: la forma cerrada esta      *)
(* derivada y verificada (k<=12), k=1,2,3 mecanizados completos, la    *)
(* razon estructural probada general en k, y la plomeria construida    *)
(* hasta el ultimo paso. **La induccion general-k sigue SIN CERRAR.**  *)
(*                                                                    *)
(* ACTUALIZACION 2026-09-05 -- YA ESTA CERRADA.                        *)
(* DelayLyapunovGeneralKClosed.v da el ultimo paso, y resulto que NO   *)
(* era una induccion sobre k: `Vq_decompose` tiene un espejo que       *)
(* separa el ULTIMO indice en vez del primero, y restando las dos      *)
(* descomposiciones de la MISMA forma el bloque interior se cancela    *)
(* solo. `Vq_step_delay_block` y `Vq_plain_delay_block` de abajo son   *)
(* las dos piezas que ese telescopado consume. Los parrafos "LO QUE    *)
(* FALTA" y "SIN CERRAR" de arriba ya no rigen; se dejan como estaban  *)
(* porque describen correctamente el estado en que este archivo se     *)
(* escribio.                                                           *)
(*                                                                    *)
(* LECCION DE TACTICA de esta pasada, cara: `rewrite` de un lema con   *)
(* lambda bajo `sum_f_R0` falla o dispara en el lugar equivocado y el  *)
(* error que da es "not a valid ring equation" en un `ring` POSTERIOR, *)
(* que apunta al lugar equivocado. La ruta que si funciona es          *)
(* `pose proof` del lema instanciado + `cbv beta` para normalizar la   *)
(* aplicacion + `lra`, tratando cada suma como atomo.                  *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.DelayLyapunovGeneralKCore.
Open Scope R_scope.
Lemma sum_shift (f : nat -> R) (n : nat) :
  sum_f_R0 (fun i => f (S i)) n = sum_f_R0 f (S n) - f O.
Proof.
  induction n as [|m IH].
  - simpl. ring.
  - replace (sum_f_R0 (fun i => f (S i)) (S m))
      with (sum_f_R0 (fun i => f (S i)) m + f (S (S m))) by reflexivity.
    replace (sum_f_R0 f (S (S m)))
      with (sum_f_R0 f (S m) + f (S (S m))) by reflexivity.
    rewrite IH. ring.
Qed.
Lemma sum_ext (f g : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> f i = g i) -> sum_f_R0 f n = sum_f_R0 g n.
Proof.
  induction n as [|m IH]; intro H; simpl.
  - apply H; lia.
  - rewrite (IH (fun i Hi => H i (le_S _ _ Hi))). rewrite (H (S m)) by lia. reflexivity.
Qed.

Lemma sum_scal_l (c : R) (f : nat -> R) (n : nat) :
  sum_f_R0 (fun i => c * f i) n = c * sum_f_R0 f n.
Proof. induction n as [|m IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma sum_plus (f g : nat -> R) (n : nat) :
  sum_f_R0 (fun i => f i + g i) n = sum_f_R0 f n + sum_f_R0 g n.
Proof. induction n as [|m IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma sum_split_first (f : nat -> R) (n : nat) :
  sum_f_R0 f (S n) = f O + sum_f_R0 (fun i => f (S i)) n.
Proof. pose proof (sum_shift f n) as H. lra. Qed.

Definition Vq (P : nat -> nat -> R) (k : nat) (x : nat -> R) : R :=
  sum_f_R0 (fun i => sum_f_R0 (fun j => P i j * x i * x j) k) k.

Lemma Vq_decompose (P : nat -> nat -> R) (k' : nat) (x : nat -> R)
  (Hsym : forall i j, P i j = P j i) :
  Vq P (S k') x
  = P O O * x O * x O
    + 2 * (x O * sum_f_R0 (fun j => P O (S j) * x (S j)) k')
    + sum_f_R0 (fun i => sum_f_R0 (fun j => P (S i) (S j) * x (S i) * x (S j)) k') k'.
Proof.
  unfold Vq.
  pose proof (sum_split_first
     (fun i => sum_f_R0 (fun j => P i j * x i * x j) (S k')) k') as Hout.
  cbv beta in Hout.
  pose proof (sum_split_first (fun j => P O j * x O * x j) k') as Hr0.
  cbv beta in Hr0.
  assert (Hr0b : sum_f_R0 (fun i => P O (S i) * x O * x (S i)) k'
               = x O * sum_f_R0 (fun j => P O (S j) * x (S j)) k').
  { pose proof (sum_scal_l (x O) (fun j => P O (S j) * x (S j)) k') as H2.
    cbv beta in H2.
    assert (H3 : sum_f_R0 (fun i => P O (S i) * x O * x (S i)) k'
               = sum_f_R0 (fun i => x O * (P O (S i) * x (S i))) k').
    { apply sum_ext. intros i Hi. ring. }
    lra. }
  assert (Hrows : sum_f_R0
        (fun i => sum_f_R0 (fun j => P (S i) j * x (S i) * x j) (S k')) k'
      = sum_f_R0 (fun i => P (S i) O * x (S i) * x O
            + sum_f_R0 (fun j => P (S i) (S j) * x (S i) * x (S j)) k') k').
  { apply sum_ext. intros i Hi.
    pose proof (sum_split_first (fun j => P (S i) j * x (S i) * x j) k') as Hs.
    cbv beta in Hs. exact Hs. }
  pose proof (sum_plus (fun i => P (S i) O * x (S i) * x O)
        (fun i => sum_f_R0 (fun j => P (S i) (S j) * x (S i) * x (S j)) k') k') as Hsp.
  cbv beta in Hsp.
  assert (Hcol : sum_f_R0 (fun i => P (S i) O * x (S i) * x O) k'
               = x O * sum_f_R0 (fun j => P O (S j) * x (S j)) k').
  { pose proof (sum_scal_l (x O) (fun j => P O (S j) * x (S j)) k') as H2.
    cbv beta in H2.
    assert (H3 : sum_f_R0 (fun i => P (S i) O * x (S i) * x O) k'
               = sum_f_R0 (fun i => x O * (P O (S i) * x (S i))) k').
    { apply sum_ext. intros i Hi. rewrite (Hsym (S i) O). ring. }
    lra. }
  lra.
Qed.

(* El bloque de retardos de V(step x) ES Vq del certificado DESPLAZADO,
   aplicado al estado SIN desplazar. Ahi vive el telescopado. *)
Lemma Vq_step_delay_block (P : nat -> nat -> R) (k' k : nat) (x : nat -> R) (rho : R) :
  sum_f_R0 (fun i => sum_f_R0
      (fun j => P (S i) (S j) * step rho k x (S i) * step rho k x (S j)) k') k'
  = Vq (fun a b => P (S a) (S b)) k' x.
Proof.
  unfold Vq. apply sum_ext. intros i Hi. apply sum_ext. intros j Hj. reflexivity.
Qed.

(* Y el bloque de retardos de V(x) es Vq del certificado desplazado
   aplicado al estado DESPLAZADO. La diferencia entre los dos bloques es
   todo lo que hay que controlar. *)
Lemma Vq_plain_delay_block (P : nat -> nat -> R) (k' : nat) (x : nat -> R) :
  sum_f_R0 (fun i => sum_f_R0 (fun j => P (S i) (S j) * x (S i) * x (S j)) k') k'
  = Vq (fun a b => P (S a) (S b)) k' (fun i => x (S i)).
Proof.
  unfold Vq. apply sum_ext. intros i Hi. apply sum_ext. intros j Hj. reflexivity.
Qed.
