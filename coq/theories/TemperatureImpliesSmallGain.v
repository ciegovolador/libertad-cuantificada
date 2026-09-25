(**********************************************************************)
(* TemperatureImpliesSmallGain.v                                       *)
(*                                                                     *)
(* El umbral de temperatura del regimen amortiguado IMPLICA la          *)
(* condicion small-gain, y por lo tanto cierra la estabilidad rapida sobre el mapa       *)
(* ACOPLADO de dos jugadores -- no solo sobre el subsistema de uno.     *)
(*                                                                     *)
(* POR QUE EXISTE. El paper trata estos dos como regimenes separados:   *)
(*                                                                     *)
(*   - Apendice K.3, "cableado amortiguado": cierra la estabilidad rapida de UN jugador  *)
(*     bajo T >= ||Wq|| ||Wk|| ||Wv|| R_E^2.                            *)
(*   - Apendice K.4, cuarto aviso: la condicion small-gain sobre las    *)
(*     sensibilidades cruzadas, que con la iteracion de                 *)
(*     CoupledSmallGainGlobalDecay.v cierra la estabilidad rapida sobre el mapa de DOS.  *)
(*                                                                     *)
(* Nunca se componen. Pero `attention_nonexpansive_paper` prueba que    *)
(* bajo el umbral se cumple ||(1/T) Cov_w(V,C) Wq||_op <= 1, y esa      *)
(* norma ES ||D_p b|| por la identidad de fluctuacion-disipacion del    *)
(* Apendice C. O sea: el umbral acota exactamente las cantidades que    *)
(* la condicion small-gain necesita acotadas.                          *)
(*                                                                     *)
(* La composicion, entonces, es aritmetica y esta abajo: con las cuatro *)
(* sensibilidades acotadas por C/T y las rigideces lam, mu en (0,1], un *)
(* umbral T > 2*eta*C/min(lam,mu) da las DOS desigualdades small-gain.  *)
(* Compuesto con CoupledSmallGainGlobalDecay.v: la estabilidad rapida sobre el mapa      *)
(* acoplado, mas las mitades rapidas de la Lipschitz global de los campos y la acotacion casi segura.                    *)
(*                                                                     *)
(* Lo que esto sube de nivel: K.3 pasa de cerrar la estabilidad rapida para un jugador a *)
(* cerrarla para el juego, sin ninguna hipotesis nueva -- solo pidiendo *)
(* mas temperatura. El precio es explicito y esta en el enunciado: el   *)
(* umbral crece con el paso eta y decrece con la rigidez de identidad.  *)
(*                                                                     *)
(* Verificacion:                                                       *)
(* `./coq/check.sh theories/TemperatureImpliesSmallGain.v`.             *)
(**********************************************************************)

Require Import Reals Lra Lia.
Open Scope R_scope.

Section TemperatureToSmallGain.

(* Rigideces de identidad/norma (los lambda', mu' de Sec 2.2) y el paso. *)
Variable lam mu eta : R.
Hypothesis lam_pos : 0 < lam.
Hypothesis lam_le1 : lam <= 1.
Hypothesis mu_pos : 0 < mu.
Hypothesis mu_le1 : mu <= 1.
Hypothesis eta_pos : 0 < eta.

(* Las cuatro sensibilidades: propias y cruzadas, de cada jugador. *)
Variable Lpp Lpe Lep Lee : R.
Hypothesis Lpp0 : 0 <= Lpp.
Hypothesis Lpe0 : 0 <= Lpe.
Hypothesis Lep0 : 0 <= Lep.
Hypothesis Lee0 : 0 <= Lee.

(* La cota que da el umbral de temperatura, via
   attention_nonexpansive_paper: cada sensibilidad esta acotada por C/T,
   con C = sqrt(bv*bk*bq)*R_E^2 el producto de normas de operador.
   Se escriben MULTIPLICADAS, sin division, que es el estilo que el
   resto del proyecto usa y que evita las condiciones laterales. *)
Variable C T : R.
Hypothesis C0 : 0 <= C.
Hypothesis T_pos : 0 < T.
Hypothesis Hpp : Lpp * T <= C.
Hypothesis Hpe : Lpe * T <= C.
Hypothesis Hep : Lep * T <= C.
Hypothesis Hee : Lee * T <= C.

(* EL UMBRAL, tambien sin division. En la forma legible:
   T > 2*eta*C / min(lam, mu). Notese que dice su precio: crece con el
   paso y decrece con la rigidez mas floja de los dos jugadores. *)
Hypothesis T_threshold : 2 * eta * C < T * Rmin lam mu.

Lemma rmin_pos : 0 < Rmin lam mu.
Proof. unfold Rmin. destruct (Rle_dec lam mu); lra. Qed.

(* El nucleo aritmetico: la suma de dos sensibilidades, escalada por el
   paso, queda por debajo de la rigidez mas floja. *)
Lemma pair_gain_below_min (La Lb : R)
  (Ha : La * T <= C) (Hb : Lb * T <= C) (Ha0 : 0 <= La) (Hb0 : 0 <= Lb) :
  eta * (La + Lb) < Rmin lam mu.
Proof.
  pose proof rmin_pos as Hm.
  (* multiplicado por T: eta*(La+Lb)*T <= 2*eta*C < T*Rmin *)
  assert (Hmul : eta * (La + Lb) * T < Rmin lam mu * T) by nra.
  apply (Rmult_lt_reg_r T); [exact T_pos | exact Hmul].
Qed.

(* ================================================================== *)
(* Las dos desigualdades small-gain, que es lo que                     *)
(* CoupledSmallGainGlobalDecay.v consume.                              *)
(* ================================================================== *)

Theorem temperature_gives_small_gain_P :
  Rabs (1 - lam) + eta * (Lpp + Lpe) < 1.
