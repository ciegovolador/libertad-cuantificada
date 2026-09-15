src: síntesis (índice de relaciones, no una nota temática)
title: Mapa conceptual — objetos del marco y sus relaciones
o/: Claude Code

# Mapa conceptual

**Esta tabla es la fuente de verdad.** `artifacts/mapa-conceptual.html` es la versión
interactiva (grafo arrastrable, tooltips, filtros), **regenerable** desde esta tabla con
`analysis/build_mapa.py` (parsea los `### Cluster` con sus tablas de nodos/aristas y
sustituye los arrays `nodes`/`edges` del `.html`, sin tocar el resto del archivo —
CSS/motor del grafo). Si agregás o cambiás una fila acá, correr ese script alcanza; no
edites los arrays del `.html` a mano, se pierden en la próxima corrida. Si sólo necesitás
**leer** las relaciones, esta tabla alcanza y es más fácil de diffear en git; si querés
**explorarlas** visualmente, corré el build y abrí el artefacto.

Mismo vocabulario epistémico que `manuscript/paper.md` y `NUCLEO.md`:

| marca | significado |
|---|---|
| `⊢` | demostrado (teorema, lema, corolario u observación con prueba) |
| `~` | conjetura — plausible, no probado |
| `≈` | heurística / analogía — alineación, no equivalencia |
| `∅` | abierto — no explorado, sin resultado propio |
| `—` | revisado y **refutado** — se buscó la conexión y no se sostiene |
| `★` | núcleo (`P`, `E`) — no lleva marca epistémica propia |

Racimos: **Núcleo** · **Etapa 4** (`J=S_J+A`) · **Clifford / bivector** · **Discreto / AC** ·
**Información** · **Frontera abierta** (propuestas sin desarrollar) · **Meta / formal**.

---

## Objetos (nodos)

### Núcleo

| id | objeto | estado | nota | ref |
|---|---|---|---|---|
| `P` | persona | ★ | Primer jugador: ajusta su esfuerzo `v` según su conducta `b^P = S/C`. | Definición 1–2, §2 |
| `E` | entorno | ★ | Segundo jugador: reacciona con su propia conducta `b^E`; misma forma que `P`. | §2.2 |
| `b` | `b = S/C` | ⊢ | La conducta realizada como atención: `softmax(QKᵀ/√d)·V`. | Definición 1–2, Observación 1 |
| `γ` | `γ = du/dv` | ⊢ | Pendiente de la curva de reacción del entorno. | Definición 3 |
| `𝓛` | `𝓛 = 1−γ` | ⊢ | Libertad-de-meta: margen neto por unidad de esfuerzo. | Definición 4 |
| `λ'` | identidad | ⊢ | Libertad-de-continuación: rigidez de la autodestilación bajo `E p = λ p`. | Definición 5 |
| `Λ` | Lyapunov | ⊢ | Exponente de Lyapunov del flujo no lineal; generaliza `\|λ\|` más allá del punto fijo. | Apéndice B |
| filo | `γ=1 · \|λ\|=1 · Λ=0` | ⊢ | Mismo umbral abstracto a tres escalas (ni contrae ni expande); identidad **exacta** entre $\gamma$ y $\|\lambda\|$ sólo en el caso lineal bilateral, $\|\lambda_\pm\|=\sqrt{\|\gamma\|}$ (Proposición 3(iv)/Corolario 1) — es la frontera de ganancia-de-lazo unitaria (Nyquist 1932; Black 1934; generalización multivariable MacFarlane–Postlethwaite 1977). **Refutado explícitamente fuera de $\|a\|=1$**: contraejemplo $a=2,\gamma=\tfrac12$ da $\gamma<1$ pero $\rho(M)=1$ — los umbrales se separan por un factor de $a$. No generaliza a Prop. 4 ($s$ no es coordenada de su Jacobiano). Ver `sources/coherence-fixes-staged.md` Prioridad 0. | Proposición 3(iv), Corolario 1; Nyquist 1932; MacFarlane–Postlethwaite 1977 |
| no-int | no-introspección | ⊢ | A `v` constante se mide `u(v)` pero no `γ`: el régimen no se lee del estado, hay que perturbar. | `NUCLEO.md` §6 |

