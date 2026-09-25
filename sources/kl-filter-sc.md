# KL filter as S/C — the variational reading of the behavior

**Estatus: propuesta desarrollada y aplicada a `paper.md` (2026-07-25). Núcleo
matemático clásico (principio variacional de Gibbs / Donsker–Varadhan); la
contribución es la *identificación* con la semántica S/C del proyecto, no el
teorema.**
Fecha inicial: 2026-07-23. Integración: 2026-07-25. Origen: instrucción del usuario "double down on KL filter as S/C".

Sigue el proceso de `.claude/skills/source-integration/SKILL.md`.

---

## 1. Qué afirma la conexión

El Apéndice C ya lee la conducta $b=(V\cdot N)/C$ de tres formas equivalentes
(atención / codificación predictiva / promedio térmico) y ya nombra la columna de
Friston ("posterior", "inferencia activa") y la física estadística ($Z$ partición,
$\mathcal{F}=-\ln Z$ energía libre). Lo que la tabla **nombra pero no demuestra** es
*por qué* esa columna se gana el nombre: la operación S/C no es una normalización
elegida a mano, es **la solución de un problema variacional** — la única distribución
que minimiza la energía libre, es decir, un **filtro regularizado por KL**.

**Afirmación central.** Sea $q=(q_1,\dots,q_R)$ una distribución sobre las regiones
($q_i\ge0$, $\sum_i q_i=1$), y sea $E_i:=-\alpha_i$ la energía de la región $i$
(exactamente la de la tabla de Apéndice C). Defínase la **energía libre variacional**
$$
\mathcal{F}[q]\;:=\;\underbrace{\sum_i q_i E_i}_{\text{energía esperada}}\;-\;T\underbrace{\Big(-\sum_i q_i\ln q_i\Big)}_{\text{entropía }H[q]}.
$$
Entonces:

1. **El minimizador único es el softmax:** $\arg\min_q \mathcal{F}[q] = w$, con
   $w_i = e^{\alpha_i/T}/Z$ — es decir, los **pesos de atención de la Definición 1**.
2. **El mínimo es la energía libre termodinámica:** $\mathcal{F}[w] = -T\ln Z = \mathcal{F}$
   (la misma $\mathcal{F}$ de la tabla de Apéndice C).
3. **La brecha es exactamente KL:** para toda $q$,
   $$\boxed{\;\mathcal{F}[q]-\mathcal{F}[w]\;=\;T\cdot \mathrm{KL}(q\,\Vert\,w)\;\ge\;0\;}$$
   con igualdad syss $q=w$ (desigualdad de Gibbs / Donsker–Varadhan).

Corolario semántico (el "double down"): la conducta es un **filtro KL**. El numerador
$S=V\cdot N$ aporta el término de *evidencia×valor* (lo que el agente quiere: bajar la
energía esperada); la división $/C=/Z$ **es** el término entrópico/KL (el costo de
comprometerse con una distribución). Su cociente $S/C$ selecciona la distribución
$w$ que balancea ambos, y $b=\mathbb{E}_w[V]$ es el percepto filtrado. "Percibir es
filtrar por KL" y "la conducta es $S/C$" son, bajo esta identidad, la misma frase.

---

## 2. Colocación (skill paso 2): dónde toca el paper

| Objeto del paper | Sitio exacto | Relación |
|---|---|---|
| Tabla de tres lecturas | `manuscript/paper.md` Apéndice C, L1421–1432 | **integrate** — una fila/párrafo nuevo: la fila "pesos" pasa de "posterior $p(i\mid\cdot)$" (correspondencia de nombre) a "posterior = minimizador de $\mathcal{F}[q]$" (identidad). |
| $\mathcal{F}=-T\ln Z$ | Apéndice C, L1436–1442 | **add** — ya define $\mathcal{F}$; la afirmación 2 dice que $\mathcal{F}$ es además el *valor mínimo* del filtro, no sólo $-T\ln Z$. |
| Fluctuación–disipación $\partial b/\partial N=(1/T)\mathrm{Cov}_w(V,C)$ | Apéndice C, L1444–1448; `FluctuationDissipation.v` | 2º orden: la susceptibilidad ya probada es la Hessiana de $-T\ln Z$ respecto de $N$ — el mismo funcional cuyo mínimo es el filtro. Puente natural, no toca la prueba existente. |
| Definición 1 (pesos $w_i$) | `manuscript/paper.md` L135–148 | **no tocar** — la afirmación caracteriza $w$, no lo redefine. |

