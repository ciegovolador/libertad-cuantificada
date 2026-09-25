(* ==================================================================== *)
(* FastEquilibriumNeedsOriginInHull.v                                   *)
(*                                                                      *)
(* LA CLAUSULA DE EXISTENCIA DE LA ESTABILIDAD RAPIDA, sobre el mapa     *)
(* acoplado F mismo y en dimension y numero de regiones generales.       *)
(*                                                                      *)
(* La estabilidad rapida pide tres cosas de x*(theta): que EXISTA, que   *)
(* sea unico, y que sea globalmente asintoticamente estable. Hasta ahora *)
(* el proyecto no tenia ningun enunciado general sobre la primera. Este  *)
(* archivo la caracteriza geometricamente.                               *)
(*                                                                      *)
(* LA OBSERVACION. En un punto fijo de F la conducta se anula (ver       *)
(* SlowRuleGameFrozenAtFastEquilibrium.v: el teacher iguala al jugador y *)
(* el termino de auto-destilacion se cancela), y b = W_v <e>_w. Con W_v  *)
(* inyectiva eso obliga <e>_w = 0. Pero <e>_w es una combinacion convexa *)
(* de las regiones con pesos softmax ESTRICTAMENTE POSITIVOS. Luego un   *)
(* equilibrio rapido EXHIBE el origen dentro del casco convexo de las    *)
(* regiones -- y si el origen no esta ahi, no hay equilibrio.            *)
(*                                                                      *)
(* QUE SE PRUEBA                                                        *)
(*                                                                      *)
(* separated_regions_have_no_fast_equilibrium: si ALGUNA direccion u ve  *)
(*   todas las regiones estrictamente positivas, entonces NO existe      *)
(*   equilibrio rapido. Es un CERTIFICADO DE NO EXISTENCIA, chequeable:  *)
(*   basta exhibir u. General en d y en el numero de regiones.           *)
(*   Consecuencia para el paper: ahi la estabilidad rapida falla por     *)
(*   AUSENCIA de equilibrio, no por inestabilidad de uno -- un modo de   *)
(*   fallo distinto de los dos que el paper ya documenta (repulsor en    *)
(*   R=2, multiestabilidad en la rama saciada).                          *)
(*                                                                      *)
(* fast_equilibrium_puts_origin_in_the_hull: la direccion positiva del   *)
(*   mismo criterio -- un equilibrio produce pesos w_i > 0 que suman 1   *)
(*   con sum_i w_i e_i = 0, o sea el origen como combinacion convexa     *)
(*   ESTRICTA de las regiones.                                           *)
(*                                                                      *)
(* symmetric_pair_has_a_fast_equilibrium: no vacuidad del otro lado --   *)
(*   dos regiones en +1 y -1, consulta en el origen, y el equilibrio     *)
(*   existe. Sin esto el criterio podria ser vacio por imposible.        *)
(*                                                                      *)
(* ALCANCE, sin inflar. La reciproca GENERAL -- que el origen en el      *)
(* INTERIOR del casco implique que el equilibrio existe -- NO se prueba  *)
(* aqui. Es cierta (log-sum-exp es convexa y coerciva bajo esa           *)
(* hipotesis, y su minimo es el equilibrio), pero pide alcanzar el       *)
(* minimo de una funcion coerciva, o sea compacidad en R^d, que este     *)
(* build no tiene. Lo que queda cerrado es la direccion de NO            *)
(* existencia, en general, mas un testigo de existencia.                 *)
(*                                                                      *)
(* Y esto NO cierra la estabilidad rapida: unicidad y estabilidad        *)
(* asintotica global siguen abiertas, y la global es FALSA en los        *)
(* subsistemas ya analizados. Cierra una de las tres clausulas, en una   *)
(* direccion.                                                            *)
(*                                                                      *)
(* 16 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                           *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.RankOnePrimitives.
Require Import Libertad.SlowRuleGameFrozenAtFastEquilibrium.
Open Scope R_scope.

Lemma sum_f_R0_gt0 (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 < f i) -> 0 < sum_f_R0 f k.
Proof.
  induction k as [| k IH]; intro H; simpl.
  - apply H, le_n.
  - apply Rplus_lt_0_compat; [apply IH; intros i Hi; apply H; lia | apply H; lia].
Qed.

Lemma freeZ_pos (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R) (p : nat -> R) :
  0 < freeZ nR d Wq Wk Evec T p.
Proof.
  unfold freeZ. apply sum_f_R0_gt0. intros i _. unfold freeexp. apply exp_pos.
Qed.

Lemma freeweight_pos (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R) (p : nat -> R) (i : nat) :
  0 < freeweight nR d Wq Wk Evec T p i.
Proof.
  unfold freeweight. apply Rdiv_lt_0_compat.
  - unfold freeexp. apply exp_pos.
  - apply freeZ_pos.
Qed.

(* the separating functional, applied to the weighted centroid *)
Lemma dot_centroid (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R)
      (p u : nat -> R) :
  satdot d u (freeebar nR d Wq Wk Evec T p)
  = sum_f_R0 (fun i => freeweight nR d Wq Wk Evec T p i * satdot d u (Evec i)) nR.
Proof.
  unfold satdot, freeebar.
  transitivity (sum_f_R0 (fun l => sum_f_R0
     (fun i => freeweight nR d Wq Wk Evec T p i * (u l * Evec i l)) nR) d).
  - apply sum_f_R0_ext. intros l _.
    rewrite <- sum_f_R0_scal_l. apply sum_f_R0_ext. intros i _. ring.
  - rewrite (sum_f_R0_swap
      (fun l i => freeweight nR d Wq Wk Evec T p i * (u l * Evec i l)) d nR).
    apply sum_f_R0_ext. intros i _.
    rewrite <- sum_f_R0_scal_l. apply sum_f_R0_ext. intros l _. ring.
Qed.

(* THE NON-EXISTENCE CERTIFICATE, general d and R:
   if some direction u sees every region strictly positively, then the fast
   layer has NO equilibrium at all -- fast stability fails by ABSENCE of an
   equilibrium, not by instability of one. *)
Theorem separated_regions_have_no_fast_equilibrium
  (nR d : nat) (Wq Wk Wv Evec : nat -> nat -> R) (T : R) (p u : nat -> R) :
  Wv_injective d Wv ->
  (forall i, (i <= nR)%nat -> 0 < satdot d u (Evec i)) ->
  ~ (forall k, (k <= d)%nat -> freeb nR d Wq Wk Wv Evec T p k = 0).
Proof.
  intros Hinj Hsep Hfix.
  assert (Hz : forall k, (k <= d)%nat -> freeebar nR d Wq Wk Evec T p k = 0)
    by (apply free_equilibrium_forces_zero_centroid with (Wv := Wv); assumption).
  assert (Hdot : satdot d u (freeebar nR d Wq Wk Evec T p) = 0).
  { unfold satdot. apply sum_f_R0_zero. intros l Hl. rewrite Hz by assumption. ring. }
  rewrite dot_centroid in Hdot.
  assert (Hpos : 0 < sum_f_R0
      (fun i => freeweight nR d Wq Wk Evec T p i * satdot d u (Evec i)) nR).
  { apply sum_f_R0_gt0. intros i Hi.
    apply Rmult_lt_0_compat; [apply freeweight_pos | apply Hsep, Hi]. }
  lra.
Qed.

Lemma freeweight_sums_to_one (nR d : nat) (Wq Wk Evec : nat -> nat -> R) (T : R) (p : nat -> R) :
  sum_f_R0 (freeweight nR d Wq Wk Evec T p) nR = 1.
Proof.
  assert (HZ : freeZ nR d Wq Wk Evec T p <> 0)
    by (apply Rgt_not_eq, freeZ_pos).
  unfold freeweight.
  transitivity (/ freeZ nR d Wq Wk Evec T p * sum_f_R0 (freeexp d Wq Wk Evec T p) nR).
  - rewrite <- sum_f_R0_scal_l. apply sum_f_R0_ext. intros i _. field. exact HZ.
  - unfold freeZ in *. field. exact HZ.
Qed.

(* THE CRITERION, stated positively: a fast equilibrium EXHIBITS the origin as a
   strict convex combination of the regions.  Together with the theorem above
   this is an exact geometric criterion for the existence clause of fast
   stability -- the first general statement about F itself, not a reduced object. *)
Theorem fast_equilibrium_puts_origin_in_the_hull
  (nR d : nat) (Wq Wk Wv Evec : nat -> nat -> R) (T : R) (p : nat -> R) :
  Wv_injective d Wv ->
  (forall k, (k <= d)%nat -> freeb nR d Wq Wk Wv Evec T p k = 0) ->
  exists w : nat -> R,
    (forall i, 0 < w i)
    /\ sum_f_R0 w nR = 1
    /\ (forall l, (l <= d)%nat -> sum_f_R0 (fun i => w i * Evec i l) nR = 0).
Proof.
  intros Hinj Hfix.
  exists (freeweight nR d Wq Wk Evec T p).
  repeat split.
  - intro i. apply freeweight_pos.
  - apply freeweight_sums_to_one.
  - intros l Hl.
    change (sum_f_R0 (fun i => freeweight nR d Wq Wk Evec T p i * Evec i l) nR)
      with (freeebar nR d Wq Wk Evec T p l).
    apply (free_equilibrium_forces_zero_centroid nR d Wq Wk Wv Evec T p Hinj Hfix l Hl).
Qed.

(* --- the criterion is not vacuous on the other side: an equilibrium exists --- *)
(* one coordinate, two regions at +1 and -1, query at the origin *)

Definition Ew : nat -> nat -> R :=
  fun i l => match i, l with | O, O => 1 | S O, O => -1 | _, _ => 0 end.

Definition Iw : nat -> nat -> R := fun i j => delta j i.

Definition pw : nat -> R := fun _ => 0.

Lemma w_alpha_is_zero : forall i, freealpha 0 Iw Iw Ew pw i = 0.
Proof.
  intro i. unfold freealpha, satdot, satmv, pw. simpl. ring.
Qed.

Lemma w_exp_is_one : forall i, freeexp 0 Iw Iw Ew 1 pw i = 1.
Proof.
  intro i. unfold freeexp. rewrite w_alpha_is_zero.
  replace (0 / 1) with 0 by field. apply exp_0.
Qed.

Lemma w_Z_is_two : freeZ 1 0 Iw Iw Ew 1 pw = 2.
Proof.
  unfold freeZ.
  change (sum_f_R0 (freeexp 0 Iw Iw Ew 1 pw) 1)
    with (freeexp 0 Iw Iw Ew 1 pw 0%nat + freeexp 0 Iw Iw Ew 1 pw 1%nat).
  rewrite !w_exp_is_one. ring.
Qed.

Lemma w_weight_is_half : forall i, freeweight 1 0 Iw Iw Ew 1 pw i = 1 / 2.
Proof.
  intro i. unfold freeweight. rewrite w_exp_is_one, w_Z_is_two. field.
Qed.

Lemma satmv_Iw (v : nat -> R) : satmv 0 Iw v 0%nat = v 0%nat.
Proof.
  unfold satmv.
  change (sum_f_R0 (fun l : nat => Iw 0%nat l * v l) 0) with (Iw 0%nat 0%nat * v 0%nat).
  unfold Iw, delta. destruct (Nat.eq_dec 0%nat 0%nat) as [_ | Hc]; [ring | congruence].
Qed.

(* the criterion is not vacuous on the other side: two regions at +1 and -1,
   query at the origin, and the fast layer IS at equilibrium there *)
Theorem symmetric_pair_has_a_fast_equilibrium :
  forall k, (k <= 0)%nat -> freeb 1 0 Iw Iw Iw Ew 1 pw k = 0.
Proof.
  intros k Hk. assert (Hk0 : k = 0%nat) by lia. subst k.
  unfold freeb.
  change (sum_f_R0
     (fun i => freeweight 1 0 Iw Iw Ew 1 pw i * satmv 0 Iw (Ew i) 0%nat) 1)
    with (freeweight 1 0 Iw Iw Ew 1 pw 0%nat * satmv 0 Iw (Ew 0%nat) 0%nat
        + freeweight 1 0 Iw Iw Ew 1 pw 1%nat * satmv 0 Iw (Ew 1%nat) 0%nat).
  rewrite !w_weight_is_half, !satmv_Iw.
  unfold Ew. cbv beta iota. field.
Qed.

(* ==================================================================== *)
(* EL CANAL DE VALOR NO MUEVE LOS EQUILIBRIOS.                          *)
(*                                                                      *)
(* La Observacion 11 obtiene existencia, unicidad y convergencia global  *)
(* DENTRO de la rama saciada (V_i = c Wq^T C_i), donde la recursion es   *)
(* descenso de gradiente sobre phi = ln Z. Eso hace parecer que las tres *)
(* clausulas necesitan la atadura. Dos de ellas no.                      *)
(*                                                                      *)
(* La condicion de punto fijo es b = W_v <e>_w = 0, y con W_v inyectiva  *)
(* eso es <e>_w = 0 -- que NO MENCIONA W_v. Luego el CONJUNTO de         *)
(* equilibrios rapidos es el mismo para todo canal de valor inyectivo:   *)
(* es el conjunto critico de ln Z, que depende solo de W_q^T W_k y de    *)
(* las regiones.                                                        *)
(*                                                                      *)
(* Reparto que esto deja, para UN jugador:                               *)
(*   existencia  -- no depende de W_v (criterio de casco convexo)        *)
(*   unicidad    -- no depende de W_v (convexidad estricta de ln Z)      *)
(*   estabilidad -- AHI vive V: el criterio del paper es el signo de     *)
(*                  Cov_w(V,C) W_q, y es lo unico que el canal de valor  *)
(*                  decide.                                              *)
(* ==================================================================== *)

Lemma centroid_zero_gives_zero_behaviour
  (nR d : nat) (Wq Wk Wv Evec : nat -> nat -> R) (T : R) (p : nat -> R) :
  (forall l, (l <= d)%nat -> freeebar nR d Wq Wk Evec T p l = 0) ->
  forall k, (k <= d)%nat -> freeb nR d Wq Wk Wv Evec T p k = 0.
Proof.
  intros Hz k Hk. rewrite freeb_is_Wv_of_centroid. unfold satmv.
  apply sum_f_R0_zero. intros l Hl. rewrite Hz by assumption. ring.
Qed.

(* the fixed-point condition, with W_v eliminated *)
Theorem fast_equilibrium_is_exactly_zero_centroid
  (nR d : nat) (Wq Wk Wv Evec : nat -> nat -> R) (T : R) (p : nat -> R) :
  Wv_injective d Wv ->
  ((forall k, (k <= d)%nat -> freeb nR d Wq Wk Wv Evec T p k = 0)
   <-> (forall l, (l <= d)%nat -> freeebar nR d Wq Wk Evec T p l = 0)).
Proof.
  intro Hinj. split.
  - intro Hb. apply free_equilibrium_forces_zero_centroid with (Wv := Wv); assumption.
  - apply centroid_zero_gives_zero_behaviour.
Qed.

(* THE CONSEQUENCE: two different value channels have the SAME fast equilibria.
   So whatever existence and uniqueness hold for one -- e.g. for the satiated
   tie, where Observacion 11 proves them -- holds for EVERY injective value
   channel, on the free field.  The tie buys convergence, not the equilibria. *)
Theorem equilibrium_set_ignores_the_value_channel
  (nR d : nat) (Wq Wk Wv Wv' Evec : nat -> nat -> R) (T : R) (p : nat -> R) :
  Wv_injective d Wv -> Wv_injective d Wv' ->
  ((forall k, (k <= d)%nat -> freeb nR d Wq Wk Wv Evec T p k = 0)
   <-> (forall k, (k <= d)%nat -> freeb nR d Wq Wk Wv' Evec T p k = 0)).
Proof.
  intros H H'.
  rewrite (fast_equilibrium_is_exactly_zero_centroid nR d Wq Wk Wv Evec T p H).
  rewrite (fast_equilibrium_is_exactly_zero_centroid nR d Wq Wk Wv' Evec T p H').
  reflexivity.
Qed.
