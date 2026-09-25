src: acción sobre reviews/deep-review-integrated-findings-2026-08-24.md (Claude Code, sesión 2026-08-24)
title: Plan de acción para el deep review integrado — con dos correcciones de estado
  encontradas al verificar, no al confiar
o/: Claude Code

# Contexto

`reviews/deep-review-integrated-findings-2026-08-24.md` (458 líneas, "SELECTIVE EXPANSION")
propone 18 ediciones priorizadas sobre `manuscript/paper.md`, en tres niveles que el
propio review nombra **P0/P1/P2** (bloqueantes de coherencia / alto apalancamiento /
pulido — las etiquetas se conservan abajo porque son las del documento original, pero
quedan definidas aquí mismo, no dependen de tenerlo abierto), más **4 decisiones
estratégicas que el review nombra D1-D4**: **D1** = cuánto unificar los dos ejes de
relajación (núcleo *softmax*→lineal, cableado aditivo→amortiguado) en una sección nueva;
**D2** = qué tan explícito ser sobre la inestabilidad de la recursión aditiva original;
**D3** = si formalizar en Coq, dimensión general, la convergencia del cableado
amortiguado; **D4** = alcance del pase de limpieza de notación. Este documento las
convierte en un plan accionable, PERO antes de eso corrige dos afirmaciones del review que
no sobrevivieron verificación directa contra el estado real del repo — el review es un
insumo, no una fuente de verdad, y confiar en sus citas de archivo sin abrirlas ya causó
un overclaim real esta sesión (ver Corrección 1).

# Corrección 1 (crítica): P1#7 / D1 citan un archivo que no existe como se describe

El review afirma (§2.3, §6): `LinearAttention.v` tiene una "formalización completa,
jsCoq-verificada" del régimen linealizado, con Theorem 1 volviéndose incondicional
(tabla de 10 filas: H1 teorema, H4 teorema, S_J≻0 checkable, etc.), y recomienda
promoverlo a "Teorema 1'" en el cuerpo del paper.

**Verificado esta sesión (fork dedicado, leyó el archivo completo, no confió en la cita):**
`coq/theories/LinearAttention.v` tiene ~30 líneas — definiciones básicas y un
`Axiom phi_deriv : True` (un axioma vacío, no-op). NINGUNO de los teoremas que la tabla
de §2.3 del review lista (ρ(A)<1 checkable, H4 teorema, S_J≻0 checkable, Prop 8 exacto)
existe en ese archivo. El review describe trabajo que no se hizo.

