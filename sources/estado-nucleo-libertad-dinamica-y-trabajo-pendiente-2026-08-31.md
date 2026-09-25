title: Estado del núcleo — "libertad dinámica" ≠ tercera libertad, y el trabajo pendiente
  (handoff para revisión de otro agente)
src: conversación con el usuario (2026-08-31): "no eran solo dos tipos, libertad de meta y
  de continuación?" + calibración de dónde está el proyecto ("did we lose information,
  where are we, what's enabled, eli5") + pedido de persistir esto para otro agente
o/: Claude Code (sesión 2026-08-31)

---

# Resumen en una línea

**"Libertad dinámica" NO es una tercera libertad.** Es el punto **(b)** — el eje
**dinámico** del paper, el que es el núcleo — en el que se *miden* (no se reemplazan) las
dos libertades del punto (a): **libertad-de-meta** `1−γ` y **libertad-de-continuación**
`|λ|`. Confundir (b) con una tercera libertad es el error que motivó este fichero.

Construcción de la frase canónica (NUCLEO.md líneas 7–10, la fuente de verdad):

- **(a) conducta instantánea** = `(V·N)/C` realizada como atención (una sola iteración).
- **(b) libertad dinámica** = margen del juego de **dos conductas** (`b^P, b^E`, persona y
  entorno), `1 − γ` (escalar) que **se generaliza al espectro del mapa acoplado**.
  **El núcleo del paper es (b).**

---

# 1. La aclaración conceptual (para que un agente la responda igual que aquí)

## 1.1 De dónde salen las dos libertades (nivel instantáneo)

Minimizar el error de inferencia activa tiene **dos rutas** (NUCLEO.md línea 38), y son
los dos términos de `S/C` — son las **dos libertades**:

| ruta | qué se cambia | término | libertad | acople |
|---|---|---|---|---|
| acción | las **condiciones** `C` (el mundo) | denominador | **libertad-de-meta** `1−γ` | el entorno reacciona al esfuerzo vía `γ` |
| percepción | el **modelo** `S=V·N` (cambiarse uno) | numerador | **libertad-de-continuación** `\|λ\|` | la cultura `μ'` moldea la subjetividad (memética) |

Ninguna es un escape libre: `C` está acoplada por `γ`; `S` está acoplada por `μ'/λ'`
(¿cambiarse sin disolverse en la cultura?). Timescale: acción = rápidos (tokens/contexto);
percepción = lentos (parámetros/pesos). Lewin: `E` vs `P`. Cambiar el mundo vs cambiarse.

## 1.2 Qué es entonces "libertad dinámica"

Es **el nivel (b)**: ya no una iteración, sino el **juego iterado** de las dos conductas
— el mapa acoplado persona↔entorno. Ahí "cuánta libertad queda" ya NO es un escalar
`1−γ` por paso: se generaliza al **espectro** (autovalores de la derivada del mapa).
¿Contrae (converge a punto fijo), expande (escapa), o rota (Reina Roja, ciclos sin
convergencia)? El núcleo del paper es responder eso.

## 1.3 La unificación: una sola frontera a tres escalas (probada)

paper.md §4.4: `γ=1`, `|λ|=1` y `Λ=0` (exponente de Lyapunov) son **el mismo cruce**
visto a tres escalas — **esfuerzo, estado, trayectoria**. En el caso lineal bilateral es
literal: `|λ±|=√|γ|` (Proposición 3(iv)), así que `γ=1` y `|λ|=1` son el mismo punto de
ganancia-de-lazo unitario (Nyquist/Black). Fuera del caso lineal, Proposición 4: la
brecha `s` no entra en el Jacobiano → la relación general queda **declarada, no
derivada**. Tesis del paper: las dos libertades son dos ejes de un **mismo objeto
dinámico**, y "cuánta libertad hay en el tiempo" es una pregunta espectral.

## 1.4 Asimetría estructural de las dos libertades (§4.4)

