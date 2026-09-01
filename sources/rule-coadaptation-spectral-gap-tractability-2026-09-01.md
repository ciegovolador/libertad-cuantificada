src: investigación propia (Claude Code, sesión 2026-09-01), continuando
  `sources/discrete-rules-two-stability-questions-2026-09-01.md` a pedido explícito del
  usuario ("2 and 3 double down in research"). Ese documento proponía el gap espectral
  de una cadena de Markov sobre pares de reglas como sustituto nativamente discreto de
  la pregunta (b) —estabilidad de la co-adaptación de reglas, Teorema 1—, pero afirmaba
  sin haberlo probado que "calcular o siquiera acotar de forma ajustada el gap espectral
  ... es notoriamente difícil salvo en casos de juguete". Esta nota pone esa afirmación
  a prueba en vez de dejarla como una cita de literatura sin verificar contra un caso
  concreto — exactamente lo que el proceso de este proyecto exige antes de persistir una
  conclusión ("derivar a mano, verificar computacionalmente, después escribir").
title: El gap espectral de la co-adaptación de reglas SÍ es computable a la escala real
  del paper — la afirmación de intratabilidad de la nota anterior era prematura
o/: Claude Code (sesión 2026-09-01)
coq: no aplica — verificación numérica (Python + numpy, iteración de Arnoldi manual sin
  scipy), no una demostración simbólica.

# Corrección: el gap espectral es numéricamente tractable, la nota previa fue imprecisa

## 1. Qué afirmaba la nota anterior, y por qué había que ponerlo a prueba

`sources/discrete-rules-two-stability-questions-2026-09-01.md` §4 citaba la dificultad
de acotar gaps espectrales de cadenas de Markov tipo algoritmo genético como razón para
no tratar la ruta de cadena de Markov como "una victoria fácil" — una afirmación
razonable en principio (la literatura citada, Droste-Jansen-Wegener, He-Yao, en efecto
trata la dificultad de probar **cotas rigurosas generales**), pero nunca puesta a prueba
contra una instancia concreta. Este proyecto tiene una regla explícita contra dejar así
una afirmación de intratabilidad sin verificarla — el mismo principio que ya corrigió,
esta sesión, una lectura demasiado fuerte de la frase de §5 ítem 1 sobre "no hay
gradiente". Construir el caso concreto y correrlo era el paso obligado antes de dar la
nota anterior por cerrada.

## 2. La construcción de juguete

Estado: par de reglas `(r_P, r_E) ∈ {0,...,K-1}²`, donde cada regla es una tabla
booleana sobre `L=2^n` vecindarios (`K=2^L` reglas posibles por jugador) — la misma
codificación de regla que `ca_bridge_sweep.py` y los documentos anteriores de esta
sesión. **Aptitud** `fitness(r_P,r_E) := fracción de los L vecindarios donde las dos
tablas de regla coinciden` — una noción mínima de consistencia mutua entre dos reglas
que co-adaptan, y que apunta directamente a la celda vacía (`∅`) de **F2** en la tabla
de Apéndice E.3 ("dos AC fijos distintos... lo inexplorado (`∅`) es la interfaz
espacial de dos reglas"): esta construcción es, literalmente, un intento de poblar esa
celda, no una analogía sin conexión al paper. **Transición**: cada paso, cada jugador
independientemente propone una mutación de un solo bit (con probabilidad `mu` repartida
uniforme entre los `L` bits) o se queda igual (`1-mu`); la propuesta conjunta se acepta
con probabilidad logística `1/(1+exp(-β(f_nuevo-f_viejo)))` (selección tipo Moran/Glauber
sobre la aptitud). Esto define una cadena de Markov genuina, estocástica por filas, en
el sentido estándar de la literatura de algoritmos evolutivos citada en la nota previa.

## 3. Caso de verificación: `n=2` (4 vecindarios, `K=16`, `S=256` estados)

Suficientemente chico para diagonalizar la matriz de transición `256×256` completa y
directamente con `numpy.linalg.eigvals`. Resultado: autovalor dominante `≈1.0` (como
debe ser, estocástica), segundo autovalor en módulo `≈0.91799`, gap espectral
`≈0.08201`, escala de mezcla `~1/gap≈12.2` pasos. Esto confirma que el objeto matemático
propuesto en la nota anterior existe y es computable — el primer chequeo, ya positivo.

## 4. El caso real: `n=3` (8 vecindarios, `K=256`, la escala que el propio
   `ca_bridge_sweep.py` usa) — ¿tractable o no?

Aquí es donde la nota anterior predecía dificultad. `S=K²=65536` estados: la matriz de
transición **densa** tiene `65536²≈4.3×10⁹` entradas, `≈34.4 GB` en `float64` — en
efecto, intratable de materializar o diagonalizar directamente con `numpy.linalg.eigvals`
(que exige la matriz completa en memoria). Hasta acá, la nota anterior tenía razón.