**Congruencia con `sources/` (skill paso 6).** `sources/linear-attention-quadratic-free-energy.md`
usa una $\mathcal{F}$ *cuadrática* para el régimen lineal (§4.5.7); esta nota es sobre la
$\mathcal{F}$ *entrópica* del caso softmax real (Apéndice C). No compiten: son el mismo
principio variacional con dos regularizadores (KL/entropía vs. cuadrático). Conviene que
el texto lo diga para no leerse como dos $\mathcal{F}$ en conflicto (homónimo ya avisado
en L1441).

---

## 3. Match riguroso (skill paso 4): control de categorías

- **Energías vs. valencias.** $E_i=-\alpha_i$ es la convención exacta de la tabla
  (L1426). No hay cambio de signo silencioso: $\min$ de energía esperada = $\max$ de
  valencia esperada. ✓
- **$T$ dimensional.** La identidad usa $\mathcal{F}[w]=-T\ln Z$ (forma dimensional,
  L1438–1440), no la adimensional $-\ln Z$. El factor $T$ multiplica el KL en la
  afirmación 3 — consistente. ✓
- **Categoría del objeto.** $q$ es una distribución (endógena, elegida por el filtro),
  no un parámetro de diseño ni una cantidad medida del entorno. El minimizador $w$ es
  la conducta rápida de la Definición 1, no una regla lenta $\Theta$. No se conflaciona
  con $\gamma$ (respuesta del entorno) ni con $\lambda'$ (auto-destilación). ✓
- **Alcance.** Es el equilibrio rápido a $N,C,T$ fijos (una sola pasada de atención).
  **No** afirma nada sobre la dinámica lenta (§4.5) ni sobre las cuatro hipótesis del puente. Es Capa 2
  (puntero conceptual), sin teorema nuevo del cuerpo. ✓

Nada aquí reclama novedad matemática: el principio variacional de Gibbs es clásico
(Jaynes 1957, ya citado en L1437; Donsker–Varadhan 1975). La novedad es la lectura
S/C = filtro KL, que es de *modelado*, igual estatus que la Observación 1.

---

## 4. Formalización Coq (skill paso 5): meta N=2 HECHA y verificada

`FluctuationDissipation.v` ya tiene `Zpart`, `weight`, `behavior`, `Susc` (la Cov) con
maquinaria `sum_f_R0`. El principio variacional / KL **no** estaba formalizado ahí.

- **Meta N=2: `coq/theories/GibbsVariationalKL.v` — COMPILA LIMPIO** (`check.sh`, 0
  `Admitted`, 2026-07-23). Teorema `KL2_nonneg`: para $q,w\in(0,1)$,
  $\mathrm{KL}(q\Vert w)=q\ln\tfrac{q}{w}+(1-q)\ln\tfrac{1-q}{1-w}\ge0$, vía la
  desigualdad tangente $\ln y\le y-1$ (lema `ln_le_sub1`, leída de `exp_ineq1_le` de
  stdlib) aplicada dos veces; los dos términos revertidos telescopian a 0 (`nra`).
  Esto es exactamente "el peso softmax $w$ es el minimizador de energía libre, N=2".
- **Meta general (N):** desigualdad de Gibbs finita $\sum_i q_i\ln(q_i/w_i)\ge0$ sobre
  `sum_f_R0`. Más pesada (necesita $\ln x\le x-1$ sumado término a término). Diferible.
- **Identidad $\mathcal{F}(q)-\mathcal{F}(w)=T\,\mathrm{KL}$:** álgebra estándar, no
  Coq-verificada; la pieza que importa (KL$\ge0$, de donde "w minimiza $\mathcal{F}$")
  sí lo está.

