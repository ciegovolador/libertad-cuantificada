src: investigación propia (Claude Code, sesión 2026-08-28, pedido directo del usuario:
  "which DSA are better to handle and explain the whole theory, as a didactic tool" —
  corregido en el mismo turno: "don't drop, add" — esto EXTIENDE
  `sources/dsa-implementation-exploration-2026-08-28.md`, no la reemplaza)
title: La capa didáctica de la exploración DSA — cómo las mismas técnicas algorítmicas
  que sirven para MEDIR la teoría en un modelo real también sirven para ENSEÑARLA, más
  tres brechas reales en los 12 labs existentes
o/: Claude Code (sesión 2026-08-28, fork de exploración paralela)

# 0. Esto ADICIONA la exploración empírica, no la reemplaza

`sources/dsa-implementation-exploration-2026-08-28.md` ya cubre la ruta empírica
(iteración de potencia para `ρ(D_xF)`, Krasnoselskii-Mann como algoritmo de streaming,
qué no hace falta reinventar para pesos de atención/trayectoria de `θ_t`). Ese documento
sigue siendo la referencia completa para "cómo medir la teoría en un modelo real" — este
documento no lo resume ni lo reemplaza, sólo agrega la pregunta didáctica: **¿las mismas
técnicas que sirven para CALCULAR barato también sirven para ENSEÑAR claro?** La
respuesta, verificada abajo: sí, en los dos casos centrales que la exploración anterior
ya identificó, y la conexión es más fuerte de lo que "visualizar la teoría" sugeriría por
separado.

# 1. Contexto verificado antes de proponer nada

- `DESIGN.md` (leído completo): la audiencia declarada incluye "lectores sin fondo
  matemático" ("mi mamá, mi abuela"), en el mismo espacio que 3blue1brown/Distill.pub/
  Explorable Explanations — así que "didáctico" acá significa genuinamente accesible,
  no una herramienta de rigor para posgrado.
- El patrón `.eli5` ya existe y está en uso en los 12 labs actuales (`ac-lab`,
  `ac-blando-lab`, `attention-lab`, `campo-lab`, `continuacion-lab`, `levenshtein-lab`,
  `mapa-conceptual`, `meta-lab`, `reglas-lab`, `sc-lab`, `shannon-lab`,
  `tabla-periodica`) — confirmado por grep directo, no asumido. No hace falta
  reinventarlo; las propuestas de abajo lo extienden.
- `CanvasLoop.js` (`artifacts/web/shared/components/`) ya provee un loop de animación
  paso a paso (`requestAnimationFrame`, patrón `step()`) reutilizable — la
  infraestructura para animar una iteración algorítmica en vivo YA EXISTE, no hay que
  construirla de cero.

# 2. La conexión empírico↔didáctico, verificada en los dos casos centrales

## 2.1 Iteración de potencia: la misma técnica que calcula ρ(D_xF) barato es, literalmente, una animación

La exploración empírica (§1.2 de `dsa-implementation-exploration-2026-08-28.md`) elige
iteración de potencia para `ρ(D_xF)` en vez de eigendescomposición completa porque es
`O(d)` por iteración y ejecutable en vivo dentro del loop de entrenamiento. Esa MISMA
propiedad — es una secuencia de pasos, cada uno una multiplicación vector-matriz, que
converge visiblemente hacia la autodirección dominante — es exactamente la forma de una
buena animación pedagógica: no hay que inventar una visualización nueva para "qué es un
autovalor dominante", el propio algoritmo QUE YA SE ELIGIÓ POR RAZONES DE COSTO es la
demostración. Un lab que muestre un vector-flecha rebotando y estabilizándose en una
dirección, con su longitud relativa marcando `|λ|` en cada paso, enseña el mismo objeto
que Definición 3/Corolario 1 usan (`|λ|<1` = vuelvo a mi forma) usando el MISMO algoritmo
que la ruta empírica ya recomienda — técnica y pedagogía se refuerzan, no son dos pistas
separadas. Reutilizable directamente sobre `CanvasLoop.js`.

## 2.2 Krasnoselskii-Mann: el algoritmo de streaming YA es el patrón de simulación de los labs

La exploración empírica (§1.4) nota que la actualización KM, `x_{t+1}=(1-α)x_t+α·b(x_t)`,
es ya un algoritmo en streaming por construcción (sin historia, sólo el estado actual).
Los 12 labs existentes YA simulan así — `reglas-lab.html`/`continuacion-lab.html` corren
loops de estado-a-estado con `CanvasLoop`. No hace falta una estructura nueva para
enseñar la convergencia KM: es literalmente el mismo patrón `step()` que estos labs ya
implementan para otras dinámicas. La brecha real no es de estructura, es de COBERTURA —
ver §3.2.

# 3. Tres brechas reales en los 12 labs, verificadas por grep directo (no supuestas)

## 3.1 γ y `|λ|` nunca aparecen juntos en un solo lab