Pero la matriz de transición real es **extremadamente rala**: cada estado tiene a lo
sumo `(L+1)²=81` transiciones posibles (cada jugador se queda o vuelca uno de `L=8`
bits), contra `65536` posibles destinos — una fracción `≈0.12%` de entradas no nulas por
fila. Eso vuelve viable una **iteración de Arnoldi manual** (sin `scipy`, que no está
instalado en el entorno: implementada a mano en `numpy` puro, usando sólo el producto
matriz-rala-por-vector, nunca la matriz densa completa) para extraer los autovalores
dominantes.

**Verificación de correctitud primero**: la iteración de Arnoldi manual, corrida sobre
el caso `n=2` (donde ya se tiene la respuesta exacta por diagonalización densa), da
segundo autovalor `0.91798679...` contra el valor denso exacto `0.91798678629...` —
coincide a 6 decimales. Sólo después de esta verificación se corrió sobre `n=3`.

**Resultado en `n=3`**: construir el kernel ralo toma `6.0s` y ocupa `≈85 MB` (contra
`34.4 GB` denso — un factor `≈400×` de reducción); la iteración de Arnoldi (subespacio
de Krylov de dimensión 20) toma `16.7s` adicionales. Segundo autovalor en módulo
`≈0.94913`, **gap espectral `≈0.05087`**, escala de mezcla `~1/gap≈19.7` pasos.
**Robustez verificada**: el mismo gap (`0.05087`, estable a 5 decimales) sale con tres
semillas aleatorias distintas y con un subespacio de Krylov más grande (`m=35` en vez de
`20`) — no es un artefacto de una corrida con suerte.

## 5. La corrección honesta a la nota anterior

La afirmación de la nota anterior —"calcular o siquiera acotar el gap espectral... es
notoriamente difícil salvo en casos de juguete"— **era imprecisa** en un sentido preciso:
confundía dos preguntas distintas.

- **Calcular numéricamente el gap para una instancia concreta**: no es difícil, ni
  siquiera a la escala real del propio paper (`n=3`, `m=8`, `K=256` reglas por jugador,
  `S=65536` pares). Es rápido (segundos) con el método correcto (Arnoldi ralo en vez de
  diagonalización densa) — la intratabilidad de la matriz *densa* llevó a sobreestimar
  la dificultad del problema real.
- **Probar una cota rigurosa general sobre el gap** —del tipo que la literatura
  (Droste-Jansen-Wegener, He-Yao) efectivamente trata como difícil, y del tipo que
  `Teorema 1` logra para el caso continuo (una desigualdad demostrada, no una estimación
  numérica de una instancia)— sigue siendo, hasta donde se sabe, un problema genuinamente
  abierto para esta construcción. Esta distinción —calcular vs. demostrar una cota
  general— es exactamente la misma que separa una verificación numérica (lo que este
  documento y `ca-bridge-worked-example-2026-09-01.md` hacen) de un teorema.

Además, y esto es una limitación real que no desaparece con el resultado numérico: la
función de aptitud usada (`fracción de vecindarios donde coinciden las dos tablas de
regla`) es una elección de modelado propia de este documento, no derivada de la dinámica
acoplada real del paper (Definición 7). El gap calculado responde a esta construcción de
juguete específica, no a "la" cadena de co-adaptación del marco —que ni siquiera está
definida de forma única, porque `F4`/Apéndice E.3 dejan la vía evolutiva como existente
pero no especificada con una regla de mutación-selección canónica—.

## 6. Conclusión revisada

La ruta (b) de `discrete-rules-two-stability-questions-2026-09-01.md` —gap espectral de
Markov como análogo nativamente discreto de la estabilidad del Teorema 1— sigue sin dar
una alternativa **del mismo tipo de garantía** que el Teorema 1 (una desigualdad
demostrada de convergencia determinista, no una estimación numérica de instancia). Pero
la razón para no perseguirla no es "es computacionalmente intratable" —eso resultó
falso, verificado en la escala real del paper— sino la razón más precisa ya señalada en
la nota anterior: da un tipo de conclusión distinto (mezcla probabilística hacia una
distribución, no convergencia a un par de reglas específico) y depende de una elección
de modelado (la función de aptitud) que el paper mismo no fija. Vale la pena dejar
constancia de la corrección: la primera nota sobredimensionó la barrera de cómputo antes
de intentarlo.

## 7. Integración propuesta a `manuscript/paper.md` (pendiente de autorización, no aplicada)

Si se decide incorporar `discrete-rules-two-stability-questions-2026-09-01.md`, esta
nota debería viajar junto: la frase propuesta ahí ("un análogo...probablemente
intratable en la práctica") necesitaría corregirse a algo más preciso ("computable para
una instancia concreta, pero sin una cota general demostrada del mismo tipo que el
Teorema 1, y dependiente de una elección de modelado no fijada por el marco"). Sigue sin
aplicarse — cambio estructural al paper, sujeto a autorización explícita.