El checker se validó con un objetivo falso (`0=1` → rechazado), así que el "compila
limpio" discrimina. Lección aplicada de `AttentionNonExpansive.v` (que decía
"hand-verified" y abortaba): corrido de verdad antes de reclamar nada.

---

## 5. Recomendación (skill paso 6)

- **Valor:** alto. Convierte la columna de Friston de la tabla de Apéndice C de
  correspondencia nominal en identidad demostrada, y da a $S/C$ su lectura más fuerte
  (filtro KL / minimización de energía libre) — exactamente el tipo de "por dentro de $S$"
  que la revisión ABT pedía, por el eje variacional en vez del combinatorio.
- **Riesgo:** bajo. No toca ninguna prueba existente, no reclama teorema del cuerpo,
  no colisiona con §4.5.7 (regularizador distinto, aclarado en §2 arriba).
- **Acción propuesta:** (a) formalizar la meta N=2 en Coq y correr `check.sh`; luego
  (b) **integrate** en Apéndice C — un párrafo tras L1442 con la afirmación 1–3 y la
  aclaración KL/cuadrático, más el ajuste de la fila "pesos" de la tabla. **No aplicar
  sin autorización explícita, una pasada.**

## 7. Doblando la apuesta: el lead de 3er orden, ahora con núcleo Coq

**Lead (3er orden, skill paso 1):** el filtro rápido siempre tiene potencial escalar
(la energía libre $\mathcal{F}$, verificado vía `GibbsVariationalKL.KL2_nonneg`), así que
la lectura recursiva "la auto-mejora es otra capa de atención un piso más arriba"
(§6.2, antes Apéndice H.12 / delta-rule Candidata B, hoy "retener, no aplicar") sobrevive **exactamente**
cuando el juego lento también es un gradiente: su Jacobiano $J=S_J+A$ tiene $A=0$
(simétrico, Prop. 7(iii) + lema de Poincaré). El obstáculo es la Reina Roja rotacional
(Definición 9, autovalores complejos).

**Núcleo formalizado — `coq/theories/PotentialRotationalSplit.v`, COMPILA LIMPIO**
(`check.sh`, 0 `Admitted`, 2026-07-23):
- `disc2 a b c d := (a-d)² + 4bc` es el discriminante característico de $[[a,b],[c,d]]$
  ($=\mathrm{tr}^2-4\det$); `potential b c := b=c` es $A=0$; `rotational := disc2<0` son
  autovalores complejos.
- `potential_disc_nonneg`: matriz simétrica $\Rightarrow$ $\mathrm{disc}\ge0$ (espectro real).
  "Un juego potencial nunca rota."
- `rotational_implies_asymmetric`: $\mathrm{disc}<0 \Rightarrow b\neq c$ ($A\neq0$).
- `potential_excludes_rotation` / `rotation_excludes_potential`: los dos regímenes son
  **mutuamente excluyentes**.

**Qué habilita (registro del lead).** Combinado con `KL2_nonneg` (capa rápida = potencial
incondicional) y `RedQueenIndependence.two_red_queens_independent` (RR1 $\gamma>1$ vs RR2
rotacional, independientes), esto da el esqueleto verificado de la afirmación de la
Candidata B **sin depender del preprint de arXiv que la frenaba**: la recursión "atención
un piso más arriba" preserva la estructura de gradiente sólo en el régimen potencial, y se
rompe demostrablemente en RR2. Esto **reabre la Candidata B** (delta-rule, H.12) con un
núcleo Coq propio — reevaluar en la próxima pasada de integración, siguiendo el proceso.

