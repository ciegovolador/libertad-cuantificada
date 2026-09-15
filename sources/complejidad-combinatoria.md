src: síntesis (consolidación)
title: Complejidad combinatoria — los tokens que forman cada vector y matriz
o/: Claude Code

# Complejidad combinatoria

Consolida el material disperso en `NUCLEO.md §10`, `cuadro-comparativo-teorias.md` y
`bibliografia.md §10`. Idea central: **la complejidad no está en la cantidad de elementos sino
en cómo se combinan.**

## 1. Los tokens forman el vector y la matriz

Todo agente está hecho de **building blocks** (tokens). El **vector `p`** (la persona) y la
**matriz `E`** (el entorno/red) son cada uno una **combinación** de sus tokens:

- **`p`** (individuo): sus valores `V` y necesidades `N` son sus tokens; `S = V·N` **ya es una
  combinación** de ellos.
- **`E`** (estructura): sus regiones/agentes `eᵢ` son sus tokens; la matriz es cómo se enlazan.

La conducta `b = Σ wᵢ Vᵢ` es el **producto** de esas combinaciones: el espacio de conductas
posibles. Más modos de recombinar = más **libertad** en esa ruta.

## 2. Combinatoria de `S` vs de `C`

- **combinatoria de `S`** — los modos de valorar y necesitar (ruta de **percepción**; en un LLM,
  los **parámetros**).
- **combinatoria de `C`** — las capacidades (ruta de **acción**; en un LLM, los **tokens /
  contexto**).

El término del proyecto es **combinatoria**; "económica" es sólo la **instancia sobre `C`**.

## 3. La instancia externa: complejidad económica

- **Hidalgo–Hausmann 2009** (`building blocks of economic complexity`): la riqueza de un país =
  cómo se combinan sus **capacidades** (building blocks) en productos. Medida por **diversidad ×
  ubicuidad**. Es la complejidad combinatoria de **`C`**, ya cuantificada.
- **Hidalgo 2015** (*Why Information Grows*): la información como el sujeto que crece al
  combinarse; el ancla más cercana a la complejidad de **`S`** (la red de `S`, aún abierta —
  ver `ciencias-sociales-computacionales.md` §4).
- Mismo principio en **Wolfram/Conway**: reglas simples que se combinan → comportamiento
  complejo (§8).

## 4. El punto crítico: percolación

Al combinar, **un solo** elemento nuevo (un meme, un token, una capacidad) puede cruzar un
**umbral** y reorganizar todo de golpe: **percolación** (Broadbent–Hammersley 1957), **modelos
de umbral** (Granovetter 1978). **Insight** del lado de `S`; **tipping point** del lado de `C`.
Es la misma criticidad del **borde del caos** (§8) y del umbral a tres escalas
(`γ=1`/`|λ|=1`/`Λ=0`).

