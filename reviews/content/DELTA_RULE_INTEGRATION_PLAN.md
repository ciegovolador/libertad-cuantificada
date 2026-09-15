**Estado: Candidata A aplicada y verificada en `manuscript/paper.md`
(autorizada por el usuario, ver `sources/delta-rule-review-log.md` §25). Candidata B
sigue sin aplicar — recomendación de retener, no de rechazar (§ "Veredicto" abajo).
`NUCLEO.md` §12 y `MAPA_CONCEPTUAL.md` (+ `artifacts/mapa-conceptual.html` regenerado)
ya incorporaron las cuatro conexiones que califican para ellos — ver
`sources/delta-rule-review-log.md` §22 para el detalle.**

# Plan de incorporación — hilo delta-rule/DeltaNet/TTT → `manuscript/paper.md`

Fecha: 2026-07-17. Alcance: un hilo de investigación extenso (`sources/delta-rule-sequence-layers.md`
+ `sources/delta-rule-review-log.md`, §11–§24) evaluó ~20 conexiones candidatas entre
literatura reciente de modelos de secuencia (delta rule, Gated DeltaNet, OSDN, TTT) y el
paper. De esas, dos pasaron el proceso completo (creativo → rigor → Coq → revisión
independiente con Opus → verificación de citas) y están **cabales para incorporar** al
cuerpo del paper. El resto se evaluó y quedó correctamente en `sources/`/`NUCLEO.md`/el
mapa conceptual — no son candidatas de este plan.

## Veredicto

**Dos oraciones, dos ubicaciones, ningún resultado nuevo reclamado — pero recomendación
dividida entre las dos.** Ambas candidatas son punteros hacia adelante (Capa 2, sin nuevo
teorema), consistentes con la disciplina de §4.5.9 ("qué prueba esta sección, y qué no").
Ninguna reordena ni reemplaza contenido existente — sólo agregan una oración cada una.
Sin embargo, evaluadas por costo/valor y no sólo por rigor:

- **Candidata A: recomendada.** Barata, extiende directamente una lista de "brechas
  abiertas" que §4.5.7 ya declara en ese mismo lugar, sin dependencias frágiles.
- **Candidata B: recomendación de retener, no de rechazar.** Es material de apoyo para
  una lectura (Reina Roja/RSI) que el paper ya sostiene sin ella; depende de un preprint
  de arXiv de semanas de antigüedad para una adición especulativa; y esta zona específica
  (delta-rule↔H.12) ya causó una casi-incorporación fallida y una reversión en esta misma
  sesión. No es un juicio sobre su contenido — pasó el mismo proceso de rigor que A — es
  un juicio sobre si vale la pena el costo dado lo ya gastado en esta área.

El resto del hilo (delete/insertar, T→0/Levenshtein, difusión, giroscópico, ZKP,
alfabeto/secuencia infinitos) se evaluó y **no** califica para el cuerpo del paper —
detallado en "Fuera de alcance" abajo, con la razón específica de cada uno.

---

## 1. Candidata A — §4.5.7, puente de escala temporal

**Ubicación exacta**: `manuscript/paper.md`, final del párrafo "Interpretación de Lewin
preservada" en §4.5.7 (línea ~884, inmediatamente después de "...permanecen como
**problemas abiertos para el régimen no lineal**.").

**Texto final** (revisado por Opus independiente, wording corregido de "mismo umbral" a
"misma forma", citas verificadas contra arXiv directamente — ver
`sources/delta-rule-review-log.md` §11.6, §11.7):

> La capa rápida de este régimen tampoco es atómica: la equivalencia entre entrenamiento
> en tiempo de prueba y atención lineal (Liu et al., 2026) muestra que su desenrollado
> recurrente expone una escala temporal a nivel de token, gobernada por la misma forma de
> condición de contracción —radio espectral menor a uno— que este régimen ya prueba para
> el mapa de equilibrio rápido, un nivel más abajo (Zhou et al., 2026; Hatamizadeh, Choi y
> Kautz, 2026).