**Cierre — instanciado a las entradas reales (HECHO).** `coq/theories/LQPotentialRotational.v`
(COMPILA LIMPIO, 0 `Admitted`, 2026-07-23) baja el hecho general 2×2 a las entradas
exactas del Jacobiano LQ de la Proposición 8 (`J=(1/D)[[1-c0,a0-1],[1+c0,1+a0]]`,
`Aoff=(a0-c0-2)/(2D)`, paper L785/L803-805):
- `Aoff_eq`: `Aoff` es exactamente la parte antisimétrica `(J12-J21)/2`.
- `LQ_potential_iff`: $A=0 \Leftrightarrow a_0-c_0=2$ (condición de potencial en forma cerrada).
- `LQ_cycle_not_potential` **(el cierre):** en el ciclo Reina-Roja exacto ($\mathrm{tr}J=0$,
  i.e. $c_0-a_0=2$), $A_{\text{off}}=-2/D\neq0$ — el juego rotacional **no tiene potencial**,
  probado sobre el Jacobiano real, no sobre una matriz genérica.
- `LQ_rotational_not_potential`: autovalores complejos (`disc2<0`) de las entradas reales
  $\Rightarrow A\neq0$, vía `rotational_implies_asymmetric`.

Esto **cierra el backbone de la Candidata B** con las entradas de la Prop 8, no sólo el
hecho matricial abstracto. Único residuo conceptual: la identidad "capa rápida = mirror
descent sobre $\mathcal{F}$" es lectura estándar, no Coq-verificada término a término.

## 8. Registro completo de leads (2º y 3er orden) — con estatus

Ledger durable de todo lo que la lectura "b = filtro KL" habilita. Estatus: **[Coq]**
verificado; **[cand]** candidato con sitio de aterrizaje; **[spec]** especulativo.

**2º orden (implicación directa):**

1. **Explica la cota de no-expansividad.** Una proyección KL/Bregman sobre el símplex de
   valores es firmemente no-expansiva; por eso `AttentionNonExpansive.v` (H1/H4 Prioridad 2)
   se cumple, y la convergencia KM/Opial de la recursión amortiguada es el teorema genérico
   de mapas no-expansivos. **[Coq]** `AttentionNonExpansive.v` (la cota); identificación
   KL conceptual.
2. **La energía libre es Lyapunov de la capa rápida** (mirror descent sobre $\mathcal{F}$).
   Estático: **[Coq]** `KL2_nonneg`. Dinámico: **[Coq]** ver §9 (disipa si potencial,
   conserva si rotacional).
3. **El puente $T\to0$/AC (Prop 5) se vuelve variacional:** $T$ = peso de regularización KL;
   $T\to0$ apaga el KL y el filtro $\to$ argmax duro = la regla determinista del AC. Prop 5 =
   "el AC es el límite no-regularizado del filtro". **[cand]** reinterpreta resultado
   existente (Prop 5 / Apéndice F).
4. **Fluctuación-disipación = Hessiana de $\mathcal{F}$** (información de Fisher):
   $\partial b/\partial N=(1/T)\mathrm{Cov}$ es la curvatura del funcional cuyo mínimo es el
   filtro. **[cand]** `FluctuationDissipation.v` existe; identificación como Hessiana KL,
   conceptual.

**3er orden (requiere segunda fuente o la lista de abiertos §5):**

1. **× Prop 7 → RSI/Candidata B.** Capa rápida siempre potencial; juego lento potencial
   syss $A=0$; RR2 rotacional $\Rightarrow$ sin potencial. **[Coq]** `PotentialRotationalSplit.v`
   (`potential_excludes_rotation`). Reabre Candidata B (delta-rule H.12) — ver §7.
2. **× §5 "métrica de bisimulación a $T>0$" + Levenshtein (Coherencia P2).** La distancia
   natural entre dos filtros es una divergencia de sus distribuciones de salida —
   KL/Fisher-Rao—; a $T\to0$ colapsa a la métrica discreta (Hamming/Levenshtein) del límite
   AC. Candidato para el problema abierto de métrica a temperatura positiva, y puente con
   "las obras internas de $S$" (Coherencia P2). **[cand]** aterriza en §5 + Apéndice H.9.
3. **× puente de las dos libertades (Prop 3(iv)/Corolario 1).** Las dos libertades como dos
   curvaturas de la misma energía libre: $\gamma$ (meta) = respuesta ante $N$; espectro de
   continuación = curvatura ante el estado. **[spec]** candidato de investigación, no
   resultado.