**Dependencia de caminos, sin desarrollar (idea del usuario, 2026-07-09).** La percolación
estándar (Broadbent–Hammersley) sólo depende de **cuántos** enlaces se agregan, no del
**orden**. Hay una variante que sí depende del orden: la **percolación explosiva**
(Achlioptas, D'Souza y Spencer, 2009, *Science* 323, 1453–1455, doi:10.1126/science.1167782)
— procesos donde la **regla de selección** de qué enlace agregar en cada paso, no sólo el
número de pasos, decide si la transición de fase es continua o abrupta. Es un candidato
real para formalizar "dependencia de caminos" (`ideas_main.md`, `STYLE_GUIDE.md`) como
percolación/transición de fase — pero **no está hecho**: falta proponer con precisión cuál
sería el proceso de adición análogo sobre la frontera crítica del paper (`γ=1`/`|λ|=1`/
`Λ=0`, Apéndice B) y si algo en el marco corresponde genuinamente a una regla de selección
tipo Achlioptas. Abierto en paper §5, ítem 7.

## 4b. Opcionalidad: el techo combinatorio del *empowerment*

Idea del usuario, 2026-07-09; desarrollada parcialmente en el paper §2.3 (nota "seguir
jugando es maximizar opcionalidad"). El **empoderamiento** (*empowerment*: Klyubin, Polani
y Nehaniv, 2005, doi:10.1109/CEC.2005.1554676) formaliza "cuántas opciones de futuro le
quedan a un agente" como capacidad de canal,
`𝔈 := max_{p(acción)} I(acción₁:ₖ ; estado_{t+k})`. La cota estándar de capacidad de canal
da `𝔈 ≤ ln|alfabeto de estados alcanzables|`: el techo de la opcionalidad **es**,
literalmente, la complejidad combinatoria de este documento —cuánto se puede recombinar el
diccionario de tokens—. No está probado que `𝔈` gobierne ninguna dinámica del paper (§3–§6);
es una propuesta de lectura sobre "seguir jugando" (Carse, 1986), no una identidad con
`1-γ` ni con `|λ|`.

## 4c. Empoderamiento de regla (no de estado) — cierra el hueco entre `𝔈` y el Nash de reglas (2026-07-10)

`𝔈` de §4b está definida sobre la capa **rápida** (estados). El proyecto tiene dos capas
(§4.5 del paper). El empoderamiento **de regla** —`I(cambio de regla; regla futura)`,
opcionalidad sobre la propia `S`, no sobre el estado— es el objeto natural para "seguir
jugando" en la etapa 4, y conecta con el análisis de Nash de forma directa: un Nash de
reglas estable = `𝔈`-de-regla **baja** (regla clavada), un ciclo Reina Roja de reglas =
`𝔈`-de-regla **alta**. Desarrollo sugerido: definir `𝔈_S` sobre el flujo lento, mostrar
que se minimiza en los estacionarios de Prop. 6 y se maximiza en las órbitas cerradas de
Prop. 8. Es la versión cuantitativa de `sources/juego-lento-literatura-externa.md §5`
(el ciclo puntúa alto en continuación, bajo en meta).

**Diagnóstico relacionado (Observación 13 del paper, Apéndice D; corregido 2026-08-19,
decía "Observación 8, Apéndice D.3" — números obsoletos, D ya no tiene subsecciones
numeradas):** distingue "certeza
sin muerte" (`H(w)→0`, techo `𝔈>0`) de `</s>` (`H(w)→0`, techo `𝔈=0`) — ambas colapsan en
entropía pero difieren en el techo `ln#{V_i distintos}`. Da un criterio operacional para
distinguir un agente enfocado-pero-vivo de uno muerto mirando no `H(w)` (que colapsa en
ambos) sino la **cardinalidad del rango de valores alcanzables**. En un LLM real: dos
estados con atención igualmente colapsada son distinguibles por si el espacio de salidas
sigue teniendo alfabeto (`𝔈>0`, sigue vivo) o colapsó a un punto (`𝔈=0`, `</s>`). Candidato
a primer diagnóstico medible para el ítem de observabilidad del paper §5 (ítem 8); conecta
el Apéndice G (empoderamiento) con §5, hoy inconexos.

## 5. ⚠ Entropía ≠ complejidad

La entropía máxima es **ruido** (Clase 3); la nula es **orden congelado** (Clase 1). La
complejidad combinatoria vive en entropía **intermedia** (información mutua máxima) — el borde
del caos, Clase 4. "Más entropía" **no** es "más complejo".

## 6. Dónde vive y con qué se conecta

- Definición y rutas: `NUCLEO.md §10`.
- Tabla comparativa (complejidad combinatoria de `S` vs `C`): `cuadro-comparativo-teorias.md`.
- Bibliografía: `bibliografia.md §10` (Hidalgo–Hausmann 2009, Hidalgo 2015) y §11 (redes:
  Barabási–Albert, Watts–Strogatz, Borondo–Hidalgo).
- Es la **complejidad del vector `p` y la matriz `E`** — el lado cuantitativo del encuadre
  `p` (psicología) ↔ `E` (sociología/redes) de `ciencias-sociales-computacionales.md`.

## 7. Sondeo empírico (2026-07-12): la métrica de "optionalidad" es un test nulo, no evidencia

**Corrección post-revisión (Fable, rigor extremo):** la primera redacción de esta
sección decía que el sondeo "NO apoya J.8" y que un caso "la contradice activamente" —
ambas frases son overclaims, en direcciones opuestas. Reescrito.

**Qué se probó.** El laboratorio `ac-lab.html` (AC1D, aún sin commitear) agregó un modo
"combinar Regla A + Regla B" con dos lecturas: complejidad (distancia desde la fila
inicial) y optionalidad (cantidad de filas distintas visitadas). Se corrió un script
standalone (no en el repo — pendiente si se retoma, per convención del proyecto de que
todo resultado citado debe ser regenerable desde `analysis/`) reimplementando el mismo
`step()` y la misma métrica, sobre 6 pares de reglas de Wolfram (90+30, 110+150, 128+90,
30+110, 150+90, 110+30; ancho 81, 200 generaciones, alternando cada k∈{4,8} filas),
comparando "sola" vs "combinada".

```
      pair  alone A  alone B  combined(k=4)  combined(k=8)
  90+30        201      201            201            201
 110+150       201      201            201            201
 128+90          2      201              2              2
  30+110       201      201            201            201
 150+90        201      201            201            201
 110+30        201      201            201            201
```

**Por qué esto es un test nulo, no un resultado negativo.** "Filas distintas visitadas"
tiene un techo duro de generaciones+1=201, y todo par caótico (Clase 3/4) ya está en ese
techo *antes* de cualquier combinación — con ambos brazos de la comparación saturados de
entrada, el experimento no podía en principio detectar un aumento para ningún par de
reglas distintas y no degeneradas. No es que la complejidad no haya subido: es que la
métrica no podía haberlo mostrado aunque hubiera subido.

El caso 128+90 tampoco es evidencia en contra: la regla 128 mata todo soporte finito en
pocos pasos; con k=4 el tablero ya está en el estado absorbente antes de que la regla 90
actúe nunca, y 90 mapea el estado absorbente a sí mismo. "Combinado quedó en 2" es la
afirmación "el estado absorbente es absorbente" — exactamente el caso que J.8
*predeciría* que falla (no había building blocks para combinar, porque la regla 128 ya
los había destruido). Llamarlo contraevidencia es el mismo error que overclaimear a
favor, espejado.

**Se verificó que la alternancia A/B ejecuta correctamente** (divergencia confirmada en
la primera fila producida bajo la regla B, reglas 90/30 producen filas genuinamente
distintas) — eso descarta un bug de implementación, pero no rescata una métrica
conceptualmente saturada.

**Diagnóstico**: "filas distintas visitadas" es un contador de novedad que satura, no
una medida de complejidad combinatoria — inválido para este test, ni a favor ni en
contra de J.8. Si se retoma, hace falta una métrica distinta (complejidad de Kolmogorov
de la secuencia de filas, o el cómputo real de $\mathfrak{E}$, Apéndice G) antes de
volver a intentarlo. **No usar este sondeo como apoyo NI como contraevidencia de J.8 en
el paper.**

## 8. Levenshtein sobre embeddings y la analogía con LLMs — corregido tras rigor extremo

Primera redacción (2026-07-12) tenía dos errores reales, encontrados por revisión Fable:

**(a) Word Mover's Distance NO es una distancia de edición — error de clasificación.**
Kusner, Sun, Kolkin y Weinberger (2015, "From Word Embeddings To Document Distances,"
ICML, pp. 957–966 — cita bibliográfica correcta, el error era matemático no
bibliográfico) es **transporte óptimo** (Earth Mover's Distance) sobre bolsas de
palabras embebidas: invariante al orden, sin inserciones/borrados/sustituciones
alineadas. Literal: WMD no distingue "AB" de "BA". Levenshtein es sensible al orden —
y la sensibilidad al orden es presumiblemente el punto entero de usarlo sobre
configuraciones de AC (Apéndice H.9, corregido 2026-08-19, decía "Apéndice I.3" —
fusionada ahí, un *glider* no es la misma forma en cualquier
orden de celdas). Llamar a WMD "la instancia más citada de la distancia de edición
ponderada" es una clasificación matemática falsa. Retirado.

**Además, error de tipos: $d_{Lev}(C_t,\tilde C)$ de J.9 (y el Lema J.9') está definido
sobre palabras de soporte $w(C)\in A^*$ — secuencias sobre un alfabeto finito. $V=W_v
e_i$ y $N=W_q p$ son vectores individuales en $\mathbb R^d$, no secuencias.** No hay
ningún objeto en la Definición 1 que sea "una secuencia de $V,N$" sobre la que Levenshtein
ponderado pudiera actuar. La frase original ("generaliza directamente ... a los objetos
$V,N$ ya continuos") no está bien tipada. Retirado.

**Versión reparable (no escrita, sólo la nota):** ya que la Definición 1 asigna un
embedding $V_a=W_v e_a$ a cada símbolo $a\in A$, sí se puede definir un costo de
sustitución $c(a,b):=\|V_a-V_b\|$ y obtener una distancia de edición ponderada **sobre
el mismo dominio que J.9** ($A^*$, no $V,N$ directamente), con costos informados por los
embeddings del propio paper. Eso sería una generalización legítima de $d_{Lev}$ — pero
falta verificar que $c$, extendido con costos de inserción/borrado, sea efectivamente
una métrica sobre $A\cup\{\varepsilon\}$ (no es automático). No desarrollado; candidato
real para una futura entrada de Apéndice J, con el nombre correcto ("costos de edición
ponderados por embedding", no Word Mover's Distance).

**(b) LLM y "más tokens = más capacidad": la dicotomía no sobrevive el escrutinio.**
La primera redacción proponía escalado-por-entrenamiento (Kaplan et al. 2020,
arXiv:2001.08361; Hoffmann et al. 2022, arXiv:2203.15556) como la analogía incorrecta de
J.8 ("mecanismo estadístico") y aprendizaje-en-contexto (Brown et al. 2020,
arXiv:2005.14165, GPT-3) como la correcta ("mecanismo combinatorio"). Las tres citas
bibliográficas son correctas; la dicotomía no lo es: el propio hallazgo central de Brown
et al. es que la capacidad de ICL **emerge del escalado de entrenamiento** — no son dos
mecanismos independientes, uno es una capacidad producida por el otro. No hay ningún
criterio formal en la nota que haga pegar las etiquetas "estadístico" vs "combinatorio",
y no hay ningún puente formal entre "tokens en el prompt" y $\mathfrak{E}\le\ln|\mathcal
A|$ (Apéndice G) — ningún mapeo de tokens de prompt a elementos de $\mathcal A$, ninguna
lectura de precisión few-shot como información mutua $I(\text{acción};\text{estado})$.
Degradado a nota de precaución, no a distinción de mecanismos: si algún fenómeno de LLM
es análogo a J.8, el aprendizaje en contexto (Brown et al. 2020) está más cerca por
*cuándo* entran los tokens (en el momento de actuar, no de entrenar) — pero es una
analogía por parecido, no una identificación, y no se propone para el paper sin más
desarrollo.

**Estado tras la corrección**: ninguna de las dos ideas (a)/(b) está lista para
`manuscript/paper.md`. (a) tiene una versión reparable identificada y anotada arriba,
pendiente de desarrollo. (b) queda como nota de precaución, sin puente formal — no
proponer para el paper sin resolver el vínculo con $\mathfrak{E}$ primero.

## 9. La versión reparable de (a), desarrollada (2026-07-12) — distancia entre C o entre S, misma construcción

Pedido del usuario: "quiero destacar la distancia entre $C$ (formas) o $S$ (conocimiento)".
La construcción de abajo da **un solo lema** que sirve para ambas lecturas, porque la
única entrada que cambia es qué matriz de embedding se usa — $W_k$ da distancia entre
formas (lado $C$), $W_v$ da distancia entre perfiles de valores (lado $S$, ya que
$S=V\cdot N$ usa $V_i:=W_v e_i$). **Estado: derivado acá, NO revisado aún por Fable con
rigor extremo — no proponer para el paper todavía.**

**Construcción.** Sea $A$ un alfabeto finito, con un embedding fijo $e_a\in\mathbb
R^{d_e}$ asignado a cada $a\in A$, **distintos dos a dos** ($e_a\neq e_b$ para $a\neq
b$ — hipótesis que Definición 1 no provee y hay que agregar a mano: sin ella ningún
$\phi$ puede separar símbolos). Sea $\phi:=W(\cdot)$ para $W=W_k$ (lado $C$, da
$C_a:=\phi(a)$) o $W=W_v$ (lado $S$, da $V_a:=\phi(a)$) — Definición 1 no garantiza
$d\ge d_e$, así que $\phi$ no es inyectiva en $\mathbb R^{d_e}$ en general, pero **sí lo
es genéricamente sobre el conjunto finito $\{e_a\}$**: el conjunto de matrices $W$ que
identifican algún par ($We_a=We_b$, $a\neq b$) es una unión finita de subespacios
propios de $\mathbb R^{d\times d_e}$, de medida de Lebesgue nula — la inyectividad
requiere $e_a-e_b\notin\ker W$ para todo par, no sólo $e_a\notin\ker W$. Suponer
también $\phi(a)\neq0$ para todo $a$ (genérico igual, dado $e_a\neq0$). Fijar un
símbolo vacío $\varepsilon\notin A$ con $\phi(\varepsilon):=0$. Definir el costo
elemental $c:(A\cup\{\varepsilon\})^2\to\mathbb R_{\ge0}$ por
$c(x,y):=\|\phi(x)-\phi(y)\|$ (norma euclídea), y la distancia de edición ponderada
$d_\phi(w,w')$ sobre $A^*$ como el costo mínimo de alineación bajo $c$ (sustituciones,
inserciones y borrados, cada uno con costo $c$ contra $\varepsilon$).

> **Lema (distancia de edición ponderada por embedding es una métrica).** Bajo las
> hipótesis de arriba, (i) $c$ restringido a $A\cup\{\varepsilon\}$ es una métrica —se
> hereda de la norma euclídea en $\{\phi(a):a\in A\}\cup\{0\}\subset\mathbb R^d$, y la
> inyectividad de $\phi$ en $\{e_a\}$ más $\phi(a)\neq0$ da la identidad de
> indiscernibles—; (ii) en consecuencia $d_\phi$ es una métrica en $A^*$ (Wagner y
> Fischer, 1974, *JACM* 21(1), 168–173: si los costos elementales forman una métrica en
> el alfabeto extendido, la distancia de edición inducida es una métrica en las
> cadenas); (iii) cocientando por traslación exactamente como en el Lema J.9' ($w(C)$,
> la palabra de soporte), la métrica inducida
> $\bar d_\phi([C],[C']):=d_\phi(w(C),w(C'))$ está bien definida en clases; (iv) si
> $\phi$ manda todo símbolo a vectores ortonormales de norma $r$ (caso one-hot,
> $d\ge|A|$ — hipótesis que también hay que agregar, Definición 1 no la da), entonces
> $d_\phi$ es **bi-Lipschitz equivalente** a Levenshtein clásico ($r\cdot d_{Lev}\le
> d_\phi\le\sqrt2\,r\cdot d_{Lev}$) — **no** una versión reescalada exacta: el costo de
> sustitución da $\sqrt2\,r$ pero el de borrado/inserción da $r$, una razón $\sqrt2:1$
> que ningún reescalado uniforme colapsa a la razón $1:1$ de Levenshtein. El Lema J.9'
> **no** es, entonces, un caso particular exacto de este Lema — comparten topología y
> mismo conjunto de ceros (mismo cociente por traslación bien definido), pero son
> distancias distintas, no una la especialización de la otra.
>
> *Demostración de (i).* Simetría y $c(x,x)=0$ son inmediatas. $c(x,y)=0\Rightarrow
> \phi(x)=\phi(y)\Rightarrow x=y$ por inyectividad de $\phi$ en $\{e_a\}$ y por
> $\phi(a)\neq0$ si $x=\varepsilon,y=a$ (o viceversa). Desigualdad triangular: heredada
> de la norma euclídea, $\|\phi(x)-\phi(z)\|\le\|\phi(x)-\phi(y)\|+\|\phi(y)-\phi(z)\|$
> para cualesquiera $x,y,z\in A\cup\{\varepsilon\}$ — incluidos los casos mixtos
> ($x=\varepsilon$ o $y=\varepsilon$), que son exactamente donde fallan las versiones
> ingenuas de este argumento. $\blacksquare$
>
> *Demostración de (ii).* Wagner y Fischer (1974) prueban que si $c$ es métrica en el
> alfabeto extendido, toda alineación monótona $u\to w$ compuesta con una $w\to v$ da
> una alineación monótona $u\to v$ de costo acotado por la suma, usando la desigualdad
> triangular de $c$ (incluidos los casos mixtos contra $\varepsilon$, que (i) ya
> garantiza); el mínimo sobre alineaciones hereda esa cota, dando la desigualdad
> triangular de $d_\phi$. Simetría y $d_\phi(u,v)=0\Leftrightarrow u=v$ se heredan
> directo de (i). No es un resultado nuevo de este paper — cita correcta: Wagner y
> Fischer (1974), no "folklore".
>
> *Demostración de (iii).* Idéntica a la del Lema J.9' — $w(C)$ es invariante por
> traslación por construcción; el resto son los axiomas de (ii) heredados a clases.
> $\blacksquare$

**Corrección post-revisión (segunda pasada de Fable):** la matemática del Lema es
agnóstica a qué matriz se usa, pero las dos "lecturas" de abajo **no son simétricas**
bajo la propia mecánica del paper — decirlo como "misma construcción, sin cambiar una
línea" fue un overclaim de encuadre, no un error del Lema en sí. Corregido:

**Lectura para $C$ (formas), motivación débil.** $\phi=W_k$, $c(a,b)=\|C_a-C_b\|$. Pero
Observación 1 (§2.1) dice que las claves $C_i$ entran a la atención **sólo** a través
de $\langle N,C_i\rangle$: dos claves a distancia euclídea grande pueden dar la misma
valencia si difieren en una dirección ortogonal a $N$. La geometría que
$\|C_a-C_b\|$ mide no es, en general, la que la atención efectivamente usa — la
comparación operacionalmente motivada sería la pseudo-métrica dependiente de consulta
$|\langle N,C_a-C_b\rangle|$, no la euclídea plana. $\|C_a-C_b\|$ sigue siendo una
métrica legítima (el Lema no lo necesita), pero es una elección, no la que el resto del
paper ya usa.

**Lectura para $S$ (conocimiento), mejor motivada, con una precisión.** $\phi=W_v$,
$c(a,b)=\|V_a-V_b\|$ — los valores $V_i$ entran a $b=\sum_i w_iV_i$ **linealmente**, así
que $\|V_a-V_b\|$ sí acota genuinamente la perturbación de la conducta $b$ si se
cambia un token por otro. Pero ojo: $S=\sum_i e^{\alpha_i/T}V_i$ (Definición 2) depende
también de los pesos $w_i$, no sólo de los valores — $d_\phi$ sobre secuencias de $V$ es
una distancia entre **perfiles de valores disponibles**, no una distancia entre valores
de $S$ ya calculados. Motivación real, pero la etiqueta "distancia entre $S$" en el
título de esta sección es más fuerte que lo que el Lema entrega.

**Estado del ítem (i) de J.8** ("falta formalizar la combinatoria de tokens como un
objeto matemático único del que $S=V\cdot N$, $C=\{C_i\}$... sean casos particulares"):
este Lema da una construcción matemática compartida, pero no cierra el ítem — las dos
lecturas están motivadas de forma distinta y con fuerza distinta (S: fuerte; C: débil),
no son "el mismo objeto visto dos veces". Ítem (i) sigue abierto, ahora con más
precisión sobre por qué.

**Qué falta todavía:** (1) ✅ revisión de rigor extremo completada (segunda pasada,
Fable) — encontró y esta edición corrigió: la hipótesis de $e_a$ distintos faltante, el
paréntesis erróneo sobre el núcleo, la cita "folklore" (era Wagner y Fischer, 1974), y
el error real en (iv) ("caso particular" era falso, ahora bi-Lipschitz); (2) decidir si
el Lema entra al paper como una entrada nueva de Apéndice J o como generalización
directa del Lema J.9' ya existente (más limpio, evita
duplicar maquinaria); (3) el caso 2D (Conway) sigue abierto exactamente como ya lo deja
J.9 — este Lema no lo resuelve, sólo generaliza el caso 1D a costos por embedding.

## 10. Codimensión de generación del autoespacio (2026-07-13) — "token necesario para generar el autovector", versión rigurosa

Pedido del usuario: conectar la distancia de edición de tokens con "identidad como
autovalor" (ya real en el paper: continuación, $|\lambda|=1$, Apéndice B/Proposición 4)
y con "cuántos tokens hacen falta para generar el autovector". Reencuadrado como
distancia entre el span actual de tokens y el autoespacio objetivo, no como distancia a
un escalar — la versión que sí es una pregunta bien definida.

**Hipótesis, explícitas (verificadas por Fable, segunda ronda del 2026-07-13):**
- **(H0, resuelta: implícita, no sólo plausible.)** $d=d_p$ no está escrito en ningún
  lado del paper, pero está **forzada** por la propia Definición 1: $p_{t+1}=p_t+\eta
  b_t$ suma $b\in\mathbb R^d$ con $p\in\mathbb R^{d_p}$, y Apéndice B/Proposición 4 tratan
  $J=\partial F/\partial p|_{p^\star}$ como actuando en ese mismo espacio que $b$ mueve —
  el paper sólo tiene sentido dimensional si $d=d_p$. Esto no es un supuesto nuevo de
  esta sección; es un hueco de tipado ya presente en la Definición 1 del paper mismo
  (nunca dice "$d=d_p$" explícitamente), que valdría la pena agregar ahí como una línea,
  independientemente de si esta sección avanza.
- **(H1)** $J\in\mathbb R^{d\times d}$: el Jacobiano de la Proposición 4/Apéndice B en un
  punto fijo $p^\star$.
- **(H2)** $E_\lambda\subseteq\mathbb R^d$: el autoespacio (generalizado si $J$ no
  diagonaliza) asociado a los autovalores de $J$ con $|\lambda|$ más cercano al umbral
  1 — la dirección que decide si la continuación converge, cicla o escapa.
- **(H3)** $\mathcal V:=\text{span}\{V_a:a\in A\}\subseteq\mathbb R^d$, $A$ finito,
  $V_a:=W_ve_a$ (Definición 1).

**Definición.** La *codimensión de generación* es $g(\mathcal V,E_\lambda):=\dim
E_\lambda-\dim(E_\lambda\cap\mathcal V)$ — cuántas dimensiones de $E_\lambda$ ninguna
combinación $b=\sum w_iV_i$ puede alcanzar.

**Corrección (Fable, segunda ronda, 2026-07-13): la mitad "sólo si" de (ii) era falsa.**
Contraejemplo que la tumbó, $d=3$: $E_\lambda=\text{span}(e_1,e_2)$,
$\mathcal V=\text{span}(e_1+e_3)$ ($\mathcal V\cap E_\lambda=\{0\}$, $g=2$). Agregar
$V_{a^*}=e_3$: $V_{a^*}\notin\mathcal V$ y $V_{a^*}\notin E_\lambda$, pero
$\mathcal V'=\text{span}(e_1+e_3,e_3)=\text{span}(e_1,e_3)$, y $\mathcal V'\cap
E_\lambda=\text{span}(e_1)$ — $g$ baja a 1. Un token **fuera** de $E_\lambda$ cerró la
brecha, combinándose con lo que ya había en $\mathcal V$. La condición correcta no es
"$V_{a^*}\in E_\lambda$" sino que **alguna combinación** de $V_{a^*}$ con vectores ya en
$\mathcal V$ caiga en $E_\lambda$.

> **Proposición (corregida).** Bajo (H0)–(H3): (i) $g\ge0$, con $g=0$ syss
> $E_\lambda\subseteq\mathcal V$ (la conducta puede apuntar, en principio, en cualquier
> dirección que decida la propia continuación); (ii) agregar un token nuevo
> $a^*\notin A$ con $V_{a^*}\notin\mathcal V$ reduce $g$ en exactamente 1 si
> $V_{a^*}\in E_\lambda\setminus(\mathcal V\cap E_\lambda)$ (**suficiente, no
> necesario** — la condición necesaria y suficiente es
> $(\mathcal V+\text{span}(V_{a^*}))\cap E_\lambda\supsetneq\mathcal V\cap E_\lambda$,
> que puede darse aun con $V_{a^*}\notin E_\lambda$, ver contraejemplo arriba); en
> cualquier caso, agregar un generador nunca sube $\dim(\mathcal V\cap E_\lambda)$ en
> más de 1 por paso; (iii) el número mínimo de tokens nuevos para llevar $g$ a 0,
> elegidos óptimamente, es exactamente $g$ — cota ajustada (no sólo inferior) **si los
> tokens nuevos pueden elegirse libremente en $E_\lambda$**; si están restringidos a
> $\{W_ve_a: a\text{ nuevo}\}$ (el mecanismo real del paper), $g$ es sólo cota inferior.
> $g$ es **direccional** (no simétrica: $g(\mathcal V,E_\lambda)\neq g(E_\lambda,
> \mathcal V)$ en general) y no es una métrica (sin desigualdad triangular).
>
> *Demostración.* (i) $\dim(E_\lambda\cap\mathcal V)\le\dim E_\lambda$, trivial. (ii,
> suficiencia) Sea $\mathcal V':=\mathcal V+\text{span}(V_{a^*})$. Si $V_{a^*}\in
> E_\lambda\setminus\mathcal V$: es un vector de $E_\lambda$ no cubierto por la
> intersección anterior y linealmente independiente de $\mathcal V$, así que
> $\dim(\mathcal V'\cap E_\lambda)=\dim(\mathcal V\cap E_\lambda)+1$. (ii, cota superior
> general) Para cualquier $V_{a^*}$, $\dim(\mathcal V'\cap E_\lambda)\le\dim(\mathcal
> V\cap E_\lambda)+1$ — agregar un solo generador no puede subir la dimensión de la
> intersección en más de 1, por la fórmula de dimensión de suma de subespacios aplicada
> a $\mathcal V'=\mathcal V+\text{span}(V_{a^*})$, sin necesidad de que $V_{a^*}\in
> E_\lambda$. (iii) Tomar una base $\{u_1,\dots,u_g\}$ de un complemento de
> $E_\lambda\cap\mathcal V$ dentro de $E_\lambda$; en el paso $j$, $u_j\notin\mathcal
> V_{j-1}$ (si lo estuviera, contradiría que $\{u_1,...,u_g\}$ es base de complemento,
> independiente por construcción), así que la parte de suficiencia de (ii) aplica en
> cada paso sin problemas de orden; $g$ pasos alcanzan $g=0$. Ningún conjunto de menos
> de $g$ vectores nuevos puede lograrlo, por la cota superior general de (ii) aplicada
> iterativamente (cada paso sube la intersección en a lo sumo 1). $\blacksquare$

**Qué NO es esto — precisión de nombres.** Pese al pedido original de "distancia de
Levenshtein al autovalor", $g$ **no es una distancia de edición** en el sentido de la
Sección 9 ($d_\phi$): no hay alineación de secuencias, es conteo de dimensión de
subespacios — emparentado con los ángulos principales entre $\mathcal V$ y $E_\lambda$
($g$ = cantidad de ángulos principales no nulos, cuando $\dim\mathcal V\ge\dim
E_\lambda$; verificado, no sólo sugerido) pero no una distancia/métrica en sí (no es
simétrica, no cumple desigualdad triangular). Llamarlo "distancia de Levenshtein" sería
el mismo error de clasificación
ya corregido en la Sección 8 con Word Mover's Distance — evitado acá a propósito. $g$ y
$d_\phi$ son cantidades relacionadas en espíritu (ambas miden "cuántas ediciones de
tokens hacen falta") pero **no están conectadas formalmente** en esta sesión — unificar
codimensión de subespacio con distancia de edición de secuencias es trabajo genuino no
hecho acá.

**Conexión con J.8, honesta.** Cierra parcialmente el ítem (i) de J.8 ("formalizar la
combinatoria de tokens... de la que $S=V\cdot N$... sea caso particular") desde un
ángulo distinto al de la Sección 9: no unifica $S$ y $C$ bajo una métrica común, pero da
la primera cantidad de esta sesión donde "buscar más tokens = buscar más capacidad"
tiene un **lema demostrado, interno a (H0)–(H3)** (Proposición arriba, corregida), en vez
de sólo una analogía — pero "exacto" es relativo a ese marco acotado, no un resultado
general; el puente con $\mathfrak{E}\le\ln|\mathcal A|$ (Apéndice G) sigue sin
formalizar.

**Estado tras revisión (Fable, segunda ronda, 2026-07-13):** (H0) resuelta (implícita,
forzada por Definición 1 — hueco de tipado que en verdad vive en el paper, no en esta
sección). (i) y (iii) correctas y demostradas. (ii) tenía un error real (la mitad "sólo
si" del bicondicional), corregido arriba con contraejemplo explícito y la condición
correcta. $g$ está identificada con precisión (ángulos principales, no Levenshtein, no
métrica). Cuarta ronda de revisión de esta sesión, cuarto error real encontrado y
corregido — patrón consistente: nada de lo escrito en el primer intento sobrevivió sin
al menos una corrección sustancial. Sigue sin proponerse para `manuscript/paper.md`;
el material vive únicamente en este archivo de trabajo.

## 11. El eslabón perdido: Sección 10 es controlabilidad de Kalman, versión estática (2026-07-13)

Pedido del usuario: buscar bibliografía, encontrar el eslabón perdido, y usarlo para
cerrar (H0) y (H4) — sin tocar el ítem 3 (puente con $\mathfrak{E}$, dejado explícitamente
para después). Encontrado, verificado por búsqueda (no de memoria):

**El eslabón: Kalman, R. E. (1960). "On the general theory of control systems."
Proceedings of the First International Congress of IFAC, Moscú. Formalizado en Kalman,
R. E. (1963). "Mathematical description of linear dynamical systems." *SIAM Journal on
Control*, 1(2), 152–192.** El criterio de rango de Kalman: un sistema lineal
$\dot x = Ax+Bu$ es controlable syss la matriz de controlabilidad
$\mathcal C=[B,AB,A^2B,\dots,A^{n-1}B]$ tiene rango completo $n$ — el subespacio
alcanzable desde el origen combinando las direcciones de entrada $B$ (y sus imágenes
bajo $A$) es exactamente $\text{im}(\mathcal C)$.

**La Sección 10 es el caso estático de este criterio.** El paper no itera $A^kB$: la
conducta $b=\sum_iw_iV_i$ ya alcanza, en una sola combinación, todo $\text{span}\{V_i\}$
— es controlabilidad de Kalman con matriz de entrada $B:=[V_{a_1}|\cdots|V_{a_{|A|}}]$ y
**sin dinámica iterada** ($\mathcal C=B$, el caso degenerado de un solo bloque). La
condición $g=0$ (Sección 10) es exactamente "$E_\lambda\subseteq\text{im}(B)$" —
alcanzabilidad de Kalman del autoespacio relevante, no de todo el espacio de estado. Esto
da nombre correcto y cita real a lo que la Sección 10 llamaba, sin precedente, "codimensión
de generación": es la **codimensión del subespacio alcanzable de Kalman relativa al
autoespacio objetivo**, un objeto con 65 años de literatura de control detrás (incluyendo
resultados de robustez, genericidad de controlabilidad, y el criterio de Hautus — Hautus,
M. L. J. (1969), "Controllability and observability conditions of linear autonomous
systems" — candidato citable para versiones futuras si hace falta un criterio equivalente
en términos de autovalores de $J$ en vez de rango de $\mathcal C$).

**Cierra (H0) y (H4), como pidió el usuario:**

- **(H0) → propuesta de línea para Definición 1** (no aplicada aún — pendiente de
  aprobación): agregar, tras fijar $W_q\in\mathbb R^{d\times d_p}$,
  $W_k,W_v\in\mathbb R^{d\times d_e}$: *"Se asume $d=d_p$, de modo que la conducta
  $b\in\mathbb R^d$ y el estado $p\in\mathbb R^{d_p}$ viven en el mismo espacio y
  $p_{t+1}=p_t+\eta b_t$ está bien definida."* Una línea, sin cambiar ningún resultado
  ya probado (todo lo demostrado en el cuerpo ya lo asume implícitamente, per el hallazgo
  de Fable) — sólo lo hace explícito.

- **(H4) → hipótesis de controlabilidad completa, con nombre correcto:** el caso "$g$ es
  cota ajustada, no sólo inferior" (Sección 10, ítem iii) es exactamente pedir que $B$
  (la matriz cuyas columnas son los $V_a$ disponibles) tenga **rango suficiente para
  cubrir $E_\lambda$** — no controlabilidad completa del espacio entero ($\text{rango}
  (B)=d$), sólo relativa al autoespacio de interés ($E_\lambda\subseteq\text{im}(B)$
  tras agregar los $g$ tokens). Formalmente: *(H4) existen $e_{a_1^*},\dots,e_{a_g^*}$
  tales que $\{W_ve_{a_j^*}\}_{j=1}^g$ es una base de un complemento de
  $E_\lambda\cap\mathcal V$ en $E_\lambda$* — es decir, que el rango de $W_v$ (no sólo
  su inyectividad en el alfabeto actual) alcance para generar esas direcciones
  específicas. Sin este supuesto, $g$ sigue siendo sólo cota inferior (Sección 10, ítem
  iii, ya lo decía correctamente) — (H4) es la condición exacta bajo la cual la cota es
  ajustada, nombrada y separada de (H0)-(H3) por primera vez acá.

**Qué NO se tocó, a propósito:** el puente con $\mathfrak{E}\le\ln|\mathcal A|$ (Apéndice
G) — ítem 3 del pedido anterior — sigue completamente abierto, sin desarrollar. La
literatura de controlabilidad SÍ tiene una noción de "coste de control"/energía mínima
(el gramiano de controlabilidad, $W_c=\int_0^t e^{A\tau}BB^\top e^{A^\top\tau}d\tau$) que
en principio podría ser el puente formal buscado entre "cuántos tokens hacen falta"
(Sección 10/11, aquí) y "cuánta opcionalidad futura queda" ($\mathfrak{E}$, Apéndice G)
— el gramiano de controlabilidad y el empoderamiento son, en la literatura de control
óptimo/RL, objetos conocidos por estar relacionados (el gramiano acota la energía
necesaria para alcanzar un estado; $\mathfrak{E}$ mide cuánta información hay entre
acción y estado futuro) — pero esa conexión exacta no se buscó ni se verificó en esta
sesión. Candidato real para una futura Sección 12, no desarrollado acá.

**Estado**: (H0) y (H4) formalizadas con nombre y cita correctos (Kalman 1960/1963,
Hautus 1969 como candidato secundario). (H0) lista para proponerse como una línea en
Definición 1 — pendiente de tu aprobación antes de tocar `manuscript/paper.md`. (H4) es
una hipótesis nueva, explícita, que antes estaba implícita y sin nombrar en el ítem
(iii) de la Sección 10. Ítem 3 (puente con $\mathfrak{E}$) permanece, a propósito, sin
tocar.

## 12. Intento del ítem 3: puente entre $g$ y $\mathfrak{E}$, vía Gramiano de controlabilidad (2026-07-13)

Pedido del usuario: retomar el ítem dejado abierto a propósito en la Sección 11. Cita
real encontrada por búsqueda (no de memoria): **Tiomkin, S., Polani, D. y Tishby, N.
(2017). "Control Capacity of Partially Observable Dynamic Systems in Continuous Time."**
arXiv:1701.04984 — **verificado leyendo el texto completo (Fable, segunda ronda), no
sólo el resumen**: calculan $I[u(0\to T);y(T)]=\ln(|\Sigma_y(T)|/|\Sigma_{y|u}(T)|)$
(su ec. 19), optimizada por *water-filling* generalizado (ec. 57) sobre términos
pesados por el Gramiano $W(A,b_m,T)=\int_0^Tw(t)w'(t)\,dt$ (ec. 31) — **asumiendo
Gramiano de rango completo en todo el paper; el caso deficiente de rango ($g>0$ en
nuestra notación) no está tratado por ellos**, sólo sirve como marco, no como fuente
directa de la conjetura de abajo (ver más abajo por qué la conjetura no depende de
leer su fórmula). También: Salge, C., Glackin,
C. y Polani, D. (2012). "Approximation of empowerment in the continuous domain."
*Advances in Complex Systems* — empoderamiento como función lineal del Gramiano para
horizontes infinitesimales.

**Qué conexión se puede afirmar con la rigurosidad que esta sesión viene exigiendo — la
versión débil, no la fuerte.** Tiomkin, Polani y Tishby dan una fórmula cerrada de
capacidad de control en términos de determinantes/log-determinantes de covarianzas
construidas sobre el Gramiano — **no verificada línea a línea en esta sesión** (el paper
no se leyó completo, sólo su resumen y relación con Gramianos, vía búsqueda). Lo único
**Verificado (Fable, segunda ronda): la parte "soporte cero" NO depende de leer la
fórmula de Tiomkin et al. — es teoría de la información elemental.** Si el proceso de
acciones no tiene ninguna influencia causal sobre la proyección del estado en un
subespacio (por rango deficiente de $B=[V_a]$, $g>0$), entonces
$I(\text{acciones};\Pi\cdot\text{estado})=0$ trivialmente, para cualquier canal,
gaussiano o no — la cita de Tiomkin et al. da el marco (Gramiano, *water-filling*), no
la demostración de esta parte. **Corrección de alcance, encontrada en la revisión:** el
argumento es exacto para horizonte $k=1$ (un paso); Apéndice G define
$\mathfrak{E}$ con horizonte $k$ general (acción$_{1:k}$), y para $k>1$ una dirección no
cubierta por $\mathcal V$ sola puede volverse alcanzable vía dinámica iterada
($AV_a$, $A^2V_a$,...) salvo que el complemento no cubierto sea **invariante** bajo $J$
— automático sólo si $\dim E_\lambda=1$ (autovalor simple). Es decir:

> **Conjetura (parte de soporte-cero: demostrada, es MI elemental; parte de horizonte:
> restringida a $k=1$ o a $E_\lambda$ invariante de dimensión 1).** Si
> $g(\mathcal V,E_\lambda)>0$ (Sección 10) y el horizonte de empoderamiento es $k=1$ (o
> $\dim E_\lambda=1$), entonces el empoderamiento efectivo del agente, restringido a la
> parte de $E_\lambda$ no cubierta por $\mathcal V$, es idénticamente cero — el agente
> no tiene ninguna influencia informacional sobre si su propia continuación converge,
> cicla o escapa en esa dirección específica, sin importar qué política de acción
> $p(\text{acción})$ elija, para ese horizonte. Para $k>1$ con $\dim E_\lambda>1$, la
> dinámica iterada puede recubrir la dirección — la conjetura NO se extiende sin una
> hipótesis de invariancia adicional, no verificada acá. Cerrar la brecha ($g\to0$,
> agregando tokens per Sección 10/11) sigue siendo condición **necesaria** (no se sabe
> si suficiente) para $\mathfrak{E}>0$ en esa dirección, en el caso $k=1$.

**Por qué esto es más débil que "cerrar $g$ aumenta el techo $\mathfrak{E}\le\ln|\mathcal
A|$" (lo que J.8 originalmente quería) — y por qué la versión débil es la que se puede
defender hoy:** el techo $\ln|\mathcal A|$ es una cota **agregada** sobre todo el canal
acción-estado; el argumento de rango-deficiente sólo da una afirmación de **soporte**
(cero información en una dirección específica), no una relación cuantitativa entre $g$ y
el valor numérico de $\mathfrak{E}$. Pasar de "cero en una dirección" a "el techo agregado
sube al cerrar $g$" requeriría la fórmula exacta de Tiomkin et al. — no verificada acá.
No inflar la conjetura de arriba a más de lo que dice.

**Estado tras revisión (Fable, segunda ronda, 2026-07-13 — leyó el texto completo de
Tiomkin et al. vía ar5iv, no sólo el resumen):** primera sección de la noche que
sobrevivió sin una afirmación falsa — sólo omisiones de alcance, ya corregidas arriba.
Confirmado: (1) la fórmula real de Tiomkin et al. (ec. 19, 31, 57 — log-det ratio +
water-filling sobre el Gramiano) leída y citada con precisión; (2) el resultado
"soporte-cero" no depende de su fórmula — es información mutua elemental, más sólido
de lo que el primer borrador pensaba, no menos; (3) el mapeo estático→dinámico
identificó una restricción real (horizonte $k=1$ o $E_\lambda$ invariante de dimensión
1), ya incorporada a la conjetura arriba. Calificación: 4/5 para la conjetura en su
forma $k=1$; sigue siendo conjetura (no demostración), y la versión fuerte (techo
agregado $\mathfrak{E}\le\ln|\mathcal A|$ sube al cerrar $g$) sigue sin puente,
correctamente sin reclamar más.

## 13. Borrador final, limpio, listo para revisión previa a incorporar al paper (2026-07-13)

Sin narración de correcciones — sólo el resultado final de las Secciones 9–11, en el
registro de Apéndice J (J.1–J.9). Sección 12 deliberadamente NO incluida (sigue siendo
conjetura, no lista). Esto todavía no está en `manuscript/paper.md` — es el texto
propuesto, para tu revisión antes de mover una sola línea.

---

**Propuesta de línea para Definición 1** (insertar tras la ecuación de $b$ y
$p_{t+1}=p_t+\eta b_t$, antes de "El *transformer* estándar es la instancia $T=\sqrt d$"):

> Se asume $d=d_p$, de modo que la conducta $b\in\mathbb R^d$ y el estado
> $p\in\mathbb R^{d_p}$ viven en el mismo espacio y la actualización
> $p_{t+1}=p_t+\eta b_t$ está bien definida.

---

**J.10 (propuesta, alcanzabilidad de Kalman aplicada al autoespacio de continuación).**
Apéndice B/Proposición 4 decide la libertad-de-continuación por el radio espectral
$\rho(J)$ del Jacobiano en el punto fijo; el autoespacio $E_\lambda$ asociado a los
autovalores más cercanos al umbral $|\lambda|=1$ es la dirección que efectivamente
decide si la continuación converge, cicla o escapa. Pero la conducta $b=\sum_iw_iV_i$
sólo puede apuntar dentro de $\mathcal V:=\text{span}\{V_a:a\in A\}$ — el espacio
generado por los tokens de valor $V_a=W_ve_a$ (Definición 1) que el agente tiene
disponibles. Si $E_\lambda\not\subseteq\mathcal V$, hay direcciones que deciden la
propia continuación que ninguna combinación de tokens disponibles puede alcanzar. Esto
es una instancia estática (sin dinámica iterada — un solo paso $b$ ya combina todos los
tokens disponibles) del criterio de rango de controlabilidad de Kalman (1960; 1963,
*SIAM Journal on Control* 1(2), 152–192): la matriz de controlabilidad se reduce, en
este caso, a la matriz de generadores $B=[V_{a_1}|\cdots|V_{a_{|A|}}]$ sola, sin los
términos iterados $AB,A^2B,\ldots$

> **Lema (codimensión de generación).** Sea $\mathcal V:=\text{span}\{V_a:a\in A\}
> \subseteq\mathbb R^d$ y $E_\lambda\subseteq\mathbb R^d$ el autoespacio de $J$ de la
> Proposición 4 asociado a los autovalores más cercanos a $|\lambda|=1$. Definir
> $g(\mathcal V,E_\lambda):=\dim E_\lambda-\dim(E_\lambda\cap\mathcal V)$. Entonces:
> (i) $g\ge0$, con $g=0$ syss $E_\lambda\subseteq\mathcal V$; (ii) agregar un token
> nuevo $a^*\notin A$ con $V_{a^*}\notin\mathcal V$ nunca sube $\dim(E_\lambda\cap
> \mathcal V)$ en más de 1, y lo sube en exactamente 1 si $V_{a^*}\in
> E_\lambda\setminus\mathcal V$ (condición suficiente, no necesaria — un token fuera de
> $E_\lambda$ puede también cerrar la brecha si se combina con vectores ya en
> $\mathcal V$ para caer en $E_\lambda$); (iii) el número mínimo de tokens nuevos para
> llevar $g$ a 0 es exactamente $g$, elegidos óptimamente de una base de un complemento
> de $E_\lambda\cap\mathcal V$ dentro de $E_\lambda$ — cota ajustada si los tokens
> pueden elegirse libremente en $E_\lambda$; si están restringidos a la imagen real de
> $W_v$ sobre nuevos símbolos, $g$ es sólo cota inferior.
>
> *Demostración.* (i) Trivial, $\dim(E_\lambda\cap\mathcal V)\le\dim E_\lambda$. (ii)
> Para $\mathcal V':=\mathcal V+\text{span}(V_{a^*})$: en general
> $\dim(\mathcal V'\cap E_\lambda)\le\dim(\mathcal V\cap E_\lambda)+1$ (un solo
> generador nuevo no puede subir la dimensión de la intersección en más de 1, por la
> fórmula de dimensión de suma de subespacios); si además $V_{a^*}\in
> E_\lambda\setminus\mathcal V$, es un vector de $E_\lambda$ no cubierto por la
> intersección anterior y linealmente independiente de $\mathcal V$, así que la cota se
> alcanza con igualdad. (iii) Tomar una base $\{u_1,\ldots,u_g\}$ de un complemento de
> $E_\lambda\cap\mathcal V$ dentro de $E_\lambda$; en cada paso $j$, $u_j$ satisface la
> condición suficiente de (ii) relativa al span ya construido, así que $g$ pasos
> alcanzan $g(\mathcal V,E_\lambda)=0$; ningún conjunto de menos de $g$ vectores puede
> lograrlo, por la cota superior de (ii) aplicada iterativamente. $\blacksquare$

*Falta para ser resultado:* (a) verificar bajo qué condiciones sobre $W_v$ (rango,
dimensión $d_e$) la cota de (iii) es ajustada y no sólo inferior en el mecanismo real
del paper, no sólo bajo elección libre; (b) el criterio de Hautus (1969,
*Controllability and observability conditions of linear autonomous systems*) da una
versión equivalente en términos de autovalores de $J$ directamente, posiblemente más
natural para conectar con la Proposición 4 — no desarrollado; (c) si cerrar $g$ tiene
alguna relación con el empoderamiento $\mathfrak E$ de Apéndice G es, por ahora, una
pregunta abierta, no una consecuencia de este Lema.

---

**Addendum a J.9 (distancia de edición ponderada por embedding, generaliza el Lema
J.9').** El Lema J.9' usa costo 0/1 (Hamming implícito). Generaliza a: sea $\phi:A\to
\mathbb R^d$ un embedding con $\phi(a)\ne\phi(b)$ para $a\ne b$ (inyectivo en $A$,
genérico dado $W$ y $\{e_a\}$ distintos) y $\phi(a)\ne0$; fijar $\phi(\varepsilon):=0$;
$c(x,y):=\|\phi(x)-\phi(y)\|$. La distancia de edición ponderada $d_\phi$ resultante
sobre $A^*$ es una métrica (Wagner y Fischer, 1974, *JACM* 21(1), 168–173: costos
elementales que forman una métrica en el alfabeto extendido inducen una métrica en las
cadenas), y cocienta a clases por traslación exactamente como J.9'. Aplicada con
$\phi=W_k$ da distancia entre formas $C$; aplicada con $\phi=W_v$ da distancia entre
perfiles de valores que alimentan $S=V\cdot N$ — dos aplicaciones de la misma
construcción, motivadas de forma distinta (los valores entran a $b$ linealmente, así
que $\|V_a-V_b\|$ acota perturbación de conducta; las claves sólo entran vía
$\langle N,C_i\rangle$, así que $\|C_a-C_b\|$ euclídea es una elección, no la geometría
que la atención usa). *Falta para ser resultado:* extender a Conway (2D) exige
cocientar también por rotación/reflexión (grupo diedral), no automático.

## 14. Tres hilos de esta sesión son la misma pregunta de §10, en tres disfraces (2026-07-28)

**Disparador.** El usuario pidió conectar cálculo lambda, complejidad combinatoria y
*life2vec* — y preguntó qué habilita todo el trabajo reciente sobre disonancia.

**Codificación de Church = el caso paradigmático de §0 ("un producto complejo se genera
combinando building blocks").** Un numeral de Church, `λf.λx.fⁿx`, construye **todo** dato
—no sólo números— combinando **un solo** primitivo (aplicación de función) `n` veces. Es
la versión más despojada posible de la tesis de este archivo: cero building blocks
adicionales, sólo repetición, y aun así se genera una jerarquía infinita de datos
distintos. Ver `sources/calculo-lambda.md §6` (agregado esta sesión) para el desarrollo
completo del paralelo `S`/`C` como dato-o-función.

***life2vec* (Savcisens et al., 2024, ya citado en Apéndice D del paper esta sesión) es la
instancia externa de "vida = secuencia de tokens combinables"**, el análogo directo de la
complejidad económica (Hidalgo–Hausmann) pero para trayectorias individuales en vez de
países: la riqueza de una vida, en esa lectura, no es la cantidad de eventos sino cuántos
**tipos distintos** de evento (building blocks) se recombinan — la misma métrica de "más
tokens recombinables = más techo" que H.8 ya aplica a `S` y `C`.

**El resultado negativo de `disonancia-reglas.md §9` (la construcción $A_0,C_0$ de
$8$ parámetros no alcanza frecuencias distintas en $S_J=0$) es, con precisión, un cómputo
de **codimensión de generación** —§10 de este mismo archivo, no una herramienta nueva—:
los "tokens" son las $8$ entradas de $(A_0,C_0)$; el espacio objetivo es
$\Lambda^2(\mathbb R^4)$ (6-dimensional); la restricción $S_J=0$ recorta el espacio
alcanzable. El cómputo de rango de `disonancia-reglas.md §9.3` (rango 7 de 8, variedad
1-dimensional, enteramente degenerada) es exactamente $g(\mathcal V,E_\lambda)$ de la
Definición de §10, aplicado con SVD numérica en vez del álgebra exacta que §10 ya
desarrolla para el caso de autoespacios. **Hecho, parcialmente (2026-07-28,
`disonancia-reglas.md §9.7`):** la identificación de arriba se hizo precisa —
$D\Phi(p^*)$ (Jacobiano $8\to10$ de $S_J=0$) juega el papel de $B$ de Kalman, $g=1$ es
literalmente $8-\text{rango}(D\Phi(p^*))$— y se agregó un hecho más fino, no anticipado
acá: la dirección de codimensión-1 perdida **coincide exactamente** con la dirección de
ruptura de simetría $A_{PP}-A_{EE}$ (verificado a lo largo de toda la curva de §9.3, no
sólo en el punto de arranque), no es una dirección genérica cualquiera. **Sigue sin
ejecutar** la parte más fuerte de este candidato: rehacer el cómputo con el Gramiano de
controlabilidad (o álgebra exacta, no SVD numérica) para obtener la razón *simbólica*,
no sólo numérica-hasta-$10^{-15}$, de por qué $g=1$ y por qué cae justo en esa
dirección — von Neumann–Wigner (`disonancia-reglas.md §9.4`) sigue señalando "más grados
de libertad independientes" (otro molde, no otro parámetro) como el remedio, no un
recuento exacto de cuántos.

**Por qué estos tres no son una coincidencia de vocabulario.** Los tres —Church,
*life2vec*, y la codimensión de generación de disonancia— son la misma pregunta
("¿cuántas dimensiones de riqueza alcanza combinar estos building blocks, y cuántas
quedan fuera de alcance?") en tres registros: computación pura (cálculo lambda),
datos empíricos (*life2vec*), y álgebra lineal de un sistema dinámico concreto
(disonancia). Ninguno prueba a los otros — comparten estructura, no resultado, la misma
disciplina que ya evitó fusionar hallazgos por parecido de forma en
`retracted-findings/gyroscopic-stabilization-named-theorem.md`.

**Estatus.** Riguroso donde se verificó (Church; la identificación de §9.3 con §10,
ahora precisa vía `disonancia-reglas.md §9.7`, incluyendo el hecho más fino de la
dirección perdida = dirección de ruptura de simetría). Especulativo donde sigue siendo
candidato (recomputar con Gramiano/álgebra exacta en vez de SVD numérica). No aplicado
a `manuscript/paper.md`. Sin Coq nuevo.

**Corrección (2026-07-28, misma sesión, más tarde).** El "hecho más fino" de arriba
—dirección perdida = dirección de ruptura de simetría $A_{PP}-A_{EE}$— resultó apuntar
a un funcional que es la función **cero en todas partes**, demostrado por Clairaut/
Schwarz (`disonancia-reglas.md §8.2`), no un hallazgo específico de esta rama. La
identificación estructural con codimensión de generación (§10/§11) sigue siendo válida
como marco — sólo cambia a qué funcional se aplica: el candidato correcto es
$\sigma_1(A_{PE})-\sigma_2(A_{PE})$ (valores singulares del bloque cruzado), y el
resultado con ese funcional correcto (§8.5: rango$(A_{PE})\le1$ bajo $S_J=0$, mold
enriquecido de 14 parámetros, evidencia numérica robusta en 25/25 soluciones
convergentes) es cualitativamente el mismo —degeneración persistente— pero por una vía
distinta y más limpia que la que este párrafo describía originalmente.

---

**Estado**: borrador limpio, para tu revisión. Nada movido a `manuscript/paper.md`
todavía.