Proof.
  rewrite Rabs_pos_eq by lra.
  pose proof (pair_gain_below_min Lpp Lpe Hpp Hpe Lpp0 Lpe0) as H.
  pose proof (Rmin_l lam mu). lra.
Qed.

Theorem temperature_gives_small_gain_E :
  Rabs (1 - mu) + eta * (Lep + Lee) < 1.
Proof.
  rewrite Rabs_pos_eq by lra.
  pose proof (pair_gain_below_min Lep Lee Hep Hee Lep0 Lee0) as H.
  pose proof (Rmin_r lam mu). lra.
Qed.

(* La sintesis, en un enunciado: bajo el umbral, AMBAS valen -- que es
   exactamente la hipotesis que la clausura del mapa acoplado pide. *)
Theorem temperature_closes_coupled_small_gain :
  Rabs (1 - lam) + eta * (Lpp + Lpe) < 1
  /\ Rabs (1 - mu) + eta * (Lep + Lee) < 1.
Proof.
  split; [apply temperature_gives_small_gain_P
         | apply temperature_gives_small_gain_E].
Qed.

End TemperatureToSmallGain.

(**********************************************************************)
(* LA CONTRAPARTE NEGATIVA: sin amortiguacion, ninguna temperatura      *)
(* alcanza.                                                            *)
(*                                                                     *)
(* El umbral de arriba es T > 2*eta*C / min(lam, mu), y DIVERGE cuando  *)
(* la rigidez tiende a cero. Cabe preguntarse si eso es un artefacto de *)
(* la cota o un hecho del sistema. Es un hecho, y de la forma mas dura: *)
(* con lam = 0 la desigualdad small-gain no se cumple para NINGUNA      *)
(* temperatura, ningun paso y ningunas normas -- salvo que el           *)
(* acoplamiento sea exactamente nulo.                                  *)
(*                                                                     *)
(* AVISO, tras una retractacion propia: esto NO explica la Observacion  *)
(* 7. Aquel resultado falla por el SIGNO de la realimentacion, no por   *)
(* falta de amortiguacion, y en su rama favorable da estabilidad global *)
(* con lambda' = 0. Las dos condiciones suficientes son DISJUNTAS y     *)
(* ninguna contiene a la otra: el criterio de signo mira direccion, el  *)
(* small-gain mira magnitud.                                           *)
(*                                                                     *)
(* AVISO 2, mas importante: la hipotesis L*T <= C de abajo NO se        *)
(* satisface para el acoplamiento real. Las sensibilidades CRUZADAS     *)
(* tienen un piso c_V = ||W_v|| independiente de T (canal de valor);    *)
(* solo el canal de enrutamiento decae, como K/T^2. Ver                 *)
(* ValueChannelCriterion.v: `temperature_cannot_rescue` prueba que si   *)
(* el criterio de valor falla, NINGUNA temperatura sirve. Este archivo  *)
(* es un condicional correcto cuyo antecedente el propio proyecto       *)
(* refuto para la instancia que importa; se conserva porque la mitad de *)
(* enrutamiento sigue valiendo y porque el reparto es informativo.      *)
(*                                                                     *)
(* Consecuencia de diseño, que es lo que hace que valga la pena         *)
(* enunciarlo: la auto-destilacion NO es una comodidad de arquitectura  *)
(* que se pueda apagar para simplificar el analisis. Es lo unico que    *)
(* pone el termino que hace alcanzable la estabilidad, y apagarla       *)
(* elimina la unica via conocida hacia la estabilidad rapida sobre el mapa acoplado.     *)
(**********************************************************************)

Section NoDampingNoStability.

Variable eta La Lb : R.
Hypothesis eta_pos : 0 < eta.
Hypothesis La0 : 0 <= La.
Hypothesis Lb0 : 0 <= Lb.

(* Sin amortiguacion (lam = 0) la condicion small-gain pide algo
   imposible, salvo acoplamiento exactamente nulo. *)
Theorem no_damping_forces_zero_coupling :
  Rabs (1 - 0) + eta * (La + Lb) < 1 -> False.
Proof.
  intro H.
  rewrite Rminus_0_r, Rabs_R1 in H.
  assert (Hnn : 0 <= eta * (La + Lb))
    by (apply Rmult_le_pos; lra).
  lra.
Qed.

(* Dicho al reves, que es la forma util: la desigualdad small-gain
   EXIGE rigidez estrictamente positiva. La amortiguacion no es una
   comodidad, es una necesidad. *)
Theorem small_gain_forces_positive_damping (lam : R)
  (Hlam0 : 0 <= lam) (Hlam1 : lam <= 1)
  (Hsg : Rabs (1 - lam) + eta * (La + Lb) < 1) :
  0 < lam.
Proof.
  destruct (Rle_lt_or_eq_dec 0 lam Hlam0) as [Hpos | Heq].
  - exact Hpos.
  - exfalso. rewrite <- Heq in Hsg.
    apply (no_damping_forces_zero_coupling Hsg).
Qed.

(* Y mas fino: la rigidez tiene que superar a la ganancia total, sea
   cual sea la temperatura. Es la version cuantitativa de lo anterior,
   y es la que dice por que subir T solo no alcanza: T entra en La, Lb,
   pero lam entra aparte y no se compensa con ella. *)
Theorem small_gain_needs_damping_above_gain (lam : R)
  (Hlam0 : 0 <= lam) (Hlam1 : lam <= 1)
  (Hsg : Rabs (1 - lam) + eta * (La + Lb) < 1) :
  eta * (La + Lb) < lam.
Proof.
  rewrite Rabs_pos_eq in Hsg by lra. lra.
Qed.

End NoDampingNoStability.
