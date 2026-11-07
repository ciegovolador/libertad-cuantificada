---
src: síntesis (índice de relaciones, no una nota temática)
title: Mapa conceptual — objetos del marco y sus relaciones
origen: Claude Code
---

# Mapa conceptual

**Esta tabla es la fuente de verdad.** `artifacts/web/mapa-conceptual.html` es la versión
interactiva (grafo arrastrable, tooltips, filtros), **regenerable** desde esta tabla con
`analysis/build_mapa.py` (parsea los `### Cluster` con sus tablas de nodos/aristas y
reconstruye la página entera; el motor del grafo vive en `analysis/mapa_engine.js` y
`analysis/mapa_engine.css`). Si agregás o cambiás una fila acá, correr ese script alcanza; no
edites el `.html` a mano, se pierde en la próxima corrida. Si sólo necesitás
**leer** las relaciones, esta tabla alcanza y es más fácil de diffear en git; si querés
**explorarlas** visualmente, corré el build y abrí el artefacto.

Vocabulario epistémico de este mapa, el mismo de las tablas del [Apéndice E][e8c0507c] (salvo `—`,
que allí es «imposible por construcción»). Es otro eje que el del [Apéndice O][e6c74be4] y de
`NUCLEO.md`, donde `⊢`/`◐`/`∅` dicen si algo está mecanizado en Coq: un nodo `✓` acá no dice
nada de eso.

| marca | significado |
|---|---|
| `✓` | demostrado (teorema, lema, corolario u observación con prueba) |
| `~` | conjetura — plausible, no probado |
| `≈` | heurística / analogía — alineación, no equivalencia |
| `∅` | abierto — no explorado, sin resultado propio |
| `—` | revisado y **refutado** — se buscó la conexión y no se sostiene |
| `★` | núcleo (`P`, `E`) — no lleva marca epistémica propia |

Racimos: **Núcleo** · **Etapa 4** (`J=S_J+A`) · **Clifford / bivector** · **Discreto / autómatas** ·
**Información** · **Frontera abierta** (propuestas sin desarrollar) · **Meta / formal**.

---

## Objetos (nodos)

### Núcleo

| id | objeto | estado | nota | ref |
|---|---|---|---|---|
| `P` | persona | ★ | Primer jugador: ajusta su esfuerzo `v` según su conducta `b^P = S/C`. | [Definición 1][66f7e1ad]–[Definición 2][35dbd699], [§2][603d8e61] |
| `E` | entorno | ★ | Segundo jugador: reacciona con su propia conducta `b^E`; misma forma que `P`. | [§2.2][71c3ff50] |
| `b` | `b = S/C` | ✓ | La conducta realizada como atención: `softmax(QKᵀ/T)·V` (en un *transformer* estándar, `T = √d`). `S` suma virtudes (bits: lo que la regla hace); cada `Cᵢ = W_k eᵢ` es una región reconocida (átomos: en un autómata, la forma). | [Definición 1][66f7e1ad]–[Definición 2][35dbd699], [Observación 1][4190e4b7] |
| `γ` | `γ = du/dv` | ✓ | Pendiente de la curva de reacción del entorno. | [Definición 3][d3826d50] |
| `𝓛` | `𝓛 = 1−γ` | ✓ | Libertad-de-meta: cuánto se acorta la brecha por unidad de esfuerzo. | [Definición 4][ecba2324] |
| cont | libertad-de-continuación `\|λ\|` | ✓ | En el caso ideal `L_E p = λ p` la persona continúa syss `\|λ\|=1`; fuera de él, `ρ(D_xF)` (y alrededor de una identidad, `ρ<1`). No es `λ'`, la rigidez de la identidad. | [Definición 5][a63e28d0], [Proposición 4][3dcb503c] |
| `Λ` | Lyapunov | ✓ | Exponente de Lyapunov del flujo no lineal; generaliza `\|λ\|` más allá del punto fijo. | [Apéndice B][c619d486] |
| filo | `γ=1 · \|λ\|=1 · Λ=0` | ✓ | Mismo umbral abstracto a tres escalas (ni contrae ni expande); identidad **exacta** entre $\gamma$ y $\|\lambda\|$ sólo en el caso lineal bilateral, $\|\lambda_\pm\|=\sqrt{\|\gamma\|}$ ([Proposición 3][08e54d89](iv)/[Corolario 1][35871d6b]) — es la frontera de ganancia-de-lazo unitaria (Nyquist 1932; Black 1934; generalización multivariable MacFarlane–Postlethwaite 1977). **Refutado explícitamente fuera de $\|a\|=1$**: contraejemplo $a=2,\gamma=\tfrac12$ da $\gamma<1$ pero $\rho(M)=1$ — los umbrales se separan por un factor de $a$. No generaliza a [Proposición 4][3dcb503c] ($s$ no es coordenada de su Jacobiano). Ver `sources/coherence-fixes-staged.md` Prioridad 0. | [Proposición 3][08e54d89](iv), [Corolario 1][35871d6b]; Nyquist 1932; MacFarlane–Postlethwaite 1977 |
| no-int | no-introspección | ✓ | A `v` constante se mide `u(v)` pero no `γ`: el régimen no se lee del estado, hay que perturbar. | `NUCLEO.md` §6 |

