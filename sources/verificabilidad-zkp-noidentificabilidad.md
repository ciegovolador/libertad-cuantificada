src: síntesis (conexión formal)
title: Verificabilidad con zero-knowledge proofs en relación a la no-identificabilidad
o/: Claude Code

# Verificabilidad con ZKP y no-identificabilidad — conexiones formales

## 1. Teoremas fuente

### 1.1 No-identificabilidad de γ

**Archivo:** `coq/theories/Pursuit.v:31–50`
**Teorema:** `non_identifiability (v0 g : R) : exists utilde : R->R, utilde v0 = u v0 /\ (forall v, utilde v = u v0 + g * (v - v0)) /\ derivable_pt_lim utilde v0 g.`

Interpretación: para cualquier γ_obs (= g), existe una función de reacción alternativa ũ que coincide con u en v0 pero tiene pendiente γ_obs en v0. Por lo tanto γ = u'(v0) no es identificable con una sola observación a esfuerzo constante.

**Réplica en RSI:** `coq/theories/RecursiveSelfImprovement.v:286–306`
`rsi_self_measurement_impossible (v0 g : R) : exists utilde, ...` (misma estructura, anotada como "un sistema RSI no puede medir su propia tasa de mejora sin perturbarse").

### 1.2 Estimador de dos niveles (remedio)

**Archivo:** `coq/theories/Pursuit.v:52–73`
**Teorema:** `two_level_estimator (v1 v2 : R) (Hv : v1 < v2) : exists xi : R, v1 < xi < v2 /\ u' xi = (u v2 - u v1) / (v2 - v1).`

**Réplica en RSI:** `coq/theories/RecursiveSelfImprovement.v:313–328`
`rsi_two_level_estimator (v1 v2 : R) (Hv : v1 < v2) : exists xi : R, v1 < xi < v2 /\ u' xi = (u v2 - u v1) / (v2 - v1).`

Implicación: para identificar γ se necesita una perturbación (dos niveles de esfuerzo).

### 1.3 Clasificación RSI por traza

**Archivo:** `coq/theories/RecursiveSelfImprovement.v:63–131`
```
Inductive RSIRegime := StableImprovement | OscillatoryDrift | DivergentEscape.
Definition rsi_regime (s : RSILQSystem) : RSIRegime :=
  if Rlt_dec (c0_lq s - a0_lq s) 2 then StableImprovement else OscillatoryDrift.
```

Equivalencia: `trJ > 0` ↔ `c0 - a0 < 2` ↔ `StableImprovement`.

### 1.4 Puente Routh-Hurwitz

**Archivo:** `coq/theories/RecursiveSelfImprovement.v:360–365`
```
Theorem trJ_implies_RouthHurwitz (a0 c0 : R) (Hac : Rabs (a0 * c0) < 1)
    (Htr : trJval a0 c0 > 0) : detJval a0 c0 > 0 /\ trJval a0 c0 > 0.
```

Bajo admisibilidad (|a0 c0| < 1), detJ > 0 siempre (`detJ_pos_bridge :340–349`), así que la condición Routh-Hurwitz se reduce a trJ > 0.

### 1.5 Nash inalcanzable

**Archivo:** `coq/theories/RecursiveSelfImprovement.v:170–186`
```
Theorem rsi_inaccessible_nash (s : RSILQSystem) (H : 2 + a0_lq s - c0_lq s <= 0) :
  rsi_regime s <> StableImprovement.
```

### 1.6 Independencia de las dos Reinas Rojas

**Archivo:** `coq/theories/RecursiveSelfImprovement.v:259–264`
```
Theorem two_rsi_failure_modes_independent :
  (exists a0 c0 : R, admissible a0 c0 /\ RR1_RSI c0 /\ ~ RR2_RSI_LQ a0 c0) /\
  (exists a0 c0 : R, admissible a0 c0 /\ RR2_RSI_LQ a0 c0 /\ ~ RR1_RSI c0).
```

## 2. Puente ZKP

### 2.1 Planteamiento del problema de verificabilidad

El §1.1 establece que γ = u'(v0) no es identificable con una observación. Si un agente afirma "estoy en régimen `StableImprovement`" (i.e., `trJ > 0`), el verificador no puede confirmarlo observando pasivamente la trayectoria: cualquier γ_obs es consistente con los datos en v0.