- `γ` mide **resistencia**: neutro en `0`, libertad-de-meta como *margen* con cruce en `γ=1`.
- `|λ|` mide **preservación**: neutro en `1`, libertad-de-continuación como *filo* con
  muerte a ambos lados — `|λ|=0` disolución, `|λ|→∞` explosión; **sólo `|λ|=1` es vida**.

## 1.5 Cómo impacta en toda la teoría

- §6.3 es explícito: el juego lento de reglas (Teorema 1: `J=S_J+A` positivo-estable, la
  parte `A` genera la Reina Roja rotacional), Proposición 9 (caso LQ cerrado), las cuatro hipótesis del puente,
  Hopf — todo eso es **"maquinaria técnica de soporte, no una tercera libertad"**. Vive en
  el Apéndice K.
- §6.2 (lo que el trabajo *agrega*): **el ensamblaje** — las dos libertades como
  definiciones operativas, el teorema local de la etapa 4 con contabilidad de hipótesis, y
  la clasificación del Apéndice E con contabilidad epistémica.
- H1 ("umbral rápido-lento", NUCLEO 101) es la **bisagra entre (a) y (b)**: el punto de
  tránsito entre la conducta de un instante y el juego lento de trayectorias; sin él,
  `J(θ)=Dḡ(θ)` (bloque 91) ni es un objeto bien definido.
- **Consecuencia operativa para evaluar progreso**: un resultado Coq cuenta como progreso
  **sí y sólo sí cierra un objeto de nivel (b)** (umbrales del espectro, regímenes
  contraer/expandir) — no por añadir una fila a la tabla.

---

# 2. Dónde está el proyecto (calibración 2026-08-31)

- **Núcleo (b)**: espectro del mapa acoplado con atención *softmax* real — sigue
  genuinamente abierto en los casos fuertes (ver §3.b).
- **Reciente (línea de retardo en la observación, Apéndice K.13)** — nivel **LQ de un
  solo canal**, orilla del núcleo, no el núcleo:
  - **No hay bifurcación de Hopf inducida por el retardo**: mismo umbral `0<ρ<1` para todo
    `k≥1`; en `ρ=1` las raíces caen sobre el círculo unitario (firma Neimark-Sacker/
    discreto-Hopf); sólo enlentece. (`SatiatedDelayedCouplingLQ.v` k=1 +
    `SatiatedDelayedGeneralK.v` general-k, 0 `Admitted`.)
  - Margen explícito de perturbación de `ρ` (`satiated_delay_general_k_root_inside_perturbed`).
  - **Certificado de Lyapunov** discreto (el mapa aumentado NO es campo gradiente —
    `augmented_map_not_gradient`; la cocoerccividad no se traslada): decremento exacto
    `V_{t+1}=V_t−4ρ(1−ρ)d_t²`, definitud `V≥0`, presupuesto telescópico exacto, contracción
    de dos pasos, cota geométrica. **k=1** (`SatiatedDelayLyapunovK1.v`, 18 `Qed`, integrado
    al paper en la 19ª pasada); **k=2** (`SatiatedDelayLyapunovK2.v`, primera instancia
    mecanizada en forma cerrada más allá de k=1, 7 `Lemma`, 0 `Admitted` — **no integrado
    narrativamente al paper todavía**, estatus exploratorio, decisión pendiente del usuario).
  - **Observación 11**: ambas ramas (`c>0` vía `SatiatedBranchExpansive.v`, `c<0` vía
    `SatiatedCocoercivityDischarge.v`) quedan **⊢ de punta a punta** (2026-08-28); Brouwer/
    Opial citados como hipótesis explícitas para la convergencia de la iteración KM misma.
  - **Observación 11bis**: estabilidad en un entorno abierto de `V` alrededor de la línea
    atada (cadena `FluctuationDissipationGeneralDim.v` → `NearTiedLineLocalStability.v` →
    `TiedLineMultiRegionInstance.v` → `LinearizationImpliesLocalStability.v`).
  - **H1**: teorema condicional (Brouwer+Opial, régimen amortiguado tipo
    Krasnoselskii–Mann/PageRank); `N=2` con contracción de Banach genuina Coq-verificada;
    **contraejemplo `N≥3`** — la inestabilidad de Observación 7 es del caso `N=2`
    específico, no de la atención general.