### Etapa 4 (`J = S_J + A`)

| id | objeto | estado | nota | ref |
|---|---|---|---|---|
| `J` | `J = S_J + A` | ✓ | Jacobiano del juego de reglas; descomposición de Bendixson (simétrica + antisimétrica). | [Lema 2][73652025], [Proposición 7][8a3810b0] |
| Teo1 | [Teorema 1][d3eedbcc] | ✓ | Estabilidad local, bajo la estabilidad rápida local: `J` positivo-estable ⇒ `θ*` exponencialmente estable; algún `Re λ<0` ⇒ inestable; `min Re λ=0`, inconcluso. | [Apéndice K.7][c73609a9] |
| RR | Reina Roja de reglas | ✓ | Régimen rotacional: `Re λ≤0` con `Im λ≠0` — exige `A≠0`. | [Definición 9][78a3e7a6] |
| lq | [Proposición 9][fd9648e7] (lineal-cuadrático) | ✓ | Caso lineal-cuadrático resuelto en forma cerrada: tres regímenes exactos. | [Apéndice K.9][b08088d1] |
| Hecho5 | Hecho 5 (Borkar) | ✓ | Aproximación estocástica a dos escalas — teorema publicado, importado; no se re-prueba aquí. | [Apéndice K.5][cbb42061] |
| retro | [Proposición 11][6ce8a7df] | ✓ | `A = ½(Σ−Σᵀ)`: el bivector de la Reina Roja es retroalimentación pura del equilibrio rápido, nunca los Hessianos congelados. | [Apéndice L][cffa5935] |
| det-m2 | [Proposición 12][be4dfbf1] (`m=2`) | ✓ | `det J = det S + ‖B_A‖²`: la parte rotacional nunca desestabiliza sola a `m=2` — a veces estabiliza. | [Apéndice L][cffa5935], `coq/theories/BivectorLagrange.v` |
| arbol | [Corolario 4][10b692c4] (árbol de decisión) | ✓ | A `m=2`, `(tr S, det S, ‖B_A‖)` decide la rama local del Jacobiano: silla / atractor-fijo / Reina Roja / filo (inconcluso para la ecuación no lineal) / degenerado. | [Apéndice L][cffa5935] |
| pb | [Proposición 13][7b816721] (Poincaré–Bendixson) | ✓ | A `m=2`, el caos-acotado es **imposible** para el juego lento de reglas — hace falta `m≥3`. | [Apéndice L][cffa5935] |
| noid-A | [Observación 6][813c0cf1] | ✓ | `A` (y `B_A`, y la Reina Roja) es **no identificable** a reglas quietas — análogo de la [Observación 2][35364ed1] un piso más arriba. | [Apéndice L][cffa5935] |
| sondeo-reglas | [Proposición 10][ab937ad4] (test de dos niveles) | ✓ | Sondeando eje por eje se estima `Σ̂`, `Â`, `B̂_A`: el destino del juego de reglas es un protocolo de medición, no introspección. | [Apéndice L][cffa5935] |
| escalas | [Corolario 2][2b5855b6] (acoplamiento de escalas) | ✓ | `ω²(1-sgn(a₀c₀)ρ²)=2` exacto en el caso lineal-cuadrático: la frecuencia del ciclo de reglas y `ρ` de la capa rápida, acoplados en forma cerrada. | [Apéndice K.9][b08088d1] |

### Clifford / bivector

