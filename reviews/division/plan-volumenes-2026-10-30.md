# Plan de los volúmenes de la serie (2026-10-30)

> **Actualización 2026-11-07.** La «tabla de verificación con teorema y archivo» y el paso 7 (`THEOREM_TO_PAPER`) quedaron reemplazados: cada volumen cierra en «En el paper», que cita el paper por id, y el teorema de Coq está una capa más abajo, en el Apéndice O (estrategia editorial §8, STYLE_GUIDE §XXV).


Serie: **«Libertad cuantificada y reglas de autómatas»**. El [volumen 6, *Empujar una regla*][v:8b1b0f28], escrito primero, fija el formato. El autor aprobó su formato, su
tono y su largo, y pidió que se entienda sin contexto. Este plan aplica las dos cosas a los
demás volúmenes. Método: `.claude/skills/editorial-review/SKILL.md`.

## 1. El formato, tomado de *Empujar una regla*

- **Largo:** entre 1.500 y 2.000 palabras; una sola sentada.
- **Voz:** tercera persona, describir, verbos y sustantivos (STYLE_GUIDE §XXIV).
- **Cadencia:** párrafos de 120 palabras como máximo, a lo sumo cuatro seguidos, oraciones de
  unas veinte palabras (STYLE_GUIDE §XXIII).
- **Estructura:** resumen; la pregunta; el modelo en una página (la lectura de atención, si el
  volumen la usa); un ejemplo con
  números chicos que recorre todo el volumen; los resultados, cada uno con su intuición antes de
  la fórmula; trabajo previo; alcance; tabla de verificación con teorema y archivo.
- **Cierre de cada sección:** «Lo que cambia para el lector», una oración.
- **Prueba de contexto** (la skill, §3): una lectura sin contexto del proyecto, como dos lectores,
  antes de dar el volumen por terminado.
- **Rigor:** el núcleo de cada volumen descansa sólo en resultados ⊢ del Apéndice O; lo que es ◐
  o ∅ va al «Alcance», nombrado.

Cada volumen que usa la atención repite la lectura en su §2, con los mismos nombres (consulta,
clave, valor). Esa página compartida es lo que permite leer cualquier volumen primero. Los
volúmenes 1 y 2 no la usan: su modelo es escalar y la curva de reacción no se deriva de la atención,
y el [volumen 1, *La libertad no se siente; se mide*][v:dee69cb0] lo dice en su alcance (corregido al escribirlo, 2026-10-30).

## 2. Los volúmenes, en orden

El orden de lectura es la numeración y es el orden en que se escriben (decisión del autor,
2026-10-30): cada volumen suma un solo concepto nuevo al anterior y, a la vez, se lee solo. Cada
volumen después del primero abre con «De dónde viene» (qué dejó el anterior, en dos o tres
oraciones, y que este se lee solo) y todos cierran con «Lo que sigue». Lo guarda
`tests/test_series_volumes.py`.

| # | Título | Concepto nuevo | Viene de | Ejemplo que lo recorre | Núcleo (todo ⊢) | Estado |
|---|---|---|---|---|---|---|
| 1 | *La libertad no se siente; se mide* | una pendiente: empujar para medir | — | una persecución: Zenón, la cinta, la Reina Roja | Def. 3–4, Obs. 2, Prop. 2, unidades | escrito, con lecturas sin contexto y de árbitro |
| 2 | *Seguir siendo uno mismo* | un estado y un factor: perturbar una vez y esperar | el mismo $\gamma$ decide el destino cuando los dos reaccionan (Cor. 1) | dos personas que se responden; una vida quieta y un oscilador | Def. 5, 6, Prop. 3, Cor. 1, Prop. 4, Lema 1 | escrito, con lecturas sin contexto y de árbitro |
| 3 | *La carrera de las reglas* | reglas que cambian, dos escalas | el juego de dos personas del [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c], con sus constantes como reglas | el juego lineal-cuadrático, $\alpha=-\tfrac12$ y $\beta$ como dial | Def. 8, Prop. 6, 9(i)–(iv) | escrito; el Teorema 1 (◐) va al alcance |
| 4 | *La Reina Roja de las reglas* | el giro: su causa, su velocidad y su medida | el tercer destino del [volumen 3, *La carrera de las reglas*][v:90e04893] | el mismo juego | Def. 9, Prop. 7, 8, 9(v)–(vi), 10, Cor. 2, 7, Obs. 6 | escrito; partido el 2026-10-31 del sexto volumen de entonces porque cargaba cinco conceptos |
| 5 | *La atención tiene energía libre* | la conducta como atención | **costura**: vuelve a la persona sola del [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c] y le da una conducta | dos regiones, $+1$ y $-1$ | Prop. 24, Obs. 8, 11, `Proposicion24Closed.v`, `Proposicion24StateSpace.v` | escrito, con lecturas sin contexto y de árbitro |
| 6 | *Empujar una regla* | la atención leyendo una regla de autómata | el empujón del [volumen 1, *La libertad no se siente; se mide*][v:dee69cb0] sobre la lectura del [volumen 5, *La atención tiene energía libre*][v:e4265d85] | mayoría y regla 90; la Vida | Prop. 16 (límite frío), 21(i), Obs. 9, 16, `EmpujarUnaRegla.v` | escrito; su §6 (qué reglas sobreviven) pasó al [volumen 7, *Reglas que sobreviven al calor*][v:46cbea25] el 2026-10-31 |
| 7 | *Reglas que sobreviven al calor* | la supervivencia de una regla al redondeo: un paso, todos los pasos, tres familias | la lectura del [volumen 6, *Empujar una regla*][v:8b1b0f28], redondeada | la mayoría, la regla 90, la Vida | Prop. 16, 21(ii)–(iii), Cor. 6, `RoundedOrbitExact.v` | escrito; el árbitro encontró que la órbita redondeada no tenía teorema (ahora `RoundedOrbitExact.v`); partido el 2026-10-31 porque llegó a 2.898 palabras con cuatro ideas |
| 8 | *El peso de la clave correcta* | el peso que pierde la clave correcta, como probabilidad: sortear y una red entrenada | el redondeo del [volumen 7, *Reglas que sobreviven al calor*][v:46cbea25], cambiado por los pesos mismos | tres celdas; un tablero de 100; LifeGPT | Prop. 17–18, `melting_temperature`, F.6.1 | escrito el 2026-10-31 con las secciones de sorteo y LifeGPT del 7; el árbitro de entonces encontró que la ventana medida de LifeGPT se leía como predicción del teorema (el script emite ahora la temperatura garantizada) |