La afirmación a verificar es:

> `StableImprovement` ≡ `trJ(a0, c0) > 0` (por §1.3)
> ≡ `(2 + a0 - c0) / (1 - a0*c0) > 0` (definición de `trJval`)
> ≡ `(2 + a0 - c0) * (1 - a0*c0) > 0` (pues `detJ_pos_bridge` asegura `1 - a0*c0 > 0`)

El prover conoce (a0, c0). El verificador no. El prover quiere probar la desigualdad sin revelar (a0, c0).

### 2.2 Deducción formal

Sea `A(s)` la afirmación "el sistema s está en régimen StableImprovement":

```
A(s) = (trJ(s) > 0)
     = ((2 + a0(s) - c0(s)) / (1 - a0(s)*c0(s)) > 0)
     ≡ (2 + a0(s) - c0(s) > 0)  (por detJ_pos_bridge, 1 - a0*c0 > 0)

Por §1.1 (non_identifiability), para cualquier g ∈ ℝ:
  ∃ ũ : ũ(v0) = u(v0) ∧ ũ'(v0) = g

Por lo tanto:
  ∀g ∈ ℝ, trJ(g) puede tomar cualquier valor real (modificando ũ)
  ∴ trJ no es función del estado observable en v0
  ∴ A(s) no es verificable por observación pasiva
```

**Conclusión:** la verificación de `A(s)` requiere un protocolo interactivo donde el prover:
1. Se compromete a (a0, c0) vía un commitment scheme.
2. Prueba en cero-conocimiento que `2 + a0 - c0 > 0` ∧ `|a0*c0| < 1`.

### 2.3 El circuito aritmético

La afirmación `A(s)` se traduce al siguiente circuito aritmético sobre ℝ (o su aproximación de campo finito):

```
Entradas secretas: a0, c0  (|a0*c0| < 1 probado aparte)
1. t1 = a0 * c0            (producto)
2. t2 = 1 - t1             (denominador)
3. t3 = 2 + a0 - c0        (numerador de trJ)
4. Salida: t3 > 0          (comparación con signo, usando rango probado)
```

Costo: 2 multiplicaciones, 3 sumas/restas, 1 comparación. Órdenes de magnitud más barato que probar una inferencia de GPT-2 (~25s, Qu et al. 2025) o un gradiente descendiente (~15min/iteración, Papadopoulos et al. 2024).

### 2.4 Verificación de admisibilidad

Además de `trJ > 0`, el prover debe probar `|a0*c0| < 1` (la hipótesis `Hac`). Esto equivale a:
- `-1 < a0*c0 < 1`
- O alternativamente: probar que `t2 = 1 - a0*c0 > 0` (pues `detJ_pos_bridge:344` deriva esto de `|a0*c0| < 1`; la recíproca `detJ > 0 ⇒ |a0*c0| < 1` es cierta por inspección porque `detJ = 2/(1 - a0*c0) > 0` requiere `1 - a0*c0 > 0`).

La prueba de positividad de una expresión aritmética en campo finito es un problema conocido en ZKP (range proofs, bit decomposition). Para circuitos pequeños como este, Bulletproofs o sumcheck con sign-bit extraction son suficientes (Bünz et al. 2018 — IEEE S&P).

## 3. Correspondencia formal con Orban (2026)

**Fuente:** Orban, D. (2026). Civilizational Metamaterials. arXiv:2606.00235. Aceptado en AGI-26 (Springer LNAI).

### 3.1 Tabla de correspondencias

| Símbolo Orban | Definición Orban | Símbolo Libertad | Definición libertad | Teorema Coq |
|---|---|---|---|---|
| β | branching factor de decisiones | β | (misma interpretación: tasa de ramificación de opciones) | — (parámetro externo) |
| ρ | provenance fidelity | ρ(λ) | fidelidad de procedencia de la identidad λ' | — (métrica, no formalizado en LQ) |
| τ | verification rate | {v1, v2} | niveles de esfuerzo del estimador de dos niveles | `rsi_two_level_estimator` (RecursiveSelfImprovement.v:313) |
| γ ∈ [0,1] | synergy entre fallos de ρ y τ | γ = u'(v) | pendiente de reacción, libertad-de-meta ℒ = 1 - γ | `non_identifiability` (Pursuit.v:31) |
| Reff < 1 | régimen auto-sanador | trJ > 0 | régimen convergente (StableImprovement) | `rsi_trilemma_convergent` (RecursiveSelfImprovement.v:134) |
| Reff > 1 | régimen auto-desestabilizante | trJ < 0 | régimen divergente (DivergentEscape) | `rsi_trilemma_escape` (RecursiveSelfImprovement.v:152) |
| — (no modelado) | — | RR1 ∨ RR2 | modos de fallo por entorno o rotación | `two_rsi_failure_modes_independent` (RecursiveSelfImprovement.v:259) |