| id | objeto | estado | nota | ref |
|---|---|---|---|---|
| val-mv | valencia multivector | ✓ | `α_mv = ⟨N,C⟩ + N∧C`: grado 0 de siempre, grado 2 el conflicto que el escalar descarta. | [Definición 10][1b6d96db] |
| `B_A` | bivector de `A` | ✓ | `A` es, salvo isomorfismo `Λ²(ℝᵐ)≅𝔰𝔬(m)`, un bivector de Clifford — no sólo una analogía. | [Lema 3][af2214e8], [Corolario 3][94515021] |
| `κ` | `κ(P,E) = b^P b^E` | ~ | Acoplamiento de Clifford entre las dos conductas — capa propuesta, no reemplazo de nada probado. | [Definición 11][2b226741] |
| conflicto | [Proposición 15][c875b005] | ✓ | El bivector se anula en el acierto, norma exactamente 1 en cualquier error — cuantizado, no gradual. | [Apéndice L.3][a6c36731], `coq/theories/BivectorLagrange.v` |
| lagrange | [Proposición 20][b425b9a3] (Lagrange) | ✓ | `⟨κ⟩₀² + ‖⟨κ⟩₂‖² = ‖b^P‖²‖b^E‖²`: alineamiento y desacuerdo son coseno/seno del mismo ángulo. | [Apéndice M][3308e096] |
| ortonorm | [Proposición 16][4cc3f233] | ✓ | La ortonormalidad no era necesaria — basta autodominancia de Gram; da tasa exponencial explícita y redondeo exacto bajo `T*`. | [Apéndice L.3][a6c36731] |
| lecturas-lq | [Observación 15][ec1be526] | — | `b^P∧b^E` y `B_A` **no** coinciden en el caso lineal-cuadrático bajo ninguna de las dos lecturas canónicas — contraejemplo explícito con `a₀=1`. | [Apéndice M.3][80f1b2b6] |
| grado2-Hw | [Observación 12][e2a67850] | ✓ | El grado 2 agregado y `H(w)` miden la misma masa fuera de blanco `1−w_i*` — funcionales distintos, colapso conjunto. | [Apéndice L.3][a6c36731] |
| muestreo | [Observación 13][1724e8f6] | ✓ | Si `w` se lee como política de muestreo (lectura propuesta, no consecuencia de ninguna definición del marco —todas heredan la conducta determinista de la [Definición 1][66f7e1ad]—; la lectura misma es `~`, lo que sigue de ella es `✓`): la opcionalidad ejercida por paso es `H(w)` exactamente, y el techo `ln#{V_i distintos}` distingue "certeza sin muerte" de `</s>` (ambos `H(w)→0`, techo distinto). | [Apéndice L.3][a6c36731] |
| dim-gral | [Proposición 14][6eccdce2] (dimensión general) | ✓ | `e₂(J)=e₂(S)+‖B_A‖²` a toda dimensión; a `m=3`, `det J=det S+ωᵀSω` y criterio Routh-Hurwitz completo; refuta que `‖B_A‖` sola decida más allá de `m=2`. | [Apéndice L][cffa5935] |

### Discreto / autómatas

| id | objeto | estado | nota | ref |
|---|---|---|---|---|
| Wolfram | clases de Wolfram | ≈ | 4 clases de comportamiento asintótico — la alineación con `Λ` es heurística, no equivalencia. | [Apéndice F.3][23ca5e33] |
| ac-atencion | [Proposición 1][b4d563a4] | ✓ | Autómata clásico = atención a temperatura cero, con claves one-hot (la autodominancia de Gram basta: [Proposición 16][4cc3f233]). | [Apéndice F.1][33acb515] |
| tab-per | tabla periódica F1–F8 | ≈ | Mapa regla×destino independiente de la teoría; los vacíos dominan la fila heterogénea — el sentido de tabla periódica. | `sources/tabla-periodica-extensiva.md` |
| bisim | bisimulación | ✓ | `F_CA = lím(T→0) G_att(T)∘enc`: semi-conjugación en el límite, no puntual. | [Apéndice F.1][33acb515] |
| noid | [Observación 2][35364ed1] | ✓ | No-identificabilidad: sin excitación persistente, ningún estimador identifica el parámetro. | `Pursuit.v` |
| Leven | distancia de Levenshtein | ≈ | `d_L(x_t,x_t+τ) ≤ 2δ` bajo traslación, independiente del tamaño del patrón — candidata a "identidad bajo locomoción". | `sources/automatas-celulares.md` §6b |
| still | still life no aprende | ✓ | Consecuencia directa de la [Observación 2][35364ed1]: sin variación propia, no hay nada que identificar. | `ideas_main.md` |

### Información

| id | objeto | estado | nota | ref |
|---|---|---|---|---|
| `H(w)` | entropía | ✓ | Entropía de la conducta: máximamente enfocada cuando `H(w)→0`. | [Apéndice C][ab92906d] |
| resp | respuesta / susceptibilidad | ✓ | `∂b/∂N=(1/T)Cov_w(V,C)` — fluctuación-disipación de Kubo (1957) instanciada en la [Definición 1][66f7e1ad]. | [Apéndice C][ab92906d], `coq/theories/FluctuationDissipation.v` |
| empow | empowerment / opcionalidad | ≈ | `𝔈 ≤ ln\|alfabeto\|` — cota de capacidad de canal para "seguir jugando" más allá de sobrevivir. | [Apéndice D][27f4b266], desarrollo en [Observación 13][1724e8f6] |
| combi | complejidad combinatoria | ∅ | Tokens del diccionario como conjunto formal con reglas de combinación — sin resultado propio más allá de la cota elemental. | `sources/complejidad-combinatoria.md` |

### Frontera abierta (propuestas sin desarrollar)

