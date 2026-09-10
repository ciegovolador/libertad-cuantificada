(**********************************************************************)
(* CoupledSmallGainGlobalDecay.v                                       *)
(*                                                                     *)
(* La pieza que le faltaba a (H1) sobre el MAPA ACOPLADO.               *)
(*                                                                     *)
(* POR QUE EXISTE. El paper declara, al frente, que (H1) tal como se    *)
(* enuncia sobre F no tiene ninguna instancia verificada: los tres      *)
(* regimenes cierran el subsistema de UN jugador con el entorno         *)
(* congelado. Lo unico que habia sobre el mapa acoplado real era        *)
(* `CoupledSmallGain.v`, con dos piezas:                               *)
(*                                                                     *)
(*   - `coupled_strict_contraction`: contraccion ESTRICTA en max-norm   *)
(*   - `coupled_fixed_point_unique`: a lo sumo un punto fijo conjunto   *)
(*                                                                     *)
(* y el paper decia, correctamente, que eran dos piezas de (H1) y   *)
(* no la hipotesis entera. La pieza que faltaba es la que convierte una      *)
(* contraccion en ESTABILIDAD ASINTOTICA GLOBAL: que toda orbita, desde *)
(* cualquier condicion inicial, converja al punto fijo. Eso no es un    *)
(* corolario de la contraccion sin argumento -- hay que iterarla -- y   *)
(* es lo que se prueba aca.                                            *)
(*                                                                     *)
(* Se enuncia GENERICAMENTE sobre una distancia abstracta con la        *)
(* propiedad de contraccion, en vez de sobre `dinf` concreta, por dos   *)
(* razones: se compone con cualquier contraccion del proyecto (la de    *)
(* max-norm del par acoplado y la euclidea de `BanachContractionDecay`  *)
(* por igual), y deja ver que el contenido es la iteracion, no la       *)
(* geometria de la norma elegida.                                      *)
(*                                                                     *)
(* Lo que esto cierra y lo que no. CIERRA: bajo la condicion small-gain *)
(* GLOBAL, el mapa acoplado de dos jugadores es globalmente y           *)
(* geometricamente estable -- que es el contenido de (H1) -- sobre el   *)
(* mapa real, no sobre un subsistema reducido. NO CIERRA: que la        *)
(* condicion small-gain valga para la instancia softmax con parametros  *)
(* dados; eso es una desigualdad sobre ||D_E b^P||, ||D_p b^E|| que hay *)
(* que verificar caso por caso, y para el campo libre sigue abierta     *)
(* (Observacion 7 la refuta en R = 2 sin amortiguacion).                *)
(*                                                                     *)
(* Verificacion:                                                       *)
(* `./coq/check.sh theories/CoupledSmallGainGlobalDecay.v`.             *)
(**********************************************************************)

Require Import Reals Lra Lia.
Open Scope R_scope.

Section GlobalDecay.

(* El estado del par acoplado, abstracto: solo se le pide una distancia. *)
Variable St : Type.
Variable step : St -> St.
Variable d : St -> St -> R.

Variable q : R.
Hypothesis q_nonneg : 0 <= q.
Hypothesis q_lt_1 : q < 1.

Hypothesis d_nonneg : forall x y, 0 <= d x y.
Hypothesis contraction : forall x y, d (step x) (step y) <= q * d x y.

(* La orbita desde x0. *)
Fixpoint sg_orbit (x0 : St) (k : nat) : St :=
  match k with
  | O => x0
  | S k' => step (sg_orbit x0 k')
  end.

Variable xstar : St.
Hypothesis xstar_fixed : step xstar = xstar.

(* ================================================================== *)
(* El decaimiento geometrico, por induccion sobre la contraccion.      *)
(* ================================================================== *)

Theorem global_geometric_decay (x0 : St) :
  forall k, d (sg_orbit x0 k) xstar <= q ^ k * d x0 xstar.
Proof.
  induction k as [|k IH]; simpl.
  - rewrite Rmult_1_l. apply Rle_refl.
  - assert (Hstep : d (step (sg_orbit x0 k)) xstar <= q * d (sg_orbit x0 k) xstar).
    { replace (d (step (sg_orbit x0 k)) xstar)
         with (d (step (sg_orbit x0 k)) (step xstar))
         by (rewrite xstar_fixed; reflexivity).
      apply contraction. }
    assert (Hq : q * d (sg_orbit x0 k) xstar <= q * (q ^ k * d x0 xstar))
      by (apply Rmult_le_compat_l; assumption).
    lra.
Qed.

(* Estabilidad asintotica GLOBAL: desde CUALQUIER x0, no solo cerca.
   Es la conclusion de (H1), y es lo que la contraccion sola no daba. *)
Theorem globally_asymptotically_stable (x0 : St) :
  Un_cv (fun k => d (sg_orbit x0 k) xstar) 0.