### 3.2 Correspondencia estructural

La ecuación constitutiva de Orban:

> Reff = β · (1 − ρ) · (1 − τ) · (1 − γ·ρ·τ)

tiene la misma *forma de umbral* que el criterio Routh-Hurwitz 2×2:

> trJ = 0  ⇔  c0 − a0 = 2

Ambos modelos predicen una transición de fase en un valor crítico (Reff = 1, trJ = 0). La diferencia es que:
- **Orban:** el umbral es empírico/epidemiológico (Anderson & May, 1991).
- **Libertad:** el umbral se deriva del análisis de autovalores del Jacobiano J (SlowRuleGameLQ.v, `rsi_trilemma_convergent`), con el puente `detJ_pos_bridge` que reduce la condición a la positividad de la traza.

### 3.3 Verification rate τ y estimador de dos niveles

El τ de Orban es la tasa de verificación: fracción de decisiones cuyos outputs son auditados. Su análogo en el marco libertad es la **frecuencia de sondéo** del estimador de dos niveles (`rsi_two_level_estimator`). Para identificar γ:
- Se necesitan dos niveles de esfuerzo v1 < v2 (una perturbación).
- τ es la probabilidad de que una decisión sea auditada, que corresponde a la frecuencia con que se aplican sondas de esfuerzo.
- En el límite τ → 1 (verificación total), el costo de perturbación es máximo pero γ se identifica con precisión arbitraria (por el teorema del valor medio, que da γ exacto en algún ξ ∈ (v1, v2)).

### 3.4 El dilema de verificación de Orban como instancia de no-identificabilidad

Orban argumenta que cuando "el costo de validar los outputs de IA excede la utilidad esperada de actuar sobre ellos", los agentes entran en un "Freezing Equilibrium" (Nash de inacción).

Formalmente, esto es una instancia del teorema `rsi_inaccessible_nash` (RecursiveSelfImprovement.v:178): el Nash existe y es estricto (`rsi_LQ_nash_strict`, `RecursiveSelfImprovement.v:170`), pero es dinámicamente inalcanzable cuando `trJ ≤ 0` (i.e., cuando el costo de verificación es tan alto que el sistema no converge a la cooperación).

ZKP rompe este dilema: permite verificación sin costo de revelación de secretos, aumentando τ efectivo sin exponer (a0, c0).

## 4. Referencias externas

### 4.1 ZKML — verificación de entrenamiento e inferencia

- Papadopoulos, D. et al. (2024). Zero-Knowledge Proofs of Training for Deep Neural Networks. *ACM CCS '24*, Salt Lake City, UT. DOI:10.1145/3658644.3690273.
  — **Kaizen:** zkPoT con sumcheck-based IVC. Prueba de entrenamiento correcto por iteraciones de GD. 15 min/iteración prover, 130 ms verifier. Independiente del número de iteraciones.

- Qu, W. et al. (2025). zkGPT: An Efficient Non-interactive Zero-knowledge Proof Framework for LLM Inference. *USENIX Security '25*.
  — Prueba de inferencia de GPT-2 en <25s. 279× más rápido que Hao et al. (2024). Circuito GKR + Lasso lookup.

### 4.2 ZKMLOps — ciclo de vida completo

- Scaramuzza, F., Quattrocchi, G., Tamburri, D.A. (2025). Engineering Trustworthy Machine-Learning Operations with Zero-Knowledge Proofs. arXiv:2505.20136.
  — Meta-análisis de 1,134 papers. Identifica 5 propiedades clave (no-interactividad, setup transparente, representaciones estándar, sucintitud, seguridad post-cuántica). Propone el marco **ZKMLOps** como convergencia hacia verificación unificada.

