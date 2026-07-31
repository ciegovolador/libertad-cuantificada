src: síntesis (pasada creativa + filtro riguroso)
title: Cómo cambia la subjetividad S — la red de S, la ecuación de Price y las tres escalas de tiempo
o/: Claude Code, 2026-07-30

# Cómo cambia `S`: dinámica de la subjetividad y la red de `S`

Cierra el ítem **"red de `S` (trabajo futuro)"** marcado abierto en cuatro lugares
(`NUCLEO.md §10`, `ciencias-sociales-computacionales.md §4`, `algebra-clifford.md §91`,
`complejidad-combinatoria.md §6`), y responde el pedido explícito del usuario: **explicar,
a nivel académico, cómo cambia la subjetividad `S`** —no citarla como fórmula estática
recalculada cada paso, no tomar prestado vocabulario de complejidad económica o Levenshtein
como decoración—.

Objeto de estudio (literal, Definición 1/2 del paper, sin memoria):
$N=W_qp$, $C_i=W_ke_i$, $V_i=W_ve_i$, $\alpha_i=\langle N,C_i\rangle$,
$w_i=\exp(\alpha_i/T)/Z$, $b=\sum_iw_iV_i$ (Observación 1), y la subjetividad
$S:=\sum_i\exp(\alpha_i/T)V_i\in\mathbb R^d$ (Definición 2, el numerador sin normalizar),
de modo que $S=Z\,b$.

---

## 0. Resultado en una línea

`S` **no** tiene una dinámica propia nueva que haya que inventar: cambia por **una sola
identidad exacta** —la descomposición de Price/Abel de la conducta— cuyos dos términos ya
están, cada uno, con nombre y estatus en el paper. Todo el cambio de `S` a las dos escalas
de tiempo que el paper desarrolla (rápida §3–4, lenta §4.5) es **puro término de
selección** (realocación de atención sobre un repertorio de valores **fijo**); el segundo
término —cambio del repertorio de valores mismo— es **idénticamente cero** salvo bajo un
tercer mecanismo que el paper trata como trasfondo fijo: la inserción de base (*basis-insert*).
La "red de `S`" resulta ser un **esqueleto métrico fijo** sobre el que fluye una **medida de
atención**; sólo el *basis-insert* mueve el esqueleto, y ese es exactamente el terreno de la
complejidad económica (H.8/H.10).

De las cinco familias candidatas —Price/memética, complejidad económica, Levenshtein, BERT,
GANs—, **Price lidera** (ya es teorema mecanizado en Coq y sin aplicar), la complejidad
económica sobrevive **sólo** en el término de mutación, y **Levenshtein, BERT y GANs se
descartan** por razón de tipos, no por falta de desarrollo.

**Corrección de encuadre (2026-07-30, a pedido del usuario): la solución es discreta, no
continua — y la ruta discreta es la más nativa del marco.** El borrador original ancló la
respuesta en una **sombra continua** (`ẋ`, fluctuación-disipación). Es innecesario y menos
fiel: (1) la dinámica del paper ya es **discreta** (`p_{t+1}=p_t+\eta b_t`,
`θ_{k+1}=θ_k-\eta_s g`); (2) la identidad de Price/Abel que estructura todo es **exacta y
discreta** (`Δb=b_{t+1}-b_t`, sumación por partes, sin límite al continuo) — el paso
`ΔN_t=\eta W_q b_t` es **exacto**, no una linealización; (3) el objeto más profundo del
marco, el límite `T→0`, vuelve el cambio de `S` un **evento combinatorio**: el autómata
celular / argmax (§8, Apéndice F, Proposición 14). La ruta discreta se desarrolla en la
**§2b** y es, si acaso, **primaria**; la lectura continua queda como su primer orden a `T`
finito. Ver §2b, §3 y el borrador **4.C**.

---

## 1. Pasada creativa (candidatos, antes de filtrar)

Generados libremente los mecanismos de "cómo cambia `S`", per el pedido:

- **(a) `S` cambia porque el alfabeto `A` (las regiones `{e_i}`) cambia** — *basis-insert*,
  distinto del *sequence-insert* de Levenshtein/H.9 (`delta-rule-sequence-layers.md`, nota de
  alcance; `delta-rule-review-log.md §20`).
- **(b) `S` cambia porque `W_v` (luego cada `V_a`) lo actualiza el juego lento.**
- **(c) `S` cambia porque `N=W_qp` cambia al moverse `p`** (dinámica **rápida**, ya un
  sistema dinámico completo `p_{t+1}=p_t+\eta b_t`).
- **(d) red de `S` genuina**: `{V_a}` como nodos, aristas `c(a,b)=\|V_a-V_b\|` (¡el
  Addendum a H.9 ya define exactamente esa función de costo!); ¿qué cantidad de ciencia de
  redes cambia al agregar/quitar/repesar tokens?
- **(e) lectura de complejidad económica**: la "complejidad de `S`" no como número fijo sino
  creciendo/decreciendo según cambia el repertorio combinatorio de perfiles de valor
  (espejo de cómo el ECI de un país se mueve al cambiar su set de capacidades).
- **(f) memética / ecuación de Price** — `Δz̄ = Cov(w_i,z_i) + E(w_iΔz_i)`, descomposición
  del cambio de un rasgo promedio poblacional en selección + transmisión. Es *la* forma
  exacta de la pregunta.