| id | objeto | estado | nota | ref |
|---|---|---|---|---|
| diso | disonancia de reglas | ∅ | Plomp–Levelt / Sethares — exige generalizar la [Proposición 9][fd9648e7] a frecuencias propias por jugador. | [Apéndice N][c8ccb8bd], ítem 6 |
| perco | percolación explosiva | ∅ | Achlioptas et al. — candidata para "dependencia de caminos" sobre la frontera crítica. | [Apéndice N][c8ccb8bd], ítem 7 |
| interp | J-lens / espacio-J | ∅ | Gurnee et al. 2026 — puente instrumental; homónimo fuerte, no es el mismo objeto que `J=S_J+A`. | [Apéndice N][c8ccb8bd], ítem 8 |
| net-sci | preferential attachment / Schelling | ∅ | Citado en [§1][927c002a] — sin desarrollar. | [§1][927c002a] |
| rever | operador de reversión | ∅ | `k̃` — el producto correcto para multivectores generales; identidad para vectores puros (todo lo que usa hoy el paper). | `sources/clifford.md` |
| simpli | complejo simplicial | ∅ | Grado-k ↔ (k+1)-clique — conecta con "la red de `S`" de `NUCLEO.md` §10, sin desarrollar. | `sources/clifford.md` |
| dr-bridge | puente atención-lineal ↔ delta rule | ~ | La capa rápida de [Apéndice K.4][e7bedece] no es atómica: el entrenamiento en tiempo de prueba (*test-time training*, TTT) expone una escala de token con la misma *forma* de contracción (`<1` en radio espectral) que `ρ(A)<1`, un piso más abajo. Propuesta, todavía no incorporada al paper. | `sources/delta-rule-sequence-layers.md §7.2` |
| dr-A0 | desenrollado del entrenamiento en tiempo de prueba, condicional a `A=0` | ~ | El juego lento = otra capa de atención sólo si `A≡0` en un entorno del estacionario (juego potencial); se rompe en la Reina Roja de reglas. Falta mostrar que el potencial local es además cuadrático. | `sources/delta-rule-sequence-layers.md §7.4` |
| dr-osdn | OSDN `D_t` = diagonal de fluctuación-disipación | ✓ | `D_t≈diag(w)⊙(1−w)`, confirmado línea por línea contra `∂w/∂α` de [Apéndice C][ab92906d] — sin los términos cruzados `−w_iw_j`. | `sources/delta-rule-sequence-layers.md §3` |
| dr-lev | pérdida delta rule = costo de edición [Apéndice H.6][0421e09e] | ✓ | Bajo `φ=W_v`, el paso de SGD del delta rule y el costo ponderado por embedding del addendum de [Apéndice H.6][0421e09e] son la misma fórmula, no una analogía. Coq-verificado. | `coq/theories/DeltaRuleSequence.v`, `LevenshteinHammingBound.v` |

### Meta / formal

| id | objeto | estado | nota | ref |
|---|---|---|---|---|
| Gödel | indecidibilidad | ~ | ¿Dónde cae el marco entero como sistema formal? — pregunta abierta, no paso de carga. | `sources/godel-lagrange-wittgenstein.md` |
| Lagr | interpolación de Lagrange | ✓ | Existencia de una regla que ajusta finitos pares — no implica alcanzabilidad como atractor. | `sources/godel-lagrange-wittgenstein.md` |
| Coq | formalización Coq | ✓ | las teorías de `coq/theories/` compilan en jsCoq/WASM y con `coqc` nativo, y las de `coq/theories_native/` con `coqc`, sin `Admitted` (conteos al día en el [§6.4][b6bb104b] del paper) — `coq/tests/` es andamiaje viejo, no evidencia. | `coq/README.md` |
| NFL | No Free Lunch | ✓ | Sin subjetividad universalmente mejor a priori — pero en coevolución sí hay ganadores, fijados por `γ/\|λ\|`. | `sources/no-free-lunch.md` |
| Witt | significado = uso | ≈ | Los pesos `w` cuantifican el uso-en-contexto — puente conceptual, no identidad con el significado. | `NUCLEO.md` §0 |

---

## Relaciones (aristas)

Formato: `origen → destino` · estado · qué dice esa conexión.

### Núcleo

| relación | estado | qué dice |
|---|---|---|
| `P → b` | ✓ | `b^P` es la conducta de `P`, realizada como atención |
| `E → b` | ✓ | `b^E` tiene la misma forma, del lado del entorno |
| `b → γ` | ✓ | `γ` mide cómo reacciona `E` al esfuerzo de `P` |
| `γ → 𝓛` | ✓ | `𝓛 := 1−γ` ([Definición 4][ecba2324]) |
| `γ → filo` | ✓ | `γ=1` es el filo de [Corolario 1][35871d6b] |
| `cont → filo` | ✓ | `\|λ\|=1` es el mismo filo, un nivel más general |
| `Λ → filo` | ✓ | `Λ=0` es el mismo filo, régimen no lineal |
| `filo → retro` | ✓ | [Proposición 11][6ce8a7df] acota `\|Im λ\|` por el margen de contracción de la capa rápida — primera desigualdad real entre escalas |
| `no-int → γ` | ✓ | a `v` constante se mide `u(v)` pero no `γ` |
| `no-int → noid` | ✓ | misma prueba de no-identificabilidad, aplicada al autómata |
| `no-int → Gödel` | ≈ | irreducibilidad computacional y no-introspección comparten el nombre y la moraleja, no la forma — teoremas independientes |

### Etapa 4