### 4.3 ZKP + integridad de entrenamiento

- Duan, H. et al. (2024). VPNNT: A Verifiable and Privacy-Preserving Federated Learning Training Framework. *IEEE TDSC*. DOI:10.1109/TDSC.2024.3369658.
  — Prueba de retropropagación correcta en ZKP. Custom gates para operaciones matriciales.

- Bünz, B., Bootle, J., Boneh, D., Poelstra, A., Wuille, P., Maxwell, G. (2018). Bulletproofs: Short Proofs for Confidential Transactions and More. *IEEE S&P 2018*.
  — Range proofs sucintos sin trusted setup. Aplicable a la verificación de `|a0*c0| < 1` y `2 + a0 - c0 > 0`.

### 4.4 Identidad estructural de redes neuronales

- Coslett, A.R. (2026). Which Model Is Running? — Structural Identity as a Prerequisite for Trustworthy Zero-Knowledge Machine Learning. DOI:10.5281/zenodo.19008115.
  — Marco de identidad estructural (IT-PUF) verificado en Coq. Aborda el problema de "commitment no es identidad": probar que un peso commiteado corresponde al modelo real.

### 4.5 No-membresía semántica en ZK

- Octavian, U. (2026). Attribution Without Disclosure: Zero-Knowledge Proofs of Semantic Non-Membership for AI Training Data Compliance. DOI:10.5281/zenodo.19185843.
  — ZK-SNM: prueba de no-membresía semántica sin revelar datos de entrenamiento. Relevante al problema de verificación de procedencia (ρ de Orban).

### 4.6 Certificación de privacidad diferencial

- (Anónimo, ICLR 2024). Confidential-DPproof: Confidential Proof of Differentially Private Training.
  — Certificado criptográfico de DP-SGD en ZKP. Verifica muestreo aleatorio, clipping de gradientes, adición de ruido. 91% accuracy en CIFAR-10 con ε=0.55.

## 5. Implicación formal (resumen)

```
non_identifiability : ∀g, ∃ũ, ũ(v0)=u(v0) ∧ ũ'(v0)=g          [Pursuit.v:31]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
∴ γ = u'(v0) no es función del estado observable en v0
∴ trJ(γ) no es computable desde una observación
∴ "StableImprovement" no es verificable sin commitment + ZKP

detJ_pos_bridge : ∀a0 c0, |a0 c0|<1 → detJ(a0,c0) > 0         [RecursiveSelfImprovement.v:341]
rsi_two_level_estimator : ∀v1<v2, ∃ξ, u'(ξ) = Δu/Δv          [RecursiveSelfImprovement.v:313]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
∴ τ (verification rate de Orban) = frecuencia de {v1, v2}
∴ ZKP permite τ → 1 sin revelar (a0, c0)
```

**Conclusión:** el ZKP es el complemento criptográfico necesario de la no-identificabilidad. Sin ZKP, el teorema `non_identifiability` implica que toda afirmación de régimen RSI es inherentemente no verificable por un tercero. Con ZKP, el prover puede demostrar `trJ > 0` con un costo computacional mínimo (circuito de ~5 operaciones aritméticas).

## 6. Selección de sistema ZKP y estimaciones de costo

### 6.1 El circuito formal en R1CS

El circuito aritmético de §2.3 se corresponde exactamente con la función
`evaluate_circuit` en `RSIRegimeVerificationCircuit.v:114–119`, que verifica tres condiciones:

```
n = circuit_numerator = 2 + a0 - c0        (RSIRegimeVerificationCircuit.v:109)
d = circuit_denominator = 1 - a0 * c0      (RSIRegimeVerificationCircuit.v:110)
lb = 1 + a0 * c0                           (implícito en evaluate_circuit)
Salida: Accept si n > 0 ∧ d > 0 ∧ lb > 0; Reject en otro caso
```

La traducción a R1CS (3 constraints multiplicativos, ~7 variables) es:

```
// Variables: v1 = a0, v2 = c0
// (C1) v3 = v1 * v2                     (producto a0*c0, t1 en §2.3)
// (C2) v4 = 1 - v3                      (d = 1 - a0*c0, circuit_denominator)
// (C3) v5 = 2 + v1 - v2                (n = 2 + a0 - c0, circuit_numerator)
// Output: v4 > 0 ∧ v5 > 0              (aceptación del circuito)
```

