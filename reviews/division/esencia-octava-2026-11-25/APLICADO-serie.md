# Aplicado: la serie (tramo 05, 2026-11-25)

Las propuestas de `05-serie.md`, aplicadas con el procedimiento de
`../esencia-lectura-2026-11-12/APLICAR.md`. El autor firmó el cambio: «fix them all from root cause, double
check before edit». Cada pasaje se buscó por su texto, se leyó con sus vecinos y se buscó el otro hogar de
cada afirmación antes de cortarla. Las copias previas están en el scratchpad de la sesión (`vol-backup/`).

Dos decisiones venían tomadas. Los rótulos «Lo que cambia para el lector» se quedan: son un dispositivo
deliberado (STYLE_GUIDE §XXIII). Se cortan sólo los 15 cierres que repiten su párrafo. Y el conflicto
celda/patrón se resuelve con el paper, §2.3: el tablero es el entorno y un patrón es la persona.

## Resultado

| Volumen | Antes | Después | Cambio |
|---|---|---|---|
| 1 | 2.386 | 2.283 | −103 |
| 2 | 2.342 | 2.329 | −13 |
| 3 | 1.756 | 1.700 | −56 |
| 4 | 1.671 | 1.551 | −120 |
| 5 | 2.332 | 2.174 | −158 |
| 6 | 2.343 | 2.265 | −78 |
| 7 | 1.943 | 1.851 | −92 |
| 8 | 1.834 | 1.783 | −51 |
| 9 | 1.908 | 1.679 | −229 |
| **serie** | **18.515** | **17.615** | **−900** |

Palabras leídas, como las cuenta `tests/test_series_volumes.py`: sin encabezado, comentarios ni
definiciones de referencias. Con `analysis/essence_check.py`, la serie pasa de 18.955 a 18.058 palabras, y
los volúmenes raíz de 35,0 % a 35,8 %. Lewin pasa de los volúmenes 1, 2, 3 y 6 a 1, 2, 3, 4 y 6. El patrón
como persona pasa del volumen 2 a los volúmenes 2, 7 y 8.

La propuesta preveía unas −1.560. La diferencia viene de las nueve aplicaciones parciales, que conservan
una definición o una hipótesis que el volumen necesita para leerse solo, y de los 38 rótulos que se quedan.

Decisiones: 38 aplicadas, 9 aplicadas en parte o con otra forma, 1 movida y 10 rechazadas.

## Volumen 1

| Propuesta | Decisión | Razón | Palabras |
|---|---|---|---|
| L10–11 «Este volumen convierte esa idea en un número» | aplicada | texto sobre el texto; las oraciones siguientes hacen la conversión | −8 |
| L55–56, cierre «una persecución queda descrita por una sola curva» | aplicada | repite L46–47 | −26 |
| L131–135, puntero al Resultado 2 y «Si cada tasa… en promedio» | aplicada | el Resultado 2 enuncia la hipótesis de errores de promedio cero tres líneas abajo; queda «Las mediciones reales tienen errores.» | −33 |
| L150–151, cierre «dos ritmos… repitiendo la medición» | aplicada | repite L147–148 con sus hipótesis; la fila del Corolario 8 sigue | −36 |
| L71, Zenón «se siente asintótico y es finito» | rechazada | falsa como frase del régimen: la misma celda dice que la brecha puede «abrirse más lento», y entonces no se cierra en tiempo finito. El paper tampoco la dice en §3.1: «asintótico» aparece sólo en §4 y en K, con otro sentido | 0 |
| 5 rótulos | rechazada | decisión del autor | 0 |

## Volumen 2

| Propuesta | Decisión | Razón | Palabras |
|---|---|---|---|
| L10–11 «Este volumen mide esa segunda libertad» | aplicada | texto sobre el texto | −6 |
| L22–25, «De dónde viene» | aplicada en parte | quedan la negrita de **acoplamiento** y su equivalencia con libertad-de-meta, porque el cuerpo dice «libertad de cambiar el mundo». La definición de $\gamma$ está otra vez en §3 L80–81 y el cero en $\gamma=1$, en la tabla | −35 |
| L135 «la desviación dos pasos después es exactamente γ veces…» | aplicada | repite L86–87 y el Resultado 3, signo incluido | −17 |
| L163–164, cierre «con muchas direcciones…» | aplicada | repite el Resultado 4 y L152–153 | −24 |
| L210–211 «Lo que este volumen agrega es una interpretación» | aplicada | está en el cierre de §3 y en L118–119 | −28 |
| tras L54, «Disolverse y explotar son las dos maneras de terminar» | aplicada | la respalda el Resultado 1 → Definición 5 ⊢: «continúa si y sólo si $\lvert\lambda\rvert=1$». Dice «sigue jugando», la raíz | +16 |
| L60, «la identidad no está dada: se defiende» | aplicada con otra forma | «el entorno la rota y la mezcla» duplicaba §6 L148 y no entró. La defensa se ata a lo que la mide, las secciones 3 y 6 (Proposiciones 3 y 4 en la tabla); el paper la dice en §4.1 | +17 |
| fin de §4, las dos rutas, acción y percepción | aplicada con otra forma | va rotulada «Una interpretación, no un resultado», como en el paper: la lectura «orienta, no deriva» (§4). Lleva a Friston (2010), porque el crédito viaja con la afirmación. No tiene fila en la tabla, porque §4 no tiene fila en el Apéndice O. Dice «interpretación», no «lectura», que `TERMS` reserva a los volúmenes 7–9 | +43 |
| 6 rótulos | rechazada | decisión del autor | 0 |

