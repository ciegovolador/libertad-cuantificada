(**********************************************************************)
(* LA INDUCCION GENERAL-k, CERRADA                                     *)
(*                                                                    *)
(* Este archivo cierra el ultimo paso que DelayLyapunovGeneralKCore.v  *)
(* y DelayLyapunovGeneralKPlumbing.v dejaron abierto, y que sus        *)
(* cabeceras nombran exacto: "relacionar Vq (shift P) k' x con         *)
(* Vq (shift P) k' (x o S) y combinar con las cinco identidades".      *)
(*                                                                    *)
(* RESULTADO (`delay_lyapunov_decrement_general_k`): para TODO k >= 1, *)
(* con el certificado en forma cerrada `Pmat`,                         *)
(*                                                                    *)
(*     V_k(step x) = V_k(x) - 4*rho*(1-rho)*(x_0)^2                    *)
(*                                                                    *)
(* sin hipotesis sobre rho, sin instanciar k. Ya no hay escalones      *)
(* k=1,2,3: hay un teorema.                                            *)
(*                                                                    *)
(* LA PIEZA QUE FALTABA, y resulto no ser una induccion sobre k:       *)
(* `Vq_toeplitz_telescope`. La misma forma cuadratica Vq Q (S n) x se  *)
(* parte de DOS maneras --                                             *)
(*                                                                    *)
(*   por delante  (`Vq_decompose` + Toeplitz): fila 0 + Vq Q n (x o S) *)
(*   por detras   (`Vq_back_decompose`):       Vq Q n x + fila n+1     *)
(*                                                                    *)
(* -- y restando las dos, el bloque interior comun se cancela SOLO.    *)
(* Eso deja exactamente                                                *)
(*                                                                    *)
(*   Vq Q n x - Vq Q n (x o S) = [borde de adelante] - [borde de atras]*)
(*                                                                    *)
(* que es el telescopado que la cabecera del Core anticipaba. Toeplitz *)
(* entra una sola vez, y en un solo lugar: es lo que hace que el       *)
(* bloque de retardos corrido sea el MISMO objeto Vq.                  *)
(*                                                                    *)
(* Ensamblado el telescopado, los sumatorios sobrevivientes se cierran *)
(* con las cinco identidades del Core, una por una:                    *)
(*                                                                    *)
(*   `groupA` (induccion sobre n)  -> `cross_x0_xm_cancels`   (1)      *)
(*   `groupB` (puntual, sin induccion) -> `cross_xi_xk_cancels` (2)    *)
(*   paso final (`ring`)           -> (3), (4), (5)                    *)
(*                                                                    *)
(* La induccion real quedo en UN solo lugar (`groupA`), sobre el       *)
(* numero de retardos y no sobre la dimension de la matriz.            *)
(*                                                                    *)
(* Verificacion: 0 Admitted, coqc (Rocq 9.1.1) codigo 0.               *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.DelayLyapunovGeneralKCore.
Require Import Libertad.DelayLyapunovGeneralKPlumbing.
Open Scope R_scope.

(* ================================================================== *)
(*  PLOMERIA RESTANTE                                                  *)
(* ================================================================== *)

Lemma sum_zero (f : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> f i = 0) -> sum_f_R0 f n = 0.
Proof.
  induction n as [|m IH]; intro H; simpl.
  - apply H; lia.
  - rewrite IH by (intros i Hi; apply H; lia).
    rewrite (H (S m)) by lia. ring.
Qed.

(* Espejo de `Vq_decompose`: partir por el ULTIMO indice en vez del
   primero. Fila n+1 + columna n+1 + esquina, y el resto es Vq Q n. *)
Lemma Vq_back_decompose (P : nat -> nat -> R) (n : nat) (x : nat -> R)
  (Hsym : forall i j, P i j = P j i) :
  Vq P (S n) x
  = Vq P n x
    + 2 * (x (S n) * sum_f_R0 (fun i => P i (S n) * x i) n)
    + P (S n) (S n) * x (S n) * x (S n).
Proof.
  unfold Vq.
  assert (Hout : sum_f_R0 (fun i => sum_f_R0 (fun j => P i j * x i * x j) (S n)) (S n)
     = sum_f_R0 (fun i => sum_f_R0 (fun j => P i j * x i * x j) (S n)) n
       + sum_f_R0 (fun j => P (S n) j * x (S n) * x j) (S n)) by reflexivity.
  assert (Hrows : sum_f_R0 (fun i => sum_f_R0 (fun j => P i j * x i * x j) (S n)) n
     = sum_f_R0 (fun i => sum_f_R0 (fun j => P i j * x i * x j) n
                          + P i (S n) * x i * x (S n)) n).
  { apply sum_ext. intros i Hi. reflexivity. }
  pose proof (sum_plus (fun i => sum_f_R0 (fun j => P i j * x i * x j) n)
                       (fun i => P i (S n) * x i * x (S n)) n) as Hsp.
  cbv beta in Hsp.
  assert (Hcol : sum_f_R0 (fun i => P i (S n) * x i * x (S n)) n
               = x (S n) * sum_f_R0 (fun i => P i (S n) * x i) n).
  { pose proof (sum_scal_l (x (S n)) (fun i => P i (S n) * x i) n) as H2.
    cbv beta in H2.
    assert (H3 : sum_f_R0 (fun i => P i (S n) * x i * x (S n)) n
               = sum_f_R0 (fun i => x (S n) * (P i (S n) * x i)) n).
    { apply sum_ext. intros i Hi. ring. }
    lra. }
  assert (Hlast : sum_f_R0 (fun j => P (S n) j * x (S n) * x j) (S n)
        = x (S n) * sum_f_R0 (fun i => P i (S n) * x i) n
          + P (S n) (S n) * x (S n) * x (S n)).
  { assert (Hsplit : sum_f_R0 (fun j => P (S n) j * x (S n) * x j) (S n)
        = sum_f_R0 (fun j => P (S n) j * x (S n) * x j) n
          + P (S n) (S n) * x (S n) * x (S n)) by reflexivity.
    assert (H4 : sum_f_R0 (fun j => P (S n) j * x (S n) * x j) n
               = sum_f_R0 (fun j => x (S n) * (P j (S n) * x j)) n).
    { apply sum_ext. intros j Hj. rewrite (Hsym (S n) j). ring. }
    pose proof (sum_scal_l (x (S n)) (fun j => P j (S n) * x j) n) as H5.
    cbv beta in H5. lra. }
  lra.
Qed.

(* ================================================================== *)
(*  EL TELESCOPADO -- LA PIEZA QUE FALTABA                            *)
(* ================================================================== *)
(* Una forma cuadratica Toeplitz evaluada en x, menos la misma forma
   evaluada en x corrido un lugar, es EXACTAMENTE borde de adelante
   menos borde de atras. El bloque interior se cancela solo: aparece
   identico en las dos descomposiciones de Vq Q (S n) x.             *)
Lemma Vq_toeplitz_telescope (Q : nat -> nat -> R) (n : nat) (x : nat -> R)
  (Hsym : forall i j, Q i j = Q j i)
  (Htoep : forall i j, Q (S i) (S j) = Q i j) :
  Vq Q n x - Vq Q n (fun i => x (S i))
  = Q O O * x O * x O
    + 2 * (x O * sum_f_R0 (fun j => Q O (S j) * x (S j)) n)
    - 2 * (x (S n) * sum_f_R0 (fun i => Q i (S n) * x i) n)
    - Q (S n) (S n) * x (S n) * x (S n).
Proof.
  pose proof (Vq_decompose Q n x Hsym) as Hf.
  pose proof (Vq_back_decompose Q n x Hsym) as Hb.
  assert (Hinner :
     sum_f_R0 (fun i => sum_f_R0 (fun j => Q (S i) (S j) * x (S i) * x (S j)) n) n
   = Vq Q n (fun i => x (S i))).
  { unfold Vq. apply sum_ext. intros i Hi. apply sum_ext. intros j Hj.
    rewrite Htoep. reflexivity. }
  lra.
Qed.

(* ================================================================== *)
(*  EVALUACION DEL CERTIFICADO EN LOS BORDES                          *)
(* ================================================================== *)

Lemma Pmat_diag0 (rho kk : R) : Pmat rho kk O O = p00 rho kk.
Proof. cbn [Pmat]. unfold p00. ring. Qed.

Lemma Pmat_row0 (rho kk : R) (j : nat) :
  Pmat rho kk O (S j) = p0j rho kk (INR j + 1).
Proof. cbn [Pmat]. unfold p0j. rewrite S_INR. ring. Qed.

Lemma Pmat_delay_eq (rho kk : R) (i j : nat) (m : R) :
  Rabs (INR (S j) - INR (S i)) = m ->
  Pmat rho kk (S i) (S j) = pij rho kk m.
Proof. intro H. cbn [Pmat]. unfold pij. rewrite H. ring. Qed.

(* La esquina del bloque de retardos: distancia 0. *)
Lemma Pmat_delay_corner (rho kk : R) (i : nat) :
  Pmat rho kk (S i) (S i) = pij rho kk 0.
Proof.
  apply Pmat_delay_eq.
  replace (INR (S i) - INR (S i)) with 0 by ring. apply Rabs_R0.
Qed.

(* La primera fila del bloque de retardos: distancia j+1. *)
Lemma Pmat_delay_head (rho kk : R) (j : nat) :
  Pmat rho kk (S O) (S (S j)) = pij rho kk (INR j + 1).
Proof.
  apply Pmat_delay_eq. rewrite !S_INR.
  replace (INR j + 1 + 1 - (INR O + 1)) with (INR j + 1)
    by (simpl (INR O); ring).
  apply Rabs_pos_eq. pose proof (pos_INR j). lra.
Qed.

(* La ultima columna del bloque de retardos: distancia k-i. *)
Lemma Pmat_delay_back (rho kk : R) (k' i : nat) :
  (i <= k')%nat -> kk = INR (S k') ->
  Pmat rho kk (S i) (S (S k')) = pij rho kk (kk - INR i).
Proof.
  intros Hi Hkk. apply Pmat_delay_eq. rewrite Hkk, !S_INR.
  replace (INR k' + 1 + 1 - (INR i + 1)) with (INR k' + 1 - INR i) by ring.
  apply Rabs_pos_eq. apply le_INR in Hi. lra.
Qed.

(* ================================================================== *)
(*  LOS DOS GRUPOS DE SUMATORIOS                                      *)
(* ================================================================== *)

(* GRUPO A -- la unica induccion del archivo. Todo lo interior se anula
   termino a termino por `cross_x0_xm_cancels`; solo sobreviven los dos
   extremos. *)
Lemma groupA (rho kk : R) (n : nat) (x : nat -> R) :
  (1 - rho) * sum_f_R0 (fun j => p0j rho kk (INR j + 1) * x j) n
  - sum_f_R0 (fun j => p0j rho kk (INR j + 1) * x (S j)) n
  + sum_f_R0 (fun j => pij rho kk (INR j + 1) * x (S j)) n
  = (1 - rho) * (p0j rho kk 1 * x O)
    + (pij rho kk (INR n + 1) - p0j rho kk (INR n + 1)) * x (S n).
Proof.
  induction n as [|n IH].
  - cbn [sum_f_R0].
    replace (INR O + 1) with 1 by (simpl (INR O); ring). ring.
  - cbn [sum_f_R0].
    rewrite !S_INR.
    assert (Hz : (pij rho kk (INR n + 1)
                  + (1 - rho) * p0j rho kk (INR n + 1 + 1)
                  - p0j rho kk (INR n + 1)) * x (S n) = 0)
      by (rewrite cross_x0_xm_cancels; ring).
    lra.
Qed.

(* GRUPO B -- puntual, sin induccion: `cross_xi_xk_cancels` anula cada
   termino del sumatorio, asi que el sumatorio entero es cero. *)
Lemma groupB (rho kk : R) (n : nat) (x : nat -> R) :
  rho * sum_f_R0 (fun j => p0j rho kk (INR j + 1) * x j) n
  + sum_f_R0 (fun i => pij rho kk (kk - INR i) * x i) n = 0.
Proof.
  pose proof (sum_scal_l rho (fun j => p0j rho kk (INR j + 1) * x j) n) as H1.
  cbv beta in H1.
  pose proof (sum_plus (fun j => rho * (p0j rho kk (INR j + 1) * x j))
                       (fun i => pij rho kk (kk - INR i) * x i) n) as H2.
  cbv beta in H2.
  assert (H3 : sum_f_R0 (fun j => rho * (p0j rho kk (INR j + 1) * x j)
                                  + pij rho kk (kk - INR j) * x j) n = 0).
  { apply sum_zero. intros j Hj.
    assert (Hx : (pij rho kk (kk - INR j) + rho * p0j rho kk (INR j + 1)) * x j = 0)
      by (rewrite cross_xi_xk_cancels; ring).
    lra. }
  lra.
Qed.

(* ================================================================== *)
(*  EL TEOREMA                                                        *)
(* ================================================================== *)

Theorem delay_lyapunov_decrement_general_k
  (rho kk : R) (k' : nat) (x : nat -> R) (Hkk : kk = INR (S k')) :
  Vq (Pmat rho kk) (S k') (step rho (S k') x)
  = Vq (Pmat rho kk) (S k') x - 4 * rho * (1 - rho) * (x O * x O).
Proof.
  assert (Hsym : forall i j, Pmat rho kk i j = Pmat rho kk j i)
    by (intros; apply Pmat_sym).
  assert (Hk1 : INR k' + 1 = kk) by (rewrite Hkk, S_INR; ring).

  (* --- V(step x): fila 0 en forma normal, bloque de retardos = Vq Q k' x --- *)
  pose proof (Vq_decompose (Pmat rho kk) k' (step rho (S k') x) Hsym) as Hy.
  cbv beta in Hy.
  rewrite (Vq_step_delay_block (Pmat rho kk) k' (S k') x rho) in Hy.
  assert (HSA : sum_f_R0 (fun j => Pmat rho kk O (S j)
                                   * step rho (S k') x (S j)) k'
              = sum_f_R0 (fun j => p0j rho kk (INR j + 1) * x j) k').
  { apply sum_ext. intros j Hj. rewrite Pmat_row0. reflexivity. }
  rewrite HSA, Pmat_diag0, !step_O in Hy.

  (* --- V(x): fila 0 en forma normal, bloque de retardos = Vq Q k' (x o S) --- *)
  pose proof (Vq_decompose (Pmat rho kk) k' x Hsym) as Hx.
  cbv beta in Hx.
  rewrite (Vq_plain_delay_block (Pmat rho kk) k' x) in Hx.
  assert (HSB : sum_f_R0 (fun j => Pmat rho kk O (S j) * x (S j)) k'
              = sum_f_R0 (fun j => p0j rho kk (INR j + 1) * x (S j)) k').
  { apply sum_ext. intros j Hj. rewrite Pmat_row0. reflexivity. }
  rewrite HSB, Pmat_diag0 in Hx.

  (* --- el telescopado, con los bordes en forma normal --- *)
  pose proof (Vq_toeplitz_telescope (fun a b => Pmat rho kk (S a) (S b)) k' x
                (fun i j => Pmat_sym rho kk (S i) (S j))
                (fun i j => Pmat_toeplitz rho kk i j)) as Htel.
  cbv beta in Htel.
  assert (HSC : sum_f_R0 (fun j => Pmat rho kk (S O) (S (S j)) * x (S j)) k'
              = sum_f_R0 (fun j => pij rho kk (INR j + 1) * x (S j)) k').
  { apply sum_ext. intros j Hj. rewrite Pmat_delay_head. reflexivity. }
  assert (HSD : sum_f_R0 (fun i => Pmat rho kk (S i) (S (S k')) * x i) k'
              = sum_f_R0 (fun i => pij rho kk (kk - INR i) * x i) k').
  { apply sum_ext. intros i Hi.
    rewrite (Pmat_delay_back rho kk k' i Hi Hkk). reflexivity. }
  rewrite HSC, HSD, !Pmat_delay_corner in Htel.

  (* --- los dos grupos --- *)
  pose proof (groupA rho kk k' x) as HA. rewrite Hk1 in HA.
  pose proof (groupB rho kk k' x) as HB.

  (* --- ensamblado: los sumatorios se eliminan y queda un anillo --- *)
  assert (HVq : Vq (fun a b => Pmat rho kk (S a) (S b)) k' x
              = Vq (fun a b => Pmat rho kk (S a) (S b)) k' (fun i => x (S i))
                + (pij rho kk 0 * x O * x O
                   + 2 * (x O * sum_f_R0
                            (fun j => pij rho kk (INR j + 1) * x (S j)) k')
                   - 2 * (x (S k') * sum_f_R0
                            (fun i => pij rho kk (kk - INR i) * x i) k')
                   - pij rho kk 0 * x (S k') * x (S k'))) by lra.
  assert (HSBv : sum_f_R0 (fun j => p0j rho kk (INR j + 1) * x (S j)) k'
              = (1 - rho) * sum_f_R0 (fun j => p0j rho kk (INR j + 1) * x j) k'
                + sum_f_R0 (fun j => pij rho kk (INR j + 1) * x (S j)) k'
                - ((1 - rho) * (p0j rho kk 1 * x O)
                   + (pij rho kk kk - p0j rho kk kk) * x (S k'))) by lra.
  assert (HSDv : sum_f_R0 (fun i => pij rho kk (kk - INR i) * x i) k'
              = - (rho * sum_f_R0 (fun j => p0j rho kk (INR j + 1) * x j) k'))
    by lra.
  rewrite Hy, Hx, HVq, HSBv, HSDv.
  unfold p00, p0j, pij. ring.
Qed.

(* Los tres escalones ya mecanizados son instancias: k=1,2,3 se obtienen
   poniendo k' = 0,1,2. Se deja el corolario k=1 como testigo de que el
   enunciado general reproduce el caso base sin hipotesis extra. *)
Corollary delay_lyapunov_decrement_k1 (rho : R) (x : nat -> R) :
  Vq (Pmat rho (INR 1)) 1 (step rho 1 x)
  = Vq (Pmat rho (INR 1)) 1 x - 4 * rho * (1 - rho) * (x O * x O).
Proof. apply (delay_lyapunov_decrement_general_k rho (INR 1) 0 x). reflexivity. Qed.

(* ================================================================== *)
(*  CONSECUENCIAS SOBRE LA TRAYECTORIA                                *)
(* ================================================================== *)
(* Las mismas tres consecuencias que los archivos k=1 y k=2 sacan del
   decremento -- monotonia, conservacion en el borde rho=1 y presupuesto
   telescopado -- ahora generales en k. *)

Corollary delay_lyapunov_decreasing_general_k
  (rho kk : R) (k' : nat) (x : nat -> R) :
  kk = INR (S k') -> 0 <= rho <= 1 ->
  Vq (Pmat rho kk) (S k') (step rho (S k') x)
  <= Vq (Pmat rho kk) (S k') x.
Proof.
  intros Hkk Hrho.
  rewrite (delay_lyapunov_decrement_general_k rho kk k' x Hkk).
  assert (Hq : 0 <= 4 * rho * (1 - rho)) by nra.
  assert (Hs : 0 <= x O * x O) by nra.
  pose proof (Rmult_le_pos _ _ Hq Hs). lra.
Qed.

(* Estricta salvo en el nucleo: el unico estado que no pierde energia en
   un paso es el que tiene el valor actual en cero. *)
Corollary delay_lyapunov_strict_general_k
  (rho kk : R) (k' : nat) (x : nat -> R) :
  kk = INR (S k') -> 0 < rho < 1 -> x O <> 0 ->
  Vq (Pmat rho kk) (S k') (step rho (S k') x)
  < Vq (Pmat rho kk) (S k') x.
Proof.
  intros Hkk Hrho Hx0.
  rewrite (delay_lyapunov_decrement_general_k rho kk k' x Hkk).
  pose proof (Rlt_0_sqr (x O) Hx0) as Hs. unfold Rsqr in Hs.
  assert (Hq : 0 < 4 * rho * (1 - rho)) by nra.
  pose proof (Rmult_lt_0_compat _ _ Hq Hs). lra.
Qed.

(* El borde rho = 1 (canal enteramente retardado) conserva. *)
Corollary delay_lyapunov_conserved_general_k_rho_eq_one
  (kk : R) (k' : nat) (x : nat -> R) :
  kk = INR (S k') ->
  Vq (Pmat 1 kk) (S k') (step 1 (S k') x) = Vq (Pmat 1 kk) (S k') x.
Proof.
  intro Hkk.
  rewrite (delay_lyapunov_decrement_general_k 1 kk k' x Hkk). ring.
Qed.

(* Iteracion del paso retardado. *)
Fixpoint iter_step (rho : R) (k : nat) (x : nat -> R) (n : nat) : nat -> R :=
  match n with
  | O => x
  | S m => step rho k (iter_step rho k x m)
  end.

(* PRESUPUESTO TELESCOPADO, general en k: la energia gastada en n+1 pasos
   es exactamente 4*rho*(1-rho) por la suma de los cuadrados de los
   valores actuales visitados. Ninguna desigualdad: una igualdad. *)
Theorem delay_lyapunov_energy_telescoping_general_k
  (rho kk : R) (k' n : nat) (x : nat -> R) (Hkk : kk = INR (S k')) :
  Vq (Pmat rho kk) (S k') (iter_step rho (S k') x (S n))
  = Vq (Pmat rho kk) (S k') x
    - 4 * rho * (1 - rho)
      * sum_f_R0 (fun i => iter_step rho (S k') x i O
                           * iter_step rho (S k') x i O) n.
Proof.
  induction n as [|n IH].
  - cbn [iter_step sum_f_R0].
    apply (delay_lyapunov_decrement_general_k rho kk k' x Hkk).
  - replace (iter_step rho (S k') x (S (S n)))
       with (step rho (S k') (iter_step rho (S k') x (S n))) by reflexivity.
    rewrite (delay_lyapunov_decrement_general_k rho kk k'
               (iter_step rho (S k') x (S n)) Hkk).
    rewrite IH.
    replace (sum_f_R0 (fun i => iter_step rho (S k') x i O
                                * iter_step rho (S k') x i O) (S n))
       with (sum_f_R0 (fun i => iter_step rho (S k') x i O
                                * iter_step rho (S k') x i O) n
             + iter_step rho (S k') x (S n) O
               * iter_step rho (S k') x (S n) O) by reflexivity.
    ring.
Qed.

(* Y el presupuesto acotado: si V es no negativa a lo largo de la
   trayectoria, la suma de cuadrados visitados esta acotada por V(x)
   dividido por el decremento unitario -- la version general-k del
   `energy_budget` de los escalones. *)
Corollary delay_lyapunov_energy_budget_general_k
  (rho kk : R) (k' n : nat) (x : nat -> R) :
  kk = INR (S k') -> 0 < rho < 1 ->
  0 <= Vq (Pmat rho kk) (S k') (iter_step rho (S k') x (S n)) ->
  4 * rho * (1 - rho)
    * sum_f_R0 (fun i => iter_step rho (S k') x i O
                         * iter_step rho (S k') x i O) n
  <= Vq (Pmat rho kk) (S k') x.
Proof.
  intros Hkk Hrho Hpos.
  rewrite (delay_lyapunov_energy_telescoping_general_k rho kk k' n x Hkk) in Hpos.
  lra.
Qed.

(* ================================================================== *)
(*  EL PUENTE A LOS ESCALONES YA MECANIZADOS                          *)
(* ================================================================== *)
(* Hasta aca "los V1 y V2 existentes son los casos k=1,2 de la forma  *)
(* cerrada" era una comprobacion CONTRA UN CAS, reportada en prosa.   *)
(* Estos dos lemas la vuelven un teorema de Coq: el certificado       *)
(* general instanciado en k=1 y k=2 ES, literalmente, la definicion   *)
(* que SatiatedDelayLyapunovK1/K2.v ya usaban.                        *)

Require Import Libertad.SatiatedDelayLyapunovK1.
Require Import Libertad.SatiatedDelayLyapunovK2.

Lemma Vq_k1_is_SatiatedDelayV (rho : R) (x : nat -> R) :
  Vq (Pmat rho (INR 1)) 1 x = SatiatedDelayV rho (x O) (x (S O)).
Proof.
  unfold Vq, SatiatedDelayV. cbn [sum_f_R0].
  rewrite Pmat_diag0, Pmat_delay_corner.
  rewrite (Pmat_row0 rho (INR 1) O).
  rewrite (Pmat_sym rho (INR 1) (S O) O), (Pmat_row0 rho (INR 1) O).
  unfold p00, p0j, pij.
  replace (INR 1) with 1 by (simpl; ring).
  replace (INR O + 1) with 1 by (simpl; ring).
  ring.
Qed.

Lemma step_k1_is_SatiatedDelayMap (rho : R) (x : nat -> R) :
  step rho 1 x O = SatiatedDelayMap rho (x O) (x (S O)).
Proof. reflexivity. Qed.

Lemma Vq_k2_is_SatiatedDelayV2 (rho : R) (x : nat -> R) :
  Vq (Pmat rho (INR 2)) 2 x
  = SatiatedDelayV2 rho (x O) (x (S O)) (x (S (S O))).
Proof.
  unfold Vq, SatiatedDelayV2. cbn [sum_f_R0].
  rewrite (Pmat_sym rho (INR 2) (S O) O).
  rewrite (Pmat_sym rho (INR 2) (S (S O)) O).
  rewrite (Pmat_sym rho (INR 2) (S (S O)) (S O)).
  rewrite Pmat_diag0, !Pmat_delay_corner.
  rewrite (Pmat_row0 rho (INR 2) O), (Pmat_row0 rho (INR 2) (S O)).
  rewrite (Pmat_delay_head rho (INR 2) O).
  unfold p00, p0j, pij.
  replace (INR 2) with 2 by (simpl; ring).
  replace (INR O + 1) with 1 by (simpl; ring).
  replace (INR (S O) + 1) with 2 by (simpl; ring).
  ring.
Qed.

Lemma step_k2_is_SatiatedDelayMap2 (rho : R) (x : nat -> R) :
  step rho 2 x O = SatiatedDelayMap2 rho (x O) (x (S O)) (x (S (S O))).
Proof. reflexivity. Qed.