### Etapa 4 (`J = S_J + A`)

| id | objeto | estado | nota | ref |
|---|---|---|---|---|
| `J` | `J = S_J + A` | ⊢ | Jacobiano del juego de reglas; descomposición de Bendixson (simétrica + antisimétrica). | Lema 2, Proposición 7 |
| Teo1 | Teorema 1 | ⊢ | Estabilidad local exacta: `θ*` estable ⟺ `J` positivo-estable. | §4.5.4 |
| RR | Reina Roja de reglas | ⊢ | Régimen rotacional: `Re λ≤0` con `Im λ≠0` — exige `A≠0`. | Definición 9 |
| Prop.8 | Proposición 8 (LQ) | ⊢ | Caso lineal-cuadrático resuelto en forma cerrada: tres regímenes exactos. | §4.5.6 |
| Hecho5 | Hecho 5 (Borkar) | ~ | Aproximación estocástica a dos escalas — importada, no re-probada aquí. | §4.5.2 |
| Prop.12 | Proposición 12 | ⊢ | `A = ½(Σ−Σᵀ)`: el bivector de la Reina Roja es retroalimentación pura del equilibrio rápido, nunca los Hessianos congelados. | Apéndice L |
| Prop.13 | Proposición 13 (`m=2`) | ⊢ | `det J = det S + ‖B_A‖²`: la parte rotacional nunca desestabiliza sola a `m=2` — a veces estabiliza. | Apéndice L, `coq/theories/BivectorLagrange.v` |
| Cor.4 | Corolario 4 (árbol de decisión) | ⊢ | A `m=2`, `(tr S, det S, ‖B_A‖)` decide el destino total: silla / atractor-fijo / Reina Roja / filo / degenerado. | Apéndice L |
| Prop.15 | Proposición 15 (Poincaré–Bendixson) | ⊢ | A `m=2`, el caos-acotado es **imposible** para el juego lento de reglas — hace falta `m≥3`. | Apéndice L |
| Obs.7 | Observación 7 | ⊢ | `A` (y `B_A`, y la Reina Roja) es **no identificable** a reglas quietas — análogo de la Observación 2 un piso más arriba. | Apéndice L |
| Prop.17 | Proposición 17 (test de dos niveles) | ⊢ | Sondeando eje por eje se estima `Σ̂`, `Â`, `B̂_A`: el destino del juego de reglas es un protocolo de medición, no introspección. | Apéndice L |
| Cor.5 | Corolario 5 (acoplamiento de escalas) | ⊢ | `ω²(1-sgn(a₀c₀)ρ²)=2` exacto en LQ: la frecuencia del ciclo de reglas y `ρ` de la capa rápida, acoplados en forma cerrada. | §4.5.6 |

### Clifford / bivector

