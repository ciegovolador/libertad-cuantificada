src: síntesis (destilada; "ClifforNet", su tabla comparativa y el reclamo O(N) se descartan)
title: Álgebra de Clifford — una valencia multivector con término de conflicto (parcialmente construido; ver §4)
o/: Claude Code

# Clifford / álgebra geométrica: la valencia que no descarta el conflicto

**Actualizado 2026-07-09.** §1–§3 son la nota original (trabajo futuro, sin desarrollar).
§4 cierra —parcialmente— dos de los tres frentes que §2 dejaba abiertos: el paper
(`manuscript/paper.md`, Apéndice L) ahora prueba que el término bivector es, salvo
isomorfismo, la parte antisimétrica `A` del Jacobiano del juego de reglas (§4.5.5), y que
se anula idénticamente en el límite de autómata celular (Proposición 5). Sigue sin
desarrollarse: una dinámica que use el grado 2 como variable activa, o una arquitectura
tipo GATr que reemplace la atención del cuerpo del paper (ver §4, "qué sigue sin cerrar").

## 1. La identidad de grado 0: real pero trivial

El producto geométrico de dos vectores es `ab = a·b + a∧b` (parte simétrica escalar + parte
antisimétrica bivector). Proyectando al grado 0: `⟨q k⟩₀ = q·k`. Es decir: el `QKᵀ` de la
atención estándar es la componente escalar del producto geométrico.

Esto es **cierto y trivial**: re-etiqueta el producto punto. **No** refuerza la Observación 1
del paper (la identidad exacta conducta = atención; antes "Prop. 1"); escribir `α = ⟨N C⟩₀`
no gana ningún teorema. La fuente cruda lo vendía como subsunción profunda; no lo es.

## 2. La dirección genuina: el conflicto que `α` descarta

La valencia escalar `α = ⟨N,C⟩` retiene solo el **alineamiento** entre necesidad y
condición. El término cuña `N∧C` (bivector) es el plano orientado entre ambas: la parte de
la relación necesidad–condición que **no** es alineamiento — el **"conflicto"**, con
orientación, que el escalar tira. Una **valencia multivector**

    α_mv = ⟨N,C⟩ + N∧C

llevaría los dos términos. Lectura de campo: una valencia de Lewin con *dirección de
desacuerdo*, no solo signo y magnitud.

Estatus: **lenguaje de modelado a nivel del modelo** (agnóstico de implementación). Su
promesa plausible es simplificar la manipulación simbólica de la teoría —qué se conserva,
qué rota, qué conmuta—, no eficiencia ni superioridad empírica. Nada de esto está
desarrollado.

## 3. Trabajo real en el área (lo citable)

- **GATr** — Brehmer, de Haan, Behrends y Cohen (2023), *Geometric Algebra Transformer*,
  NeurIPS 2023, arXiv:2305.18415: atención sobre multivectores del álgebra geométrica
  proyectiva, equivariante E(3).
- **Clifford Group Equivariant Neural Networks** — Ruhe, Brandstetter y Forré (2023),
  NeurIPS 2023, arXiv:2305.11141: capas equivariantes construidas sobre el grupo de
  Clifford, respetando la graduación multivector y el producto geométrico.

Ambos muestran que redes/atención sobre multivectores existen y son sólidas; resuelven
**geometría** (equivariancia), no nuestra semántica `S/C`. La transferencia es exactamente
el trabajo futuro.

## 4. Lo que se cerró: el bivector es `A`, y se anula en `T→0`

Dos resultados nuevos, elementales, en `manuscript/paper.md` Apéndice L (Definición 10,
Lema 3, Corolario 2, Proposición 9). No se repiten las demostraciones acá — sólo el
enunciado y qué queda pendiente.

