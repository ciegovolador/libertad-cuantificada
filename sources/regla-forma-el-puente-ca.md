src: síntesis (sesión de diseño)
title: El puente CA↔(V·N)/C — la regla es S, la forma es C
o/: Claude Code

# El puente: la regla es `S`, la forma es `C`

Nota **intermedia**. Cierra el eslabón que faltaba entre la conducta `(V·N)/C` (§0–§2 de
`../NUCLEO.md`) y los autómatas celulares (§8; `automatas-celulares.md`): no como analogía
visual —esa era la lectura t-SNE, retirada— sino como **identidad de mecanismo**. Notación
canónica de `../NUCLEO.md`.

---

## 1. La tesis en una línea

Para cada jugador `X ∈ {P, E}`, en un autómata celular:

| núcleo | autómata celular | qué es |
|---|---|---|
| **subjetividad `S_X` (`= V·N`)** | la **regla** `φ_X` (p. ej. la 110) | cómo `X` valora cada condición y qué produce; **lo que `X` es y lo que quiere** |
| **condiciones `C_X`** | la **forma** (patrón): glider, bloque, cañón (GGG), tablero limpio | la configuración material presente; **lo que `X` es ahora** |
| **conducta `b_X = (V·N)/C`** | aplicar la regla a la forma | la transformación por paso (§2) |

La regla es el numerador subjetivo `S`; la forma es el denominador material `C`. Un
**still-life que "quiere" volverse glider** es un `S/C`: su regla/valuación (`S = V·N`)
apunta a una forma-meta —el glider— desde la forma que hoy tiene (`C`). El tablero (el
"dashboard", `E`) tiene **su propia** regla y **su propia** forma (limpio, otros patrones,
otras personas), e impone su `S/C` sobre las celdas compartidas.

## 2. El puente: un AC es `(V·N)/C` a temperatura cero (bajo codificación one-hot)

Codifiquemos la regla local de un AC elemental (8 vecindarios) como un **codebook con claves
one-hot**: cada vecindario posible es una condición-clave `C_i` (`i = 1..8`) **ortonormal**,
de modo que `⟨N, C_i⟩ = δ_{i,i*}` (sin empates), y su salida es el valor
`V_i = φ(vecindario_i)` —la tabla de la regla es exactamente `V` **indexada por las
condiciones**—. La consulta `N` es el vecindario presente. Con temperatura `T`:

$$b \;=\; \frac{V\cdot N}{C} \;=\; \sum_i \operatorname{softmax}\!\big(\langle N, C_i\rangle/T\big)_i\, V_i
\;\xrightarrow[\;T \to 0\;]{}\; V_{i^\star}, \quad i^\star = \arg\max_i \langle N, C_i\rangle,$$

porque a **temperatura cero** el softmax colapsa a un `argmax` (one-hot): una **búsqueda
dura** que devuelve la salida del vecindario que coincide. `T` es la temperatura (el
transformer usa `T=√d`; el AC es su **límite frío** `T→0` — no confundir con `d→0`).

⊢ **Qué se demuestra, y qué no.** Bajo esa codificación, la atención dura **es** una búsqueda
en la tabla de la regla: un **diccionario**. Es una identidad **construida** y exacta —no una
analogía suelta— pero **modesta**: atención con claves ortonormales + tabla de valores =
*lookup*. Lo sustantivo es el **encuadre** —`(V·N)/C` es una regla de AC **blanda** y
Conway–Wolfram su **rincón frío** (`H(w)→0`, conducta máximamente enfocada; misma lectura
térmica del Apéndice C)—, no un teorema profundo. ≈ Y es sólo sobre el **mecanismo** (aplicar
la regla): la alineación de las **cuatro clases** de Wolfram con los regímenes por el signo de
`Λ` sigue siendo **heurística** (`automatas-celulares.md` §3).

⚠ Dos precisiones que la identidad necesita. (i) En el AC la regla **reemplaza** el estado
(`p_{t+1}=b`, sin residual); la conexión residual `p_{t+1}=p_t+η b` (§0) **no** es su versión suave:
son dos cableados de la misma lectura `b(T)`, con puntos fijos distintos (`b=p` y `b=0`). El que sí contiene
al reemplazo es el amortiguado `p_{t+1}=p_t+α(b_t−p_t)` en `α=1` (paper, Apéndice K.3); corregido 2026-10-30.
(ii) Con una codificación de vecindarios **no** ortonormal (p. ej. binaria cruda) el `argmax`
no recupera la regla (hay empates): la identidad **depende** de la codificación one-hot.