| relación | estado | qué dice |
|---|---|---|
| `J → Teo1` | ✓ | [Teorema 1][d3eedbcc]: `J` positivo-estable ⇒ estabilidad local exponencial |
| `J → RR` | ✓ | Reina Roja de reglas = espectro con `Im λ≠0`, `Re λ≤0` |
| `Teo1 → Hecho5` | ~ | [Teorema 1][d3eedbcc] lee los atractores locales de la ecuación lenta que Hecho 5 importa sin re-probar |
| `lq → RR` | ✓ | el caso lineal-cuadrático exhibe la Reina Roja en forma cerrada |
| `lq → J` | ✓ | `J` en forma cerrada, `(1/D)·[[1−c₀,a₀−1],[1+c₀,1+a₀]]` |
| `J → retro` | ✓ | `A = ½(Σ−Σᵀ)`: descompone `J` en Hessianos congelados + retroalimentación |
| `retro → RR` | ✓ | sin retroalimentación (`∂θx*=0`) la Reina Roja es imposible |
| `J → det-m2` | ✓ | a `m=2`: `det J = det S + ‖B_A‖²` |
| `det-m2 → B_A` | ✓ | el criterio exacto se escribe en vocabulario de bivector |
| `det-m2 → arbol` | ✓ | ensamblaje directo en árbol de decisión de cinco ramas locales del Jacobiano (no la taxonomía de seis destinos de la [Definición 6][12ecc9d2]) |
| `arbol → RR` | ✓ | la rama Reina Roja del árbol es exactamente la [Definición 9][78a3e7a6] |
| `arbol → pb` | ✓ | el árbol local se completa con una imposibilidad global (Poincaré–Bendixson) |
| `pb → dim-gral` | ✓ | la imposibilidad a `m=2` motiva preguntar qué sobrevive a dimensión general |
| `noid-A → retro` | ✓ | `A` no identificable en reposo — consecuencia directa de que `A` es retroalimentación (Σ), no Hessianos |
| `sondeo-reglas → noid-A` | ✓ | el sondeo de dos niveles es la respuesta constructiva a la no-identificabilidad |
| `sondeo-reglas → arbol` | ✓ | el estimador `(tr Ŝ, det Ŝ, ‖B̂_A‖)` alimenta directamente el árbol de decisión |
| `escalas → retro` | ✓ | instancia lineal-cuadrática exacta de la cota cruzada de escalas de la [Proposición 11][6ce8a7df](ii) |
| `escalas → lq` | ✓ | sustitución directa de `ρ(M)` ([Proposición 3][08e54d89](i)) en la frecuencia del ciclo ([Proposición 9][fd9648e7](iv)) |

### Clifford / bivector

| relación | estado | qué dice |
|---|---|---|
| `val-mv → conflicto` | ✓ | el grado 2 se anula en el acierto, unitario en cualquier error |
| `val-mv → B_A` | ✓ | el bivector de la valencia y `A` son el mismo tipo de objeto |
| `J → B_A` | ✓ | [Corolario 3][94515021]: `A = ι(B_A)`, isomorfismo `Λ²(Θ)≅𝔰𝔬(m)` |
| `conflicto → ac-atencion` | ✓ | el puente autómata↔atención vive enteramente en grado 0 |
| `conflicto → ortonorm` | ✓ | [Proposición 16][4cc3f233] cuantifica la tasa con la norma del bivector de la [Proposición 15][c875b005] |
| `conflicto → grado2-Hw` | ✓ | base ortonormal de bivectores unitarios ⇒ `‖grado-2 agregado‖² = ‖w‖² − w_i*²` |
| `grado2-Hw → H(w)` | ✓ | ambas miden la misma masa fuera de blanco `1−w_i*`, sin ser la misma cantidad |
| `κ → B_A` | — | [Observación 15][ec1be526]: `b^P∧b^E` y `B_A` **no** coinciden en el caso lineal-cuadrático — contraejemplo explícito `a₀=1` |
| `κ → lagrange` | ✓ | identidad de Lagrange: grado 0 y grado 2 de `κ` son coseno/seno del mismo ángulo |
| `κ → γ` | — | [Observación 14][e03985d1]: `⟨κ⟩₀` y `γ` son observables libres — probado que no hay relación genérica |
| `κ → diso` | ∅ | [Proposición 20][b425b9a3] da un ángulo estático, no dos frecuencias propias — no alcanza para un modelo de disonancia |
| `ortonorm → bisim` | ✓ | genera el candidato explícito para la métrica de bisimulación que [Apéndice L.3][a6c36731] dejaba abierta |
| `B_A → dim-gral` | ✓ | generaliza `det J = det S + ‖B_A‖²` a toda dimensión (`e₂`) y a `m=3` en forma cerrada |
| `det-m2 → dim-gral` | — | el eslogan "la rotación nunca desestabiliza sola" **no** generaliza a `m≥3` — refutación explícita, contraejemplo `S=diag(1,1,-1)` |
| `val-mv → rever` | ∅ | el producto geométrico plano no es el correcto para multivectores generales — reversión `k̃` sí |
| `val-mv → simpli` | ∅ | grado-k también se lee como (k+1)-clique de un complejo simplicial |

### Discreto / autómatas