**(a) `A` es un bivector (Lema 3, Corolario 2).** El isomorfismo estándar de álgebra
geométrica entre bivectores y matrices antisimétricas —`Λ²(ℝᵐ) ≅ 𝔰𝔬(m)`, vía el producto
conmutador `ι(B)v = ½(Bv - vB)`— identifica la parte antisimétrica `A` de `J = S_J + A`
(descomposición de Bendixson, Proposición 7 del paper, §4.5.5) con un único bivector
`B_A ∈ Λ²(Θ)`. En el caso lineal-cuadrático (Proposición 8(v)), `B_A = -((2+c₀-a₀)/2D)·e₁e₂`.
Es decir: la parte "rotacional/adversarial" del juego de reglas —lo que hace que la
"Reina Roja de reglas" (Definición 9) sea rotación y no silla— **es**, salvo ese
isomorfismo estándar, un bivector, no sólo una imagen sugestiva. Esto conecta directamente
con el §2 de esta nota: el `N∧C` que la valencia escalar descarta y el `A` que Bendixson ya
separaba en el paper son el mismo tipo de objeto en dos escalas distintas del marco (rápida:
valencia; lenta: Jacobiano del juego).

**(b) El bivector se anula en el puente AC↔atención (Proposición 9).** Con la valencia
generalizada a multivector (`α_mv = ⟨N,C⟩ + N∧C`, Definición 10 del paper), el término
`N∧C` se anula idénticamente en el vecindario acertado de la Proposición 5 (`a∧a=0` para
cualquier vector `a`, en particular para `a` = la clave one-hot acertada). El puente exacto
AC↔atención a `T→0` no se mueve al generalizar: vive enteramente en grado 0.

**Qué sigue sin cerrar.** (a) y (b) son álgebra elemental —isomorfismos y cancelaciones
exactas—, no una arquitectura ni un mecanismo nuevo. Lo que §2 pedía y sigue abierto: una
**dinámica** que use el grado 2 como variable activa (no sólo como reinterpretación de algo
que ya estaba ahí), y la transferencia real de GATr/Clifford Group Equivariant Networks
(§3) a la semántica `S/C` de este proyecto —siguen resolviendo geometría, no esa semántica—.
Dos hilos concretos de `clifford.md` (la fuente cruda de esta nota) siguen sin destilar,
señalados ahí explícitamente para no perderlos: **(i)** el operador de reversión `k̃`
(`M_ij = q_i k̃_j`, el análogo de la transpuesta en Clifford) es el producto correcto para
multivectores generales, no el producto geométrico plano que usa el Apéndice L — para
vectores puros (grado 1, todo lo que el paper usa hasta ahora) reversión es la identidad,
así que ningún resultado actual cambia, pero es el operador a usar si algún día se
generaliza a multivectores de grado mayor; **(ii)** la lectura grado-k ↔ complejo
simplicial (grado 2 = triángulo/3-clique, grado 3 = tetraedro) conecta con la "red de `S`"
de `NUCLEO.md` §10 —resuelta 2026-07-30 (`red-de-s-dinamica-subjetividad.md`,
`paper.md` Apéndice H.15) como grafo métrico simple (grado 1); la lectura simplicial
de grado mayor sigue sin desarrollar aquí ni en el paper.

## 5. El acoplamiento P↔E como producto de Clifford (propuesta; paper Apéndice E)

Pregunta distinta de §4: no "¿qué es `A`?" sino "¿cómo se relacionan las dos conductas
`b^P, b^E` de §2.2?". El paper Apéndice E (Definición 11) propone leerlas como vectores de
un mismo `Cl(d,0)` y tomar su producto geométrico directo,
`κ(P,E) := b^P b^E = ⟨b^P,b^E⟩ + b^P∧b^E` — **una capa nueva, no un reemplazo** de la
Definición 1 ni de nada demostrado en §2–§7. Grado 0 (producto interno) es candidato a
"alineamiento" de las dos conductas; grado 2 (`b^P∧b^E`, en el espacio de **estados**,
`Λ²(ℝᵈ)`) es candidato a "desacuerdo". Ninguno de los dos se identifica con `γ` ni con el
`B_A` de §4 (que vive en el espacio de **reglas**, `Λ²(Θ)`) — son conjeturas explícitas, no
teoremas. Lo único demostrado (Corolario 3, vía `a∧a=0`) es que el grado 2 se anula cuando
ambos jugadores comparten regla y lectura (Conway estándar, fila F1) y sólo puede activarse
con reglas heterogéneas (F4/F8) — coherente con que la Reina Roja de reglas de §4 también
exige `A≠0`, aunque la relación entre ambos hechos no está probada, sólo es sugestiva.

