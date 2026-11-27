# Aplicado: Apéndice K, segunda parte (2026-11-25)

Autor: «fix them all from root cause, double check before edit». Procedimiento de
`../esencia-lectura-2026-11-12/APLICAR.md`: cada pasaje se buscó por su texto, se leyó con sus
vecinos y se buscó su otro hogar con grep antes de decidir. Copia previa: `paper.before-K2.md` en el
scratchpad de la sesión. Propuestas: `03-K-segunda.md`.

**Palabras del tramo** (de «Proposición 9(vi).» hasta «## Apéndice L.», sin anclas):
**16.770 → 15.580 (−1.190)**. El paper entero baja **1.175** palabras netas (95.184 → 94.009): H.7
gana unas 15 por la frase que se le muda. Las palabras por fila son aproximadas (≈).

## Propuestas

| propuesta | decisión | razón | palabras |
|---|---|---|---|
| C01 | aplicado | sale «Y una independencia que importa»; «(Reina Roja rotacional)» se conserva | ≈ −12 |
| C02 | aplicado | «no leerla como óptima; el cálculo… de abajo…» está dentro del Corolario 2 pero no restringe nada: es una calificación. «no es ajustada» queda | −19 |
| C03 | aplicado | R2: el aviso del mapa acoplado vive en K.4 | ≈ −20 |
| C04 | aplicado, con un rescate | se conserva «con los dos lazos disipativos», hipótesis de la Proposición 25(ii) que la reescritura propuesta soltaba; el párrafo se parte en dos | ≈ −70 |
| C05 | aplicado, en prosa | §XXIII y APLICAR prohíben partir un argumento en viñetas: tres párrafos (dónde tiene sentido, qué cuesta el sondeo, dónde está ejecutado). Se conservan «excitación persistente en $\Theta$» y «el cociente incremental es exacto a todo paso», que la lista propuesta soltaba | ≈ −45 |
| C06 | aplicado | R6: K.7 dice que las hipótesis del Hecho 5 se consumen en el puente, «no en el Teorema 1»; K.14 y la fila «Pasos decrecientes» de K.13 dan la ruta a pasos constantes | −53 |
| C07 | aplicado | R9: K.12 dice lo mismo con su alcance | −28 |
| C08 | aplicado, reescrito | la lista de cuatro consecuencias pasa a dos oraciones que conservan las cuatro (retardo y copia lenta, volteo, $\eta_0$ exacto, Proposición 22(ii) con $Z_P=Z_E$). La copia lenta con bloques simétricos vive también en K.4 | ≈ −35 |
| C09 | aplicado, con un rescate | la *Lectura* de la Proposición 25 absorbe la frase en negrita del párrafo de precedentes y nombra al adversario puro ($c=-1$). Se agrega «con los lazos disipativos», hipótesis de la convergencia (25(ii)) que la propuesta no ponía. «Girar requiere atención no recíproca o un lazo propio no simétrico» vive en K.12 y en «El eje es la reciprocidad» | ≈ −10 |
| C10 | aplicado en parte | queda «con 4 pares», la razón de que no haya conclusión; §6.2 remite aquí para la cifra | ≈ −8 |
| C11 | aplicado | dos glosas dentro de la Observación 16 que repiten la negrita y la frase siguiente | −21 |
| C12 | movido | «Las dos escalas, diagonales en la misma base» pasa a seguir el alcance de la Observación 16, que es lo que lee. Sale «Con la Observación 16 cerrada (Apéndice O)» (historia); se conserva «diagonal en la base de Fourier-Walsh» | −36 |
| C13 | aplicado | R8: el título de la Observación 8 lo dice | −21 |
| C14 | aplicado | puntero dentro del enunciado de la Observación 9 | −10 |
| C15a | aplicado | la Proposición 24, «Lo que reorganiza», pone la rama expansiva de la Observación 11 y la rama $V_+>V_-$ en la parte (ii) | −18 |
| C15b | aplicado | R12: K.10 («Lo que la Observación 11 usaba no era la estructura de gradiente sino la disipación») | −32 |
| C15c | movido | la rima con H.7 ya estaba en H.7; lo único sin otro hogar, «ahí un déficit de generación bloquea la unicidad del punto fijo, acá la alcanzabilidad», pasa a esa frase de H.7. Sale «con la posibilidad opuesta», que no decía qué posibilidad | −36 en el tramo, +12 en H.7 |
| C16 | aplicado, reescrito | la frase de necesidad queda una vez, con la condición escrita; sale «su propio archivo de Coq toma como hipótesis» (capa 4; el Apéndice O lo registra) | ≈ −15 |
| C17 | aplicado | el bloque abre con la imagen que lo cerraba (la no-introspección un piso más abajo) y se parte en cinco párrafos rotulados. **Hogares de los tres barridos verificados**: `artifacts/delay_general_softmax.json`, `random_block_survey` (113 de 400 a escala $1/3$ y 0 de 400 a $1/6$, contra 0 de 400 simétricos; bajo el margen 2 + 286 = 288, 0 desestabilizados; entre 1 y 1,25, 15 + 104 = 119, 0), con guarda `tests/test_delay_general_softmax.py` (líneas 422 y 432), y el Material suplementario lista el artefacto. «Norma de fila unitaria» vive en `analysis/bank_pairs_probe.py`. Se conservan, contra la propuesta: «nada cruza antes», el modo de volteo medido, el error relativo de $\eta_0$, «con margen $r_S+r_A<1$» en conectoma y el barrido de la copia lenta ($\tau$ y pasos), que el tramo anterior mudó aquí y no tiene otro hogar. Sale «$r_S+r_A<1$ al 99 %», que la Proposición 25(iv) vuelve superfluo y K.4 registra ($r_A<1\,\%$ de $L$) | −399 |
| C18 | aplicado | qué bancos y cuántas iteraciones viven en `artifacts/connectome_tc_probe_*.json` (campos `rows`, `iters_at_0.95`), que el Material suplementario lista. Se conservan los 16 corridos de umbral, el residuo de asentamiento y «48 mediciones de amplitud sobre 24 configuraciones sintéticas», que `test_tc_amplitude_counts_match_artifact` lee | −45 |
| C19 | aplicado | «por álgebra elemental» (§IX-bis) y un puntero: el ítem 1(b) del Apéndice N no prescribe esa vía para la Observación 19 | −20 |
| C20 | aplicado, con un rescate | se conservan «para claves que llenan el espacio» (hipótesis de la Observación 8), «válida para $R$ y $d$ generales» y «racionales». Salen «hecho elemental de continuidad», «ocurre de verdad, no sólo en principio», «genuina» | −118 |
| C21 | aplicado | la viñeta se ordena; se conserva que la derivación de $M_2$ no usa Taylor. La frase «la global… no se pide» volvió a su forma con «No se pide»: la otra forma disparaba la guarda de alcance de `test_paper_restated_facts.py` | ≈ −15 |
| C22 | aplicado | Borkar (2025) sigue citado (ref. 22), con el hecho de que sus hipótesis tampoco alcanzan a la Definición 7 | −16 |
| C23 | aplicado | dos veces | −8 |
| C24 | aplicado | | −2 |
| C25 | aplicado | | −34 |
| C26 | aplicado | «0 *admits*» es estado (Apéndice O); R7 | ≈ −12 |
| C27 | aplicado | la Reina Roja de Van Valen se queda | −27 |
| C28 | aplicado | la celda conserva las dos razones (pesos que suman 1, valencias bilineales en el par) | ≈ −25 |
| C29 | aplicado | título «Una función, dos escalas, tres fallos»; el ancla no cambia; `build_result_registry.py` regeneró la etiqueta en `result-ids.json` y `NUCLEO.md` | −1 |
| A4 | diferido | abrir el Apéndice K con la tabla «Una función, dos escalas» cruza con el tramo 02, ya aplicado, y reordena la entrada de K: decisión de estructura para el autor | 0 |

## Lecturas devueltas (síntesis §1)

| propuesta | dónde | qué | verificado contra |
|---|---|---|---|
| A1 | tras la demostración de la Proposición 24 | *Lectura.* el cuasi-equilibrio estacionario de Lewin es el mínimo de $\varphi$; con el lazo disipativo la persona y su copia lenta vuelven a él con cualquier $\lambda'$. Se escribió «mínimo de $\varphi$», no «de la energía libre»: $\varphi=-\mathcal F/T$, y su mínimo es el máximo de $\mathcal F$ | Proposición 24(i), (iv): $(p^*,p^*)$ globalmente asintóticamente estable para todo $\lambda'\ge0$, $\beta_P>0$ |
| A2 | *Lectura* de la Proposición 22 | «los dos jugadores son un mismo modo del mundo que comparten» | 22(iii): por debajo de $T_c$ el equilibrio simétrico no expande transversalmente; la frase de §2.2 «la identidad de la persona es un modo del propio entorno» |
| A3 | K.14, límite 1 | «Leído en el marco, el jugador explota en vez de seguir jugando» | Observación 7, rama $V_+>V_-$: repulsor para todo $\eta,T$, escape lineal, capa rápida no acotada |
| C09 | *Lectura* de la Proposición 25 | el adversario puro, $c=-1$, es el caso sin energía libre conjunta, y gira | 25(v): sin $\Phi$ conjunta salvo $c=1$; espectro $-h\pm ig$ en $c=-1$ |

«Lewin» en el tramo: 0 → 1.

## Pruebas

Todas las que leen el paper, más las tablas: **349 pasan**. Dos rojos intermedios, arreglados desde la
causa: la cifra «48 mediciones de amplitud … configuraciones sintéticas» que una guarda lee contra el
artefacto, y una reformulación de alcance («la global, falsa») que la guarda de alcance no reconocía.
Se bajó `APPENDIX_NOISE_CEILING["frase_media"]` de 22.3 a 22.1, lo medido después de los cortes.

La auditoría de pérdida por oraciones da 65 trozos perdidos. Todos son cortes de esta tabla o
reformulaciones. No hay pérdidas reales: lo que no tenía otro hogar (el barrido de la copia lenta, la
rima de H.7, las hipótesis de las Proposiciones 25(ii) y de la Observación 8, la cifra que lee la
guarda de amplitud) se conservó o se movió a su resultado.