- **(g) BERT / embeddings contextuales** — `V`/`N` no como *lookup* fijo sino recomputado
  del contexto cada paso.
- **(h) GANs** — la descomposición potencial/rotacional `J=S_J+A` (Bendixson) = dinámica de
  entrenamiento de GAN (Balduzzi 2018, Dirac-GAN/Mescheder 2018).

---

## 2. Filtro riguroso, candidato por candidato

### 2.1 (f) Price/memética — **SOBREVIVE y LIDERA. Ya es teorema mecanizado, sin aplicar.**

`sources/price-atencion-cultura-doble.md` ya desarrolló esto con rigor y Coq
(`coq/theories/PriceAttention.v`, **0 admits**), y **no está aplicado a `paper.md`**. Es el
candidato más fuerte, por lejos, y no hay que construirlo de cero.

**Sincrónico (Lema A, teorema exacto, tres líneas, Coq-verificado):**
$$b=\bar V+R\cdot\mathrm{Cov}(w,V),\qquad \bar V:=\tfrac1R\sum_iV_i,$$
la conducta es la media uniforme de los valores más `R` veces la covarianza peso–valor —
**el término de selección de Price aplicado literalmente** a la atención en un instante
(`Cov` con convención de Price: promedio no ponderado sobre las `R` regiones).

**Diacrónico (identidad de Abel, exacta, `abel_identity` mecanizada):** con
$\Delta w_i:=w_i(t{+}1)-w_i(t)$, $\Delta V_i:=V_i(t{+}1)-V_i(t)$, y $\sum_i\Delta w_i=0$:
$$\boxed{\;\Delta b=\underbrace{R\cdot\mathrm{Cov}\big(\Delta w_i,\,V_i(t)\big)}_{\text{selección}}\;+\;\underbrace{\sum_iw_i(t{+}1)\,\Delta V_i}_{\text{transmisión / mutación}}\;}$$
Esto **es** la forma de Price (selección + transmisión), obtenida por sumación por partes.
**Honestidad heredada de la fuente (§A.2):** la covarianza que aparece es de `Δw`, no de
`w` —análoga estructural a Price, no instancia literal de *su* fórmula—; llamarla "la
ecuación de Price" sin salvedad sería sobreclamo. La pieza literal de Price es el Lema A
(sincrónico); la diacrónica es su hermana de Abel.

**Por qué esto responde el pedido y no es una metáfora.** La pregunta del usuario —"cómo
cambia la subjetividad"— tiene la forma exacta de "cómo cambia un promedio poblacional en
el tiempo". La identidad de Abel la contesta como una igualdad, no una analogía, y cada
término tiene referente en el marco.

### 2.2 (b) `W_v` aprende — **RECHAZADO por la Observación 3 del propio paper.**

El término de mutación exige $\Delta V_i\neq0$, es decir que `W_v` o las regiones `{e_i}`
cambien. **`W_v` no cambia en ninguna de las dos escalas que el paper desarrolla:**

- **Escala rápida (§3–4):** el paper dice explícitamente que "las reglas `W` están fijas"
  (§2.2); `p` se mueve, `W_v` no. $\Delta V_i=0$.
- **Escala lenta (§4.5):** **Observación 3 (paper línea 599, `∇_{W_v}𝓕=0`)** — `Z_X` no
  contiene `W_v`, así que el flujo lento **deja `W_v` intacto**. "La sorpresa reescribe
  cómo el jugador consulta y gatea (`W_q,W_k`), no lo que devuelve (`W_v`). Mover `W_v`
  exige otro objetivo... queda declarado." $\Delta V_i=0$ **también** en el juego lento.

Conclusión de tipos, decisiva: **el término de transmisión de Price es idénticamente cero a
ambas escalas de tiempo del paper.** Actualizar `W_v` por el juego lento **no es un
mecanismo disponible** en el formalismo actual —sería otro objetivo (error de predicción
completo), explícitamente fuera de alcance—. Esto es una **decisión de alcance**, no un
mecanismo: exactamente lo que la tarea anticipaba. No inventar aquí una dinámica de `W_v`
que el paper declara ausente.

### 2.3 (c) `S` cambia por `N=W_qp` al moverse `p` — **SOBREVIVE. Es el mecanismo primario, y ya está (parcialmente) formalizado.**

Con `V` fijo (2.2) y `C_i` fijo a escala rápida, todo el término de selección viene de que
`Δw` cambia, y `Δw` viene enteramente de $\Delta\alpha_i=\langle\Delta N,C_i\rangle$ con
$\Delta N=W_q\,\Delta p=\eta W_q b$ (locomoción, Definición 1). Es decir:

> **`S` cambia, en la escala rápida, porque el agente se mueve (`p`), lo que cambia lo que
> necesita (`N=W_qp`), lo que reasigna la atención sobre un repertorio de valores fijo.**

La **sensibilidad** de ese cambio **ya es un teorema del paper y está en Coq**:
fluctuación-disipación (Apéndice C, Kubo 1957, `FluctuationDissipation.v`, paper líneas
1590–1598):
$$\frac{\partial b}{\partial N}=\frac1T\,\mathrm{Cov}_w(V,C).$$
Componiendo con la locomoción, la forma en tiempo continuo del **término de selección de
Price es literalmente la fluctuación-disipación**:
$$\dot b=\frac{\partial b}{\partial N}\,\dot N=\frac{\eta}{T}\,\mathrm{Cov}_w(V,C)\,W_q\,b.$$
No hay nada que inventar: el mecanismo primario de cambio de `S` es la versión derivada
(instantánea) del término de selección de Price, y su tasa es la covarianza de
fluctuación-disipación que el paper ya deriva y verifica. Este es el corazón de la
respuesta al usuario.

