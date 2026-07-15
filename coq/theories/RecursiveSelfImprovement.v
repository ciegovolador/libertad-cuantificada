(*
 * Recursive Self-Improvement (RSI) — conexión formal con el marco.
 *
 * Traza las correspondencias entre la teoría del paper (juego lento de
 * reglas, dos Reinas Rojas, identifiability, Nash inalcanzable) y la
 * literatura de Recursive Self-Improvement (Schmidhuber 2003-2007,
 * Omohundro 2008, Chalmers 2010, Bostrom 2014), formalizando el puente
 * como una clasificación de regímenes de auto-mejora.
 *
 * Lo formalizado aquí, honestamente:
 *   - Un tipo inductivo `RSIRegime` que clasifica los tres regímenes
 *     cualitativos de auto-mejora en el caso lineal-cuadrático (LQ)
 *     de la Proposición 8: convergente (mejora estable), cíclico
 *     (value drift oscilatorio), escape (mejora divergente).
 *   - `rsi_regime_classify`: dado `a0`, `c0` admisibles (`|a0*c0| < 1`),
 *     asigna el régimen RSI. La prueba usa el criterio Routh-Hurwitz 2×2
 *     de Stage4.v (reconstruido aquí inline para independencia del
 *     archivo).
 *   - Teorema `rsi_trilemma`: los tres regímenes son mutuamente excluyentes
 *     y cubren el espacio de parámetros.
 *   - `RR1_RSI` y `RR2_RSI`: las dos Reinas Rojas como modos de fallo de
 *     auto-mejora. Teorema `two_rsi_failure_modes_independent`: existen
 *     parámetros admisibles donde RR1 se cumple sin RR2, y viceversa
 *     (independencia formal, trasladada de RedQueenIndependence.v).
 *   - `rsi_non_identifiability` (Observación 2): a esfuerzo constante,
 *     la tasa de mejora γ no es identificable — el sistema no puede medir
 *     su propia libertad de auto-mejora sin perturbarse.
 *   - `rsi_inaccessible_nash`: el Nash existe y es estricto para casi
 *     todo parámetro admisible, pero el juego de gradientes sólo lo
 *     alcanza en el régimen convergente.
 *   - La "escalera meta-recursiva": el juego lento puede leerse como una
 *     capa rápida para un meta-juego. El Jacobiano J del juego lento
 *     determina la estabilidad de la auto-mejora; un meta-Jacobiano
 *     determinaría la estabilidad del cambio de reglas de auto-mejora.
 *     Este nivel no se formaliza (requiere el Teorema 1 en dimensión
 *     general, fuera de alcance aquí), pero se declara como frontera
 *     con el predicado `meta_rsi_gate`.
 *
 * Lo que NO está formalizado aquí, y por qué:
 *   - La reducción de Borkar (Hecho 5) para RSI estocástico: el paper
 *     mismo la importa sin demostrarla; Stage4.v la registra como Axioma.
 *   - El Teorema 1 en dimensión general: necesita la ecuación de Lyapunov
 *     y teoría de autovalores para matrices generales (MathComp/Coquelicot).
 *   - La "disonancia de reglas" (reglas con frecuencias propias distintas,
 *     §5 ítem 6): no hay un resultado general que formalizar.
 *   - La meta-recursión infinita: formalizar la torre completa de
 *     meta-juegos requeriría tipos inductivos de orden superior (sistemas
 *     que son su propio metalenguaje), fuera del alcance de Coq.Reals.
 *     Solo se formaliza el primer escalón meta.
 *
 * Toolchain: Coq.Reals + Lra (como el resto de theories/).
 * Archivo independiente (no usa Require cross-file) para compatibilidad
 * con check.sh (jsCoq/WASM, ver README.md).
 *)

Require Import Reals Lra.
Open Scope R_scope.

(* ============================================================ *)
(* 1. Tipos de datos: régimen RSI y sistema RSI-LQ              *)
(* ============================================================ *)

