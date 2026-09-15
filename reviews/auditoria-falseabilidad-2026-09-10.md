# Auditoría de falseabilidad y contradicciones — 2026-09-10

**Alcance.** Partir de la pregunta *"¿qué cosas del paper son falseables? ¿qué puedo
escribir como demostración de que esto funciona o no? si no es falseable no es ciencia"*,
y de paso arrestar dos contradicciones paper↔Coq encontradas en el recorrido. Este es el
resumen del trabajo de esta sesión y la respuesta a esa pregunta.

**Resultado en una línea.** El paper declara razonablemente bien qué dice y qué no
("Alcance honesto" está escrito en varias cabeceras), pero en la línea del retardo LQ dice
**menos** de lo que está mecanizado (contradice su propia tabla y su propio NUCLEO), y su
única predicción explícitamente falsable —la ley de escala H.4— dice literalmente *"No
verificado contra ningún sistema real aquí."* La respuesta a la pregunta de falseabilidad
es: escribir los experimentos que la prueban.

---

## 1. Contradicciones confirmadas (paper ↔ Coq ↔ NUCLEO)

Pista original: "TODO k≥1 para el decremento de Lyapunov y presupuesto telescopado, pero
'definitud V_k≥0 sólo probada para k=1'". Se resolvió en dos contradicciones reales más una
dangling pointer. Origen común: el commit `8513bd8` (2026-09-05, "guardas: cerrar la causa
raiz") reescribió la fila de K.13 poniendo "sólo para $k=1$" mientras la tabla ganaba filas
que decían "los archivos $k=1$ y $k=2$ la prueban".

### A. Paper sub-declara su verificación de definitud (L4186–88)

Paper.md, párrafo K.13 (L4168–4190):

> "…la definitud $V_k\ge0$— … sólo está probada para $k=1$."

Pero:
- `SatiatedDelayLyapunovK2.v` prueba `lyapunov_two_lower_nonneg` (L130) **y**
  `delay_map_lyapunov_energy_budget2` (L197) — definitud **y** presupuesto
  incondicional para $k=2$.
- NUCLEO.md L107: "k=1 y k=2".
- Tabla L152: "los archivos $k=1$ y $k=2$ la prueban".

Lo único específico de $k=1$ es la **contracción en dos pasos**
(`delay_map_lyapunov_two_step_contraction`, K1.v L249) — una propiedad de convergencia
adicional, no de definitud. Dirección del error: el paper sub-declara (seguro, pero
desactualizado). Introducido en `8513bd8`.

### B. La tabla dice "no integrado al paper" que sí está integrado (L152)

`sources/coq-verification-table.md` L152 (`DelayLyapunovGeneralKClosed.v`):

> "no está integrado al paper … integración narrativa pendiente".

Pero el mismo commit `8513bd8` **escribió** la integración en el paper (K.13, L4185–86:
"el decremento exacto y el presupuesto telescopado están mecanizados en forma cerrada para
**todo** $k\ge1$"), y NUCLEO L107 dice "Toda la línea de retardo LQ está integrada al
paper … Cerrado 2026-09-05". La fila es stale en la dirección conservadora.

### C. Pointer colgante: "(Verificación mecánica: §6.4.)"

K.13 termina con ese puntero (L4190), pero §6.4 (L1258–1340) **no tiene fila de retardo**;
NUCLEO promete una "nota §6.4" que no está en la sección. La fila "Observaciones 11, 11bis"
menciona los tres eslabones importados, no el retardo.

### No-contradicción (descartada)

`wc -l` vs conteo del paper: 32158 vs 32162. No es un desajuste: 4 archivos terminan sin
newline final (SatiatedDelayLyapunovK1.v, SatiatedDelayLyapunovK2.v,
SatiatedDelayedCouplingLQ.v, SatiatedDelayedGeneralK.v), y Python `splitlines()` no cuenta
la última línea si no hay `\n`. Verificado por conteo manual del diff. El paper no está
equivocado.

### Arreglos propuestos (una línea cada uno)

1. **A**: en L4186–88, "sólo está probada para $k=1$" → "está probada para $k=1$ y $k=2$
   (la contracción en dos pasos, en cambio, sólo $k=1$)".
2. **B**: en la tabla L152, quitar "no está integrado al paper / integración narrativa
   pendiente" — ya está integrado (commit `8513bd8`, NUCLEO L107).

No aplicados: paper.md quedó en read-only por el ciclo previo de punch-list; la orden de
esta sesión fue persistir la revisión. Aplicar requiere go.

---

## 2. Falseabilidad: qué dice el paper y qué se puede escribir

### 2.1 La única predicción explícitamente falsable: H.4 / Corolario 2

Paper.md L2464–71 (el claim más importante de la sesión):

> "el Corolario 2 ($\omega^2(1-\mathrm{sgn}(\alpha_{\text{fast}}\beta_{\text{fast}})\rho^2)=2$)
> predice una **ley de escala falsable** para cualquier sistema de dos agentes que aprende
> en dos escalas de tiempo (RL multiagente con actor rápido y meta-aprendizaje lento; GAN
> con pasos de discriminador/generador desbalanceados): la frecuencia del ciclo lento
> debería **divergir** como $(1-\rho^2)^{-1/2}$ … No verificado contra ningún sistema real aquí."

Este es el experimento a escribir, tal cual:

- **Instrumento**: un sistema de dos agentes entrenando en dos escalas (p.ej. un GAN con
  pasos de disc/gen desbalanceados, o RL actor-crítico), con radio espectral $\rho$ de la
  capa rápida controlable.
- **Diseño**: barrido en $\rho\to 1$; medir la frecuencia del ciclo lento $\omega(\rho)$.
- **Veredicto falsable**: ajustar a $\omega \propto (1-\rho^2)^{-1/2}$ (período $\propto
  (1-\rho^2)^{1/2}$). Si el exponente no es el previsto o no hay divergencia, H.4 queda
  refutada en esa instancia — que es **el** contenido científico del paper según su propia
  lectura ("El resultado es el marco, no los teoremas").
- **Nota de honestidad a respetar**: el Corolario 2 está probado sobre el caso LQ bilateral;
  la instancia *softmax* no es LQ. Refutar la ley en un GAN real refuta la **predicción**,
  no el corolario — y eso es exactamente la distinción que el paper pide mantener.

### 2.2 Falsedades ya establecidas por el propio paper (refutaciones internas)

§6.1 (L1070–1135) lista cuatro negativos. Estos ya son "ciencia": hipótesis del marco que
el marco mismo refuta.

1. **(H1) falsa para la recursión canónica $R=2$ sin amortiguación** (Observación 7) — y en
   toda una **bola** de parámetros (Observación 8).
2. **Proposición 14(v)**: la norma del bivector no decide estabilidad más allá de $m=2$.
3. **La mitad lenta de (H4) es falsa** para *softmax* libre: la energía libre no está
   acotada inferiormente (`FreeEnergyUnboundedBelow.v`, dos logits, rayo de escala); sin
   minimizador. El *weight decay* la rescata (`regularized_energy_coercive`).

Cada uno es un punto de contacto con la realidad del marco (p.ej. la Observación 7 es
numéricamente reproducible: existe un barrido de 720 combinaciones de parámetros, L813–816).

### 2.3 Afirmaciones con lectura falsable en el rango "instancia real" (no ⊦)

| Afirmación (paper) | Mecanización | Lectura falsable |
|---|---|---|
| El retardo "sólo enlentece, nunca desestabiliza" (K.13, LQ reducción) | ⊦ en LQ de un solo canal | **¿Sigue valiendo en la instancia *softmax* general?** No probado. Si un barrido numérico del juego saciado con retardo $k\ge1$ muestra Hopf/escape, el traslado falla. Este es uno de los falsables más asequibles y más faltos de ver. |
| Banda de acuerdo: el nivel $c$ del punto fijo se sostiene iff $\lvert c\rvert<\lvert\bar e\rvert(1-\lvert 1-\lambda'\rvert)/\eta$ (techo de acuerdo) | Coq (AgreementCeiling) | Entrenar dos predictores acoplados con $\eta,\lambda',\bar e$ conocidos y medir si el acuerdo efectivo respeta la banda o la cruza. |
| Auto-destilación colapsa la banda: con $\lambda'=1$ (EMA), sólo $c=0$ sobrevive y el estado colapsa a $p=0$ | Coq | Entrenar con EMA puro: el acuerdo debe ir a 0. Si persiste un acuerdo no nulo, la afirmación falla en la instancia. |
| $W_v$ no lo mueve la percepción (Observación 5): la estabilidad queda fijada en la inicialización | ⊦ en la reducción | En un entrenamiento real de dos escalas, medir el drift de $W_v$ bajo el flujo lento. La lectura fuerte ("ningún entrenamiento mueve el criterio de estabilidad") es falsable empíricamente aunque la mecánica esté probada en el modelo reducido. |
| Barridos λ'/μ' (L2700–2763): $\lvert\lambda\rvert_{\text{med}} = \lambda'-\mu'$, frontera exacta en $\lambda'=\mu'$ | demostración numérica (14 filas, 13 configs, desvío ≤0.0021) | Ya hecho, con "Alcance honesto" explícito (L2765–2772): el instrumento está construido para realizarla. No es un hallazgo sorpresivo — su valor es ser la primera instancia *softmax* real con dos jugadores entrenados donde la cantidad se lee de un punto fijo genuino. |
| GoL = atención en $T\to 0$ con claves one-hot (Proposición 1) | Coq | Identidad, no falsable en sí. Su *uso* (life2vec, Zhai et al.) sí tiene cláusulas comprobables (ver §2.5). |

### 2.4 Lo que NO es falsable (y no debería venderse como tal)

- **Los ⊦ de Coq**: identidades entre cantidades definidas. No son ciencia empírica; son
  verificación. Su contenido científico está en la **aplicación** (si la instancia real
  cumple las hipótesis del modelo). El paper hace esto bien — la distinción
  ⊦/◐/∅ en §6.4 es exactamente "qué está probado, qué se importa, qué falta".
- **"El resultado es el marco, no los teoremas"** (Resumen): marco = objeto interpretativo.
  Falsable sólo vía sus predicciones concretas (2.1–2.3).
- **Algún claim de §4.4 sobre libertad** es una lectura ("una lectura, no una derivación")
  — el paper lo marca expresamente.

### 2.5 Cláusulas de contacto externo (ya delimitadas, no sobre-vendidas)

- **life2vec**: el paper **ya no** afirma que life2vec sea el modelo — exactamente al
  revés: precisa que es *encoder* BERT, preentrenado con masking/predicción de orden, **no**
  autoregresivo, y que la mortalidad es *fine-tuning* downstream, no objetivo generativo
  (L677–690). Ese contraste es comprobable contra el paper de Savcisens et al. (2024).
- **Zhai et al. (2023)**: colapso de entropía de atención desestabiliza el entrenamiento —
  evidencia externa citada con su salvedad de que los marcos de medición difieren.

---

## 3. Qué escribir como demostración (en orden de valor científico)

1. **`analysis/test_h4_scaling_law.py`** (el flagship): dos-agentes a dos escalas con $\rho$
   barrido hasta el borde; medir $\omega(\rho)$; ajuste contra $(1-\rho^2)^{-1/2}$. Definir
   veredicto a priori (banda de exponente + magnitud). Refuta/confirma la **única**
   predicción numérica del paper.
2. **`analysis/test_delay_general_softmax.py`**: retardo $k=1,2,3$ en el juego *softmax*
   saciado de dos jugadores; buscar Hopf/escape. Si aparece, ~el traslado "retardo nunca
   desestabiliza" del LQ a la instancia general es falso; si no, es evidencia numérica a
   favor del traslado (que sigue ∅ en Coq).
3. **`analysis/test_band_ceiling.py`** y **`analysis/test_selfdistill_collapse.py`**: las
   dos afirmaciones de §2.3 con predicción cuantitativa exacta, ambas con veredicto
   binario.
4. **`analysis/test_wv_invariance.py`**: drift de $W_v$ bajo flujo lento real — prueba la
   lectura falsable de la Observación 5.
5. **Reproducciones**: Observación 7 ($R=2$ sin damping) y el barrido 720 — alineables con
   `ca_bridge_sweep.py`/`analysis/run_sweep.py` existentes.

Todo instrumento nuevo debe respetar la disciplina del proyecto: regenerable desde
`analysis/` + `data/`, sin valores recordados, veredicto definido a priori, y "Alcance
honesto" si el instrumento está construido para la predicción (como ya hace L2765).

---

## 4. Veredicto sobre "¿esto es ciencia?"

Sí, en la medida en que ya hay (i) una predicción numérica explícita y falsable con su
caveat de "no verificado", (ii) cuatro refutaciones internas de hipótesis propias, y (iii)
cláusulas de contacto externo delimitadas con precisión. El hueco no es de honestidad sino
de **ejecución**: falta escribir los experimentos 1 y 2, que son los únicos capaces de
poner el marco en riesgo. La biblioteca de simulaciones en `analysis/` está a medio camino:
los barridos λ'/μ' ya existen; el salto es de "barrido que ilustra una identidad" a
"medición que puede refutar una predicción".

**Estado**: revisión persiste en este archivo. Contradicciones A/B listas para arreglo de
una línea; C (pointer §6.4) pide o bien añadir la fila/nota de retardo a §6.4 o quitar el
puntero. Pendientes de go sobre `manuscript/paper.md` y `sources/coq-verification-table.md`.