| relación | estado | qué dice |
|---|---|---|
| `ac-atencion → Wolfram` | ≈ | la alineación 4-clases↔Λ sigue siendo heurística, no equivalencia |
| `ac-atencion → tab-per` | ✓ | F8 (co-aprendizaje) es donde vive la etapa 4 blanda; el autómata duro es su sombra `T→0` |
| `ac-atencion → ortonorm` | ✓ | la ortonormalidad no era necesaria — Gram basta, con tasa explícita y redondeo exacto bajo `T*` |
| `ac-atencion → bisim` | ✓ | el puente es una semi-conjugación en el límite |
| `b → ac-atencion` | ✓ | a `T→0` la conducta colapsa a una tabla de reglas |
| `noid → still` | ✓ | un still life no varía ⇒ no puede aprender su propia regla |
| `still → Leven` | ∅ | `d_L(x_t,x_t+τ)≤2δ` da una candidata de "identidad bajo locomoción" — el glider como caso mínimo |
| `Leven → cont` | ∅ | lectura discreta de la continuación: conservar la forma cambiando de posición |
| `tab-per → Wolfram` | ✓ | F1 (una regla fija) reencuadra las cuatro clases de Wolfram |

### Información

| relación | estado | qué dice |
|---|---|---|
| `H(w) → filo` | — | refutado: `H(w)` sola no distingue vida de muerte (a `T=0` vale 0 en todo patrón); lo que separa es el par de la [Observación 13][1724e8f6] |
| `H(w) → empow` | ≈ | extremos de entropía ↔ máxima incertidumbre / máxima certeza, `<s>`/`</s>` |
| `empow → combi` | ✓ | `𝔈 ≤ ln\|alfabeto\|` — cota estándar de capacidad de canal |
| `empow → muestreo` | ✓ | bajo la lectura de muestreo, la cota citada se vuelve exacta y `H(w)` es la opcionalidad ejercida |
| `muestreo → H(w)` | ✓ | `I(acción;p_{t+1})=H(w)` bajo canal determinista — distingue "certeza sin muerte" de `</s>` |
| `combi → tab-per` | ∅ | diccionario de tokens ↔ vecindarios posibles del autómata — sin resultado propio |
| `resp → no-int` | ≈ | mismo instinto que la [Observación 2][35364ed1] (perturbar revela sensibilidad), variable distinta (`N` vs `γ`), sin identidad formal entre ambas |
| `Coq → resp` | ✓ | `FluctuationDissipation.v` prueba el caso escalar, `n` regiones general, 0 admits |

### Frontera abierta

| relación | estado | qué dice |
|---|---|---|
| `diso → lq` | ∅ | exige generalizar el caso lineal-cuadrático a frecuencias propias por jugador |
| `perco → filo` | ∅ | candidata para formalizar dependencia de caminos sobre la frontera crítica |
| `interp → J` | ∅ | ⚠ homónimo fuerte: el "espacio-J" de Gurnee et al. no es `J=S_J+A` |
| `net-sci → E` | ∅ | preferential attachment / puntos de Schelling — citado, sin desarrollar |
| `dr-bridge → ac-atencion` | ~ | mismo puente `T→0` atención↔régimen duro, un piso más abajo (nivel de token vs. capa) |
| `dr-A0 → J` | ~ | condiciona el desenrollado TTT a la parte simétrica de `J`; se rompe donde `A≠0` |
| `dr-A0 → det-m2` | ~ | donde el desenrollado se rompe (`A≠0`), el criterio giroscópico es precisamente lo que puede rescatar la estabilidad |
| `dr-osdn → resp` | ✓ | el precondicionador de OSDN estima la misma covarianza de fluctuación-disipación que `resp`, restringida a la diagonal |
| `dr-lev → Leven` | ✓ | misma familia de costo de edición; ahora con fórmula exacta coincidente vía `φ=W_v`, no sólo alineación heurística |

### Meta / formal

| relación | estado | qué dice |
|---|---|---|
| `Lagr → Gödel` | ~ | existencia de regla ≠ alcanzabilidad; ¿dónde cae el marco como sistema formal? |
| `Coq → lq` | ✓ | `SlowRuleGameLQ.v` verifica el caso lineal-cuadrático con 0 admits, y la [Proposición 9][fd9648e7] entera está verificada, derivada de la capa rápida (archivo en su fila del [Apéndice O][e6c74be4]) |
| `Coq → noid` | ✓ | `Pursuit.v` verifica la no-identificabilidad con el MVT real de `Coq.Reals` |
| `Coq → conflicto` | ✓ | `BivectorLagrange.v` verifica los dos casos (acierto/error) vía la identidad de Lagrange, en dimensión general |
| `NFL → γ` | ✓ | sin subjetividad universalmente mejor a priori; en coevolución el ganador lo fija `γ/\|λ\|` |
| `Witt → b` | ≈ | los pesos `w` cuantifican el uso-en-contexto — puente conceptual |

---