## Volumen 3

| Propuesta | Decisión | Razón | Palabras |
|---|---|---|---|
| L11 «Este volumen lo convierte en un número» | aplicada | texto sobre el texto | −7 |
| L18–21, «De dónde viene» | aplicada | conserva la glosa «seguir siendo uno mismo»; el umbral vuelve en §4 L90–91 | −33 |
| L134–135, cierre «el umbral se mide donde la cuenta dice» | aplicada | repite L131–132 | −22 |
| 5 rótulos | rechazada | decisión del autor | 0 |

## Volumen 4

| Propuesta | Decisión | Razón | Palabras |
|---|---|---|---|
| L19–23, «De dónde viene» | aplicada en parte | quedan las ecuaciones del juego del volumen 2: L136 las usa («$\alpha=1$ y $\beta=\tfrac12$»). Queda también la negrita de **regla**, registrada en `TERMS` | −30 |
| L57–58, cierre «un juego de dos escalas con todo explícito» | aplicada | inventario sin afirmación | −22 |
| L139–140, cierre «dos jugadores cuyo único estacionario…» | aplicada | está en el resumen, el cierre de §4 y el Resultado 3 | −34 |
| L151–152 «Lo que este volumen agrega» | aplicada | repite L148–149 | −26 |
| L184–186, «Lo que sigue» | aplicada | las cinco preguntas están en el resumen del volumen 5; nombra «volumen 5» | −33 |
| L27, el entorno de Lewin hecho jugador | aplicada | como lectura, «Leído con Lewin», igual que el volumen 1 L85. Su hogar es el paper §2.2, que dice que el entorno «reorganiza sus valencias en respuesta a cómo se mueve la persona». En el juego del volumen es definición, no teorema: el evasor corrige su regla según la posición del perseguidor | +18 |
| 3 rótulos | rechazada | decisión del autor | 0 |

## Volumen 5

| Propuesta | Decisión | Razón | Palabras |
|---|---|---|---|
| L27–28, «De dónde viene» | aplicada | conserva «La sección 2 repite el juego» | −12 |
| L52–59, la glosa de $J$ | aplicada en parte | queda qué dice cada fila, porque §3 la usa para los efectos cruzados. Queda qué es $\dot\theta$, porque el volumen se lee solo. Queda la negrita de **determinante**: quitarla dejaba una entrada de `RESTATED` sin repetir | −30 |
| L65–66, cierre «todo el juego cabe en una matriz $J$» | aplicada | texto sobre el texto | −28 |
| L111–112, cierre «girar no es un accidente de las unidades» | aplicada | repite L105–109 | −28 |
| L228–231, «Lo que sigue» | aplicada | resumen anticipado del volumen 6; nombra «volumen 6» | −60 |
| 4 rótulos | rechazada | decisión del autor | 0 |

## Volumen 6

| Propuesta | Decisión | Razón | Palabras |
|---|---|---|---|
| L24–32, «De dónde viene» | aplicada | conserva «volumen 2», la costura que pide `SEAMS`, y la pregunta: «si un desplazamiento se apaga o crece» | −95 |
| L29–30, el punto de asiento no es la nada | movida | a §1. «Es donde se anula lo que la persona hace» no se movió: §1 L38 ya lo dice | +14 |
| L41–42, cierre «una pregunta sobre una repetición» | aplicada | texto sobre la pregunta | −21 |
| L75–76, cierre «un promedio pesado por parecido» | aplicada | repite L46–49 | −25 |
| L181–184, «En el lenguaje del volumen 2…» | aplicada con otra forma | quedan dos cosas. «Volver al punto de asiento es seguir siendo uno mismo» vivía sólo en «De dónde viene», que se cortó. Y la mención del volumen 2 en el cuerpo, que la costura necesita. Lo demás repite los Resultados 2 y 5 y el cierre L186 | −45 |
| L53, contemporaneidad, locomoción y $(V\cdot N)/C$ | aplicada con otra forma | partida en dos lugares. La contemporaneidad va junto a los pesos (L53). La locomoción y $(V\cdot N)/C$ van tras la fórmula, donde $N=W_qp$ ya está definida. Hay fila nueva en «En el paper»: [Definición 2][35dbd699] ⊢. No hay negritas nuevas. $N$ quedó registrada en `LATIN_SHARED_MEANINGS` con el mismo sentido en 6 y 7, la consulta | +60 |
| 5 rótulos | rechazada | decisión del autor | 0 |

