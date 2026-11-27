# Aplicado: Apéndices A–J (2026-11-25)

Autor: «fix them all from root cause, double check before edit». Procedimiento de
`../esencia-lectura-2026-11-12/APLICAR.md`: cada pasaje se buscó por su texto, se leyó con sus
vecinos y se buscó su otro hogar con grep antes de decidir. Copia previa:
`paper.before-AJ.md` en el scratchpad de la sesión.

**Palabras del tramo** (mismo criterio que `01-apendices-A-J.md`: sin `>` ni anclas): **20.119 →
19.414 (−705)**. Las palabras por fila son aproximadas (≈); el total está medido.

## Propuestas

| propuesta | decisión | razón | palabras |
|---|---|---|---|
| A1 | aplicado | describía la tabla; «Un símbolo, un significado» queda | ≈ −30 |
| A2 | aplicado | el título basta | −17 |
| A3 | aplicado | la fila de $\mathrm{Cl}$ ya dice que $B_{\text{Lewin}}$ es notación de origen | −10 |
| B1 | aplicado, como encabezado | «Cuatro umbrales, una frontera» pasa a ser el título de B.3; «la Proposición 3 colapsa las tres primeras» | ≈ −12 |
| B2 | aplicado | K.4 enuncia el umbral $\mu>\Vert p\Vert R_E/T$ y la reparación | −49 |
| B3 | aplicado, reescrito | «tres lecturas de un cruce» queda aquí, no se muda; el cruce de signo vive en J y la alineación de diseño en §4.6 | ≈ −65 |
| B4 | aplicado, reescrito | se conserva el supuesto «mismo espacio»; las tres instancias las da la tabla | ≈ −60 |
| B5 | aplicado | | −14 |
| B6 | aplicado | la Proposición 5 ya delimita qué se pierde frente al caso escalar | −26 |
| C1 | movido y reescrito (error E2) | ver Errores | ≈ −15 |
| C2 | aplicado | la frase anterior ya dice «no en la conducta $b$ de un paso» | −15 |
| C3 | rechazado | toca el enunciado de la Observación 3 (APLICAR: nunca tocar un enunciado numerado) | 0 |
| C4 | rechazado | enunciado de la Observación 4 | 0 |
| C5 | rechazado | enunciado de la Observación 4 | 0 |
| C, pared del *denoiser* | aplicado | partida en «**Nota:**» | 0 |
| D1 | aplicado | «no vinculantes» lo cubre la Nota: «propuesta de lectura, no un resultado» | −11 |
| D2 | reescrito, no cortado | es el único lugar que liga la opcionalidad con su resultado cuantitativo (raíz «seguir jugando», síntesis §1) | −6 |
| D, pared | aplicado | partida en «Lo que sí separa» | 0 |
| E1 | aplicado, reescrito | se conserva «E.1–E.3 no dependen del cuerpo» (alcance) | ≈ −12 |
| E2 | aplicado | | −12 |
| E3 | diferido | `NUCLEO.md` (puntos focales) dice que el paper lo menciona en E.1; cortarlo exige decidir NUCLEO y borrar Schelling de la bibliografía. Decisión del autor | 0 |
| E4 | rechazado | lo pidió un referí (`manuscript/review-ruthless-2.md`, C.5) y es su único hogar; las siete cifras se verificaron a mano contra las dos tablas y son correctas | 0 |
| E5 | aplicado | «elementales» es calificación (§IX-bis); la causa de $\Lambda=0$ vive en B.2 | ≈ −22 |
| E, pared del bloque B | aplicado | partida antes de **F6** y de **F8** | 0 |
| F1 | aplicado | | −10 |
| F.1, pared | aplicado | un párrafo por salvedad | 0 |
| F2 | reescrito, no cortado | §2.1 remite a la escalera; la Nota es la única que dice que extender el *harness* es una acción sobre $C$. Sale «de forma medible», sin respaldo citado | ≈ −20 |
| F3 | aplicado | | ≈ −15 |
| F4 | aplicado | cuatro límites de verdad paralelos; se conserva «cada vez más duros» y la corrida finita que no certifica la clase | ≈ −40 |
| F5 | reescrito (error E10) | ver Errores | ≈ −15 |
| G1 | aplicado | quita además un recuento tecleado («cinco») | ≈ −25 |
| G2 | aplicado en parte | queda «WASM (WebAssembly)»: es la primera mención de la sigla (guarda de siglas) | −13 |
| G.4 sin □ | aplicado | se agrega $\square$ como en G.2 | +1 |
| H1 | aplicado | | −10 |
| H2 | aplicado | su desarrollo está en `sources/apendice-h-detalles-2026-08-31.md`; se borraron Luft e Ingham (1955) y Rumsfeld (2002) de las referencias, se renumeró, y se quitó `Luft` de `NO_ID` en `tests/test_paper_references.py` | −61 |
| H3 | aplicado | | −6 |
| I1 | aplicado | se conserva Carroll (guarda de ideas del origen, O18) | ≈ −60 |
| I2 | aplicado | el alcance de *consensus* y SGA vive en H.1 (R5) | ≈ −55 |
| J1 | aplicado | | −9 |
| J2 | aplicado | nombraba un campo de un archivo (§VIII) | −20 |
| J3 | aplicado en parte | queda «el espectro no se archiva por barrido» (dice al lector que no hay intervalo); sale «la guarda viva es la que vale» | −13 |
| J4 | aplicado en parte | `tests/test_paper_numbers_match_artifacts.py` ata al artefacto cada cifra de esos párrafos con su redacción («rango de 22×», «entre 1.98 y 2.15», el borde $5.2\times10^{-6}$); reescribirlos pedía aflojar la guarda. Salen sólo la historia del proceso («eso se midió en vez de suponerse», «Localizar el cruce exigió…») y la pared se parte en tres | ≈ −20 |
| J5 | aplicado | el *Lewin-former* dice ahora qué tiene de Lewin: $B=f(P,E)$ escrito como dos campos de atención que se leen uno al otro | +14 |