**Cómo mantenerlo en sync.** Al agregar un resultado nuevo al paper: (1) agregá o editá la
fila correspondiente acá primero (nodo si es un objeto nuevo, arista si es una relación
nueva entre objetos existentes); (2) corré `python analysis/build_mapa.py` para propagar
el cambio a `artifacts/web/mapa-conceptual.html` (ya no hace falta editar sus arrays a mano);
(3) si el objeto ya vive en `NUCLEO.md`, no dupliques la explicación completa acá — esta
tabla es sólo el grafo (qué se conecta con qué y con qué estatus), no una segunda copia de
la nota conceptual.

<!-- Referencias al paper: las genera analysis/doc_refs.py desde manuscript/result-ids.json; no editar a mano. -->
[0421e09e]: manuscript/paper.md#apéndice-h-puentes-con-la-literatura-externa-propuesta-no-desarrollada "ref:0421e09e-1b1b-4d91-b112-28880ab1477a"
[08e54d89]: manuscript/paper.md#42-el-caso-lineal-bilateral-completo "ref:08e54d89-7bb5-4e0b-87e2-66107ff8b84f"
[10b692c4]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:10b692c4-9263-4ea6-a089-a0434c30ee46"
[12ecc9d2]: manuscript/paper.md#e1-el-eje-de-destinos "ref:12ecc9d2-c308-49f3-abfa-968ce7335aa2"
[1724e8f6]: manuscript/paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:1724e8f6-c281-4eb1-96ac-5bb92b9e3eb4"
[1b6d96db]: manuscript/paper.md#l1-la-valencia-multivector "ref:1b6d96db-1fce-4b8d-adfd-1c2f1c2734dd"
[23ca5e33]: manuscript/paper.md#f3-las-clases-de-wolfram-alineación-heurística "ref:23ca5e33-9ad7-4f87-bccd-3429537c1d69"
[27f4b266]: manuscript/paper.md#apéndice-d-vida-como-secuencia-precisiones-y-empoderamiento "ref:27f4b266-dc72-42cd-ad04-a4c2bc1a56e1"
[2b226741]: manuscript/paper.md#m1-el-acoplamiento "ref:2b226741-5ce0-4cd1-a70a-e5dfb0b4e11b"
[2b5855b6]: manuscript/paper.md#k9-el-caso-lineal-cuadrático-resuelto-por-completo "ref:2b5855b6-ad0b-4353-8827-975f214947e8"
[3308e096]: manuscript/paper.md#apéndice-m-el-acoplamiento-de-clifford-entre-bp-y-be-propuesta "ref:3308e096-9f86-4ca7-9863-5af13b59ed93"
[33acb515]: manuscript/paper.md#f1-el-puente-exacto "ref:33acb515-8c1b-457d-bf3c-630a9b110bb7"
[35364ed1]: manuscript/paper.md#32-la-libertad-no-se-siente-se-mide "ref:35364ed1-13ac-413e-abb4-b55e4dc26f5a"
[35871d6b]: manuscript/paper.md#42-el-caso-lineal-bilateral-completo "ref:35871d6b-82cf-4460-9e81-e050cfc4eb51"
[35dbd699]: manuscript/paper.md#21-el-campo-y-la-conducta "ref:35dbd699-649e-49cc-9e73-bf265112f2d8"
[3dcb503c]: manuscript/paper.md#43-el-criterio-general-linealizado-con-sus-límites "ref:3dcb503c-93d8-4dbb-95cf-871040121ebf"
[4190e4b7]: manuscript/paper.md#21-el-campo-y-la-conducta "ref:4190e4b7-2f98-4bd1-ac26-b6b13b51217c"
[4cc3f233]: manuscript/paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:4cc3f233-fedc-4cde-8247-31c484c1f32f"
[603d8e61]: manuscript/paper.md#2-preliminares-el-campo-la-conducta-y-el-juego-acoplado "ref:603d8e61-c6a6-4e3f-ad64-59b56a1a0ca0"
[66f7e1ad]: manuscript/paper.md#21-el-campo-y-la-conducta "ref:66f7e1ad-36b7-4dce-a70b-c32e2e96a7a8"
[6ce8a7df]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:6ce8a7df-d279-4db5-b3cf-83ab7ade122b"
[6eccdce2]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:6eccdce2-387c-42bc-9aec-b4b8877872db"
[71c3ff50]: manuscript/paper.md#22-dos-jugadores-el-juego-acoplado "ref:71c3ff50-b662-4b20-a910-4687d21959e8"
[73652025]: manuscript/paper.md#k4-el-sistema-a-dos-escalas "ref:73652025-8216-4bfd-9cf7-0251504aa2e9"
[78a3e7a6]: manuscript/paper.md#k8-cooperativo-y-adversarial-j--s_j--a-y-la-reina-roja-rotacional "ref:78a3e7a6-a40a-4aa2-9fe9-3eea127c6366"
[7b816721]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:7b816721-32c2-4ac6-94dc-67faec17a4ed"
[80f1b2b6]: manuscript/paper.md#m3-lecturas-candidatas--conjetura-no-resultado "ref:80f1b2b6-f42a-4f00-8dc8-79067a4b10d2"
[813c0cf1]: manuscript/paper.md#k11-la-reina-roja-tampoco-se-siente-se-mide-por-protocolo "ref:813c0cf1-fba7-4044-809b-65eec9502e7d"
[8a3810b0]: manuscript/paper.md#k8-cooperativo-y-adversarial-j--s_j--a-y-la-reina-roja-rotacional "ref:8a3810b0-a262-4418-a4f8-c3c6837f042e"
[927c002a]: manuscript/paper.md#1-introducción "ref:927c002a-30bf-48f6-8ce2-79bf659ecf36"
[94515021]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:94515021-7317-489f-bbd1-74fcf3ff9438"
[a63e28d0]: manuscript/paper.md#41-el-caso-ideal "ref:a63e28d0-0f17-4805-8dc2-1264b499e795"
[a6c36731]: manuscript/paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:a6c36731-9442-42b9-accb-18a347274c1b"
[ab92906d]: manuscript/paper.md#apéndice-c-tres-lecturas-de-la-misma-computación "ref:ab92906d-5b40-408a-b2e0-c4d40190b7fa"
[ab937ad4]: manuscript/paper.md#k11-la-reina-roja-tampoco-se-siente-se-mide-por-protocolo "ref:ab937ad4-2858-4607-bfee-fe57377d74ea"
[af2214e8]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:af2214e8-c4b4-404a-845c-4f97227bc3c0"
[b08088d1]: manuscript/paper.md#k9-el-caso-lineal-cuadrático-resuelto-por-completo "ref:b08088d1-4d2d-4a3b-ab91-8ff7811608bb"
[b425b9a3]: manuscript/paper.md#m2-estructura-elemental "ref:b425b9a3-cea7-4785-894e-04899b7e6c6d"
[b4d563a4]: manuscript/paper.md#23-un-caso-trabajado-conway-y-las-máquinas-celulares "ref:b4d563a4-f4b6-4e96-a42d-92019cee816d"
[b6bb104b]: manuscript/paper.md#64-cobertura-de-verificación-mecánica-coq "ref:b6bb104b-d67c-4610-8e8c-160c254100ff"
[be4dfbf1]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:be4dfbf1-86c1-4624-a84b-5ae31f88e44c"
[c619d486]: manuscript/paper.md#apéndice-b-lambda-rho-y-los-límites-de-la-linealización "ref:c619d486-e34b-46c7-a0f2-6c39104510a3"
[c73609a9]: manuscript/paper.md#k7-el-teorema-de-estabilidad-local "ref:c73609a9-0bef-46a3-bbb4-838a22f3b944"
[c875b005]: manuscript/paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:c875b005-c80f-447e-af11-9aa3e63306be"
[c8ccb8bd]: manuscript/paper.md#apéndice-n-problemas-abiertos-con-su-prescripción "ref:c8ccb8bd-bf4e-441d-8e03-260b16e452a7"
[cbb42061]: manuscript/paper.md#k5-la-reducción-el-iterado-lento-sigue-una-ecuación-diferencial-la-ruta-de-la-literatura "ref:cbb42061-1c65-48b7-8e04-17d59b94f5f3"
[cffa5935]: manuscript/paper.md#apéndice-l-el-bivector-de-la-valencia-al-juego-de-reglas "ref:cffa5935-21b0-432b-b69d-1b68d2b5ebc8"
[d3826d50]: manuscript/paper.md#31-persecución-y-acoplamiento "ref:d3826d50-5363-4b67-8da6-008ff5eee5ce"
[d3eedbcc]: manuscript/paper.md#k7-el-teorema-de-estabilidad-local "ref:d3eedbcc-131e-4d62-8af1-cc5caa667c09"
[e03985d1]: manuscript/paper.md#m3-lecturas-candidatas--conjetura-no-resultado "ref:e03985d1-b875-43fb-8e0e-60648cb9e5a2"
[e2a67850]: manuscript/paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:e2a67850-fd9a-4acb-92ec-d92af988718f"
[e6c74be4]: manuscript/paper.md#apéndice-o-verificación-mecánica-resultado-por-resultado "ref:e6c74be4-df72-4f92-848f-f2a48ded379f"
[e7bedece]: manuscript/paper.md#k4-el-sistema-a-dos-escalas "ref:e7bedece-25c1-477d-af1c-c6d3f7a69a99"
[e8c0507c]: manuscript/paper.md#apéndice-e-la-clasificación-teoría-independiente "ref:e8c0507c-68e5-4c6c-91e6-506667d0cc5c"
[ec1be526]: manuscript/paper.md#m3-lecturas-candidatas--conjetura-no-resultado "ref:ec1be526-74d1-4ff9-80b1-dc6455bedf4d"
[ecba2324]: manuscript/paper.md#31-persecución-y-acoplamiento "ref:ecba2324-fd38-45c6-b2a8-36f6a53ed2d0"
[fd9648e7]: manuscript/paper.md#k9-el-caso-lineal-cuadrático-resuelto-por-completo "ref:fd9648e7-6f62-40a1-921b-3c7b501027ff"