## 9. Dinámica: "KL dinámico" como Lyapunov (nuevo, formalizado)

El resultado estático (§1) es un paso de filtro. La versión **dinámica**: a lo largo de la
trayectoria, la energía libre $\mathcal{F}$ es una función de Lyapunov cuya tasa de cambio
es una forma cuadrática del campo linealizado, $dV/dt = x\cdot(Mx)$ con $V=\tfrac12|x|^2$.
El split potencial/rotacional se extiende en el tiempo:

- **Régimen rotacional (Reina Roja, $A$ antisimétrica): $\mathcal{F}$/KL se CONSERVA**
  (disipación nula) — el juego cicla, no converge. **[Coq]**
  `PotentialRotationalSplit.antisym_conserves`: $x^\top A x=0$ para $A=[[0,k],[-k,0]]$.
- **Régimen potencial ($S$ simétrica definida positiva): $\mathcal{F}$/KL DISIPA**
  ($dV/dt=-x^\top S x\le0$). **[Coq]** `PotentialRotationalSplit.sympd_nonneg`:
  $x^\top S x\ge0$ bajo Sylvester ($a>0$, $ad-b^2>0$), vía completar el cuadrado.

Esto es el "KL dinámico": la misma cantidad KL que el filtro minimiza en un paso (§1) es,
a lo largo del tiempo, un Lyapunov que **sólo** decrece en el régimen de gradiente y se
conserva en el rotacional — el porqué dinámico de que la Reina Roja de reglas cicle. Cierra
el 2º-orden #2 y da la contraparte temporal del 3er-orden #1.

**Límite honesto.** Los dos lemas dinámicos son sobre el campo linealizado 2×2 (formas
cuadráticas), no sobre la trayectoria no lineal completa ni sobre la identidad
$dV/dt=x\cdot Mx$ integrada (que es cálculo estándar, no Coq aquí). Instanciar $M$ a las
entradas del Jacobiano LQ real (Prop 8) sigue pendiente, igual que en §7.

## 10. Qué habilita el cierre LQ — leads 2º y 3er orden (nuevos)

El cierre (§7) expuso una forma cerrada del coeficiente rotacional:
$A_{\text{off}}=(a_0-c_0-2)/(2D)$, y al cruzarla con $\mathrm{tr}J=(2+a_0-c_0)/D$ y
$\det J=2/D$ sale la identidad **$A_{\text{off}}=\mathrm{tr}J/2-\det J$** (`Aoff_tr_det`,
`LQPotentialRotational.v`, Coq-verificada). Eso dispara:

**2º orden (implicación directa):**

1. **La rotación está rígidamente fijada por el espectro.** $A$ **no** es un parámetro
   libre: queda determinado por $\mathrm{tr}$ y $\det$. **[Coq]** `Aoff_tr_det`. No se puede
   ajustar rotación y espectro por separado en la familia LQ.
2. **En el ciclo, $|A_{\text{off}}|=\det J=\omega^2$** (frecuencia del ciclo al cuadrado,
   Prop 8(iv): $\omega=\sqrt{2/D}$). **[Coq]** `cycle_Aoff_eq_neg_det`. La magnitud del
   bivector/antisimétrica es la frecuencia de la Reina Roja al cuadrado.
3. **El locus potencial es una sola recta $a_0-c_0=2$ (medida cero).** Genéricamente el
   juego LQ **no** es potencial → la recursión "atención un piso arriba" (Candidata B) es
   **no genérica**, un filo, no el caso típico. **[Coq]** `LQ_potential_iff` (la recta) +
   `LQ_cycle_not_potential`.

**3er orden (segunda fuente o §5):**

1. **× Apéndice L (bivector $B_A$) + Prop 5 ($T\to0$).** $A_{\text{off}}$ es la magnitud del
   bivector (Lema 3: bivector = parte antisimétrica de $J$); `Aoff_tr_det` le da forma
   cerrada, y como el grado 2 se **cuantiza** en el límite AC (Apéndice L), predice un
   conjunto discreto de magnitudes de rotación permitidas cuando $T\to0$. **[cand]** aterriza
   en Apéndice L + F.