**Actualizado 2026-07-09 (segunda pasada).** Dos hallazgos más, ambos probados:

- **Identidad de Lagrange (Proposición 11)**: `⟨κ⟩₀² + ‖⟨κ⟩₂‖² = ‖b^P‖²‖b^E‖²` —
  alineamiento (grado 0) y desacuerdo (grado 2) no son observables sueltos, son
  coseno/seno del mismo ángulo entre `b^P` y `b^E`, a escala fija `‖b^P‖‖b^E‖`. El
  Corolario 3 (regla compartida ⇒ grado 2 nulo) es su caso límite `θ=0`. Cierra la
  pregunta "¿son independientes alineamiento y desacuerdo?" con un no rotundo: están
  atados por una circunferencia, no son dos grados de libertad.
- **Independencia de `⟨κ⟩₀` y `γ` (Observación 4)**: como `u(·)` (que fija `γ`) y `W_v`
  (que fija `b^P,b^E`) son datos libres del marco —nada en las Definiciones 1–4 los
  liga—, para cualquier `γ` deseado y cualquier signo deseado de `⟨b^P,b^E⟩` existe una
  instancia que realiza ambos a la vez. No es una conjetura abierta por falta de prueba:
  es una **no-relación** demostrada, salvo que se imponga una hipótesis adicional.
- **Proposición 9 (Apéndice L) se amplió**: el bivector `N∧C_i` no "se activa
  gradualmente" en el régimen blando — está cuantizado término a término (0 en el
  acierto, norma exactamente 1 en cualquier error, para claves one-hot). Lo que decae con
  `T→0` es el peso softmax de cada error, no el bivector de ese error.

**Actualizado 2026-07-09 (tercera pasada, revisión fable como "postdoc advisor").** Tres
resultados más en Apéndice L, uno negativo en Apéndice E:

- **`A` es retroalimentación pura, no Hessianos congelados (Proposición 12).** Con
  `H:=blockdiag` de los Hessianos propios congelados (simétrica) y `Σ:=G·∂_θx*` (Lema 2),
  `J=H+Σ` da `A=½(Σ-Σᵀ)`: `H` no aporta nada a la parte antisimétrica. Sin sensibilidad
  del equilibrio rápido a las reglas (`∂_θx*=0`), `J` es simétrico y la Reina Roja de
  reglas es imposible. Además una cota real entre escalas: `|Im λ|≤‖A‖₂≤‖G‖‖∂_θF‖/
  σ_min(I-D_xF)`, que diverge justo cuando la capa rápida se acerca a su propio borde
  `ρ→1` — la primera desigualdad concreta entre el Jacobiano de reglas (etapa 4) y el
  margen de contracción de la capa rápida (§7 ítem 7, la unificación de escalas, parcialmente cerrada).
- **Criterio exacto a `m=2` (Proposición 13).** `det J = det S + ‖B_A‖²`, `tr J = tr S`:
  la parte rotacional **nunca** desestabiliza sola a `m=2`, y si `S` es silla puede
  **estabilizar** (`‖B_A‖>√(-det S)`, estabilización giroscópica). La Reina Roja queda
  caracterizada en cerrado: `tr S≤0 ∧ ‖B_A‖>½(λ₁(S)-λ₂(S))`. Cubre todo el caso LQ.
