src: investigación propia (Claude Code, sesión 2026-09-01), respondiendo a una pregunta
  ELI5 del usuario sobre por qué el marco trabaja en el régimen continuo y no
  directamente sobre reglas discretas, seguida de un pedido explícito de intentar
  refutarlo ("keep exploring the discreate rules route, try to refute what you say").
  Conversación puramente conceptual, sin código ni edición de paper.md — sólo al final,
  por pedido del usuario, se persiste acá.
title: Reglas discretas no tienen un gradiente — pero esconden dos preguntas de
  estabilidad distintas, y sólo una de las dos lo necesita
o/: Claude Code (sesión 2026-09-01)
coq: no aplica — es una nota conceptual/bibliográfica, no una demostración ni una
  verificación numérica.

# Reglas discretas: dos preguntas de estabilidad, no una

## 1. El hallazgo original y por qué no alcanzaba

Frente a "¿por qué el marco no trabaja directamente sobre las 256 reglas discretas de
un autómata celular elemental, si el objetivo es ejemplificar la teoría con AC?", la
respuesta inicial fue: `manuscript/paper.md` §5 ítem 1 (línea 724-726) ya lo dice — "el
gradiente existe sólo en el régimen blando (regla continua): no hay gradiente sobre las
256 reglas discretas". Cierto, pero incompleto: la exploración adversarial que siguió
encontró que esa única frase tapa **dos preguntas de estabilidad distintas** que el
paper sí distingue en otros lugares, y sólo una de las dos está realmente bloqueada sin
un gradiente.

## 2. Las dos preguntas