2. **× §4.5.12 (forma normal de Hopf, ABIERTA).** El coeficiente cúbico de Hopf (super/sub
   crítico) es problema abierto; que $A_{\text{off}}\to-\det\neq0$ en el filo ($\mathrm{tr}\to0$)
   fija la parte rotacional lineal y **acota** el cálculo del coeficiente. **[cand]** puede
   ayudar al abierto de §4.5.12.
3. **× las dos Reina Rojas (RedQueenIndependence) + puente $\gamma\!\leftrightarrow\!\lambda$.**
   $a_0,c_0$ son "pendientes fijas de la capa rápida" (paper L892); como
   $A_{\text{off}}=(a_0-c_0-2)/(2D)$, la **capa rápida ($\gamma$) determina el coeficiente
   rotacional lento** — un puente fast→slow explícito entre las dos escalas y las dos Reina
   Rojas. **[spec]** candidato de investigación.

**Límite honesto.** Todo esto es sobre la familia LQ de la Prop 8 (2×2, forma cerrada); no
sobre el juego no lineal general ni sobre la instancia softmax real. La cuantización del
grado 2 y el coeficiente de Hopf siguen siendo candidatos/abiertos, no resueltos aquí.

## 11. Síntesis: todos los leads son una sola cosa ($\mathcal{F}$), vista por dos lados

Persiguiendo y conectando los leads de §8 y §10, colapsan a **un solo objeto — la energía
libre $\mathcal{F}=-T\ln Z$ — visto desde dos lados, unidos por una bisagra.**

**Lado A — geometría rápida (la curvatura de $\mathcal{F}$).** El filtro rápido minimiza
$\mathcal{F}$ (KL, `KL2_nonneg`); su Hessiana es la Cov/Fisher (fluctuación-disipación); esa
métrica de Fisher es *la misma* que (a) hace el filtro no-expansivo (proyección KL →
`AttentionNonExpansive`), (b) es la candidata a métrica de bisimulación a $T>0$ (KL/Fisher-Rao
entre filtros), y (c) colapsa a Hamming/Levenshtein cuando $T\to0$ (límite AC, Prop 5).
→ Los leads **§8:2º-1, §8:2º-4, §8:3º-2, §8:2º-3 son todos la métrica de Fisher de $\mathcal{F}$**
desde ángulos distintos.

**Lado B — estructura gradiente/rotacional (el $A$ de $\mathcal{F}$).** El Lyapunov $\mathcal{F}$
disipa syss $A=0$ (KL dinámico, §9); en la familia LQ la rotación está fijada por el espectro
$A_{\text{off}}=\mathrm{tr}/2-\det$ (`Aoff_tr_det`); en el ciclo $|A_{\text{off}}|=\det=\omega^2$;
el locus potencial es medida cero. → Los leads **§8:3º-1, §9, §10:2º-1..3, §10:3º-1..2 son
todos el $A$ obstruyendo el potencial de $\mathcal{F}$**.

**La bisagra (conecta A↔B).** Las pendientes rápidas $a_0,c_0$ (Lado A, salida del filtro)
**determinan** $A_{\text{off}}=(a_0-c_0-2)/(2D)$ (Lado B). Así la geometría rápida de
$\mathcal{F}$ **fija** la obstrucción rotacional lenta (lead §10:3º-3). Y el nuevo conectivo
**[Coq] `potential_implies_positive_stable`** cierra el lazo con la dinámica: el régimen
potencial ($A=0$) es siempre positivo-estable ($\mathrm{tr}>0,\det>0$) → nodo convergente,
nunca ciclo ni escape. "Un juego gradiente siempre converge."

**Cuadro unificado (todo verificado o candidato, ninguno huérfano):**