Proof.
  intros eps Heps.
  pose (D := 1 + d x0 xstar).
  assert (HD : 0 < D) by (unfold D; pose proof (d_nonneg x0 xstar); lra).
  assert (Hqabs : Rabs q < 1) by (rewrite Rabs_pos_eq by exact q_nonneg; exact q_lt_1).
  assert (Heps' : 0 < eps / D) by (apply Rdiv_lt_0_compat; assumption).
  destruct (pow_lt_1_zero q Hqabs (eps / D) Heps') as [N HN].
  exists N. intros k Hk.
  specialize (HN k Hk).
  assert (Hpk : q ^ k < eps / D).
  { pose proof (Rle_abs (q ^ k)). lra. }
  unfold R_dist. rewrite Rminus_0_r.
  pose proof (d_nonneg (sg_orbit x0 k) xstar) as Hnn.
  rewrite (Rabs_pos_eq (d (sg_orbit x0 k) xstar)) by exact Hnn.
  pose proof (global_geometric_decay x0 k) as Hdec.
  assert (Hle : q ^ k * d x0 xstar <= q ^ k * D).
  { apply Rmult_le_compat_l; [apply pow_le; exact q_nonneg | unfold D; lra]. }
  assert (Hlt : q ^ k * D < (eps / D) * D) by (apply Rmult_lt_compat_r; assumption).
  replace (eps / D * D) with eps in Hlt by (field; lra).
  lra.
Qed.

(* ================================================================== *)
(* La consecuencia que no es (H1) sino (H4).                           *)
(*                                                                     *)
(* El Hecho 5 pide, ademas de (H1), la ACOTACION casi segura           *)
(* sup_k (||x_k|| + ||theta_k||) < infinito.  Para la mitad rapida eso  *)
(* sale de la misma contraccion, sin hipotesis nueva: como q^k <= 1, la *)
(* distancia al punto fijo nunca supera la inicial.  No hace falta      *)
(* converger para estar acotado -- basta no alejarse.                   *)
(* ================================================================== *)

Lemma pow_le_one (k : nat) : q ^ k <= 1.
Proof.
  induction k as [|k IH]; simpl; [lra |].
  assert (Hnn : 0 <= q ^ k) by (apply pow_le; exact q_nonneg).
  nra.
Qed.

(* La orbita nunca se aleja mas que su distancia inicial al punto fijo. *)
Theorem orbit_bounded_by_initial_distance (x0 : St) :
  forall k, d (sg_orbit x0 k) xstar <= d x0 xstar.
Proof.
  intro k.
  pose proof (global_geometric_decay x0 k) as Hdec.
  pose proof (pow_le_one k) as Hp.
  pose proof (d_nonneg x0 xstar) as Hnn.
  nra.
Qed.

(* Dicho como lo pide (H4): existe una cota uniforme en k. *)
Theorem orbit_uniformly_bounded (x0 : St) :
  exists B : R, 0 <= B /\ forall k, d (sg_orbit x0 k) xstar <= B.
Proof.
  exists (d x0 xstar). split.
  - apply d_nonneg.
  - apply orbit_bounded_by_initial_distance.
Qed.

End GlobalDecay.

(* ================================================================== *)
(* Instanciacion contra el par acoplado real.                          *)
(*                                                                     *)
(* Sin esto lo de arriba seria un teorema abstracto sobre contracciones *)
(* y no una clausura de nada. `CoupledSmallGain.v` da la contraccion    *)
(* estricta en max-norm sobre el estado (p,e) del par de DOS jugadores; *)
(* aca se la enchufa, con el estado como par de reales y `dinf` como    *)
(* distancia, y sale la conclusion que (H1) pide.                       *)
(* ================================================================== *)

Require Import Libertad.CoupledSmallGain.

Section CoupledInstance.

Variable P E : R -> R -> R.          (* las dos actualizaciones rapidas *)
Variable qc : R.
Hypothesis qc_nonneg : 0 <= qc.
Hypothesis qc_lt_1 : qc < 1.
Hypothesis coupled_contracts :
  forall p e p' e',
    dinf (P p e) (E p e) (P p' e') (E p' e')
    <= qc * dinf p e p' e'.

Definition cstep (x : R * R) : R * R := (P (fst x) (snd x), E (fst x) (snd x)).
Definition cdist (x y : R * R) : R := dinf (fst x) (snd x) (fst y) (snd y).

Lemma cdist_nonneg (x y : R * R) : 0 <= cdist x y.
Proof. unfold cdist. apply dinf_nonneg. Qed.

Lemma cstep_contracts (x y : R * R) : cdist (cstep x) (cstep y) <= qc * cdist x y.
Proof. unfold cdist, cstep. simpl. apply coupled_contracts. Qed.

(* (H1) SOBRE EL MAPA ACOPLADO: dado el punto fijo conjunto -- unico por
   `coupled_fixed_point_unique` -- toda orbita, desde cualquier estado
   inicial, converge a el, y lo hace geometricamente. Es la pieza que
   faltaba: contraccion + unicidad no daban convergencia global sin
   iterar la contraccion, y eso es lo que se itera aca. *)
Theorem coupled_globally_asymptotically_stable
  (xstar : R * R) (Hfix : cstep xstar = xstar) (x0 : R * R) :
  Un_cv (fun k => cdist (sg_orbit (R * R) cstep x0 k) xstar) 0.
Proof.
  apply (globally_asymptotically_stable (R * R) cstep cdist qc
           qc_nonneg qc_lt_1 cdist_nonneg cstep_contracts xstar Hfix).
Qed.

Theorem coupled_geometric_rate
  (xstar : R * R) (Hfix : cstep xstar = xstar) (x0 : R * R) (k : nat) :
  cdist (sg_orbit (R * R) cstep x0 k) xstar <= qc ^ k * cdist x0 xstar.
Proof.
  apply (global_geometric_decay (R * R) cstep cdist qc
           qc_nonneg cstep_contracts xstar Hfix).
Qed.

(* (H4), mitad rapida, sobre el par acoplado real. *)
Theorem coupled_orbit_bounded
  (xstar : R * R) (Hfix : cstep xstar = xstar) (x0 : R * R) :
  exists B : R, 0 <= B /\ forall k, cdist (sg_orbit (R * R) cstep x0 k) xstar <= B.
Proof.
  apply (orbit_uniformly_bounded (R * R) cstep cdist qc
           qc_nonneg qc_lt_1 cdist_nonneg cstep_contracts xstar Hfix).
Qed.

End CoupledInstance.