## Errores

| # | decisión | qué se hizo |
|---|---|---|
| E2 | corregido | se borra «sin sondeo, $\mathrm{Cov}_w(V,C)$ se deriva del propio *softmax*». El cierre del párrafo dice las dos cosas, y las dos son verdad: quien conoce el modelo tiene $\mathrm{Cov}_w(V,C)$ en forma cerrada, sin sondeo; desde afuera, a necesidad constante, la sensibilidad no se revela y hay que perturbar $N$. Concuerda con la fila «(a) trivial» de la tabla de B.5 |
| E8 | corregido | la fila de $\kappa$ en A dice ahora que la definición y su estructura (Proposiciones 19–20, Corolario 5) están demostradas, que sus lecturas son propuesta, y que la Observación 15 (Apéndice M.3) refuta las dos canónicas. Coincide con las filas ⊢ del Apéndice O |
| E10 | corregido contra `artifacts/lifegpt_probe.json` | la mejor masa por celda de Moore va de 0.656 a 0.990, así que «entre 0.66 y 0.99» es correcto. «Las mejores llegan a 0.85–0.99» no tenía conjunto definido (la propia nota de `sources/` lista 0.80 entre «las mejores»). Se borra, y la afirmación que cargaba se ata a su criterio medido: las del lado de la salida con más de 0.75 en una posición pesan igual un vecino vivo que uno muerto. Es el umbral de `test_gather_heads_are_near_hard_and_state_independent`. Corregido también en la Imposibilidad (ii): «las 17 cabezas» pesan igual era falso; L2H2 pone 0.035 contra 0.102. Decimales con punto |
| E11 | corregido | B.4 se cita desde §4.4, la tabla de apuestas, `NUCLEO.md`, `result-ids.json` y dos guardas: la etiqueta queda. Se numeran las partes existentes como B.1 (objeto), B.2 (correspondencia), B.3 (cuatro umbrales) y B.5 (qué reemplaza a $\lambda$, el Principio, la Proposición 5). Las anclas las generó `build_result_registry.py`. Se mueven al nuevo hogar el puntero del cuerpo «Proposición 5, Apéndice B.4» y la cita de `NUCLEO.md` a la fluctuación-respuesta, ambos a B.5 |

## Pruebas

Todas las que leen el paper, más las tablas: **348 pasan y 1 falla**. Esa falla ya estaba en la copia previa:
`test_no_idea_of_the_origin_leaves_the_paper_silently`, Y2 «el entorno como el inconsciente», que
no aparece en ninguna versión del paper; la síntesis §2 la registra como ausente. Se bajó
`APPENDIX_NOISE_CEILING["frase_media"]` de 22.5 a 22.3, lo medido después de los cortes.

La auditoría de pérdida por oraciones da 56 trozos perdidos. Todos son cortes de esta tabla,
reformulaciones o la renumeración de las referencias. No hay pérdidas reales.