- Juicio de calibración: es matemática real y bien acotada, pero **de apéndice, no del
  núcleo**.

---

# 3. Trabajo pendiente, con tipo de fallo

## 3.a Huecos acotados con técnica conocida (tractables)

1. **Forma cerrada general-`k` del certificado de Lyapunov — inducción sobre la dimensión
   en Coq.** Hay `k=1` (18 `Qed`) y `k=2` (7 `Lemma`); el patrón está derivado a mano hasta
   `k≤15`. La inducción sobre la dimensión **no se intenta**. Vía `attack-coq-gap`.
   (Mecánica pesada, no investigación.)
2. **Cocoerccividad NO LINEAL para el mapa aumentado retardado, a nivel del potencial
   completo** (no la reducción LQ de un canal). Es LA pieza que subiría la línea de
   retardo de LQ a resultado real — el hueco que el propio alcance honesto de la fila de
   Observación 11 declara abierto ("la re-derivación de cocoerccividad NO LINEAL para el
   mapa aumentado retardado sigue abierta", tabla de verificación fila 154; NUCLEO 103).
   Acotado en principio, duro en práctica (necesita técnica real, no sólo mecánica).
3. **Cierre mecánico de la cadena Observación 11** (documentado como pendiente en áreas de
   la fila 154): integrar `satiated_cocoercive`/`grad` concretos con
   `BaillonHaddadSatiatedConvergence.v` reorganizando la `Hypothesis` para tomar `grad`/`L`
   como parámetros (misma convención ya usada en `SatiatedMonotoneGradientDischarge.v` /
   `SatiatedCocoercivityDischarge.v`); portar `OperatorMonotoneFromSpectral.v` y
   `HessianOperatorMonotone.v` a WASM (quedaron mathcomp nativo); ensamblar el paso de
   integral-de-segmento contra el Hessiano real. — "Tres pasos de instanciación/mecánica,
   no de investigación" (según `sources/mvt-segmento-hueco-convergente-2026-08-24.md`).
4. **Límite puntual `d_t→0`** (importado).
5. ~~Pase de paper explícito — marcador `∅` drift en §6.4~~ — **FALSO, corregido en esta
   revisión (2026-08-31 ruthless review)**: `NUCLEO.md`'s propia nota de que `paper.md`
   §6.4 seguía con `∅` para la pieza attention-nonexpansive era ella misma stale — leído
   `manuscript/paper.md` directamente (línea ~1146), la entrada de Apéndice K.3 en §6.4 YA
   dice **⊢** para el umbral literal, con `∅` correctamente acotado sólo a "diferenciar la
   softmax" (ítem 6, abajo, un hueco genuinamente distinto). `NUCLEO.md` corregido para no
   seguir propagando el reclamo. No hay tarea real aquí — no gastar un pase en esto.
6. **Diferenciar la *softmax*** (cálculo de derivadas de la softmax en Coq) — el hueco
   histórico citado en varias filas como "el mismo hueco de siempre"; es un proyecto de
   diferenciabilidad aparte, sin mecanizar.
   **Matizado el 2026-09-03**: cierto para el cálculo simbólico general, y **falso** para
   la cota de operador, que es lo que varios usos necesitaban.
   `AttentionNonExpansivePaperThreshold.v` ya tiene, sin condiciones,
   $\|(1/T)\mathrm{Cov}_w(V,C)W_q\|_{op}\le(1/T^2)\,b_vR_E^2\,b_kR_E^2\,b_q$, que por
   fluctuación-disipación **es** la cota de Jacobiano de la softmax en la dirección propia
   $D_pb$. Con eso se resolvió la no vacuidad de la región small-gain
   (`sources/criterio-canal-de-valor-2026-09-03.md`). Lo que sigue faltando, y es lo que
   habría que citar en su lugar, es la identidad en la dirección **cruzada** $D_Eb^P$.
   Antes de volver a citar este ítem como bloqueante, comprobar cuál de las dos cosas hace
   falta.

## 3.b Investigación genuinamente abierta (sin objetivo finito conocido)

1. **Campo libre lejos de la línea atada**: lo demostrado es local en `p` y local en `V`;
   lejos de ese entorno sigue abierto y **falso** en un entorno abierto, no sólo en un
   punto. Contraejemplo: `C=(−1,0,1)`, `V=(−1,10,−1)`
   (`sources/umbral-rapido-lento-cierre-regimen-saciado.md:330-331`; tabla fila 155; paper
   §4.5: "el campo libre queda abierto, y falso en un entorno abierto").
2. **H1 para `N≥3` general** (la inestabilidad de la recursión aditiva real de la
   Definición 1 es del caso `N=2`; el régimen amortiguado es alternativa paralela, **no**
   corrección de la Definición 1).
3. **Relación general entre `γ`, `|λ|` y la brecha `s` fuera del caso lineal**
   (Proposición 4: declarada, no derivada — §4.4 del paper).

## 3.c Decisiones del usuario (no las toma un agente solo)

- **Integrar (o no) el certificado `k=2` narrativamente** en el párrafo "Retardo en la
  observación" (K.13) y la nota §6.4 (◐), replicando la decisión explícita de la 19ª
  pasada para `k=1`. Estado actual: documentado en todos los registros, **NO en el paper**
  (salvo la mención en K.13 de que `k=2` está mecanizado).
- ~~Hacer el pase de paper explícito del marcador `∅` drift~~ — no aplica, §3.a.5 era falso.
- **Dirigir el siguiente trabajo**: cerrar la línea de retardo (cocoerccividad no lineal,
  §3.a.2) vs volver al núcleo (campo libre / H1 `N≥3`, §3.b).

## 3.d Regla de oro para el agente que revise (lección aprendida por el proyecto)

**La línea de retardo LQ está esencialmente terminada** (k=1, k=2, raíces general-k,
11bis). Si el usuario pide "seguir trabajando": **NO minar sub-filas más pequeñas o
tangenciales de la tabla de verificación** (una sesión previa hizo exactamente eso —
cerrar un resultado, luego un fix de docs, luego una nota lateral, luego una rebanada cada
vez más angosta de un apéndice, luego una formalización de una conjetura que nadie afirma —
y el usuario tuvo que frenarlo). Apuntar a las dos opciones reales: (1) §3.a.2
(cocoerccividad no lineal al potencial completo), o (2) el núcleo §3.b (campo libre / H1).
Handoff según dirección elegida: `full-project-audit` (qué habilita / conexiones) o
`attack-coq-gap` (cerrar un hueco ya elegido).

---

# 4. Fuentes principales (verificadas esta sesión)

- `NUCLEO.md` (líneas 7–10 = la distinción (a)/(b); 38 = las dos rutas; 101 = H1; 103 =
  línea de retardo LQ; 108 = Clifford).
- `manuscript/paper.md` §4.4 "Las dos libertades no son simétricas" (~líneas 570–640),
  §6.2 "ensamblaje" (~1030–1045), §6.3 "Mapa de lectura", §4.5, Apéndice K.
- `sources/coq-verification-table.md` (filas 134, 143, 154 [Observación 11 + toda la
  cadena LQ/retardo], 155 [11bis], 156 [Observación 10]).
- `sources/coupling-modification-exploration-2026-08-28.md` (§12 = la cautela sobre
  integrar K1 al paper, resuelta en la 19ª pasada; §14 = K2).
- `sources/project-roadmap-2026-08-28.md`.
- `sources/umbral-rapido-lento-cierre-regimen-saciado.md:330-331` (contraejemplo del campo
  libre).
- `coq/theories/SatiatedDelayLyapunovK1.v`, `coq/theories/SatiatedDelayLyapunovK2.v`.
- `TODOS.md` (entrada "20th-pass registry sync" = estado de la integración de K2).