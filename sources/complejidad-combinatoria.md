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

**Diagnóstico relacionado (Observación 8 del paper, Apéndice D.3):** distingue "certeza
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
