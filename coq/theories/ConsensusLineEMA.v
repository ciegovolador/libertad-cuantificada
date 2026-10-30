(**********************************************************************)
(* LA RECTA DE CONSENSO: POR QUE NINGUN PONDERADO CIERRA EL CASO EMA  *)
(* -- Y QUE ES LO QUE SI LO CIERRA                                    *)
(*                                                                    *)
(* WeightedSmallGainEMA.v dejo un objetivo preciso: exhibir pesos con *)
(* rho(G) < 1 para la matriz de 4x4, o probar que no existen. La      *)
(* respuesta es que NO EXISTEN, y la razon es estructural, no de      *)
(* tamano ni de parametros.                                           *)
(*                                                                    *)
(* LA IMPOSIBILIDAD                                                   *)
(*                                                                    *)
(* no_weighting_if_all_rows_ge_one: si toda fila de una matriz no     *)
(* negativa suma >= 1, ningun peso positivo d y ningun q < 1 cumplen  *)
(* sum_j G_ij d_j <= q d_i. Es Perron-Frobenius (rho >= min de las    *)
(* sumas de fila) hecho a mano y sin teoria espectral: basta evaluar  *)
(* la condicion en el indice donde el peso es MINIMO, porque ahi      *)
(* d_j >= d_i para todo j y la fila entera queda por debajo.          *)
(*                                                                    *)
(* Aplicado al mapa de cuatro componentes: las filas de los teachers  *)
(* suman exactamente 1 y las de los jugadores >= 1 (probado en        *)
(* WeightedSmallGainEMA.v), luego la hipotesis se cumple y el         *)
(* ponderado no existe. La ruta ponderada, que ayer era "el siguiente *)
(* objetivo preciso", esta CERRADA en negativo.                       *)
(*                                                                    *)
(* LA RAZON DE FONDO                                                  *)
(*                                                                    *)
(* El bloque EMA (p,p') es una matriz ESTOCASTICA -filas (1-lam,lam)  *)
(* y (beta,1-beta), ambas suman 1-, luego tiene autovalor 1 con       *)
(* autovector (1,1). La diagonal p = p' es una direccion NEUTRA:      *)
(* ema_diagonal_is_fixed muestra que TODO punto de esa recta es fijo, *)
(* y ema_fixed_implies_diagonal que no hay otros. El conjunto de      *)
(* equilibrios de la auto-destilacion libre es una RECTA, no un       *)
(* punto, y por eso ema_free_uniqueness_fails: la pieza 1 de la estabilidad rapida     *)
(* -unicidad del equilibrio- falla de entrada.                        *)
(*                                                                    *)
(* No es un defecto del metodo de small-gain: ninguna norma puede     *)
(* dar contraccion donde hay un continuo de puntos fijos.             *)
(*                                                                    *)
(* Y LO QUE SI CIERRA EL CASO                                         *)
(*                                                                    *)
(* consensus_cut_by_behaviour: con el termino eta*b en la fila de p,  *)
(* un punto de la diagonal es fijo SI Y SOLO SI b se anula ahi. El    *)
(* termino de conducta RECORTA la recta de consenso al conjunto de    *)
(* ceros de la conducta. Luego la unicidad del equilibrio del mapa    *)
(* con EMA no se decide por argumentos de contraccion sino por        *)
(* CUANTOS CEROS TIENE b.                                             *)
(*                                                                    *)
(* Esto conecta con el otro extremo de este proyecto: la cadena de la *)
(* capa tanh probo (FixedPointUniquenessOrbit.v) que sobre la familia *)
(* de claves-cubo la conducta tiene un UNICO cero. Es decir, lo que   *)
(* rescata la unicidad de la estabilidad rapida bajo auto-destilacion es exactamente   *)
(* el resultado que se habia probado por otra via y para otra cosa.   *)
(*                                                                    *)
(* ALCANCE HONESTO                                                    *)
(*                                                                    *)
(* - La imposibilidad es del CERTIFICADO de small-gain ponderado, y   *)
(*   -por la recta de consenso- tambien de la unicidad para el mapa   *)
(*   LIBRE (sin conducta). Con conducta, lo que se prueba aqui es la  *)
(*   equivalencia "fijo en la diagonal <-> b = 0", no la unicidad del *)
(*   mapa completo: falta ver que no hay puntos fijos FUERA de la     *)
(*   diagonal cuando b no es cero, que con conducta ya no se sigue de *)
(*   ema_fixed_implies_diagonal.                                      *)
(* - Escalar, un grado de libertad por jugador.                       *)
(* - La forma EMA estandar se declara; §2.2 no la escribe.            *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)
Require Import Reals Lra.
Require Import Libertad.WeightedSmallGainEMA.
Require Import Lia.
Open Scope R_scope.

(* minimo sobre 0..n, y el indice donde se alcanza *)
Fixpoint vmin (f : nat -> R) (n : nat) : R :=
  match n with O => f O | S k => Rmin (vmin f k) (f (S k)) end.

Lemma vmin_le (f : nat -> R) (n i : nat) : (i <= n)%nat -> vmin f n <= f i.
Proof.
  revert i. induction n as [|k IH]; intros i Hi; simpl.
  - assert (i = 0)%nat by lia. subst. apply Rle_refl.
  - destruct (Nat.eq_dec i (S k)) as [->|Hne].
    + apply Rmin_r.
    + apply Rle_trans with (vmin f k); [apply Rmin_l | apply IH; lia].
Qed.

Lemma vmin_attained (f : nat -> R) (n : nat) :
  exists i, (i <= n)%nat /\ f i = vmin f n.
Proof.
  induction n as [|k [i [Hi Hval]]].
  - exists 0%nat. split; [lia | reflexivity].
  - simpl. destruct (Rle_dec (vmin f k) (f (S k))) as [Hle | Hgt].
    + exists i. split; [lia|]. rewrite Hval. symmetry. apply Rmin_left. exact Hle.
    + exists (S k). split; [lia|]. symmetry. apply Rmin_right. lra.
Qed.

(* ================================================================== *)
(*  IMPOSIBILIDAD: si TODA fila suma >= 1, NINGUN ponderado sirve.    *)
(*  Es el argumento de Perron-Frobenius rho(G) >= min_i (suma fila),  *)
(*  hecho a mano y sin teoria espectral: se evalua la condicion en el *)
(*  indice donde el peso es MINIMO.                                   *)
(* ================================================================== *)
Theorem no_weighting_if_all_rows_ge_one
  (n : nat) (G : nat -> nat -> R) (d : nat -> R) (q : R) :
  (forall i j, 0 <= G i j) ->
  (forall i, 0 < d i) ->
  (forall i, (i <= n)%nat -> 1 <= sum_f_R0 (G i) n) ->
  q < 1 ->
  ~ (forall i, (i <= n)%nat -> sum_f_R0 (fun j => G i j * d j) n <= q * d i).
Proof.
  intros HG Hd Hrows Hq Hcontra.
  destruct (vmin_attained d n) as [i0 [Hi0 Hmin]].
  assert (Hd0 : 0 < d i0) by apply Hd.
  (* cota inferior: sum_j G i0 j * d j >= (sum_j G i0 j) * d i0 >= d i0 *)
  assert (Hlow : sum_f_R0 (G i0) n * d i0
                 <= sum_f_R0 (fun j => G i0 j * d j) n).
  { rewrite <- (sum_f_R0_mult_r (G i0) (d i0) n).
    apply sum_f_R0_le_pt. intros j Hj.
    assert (Hdj : d i0 <= d j)
      by (rewrite Hmin; apply (vmin_le d n j); exact Hj).
    assert (HGij : 0 <= G i0 j) by apply HG.
    apply Rmult_le_compat_l; lra. }
  assert (Hrow0 : 1 <= sum_f_R0 (G i0) n) by (apply Hrows; exact Hi0).
  assert (Hge : d i0 <= sum_f_R0 (G i0) n * d i0).
  { assert (1 * d i0 <= sum_f_R0 (G i0) n * d i0)
      by (apply Rmult_le_compat_r; lra). lra. }
  assert (Hup : sum_f_R0 (fun j => G i0 j * d j) n <= q * d i0)
    by (apply Hcontra; exact Hi0).
  assert (q * d i0 < 1 * d i0) by (apply Rmult_lt_compat_r; lra).
  lra.
Qed.

(* ================================================================== *)
(*  POR QUE NINGUNA NORMA SIRVE: LA DIRECCION DE CONSENSO             *)
(*  El bloque EMA (p,p') es una matriz ESTOCASTICA: fila 0 es         *)
(*  (1-lam, lam) y fila 1 es (beta, 1-beta), ambas suman 1. Tiene     *)
(*  autovalor 1 con autovector (1,1). La diagonal p = p' es NEUTRA.   *)
(* ================================================================== *)
Section ConsensoEMA.

Variables lam beta : R.
Hypothesis Hlam : 0 < lam.
Hypothesis Hbeta : 0 < beta.

(* auto-destilacion libre: sin termino de conducta *)
Definition emaP (p p' : R) : R := (1 - lam) * p + lam * p'.
Definition emaQ (p p' : R) : R := (1 - beta) * p' + beta * p.

(* Todo punto de la diagonal es fijo: hay un CONTINUO de equilibrios *)
Theorem ema_diagonal_is_fixed (c : R) : emaP c c = c /\ emaQ c c = c.
Proof. unfold emaP, emaQ. split; ring. Qed.

(* ...y no hay otros: el conjunto de puntos fijos es EXACTAMENTE la recta *)
Theorem ema_fixed_implies_diagonal (p p' : R) :
  emaP p p' = p -> p = p'.
Proof.
  unfold emaP. intro H.
  assert (lam * (p' - p) = 0) by lra.
  assert (p' - p = 0) by (apply (Rmult_eq_reg_l lam); lra).
  lra.
Qed.

(* Consecuencia: la pieza 1 de la estabilidad rapida -unicidad del equilibrio- FALLA
   para la auto-destilacion libre. Dos puntos fijos distintos. *)
Theorem ema_free_uniqueness_fails :
  exists a b : R, a <> b
    /\ emaP a a = a /\ emaQ a a = a
    /\ emaP b b = b /\ emaQ b b = b.
Proof.
  exists 0, 1. repeat split; try (unfold emaP, emaQ; ring). lra.
Qed.

(* --- LO QUE ROMPE LA DEGENERACION: el termino de conducta --- *)
(* Con eta*b en la fila de p, un punto de la diagonal es fijo
   EXACTAMENTE cuando b se anula ahi. La recta de consenso se recorta
   al conjunto de CEROS DE LA CONDUCTA. *)
Definition emaPb (eta : R) (b : R -> R) (p p' : R) : R :=
  (1 - lam) * p + lam * p' + eta * b p.

Theorem consensus_cut_by_behaviour (eta : R) (b : R -> R) (c : R)
  (Heta : eta <> 0) :
  emaPb eta b c c = c <-> b c = 0.
Proof.
  unfold emaPb. split.
  - intro H. assert (eta * b c = 0) by lra.
    destruct (Rmult_integral _ _ H0); [lra | assumption].
  - intro H. rewrite H. ring.
Qed.

End ConsensoEMA.