| id | objeto | estado | nota | ref |
|---|---|---|---|---|
| val-mv | valencia multivector | ⊢ | `α_mv = ⟨N,C⟩ + N∧C`: grado 0 de siempre, grado 2 el conflicto que el escalar descarta. | Definición 10 |
| `B_A` | bivector de `A` | ⊢ | `A` es, salvo isomorfismo `Λ²(ℝᵐ)≅𝔰𝔬(m)`, un bivector de Clifford — no sólo una analogía. | Lema 3, Corolario 2 |
| `κ` | `κ(P,E) = b^P b^E` | ~ | Acoplamiento de Clifford entre las dos conductas — capa propuesta, no reemplazo de nada probado. | Definición 11 |
| Prop.9 | Proposición 9 | ⊢ | El bivector se anula en el acierto, norma exactamente 1 en cualquier error — cuantizado, no gradual. | Apéndice L.3, `coq/theories/BivectorLagrange.v` |
| Prop.11 | Proposición 11 (Lagrange) | ⊢ | `⟨κ⟩₀² + ‖⟨κ⟩₂‖² = ‖b^P‖²‖b^E‖²`: alineamiento y desacuerdo son coseno/seno del mismo ángulo. | Apéndice M |
| Prop.14 | Proposición 14 | ⊢ | La ortonormalidad no era necesaria — basta autodominancia de Gram; da tasa exponencial y umbral `T*` exactos. | Apéndice L.3 |
| Obs.5 | Observación 5 | — | `b^P∧b^E` y `B_A` **no** coinciden en el caso LQ bajo ninguna de las dos lecturas canónicas — contraejemplo explícito con `a₀=1`. | Apéndice M.3 |
| Obs.6 | Observación 6 | ⊢ | El grado 2 agregado y `H(w)` miden la misma masa fuera de blanco `1−w_i*` — funcionales distintos, colapso conjunto. | Apéndice L.3 |
| Obs.8 | Observación 8 | ⊢ | Si `w` se lee como política de muestreo (lectura propuesta, no consecuencia de Def. 1–4 — la lectura misma es `~`, lo que sigue de ella es `⊢`): la opcionalidad ejercida por paso es `H(w)` exactamente, y el techo `ln#{V_i distintos}` distingue "certeza sin muerte" de `</s>` (ambos `H(w)→0`, techo distinto). | Apéndice L.3 |
| Prop.16 | Proposición 16 (dimensión general) | ⊢ | `e₂(J)=e₂(S)+‖B_A‖²` a toda dimensión; a `m=3`, `det J=det S+ωᵀSω` y criterio Routh-Hurwitz completo; refuta que `‖B_A‖` sola decida más allá de `m=2`. | Apéndice L |

### Discreto / AC

| id | objeto | estado | nota | ref |
|---|---|---|---|---|
| Wolfram | clases de Wolfram | ≈ | 4 clases de comportamiento asintótico — la alineación con `Λ` es heurística, no equivalencia. | Apéndice G.3 |
| Prop.5 | Proposición 5 | ⊢ | AC clásico = atención a temperatura cero, bajo autodominancia de Gram. | Apéndice G.1 |
| tab-per | tabla periódica F1–F8 | ≈ | Mapa regla×destino independiente de la teoría; los vacíos dominan la fila heterogénea — el sentido de tabla periódica. | `sources/tabla-periodica-extensiva.md` |
| bisim | bisimulación | ⊢ | `F_CA = lím(T→0) G_att(T)∘φ`: semi-conjugación en el límite, no puntual. | Apéndice G.1 |
| Obs.2 | Observación 2 | ⊢ | No-identificabilidad: sin excitación persistente, ningún estimador identifica el parámetro. | `Pursuit.v` |
| Leven | distancia de Levenshtein | ≈ | `d_L(x_t,x_t+τ) ≤ 2δ` bajo traslación, independiente del tamaño del patrón — candidata a "identidad bajo locomoción". | `sources/automatas-celulares.md` §6b |
| still | still life no aprende | ⊢ | Consecuencia directa de la Observación 2: sin variación propia, no hay nada que identificar. | `ideas_main.md` |

### Información

| id | objeto | estado | nota | ref |
|---|---|---|---|---|
| `H(w)` | entropía | ⊢ | Entropía de la conducta: máximamente enfocada cuando `H(w)→0`. | Apéndice C |
| resp | respuesta / susceptibilidad | ⊢ | `∂b/∂N=(1/T)Cov_w(V,C)` — fluctuación-disipación de Kubo (1957) instanciada en la Definición 1. | Apéndice C, `coq/theories/FluctuationDissipation.v` |
| empow | empowerment / opcionalidad | ≈ | `𝔈 ≤ ln\|alfabeto\|` — cota de capacidad de canal para "seguir jugando" más allá de sobrevivir. | §2.3, desarrollo en Apéndice E |
| combi | complejidad combinatoria | ∅ | Tokens del diccionario como conjunto formal con reglas de combinación — sin resultado propio más allá de la cota elemental. | `sources/complejidad-combinatoria.md` |

