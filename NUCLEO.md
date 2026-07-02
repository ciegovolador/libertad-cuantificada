# NÚCLEO

Columna vertebral del proyecto: cada concepto en una línea, mezcla de **fórmula**
e **índice conceptual**. Vocabulario compartido entre Claude Code y Claude Science,
y entre los intermedios (`sources/`) y el escrito final (`manuscript/paper.md`).
Si un término cambia acá, cambia en todos lados.

Dos niveles y no confundirlos:
**(a) conducta instantánea** = `(V·N)/C` realizada como atención;
**(b) libertad dinámica** = margen del juego de dos conductas, `1 − β` (escalar) que
se generaliza al **espectro** del mapa acoplado. El núcleo del paper es (b).

Notación: `p` persona, `E` entorno (regiones `eᵢ`), `v` esfuerzo propio, `u`
esfuerzo de la meta, `s` brecha, `β` acoplamiento. Tabla canónica completa (con
colisiones resueltas) al pie. Fuentes:
`[L]` = `sources/lewin-former-session.md`, `[P]` = `sources/problema-persecucion-destino-movil.md`.
Equivalencias con la bibliografía externa: `sources/bibliografia.md` § Concordancia.

---

## 0. Origen: la libertad como (V·N)/C

- **definición original** — `libertad₀ = Subjetividad / Condiciones`.
- **subjetividad `S`** — `S = Valores · Necesidades` (`V·N`): lo que algo vale para alguien *según lo que necesita*.
- **forma compacta** — `libertad₀ = S / C = (V·N) / C`.
- **se muda a atención** — `(V·N)/C` es la **conducta** de la persona: `N`→ consulta (necesidad), `C`→ normalización por las condiciones que compiten, `V`→ valores de las regiones.
- **relación entre niveles** — `(V·N)/C` da la conducta *en un instante*; `1 − β` mide si el *juego* de conductas contrae (libre) o amplifica (cautivo).

## 1. Conducta instantánea = campo de Lewin `[L]`

- **B = f(P, E)** — la conducta es función de persona y entorno; solo el presente (contemporaneidad).
- **necesidad N** — `Q = W_q p` — la persona proyecta lo que busca.
- **valencia** — `αᵢ = (W_q p)ᵀ (W_k eᵢ)` — necesidad ↔ condición_i; bilineal ⇒ campo subjetivo.
- **condiciones C** — keys `K = W_k eᵢ`; pesos `wᵢ = softmax(αᵢ/√d)` con normalizador `Z = Σⱼ exp(αⱼ/√d)` (dividir por `Z` = dividir por las condiciones).
- **valores V** — `W_v eᵢ` — lo que cada región vale/contiene.
- **conducta** — `b = Σ wᵢ (W_v eᵢ)` = `(V·N)/C` realizado; un **vector de transformación** (el *output* del agente, como el de un LLM), no una etiqueta.
- **locomoción** — `p_{t+1} = p_t + η·b_t` (stream residual).
- **tensión** — distancia al estado-meta `p*`. · **barrera estática** — `wᵢ → 0`: región inaccesible aunque cercana.

## 2. Simetría persona–entorno: dos matrices `[L]`

- **misma forma para E** — el entorno tiene sus propios `V, N, C` ⇒ su conducta `b_E` (con atractor `e*`).
- **entorno ≈ inconsciente** — lectura: `P` = agente consciente (necesidad que consulta); `E` = campo/inconsciente que también quiere y responde.
- **B = f(P, E) sobre dos matrices** — `P` y `E` como matrices; la conducta es una función de ambas.
- **autodestilación** — cada modelo con teacher EMA. · **λ** = **identidad** de `P` (continuidad de sí; peso de la autodestilación) · **μ** = **norma** de `E` (cultura / inconsciente).

## 3. Persecución = maximización de transiciones `[P]`

- **transiciones** — las conductas alcanzables de `P` en `E`; el modelo de persecución las define y `P` las **maximiza**.
- **entorno adversario** — `E` maximiza **las propias**; la "meta móvil" es `E` persiguiendo su óptimo. El fin último no es una meta sino **seguir jugando** (§5).
- **combustible = costo de aprendizaje** — `F`: moverse y sondear cuesta; aprender el régimen tiene precio (control dual).
- **brecha** `ṡ = u − v` · **tasa de cierre** `r = v − u` · **acoplamiento** `β = du/dv` · **margen** `1 − β = dr/dv` · **alcanzabilidad**: ∃ `v` con `v > u(v)`.

## 4. Tricotomía (signo de 1 − β) `[P]`