Después de los ocho, cuando sus núcleos sean ⊢: un noveno volumen, *Dos jugadores, una energía libre* (Prop. 25),
*El bivector* y un volumen de lecturas.

**Una lectura en orden de los seis primeros (2026-10-31, con la numeración de entonces)** encontró que cada volumen era correcto
solo y el costo estaba en la secuencia: $\rho$ cambiaba de sentido dos veces (volúmenes 2, 4, 5 y 6),
$\varphi$ era la energía libre en el 3 y la regla en el 4, «brecha» se definía dos veces con
objetos distintos (1 y 5), el [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c] introducía el autómata antes de usarlo y el 4 lo usaba sin
definirlo, y el sexto volumen de entonces cargaba cinco conceptos. Arreglado en el texto; lo guarda
`tests/test_series_symbols.py`, que registra el sentido de cada símbolo griego por volumen.

## 3. Por qué este orden

El primer orden ponía primero *Empujar una regla*, que introduce de una vez atención, el cubo,
Fourier y una derivada discreta. El lector que llega sin contexto paga todo eso en el primer
volumen.

El segundo orden (1–7 del 2026-10-30/31) ponía la atención (3, 4, 5) antes del juego de reglas (6,
7). Una lectura en orden encontró que era un árbol recorrido en profundidad, no una línea: *La
carrera de las reglas* nombraba al volumen anterior en su primera oración y su cuerpo usaba sólo el
juego del [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c]; «regla» cambiaba de sentido justo en esa costura (una tabla de
vecindarios, después un número), y $\gamma$, $\lambda$ y $\rho$ esperaban tres volúmenes sin
usarse. Decisión del autor, 2026-10-31: el juego primero, porque un número que cambia es más barato
que la atención.

En este orden cada volumen agrega una sola cosa: una pendiente; un estado y un factor; reglas que
cambian; el giro de esas reglas; la atención; la regla leída por la atención; la supervivencia de
esa regla al redondeo; el peso que pierde la clave correcta. Hay **una** costura, y está nombrada: el 5 vuelve a la persona sola del 2. Dos hilos
pueden juntarse una vez; `tests/test_series_volumes.py` (`SEAMS`, a lo sumo una) exige que cada
volumen use al anterior en su cuerpo, no sólo en la oración de transición, y falla con el orden
anterior. Un noveno volumen, *Dos jugadores, una energía libre*, es donde los dos hilos se reúnen.

## 4. Pasos por volumen

1. Elegir el ejemplo con números chicos y verificar a mano cada cuenta del ejemplo.
2. Leer en el paper el enunciado exacto de cada resultado del núcleo y su fila del Apéndice O.
3. Escribir en `manuscript/volumen-<n>-<slug>.md`; las guardas de cadencia y voz lo ven solas.
4. Lectura sin contexto, como dos lectores, en un agente aparte; aplicar sus arreglos.
5. Lectura de un árbitro hostil sobre el núcleo y el trabajo previo.
6. Correr la suite entera, sin las dos guardas caras de Coq.
7. Registrar cada teorema de la tabla en `THEOREM_TO_PAPER` de `analysis/donde_refutarlo.py` y
   correrlo: la columna «En el paper» (resultado del paper y marca del Apéndice O) se genera, nunca a
   mano (`estrategia-editorial-2026-11-06.md`, §3).

## 5. Decisiones del autor

1. El orden de lectura y la numeración.
2. El idioma: los volúmenes están en castellano; la traducción va al final, sobre texto congelado.
3. Si el [volumen 3, *La carrera de las reglas*][v:90e04893] entra antes de que el Teorema 1 pase de ◐ a ⊢.

<!-- Referencias a los volúmenes: las genera analysis/volume_refs.py desde el `id:` de cada manuscript/volumen-*.md; no editar a mano. -->
[v:46cbea25]: ../../manuscript/volumen-7-reglas-que-sobreviven-al-calor.md "vol:46cbea25-a588-482f-a0d4-3013e5c1bd88"
[v:5e21a45c]: ../../manuscript/volumen-2-seguir-siendo-uno-mismo.md "vol:5e21a45c-953d-4366-b592-3ab269b1ec3d"
[v:8b1b0f28]: ../../manuscript/volumen-6-empujar-una-regla.md "vol:8b1b0f28-0d38-419a-ad40-24271dac97b1"
[v:90e04893]: ../../manuscript/volumen-3-la-carrera-de-las-reglas.md "vol:90e04893-b645-40ee-9ce5-2c7215902e52"
[v:dee69cb0]: ../../manuscript/volumen-1-la-libertad-se-mide.md "vol:dee69cb0-b295-48ff-b3ad-7f90ab779f60"
[v:e4265d85]: ../../manuscript/volumen-5-la-atencion-tiene-energia-libre.md "vol:e4265d85-4e17-4e2e-84b0-a7c0f9b881cb"