## Volumen 7

| Propuesta | Decisión | Razón | Palabras |
|---|---|---|---|
| L21–24, «De dónde viene» | aplicada | conserva «La sección 2 repite lo que hace falta» | −40 |
| L51–52 «Este volumen usa esos tres nombres» | aplicada | texto sobre el texto | −11 |
| L68–69, cierre «la atención es un promedio pesado por parecido» | aplicada | repite L48–60 | −23 |
| L168–170 «Acá no hace falta el teorema del valor medio…» | aplicada | repite L38–41 con la misma razón; $\tanh(\tau a_l)$ está en la fórmula del Resultado 4 | −35 |
| L61–63, «la celda es la persona» | aplicada | resuelve el conflicto E12 con el volumen 2 y con el paper §2.3, donde el tablero es el entorno y un patrón la persona. Conserva lo que dice la Proposición 1: la celda lee su vecindario, como una persona lee su entorno | +8 |
| 4 rótulos | rechazada | decisión del autor | 0 |

## Volumen 8

| Propuesta | Decisión | Razón | Palabras |
|---|---|---|---|
| L27–31, «De dónde viene» | aplicada | conserva «con cualquier elección de claves»; §1 L37–39 dice la pregunta entera | −45 |
| L63–64, cierre «calcular una regla con atención es elegir…» | aplicada | repite L53–55 | −23 |
| L109–117, el operador de ruido otra vez | aplicada en parte | queda «Toda regla de celdas $\pm1$ es, de una sola manera, una suma de términos», porque el Resultado 4 la usa («un solo término») | −40 |
| L127–128, cierre «por debajo de una temperatura que se calcula…» | aplicada | repite L123–125 | −33 |
| tras L125, el *glider* bajo el calor | aplicada | verificada contra el paper: la Proposición 16(iii) da el recorrido redondeado exacto en todos los pasos, para toda regla no constante. La cuenta, rehecha: $g=\tfrac29$, $m=512$, $\delta=2$, $T^\star=\tfrac29/\ln 1022\approx0{,}032$. Hay fila nueva en la tabla, Proposición 16 ⊢ | +55 |
| 4 rótulos | rechazada | decisión del autor | 0 |

## Volumen 9

| Propuesta | Decisión | Razón | Palabras |
|---|---|---|---|
| L22–25, «De dónde viene» | aplicada | conserva «La sección 2 repite lo que hace falta» | −27 |
| L40–60, la atención y la separación otra vez | aplicada en parte | queda la cuenta $\tfrac13$ que da $g=\tfrac23$, para verificarla sin el volumen 8. Quedan las negritas, porque el volumen se lee solo | −60 |
| L62–63, cierre «dos números… alcanzan para acotar» | aplicada | adelanta el Resultado 1 | −23 |
| L80–82, cierre «la versión sorteada de un paso…» | aplicada | repite el Resultado 1 | −39 |
| L187–188 «La medición de LifeGPT no es un teorema…» | aplicada | repite L148–150; la columna ya dice «medición» | −30 |
| L192–197, «Lo que sigue» | aplicada | habla de un volumen que no está en la edición; sigue nombrando «volumen 10» | −75 |
| 3 rótulos | rechazada | decisión del autor | 0 |

## Lo que se corrió

La auditoría de pérdida por oraciones (`analysis/loss_audit.py`, `lost_chunks`) se corrió volumen por
volumen contra la copia previa. Dio 73 fragmentos perdidos. Cada uno es un corte o una reescritura de esta
tabla, y ninguno es una pérdida real.

En la última corrida, las pruebas del encargo y las tres de abajo dieron 102 pasadas y 1 roja,
`test_the_prose_gets_no_noisier`: `punteros_por_mil` del cuerpo del paper, 11,5 contra un techo de 11,4.
Los volúmenes no entran en esa medida, y otra sesión estaba editando `paper.md`. Una corrida anterior tuvo
roja `test_counts_are_current`, porque los conteos de teorías de Coq cambian mientras otra sesión agrega
archivos `.v`. Una primera corrida de `analysis/counts.py` reescribió esos marcadores en `paper.md`,
`README.md`, `CLAUDE.md` y `AGENTS.md`, y no se volvió a correr.

Las demás pruebas que leen los volúmenes también corrieron. `test_series_symbols.py`, `test_paper_voice.py`
y `test_thesis.py` pasan. Quedan dos rojas ajenas. `test_site_pdfs_are_built_from_the_current_source` pide
rehacer los PDF, que no se rehacen sin pedido. `test_appendix_forward_citations_carry_a_pointer` marca la
Observación 15, en el paper.

Hay dos cotas nuevas en `tests/test_essence.py`. `SERIES_ROOT_SHARE_FLOOR` sube de 34,8 a 35,8. El techo de
`frase_media` de la serie baja de 19,7 a 19,6.