### Frontera abierta (propuestas sin desarrollar)

| id | objeto | estado | nota | ref |
|---|---|---|---|---|
| diso | disonancia de reglas | ∅ | Plomp–Levelt / Sethares — exige generalizar la Proposición 8 a frecuencias propias por jugador. | §5 ítem 6 |
| perco | percolación explosiva | ∅ | Achlioptas et al. — candidata para "dependencia de caminos" sobre la frontera crítica. | §5 ítem 7 |
| interp | J-lens / espacio-J | ∅ | Gurnee et al. 2026 — puente instrumental; homónimo fuerte, no es el mismo objeto que `J=S_J+A`. | §5 ítem 8 |
| net-sci | preferential attachment / Schelling | ∅ | Citado en §1 — sin desarrollar. | §1 |
| rever | operador de reversión | ∅ | `k̃` — el producto correcto para multivectores generales; identidad para vectores puros (todo lo que usa hoy el paper). | `sources/clifford.md` |
| simpli | complejo simplicial | ∅ | Grado-k ↔ (k+1)-clique — conecta con "la red de `S`" de `NUCLEO.md` §10, sin desarrollar. | `sources/clifford.md` |
| dr-bridge | puente atención-lineal ↔ delta rule | ~ | La capa rápida de §4.5.7 no es atómica: TTT expone una escala de token con la misma *forma* de contracción (`<1` en radio espectral) que `ρ(A)<1`, un piso más abajo. Staged, no aplicado. | `sources/delta-rule-sequence-layers.md §7.2` |
| dr-A0 | desenrollado TTT condicional a `A=0` | ~ | El juego lento = otra capa de atención sólo si `A≡0` en un entorno del estacionario (juego potencial); se rompe en la Reina Roja de reglas. Falta mostrar que el potencial local es además cuadrático. | `sources/delta-rule-sequence-layers.md §7.4` |
| dr-osdn | OSDN `D_t` = diagonal de fluctuación-disipación | ⊢ | `D_t≈diag(w)⊙(1−w)`, confirmado línea por línea contra `∂w/∂α` de Apéndice C — sin los términos cruzados `−w_iw_j`. | `sources/delta-rule-sequence-layers.md §3` |
| dr-lev | pérdida delta rule = costo de edición H.9 | ⊢ | Bajo `φ=W_v`, el paso de SGD del delta rule y el costo ponderado por embedding del Addendum a H.9 son la misma fórmula, no una analogía. Coq-verificado. | `coq/theories/DeltaRuleSequence.v`, `LevenshteinHammingBound.v` |

### Meta / formal

| id | objeto | estado | nota | ref |
|---|---|---|---|---|
| Gödel | indecidibilidad | ~ | ¿Dónde cae el marco entero como sistema formal? — pregunta abierta, no paso de carga. | `sources/godel-lagrange-wittgenstein.md` |
| Lagr | interpolación de Lagrange | ⊢ | Existencia de una regla que ajusta finitos pares — no implica alcanzabilidad como atractor. | `sources/godel-lagrange-wittgenstein.md` |
| Coq | formalización Coq | ⊢ | 9 teorías compilan, 0 admits, verificadas vía jsCoq/WASM — `coq/tests/` no revisado todavía. | `coq/README.md` |
| NFL | No Free Lunch | ⊢ | Sin subjetividad universalmente mejor a priori — pero en coevolución sí hay ganadores, fijados por `γ/\|λ\|`. | `sources/no-free-lunch.md` |
| Witt | significado = uso | ≈ | Los pesos `w` cuantifican el uso-en-contexto — puente conceptual, no identidad con el significado. | `NUCLEO.md` §0 |

