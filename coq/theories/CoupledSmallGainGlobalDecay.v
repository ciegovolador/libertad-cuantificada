(**********************************************************************)
(* CoupledSmallGainGlobalDecay.v                                       *)
(*                                                                     *)
(* La pieza que le faltaba a la estabilidad rapida sobre el MAPA ACOPLADO.               *)
(*                                                                     *)
(* POR QUE EXISTE. El paper declara, al frente, que la estabilidad rapida tal como se    *)
(* enuncia sobre F no tiene ninguna instancia verificada: los tres      *)
(* regimenes cierran el subsistema de UN jugador con el entorno         *)
(* congelado. Lo unico que habia sobre el mapa acoplado real era        *)
(* `CoupledSmallGain.v`, con dos piezas:                               *)
(*                                                                     *)
(*   - `coupled_strict_contraction`: contraccion ESTRICTA en max-norm   *)
(*   - `coupled_fixed_point_unique`: a lo sumo un punto fijo conjunto   *)
(*                                                                     *)
(* y el paper decia, correctamente, que eran dos piezas de la estabilidad rapida y   *)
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
(* geometricamente estable -- que es el contenido de la estabilidad rapida -- sobre el   *)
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
   Es la conclusion de la estabilidad rapida, y es lo que la contraccion sola no daba. *)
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
(* La consecuencia que no es la estabilidad rapida sino la acotacion casi segura.                           *)
(*                                                                     *)
(* El Hecho 5 pide, ademas de la estabilidad rapida, la ACOTACION casi segura           *)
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

(* Dicho como lo pide la acotacion casi segura: existe una cota uniforme en k. *)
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
(* distancia, y sale la conclusion que la estabilidad rapida pide.                       *)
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

(* la estabilidad rapida SOBRE EL MAPA ACOPLADO: dado el punto fijo conjunto -- unico por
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

(* la acotacion casi segura, mitad rapida, sobre el par acoplado real. *)
Theorem coupled_orbit_bounded
  (xstar : R * R) (Hfix : cstep xstar = xstar) (x0 : R * R) :
  exists B : R, 0 <= B /\ forall k, cdist (sg_orbit (R * R) cstep x0 k) xstar <= B.
Proof.
  apply (orbit_uniformly_bounded (R * R) cstep cdist qc
           qc_nonneg qc_lt_1 cdist_nonneg cstep_contracts xstar Hfix).
Qed.

End CoupledInstance.

(**********************************************************************)
(* 7. LA INSTANCIACION DE VERDAD.                                      *)
(*                                                                     *)
(* La Seccion 6 de arriba especializa el TIPO de estado (R*R) y la      *)
(* DISTANCIA (dinf), pero deja el mapa como `Variable P E` con la       *)
(* contraccion como `Hypothesis`. Un revisor independiente lo marco, y  *)
(* tiene razon: eso no es instanciar contra el par acoplado real, es    *)
(* volver a suponer lo que hay que usar. La tabla de verificacion       *)
(* afirmaba «instanciados contra el par real, sin lo cual serian        *)
(* teoremas abstractos» y era literalmente falso.                       *)
(*                                                                     *)
(* Aca se hace: se toman mapP y mapE de CoupledSmallGain.v -- las       *)
(* actualizaciones CONCRETAS, con lambda', mu', el paso y las conductas *)
(* -- y se les enchufa la contraccion que ese mismo archivo ya probo.   *)
(**********************************************************************)

Section RealCoupledPair.

Variables lam mu eta : R.
Variables pbar ebar : R.
Variable bP bE : R -> R -> R.
Variables Lpp Lpe Lep Lee : R.

Hypothesis Heta : 0 <= eta.
Hypothesis HLpp : 0 <= Lpp.  Hypothesis HLpe : 0 <= Lpe.
Hypothesis HLep : 0 <= Lep.  Hypothesis HLee : 0 <= Lee.
Hypothesis HbP : forall p e p' e',
  Rabs (bP p e - bP p' e') <= Lpp * Rabs (p - p') + Lpe * Rabs (e - e').
Hypothesis HbE : forall p e p' e',
  Rabs (bE p e - bE p' e') <= Lep * Rabs (p - p') + Lee * Rabs (e - e').
Hypothesis Hsg_P : Rabs (1 - lam) + eta * (Lpp + Lpe) < 1.
Hypothesis Hsg_E : Rabs (1 - mu) + eta * (Lep + Lee) < 1.

(* El factor de contraccion que CoupledSmallGain.v produce. *)
Definition qreal : R :=
  Rmax (Rabs (1 - lam) + eta * Lpp + (eta * Lpe))
       (eta * Lep + (Rabs (1 - mu) + eta * Lee)).

(* Los mapas CONCRETOS, no variables. *)
Definition rpairP (p e : R) : R := mapP lam eta pbar bP p e.
Definition rpairE (p e : R) : R := mapE mu eta ebar bE p e.

Definition rstep (x : R * R) : R * R := (rpairP (fst x) (snd x), rpairE (fst x) (snd x)).
Definition rdist (x y : R * R) : R := dinf (fst x) (snd x) (fst y) (snd y).

Lemma rdist_nonneg (x y : R * R) : 0 <= rdist x y.
Proof. unfold rdist. apply dinf_nonneg. Qed.

Lemma rstep_contracts (x y : R * R) : rdist (rstep x) (rstep y) <= qreal * rdist x y.
Proof.
  unfold rdist, rstep, rpairP, rpairE, qreal. simpl.
  apply (coupled_small_gain_contraction lam mu eta pbar ebar bP bE
           Lpp Lpe Lep Lee Heta HLpp HLpe HLep HLee HbP HbE).
Qed.

Lemma qreal_nonneg : 0 <= qreal.
Proof.
  unfold qreal. eapply Rle_trans; [| apply Rmax_l].
  pose proof (Rabs_pos (1 - lam)). nra.
Qed.

Lemma qreal_lt_1 : qreal < 1.
Proof.
  unfold qreal. apply Rmax_lub_lt; nra.
Qed.

(* la estabilidad rapida, pieza de convergencia, sobre el par CONCRETO -- ya sin
   `Hypothesis` sobre el mapa. El punto fijo sigue entrando como dato:
   su EXISTENCIA no se prueba aca (Banach sobre (R*R, dinf) la daria, y
   es trabajo aparte), asi que el enunciado dice "dado un punto fijo",
   que es lo que se probo y no mas. *)
Theorem real_pair_converges_globally
  (xstar : R * R) (Hfix : rstep xstar = xstar) (x0 : R * R) :
  Un_cv (fun k => rdist (sg_orbit (R * R) rstep x0 k) xstar) 0.
Proof.
  apply (globally_asymptotically_stable (R * R) rstep rdist qreal
           qreal_nonneg qreal_lt_1 rdist_nonneg rstep_contracts xstar Hfix).
Qed.

Theorem real_pair_geometric_rate
  (xstar : R * R) (Hfix : rstep xstar = xstar) (x0 : R * R) (k : nat) :
  rdist (sg_orbit (R * R) rstep x0 k) xstar <= qreal ^ k * rdist x0 xstar.
Proof.
  apply (global_geometric_decay (R * R) rstep rdist qreal
           qreal_nonneg rstep_contracts xstar Hfix).
Qed.

End RealCoupledPair.