- **La ortonormalidad de la Proposición 5 no era necesaria (Proposición 14).** Basta
  autodominancia de Gram; cualquier familia de vectores unitarios distintos sirve, sin
  ortogonalidad. Corrige una salvedad del §6.1 que era falsa como estaba escrita ("no
  ortonormal ⇒ empates"). Da además la cota exponencial y el umbral `T*` que cuantifican
  exactamente lo que este §4 pedía en "b" y D.3 dejaba como candidato: la tasa está fijada
  por la norma mínima del bivector de conflicto entre claves.
- **Refutación explícita en LQ (Observación 5, Apéndice E).** Se intentó, con las fórmulas
  propias del caso LQ, identificar `b^P∧b^E` con `B_A` bajo las dos lecturas canónicas —
  falla en ambas (dimensión, en la lectura de §2; y un contraejemplo explícito con `a₀=1`
  en la lectura de estado conjunto). Cierra en negativo la pregunta que §E.3 dejaba
  abierta para este caso: si hay relación genuina, es entre `B_A` y la *sensibilidad* del
  equilibrio (Proposición 12), no entre conductas instantáneas.
- **Grado 2 agregado ↔ entropía `H(w)` (Observación 6, un vínculo con `sources/shannon-entropia-informacion.md`).** No son la misma cantidad, pero
  son dos funcionales distintos de la misma masa fuera de blanco `1−w_{i*}`, y colapsan
  juntas cuando `T→0`: `‖grado-2 agregado‖² = Σ_{i≠i*} wᵢ² = ‖w‖² − w_{i*}²` (Pitágoras
  sobre la base ortonormal de bivectores de la Proposición 9(ii)), mientras `H(w)→0` por
  el mismo `1−w_{i*}`. La conducta "máximamente enfocada" (§2.3) y el acoplamiento "sin
  conflicto" (D.3) son la misma afirmación leída dos veces.

## 6. El bivector genera un rotor — y el rotor **es** la actualización predictiva (2026-07-10)

Conexión no explorada entre este archivo y `sources/procesamiento-predictivo.md`/paper
Apéndice C, más específica que "ambos hablan de error": en Clifford, un bivector `B`
**genera** una rotación vía la exponencial `e^B` (rotor). La valencia multivector es
`α_mv = ⟨N,C⟩ + N∧C` (Definición 10): el grado 0 es alineamiento prior↔dato, el grado 2
`N∧C` es el error **orientado**. En codificación predictiva, minimizar la sorpresa =
alinear el prior `N` con el dato `C`; en lenguaje Clifford, **esa alineación es
exactamente aplicar el rotor generado por el bivector de conflicto `N∧C`**. El paso de
actualización predictiva *es* la rotación que el bivector genera, y minimizar `‖N∧C‖` =
llevar el rotor a la identidad.

**Acción concreta:** una observación en D.1 o en el Apéndice C que exhiba
`N_{t+1} = e^{-η N∧C} N_t` (o su linealización a primer orden) como el paso predictivo,
cerrando el puente C↔D que hoy es sólo temático (ambos citados en el mismo párrafo del
Apéndice C sin que se derive nada de eso). Ver `reviews/MATH_AUDIT.md`
(historial) — este archivo es ahora la ubicación canónica de la idea.

## Descartes de la fuente cruda

"ClifforNet", el reclamo de complejidad `O(N)` y la tabla comparativa: preprint marginal y
sobrevendido; nada de eso es carga estructural. Fuera.

Conexión: es el mismo puente simbólico de `godel-lagrange-wittgenstein.md` §2 —un lenguaje
para `S`, no un mecanismo nuevo—. Identificadores: `bibliografia.md` §17.

## 8. Pasada de integración 2026-08-11 (Lema 3 en dimensión general)

**Qué se verificó (auditoría de esta pasada):**
- **Coq (`coq/theories/BivectorLagrange.v`, Parte 2.5)**: la **biyección de coeficientes**
  del Lema 3 vale ahora en **dimensión general** `m`, no sólo `m=2` — `Λ²(ℝᵐ) ≅ 𝔰𝔬(m)`
  con funciones coeficiente estrictas `B_ij` (`i<j`, `m(m-1)/2` libres) ↔ matrices
  antisimétricas en índices `0..m`, mecanizada vía `lift`/`lift_antisym`/`lift_diag`/
  `lift_restore`/`lift_restrict` (matriz = lift de su propio triángulo estricto; triángulo
  estricto de un lift = dato original) más la instancia cuña pura (`wcoef_antisymM`/
  `wcoef_diag`/`wcoef_lift`). 0 `Admitted`; `coq/check.sh` (jsCoq/WASM) código 0 y `coqc`
  nativo código 0. Antes de esta pasada la fila del Lema 3 en `sources/coq-verification-table.md`
  era "◐ solo `m=2`".
- **Correcciones de enlaces en esta pasada**: §6.4 del paper (`manuscript/paper.md`)
  declaraba el Lema 3 general `∅`; ahora dice "coeficientes ⊢ a dimensión general, lado
  acción (conmutador `Cl(m,0)`) ∅". Las referencias "Apéndice D" que apuntaban a contenido
  de bivector —que vive en **Apéndice L** desde la reordenación de apéndices (commit
  `de5f333`; D es ahora "Vida como secuencia")— quedaron corregidas en los 8 archivos de
  `sources/` que las tenían (`algebra-clifford.md`, `disonancia-reglas.md` §7.1/§7.5,
  `juego-lento-literatura-externa.md`, `cuadro-comparativo-teorias.md`,
  `caso-autovector-y-general.md`, `shannon-entropia-informacion.md`,
  `recursive-self-improvement.md` §7, `bibliografia.md`). `coq/TEST_SUMMARY.md` usaba
  numeración previa a la renumeración 2026-08-07 (Prop. 9/10/11 por conflicto-AC/simetría
  κ/Lagrange, y "12, 14–17 FAIL" que contradecía la tabla): alineado con la tabla
  verificada (Prop. 14 conflicto AC ⊢, Prop. 18 simetría κ ⊢, Prop. 19 Lagrange ⊢, Prop. 13
  sólo `m=2` ⊢, Props. 12/15/16/17 ∅). DOI de Doran y Lasenby 2003 añadido a `paper.md`
  ref. 39 y a `sources/bibliografia.md` (`doi:10.1017/CBO9780511807497`, verificado contra
  Cambridge Core y Semantic Scholar; antes sólo ISBN).
- **Lo que quedaba abierto (lado acción) — CERRADO por completo, 2026-08-20**:

> **Estado 2026-11-06:** «cerrado» era condicional: el álgebra estaba postulada, y un tipo de un punto cumple sus 19 hipótesis. `coq/theories/CliffordModelGeneralM.v` construye $\mathrm{Cl}(d,0)$ para todo $d$, con generadores y bivectores independientes; el Lema 3 y la Definición 11 son ⊢ desde entonces.

  `coq/theories/CliffordActionGeneralM.v` axiomatiza `Cl(m,0)` por sus relaciones
  definitorias (existencia como hipótesis, no derivada desde cero — mismo espíritu que
  Hecho 5/Borkar) y mecaniza la identidad de conmutador `ι(B)v = ½(Bv − vB)` exactamente
  vía la reducción por linealidad al caso `B=e_ie_j` y los tres casos (`k∉{i,j}`, `k=i`,
  `k=j`) que esta nota predecía como la estructura a replicar
  (`comm_basis_notin`/`comm_basis_eq_i`/`comm_basis_eq_j`); extendida primero a un vector
  general `v` contra un bivector base fijo (`comm_basis_vec`), y luego **ensamblada por
  inducción sobre una cota explícita a un bivector `B` general de múltiples coeficientes**
  (`bivec_gen`/`vec_gen`/`mv_gen`, `lema3_action_general`) — sin necesitar el reindexado
  de suma doble en dominio triangular que esta nota anticipaba como el paso que faltaba:
  crecer la cota en uno añade exactamente la fila+columna que la propia fórmula de `mv`
  necesita, mismo estilo inductivo que `full_sq_antisym_aux` (Proposición 13(i),
  `BivectorE2GeneralDim.v`). A `m=2` se sustituye por la acción matricial
  concreta (`iota_action`), sin cambios. 0 `Admitted`, `check.sh`/jsCoq y `coqc` nativo
  código 0.
- **Recomendación de integración**: ninguna edición adicional al cuerpo del paper más allá
  de la ya aplicada 2026-08-20 (§6.4, actualizada de nuevo para reflejar el cierre
  completo). La biyección mec. de coeficientes refuerza Corolario 3 y Prop. 13(i)
  (existen/unicidad de `B_A` y `‖B_A‖²` para todo `m`) sin cambiar su enunciado; las filas
  del Lema 3 y Corolario 4/Proposición 13 de `sources/coq-verification-table.md` y el
  párrafo §6.4 del paper ya reflejan el estado nuevo, completo.