## 3. Las cuatro etapas: dos ejes de la regla

Las cuatro etapas no son una escalera lineal sino el producto de **dos ejes** de la regla
`S`:

- **fija ↔ dinámica** — ¿la regla es **constante** en el tiempo o **cambia**?
- **sincronizada ↔ no** — ¿`P` y `E` **comparten** la regla (en fase) o **cada uno la suya**?

| | **sincronizada** (compartida) | **no sincronizada** (cada quien la suya) |
|---|---|---|
| **fija** | **1 · Conway.** Regla única y constante. `E p = λ p` (still-life, oscilador) es el **caso especial estacionario**; gliders, cañón (GGG) y muerte son las **formas móviles** bajo esa misma regla. | **2 · dos autómatas.** Reglas **distintas pero constantes**: dos AC estáticos que interactúan; el acoplamiento `γ` aparece en la **interfaz**. |
| **dinámica** | **3 · transición de fase.** Regla compartida que **cambia en fase** (Wolfram/Langton, el barrido `λ_L`): cambio **exógeno**, un dial global. Reencuadra a Wolfram. | **4 · dinámica real.** Reglas **distintas que cambian**, sin sincronía: la **atención mutua** reescribe cada regla. *Messy*. **La aportación.** |

Sea `φ_X` la regla de `X` (su `S`) y `p_t` la forma de `P` (su `C`). De menos a más:

### Etapa 1 — regla fija y compartida (Conway); `E p = λ p` es su caso estacionario

`P` y `E` comparten **una sola regla constante** (la física del tablero). Aquí la libertad
está en la **forma**, no en la regla. El caso **estacionario** es `E p = λ p`: `P` es un
**autovector** del mapa efectivo —**still-life** (`p_{t+1}=p_t`, `b→0`, `λ=1`) u **oscilador**
(`λ^k=1`)—, la forma **se mantiene**; es el ideal de la Definición 5, continuación
trivialmente máxima. Las **formas móviles** viven en la misma etapa: **glider** (`Φ^k(p)=T·p`,
un **punto fijo relativo** bajo la traslación `T` —no un autovector en sentido estricto: un
glider carece de invariancia traslacional; "preserva su forma mientras viaja" es exacto,
"`|λ|=1`" es imagen—), **cañón GGG** (`p` crece: juego infinito, difiere `</s>`; ⚠ crece la
**población/soporte**, no es inestabilidad dinámica), **muerte** (extinción, `</s>`). Un
still-life que "**quiere**" ser glider es un salto **dentro** de la etapa: misma regla, otra
forma-meta (`N` apunta al glider). `S` fija y compartida; `C` estacionaria o móvil.

### Etapa 2 — reglas fijas pero **distintas** (no sincronizadas)

`φ_P ≠ φ_E`, ambas **constantes**: dos autómatas estáticos que comparten tablero. En la
**interfaz**, donde las dos reglas chocan, **emerge el acoplamiento `γ`** —la reacción de una
regla a la forma que la otra produce—. Es un AC **heterogéneo / multi-agente** (extensión de
Conway). Lo nuevo respecto de la etapa 1 no es el movimiento de la forma sino que **ya no hay
una sola física**: hay dos, y su relación es el germen de la libertad-de-meta. Reglas fijas;
lo que varía es la forma de cada uno bajo la regla del otro.

### Etapa 3 — regla compartida que **cambia en fase** (transición sincronizada)

Ahora la regla **cambia en el tiempo**, pero **compartida y en fase**: `P` y `E` se mueven
juntos a una regla nueva. Es el **caso de juguete limpio** —limpio *porque* es sincronizado:
sin diferencial entre jugadores—. **Reencuadra a Wolfram/Langton**: barrer el espacio de
reglas (el `λ_L` de Langton, orden→caos por **transición de fase**) es una **única regla de
tablero** que cambia para todos a la vez. Cambio de regla **exógeno**, un dial global; el
puente entre lo fijo (1–2) y lo verdaderamente dinámico (4). ⚠ El `λ_L` de Langton no es
nuestra `λ'` (`automatas-celulares.md` §4).

### Etapa 4 — reglas **distintas que cambian**, sin sincronía: la dinámica real (atención mutua)

Se relajan **los dos** ejes a la vez: la regla cambia **y** no es compartida. Cada `P` y cada
`E` tiene su **propia** regla, cambiando por su cuenta, sin la sincronía que hacía limpia la
etapa 3. Es la **dinámica desprolija** —*messy*— y **la aportación de este trabajo**. ¿Qué la
gobierna? La **atención mutua**: cada jugador atiende al otro, y ese atenderse **reescribe su
propia regla** paso a paso. Dos capas:

- **Capa rápida — la forma.** Las variaciones de las **condiciones `C`** y las conductas son
  los **pasos discretos**, el vector `b = (V·N)/C` (la regla **aplicada**): ruta de **acción**
  (§0), tokens / contexto.
- **Capa lenta — la regla.** Sobre esos pasos, la atención mutua mueve `S` —ruta de
  **percepción** (§0): parámetros / pesos, el aprendizaje que la cultura imprime (`μ'` como
  priors; la auto-destilación mueve el *teacher*)—.

Por eso la atención tiene **dos papeles**: aplicar una regla fija es atención **dura** (`T→0`,
el argmax de las etapas 1–2); **actualizar** la regla es atención **blanda y mutua**
(temperatura finita, etapa 4). La etapa 3 es el intermedio: variación de regla, pero
**exógena y sincronizada**, no la atención mutua **endógena** del 4. El `(V·N)/C` sobre el que
se construye el paper es, en el fondo, esa atención blanda: **el motor de la variación de
regla**; el autómata clásico es su sombra congelada.

⚠ Frontera abierta: una teoría **completa** de la etapa 4 (convergencia y estabilidad del
meta-mapa que actualiza `S`) rompe la hipótesis de sistema autónomo y queda por desarrollar.
Lo que este trabajo fija es el **mecanismo** —la atención mutua actualiza la regla—, no una
teoría cerrada de su dinámica.

## 4. Las dos libertades sobre los dos ejes

⚠ **Aviso: "continuación" tiene dos niveles** que el paper (§4, `NUCLEO.md §0`) unifica en el
caso ideal `E p = λ p` pero que **en general se separan**:
- **continuación-de-forma** (rápida, `C`): ¿persiste la **forma** bajo la regla? Es la
  estabilidad del mapa rápido (`|λ|=1` en el caso lineal / `Λ=0`; Prop. 4).
- **continuación-de-identidad** (lenta, `S`): ¿persiste la **regla/identidad** sin disolverse
  en la del otro? Es la **ruta de percepción** —defender `λ'` (paper §4)—.
En el autovector coinciden (la forma *es* la identidad, `P` es un modo de `E`); fuera de él,
una forma puede persistir mientras la regla cambia, o al revés. `NUCLEO.md §0` nombra `|λ|`
para la segunda; aquí se distinguen para no colapsarlas.

- **Continuación-de-forma** vive en la **etapa 1** (forma bajo regla fija): still-life y glider
  la logran; muerte y explosión no.
- **Libertad-de-meta** (`1−γ`) mide la reacción `u(v)` del otro al propio esfuerzo. ⚠ **El
  acoplamiento `γ` existe ya con una regla compartida** (en Conway `E` reacciona a `P` por la
  única regla; la persecución escalar de §3 del paper lo formaliza). Lo que cambian los ejes
  no es *si* hay `γ` sino su **carácter**: con reglas distintas (etapa 2) la reacción es
  **asimétrica**; con reglas que cambian (etapa 4), **viva** (la regla del otro se mueve
  mientras reacciona).
- **Percepción = continuación-de-identidad** —reescribir/defender la propia regla— vive en la
  **etapa 4** (dinámica): la libertad más profunda, la que la atención mutua hace posible.
- La **etapa 3** (sincronizada) no tiene aún diferencial de libertad entre jugadores —van en
  fase—: cambia el **régimen** en bloque (las clases de Wolfram), no el juego entre `P` y `E`.

## 5. Hacia la etapa 4: el mapa de actualización de `S` (dos escalas de tiempo)

La etapa 4 se deja escribir como un sistema de **dos escalas de tiempo** —lo que las "dos
capas" ya insinuaban—:

- **Rápida (formas, con `S` fija por un instante).** Las formas evolucionan por el juego
  acoplado de §2 del paper: `p_{t+1} = (1−λ')p_t + λ'\,p'_t + η\,b^P_t`, y su simétrica para
  `E`, con `b^P = (V·N)/C` —la regla **aplicada**—. Paso `η`.
- **Lenta (reglas).** Cada jugador **reescribe su propia regla** minimizando su **energía
  libre** `𝓕_X` (sorpresa; ruta de percepción, §0 y Apéndice C del paper):
  $$S_X \;\leftarrow\; S_X \,-\, η_s\,\nabla_{S_X}\,𝓕_X, \qquad η_s \ll η.$$
  El acoplamiento es que `𝓕_P` depende de lo que hace `E` y viceversa: los gradientes **se
  acoplan** —"atención mutua" nombra ese acoplamiento (el gradiente fluye por la atención de
  la capa rápida), **no** una segunda operación de atención—.