**(a) Estabilidad en el espacio de estados, con la regla fija.** ¿Esta regla concreta
amplifica o amortigua una perturbación chica al tablero? Esto es exactamente $\Lambda$,
el exponente de Lyapunov que Apéndice F.3/Figura 2 usan para alinear las clases de
Wolfram. Y la propia leyenda de la Figura 2 (`manuscript/paper.md:1966`) ya nombra un
método completamente discreto para medirlo, sin ningún gradiente: ***damage
spreading*** — perturbar una celda, correr dos copias de la misma regla fija en
paralelo, medir qué tan rápido crece la distancia de Hamming entre ambas. Es
combinatoria pura sobre el espacio de tableros; Derrida y Weisbuch lo introdujeron para
redes booleanas aleatorias (*Journal de Physique* **47**(8), 1297, 1986) exactamente
para este tipo de pregunta. El paper ya sabe que esta ruta existe —la nombra, aunque no
la usa en la Figura 2 misma ("no medido en esta figura por *damage spreading* ni por
Jacobiano")—; no hace falta ningún relajamiento continuo para responder (a).

**(b) Estabilidad en el espacio de reglas, con la co-adaptación en marcha.** ¿Dos
reglas que se ajustan cada una en respuesta a la otra convergen a un par estable? Este
es el objeto real del Teorema 1 (Definición 7, el mapa acoplado $F$), y **acá sí** hace
falta el Jacobiano del mapa de actualización de reglas — la única pregunta para la que
la frase original del paper es exacta y suficiente. Confundir (a) con (b) es lo que
hacía sonar la conclusión más fuerte de lo que es ("no hay gradiente sobre reglas
discretas" ⟹ mal leído como "ninguna pregunta de estabilidad discreta tiene respuesta
sin relajar a continuo", cuando en realidad sólo (b) la necesita).

## 3. Intento de refutación de (b): ¿existe un análogo nativamente discreto?

Sí, y no es un tecnicismo vacío: si la co-adaptación de reglas se modela como la vía que
`F4`/Apéndice E.3 ya nombran como existente —evolutiva, es decir una **cadena de
Markov** sobre pares de reglas $\{0,1\}^8\times\{0,1\}^8$ con mutación y selección—,
entonces el **gap espectral** de la matriz de transición de esa cadena juega
exactamente el mismo papel que el autovalor del Jacobiano juega en la historia
continua: el segundo autovalor más grande en módulo gobierna la tasa de convergencia a
la distribución estacionaria, tal como $|\lambda|<1$ gobierna la convergencia
geométrica al punto fijo. Esto es maquinaria real y bien establecida:

- Levin, D. A. y Peres, Y. (con Wilmer, E. L.), *Markov Chains and Mixing Times*, AMS,
  2009 (2ª ed. 2017) — el tratamiento estándar de gap espectral y tiempo de mezcla.
- Droste, S., Jansen, T. y Wegener, I., "On the analysis of the (1+1) evolutionary
  algorithm," *Theoretical Computer Science* **276**(1), 51-81, 2002 — análisis riguroso
  de tiempo de ejecución de un algoritmo evolutivo simple, sin relajación continua, del
  mismo tipo de proceso que la co-adaptación evolutiva que §5 nombra.
- He, J. y Yao, X., "Drift analysis and average time complexity of evolutionary
  algorithms," *Artificial Intelligence* **127**(1), 57-85, 2001 — la técnica de
  *drift analysis* (aditiva/multiplicativa), la herramienta más usada hoy para acotar
  tiempos de convergencia de heurísticas de búsqueda aleatorizada, íntegramente discreta.

No requiere ningún relajamiento continuo en ningún punto: nunca sale del espacio de
estados discreto.

## 4. Por qué esto no es una victoria silenciosa que el paper se está perdiendo

Dos razones honestas para no tratarlo como un hueco fácil de cerrar:

1. **Tratabilidad.** Calcular o siquiera acotar de forma ajustada el gap espectral de
   una cadena de Markov realista tipo algoritmo genético es notoriamente difícil salvo
   en casos de juguete — el mismo tipo de obstrucción que los propios ítems abiertos del
   paper (el coeficiente cúbico de Hopf, el campo libre de la estabilidad rápida): saber que el objeto
   matemático correcto existe no es lo mismo que poder calcularlo.
2. **La conclusión que da es cualitativamente distinta.** El Teorema 1 afirma
   convergencia determinista a un par de reglas específico. La ruta de cadena de Markov
   da, en el mejor caso, una afirmación probabilística sobre la tasa de mezcla hacia una
   *distribución* estacionaria sobre pares de reglas — no "este par es el equilibrio",
   sino "la distribución se concentra en tal escala de tiempo". El método de Borkar de
   dos escalas que el paper sí usa también arranca estocástico, pero está construido
   específicamente para *converger* esa estocasticidad hacia un límite EDO determinista;
   la ruta de cadena de Markov nunca sale de lo discreto y estocástico, así que no puede
   reproducir el mismo *tipo* de conclusión, sólo una análoga.

## 5. Conclusión, más afilada que la original

No es cierto que "el espacio de reglas discretas no tiene ninguna estructura
diferencial/espectral" — es falso: existen derivadas discretas de Boole, la expansión
de Fourier-Walsh, y gaps espectrales de Markov, y una de esas rutas (*damage spreading*)
ya está nombrada en el propio paper para la pregunta (a). Lo que sí es cierto, más
preciso que la formulación original: **la afirmación exacta del Teorema 1 —convergencia
determinista a un par de reglas estable específico— no tiene sustituto nativamente
discreto sobre la mesa**, sólo un análogo estructuralmente distinto (probabilístico,
probablemente intratable en la práctica) que nadie construyó acá.

## 6. Integración — aplicada (2026-09-02, commits `68b6e47`/`411ed8a`)

Aplicado en §5 ítem 1 exactamente como se proponía: la frase "no hay gradiente" ahora
precisa que es exacta para el Teorema 1 (pregunta (b)), con *damage spreading* nombrado
para la pregunta (a). **Corrección de alcance también aplicada**: la afirmación de §4
de este documento ("probablemente intratable en la práctica") resultó imprecisa —
verificado, no sólo argumentado, en
`sources/rule-coadaptation-spectral-gap-tractability-2026-09-01.md` — y la versión
corregida ("numéricamente calculable, sin cota general rigurosa") es la que terminó en
el paper, no la de este documento tal cual.