- **Zenón** — `β < 1` — acelerar cierra más rápido — alcanzable (asintótico pero finito).
- **cinta** — `β = 1` — acelerar no cambia nada — filo de cuchillo.
- **Reina Roja** — `β > 1` — acelerar cierra menos o abre — empujar es contraproducente.

## 5. Dinámica: transformaciones, secuencia y juego

- **estados = matrices, transiciones = transformaciones** — modelamos `P`, `E` y sus cambios como **operadores**.
- **conducta = vector de transformación** — `b` es el *output* del agente por paso, como el de un LLM; se aplica al estado, no es una etiqueta.
- **vida = secuencia autoregresiva** — `p_{t+1} = p_t + η·b_t`; va del token de inicio `<s>` (**nacimiento**) al de fin `</s>` (**muerte**).
- **objetivo = seguir jugando** — `P` y `E` no juegan para *ganar* (alcanzar `</s>`) sino para **continuar** (diferir `</s>`): juego **infinito** vs **finito** (Carse 1986).
- **sin acoplamiento** — `β = 0` (el entorno no responde): `P` se autorregula sola; libertad máxima (`1 − β = 1`).
- **con acoplamiento** — `β ≠ 0`: hay **feedback** entre `P` y `E`; el régimen lo da el **espectro** del mapa acoplado (autovalores del Jacobiano en el punto fijo; radio espectral `ρ`), generalización del margen escalar `1 − β`. Ojo: `λ` (identidad) y `μ` (norma) **no** son autovalores:
  - **contractivo** (radio espectral < 1) — `b_t → 0`: **equilibrio dinámico** (punto fijo; teoría de juegos; cuasi-equilibrio de Lewin).
  - **expansivo** (radio espectral > 1) — feedback que se **potencia** (positiva o negativamente): fuga / escalada (Reina Roja).
- **autovectores** — modos invariantes del juego: las direcciones que ni `P` ni `E` cancelan.

## 6. Libertad (la juntura — núcleo del paper)

- **definición** — `𝓛 = 1 − β = dr/dv` — progreso neto por unidad de esfuerzo; **libre** ⟺ `β < 1`; grado = `|1 − β|`.
- **versión operador** — libre = el juego **contrae** en las direcciones de `P`; el escalar `1 − β` ↦ **gap espectral**.
- **no-introspección** — a `v` constante se mide `u(v)` pero no `β`: Zenón y Reina Roja son indistinguibles.
- **test** — `β̂ = 1 + Δṡ/Δv` (excitación persistente: hay que *variar* `v`); con ruido, SPRT de Wald sobre `H₀: β ≥ 1`.
- **barrera dinámica** — `β > 1` no está en el espacio vital, está en el **acoplamiento**.
- **vida** — libre = poder **seguir jugando** (`β < 1` deja continuar); cautivo = el campo empuja tu `</s>` (`β > 1`).

## 7. Cuatro desenlaces (opciones de libertad)

- **el individuo crece en el entorno** — `λ ≫ μ`: liderazgo / cambio social (`P` expande sus transiciones).
- **el entorno reduce la libertad del individuo** — `μ ≫ λ`: socialización / captura (`β` alto).
- **equilibrio dinámico** — contracción balanceada; ambos coexisten en un punto fijo.
- **autovectores** — modos estacionarios: coexistencia estructurada (cada uno conserva sus direcciones propias).

## 8. Ejemplo concreto: autómatas celulares (Life, Wolfram)

- **el mapeo** — el **tablero** = entorno `E`; un **subset de celdas** (un patrón) = persona `P`; las **reglas** de actualización = la interacción / acoplamiento `β`.
- **Conway, Game of Life** — reglas locales de nacimiento / supervivencia / muerte por vecindario; todo emerge de ellas:
  - **glider / nave** = **locomoción**: un patrón que se traslada por el tablero (`p_{t+1} = p_t + η·b_t`).
  - **still life** (bloque, colmena) = `b → 0`: punto fijo / equilibrio dinámico.
  - **oscilador** (blinker, pulsar) = **autovector**: modo periódico invariante.
  - **cañón de gliders / puffer** = **seguir jugando** (juego infinito): genera estructura sin fin, difiere `</s>`.
  - **semilla** = `<s>` (nacimiento) · **patrón que se extingue** = `</s>` (muerte) · **eater / muro** = **barrera**.
- **Wolfram, A New Kind of Science** — las **cuatro clases** de comportamiento ≈ nuestros regímenes:
  - **Clase 1** (homogéneo, se apaga) = colapso a un `</s>` trivial.
  - **Clase 2** (fijo / periódico) = `b → 0` / autovectores (contractivo, `ρ < 1`).
  - **Clase 3** (caótico, regla 30) = expansivo (`ρ > 1`), fuga.
  - **Clase 4** (estructuras complejas que interactúan, regla 110 Turing-completa) = el **filo del caos**: el régimen del **juego infinito**, donde la libertad es más rica.