**Consecuencia para el plan**: P1#7 queda EXCLUIDO de este plan tal como está. D1 (la
decisión de "unificación completa") NO puede incluir "Teorema 1' promovido" como parte
de la Opción A recomendada por el review — esa pieza necesitaría primero construirse en
Coq (sería un proyecto nuevo, no una promoción de texto). Las partes de D1 que SÍ tienen
respaldo real (P0#3, P1#8, el eje de *wiring*) siguen en pie.

# Corrección 2 (actualiza el estado, no invalida nada): D3 ya está mayormente cerrado

El review (§7, D3) pide: "formalizar la convergencia Opial del *damped wiring* en
dimensión general — `AttentionNonExpansive.v` sólo tiene N=2, hace falta d,R general".
Estimaba "~1-2 días humano / 1 hora CC", Completeness 8/10.

**Estado real, 2026-08-24 (mismo día, después de escrito el review, en esta misma
sesión)**: tres archivos Coq nuevos cierran exactamente esto:
- `coq/theories/AttentionNonExpansiveGeneralDim.v` — cota de no-expansividad, dimensión
  `d` y regiones `m` generales, portada de mathcomm nativo a WASM `Coq.Reals`.
- `coq/theories/DampedWiringKMConvergence.v` — el teorema ensamblado
  `damped_wiring_km_convergence`: existencia (Brouwer) + convergencia KM (Opial) para el
  régimen amortiguado, dimensión general, condicionado al umbral algebraico sobre `T`.
- `coq/theories/JacobianSegmentIntegralBound.v` — cierra el paso TVM/integral-de-segmento
  que hubiera quedado como hipótesis citada (`jacobian_bound_implies_nonexpansive`),
  probándolo en vez de importarlo.

Los tres: 0 `Admitted`, `coqc` nativo código 0, `./coq/check.sh` código 0.

**Lo que SIGUE abierto de D3** (para no sobre-corregir en la dirección contraria):
1. Sólo la forma ABSTRACTA del umbral está portada (`bq` genérico vía `opnorm2_le d Wq bq`);
   falta portar `attention_nonexpansive_paper` — el umbral LITERAL del paper con
   `Wq,Wk,Wv,R_E` concretos (mismo tamaño de trabajo que lo ya hecho, no iniciado).
2. `nonexpansive_from_jacobian_bound` (el cierre TVM) necesita un Jacobiano CONCRETO de
   la atención *softmax* para aplicarse — diferenciar la *softmax* en sí sigue sin
   mecanizar, el mismo hueco que el propio review ya reconoce en otro lado (§2.1: "la
   derivación de esa fórmula... NO se mecaniza").
3. Brouwer y Opial mismos siguen citados como hipótesis (topología general / análisis
   funcional, fuera de alcance de este toolchain `Coq.Reals`-only) — el review ya sabía
   esto, sigue siendo cierto.

**Consecuencia para el plan**: D3 pasa de "decisión pendiente, ¿vale la pena el costo?"
a "mayormente hecho, con dos piezas concretas y acotadas restantes". El §6.4/tabla de
verificación puede citar esto de forma honesta AHORA, sin necesitar más trabajo de Coq
para la fila del régimen amortiguado en su forma abstracta.

# Plan de acción priorizado

## Fase 0 — Antes de tocar `paper.md` (requiere tu aprobación explícita, regla del proyecto)

Ninguna edición de `paper.md` se ejecuta sin pedir primero. Lo que sigue es la
PROPUESTA, no una ejecución.

## P0 — Bloqueantes de coherencia (6 ítems) — EJECUTADO 2026-08-25

**Antes de editar nada, se verificó cada ítem contra el texto real de `paper.md` (no contra
la descripción del review) vía un fork dedicado, después re-verificado a mano en los puntos
de mayor riesgo. Resultado: 4 de los 6 ítems eran ya sea no-ops (el texto ya decía lo que
el review pedía) o directamente incorrectos de aplicar (habrían introducido una afirmación
falsa). Sólo 2 fixes reales sobrevivieron la verificación — se aplicaron, nada más.**

| # | Edit propuesto por el review | Resultado de la verificación | Acción |
|---|------|---------------------------|--------|
| 1 | Reemplazar Obs 9 por el criterio general `Cov_w(V,C)<0` | **Ya presente** — `paper.md:3210-3220` ya declara el criterio general-$R$ con el mismo alcance honesto que `FluctuationDissipation.v` prueba (sólo estabilidad local, no existencia/global) | Ninguna — sería un no-op |
| 2 | Añadir *damped wiring* como 4ta fila en la taxonomía de la estabilidad rápida | **Ya presente** — Apéndice K.3 (`paper.md:2528` en adelante) ya tiene el Lema de Krasnoselskii-Mann completo, dimensión general, Brouwer/Opial citados, párrafo de honestidad sobre qué se relaja/gana | Ninguna — sería un no-op |
| 3 | Sección unificada "Dos Ejes de Relajación" | **Diferido** — decisión explícita del usuario (D1): esperar a que el eje *core* (atención lineal) esté realmente respaldado en Coq antes de escribir esta sección | Diferido, no ejecutado |
| 4 | Reconciliar §6.4 ↔ `sources/coq-verification-table.md` | **2 discrepancias reales encontradas**: (a) conteo de teorías WASM obsoleto (69/16229 → real 72/17054); (b) Apéndice K.3 no tenía entrada propia en el párrafo **◐** de §6.4 pese a que el resto de la sección sí describe su estatus Coq detalladamente | **Aplicado** — ambos fixes en `paper.md:1109` y `paper.md:1132-1137` |
| 5 | Unificar sistemas de badges (⊢/◐/∅, un solo legend) | **Ya presente** — Apéndice E.3 y §6.4 ya se advierten mutuamente ("mismo glifo, sistema distinto") en ambas direcciones | Ninguna — sería un no-op |
| 6 | Marcar Prop 13(iv) como ◐ en prosa | **Cita obsoleta del review** — ese contenido es ahora Proposición 14 (no 13) tras una renumeración anterior, y Proposición 14(iv) está **cerrada por completo** desde 2026-08-24 (§6.4 ya lo dice). Aplicar este fix habría sido introducir una afirmación FALSA (marcar como sin probar algo que sí está probado) | **Rechazado explícitamente** — habría violado "no overclaim / no introducir algo sin probar" en la dirección contraria |

**Nota sobre #3**: el review pedía combinar AMBOS ejes con pesos iguales de confianza.
Dado la Corrección 1, esta sección debe presentarse como **un eje sólido (wiring) + un
eje que todavía es sólo la promesa de la Definición 1's núcleo softmax intacto** — no
como dos resultados igualmente maduros. Decisión tuya: ¿construir primero
`LinearAttention.v` de verdad, o escribir la sección con el eje *core* marcado
explícitamente ◐/pendiente?

## P1 — Alto apalancamiento (4 de los 5 ítems originales; #7 excluido)

| # | Edit | Ubicación | Estado |
|---|------|-----------|--------|
| 8 | Narrativa `Cov_w(V,C)` como generador (FD → estabilidad → no-expansividad → Brouwer → Opial) | §4 | ⊢ cadena completa ahora existe en Coq, general-`d`, no sólo N=2 — la propia proximidad de K.2/K.3 y sus referencias cruzadas explícitas ("el segundo eje") ya cumplen este rol en el texto; ver #9 abajo, INTEGRADO junto con este mismo hallazgo |
| 9 | Caja de contraste bivector continuo vs discreto | Apéndice L / §4.3 | **⊢ INTEGRADO 2026-08-28** — recuadro añadido en Apéndice L justo después de Proposición 14, más un puente de 4 líneas al inicio de K.2 nombrando explícitamente los "dos ejes de relajación" (cerrando también #8 de facto, sin necesitar una sección §4.5.x nueva y separada — habría duplicado lo que K.2/K.3 ya dicen). Coq: `BivectorDiscreteSchurCohn.v`, verificado `check.sh` código 0, registrado en `TEST_SUMMARY.md`/`coq-verification-table.md` |
| 10 | Retractar motivación de *rank collapse* | §2.3, §4.5.7 | **No aplica, verificado 2026-08-28** — `paper.md` nunca invocó *rank collapse* como motivación de la conexión residual (grep limpio); no hay nada que retractar |
| 11 | Tabla "Qué prueba cada resultado realmente" | §5 o Apéndice | **Evaluado y NO añadido, 2026-08-28** — §5 ya cumple esta función como prosa organizada con "Prescripción" explícita por ítem abierto; una tabla redundante iría contra la propia voz del documento (SOLID/DRY) en vez de ayudarla |
| ~~7~~ | ~~Promover atención lineal a "Teorema 1'"~~ | — | **EXCLUIDO — ver Corrección 1** |

## P2 — Pulido (7 ítems, todos triviales/mecánicos según el propio review)

Sin cambios respecto al review — ninguno depende de las correcciones de arriba.
Notación (κ, Λ, ρ, T, m, e₂), más los 5 fixes triviales de renumeración/cuantificadores.

# Decisiones estratégicas que necesito de ti (D1-D4, actualizadas)

- **D1 (alcance de la unificación de los dos ejes) — DECIDIDO 2026-08-24, opción B**:
  escribir la sección §4.5.x YA, con el eje *wiring* presentado como cerrado (respaldo
  Coq general-`d` real) y el eje *core* (atención lineal) explícitamente marcado ◐/
  pendiente — sin esperar a construir `LinearAttention.v` de verdad primero. Exacto,
  extensible cuando ese Coq exista.
- **D2 (honestidad sobre la inestabilidad de la recursión aditiva)**: el review pide una
  tabla 2×2 explícita en §5 declarando que la Definición 1 tal como está (aditiva+softmax)
  es inestable en el caso trabajado. Sin cambios de mi parte — sigue pareciendo la única
  opción consistente con "trazada sin ambigüedad" que el propio paper promete.
- **D3 (formalización Coq)**: mayormente resuelto por hoy (Corrección 2). Decisión que
  queda: ¿vale la pena portar `attention_nonexpansive_paper` (el umbral literal, tamaño de
  trabajo similar a hoy) ahora, o queda para después de decidir D1?
- **D4 (limpieza de notación)**: sin cambios — un pase en Apéndice L + tabla de Apéndice A,
  bajo esfuerzo, alto valor para el lector.

# Qué NO se toca

Igual que el propio review declara fuera de alcance: la estabilidad rápida —el umbral rápido-lento, la
estabilidad global de la capa rápida— para el campo libre softmax
(abierto y falso en bola abierta, ya declarado así); cambiar la Definición 1 al *wiring*
amortiguado (cambiaría el objeto central del framework); nuevos teoremas matemáticos más
allá de lo ya derivado. Tampoco se toca `review/`, `artifacts/web/embed/index.html`,
`TourEngine.js` (regla vigente, pertenecen a una sesión concurrente de Claude Science).