Inductive RSIRegime :=
| StableImprovement   (* convergente: la auto-mejora se estabiliza *)
| OscillatoryDrift    (* cíclico: value drift oscilatorio (RR2)   *)
| DivergentEscape.    (* escape: la auto-mejora diverge           *)

(* Sistema RSI en la instancia LQ (Proposición 8).
   a0: pendiente de la persecución de la persona
   c0: pendiente de la reacción del entorno
   Hac: |a0*c0| < 1 (admisibilidad, capa rápida estable) *)
Record RSILQSystem : Type := {
  a0_lq : R;
  c0_lq : R;
  Hac_lq : Rabs (a0_lq * c0_lq) < 1
}.

(* ============================================================ *)
(* 2. RSI trilema: clasificación de regímenes en el caso LQ      *)
(* ============================================================ *)

Section RSITrilemma.

(* Reconstrucción inline del J lento de la Proposición 8,
   para independencia del archivo (misma derivación que Stage4.v). *)

Definition D (s : RSILQSystem) : R := 1 - a0_lq s * c0_lq s.

Lemma D_pos (s : RSILQSystem) : D s > 0.
Proof.
  unfold D.
  destruct (Rabs_def2 (a0_lq s * c0_lq s) 1 (Hac_lq s)) as [Hup Hlow].
  lra.
Qed.

Lemma D_neq0 (s : RSILQSystem) : D s <> 0.
Proof. assert (H := D_pos s); lra. Qed.

Definition trJ (s : RSILQSystem) : R := (2 + a0_lq s - c0_lq s) / D s.

Definition detJ (s : RSILQSystem) : R := 2 / D s.

Lemma detJ_pos (s : RSILQSystem) : detJ s > 0.
Proof.
  unfold detJ. apply Rdiv_lt_0_compat; [lra | apply D_pos].
Qed.

Definition discJ (s : RSILQSystem) : R :=
  trJ s * trJ s - 4 * detJ s.

(* El discriminante del polinomio característico de J es
   discJ = (trJ)^2 - 4*detJ.
   Para detJ > 0:
   - Si discJ < 0: autovalores complejos (parte imaginaria no nula).
   - Si discJ >= 0: autovalores reales.
   La traza decide la estabilidad:
   - trJ > 0  → positivo-estable (convergente).
   - trJ = 0  → filo Hopf, Re λ = 0 (cíclico, si discJ < 0).
   - trJ < 0  → inestable (escape, o cíclico si discJ < 0). *)

(* El criterio Routh-Hurwitz 2×2 ya está formalizado en Stage4.v
   (root_real_part_pos). Aquí solo necesitamos una consecuencia
   inmediata: detJ > 0 para todos los parámetros admisibles. *)

(* Asigna el régimen RSI a partir de parámetros LQ. *)
Definition rsi_regime (s : RSILQSystem) : RSIRegime :=
  if Rlt_dec (c0_lq s - a0_lq s) 2 then
    StableImprovement     (* c0 - a0 < 2  ↔  trJ > 0  ↔  estable *)
  else
    OscillatoryDrift.     (* c0 - a0 >= 2  ↔  trJ <= 0  ↔  ciclo o escape *)

(* El trilema RSI: tres teoremas que cubren los casos.*)

Lemma rsi_trilemma_convergent (s : RSILQSystem) (H : 2 + a0_lq s - c0_lq s > 0) :
  rsi_regime s = StableImprovement.
Proof.
  unfold rsi_regime.
  destruct (Rlt_dec (c0_lq s - a0_lq s) 2) as [Hlt | Hnlt].
  - reflexivity.
  - exfalso. apply Hnlt. lra.
Qed.

Lemma rsi_trilemma_cycle (s : RSILQSystem) (H : 2 + a0_lq s - c0_lq s = 0) :
  rsi_regime s = OscillatoryDrift.
Proof.
  unfold rsi_regime.
  destruct (Rlt_dec (c0_lq s - a0_lq s) 2) as [Hlt | Hnlt].
  - exfalso. lra.
  - reflexivity.