**Bibliografía a agregar** (3 entradas, arXiv verificado vía WebFetch directo, no
recordado): Liu, Elflein, Litany, Gojcic y Li (2026, arXiv:2602.21204); Zhou, Li, Liu,
Lin, Ge y Ye (2026, arXiv:2605.13473); Hatamizadeh, Choi y Kautz (2026, arXiv:2605.22791).
Inserción alfabética por apellido (acento-insensible, como el resto de Referencias),
renumeración secuencial de toda la lista — **script, no edición manual** (ver
`sources/delta-rule-review-log.md` §17 para el patrón de renumeración usado antes en esta
sesión, con verificación de huecos/duplicados post-inserción).

**Estado: aplicada** (paper.md:886, Referencias 1–118 renumeradas, huecos=0, tres citas
resueltas, sin referencias internas a `sources/` introducidas — ver
`sources/delta-rule-review-log.md` §25).

## 2. Candidata B — Apéndice H.12, material de apoyo

**Actualización 2026-07-23 (reabre la reevaluación):** el argumento central de esta
candidata —"la imagen recursiva vale sólo si el juego de reglas es potencial ($A=0$), y
se rompe en el modo rotacional Reina Roja ($A\neq0$)"— ahora tiene núcleo Coq propio,
independiente del preprint de arXiv que era el motivo de "retener": `coq/theories/PotentialRotationalSplit.v`
prueba que régimen potencial ($A=0$, simétrico) y régimen rotacional (autovalores
complejos, Def. 9) son mutuamente excluyentes (`potential_excludes_rotation`), y
`coq/theories/GibbsVariationalKL.v` prueba que la capa rápida siempre tiene potencial
(energía libre, `KL2_nonneg`). Contexto completo en `sources/kl-filter-sc.md` §7.
El juicio costo/valor original (depender de un preprint fresco) ya no aplica igual;
**reevaluar en la próxima pasada**, siguiendo el proceso.

**Cierre 2026-07-23:** el backbone está **completo sobre las entradas reales** del Jacobiano
LQ (Prop 8), no sólo el hecho matricial genérico: `coq/theories/LQPotentialRotational.v`
(`LQ_cycle_not_potential`) prueba que en el ciclo Reina-Roja exacto ($\mathrm{tr}J=0$) la
parte antisimétrica $A=-2/D\neq0$, así que el juego rotacional no tiene potencial y la
lectura recursiva "atención un piso arriba" se rompe ahí — demostrado, verificado. La
Candidata B ya no depende de nada externo para su afirmación central.

**Ubicación exacta**: `manuscript/paper.md`, Apéndice H.12, al final del párrafo principal
(línea ~2379), como oración adicional — no toca el párrafo "Falta para ser resultado" ni
ninguno de los tres puntos ya numerados ahí.

**Texto final** (verificado directamente contra Proposición 7, incluida la precisión de
"entorno" vs. punto — ver `sources/delta-rule-review-log.md` §13):

> Un piso más arriba, la equivalencia TTT–atención-lineal (Liu et al., 2026,
> arXiv:2602.21204), que prueba que un paso de gradiente de bucle interno es exactamente
> un operador de atención lineal, sólo se aplica al desenrollado del propio juego lento
> $\dot\theta=-\bar g(\theta)$ cuando éste es un descenso de gradiente genuino, esto es
> cuando su parte antisimétrica se anula en un entorno del estacionario ($A\equiv0$, juego
> potencial/cooperativo, con $S_J$ como Hessiano de un potencial: Proposición 7(iii) más el
> lema de Poincaré); en el régimen Reina Roja de reglas ($A\neq0$, Definición 9)
> —precisamente uno de los dos modos de fallo de RSI que este apéndice ya aísla— la parte
> rotacional no es el gradiente de ningún escalar y la lectura de "la auto-mejora es otra
> capa de atención un piso más arriba" se rompe exactamente ahí. La imagen recursiva vale,
> pues, condicionalmente: sólo si el juego de reglas es potencial, y falla en el modo
> rotacional que este apéndice ya diagnostica sin remedio.