---

## Relaciones (aristas)

Formato: `origen → destino` · estado · qué dice esa conexión.

### Núcleo

| relación | estado | qué dice |
|---|---|---|
| `P → b` | ⊢ | `b^P` es la conducta de `P`, realizada como atención |
| `E → b` | ⊢ | `b^E` tiene la misma forma, del lado del entorno |
| `b → γ` | ⊢ | `γ` mide cómo reacciona `E` al esfuerzo de `P` |
| `γ → 𝓛` | ⊢ | `𝓛 := 1−γ` (Definición 4) |
| `γ → filo` | ⊢ | `γ=1` es el filo de Corolario 1 |
| `λ' → filo` | ⊢ | `\|λ\|=1` es el mismo filo, un nivel más general |
| `Λ → filo` | ⊢ | `Λ=0` es el mismo filo, régimen no lineal |
| `filo → Prop.12` | ⊢ | Proposición 12 acota `\|Im λ\|` por el margen de contracción de la capa rápida — primera desigualdad real entre escalas |
| `no-int → γ` | ⊢ | a `v` constante se mide `u(v)` pero no `γ` |
| `no-int → Obs.2` | ⊢ | misma prueba de no-identificabilidad, aplicada al AC |
| `no-int → Gödel` | ⊢ | irreducibilidad computacional ≡ no-introspección — misma moraleja, teoremas independientes |

### Etapa 4

| relación | estado | qué dice |
|---|---|---|
| `J → Teo1` | ⊢ | Teorema 1: estabilidad local ⟺ `J` positivo-estable |
| `J → RR` | ⊢ | Reina Roja de reglas = espectro con `Im λ≠0`, `Re λ≤0` |
| `Teo1 → Hecho5` | ~ | Teorema 1 lee los atractores locales de la EDO que Hecho 5 importa sin re-probar |
| `Prop.8 → RR` | ⊢ | el caso LQ exhibe la Reina Roja en forma cerrada |
| `Prop.8 → J` | ⊢ | `J` en forma cerrada, `(1/D)·[[1−c₀,a₀−1],[1+c₀,1+a₀]]` |
| `J → Prop.12` | ⊢ | `A = ½(Σ−Σᵀ)`: descompone `J` en Hessianos congelados + retroalimentación |
| `Prop.12 → RR` | ⊢ | sin retroalimentación (`∂θx*=0`) la Reina Roja es imposible |
| `J → Prop.13` | ⊢ | a `m=2`: `det J = det S + ‖B_A‖²` |
| `Prop.13 → B_A` | ⊢ | el criterio exacto se escribe en vocabulario de bivector |
| `Prop.13 → Cor.4` | ⊢ | ensamblaje directo en árbol de decisión total sobre los seis destinos |
| `Cor.4 → RR` | ⊢ | la rama Reina Roja del árbol es exactamente la Definición 9 |
| `Cor.4 → Prop.15` | ⊢ | el árbol local se completa con una imposibilidad global (Poincaré–Bendixson) |
| `Prop.15 → Prop.16` | ⊢ | la imposibilidad a `m=2` motiva preguntar qué sobrevive a dimensión general |
| `Obs.7 → Prop.12` | ⊢ | `A` no identificable en reposo — consecuencia directa de que `A` es retroalimentación (Σ), no Hessianos |
| `Prop.17 → Obs.7` | ⊢ | el sondeo de dos niveles es la respuesta constructiva a la no-identificabilidad |
| `Prop.17 → Cor.4` | ⊢ | el estimador `(tr Ŝ, det Ŝ, ‖B̂_A‖)` alimenta directamente el árbol de decisión |
| `Cor.5 → Prop.12` | ⊢ | instancia LQ exacta de la cota cruzada de escalas de la Proposición 12(ii) |
| `Cor.5 → Prop.8` | ⊢ | sustitución directa de `ρ(M)` (Prop. 3(i)) en la frecuencia del ciclo (Prop. 8(iv)) |

