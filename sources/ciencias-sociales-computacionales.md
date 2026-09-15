src: síntesis (sesión de diseño)
title: El marco como ciencias sociales computacionales — p (vector) ↔ E (matriz/red)
o/: Claude Code

# Ciencias sociales computacionales: `p` (vector) ↔ `E` (matriz/red)

La razón de ser del marco, más allá de sus teoremas: **formaliza la tensión individuo ↔
estructura y la vuelve medible.** Ese es el terreno común de dos disciplinas computacionales
—la psicología y la sociología— y este trabajo las pone en un solo objeto.

## 1. Los dos objetos

- **`p` = vector = el individuo.** Un estado en un espacio de embedding. Sus propiedades son
  las de la **psicología computacional**: habilidad intrínseca (factor `Q`, Sinatra 2016),
  posición en el espacio, rasgos. Lo que el individuo *es*, como vector.
- **`E` = matriz/red = la estructura.** El entorno es una matriz de regiones o agentes. Una
  **red es una matriz** (su matriz de adyacencia). Sus propiedades son las de la **sociología
  computacional** y la **ciencia de redes**: mundo pequeño (Watts–Strogatz 1998), libre de
  escala por **preferential attachment** (Barabási–Albert 1999; "los nodos ya bien
  conectados acumulan más"), comunidades, topocracia — recompensa por posición, no mérito
  (Borondo, Borondo, Rodríguez-Sickert y Hidalgo, 2014, "*to each according to its
  degree*"). **Ahí aterriza todo el corpus de redes.**

Un cuarto concepto, señalado por el usuario (2026-07-09) y **sin desarrollar**: el **punto
focal** de Schelling (1960) — un equilibrio de coordinación al que ambos jugadores
convergen por saliencia, sin negociar. A diferencia de *preferential attachment*
(estructural: la red concentra grados por sí sola) y de la topocracia (distributivo:
recompensa por posición), un punto focal es **de coordinación**: candidato de lectura para
el destino atractor-fijo (Definición 6 del paper) cuando dos reglas heterogéneas convergen
sin que nada en el marco las coordine explícitamente. No es el Schelling de la segregación
residencial (1971, modelo de umbral/percolación, cerca de Granovetter 1978) — dos Schelling
distintos, no confundir. Ver `sources/bibliografia.md` §11 y `NUCLEO.md` §10.

La conducta `(V·N)/C` es un **vector que atiende a una matriz**: el individuo leyendo la
estructura. `B = f(P, E)` (Lewin) es exactamente eso.

**Eco independiente (2026-07-27).** `sources/metrica-adaptacion-agente-entorno-gemini.md`
(sesión Gemini, sin conocer esta nota) llega al mismo molde `p` vector / `E` matriz-entorno
por un camino distinto — acústica/disonancia → métrica de adaptación, no psicología/
sociología computacional. Confirma el framing, no lo extiende; sin contenido nuevo.

## 2. Las dos caras del agente: `S` información, `C` física

Cada agente (sea `P` o `E`) tiene dos lados:

- **`S = V·N` = información = la regla.** Lo que el agente computa; su subjetividad hecha bits.
  En un LLM, `S` = el **modelo** (los pesos).
- **`C` = física = la forma.** El sustrato material que ejecuta la regla. En un LLM, `C` = el
  **harness** (runtime, tools, memoria/contexto). El harness **es** la memoria externa de la
  escalera de `NUCLEO.md` §8: `S` sola = autómata finito; `S` + harness no acotado =
  Turing-completa (Pérez 2019).

## 3. Agencia ↔ estructura, medible

La vieja pregunta de la teoría social —¿manda el individuo o la estructura?— aquí tiene dos
cantidades:

- **libertad-de-meta `1−γ`**: ¿puede el individuo cambiar la estructura al empujar? Agencia
  sobre `E`.
- **libertad-de-continuación `|λ|=1`**: ¿puede el individuo persistir sin disolverse en la
  estructura? Identidad frente a `E`.

Ambas se **miden** —perturbar y observar—, no se postulan. Eso es lo nuevo: la agencia y la
estructura dejan de ser un debate y pasan a ser un número.

## 4. Dónde está la bibliografía, y qué falta

- **`E`** (estructura, sociología): `bibliografia.md §11` — Watts–Strogatz, Barabási–Albert,
  Borondo–Hidalgo, Sinatra.
- **`C`** (capacidades): complejidad económica, Hidalgo–Hausmann 2009.
- **`p`** (individuo, psicología): factor `Q`, mérito vs topocracia.
- **Resuelto — la red de `S`:** la subjetividad/información como red (nodos
  `{V_a=W_ve_a}`, fijos; aristas `c(a,b)=‖V_a−V_b‖`, ya probada del Addendum a H.9). Ver
  `red-de-s-dinamica-subjetividad.md` y `paper.md` Observación 1ter/Apéndice H.15. Ancla:
  Hidalgo 2015 (*Why Information Grows*).

## 5. El estatus, sin adornos

Los resultados formales del paper son elementales (valor medio, un espectro 2×2, softmax a
`T→0`). El peso de este marco no está en un teorema profundo sino en el **encuadre**: un solo
formalismo, con libertad medible, donde el individuo-vector y la estructura-matriz
interactúan. Ese encuadre es la apuesta.

Fuentes: `NUCLEO.md` §0, §8, §10; `bibliografia.md` §11; `manuscript/paper.md` §1.