**Bibliografía**: reusa la cita de Liu et al. (2026) de la Candidata A — si ambas se
aplican en la misma pasada, una sola entrada de bibliografía cubre las dos.

**Riesgo**: bajo-medio. Reemplaza una candidata anterior (narrowing de la brecha (i) de
H.12) que fue **retirada** por sobregeneralizar y citar una identidad de producto
("KDA = Gated DeltaNet-2") que resultó ser incorrecta. Esta candidata B es estructuralmente
distinta — no toca la brecha (i), sólo agrega apoyo a la lectura de Reina Roja ya
existente — y no depende de esa identidad retirada en absoluto. Antes de aplicar, grep
rápido para confirmar que ningún trozo de la candidata retirada sobrevivió por error.

## 3. Orden de ejecución recomendado, si el usuario autoriza

**Camino recomendado: sólo A.**

1. Aplicar Candidata A (§4.5.7) + sus 3 referencias (Liu, Zhou, Hatamizadeh-Choi-Kautz),
   renumerar Referencias con script (no a mano), verificar huecos/duplicados.
2. Verificación final: `grep -c` de las tres nuevas citas para confirmar que cada una
   aparece exactamente donde se espera (cuerpo + Referencias, sin huérfanas).
3. **No** regenerar el PDF (`analysis/build_pdf.py`) salvo pedido explícito, por
   convención de `CLAUDE.md`.

**Si además se quiere completitud (Candidata B), agregar entre los pasos 1 y 2:**

1b. Aplicar Candidata B (H.12), reusando la referencia de Liu et al. (2026) ya agregada
    en el paso 1 — no agrega una entrada nueva de bibliografía. Antes de aplicar, `grep`
    rápido para confirmar que ningún trozo de la candidata retirada anteriormente
    ("KDA = Gated DeltaNet-2", brecha (i) de H.12) sobrevivió por error en ningún archivo.

---

## Fuera de alcance (evaluado, no calificado todavía)

Cada uno de estos fue considerado y evaluado con el mismo rigor que A/B, y la razón por
la que **no** entra en este plan es específica, no genérica:

- **Delete/insertar (§7.2, dos lecturas)** — sigue siendo material de `sources/`, no una
  afirmación sobre el paper; no hay ningún enunciado del cuerpo al que agregar un puntero.
- **Puente `T→0`/Levenshtein (§8.4)** — la reclamación correcta ("mismo operador, no misma
  recursión") es más débil que lo que valdría la pena agregar como oración nueva; el
  ancla real ya existe en el Corolario de H.9′ (paper.md:2234-2241) y no necesita una
  oración adicional.
- **Puntada de difusión (§8.3)** — resultó ser **ya parte del paper** (Apéndice C,
  líneas 1466-1484); no hay nada que incorporar, el hallazgo fue una falsa alarma de
  novedad corregida en `sources/delta-rule-review-log.md` §23.
- **Estabilización giroscópica ↔ `A=0`** — conexión real entre dos resultados ya
  publicados (Prop. 13 y el material delta-rule), pero es una nota de `sources/`/mapa
  conceptual, no una oración que el cuerpo del paper necesite — ya vive en
  `MAPA_CONCEPTUAL.md`.
- **Literatura de alfabeto/secuencia infinitos** — la conexión formal con Definición
  6/H.9 **ya se hizo y se cerró** (`sources/delta-rule-review-log.md` §24,
  Coq-verificado en `LevenshteinHammingBound.v`), pero el resultado es una limitación
  honesta, no una extensión: la pseudo-métrica de Feldman es **exactamente cero** entre
  cualquier par de configuraciones de soporte finito, así que no responde la pregunta
  que H.9/F.4 realmente hacen (distancia a un patrón de comparación *fijo*) — responde
  una pregunta distinta (densidad asintótica entre dos objetos genuinamente no acotados).
  No hay ninguna oración positiva que agregar al paper desde este resultado; es
  información de alcance, correctamente resuelta y archivada en `sources/`.

Si alguno de los demás ítems madura en una sesión futura, seguir el mismo proceso
documentado en `.claude/skills/source-integration/SKILL.md` antes de agregarlo a este
plan.