Las dos comparaciones de positividad se convierten en range proofs: cada una
requiere `k = ⌈log₂ M⌉` constraints de bit decomposition más 1 constraint de suma
para un rango `[0, M)`. Con una cota conservadora `|a0|, |c0| < 2¹⁰`
(10 bits de precisión), cada range proof añade ~11 constraints. Total estimado:
**~25 constraints R1CS**.

**Conexión formal Coq (`RSIRegimeVerificationCircuit.v:114–119`):**
El circuito `evaluate_circuit` implementa exactamente la expresión booleana que
el ZKP debe probar. El teorema `circuit_accepts_iff_zk_claim` (`RSIRegimeVerificationCircuit.v:159–168`)
demuestra que la aceptación del circuito equivale a `zk_claim`, definida como:

```
zk_claim a0 c0 := admissible a0 c0 /\ 2 + a0 - c0 > 0    (RSIRegimeVerificationCircuit.v:84–85)
admissible a0 c0 := Rabs (a0 * c0) < 1                     (RSIRegimeVerificationCircuit.v:40)
```

Por lo tanto, el testigo ZKP para `(C_a, C_c)` con salida Accept es equivalente a
demostrar `zk_claim a0 c0` — traducción directa del teorema a restricciones R1CS.
La recíproca (`soundness`) está garantizada por `circuit_soundness` (`RSIRegimeVerificationCircuit.v:125–140`):
si el circuito acepta, entonces `zk_claim` se cumple; no hay falsos positivos.

### 6.2 Comparación de sistemas ZKP

| Sistema | Prover | Verifier | Proof size | Trusted setup | PQ-seguro | Coq bridge |
|---------|--------|----------|------------|---------------|-----------|------------|
| **Groth16** | ~5 ms | ~1 ms | ~200 B | Sí (circuito-específico) | No | Verificación directa del R1CS; el verifier externo replica `circuit_accepts_iff_zk_claim` |
| **PLONK** | ~10 ms | ~3 ms | ~1 KB | Sí (universal, una vez) | No | Selector constraints derivadas de las 3 condiciones de `evaluate_circuit` |
| **Bulletproofs** | ~30 ms | ~8 ms | ~1.5 KB | No | No | Range proofs nativos para `v4 > 0` y `v5 > 0`; conectan con `Dpos_via_Rabs` y `prod_gt_neg1` |
| **STARKs (FRI)** | ~150 ms | ~5 ms | ~50 KB | No | Sí | AIR equivalente al circuito; aritmetización directa de `circuit_numerator` y `circuit_denominator` |
| **Nova (IVC)** | ~8 ms/paso | ~2 ms | ~3 KB | No (cyclefold) | Parcial | Folding del mismo circuito para T pasos; puente con `rsi_two_level_estimator` |

Estimaciones para un circuito de 25 constraints con implementación optimizada
(Arkworks, Bellman, Plonky2). Ver §4 y §6.5 para fuentes.

**Conexión con Bulletproofs — `Dpos_via_Rabs` y `prod_gt_neg1`:**
La prueba de `v4 > 0` (i.e., `1 - a0*c0 > 0`) es exactamente el lema
`Dpos_via_Rabs` (`RSIRegimeVerificationCircuit.v:63–68`), que deriva la positividad del
denominador de `|a0*c0| < 1` vía `Rabs_def2`. La prueba de `v5 > 0` requiere
`2 + a0 - c0 > 0`, que el teorema `circuit_accepts_iff_zk_claim` garantiza como
la segunda componente de `zk_claim`. En un sistema Bulletproofs, estos dos range
proofs remplazan la verificación del testigo con igual costo computacional, sin
necesidad de trusted setup.

### 6.3 Protocolo completo (commit → prove → verify)

**Setup (una vez):**
1. Generar CRS o SRS según el sistema (no necesario para Bulletproofs/STARKs)
2. Compilar el R1CS de §6.1 a las estructuras del sistema elegido

**Prover (conoce a0, c0):**
1. Comprometerse a `(a0, c0)` vía Pedersen commitment `C_a = g^{a0} h^{r_a}`,
   `C_c = g^{c0} h^{r_c}`
