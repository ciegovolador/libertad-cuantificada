# NÚCLEO

> **Documento interno de trabajo**, no una página para lectores: registro fechado de cómo se
> llegó a cada concepto, con correcciones encima. Quien llega al proyecto empieza por la
> [guía de lectura](manuscript/GUIA_DE_LECTURA.md); el texto canónico es `manuscript/paper.md`.

Columna vertebral del proyecto: una entrada por concepto, mezcla de **fórmula**
e **índice conceptual**. Vocabulario compartido entre los intermedios y el escrito
final. Si un término cambia acá, cambia en todos lados.

**Cómo cita este archivo al paper** (§0–11): `[Proposición 6][187a887c]` es un link por ID
—las 8 cifras son el comienzo del identificador permanente del resultado; el bloque del final
las completa—, y la etiqueta la mantiene al día `python3 analysis/doc_refs.py`, que también
falla si alguien escribe un número a mano. `§N` sin link es una sección de este archivo. Las
entradas desde §12 están fechadas y conservan la numeración de su fecha. Reglas completas:
STYLE_GUIDE §XVI.

Dos niveles y no confundirlos:
**(a) conducta instantánea** = `(V·N)/C` realizada como atención;
**(b) libertad dinámica** = margen del juego de dos conductas, `1 − γ` (escalar) que
se generaliza al **espectro** del mapa acoplado. El núcleo del paper es (b).
**Clarificación (no confundir con una tercera libertad)**: *libertad dinámica* es el eje
*en que se miden* las dos libertades —la entrada «dos rutas para cerrar el error», abajo— (meta `1−γ`, continuación `|λ|`), no
una libertad adicional. Explicación completa + trabajo pendiente (handoff 2026-08-31):
`sources/estado-nucleo-libertad-dinamica-y-trabajo-pendiente-2026-08-31.md`.

Notación: `p` persona, `E` entorno (regiones `eᵢ`), `v` esfuerzo propio, `u`
esfuerzo de la meta, `s` brecha, `γ` acoplamiento. Tabla canónica completa (con
colisiones resueltas) al pie. Fuentes:
`[L]` = `sources/lewin-former-session.md`, `[P]` = `sources/problema-persecucion-destino-movil.md`.
Equivalencias con la bibliografía externa: `sources/bibliografia.md` § Concordancia.

**Mapa de relaciones** — el mapa conceptual (`MAPA_CONCEPTUAL.md`): los objetos del marco y
sus relaciones, en tablas, con el vocabulario epistémico de las tablas del [Apéndice E][e8c0507c] del paper
(`✓`/`~`/`≈`/`∅`/`—`; acá en NUCLEO, `⊢` es «mecanizado», como en el paper); cada arista cita la proposición/observación exacta que la sostiene o
la refuta. `artifacts/web/mapa-conceptual.html` es la versión interactiva (grafo arrastrable),
regenerable con `analysis/build_mapa.py` (lee `MAPA_CONCEPTUAL.md`; si diverge, corré el script en
vez de editar el HTML a mano). Complementa este índice de texto, no lo reemplaza.

---

## 0. Origen: la libertad como (V·N)/C

- **definición original** — `libertad₀ = Subjetividad / Condiciones`.
- **subjetividad `S`** — `S = Valores · Necesidades` (`V·N`): lo que algo vale para alguien *según lo que necesita*. En el paper los valores se llaman **virtudes**, `Vᵢ = W_v eᵢ`, y son **de los dos**: la región `eᵢ` es del entorno y la lectura `W_v` con que se la valora es del agente ([Definición 1][66f7e1ad]).
- **`S` se cuantifica** — los embeddings (*word2vec*) miden valor y necesidad como **vectores**: la subjetividad hecha número (por eso importan).
- **puente simbólico: significado = uso** — lo que autoriza cuantificar `S`: si el significado es el uso (Wittgenstein 1953, vía la hipótesis distribucional), los pesos `w` del softmax sobre el contexto cuantifican el **uso-en-contexto**. Es un puente **conceptual**, no la afirmación de que la atención *sea* el significado (advertencia: forma ≠ significado, Bender–Koller 2020). Ver `godel-lagrange-wittgenstein.md` §2.
- **`C` = las condiciones** — lo que el mundo *permite*, tal como el agente lo reconoce: las capacidades / *tool-calling* a su alcance. `S/C` = deseo sobre lo posible. Como `V`, las condiciones son **de los dos**: `Cᵢ = W_k eᵢ`, la región del entorno reconocida por la clave del agente —que, a diferencia de `W_v`, su propia sorpresa sí reescribe ([Observación 5][d0a88d1b])—.
- **`S` = información, `C` = física (bits y átomos)** — una **lectura** de [Definición 2][35dbd699], no un teorema: las dos mitades leen las mismas regiones y las condiciones entran en las dos (pesos en `S`, solas en `Z(C)`); las separa el **papel**: `S` suma **virtudes**, lo que cada región produce —el lado **informacional**, *qué* computa el agente—; `Z(C)` suma sólo cuánto encaja cada región con la necesidad —el lado **físico**, la materia presente tal como el agente la reconoce—. En un AC, `C` es la **forma**: las configuraciones de celdas que la regla distingue; la configuración presente elige cuál está ahí a través de la consulta `N` ([Proposición 1][b4d563a4]). En un LLM: **`C` = lo que el harness pone delante del modelo** (contexto, memoria, tools) leído por sus claves; **`S` = lo que los pesos hacen con eso**. Bits y átomos no reparten dueños: las dos mitades combinan lecturas del agente con regiones del entorno. El harness **es** la memoria externa de la escalera de §8: `S` sola es un **autómata finito**; `S` + harness no acotado = **Turing-completa** (Pérez 2019). Reentrenar (percepción) mueve `W_q`, `W_k` —que entran en **las dos** mitades por `α`— y no `W_v`; cambiar el harness (acción) mueve las regiones `eᵢ`, y con ellas las condiciones y también las virtudes ([§4][1a842e16], tabla de rutas).
- **forma compacta** — `libertad₀ = S / C = (V·N) / C`.
- **se muda a atención** — `(V·N)/C` es la **conducta** de la persona: `N`→ consulta (necesidad), `C`→ condiciones (claves), `V`→ virtudes de las regiones (cada región del entorno leída por el criterio de valor `W_v` del agente). **Identidad bajo dos convenciones**: `V·N` = numerador sin normalizar `S = Σᵢ exp(⟨N,Cᵢ⟩/T)·Vᵢ` (agregación de `V` por la afinidad `N·C`) y `/C` = normalización por la partición `Z(C)`; así `(V·N)/C = S/Z = softmax(QKᵀ/T)·V` (exacto; `T = √d` en un transformer estándar). `C` entra dos veces por **un solo softmax** (numerador + `Z`), es una sola cantidad, no dos. Ver `formula-sc-transformers.md`.
- **tres lecturas equivalentes de `(V·N)/C`** — **atención** (Vaswani) · **ciclo de codificación predictiva** (`N`=prior, `b`=posterior; inferencia activa = entorno-jugador §2; Friston 2010) · **promedio térmico** (`Z`=función de partición, `𝓕=−ln Z`=energía libre; `softmax`=Gibbs). Correspondencia término a término en `cuadro-comparativo-teorias.md` y paper [Apéndice C][ab92906d].
- **dos rutas para cerrar el error (inferencia activa) = los dos términos de `S/C` = las dos libertades** — minimizar el error tiene dos caminos: cambiar el **modelo** (**`S=V·N`**, numerador: percepción/aprendizaje —re-necesitar `N` y re-reconocer `C`: la sorpresa reescribe el enrutamiento `W_q`, `W_k`—; revalorar `V` no está a su alcance, [Observación 5][d0a88d1b], y por eso enrutamiento/valor no coincide con numerador/denominador, [Observación 17][e5ffe6cd]) **o** cambiar las **condiciones** (**`C`**, denominador: acción sobre `E`). **Ninguna es un escape libre**: `C` está acoplada por `γ` (el entorno reacciona al esfuerzo); `S` está acoplada por **`μ'/λ'`** (la cultura/norma `μ'` moldea la subjetividad y se instala como priors; **memética**, Dawkins 1976; ⇄ la subjetividad moldea la percepción). Por eso son las **dos libertades**: acción ↔ libertad-de-meta `1−γ`; percepción ↔ libertad-de-continuación `|λ|` (¿cambiarse sin disolverse en la cultura?). Timescale/LLM: acción = **tokens/contexto** (rápido); percepción = **parámetros/pesos** (lento, el aprendizaje que la cultura imprime). Cambiar el mundo vs cambiarse; Lewin: `E` vs `P`.
- **sin `S` universalmente mejor; el ganador lo fija el acoplamiento** — a entorno desconocido ninguna subjetividad domina en promedio (No Free Lunch, Wolpert–Macready 1997); pero en coevolución con self-play **sí hay almuerzos gratis** (Wolpert–Macready 2005): el juego P–E concreto es determinado, y quién gana lo fija el **acoplamiento** `γ`/`|λ|` — eso es resultado del proyecto, no de NFL. Ver `no-free-lunch.md`.
- **relación entre niveles** — `(V·N)/C` da la conducta *en un instante*; `1 − γ` mide si el *juego* de conductas contrae (libre) o amplifica (cautivo).

## 1. Conducta instantánea = campo de Lewin `[L]`

- **B = f(P, E)** — la conducta es función de persona y entorno; solo el presente (contemporaneidad).
- **necesidad N** — `Q = W_q p` — la persona proyecta lo que busca.
- **valencia** — `αᵢ = (W_q p)ᵀ (W_k eᵢ)` — necesidad ↔ condición_i; bilineal ⇒ campo subjetivo.
- **condiciones C** — keys `K = W_k eᵢ`; pesos `wᵢ = softmax(αᵢ/T)` con temperatura `T` (`T = √d` en el transformer; `T→0` = AC duro, §8) y normalizador `Z = Σⱼ exp(αⱼ/T)` (dividir por `Z` = dividir por las condiciones).
- **virtudes V** (los «valores» del origen) — `Vᵢ = W_v eᵢ` — lo que cada región vale **para el agente**: la región `eᵢ` es del entorno, la lectura `W_v` es del agente, y su propia sorpresa no la mueve ([Observación 5][d0a88d1b]).
- **conducta** — `b = Σ wᵢ (W_v eᵢ)` = `(V·N)/C` realizado; un **vector de transformación** (el *output* del agente, como el de un LLM), no una etiqueta.
- **locomoción** — `p_{t+1} = p_t + η·b_t` (stream residual).
- **tensión** — distancia al estado-meta `p_meta`. · **barrera estática** — `wᵢ → 0`: región inaccesible aunque cercana.

## 2. Simetría persona–entorno: dos matrices `[L]`

- **misma forma para E** — el entorno tiene sus propios `V, N, C` ⇒ su conducta `b_E` (con atractor `e*`).
- **entorno ≈ inconsciente** — lectura: `P` = agente consciente (necesidad que consulta); `E` = campo/inconsciente que también quiere y responde.
- **B = f(P, E) sobre dos matrices** — `P` y `E` como matrices; la conducta es una función de ambas.
- **autodestilación** — cada modelo con su copia lenta (media móvil exponencial de sí mismo). · **λ'** = **identidad** de `P` (rigidez de la autodestilación, con su propio espectro `{1, 1−(λ'+β)}` —[Observación 18][e3b30f34]—; **no** es el autovalor `λ` de `L_E p = λ p`) · **μ'** = **norma** de `E` (su dual).

## 3. Persecución = maximización de transiciones `[P]`

- **transiciones** — las conductas alcanzables de `P` en `E`; el modelo de persecución las define y `P` las **maximiza**.
- **entorno adversario** — `E` maximiza **las propias**; la "meta móvil" es `E` persiguiendo su óptimo. El fin último no es una meta sino **seguir jugando** (§5).
- **combustible = costo de aprendizaje** — `F`: moverse y sondear cuesta; aprender el régimen tiene precio (control dual).
- **brecha** `ṡ = u − v` · **tasa de cierre** `r = v − u` · **acoplamiento** `γ = du/dv` · **margen** `1 − γ = dr/dv` · **alcanzabilidad**: ∃ `v` con `v > u(v)`.

## 4. Tricotomía (signo de 1 − γ) `[P]`

- **Zenón** — `γ < 1` — acelerar cierra más rápido — alcanzable (asintótico pero finito).
- **cinta** — `γ = 1` — acelerar no cambia nada — filo de cuchillo.
- **Reina Roja** — `γ > 1` — acelerar cierra menos o abre — empujar es contraproducente.

## 5. Dinámica: transformaciones, secuencia y juego

- **estados = matrices, transiciones = transformaciones** — modelamos `P`, `E` y sus cambios como **operadores**.
- **conducta = vector de transformación** — `b` es el *output* del agente por paso, como el de un LLM; se aplica al estado, no es una etiqueta.
- **vida = secuencia autoregresiva** — `p_{t+1} = p_t + η·b_t`; va del token de inicio `<s>` (**nacimiento**) al de fin `</s>` (**muerte**).
- **en la práctica** — *life2vec* (Savcisens+ 2024) hace justo esto: vidas como secuencias de eventos-token, prediciendo desenlaces hasta la mortalidad. Embeddings: *word2vec*; implementación mínima: *nanoGPT*. Ver `sources/bibliografia.md` §9.
- **objetivo = seguir jugando** — `P` y `E` no juegan para *ganar* (alcanzar `</s>`) sino para **continuar** (diferir `</s>`): juego **infinito** vs **finito** (Carse 1986).
- **en cálculo lambda** — seguir jugando = término **sin forma normal** (Ω = `(λx.xx)(λx.xx)`, se reduce a sí mismo); morir = llegar a **forma normal**; identidad `λ'` = **punto fijo** (combinador Y). Ver `calculo-lambda.md`.
- **sin acoplamiento** — `γ = 0` (el entorno no responde): `P` se autorregula sola; `𝓛 = 1 − γ = 1` (no es el máximo: con `γ < 0` el margen sube, [Corolario 1][35871d6b]).
- **caso ideal: la persona como autovector del entorno** — `L_E p = λ p` (`A v = λ v`, con `A = L_E` la acción lineal del entorno, `v = P`): `L_E` la devuelve **en su misma dirección**, escalada por `λ`. Es un **límite ilustrativo y raro**: casi ningún `p` es autovector.
- **`λ` no es `λ'`** — el **autovalor `λ`** de `L_E p = λ p` y la **identidad `λ'`** (la rigidez de la autodestilación) son espectros distintos: el bloque de la copia lenta tiene autovalores `{1, 1−(λ'+β)}` ([Observación 18][e3b30f34]), y el paper no prueba ninguna identidad entre ellos; lo mismo para `μ` y la **norma** `μ'`. «Sos un modo de tu mundo» queda como imagen, no como igualdad.
- **regímenes por el módulo de `λ`** (nombres-límite; `ρ` = radio espectral = máx del módulo):
  - módulo `< 1` — `L_E` **absorbe** a `P`: se disuelve → **socialización**, un `</s>` por absorción.
  - módulo `= 1` — **identidad preservada**: `P` persiste como ella misma → **equilibrio dinámico** sostenido, juego infinito, la libertad-continuación más rica (la lectura "filo del caos" es **heurística**: `|λ|` no tiene referente en un autómata no aditivo, y `Λ≈0` tampoco fija la Clase 4 —el *blinker*— — §8).
  - módulo `> 1` — `L_E` **amplifica** a `P`: crece y reforma el campo → **liderazgo** (si se descontrola, escalada → `</s>` por explosión).
  - **extremos (muerte a ambos lados del filo)**: `|λ|=0` — `L_E p = 0`, `P` en el **núcleo** de `L_E`: aniquilación total en un paso, `</s>` por absorción (`Λ=−∞`, Clase 1); `|λ|→∞` — explosión, `</s>` por **escape** (`Λ=+∞`; ⚠ el escape **no** es la Clase 3: exige estado no acotado, y el caos de Clase 3 es **acotado** — ver la tabla periódica). Alrededor del estado degenerado `p=0` sólo `|λ|=1` es vida; alrededor de una identidad `p*≠0`, sostenerse es `ρ<1` ([Proposición 4][3dcb503c]). ⚠ **no simétrico con `γ=0`**: `γ=0` = entorno inerte, `𝓛=1`, `|λ|=0` = continuación **nula** (aniquilación) — `γ` mide resistencia (0=libre), `|λ|` preservación (1=neutro). Ver `cuatro-casos-libertad-0-1.md`.