`sc-lab.html` ("la fracción detrás de las dos libertades") menciona `γ`/`gamma` 26 veces
y `λ`/`lambda` **cero** veces — cubre sólo el lado S/C (nota bene: por `NUCLEO.md`, S/C
es la conducta INSTANTÁNEA, no el núcleo del paper, que es la libertad dinámica
generalizada al espectro). `|λ|` vive en `continuacion-lab.html`, separado. Las dos
libertades — el propio ELI5 de esta sesión las presenta como el par central de todo el
marco — están en labs distintos, nunca lado a lado. **Propuesta concreta**: no un lab
nuevo — un panel combinado (reutilizando `sc-lab.html`'s propio cálculo de `γ` y
`continuacion-lab.html`'s propio cálculo de `|λ|`, ambos ya cerrados en forma) que
grafique el par `(γ,|λ|)` como un punto en un plano 2D con los cuatro cuadrantes
etiquetados según la tabla de diagnóstico de vitalidad `(H(w),d)` — el objeto que
`dsa-implementation-exploration-2026-08-28.md` §2.3 ya identificó como "tabla de decisión
de 4 entradas, no necesita estructura nueva."

## 3.2 `Corolario 2bis` (cerrado e integrado al paper HOY) no tiene ninguna representación visual

Cero labs mencionan "silla"/"saddle" en el sentido de `Corolario 2bis` (el único hit real
es `mapa-conceptual.html:247`, y es sobre la clasificación `(tr S, det S, ‖B_A‖)` de
Definición 9 — un objeto DISTINTO, la silla rotacional a `m=2`, no la comparación
Jacobiano-miope-vs-no-miope). El resultado más nuevo del día — "mismo punto fijo,
veredicto de estabilidad opuesto según qué gradiente uses" — no es visible en ningún lab
todavía. **Propuesta concreta, la más directamente accionable**: `reglas-lab.html` YA
tiene los controles exactos (`data-a0`, `data-c0`, presets convergente/ciclo/escape) y YA
grafica el régimen de Proposición 9(iv) en vivo. Extender ese mismo lab —no crear uno
nuevo— con una segunda lectura superpuesta: el signo de `det(J^full)` de `Corolario
2bis` (`(1-c0)(1+a0)`, álgebra ya cerrada, `CouplingNonMyopicLQ.v`) sobre el MISMO
espacio de parámetros `(a0,c0)` que el lab ya expone. Un heatmap de fondo (región
`a0<-1 ∨ c0>1` sombreada) detrás de los mismos controles existentes mostraría
exactamente el caso `a0=-2,c0<0` de `Corolario 2bis`: el veredicto miope (verde,
convergente) y el veredicto no-miope (silla) en el MISMO punto, sin tocar ninguna otra
parte del lab.

## 3.3 Bivector/Clifford (Apéndice L) sigue sin ninguna cobertura interactiva

Confirmado, sigue siendo cierto (ya lo había señalado la exploración empírica): cero labs
mencionan "bivector"/"Clifford"/"wedge"/"cuña" salvo `mapa-conceptual.html` (una nota de
texto en un nodo del grafo, no una visualización) y `paper.html` (el propio texto del
paper). La estructura de datos correcta —ya señalada en la exploración empírica §2.2— es
la matriz de coeficientes triangular-superior (`i<j`) que `BivectorLagrange.v`'s
`TriCoef`/`lift` ya usa; reutilizarla en un lab mantendría consistencia visual/matemática
entre la prueba y la demo. Sigue siendo la brecha más grande y menos atacada de las tres,
y la más cara de construir bien (necesita elegir una proyección 2D del plano orientado
`δ_i∧δ_j` que sea legible para la audiencia "cero matemática" de `DESIGN.md`, un
problema de diseño real, no sólo de estructura de datos).

# 4. Ranking: cuánto de "la teoría entera" conecta cada propuesta

1. **§3.1 (panel `(γ,|λ|)` combinado)** — la que más hilos junta: usa cálculos YA
   cerrados en dos labs existentes, conecta directamente con la tabla de vitalidad
   `(H(w),d)` (que a su vez conecta con Observación 12/13/14, cerradas hoy), y es
   literalmente el par que el ELI5 de esta sesión usa para presentar TODO el marco.
   Reutiliza infraestructura existente casi por completo.
2. **§3.2 (heatmap de `Corolario 2bis` sobre `reglas-lab.html`)** — la más nueva y la más
   directamente ligada al trabajo de HOY (Corolario 2bis, recién integrado al paper) y a
   §2.2 arriba (KM/streaming ya es el patrón del lab que se extendería) — pero cubre un
   resultado específico, no "toda la teoría."
3. **§3.3 (bivector/Clifford)** — la brecha más real y más grande, pero la más cara y la
   que menos threading tiene con el trabajo de hoy específicamente (es una brecha
   heredada de la exploración anterior, no algo que el trabajo de hoy haya tocado).

Ninguna de las tres necesita derivación matemática nueva — las tres visualizan objetos ya
cerrados en Coq o en forma cerrada en el paper, cumpliendo la restricción de la
exploración anterior de no proponer visualizar algo que necesitaría prueba nueva primero.