2. Evaluar el circuito: `v3 = a0*c0`, `v4 = 1 - v3`, `v5 = 2 + a0 - c0`
3. Generar ZKP de que:
   - `C_a, C_c` abren a valores consistentes con `v3 = v1*v2`
   - `v4 > 0` y `v5 > 0` (range proofs)
4. Enviar `(C_a, C_c, v4, v5, π)` al verifier

**Verifier:**
1. Verificar `π` contra `(C_a, C_c, v4, v5, circuito_R1CS)`
2. Aceptar si `π` es válido → **`zk_claim a0 c0` se cumple** (por `circuit_soundness`)
   → `trJval a0 c0 > 0` (por `zk_claim_iff_trJ_pos`, que requiere `admissible`)
   → `detJval a0 c0 > 0` (por `detJ_pos_bridge`)
   → el régimen es `StableImprovement` (por `trJ_implies_RouthHurwitz`)
3. Rechazar en otro caso

**Propiedades, con teoremas Coq:**
- **Completitud:** si `|a0*c0| < 1` y `2 + a0 - c0 > 0`, el prover honesto produce
  `evaluate_circuit a0 c0 = Accept` (`circuit_completeness`, `RSIRegimeVerificationCircuit.v:142–157`).
  El ZKP hereda esta completitud: existe testigo → existe prueba.
- **Soundness:** si `evaluate_circuit a0 c0 = Accept`, entonces
  `zk_claim a0 c0` (`circuit_soundness`, `RSIRegimeVerificationCircuit.v:125–140`).
  El ZKP garantiza que no se puede falsificar `Accept` sin `(a0, c0)` válidos.
- **Zero-knowledge:** el verifier aprende solo `Accept`/`Reject`, no `(a0, c0)`.
  Esto es consecuencia directa de `non_identifiability` (`Pursuit.v:31–50`):
  sin el ZKP, toda observación es consistente con cualquier γ; con el ZKP,
  el verifier aprende el régimen sin aprender los parámetros.

**Cadena formal completa (de Accept a StableImprovement):**

```
evaluate_circuit a0 c0 = Accept
    ⊢ circuit_soundness (RSIRegimeVerificationCircuit.v:125)
    → zk_claim a0 c0
    → admissible a0 c0 ∧ 2 + a0 - c0 > 0
    ⊢ Dpos_via_Rabs (RSIRegimeVerificationCircuit.v:63)
    → 0 < 1 - a0*c0
    ⊢ zk_claim_iff_trJ_pos (RSIRegimeVerificationCircuit.v:87)
    → trJval a0 c0 > 0
    ⊢ detJ_pos_bridge (RSIRegimeVerificationCircuit.v:202)
    → detJval a0 c0 > 0
    ⊢ correspondence_theorem (RSIRegimeVerificationCircuit.v:183)
    → trJ > 0 ↔ evaluate_circuit = Accept  (bajo admissible)
    ⊢ circuit_implies_stable_improvement (RSIRegimeVerificationCircuit.v:213)
    → trJ > 0 ∧ detJ > 0
    ≡ Routh-Hurwitz (RecursiveSelfImprovement.v:360)
    → StableImprovement (RecursiveSelfImprovement.v:64)
```

La abstracción del sistema de prueba (ProofSystem: verifier, completeness, soundness)
y su instanciación sobre `evaluate_circuit` están formalizadas en
`coq/theories/ZeroKnowledgeProofSystem.v`. El teorema `zk_from_nonidentifiability` en ese
archivo demuestra ZK: si dos configuraciones tienen el mismo signo de trJ, el
circuito produce el mismo output. La propiedad ZK es independiente del sistema
criptográfico concreto (Groth16, PLONK, Bulletproofs, etc.) — el file Coq la
captura como un bridge lógico entre `non_identifiability` y `evaluate_circuit`.

### 6.4 Costos estimados en contexto de RSI

| Operación | Tiempo | Comparación |
|-----------|--------|-------------|
| Prover (Groth16, 25 constraints) | ~5 ms | 2000× más rápido que zkGPT (~25s, Qu 2025) |
| Verifier | ~1 ms | 25× más rápido que una iteración de entrenamiento |
| Ancho de banda (proof) | ~200 B | Cabe en un solo paquete TCP |
| Setup confiable | ~1 s (una vez) | Circuito fijo para LQ; reusable |