*(Nota `S` vs `b`: `S=Zb`. El cambio de `S` incluye también $\dot Z$; $\dot Z=(Z/T)\langle
w,\dot\alpha\rangle$ acopla al **mismo** objeto de covarianza. La sustancia —`V` fijo, flujo
por `N`— vale para `S` y para el baricentro normalizado `b` por igual.)*

### 2.4 (a)/(e)/(d) red de `S`, *basis-insert*, complejidad económica — **SOBREVIVEN, pero SÓLO en el término de transmisión, y la mayor parte es expositiva.**

El único canal que enciende el término de mutación ($\Delta V_i\neq0$) es cambiar el
conjunto `{V_a}` mismo: agregar/quitar/reemplazar una región `e_i` o un símbolo del
alfabeto `A` — **basis-insert**. Esto es, con precisión:

- **La red de `S` (candidato d), caracterizada honestamente.** Nodos: `{V_a=W_v e_a : a∈A}`,
  una nube de puntos **fija** (fija a escala rápida y lenta, por 2.2). Aristas: la métrica
  `c(a,b)=\|V_a-V_b\|` — **ya demostrada métrica** en el *Addendum a H.9* (Wagner–Fischer
  1974). Sobre ese grafo métrico fijo fluye la **medida de atención** `w_t`, y
  `b=𝔼_{w_t}[V]` es el **baricentro móvil**. La cantidad de ciencia de redes con dinámica
  rápida genuina **no** es el grado/centralidad (estáticos sobre el grafo fijo) sino la
  **medida que fluye** y su dispersión. El esqueleto del grafo cambia **sólo** por
  *basis-insert*. Esta es la resolución del ítem "red de `S`": la red es, en su mayor parte,
  un **escenario fijo con una medida que fluye**, no un grafo que evoluciona por sí mismo —
  respuesta real, aunque deflacionaria; se enuncia así, sin forzar un teorema falso
  (disciplina de `retracted-findings/`).

- **Complejidad económica (candidatos e/a), su lugar exacto y único.** Cuando el repertorio
  `{V_a}` sí cambia (*basis-insert*), eso **es** el objeto de H.8 (más tokens recombinables =
  más techo de opcionalidad `𝔈≤ln|𝒜|`) y de H.10 (codimensión de generación `g`: agregar
  `V_{a*}` reduce `g`). El análogo "el ECI se mueve al cambiar el set de capacidades" es
  genuino y ya está en el paper — pero es sobre el **repertorio** (los nodos de la red de
  `S`), que cambia sólo raramente, **no** sobre el `S` de cada paso. La complejidad económica
  **gana su lugar sólo en el término de transmisión**, claramente delimitada; **no** explica
  el cambio rápido de `S`.

- ***Basis-insert* ≠ Levenshtein.** El *basis-insert* (símbolo nuevo que entra al alfabeto
  `A`) está explícitamente distinguido del *sequence-insert* de Levenshtein/H.9 (insertar un
  símbolo del alfabeto existente en una posición nueva de una secuencia de alfabeto fijo).
  Es una extensión más allá del alcance de H.9, no algo que H.9 cubra
  (`delta-rule-sequence-layers.md`, nota de alcance; `delta-rule-review-log.md §20`).

### 2.5 (g) BERT — **RECHAZADO por tipos (y ya rechazado en la fuente).**

`word2vec-...-bert-...conway.md` (líneas 150, 169–173) ya lo concluyó: el mecanismo
`b=Σw_iV_i` vía *softmax* **ya es** conducta dependiente del contexto (Vaswani 2017). La
propiedad de BERT —recomputar la representación de un token desde el contexto— es
**exactamente el término de selección** (`w_t` recomputada cada paso desde `N=W_qp` y todas
las regiones): ya está en la Definición 1, por definición. Lo único genuinamente nuevo que
BERT podría aportar —que la **ventana de contexto misma** (el set `{e_i}` disponible) tenga
dinámica— es, otra vez, **basis-insert** (§2.4), ya cubierto. No es mecanismo nuevo: es el
término de selección con otro nombre. **RECHAZADO** como mecanismo distinto; se retiene sólo
como confirmación de que "la recomputación contextual" **es** el término de selección.

### 2.6 (h) GANs — **RECHAZADO como mecanismo de `S` (tipo equivocado); es dinámica del *driver*, no de `S`.**

El material Balduzzi 2018 / Dirac-GAN Mescheder 2018 (`juego-lento-literatura-externa.md`
§1–2, §8; `NUCLEO.md:182,227`) es **enteramente** sobre el **juego lento** (`θ=W_q,W_k`;
`J=S_J+A`; SGA; "cuándo converge un GAN"). Es sobre **convergencia/ciclo de la trayectoria
de reglas**, una pregunta distinta de "cómo cambia `S`" (la descomposición). Conexión de
tipos, con cuidado:

- El juego lento cambia `W_q` (luego `N`) y `W_k` (luego `C`, luego `w`), **alimentando** el
  término de selección — pero es la dinámica del **driver** (`Δw`) a escala lenta, no de `S`.
- El juego lento **nunca toca `W_v`** (Observación 3), así que **nunca toca el repertorio de
  valores / término de mutación** directamente.
- GAN/SGA es sobre la **estabilidad de la trayectoria de reglas**, no sobre la
  descomposición de `ΔS`.

Es un hilo **separado**, correctamente tipado: la convergencia/ciclo del *driver* del
término de selección a escala lenta. El proyecto ya lo marcó como "consecuencia no explotada
todavía" para el ciclo persecución-evasión de la Proposición 8, **no** para la dinámica de
`S`. **RECHAZADO** como fuerza de cambio de `S`; se menciona sólo como modulador lento del
*driver*, con el tipo correcto.

### 2.7 Levenshtein — **DESCARTADO. No se gana su lugar aquí.**

El cambio de `S` es un **flujo continuo / una descomposición de covarianza**, no una
secuencia de ediciones discretas. Levenshtein necesita dos secuencias ordenadas y una
recursión con inserción/borrado; `S=V·N` y `N=W_qp` son vectores individuales, no secuencias
(`complejidad-combinatoria.md §8` ya retiró un error de tipos idéntico con Word Mover's
Distance). La pasada disciplinada previa (`delta-rule-review-log.md §16`) ya dio este mismo
veredicto para la Definición 1/2: **no** a Levenshtein en el núcleo; el eje de edición vive
en `C` (la órbita de AC `C_t`, H.9'), **no** en `S`. Confirmado. Lo único de la familia de
edición que sí toca a `S` es la **métrica** `c(a,b)=\|V_a-V_b\|` del Addendum (una distancia
euclídea sobre embeddings, no una distancia de *edición*), y su rol dinámico se establece en
§3, no vía Levenshtein.

---

## 2b. La ruta discreta (`T→0`): `S` **camina sobre los nodos de la red de `S`**

El usuario tiene razón: la solución no es sólo continua, y para este marco la discreta es la
**más nativa**. Dos niveles de "discreto", ambos exactos, ninguno un límite al continuo.

### 2b.1 A `T` finito: la identidad de Price/Abel ya es exacta y discreta

No hace falta `ẋ` para nada. La descomposición maestra (§2.1) es
$$\Delta b_t=b_{t+1}-b_t=R\cdot\mathrm{Cov}(\Delta w_t,V)+\sum_iw_{i,t+1}\Delta V_i,$$
**exacta para pasos finitos** (sumación por partes, no un desarrollo de Taylor). El *driver*
del término de selección es exacto también: `ΔN_t=W_q(p_{t+1}-p_t)=\eta W_q b_t`, sin
linealización. La fluctuación-disipación `∂b/∂N=(1/T)Cov_w(V,C)` del borrador es sólo el
**primer orden** de `Δb_t` en `ΔN_t` — útil como sensibilidad, pero una sombra del hecho
discreto exacto. **La versión discreta subsume a la continua, no al revés.**

### 2b.2 A `T→0`: `S` es una **trayectoria discreta sobre la red de `S`**

Este es el corazón de la corrección. Por el puente de bisimulación del propio paper
(§8, Apéndice F, Proposición 14; paper líneas 1872–1884: `F_{CA}=\lim_{T→0^+}G_{att}(T)∘φ`,
con la consulta `N=δ_{i^\star}` one-hot), en el límite `T→0`:
$$w_t\to\mathbb 1[i=i^\star_t],\quad i^\star_t=\arg\max_i\langle N_t,C_i\rangle,\qquad b_t\to V_{i^\star_t}.$$
Es decir, **la conducta vive sobre los nodos `\{V_a\}` de la red de `S`**, no en el interior
de su casco convexo. La subjetividad deja de ser una media ponderada y pasa a ser un
**vértice seleccionado**. Su dinámica es entonces, literalmente, un **paseo sobre un grafo
discreto**:

- **Nodos** = los perfiles de valor `\{V_a=W_v e_a\}` (los mismos de la red de `S`).
- **Cuándo cambia `S`**: `i^\star` es constante mientras `p` permanece en una **celda
  poliédrica** del espacio de estados, y salta al cruzar una frontera
  `\{p:\langle W_q p,C_i-C_j\rangle=0\}` — un **hiperplano** en `p`, porque
  `\alpha_i-\alpha_j` es **lineal** en `p`. El espacio de estados se parte en un diagrama
  tipo Voronoi/potencia bajo las formas lineales `\{C_i\}`; la dinámica de `S` es un
  **sistema de transición discreto** sobre el grafo de adyacencia de celdas.
- **Tamaño del salto**: cuando `S` cambia, `Δb_t=V_{i^\star_{t+1}}-V_{i^\star_t}`, y
  $$\|\Delta b_t\|=\|V_{a_{t+1}}-V_{a_t}\|=c(a_t,a_{t+1})$$
  **exactamente** — la **métrica de arista `c(a,b)=\|V_a-V_b\|` del *Addendum a H.9* es
  literalmente el tamaño del salto discreto de `S`**. Esto es más limpio y más fuerte que la
  identidad de varianza del §3: no necesita la lectura atada `W_v=W_k`; es exacto por
  construcción de `c` en el régimen argmax. **Aquí, y no vía la varianza continua, la métrica
  del Addendum se gana su rol dinámico.**

### 2b.3 Qué se aclara con la ruta discreta (y qué eje de edición sí sobrevive)

- **La transmisión sigue siendo `basis-insert`, ahora aún más nítida.** El paseo recorre un
  **conjunto fijo de nodos** (`V` fijo, §2.2); agregar un nodo alcanzable es exactamente
  *basis-insert* = H.10 (codimensión de generación). A `T→0`, la conducta **sólo** puede
  valer algún `V_a`, así que el conjunto de conductas alcanzables **es** el conjunto de
  nodos, y la pregunta de alcanzabilidad de H.10 (`E_λ⊆\mathcal V`) se vuelve discreta y
  concreta: ¿los nodos generan el autoespacio de continuación? Discreto, no continuo.
- **Un eje de edición genuinamente discreto — pero NO Levenshtein-sobre-secuencias.** La
  **longitud del camino** sobre el grafo de adyacencia de nodos (cuántos saltos de argmax da
  `S` a lo largo de una trayectoria) es una medida discreta de complejidad de la
  subjetividad. Es una **distancia de camino en un grafo**, no una alineación de dos
  secuencias — así que **sigue sin ser Levenshtein** (que necesita dos cadenas y una
  recursión de programación dinámica con inserción/borrado). Disciplina de tipos mantenida:
  el paseo discreto sobre la red de `S` da un contador de transiciones legítimo, pero
  llamarlo "edit distance" repetiría el error de clasificación ya retirado dos veces
  (`complejidad-combinatoria.md §8`, `delta-rule-review-log.md §16`). El eje de Levenshtein
  sigue viviendo en `C` (la órbita de AC `C_t`, H.9'), no en `S`.
- **Las dos temperaturas, una sola identidad.** La **misma** `T` que la Proposición 14 usa
  para colapsar *softmax*→argmax-de-AC es la que convierte el **flujo de repesado continuo**
  de `S` (a `T` finito: reweighting suave, varianza, fluctuación-disipación) en
  **salto-de-nodo discreto** (a `T→0`: paseo sobre la red de `S`, salto = arista `c`). No es
  un resultado nuevo aislado: es aplicar a la **dinámica de `S`** el mismo puente `T→0` que
  §8/F.1 ya prueban para la conducta —el eslabón que `delta-rule-review-log.md §16` señaló
  como no enunciado en ningún lado—.

---

## 3. Las afirmaciones exactas que sobreviven, por régimen de temperatura

**Régimen discreto (`T→0`), exacto sin condición:** el salto de `S` es una arista de la red
de `S`, `\|\Delta b_t\|=c(a_t,a_{t+1})` (§2b.2). Verdadero por construcción de `c`; no
necesita `W_v=W_k`; es la afirmación más limpia y no requiere Coq (es definicional dado el
argmax de la Proposición 14).

**Régimen suave (`T` finito), una identidad Coq-alcanzable:** la dispersión del lado-valor
bajo la medida de atención tiene forma cerrada como **longitud-de-arista cuadrática media de
la red de `S`**:
$$\mathrm{Var}_w(V):=\sum_iw_i\|V_i-b\|^2=\tfrac12\sum_{i,j}w_iw_j\|V_i-V_j\|^2
=\tfrac12\,\mathbb E_{w\otimes w}\big[c(V_i,V_j)^2\big],$$
(identidad de varianza de Gini, elemental). Esto le da a la métrica `c(a,b)=\|V_a-V_b\|` del
*Addendum a H.9* un **rol dinámico genuino**: gobierna cuánto puede moverse `b` por unidad de
cambio en la necesidad. Es la **compañera del lado-valor** de la covarianza de
fluctuación-disipación `Cov_w(V,C)` (§2.3): con lectura atada `W_v=W_k` (luego `V=C`),
$\mathrm{Cov}_w(V,C)=\mathrm{Var}_w(V)$ **exactamente**, así que
$$W_v=W_k\ \Rightarrow\ \frac{\partial b}{\partial N}=\frac1T\,\mathrm{Var}_w(V)
=\frac{1}{2T}\sum_{i,j}w_iw_j\|V_i-V_j\|^2:$$
la sensibilidad de fluctuación-disipación **es** la mitad de la longitud-de-arista cuadrática
media de la red de `S`. Aquí —y sólo aquí— la métrica `c` del Addendum se gana un papel en la
dinámica, y **no vía Levenshtein**.

**Estatus Coq, honesto.** La identidad de varianza es de manual (Gini); la
fluctuación-disipación ya está verificada (`FluctuationDissipation.v`); lo "nuevo" es el
pegado y el condicional `W_v=W_k`. Es **elemental y Coq-alcanzable** (sumas finitas sobre
`Coq.Reals`, sin normas de operador — a diferencia de los gaps del §1.2). **Propuesto**,
no ejecutado: extender `FluctuationDissipation.v` con `var_eq_half_mean_pairwise` y el
corolario `tied_read_fdr_is_edge_dispersion`. No se fabrica un teorema mayor; el resto de
este documento es expositivo/estructural, y se enuncia así.

---

## 4. Texto académico propuesto (registro del paper, español)

Deliverable pedido. Calibrado contra §2.1 y Apéndice H del paper.

### 4.A — Observación para §2.1 (tras la Definición 2 y la Observación 1). Pieza rigurosa, cuerpo del paper.

> **Observación (cómo evoluciona la subjetividad).** La subjetividad `S=V·N` de la
> Definición 2 no es una fórmula estática recalculada de cero en cada paso: su cambio en el
> tiempo admite una descomposición exacta, y esa descomposición hace explícito **qué** de
> `S` puede cambiar y **qué** permanece fijo. Escribiendo el cambio de la conducta
> `b=\sum_iw_iV_i` entre dos instantes por sumación por partes (con `\sum_i\Delta w_i=0`,
> pues los pesos suman 1 en ambos), se obtiene la identidad
> $$\Delta b=\underbrace{R\cdot\mathrm{Cov}(\Delta w_i,V_i)}_{\text{selección}}+\underbrace{\sum_iw_i'\,\Delta V_i}_{\text{transmisión}},$$
> de la misma forma que la ecuación de Price (1970) —selección más transmisión— y, en un
> instante fijo, instancia literal de su término de selección: `b=\bar V+R\,\mathrm{Cov}(w,V)`
> (media uniforme de valores más la covarianza peso–valor). El término de **selección**
> reasigna la atención sobre el repertorio de valores; el de **transmisión** exige que los
> valores `V_i=W_v e_i` mismos cambien. Ahora bien: a la escala rápida las reglas `W` están
> fijas (§2.2), y a la escala lenta el flujo de reglas **deja `W_v` intacto** (Observación 3,
> §4.5: `∇_{W_v}𝓕=0`). En ambos regímenes el término de transmisión es **idénticamente
> cero**, y todo el cambio de `S` es **selección pura**: la atención se redistribuye porque
> la necesidad `N=W_q p` se mueve con el estado `p`. La tasa de esa redistribución es exactamente
> la covarianza de fluctuación-disipación `∂b/∂N=(1/T)\,\mathrm{Cov}_w(V,C)` (Apéndice C). La
> subjetividad cambia, pues, no revalorando el mundo (eso exigiría mover `W_v`, otro objetivo,
> §4.5, Observación 3), sino **reponderando** un repertorio de valores fijo a medida que el
> agente se mueve y necesita distinto. El único canal que enciende la transmisión —cambiar el
> repertorio `{V_a}` mismo— se trata como trasfondo en el cuerpo y se desarrolla en el
> Apéndice H (red de `S`).

### 4.B — Subsección para Apéndice H (propuesta H.15). Pieza estructural/expositiva.

> **H.15 (La red de `S`: esqueleto fijo, medida que fluye; y dónde vive el cambio del
> repertorio).** Los tokens de valor `{V_a=W_v e_a : a\in A}` forman una nube de puntos con
> la métrica de edición ponderada por embedding `c(a,b)=\|V_a-V_b\|` del *Addendum a H.9* —una
> **red de `S`** en sentido literal: nodos los perfiles de valor, aristas su distancia
> euclídea (demostrada métrica, Wagner–Fischer 1974)—. Esta red completa la tríada que el
> marco ya usaba con herramientas de redes: la red de `p` (mérito, factor `Q`), la red de `E`
> (mundo pequeño, libre de escala) y la red de `C` (complejidad económica,
> Hidalgo–Hausmann 2009); la de `S` faltaba. Su caracterización dinámica, sin embargo, es
> deliberadamente modesta y hay que enunciarla sin adornos: por la Observación
> (§2.1) y la Observación 3 (§4.5), el conjunto de nodos `{V_a}` es **fijo** a las dos
> escalas de tiempo del marco; lo que evoluciona es la **medida de atención** `w_t` que
> fluye sobre él, con la conducta `b=𝔼_{w_t}[V]` como su **baricentro móvil**. Las cantidades
> de red estáticas (grado, centralidad) no tienen dinámica rápida; la que sí la tiene es la
> **dispersión** de la medida, `\mathrm{Var}_w(V)=\tfrac12\sum_{i,j}w_iw_j\|V_i-V_j\|^2`, la
> longitud-de-arista cuadrática media de la red bajo la atención —y, con lectura atada
> `W_v=W_k`, exactamente `T` veces la sensibilidad de fluctuación-disipación `∂b/∂N`
> (Apéndice C)—. El único mecanismo que mueve el **esqueleto** de la red es la inserción de
> un símbolo nuevo al alfabeto `A` (*basis-insert*, distinto del *sequence-insert* de
> Levenshtein en H.9): agregar un `V_{a*}` cambia el span `\mathcal V` (H.10, codimensión de
> generación) y el techo combinatorio `𝔈≤ln|𝒜|` (H.8). Ahí —y sólo ahí— la analogía de
> complejidad económica ("el ECI se mueve al cambiar el set de capacidades") es genuina para
> `S`: es la dinámica **del repertorio**, rara y de trasfondo, no la del `S` de cada paso.
> Falta para ser resultado: (i) las condiciones sobre `W_v` bajo las que agregar un símbolo
> real (no un vector libre) baja `g` (H.10 ya lo deja como cota inferior); (ii) si alguna
> medida de "complejidad de la red de `S`" crece monótonamente con el techo `𝔈` en el caso
> LQ (Proposición 8), el mismo banco de pruebas chico que H.8 pide.

### 4.C — Observación discreta para §2.1 o Apéndice F (la ruta más nativa). Alternativa/complemento de 4.A.

> **Observación (cambio de `S` en el rincón determinista `T→0`).** En el límite de
> temperatura cero —el rincón de autómata celular del marco (§8, Proposición 14)— los pesos
> colapsan a una selección dura, `w_i\to\mathbb 1[i=i^\star]` con
> `i^\star=\arg\max_i\langle N,C_i\rangle`, y la conducta se vuelve un **valor único**,
> `b=V_{i^\star}`. La subjetividad deja de ser una media ponderada y pasa a ocupar un
> **vértice** del repertorio de valores. Su cambio en el tiempo es entonces un **paseo
> discreto**: mientras el estado `p` permanece en una celda poliédrica del espacio de
> estados, `i^\star` no cambia y `S` es constante; al cruzar una de las fronteras lineales
> `\langle W_q p,C_i-C_j\rangle=0`, el ganador conmuta y `S` **salta** de `V_{i^\star}` a
> `V_{j^\star}`, con magnitud de salto `\|V_{j^\star}-V_{i^\star}\|` —exactamente la
> distancia de edición ponderada por embedding `c` del Addendum a H.9—. Así, en el régimen
> discreto, la subjetividad no cambia por reponderación gradual sino por **transiciones de
> argmax** sobre los nodos de la red de `S`, y la métrica `c` de esa red mide el tamaño de
> cada transición. El régimen suave a `T` finito (Observación 4.A) es la relajación continua
> de este paseo: la misma temperatura que la Proposición 14 usa para colapsar la atención al
> autómata celular convierte el salto-de-nodo discreto en un flujo de reponderación suave.

---

## 5. Colocación propuesta (proponer, no aplicar)

1. **Núcleo riguroso → §2.1, Observación nueva tras la Definición 2** (textos 4.A **y**
   4.C, emparejados: 4.A el régimen suave, 4.C el discreto `T→0`, que es el más nativo del
   marco). Es interno, riguroso (Price/Abel **exacta y discreta** + `V` fijo por Obs. 3;
   la fluctuación-disipación entra sólo como primer orden a `T` finito), y responde la
   pregunta del usuario **en el punto donde `S` se define** —no en el Apéndice H, que es
   hogar de conexiones más sueltas—. El **Lema A** de `price-atencion-cultura-doble.md §A.1`
   (Coq-verificado, sin aplicar) ancla la parte suave; el salto discreto `\|Δb\|=c` se apoya
   en la Proposición 14 ya existente. El texto discreto 4.C puede alojarse también en
   Apéndice F (junto al puente de bisimulación AC↔atención), su hogar temático natural.
2. **Estructura/red → Apéndice H, nueva subsección H.15** (texto 4.B). El Apéndice H es el
   hogar declarado de lo estructural/exploratorio, y las piezas que H.15 consolida (H.8,
   *Addendum a H.9*, H.10) ya viven ahí. Incluye la identidad nueva del §3 y los veredictos
   honestos (Levenshtein/BERT/GANs descartados por tipos).
3. **Coq (opcional, elemental) → extender `FluctuationDissipation.v`** con la identidad de
   varianza del §3, si se decide que H.15 la enuncie como `⊢` y no como observación.

**Colisiones de notación a resolver antes de incorporar** (heredadas de
`price-atencion-cultura-doble.md §D` y `NUCLEO.md` tabla de símbolos): `Cov` de Price (no
ponderada, sobre `R` regiones) vs. `Cov_w` de fluctuación-disipación (ponderada por `w`) —
son **distintas** y ambas aparecen aquí; marcar explícitamente. `S` (subjetividad) ya está
protegida contra `S_J`, `S^E`; el `Var_w(V)` nuevo no colisiona (grep verificado indirecto
vía la tabla).

---

## 6. Qué sobrevivió y qué no (resumen)

| Familia candidata | Veredicto | Dónde/por qué |
|---|---|---|
| **Price/memética (discreta)** | **SOBREVIVE, lidera** | Lema A + Abel, **exacta y discreta**, ya `⊢` Coq (`PriceAttention.v`), sin aplicar. La descomposición maestra de `ΔS`. |
| **Ruta discreta `T→0`** | **SOBREVIVE, la más nativa** | `S` = paseo sobre los nodos de la red de `S`; salto `\|Δb\|=c(a,b)` exacto (Prop. 14). Sistema de transición sobre celdas poliédricas. |
| **Fluctuación-disipación** | **SOBREVIVE, como 1er orden** | Sombra continua del término de selección a `T` finito; ya en Apéndice C, Coq. **No** es el mecanismo primario; la identidad discreta lo subsume. |
| **Complejidad económica** | **SOBREVIVE, acotada** | Sólo el término de transmisión = *basis-insert* = repertorio (H.8/H.10). No explica el `S` de cada paso. |
| **Red de `S` (redes)** | **SOBREVIVE, expositiva + 1 identidad** | Esqueleto fijo + medida que fluye; `Var_w(V)`=longitud-arista² media. Resuelve el ítem abierto, sin teorema forzado. |
| **`W_v` aprende** | **RECHAZADO** | Observación 3: `∇_{W_v}𝓕=0`. Decisión de alcance, no mecanismo. |
| **Levenshtein** | **DESCARTADO** | Incluso discretamente, `ΔS` es un **paseo sobre un grafo** (distancia de camino), no una **alineación de dos secuencias** (recursión insert/borrado). El eje de edición vive en `C`, no en `S` (confirmando `review-log §16`). |
| **BERT** | **RECHAZADO** | Recomputación contextual = término de selección = atención misma (ya Def. 1). Redundante con Vaswani (ya rechazado en su fuente). |
| **GANs** | **RECHAZADO (para `S`)** | Sobre convergencia del juego lento (el *driver*), no sobre `ΔS`; nunca toca `W_v`. Hilo separado, tipo distinto. |

**Estado:** nada movido a `manuscript/paper.md`. Sin Coq nuevo ejecutado (uno propuesto,
elemental). Textos 4.A/4.B listos para revisión previa a incorporación.

---

## 7. Aplicado a `paper.md` (2026-07-30, split sin perder información)

Por pedido explícito del usuario ("split without losing info"), el material de §4 se
dividió en cuatro puntos de anclaje en lugar de concentrarse en §2.1+H.15 — cada proof
vive junto a la maquinaria que usa, en vez de forward-referenciar Apéndice C/F desde
§2.1 antes de que el lector los haya visto:

1. **§2.1** (tras la Definición 2, antes de §2.2): ancla de una frase, Capa 1, sin
   notación pesada — apunta a Apéndice C (tasa) y Apéndice F (salto discreto a `T→0`).
2. **Apéndice C**, justo después de la Observación 1bis existente (que ya dejaba la
   versión diacrónica explícitamente fuera de alcance): **Observación 1ter** —la
   descomposición de Price/Abel completa, con el hallazgo de que el término de
   transmisión es idénticamente cero a ambas escalas (Observación 3 ya probada) y que la
   selección pura tiene tasa = fluctuación-disipación (ya en el mismo apéndice, arriba).
   Seguida de un párrafo breve con la identidad `Var_w(V)` y el caso atado `W_v=W_k`.
   Proof en **Apéndice G.1ter** (sumación por partes, misma técnica que G.1bis).
3. **Apéndice F.1**, al final (tras "Persona y tablero pueden portar reglas distintas"):
   Corolario del paseo discreto a `T→0`, derivado directamente de la Proposición 5 ya
   probada — sin Apéndice G nuevo, es una lectura inmediata del límite ya demostrado.
4. **Apéndice H.15** (nueva, tras H.14): consolidación estructural — la tríada de redes
   completa (`p`, `E`, `C`, `S`), el esqueleto fijo/medida que fluye, y los "falta para
   ser resultado" honestos, sin repetir las pruebas de C/F (sólo apunta a ellas).

**Diferencia con el borrador §4**: el borrador había considerado la ruta continua
(fluctuación-disipación) como el mecanismo primario y la discreta como un hallazgo
posterior corrector; en la aplicación final ambas quedan una junto a la otra (Apéndice C
= régimen suave/finito-`T`, exacto vía Abel, no una sombra continua degradada; Apéndice F
= régimen `T→0`, exacto por construcción), sin que ninguna "subsuma" a la otra en el
texto del paper — es el lector quien elige el régimen relevante.

**Coq ejecutado esta sesión (2026-07-30), verificado con `check.sh`, 0 `Admitted`:**
- `coq/theories/FluctuationDissipation.v`: `weight_sum_one`, `VarV`, `MeanSqPairwise`,
  `inner_sum_expand`, `var_eq_half_mean_pairwise` (la identidad de Gini de §3, que en el
  borrador estaba marcada "propuesto, no ejecutado" — ahora mecanizada), y
  `tied_read_fdr_is_edge_dispersion` (el caso atado `W_v=W_k`). El intento inicial con
  `field` falló repetidamente por un bug de raíz distinto al que se sospechaba primero
  (`weight_sum_one` usaba `field` sin la hipótesis de no-nulidad correctamente enlazada al
  término tras `rewrite`; resuelto reemplazándolo por `Rinv_l` explícito) — documentado
  como lección: cuando `field`/`ring` fallan de forma repetida e idéntica pese a cambiar
  la prueba "sospechosa", revisar primero las lemas *anteriores* en la cadena de
  dependencias, no sólo el punto donde el error se reporta.
- La descomposición diacrónica de Price/Abel (Observación 1ter) reutiliza
  `PriceAttention.v` (`abel_identity`), preexistente, sin cambios.
- `sources/coq-verification-table.md` actualizado con dos filas nuevas.

**No aplicado / dejado abierto:** el ítem (i)/(ii) de "falta para ser resultado" en
H.15 (condiciones sobre `W_v` para que un símbolo real baje `g`; monotonía de la
complejidad de red con `𝔈` en el caso LQ) — genuinamente abierto, no un recorte de
alcance por falta de tiempo.

**NUCLEO.md y sources/ actualizados**: `NUCLEO.md` §10 (la entrada "red de `S`"),
`ciencias-sociales-computacionales.md`, `algebra-clifford.md`, `clifford.md` — las
cuatro menciones que marcaban el ítem "abierto" ahora apuntan a esta resolución.

**Proceso**: esta sesión también dejó una lección permanente en
`.claude/skills/source-integration/SKILL.md` (paso 3) — generar siempre ambas rutas,
continua y discreta, para preguntas de "cómo cambia X", en vez de detenerse en la
primera formulación que funciona. El caso de este archivo (fluctuación-disipación
continua encontrada primero, paseo discreto a `T→0` encontrado después y resultando más
fuerte y más nativo) es el ejemplo de referencia citado ahí.
