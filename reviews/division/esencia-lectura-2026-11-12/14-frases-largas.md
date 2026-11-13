# 14. Frases largas del cuerpo, partidas (2026-11-13)

**Qué cambió.** El cuerpo del paper (del «## Resumen» al «## Apéndice A.») tenía 82 oraciones de
más de 40 palabras y 23 de más de 60. Ahora tiene 7 de más de 40 y ninguna de más de 60. Se partió;
no se cortó. Cada oración nueva conserva sus cuantificadores, alcances, números, fórmulas y citas.

**Cómo se midió.** El divisor de STYLE_GUIDE §XXIII: comentarios fuera, `$$…$$` como una palabra,
filas de tabla y enunciados `>` excluidos, corte en `.`/`!`/`?` seguido de mayúscula o `*`. Es el
mismo que usa `analysis/essence_check.py::prose_noise`.

| Medida | Antes | Después |
|---|---|---|
| Oraciones de más de 40 palabras | 82 | 7 |
| Oraciones de más de 60 palabras | 23 | 0 |
| Oración media (`frase_media`) | 31,2 | 25,0 |
| Porcentaje de oraciones largas (`frases_largas_pct`) | 23,1 | 7,7 |
| Palabras del resumen | 473 | 471 |
| Párrafos de prosa de más de 120 palabras | 8 | 8 |

**Lo que queda por encima de 40.** Las siete son artefactos del divisor, no oraciones: un
encabezado `###` sin punto que une la última oración de una sección con la primera de la siguiente
(cuatro casos), la leyenda de la Figura 1 pegada al rótulo siguiente, el front matter YAML pegado a la
primera oración del resumen (raíz de cierre, intacta a propósito) y la viñeta del Dirac-GAN (42), cuya
glosa de GAN no se tocó.

**Qué no se tocó.** Enunciados numerados, anclas `<!-- id: -->`, plantillas `<!--#…-->`, matemática
en línea y filas de tabla: idénticos al respaldo, verificado con `diff`. Todo lo que sigue a
«## Apéndice A.» es idéntico byte a byte.

**Guardas.** Tras cada tanda, `pytest` sobre todo `tests/test_*.py` que lee el paper. Dos rojos
aparecieron y se corrigieron desde la causa: el techo de palabras del resumen (la glosa de la
estabilidad rápida volvió dentro de su oración) y `test_continuation_ratings_name_their_reading`
(«sólo $|\lambda|=1$ es vida» volvió a la oración que nombra el caso ideal). Dos rojos quedan, y
ninguno se arregla desde el paper:

- `test_front_door_docs.py::test_doc_indexes_are_current`. `reviews/INDEX.md` no lista notas nuevas
  de `reviews/division/` creadas por otra sesión (y esta). Se arregla con
  `analysis/build_doc_indexes.py`.
- `test_essence.py::test_the_noise_detector_is_not_vacuous`. La prueba exige que el primer borrador
  sea más tranquilo que hoy en *toda* medida. Hoy el cuerpo tiene 7,7 % de oraciones largas y el
  borrador 7,9 %: el paper ya es más corto de oración que su origen, y la premisa de la prueba dejó de
  valer. La decisión es del autor (cambiar la comparación o mover el ancla de no vacuidad); no se
  editó `tests/`.

**Auditoría de pérdida** (`analysis/loss_audit.py`, ventanas de 8 palabras contra el respaldo). Un
fragmento perdido, reformulado con la misma afirmación: el rótulo «**Sin medir** —prescripciones, no
resultados—:» pasó a «**Sin medir.** Son prescripciones, no resultados.»

## Oración por oración

Palabras antes, y en cuántas oraciones quedó (el recuento del divisor; «1» es un artefacto que se
acortó sin partirse o que no se tocó).

| Oración (primeras palabras) | Palabras antes | Oraciones después |
|---|---|---|
| En el Juego de la Vida cada … | 143 | 7 |
| **Sostenidas en instancia propia** —las que salen … | 112 | 3 |
| * **Juego lento de Apéndice K** — … | 109 | 7 |
| La conducta $b$ no es una etiqueta: … | 96 | 4 |
| Otra vez el Juego de la Vida … | 94 | 5 |
| * **Precedente ruliológico del Lema 1 (Apéndice … | 90 | 3 |
| El multiplicador del estado sin cultura, $1+\eta(g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}})$, … | 87 | 5 |
| **Un segundo hilo: reglas explicables, y cuáles … | 85 | 3 |
| El protocolo de dos niveles de la … | 85 | 5 |
| * **El caso lineal-cuadrático resuelto es el … | 81 | 3 |
| Conviene separar antes tres clases de afirmaciones, … | 77 | 4 |
| **Cinco refutaciones de afirmaciones del propio marco**: … | 77 | 3 |
| La del Corolario 2 pide en cambio … | 72 | 3 |
| * **Autómatas celulares** — clases de Wolfram … | 72 | 5 |
| En estas tablas, ese **sustrato externo** es … | 71 | 4 |
| La tabla hace parecer independientes las dos … | 70 | 3 |
| El operador de ruido sobre claves de … | 70 | 3 |
| **Identificaciones señaladas, no desarrolladas.** El resto es … | 69 | 3 |
| El signo de $1-\gamma$ —no la posición … | 65 | 2 |
| * **Precedente epidemiológico del umbral $\rho=1$** — … | 65 | 3 |
| Atención dura con claves ortonormales más una … | 64 | 2 |
| Con unidades comunes **todo** valor de $\gamma$ … | 62 | 3 |
| Que los dos ejes vayan juntos en … | 62 | 2 |
| Cada libertad **se lee** sobre un lado: … | 60 | 3 |
| Que una simetría de la parametrización imponga … | 60 | 3 |
| * **$S_J=0$ es exactamente el mundo sin … | 59 | 3 |
| El Apéndice M propone, como capa adicional … | 58 | 2 |
| Los dos ejes no se corrigen entre … | 58 | 3 |
| Con esas cuatro ecuaciones el estado $x=(p,p',E,E')$ … | 57 | 2 |
| **El objeto del régimen no lineal a … | 57 | 2 |
| De ahí salen dos cantidades distintas, cada … | 56 | 2 |
| Medida, no es la construcción de la … | 56 | 2 |
| Por eso la clasificación del Apéndice E … | 56 | 2 |
| Que no se identifique a esfuerzo constante … | 56 | 3 |
| Continuar es no caer ni en la … | 55 | 3 |
| **$S$ no es un número recalculado desde … | 55 | 3 |
| Con eso, la parte de estabilidad del … | 55 | 2 |
| Que el grado 2 de una valencia … | 55 | 2 |
| Lo que se añade es la consecuencia … | 54 | 2 |
| Esa literatura rankea o mide conjuntos de … | 54 | 3 |
| No es una asimetría entre las cantidades … | 53 | 2 |
| Lo propio es el caso lineal-cuadrático resuelto … | 53 | 3 |
| Con ese diccionario se leen dos familias … | 52 | 3 |
| **Qué es nuevo acá y qué no.** … | 52 | 3 |
| De ahí se sigue que el puente … | 52 | 2 |
| La cantidad es invariante para todo juego … | 52 | 2 |
| La columna «En $S/C$» dice por qué … | 52 | 3 |
| Fuera de ese caso lineal, la brecha … | 52 | 3 |
| Con claves en los vértices de un … | 51 | 3 |
| Tampoco se afirma que toda situación humana … | 50 | 3 |
| El denominador $C$ son las condiciones que … | 49 | 3 |
| Es cautividad invisible para toda medida de … | 49 | 2 |
| Se **leen** sobre la partición $S/C$ de … | 49 | 2 |
| La pregunta de la socialización toma forma … | 48 | 2 |
| Formalizado al mínimo, ese campo es la … | 48 | 2 |
| Lo que las separa es el **papel**. … | 48 | 3 |
| El problema que motivó el marco sigue … | 47 | 2 |
| No fija cuál de $V$ y $N$ … | 47 | 2 |
| En la lectura con términos independientes, que … | 47 | 2 |
| Lo que se liga es el cruce, … | 47 | 3 |
| * **Precedente económico del umbral $m=2$/$m\ge3$** — … | 47 | 2 |
| En un modelo de lenguaje las condiciones … | 46 | 2 |
| En un autómata celular el **tablero** es … | 46 | 3 |
| En general, continuar es lo que la … | 46 | 2 |
| * **Medición formal de la libertad, tradición … | 46 | 2 |
| --- title: "Libertad cuantificada y reglas de … | 45 | 1 |
| El módulo de $\lambda$ nombra los regímenes: … | 45 | 4 |
| El desarrollo, con una nota sobre empoderamiento … | 45 | 2 |
| La predicción de §4.4 —que, con la … | 45 | 2 |
| * **Atención** — Vaswani et al. (2017); … | 45 | 4 |
| **Con ruido**, la decisión "¿libre o cautivo?" … | 43 | 2 |
| * **Auto-mejora recursiva (RSI)** — la capa … | 43 | 2 |
| Las marcas ⊢, ◐ y ∅ dicen … | 42 | 2 |
| La distinción importa y el propio formalismo … | 42 | 2 |
| Es un segundo jugador con la misma … | 42 | 2 |
| El modelo es **escalar** y no usa … | 42 | 2 |
| Es el caso del instrumento de §4.6: … | 42 | 2 |
| En el caso ideal, $\|\lambda\|$ mide **preservación**: … | 42 | 2 |
| Alcance, limitaciones y problemas abiertos **La medida … | 42 | 2 |
| Con él se leen desde la atención … | 41 | 3 |
| Conway (el Juego de la Vida; Gardner, … | 41 | 2 |
| La cultura adoptada sigue una logística con … | 41 | 2 |

## Serie (2026-11-13)

Oraciones de más de 40 palabras por volumen, medidas con el detector del encargo (antes → después):

| Volumen | Antes | Después |
|---|---|---|
| 1 | 9 | 5 |
| 2 | 7 | 4 |
| 3 | 2 | 2 |
| 4 | 8 | 7 |
| 5 | 11 | 4 |
| 6 | 10 | 5 |
| 7 | 7 | 6 |
| 8 | 10 | 8 |
| 9 | 12 | 7 |
| Total | 76 | 48 |

Se partieron 39 oraciones, sin cortar contenido: hipótesis, números, fórmulas, citas y DOI siguen
en su lugar, y los enunciados de los Resultados conservan sus condiciones. Las 48 que quedan son
falsos positivos del detector. Son el front matter pegado al resumen, encabezados pegados a la
oración siguiente, ítems de lista, oraciones que siguen a una fórmula o empiezan con `$` o `«`,
leyendas de tabla y el comentario HTML final pegado a la última oración. Ninguna oración real
pasa de 40 palabras salvo el primer ítem de la lista del Resultado 4 del volumen 8, que se dejó
como está. Guardas de la serie: 54 pasan; `test_paper_readability.py`: 26 pasan. Auditoría de
pérdida (`lost_chunks`, ventana 8) contra la copia previa de cada volumen: 0 fragmentos perdidos.

## Apéndices A–J (2026-11-13)

Alcance: `manuscript/paper.md` desde «## Apéndice A.» hasta «## Apéndice K.», sólo prosa entre
enunciados (ningún `>`, tabla, ancla ni plantilla tocado). Medido con el contador del encargo
(prosa sin `|`/`>`, sin `$$…$$` ni comentarios).

| | Antes | Después |
|---|---|---|
| Oraciones | 356 | 573 |
| Más de 40 palabras | 155 | 56 |
| Más de 60 palabras | 58 | 7 |
| Media de palabras | 39,3 | 24,5 |

Las siete de más de 60 que quedan son artefactos del contador: un encabezado `###`, o un párrafo
que termina en «:» antes de una fórmula o un enunciado, se pega a la oración siguiente. Entre las
de más de 40 quedan oraciones con fórmulas largas en línea, ítems de glosario de una oración y tres
frases que una guarda lee enteras (el censo de LifeGPT en F.6.1, la estimación de $\hat\gamma$ y el
cruce medido del Apéndice J). Guardas del paper: 300 pasan; dos rojos intermedios
(`obstruction_count` pedía «cabeza» en la oración de «tres obstrucciones»; `GATHER_DETAIL` y
`CROSSING_CONSISTENCY` leen frases literales) se resolvieron dejando esas frases enteras. Auditoría
de pérdida (`lost_chunks`) contra la copia previa: 3 fragmentos, los tres la misma afirmación
reformulada (F.5 «un límite sobre sistemas decidibles», la cuarta ancla de F.5, la obstrucción (ii)
de F.6.1).

## Apéndice K (2026-11-13)

Partidas las oraciones largas de Apéndice K, de «## Apéndice K.» a «## Apéndice L.», con el
divisor por párrafo de esta tarea. No se tocaron enunciados ni pruebas en `>`, anclas, plantillas,
tablas, encabezados ni la matemática en línea.

| Medida | Antes | Después |
|---|---|---|
| Oraciones de más de 40 palabras | 204 | 53 |
| Oraciones de más de 60 palabras | 78 | 3 |
| Palabras por oración, media | 32,2 (694 oraciones) | 22,9 (975 oraciones) |

Las tres de más de 60 son pasos de demostración que el divisor
pega porque «(ii)» no abre con mayúscula. De las 53 de más de 40, la mayoría son enunciados
condicionales que no se parten limpio, o pasos de prueba. Las guardas que leen paper.md pasan
(300) y la auditoría de pérdida por oraciones contra la copia previa no da ningún fragmento perdido.

## Apéndices L–O (2026-11-13)

Antes: 40 oraciones de más de 40 palabras, 14 de ellas de más de 60 (la mayor, 94, en el
ítem 10 del Apéndice N). Después: 5 de más de 40, ninguna de más de 60. Se partieron 35, sin
cortar contenido; las filas del registro de O.2, las citas `>` y las plantillas de conteo de O.1
quedaron intactas.

Las cinco que quedan no se parten limpio. Una es el rótulo en negrita del ítem 1(b) del Apéndice N.
Tres son casi todo paréntesis de citas: la literatura de pasos decrecientes, el núcleo de
bisimulación y los candidatos de interpretabilidad. La quinta lista los hechos externos de O.1.
Las guardas que leen paper.md pasan (300). La auditoría de pérdida por oraciones contra la copia
previa no da ningún fragmento perdido.