- **irreducibilidad computacional** — no hay atajo: para saber el régimen hay que **correr** la dinámica = nuestra **no-introspección** (perturbar y mirar) y el **costo de saber**.
- **fuentes** — Conway/Gardner 1970; Wolfram 1984 (cuatro clases), 2002; Cook 2004 (regla 110 universal).

## 9. Trasfondo estático (previo al destino móvil) `[P]`

- **consumo en U** — `g(v) ≈ c/v + a + k·v²` (`k` = coef. aerodinámico, no la conducta `b`). · **sweet spot** — `v* = (c/2k)^{1/3}` (máxima economía; nunca `v < v*`).
- **incógnita** — con `D` (o `u`) desconocida no hay óptimo calculable: minimax / chance-constrained / adaptativo.

## 10. Procedencia de la forma `[L]`

- valencia = `QKᵀ`, pesos = softmax, conducta = agregación por `V`, locomoción = residual (atención, Vaswani 2017).
- juego `λ, μ` = dos redes adversariales que se autodestilan (teachers EMA).

---

## Tabla de símbolos (canónica)

Un símbolo, un significado. La columna *nota* marca las colisiones que se
resolvieron y los homónimos peligrosos (mismo signo, otro sentido) dentro y
fuera del proyecto.

| símbolo | significado | nota |
|---|---|---|
| `P` / `p` | persona (entidad / estado, vector o matriz) | |
| `E` / `eᵢ` | entorno / región `i` | |
| `R` | número de regiones del entorno | se reserva `s` para la brecha; la fuente `[L]` usa `s` para este conteo |
| `n, m, d` | dims: estado, región, salida de conducta | `n` (dim) ≠ `N` (necesidad) |
| `N` | necesidad (lo que `P` busca) | se realiza como query `Q = W_q p` · `N ≡ Q` en Vaswani 2017 |
| `C` | condiciones (gatean la relevancia) | se realizan como keys `K = W_k eᵢ` · normalizador aparte `Z` |
| `V` | valores (lo que vale cada región) | se realiza como `W_v eᵢ` · `V` (valores) ≠ `v` (esfuerzo) |
| `S` | subjetividad `= V·N` | `libertad₀ = S/C` · ⚠ `S` (subjetividad) ≠ `s` (brecha) |
| `α` | valencia (afinidad `QKᵀ`) | ≡ *valence* de Lewin · en estadística `α` = error tipo I |
| `w` / `Z` | pesos de atención / su normalizador `Σⱼ exp(αⱼ/√d)` | `Z` es la "división por condiciones" |
| `b` | conducta = **vector de transformación** (output tipo LLM) | `b = 0` = punto fijo · ≠ `k` (aerodinámico) |
| `<s>` / `</s>` | nacimiento / muerte (tokens de inicio / fin) | vida = secuencia entre ambos; objetivo = diferir `</s>` |
| `η` | paso de locomoción | |
| `p*` / `e*` | estado-meta de `P` / atractor de `E` | antes `g(p)` y `c(E)`; se separan de `g(v)` (consumo) |
| `λ` / `μ` | **identidad** de `P` / **norma** de `E` | pesos de autodestilación; **no** son autovalores (→ `ρ`, `spec(J)`) |
| `τ` | tasa EMA del teacher (autodestilación) | |
| `s` | brecha (distancia a la meta) | |
| `u` / `v` | esfuerzo de la meta / propio | `ṡ = u − v` |
| `r` | tasa de cierre `v − u` | ≠ `R` (regiones), ≠ autonomía `A(v)` |
| `β` | acoplamiento `du/dv` | **≠ la `β` de Richardson (fatiga) ni la de Wald (error tipo II)** |
| `𝓛` | libertad `1 − β` | script; ≠ `L_P, L_E` (pérdidas de `[L]`) |
| `ρ`, `spec(J)` | radio espectral / espectro del mapa acoplado | generaliza `1 − β` al nivel operador |
| `F` / `Φ` | combustible = costo de aprendizaje / energía-potencial compartida | eran ambos `F` en `[L]`/`[P]`; se separan |
| estático: `D, T, g(v), A(v), c, a, k` | distancia, tiempo, consumo, autonomía, coef. ralentí / offset / aerodinámico | autonomía `A(v)` antes `R(v)` |

---

Referencias completas y verificadas: `sources/bibliografia.md`.