| | Lado A (rápido, curvatura) | Lado B (lento, gradiente/rotación) |
|---|---|---|
| Objeto | Hessiana de $\mathcal{F}$ = Fisher/Cov | Parte antisimétrica $A$ de $J$ |
| Coq | `KL2_nonneg`, `AttentionNonExpansive` | `PotentialRotationalSplit.*`, `LQ*` |
| $T\to0$ | métrica → Hamming/Levenshtein | bivector se cuantiza (Ap. L) |
| Dinámica | filtro no-expansivo (converge) | disipa syss $A=0$ (§9) |
| Bisagra | $a_0,c_0$ = salida rápida ————→ | $A_{\text{off}}=(a_0-c_0-2)/(2D)$ |
| Estabilidad | — | potencial ⟹ positivo-estable (`potential_implies_positive_stable`) |

**Las dos libertades, reencuadradas (lead §8:3º-3, ahora con estructura).** libertad-de-meta
($\gamma$, curvatura de $\mathcal{F}$ ante el esfuerzo $N$) vive en el Lado A; libertad-de-
continuación (espectro/rotación) vive en el Lado B; la bisagra dice que la primera *fija* la
segunda. El "por lo tanto" entre las dos libertades (Coherencia P0, Prop 3(iv)) es un caso de
esta bisagra. **[spec→cand]**: sube de especulativo a candidato porque la bisagra es explícita
y Coq-anclada en un lado.

**Qué queda genuinamente abierto (no forzar):** (i) la cuantización del bivector a $T\to0$
(§10:3º-1) — candidato, no probado; (ii) el coeficiente de Hopf (§10:3º-2, §4.5.12) — abierto
en el paper; (iii) la instancia *softmax* real no lineal — el marco entero es fast-equilibrium
o LQ. La síntesis **no** los cierra; los ubica en el mismo mapa.

## 6. Auditoría (skill paso 7)

- Verificado contra `paper.md` Apéndice C (L1415–1448): la tabla y $\mathcal{F}=-T\ln Z$
  ya existen; la caracterización variacional/KL no. Sin duplicación.
- Verificado contra `FluctuationDissipation.v` y `ThreeReadingTable.v`: partición y Cov
  formalizadas; principio variacional / KL **no** — gap real, no re-descubrimiento.
- Verificado contra `sources/linear-attention-quadratic-free-energy.md`: $\mathcal{F}$
  cuadrática (régimen lineal) vs. $\mathcal{F}$ entrópica (softmax) — complementarias,
  no en conflicto.
- Coq: **4 archivos compilan limpio** (`check.sh`, 0 `Admitted`, 2026-07-23), checker
  validado contra objetivo falso (`0=1` rechazado): `GibbsVariationalKL.v` (KL estático),
  `PotentialRotationalSplit.v` (split + KL dinámico §9), `LQPotentialRotational.v`
  (instanciación real Prop 8 + identidad `Aoff_tr_det` + conectivo
  `potential_implies_positive_stable`), y `AttentionNonExpansive.v` (arreglado).
- Síntesis (§11): todos los leads de §8/§10 conectados bajo $\mathcal{F}$ (Lado A curvatura /
  Lado B rotación / bisagra $a_0,c_0\to A_{\text{off}}$). Ninguno huérfano; abiertos genuinos
  ubicados, no forzados.
- **✓ Aplicado a `paper.md` (2026-07-25):** Apéndice C, tabla (L1428) + nuevo párrafo
  (tras L1442). Candidatos para Ap. L/§4.5.12 dejan pendientes, cada uno requiere
  autorización explícita, una pasada por hallazgo.
- **Eco independiente (2026-07-27):** `sources/metrica-adaptacion-agente-entorno-gemini.md`
  (sesión Gemini, sin conocer este archivo) llega por su cuenta a la misma familia
  $\mathcal{F}$ (forma ELBO de Friston 2010, ya citado en `bibliografia.md §13`) al
  proponer una "energía libre variacional" como métrica de adaptación agente-entorno.
  No aporta contenido nuevo — confirma, no extiende, lo ya aplicado arriba. Sin cotejo
  línea por línea de $q,s,o$ contra $q,w,Z$ de este archivo (no lo amerita: ningún
  resultado nuevo depende de esa equivalencia).