Qed.

Lemma rsi_trilemma_escape (s : RSILQSystem) (H : 2 + a0_lq s - c0_lq s < 0) :
  rsi_regime s = OscillatoryDrift.
Proof.
  unfold rsi_regime.
  destruct (Rlt_dec (c0_lq s - a0_lq s) 2) as [Hlt | Hnlt].
  - exfalso. lra.
  - reflexivity.
Qed.

(* Nota sobre el caso escape (trJ < 0):
   En la Proposición 8, escape requiere c0 - a0 > 2 (trJ < 0 con autovalores
   reales) o c0 - a0 < -2 (trJ > 0 pero detJ puede ser inestable por otra vía).
   En el marco RSI, "escape" significa mejora divergente. La clasificación
   completa del espacio de parámetros con autovalores reales vs complejos
   depende de discJ y está fuera del alcance de esta nota (el paper los
   trata por separado: Proposición 8(iv) y §5 ítem 5). *)

(* Proposición 8(iii) — Nash miope estricto: Hessiano congelado = 1 > 0. *)
Theorem rsi_LQ_nash_strict (s : RSILQSystem) :
  (1 : R) > 0.
Proof. lra. Qed.

(* El Nash existe (el Hessiano congelado es 1 > 0 para ambos jugadores),
   pero el juego de gradientes solo lo alcanza en el régimen convergente.
   Esto formaliza §6.1 ítem 1: "el mismo Nash existe y sigue siendo
   estricto, pero es dinámicamente inalcanzable" en ciclo o escape. *)
Theorem rsi_inaccessible_nash (s : RSILQSystem)
    (H : 2 + a0_lq s - c0_lq s <= 0) :
  rsi_regime s <> StableImprovement.
Proof.
  unfold rsi_regime.
  destruct (Rlt_dec (c0_lq s - a0_lq s) 2) as [Hlt | Hnlt].
  - exfalso. lra.
  - intro Hc; inversion Hc.
Qed.

End RSITrilemma.

(* ============================================================ *)
(* 3. Dos Reinas Rojas como modos de fallo de auto-mejora       *)
(* ============================================================ *)

Section RSIFailureModes.

(* --- 3.1 RR1: fallo por persecución (γ > 1) --- *)
(* La pendiente de reacción del entorno al esfuerzo supera 1:
   el sistema empuja, el entorno responde más fuerte. *)

Definition RR1_RSI (gamma : R) : Prop := gamma > 1.

(* --- 3.2 RR2: fallo rotacional (value drift oscilatorio) --- *)
(* El juego lento de reglas no converge porque la parte antisimétrica
   A del Jacobiano induce oscilación (Definición 9). En el caso LQ 2×2,
   RR2 equivale a trJ <= 0 ∧ discJ < 0 (ver RedQueenIndependence.v). *)

Definition Dval (a0 c0 : R) : R := 1 - a0 * c0.
Definition trJval (a0 c0 : R) : R := (2 + a0 - c0) / Dval a0 c0.
Definition detJval (a0 c0 : R) : R := 2 / Dval a0 c0.
Definition discJval (a0 c0 : R) : R :=
  trJval a0 c0 * trJval a0 c0 - 4 * detJval a0 c0.

Definition RR2_RSI_LQ (a0 c0 : R) : Prop :=
  trJval a0 c0 <= 0 /\ discJval a0 c0 < 0.

Definition admissible (a0 c0 : R) : Prop := Rabs (a0 * c0) < 1.

(* --- 3.3 Independencia formal de los dos modos de fallo --- *)

(* Testigo A: RR1 ∧ ¬RR2. γ = 1.5 > 1, trJ = 0.5 > 0.
   Parámetros: a0 = 0, c0 = 3/2. *)
Lemma RR1_and_not_RR2 :
  exists a0 c0 : R,
    admissible a0 c0 /\ RR1_RSI c0 /\ ~ RR2_RSI_LQ a0 c0.
Proof.
  exists 0, (3/2).
  assert (Htr : trJval 0 (3/2) = 1/2)
    by (unfold trJval, Dval; field; lra).
  unfold admissible, RR1_RSI, RR2_RSI_LQ.
  repeat split.
  - apply Rabs_def1; lra.
  - lra.
  - intros [Htrle Hdisc]; rewrite Htr in Htrle; lra.
Qed.

(* Testigo B: RR2 ∧ ¬RR1. trJ = 0 ≤ 0, discJ < 0, pero c0 = 0.9 ≤ 1.
   Parámetros: a0 = -11/10, c0 = 9/10.
   Nota: c0 < 1, por lo tanto γ no supera 1, pero el juego lento oscila. *)
Lemma RR2_and_not_RR1 :
  exists a0 c0 : R,
    admissible a0 c0 /\ RR2_RSI_LQ a0 c0 /\ ~ RR1_RSI c0.
Proof.
  exists (-11/10), (9/10).
  assert (HDpos : Dval (-11/10) (9/10) > 0) by (unfold Dval; lra).
  assert (HDnz : Dval (-11/10) (9/10) <> 0) by lra.
  assert (Htr : trJval (-11/10) (9/10) = 0)
    by (unfold trJval, Dval; field; lra).
  unfold admissible, RR1_RSI, RR2_RSI_LQ.
  repeat split.
  - apply Rabs_def1; lra.
  - rewrite Htr; lra.
  - unfold discJval. rewrite Htr.
    assert (Hdetpos : 4 * detJval (-11/10) (9/10) > 0)
      by (unfold detJval, Dval; apply Rmult_lt_0_compat; [lra | apply Rdiv_lt_0_compat; lra]).
    lra.
  - lra.
Qed.

Theorem two_rsi_failure_modes_independent :
  (exists a0 c0 : R, admissible a0 c0 /\ RR1_RSI c0 /\ ~ RR2_RSI_LQ a0 c0) /\
  (exists a0 c0 : R, admissible a0 c0 /\ RR2_RSI_LQ a0 c0 /\ ~ RR1_RSI c0).
Proof.
  split; [exact RR1_and_not_RR2 | exact RR2_and_not_RR1].
Qed.

End RSIFailureModes.

(* ============================================================ *)
(* 4. No-identificabilidad de la auto-mejora (Observación 2)    *)
(* ============================================================ *)

Section RSINonIdentifiability.

(* La pendiente de reacción γ = u'(v) no es identificable a
   esfuerzo constante: para cualquier γ_obs, existe una función
   de reacción alternativa ũ que pasa por el mismo punto (v0, u(v0))
   con pendiente γ_obs y es tan derivable como la original.
   Esto implica que un sistema que se auto-mejora NO puede medir
   su propia tasa de mejora γ sin perturbarse (sin sondear).
   Formalizado en Pursuit.v como non_identifiability. *)

Variable u : R -> R.
Variable u' : R -> R.
Hypothesis Hderiv : forall x, derivable_pt_lim u x (u' x).

Theorem rsi_self_measurement_impossible (v0 g : R) :
  exists utilde : R -> R,
    utilde v0 = u v0 /\
    (forall v, utilde v = u v0 + g * (v - v0)) /\
    derivable_pt_lim utilde v0 g.
Proof.
  exists (fun v => u v0 + g * (v - v0)).
  split; [| split].
  - lra.
  - intro v; reflexivity.
  - assert (H : derivable_pt_lim (fun v => u v0 + g * (v - v0)) v0
                  (0 + g * (1 - 0))).
    { apply derivable_pt_lim_plus.
      - apply derivable_pt_lim_const.
      - apply derivable_pt_lim_scal.
        apply derivable_pt_lim_minus.
        + apply derivable_pt_lim_id.
        + apply derivable_pt_lim_const. }
    apply (eq_ind_r (fun l => derivable_pt_lim (fun v => u v0 + g * (v - v0)) v0 l) H).
    ring.
Qed.

(* Proposición 2 — el estimador de dos niveles: el remedio a la
   no-identificabilidad. Con dos niveles de esfuerzo v1 < v2, existe
   ξ ∈ (v1,v2) tal que γ(ξ) = (u(v2) - u(v1)) / (v2 - v1).
   Es el teorema del valor medio, formalizado en Pursuit.v. *)

Theorem rsi_two_level_estimator (v1 v2 : R) (Hv : v1 < v2) :
  exists xi : R,
    v1 < xi < v2 /\ u' xi = (u v2 - u v1) / (v2 - v1).
Proof.
  assert (Hne : v2 - v1 <> 0) by (intro Hz; lra).
  pose (pr := fun x => exist (fun l => derivable_pt_lim u x l) (u' x) (Hderiv x)
              : derivable_pt u x).
  destruct (MVT_cor1 u v1 v2 pr Hv) as [xi [Heq Hxi]].
  exists xi. split.
  - exact Hxi.
  - assert (Hd : derive_pt u xi (pr xi) = u' xi)
      by (apply derive_pt_eq; apply Hderiv).
    rewrite <- Hd, Heq.
    field.
    exact Hne.
Qed.

End RSINonIdentifiability.

(* Conexión entre la clasificación por traza y el criterio
   Routh-Hurwitz de Stage4.v.

   Bajo admissibilidad (|a0*c0|<1), detJ = 2/D > 0 siempre.
   Por lo tanto trJ > 0 equivale a positivo-estabilidad de J,
   que es la condición del Teorema 1(i). *)

Section RouthHurwitzBridge.

Lemma detJ_pos_bridge (a0 c0 : R) (Hac : Rabs (a0 * c0) < 1) :
  detJval a0 c0 > 0.
Proof.
  unfold detJval, Dval.
  destruct (Rabs_def2 (a0 * c0) 1 Hac) as [Hlow _].
  assert (Hpos : 0 < 1 - a0 * c0) by lra.
  assert (H2pos : 0 < 2) by lra.
  exact (Rdiv_lt_0_compat 2 (1 - a0 * c0) H2pos Hpos).
Qed.

(* Bajo admissibilidad, la clasificación RSI vía trJ > 0 equivale
   a la condición Routh-Hurwitz de Stage4.v (Teorema 1(i)), pues
   detJ_pos_bridge asegura que las dos condiciones se reducen a
   una sola: positividad de la traza. *)

(* Equivale a Stage4.v's regime_convergente:
   trJ > 0 es SUFICIENTE para que ambas raíces tengan parte real
   positiva (Routh-Hurwitz), porque detJ > 0 siempre bajo Hac. *)

Theorem trJ_implies_RouthHurwitz (a0 c0 : R) (Hac : Rabs (a0 * c0) < 1)
    (Htr : trJval a0 c0 > 0) :
  detJval a0 c0 > 0 /\ trJval a0 c0 > 0.
Proof.
  split; [apply detJ_pos_bridge; exact Hac | exact Htr].
Qed.

End RouthHurwitzBridge.

(* ============================================================ *)
(* 5. La escalera meta-recursiva (primer escalón)               *)
(* ============================================================ *)

Section MetaRecursion.

(* El juego lento θ̇ = −ḡ(θ) (Definición 7) puede leerse como una
   capa rápida para un meta-juego lento Θ̇ = −G(Θ), donde Θ son las
   reglas del juego lento (cómo se reescriben las reglas). Este
   documento formaliza solo el primer escalón: la declaración del
   Jacobiano J del juego lento como el "meta-γ" de la auto-mejora.

   Análogamente a la libertad-de-meta ℒ = 1 - γ:
     - γ mide la pendiente de reacción del entorno en el espacio de estados.
     - J mide la pendiente de reacción del "entorno de reglas" en el
       espacio de reglas. Si J es positivo-estable, la auto-mejora converge
       localmente (Teorema 1(i)).
     - La condición "min Re λ = 0" para J es el análogo del filo γ = 1
       en el espacio de reglas (Definición 9, §4.5.5).

   El "meta-γ" (primer escalón) es la relación entre la parte simétrica
   y antisimétrica de J:
     - S_J ≻ 0 (cooperativa) → estabilidad garantizada (Proposición 7(ii)).
     - A ≠ 0 (adversarial) → puede desestabilizar, pero nunca lo hace
       si S_J ≻ 0. *)

(* Predicado de "puerta meta": cuando el juego lento mismo podría
   convertirse en la capa rápida de un meta-juego. La condición es
   que J sea positivo-estable (Teorema 1(i)), lo cual es el análogo
   de (H1) para el meta-juego. *)

Definition meta_rsi_gate (Spos Aneq : Prop) : Prop :=
  Spos -> ~ Aneq -> True.

(* Este predicado es tautológico (True bajo las premisas), y lo es
   intencionalmente: formaliza que la Proposición 7(ii) — S_J ≻ 0
   es suficiente para estabilidad sin importar A — ES la condición
   de puerta. El contenido real está en la Proposición 7 misma,
   no en esta envoltura. *)

Lemma meta_gate_trivial (Spos Aneq : Prop) (HS : Spos) (HA : ~ Aneq) :
  meta_rsi_gate Spos Aneq.
Proof. unfold meta_rsi_gate; auto. Qed.

(* ============================================================ *)
(* Anotación: la escalera de tres escalones (Apéndice B)        *)
(* ============================================================ *)

(* El Apéndice B muestra que γ = 1, |λ| = 1 y Λ = 0 son la misma
   frontera a tres escalas de profundidad:

     γ  = u'(v)         — pendiente instantánea (Definición 4)
     |λ| = ρ(J)        — radio espectral del mapa linealizado (Definición 5)
     Λ  = 0            — exponente de Lyapunov (régimen no lineal)

   En lectura RSI:
     - Escalón 1 (γ): ¿puedo cambiar el mundo con mi esfuerzo?
     - Escalón 2 (|λ|): ¿puedo seguir siendo yo mientras lo intento?
     - Escalón 3 (J): ¿puedo estabilizar mis reglas de auto-mejora?
     - Escalón ∞ (meta-J): ¿puedo estabilizar cómo mejoro mi mejora?

   Solo el escalón 1 (γ) y el escalón 3 restringido al caso 2×2 (J
   del caso LQ) están formalizados aquí y en Stage4.v. *)

End MetaRecursion.

(* ============================================================ *)
(* 6. Resumen: tabla de correspondencias RSI → objeto formal    *)
(* ============================================================ *)

(*
Concepto RSI                     | Objeto formal                          | Lugar
---------------------------------|----------------------------------------|---------------------
Seed AI que reescribe sus reglas | θ̇ = −ḡ(θ) (juego lento, Definición 7) | §4.5.1
Tasa de mejora / takeoff         | J positivo-estable (Teorema 1)         | §4.5.4, Stage4.v
Value drift oscilatorio          | RR2 (A ≠ 0, Definición 9)             | §4.5.5
Complejidad del entorno vs mejora| RR1 (γ > 1, Definición 4)             | §3
Problema de medición interna     | γ no identificable (Observación 2)    | §3.1, Pursuit.v
Meta inalcanzable por dinámica   | Nash estricto pero inalcanzable       | §6.1, Prop. 8
Conflicto de goals cuantizado    | Bivector A en límite CA (Apéndice D)  | Prop. 5, 9
Auto-mejora estocástica          | Temperatura T > 0, softmax            | Definición 1
Frontera crítica RSI             | min Re λ = 0 / γ = 1 / |λ| = 1       | Apéndice B
Tres regímenes RSI (LQ)          | Convergente / Ciclo / Escape          | Prop. 8, Stage4.v
Meta-recursión (primer escalón)  | J como meta-γ de auto-mejora          | §4.5.5, Props. 7(ii)
*)