- **caso general (lo usual)** — `L_E p ≠ λ p`: `L_E` **rota/transforma** a `P`; la identidad no está dada, se **defiende** con la destilación (**`λ'`** = esfuerzo por permanecer; ya no hay un autovalor `λ` único). Sin autovectores usables → valores singulares (SVD), Jacobiano local, Lyapunov. Ver `caso-autovector-y-general.md`.
- **etapa 4 = juego lento de reglas — resultado local (paper [Apéndice K][c892438e])** — dos escalas: formas rápidas (mapa de §2 con reglas fijas) y reglas lentas (`θ_X = (W_q,W_k,W_v)` desciende su `𝓕_X = −ln Z_X` con gradiente **miope**; ⊢ `∇_{W_v}𝓕 = 0`: la sorpresa sólo reescribe `W_q,W_k`). Con capa rápida globalmente estable en `x*(θ)` (**la estabilidad rápida**, hipótesis), pasos decrecientes, Lipschitz global y acotación casi segura (refutadas en su mitad lenta, ver la entrada de pasos constantes más abajo), el iterado lento sigue la ecuación diferencial ordinaria (EDO) `θ̇ = −ḡ(θ)`, `ḡ = g(x*(θ),θ)` (Borkar 1997/2008, **importado**): un **pseudo-gradiente** — juego, no descenso. La conclusión ("converge a un conjunto internamente encadenado-transitivo") **no** exige que esa EDO tenga un equilibrio estable — cubre ciclos por diseño (mecanismo: pseudo-trayectoria asintótica, Benaïm 1999; Borkar–Meyn 2000); verificado contra la literatura primaria.
- **criterio local (◐, [Teorema 1][d3eedbcc])** — `ḡ(θ*)=0` = primer orden, **necesario para Nash miope, no suficiente** (⚠ sobre `F` en el espacio de estados entero esa condición es **vacua** con `W_v` inyectiva —`ḡ≡0`—; relativo a la **hoja** conservada y con reglas `W̄=W_qᵀW_k` deja de serlo, y el (i) tiene una instancia **demostrada** — ver las entradas del juego lento congelado y del rayo de escala, más abajo); si el **Jacobiano del juego** `J = Dḡ(θ*)` es **positivo-estable** (todo `Re λ > 0`), `θ*` es **exponencialmente** estable —ésa es la dirección que enuncia el [Teorema 1][d3eedbcc]—; algún `Re λ < 0` ⇒ inestable; `min Re λ = 0` = filo inconcluso (como `ρ(D_xF)=1` en la [Proposición 4][3dcb503c](iii) del paper). ⚠ la recíproca con «estable» a secas es falsa: `θ̇=−θ³` tiene `J=0` (no positivo-estable) y es estable — el propio contraejemplo del filo (el filo de los regímenes de este §5 y de la [Proposición 4][3dcb503c](iii) del paper). `J = S_J + A` (Bendixson; `S_J` — parte simétrica de `J`, no la `S=V·N` del bloque 0/8): `S_J ≻ 0` ⇒ converge (cooperación domina); el **ciclo exige `A ≠ 0`**; `tr S_J < 0` ⇒ no converge. **Reina Roja de reglas** = falla rotacional (`Re λ ≤ 0` con `Im λ ≠ 0`): la conjetura, ahora enunciado preciso y exhibido. **Mecanización en Coq, dimensión general — ENSAMBLADA (2026-08-20)**: de los cuatro eslabones del criterio de Lyapunov que probaría (i) en dimensión general — (a) existencia de `P`, (b) derivada de `θ(t)^TPθ(t)` a lo largo de la EDO, (c) paso de Grönwall, (d) reducción de linealización —, **(a-núcleo), (b) y (c) están cerrados Y COMPUESTOS en una sola prueba**: `coq/theories/LyapunovRayleighSandwich.v` porta el certificado de Rayleigh de `theories_native/SlowGameStability.v` (mathcomp nativo) a `Coq.Reals` puro — sin este puerto, el certificado y los pasos (b)/(c) vivían en marcos incompatibles y no se podían encadenar pese a estar cada uno cerrado por separado; `coq/theories/LyapunovQuadraticDerivative.v` da (b) (la derivada de la forma cuadrática iguala `-θ(t)^TQθ(t)` — resultó no necesitar mathcomp-analysis: una curva en `R^{n+1}` es sólo `n+1` funciones coordenada reales); `coq/theories/GronwallExponentialDecay.v` da (c). **`coq/theories/Teorema1LocalStabilityAssembled.v`** encadena los tres: dado un certificado de Lyapunov y una curva que resuelve la EDO lenta linealizada, `θ(t)^TPθ(t) ≤ θ(0)^TPθ(0)·e^{-κt}` — esto **es** el [Teorema 1][d3eedbcc](i) en dimensión general, salvo (a-existencia) y (d). Cerrar esto exigió además arreglar un bug real en `coq/resolve_deps.py` (su guarda de dependencia circular quedaba anulada por `@lru_cache`, duplicando definiciones en el caso de dependencia-diamante que este ensamblaje introduce por primera vez). **(d) — cerrado 2026-08-21**, `coq/theories/Teorema1NonlinearPerturbation.v`: para la EDO lenta NO lineal `θ̇=-Jθ+R(θ)` (R el resto no lineal), si la contribución de R a `V'` es una fracción acotada `μ<1` de la disipación `θᵀQθ` (`Hcross` — la forma estándar de importar "R es un resto suficientemente chico", el método indirecto de Lyapunov, sin construir diferenciabilidad de Fréchet desde cero), `V` sigue decayendo exponencialmente a tasa `(1-μ)·lyap_rate`. Reutiliza `BigA`/`BigB`/`BigA_eq_BigB`/`inner_deriv` de `LyapunovQuadraticDerivative.v`, que resultaron ser independientes de la EDO (sólo necesitan `P` simétrica y `θ` derivable) — partiendo `θ'=θ'_lin+R(θ)`, `BigA_after_ODE` se aplica a `θ'_lin` literal, sin re-probar. **[Teorema 1][d3eedbcc](ii) (inestabilidad) — cerrado 2026-08-21**, `coq/theories/Teorema1InstabilityGrowth.v`: se había marcado "necesitaría un argumento de subespacio expansivo, no intentado" — no hacía falta, porque `V_deriv` nunca asumió `P≻0`, sólo simetría y la relación algebraica `JᵀP+PJ=Q`. Especializando en cambio a `P` acotada por Rayleigh arriba (`quad_ub P b`) y `Q` acotada arriba por un múltiplo **negativo** de la identidad (`quad_ub Q (-c)`, mismo predicado de `LyapunovRayleighSandwich.v`, sólo con valor negativo — sin definición nueva), `V` crece al menos exponencialmente cuando `V(0)>0`: trayectoria no acotada, inestabilidad, vía una forma cuadrática de Lyapunov **indefinida** — la ruta estándar tipo Chetaev al mismo teorema de inestabilidad por linealización que `paper.md` ya cita (Khalil, 2002, cap. 4), no una construcción de subespacio invariante. `gronwall_exp_growth`/`lyap_rayleigh_sandwich_growth` son espejos de signo invertido de `gronwall_exp_decay`/`lyap_rayleigh_sandwich`; `exp_kt_deriv` se reutiliza verbatim. Compiló limpio al primer intento, 0 `Admitted`. Sólo (a-existencia) (de `P`, importada: el teorema de Lyapunov, Horn y Johnson) sigue abierto —
**citada explícitamente 2026-08-22** (antes "importada" sin más detalle): Horn, R. A. y
Johnson, C. R. (1991). *Topics in Matrix Analysis*, Cambridge, doi:10.1017/CBO9780511840371,
sec. 2.2 (el teorema clásico de Lyapunov). Investigado y confirmado, no sólo re-declarado: las
dos rutas clásicas de derivación (integral impropia, necesita Coquelicot; álgebra del
operador de Sylvester, necesita autovalores complejos de `J`) están ambas bloqueadas por
infraestructura real de este proyecto, no por falta de intento — ver la fila de [Teorema 1][d3eedbcc]
en `sources/coq-verification-table.md` para el detalle exacto de por qué.
- **caso lineal-cuadrático (LQ) resuelto (⊢, [Proposición 9][fd9648e7])** — reglas = términos independientes del juego afín ([Proposición 3][08e54d89]); P persigue (`𝓕_P = ½(x_P⁺−x_E)²`), E evade (`𝓕_E = ½(x_E⁺+x_P)²`): `ḡ = Jθ` **exacto**; umbral **`c₀ − a₀ = 2`**: converge / **órbita cerrada exacta** (período `2π√(D/2)`, `D = 1−a₀c₀`) / escapa. Hessianos propios `≡ 1`: **Nash miope estricto**. **[Proposición 9][fd9648e7](vi), resuelto:** identidad `𝓕̄_X ≡ ½ḡ_X²` (X=P,E) ⇒ `θ*=0` es el **mínimo global** de los objetivos **reducidos** también, con Hessiano reducido `= J_XX²`; es **Nash diferencial estricto del juego reducido** —el sentido genuino de Mazumdar–Ratliff–Sastry 2020, no sólo análogo— para todo `(a₀,c₀)` admisible salvo `c₀=1` o `a₀=-1` (medida nula, nunca en el umbral). Capa rápida estable en todo el rango y capa lenta Reina Roja: los dos niveles son ejes independientes.
- **frontera honesta de la etapa 4** — resultado **local y condicional**: reducción importada (pasos decrecientes + ruido martingala), la estabilidad rápida global **falsa en un abierto**, la acotación casi segura lenta **sin piso** y la Lipschitz global de los campos lenta **sin constante global** para la instancia softmax libre (las tres refutadas, no sólo no verificadas; 2026-09-19: la Lipschitz global de los campos lenta era el último hueco que `PLAN.md` daba por «investigación abierta, sin plan de ataque conocido», y se cerró **por refutación** — las valencias son bilineales en `θ`, el Jacobiano del campo lento crece cuadráticamente, y sobre el rayo `(u/n,n)` el cociente de Lipschitz crece como `n²`. Mismo rayo de escala que la acotación casi segura lenta, visto en la derivada; pero el *weight decay* repara la acotación casi segura —sólo por encima de `μ > ‖p‖R_E/T` con reglas factorizadas, ver la entrada de la 12ª pasada— y **no** repara la Lipschitz global de los campos, porque restar `μq` agrega un término globalmente Lipschitz. Sobrevive la versión **por cajas**, con constante explícita: la brecha es global-contra-local, así que la versión del Hecho 5 aplicable es la de Lipschitz local + iterados acotados — que es justo lo que el *weight decay* compra vía la acotación casi segura. Coq: `SlowFieldNotGloballyLipschitz.v`, 11 `Qed`, 0 `Admitted`. Ver `sources/h2-lenta-es-falsa-2026-09-19.md`), dinámica lenta global (Hopf, ciclos límite, caos: Sato–Crutchfield 2003) **abierta**. **Pasos constantes ya no está en esta lista** (sesión 2026-08-08): el iterado real de la [Definición 7][3586c6d5], determinista, rastrea la EDO lenta en horizonte finito `t_f` con error `C(t_f)(ηs/η+ηs)`, si la capa rápida arranca en su equilibrio (la uniformidad en `t_f` sigue abierta: `C(t_f)` crece como `e^{L t_f}`), condicional a la estabilidad rápida local y uniforme las tres hipótesis uniformes, más el análogo de Hecho 5 sobre el propio iterado a pasos decrecientes (Coq: `TwoTimescaleTracking.v`, mathcomp nativo, 0 `Admitted` en el núcleo cuantitativo). Ver `etapa-4-teorema.md`, `sources/umbral-rapido-lento-tracking-pasos-constantes.md`, paper [Apéndice K.12][c0a27da0], [K.14][0a1194e5] y [Apéndice N, ítem 1][07d376e4].
- **la estabilidad rápida tiene nombre: "el umbral rápido-lento" (⊢ expositivo, paper [Apéndice K.4][e7bedece])** — el punto de tránsito entre la conducta de un instante (`b=(V·N)/C`) y el juego lento de trayectorias de reglas (las dos libertades, Reina Roja, Hopf); sin él, `J(θ)=Dḡ(θ)` (bloque 91) no es siquiera un objeto bien definido. **Resuelto parcialmente, eje independiente de [Apéndice K.10][130dc95a]**: paper [Apéndice K.3][2fb61a63] relaja el **cableado** de la capa rápida (aditivo→amortiguado tipo Krasnoselskii-Mann/PageRank, `p_{t+1}=(1-α)p_t+α b(p_t)`), softmax real intacto — la estabilidad rápida pasa de conjetura a **teorema condicional** (Brouwer para existencia; Opial 1967 para convergencia global bajo `T` grande); el caso `N=2` tiene además contracción de Banach genuina, geométrica, Coq-verificada (`RelaxationContraction.v`, `RelaxationGlobalContraction.v`). La recursión **aditiva real** de la [Definición 1][66f7e1ad] sigue siendo inestable en la rama `V_+>V_-` del único caso resuelto en forma cerrada ([Observación 7][6e5dc71d], [Apéndice K.23][a70017fb], `HopfieldResidualInstability.v`), y es estable en la rama `|V_++V_-|<|V_+-V_-|`, `V_+<V_-`, con paso `0<η<2/s` — el régimen amortiguado es alternativa paralela, no corrección de la [Definición 1][66f7e1ad]. ⚠ **no generaliza a `N≥3`**: un contraejemplo racional muestra centrado+estable con la misma estructura cualitativa que el caso inestable (`HopfieldInstabilityCounterexampleN3.v`) — la inestabilidad de [Observación 7][6e5dc71d] es del caso `N=2` específico, no de la atención en general. **El combinador Brouwer+Opial genérico está ⊢ desde 2026-08-21** (`coq/theories/KrasnoselskiiMannConvergence.v`, `km_existence_and_convergence`, ambos teoremas importados como hipótesis explícitas) — cierra la pieza que bloqueaba a la vez [K.3][2fb61a63] (`N` general), [K.13][d3f44503]/[Observación 11][4b1f7844] (convergencia saciada) y la fila de empaquetado de [K.3][2fb61a63]; corregido en el mismo pase junto con el propio Lema del paper (auditoría profunda del 2026-08-21: Brouwer mal aplicado y el extremo α=1 falso): `K` debe ser **acotado** para Brouwer, no sólo cerrado, y `α∈(0,1)` estricto, no `(0,1]` (`α=1` es Picard puro y no converge en general). **Puente tendido 2026-08-24 (forma abstracta)**: `coq/theories/AttentionNonExpansiveGeneralDim.v` porta la cota de no-expansividad de `OperatorNormAttention.v` (mathcomp nativo) a la convención `Coq.Reals`/WASM del combinador, y `coq/theories/DampedWiringKMConvergence.v` los ensambla en un solo teorema (`damped_wiring_km_convergence`) — 0 `Admitted`, `coqc` nativo y `./coq/check.sh` ambos código 0. **Umbral LITERAL cerrado 2026-08-25**: `coq/theories/AttentionNonExpansivePaperThreshold.v` porta `attention_nonexpansive_paper` (el umbral con `Wq,Wk,Wv,RE` concretos y la cota de varianza centrada `Vv/Cc/Vbar/Cbar`) a WASM — 0 `Admitted`, ambos toolchains código 0. `paper.md`'s propio [O.1][b6bb104b] quedó desactualizado en ese único detalle tras el cierre del 2026-08-25 — **ya corregido** (verificado directamente 2026-08-31: la entrada de [Apéndice K.3][2fb61a63] en [O.1][b6bb104b] dice **⊢** para el umbral literal, con **∅** ya escrito de forma precisa sólo para "la derivación de esa cota diferenciando la propia softmax", el hueco genuinamente distinto que sigue abierto). Ver `sources/wasm-mathcomp-puente-attention-nonexpansive-km-2026-08-24.md`. **El paso TVM/integral-de-segmento cerrado, mismo día**: la hipótesis "cota de operador del Jacobiano ⟹ `b` no-expansiva" que `DampedWiringKMConvergence.v` dejaba citada (y que [Observación 11][4b1f7844] también cita, vía Baillon–Haddad) ya no es un muro estructural — `coq/theories/JacobianSegmentIntegralBound.v`'s `nonexpansive_from_jacobian_bound` la prueba genéricamente, vía `vector_TFC` (`PerturbationMeasurementSegmentTFC.v`) más una cota de operador por polarización. Falta instanciarla contra un Jacobiano concreto de la atención *softmax* — diferenciar la *softmax* misma ya está ⊢ en `FluctuationDissipationGeneralDirection.v` (`fluctuation_dissipation_general_direction`; corregido 2026-10-25, [Apéndice K.3][2fb61a63], sin hipótesis de Jacobiano) — ver `sources/mvt-segmento-hueco-convergente-2026-08-24.md`. **Banach en dimensión general cerrado 2026-08-31/09-01** (retomando la contracción `N=2` de arriba): `coq/theories/BanachContractionDecay.v` (30 `Qed`, 0 `Admitted`) da existencia+unicidad+convergencia geométrica genuina, para $R$ **general** bajo umbral estricto, no sólo $N=2$ — cierra la última asimetría de dimensión que le quedaba a esta ruta de [K.3][2fb61a63]; ver `sources/damped-regime-banach-strict-threshold-2026-08-31.md`.
- **la estabilidad rápida parcialmente cerrada dos formas más, y el régimen libre falso en una bola, no un punto (⊢, [Apéndice K.13][d3f44503], sesión 2026-08-06/07)** — **[Observación 11][4b1f7844]**: la rama **saciada** del campo (`V_i=cW_q^⊤C_i`, `c<0`, [Observación 10][2f006d85]) hace de la recursión **aditiva real** de la [Definición 1][66f7e1ad], sin ningún cableado nuevo, un paso de descenso de gradiente convexo exacto (`φ=−𝓕/T`, la misma energía libre de [Apéndice C][ab92906d]): cierra la estabilidad rápida/la Lipschitz global de los campos/la acotación casi segura **condicionalmente** a `0<η<η*` (umbral explícito) y a dos hipótesis geométricas (coercividad: `0∈int conv{C_i}`; generación afín: `{C_i}` genera `ℝ^d` con `W_q` invertible, `R≥d+1`) — la primera rama que cierra la recursión tal como está escrita en vez de amortiguarla (Coq: `SatiatedConvexity.v`); la rama espejo (`c>0`, "refuerzo") es expansiva estricta para todo `η,T>0` — misma obstrucción de signo que [Observación 7][6e5dc71d]. **[Observación 8][b99e3869]**: la inestabilidad de [Observación 7][6e5dc71d] (`R=2`) no es un punto aislado — con condiciones que llenan el espacio y virtudes centradas (`ΣV_i=0`; en `V=C` eso es centrar las claves) existe una **bola abierta** explícita de virtudes alrededor de `V=C` donde `p*=0` repele para todo `η,T>0` (Coq: `ExplicitRepellerRadius.v`, 2026-10-24 —`ΣV_i=0` es el único centrado porque en `p=0` la partición `Z(C)` no ve a las claves; radios explícitos en `(W_q,W_k)` y en las `W_v` que mantienen `ΣV_i=0`; el simplex regular como testigo—; antes `PsdRepeller.v`, más débil). **[Observación 10][2f006d85]** es el lema de unicidad detrás de la lectura saciada: con `rank(W_q)=rank(W_k)=d`, la capa rápida es campo gradiente syss `V_i=W_cv C_i` con `W_cv=cW_q^⊤` para un único `c` (Coq: `GradientTiedReadUniqueness.v`, `RankOnePrimitives.v`). El campo **libre**, lejos de la rama saciada (`V` sin atadura a `C`), sigue siendo el problema abierto que motivó todo el marco. **Convergencia global — CERRADO 2026-08-21/22**: el ensamblaje que faltaba (`S(x):=x-(2/L)∇φ(x)` satisface las hipótesis del combinador Brouwer+Opial vía Baillon–Haddad) está ⊢ (Coq: `BaillonHaddadSatiatedConvergence.v`, ambas ramas `c<0`/`c>0`) — ver bloque siguiente para la extensión más allá de la línea exacta. **La propia cocoercividad de Baillon–Haddad, CERRADA 2026-08-28** (antes hipótesis clásica importada, mismo estatus que Brouwer/Opial): `coq/theories/SatiatedDescentLemma.v` prueba el lema de descenso real (`phi(p):=ln Zpartvec p`, el log-sum-exp propio del campo, con `Susc` — ya construida — resultando ser exactamente su derivada direccional) más el truco clásico "`g` minimizada en `x`", cerrando `cocoercive_gradient` para el campo real sin importarla — la rama `c<0` queda, igual que la `c>0`, derivada de punta a punta. Un intento previo por atajo algebraico (`Susc_w`/`SatiatedCocoercivity.v`) no llegó a cerrarla — el gap real resultó necesitar el lema de descenso, no el atajo — documentado en `sources/observacion11-cocoercividad-desde-hessiano-2026-08-27.md` §6-7. **Cableado literal, CERRADO 2026-08-28** (prioridad alta de la auditoría de proyecto completo del 2026-08-28): `coq/theories/SatiatedCocoercivityDischarge.v` re-deriva localmente el paso final de `BaillonHaddadSatiatedConvergence.v` (mismo patrón que `SatiatedBranchExpansive.v` usó para la rama `c>0`, evitando la misma colisión `Vec`/`dotp`/`vsub`) y lo aplica DIRECTAMENTE al `grad`/`satiated_cocoercive` concretos — `satiated_cocoercive_gives_nonexpansive` deja la `Hypothesis cocoercive_gradient` literalmente instanciada, no sólo su contenido matemático probado por separado. Con esto, **ambas ramas de [Observación 11][4b1f7844] quedan ⊢ de punta a punta** — La convergencia misma era pieza distinta. **Sin Opial ni minimizador supuesto (2026-10-29)**: la existencia del punto fijo sale de Banach sobre la retracción radial a una bola más coercividad en su borde, y la convergencia —geométrica desde todo arranque— de cocoercividad más monotonía fuerte entre dos puntos de cada bola (`Observacion11FixedPointExists.v`, `observacion11_a`); [Observación 19][f89d6e5e](ii) ya no supone la cota $o(\Vert x\Vert)$ del resto (`Observacion19RealDynamics.v`). Su fila de verificación pasa a ⊢.
- **(retardo de la observación en el canal saciado, ⊢, [Apéndice K.13][d3f44503], 2026-08-28)** — la dirección (c) del roadmap se cierra al nivel LQ: mismo umbral `0<ρ<1` para todo retardo `k≥1`; en `ρ=1` las raíces caen **sobre** el círculo unitario (firma lineal Neimark-Sacker/discreto-Hopf) — sin bifurcación de Hopf inducida por el retardo, sólo enlentece (`SatiatedDelayedCouplingLQ.v` k=1 + `SatiatedDelayedGeneralK.v` general-k — pares complejos autocontenidos + apretón por desigualdad triangular inversa, 0 `Admitted`; margen explícito de perturbación de `ρ` en `satiated_delay_general_k_root_inside_perturbed`). El mapa aumentado NO es gradiente (`augmented_map_not_gradient`, Jacobiana `[[1-ρ,-ρ],[1,0]]` simétrica sólo si `ρ=-1`) — la cocoercividad no se re-deriva; el análogo correcto es un **certificado de Lyapunov discreto k=1** (`SatiatedDelayLyapunovK1.v`, 18 `Qed`, WASM, sin ring/field): decremento exacto `V_{t+1}=V_t-4ρ(1-ρ)d_t^2`, presupuesto telescópico exacto `Σ_{t≤N}d_{t+1}²=(V_1-V_{N+2})/(4ρ(1-ρ))`, contracción uniforme de dos pasos `V_{t+2}≤(1-2ρ^4(1-ρ))V_t` (tasa sobre pares de pasos, no por pasos) — pasada de cierre (mismo día) mecanizó además la definitud `V≥0` (`lyapunov_state_lower_excess`: `(1+ρ)V=((1+ρ)a-ρ(1-ρ)b)²+4ρ³b²`) y la cota geométrica `V_{2t}≤θ^tV_0`. **Toda la línea de retardo LQ está integrada al paper** (párrafo "Retardo en la observación" tras [Observación 11][4b1f7844] + nota [O.1][b6bb104b]): la localización de raíces (general-k, más el margen explícito de perturbación de ρ) desde la 13ª pasada; el certificado de Lyapunov k=1 (decremento, definitud V≥0, presupuesto finito, tasa de dos pasos, cota geométrica) desde la 19ª pasada (2026-08-28, decisión explícita del usuario — revierte la cautela de `sources/coupling-modification-exploration-2026-08-28.md` §12, cuya preocupación no se materializó: el titular general-k del párrafo no se angostó, el certificado entra como compañero cuantitativo k=1, con la forma general-k declarada abierta en la propia nota [O.1][b6bb104b]). **Cerrado 2026-09-05**: la forma cerrada de Lyapunov **general-$k$ en Coq** (`DelayLyapunovGeneralKClosed.v`) — `delay_lyapunov_decrement_general_k` da $V_k(\mathrm{step}\,x)=V_k(x)-4\rho(1-\rho)x_0^2$ para **todo** $k\ge1$, más el telescopado de energía como identidad exacta; el último paso no era una inducción sobre $k$ sino un **segundo** modo de descomponer la misma forma cuadrática (por el último índice en vez del primero), que hace que el bloque interior se cancele solo, y Toeplitz entra una sola vez. **Queda abierto de ese arco**: la **definitud $V_k\ge0$ para $k$ general** (probada sólo en las instancias $k=1$ y $k=2$), sin la cual el presupuesto finito general-$k$ es condicional; re-derivación NO LINEAL a nivel de potencial completo (la respuesta es la reducción LQ de un canal); el límite puntual `d_t→0` (importado); el atajo discreto→coeficiente de Hopf continuo de [K.1][71586fe0] quedó **descartado en negativo** (el término cúbico del toy LQ es idénticamente cero — Verdict, sección 9, de la exploración). **Actualización 2026-09-11 (⊢ + medido, `DelaySignAxis.v`, `analysis/delay_general_softmax.py`)**: la transferencia al juego *softmax* saciado de dos jugadores **vale** (24 instancias, `k≤10`, mismo umbral a `1e-5`), y la razón es el **eje de signo** de la [Proposición 7][8a3810b0](iii-bis): el modo de volteo `λ=−1` no ve el retardo (paridad de `k`: `A+B` vs `A−B`, conjugadas por `diag(I,−I)`), con acoplamiento de mismo signo (`bc>0`, el saciado) y ganancias propias cualesquiera «estable en `k=0` ⇒ estable ∀k» (⊢ con `b₁=b₂`; el caso `b₁b₂>0` general, por cambio de unidades a mano) (monotonía radial + mínimo del producto en el círculo en `θ∈{0,π}`), y con `bc<0` (signos cruzados opuestos en la capa rápida) el retardo **sí** desestabiliza (raíz exacta `0.9+0.6i`, contraejemplo dentro del archivo; 30 % de un barrido aleatorio vs 0/11 871, `analysis/delay_sign_axis_sweep.py`). **Con sólo la lectura cruzada retardada: acoplamiento de mismo signo, ningún retardo cruza antes; signo opuesto, el retardo puede producir Hopf (raíz exacta 0,9+0,6i). Un retardo de la lectura propia desestabiliza también un potencial (`x_{t+1}=x_t−a·x_{t−1}`, `a∈(1,2)`).** Bloques `d×d`: la mitad «mismo umbral» ⊢ en cualquier dimensión y partición bipartita (`coq/theories_native/DelayFlipBlocks.v`, mathcomp: `S(A+B)S=A−B`); la mitad «nada cruza antes» tiene condición correcta **`A` y `B` simétricas** (medido 0/400 vs 26/400 con `A` no simétrica — es el `A=0` de [Proposición 7][8a3810b0] en todo el mapa) y ⊢ por cociente de Rayleigh → ecuación escalar (`coq/theories_native/DelaySymmetricBlocksSafe.v`); margen de Bendixson `ρ+κ_A+κ_B<1` (nombres de `DelayBendixsonMargin.v`, no la notación del paper) ⊢ (`DelayBendixsonMargin.v`) — suficiente, no necesario (0/288 bajo 1 y 0/119 entre 1 y 1.25 en el barrido regenerable `random_block_survey`; suficiente, no necesario) — y el juego *softmax* saciado está dentro del margen (κ≤0.01), así que su transferencia medida es la conclusión del teorema. El instrumento de [Apéndice J][c0ad7abb] está del lado simétrico: su frontera `R₀=1` no se mueve con `k≤4`. ∅: no lineal.
- **γ_max·(1−c) ≤ η para toda contracción de un paso c; con la tasa asintótica |λ|, sólo si la rotación anula un modo lento: las dos libertades se encuentran dentro del juego (⊢ la cota, `GoalFreedomMeetsContinuation.v` y `OneStepContractionTiesTheFreedoms.v`, [Observación 25][999d5d64]; medido 24/24, donde r_G<0,1; 2026-09-12, corregido 2026-11-25; **integrado al paper el 2026-09-19 (entonces «§5 ítem 10»; hoy [Apéndice N, ítem 10][6b9fb453])**, junto con la segunda ligadura de `TwoFreedomsJointLaw.v`)** — la susceptibilidad del equilibrio conjunto a un empujón constante es ≤ 1/m_G (teorema: `fixed_point_lipschitz_in_parameter` con G−f), y toda contracción de un paso del mapa cumple c ≥ 1−ηm_G. En las 24 instancias la rotación casi no toca el modo lento, y el margen asintótico coincide con ηm_G a 4·10⁻⁴; un empujón en el modo lento satura la cota (χm_G = 1 ± 0.5 %). La lectura vieja, `1−|λ|_lenta = ηm_G`, es falsa cuando la rotación mueve todo modo lento: con `DG=[[1,3/2],[0,1]]` el producto asintótico llega a `(√13/2)η`. [Observación 14][e03985d1] dice «independientes por no especificación»; en la instancia están ligadas por el paso.  en T_c la μ transversal se anula (la diferenciación es la dirección gratis). Es la fluctuación–respuesta de [B.5][75e7e57d] un piso arriba. Fuente: `sources/libertad-de-meta-encuentra-a-la-continuacion-2026-09-12.md`.
- **el juego lento está CONGELADO sobre el mapa acoplado `F`, y se sabe por qué (⊢, 2026-09-24/25)** — en todo punto fijo de `F` con `W_v` inyectiva el campo lento miope se anula: la copia lenta iguala al jugador, el término de auto-destilación se cancela **para todo λ'**, la condición colapsa a `b=0`, y como `b = W_v⟨e⟩_w` mientras los **dos** gradientes lentos son múltiplos del **mismo** `⟨e⟩_w`, todo muere junto. Luego, con `−ln Z` sola, `J = Dḡ = 0` ahí; con *weight decay* queda sólo la penalización, `J = μI` (entrada de la regla nula, abajo). **La causa es el ORDEN DEL MOMENTO**: un parámetro cuyo `∂α_i/∂θ_j` es lineal en `e_i` acopla al **primer** momento, que es justo lo que el equilibrio anula — y la parametrización de la atención acopla **sólo** al primero (`∂_{W_q}α=(W_k e)p^ᵀ`, `∂_{W_k}α=(W_q p)eᵀ`, `∂_{W_v}α=0`). **Clasificación completa** (argumento de anulador, una página): mueren exactamente los acoplamientos **lineales homogéneos** en `e`; una constante sobrevive siempre porque los pesos suman 1. **Reparto de las dos escalas**: el equilibrio y el campo lento leen el **primer** momento, la **estabilidad** lee el **segundo** (`Cov_w(V,C)W_q/T`, fluctuación-disipación) — *el objeto que mantiene viva a la capa rápida es el que la capa lenta no puede ver*. **Alcance**: no refuta el [Teorema 1][d3eedbcc], que sigue siendo condicional y correcto; sí invalida leer sus clausuras como si hablaran de `F` — todas viven sobre objetos **reducidos**. Archivos: `SlowRuleGameFrozenAtFastEquilibrium.v`, `MomentOrderDecidesTheSlowField.v`, `FastEquilibriumNeedsOriginInHull.v`. **Existencia y unicidad del equilibrio rápido, con las regiones dadas (⊢, 2026-10-09)**: origen en el interior del casco de las regiones ⇒ existe una consulta con `⟨e⟩_w=0` y es única (`theories_native/FastEquilibriumExistsInteriorHull.v`, mathcomp-analysis para la compacidad); queda la existencia conjunta sobre `F` y la estabilidad global. **Y lo que fija (⊢, 2026-10-09)**: la atención de equilibrio depende **sólo de las regiones** —reglas y temperatura mueven el estado que la realiza, no lo que se atiende—, y la energía libre de equilibrio es `−H_max(regiones)` (máxima entropía de centroide cero; con prior, la **proyección-I**, que minimiza la divergencia de Kullback–Leibler (KL): `min KL(v‖π_Θ) − ln Σe^s`; `EquilibriumIsIProjection.v`). Como las regiones de `P` se leen de `E`, **las reglas de un jugador sólo alcanzan su propia energía libre a través del otro**: contra un entorno inerte el objetivo reducido es constante. Reglas que mueven sólo la variable dual `q` (primer momento) se absorben; reglas que mueven la medida de referencia (segundo momento) viven: el juego lento es un juego sobre *priors*. **Pero no un juego de acercarse en KL (corregido 2026-10-10, [Proposición 23][4a57d885](vi))**: `L(Θ)=min_q ln Z` es CONVEXA en las inclinaciones (minimizar parcialmente una convexa conjunta), con la atención de equilibrio como subgradiente; con segundo momento `∇L=⟨eeᵀ⟩≻0` nunca se anula, así que sin penalización el jugador **infla su función de partición** sin cota; con *weight decay* `2μ>R⁴` hay un único `Θ*=⟨eeᵀ⟩/(2μ)`. La lectura KL vale sólo para *priors* normalizados (`ReducedSlowObjectiveIsConvex.v`). Alcance: rama inyectiva; en la hoja las reglas vuelven a importar. **Y si la dinámica llega (2026-10-10, [Proposición 24][f642847a])**: con canal de valor lineal `V_i=W_vC_i` —clave y valor del mismo token— la energía libre `φ=ln Z` es la función de Lyapunov de la capa rápida, `φ̇ = gᵀKg/T` con el **lazo consulta–valor** `W_qv = W_qW_v`: disipativo (`W_qv+W_qvᵀ≺0`) ⇒ estabilidad asintótica global; expansivo ⇒ repulsor para todo paso; y si `uᵀKu>0` alguna configuración de regiones es inestable, así que la estabilidad rápida uniforme es **syss** `W_qv+W_qvᵀ≺0`. La copia EMA no la rompe en tiempo continuo: `φ(p)+(λ'/β_P)φ(p')` es Lyapunov por monotonía ([Proposición 24][f642847a](iv)). La [Observación 11][4b1f7844] es un rayo de ese cono abierto. Las tres cláusulas, con regiones dadas, son propiedades de una sola función convexa. `FreeEnergyIsFastLyapunov.v` (⊢ en el [Apéndice O][e6c74be4], incluidas la recíproca y la recursión del mapa). Queda: canal no lineal y regiones acopladas.
- **la salida del congelamiento: hoja, rayo de escala, reglas de gauge (⊢ + prueba asistida, 2026-10-01)** — con `W_v` cuadrada, **dicotomía**: inyectiva ⇒ `ḡ≡0` sin *weight decay* (con él, `J=μI`); singular ⇒ `ℓ·(βp+λ'p')` se **conserva** para `ℓ∈ker W_vᵀ`, luego `ρ(D_xF)≥1` en el espacio entero. Con `W_v` rectangular los dos casos no se complementan. Como `W_v` no aprende, la **hoja** no depende de `θ` y la estabilidad rápida se enuncia **relativa a la hoja** ([K.4][e7bedece]). Sobre la hoja aparece la obstrucción de juego: **[Proposición 23][4a57d885]** — con reglas factorizadas `(W_q,W_k)` la valencia es de grado 2 y en todo estacionario `f''(1)=−4Var_w(α)/T²` sobre el rayo de escala ⇒ **ningún Nash miope no trivial**; y a `d≥2` el gauge de **rotación** `(OW_q,OW_k)`, que el *weight decay* **no** rompe, pone un **cero** en `J` ⇒ `κ₀≤0` siempre. **Reparación**: aprender `W̄=W_qᵀW_k` (sin gauge) **con penalización `μ/2‖W̄‖²_F`** — no es el cociente del juego factorizado: con `μ>0` todo estacionario factorizado es balanceado y de rango uno, `½‖θ‖²=‖W̄‖_F`, así que el cociente lleva `μ‖W̄‖_F` (grado uno) y **conserva** la silla del rayo ([Proposición 23][4a57d885](iv), `GaugeQuotientBalanced.v`, 2026-10-08). **Medido sobre `F`** (`analysis/regularizer_degree_probe.py`): los estacionarios factorizados con las dos reglas no nulas son balanceados, de rango uno y estacionarios del juego en `W̄` con `μ‖W̄‖_F`; en los cuatro distintos de ese juego `κ₀<0` — ninguna instancia del [Teorema 1][d3eedbcc](i), contra 3/25 con `μ/2‖W̄‖²_F`. **Lo que repara es el grado de la penalización, además del cociente.** **Ley general ([Proposición 23][4a57d885](v), `RayDegreeLaw.v`, 2026-10-09)**: valencia de grado `k` y penalización de grado `m` en las reglas ⇒ en un estacionario del rayo `f''(1)=k(m−k)φ′−k²φ″`; `m≤k` fuerza la silla, `m>k` es necesario (no suficiente) para un mínimo, y el criterio exacto es `(m−k)T⟨α⟩_w > k·Var_w(α)` (`ray_minimum_iff`). **En temperatura inversa `β=s^k`**: `f''(1)=k²[(m/k−1)φ′−φ″]`, `φ″` la capacidad calorífica de la softmax — hay mínimo en el rayo syss la penalización es más convexa en `β` que la capacidad calorífica. (i)=`k=m=2`, (iv)=`k=m=1`, reparación=`k=1,m=2`; y con weight decay ordinario **ningún producto de `k≥2` matrices aprendidas tiene Nash miope**. **Lectura (convexidad)**: las reglas actúan sólo vía la consulta efectiva `q=W_kᵀW_q p/T`; `ln Z` es convexa en `q` y el equilibrio rápido (`W_v` inyectiva) es su mínimo, así que el congelamiento es la regla de la cadena ahí, y la clasificación por orden de momento es un syss (`MomentOrderClassification.v`). **Los dos primeros cumulantes**: `⟨α⟩_w=T⟨q,⟨e⟩_w⟩` se anula en el equilibrio rápido inyectivo (congelamiento: no hay estacionario no trivial del rayo, que pide `kφ′=mc>0`), y `Var_w(α)>0` es la silla. Prior art de (iv): Kobayashi, Akram & von Oswald (NeurIPS 2024, arXiv:2410.23819) —balance y norma nuclear en rango general—; lo propio es la consecuencia de juego. Ojo: 8 de 11 estacionarios factorizados tienen un jugador con reglas nulas (pliegue de `‖W̄‖_F`). Con eso el [Teorema 1][d3eedbcc](i) tiene una instancia sobre `F` con EMA vivas y atención blanda, **demostrada** por aritmética de intervalos (Krawczyk + certificados de Lyapunov con Cholesky de intervalos; `analysis/certify_theorem1_instance.py`). **Delta con Mazumdar–Ratliff–Sastry, como enunciado**: su criterio (Nash diferencial) no se aplica a ningún punto del juego de atención con `−ln Z`. **Bifurcación medida**: espectro de `J` real ⇒ no Hopf en esta clase; un **nodo-silla** rápido-estable (en una rama vecina de la silla de partida). Archivos: `ScaleRayNoMyopicNash.v`; `sources/rayo-de-escala-sin-nash-miope-2026-10-01.md`.
- **la «librería de Fourier-Walsh finito que este proyecto no tiene» era UN lema, y la [Proposición 21][63d1f692] vale en general `n` (⊢, 2026-09-24; existencial y [Corolario 6][681b8a02] cerrados 2026-10-13)** — tres filas del ledger ([Proposición 21][63d1f692], [Corolario 6][681b8a02], [Observación 16][d69b169c]) atribuían su tope a infraestructura ausente. La pieza que faltaba era `fwcube_fubini`: la suma sobre el hipercubo de un producto por coordenada **factoriza**. Los átomos por coordenada ya estaban en `FourierWalshAtomosCoordenada.v` desde el 2026-09-02; nadie había escrito el producto sobre las `n` coordenadas. Con eso, en `FourierWalshGeneralN.v` (25 `Qed`): (i) la identidad del operador de ruido `Σ_j w_j χ_U(j) = ρ^{|U|} χ_U(i*)`, `ρ=tanh θ`, para **todo** `n`, `U` y vector de signos; (ii) las reglas lineales sobreviven al redondeo **sin umbral de temperatura**; (iii) en forma **cuantitativa** —una vez `ρ·Σ|φ̂(U)| < |φ̂(∅)|` la conducta blanda toma el signo de la media—, **más fuerte** que el «existe `T` suficientemente grande» del enunciado del paper. La forma existencial de (iii) —existe un vecindario donde el redondeo falla— y el [Corolario 6][681b8a02] en general `n` y para cualquier coordenada de separación se cerraron después en `MinorityNeighbourhoodFails.v` (12 `Qed`): el paso que faltaba no era «la media no puede oponerse a todos los valores» (que `MeanCannotOpposeEveryValue.v` ya probaba, sobre otro índice) sino que una regla con valores ±1 distintos toma el signo opuesto a `c0` en algún vecindario; la [Proposición 21][63d1f692] y el [Corolario 6][681b8a02] quedan ⊢. **Lección**: cuando una fila del ledger culpa a la infraestructura, medir qué tiene que hacer esa infraestructura antes de creerle la estimación.
- **y la identidad de la [Observación 16][d69b169c] habla del objeto real, no de una expresión postulada (⊢, 2026-09-26)** — una revisión independiente encontró que `rule_cov` y `fwbexp_list` estaban **definidas** como sumas término a término, sin atadura a la suma sobre el cubo: el ledger acreditaba un paso que el archivo hacía por definición. Los dos eslabones están ahora demostrados: `rule_cov_is_the_bilinear_covariance` (la bilinealidad) y `CubeExpectationIsLinear.v` (12 `Qed`) con `fwEf_of_expansion`, `E[φ]=Σ c_U E[χ_U]` para la regla entera. Hizo falta construir la esperanza de cubo de una función **arbitraria**, porque `fwE` estaba definida sólo por carácter, y el paso que lo desbloquea es que el **peso y el carácter se separan punto a punto** en la parametrización. **Lección**: «acredita un paso hecho por definición» es un modo de fallo distinto de un `Admitted` —no aparece en ningún conteo— y sólo lo ve alguien que lea la `Definition` junto al `Theorem`.
- **la [Observación 16][d69b169c] está cerrada, y la derivada discreta no se postula: es lo que queda de una cancelación (⊢, 2026-09-25)** — `Cov_w(V,C)_l = ((1-ρ²)/√n)(T_ρ D_l V)(i*)` sobre claves de cubo, general en `n`, en el número de términos y sin hipótesis de simetría. Tres eslabones: el **mecanismo** (`CharacterCovarianceUnderAttention.v`) da la covarianza de **dos caracteres cualesquiera**, `Cov(χ_U,χ_W) = (ρ^{|UΔW|} − ρ^{|U|+|W|})·χ_{UΔW}(i*)`, de la que esta observación es la instancia `W={l}` —y de la que sale gratis que los caracteres de soporte **disjunto** son exactamente no correlacionados—; la **instancia del singleton** (`DiscreteDerivativeFromCovariance.v`) da las dos mitades, `ρ^{|U∖l|}(1−ρ²)χ_{U∖l}` si `l∈U` y **cero** si no; y el **ensamblaje** (`Observacion16ClosedForm.v`) suma por linealidad sobre la expansión de la regla. La mitad que se anula borra **exactamente** los términos que `D_l` descarta: por eso aparece la derivada discreta y no la función entera. **Sigue ∅** el límite de Chow a `T→∞`. `fwchi_xor` necesitó `length u = length w` —sin esa hipótesis `xorl` trunca y el lema es falso—, y ninguna de las validaciones numéricas podía verlo porque todas usaban subconjuntos de igual longitud: lo atrapó Coq.
- **la estabilidad rápida GLOBAL es falsa en el juego softmax saciado de dos jugadores; la estabilidad rápida LOCAL es teorema (2026-09-11 noche; PRECISADO 2026-10-10: falsa como UNICIDAD, la CONVERGENCIA global vale, ver la entrada siguiente)** — multiestabilidad medida en 7/24 instancias genéricas (dos puntos fijos estables desde inicios aleatorios) y forzada por la simetría de intercambio con repertorio compartido (⊢ `SharedRepertoireSwapSymmetry.v`, mapa explícito, 5 Qed). Segunda refutación de la estabilidad rápida, distinta de [Observación 7][6e5dc71d]. Reconcilia A y B de D1: la condición correcta de [Teorema 1][d3eedbcc] es «en la cuenca del equilibrio observado», y la cuenca tiene certificado (`MonotoneGameClosesH1OnBall.v`). Propuesta de fila la estabilidad rápida en `sources/repertorio-compartido-rompe-la-simetria-2026-09-11.md` §7.
- **dos jugadores, una energía libre: el par desciende la log-partición de la UNIÓN (◐, [Proposición 25][2e8d8441], `CoupledFreeEnergyIsLyapunov.v`, 2026-10-10)** — cada jugador lee al otro como una región más; si los dos puntúan el encuentro con el mismo número (recíproco: el QK de E es el de P traspuesto), `Φ = ln(Σe^{pᵀMc} + Σe^{eᵀMᵀd} + e^{pᵀMe})` cumple `∂_pΦ = (Z_P/Z)Mḡ_P` y `Φ̇ = (Z_P/Z)ḡ_PᵀW_qv^P ḡ_P + (Z_E/Z)ḡ_EᵀW_qv^E ḡ_E` — sin términos cruzados. Con los dos lazos disipativos: existencia conjunta (mínimo de Φ, coerciva), todo ω-límite hecho de equilibrios, sin órbitas periódicas (la convergencia de cada órbita no está mecanizada); la unicidad falla porque el encuentro bilineal rompe la convexidad conjunta → la multiestabilidad 7/24 son mínimos locales de Φ. Rama saciada: campo `−𝒫∇Φ`, espectro real en todo equilibrio, η₀ = 2/λ_max(𝒫^{1/2}H𝒫^{1/2}) exacto. **La asimetría κ≈1% de [K.13][d3f44503] era de UNIDADES** ([Proposición 7][8a3810b0](iii-bis) por bloques; PRECISADO 2026-10-11: la razón no es que las partes sean positivas sino que los dos bloques cruzados son EL MISMO bloque de un Hessiano simétrico, producto 𝒫_P𝒫_E H_pe², un cuadrado), así que los teoremas nativos de retardo y copia EMA con bloques simétricos cubren la instancia y el margen medido r_S+r_A<1 sobra. Sin reciprocidad: espectro complejo (persecución–huida). Frase Nature (CORREGIDA 2026-10-11, C31): *dos agentes que se atienden recíprocamente, con lazos simétricos, se asientan —quizás en lugares distintos— y no giran; girar requiere atención no recíproca, y aun así, en todo lo medido, el giro se amortigua* (Fruchart et al. 2021; Cohen–Grossberg 1983; Hopfield 1984). La versión «no pueden ciclar» era casi vacía: en el canal escalar NADA cicla (traza −(Var_P+Var_E), Bendixson–Dulac) y en dimensión 2–3 no apareció ningún ciclo. **El eje es la reciprocidad, no el signo** (C30): con c>0, c≠1 hay espectro complejo porque el encuentro entra como lugar Y como puntuación; producto cruzado c(1+g·pe)(1+cg·pe), cuadrado sólo en c=1. **Potencial ordinal** Monderer–Shapley (C32): Φ=ln(Z_P+Z_E°), por turnos no hace falta cota de paso. **Una silla por mínimo de más** (C33): Poincaré–Hopf 24/24, las 7 multiestables = 2 mínimos + 1 silla. Abierto: copias EMA vivas sobre el par, cota de paso del mapa simultáneo, paso al límite nativo, ciclos en d≥2.
- **persona ≠ perturbación: lo que la estabilidad rápida pide no es «disolverse» (CORREGIDO 2026-10-12)** — la [Proposición 4][3dcb503c] leía «ρ(J)<1, la perturbación muere» como disolución y pedía ρ(D_xF)=1 para continuar, sobre el MISMO Jacobiano cuya ρ<1 es la hipótesis del [Teorema 1][d3eedbcc]: leído literal, todo el aparato suponía jugadores que se disuelven. La [Definición 5][a63e28d0] escala a la persona alrededor del estado **degenerado** p=0; la [Proposición 4][3dcb503c] escala una **perturbación** alrededor de x*. Que muera es disolverse sólo si x* es degenerado; alrededor de una identidad p*≠0 es sostenerla. El filo |λ|=1 de la libertad-de-continuación vale donde el punto fijo es el degenerado ([Definición 5][a63e28d0], el estado sin cultura del [Apéndice J][c0ad7abb]); alrededor de una identidad, la continuación es ρ<1. Mismo pase: el *weight decay* corre el espectro sólo en un punto que sigue estacionario (el origen), no «compra margen» en todo el juego ([Proposición 23][4a57d885](iii)); caos-acotado se define por el conjunto ω-límite, no por Λ>0 sola.
- **continuar se define por destino, y |λ| tiene dos lecturas (11ª pasada, 2026-10-12)** — el arreglo de la [Proposición 4][3dcb503c] no había bajado un piso: el [Corolario 1][35871d6b], [§4.2][e9a1230b], [§4.4][196f61aa], el [Apéndice B][c619d486], [K.8][c9584388] y el ítem 10 del [Apéndice N][c8ccb8bd] valoraban |λ| unas veces como la [Definición 5][a63e28d0] (máximo en |λ|=1) y otras como margen 1−ρ, y «más ayuda cuesta continuación» y «más libertad-de-meta, menos continuación» no podían valer las dos. Ahora: continuar = banda central de destinos ([E.1][e6b97a10]); la [Definición 5][a63e28d0] es la lectura alrededor del estado degenerado, la [Proposición 4][3dcb503c] alrededor de una identidad; el [Corolario 1][35871d6b] dice cuál usa (sin términos independientes, la primera; con ellos, la segunda). Y un alcance más del mismo día: la reciprocidad excluye la rotación **sólo con lazos simétricos** (`cfe_nonsymmetric_loop_rotates`).
- **con reglas factorizadas el *weight decay* tiene UN umbral, y decide tres cosas (⊢, 12ª pasada, 2026-10-12)** — `regularized_energy_coercive` probaba el piso sobre el rayo de UN factor (`W_q ↦ cW_q`: valencia grado 1, penalización grado 2). Pero `(W_q,W_k)` se aprenden juntas, y sobre el rayo conjunto la valencia es bilineal: grado 2 contra grado 2 (`k=m=2` de la [Proposición 23][4a57d885](v)), y decide el coeficiente. `F_μ(θ) ≥ (μ − ‖p‖R_E/T)‖θ‖²/2 − ln R`: piso syss `μ > ‖p‖R_E/T` —el MISMO umbral que la cuenta de un paso de [K.4][e7bedece] y que la existencia de equilibrios no triviales—. En la instancia escalar el umbral es 1: debajo, `−ln(2cosh u)+μu → −∞`; `u_{n+1} ≥ u_n(1+η(tanh u_n−μ))²` (el desbalance sólo suma) da escape desde fuera de `|u|<artanh μ` con cualquier paso; `u* = ½ln((1+μ)/(1−μ))` existe con forma cerrada; con `μ ≥ 1` no hay no triviales. Con `μ=0` la divergencia de las reglas es **teorema** de la instancia, no la «observación con paso constante» que el paper citaba (el barrido citado itera la capa RÁPIDA). `WeightDecayFloorThreshold.v`, 18 `Qed`. Aprender `W̄=W_qᵀW_k` con `½μ‖W̄‖²` (`k=1,m=2`) tiene piso para todo `μ>0`. Y el mismo día: la «ligadura inversa» del ítem 10 del [Apéndice N][c8ccb8bd] comparaba `|λ|` (multiplicador) con `R₀` (ganancia en el estado degenerado); leídas con el margen `1−ρ`, las dos instancias dicen lo mismo —más libertad-de-meta, más margen— (`effort_buys_goal_freedom_and_margin`).
- **la regla nula es instancia del [Teorema 1][d3eedbcc](i) sólo si su capa rápida es estable, y eso pide canales de valor que se oponen (⊢ escalar, 15ª pasada, 2026-10-13)** — con *weight decay*, en todo punto fijo de F con W_v inyectiva el campo lento es μθ y J=μI (`WeightDecayOriginIsTheTrivialInstance.v`), pero el [Teorema 1][d3eedbcc] pide además ρ(D_xF)<1 en θ=0. Ahí la atención es uniforme y cada jugador responde sólo al estado del otro: F es afín y, en el caso escalar, χ(1) = −c_P c_E β_P β_E con c_X = ηW_vˣ/R. Mismo signo ⇒ autovalor real >1; sin lazo ⇒ autovalor 1; signos opuestos ⇒ puede ser estable (testigo con matriz de Lyapunov entera). `NullRuleFastStability.v`, 17 `Qed`. En d general, medido (`analysis/null_rule_fast_stability.py`): nunca estable con un autovalor de W_vᴾW_vᴱ de parte real ≥0. El mismo día: la convergencia de la [Observación 11][4b1f7844] dejó de importar Baillon–Haddad; desde 2026-10-29 tampoco importa Opial ni la existencia del punto fijo (`observacion11_a`).
- **repertorio compartido ≠ identidad compartida (⊢ `SharedRepertoireSymmetryBreaking.v`, medido 48/48, 2026-09-11 noche; en [§5][e2d1392b] y [K.13][d3f44503] desde la pasada de prosa)** — con bancos idénticos el punto fijo simétrico p=e es un juego de potencial exacto (κ=0) y una **silla** si la atención al otro supera la varianza más plana del repertorio propio, w_e>λ_min(H): el par se diferencia espontáneamente (42/48 sillas, 41 rompen simetría, ‖p−e‖≈1.5–4.6) en la dirección en que el repertorio propio menos discrimina. Estructura exacta: en todo punto fijo la parte antisimétrica del Jacobiano es ½(w_e^P−w_p^E)(I+epᵀ) — **la asimetría del Jacobiano es la asimetría de la atención mutua**, potencial syss Z_P=Z_E; explica κ≈1 %. Y es la misma desigualdad que el small-gain medía: small-gain mide la estabilidad del consenso, no la del punto fijo. **Forma cerrada** (⊢ `SharedIdentityCriticalTemperature.v`, 17 Qed; medido 12/12 a 1e-6): con banco centrado, **T_c = σ_min(C)** — la temperatura crítica de la identidad compartida es el menor valor singular del repertorio; amplitud universal confirmada en 36 instancias (d≤8): a² ≈ 1 − σ_min²/T² con a=‖p−e‖/2 — la separación cuadrática de identidades es uno menos (T_c/T)²; **derivada a primer orden** (2026-09-12): el logit del otro-como-región ⟨p,e⟩=−a² apaga su peso en a², el banco centrado restaura con s²σ_min²a ⇒ a²=1−(T_c/T)²; universal porque ese logit no depende del banco; error ≤6 % (60 amplitudes), orden siguiente dependiente del banco. Inestabilidad linealizada ⊢ sin teorema espectral (`SymmetricExpansionIsInstability.v`, log-convexidad). Fuente: `sources/repertorio-compartido-rompe-la-simetria-2026-09-11.md` §8.
- **el *small-gain* por bloques es la norma EQUIVOCADA para el juego softmax saciado; la correcta es la contracción euclídea = monotonía fuerte local del pseudo-gradiente = el r_S+r_A<1 de [K.13][d3f44503] (medido 24/24 + ⊢ `EuclideanContractionWithoutBlockSmallGain.v`, 2026-09-11 tarde)** — a η₀/2 el Jacobiano conjunto contrae en norma euclídea en 24/24 instancias y cumple max(a+b,c+d)<1 en 4/24: la ganancia propia 1−ηλ_min(H_P) queda a <0.05 de 1 y la cruzada η·w_e(1+‖e−b‖‖p‖) la supera. Suficiente, nunca necesario. **Y la existencia ya no se supone**: `BanachOnInvariantBall.v` (16 Qed) da Banach sobre bola invariante con certificado a posteriori (retracción radial no expansiva ⇒ reducción al Banach global; residuo ≤ (1−c)r ⇒ invariancia); `banach_certificate` lo instancia 24/24 con L_J estimada. **Y sin derivadas** (`MonotoneGameClosesH1OnBall.v`, 17 Qed): con G μ-monótono y β-cocoercivo en la bola, F=id−ηG contrae con factor 1−2ημ+η²μ/β para η<2β (forma Lipschitz ηL²<2μ: verdadera e inútil, 0/24); existencia+unicidad, la Lipschitz global de los campos rápida con 1/μ, tasa 2μ de la EDO. Medido 24/24, y **η₀=2β a 10 %** (el umbral del retardo de [K.13][d3f44503] es la cocoercividad). **Tres obstrucciones de [K.4][e7bedece] eran una** (fila EMA, mapa→EDO, small-gain): la norma del máximo; la fila EMA contrae en euclídea ((1−τ)²+τ²<1). **β ya está acotada** (`PerturbedBaillonHaddad.v`, 13 Qed): β ≥ 1/(√L+κ/√μ)² para DG=S+K — Baillon-Haddad perturbado, sin teorema espectral; 24/24, ajuste 94–100 %, explica β=1/L y η₀=2/L de una vez. **Eslabón Jacobiano→bola reducido** (⊢ `JacobianBoundsOnBallGiveMonotoneCocoercive.v`, 2026-09-12): con cotas puntuales de DG en la bola, monotonía + cocoercividad + punto fijo son teorema módulo el promedio de segmento (TFC); β ya no se muestrea; certificado en forma cerrada (L_DG ≤ 16R_c³) cierra 24/24 sin muestrear en la bola. El TFC vectorial quedó ⊢ (`SegmentAverageFromJacobian.v`, 39 Qed, desde la regla de la cadena para DG); ∅ sólo la fórmula de DG del softmax explícito (regla de la cadena por exp) y la derivación de 16R_c³. **P1-a, en parte**: canal escalar ⊢ `EmaObservationNeverDestabilizes.v` (Jury bajo |a|+|b|<1, ∀τ∈(0,1]), sistema de 4 componentes Schur-estable en el equilibrio en 144/144 instancias medidas, con umbral ≥ instantáneo (medido y local: las copias vivas sobre el mapa acoplado siguen abiertas); pero la predicción «contrae con un peso por bloque» falla en 12/144 y ningún rescate estructurado la salva: la EMA necesita la P de Lyapunov general. Cambia D1: la ruta B es monotonía + bola, no `CoupledSmallGainVector.v`. `sources/small-gain-es-la-norma-equivocada-2026-09-11.md`.
- **la tasa de la brecha es un punto del espectro del mapa acoplado — derivado bajo alineación y MEDIDO (⊢ `GapObservableClosesTheTwoFreedoms.v`, `tests/test_gamma_hat_on_coupled_spectrum.py`, 2026-09-10/11)** — [§4.4][196f61aa] decía «declarada, no derivada». Si el funcional de brecha es autovector izquierdo del mapa acoplado, la brecha tiene tasa propia y esa tasa anula el polinomio característico; el recíproco también (caracterización, lineal 2×2); y **para todo** mapa lineal y funcional no nulo existe función de transición para `s` —lineal o no— **syss** hay alineación (`gap_closes_on_itself_iff_aligned`, 2026-09-11 tarde; = la no identificabilidad de [Observación 2][35364ed1] vista del otro lado). Contrapositivo falsable: ninguna medición de la tasa puede caer fuera del espectro. **La cantidad es la tasa propia de la brecha, NO γ**: en el mapa bilateral γ es raíz propia sólo en {0,1} (`gamma_is_not_in_the_spectrum_bilateral`, contraejemplo γ=4 → espectro {2,−2}); una revisión leyó «γ∈spec(J)» en tres títulos del paper y el contraejemplo vive ahora dentro del archivo. **Medido en el Lewin-former reparado**: el multiplicador `1∓η·tasa` es autovalor del Jacobiano medido (desvío de tasa 0.2–0.3 % a norma baja, hasta 12 % sobre la curva `g·λ_cult=2μ_cult` donde adopción y socialización tienen la misma tasa; residuo lineal en `η`; 6 semillas); el instrumento ciego (acople por dirección, `DirectionOnlyCouplingIsBlind.v`) falla por `5e-2`. `sources/gamma-cae-sobre-el-espectro-2026-09-11.md`.
- **una tasa no es un multiplicador: la frontera `|λ|=1` del instrumento es `R₀ = g·λ_cult/μ_cult = 1`, una razón análoga a `S/C` (⊢ `RateIsNotAMultiplier.v`, medido, 2026-09-11)** — la lectura `g·λ_cult−μ_cult` es una tasa (1/tiempo): su multiplicador cruza el círculo unitario en tasa `=0`, no en tasa `=1`; «tasa = 1» se mueve con el reloj (testigo `a=2,m=1`), `a/m` no. La bifurcación del instrumento es transcrítica en `R₀=1` (multiplicadores en `u=0` y `u*` espejo alrededor de 1, suman 2), y el multiplicador neutro **medido** como autovalor del Jacobiano acoplado cruza 1 exactamente ahí (residuo `1e-5`). Todas las filas «socialización» de las tablas anteriores de [Apéndice J][c0ad7abb] tenían `R₀>1`: cultura establecida. **El instrumento no mide `γ=u'(v)`** (nunca varía `v`; no-introspección, §6): mide `|λ|` y la tasa de la brecha. Instrumento corregido (`analysis/lewin_former.py`: lectura `R₀`, cultura que se disuelve —el `clamp` viejo la congelaba—, barridos que cruzan `R₀=1`); integrado al paper ([§4.6][492e28a6], [Apéndice J][c0ad7abb]). `sources/tasa-no-es-multiplicador-2026-09-11.md`.
- **la estabilidad rápida extendida a un entorno abierto de la línea atada-saciada, para la dinámica real no sólo linealizada (⊢, [Observación 19][f89d6e5e], [Apéndice K.13][d3f44503], sesión 2026-08-22, `sources/campo-libre-ataque-plan-2026-08-22.md`)** — [Observación 11][4b1f7844] cierra la estabilidad rápida exactamente **sobre** la línea `V=cW_q^⊤C`; perturbando aditivamente `V=cW_q^⊤C+Δ` con `Δ` genuinamente libre (no de la forma `AC`: dentro de esa familia "monótono" no agrega nada nuevo sobre "gradiente", `MonotoneForcesGradientTied.v`, resultado independiente), `b` deja de ser gradiente pero la **parte simétrica** de `D_pb` sigue NSD dentro de un margen — cadena de cuatro archivos: (0) `FluctuationDissipationGeneralDim.v` (identidad de Jacobiano dimensión general, `V` libre); (1) `NearTiedLineLocalStability.v` (la linealización cerca de la línea contrae en forma cuadrática, dimensión general, sin autovalores — generaliza [Observación 9][a00a795b] más allá de `d=1`); (2) `TiedLineMultiRegionInstance.v` (instancia (1) contra datos reales por región, corrige un bug de normalización que `PsdRepeller.v` había dejado abierto el 2026-08-21); (3) `LinearizationImpliesLocalStability.v` (método indirecto/de Lyapunov, Elaydi 2005 doi:10.1007/0-387-27602-5 — dada la contracción lineal de (1)/(2) más una cota `o(|x|)` sobre el resto no lineal, tomada como hipótesis en esa cadena, el paso discreto real contrae en una bola explícita). 0 `Admitted` en las cuatro. **Desde 2026-10-28/29 esa hipótesis ya no hace falta**: `Observacion19RealDynamics.v` deriva la contracción del campo *softmax* mismo, y `Observacion19Margin.v` deriva el margen $r_0$ de la admisibilidad y toma $p^*$ de la [Observación 11][4b1f7844] (`observacion19`). Espejo positivo de [Observación 8][b99e3869] (que muestra la inestabilidad de `V=C` persiste en una bola; esto muestra que la estabilidad de la rama saciada persiste en una bola, para la dinámica real). **Alcance sin suavizar**: local en `p` (región acotada `K`, no todo `ℝ^d` — global colapsa por álgebra elemental de vuelta a la línea exacta) y local en `V` (un entorno, no arbitrario); el campo libre lejos de ese entorno sigue abierto (contraejemplo `C=(-1,0,1)`, `V=(-1,10,-1)`). **Integrado a `manuscript/paper.md`** (confirmado 2026-08-28: [Observación 19][f89d6e5e] en [Apéndice K.13][d3f44503] y los ajustes de intro/[§5][e2d1392b]/Conclusión están en el documento).
- **cuarta escala de la frontera crítica: κ₀=0 a nivel de reglas ([Apéndice B][c619d486], sesión 2026-08-08)** — el iterado lento discreto ([Definición 7][3586c6d5]), linealizado en `θ*` y discretizado a paso `η_s` (la misma discretización que sostiene el [Apéndice K.14][0a1194e5]), tiene matriz `M=I-η_s·J` con `J` el Jacobiano de [Teorema 1][d3eedbcc]; para cada autovalor `λ` de `J`, autovalor `μ=1-η_s·λ` de `M`: `|μ|<1 ⟺ η_s<2·Re(λ)/|λ|²` (álgebra exacta de complejos, verificada numéricamente 200k casos, 0 fallos). Esto hace de `κ₀:=min Re(λ)` una **cuarta escala** de la misma frontera crítica que `γ=1`/`|λ|=1`/`Λ=0` (antes "tres umbrales, una frontera", [Apéndice B][c619d486]) — `κ₀>0` es necesario pero no suficiente para que el iterado discreto contraiga: hace falta además `η_s` por debajo de ese umbral, el mismo tipo de cota de paso finito que ya exigen [K.3][2fb61a63] (`T`) y [Observación 11][4b1f7844] (`η*`). Álgebra elemental, no mecanizado en Coq (mismo estatus que el resto de [Apéndice B][c619d486]). **Rechazado por incompatibilidad de alcance, mismo pase**: conectar `H(w)` ([Observación 13][1724e8f6]) o la métrica de bisimulación a `T>0` (Proposiciones [17][932ae7c9]/[18][6a944442]) con `γ`/`|λ|` — ambas viven bajo la "lectura de política de muestreo", que el propio paper marca como **no consecuencia** de las Definiciones [1][66f7e1ad], [2][35dbd699], [3][d3826d50] y [4][ecba2324] donde `γ`/`|λ|` se definen; forzar la conexión sería conflación de categorías, no simplificación.
- **γ para F4 (reglas discretas, sin gradiente): intentado y no cerrado (sesión 2026-08-09)** — [E.4][dff0584a] afirma que `γ=u'(v)` "vive" en F4 sin decir cómo, dado que ahí no hay gradiente. Candidato bien tipado: `b_t` es una secuencia por la propia [Definición 1][66f7e1ad] (`p_{t+1}=p_t+ηb_t`), y a `T→0` colapsa a una palabra sobre alfabeto finito (Lema [H.6][0421e09e]'), así que Levenshtein aplica sin el error de tipos que ya hundió el intento directo sobre `V,N` (`complejidad-combinatoria.md` §8). **Primer experimento (mal diseñado, descartado):** perturbar la configuración inicial bajo una regla FIJA y seguir `d_Lev(t)/d_Lev(0)` — separa limpio Clase 1/3/4 (Reglas 250/30/110, 30 corridas c/u), pero es exactamente lo que `Λ` ya mide para F1; no toca F4 en absoluto. **Segundo experimento (el que sí corresponde a F4):** perturbar la REGLA en un bit (vecino en distancia de Hamming sobre la tabla de 8 bits), misma configuración inicial, seguir la divergencia — las tres clases saturan al mismo valor (~40/121 celdas) casi de inmediato, sin distinguirse: el espacio de reglas de un CA elemental no es "suave" bajo Hamming-en-la-tabla (un bit de la regla puede cruzar de clase). **No cerrado, no descartado del todo**: el fallo es del diseño ingenuo (Hamming plano sobre bits de regla), no necesariamente de la idea; una métrica de reglas ponderada por similitud de comportamiento en vez de por bits crudos queda sin probar. No escribir en el paper sin ese rediseño.
- **el bivector de `A` (⊢, [Apéndice L][cffa5935], [Lema 3][af2214e8] y [Corolario 3][94515021])** — la parte antisimétrica `A` de `J=S_J+A` ([Proposición 7][8a3810b0]) **es**, salvo el isomorfismo estándar `Λ²(ℝᵐ) ≅ 𝔰𝔬(m)` de Clifford (bivector ↔ matriz antisimétrica, vía el producto conmutador `½(Bv-vB)`), un bivector `B_A ∈ Λ²(Θ)`; en el caso LQ, `B_A = -((2+c₀-a₀)/2D)·e₁e₂`. Cierra —parcialmente— el ítem "migración a Clifford" de `ideas_main.md`: no es mecanismo nuevo, es mostrar que dos objetos ya en el texto (cuña de Clifford, S+A de Bendixson) son el mismo. Ver `sources/algebra-clifford.md` §4.
- **acoplamiento de Clifford `κ(P,E)=b^P b^E` (⊢ en [Apéndice O][e6c74be4] desde el 2026-11-06: `CliffordModelGeneralM.v` construye $\mathrm{Cl}(d,0)$ para todo $d$ y prueba `b^P b^E = ⟨b^P,b^E⟩ + b^P∧b^E` con la cuña leída de vuelta; [Apéndice M][3308e096])** — capa nueva, no reemplazo: producto geométrico de las dos conductas `b^P, b^E` (cada una ya `=S_X/C_X`); grado 0 = candidato de alineamiento (⚠ no es `γ`), grado 2 = candidato de desacuerdo, **en el espacio de estados** `Λ²(ℝᵈ)` — ⚠ distinto de `Λ²(Θ)` donde vive `B_A`; sólo coinciden en dimensión (ambos `≅ℝ`) si `d=m`, sin identificación canónica probada — y, en el caso LQ, **refutada** (ver más abajo, [Observación 15][ec1be526]). **Sí probado ([Corolario 5][66866ab6], `a∧a=0`)**: con regla y lectura compartidas (`b^P=b^E`, fila F1 homogénea) el grado 2 se anula; sólo se activa con reglas heterogéneas (F4/F8), en línea con que la Reina Roja de reglas también exige `A≠0` — ⚠ en la codificación literal del [Apéndice F][f70f4550] (valores escalares) esto es vacuo, `Λ²(ℝ)=0` siempre; [Apéndice M.4][9c73d081] da la salida (valores one-hot, dicotomía booleana exacta a `T→0`). **Sí probado ([Proposición 20][b425b9a3], identidad de Lagrange)**: `⟨κ⟩₀² + ‖⟨κ⟩₂‖² = ‖b^P‖²‖b^E‖²` — alineamiento y desacuerdo son coseno/seno de un mismo ángulo a escala fija, nunca independientes; [Corolario 5][66866ab6] es su caso límite `θ=0`. **Sí probado ([Observación 14][e03985d1])**: `⟨κ⟩₀` y `γ` son observables de capas de modelado distintas y libremente ajustables por separado (ninguna definición los liga) — no hay relación genérica que probar, sólo hipótesis adicionales por imponer. **Sí probado, en sentido negativo ([Observación 15][ec1be526])**: en LQ, ninguna lectura canónica de `b^P∧b^E` coincide con `B_A` — con las conductas propias (`b^P,b^E∈ℝ`) el wedge es cero por dimensión; con `b^X:=-∇_x𝓕_X` en el espacio de estados conjunto, `b^P∧b^E = -(a₀-1)(1+c₀)·ḡ_P(θ)ḡ_E(θ)·e₁∧e₂` (nulo en `θ*`, y con `a₀=1` nulo en *todo* punto por colapso de `b^P≡0`), mientras `B_A` es constante en `θ`. Si existe relación genuina, es entre `B_A` y la *sensibilidad* del equilibrio ([Proposición 11][6ce8a7df]), no entre conductas instantáneas.
- **el bivector de la valencia, cuantizado (⊢, [Apéndice L][cffa5935], [Proposición 15][c875b005] ampliada)** — no sólo "se anula en el acierto": en cualquier error `i≠i*` con claves one-hot, `N∧C_i` es un bivector de norma exactamente 1, independiente de `T`, de `V`, y de cuál error se compare. Lo que depende de `T` y se anula en `T→0` es el **peso** softmax que multiplica a ese término, no el bivector mismo — distinción que evita leer "el conflicto decae con la temperatura" cuando en realidad decae el peso del error, término por término cuantizado.
- **retroalimentación pura y criterio exacto a `m=2` (⊢, [Apéndice L][cffa5935], Proposiciones [11][6ce8a7df] y [12][be4dfbf1])** — con `H:=blockdiag` de los Hessianos propios congelados (simétrica) y `Σ:=G·∂_θx*` ([Lema 2][73652025]), `J=H+Σ` da `A=½(Σ-Σᵀ)`: el bivector de la Reina Roja **es** retroalimentación del equilibrio rápido sobre las reglas, nunca los Hessianos congelados — sin sensibilidad (`∂_θx*=0`), espectro real, Reina Roja imposible; además `|Im λ|≤‖A‖₂≤‖G‖‖∂_θF‖/σ_min(I-D_xF)`, la primera desigualdad real entre la escala del Jacobiano de reglas y el margen de contracción de la capa rápida (⊢ entera; para `D_xF` normal, `σ_min ≥ 1−ρ` en el bloque nativo). A `m=2`: `det J = det S_J + ‖B_A‖²` (`tr J=tr S_J` ya [Proposición 7][8a3810b0](iv)) — en la ecuación lenta la parte rotacional **nunca** desestabiliza sola (en el iterado a paso `η_s` sí puede, [B.3][55fe1f04]), y si `S_J` es silla (`det S_J<0`, `tr S_J>0`) el acoplamiento **estabiliza** exactamente cuando `‖B_A‖>√(-det S_J)` (estabilización giroscópica); la Reina Roja es exactamente `tr S_J≤0 ∧ ‖B_A‖>½(λ₁(S_J)-λ₂(S_J))`. Verificado contra el caso LQ ([Proposición 9][fd9648e7]) entrada por entrada.
- **ortonormalidad innecesaria; tasa acotada por el bivector (⊢, [Apéndice L][cffa5935], [Proposición 16][4cc3f233])** — la [Proposición 1][b4d563a4] no necesita claves ortonormales, sólo autodominancia de Gram (`g:=min_i(⟨C_i,C_i⟩-max_{j≠i}⟨C_i,C_j⟩)>0`), y la condición es exacta: con `|A|≥2`, el puente vale **para toda regla** si y sólo si `g>0` (para una regla fija el «sólo si» no vale: una regla constante sobrevive con cualquier clave). Mecanizada entera en Coq el 2026-10-25, con la 17; cualquier familia de vectores unitarios **distintos** basta (no ortogonales), mientras que claves linealmente independientes no unitarias pueden fallar (contraejemplo explícito) — corrige una salvedad del [§6.1][45613028] que decía "no ortonormal ⇒ empates", falso en general. Cota exponencial `|b(T)-V_{i*}|≤2V_max(m-1)e^{-g/T}`, con `g≥½ min‖C_i∧C_j‖²` en claves unitarias (la [Proposición 15][c875b005](ii) es el caso extremal): la tasa de la métrica de bisimulación que el [Apéndice L.3][a6c36731] dejaba como candidata queda acotada por debajo por la norma mínima del bivector de conflicto; con claves opuestas el bivector es cero y la tasa no (`g=2`). Con redondeo al alfabeto, hay conjugación **puntual exacta** (no sólo en el límite) para todo `T<T*=g/ln(4V_max(m-1)/δ_𝖠)`.
- *(Estado de hoy, 2026-10-31: (i), (ii) y (iii) valen en general $n$ y están ⊢ en [Apéndice O][e6c74be4]; lo que sigue es el registro de 2026-09-02, cuando no lo estaban.)* **el kernel de la [Proposición 16][4cc3f233], sobre claves de cubo, es el operador de ruido de Boole; robustez incondicional para reglas lineales (⊢ en prosa / ◐ en Coq —(ii) positividad ⊢ en general `n,T`; (i) ⊢ para la instancia Regla 30 `T=2`; general `n` de (i) y (iii) siguen ∅—, [Apéndice L.4][d292d175], [Proposición 21][63d1f692], sesión 2026-09-01/02)** — para la familia de claves de cubo `{-1,+1}^n` normalizado ([Proposición 1][b4d563a4], [Apéndice F.6][46027b36]), `alpha_j=<C_i*,C_j>` factoriza exacto por coordenada, lo que da `b(T)=sum_U f-hat(U) rho^|U| chi_U(i*)` con `rho:=tanh(1/(nT))` — el operador de ruido `T_rho` estándar del análisis de funciones booleanas (O'Donnell 2014) actuando diagonalmente sobre el espectro de Fourier-Walsh de la regla. Dos consecuencias probadas: (ii) reglas lineales ([Apéndice F.4][3627369e]: 90, 150 — espectro concentrado en un único nivel) redondean correcto para **todo** `T>0`, sin umbral — estrictamente más fuerte que la [Proposición 16][4cc3f233](iii) para esa subclase; (iii) reglas no balanceadas ni constantes fallan necesariamente el redondeo a `T` suficientemente grande (`b(T)→f-hat(∅)` cuando `T→∞`, de signo fijo, contra el vecindario minoritario). Alcance honesto, en el propio cierre de [L.4][d292d175]: balanceada-o-constante es necesaria (48 de 70+2 candidatas sobreviven hasta `T=3` en el barrido de 256 reglas elementales) pero no suficiente; lineal es suficiente pero cubre sólo una fracción chica de esas 48 — qué predice la robustez de una regla balanceada-no-lineal queda abierto, no resuelto. Verificado numéricamente en dos escalas independientes (`n=3` elemental, `n=9` Juego de la Vida) — `analysis/ca_bridge_noise_operator.py`. Corrección de alcance en el mismo pase, [Apéndice N, ítem 1][07d376e4] del paper: "no hay gradiente sobre reglas discretas" es exacto sólo para la convergencia determinista del [Teorema 1][d3eedbcc] (co-adaptación de reglas), no para la estabilidad de una regla individual fija (Λ, [F.3][23ca5e33]), que sí tiene ruta discreta nativa (*damage spreading*, Figura 2) — y el candidato de cadena de Markov para la co-adaptación misma es numéricamente calculable (verificado, `analysis/rule_coadaptation_spectral_gap.py`) pero sin cota general rigurosa del tipo [Teorema 1][d3eedbcc].

  **Continuación 2026-09-02, mitad de (ii) cerrada en Coq**: `coq/theories/Proposicion21RuidoPositividad.v` mecaniza `rho^s>0` para todo `T>0`, reutilizando `mytanh`/`tanh_pos` (`mytanh x>0` para `x>0`) de `HopfieldResidualInstability.v` — el hecho más difícil ya estaba mecanizado, sólo nunca reutilizado. 0 `Admitted`, `check.sh` código 0. Contingente a la identidad de factorización de (i) como hecho de prosa, misma convención que `P≻0` del [Teorema 1][d3eedbcc]; (i) misma e (iii) siguen `∅`.

  **Continuación 2026-09-02, la pregunta "qué predice la robustez de una regla balanceada-no-lineal" — media respuesta, no sólo conjetura**: de las 56 reglas balanceadas-no-lineales de 3 bits, las 24 que fallan (nivel de Fourier promedio `2.0`) son, **sin excepción**, exactamente las que factorizan como `φ(x)=s_i(x_i)·g(resto)` para alguna coordenada `i`, con `g` necesariamente no balanceada — y esto **se demuestra** ([Corolario 6][681b8a02], [Apéndice L.4][d292d175]) por reducción directa a la [Proposición 21][63d1f692](iii) vía multiplicatividad de caracteres (`chi_U=chi_{i}·chi_{U\i}`), aplicada a `g`, con el **mismo** `rho(T)` de (i) (no renormalizado a 2 variables). Las 32 que sobreviven (nivel promedio `1.5`) **no** admiten esta factorización para ninguna coordenada, sin excepción — verificado, no probado que sea suficiente para sobrevivir (sólo que el mecanismo de falla conocido no las alcanza). La conjetura se estrecha de "sin ningún patrón conocido" a "~~irreducible por coordenada ⟹ sobrevive~~ **REFUTADA 2026-09-19** (Weinberger y Shayevitz, arXiv:1801.04103, Ejemplo 3.3: LTF balanceada en $n=11$, monótona luego irreducible, que falla en $\rho\approx0{,}4$; y su Teorema 3.5 «Majority is USP» mata la lectura por influencia total $<2$, que falla ya en $n=7$). La propiedad se llama *uniform self-prediction* y caracterizarla es su Problema 8.1, abierto". `analysis/coordinate_separable_rules.py`. La demostración de [Corolario 6][681b8a02] nunca usa `n=3` — verificado también `n=9`/`n=15`, `analysis/corolario6_general_n.py`. Y "can be related to shannon channels?" — sí, exacto: `T_rho` es por definición un canal binario simétrico de Shannon, `p(T)=(1-rho)/2`, verificado `1e-9`, `analysis/noise_operator_bsc_channel.py` (Nota, [Apéndice L.4][d292d175]).

  **Continuación 2026-09-02, [Corolario 6][681b8a02] cerrado en Coq para una instancia concreta**: `coq/theories/Corolario6InstanciaRegla30.v` mecaniza el cambio de signo (`b<0` mientras `phi(istar)=+1`) para Regla 30, `T=2`, reutilizando `rho_pos` de `Proposicion21RuidoPositividad.v` (primera reutilización cruzada de ese teorema) más una cota `e^{1/3}<2` vía `exp_le_3` del stdlib (confirmado presente por test aislado antes de confiar en el nombre) y el truco de elevar al cubo. 0 `Admitted`, `check.sh` código 0. El caso general `n` sigue `∅` (misma laguna de Fourier-Walsh que (i)/(iii)) — esta instancia demuestra que el mecanismo es mecanizable, no que el enunciado general esté cerrado. Dos lecciones de depuración nuevas en `TODOS.md`/`attack-coq-gap/SKILL.md`: (1) un error de dirección de desigualdad tras `destruct` detectado por el mensaje de tipo exacto de Coq, no por `nra` fallando genérico; (2) escribir la notación asterisco-antes-de-paréntesis DENTRO de un comentario que describe ese mismo bug reproduce el bug.

  **Continuación 2026-09-02, Hfactor cerrado ([Proposición 21][63d1f692](i), instancia concreta)**: `coq/theories/Proposicion21iInstanciaRegla30.v` prueba —no asume— la identidad de factorización $b=\rho(3,2)\cdot B_g$ para Regla 30, `T=2`: una identidad puramente algebraica en `exp(1/6)` (verificada a mano vía expansión polinómica antes de escribir Coq, sin necesitar ninguna desigualdad numérica). `Corolario6InstanciaRegla30.v` reescrito para consumirla — ya no toma `Hfactor` como hipótesis, es un teorema completamente libre de hipótesis. Tres lecciones de depuración nuevas: (1) `assert (H:T) := term.` no es sintaxis Coq válida (usar `pose proof ... as H`); (2) la dirección de `rewrite H` importa — si el objetivo tiene el lado derecho de `H`, hace falta `rewrite <- H`; (3) `let x := expr in ...` en un enunciado de Lemma no se despliega confiablemente sólo con `simpl`. El caso general `n` de (i) sigue `∅`, misma laguna que (iii); (iii) misma sigue sin teorema propio con ese nombre, aunque su contenido ya está demostrado dentro de `Bg_at_T2_negative` para esta `g` concreta — no registrado como (iii) por separado, para no sobreclamar.
- **árbol de decisión a `m=2`, imposibilidad a Poincaré–Bendixson (en Coq ⊢ para el campo lineal de la [Proposición 9][fd9648e7], sin Poincaré–Bendixson, desde el 2026-10-25; el caso C¹ general sigue sin mecanizar), y el bivector a dimensión general (⊢, [Apéndice L][cffa5935], [Corolario 4][10b692c4]/Proposiciones [13][7b816721] y [14][6eccdce2])** — [Corolario 4][10b692c4] ensambla [Proposición 12][be4dfbf1] + [Teorema 1][d3eedbcc] + [Definición 9][78a3e7a6] en un árbol total sobre `(tr S_J, det S_J, ‖B_A‖)`. [Proposición 13][7b816721]: a `m=2`, el caos-acotado (uno de los seis destinos de la [Definición 6][12ecc9d2]) es **imposible** — Poincaré–Bendixson sobre `θ̇=-ḡ(θ)` con `ḡ∈C¹(ℝ²)`, sin insumos nuevos (con estacionarios aislados; el enunciado de la [Proposición 13][7b816721] en el paper, [Apéndice L.2][4764bcb5], trata también el caso lateral de estacionarios no aislados); hace falta `m≥3`. [Proposición 14][6eccdce2] generaliza el bivector más allá de `m=2`: `e₂(J)=e₂(S_J)+‖B_A‖²` a **toda** dimensión (`e₂`=segunda función simétrica; a `m=2`, `e₂=det`, es la [Proposición 12][be4dfbf1]); a `m=3` todo bivector es simple (`A=[ω]×`, eje axial `ω`) y `det J=det S_J+ωᵀS_Jω`, con criterio Routh-Hurwitz completo en grado 3; y **refutación explícita** de que `‖B_A‖` sola decida más allá de `m=2` (`S_J=diag(1,1,-1)`, eje `e₃`: `det J=-1-ω₃²` decrece con `‖B_A‖` — la rotación profundiza la silla). Lo que decide a `m≥3` es el eje relativo a los autovectores de `S_J`, no la norma. **Mecanización en Coq (2026-08-20)**: [Corolario 4][10b692c4] (árbol a `m=2`) ahora `⊢` completo — `coq/theories/Corolario4TreeM2.v`, partición exhaustiva/excluyente + contenido espectral de cada rama, reutilizando el motor cuadrático 2×2 ya general de `RouthHurwitzLQ.v`. De [Proposición 14][6eccdce2], mecanizados (i) dimensión general (`e₂(J)=e₂(S_J)+‖B_A‖²`, álgebra pura de trazas), a `m=3` (ii) la identidad producto-cruz y (v) la refutación numérica, y **(iii) el criterio Routh-Hurwitz cúbico**, también cerrado 2026-08-20 — no vía extracción de raíces, sino por reducción de grado: una raíz real hipotetizada (existencia por Bolzano, mismo patrón que Hecho 5/Borkar), factorizada por una identidad polinómica pura, con el factor cuadrático restante reducido al motor 2×2 ya general de `RouthHurwitzLQ.v` — todo en `coq/theories/BivectorE2GeneralDim.v`. **(iv)** (todo `m`, autovalores de una matriz antisimétrica en la métrica de `S_J`) sigue
sin la identidad determinante completa, pero **su pieza foundacional cerró 2026-08-22**:
`coq/theories_native/AntisymmetricPurelyImaginary.v` (`antisym_eigenvalue_purely_imaginary`,
0 `Admitted`, 3 `Qed`) prueba que los autovalores de una matriz real antisimétrica son
puramente imaginarios — el hecho `±iμ_k` que (iv) da por sentado, nunca antes mecanizado
aquí. Habilitado instalando `rocq-mathcomp-real-closed` (opam, switch `libertad-coq`): su
`complex.v` da `R[i]` como `numClosedFieldType` genuino sobre `Coq.Reals.R` (ya `rcfType`
vía `Rstruct.v`), la teoría espectral que este proyecto nunca pudo mecanizar en WASM (sin
números complejos en absoluto). **Segunda pieza cerrada, mismo día**:
`coq/theories_native/SymmetricRealEigenvalues.v` (`sym_eigenvalue_real`, 0 `Admitted`,
3 `Qed`, misma técnica con el signo invertido, compiló limpio al primer intento) prueba
que los autovalores de una matriz real simétrica son reales — el prerequisito directo de
$S_J^{-1/2}$. **Tercera pieza, mismo día**:
`coq/theories_native/HermitianSquareRootExists.v` (`Sc_half_sqr`/`Sc_half_hermsym`,
0 `Admitted`, 6 `Qed`) construye, directamente sobre el teorema espectral ya probado de
`mathcomp/algebra/spectral.v` (no re-derivado), una raíz cuadrada **hermítica compleja**
de $S$: `Sc_half²=Sc` incondicional, `Sc_half` hermítica dado `D≥0`. Alcance honesto: NO
es todavía el $S_J^{-1/2}$ real que hace falta — hermítica no es real. **Cuarta pieza,
mismo día, corrige una predicción propia**: el encabezado de `HermitianSquareRootExists.v`
predijo que faltaría análisis real (cociente de Rayleigh, compacidad) — incorrecto.
`coq/theories_native/RealEigenvectorExists.v` (`real_eigenvector_exists`, 0 `Admitted`,
6 `Qed`) prueba, con álgebra pura, que una matriz real simétrica tiene un autovector
genuinamente real: dado un autovector complejo `v=u+iw` para el autovalor real $a_0$,
igualar partes real/imaginaria de `v·S_c=a_0·v` da `u·S=a_0·u` y `w·S=a_0·w` como
ecuaciones reales; como `v≠0`, uno de `u,w` es el autovector real buscado. Da UN
autovector, no una autobase completa — falta la inducción (complemento ortogonal
invariante por simetría, restricción a dimensión `n-1`) para la descomposición espectral
real completa. **Quinta pieza, mismo día**: `coq/theories_native/
OrthogonalComplementInvariant.v` (`orthogonal_complement_invariant`, 0 `Admitted`,
3 `Qed`, dos rondas — el más rápido de los cinco, álgebra real pura, sin necesitar
`rocq-mathcomp-real-closed`) prueba exactamente ese hecho estructural: si `x` es
ortogonal a un autovector real `u` de `S`, entonces `x·S` también lo es — `S` mapea el
complemento ortogonal de `u` dentro de sí mismo, el paso que hace legítima la inducción.
**Sexta pieza, mismo día — Tier A de un plan tiereado** (`sources/muro-espectral-
numeros-complejos-nativo-2026-08-22.md` §7): `coq/theories_native/GramSchmidtStep.v`
(`gram_schmidt_project`/`normalize_unit`, 0 `Admitted`, 7 `Qed`) cierra el paso atómico de
Gram-Schmidt sobre $\mathbb R$ (`spectral.v` sólo lo tiene sobre $\mathbb C$). **Séptima
pieza, mismo día — Tier B**: `coq/theories_native/GramSchmidtList.v`
(`project_all_orthogonal`, 0 `Admitted`, 4 `Qed`, primer import cruzado entre archivos
nativos de esta sesión — `Require Import Libertad.GramSchmidtStep`) generaliza el paso
atómico a una lista ortonormal completa: proyectar `v` contra `project_all v es` deja el
residuo ortogonal a **cada** elemento de `es`, no sólo al último plegado. Falta todavía el
`Fixpoint` que construye la lista ortonormalizada en sí (este archivo prueba el invariante
que esa construcción necesitaría, no la construcción). **Octava pieza, mismo día — Tier B
ensamblado**: `coq/theories_native/GramSchmidtConstruct.v` (`gram_schmidt_orthonormal`,
0 `Admitted`, 4 `Qed`) construye ese `Fixpoint` en sí: `gs_step` proyecta `v` contra todo
lo ya construido y, si el residuo no es cero, lo normaliza y lo añade (lo descarta si es
cero, así la construcción es total sobre cualquier lista de entrada); `gram_schmidt vs :=
foldl gs_step [::] vs`; el teorema principal prueba que la salida es siempre una lista
ortonormal. Necesitó una lema nueva de `GramSchmidtStep.v`, `normalize_preserves_orthogonal`
— citada por varios docs de este proyecto como ya cerrada cuando en realidad nunca se había
escrito (7 lemas en el archivo, ninguno con ese nombre); corregido en la misma sesión, una
línea (`dotv_scale_l` más la hipótesis). Falta todavía la preservación de span (que la
lista generada genere el mismo subespacio que la entrada). **Novena pieza, mismo día —
Tier C**: `coq/theories_native/RestrictSymmetricSubmatrix.v` (`restrict_sym`,
`restrict_intertwine`, `orthonormal_rows_reconstruct`, 0 `Admitted`, 3 `Qed`, las tres
compiladas limpias al primer intento) da, para `B:'M[R]_(m,n)` y `S:'M[R]_n`, `restrict B
S := B·S·Bᵀ`: es simétrica siempre que `S` lo sea (`restrict_sym`, álgebra pura de
transposición, sin hipótesis de ortonormalidad); y si `B·S = restrict B S · B` (cada fila
de `B·S` es exactamente la combinación de filas de `B` que `restrict B S` calcula),
entonces `restrict B S` actúa genuinamente como `S` sobre ese subespacio
(`restrict_intertwine`). **Alcance honesto**: la hipótesis de `restrict_intertwine` NO se
deriva aquí — necesita `B·Bᵀ=1` (filas ortonormales) y que el espacio-fila de `B` sea
EXACTAMENTE el complemento ortogonal completo (no sólo estar contenido en él), que es
justo la preservación de span todavía abierta de Tier B; dejada como hipótesis explícita a
propósito, no simulada. **Décima pieza, mismo día — mitad inferior de la preservación de
span de Tier B**: `coq/theories_native/GramSchmidtResidualCombination.v`
(`project_all_affine`, `project_all_zero_combination`, 0 `Admitted`, 2 `Qed`, ambas
compiladas limpias al primer intento) prueba que el residuo `project_all v es` es
SIEMPRE `v` menos alguna combinación lineal real explícita de `es` (inducción reflejando
la propia recursión `foldl` de `project_all`, construyendo los coeficientes, no sólo
mostrando existencia abstracta); el corolario directo: si ese residuo llega a ser `0`,
`v` mismo es una combinación explícita de `es` — leído por contrapositiva, `gs_step`
(`GramSchmidtConstruct.v`) descarta un vector exactamente cuando ya era linealmente
dependiente de lo anterior, nunca de otro modo. **Alcance honesto**: da la herramienta
("un residuo nulo fuerza dependencia"), no todavía el corolario terminado (que
`gram_schmidt` sobre una lista linealmente independiente conserva el largo, y por tanto,
vía un argumento de rango, su espacio-fila iguala el span de la entrada) — eso necesita
una noción de independencia lineal para listas completas (esto sólo da "un vector
dependiente de una lista fija") y un argumento de dimensión que conecte la lista con un
subespacio real de `mxalgebra.v`, no intentado aquí. **Undécima pieza, 2026-08-23 — mitad
superior de la preservación de span, caso descartado**: `coq/theories_native/
GramSchmidtSpanPreservation.v` define `in_span`/`same_span` (span vía combinación
explícita, sin `mxalgebra.v`) y prueba `gs_step_same_span_dropped`: cuando `gs_step`
descarta `v` (residuo ya `0`), el span no cambia — vía `in_span_rcons_l` (extender una
lista sólo agranda lo que genera) e `in_span_rcons_dep` (si `v` ya está generado por
`base`, añadirlo no cambia el span). 0 `Admitted`, extendido el mismo día con `in_span_add`/`in_span_scale` (el span es
cerrado bajo suma y escalado — álgebra de span general, no específica del caso
descartado) e `in_span_rcons_r` (el vector añadido está trivialmente en el span de la
lista extendida; corregido tras un primer intento chocar con ambigüedad de tipo en los
literales numéricos — `nseq (size vs) 0`/`1` necesitaron anotación `:R` explícita, nada
fijaba su tipo en la afirmación aislada). **CERRADO EN FORMA COMPLETA, mismo día**: con
`in_span_rcons_split` (la lema de descomposición, inversa de `in_span_rcons_dep`),
`same_span_kept_generic` (el contenido combinatorio reutilizable del caso RETENIDO,
desacoplado de `project_all`/`normalize`), `gs_step_same_span_kept` (envoltorio
concreto), `gs_step_same_span` (ambos casos ensamblados) y finalmente
`gram_schmidt_foldl_same_span`/`gram_schmidt_same_span` — el teorema que el plan de Tier
B pedía desde el principio: `gram_schmidt` NUNCA cambia lo que genera su entrada,
incondicional, sin ninguna hipótesis de independencia. 12 `Qed` en total, 0 `Admitted`.
**Alcance honesto, actualizado**: la preservación de span de Tier B está cerrada por
completo. **Duodécima pieza, mismo día**: `coq/theories_native/
GramSchmidtOrthonormalMatrix.v` (`mxof`, `orthonormal_list_dotv`, `mxof_gram`, 0
`Admitted`, 2 `Qed`) cierra la mitad de ORTOGONALIDAD del puente que
`restrict_intertwine` necesita: apilando una lista `vs` en una matriz `mxof vs`, si `vs`
es `orthonormal_list` entonces `mxof vs · (mxof vs)ᵀ = 1` — exactamente la hipótesis
`B·Bᵀ=1` que `orthonormal_rows_reconstruct` (`RestrictSymmetricSubmatrix.v`) pedía.
Probado vía `orthonormal_list_dotv`, que reescribe la definición recursiva de
`orthonormal_list` como un enunciado indexado (`unliftP`, el idioma estándar de
mathcomp para partir un índice de `'I_n.+1` en cabeza/cola, calza exactamente con la
propia recursión de `orthonormal_list`). **Decimotercera pieza, mismo día — mitad de
LARGO, sin `mxalgebra.v`**: `coq/theories_native/GramSchmidtNoDrop.v` (`indep_list`,
`gram_schmidt_take_step`, `gram_schmidt_size_preserved`, 0 `Admitted`, 2 `Qed`) cierra
la mitad de SPAN de otra forma, evitando el rango de `mxalgebra.v` por completo: bajo
`indep_list vs` (cada elemento no es combinación de los anteriores en la lista,
exactamente el orden que `gram_schmidt` chequea), ningún `gs_step` descarta nada —
hacerlo exhibiría, vía `project_all_zero_combination` y `gram_schmidt_same_span` (ya
probados), justo la combinación que `indep_list` prohíbe; reutiliza todo lo ya
construido en vez de un argumento de rango nuevo. **Alcance honesto**: cierra el LARGO
del resultado de `gram_schmidt`, que junto con el span (ya cerrado) y la ortonormalidad
(ya cerrada) da una base genuina — falta todavía producir una lista EXPLÍCITA que sea
base de `kermx(uᵀ)` (el conteo de dimensión ya es gratis, per el plan, la lista no) y
la traducción final de "mismo span + mismo largo + ortonormal" a la identidad
matricial `B·S=restrict B S·B` en sí. **Decimocuarta pieza, mismo día — puente
`in_span`↔`submx`**: `coq/theories_native/GramSchmidtSubmxBridge.v` (`mul_row_mxof`,
`in_span_iff_submx`, 0 `Admitted`, 2 `Qed`) conecta `in_span`/`same_span` (basado en
`seq`) con `(x<=mxof vs)%MS` de `mxalgebra.v` (contención de espacio-fila), vía la
propia caracterización de `submxP`. Necesitó tres correcciones de depuración: (1) el
mismo error de orden `first`/`last` de siempre en un `nth_map` condicional; (2) el
argumento `n` de `nth_enum_ord` resultó ser IMPLÍCITO (a diferencia de la convención
habitual de este proyecto donde `n` siempre es explícito), invalidando los primeros
intentos posicionales; (3) la conclusión `:>nat` de `nth_enum_ord` y el `\val` que
aparece en la meta no coinciden sintácticamente pese a ser iguales — resuelto con
`nth_ord_enum` (igualdad directa a nivel de ordinal), no con `val_inj`. **Alcance
honesto**: sólo la lema conectiva — falta todavía convertir `same_span`/
`gram_schmidt_size_preserved` en una IGUALDAD de subespacio de `mxalgebra.v` para un
`vs` concreto (una base de `kermx uᵀ`), y de ahí a la hipótesis de
`restrict_intertwine` en sí. **Decimoquinta pieza, mismo día — same_span → igualdad de
subespacio**: `coq/theories_native/GramSchmidtSubspaceEq.v` (`row_mxof`,
`same_span_mxof_submx`, `same_span_mxof_eqmx`, 0 `Admitted`, 3 `Qed`, **las tres
compiladas limpias al primer intento** — el pago de las lecciones de depuración
acumuladas en los cuatro archivos anteriores de este hilo) eleva el puente de un
vector a listas ENTERAS: `same_span vs ws` se traduce en la igualdad de subespacio
genuina de `mxalgebra.v`, `(mxof vs == mxof ws)%MS` — exactamente la forma que
`restrict_intertwine` necesita. Vía `row_subP` (submx se reduce a un chequeo
fila-por-fila) y `row_sub` (una fila siempre está en el espacio-fila de su propia
matriz, trivialmente — sin necesitar construir ningún vector de base elemental a
mano). **Alcance honesto**: sigue siendo un puente ABSTRACTO — falta producir la
lista CONCRETA (base de `kermx uᵀ`) y el paso final a la hipótesis de
`restrict_intertwine` en sí (`B·S=restrict B S·B`). **Decimosexta pieza, mismo día —
la lista explícita, mitad de ORTOGONALIDAD**: `coq/theories_native/
OrthogonalComplementBasis.v` (`e`, `basis_expand`, `nonzero_has_nonzero_entry`,
`dotv_e`, `vbasis`, `vbasis_orthogonal`/`vbasis_all_orthogonal`, 0 `Admitted`, 5
`Qed`) empieza a producir la lista concreta por construcción directa (eliminación
gaussiana contra una coordenada no nula de `u`, sin `kermx`/`row_base` de
`mxalgebra.v`): `vbasis u k` da `n-1` vectores indexados vía `lift k` (biyección
estándar de mathcomp sobre `'I_n\{k}`), cada uno un vector base estándar en una
posición ≠`k` con su coordenada `k` eliminada contra la restricción de `u` — y cada
uno es genuinamente ortogonal a `u`. **Extendido el mismo día**: `vbasis_key_coord`
(la coordenada `k` de `x` queda determinada por las demás cuando `dotv x u=0`, vía
`bigD1_ord` — lema de partición de suma de `fintype.v` que YA EXISTÍA, la nota
anterior de que faltaba construirlo era incorrecta) y `vbasis_basis_split`
(`x=(x0k)·e_k+Σ_j(x0(lift k j))·e_(lift k j)`, vía `basis_expand`+`bigD1_ord`).
**CERRADO EN FORMA COMPLETA, mismo día**: `vbasis_spans_eq` (el pago algebraico —
para `x` con `dotv x u=0`, `x` ES la combinación lineal de `vbasis` con
coeficientes `x0(lift k j)`, vía `sumrB`/`scaler_suml`/`mulr_suml`, álgebra de
bigop pura, sin comparación coordenada-a-coordenada vía `rowP`), `in_span_of_ord_sum`
(el puente reutilizable general de una identidad de suma indexada por `'I_m` a
`in_span`, vía el mismo idioma `nth_map`/`nth_ord_enum` de `GramSchmidtSubmxBridge.v`),
y `vbasis_spans` (el teorema principal: `dotv x u=0 -> in_span n (vbasis u k) x` —
`vbasis u k` genera el complemento ortogonal COMPLETO, no sólo un subespacio de él).
10 `Qed` en total, 0 `Admitted`. **Lo que parecía un bug de entorno reproducible
resultó NO serlo**: el intento anterior atribuía el error a un existencial sin
resolver que sobrevivía a `Qed`; la causa real era mucho más simple — la COTA de un
bigop (`size [seq G j|j<-enum 'I_m]`) necesita reescribirse hasta una forma literal
(`size_map` sola no basta, hace falta también `size_enum_ord`) antes de que
`eq_bigr`/`apply:` puedan unificar contra ella; sin eso, `eq_bigr` falla, y el
reporte de errores de Coq en modo batch, por razones no del todo entendidas, atribuye
el fallo al comando SIGUIENTE en vez de a la línea que realmente falla. Encontrado
escribiendo la misma forma de lema como un lema auxiliar mínimo y aislado
(`in_span_of_ord_sum`) en vez de dentro de una prueba más grande — todo cerró al
primer intento posterior una vez añadido el `size_enum_ord` que faltaba. Lección:
cuando la UBICACIÓN reportada de un error no tiene sentido (una lema autónoma que
"corrompe" otra no relacionada más adelante), sospechar primero de la ubicación, no
del toolchain. **Decimoséptima pieza, mismo día — LA HIPÓTESIS DE
`restrict_intertwine` CERRADA, para una instancia genuina**:
`coq/theories_native/RestrictSymmetricInstance.v` (`dotv_sum`, `in_span_orthogonal`,
`mem_in_span`/`in_span_nth`, `orthogonal_complement_invariant'`,
`eigenvector_complement_intertwine`, 0 `Admitted`, 6 `Qed`) ensambla TODO este hilo
Tier A-C en el teorema final: para `S` simétrica, `u` un autovector real, `k` con
`u_k\ne0`, y `B := \mathrm{mxof}\,n\,(\mathrm{gram\_schmidt}\,n\,(\mathrm{vbasis}\,n
\,u\,k))`, genuinamente $B\cdot S=\mathrm{restrict}\,B\,S\cdot B$ — ya NO una
hipótesis abstracta que `RestrictSymmetricSubmatrix.v` dejaba pendiente, sino un
hecho probado para una instancia concreta. Prueba: cada fila de `B` es ortogonal a
`u` (vía `same_span` de vuelta a `vbasis`); por `orthogonal_complement_invariant'`,
también lo es esa fila por `S`; por `vbasis_spans` (span COMPLETO) y `same_span` de
ida, ese producto vuelve a ser `in_span` de las propias filas de `B`; por `submxP`,
algún `y` da `(fila i de B)·S=y·B`; y por la ortonormalidad de `B`,
`y·B·Bᵀ·B=y·B` — cierra fila por fila, luego como matriz completa vía
`row_matrixP`. Seis nuevas clases de lecciones de depuración registradas en el
propio archivo (ambigüedad de tipo en literales `1`/`0`, `case: eqP` da una
igualdad a nivel NAT no directamente reescribible en una hipótesis de tipo
ordinal — arreglado con `val_inj`, `index`/`index_mem` chocando otra vez con la
sobrecarga de notación de `order.v` — evitado con `nthP` en vez de `index`, la
convención de argumentos explícitos de siempre, `let`-binders necesitando `fold`
explícito tras una sustitución, y `mulmxA` sin argumentos agarrando la asociación
equivocada entre varios productos anidados). Reconstrucción limpia desde cero de
los 17 archivos nativos confirmada. **Tier D abierto, 2026-08-24 (nueva sesión)**:
`VbasisIndependent.v` (0 `Admitted`, 4 `Qed`) cierra el hueco de longitud exacta
que `GramSchmidtNoDrop.v` había dejado abstracto (`gram_schmidt (vbasis u k)`
tiene EXACTAMENTE `n-1` filas, leyendo una coordenada de cada vector — sin
argumento de rango), y `RealSpectralOneStep.v` (0 `Admitted`, 13 `Qed`) cierra el
primer paso COMPLETO de la inducción para dimensión `n` arbitraria: para
cualquier `S:'M[R]_n.+1` simétrica, una matriz ortogonal explícita `Bfull` con
`Bfull·S·Bfullᵀ` igual, entrada por entrada, a `a₀` en la esquina, cero fuera de
ella, y `restrict B S` (Tier C) en el bloque `n×n` restante — sin `castmx` de
aritmética `1+n=n+1` (el teorema se enuncia para `'M[R]_n.+1`, no `n` genérico,
así `(n.+1).-1` reduce a `n` por cómputo). **Tier D CERRADO EN SU TOTALIDAD,
mismo día**: `RealSpectralInduction.v` (0 `Admitted`, 3 `Qed`) repite el paso
por inducción ESTRUCTURAL en `n` (restringir baja la dimensión en exactamente
uno, así la inducción estructural ordinaria de Coq basta, sin curso-de-valores)
y da el **teorema espectral real clásico sin condición alguna**: para
cualquier `S:'M[R]_n` simétrica, una matriz ortogonal `B` y un vector fila de
autovalores `Dg` explícitos con `B·S·Bᵀ=diag(Dg)`. **`S_J^{-1/2}` real y
simétrica, cerrada, mismo día**: `PositiveDefiniteInverseSqrt.v` (0
`Admitted`, 10 `Qed`) construye, sobre `real_spectral_theorem` más definida-
positividad, `Sinvhalf:=Bᵀ·diag(1/√Dg)·B` — simétrica y con
`Sinvhalf·Sinvhalf·S=1` genuino (inverso de dos lados, no sólo llamado así).
**El problema generalizado real, cerrado, mismo día**:
`GeneralizedEigenvalueMetric.v` (0 `Admitted`, 5 `Qed`) cierra exactamente
`w·A=a·(w·S)` ("autovalores de `A` en la métrica `S`", la frase del propio
paper) con `a` puramente imaginario — no sólo el problema ordinario auxiliar
`AntisymmetricPurelyImaginary.v` ya tenía, sino la afirmación real que (iv)
usa. 22 archivos nativos, orden de dependencia reconstruido desde cero
confirmado. **[Proposición 14][6eccdce2](iv) CERRADA EN SU TOTALIDAD, mismo día**:
`AntisymmetricDeterminantIdentity.v` (0 `Admitted`, 13 `Qed`) prueba un
teorema combinatorio nuevo — los autovalores (con multiplicidad) de
CUALQUIER matriz antisimétrica real se emparejan exactamente en conjugados
`±iμₖ` (a lo sumo un cero sin pareja), dando `det(1+A)=∏ₖ(1+μₖ²)` explícito
— algo que `AntisymmetricPurelyImaginary.v` (sólo la parte imaginaria pura
de cada autovalor por separado) no daba. Combinado con
`det_S_congruent` (ya cerrado) en
`GeneralizedEigenvalueMetric.v`'s nuevo `proposicion14iv_determinant_identity`,
esto da el enunciado COMPLETO de [Proposición 14][6eccdce2](iv):
`det(S+A)=det S·∏ₖ(1+μₖ²)`, sin hipótesis adicional. 23 archivos nativos,
reconstrucción completa desde cero confirmada. Ver fila de [Proposición 14][6eccdce2] en
`sources/coq-verification-table.md` y `coq/theories_native/README.md` para
el detalle técnico.
- **la Reina Roja de reglas no se siente, se mide (⊢, [Apéndice K.11][206afe49], [Observación 6][813c0cf1] y [Proposición 10][ab937ad4])** — análogo exacto, un piso más arriba, de la [Observación 2][35364ed1] y [Proposición 2][b207168f] (γ): a reglas quietas, `A` (y por tanto `B_A`) es **no identificable** si `G≠0` y `m≥2`, y con `G` de rango `m` tampoco el régimen Reina Roja ([Observación 6][813c0cf1]; con `G` de rango menor el régimen puede quedar identificado: ver [Apéndice K.11][206afe49]) — perturbación aditiva `K(θ-θ₀)` en `F` dejando la capa rápida intacta en `θ₀` pero haciendo `D_θx*(θ₀)` arbitrario ([Observación 6][813c0cf1]); sondeando eje por eje y dejando reequilibrar la capa rápida (control dual, como en [§3.2][19fa57a4]), un test de dos niveles vía TVM estima `Σ̂=G·D̂_θx*`, `Â=½(Σ̂-Σ̂ᵀ)` y de ahí `B̂_A` ([Proposición 10][ab937ad4]) — el destino del juego de reglas es un protocolo de medición, no introspección. Además: la [Observación 2][35364ed1] (identificabilidad) y la [Proposición 6][187a887c](iii) (miopía algorítmica) son fenómenos **distintos** que comparten el mismo objeto `D_θx*` — testigo: en LQ la identificación es perfecta (forma cerrada) y aun así el gradiente miope y el reducido difieren ([Proposición 9][fd9648e7](vi)).
- **las escalas se acoplan, versión LQ exacta (⊢, [Corolario 2][2b5855b6], [Apéndice K.9][b08088d1])** — `ω²(1-sgn(a₀c₀)ρ²)=2` exactamente, con `ρ=√|a₀c₀|` ([Proposición 3][08e54d89](i)): la frecuencia del ciclo de reglas y el radio espectral de la capa rápida están acoplados en forma cerrada, no sólo por la cota general de [Proposición 11][6ce8a7df](ii) (`|Im λ|` diverge en `ρ→1`, pero como `(1-ρ)⁻¹`, más lento que la tasa exacta `(1-ρ²)^{-1/2}` — la cota no es ajustada). El intento de escribirlo en `γ` (no `ρ`) falla: la normalización `a₀=1` del [Corolario 1][35871d6b] nunca alcanza el umbral del ciclo, dead end reportado y verificado.
- **diagonal cero, [Proposición 3][08e54d89](i) generalizada más allá de la persecución afín (⊢ álgebra pura)** — para cualquier `F:ℝ²→ℝ²` de clase `C¹` con Jacobiano `J` en un punto fijo, si `J_{vv}=J_{uu}=0` (sin auto-acoplamiento) entonces `λ²=J_{vu}J_{uv}`, la misma álgebra de [Proposición 3][08e54d89](i) — genuinamente general, sin restricción afín (la identificación con `γ` específicamente sigue necesitando coordenadas de persecución reconocibles, no cualquier `F`). La atención ([Definición 1][66f7e1ad]) viola esta condición **genéricamente**: `J_{pp}=∂b/∂p≠0` (auto-atención estructural). **Instancia real donde sí se anula** (`N=3`, claves `(1,-1,0)`, valores `(1,1,-2)`, en `p=0`, por simetría par de `b`): la **conducta** `b` tiene diagonal propia nula (Coq, `ZeroDiagonalAttentionInstance.v`); acoplando dos jugadores dentro del juego acoplado real ([§2.2][71c3ff50]; cada jugador lee sus regiones del estado del otro, [Definición 7][3586c6d5]), ambas diagonales de `b` se anulan a la vez en un punto fijo conjunto (`TwoPlayerZeroDiagonalInstance.v`). ⚠ **corrección real, no cosmética**: eso NO es todavía diagonal cero del **mapa de estado** `F` que usan las Proposiciones [3][08e54d89] y [4][3dcb503c] — bajo la recursión aditiva real (`λ'=0`), `∂F/∂p=1+η·0=1≠0`; sólo bajo dinámica de **reemplazo** (`λ'=1`; la identidad con las redes de Hopfield modernas de Ramsauer et al. está en el [Apéndice C][ab92906d]) da `∂F/∂p=∂b/∂p=0` genuinamente. El puente `γ↔|λ|` se extiende más allá de `a=1`, pero no (todavía) para la atención aditiva que el paper usa hoy. Ver `sources/gamma-lambda-zero-diagonal-criterion.md`.
- **auto-mejora recursiva (RSI), correspondencia con el juego lento (⊢; fuera del paper desde la poda de esencia del 2026-11-19, que lo dejó sólo en `sources/`: un paralelo sin resultado ni raíz)** — el juego lento de [Apéndice K][c892438e] (un jugador que reescribe sus propias reglas descendiendo `ℱ = −ln Z`, acoplado a un entorno que hace lo mismo) **es** la situación que la literatura de *recursive self-improvement* discute cualitativamente (Schmidhuber 2003, Omohundro 2008, Bostrom 2014, Chalmers 2010): el [Teorema 1][d3eedbcc] da un criterio local, condicional a la estabilidad rápida, de cuándo esa auto-mejora converge cerca de un estacionario, la [Definición 9][78a3e7a6] (Reina Roja de reglas) y `γ>1` ([Definición 4][ecba2324]) son los dos modos de fallo (value drift oscilatorio / entorno que supera la mejora) que esa literatura describe sin condición de borde exacta, y la [Proposición 9][fd9648e7] los resuelve en forma cerrada para el caso LQ. Formalizado en Coq (`coq/theories/RecursiveSelfImprovement.v`, `RSIRegimeVerificationCircuit.v`, 0 admits) y desarrollado en `sources/recursive-self-improvement.md`.
- **DPO y el régimen de escape (~; fuera del paper desde la poda de esencia del 2026-11-19)** — el ancla `β` de Direct Preference Optimization (Rafailov et al. 2023) juega estructuralmente el mismo rol que la temperatura `T` ([Definición 1][66f7e1ad]): controla cuán abrupta es la respuesta a una diferencia de puntaje. El *reward hacking* documentado cuando el entrenamiento se aleja demasiado de la política de referencia (sesgo de longitud, complacencia, sobre-optimización) es análogo cualitativo al régimen de escape (`|λ|→∞`, §5) y a la no-identificabilidad de `γ` ([Observación 2][35364ed1]): la optimización sólo ve el margen de preferencia observado, no el objetivo verdadero. Heurística, no una identidad algebraica derivada — ver `sources/dpo.md` para qué falta para promoverla a resultado.
- **respuesta = covarianza, fluctuación-disipación (⊢, paper [Apéndice C][ab92906d], [Apéndice O][e6c74be4])** — `∂b/∂N = (1/T)·Cov_w(V,C)`: la sensibilidad de la conducta a la necesidad es exactamente la covarianza, bajo la propia atención `w`, entre valores y claves — teorema de Kubo (1957) instanciado en la [Definición 1][66f7e1ad]. El Jacobiano del softmax que la genera es a la vez la información de Fisher de la familia exponencial (Amari, 2016). Formalizado en Coq (`coq/theories/FluctuationDissipation.v`, caso escalar, `n` regiones general, 0 admits). Mismo instinto que la [Observación 2][35364ed1] (perturbar para revelar sensibilidad), variable distinta (`N` acá, `γ` allá) — no se afirma identidad entre ambas.
 - **parte antisimétrica del Jacobiano de FD en el campo libre, no nula (⊢ Coq, familia completa + régimen no colapsado, no un punto)** — la parte rotacional `A = ½(Cov_w(V,C) − Cov_w(C,V))` del Jacobiano de fluctuación-disipación **es** genuinamente no nula en el campo libre, no sólo plausible: `coq/theories/AntisymmetricFD_Bivector.v` construye el campo libre de 2 regiones (`V`=identidad, `C=(1,1)‖(1,−1)`, `T=1`) donde los pesos colapsan estructuralmente a `1/2` (α₀=α₁=s) y prueba `beta_nonzero : forall s, beta s = 1/4 ≠ 0` para **todo** query `N=(s,0)`, `s∈ℝ` (familia de un parámetro, no un ejemplo puntual); con `beta_bivector_nonzero` (vía `iota_zero_iff`, 0 admits, jsCoq) el enlace [Lema 3][af2214e8] queda mecanizado: la parte antisimétrica es el bivector `B=¼·e₁e₂` no trivial. La **verificación numérica externa** de `n=2` con pesos no colapsados (la cifra corregida `α=[-3,3,4]`, `Cov01=-2.944`, `Cov10=+1.568`, `A12=W/4=-2.256`) que antes vivía sólo como verificación numérica externa (`sources/rango-generacion-bisimulacion-entre-reglas-y-gamma.md` §6) está ahora **mecanizada** (Parte 2b, sección `ConcreteNonCollapsedField`): logits autoconsistentes `nc_alpha_calc_0/1/2`, no-colapsación `nc_weight_distinct_01/02/12` (vía `exp_increasing`) e identidad `nc_concrete_field_pair_sum`, 0 admits; lo único numérico restante es la expansión decimal de `exp`. Cierra el candidato del pase 2026-08-09 ("plausible, sin verificar"). Además (Parte 2.5 de `BivectorLagrange.v`), el **lado coeficientes del [Lema 3][af2214e8] vale ahora en dimensión general `m`**: la biyección `Λ²(ℝᵐ) ≅ 𝔰𝔬(m)` (funciones coeficiente estrictas `B_ij`, `i<j`, ↔ matrices antisimétricas) mec. vía `lift`/`lift_restore`/`lift_restrict` más instancia cuña pura `wcoef_antisymM`/`wcoef_diag`/`wcoef_lift`, 0 admits, `check.sh` — el lado acción (identidad de conmutador `Bv−vB` en `Cl(m,0)`) **cerrado 2026-08-20, completo**: `coq/theories/CliffordActionGeneralM.v` axiomatiza `Cl(m,0)` por sus relaciones definitorias (existencia como hipótesis, mismo espíritu que Hecho 5/Borkar), mecaniza los 3 casos del conmutador de la propia demostración del paper contra un vector general `v` para un bivector base fijo (`comm_basis_vec`), y los ensambla por inducción sobre una cota explícita a un bivector `B` **general** de múltiples coeficientes contra un vector general, `m` cualquiera (`lema3_action_general`: ι(B)v coincide exactamente con la acción matricial de `lift B` sobre `v`) — sin necesitar reindexado de suma triangular, mismo estilo inductivo que `full_sq_antisym_aux` ([Proposición 14][6eccdce2](i)). Alcance honesto: negación existencial sobre una familia + una instancia no colapsada, **no** "para todo campo libre" — con `V=C` el `Cov` es simétrico y `A=0`; la afirmación general sería "genéricamente ≠0" (degeneraciones de medida cero), no mecanizada. Ver `sources/fluctuation-dissipation-linear-response.md` §"Qué falta", `sources/rango-generacion-bisimulacion-entre-reglas-y-gamma.md` §4 y la fila nueva de `sources/coq-verification-table.md`.
- **empoderamiento cuantificado, si se lee `w` como política de muestreo (propuesta, [Observación 13][1724e8f6], [Apéndice L.3][a6c36731]; [Apéndice D][27f4b266] — nota de *empowerment*, [§2.3][4acf3771]; corregido 2026-08-19, decía "Observación 10" por número obsoleto)** — bajo esa lectura adicional (no consecuencia de las Definiciones [1][66f7e1ad], [2][35dbd699], [3][d3826d50] y [4][ecba2324]: bajo el campo medio determinista de la [Definición 1][66f7e1ad] el canal es degenerado), la opcionalidad ejercida por paso es `I(acción;p_{t+1})=H(w)` (canal determinista con `V_i` distintos) y el techo es `ln#{V_i distintos}≤ln|𝒜|` — hace exacta la cota ya citada. Distingue "certeza sin muerte" (`H(w)→0`, techo `>0`) de `</s>` (`H(w)→0`, techo `=0`): ambos son `H(w)→0` pero no la misma certeza.
- **un principio, cuatro instancias: medición por perturbación (nuevo 2026-08-19, [Apéndice B][c619d486], [Proposición 5][4b07ec5c])** — la observación del usuario ("simplify by generalising", sesión 2026-08-09) formalizada: [Observación 2][35364ed1] y [Proposición 2][b207168f] ([§3.2][19fa57a4], esfuerzo escalar), [Observación 6][813c0cf1] y [Proposición 10][ab937ad4] ([Apéndice K.11][206afe49], sensibilidad de reglas) y la fluctuación-disipación ([Apéndice C][ab92906d]) son tres instancias del mismo hecho para un mapa `C¹` genérico `f:ℝᵖ→ℝᵍ` — no identificable en reposo, medible exacto por sondeo eje-por-eje, medible por par finito sólo si `p=q=1`, y `Φ=S+A` si `p=q` (cita [Proposición 7][8a3810b0], no se re-prueba). Cuarta instancia, nueva: [Proposición 5][4b07ec5c] (γ vectorial, `ū(v⃗₂)-ū(v⃗₁)=Γ̄(v⃗₂-v⃗₁)`, Jacobiano promediado insesgado, TFC vectorial) — acompaña, no reemplaza, a la [Proposición 2][b207168f] escalar; no formalizada en Coq. **No confundir con** [Apéndice F.5][3659414d] ("cuatro anclas" de identificabilidad/irreducibilidad/indecidibilidad) — comparte el nombre, no la forma matemática; [F.5][3659414d] mismo las mantiene distintas. Fila nueva en `sources/coq-verification-table.md`; drift entre este índice y la tabla ahora chequeado mecánicamente por `tests/test_coq_table_drift.py`.

## 6. Libertad (la juntura — núcleo del paper)

- **definición** — `𝓛 = 1 − γ = dr/dv` — progreso neto por unidad de esfuerzo; **libre** ⟺ `γ < 1`; grado = `1 − γ` **con su signo**, no su magnitud ([Definición 4][ecba2324]).
- **versión operador** — `1 − γ` es la libertad-de-meta (escalar); la libertad-continuación (seguir siendo uno mismo) es el módulo de `λ` `= 1` en el límite ideal (`L_E p = λ p`, §5), y en general cuánto la destilación defiende la propia dirección.
- **no-introspección** — a `v` constante se mide `u(v)` pero no `γ`: Zenón y Reina Roja son indistinguibles.
- **test** — `γ̂ = 1 + Δṡ/Δv` (excitación persistente: hay que *variar* `v`); con ruido, SPRT de Wald sobre `H₀: γ ≥ 1`.
- **barrera dinámica** — `γ > 1` no está en el espacio vital, está en el **acoplamiento**.
- **vida** — libre = poder **seguir jugando** (con `−1 < γ < 1`; con `γ < −1` la ayuda escapa, [Corolario 1][35871d6b]); cautivo = el campo empuja tu `</s>` (`γ > 1`).

## 7. Cuatro desenlaces (opciones de libertad)

- **el individuo crece en el entorno** — `R₀ = g·λ_cult/μ_cult > 1` (con `λ_cult` la ganancia de transmisión del instrumento y `μ_cult` la disolución por la norma; [§4.6][492e28a6]): la identidad transmitida vence a la norma y la cultura prende —lectura: liderazgo / cambio social—.
- **el entorno no deja prender a la persona** — `R₀ < 1`: la norma disuelve lo transmitido, la cultura colapsa y el entorno no reacciona a nada (`γ = 0`, `𝓛 = 1` degenerada) —lectura: socialización—. La razón `λ_cult/μ_cult` sola, sin `g`, no decide la fase.
- **equilibrio dinámico** — contracción balanceada; ambos coexisten en un punto fijo.
- **autovectores** — modos estacionarios: coexistencia estructurada (cada uno conserva sus direcciones propias).

## 8. Ejemplo concreto: autómatas celulares (Juego de la Vida, Wolfram)

- **el mapeo** — el **tablero** = entorno `E`; un **subset de celdas** (un patrón) = persona `P`; la **regla** de actualización es la **subjetividad `S`** de cada jugador (bullet siguiente), **no** el acoplamiento: `γ` es lo que la regla **induce** cuando hay dos jugadores con esfuerzo propio; con **una** regla compartida la sensibilidad de `E` a `P` existe (en Conway `E` reacciona a `P` por la única regla), pero no es todavía una curva de reacción.
- **`S` = regla, `C` = forma** — para cada jugador, su **regla** (p. ej. la 110) es la subjetividad `S = V·N` (la tabla de la regla = `V` **indexada por** las condiciones-vecindario; lo que el jugador *es* y lo que *quiere*) y su **forma/patrón** (glider, bloque, cañón GGG, tablero limpio) es `C`. Un **AC es `(V·N)/C` a temperatura cero**: el softmax colapsa a `argmax` (búsqueda dura), `H(w) → 0`; **Conway–Wolfram es el rincón determinista de la misma computación** (§0, [Apéndice C][ab92906d]) — puente **exacto** (mecanismo), a diferencia de la alineación 4-clases ↔ `Λ`, que sigue siendo **heurística**. Dos jugadores = **dos reglas** (`regla_P`, `regla_E`, quizá distintas): Conway estándar = regla compartida; el juego de las dos libertades = reglas distintas (= **doble atención**). Ver `sources/regla-forma-el-puente-ca.md`.
- **estatus formal del puente: bisimulación (⊢ en Coq desde el 2026-10-25: uniforme en configuraciones y celdas, con las 256 reglas elementales y el Juego de la Vida sobre ℤ² como instancias cerradas)** — `F_CA = lim_{T→0+} G_att(T)∘enc` (forma final del paper, [Apéndice F.1][33acb515]; la salida de `G_att` ya es una configuración escalar, sin `φ` a la izquierda) es una **semi-conjugación en el límite** (no la igualdad puntual sin redondeo a un `T₀>0` fijo, salvo para la regla constante; con redondeo al alfabeto, exacta para todo `T<T*`, [Proposición 16][4cc3f233](iii)) — bisimulación funcional; coálgebras: Rutten 2000; origen: Park 1981, Milner 1989: exacta sólo en el límite `T→0`; a `T>0` el objeto es una **métrica de bisimulación** (Larsen–Skou 1991; Ferns–Panangaden–Precup 2004) = distancia principista al AC congelado — **cerrada** para el kernel de un paso y para trayectorias completas de tablero acotado (paper.md, [Apéndice L.3][a6c36731], Proposiciones [17][932ae7c9] y [18][6a944442], 2026-08-06/07; en Coq las tres son ⊢ desde el 2026-10-25, la 18 sobre la ley exacta de la cadena muestreada, sin medida sobre trayectorias); abierta sólo para tablero no acotado. ⚠ traza ≠ bisimulación en sistemas no deterministas (coinciden en el caso determinista — el nuestro a `T→0`). Ver `bisimulacion.md`.
- **LifeGPT como instrumento: qué equivalencia realiza un transformer entrenado en la Vida (medido sobre pesos públicos, 2026-09-11; `analysis/lifegpt_probe.py`, `tests/test_lifegpt_probe.py`, `sources/lifegpt-como-instrumento-2026-09-11.md`)** — Berkovich & Buehler 2025 (12 capas, 8 cabezas, d=256, RPE, bytes; 100 % de exactitud verificada). **No** la construcción de la [Proposición 1][b4d563a4] (una cabeza, claves de configuración) ni cabezas contadoras (mi veredicto a priori, fallado): **nueve cabezas de recolección posicionales casi duras**, una región de Moore cada una (masa 0.8–0.99 en un solo desplazamiento; peso igual sobre vecino vivo o muerto: leen posición, no estado; desplazamientos causalmente pasados del lado del *prompt*, futuros y centro del lado de la salida), y la regla totalística en el MLP — [Definición 1][66f7e1ad] realizada nueve veces con `R=1` y `T≈0`; anular esas 17 cabezas baja la exactitud a 0.54, anular 17 al azar la deja en 0.92–0.99. **Temperatura** (logits de todas las cabezas ÷ T): 0.998/1.000/0.999/0.936/0.730/0.67 en T=0.5/1/1.25/1.5/2/3 — enfriar es gratis, calentar rompe: la lectura `T→0` de la [Proposición 1][b4d563a4] sobre un sistema ajeno. **Teorema detrás de la curva** (⊢ `SoftmaxGatherMargin.v`): `w_{i⋆} ≥ 1/(1+m·e^{−Δ/T})`, enfriar nunca reduce `w_{i⋆}`, `w_{i⋆} ≥ ½` hasta la temperatura de fusión `T_m = Δ/ln m`; medidas por cabeza en celdas interiores, `T_m ∈ [1.25, 2.3]` — exactamente la ventana del colapso, las cabezas débiles funden primero. Las cabezas leen el desplazamiento **plano**: en las celdas del borde toroidal ponen ≈0 sobre el vecino envuelto (la frontera se resuelve en otro lado; el propio paper de LifeGPT reporta dificultades con el toro). **MLP** (medido): anular los 12 → 0.675, cada uno solo ≥0.976 — la regla es colectiva y redundante en los MLP. **Tercer régimen** (⊢ `NearHardHeadCovarianceBound.v`, medido): `|Cov_w(v,k)| ≤ (1−w_{i⋆})(2−w_{i⋆})D_vD_k`, cero en `w_{i⋆}=1`; en las 96 cabezas la cota se cumple (cociente ≤0.35) y la parte simétrica es indefinida — ni saciado ni reforzado (Observaciones [10][2f006d85] y [11][4b1f7844]): el campo posicional, primer dato real sobre la cláusula del campo libre de la estabilidad rápida. ∅: cota vectorial; el signo del MLP; dos jugadores; el juego lento (pesos congelados).
- **el bivector se anula en `T→0` (⊢, [Apéndice L][cffa5935], [Proposición 15][c875b005])** — generalizando la valencia a un multivector de Clifford `α_mv = ⟨N,C⟩ + N∧C` ([Definición 10][1b6d96db]), el grado 2 (`N∧C`, el "conflicto") se anula idénticamente en el vecindario acertado del puente AC↔atención (`a∧a=0`): el AC clásico vive enteramente en grado 0; el grado 2 sólo puede activarse en el régimen blando (`T>0`), donde la métrica de bisimulación (bullet anterior) ya cuantifica esa contribución. Cierra —parcialmente— el ítem "producto bivectorial · autómatas S/C" de `ideas_main.md`.
- **escalera de memoria** — la bisimulación vale **nivel por nivel**: sin memoria externa (contexto acotado) el transformer es un **autómata finito** = AC en tablero **acotado** (finitos estados ⇒ **eventualmente periódico**: el "acotado ⇒ sin escape" del bloque A de la tabla periódica, con nombre); con memoria no acotada (contexto = cinta) es **Turing-completo** (Pérez+ 2019/JMLR 2021) = AC no acotado (regla 110: Cook 2004). ⚠ la Turing-completitud exige **precisión arbitraria** (idealización); un transformer fijo de precisión finita es mucho más débil (⊆ TC⁰, Merrill–Sabharwal 2023). El mismo argumento de pigeonhole, aplicado a **dos** sistemas deterministas acoplados en vez de uno, aparece en Wolfram (2026: dos programas que leen la historia de acciones del otro son eventualmente periódicos, período acotado por el producto de tamaños de estado) — precedente de nombre, no identificación formal; corregido 2026-08-19, decía "paper Apéndice H.14" — ese material fue promovido y luego retirado del paper en una poda posterior, ya no vive en `manuscript/paper.md`, sólo en `sources/wolfram-games-between-programs.md`. Ver `bisimulacion.md` §2.
- **existencia de regla ≠ alcanzabilidad** — para finitos pares (condición → valor deseado) siempre existe una regla que los ajusta (interpolación de Lagrange; Berrut–Trefethen 2004; las aditivas 90/150 son polinomios lineales sobre GF(2)), pero infinitas reglas pasan por la misma muestra (subdeterminación: Kripke 1982) y **ajustar la muestra es más débil que alcanzar un estado-meta como atractor** (la alcanzabilidad es una afirmación aparte, abierta). Ver `godel-lagrange-wittgenstein.md` §1.
- **Conway, Juego de la Vida** — reglas locales de nacimiento / supervivencia / muerte por vecindario; todo emerge de ellas:
  - **glider / nave** = **locomoción**: un patrón que se traslada por el tablero (`p_{t+1} = p_t + η·b_t`).
  - **still life** (bloque, colmena) = `b → 0`: punto fijo / equilibrio dinámico.
  - **oscilador** (blinker, pulsar) = **órbita periódica**: punto fijo de `Φᵏ` (la imagen "autovector, `λᵏ=1`" es del nivel lineal; el AC es no lineal).
  - **cañón de gliders / puffer** = **seguir jugando** (juego infinito): genera estructura sin fin, difiere `</s>`.
  - **semilla** = `<s>` (nacimiento) · **patrón que se extingue** = `</s>` (muerte) · **eater / muro** = **barrera**.
- **Wolfram, A New Kind of Science** — las **cuatro clases** de comportamiento **se alinean con** nuestros regímenes (analogía heurística, no equivalencia; el AC es **no lineal** ⇒ el objeto es el **exponente de Lyapunov `Λ`**, *no* el radio espectral `ρ`, que se reserva para el operador lineal de §5):
  - **Clase 1** (homogéneo, se apaga) = colapso a un `</s>` trivial (`Λ < 0`).
  - **Clase 2** (fijo / periódico) = `b → 0` (punto fijo) u osciladores (`|λ| = 1`); orden, `Λ ≤ 0`.
  - **Clase 3** (caótico, regla 30) = **caos acotado** (`Λ > 0`); ⚠ sin fuga: el alfabeto acotado impide el **escape** (crecer en magnitud), que es otro destino y sólo existe con estado no acotado. `Λ>0` **no** separa caos de escape; los separa la acotación.
  - **Clase 4** (estructuras complejas que interactúan, regla 110 Turing-completa) = **cerca del filo del caos** (`Λ ≈ 0`): régimen del **juego infinito**. ⚠ `|λ|` no tiene referente en un autómata no aditivo, y `Λ≈0` tampoco fija la Clase 4 (el *blinker*); el vínculo Clase 4 ↔ borde del caos ↔ cómputo es **hipótesis** (Langton 1990), objetada por Mitchell–Hraber–Crutchfield 1993; la universalidad de la regla 110 (Cook 2004) es un hecho computacional aparte.
- **irreducibilidad computacional** — no hay atajo: para saber el régimen hay que **correr** la dinámica = nuestra **no-introspección** (perturbar y mirar) y el **costo de saber**. **Ancla computacional**: en el nivel universal, la parada es indecidible (Turing 1936) y la pertenencia a las clases de Wolfram también (Culik–Yu 1988) — el eslogan exacto es **"predecir exige correr"** (nunca "verificar exige correr"). ⚠ dos anclas distintas: esta es **indecidibilidad**; la de la [Observación 2][35364ed1] y [Proposición 2][b207168f] es **identificabilidad** (a `v` constante no se lee la pendiente) — misma moraleja, teoremas independientes. Pregunta abierta (trabajo futuro): dónde cae el marco entero como sistema formal (Gödel 1931; `godel-lagrange-wittgenstein.md` §3).
- **tabla periódica de casos** — el mapa **teoría-independiente** del proyecto: estructura de la regla (discreta/continua × estática/adaptativa × homogénea/heterogénea) × **destino cualitativo** (vacío / atractor-fijo / ciclo / complejidad-marginal / caos-acotado / escape), con el **estatus epistémico** de cada celda (✓ demostrado · ~ conjetura · ≈ heurística · ∅ vacío · — imposible). `Λ` y `|λ|` **ordenan** el eje de destinos pero **no lo particionan**. Ver `tabla-periodica-de-casos.md`, `tabla-periodica-extensiva.md` y paper [Apéndice E][e8c0507c].
- **fuentes** — Conway/Gardner 1970; Wolfram 1984 (cuatro clases, Lyapunov), 2002; Cook 2004 (regla 110 universal); Langton 1990 y Mitchell–Hraber–Crutchfield 1993 (borde del caos); bisimulación y escalera de memoria: `bisimulacion.md` y `bibliografia.md` §14–§15. Ver `sources/bibliografia.md`.

## 9. Trasfondo estático (previo al destino móvil) `[P]`

- **consumo en U** — `g(v) ≈ c/v + a + k·v²` (`k` = coef. aerodinámico, no la conducta `b`). · **sweet spot** — `v* = (c/2k)^{1/3}` (máxima economía; nunca `v < v*`).
- **incógnita** — con `D` (o `u`) desconocida no hay óptimo calculable: minimax / chance-constrained / adaptativo.

## 10. Herramientas: complejidad y redes (propiedades de `p` y `E`)

- **individuo ↔ estructura: `p` (vector) y `E` (matriz/red)** — la dualidad fundacional de la teoría social, hecha formal. `p` (vector) es el objeto de la **psicología computacional** (habilidad, factor `Q`, posición en el embedding); `E` (matriz/red) es el de la **sociología computacional** y la **ciencia de redes** —ahí aterriza todo el corpus de redes, porque una red **es** una matriz—. `(V·N)/C` las une en **un solo formalismo**: un individuo-vector que atiende a una estructura-matriz, con libertad **medible** (`1−γ`, `|λ|`). La **agencia ↔ estructura**, hecha medible. (Estatus honesto de los resultados en §0 y el paper: modestos; el peso está en el encuadre.) Ver `sources/ciencias-sociales-computacionales.md`.
- **psicología = propiedades del vector `p`** — habilidad intrínseca (factor `Q`, Sinatra 2016), posición en el embedding, etc.
- **socio-cultura = propiedades de la matriz/red `E`** — mundo pequeño (Watts–Strogatz), libre de escala y *preferential attachment* (Barabási–Albert), comunidades.
- **mérito vs posición** — recompensa por la habilidad (vector `p`) vs por el lugar en la red (**topocracia**, Borondo–Hidalgo 2014, "*to each according to its degree*"): la misma tensión `p` ↔ `E`.
- **puntos focales como atractores (Schelling 1960; mencionado como candidato en el [Apéndice E.1][e6b97a10] del paper, no desarrollado)** — un *Schelling point* es un equilibrio de coordinación al que dos jugadores convergen por saliencia, sin comunicación explícita: candidato de lectura para el destino **atractor-fijo** ([Definición 6][12ecc9d2], [Apéndice E.1][e6b97a10]) cuando la regla es heterogénea pero converge, y para el **Nash miope estricto** ([Definición 8][69fbb3fb], [Proposición 6][187a887c](ii)) alcanzado sin coordinación explícita entre `regla_P` y `regla_E`. ⚠ no confundir con el Schelling de la **segregación residencial** (1971) — ése es percolación/umbral (cerca de Granovetter 1978), no punto focal. Ver `sources/bibliografia.md` §11.
- **complejidad combinatoria** — la complejidad no está en la **cantidad** de elementos sino en **cómo se combinan**. Aplica a `N`, `V`, `S=V·N` (ya es combinación) y `C`; su producto es el espacio de **conductas posibles** `b = Σ wᵢ Vᵢ`. Instancia externa sobre `C`: la **complejidad económica** (Hidalgo–Hausmann 2009) —la riqueza = cómo se combinan las capacidades (building blocks) en productos—. Mismo principio: **Wolfram/Conway** —reglas simples que se combinan → comportamientos complejos (§8)—. El término del proyecto es **combinatoria** (no "económica", que es solo la instancia sobre `C`). Ruta de percepción usa la combinatoria de `S` (modos de valorar/necesitar; en un LLM, los **parámetros**); ruta de acción, la de `C` (capacidades; los **tokens**). Más combinatoria = más modos de recombinar = más libertad en esa ruta (§0). Ver `complejidad-combinatoria.md`.
- **red de `S` (resuelto 2026-07-30, ver `red-de-s-dinamica-subjetividad.md`)** — la ciencia de redes citada (`bibliografia.md §11`) explica la estructura de **`p`** (mérito, factor `Q`; Sinatra+ 2016) y de **`E`** (topocracia, small-world Watts–Strogatz 1998, scale-free Barabási–Albert 1999); la complejidad económica (Hidalgo–Hausmann 2009) es la red de **`C`** (capacidades). La red de `S` mismo: nodos `{V_a=W_ve_a}` (fijos a ambas escalas de tiempo, [Observación 5][d0a88d1b]), aristas la métrica `c(a,b)=‖V_a−V_b‖` ya probada del Addendum a [H.6][0421e09e] — un **esqueleto fijo** sobre el que fluye la **medida de atención** `w_t` ([Observación 4][72ffb0d2], `b=𝔼_{w_t}[V]` como baricentro móvil; a `T→0`, un vértice que salta entre nodos, [Apéndice F.1][33acb515]). Aplicado a `paper.md` como [Observación 4][72ffb0d2] ([Apéndice C][ab92906d]; corregido 2026-08-19, decía "Observación 10" por número obsoleto — 10 es hoy un resultado distinto; la versión estática del término de selección de Price es la [Observación 3][3afef2fc]), el Corolario de [Apéndice F.1][33acb515], y [Apéndice H.8][151f02f4]. Ancla más cercana: Hidalgo 2015 (*Why Information Grows*), la información como el sujeto.
- **información / entropía (Shannon)** — la capa `𝓕` es teoría de la información: los pesos `w` son una distribución; su **entropía** `H(w)=−Σ wᵢ ln wᵢ` (Shannon 1948) mide conducta **enfocada** (H baja) vs **difusa** (H alta), regulada por `√d`. Energía libre `𝓕 = ⟨E⟩ − H = −ln Z` (con energías escaladas `Eᵢ=−αᵢ/√d`, `T=1`; la versión dimensional es `−√d·ln Z = ⟨E⟩ − √d·H`) (Jaynes 1957; maxent). **El *softmax* es el único minimizador de `𝓕[q]` sobre distribuciones, con brecha `𝓕[q]−𝓕[w]=T·KL(q‖w)≥0`** (Gibbs/Donsker–Varadhan; Coq-verificado, `GibbsVariationalKL.v`); eso convierte la conducta en un **filtro KL-óptimo**, formalizado en [Apéndice C][ab92906d]. Minimizar el error = minimizar la **sorpresa** `−ln p(y)` (autoinformación); aprender (ruta percepción) = minimizar `D_KL` (compresión, MDL). ⚠ **entropía ≠ complejidad**: entropía máxima = ruido (Clase 3), nula = orden congelado (Clase 1); la complejidad combinatoria / borde del caos (Clase 4) está en entropía **intermedia** (información mutua máxima; heurística: `H(w)` sola no separa vida de muerte, [Apéndice D][27f4b266]). Vínculo con `Λ`: la tasa de entropía (Kolmogorov–Sinai) **≤** Σ de los `Λ` positivos (desigualdad de **Ruelle 1978**; **=** para medidas suaves/SRB, fórmula de **Pesin 1977**) — la entropía de §8 y el `Λ` son, salvo esa desigualdad, el mismo eje.
- **percolación: el elemento crítico** — al combinar, un **solo** elemento nuevo (un meme, un token, una capacidad) puede cruzar un **umbral** y reorganizar todo de golpe (**percolación**, Broadbent–Hammersley 1957; **modelos de umbral**, Granovetter 1978): **insight** del lado de `S`, **tipping point** del lado de `C`. Es la misma criticidad del **borde del caos** (§8) y del umbral a tres escalas (`γ=1`/`|λ|=1`/`Λ=0`): la complejidad combinatoria tiene un punto crítico donde emerge un régimen nuevo.
- **dependencia de caminos, sin desarrollar (paper [Apéndice N, ítem 7][bfb70924])** — a diferencia de la percolación estándar (sólo importa cuántos enlaces), la **percolación explosiva** (Achlioptas, D'Souza y Spencer, 2009) sí depende del **orden** de adición: candidato real para formalizar "dependencia de caminos" sobre la frontera crítica (`γ=1`/`|λ|=1`/`Λ=0`), no propuesto con precisión todavía. Ver `sources/complejidad-combinatoria.md` §4.
- **opcionalidad = techo del *empowerment* (paper [Apéndice D][27f4b266], nota; desarrollo completo en [Apéndice L.3][a6c36731], [Observación 13][1724e8f6]; parcialmente desarrollado; corregido 2026-08-19, decía "Observación 10" por número obsoleto)** — "seguir jugando" (Carse 1986) se afina como maximizar `𝔈 := max_{p(acción)} I(acción;estado futuro)` (empoderamiento, Klyubin–Polani–Nehaniv 2005); su techo es `ln|alfabeto alcanzable|` — la complejidad combinatoria de arriba, ahora con nombre y cota exacta. Propuesta de lectura, no identidad con `1-γ` ni `|λ|`. Ver `sources/complejidad-combinatoria.md` §4b.
- **observabilidad de `p`,`E`,`S`,`C` (paper [Apéndice N, ítem 8][0bad4188]; no desarrollado)** — cómo se leerían estos objetos en un modelo real: interpretabilidad mecanicista (Elhage et al. 2021), rasgos monosemánticos vía diccionarios dispersos (Bricken et al. 2023), trazado causal/edición factual (Meng et al. 2022), y muy recientemente el **lente de Jacobiano** / "espacio-J" (Gurnee et al. 2026) — localiza, por token de vocabulario, el patrón de activación que más eleva su probabilidad, y muestra que ese patrón es tanto el que el modelo usa para razonar en silencio como el que puede verbalizar. Ninguno evaluado contra este marco; puente instrumental declarado, no validación. ⚠ **homónimo fuerte**: el "espacio-J"/Jacobiano de Gurnee et al. (sobre activaciones/vocabulario) no es el `J=S_J+A` de este paper (sobre reglas, [Apéndice K][c892438e]/[Apéndice L][cffa5935]) — comparten letra y la noción genérica de derivada linealizada, nada más.
- **`C` acelera** — *jolting* (Orban 2025): las capacidades (`C`) crecen de forma **super-exponencial** (tercera derivada positiva).
- Referencias: `sources/bibliografia.md` §10–§11.

## 11. Procedencia de la forma `[L]`

- valencia = `QKᵀ`, pesos = softmax, conducta = agregación por `V`, locomoción = residual (atención, Vaswani 2017).
- juego `λ', μ'` = dos redes adversariales que se autodestilan (cada una contra su copia lenta).

## 12. Exploración: conexiones e ideas, no incorporadas al paper

Las entradas fechadas de aquí en adelante citan los resultados con la numeración que el paper tenía en su fecha; la numeración vigente es la de `manuscript/paper.md`.

Lectura completa de `sources/` + paper, distribuida el mismo día a los
archivos de `sources/` que mejor encajan cada idea. Nada de esto está demostrado ni incorporado al cuerpo
del paper, salvo lo que el paper Apéndice H y Apéndice N ítem 9 recogen con estatus declarado
("propuesta, no desarrollada" — mismo régimen que el Apéndice M).

- **`J=S_J+A` = potencial/hamiltoniano de Balduzzi 2018, literalmente, no por analogía** —
  su Symplectic Gradient Adjustment es candidato de cura ya publicado para la Reina Roja de
  reglas; y `S_J=0` (rotación pura) ⇔ suma-cero ⇔ "nadie gana" de NFL, `S_J≠0` ⇔ almuerzo
  gratis coevolutivo. Ver `sources/juego-lento-literatura-externa.md §1–2`; recogido en
  paper Apéndice H.1/H.2 y Apéndice N ítem 9.
- **Rotación por acoplamiento antisimétrico, mismo patrón en dos escalas**: `γ<0` da
  autovalores imaginarios en la capa rápida (Corolario 1) igual que `A≠0` los da en la capa
  lenta (Reina Roja de reglas) — nunca nombrado como un solo patrón. Ver
  `sources/juego-lento-literatura-externa.md §3`.
- **`S_J` es, además, la reactividad ecológica de Neubert–Caswell 1997** (`λ_max(S_J)`):
  cuantifica el crecimiento transitorio no-normal. Ver `sources/caso-autovector-y-general.md §2`.
- **El bivector de conflicto (Ap. D; hoy Apéndice L, Definición 10) genera un rotor que *es* la actualización predictiva**
  (Ap. C): minimizar `‖N∧C‖` = aplicar `e^{-η N∧C}` hasta la identidad. Ver
  `sources/algebra-clifford.md §6`.
- **Variación propia persistente** es la misma exigencia detrás de tres hilos inconexos:
  no-identificabilidad sin excitación, `𝔈=0` (Ap. D), y `|λ|=1` trivial vs. rico — un
  *still life* sobrevive pero no puede conocerse a sí mismo; un *glider* sobrevive y varía.
  Ver `sources/aprendisaje-reglas-conway.md` y `sources/complejidad-combinatoria.md §4c`.
- **Dinámica adaptativa (Dieckmann–Law 1996, Geritz et al. 1998) es la Reina Roja biológica
  con matemática exacta** — la reducción de Borkar tiene su forma (una propuesta, no una identidad
  demostrada: el paper, H.2, dice qué falta), con dos regalos que el
  proyecto no tiene: la distinción convergencia/ESS, y el *branching* evolutivo como destino
  cualitativo sin columna en la tabla periódica. Ver
  `sources/juego-lento-literatura-externa.md §9` — la importación externa de mayor
  rendimiento; recogido en paper Apéndice H.2 y Apéndice N ítem 9.
- **El ciclo Reina Roja de reglas puntúa alto en continuación y bajo en meta** — mismo
  fenómeno, cuadrantes opuestos en los dos ejes propios del proyecto; hoy se presenta
  unívocamente como falla. Ver `sources/juego-lento-literatura-externa.md §5`.
- **Continuación rica (Clase 4, cómputo universal) exige `m≥3`** (corregido 2026-11-25: sólo para la ecuación lenta; la Proposición 13 no habla del juego iterado) — corolario conceptual de
  la Proposición 13 nunca enunciado; eco en Theocharis 1960 (Cournot, `m≥3` inestable). Ver
  `sources/juego-lento-literatura-externa.md §6, §9`.
- **Entropía intermedia óptima recurre tres veces sin nombrarse como patrón**, y el propio
  `T=√d` del softmax debería tener su borde del caos — contraparte empírica en el *attention
  entropy collapse* (Zhai et al. 2023). Ver `sources/shannon-entropia-informacion.md`.
- **Dos Reinas Rojas con firma espectral opuesta** (`γ>1` real vs. `A≠0` imaginaria) comparten
  nombre sin tabularse lado a lado. Ver `sources/juego-lento-literatura-externa.md §4`.
- **Subir la escalera de memoria es ejercer `1−γ` sobre `C`**: extender el harness/contexto
  es acción sobre las condiciones, y empuja al agente de autómata finito hacia
  Turing-completo — la libertad-de-meta, en su instancia computacional, es aumento de clase
  computacional. Ver `sources/bisimulacion.md §2b`.
- **El umbral de Prop. 7 es Hamiltoniano, parentesco con Lotka–Volterra**: explica por qué el
  umbral `β_fast−α_fast=2` (notación corregida 2026-08-19; decía `c₀−a₀`, nombres de
  variable obsoletos, mismo umbral) tiene medida nula (fragilidad de las órbitas cerradas
  ante cualquier término disipativo, `S_J≠0`). Ver `sources/juego-lento-literatura-externa.md §7`.
- **Corolario 2 predice una ley de escala testeable**: la **frecuencia** del ciclo lento
  diverge, `ω∝(1−ρ²)^{-1/2}→∞`, cerca del borde de la capa rápida — el período se
  *acorta*, `∝(1−ρ²)^{+1/2}→0` (corregido 2026-08-19: decía que el período diverge,
  invertido) — falsable en RL multiagente o GANs desbalanceados. Ver
  `sources/juego-lento-literatura-externa.md §7` (nota sobre Corolario 2).
- **Prop. 7 = Dirac-GAN (Mescheder 2018)** (corregido 2026-11-25: comparten el espectro en el umbral, no el Jacobiano); *consensus optimization* (Mescheder 2017) = añadir
  `S_J≻0`; el criterio giroscópico `‖B_A‖>√(−det S_J)` se vuelve una predicción de
  convergencia de GANs testeable. Ver `sources/juego-lento-literatura-externa.md §8`;
  recogido en paper Apéndice H.1 (corregido 2026-08-19, decía "H.5" — plegado ahí junto a
  la discusión de Balduzzi et al.).
- **`𝔈=0` vs `𝔈>0` a `H(w)→0` distingue "vivo pero enfocado" de "muerto"** contando el
  soporte de `V`, no la entropía de `w` — primer diagnóstico medible candidato para el ítem
  de observabilidad. Ver `sources/complejidad-combinatoria.md §4c`.
- **La capa rápida del régimen de atención lineal (paper Apéndice K.2) no es atómica**: la
  equivalencia entrenamiento-en-tiempo-de-prueba↔atención-lineal (Liu et al., 2026,
  arXiv:2602.21204) expone una escala temporal a nivel de token, gobernada por la misma
  *forma* de condición de contracción (radio espectral `<1`) que `ρ(A)<1` ya prueba para
  el mapa de equilibrio rápido, un nivel más abajo — mismo tipo de condición, dos
  operadores distintos, no el mismo umbral literal. Ver
  `sources/delta-rule-sequence-layers.md §7.2`; candidato staged para Apéndice K.2, no
  aplicado.
- **El desenrollado TTT del juego lento de reglas como "otra capa de atención" sólo vale
  condicionalmente, no en general**: exige que la parte antisimétrica de la Proposición 7
  se anule en un entorno del estacionario (`A≡0`, juego potencial — el lema de Poincaré da
  ahí un potencial genuino, `S_J` su Hessiano); en el régimen Reina Roja de reglas (`A≠0`)
  la parte rotacional no tiene potencial escalar que desenrollar. Complementa el criterio
  giroscópico ya citado arriba (Prop. 11): donde este desenrollado se rompe, la
  estabilización giroscópica es precisamente lo que puede rescatar la dinámica. Falta la
  prueba de que el potencial local sea además cuadrático (forma que la identidad TTT
  exige) — Poincaré da existencia, no esa forma. Ver `sources/delta-rule-sequence-layers.md
  §7.4`, `sources/delta-rule-review-log.md §13, §22`; candidato staged como material de
  apoyo para §6.2 (corregido 2026-08-19, decía "Apéndice H.12" — esa entrada se
  relocalizó ahí), no aplicado.
- **El preconditioner diagonal de OSDN (2026, arXiv:2605.13473) estima exactamente la
  covarianza de fluctuación-disipación que este Núcleo (§13 abajo, Apéndice C) ya deriva**:
  `∂w/∂α=(1/T)(diag(w)−wwᵀ)`, restringida a la diagonal —
  `diag(w)⊙(1−w)`, la varianza por clave, sin los términos cruzados `−w_iw_j`. Confirma que
  ese objeto sigue siendo endógeno bajo una arquitectura por completo distinta a la
  atención *softmax*. Ver `sources/delta-rule-sequence-layers.md §3`, verificado línea por
  línea contra `sources/fluctuation-dissipation-linear-response.md`.
- **La pérdida propia del delta rule es, sin analogía, el mismo costo de edición ponderado
  por embedding del Apéndice H.6 (Addendum)**: el paso de SGD del delta rule sobre
  `½‖S_{t-1}k_t−v_t‖²`, con `φ=W_v`, es algebraicamente idéntico a `c(x,y)=‖φ(x)−φ(y)‖`
  evaluado entre el "token verdadero" y la lectura actual de la memoria — misma fórmula,
  no sólo la misma familia. Verificado en Coq (`coq/theories/LevenshteinHammingBound.v`
  para la cota Hamming subyacente que H.6 cita; `DeltaRuleSequence.v` para la pérdida).
  Ver `sources/delta-rule-sequence-layers.md §7.2`.
- **El resultado negativo de disonancia (§9.3) ES un cómputo de codimensión de
  generación (§10/§11), y la dirección perdida es exactamente la de ruptura de
  simetría, no una dirección cualquiera** — el Jacobiano $8\to10$ de la restricción
  $S_J=0$ juega el papel de la $B$ de Kalman; rango 7 de 8 es $g=1$ en la notación ya
  existente de §10; y el hallazgo más fino (no anticipado en §10/§11: la codimensión-1
  perdida coincide con $\nabla(A_{PP}-A_{EE})$ a lo largo de toda la curva de soluciones,
  no sólo en un punto) es una extensión honesta, no una instancia literal, de ese marco
  — §10/§11 formalizan alcanzabilidad de subespacios, no anulación de un funcional
  escalar específico sobre el espacio tangente alcanzable. Chequeado y descartado por
  categoría: **no** es una instancia de la Proposición 12 ($m=2$, $\det J=\det
  S_J+\|B_A\|^2$) pese al parecido de vocabulario — Proposición 12 fija $m=2$
  exactamente; el sistema de disonancia es $m=4$ ($m_P=m_E=2$, dos bloques $2\times2$
  acoplados), donde no hay una identidad escalar análoga. Ver `sources/disonancia-
  reglas.md §9.7`, `sources/complejidad-combinatoria.md §14`.
  **Corrección (2026-07-28, misma sesión, más tarde):** el funcional
  $f=A_{PP}-A_{EE}$ que este bloque describe resultó ser la función **cero en todas
  partes** (demostrado, Clairaut/Schwarz — `sources/disonancia-reglas.md §8.2`), no sólo
  "hallado en cero a lo largo de una curva". El aparato de codimensión/Kalman de este
  bloque sigue siendo válido como marco, pero apuntaba al funcional equivocado; el
  funcional correcto para la ruptura de simetría es $\sigma_1(A_{PE})-\sigma_2(A_{PE})$
  (valores singulares del bloque cruzado), no re-apuntado todavía. Ver
  `sources/disonancia-reglas.md §8.5-§8.6` para el hallazgo correcto (rango$(A_{PE})\le1$
  bajo $S_J=0$).
  **Actualización (2026-07-29): demostrado, no sólo observado.**
  `sources/disonancia-rango-ape-demostrado.md` prueba la cadena completa
  ($J_{PP}=0\land Q_P\neq0\Rightarrow\det D_P=0\Rightarrow$rango$(J_{PE})\le1
  \Rightarrow A_{PE}=J_{PE}$ bajo $S_J=0$ completo), con el paso más difícil
  Coq-verificado (`coq/theories/CongruenceForcesSingular.v`). El hilo de disonancia
  (§6-§9.8) cierra: la familia de construcciones exploradas esta sesión —capa rápida
  $\mathbb R^4$, cualquier $\mathcal F_X$ cuadrática— **no puede** dar dos frecuencias
  bajo $S_J=0$, por estructura, no por falta de búsqueda. **Aplicado 2026-08-18** (esta
  entrada estaba desactualizada — decía "propuesto, no aplicado"):
  `sources/proposicion-12-refinamiento-bloques-propios.md` — el mismo argumento
  (Clairaut/Schwarz) NO se generaliza: el argumento vale para la construcción de
  disonancia, no para el marco entero. `DisonanciaBlockSymmetry.v` prueba el lema de
  congruencia ($D^\top Q D$ simétrica si $Q$ lo es), que es lo que la corrección de
  `disonancia-reglas.md §8.2` necesitaba — y nada más. Los bloques propios de $\Sigma$ sí
  aportan a $A$ en general: el campo lento es el gradiente **miope**, no
  $\nabla_\theta\bar{\mathcal F}$, y el Lema 2(ii) del paper lo dice ("ni los diagonales
  son simétricos"). La Proposición 11 del paper enuncia (i)/(ii)/(iii) y ninguna afirma
  simetría de bloques propios.
  **Pregunta abierta que deja** (categoría (a), acotada): ¿para qué clase de instancias
  $\Sigma_{XX}=\nabla^2_{\theta_X x}\mathcal F_X(I-D_xF)^{-1}D_{\theta_X}F$ **sí** tiene
  forma de congruencia $D^\top Q D$? Bajo esa forma $A_{XX}=0$ y la Reina Roja rotacional
  no puede ser auto-inducida; sin ella, puede. Hay **un** testigo informativo (la
  construcción de disonancia) — el caso LQ no discrimina, porque ahí todo bloque diagonal
  es escalar, y por eso el error sobrevivió. Ver
  `sources/congruencia-bloques-propios-pregunta-abierta-2026-09-02.md`.

## 13. Exploración: Price/atención, cultura de dos lados, medición formal de libertad

Tres hilos nuevos, ninguno incorporado a `manuscript/paper.md` todavía.
Veredicto por ítem abajo. Nodos correspondientes ya en `artifacts/mapa-conceptual.html`
(`PriceA`, `Abel`, `Price-γ`, `Γcult`).

- **Lema A (⊢, mecanizado)** — `b = Σwᵢ Vᵢ` (Definición 1) es, a un instante fijo,
  una instancia **literal** del término de selección de la ecuación de Price (1970):
  `b = V̄ + R·Cov(w,V)`. Usa `Σwᵢ=1`: el archivo lo mete en la definición `wbar := 1/R`
  (la media de `w` sólo si suman 1), y por eso la `Hypothesis Hw1` no aparece en la
  prueba (corregido 2026-11-25; decía que no dependía). Mecanizado en `coq/theories/PriceAttention.v`, **0 admits**. Ver
  `sources/price-atencion-cultura-doble.md` §A.
- **identidad de Abel/diacrónica (⊢, mecanizada, pero distinta de Price)** —
  `Δb = R·Cov(Δw,V(t)) + Σwᵢ(t+1)ΔVᵢ`: covaría `Δw`, no `w` — análogo estructural,
  no la misma ecuación. A diferencia del Lema A, **sí** depende de `Σw(t)=Σw(t+1)=1`
  (confirmado en Coq vía `sum_dw_zero`). Mismo archivo, §A.2.
- **Price ⟹ γ (~, hipótesis motivada, no resultado)** —
  `v_t:=η⟨b^P_t,g⟩` (proyección sobre la dirección de meta `g`) es la reducción más
  natural dada la Definición 3, y sobre ella el desglose de Price/Abel es un teorema
  directo (misma prueba de `abel_identity`, sin admits nuevos) — eso es sólido.
  **No** está probado que esa proyección sea forzada de forma única, ni que
  `γ(v)` emerja si y sólo si `g` es dirección propia del Jacobiano acoplado `J` de
  la Proposición 4 (`Jg=ζg`) — esa condición está motivada por el contraejemplo de
  Prop. 3(iii), no derivada como iff general (referí adversarial lo marcó
  sobreclamado, corregido). El caso LQ (Prop. 7) se descartó como banco de pruebas
  por **dos** vías independientes (población `θ_P,θ_E` y población región/valencia
  de la Definición 1), ambas negativas — cerrado, no reabrir, ver §B.1. Sin
literatura externa que conecte Price con curvas de reacción. Ver §B/§B.1 de `price-atencion-cultura-doble.md`.
- **cultura de dos lados: `S^E` (⊢, extensión trivial) y `Γ` (~, propuesta)** —
  `S^E := V^E·N^E` es la misma `S=V·N` superindexada por jugador, consecuencia
  directa de la simetría P/E ya afirmada (§2.2) — no es un cuarto sentido de `S`.
  `Γ := Cov_t(S^P,S^E) ∈ ℝ^{d×d}` (covarianza cruzada sobre una ventana temporal) es
  el candidato propuesto para "cultura" del lado de `P`, complementando —no
  reemplazando— `μ'` (la norma de `E`, §0/§2). El vínculo `Γ̂ ≈ μ'` es propuesta
  explícita, no identidad. Ver §C.
- **`Γ` vs. `κ=b^Pb^E` (acoplamiento de Clifford, Def. 11) — sin relación probada**:
  categorías distintas (`Γ` es un ensamble temporal, `κ` es un producto en un
  instante); ningún escalar/traza de `Γ` se ha igualado a `κ`, y `Γ` no es
  antisimétrica en general (no es lectura bivector directa). Flagged como candidato
  a falso amigo, mismo régimen que las Observaciones 14 y 15 del Apéndice M (corregido 2026-08-19, decía
  "Obs. 11/5" por números obsoletos).
- **medición formal de la libertad — hueco real señalado por revisor externo** — el
  paper reclama "definir/formalizar/cuantificar" la libertad sin citar 30 años de
  medición formal en teoría de la elección social (Pattanaik–Xu 1990, Carter 1999,
  Sen 1985/1992, Sugden 1993, van Hees 1998). Distinción real trabajada en
  `sources/demo-genero-dinamico-vs-estatico.md`: `L(v)=1-γ(v)` y `ρ(J)` (Prop. 3) son
  **locales/dinámicos** (derivada de curva de reacción / criterio espectral), esos
  cinco autores son **estáticos** (rankean/miden un conjunto de oportunidad a un
  instante) — probado por contraejemplo, no por axioma de imposibilidad.
   **Proposición A: ⊢** — Instancia 2 ya no se afirma sin
  exhibir: spline de Hermite por tramos explícita, verificada nudo a nudo (valor,
  derivada, monotonía, imagen exacta $[0,\tfrac12]$); un error aritmético de factor 2
  en la derivada de un tramo fue encontrado y corregido por un referí adversarial el
  mismo día, sin afectar el signo ni el resultado. Referencias verificadas (Price
  1970, Frank 1995, Grafen 2000, Frank 2025) en `sources/bibliografia.md` §22 —
  candidatas, no incorporadas.
- **Estado general**: nada de este bloque está en `manuscript/paper.md`. Antes de
  incorporar cualquier pieza, falta agregar a la tabla de símbolos de abajo la
  colisión `γ`/`γ_SIR` (ya hecho, ver fila `γ`) y decidir home (§3.x vs §6.2, y
  dónde vive `Γ` si se formaliza).

---

## 14. Revisión formal

Workbench de gaps en paper.md, demostrados con rigor, más mecanización Coq.
- **La contención es una asimetría, no una etiqueta (2026-09-04):** el mapa acoplado es
  formalmente **simétrico**, así que el hecho de que $P$ esté **dentro** de $E$ no aparecía
  en ningún teorema. Aparece en las ganancias **cruzadas**, y los dos lados ya estaban
  probados sin leerse juntos: un desplazamiento **coherente** del entorno llega a $P$ con
  ganancia $|W_v|$ **entera**, y la acción de $P$ es **una** de las $R$ regiones de $E$,
  descontada por $1/R$. **Lo del contenedor es sistémico para el contenido; lo del contenido
  es local para el contenedor.** Consecuencias mecanizadas: la fila small-gain del contenedor
  es estrictamente menor (testigo: entorno certificado, persona no, con parámetros idénticos);
  el techo del contenedor es **$R$ veces** el del contenido; y por lo tanto el mínimo de
  `joint_ceiling_is_min` es **siempre** el del jugador contenido — **`joint_ceiling_is_min`
  decía QUE liga el mínimo, esto dice CUÁL**. Más un punto explícito de la región small-gain
  con conductas $\tanh$ concretas. **∅**: separabilidad declarada, no derivada; el $1/R$ se
  importa; el enlace entre los dos teoremas de ganancia y las dos filas se hace a mano.
  Detalle en `sources/contencion-asimetria-2026-09-04.md`.
- **El techo del acuerdo (2026-09-04):** endogenizado el objetivo — cada jugador predice al
  **otro**. El punto fijo conjunto es el **acuerdo** y nada más, y hay un **continuo** de
  acuerdos: el aprendizaje mutuo fija el *qué*, no el *cuánto*. Como el criterio del canal de
  valor es monótono en el nivel, hay un **techo exacto** (SSI, no cota):
  $|c|<|\bar e|(1-|1-\lambda'|)/\eta$ = (escala del entorno) × (**margen dinámico**, la forma
  $1-\gamma$ del núcleo) / (tasa). Subsume los dos resultados de extremos previos. **Lo
  nuevo**: cada jugador tiene su techo y el de la pareja es el **mínimo** —lo pone el más
  frágil—, mejorar al que no liga es inerte, y hay testigo numérico. Ese mínimo **es** la bola
  unidad de la norma del máximo **ponderada** con pesos $d_i:=$ techo$_i$: los techos individuales
  son los pesos del small-gain. **Tercer orden**: bajo
  auto-destilación EMA el único acuerdo que sobrevive es $c=0$, el único incondicionalmente
  estable y el vacío — la auto-destilación compra estabilidad **borrando** todo acuerdo no
  trivial. Reprobado **sin hipótesis de enlace** sobre la conducta real de claves-cubo
  $b(p)=m\tanh(p/s)$, donde el cero es único: colapsan el nivel **y** el estado ($p=0$). Y
  se pierde la banda **entera**, no sólo los niveles altos. **El filo**: el margen
  $1-|1-\lambda'|$ es máximo en $\lambda'=1$ —el techo más ancho posible— y $\lambda'=1$ **es**
  la auto-destilación pura: el ajuste que ensancha la banda es el que la vacía, con un solo
  parámetro tirando en las dos direcciones. **∅**: escalar; $\bar e$ congelado; la forma
  $\tanh$ se importa de la cadena de claves-cubo, y fuera de esa familia el colapso no está
  probado. Detalle en `sources/techo-del-acuerdo-2026-09-04.md`.
- **El error de predicción mueve $W_v$, y hacia dónde (2026-09-04):** instanciado el
  objetivo que la Observación 5 dejaba declarado. Como $b=W_v\bar e$ es **lineal** en $W_v$
  y $\bar e$ no depende de él, el descenso es lineal-cuadrático exacto: el paso es afín y
  contrae hacia $W_v^\star=y/\bar e$, el único paso de valor que reproduce el objetivo. A
  diferencia de la energía libre, el gradiente **no** es cero. Pero la estabilidad no está
  garantizada: se alcanza **si y sólo si** $|1-\lambda'|+\eta|y|/|\bar e|<1$, o sea **sólo
  si el objetivo es chico frente a la escala del entorno**. Un jugador que persigue una meta
  grande respecto de su señal ambiental se desestabiliza; con $y=0$ siempre estabiliza.
  **Se compra estabilidad bajando la ambición, y el precio está en la desigualdad.**
  **∅**: $y$ y $\bar e$ congelados durante el descenso. Detalle en
  `sources/error-prediccion-mueve-wv-2026-09-04.md`.
- **la estabilidad rápida pieza 2, certificado de Lyapunov (2026-09-04):** con $V=\|x-x^\star\|^2$ y $F$
  contractiva de factor $q$ en norma de producto interno, $\dot V\le-2(1-q)V$ — estabilidad
  exponencial global con tasa explícita. Es la pieza de la estabilidad rápida nunca intentada. **∅**: lo
  mecanizado es la desigualdad de decrecimiento, no el teorema de Lyapunov, que se importa;
  y exige norma **euclídea**, así que aplica al régimen amortiguado de K.3 y **no** al
  small-gain en max-norm. Detalle en `sources/lyapunov-pieza-2-h1-2026-09-04.md`.
- **Las seis biyecciones (V,N,C)→(Q,K,V) (2026-09-04):** la asignación actual es **óptima**,
  anclada por tres restricciones independientes (aridad → $N$=Query; el lema $/Z(C)$ →
  $C$=Key; Proposición 1 + [Observación 5][d0a88d1b]/[Observación 17][e5ffe6cd] → $V$=Value). El intercambio $N\leftrightarrow C$ **no
  rompe ningún teorema** — lo excluye el compromiso lewiniano, no un resultado; la
  Proposición 1 **no** ancla $N$ contra $C$ porque la consulta es un miembro de la familia de
  claves. Corregido en la raíz un error real: Def 1 desacopla ahora $d_v$ de $d$. Detalle en
  `sources/biyecciones-vnc-qkv-2026-09-04.md`.
- **El juego lento no puede aprender a ser estable (2026-09-04):** el criterio del canal
  de valor depende de $|W_v|$; la **Observación 5** (probada en G.7) dice que $Z$ no
  contiene $W_v$, luego el flujo lento lo deja **intacto**. El único parámetro que decide
  el **certificado** *small-gain* del juego acoplado es exactamente el único que el aprendizaje no puede
  mover. La estabilidad queda fijada en la **inicialización**, y la rebanada $W_v$=const
  por la que se mueve el flujo está entera dentro o entera fuera de la región estable — o
  sea, el $\Theta_0$ que la estabilidad rápida postula **no se alcanza aprendiendo**. Lectura: un jugador
  aprende *qué* mirar, no *cuánto* lo mueve lo que ve. **∅**: exacto para el criterio de
  canal de valor; a $T$ finita el término de enrutamiento sí se mueve con el flujo. Detalle
  en `sources/flujo-lento-no-aprende-estabilidad-2026-09-04.md`.
- **El espectro de la auto-destilación — $\lambda'$ SÍ es hecho espectral (2026-09-04):**
  el bloque $(p,p')$ se diagonaliza exacto: la diferencia $p-p'$ contrae por
  $1-(\lambda'+\beta)$, la combinación $\beta p+\lambda'p'$ se **conserva**, y el espectro
  es $\{1,\,1-(\lambda'+\beta)\}$. **Conecta con el núcleo**: el segundo autovalor tiene
  literalmente la forma $1-\gamma$ del margen de libertad dinámica, con $\lambda'+\beta$
  como $\gamma$; en la dirección de consenso el margen es **cero**, o sea la fila
  $\gamma=1$ «filo, sin punto fijo único» del Corolario 1 — un jugador perfectamente
  alineado con su propio *teacher* no tiene margen. Tricotomía: $<2$ contrae, $=2$ período
  2, $>2$ separa — y ésa es la frontera $|\lambda|=1$ que el barrido de §2.2 declara cruzar
  al llegar a $\lambda'=2.0$. Entra al paper como **[Observación 18][e3b30f34]** (K.4); retira la
  nota de la tabla de símbolos que decía que $\lambda'$ no era hecho espectral. **∅**:
  bloque libre; ninguna identidad con el $\lambda$ de la Definición 5. Detalle en
  `sources/espectro-autodestilacion-2026-09-04.md`.
- **La recta de consenso de la auto-destilación (2026-09-04):** el bloque EMA $(p,p')$ es
  una matriz **estocástica**, luego tiene autovalor 1 con autovector $(1,1)$: la dirección
  de consenso $p=p'$ es **neutra**. Sin conducta, los equilibrios forman una **recta** y la
  pieza 1 de la estabilidad rápida —unicidad— falla de entrada; ninguna norma contrae sobre un continuo de
  puntos fijos, así que ningún ponderado existe (probado: si toda fila suma $\ge1$, no hay
  pesos válidos — Perron-Frobenius a mano). **Lo que rompe la degeneración es la conducta**:
  un punto de la diagonal es fijo $\iff b=0$, o sea la conducta **recorta** la recta a sus
  ceros, y la unicidad pasa a decidirse contando ceros de $b$ — que es justo lo que la
  cadena de la capa tanh ya había probado ser único sobre claves-cubo. Detalle en
  `sources/recta-de-consenso-ema-2026-09-04.md`.
- **La obstrucción EMA y el small-gain ponderado (2026-09-04):** descongelar los
  *teachers* EMA **no** es «lo mismo pero con matriz $4\times4$». La actualización EMA es
  combinación convexa, su fila de ganancias suma exactamente 1, y la fila del jugador pasa
  a $|1-\lambda'|+|\lambda'|=1$ más la conducta en cuanto $p'$ deja de ser constante
  **[Retractación parcial 2026-09-11: es una obstrucción de la norma del máximo, no del sistema — en norma euclídea la fila EMA contrae, $(1-\tau)^2+\tau^2<1$, y el sistema de cuatro componentes es Schur-estable en el equilibrio en 144/144 instancias medidas (`EmaObservationNeverDestabilizes.v` sólo cubre el canal escalar, K.13; las copias vivas sobre el mapa acoplado siguen abiertas); lo que no existe es una norma con un peso por bloque.]**
  —antes aportaba 0 por ser término fijo—. En norma del máximo lisa es **imposible**, no
  difícil. La ruta es **ponderar**: `weighted_small_gain` da el teorema en dimensión $n$
  ($\sum_jG_{ij}d_j\le q\,d_i$), del que el caso $n=2$ de ayer es instancia. Ponderar
  rescata la fila del teacher ($d_0<d_1$) y encarece la del jugador; la existencia de pesos
  válidos es $\rho(G)<1$. Detalle en
  `sources/small-gain-ponderado-obstruccion-ema-2026-09-04.md`.
- **Coherente vs localizado: el $1/R$ no siempre descuenta (2026-09-03):** a pesos
  uniformes la conducta es $b=(W_v/R)\sum_ie_i$, **lineal** en el entorno — así que $c_V$
  se deriva sin diferenciar la softmax. Y el reescalado $1/R$ de la [Observación 17][e5ffe6cd]
  depende de **cómo** cambia el entorno: si se mueve UNA región, $\Delta b=(W_v/R)d$ y el
  $1/R$ protege; si el entorno se desplaza **coherentemente**, $\Delta b=W_v d$ exacto —el
  promedio se cancela contra las $R$ regiones movidas y no hay descuento—. Como $|W_v|$ se
  alcanza, el criterio $|1-\lambda'|+\eta|W_v|<1$ tiene constante óptima. **Lectura: la
  granularidad del entorno amortigua lo puntual, no lo sistémico.** Detalle en
  `sources/canal-valor-coherente-vs-local-2026-09-03.md`.
- **Criterio del canal de valor (2026-09-03):** la región *small-gain* del mapa acoplado
  es no vacía **si y sólo si** $|1-\lambda'|+\eta\,c_V<1$, bajo la forma supuesta de la cota. La cota de enrutamiento
  decae como $1/T$ (corregido 2026-11-25: decía $1/T^2$), pero subir la temperatura **no** desacopla a los jugadores: por
  [Observación 17][e5ffe6cd] el canal de **valor** sobrevive a pesos uniformes, reescalado por $1/R$.
  Sólo el canal de enrutamiento se apaga. Consecuencia: para estabilizar el juego hay que
  debilitar $W_v$, achicar $\eta$ o repartir sobre más regiones — no volver difusa la
  atención. Es la [Observación 17][e5ffe6cd] pasando de estructural a dinámica. **∅**: $c_V$ es
  parámetro, no derivado — falta fluctuación-disipación en la dirección cruzada $D_Eb^P$.
  Detalle en `sources/criterio-canal-de-valor-2026-09-03.md`.
- **Small-gain sobre el mapa acoplado de dos jugadores (2026-09-03):** primer resultado
  mecanizado que toca el objeto del *cuarto aviso* de la estabilidad rápida —el mapa acoplado $F$— y no el
  subsistema de un jugador. Si cada jugador amortigua su propia desviación más la ganancia
  que recibe del otro, $|1-\lambda'|+\eta(\|D_pb^P\|+\|D_Eb^P\|)<1$ y su simétrica,
  entonces el par contrae en norma del máximo y tiene a lo sumo un punto fijo **conjunto**.
  Ejecuta el candidato que K.4 nombraba y dejaba sin intentar. La pieza que lo hace
  calculable y no sólo postulable es que $\tanh$ es 1-Lipschitz, que sale de
  $0<1-\tanh^2\le1$ — o sea, de la cadena de la capa tanh. **No es la estabilidad rápida**: teachers EMA
  congelados (2 de las 4 componentes de $x$), escalar, sin la estabilidad global de la EDO,
  y sin comprobar que la región small-gain sea no vacía para la instancia de atención.
  Detalle en `sources/small-gain-mapa-acoplado-2026-09-03.md`.
- **Cadena de contracción de la capa tanh (claves-cubo, 2026-09-03):** sobre la familia
  de claves-cubo con transporte diagonal, el softmax factoriza y **la capa de atención ES
  una capa tanh** — no se le aproxima, coincide. De ahí, en cuatro archivos Coq: dicotomía
  por signo del transporte, contracción global $|F(p)|<|p|$, punto fijo único, y
  decremento **aditivo** uniforme $\delta=\eta c\tanh(\varepsilon/s)$ fuera de cada bola
  (no hay factor uniforme: $|F(p)|/|p|\to1$ para $p$ grande). Primer caso en el proyecto
  donde el lado del **campo libre** tiene un objetivo acotado y cerrado, frente al solo
  resultado negativo de Hopfield. **No es la estabilidad rápida**: un jugador, entorno congelado, una
  coordenada; la estabilidad rápida vive en el mapa acoplado de dos jugadores (K.4). Detalle y alcance en
  `sources/cadena-contraccion-capa-tanh-2026-09-03.md`. Nada de esto está en `paper.md`.
- **§1.2 (cota softmax, Gap 1):** cerrado. La cota del Jacobiano softmax (‖∂b/∂p‖) se deriva de la
  propia *softmax* en Coq.Reals (`SoftmaxAttentionNonExpansive.v`, 2026-10-25; [Apéndice K.3][2fb61a63]). Esta
  línea decía «no formalizable en Coq.Reals (requiere normas de operador)».
- **§2.2 (Dos Reinas Rojas independientes, Gap 3):** formalizado y verificado en Coq.
  RR1 (`γ>1`) y RR2 (régimen rotacional, `trJ≤0 ∧ discJ<0`) son independientes.
  Ver `coq/theories/RedQueenIndependence.v`.
- **§3 (marcas ≈ en Apéndice E, Gap 5):** meta-matemático, no formalizable en Coq.
  El estatus epistémico de cada celda es un claim sobre la literatura, no sobre
  un objeto matemático.

---

## 15. Qué le hizo al núcleo el arco del techo (2026-09-04)

El arco empezó como maquinaria sobre dos jugadores acoplados y terminó tocando el núcleo.
Resumen de impacto, para no tener que reconstruirlo:

**(1) Las dos libertades pasan a tener una restricción CONJUNTA.** Hasta acá `1−γ` (meta) y
`|λ|` (continuación) eran cantidades **de un agente**. El *techo del acuerdo* es la primera
cantidad **de un par**: el mayor nivel de conducta compartida que dos agentes acoplados
pueden sostener. Y no es un promedio: es un **mínimo** (`joint_ceiling_is_min`). **La
libertad en compañía no se promedia ni se suma: se embotella.**

**(2) El techo se factoriza en los primitivos del propio núcleo — y la conexión es una
IDENTIDAD, no una analogía.**

$$\text{techo} \;=\; \underbrace{|\bar e|}_{\text{escala del entorno, el lado }C}\times\underbrace{\bigl(1-|1-\lambda'|\bigr)}_{\text{margen}}\;/\;\underbrace{\eta}_{\text{tasa}}$$

`CeilingSpectralGap.v` cierra el «margen» contra el espectro: el factor del medio **es** el
hueco espectral del bloque de auto-destilación, `sgap(λ',0) = 1−|1−(λ'+β)|` evaluado en
`β=0`. Y `β=0` no es una especialización elegida para que cierre — es exactamente el régimen
de **teacher congelado** que el mapa acoplado ya suponía. O sea: la línea 8 de este archivo
(«`1−γ` que se generaliza al **espectro** del mapa acoplado») deja de ser un programa y pasa
a tener, en esta familia, una instancia probada. **El techo del acuerdo es el hueco
espectral, escalado por `C` y dividido por la tasa.**

Corolario con lectura fuerte (`ceiling_pos_iff_selfdistillation_contracts`): **hay techo
positivo exactamente cuando la auto-destilación contrae** en la dirección no-consenso
(`0<λ'<2`). La condición para que dos agentes puedan acordar *algo no nulo* es la misma
tricotomía que gobierna a **un** agente destilándose solo.

**(3) La contención deja de ser lectura y pasa a ser teorema.** El techo del contenedor es
**`R` veces** el del contenido (`containment_gap_is_the_factor`), y por lo tanto el mínimo
de (1) es **siempre** el del jugador de adentro (`contained_is_the_min`). En el vocabulario
`(V·N)/C`: **tu porción de libertad escala con tu porción de `C`.** Es el primer lugar del
proyecto donde la asimetría persona/entorno se **deriva** en vez de leerse, y la derivación
está **mecanizada**: `coherent_is_the_worst_case` prueba que la perturbación coherente es el
**peor caso** (constante de Lipschitz $|W_v|$ en norma del máximo sobre regiones, y se
alcanza), mientras que la del contenido sobre el contenedor vale **exactamente** $|W_v|/R$
porque el contenido es *una* región. El reparto $1/R$ no se postula: es lo que las dos
ganancias **son**.

**(4) Libertad individual y conducta compartida chocan en el extremo.** El margen es máximo
en `λ'=1` —el techo más ancho posible— y `λ'=1` **es** la auto-destilación pura
(`ema_at_one_is_pure_teacher`), que colapsa todo acuerdo a cero. El ajuste que ensancha la
banda es el que la vacía. Y descongelar al teacher (`β>0`) **compra velocidad, no techo**
(`unfreezing_buys_speed_not_ceiling`) — y encima rompe el small-gain en max-norm lisa, que
es lo que `WeightedSmallGainEMA.v` ya había probado por otro lado.

**(4bis) Qué es, exactamente, el acoplamiento entre dos jugadores.** El último supuesto
blando del arco —que la conducta acoplada fuera **separable**, declarado como elección de
modelo en `CoupledSmallGain.v`— quedó cerrado: sobre claves-cubo con transporte **lineal
general** la conducta *es* $(m_1/s)\tanh a_1+(m_2/s)\tanh a_2$, porque el producto de medida
da una media por coordenada y todo transporte lineal es entonces una **suma** de $\tanh$. Y
eso identifica el acoplamiento: **el coeficiente cruzado es el término fuera de la diagonal
del transporte**, y a transporte **diagonal** la ganancia cruzada es **cero** — el problema
acoplado degenera en dos problemas de un jugador. Es decir: **el juego de dos jugadores ES
la off-diagonal de $M$; sin off-diagonal no hay juego.** Nota de calibración: la familia
donde el proyecto cerró piezas de la estabilidad rápida (claves-cubo, transporte diagonal) es justamente la
degenerada — esos archivos ya se declaraban de un jugador, así que no corrige ninguna
afirmación previa, pero explica **por qué** lo eran.

**(4ter) La contención fuerza ROTACIÓN — el arco toca la otra línea grande del proyecto.**
Juntando (3) con (4bis): el acoplamiento **es** el término fuera de la diagonal del
transporte, y la contención da a las dos cruzadas magnitudes **distintas** ($|W_v|$ contra
$|W_v|/R$). Magnitudes distintas ⟹ los dos coeficientes no pueden ser iguales ⟹ la parte
**antisimétrica** del bloque fuera de diagonal es **no nula**. Y eso vale **sin suponer
ningún signo**: es lo único que hace falta.

$$R>1\;\Rightarrow\;A\neq0,\qquad R=1\;\Rightarrow\;A\ \text{puede anularse.}$$

**Y acá hay que corregir una lectura apresurada** (cerrada el mismo día en
`RotationRequiresOppositeSigns.v`). En $2\times2$ la identificación «antisimétrica =
rotación» **no** es vocabulario: es el **discriminante**. Con $J=[[a,b],[c,d]]$ hay
autovalores complejos exactamente cuando $\mathrm{disc}=(a-d)^2+4bc<0$, y como
$s^2-\alpha^2=bc$ el criterio exacto es

$$\text{rotación}\iff\alpha^2>s^2+\bigl(\tfrac{a-d}{2}\bigr)^2 .$$

Es decir: la antisimetría tiene que **superar** a la simétrica más la separación diagonal.
Que sea **no nula no alcanza**. Peor: si las dos cruzadas tienen el **mismo signo** entonces
$bc>0$ y el discriminante es **positivo** — autovalores reales, **sin rotación**, por grande
que sea $\alpha$. Y el reparto de la contención ($W_v$ y $W_v/R$) es justamente de mismo
signo, con producto $W_v^2/R>0$: **la contención NUNCA produce rotación por sí sola, para
ningún $R$** (`containment_same_sign_never_rotates`).

**Lo que sobrevive y lo que se retira.** Sobrevive **intacto** el hecho matricial
(contención $\Rightarrow\alpha\ne0$) y la fórmula de la fracción. Se **retira** la lectura
«la contención fuerza el régimen Reina Roja»: es **falsa** a signo común. La condición Reina
Roja resultó ser una condición de **signo** sobre las cruzadas —$bc<0$, uno atraído y el
otro repelido, la estructura de **persecución**— y no una condición de **tamaño** sobre la
antisimetría. La contención sola no la provee: hay que ponerla aparte.

Con signo común (hipótesis declarada) la fracción tiene forma cerrada:
$A/S=(R-1)/(R+1)$ — **cero** sin contención, **creciente** en $R$, y **siempre** por debajo
de $1$. Cuanto más grande el entorno frente a la persona, más peso antisimétrico, con la
paridad como límite inalcanzado. Así $R$ tiene **dos trabajos**: fija la asimetría de
libertad (razón de techos $R$) y la fracción rotacional ($(R-1)/(R+1)$).

**(4quater) DOS EJES INDEPENDIENTES de asimetría de acoplamiento — la síntesis del arco.**
Lo que la corrección de (4ter) deja no es un agujero sino una **tipología**, y es
probablemente lo más reutilizable que produjo todo el arco. La asimetría del acoplamiento se
parte en dos cosas que parecían una:

| eje | qué es | qué produce | de dónde sale | **tipo matemático** |
|---|---|---|---|---|
| **magnitud** | $\lvert m_{12}\rvert\ne\lvert m_{21}\rvert$ | asimetría de **libertad**: razón de techos $R$, el mínimo de `joint_ceiling_is_min`, $\alpha\ne0$ | **contención** | **métrico** — constantes de Lipschitz, razones, el descuento $1/R$ |
| **signo** | $m_{12}m_{21}<0$ | condición **necesaria** de rotación (suficiente sólo si $-4bc>(a-d)^2$) | **persecución** (que por sí sola da espectro real) | **de orden** — sólo pide **monotonía**; sin métrica, sin derivadas, sin linealidad |

**Y la columna de la derecha es la explicación de fondo, no un adorno.** `MonotonePursuitSigns.v`
prueba que el criterio de signo entero sale de **monotonía sola**: con $f,g$ cualesquiera
estrictamente crecientes y $\mathrm{vel}_P=f(e-p)$, $\mathrm{vel}_E=g(e-p)$, la respuesta
cruzada del perseguidor **crece** y la del que huye **decrece** —porque $p$ entra
**restando** en el hueco— y el producto de las dos secantes es **negativo**. Sin derivadas,
sin linealidad, sin constantes. El signo lo da la **geometría del hueco**, no la forma de la
respuesta.

Así que los dos ejes **viven en estructuras distintas**: uno es un hecho de **orden**, el
otro de **magnitud**. Ésa es la razón por la que ninguno puede implicar al otro — no es una
coincidencia de este modelo, es una diferencia de tipo.

Son **estructuralmente independientes**. Una persona puede estar profundamente contenida
—techo chiquito, $\alpha$ grande— y no tener **nada** de dinámica Reina Roja; y dos iguales
($R=1$, $\alpha$ posiblemente nulo) pueden perseguirse indefinidamente. El eje de magnitud
**nunca** cruza al de signo: subir $R$ aumenta la fracción antisimétrica y jamás produce
rotación (`containment_same_sign_never_rotates`).

**Consecuencia práctica, y es fuerte**: *no se obtiene dinámica Reina Roja agrandando el
entorno.* La persecución es un **ingrediente estructural aparte**, que hay que poner; no
emerge de la contención por más extrema que sea.

**Y no sólo son independientes: son ANTAGÓNICOS cuando están los dos.** La persecución-huida da
el signo opuesto; la rotación pide además que la antisimetría supere la separación diagonal (corregido 2026-11-25: el par de persecución puro, con Jacobiano $\begin{pmatrix}-f'&f'\\-g'&g'\end{pmatrix}$, tiene determinante cero y espectro real): los dos jugadores responden al **mismo**
hueco $(e-p)$, el perseguidor cerrándolo y el que huye abriéndolo, y como $p$ entra restando,
la respuesta cruzada del que huye lleva el signo dado vuelta ($b=+k_P$, $c=-k_E$). Eso da
$bc<0$ sin ninguna maquinaria — las velocidades son afines, las entradas del Jacobiano son
exactas. Pero un perseguidor **contenido** tiene las dos cosas a la vez, y entonces el
presupuesto de rotación es $4W_v^2/R$, que **decrece** con $R$:

> **La contención no sólo no causa rotación: la apaga.** Cuanto más grande el entorno frente
> a la persona, más se diluye el acoplamiento cruzado del contenido y más difícil es sostener
> la persecución.

**Y el eje de signo está anclado al vocabulario del propio proyecto, no sólo por analogía.**
Instanciando la curva de reacción de `Pursuit.v` con pendiente $g:=k_E/k_P$, el coeficiente
del hueco de la instancia $2\times2$ es exactamente $-k_P\cdot\mathrm{margin}(g)$ — el
`margin` de `Pursuit.v` aplicado — y la tricotomía de §4 (Zenón / cinta / Reina Roja) se
reproduce **exacta** dentro de la instancia. Además da una independencia **más fina** que la
que el proyecto ya tenía: `two_red_queens_independent` usa **dos testigos LQ separados**;
acá RR1 se prende y se apaga moviendo **un solo parámetro de una sola familia** mientras la
precondición de signo de RR2 no se mueve nunca.

**Y el puente al vocabulario del proyecto está cerrado**: $(a-d)^2+4bc=(a+d)^2-4(ad-bc)$ es
identidad de anillo (`disc_tr_det_agree`), así que el criterio de antisimetría **es** la
condición de discriminante que `RedQueenIndependence.v` ya usaba, y
`trace_det_rotation_implies_opposite_signs` da que **todo** régimen rotacional tiene las dos
entradas fuera de diagonal de signo opuesto. Esto ubica la contención respecto de la
independencia RR1 ⊥ RR2 que el proyecto ya tenía: es un **tercer** ingrediente independiente,
y vive en el eje de magnitud.

**(4quinquies) REVISIÓN ADVERSARIAL (2026-09-04) — cuatro hallazgos, uno grave.**
Se pidió refutar todo el arco. Cuatro objeciones sobrevivieron y **corrigen lo escrito
arriba**. Leer esto ANTES que los puntos (1)–(4quater).

**(a) GRAVE — el factor $R$ depende de la NORMA, y en otra norma DESAPARECE.** Las dos
ganancias cruzadas se comparan midiendo «cuánto se movió» cada jugador en norma del
**máximo**: el entorno desplaza sus $R$ regiones por $d$ (máximo $=d$) y la persona mueve
**una** región por $d$ (máximo $=d$). Con esa vara las ganancias son $|W_v|$ y $|W_v|/R$.
Pero medido por **desplazamiento total (L1)** el movimiento coherente cuesta $Rd$ y el local
cuesta $d$, y las dos ganancias por unidad **coinciden exactamente**
(`containment_asymmetry_is_norm_dependent`, mecanizado). **El factor $R$ no es un hecho
intrínseco de la contención**: es consecuencia de decidir que «mover todo un poco» y «mover
una parte un poco» cuentan como movimientos del **mismo tamaño**. Esa elección es
sustantiva y hay que **declararla**. Todo lo que cuelga de $R$ —la razón de techos,
`contained_is_the_min`, `containment_gap_is_the_factor`, la fracción $(R-1)/(R+1)$, y el
punto (3) de arriba— hereda esa dependencia. No es falso; es **relativo a la vara**.

**(b) El techo es un CERTIFICADO, no una frontera de estabilidad.** `value_channel_ok` es la
condición *small-gain*, y `ValueChannelCriterion.v` dice con todas las letras que su ausencia
**no** prueba que el mapa no contraiga. Así que «por debajo del techo el acuerdo se sostiene,
por encima no» —como se escribió— es **demasiado fuerte**: por encima del techo lo que falla
es el **certificado**. El teorema heredado `agreement_large_is_unstable` está **mal
nombrado** (prueba la negación del criterio, no inestabilidad); anotado en su archivo.

**(c) El colapso por auto-destilación es sólo sobre la DIAGONAL de consenso.**
`stable_agreements_are_lost` habla de `emaPb ... p p`, y `ConsensusLineEMA.v` declara abierto
el descarte de puntos fijos **fuera** de la diagonal cuando $b\ne0$. Así que «la banda entera
se pierde / se vacía» es **overclaim**: se vacían los puntos de **consenso**; un acuerdo no
nulo podría sobrevivir fuera de la diagonal.

**(d) Repetición de un error ya avisado.** Se afirmó que el resultado de
`PursuitMarginBridge.v` era «una versión más fina de `two_red_queens_independent`». **No lo
es**: RR1 ahí se aplica a $c_0$, un **parámetro del modelo LQ**, mientras que la $g$ de la
instancia es $k_E/k_P$, un cociente de ganancias de velocidad. Objetos distintos,
identificación no establecida — el mismo error que el punto 6e del skill advierte, cometido
**una pasada después** de escribir el aviso. Retirado en la cabecera del archivo.

**Qué sobrevive intacto**: todos los enunciados de Coq (son sobre cantidades abstractas y
ninguno se cae), el eje de **signo** completo —incluida su naturaleza de orden, (4quater)—,
`containment_same_sign_never_rotates`, y la separabilidad derivada. Lo que se relativiza es
la **interpretación** del eje de magnitud, que es justamente lo que (1)–(3) presentaban como
impacto sobre el núcleo.

**(4sexies) QUÉ ES, ENTONCES, EL FACTOR $R$ — y la pregunta abierta que deja.**
El hallazgo (a) de arriba no se queda en corrección: **identifica** el factor. En norma del
**máximo** sobre regiones la constante del canal de valor es $c_V=|W_v|$ (y es óptima, como
`ValueChannelCoherentLocal.v` prueba); en **L1** —desplazamiento total— la constante de la
**misma** conducta es $|W_v|/R$ (`value_gain_l1_bound`). Y
`containment_factor_is_the_norm_ratio` cierra el círculo:

$$R \;=\; \frac{c_V^{\;\max}}{c_V^{\;L1}} \;=\; \frac{\lVert\cdot\rVert_1}{\lVert\cdot\rVert_\infty}\ \text{sobre } R \text{ coordenadas.}$$

**No son dos hechos, es uno.** La contención «da ventaja al contenedor» porque su acción
coherente es **barata por componente y cara en total**, mientras que la persona sólo puede
moverse a sí misma. Dicho así, el eje de magnitud no es un artefacto: es un enunciado
**sobre el precio de la acción**, y su contenido depende enteramente de cómo se cobre.

**Y ahí está la pregunta abierta, que es del PAPER y no un hueco de Coq**: ¿qué es el
**esfuerzo** cuando un jugador actúa sobre muchas regiones a la vez? El núcleo lo define como
una tasa **escalar** ($\dot s = u - v$, $\mathcal L = 1-\gamma = dr/dv$); la Proposición 5
vectoriza $\gamma$ **sin declarar norma** sobre $\vec v$. **La elección no está hecha en
ningún lado del proyecto.** Todo el eje de magnitud de este §15 es exactamente tan determinado
como esa elección — y fijarla es una decisión de modelado del autor, no algo que se derive.

**Nota de calibración**: esto también toca un archivo **pre-existente**. La cabecera de
`ValueChannelCoherentLocal.v` decía que la constante es «óptima, no una cota floja» sin decir
**respecto de qué norma**. Anotado ahí mismo.

**(4duodecies) EL TEST APLICADO AL NÚCLEO — LAS DOS LIBERTADES LO PASAN (2026-09-05, `BothFreedomsAreGaugeInvariant.v`).** Continuación: $|\lambda|,\rho(J),\Lambda$ son invariantes de similaridad y adimensionales — el umbral $|\lambda|=1$ no se mueve. Meta: $\gamma=u'(v)$ se reescala por $\beta/\alpha$, y es invariante **si y sólo si** $\alpha=\beta$; sin eso el signo de la libertad **se da vuelta** ($\gamma=1/2$ libre $\to$ $\gamma=2$ cautivo). **Lo salva la resta**: $\dot s=u-v$ de la Definición 4 sólo se escribe con unidades compartidas, y eso fuerza $\alpha=\beta$. *El «uno» de las dos libertades es libre de unidades, y en la de meta lo es porque el modelo **resta**.* **Y explica el arco entero**: el eje de magnitud falla el test porque ahí **no hay resta** que conmensure las coordenadas de jugadores distintos — la conflación desplazamiento/costo es ese hueco.

**(4undecies) LO QUE HABILITA: BENDIXSON OPTIMIZABLE (2026-09-05, `BendixsonBoundOptimalGauge.v`).** Si $S_J$ se mueve con las unidades y los autovalores no, la cota de la Proposición 7(i) se **minimiza sobre el gauge** y todas las versiones valen a la vez. En $2\times2$: $m(t)^2\ge bc$ (AM-GM) con mínimo **alcanzado** en $t=\sqrt{c/b}$, y ahí la cota **es** el autovalor — **exacta**. Con $bc<0$ el óptimo **anula** el cruzado ($S_J$ diagonal, cota $\max(a,d)$) y **sobra $|a-d|/2$**. Tercera separación por el mismo signo. **La holgura de Bendixson no es un defecto: es la parte rotacional que el gauge no puede tocar.** **∅**: general-$n$ es optimización, no identidad.

**(4decies) EL TEST APLICADO A LA PROPOSICIÓN 7 (2026-09-05, `PotentialRotationalIsGaugeDependent.v`).** La partición $J=S_J+A$ **no** es libre de unidades: existe un gauge que vuelve simétrica la matriz **si y sólo si $bc>0$ o $b=c=0$** (corregido 2026-11-25; el bicondicional sin $b=c=0$ es falso, y `DiagonalGaugeSymmetrization.v` lleva el contraejemplo) (testigo: $b=1,c=4$ es antisimétrica y se vuelve simétrica con $t=2$). Con $bc<0$ —el eje de signo—, o con uno solo de $b,c$ nulo, **ningún** gauge la quita. **Conexión nueva**: el eje de signo es *el dominio de validez* de la Proposición 7, no un resultado paralelo. **A salvo**: la Definición 9 (autovalores = invariantes de similaridad) y el criterio por discriminante. **Expuesto**: usar «$A\neq0$» como nombre del régimen rotacional (§5 ítem 9 —hoy Apéndice N, ítem 9—, §6, H.1) — es una etiqueta dependiente de unidades y además no equivale a la Definición 9. **3er orden**: la conexión propuesta con SGA (Balduzzi 2018) hereda la dependencia, porque SGA opera sobre $S+A$.

**(4nonies) LA RECÍPROCA, A $n$ GENERAL (2026-09-05, `HolonomyCompletenessGeneralN.v`).** Fijando el gauge con una **estrella** centrada en un jugador base ($d_i:=M_{0i}/M'_{0i}$), los **2-ciclos y 3-ciclos por el base determinan TODO**: mismas holonomías $\Rightarrow$ mismo acoplamiento en otras unidades, con el gauge exhibido. La diagonal sale gratis. Con la ida, **equivalencia completa**: gauge-equivalentes $\iff$ mismas holonomías. **Consecuencia**: los lazos de longitud $\ge4$ **no aportan contenido nuevo** — *el contenido libre de unidades de un acoplamiento de $n$ jugadores está entero en sus **triángulos***. **∅**: pide radios no nulos por el base (grafo conexo vía estrella); el caso desconectado no se trata.

**(4octies) LA CAUSA RAÍZ: HOLONOMÍA (2026-09-05, `HolonomyIsTheGaugeInvariant.v`).** $M$ es una **conexión** sobre el grafo de interacción; el cambio de unidades es gauge en los **vértices** ($m_{ij}\to(d_i/d_j)m_{ij}$); un camino se lleva **sólo** el factor de borde y **todo lazo cerrado es invariante**. Jerarquía: 1-ciclo = diagonal, 2-ciclo = **el eje de signo** (el único lazo que hay a $n=2$), **3-ciclo = invariante NUEVO a $n\ge3$**, irreducible a 2-ciclos, con **frustración** de signo invariante. Primer asidero libre de unidades sobre §5 ítem 1(c) —hoy Apéndice N, ítem 1(c)— ($m\ge3$). **∅**: la recíproca (holonomías generan todos los invariantes) no está mecanizada; que el signo del 3-ciclo decida algo dinámico es conjetura.

**(4septies) LA DECISIÓN PENDIENTE, aislada — CERRADA COMO GAUGE (2026-09-05, `GaugeInvarianceOfTheTwoAxes.v`).** No se contestó: se **disolvió**. Elegir qué cuenta *una unidad* de esfuerzo por jugador **es** elegir la escala de su coordenada, y sobre el Jacobiano del par eso es una **similaridad diagonal** ($a\to a$, $d\to d$, $b\to tb$, $c\to c/t$). El **eje de signo es invariante de gauge** ($bc$, discriminante y diagonal no se mueven: $bc<0$ vale en un gauge sii vale en todos) y por lo tanto **nunca** necesitó la decisión; el **eje de magnitud no lo es**, con testigo explícito donde la comparación $|b|$ vs $|c|$ se da vuelta ($b=1,c=4,t=3$) y donde la simetría $|b|=|c|$ se rompe ($t=2$). **«Quién está más contenido» no es un hecho del par** sin fijar la unidad de esfuerzo de cada jugador — no es una laguna cerrable pensando más, es libertad de gauge: o se fija con criterio **externo** (la escala $\alpha$: Coleman $0$, Penrose $1/2$, Olson $1$) o se enuncia sólo lo invariante. Esto explica al nivel correcto el «tipo matemático distinto» de (4quater): **orden = invariante de gauge, métrico = unidades**. Texto original de la decisión, abajo.

**(4septies, original)** Siguiendo (4sexies) hasta el fondo, la
pregunta se afila y deja de ser «cuál norma»: el mapa acoplado colapsa un entorno de $R$
**regiones** en **una** coordenada escalar $e$, y **nunca se dice qué cuenta esa coordenada**.
`same_event_two_constants` exhibe la ambigüedad en crudo — para **un mismo evento físico**
valen a la vez $|\Delta b|=|W_v||d|$ y $|\Delta b|=(|W_v|/R)|Rd|$, con la **misma** conducta
($\Delta b = W_v d$, `behaviour_is_reading_independent`). Lo ambiguo no es la conducta: es la
vara, y la brecha es un factor $R$ exacto.

**Los dos argumentos, los dos internos al proyecto**: a favor del **máximo**, que `dinf`
exige coordenadas conmensurables y la persona es una coordenada que se mueve $d$; a favor de
**L1**, que $\mathcal L=1-\gamma=dr/dv$ es *progreso por unidad de **esfuerzo***, y si $v$ es
lo que se **paga**, mover $R$ regiones cuesta $R$ veces más.

**La raíz**: el planteo escalar **confunde desplazamiento con costo** —con $\dot s=u-v$ el
mismo número es las dos cosas— y se separan exactamente cuando un jugador es **multi-región**,
que es el caso de la contención. No es un descuido del arco: es una conflación **heredada**,
que este arco es el primero en forzar a la superficie. La Proposición 5 vectoriza $\gamma$
sin declarar norma, así que tampoco la resuelve.

**Qué cuelga de la decisión**: el eje de **magnitud** entero (punto 3, techos, fracción
antisimétrica). **Qué no cuelga**: el eje de **signo** entero, que sale de **monotonía sola**
y no usa ninguna norma. Detalle y tabla de consecuencias en
`sources/que-cuenta-la-coordenada-del-entorno-2026-09-04.md`. **Decisión del autor**, no
derivable; lo único recomendable es **declararla** donde el paper introduce la coordenada del
entorno.

**(4octies) CONEXIONES: redes, entropía, juegos — y el límite de Schelling.**
Generalizando el arco de pesos **uniformes** a los pesos de atención reales, el factor de
contención resulta ser $1/w_j$ y **no** $R$ (`containment_factor_is_inverse_weight`). O sea:
**la asimetría de contención de una persona es el inverso de cuánta atención recibe**. Deja de
ser propiedad del **tamaño** del entorno y pasa a ser propiedad de la **posición** de la
persona — **desigual entre personas del mismo entorno**.

- **Redes (Barabási–Albert 1999)**: con pesos de cola pesada —lo que produce el
  *preferential attachment*— los **hubs** casi no están contenidos y la **periferia** lo está
  muchísimo. En un entorno *scale-free* la contención no es un número: es una **distribución
  de cola pesada**.
- **Entropía (Shannon → Rényi → Hill 1973)**: el «$R$ típico» es el **número efectivo**
  $1/\sum_iw_i^2$ — Laakso–Taagepera, inverso del índice de participación, número de Hill de
  orden 2, o sea $\exp(H_2)$. La **temperatura** de la softmax lo mueve directamente, y es un
  efecto **distinto** del ya probado en `ValueChannelCriterion.v` (la temperatura no apaga el
  canal de valor) — no confundirlos.
- **Juegos (Monderer–Shapley 1996)**: un juego suave tiene **potencial** exactamente cuando las
  cruzadas coinciden, o sea $A=0$. Mecanizado: `potential_iff_no_antisymmetry` y
  `rotation_excludes_potential`. **La parte antisimétrica ES la obstrucción a que el juego sea
  potencial**, y la rotación pide más aún —signo opuesto—. Le da nombre de teoría de juegos al
  eje de signo: potencial/convergencia vs ciclo, y engancha con el vocabulario
  «potencial/rotacional» que el proyecto ya usaba por el filtro KL.
- **Schelling 1971 — el límite, y es serio**: todo lo anterior es **lineal**. Con **umbrales**,
  micro-motivos diminutos dan macro-comportamiento total y la influencia de **una** región pasa
  a ser $O(1)$, no $O(w_j)$. **Toda la lectura de contención de este arco es del régimen
  lineal** — que es justo el régimen donde la sociología dice que la cosa se pone interesante.

- **Hidalgo — meritocracia vs TOPOCRACIA (Borondo et al., *Sci. Rep.* 4:3784, 2014)**: un
  sistema es *meritocrático* si lo que a uno le toca depende de sus **capacidades**, y
  *topocrático* si depende de su **posición en la red**; su modelo es meritocrático en redes
  completas y topocrático en redes **ralas**. **El factor $1/w_j$ es topocrático por
  construcción**: no depende de ningún atributo de la persona —ni $\lambda'$, ni $\eta$, ni su
  conducta—, sólo de cuánta atención recibe (`topocracy_ratio`,
  `uniform_weights_no_topocracy`), y `eff_number` es el **dial** entre los dos extremos.
  **Consecuencia para el núcleo**: el proyecto mide la libertad con cantidades **propias** del
  agente, y esto dice que hay una componente de la libertad que **no es del agente**: es de su
  lugar en la distribución de atención. Dos personas idénticas tienen **techos distintos** si
  reciben atención distinta. **Topocracia de la libertad** — una lectura que el marco escalar
  no podía siquiera formular.

Detalle y citas verificadas en `sources/contencion-redes-entropia-juegos-2026-09-04.md`.
**Pista no verificada**: Hidalgo–Hausmann (método espectral sobre red bipartita) tiene la misma
forma que persona × regiones con $|\lambda|$ espectral — **no se afirma** ninguna
correspondencia.

**(4nonies) LA LIBERTAD SE PARTE EN DOS REGÍMENES DISTRIBUTIVOS — y es lo más nuevo del arco.**
De (4octies): el factor de contención es $1/w_j$, o sea **topocrático**. Consecuencia, y no es
menor: **la atención es un recurso conservado** ($\sum_iw_i=1$, es una softmax), luego **no se
puede aliviar la contención de una persona sin agravar la de otra**
(`positional_freedom_is_zero_sum`), y además el perdedor es **exhibible**
(`someone_must_lose`, construido por búsqueda acotada, sin lógica clásica).

El contraste es el punto:

| | régimen distributivo |
|---|---|
| **libertad intrínseca** — margen $1-\lvert1-\lambda'\rvert$, canal propio | **NO** es de suma cero: todos pueden maximizar la suya a la vez |
| **libertad posicional** — $1/w_j$ | **SUMA CERO**, estrictamente: es un recurso conservado |

**El núcleo no tenía esta distinción.** Decía «dos libertades» —meta $1-\gamma$ y continuación
$\lvert\lambda\rvert$— como dos **medidas** del mismo tipo de cosa. Esto dice que hay dos
**tipos** de cosa, con **regímenes distributivos incompatibles**: una se produce, la otra se
reparte. Es una distinción normativa, no sólo técnica: sobre la intrínseca tiene sentido decir
«que cada uno cultive la suya»; sobre la posicional **no**, porque cultivarla es quitársela a
alguien.

**Y habilita una lectura operativa.** Subir la **temperatura** de la softmax aplana los pesos,
sube el número efectivo y por lo tanto **iguala** los factores $1/w_j$. Cruzado con
`ValueChannelCriterion.v` —que prueba que la temperatura **no** desacopla a los jugadores—
queda una frase precisa: **la temperatura no compra estabilidad, pero sí compra igualdad
posicional.** Dos efectos distintos del mismo parámetro; no confundirlos. (La parte de
temperatura **no** está mecanizada: haría falta la softmax explícita. Declarada.)

**(4decies) CORRECCIÓN Y FORMA FINAL: contención $=$ POSICIÓN $\times$ SENSIBILIDAD.**
El resultado de suma cero de (4nonies) se apoyaba en que el factor de contención fuera
$1/w_j$, y **eso salió del canal lineal**. Poniéndolo a prueba contra Schelling —lo que había
quedado anotado como el límite más consecuente del arco— la conclusión **cambia**. Con la
conducta en forma de **incrementos** (secantes, sin derivadas), $dg_i$ la sensibilidad local de
la región $i$:

$$\text{factor de contención} \;=\; \frac{\sum_i w_i\,dg_i}{w_j\,dg_j}
\;=\;\underbrace{\text{posición}}_{\text{atención, CONSERVADA}}\times\underbrace{\text{sensibilidad}}_{\textbf{NO} \text{ conservada}}$$

`uniform_sensitivity_gives_inverse_weight`: si **todas** las sensibilidades son iguales, esto
es exactamente $1/w_j$ y se recupera (4octies)/(4nonies).
`tipping_breaks_positional_destiny`: testigo explícito — una región con peso **chico** ($1/10$)
y sensibilidad **enorme** ($100$) frente a otra con peso $9/10$ y sensibilidad $1$ tiene factor
**1.09**, no **10**. El **peso no cambió**; cambió la **sensibilidad**.
`sensitivity_is_not_conserved`: una sensibilidad uniforme $c$ suma $(n{+}1)c$, **sin cota** —
todos pueden volverse más sensibles a la vez, cosa **imposible** con la atención.

**Corrección de alcance de (4nonies)**: sigue siendo cierto, pero vale para la **componente de
atención**, no para la contención entera. **No citarlo como «la libertad posicional es de suma
cero» a secas**; la frase correcta lleva *«en el régimen de sensibilidad uniforme»*.

**Y la lectura normativa mejora mucho, que no es un detalle**: no se le puede dar **más
atención** a todos —eso es estrictamente de suma cero—, pero **sí** se puede hacer a todos más
**sensibles**. La **posición** se reparte; la **sensibilidad** se produce. Schelling no refuta
el resultado: le agrega la salida que le faltaba, y es la salida **no** distributiva.

**(4undecies) LA SENSIBILIDAD ES LA SATURACIÓN — y el compromiso cuesta libertad.**
(4decies) dejó la contención como POSICIÓN × SENSIBILIDAD y anotó como ∅ que la forma
separable con $g$ no lineal volvía a ser declarada. En claves-cubo **no lo es**: la
sensibilidad es la **saturación de la $\tanh$**, y sale derivada. `b_gen_closed_form` ya daba
$b_1=(m_1/s)\tanh a_1+(m_2/s)\tanh a_2$ — la forma separable **con $g=\tanh$**. De ahí:

- `mytanh_lt_one` y `saturation_bounds_sensitivity`: el incremento de una región está acotado
  por $1-\tanh(a)$, su **distancia a la saturación**. Una región **saturada** casi no puede
  responder.
- `more_sensitive_is_less_contained`: entre regiones con **la misma atención**, la más
  sensible está **menos** contenida.
- `equal_attention_still_unequal_containment`: **la desigualdad de contención sobrevive a la
  igualdad perfecta de atención.**

**Lectura, y es una de las más fuertes del arco: el COMPROMISO CUESTA LIBERTAD.** Una persona
**saturada** en su campo —comprometida, extrema— responde menos y por lo tanto queda **más
contenida**, sin importar cuánta atención reciba; la que está cerca de cero —no saturada—
es la más sensible y la menos contenida. Y como es **independiente del reparto de atención**,
**igualar la atención NO iguala la contención**: es un segundo eje de desigualdad, y no se
arregla redistribuyendo.

**TRAMPA, dicha en voz alta (tercera vez que aparece esta forma en la sesión)**: los «pesos»
de acá **no** son los mismos objetos que los de (4nonies). Allí $w_i$ son pesos de **atención**
(softmax, **suman 1**) —y esa normalización **es** el argumento de suma cero—; acá $m_i/s$ son
coeficientes de **transporte**, sin normalización. **No se compone «suma cero posicional» con
«saturación tanh» sin más**: cada uno vale en **su** descomposición, y la composición **no está
establecida**.

**(4duodecies) INVENTARIO DE PESOS Y GUARDIA.** Las tres confusiones de familias de esta
sesión (parámetros LQ vs Jacobiano; $n{=}2$ coordenadas vs $R$ regiones; transporte vs
atención) fueron **todas en prosa** — **ninguna llegó a un teorema**, porque la disciplina de
tipos las mantuvo separadas. Inventariadas las cuatro familias en
`sources/inventario-de-pesos-2026-09-04.md` (atención $w_i$ **normalizada**; región $1/R$ como
su caso uniforme; transporte $m_i/s$ **sin** normalizar; parámetros LQ), con qué compone y qué
no, y añadida una **guardia mecánica** (`tests/test_weight_family_mixing.py`) que falla si un
**enunciado** mezcla familias. Regla: **antes de componer dos resultados, comprobar que sus
pesos son la misma familia.**

**(4terdecies) EL PUENTE ENTRE LAS DOS FAMILIAS DE PESOS — cerrado en claves-cubo.**
(4duodecies) dejó anotado que la familia de **atención** (normalizada, la que da la suma cero)
y la de **transporte/coordenadas** (sin normalizar) **no componen**. En claves-cubo **sí**, y
el puente es el **producto de medida**: las **regiones** son los $2^n$ **vértices** y las
**coordenadas** son $n$. Los pesos de vértice **suman 1** —o sea **son** la familia de
atención— y **factorizan** en marginales por coordenada.

- `containment_compounds_over_coordinates` — el factor de contención de un vértice es el
  **producto** de los factores por coordenada: **la contención compone multiplicativamente**, y
  con $n$ coordenadas crece **exponencialmente**.
- `marg_m_is_saturation_gap` — $\mathrm{marg}_m(a)=(1-\tanh a)/2$ **exacto**: la marginal **es**
  la distancia a la saturación, y `position_is_saturation` da el factor posicional como
  $2/(1-\tanh a)$.

**Aviso de fuerza, puesto antes de que se propague**: `saturation_bounds_sensitivity` es una
**desigualdad**, así que lo que coincide con el peso posicional es la **cota** de la
sensibilidad, **no** la sensibilidad. En esta familia la posición **fija el techo** de la
sensibilidad — los dos ejes quedan **atados, no identificados**, y la independencia general de
(4decies) **sigue en pie**.

**(4quaterdecies) LA DIMENSIONALIDAD ES UN AMPLIFICADOR DE ASIMETRÍA — la contención crece
como $2^n$.** (4terdecies) dejó como ∅ que lo «exponencial en $n$» era extrapolación del
producto. Ya no: `containment_is_exponential_in_coordinates` lo prueba para $n$ **general**
—un producto de $n{+}1$ marginales acotadas por $c$ da factor de contención $\ge(1/c)^{n+1}$—
y `all_minus_vertex_containment_at_least_two_pow` da la instancia concreta de claves-cubo: con
todos los campos no negativos, cada marginal negativa es $\le1/2$ (porque
$\mathrm{marg}_m=(1-\tanh a)/2$ y $\tanh a\ge0$), luego el factor del vértice «todo menos» es
$\ge 2^{n+1}$.

**Y ahí está la consecuencia.** La libertad **intrínseca** **no escala con $n$**: el margen
$1-\lvert1-\lambda'\rvert$ está acotado por $1$ pase lo que pase. La contención **posicional**
crece como $2^n$. **La brecha entre las dos se abre exponencialmente con la dimensión**: en un
entorno de muchas coordenadas, **quién sos pesa exponencialmente menos que dónde estás**.

Eso engancha con la línea de **topocracia**: Borondo–Hidalgo hacen la transición
meritocracia $\to$ topocracia con la **ralitud** de la red; acá la fuerza la
**dimensionalidad**, y exponencialmente. **Es la misma transición por otro parámetro**, y da
una razón estructural —no sociológica— para esperar topocracia en entornos de alta dimensión.

**Alcance, con cuidado**: la comparación con el margen intrínseco es una **lectura en prosa**,
no un teorema — `dyn_margin` vive en la otra rama del arco y **no se importa**, justamente para
no cruzar cadenas sin necesidad. Lo mecanizado es la cota exponencial y su instancia; y la cota
es sobre el vértice «todo menos» con campos no negativos.

**(4quindecies) LA ATENCIÓN MULTIPLICA, LA ACCIÓN SUMA — la causa estructural de la brecha.**
(4quaterdecies) dejó la brecha exponencial como hecho. Faltaba la pregunta del otro lado: la
**capacidad de acción** de la persona, ¿escala con $n$? Escala, pero **sólo linealmente**, y
ahí está la razón de todo.

La conducta sobre claves-cubo es una **suma** sobre coordenadas,
$b=\sum_j (m_j/s)\tanh(a_j)$, y como $\lvert\tanh\rvert\le1$,
`action_is_linear_in_coordinates` da $\lvert b\rvert\le(n{+}1)\,c/s$. El **peso** de un
vértice, en cambio, es un **producto** sobre coordenadas, de donde contención $\ge2^{n+1}$.
`attention_multiplies_action_adds` pone las dos cotas juntas, para el **mismo** $n$ y la
**misma** instancia:

$$\text{peso de vértice}=\textbf{producto}\ \text{sobre coordenadas}\ \Rightarrow\ \text{contención}\sim2^n$$
$$\text{conducta}=\textbf{suma}\ \text{sobre coordenadas}\ \Rightarrow\ \text{acción}\sim n$$

**En una línea: la atención multiplica y la acción suma.** El **agarre del entorno compone**;
el **alcance de la persona apenas se acumula**. Y no es un accidente de esta familia: sale de
que la medida sobre los $2^n$ vértices **factoriza** mientras que la salida del transporte es
**lineal** en las medias por coordenada. La brecha exponencial de (4quaterdecies) deja de ser
un dato y pasa a tener **mecanismo**.

**Resonancia declarada, NO identificación**: tiene la forma del *personbyte* de Hidalgo
—capacidad individual acotada frente a una red que acumula sin cota—, acá cuantificada como
lineal vs exponencial. **No se afirma correspondencia**: aquel concepto es sobre capacidad de
conocimiento.

**(4sexdecies) LA SATURACIÓN MATA LA ROTACIÓN — y cierra el círculo, sin agregar deuda.**
Trabajo hecho **a propósito** sobre el eje de **signo**, que es el ruler-independent: sale de
**monotonía sola** y por lo tanto **no cuelga** de la decisión pendiente de (4septies).

El hueco abierto de ese eje era el paso **secante → Jacobiano**: la monotonía estricta da
$b\ge0\ge c$, no necesariamente estricto, mientras que la rotación pide $bc<0$ **estricto**. Y
donde se degenera es exactamente donde la respuesta se **aplana** — o sea en la **saturación**.

- `bounded_cross_gains_block_rotation` — si las dos cruzadas están acotadas en módulo por
  $g_P,g_E$, el discriminante no baja de $(a-d)^2-4g_Pg_E$; cuando eso es $\ge0$, **no hay
  rotación**.
- `saturated_players_cannot_rotate` — instanciado con las brechas de saturación
  $1-\tanh(a)$, que es justo la cota de `saturation_bounds_sensitivity`.
- `saturation_gap_pos` — las brechas son siempre positivas: la condición **no es vacua**.

**Lectura: dos jugadores saturados NO pueden perseguirse.** La rotación pide capacidad de
**respuesta** de los dos lados; un par comprometido está **trabado**, no ciclando.

**PERO NO ES UN FRENO UNIVERSAL — chequeo de vacuidad hecho la ronda siguiente**
(`SymmetricPairsAlwaysRotate.v`). La hipótesis de bloqueo $4g_Pg_E\le(a-d)^2$ es
**insatisfacible** cuando $a=d$, o sea entre jugadores **simétricos** (misma $\lambda'$, mismo
canal propio): pide que un producto de dos **positivos** sea $\le0$. Y el complemento
positivo, `symmetric_opposite_signs_always_rotate`: con separación diagonal nula, **los signos
opuestos rotan SIEMPRE**, por mucha saturación que haya. `blocking_needs_diagonal_gap` lo dice
en la forma útil: **para que la saturación frene hace falta $a\ne d$ — la asimetría entre los
jugadores es NECESARIA.**

**Lectura corregida, y es mejor que la original**: dos rivales **parecidos** siguen
persiguiéndose por mucho que se comprometan; sólo un par **desparejo** puede congelarse. **El
compromiso traba a los distintos, no a los iguales.**

**Y cierra un círculo** con (4undecies), que ya daba que la saturación deja a uno **más
contenido**. Juntas: **compromiso $\Rightarrow$ más contenido Y sin rotación** — el jugador
saturado queda **quieto y agarrado** a la vez.

**Por qué ESTA composición sí es legítima** (y las de pesos no lo eran): los dos resultados son
sobre la **misma no linealidad $\tanh$**, no sobre dos familias de pesos distintas. No hay nada
que puentear — es el mismo objeto de los dos lados.

**(4septdecies) EL UMBRAL DE ASIMETRÍA, CUANTIFICADO — y el primer criterio de intervención.**
(4sexdecies) dejó que $a\ne d$ es **necesario** para que la saturación frene. ¿Cuánta
asimetría? Exactamente

$$\lvert a-d\rvert \;\ge\; 2\sqrt{g_P\,g_E}$$

—**dos veces la media geométrica** de las dos brechas de saturación
(`geometric_mean_threshold_blocks`). Sigue siendo trabajo del eje ruler-independent.

**Y lo que eso habilita es lo interesante**: la media geométrica está **dominada por el factor
más chico**. Luego `blocking_is_monotone_in_gaps` —bajar **cualquiera** de las dos brechas
facilita el freno— y, en el límite, `one_rigid_player_blocks_always`: **un solo** jugador
perfectamente rígido hace que el bloqueo valga con **cualquier** separación diagonal, incluso
**nula**.

> **Para frenar una persecución no hace falta tocar a los dos.** Alcanza con volver rígido a
> **uno**, y la asimetría requerida cae como la **raíz** de su brecha.

Es el **primer criterio de intervención cuantitativo** del arco — todo lo demás era
estructural.

**Paralelo que conviene notar sin componerlo**: en el eje de **magnitud**,
`joint_ceiling_is_min` daba que el techo de la pareja lo pone su miembro **más frágil**. Acá,
en el eje de **signo**, la pareja se congela por su miembro **más rígido**. Los dos son «manda
un solo miembro», pero son **ejes distintos** y **no se componen** — es una observación, no un
resultado.

**(5) Lo que esto NO es.** Todo el arco es **escalar**, con *teachers* congelados, y la
conducta con forma `tanh` viene de la familia de **claves-cubo**. Son teoremas sobre una
familia, no sobre el modelo general. Nada de esto está en `manuscript/paper.md`: incorporarlo
—y decidir con qué alcance— es una decisión pendiente del usuario, no un hueco técnico.

Nota de método sobre (4ter), que vale la pena guardar: la identificación se marcó como
**importada y no verificada** al persistirla, y al cerrarla resultó que la lectura era
demasiado fuerte. El aviso hizo su trabajo. Moraleja operativa: cuando una conclusión
depende de una identificación que no se verificó **en la misma pasada**, marcarla — y
cerrarla antes de que se propague.

Archivos: `AgreementCeiling.v`, `ContainmentAsymmetry.v`, `CeilingSpectralGap.v`,
`SeparabilityFromCubeKeys.v`, `ContainmentForcesRotation.v`,
`RotationRequiresOppositeSigns.v`; docs
`sources/techo-del-acuerdo-2026-09-04.md`, `sources/contencion-asimetria-2026-09-04.md`.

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
| `C` | condiciones (gatean la relevancia) | se realizan como keys `K = W_k eᵢ`; la "división por `C`" es la partición `Z = Z(C)` (la **misma** `C` contraída a escalar), no un normalizador aparte |
| `V` | virtudes, los «valores» del origen (lo que vale cada región para el agente) | `Vᵢ = W_v eᵢ`: la región `eᵢ` del entorno leída por `W_v`, del agente · `V` (virtudes) ≠ `v` (esfuerzo) |
| `S` | subjetividad `= V·N` | `libertad₀ = S/C` · ⚠ `S` (subjetividad) ≠ `s` (brecha) ≠ `S_J`, la parte simétrica de `J=S_J+A` (etapa 4, fila `θ_X` abajo) · `S^P`,`S^E` (`price-atencion-cultura-doble.md` §C) son la misma `S=V·N` superindexada por jugador, no un quinto sentido |
| `Γ` | covarianza cruzada `Cov_t(S^P,S^E) ∈ ℝ^{d×d}` — candidato a "cultura" (propuesta, no demostrada) | distinta de `κ=b^Pb^E` ([Definición 11][2b226741], instante único, Clifford): sin escalar de `Γ` igualado a `κ`, `Γ` no es antisimétrica en general; vínculo con `μ'` es propuesta, no identidad. Ver `price-atencion-cultura-doble.md` §C |
| `α` | valencia (afinidad `QKᵀ`) | ≡ *valence* de Lewin · en estadística `α` = error tipo I |
| `w` / `Z` | pesos de atención / su normalizador `Σⱼ exp(αⱼ/T)` | `Z` es la "división por condiciones"; **función de partición** (`softmax`=Gibbs) |
| `T` (temperatura) | escala del softmax: `T=√d` en el transformer; `T→0` = regla dura (AC, §8) | ⚠ ≠ `T` (tiempo de viaje, trasfondo estático §9) |
| `𝓕` | energía libre `= −ln Z` | física estadística / Friston 2010 · ⚠ ≠ `F` (combustible) ni `Φ` (potencial) |
| `b` | conducta = **vector de transformación** (output tipo LLM) | `b = 0` = punto fijo · ≠ `k` (aerodinámico) |
| `<s>` / `</s>` | nacimiento / muerte (tokens de inicio / fin) | vida = secuencia entre ambos; objetivo = diferir `</s>` |
| `η` | paso de locomoción | |
| `p_meta` / `e*` | estado-meta de `P` / atractor de `E` (`p*` es, en el paper, el punto fijo: la identidad) | antes `g(p)` y `c(E)`; se separan de `g(v)` (consumo) |
| `λ'` / `μ'` | **identidad** de `P` / **norma** de `E` (conceptos) | rigidez de la autodestilación; *punto fijo / α-equivalencia* (`calculo-lambda.md`) |
| `λ` / `μ` | **autovalor** de `L_E p = λ p` (`L_E` = acción lineal del entorno, [Definición 5][a63e28d0]) y su dual (**caso ideal, raro**) | módulo: <1 absorbe · =1 preserva (filo) · >1 amplifica; no es `λ'` ([Observación 18][e3b30f34]); genérico `L_E p ≠ λ p` → SVD/Jacobiano/Lyapunov |
| `β_P`, `β_E` | tasas de las copias lentas ([§2.2][71c3ff50]) | `τ` es otra cosa: la tasa de la copia lenta del instrumento del [Apéndice J][c0ad7abb] |
| `s` | brecha (distancia a la meta) | |
| `u` / `v` | esfuerzo de la meta / propio | `ṡ = u − v` |
| `r` | tasa de cierre `v − u` | ≠ `R` (regiones), ≠ autonomía `A(v)` |
| `γ` | acoplamiento `du/dv` (**renombrado desde `β`**) | **≠ la `β` de Richardson (fatiga) ni la de Wald (error tipo II)**; `β` queda libre para β-reducción · ⚠ tampoco es la `γ` epidemiológica (SIR/Daley-Kendall, tasa de recuperación, `R₀=β/γ`) en `sources/meme-levistein-complexity.md`/`price-atencion-cultura-doble.md` §D — sin relación algebraica; usar `γ_SIR` si se incorpora |
| `𝓛` | libertad-de-meta `1 − γ` (uno de los dos ejes, no la libertad sin más) | script; ≠ las pérdidas de `[L]` (allí `L_P, L_E`; en el paper, `L_E` es la acción lineal de la [Definición 5][a63e28d0]) |
| `ρ`, `spec(D_xF)` (Jacobiano de estados; `J` sin más es el del juego lento) | radio espectral (máx del módulo de `λ`) / espectro — **nivel operador lineal** (§5) | caso ideal ([Definición 5][a63e28d0]): módulo de `λ` = 1 → identidad preservada; alrededor de una identidad `p*≠0`, sostenerse es `ρ<1` ([Proposición 4][3dcb503c]) |
| `θ_X` / `ḡ` / `J = S_J + A` | regla lenta de `X` / pseudo-gradiente del juego de reglas / **Jacobiano del juego** y sus partes simétrica-antisimétrica (etapa 4, §5; [Apéndice K][c892438e]) | **exponencialmente** estable ⟺ `J` positivo-estable; ciclo exige `A ≠ 0` · ⚠ este `J` (reglas) ≠ el Jacobiano de estados de la [Proposición 3][08e54d89] · ⚠ esta `S_J` (simétrica de `J`) ≠ `S=V·N` (subjetividad, §0); esta `A` (antisimétrica) ≠ `A(v)` (autonomía, fila estática abajo) |
| `α_fast, β_fast, Δ_fast=1−α_fast β_fast, ω=√(2/Δ_fast), κ₀` (antes `a₀, c₀, D`) | pendientes fijas de la capa rápida / discriminante / frecuencia del ciclo / parte real mínima del espectro — **caso lineal-cuadrático ([Proposición 9][fd9648e7], [Apéndice K.9][b08088d1])** | umbral `β_fast−α_fast=2`; período `2π/ω=2π√(Δ_fast/2)` · ⚠ `Δ_fast` ≠ la distancia estática `D` (fila de abajo); `α_fast,β_fast` ≠ `a,c` (coef. de `g(v)`, fila de abajo) — pares ajenos que sólo comparten letra |
| `Λ` | exponente de Lyapunov máximo — **régimen no lineal** (autómatas celulares, §8) | signo de `Λ` ↔ clases de Wolfram; `Λ ≈ 0` = filo del caos (no confundir con `ρ`) |
| `F` / `Φ` | combustible = costo de aprendizaje / energía-potencial compartida | eran ambos `F` en `[L]`/`[P]`; se separan |
| estático: `D, T, g(v), A(v), c, a, k` | distancia, tiempo, consumo, autonomía, coef. ralentí / offset / aerodinámico | autonomía `A(v)` antes `R(v)`; nuestro `k` (aerodinámico) ≠ la `k` de Richardson (coef. de reacción ≡ nuestra `γ`) · ⚠ este `D` (distancia) ≠ el `Δ_fast=1−α_fast β_fast` de la [Proposición 9][fd9648e7]; estos `a,c` ≠ los `α_fast,β_fast` de la [Proposición 9][fd9648e7] (letras compartidas, referentes ajenos) |
| ⚠ `sources/delta-rule-*.md` (no incorporado): `α, β, S_t, D_t` | decaimiento / tasa de aprendizaje / matriz de memoria / precondicionador de OSDN | colisión de letra, no de referente, con cuatro símbolos ya canónicos: `α`≠valencia, `β`≠la reservada para β-reducción (`calculo-lambda.md`), `S_t`≠`S=V·N` ni `S_J`, `D_t`≠`Δ_fast` ni la distancia estática `D`. Si algo de ese material se incorpora, renombrar (p. ej. `α_δ,β_δ`) antes de tocar el cuerpo del paper — no reusar las letras bare |

---

Referencias completas y verificadas: `sources/bibliografia.md`.

<!-- Referencias al paper: las genera analysis/doc_refs.py desde manuscript/result-ids.json; no editar a mano. -->
[0421e09e]: manuscript/paper.md#apéndice-h-puentes-con-la-literatura-externa-propuesta-no-desarrollada "ref:0421e09e-1b1b-4d91-b112-28880ab1477a"
[07d376e4]: manuscript/paper.md#apéndice-n-problemas-abiertos-con-su-prescripción "ref:07d376e4-8cd7-4f27-9100-d4c7a4a0be4f"
[08e54d89]: manuscript/paper.md#42-el-caso-lineal-bilateral-completo "ref:08e54d89-7bb5-4e0b-87e2-66107ff8b84f"
[0a1194e5]: manuscript/paper.md#k14-el-puente-pasos-constantesecuación-diferencial-teorema-de-tracking-y-el-filo-de-hopf-que-queda "ref:0a1194e5-5bf1-45c5-a43f-b08835a1ff8a"
[0bad4188]: manuscript/paper.md#apéndice-n-problemas-abiertos-con-su-prescripción "ref:0bad4188-12cb-48f2-8aa6-846b9d48d965"
[10b692c4]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:10b692c4-9263-4ea6-a089-a0434c30ee46"
[12ecc9d2]: manuscript/paper.md#e1-el-eje-de-destinos "ref:12ecc9d2-c308-49f3-abfa-968ce7335aa2"
[130dc95a]: manuscript/paper.md#k10-cuatro-regímenes-cierran-la-estabilidad-rápida-de-un-jugador-uno-de-naturaleza-distinta-tres-condicionales "ref:130dc95a-5eaa-446b-bd87-9f18659b9f65"
[151f02f4]: manuscript/paper.md#apéndice-h-puentes-con-la-literatura-externa-propuesta-no-desarrollada "ref:151f02f4-57ab-44b7-8605-103e9ca13d5f"
[1724e8f6]: manuscript/paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:1724e8f6-c281-4eb1-96ac-5bb92b9e3eb4"
[187a887c]: manuscript/paper.md#k6-estacionariedad-necesaria-para-nash-no-suficiente "ref:187a887c-180d-49e7-8fdb-640275124ece"
[196f61aa]: manuscript/paper.md#44-las-dos-libertades-no-son-simétricas "ref:196f61aa-1cae-4a97-b660-5b160800d6ec"
[19fa57a4]: manuscript/paper.md#32-la-libertad-no-se-siente-se-mide "ref:19fa57a4-d2bb-4a5a-aa8e-80fd6175f0a2"
[1a842e16]: manuscript/paper.md#4-la-libertad-de-continuación "ref:1a842e16-383c-4b47-bee7-779a7d402282"
[1b6d96db]: manuscript/paper.md#l1-la-valencia-multivector "ref:1b6d96db-1fce-4b8d-adfd-1c2f1c2734dd"
[206afe49]: manuscript/paper.md#k11-la-reina-roja-tampoco-se-siente-se-mide-por-protocolo "ref:206afe49-5094-44db-ae7e-a29cb463f915"
[23ca5e33]: manuscript/paper.md#f3-las-clases-de-wolfram-alineación-heurística "ref:23ca5e33-9ad7-4f87-bccd-3429537c1d69"
[27f4b266]: manuscript/paper.md#apéndice-d-vida-como-secuencia-precisiones-y-empoderamiento "ref:27f4b266-dc72-42cd-ad04-a4c2bc1a56e1"
[2b226741]: manuscript/paper.md#m1-el-acoplamiento "ref:2b226741-5ce0-4cd1-a70a-e5dfb0b4e11b"
[2b5855b6]: manuscript/paper.md#k9-el-caso-lineal-cuadrático-resuelto-por-completo "ref:2b5855b6-ad0b-4353-8827-975f214947e8"
[2e8d8441]: manuscript/paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:2e8d8441-42ff-4aee-bd64-5b577bfb0c8e"
[2f006d85]: manuscript/paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:2f006d85-6e36-4e96-81ea-5a673187e3af"
[2fb61a63]: manuscript/paper.md#k3-régimen-amortiguado-mismo-núcleo-softmax-cableado-tipo-krasnoselskii-mannpagerank "ref:2fb61a63-1682-4307-a040-d245f8845927"
[3308e096]: manuscript/paper.md#apéndice-m-el-acoplamiento-de-clifford-entre-bp-y-be-propuesta "ref:3308e096-9f86-4ca7-9863-5af13b59ed93"
[33acb515]: manuscript/paper.md#f1-el-puente-exacto "ref:33acb515-8c1b-457d-bf3c-630a9b110bb7"
[35364ed1]: manuscript/paper.md#32-la-libertad-no-se-siente-se-mide "ref:35364ed1-13ac-413e-abb4-b55e4dc26f5a"
[3586c6d5]: manuscript/paper.md#k4-el-sistema-a-dos-escalas "ref:3586c6d5-f2eb-41d6-a692-d54c464b5b0c"
[35871d6b]: manuscript/paper.md#42-el-caso-lineal-bilateral-completo "ref:35871d6b-82cf-4460-9e81-e050cfc4eb51"
[35dbd699]: manuscript/paper.md#21-el-campo-y-la-conducta "ref:35dbd699-649e-49cc-9e73-bf265112f2d8"
[3627369e]: manuscript/paper.md#f4-existencia-de-regla-no-es-alcanzabilidad "ref:3627369e-ebb1-4a9f-aae7-4f51e084ed03"
[3659414d]: manuscript/paper.md#f5-irreducibilidad-cuatro-anclas-distintas "ref:3659414d-94da-4acd-8573-96c8662c0b18"
[3afef2fc]: manuscript/paper.md#apéndice-c-tres-lecturas-de-la-misma-computación "ref:3afef2fc-0b83-46b4-9a8c-6f1daec27b07"
[3dcb503c]: manuscript/paper.md#43-el-criterio-general-linealizado-con-sus-límites "ref:3dcb503c-93d8-4dbb-95cf-871040121ebf"
[45613028]: manuscript/paper.md#61-contribuciones-frente-a-la-literatura "ref:45613028-db02-4781-aa67-5769f9ceac3e"
[46027b36]: manuscript/paper.md#f6-el-puente-verificado-una-instancia-numérica-completa "ref:46027b36-5c2d-4296-a9e7-24d62fa085bc"
[4764bcb5]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:4764bcb5-6313-49fe-8d8e-7205c2aed010"
[492e28a6]: manuscript/paper.md#46-la-instancia-softmax-leída "ref:492e28a6-c2ba-49ea-8110-9f4a94250178"
[4a57d885]: manuscript/paper.md#k6-estacionariedad-necesaria-para-nash-no-suficiente "ref:4a57d885-f1c2-431a-bee0-4619970f141a"
[4acf3771]: manuscript/paper.md#23-un-caso-trabajado-conway-y-las-máquinas-celulares "ref:4acf3771-9b2c-449f-bbc1-9f7b64d5dc70"
[4b07ec5c]: manuscript/paper.md#b5-qué-reemplaza-a-lambda-cuando-un-autovalor-real-no-basta "ref:4b07ec5c-e9ee-4b60-aea4-33aa18e942ca"
[4b1f7844]: manuscript/paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:4b1f7844-c6a8-4250-b496-4c4e29ea34e4"
[4cc3f233]: manuscript/paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:4cc3f233-fedc-4cde-8247-31c484c1f32f"
[55fe1f04]: manuscript/paper.md#b3-cuatro-umbrales-una-frontera "ref:55fe1f04-dd58-4179-9b82-619fc990ccf5"
[63d1f692]: manuscript/paper.md#l4-robustez-incondicional-para-reglas-afines "ref:63d1f692-786f-4cd6-8873-cb2f79a4a405"
[66866ab6]: manuscript/paper.md#m4-instancia-en-autómatas-celulares-regla-compartida-vs-reglas-distintas "ref:66866ab6-ceb8-45eb-bd57-c08915e858ba"
[66f7e1ad]: manuscript/paper.md#21-el-campo-y-la-conducta "ref:66f7e1ad-36b7-4dce-a70b-c32e2e96a7a8"
[681b8a02]: manuscript/paper.md#l4-robustez-incondicional-para-reglas-afines "ref:681b8a02-2594-4f0e-8d5b-c8ba59ca020c"
[69fbb3fb]: manuscript/paper.md#k6-estacionariedad-necesaria-para-nash-no-suficiente "ref:69fbb3fb-cc81-4333-929c-30c5101cbbc6"
[6a944442]: manuscript/paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:6a944442-c4ce-488f-9b12-f76cfeafdad0"
[6b9fb453]: manuscript/paper.md#apéndice-n-problemas-abiertos-con-su-prescripción "ref:6b9fb453-3eba-4c65-b6a2-01f4ed0d9f0e"
[6ce8a7df]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:6ce8a7df-d279-4db5-b3cf-83ab7ade122b"
[6e5dc71d]: manuscript/paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:6e5dc71d-f2bd-46be-93c4-9b933466d7ec"
[6eccdce2]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:6eccdce2-387c-42bc-9aec-b4b8877872db"
[71586fe0]: manuscript/paper.md#k1-el-juego-lento-sobre-f-congelado-o-con-una-hoja-y-el-cruce-de-hopf-con-l_1-sin-calcular "ref:71586fe0-d00b-4ddf-b708-beeb70010abd"
[71c3ff50]: manuscript/paper.md#22-dos-jugadores-el-juego-acoplado "ref:71c3ff50-b662-4b20-a910-4687d21959e8"
[72ffb0d2]: manuscript/paper.md#apéndice-c-tres-lecturas-de-la-misma-computación "ref:72ffb0d2-8613-4d57-9670-4af74d7978ab"
[73652025]: manuscript/paper.md#k4-el-sistema-a-dos-escalas "ref:73652025-8216-4bfd-9cf7-0251504aa2e9"
[75e7e57d]: manuscript/paper.md#b5-qué-reemplaza-a-lambda-cuando-un-autovalor-real-no-basta "ref:75e7e57d-9b38-4f70-b92f-087feb409e38"
[78a3e7a6]: manuscript/paper.md#k8-cooperativo-y-adversarial-j--s_j--a-y-la-reina-roja-rotacional "ref:78a3e7a6-a40a-4aa2-9fe9-3eea127c6366"
[7b816721]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:7b816721-32c2-4ac6-94dc-67faec17a4ed"
[813c0cf1]: manuscript/paper.md#k11-la-reina-roja-tampoco-se-siente-se-mide-por-protocolo "ref:813c0cf1-fba7-4044-809b-65eec9502e7d"
[8a3810b0]: manuscript/paper.md#k8-cooperativo-y-adversarial-j--s_j--a-y-la-reina-roja-rotacional "ref:8a3810b0-a262-4418-a4f8-c3c6837f042e"
[932ae7c9]: manuscript/paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:932ae7c9-744f-488e-b42d-017742047896"
[94515021]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:94515021-7317-489f-bbd1-74fcf3ff9438"
[999d5d64]: manuscript/paper.md#44-las-dos-libertades-no-son-simétricas "ref:999d5d64-f2ce-4299-82e2-26af2d1a737f"
[9c73d081]: manuscript/paper.md#m4-instancia-en-autómatas-celulares-regla-compartida-vs-reglas-distintas "ref:9c73d081-b0a0-454b-9b1b-6ab606507d86"
[a00a795b]: manuscript/paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:a00a795b-5c76-46e8-8dcd-c573d6afe587"
[a63e28d0]: manuscript/paper.md#41-el-caso-ideal "ref:a63e28d0-0f17-4805-8dc2-1264b499e795"
[a6c36731]: manuscript/paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:a6c36731-9442-42b9-accb-18a347274c1b"
[a70017fb]: manuscript/paper.md#k23-observación-7-criterio-exacto-de-la-estabilidad-rápida-para-r2 "ref:a70017fb-2606-492f-b10f-d177f67889bc"
[ab92906d]: manuscript/paper.md#apéndice-c-tres-lecturas-de-la-misma-computación "ref:ab92906d-5b40-408a-b2e0-c4d40190b7fa"
[ab937ad4]: manuscript/paper.md#k11-la-reina-roja-tampoco-se-siente-se-mide-por-protocolo "ref:ab937ad4-2858-4607-bfee-fe57377d74ea"
[af2214e8]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:af2214e8-c4b4-404a-845c-4f97227bc3c0"
[b08088d1]: manuscript/paper.md#k9-el-caso-lineal-cuadrático-resuelto-por-completo "ref:b08088d1-4d2d-4a3b-ab91-8ff7811608bb"
[b207168f]: manuscript/paper.md#32-la-libertad-no-se-siente-se-mide "ref:b207168f-0c50-49be-9ff5-405ed65f722b"
[b425b9a3]: manuscript/paper.md#m2-estructura-elemental "ref:b425b9a3-cea7-4785-894e-04899b7e6c6d"
[b4d563a4]: manuscript/paper.md#23-un-caso-trabajado-conway-y-las-máquinas-celulares "ref:b4d563a4-f4b6-4e96-a42d-92019cee816d"
[b6bb104b]: manuscript/paper.md#o1-cobertura-de-verificación-mecánica-coq "ref:b6bb104b-d67c-4610-8e8c-160c254100ff"
[b99e3869]: manuscript/paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:b99e3869-09ce-4f8d-ba3b-529d945548de"
[be4dfbf1]: manuscript/paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:be4dfbf1-86c1-4624-a84b-5ae31f88e44c"
[bfb70924]: manuscript/paper.md#apéndice-n-problemas-abiertos-con-su-prescripción "ref:bfb70924-4d5c-41db-81ad-c1757f846070"
[c0a27da0]: manuscript/paper.md#k12-una-función-dos-escalas-tres-fallos "ref:c0a27da0-fb2e-43d7-a842-7c6a9484b984"
[c0ad7abb]: manuscript/paper.md#apéndice-j-la-instancia-softmax-leída--metodología-y-barrido-completo "ref:c0ad7abb-8ca3-4674-92cc-32427243d0a3"
[c619d486]: manuscript/paper.md#apéndice-b-lambda-rho-y-los-límites-de-la-linealización "ref:c619d486-e34b-46c7-a0f2-6c39104510a3"
[c875b005]: manuscript/paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:c875b005-c80f-447e-af11-9aa3e63306be"
[c892438e]: manuscript/paper.md#apéndice-k-el-juego-lento-de-las-reglas-teorema-1-y-su-caracterización "ref:c892438e-ab8d-4848-8727-b074e75748be"
[c8ccb8bd]: manuscript/paper.md#apéndice-n-problemas-abiertos-con-su-prescripción "ref:c8ccb8bd-bf4e-441d-8e03-260b16e452a7"
[c9584388]: manuscript/paper.md#k8-cooperativo-y-adversarial-j--s_j--a-y-la-reina-roja-rotacional "ref:c9584388-d749-46b2-a52a-c555a343c00b"
[cffa5935]: manuscript/paper.md#apéndice-l-el-bivector-de-la-valencia-al-juego-de-reglas "ref:cffa5935-21b0-432b-b69d-1b68d2b5ebc8"
[d0a88d1b]: manuscript/paper.md#k4-el-sistema-a-dos-escalas "ref:d0a88d1b-5c52-4c70-b577-fc86a567357f"
[d292d175]: manuscript/paper.md#l4-robustez-incondicional-para-reglas-afines "ref:d292d175-a6bb-4ecc-ab39-a7f30478fd47"
[d3826d50]: manuscript/paper.md#31-persecución-y-acoplamiento "ref:d3826d50-5363-4b67-8da6-008ff5eee5ce"
[d3eedbcc]: manuscript/paper.md#k7-el-teorema-de-estabilidad-local "ref:d3eedbcc-131e-4d62-8af1-cc5caa667c09"
[d3f44503]: manuscript/paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:d3f44503-e8a3-4e51-82aa-44daca37d41d"
[d69b169c]: manuscript/paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:d69b169c-9f5c-4d56-9a0a-14b19b4c7e3a"
[dff0584a]: manuscript/paper.md#e4-el-eje-de-interacción-y-la-lectura-del-proyecto "ref:dff0584a-5860-4c31-bee7-d30c4bce551f"
[e03985d1]: manuscript/paper.md#m3-lecturas-candidatas--conjetura-no-resultado "ref:e03985d1-b875-43fb-8e0e-60648cb9e5a2"
[e2d1392b]: manuscript/paper.md#5-alcance-limitaciones-y-problemas-abiertos "ref:e2d1392b-3925-4686-b533-e54eed710af3"
[e3b30f34]: manuscript/paper.md#k4-el-sistema-a-dos-escalas "ref:e3b30f34-da5e-4bfd-bcf8-5529f4fd118b"
[e5ffe6cd]: manuscript/paper.md#k4-el-sistema-a-dos-escalas "ref:e5ffe6cd-34ae-4816-ae10-96d581d88ff8"
[e6b97a10]: manuscript/paper.md#e1-el-eje-de-destinos "ref:e6b97a10-1dbd-4782-931c-105661bbea16"
[e6c74be4]: manuscript/paper.md#apéndice-o-verificación-mecánica-resultado-por-resultado "ref:e6c74be4-df72-4f92-848f-f2a48ded379f"
[e7bedece]: manuscript/paper.md#k4-el-sistema-a-dos-escalas "ref:e7bedece-25c1-477d-af1c-c6d3f7a69a99"
[e8c0507c]: manuscript/paper.md#apéndice-e-la-clasificación-teoría-independiente "ref:e8c0507c-68e5-4c6c-91e6-506667d0cc5c"
[e9a1230b]: manuscript/paper.md#42-el-caso-lineal-bilateral-completo "ref:e9a1230b-872b-448b-bea4-d8dacf18720e"
[ec1be526]: manuscript/paper.md#m3-lecturas-candidatas--conjetura-no-resultado "ref:ec1be526-74d1-4ff9-80b1-dc6455bedf4d"
[ecba2324]: manuscript/paper.md#31-persecución-y-acoplamiento "ref:ecba2324-fd38-45c6-b2a8-36f6a53ed2d0"
[f642847a]: manuscript/paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:f642847a-f06b-420c-9f9a-ce45ff377422"
[f70f4550]: manuscript/paper.md#apéndice-f-ejemplo-trabajado-autómatas-celulares-y-atención-a-temperatura-cero "ref:f70f4550-1d54-4342-88d8-60c0ed1937bd"
[f89d6e5e]: manuscript/paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:f89d6e5e-403f-47da-b7c0-df343d4ccde9"
[fd9648e7]: manuscript/paper.md#k9-el-caso-lineal-cuadrático-resuelto-por-completo "ref:fd9648e7-6f62-40a1-921b-3c7b501027ff"