### Clifford / bivector

| relación | estado | qué dice |
|---|---|---|
| `val-mv → Prop.9` | ⊢ | el grado 2 se anula en el acierto, unitario en cualquier error |
| `val-mv → B_A` | ⊢ | el bivector de la valencia y `A` son el mismo tipo de objeto |
| `J → B_A` | ⊢ | Corolario 2: `A = ι(B_A)`, isomorfismo `Λ²(Θ)≅𝔰𝔬(m)` |
| `Prop.9 → Prop.5` | ⊢ | el puente AC↔atención vive enteramente en grado 0 |
| `Prop.9 → Prop.14` | ⊢ | Proposición 14 cuantifica la tasa con la norma del bivector de la Proposición 9 |
| `Prop.9 → Obs.6` | ⊢ | base ortonormal de bivectores unitarios ⇒ `‖grado-2 agregado‖² = ‖w‖² − w_i*²` |
| `Obs.6 → H(w)` | ⊢ | ambas miden la misma masa fuera de blanco `1−w_i*`, sin ser la misma cantidad |
| `κ → B_A` | — | Observación 5: `b^P∧b^E` y `B_A` **no** coinciden en LQ — contraejemplo explícito `a₀=1` |
| `κ → Prop.11` | ⊢ | identidad de Lagrange: grado 0 y grado 2 de `κ` son coseno/seno del mismo ángulo |
| `κ → γ` | — | Observación 4: `⟨κ⟩₀` y `γ` son observables libres — probado que no hay relación genérica |
| `κ → diso` | ∅ | Prop. 11 da un ángulo estático, no dos frecuencias propias — no alcanza para un modelo de disonancia |
| `Prop.14 → bisim` | ⊢ | genera el candidato explícito para la métrica de bisimulación que L.3 dejaba abierta |
| `B_A → Prop.16` | ⊢ | generaliza `det J = det S + ‖B_A‖²` a toda dimensión (`e₂`) y a `m=3` en forma cerrada |
| `Prop.13 → Prop.16` | — | el eslogan "la rotación nunca desestabiliza sola" **no** generaliza a `m≥3` — refutación explícita, contraejemplo `S=diag(1,1,-1)` |
| `val-mv → rever` | ∅ | el producto geométrico plano no es el correcto para multivectores generales — reversión `k̃` sí |
| `val-mv → simpli` | ∅ | grado-k también se lee como (k+1)-clique de un complejo simplicial |

### Discreto / AC

| relación | estado | qué dice |
|---|---|---|
| `Prop.5 → Wolfram` | ≈ | la alineación 4-clases↔Λ sigue siendo heurística, no equivalencia |
| `Prop.5 → tab-per` | ⊢ | F8 (co-aprendizaje) es donde vive la etapa 4 blanda; el AC duro es su sombra `T→0` |
| `Prop.5 → Prop.14` | ⊢ | la ortonormalidad no era necesaria — Gram basta, con tasa y `T*` exactos |
| `Prop.5 → bisim` | ⊢ | el puente es una semi-conjugación en el límite |
| `b → Prop.5` | ⊢ | a `T→0` la conducta colapsa a una tabla de reglas |
| `Obs.2 → still` | ⊢ | un still life no varía ⇒ no puede aprender su propia regla |
| `still → Leven` | ∅ | `d_L(x_t,x_t+τ)≤2δ` da una candidata de "identidad bajo locomoción" — el glider como caso mínimo |
| `Leven → λ'` | ∅ | lectura discreta de `λ'`: conservar la forma cambiando de posición |
| `tab-per → Wolfram` | ⊢ | F1 (una regla fija) reencuadra las cuatro clases de Wolfram |

### Información