⚠ **La etapa 4 vive en el régimen blando.** `S_X` son las matrices de proyección continuas
`(W_q, W_k, W_v)` —la regla **blanda**, temperatura finita—: sólo ahí existe `∇_{S_X}𝓕_X`. **No
hay gradiente sobre las 256 reglas discretas.** El AC duro (§2, `T→0`) es la **sombra
congelada** de este flujo; "descenso en el espacio de reglas" y "equilibrio en reglas" son
afirmaciones sobre la regla **continua**, no sobre la tabla discreta.

**Qué se lee de esta forma** (estatus actualizado 2026-07-05; el desarrollo está en el
paper §4.5):

- ⊢ **Puntos estacionarios del flujo lento** = `∇_{S_X}𝓕_X = 0` para ambos, evaluado en el
  equilibrio rápido. Es condición de **primer orden**, necesaria para un **Nash miope** y no
  suficiente (segundo orden: cada Hessiano propio ≻ 0; Ratliff–Burden–Sastry 2016). Ahora
  **Proposición 6** del paper — con el aviso de que el gradiente es **miope** (estado
  congelado), no el gradiente total a través de `x*(θ)`.
- ⊢ **Las etapas 1 y 3 son casos degenerados de este flujo.** Etapa 1 = punto estacionario
  **simétrico** con `S_P = S_E` inmóvil; etapa 3 = las dos reglas moviéndose **juntas** por una
  trayectoria compartida (el dial `λ_L`). Etapa 4 = el juego lento general. (Inmediato por
  construcción.)
- ⊢/~ **"Reina Roja a nivel de regla": de analogía a enunciado.** El umbral no es un escalar
  `γ` un piso más arriba: es el **eje imaginario**. `θ*` estable ⟺ el Jacobiano del juego
  `J = Dḡ(θ*)` es **positivo-estable**; la falla **rotacional** (`Re λ ≤ 0` con `Im λ ≠ 0`)
  es la Reina Roja de reglas, **exige** parte antisimétrica `A ≠ 0` (Bendixson) y está
  **exhibida** en forma cerrada (umbral `c₀ − a₀ = 2` del caso LQ). Paper §4.5, Teorema 1,
  Definición 9, Proposiciones 7–8. Sigue ~ lo global (ciclos límite, caos).

⚠ **Frontera, actualizada (2026-07-05).** La **teoría local** de estos equilibrios está en el
paper §4.5: separación de escalas por Borkar 1997/2008 (**importada**, pasos decrecientes),
criterio exacto de estabilidad local, y el caso LQ resuelto. Queda **por desarrollar**: pasos
constantes, la verificación de la estabilidad rápida/la acotación casi segura para la instancia softmax, y la dinámica lenta
global (`bibliografia.md` §19; paper §4.5.7 y §7).

## 6. Alcance y corpus

- **El aporte es la etapa 4** (atención mutua = motor de la variación de regla asincrónica).
  La etapa 3 **reencuadra** a Wolfram/Langton (transición de fase sincronizada); las etapas
  1–2 son el sustrato de regla fija (Definición 5 y §4; §6; Proposiciones 3–4).
- **Frontera declarada:** la teoría **local** de la etapa 4 está en el paper §4.5 (Teorema 1,
  Proposiciones 6–8); lo que falta (la estabilidad rápida para la instancia softmax libre, dinámica global) →
  paper §5. Pasos constantes ya no está en esta lista (paper Apéndice K.14, 2026-08-08).
- **Estado:** **llevado al paper** (2026-07-05, §4.5): el mapa de actualización de `S` por
  atención mutua, formalizado como juego de gradientes a dos escalas, con resultado local.
- **Impacto ya aplicado:** `NUCLEO.md` §5 (bullets etapa 4) y §8 (fila `S`=regla / `C`=forma,
  límite `T→0`, reglas iguales vs distintas) y `manuscript/paper.md` §4.5 (teorema local) y
  §6 (el puente **exacto** a temperatura cero).
- **Relación con las fuentes:** extiende `automatas-celulares.md` (regla única → los dos ejes)
  y concreta `caso-autovector-y-general.md` (doble atención = la atención mutua de la etapa 4).

Fuentes: Conway/Gardner 1970; Wolfram 1984, 2002; Vaswani 2017 (atención); la lectura
térmica de `formula-sc-transformers.md` §2b y paper Apéndice C. Ver `bibliografia.md`.