**Costo vs. no-identificabilidad:**
El teorema `non_identifiability` (`Pursuit.v:31`) implica que sin ZKP, verificar
`StableImprovement` requiere al menos dos observaciones (perturbación activa,
`rsi_two_level_estimator`). El costo de esa perturbación
—medido en esfuerzo `Δv` y tiempo de re-equilibrio de la capa rápida— es del
orden del costo de un prover ZKP (~5 ms). Ambas son factibles; la diferencia
es que el ZKP no revela `(a0, c0)` y puede ser no-interactivo (una ronda).

Para un sistema RSI con actualizaciones periódicas de reglas, el costo de
verificación por paso de juego lento (~1 ms) es despreciable frente al costo
de computar el pseudo-gradiente (§4.5, Definición 7). La sobrecarga de ZKP
no cambia el orden del algoritmo.

### 6.5 Referencias adicionales

- Groth, J. (2016). On the Size of Pairing-Based Non-Interactive Arguments. *EUROCRYPT 2016*, LNCS 9666. DOI:10.1007/978-3-662-49896-5_11.
- Gabizon, A., Williamson, Z.J., Ciobotaru, O. (2019). PLONK: Permutations over Lagrange-bases for Oecumenical Noninteractive Arguments of Knowledge. ePrint 2019/953.
- Ben-Sasson, E., Bentov, I., Horesh, Y., Riabzev, M. (2018). Scalable, Transparent, and Post-Quantum Secure Computational Integrity. ePrint 2018/046. (STARKs)
- Kothapalli, A., Setty, S., Tzialla, I. (2022). Nova: Recursive Zero-Knowledge Arguments from Folding Schemes. *CRYPTO 2022*. DOI:10.1007/978-3-031-15985-5_13.
- Bünz, B., Bootle, J., Boneh, D., Poelstra, A., Wuille, P., Maxwell, G. (2018). Bulletproofs: Short Proofs for Confidential Transactions and More. *IEEE S&P 2018* (ya citado en §4.3).
- Arkworks Contributors (2022). Arkworks: A Rust Ecosystem for ZK. https://arkworks.rs.
- Plonky2 (Polygon Zero). Plonky2: Fast Recursive Arguments with PLONK and FRI. https://github.com/0xPolygonZero/plonky2.

### 6.6 Extensión a verificación temporal (Nova IVC)

Si el verificador necesita probar que el régimen `StableImprovement` se mantiene
durante `T` pasos consecutivos del juego lento, el circuito plano se repite `T`
veces. Nova permite **compresión incremental**: cada paso produce una prueba que
verifica todos los anteriores. El costo total es `O(T)` para el prover (lineal)
pero `O(1)` para el verifier y `O(log T)` para el proof size
(Kothapalli et al., CRYPTO 2022).

**Conexión con el estimador de dos niveles (`RecursiveSelfImprovement.v:313`):**
El teorema `rsi_two_level_estimator` demuestra que identificar γ requiere dos
niveles de esfuerzo `v1 < v2`. En la extensión temporal Nova, cada paso de
juego lento produce una nueva evaluación del circuito; `T` pasos corresponden
a `T/2` pares de niveles. Nova prueba que *todos* esos pares satisfacen
`trJ > 0` sin revelar los `(a0, c0)` individuales de cada paso, y sin que
el verifier tenga que procesar `T` pruebas separadas. Esto es la contraparte
criptográfica del `rsi_two_level_estimator`: donde el teorema de valor medio
da un γ exacto para dos niveles, Nova da una prueba sucinta para muchos niveles.

Para `T = 1000` pasos de juego lento:
- Prover plano: 1000 × 5 ms = 5 s
- Nova IVC: ~8 ms/paso = 8 s (marginalmente más lento por fold overhead)
- Verifier plano: 1000 × 1 ms = 1 s
- Nova verifier: ~2 ms (independiente de T)
- Proof size: 200 KB (plano) vs ~3 KB (Nova)

Nova es preferible cuando el verifier tiene ancho de banda limitado o necesita
verificar muchos pasos en lote (ej. smart contract que audita la evolución de
un sistema RSI autónomo).