| relación | estado | qué dice |
|---|---|---|
| `H(w) → filo` | ⊢ | `H(w)` ni es 0 ni su techo en la banda donde "sigue jugando" |
| `H(w) → empow` | ≈ | extremos de entropía ↔ máxima incertidumbre / máxima certeza, `<s>`/`</s>` |
| `empow → combi` | ⊢ | `𝔈 ≤ ln\|alfabeto\|` — cota estándar de capacidad de canal |
| `empow → Obs.8` | ⊢ | bajo la lectura de muestreo, la cota citada se vuelve exacta y `H(w)` es la opcionalidad ejercida |
| `Obs.8 → H(w)` | ⊢ | `I(acción;p_{t+1})=H(w)` bajo canal determinista — distingue "certeza sin muerte" de `</s>` |
| `combi → tab-per` | ∅ | diccionario de tokens ↔ vecindarios posibles del AC — sin resultado propio |
| `resp → no-int` | ≈ | mismo instinto que la Observación 2 (perturbar revela sensibilidad), variable distinta (`N` vs `γ`), sin identidad formal entre ambas |
| `Coq → resp` | ⊢ | `FluctuationDissipation.v` prueba el caso escalar, `n` regiones general, 0 admits |

### Frontera abierta

| relación | estado | qué dice |
|---|---|---|
| `diso → Prop.8` | ∅ | exige generalizar el caso LQ a frecuencias propias por jugador |
| `perco → filo` | ∅ | candidata para formalizar dependencia de caminos sobre la frontera crítica |
| `interp → J` | ∅ | ⚠ homónimo fuerte: el "espacio-J" de Gurnee et al. no es `J=S_J+A` |
| `net-sci → E` | ∅ | preferential attachment / puntos de Schelling — citado, sin desarrollar |
| `dr-bridge → Prop.5` | ~ | mismo puente `T→0` atención↔régimen duro, un piso más abajo (nivel de token vs. capa) |
| `dr-A0 → J` | ~ | condiciona el desenrollado TTT a la parte simétrica de `J`; se rompe donde `A≠0` |
| `dr-A0 → Prop.13` | ~ | donde el desenrollado se rompe (`A≠0`), el criterio giroscópico es precisamente lo que puede rescatar la estabilidad |
| `dr-osdn → resp` | ⊢ | el precondicionador de OSDN estima la misma covarianza de fluctuación-disipación que `resp`, restringida a la diagonal |
| `dr-lev → Leven` | ⊢ | misma familia de costo de edición; ahora con fórmula exacta coincidente vía `φ=W_v`, no sólo alineación heurística |

### Meta / formal

| relación | estado | qué dice |
|---|---|---|
| `Lagr → Gödel` | ~ | existencia de regla ≠ alcanzabilidad; ¿dónde cae el marco como sistema formal? |
| `Coq → Teo1` | ⊢ | `SlowRuleGameLQ.v` verifica la Proposición 8 con 0 admits |
| `Coq → Obs.2` | ⊢ | `Pursuit.v` verifica la no-identificabilidad con el MVT real de `Coq.Reals` |
| `Coq → Prop.9` | ⊢ | `BivectorLagrange.v` verifica los dos casos (acierto/error) vía la identidad de Lagrange, en dimensión general |
| `NFL → γ` | ⊢ | sin subjetividad universalmente mejor a priori; en coevolución el ganador lo fija `γ/\|λ\|` |
| `Witt → b` | ≈ | los pesos `w` cuantifican el uso-en-contexto — puente conceptual |

---

**Cómo mantenerlo en sync.** Al agregar un resultado nuevo al paper: (1) agregá o editá la
fila correspondiente acá primero (nodo si es un objeto nuevo, arista si es una relación
nueva entre objetos existentes); (2) corré `python analysis/build_mapa.py` para propagar
el cambio a `artifacts/mapa-conceptual.html` (ya no hace falta editar sus arrays a mano);
(3) si el objeto ya vive en `NUCLEO.md`, no dupliques la explicación completa acá — esta
tabla es sólo el grafo (qué se conecta con qué y con qué estatus), no una segunda copia de
la nota conceptual.
